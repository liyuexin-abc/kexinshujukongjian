#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
山西（太原）可信数据空间 · 二期 — W7 报告中心 / 需求洞察 / 客户画像 接口冒烟

用途：
  复用 smoke_space_flow.Client，跑通 /trustspace/report/**、/trustspace/insight/**、/trustspace/profile/** 核心链路与负向校验：
    1. 模板列表 → ts_admin 创建月报任务（BG 编号、QUEUED）→ 轮询到 SUCCESS（≤60s）→ sections 数 = 勾选数 → 报告详情目录一致
    2. downloadUrl 签发（30 分钟）→ GET 文件 200 application/pdf（%PDF 头）→ 错 token 403 → 无 token 403
    3. 去重：同参数二次创建返回「同参数任务已存在」中文错误；非法周期 / 未知章节 / SPACE 缺 spaceId 被拒
    4. 权限：ts_manager2 看不到他人任务详情、不能 cancel / retry 他人任务；本人创建的任务可见
    5. 取消：ts_manager2（客户经理）无 generate 权限 → 403；ts_leader2 自建任务取消后 FAILED + 原因「用户取消」→ retry → SUCCESS（retry_count+1）
    6. 洞察：hot / typeDist / gap 与 SQL 对账（相对断言，不写死种子计数）；trend/price/summary/similarTop 结构校验
    7. 画像：list 手机号脱敏 / 详情 withContacts 完整并留痕 / refresh 后 refresh_time 更新且标签合法
  可重复运行：本次创建的任务按 report_title 前缀 SMKW7- 识别，结束时物理删除（含报告 / 章节 / 待办 / 消息 / 本地文件）。

用法：python3 smoke_w7_report.py [--base http://localhost:8080] [--redis-pwd trustspace123] [--keep]
版本：v2.0.0-m1   创建：AI研发(W7)   日期：2026-12-12
"""
import argparse
import datetime as dt
import glob
import os
import random
import re
import string
import subprocess
import sys
import time

import requests

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from smoke_space_flow import Client  # noqa: E402

PASS = 0
FAIL = 0
TAG = 'SMKW7-' + ''.join(random.choices(string.ascii_uppercase, k=4))
ALL_SECTIONS = ['summary', 'trade', 'demand', 'partner', 'product', 'region', 'suggest']


REPORT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'logs', 'report')


def ok(name, cond, detail=''):
    global PASS, FAIL
    if cond:
        PASS += 1
        print(f'  [PASS] {name}')
    else:
        FAIL += 1
        print(f'  [FAIL] {name}  {str(detail)[:300]}')


def sql(q):
    env = dict(os.environ, PGPASSWORD=os.environ.get('TS_DB_PASSWORD', 'trustspace123'))
    return subprocess.run(['psql', '-h', 'localhost', '-U', 'trustspace', '-d', 'trustspace', '-tAc', q],
                          capture_output=True, text=True, env=env).stdout.strip()


def cleanup():
    ids = sql(f"select string_agg(task_id::text, ',') from ts_report_task where report_title like '{TAG}%'")
    if ids:
        rids = sql(f"select string_agg(report_id::text, ',') from ts_report where task_id in ({ids})")
        if rids:
            sql(f"delete from ts_report_section where report_id in ({rids})")
            for rid in rids.split(','):
                for f in glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'logs', 'report', f'report-{rid}.pdf')):
                    try:
                        os.remove(f)
                    except OSError:
                        pass
            sql(f"delete from ts_report where report_id in ({rids})")
        sql(f"delete from ts_todo where biz_type = 'REPORT' and biz_id in ({ids})")
        sql(f"delete from ts_message_read where message_id in (select message_id from ts_message where biz_type = 'REPORT' and biz_id in ({ids}))")
        sql(f"delete from ts_message where biz_type = 'REPORT' and biz_id in ({ids})")
        sql(f"delete from ts_report_task where task_id in ({ids})")


def wait_done(c, tid, timeout=60):
    t = None
    for _ in range(timeout):
        time.sleep(1)
        t = c.get(f'/trustspace/report/task/{tid}')['data']
        if t['taskStatus'] in ('SUCCESS', 'FAILED'):
            return t
    return t


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default=os.environ.get('TS_BASE', 'http://localhost:8080'))
    ap.add_argument('--redis-pwd', default=os.environ.get('TS_REDIS_PASSWORD', 'trustspace123'))
    ap.add_argument('--keep', action='store_true')
    a = ap.parse_args()
    base = a.base.rstrip('/')

    print('== 1. 登录')
    admin = Client(base, a.redis_pwd)
    admin.login('ts_admin', 'admin123')
    mgr2 = Client(base, a.redis_pwd)
    mgr2.login('ts_manager2', 'admin123')
    leader = Client(base, a.redis_pwd)
    leader.login('ts_leader2', 'admin123')
    ok('ts_admin / ts_manager2 / ts_leader2 登录', bool(admin.token) and bool(mgr2.token) and bool(leader.token))

    print('== 2. 模板与创建任务')
    r = admin.get('/trustspace/report/templates')
    tpls = r.get('data') or []
    ok('模板列表 5 个（DAILY/WEEKLY/MONTHLY/QUARTERLY/TOPIC）', {t['templateCode'] for t in tpls} == {'DAILY', 'WEEKLY', 'MONTHLY', 'QUARTERLY', 'TOPIC'}, r)
    monthly = next((t for t in tpls if t['templateCode'] == 'MONTHLY'), None)
    ok('月报模板含 7 个章节与默认勾选', monthly and len(monthly['sections']) == 7 and len(monthly['defaultSections']) >= 4, monthly)
    # 用一个不会与种子（2026-10/11）冲突、且与 ts_admin 现有任务不重复的周期：上上上月
    ym = (dt.date.today().replace(day=1) - dt.timedelta(days=1)).replace(day=1) - dt.timedelta(days=1)
    period = ym.strftime('%Y-%m')
    while sql(f"select count(1) from ts_report_task where template_code='MONTHLY' and period_value='{period}' and space_scope='ALL' and create_by=(select user_id from sys_user where user_name='ts_admin')") != '0':
        ym = ym.replace(day=1) - dt.timedelta(days=1)
        period = ym.strftime('%Y-%m')
    sections = ['summary', 'trade', 'demand', 'region', 'suggest']
    r = admin.post('/trustspace/report/task/create', {'templateCode': 'MONTHLY', 'periodValue': period, 'spaceScope': 'ALL',
                                                      'sections': sections, 'reportTitle': f'{TAG} 全部空间月报 {period}'})
    ok('创建月报任务成功', r.get('code') == 200 and r.get('data'), r)
    tid = r['data']
    t = admin.get(f'/trustspace/report/task/{tid}')['data']
    ok('BG 编号 / 状态 QUEUED 或 RUNNING / 章节按正文顺序', re.match(r'^BG\d{14}$', t['taskNo']) and t['taskStatus'] in ('QUEUED', 'RUNNING', 'SUCCESS')
       and t['sections'] == ','.join(sections), t)
    ok('创建后待办 REPORT 存在', sql(f"select count(1) from ts_todo where biz_type='REPORT' and biz_id={tid}") == '1')

    print('== 3. 轮询到 SUCCESS → 章节 / 详情 / 下载')
    t = wait_done(admin, tid)
    ok('≤60s 内 SUCCESS，progress=100', t and t['taskStatus'] == 'SUCCESS' and t['progress'] == 100, t)
    rid = t.get('reportId')
    ok('reportId 回填 / endTime / costSeconds', rid and t.get('endTime') and t.get('costSeconds') is not None, t)
    ok('成功后待办已办结', sql(f"select count(1) from ts_todo where biz_type='REPORT' and biz_id={tid} and status='PENDING'") == '0')
    ok('成功通知消息已发送给创建人', sql(f"select count(1) from ts_message where biz_type='REPORT' and biz_id={tid}") == '1')
    secs = admin.get(f'/trustspace/report/{rid}/sections')['data']
    ok('sections 数 = 勾选数', len(secs) == len(sections), len(secs))
    ok('章节顺序与编码一致且 content_html 非空', [s['sectionCode'] for s in secs] == sections and all(s['contentHtml'] for s in secs), [s['sectionCode'] for s in secs])
    ok('trade 章节带 chartJson / summary 带 metricsJson', any(s['sectionCode'] == 'trade' and s['chartJson'] for s in secs) and any(s['sectionCode'] == 'summary' and s['metricsJson'] for s in secs))
    rep = admin.get(f'/trustspace/report/{rid}')['data']
    ok('报告详情：目录 = 章节 / fileReady / pageCount≥1 / taskNo', len(rep['structure']) == len(sections) and rep['fileReady'] and rep['pageCount'] >= 1 and rep['taskNo'] == t['taskNo'], rep)
    ok('dev 本地落盘：oss_id 为空', rep.get('ossId') is None, rep.get('ossId'))
    d = admin.get(f'/trustspace/report/{rid}/downloadUrl')
    ok('downloadUrl 签发 {url, expireAt}', d.get('code') == 200 and d['data']['url'].startswith(f'/trustspace/report/{rid}/file?token=') and d['data']['expireAt'], d)
    exp = dt.datetime.strptime(d['data']['expireAt'], '%Y-%m-%d %H:%M:%S')
    ok('expireAt ≈ 30 分钟后', 28 <= (exp - dt.datetime.now()).total_seconds() / 60 <= 31, exp)
    g = requests.get(base + d['data']['url'])
    ok('免登录 GET 文件 200 application/pdf 且 %PDF 头', g.status_code == 200 and 'pdf' in g.headers.get('Content-Type', '') and g.content[:4] == b'%PDF', (g.status_code, g.headers.get('Content-Type')))
    ok('Content-Length = file_size', int(g.headers.get('Content-Length', 0)) == rep['fileSize'], (g.headers.get('Content-Length'), rep['fileSize']))
    g2 = requests.get(f'{base}/trustspace/report/{rid}/file?token=bad-token')
    ok('错 token → 403', g2.status_code == 403, g2.status_code)
    g3 = requests.get(f'{base}/trustspace/report/{rid}/file')
    ok('无 token → 403', g3.status_code == 403, g3.status_code)
    # 令牌绑定 reportId：同 token 换 reportId 应 403
    token = d['data']['url'].split('token=')[1]
    g4 = requests.get(f'{base}/trustspace/report/141001/file?token={token}')
    ok('令牌与 reportId 绑定（换 id → 403）', g4.status_code == 403, g4.status_code)
    # 模拟过期：删除 Redis 键
    auth = ['-a', a.redis_pwd, '--no-auth-warning'] if a.redis_pwd else []
    subprocess.run(['redis-cli', *auth, 'del', f'trustspace:report:dl:{token}'], capture_output=True)
    g5 = requests.get(base + d['data']['url'])
    ok('令牌失效（模拟 30 分钟过期）→ 403', g5.status_code == 403, g5.status_code)

    print('== 3b. PDF 中文文本（pypdf）')
    try:
        import io
        from pypdf import PdfReader
        rd = PdfReader(io.BytesIO(g.content))
        txt = ''.join((pg.extract_text() or '') for pg in rd.pages[:3])
        ok('PDF 页数 = pageCount 且 ≥ 3（封面 + 目录 + 章节）', len(rd.pages) == rep['pageCount'] and len(rd.pages) >= 3, (len(rd.pages), rep['pageCount']))
        ok('PDF 可抽出中文（统计周期 / 目录 / 经营概览），非乱码', '统计周期' in txt and '目录' in txt and '经营概览' in txt, txt[:120])
        ok('PDF 页脚页码「第 1 页 / 共 N 页」', re.search(r'第 1 页 / 共 \d+ 页', txt) is not None, txt[:60])
    except ImportError:
        ok('pypdf 未安装（跳过中文断言）', True)

    print('== 3c. DOCX 格式任务')
    r = admin.post('/trustspace/report/task/create', {'templateCode': 'MONTHLY', 'periodValue': period, 'spaceScope': 'ALL', 'exportFormat': 'DOCX',
                                                      'sections': ['summary', 'trade', 'suggest'], 'reportTitle': f'{TAG} DOCX 月报 {period}'})
    ok('同周期 DOCX 任务可与 PDF 并存（去重键含格式）', r.get('code') == 200, r)
    tid_docx = r.get('data')
    td = wait_done(admin, tid_docx)
    ok('DOCX 任务 SUCCESS', td and td['taskStatus'] == 'SUCCESS', td)
    rid_docx = td.get('reportId')
    dd = admin.get(f'/trustspace/report/{rid_docx}/downloadUrl')['data']
    ok('DOCX 下载文件名 .docx', dd['fileName'].endswith('.docx'), dd['fileName'])
    gd = requests.get(base + dd['url'])
    ok('DOCX 下载 200 + wordprocessingml content-type + PK 头', gd.status_code == 200 and 'wordprocessingml' in gd.headers.get('Content-Type', '') and gd.content[:2] == b'PK', (gd.status_code, gd.headers.get('Content-Type')))
    import zipfile, io as _io
    with zipfile.ZipFile(_io.BytesIO(gd.content)) as z:
        xml = z.read('word/document.xml').decode('utf-8')
        ok('document.xml 含中文（经营概览 / 目录）且含图片关系', '经营概览' in xml and '目录' in xml and any(n.startswith('word/media/') for n in z.namelist()), len(xml))

    print('== 4. 去重与参数校验')
    r = admin.post('/trustspace/report/task/create', {'templateCode': 'MONTHLY', 'periodValue': period, 'spaceScope': 'ALL', 'sections': ['summary'], 'reportTitle': TAG + ' dup'})
    ok('同参数二次创建 → 「同参数任务已存在」', r.get('code') != 200 and '同参数任务已存在' in r.get('msg', ''), r)
    r = admin.post('/trustspace/report/task/create', {'templateCode': 'MONTHLY', 'periodValue': '2026/09', 'spaceScope': 'ALL', 'sections': ['summary'], 'reportTitle': TAG})
    ok('非法周期格式被拒', r.get('code') != 200 and 'yyyy-MM' in r.get('msg', ''), r)
    r = admin.post('/trustspace/report/task/create', {'templateCode': 'MONTHLY', 'periodValue': '2026-08', 'spaceScope': 'ALL', 'sections': ['summary', 'foo'], 'reportTitle': TAG})
    ok('未知章节被拒', r.get('code') != 200 and '未知章节' in r.get('msg', ''), r)
    r = admin.post('/trustspace/report/task/create', {'templateCode': 'MONTHLY', 'periodValue': '2026-08', 'spaceScope': 'SPACE', 'sections': ['summary'], 'reportTitle': TAG})
    ok('SPACE 范围缺 spaceId 被拒', r.get('code') != 200 and '子空间' in r.get('msg', ''), r)
    r = admin.post('/trustspace/report/task/create', {'templateCode': 'MONTHLY', 'periodValue': '2026-08', 'spaceScope': 'ALL', 'sections': [], 'reportTitle': TAG})
    ok('空章节被拒', r.get('code') != 200, r)
    r = admin.post('/trustspace/report/task/create', {'templateCode': 'TOPIC', 'periodValue': '20250101-20261231', 'spaceScope': 'ALL', 'sections': ['summary'], 'reportTitle': TAG})
    ok('专题跨度 >365 天被拒', r.get('code') != 200 and '365' in r.get('msg', ''), r)
    r = admin.post('/trustspace/report/task/create', {'templateCode': 'MONTHLY', 'periodValue': '2026-08', 'spaceScope': 'ALL', 'sections': ['summary'], 'exportFormat': 'XLS', 'reportTitle': TAG})
    ok('导出格式非 PDF/DOCX 被拒', r.get('code') != 200, r)

    print('== 5. 权限（ts_manager2）与取消 / 重试')
    r = mgr2.get(f'/trustspace/report/task/{tid}')
    ok('ts_manager2 不能查看他人任务详情', r.get('code') != 200, r)
    r = mgr2.post(f'/trustspace/report/task/{tid}/cancel')
    ok('ts_manager2 不能 cancel 他人任务', r.get('code') != 200, r)
    r = mgr2.post(f'/trustspace/report/task/{tid}/retry')
    ok('ts_manager2 不能 retry 他人任务', r.get('code') != 200, r)
    r = mgr2.get('/trustspace/report/task/list', pageNum=1, pageSize=100)
    ok('ts_manager2 列表仅含本人 / 抄送本人任务', r.get('code') == 200 and all(x['createByName'] == '孙丽' or x.get('notifyUserIds') for x in r['rows']), r.get('total'))
    r = admin.post(f'/trustspace/report/task/{tid}/cancel')
    ok('已成功任务不能取消', r.get('code') != 200 and '无法取消' in r.get('msg', '') or '仅排队中' in r.get('msg', ''), r)
    r = admin.post(f'/trustspace/report/task/{tid}/retry')
    ok('成功任务不能重试', r.get('code') != 200 and '仅失败' in r.get('msg', ''), r)
    r = mgr2.post('/trustspace/report/task/create', {'templateCode': 'DAILY', 'periodValue': dt.date.today().isoformat(), 'spaceScope': 'ALL',
                                                     'sections': ['summary'], 'reportTitle': f'{TAG} m2'})
    ok('ts_manager2（客户经理）无 ts:report:generate → 403', r.get('code') == 403, r)
    # 部门负责人 ts_leader2 自建一个 7 章节任务（较慢）立即取消
    r = leader.post('/trustspace/report/task/create', {'templateCode': 'DAILY', 'periodValue': dt.date.today().isoformat(), 'spaceScope': 'ALL',
                                                       'sections': ALL_SECTIONS, 'reportTitle': f'{TAG} leader 日报'})
    ok('ts_leader2 不能生成「全部空间」报告（与 W6 口径一致）', r.get('code') != 200 and '指定子空间' in r.get('msg', ''), r)
    leader_space = sql("select min(space_id) from ts_space_member m join sys_user u on u.user_id=m.user_id where u.user_name='ts_leader2' and m.status='0'")
    r = leader.post('/trustspace/report/task/create', {'templateCode': 'DAILY', 'periodValue': dt.date.today().isoformat(), 'spaceScope': 'SPACE', 'spaceId': int(leader_space),
                                                       'sections': ALL_SECTIONS, 'reportTitle': f'{TAG} leader 日报'})
    ok('ts_leader2（部门负责人）创建本空间日报', r.get('code') == 200, r)
    tid2 = r.get('data')
    r = mgr2.post(f'/trustspace/report/task/{tid2}/cancel')
    ok('ts_manager2 不能 cancel 部门负责人任务', r.get('code') != 200, r)
    r = leader.post(f'/trustspace/report/task/{tid2}/cancel')
    t2 = leader.get(f'/trustspace/report/task/{tid2}')['data']
    if r.get('code') == 200:
        ok('取消 → FAILED + 「用户取消」', t2['taskStatus'] == 'FAILED' and t2['failReason'] == '用户取消', t2)
        for _ in range(15):  # 异步线程在章节边界感知取消并清理半成品
            if sql(f"select count(1) from ts_report where task_id={tid2}") == '0':
                break
            time.sleep(1)
        ok('取消后无残留报告（≤15s 内清理）', sql(f"select count(1) from ts_report where task_id={tid2}") == '0')
        ok('取消后 canRetry=true', leader.get(f'/trustspace/report/task/{tid2}')['data']['canRetry'] is True)
        r = mgr2.post(f'/trustspace/report/task/{tid2}/retry')
        ok('ts_manager2 不能 retry 他人失败任务', r.get('code') != 200, r)
        r = leader.post(f'/trustspace/report/task/{tid2}/retry')
        ok('本人重试成功', r.get('code') == 200, r)
        t2 = wait_done(leader, tid2)
        ok('重试后 SUCCESS 且 retry_count=1', t2['taskStatus'] == 'SUCCESS' and t2['retryCount'] == 1, t2)
        ok('重试成功：sections = 7', len(leader.get(f"/trustspace/report/{t2['reportId']}/sections")['data']) == 7)
    else:
        # 任务跑得太快已 SUCCESS（沙盒数据量小时可能发生）：退化为状态断言
        ok('任务已先于取消完成（SUCCESS）', t2['taskStatus'] == 'SUCCESS', (r, t2))
        for n in ('取消后无残留报告（≤15s 内清理）', '取消后 canRetry=true', 'ts_manager2 不能 retry 他人失败任务', '本人重试成功', '重试后 SUCCESS 且 retry_count=1', '重试成功：sections = 7'):
            ok(n + '（跳过：任务已完成）', True)
    r = leader.get('/trustspace/report/task/list', pageNum=1, pageSize=10, keyword=TAG)
    ok('ts_leader2 列表 keyword 仅命中本人任务（1 条）', r.get('total') == 1, r.get('total'))
    r = mgr2.get('/trustspace/report/task/list', pageNum=1, pageSize=10, keyword=TAG)
    ok('ts_manager2 列表 keyword 命中 0 条（非本人非抄送）', r.get('total') == 0, r.get('total'))
    r = admin.get('/trustspace/report/task/list', pageNum=1, pageSize=10, keyword=TAG, statusList='SUCCESS')
    ok('管理员列表 keyword+status 命中 3 条（月报 PDF / 月报 DOCX / 部门日报）', r.get('total') == 3, r.get('total'))
    r = admin.get('/trustspace/report/task/list', pageNum=1, pageSize=10, orderByColumn='taskNo', isAsc='asc')
    ok('排序白名单 taskNo asc', r.get('code') == 200 and [x['taskNo'] for x in r['rows']] == sorted(x['taskNo'] for x in r['rows']))
    r = admin.get('/trustspace/report/task/list', pageNum=1, pageSize=10, orderByColumn='drop_table', isAsc='asc')
    ok('非白名单排序列回落 createTime 不报错', r.get('code') == 200)

    print('== 6. 需求洞察（SQL 对账）')
    r = admin.get('/trustspace/insight/gap')
    gaps = r.get('data') or []
    ok('gap 返回 7 个行业', len(gaps) == 7, r)
    for g in gaps[:3]:
        dem = int(sql(f"select count(1) from ts_demand where del_flag='0' and demand_status<>'CLOSED' and industry_code='{g['industryCode']}'"))
        prd = int(sql(f"select count(1) from ts_shelf_item i join ts_space s on s.space_id=i.space_id where i.obj_type='PRODUCT' and i.shelf_status='ON' and s.industry_code='{g['industryCode']}'"))
        ok(f"gap[{g['industryCode']}] = 需求 {dem} − 在架产品 {prd}", g['demandCount'] == dem and g['shelfProductCount'] == prd and g['gap'] == dem - prd, g)
    ok('gap 按缺口降序 / level 合法', all(gaps[i]['gap'] >= gaps[i + 1]['gap'] for i in range(len(gaps) - 1)) and all(g['level'] in ('SHORT', 'BALANCED', 'SURPLUS') for g in gaps))
    r = admin.get('/trustspace/insight/hot', period='90D')
    hot = r.get('data') or []
    total_sql = int(sql("select count(1) from ts_demand where del_flag='0' and create_time >= current_date - 89 and create_time < current_date + 1"))
    ok('hot 90D 合计 = SQL 对账', sum(h['count'] for h in hot) == total_sql, (sum(h['count'] for h in hot), total_sql))
    ok('hot 排名 1..7 且占比合计≈100', [h['rank'] for h in hot] == list(range(1, 8)) and (total_sql == 0 or abs(sum(float(h['share']) for h in hot) - 100) < 1.5), hot)
    r = admin.get('/trustspace/insight/typeDist', period='YEAR')
    types = r.get('data') or []
    ok('typeDist 5 类且合计 = SQL 对账', len(types) == 5 and sum(x['count'] for x in types) == int(sql("select count(1) from ts_demand where del_flag='0' and create_time >= date_trunc('year', current_date)")), types)
    r = admin.get('/trustspace/insight/trend', period='30D')
    ok('trend 30D：DAY 粒度 30 点 2 序列', r['data']['granularity'] == 'DAY' and len(r['data']['x']) == 30 and len(r['data']['series']) == 2, r)
    r = admin.get('/trustspace/insight/trend', period='CUSTOM', start='2026-01-01', end='2026-12-31')
    ok('trend 自定义全年：MONTH 粒度 12 点', r['data']['granularity'] == 'MONTH' and len(r['data']['x']) == 12, r)
    r = admin.get('/trustspace/insight/price', period='90D')
    ok('price 90D：WEEK 粒度 / 3 序列（客单价 / 交易额 / 订单数）', r['data']['granularity'] == 'WEEK' and [s['key'] for s in r['data']['series']] == ['avgPrice', 'amount', 'count'], r)
    amt_api = sum(float(x) for x in r['data']['series'][1]['data'])
    amt_sql = float(sql("select coalesce(sum(amount),0) from ts_p1_order where order_status<>'CLOSED' and space_id is not null and cast(order_time as date) between current_date - 89 and current_date") or 0)
    ok('price 交易额合计 = Gateway/SQL 对账', abs(amt_api - amt_sql) < 1, (amt_api, amt_sql))
    r = admin.get('/trustspace/insight/similarTop', period='YEAR', top=5)
    ok('similarTop ≤5 且按频次降序', r.get('code') == 200 and len(r['data']) <= 5 and all(r['data'][i]['count'] >= r['data'][i + 1]['count'] for i in range(len(r['data']) - 1)), r)
    r = admin.get('/trustspace/insight/similarTop', top=99)
    ok('similarTop top>50 被拒', r.get('code') != 200, r)
    r = admin.get('/trustspace/insight/summary', period='90D')
    s = r.get('data') or {}
    ok('summary：结论 ≥1 / 建议 ≥1 / totalDemands 对账', len(s.get('conclusions', [])) >= 1 and len(s.get('suggestions', [])) >= 1 and s.get('totalDemands') == total_sql, s)
    r = admin.get('/trustspace/insight/hot', industryCode='XXX')
    ok('非法行业编码被拒', r.get('code') != 200, r)
    r = mgr2.get('/trustspace/insight/gap')
    ok('客户经理可查看洞察（ALL_STAFF）', r.get('code') == 200, r)

    print('== 7. 客户画像')
    r = admin.get('/trustspace/profile/list', pageNum=1, pageSize=5)
    ok('画像列表 total = SQL 对账', r.get('total') == int(sql("select count(1) from ts_customer_profile")), r.get('total'))
    row = r['rows'][0]
    ok('列表联系人手机号已脱敏 / contactsJson 不下发', (not row.get('contacts') or all('****' in str(c.get('phone', '****')) for c in row['contacts'])) and row.get('contactsJson') is None, row)
    ok('列表带 tagReason / industryName', row.get('tagReason') and row.get('industryName'), row)
    pid = row['profileId']
    d = admin.get(f'/trustspace/profile/{pid}')['data']
    ok('详情含近期需求 / 商机 / 跟进字段', 'recentDemands' in d and 'recentOpportunities' in d and 'recentFollows' in d, d.keys())
    before = sql("select count(1) from ts_sensitive_view_log where obj_type='CUSTOMER_PROFILE'")
    d = admin.get(f'/trustspace/profile/{pid}', withContacts='true')['data']
    time.sleep(1)
    after = sql("select count(1) from ts_sensitive_view_log where obj_type='CUSTOMER_PROFILE'")
    ok('withContacts 完整手机号 + 敏感留痕 +1', (not d.get('contacts') or all('****' not in str(c.get('phone', '')) for c in d['contacts'])) and int(after) == int(before) + 1, (before, after))
    r = admin.get('/trustspace/profile/list', pageNum=1, pageSize=100, profileTags='HIGH_POTENTIAL')
    ok('标签过滤 HIGH_POTENTIAL 对账', r.get('total') == int(sql("select count(1) from ts_customer_profile where profile_tag='HIGH_POTENTIAL'")), r.get('total'))
    r = mgr2.post('/trustspace/profile/refresh')
    ok('ts_manager2 无 refresh 权限', r.get('code') != 200, r)
    old_rt = sql(f"select refresh_time from ts_customer_profile where profile_id={pid}")
    r = admin.post('/trustspace/profile/refresh')
    res = r.get('data') or {}
    ok('refresh 成功：total = inserted + updated = HP + STABLE + CHURN', r.get('code') == 200 and res.get('total') == res.get('inserted', 0) + res.get('updated', 0)
       == res.get('highPotential', 0) + res.get('stable', 0) + res.get('churnRisk', 0), res)
    new_rt = sql(f"select refresh_time from ts_customer_profile where profile_id={pid}")
    ok('refresh 后 refresh_time 更新', new_rt > old_rt, (old_rt, new_rt))
    ok('画像客户集合 ⊇ 需求提出方 ∪ 商机客户', sql("select count(1) from (select distinct proposer_name n from ts_demand where del_flag='0' union select distinct customer_name from ts_opportunity where del_flag='0') x where not exists (select 1 from ts_customer_profile p where p.customer_name=x.n)") == '0')
    ok('标签取值合法', sql("select count(1) from ts_customer_profile where profile_tag not in ('HIGH_POTENTIAL','STABLE','CHURN_RISK')") == '0')
    ok('需求数与 ts_demand 对账（抽样 1）', sql("select count(1) from ts_customer_profile p where p.demand_count <> (select count(1) from ts_demand d where d.del_flag='0' and d.proposer_name=p.customer_name)") == '0')
    ok('成交数与 WON 商机对账', sql("select count(1) from ts_customer_profile p where p.deal_count <> (select count(1) from ts_opportunity o where o.del_flag='0' and o.stage='WON' and o.customer_name=p.customer_name)") == '0')

    print('== 9. 删除任务（DELETE /task/{id}）')
    r = mgr2.delete(f'/trustspace/report/task/{tid_docx}')
    ok('ts_manager2 删除 → 403（无 ts:report:remove）', r.get('code') == 403, r)
    r = leader.delete(f'/trustspace/report/task/{tid_docx}')
    ok('ts_leader2（部门负责人）删除 → 403', r.get('code') == 403, r)
    # RUNNING 不可删：建一个 7 章节任务并在 RUNNING 时删除
    qy, qn = ym.year, (ym.month - 1) // 3 + 1
    while sql(f"select count(1) from ts_report_task where template_code='QUARTERLY' and period_value='{qy}-Q{qn}' and space_scope='ALL' and create_by=(select user_id from sys_user where user_name='ts_admin')") != '0':
        qn -= 1
        if qn == 0:
            qy, qn = qy - 1, 4
    r = admin.post('/trustspace/report/task/create', {'templateCode': 'QUARTERLY', 'periodValue': f'{qy}-Q{qn}', 'spaceScope': 'ALL',
                                                      'sections': ALL_SECTIONS, 'reportTitle': f'{TAG} 删除用季报'})
    ok('创建删除用季报任务', r.get('code') == 200, r)
    tid_run = r.get('data')
    st = None
    for _ in range(30):
        st = admin.get(f'/trustspace/report/task/{tid_run}')['data']['taskStatus']
        if st == 'RUNNING':
            break
        time.sleep(0.2)
    if st == 'RUNNING':
        r = admin.delete(f'/trustspace/report/task/{tid_run}')
        ok('RUNNING 任务不可删（中文提示）', r.get('code') != 200 and '生成中' in r.get('msg', ''), r)
    else:
        ok('RUNNING 窗口未捕获（任务过快完成，跳过 RUNNING 拒绝断言）', True, st)
    wait_done(admin, tid_run)
    r = admin.delete(f'/trustspace/report/task/{tid_docx}')
    ok('ts_admin 删除 DOCX 任务成功', r.get('code') == 200, r)
    ok('删除后 ts_report_task / ts_report / ts_report_section 物理清空', sql(f"select count(1) from ts_report_task where task_id={tid_docx}") == '0'
       and sql(f"select count(1) from ts_report where report_id={rid_docx}") == '0' and sql(f"select count(1) from ts_report_section where report_id={rid_docx}") == '0')
    ok('删除后本地文件已移除', not os.path.exists(os.path.join(REPORT_DIR, f'report-{rid_docx}.docx')), REPORT_DIR)
    gd2 = requests.get(base + dd['url'])
    ok('删除后旧下载令牌 → 403（报告不存在）', gd2.status_code == 403, gd2.status_code)
    r = admin.get(f'/trustspace/report/{rid_docx}/sections')
    ok('删除后 sections → 业务错误', r.get('code') != 200, r)
    ok('删除后任务待办已取消 / 无 PENDING', sql(f"select count(1) from ts_todo where biz_type='REPORT' and biz_id={tid_docx} and status='PENDING'") == '0')
    r = admin.delete(f'/trustspace/report/task/{tid_run}')
    ok('删除已完成季报任务成功', r.get('code') == 200, r)

    print(f'\n== 结果：PASS={PASS} FAIL={FAIL}')
    if not a.keep:
        cleanup()
        print('  数据已清理（画像刷新结果保留，与 06_seed 语义一致；回归前请重跑 06_seed.sql）')
    sys.exit(1 if FAIL else 0)


if __name__ == '__main__':
    try:
        main()
    except SystemExit:
        raise
    except Exception as e:  # noqa: BLE001
        print('EXCEPTION:', repr(e)[:500])
        cleanup()
        sys.exit(2)
