#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
山西（太原）可信数据空间 · 二期 — W3 生态管理 后端冒烟（P14/P15 入驻与资质审核 · P16/P18 伙伴档案 · P19 消息中心）

用途：
  复用 smoke_space_flow.Client（RSA/AES 加密登录 + Redis 读验证码），不依赖前端验证 W3 第 1 轮后端：
    1. 入驻申请队列：种子计数（PENDING 8）、渠道 / 状态过滤、客户经理数据权限、详情脱敏
    2. 代填链路：ts_manager1 保存待提交 → 提交 → 待办生成 → ts_admin 审核通过 → ts_partner HB-FIN-xxxxx + 资质回填 +
       绑定账号授角色 + 待办办结 + 站内消息（AUDIT_RESULT）
    3. 负向：代填渠道校验 / 缺营业执照 / 提交人自审 / 驳回意见必填 / 重复入驻 / 非审核员访问他人申请
    4. 伙伴档案：列表手机号掩码 138****xxxx、查看完整写 ts_sensitive_view_log、编辑、分级流水、合作状态、评级录入、导出
    5. 消息中心：unreadCount / list / read / readAll / publish（ROLE → 目标角色未读 +1）

依赖：python3 + cryptography + requests；psql（校验留痕表）。
用法：python3 smoke_w3_eco.py [--base http://localhost:8080] [--redis-pwd trustspace123]
注意：脚本会新增入驻申请 / 伙伴 / 消息，如需还原执行 06_seed.sql。

版本：v2.0.0-m1   创建：AI研发(W3)   日期：2026-12-11
"""
import argparse
import os
import random
import string
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from smoke_space_flow import Client  # noqa: E402

PASS = 0
FAIL = 0


def ok(name, cond, detail=''):
    global PASS, FAIL
    if cond:
        PASS += 1
        print(f'  [PASS] {name}')
    else:
        FAIL += 1
        print(f'  [FAIL] {name}  {detail}')


def psql(sql):
    env = dict(os.environ, PGPASSWORD=os.environ.get('TS_DB_PASSWORD', 'trustspace123'))
    r = subprocess.run(['psql', '-h', os.environ.get('TS_DB_HOST', 'localhost'), '-U', os.environ.get('TS_DB_USER', 'trustspace'),
                        '-d', os.environ.get('TS_DB_NAME', 'trustspace'), '-tAc', sql], capture_output=True, text=True, env=env)
    return r.stdout.strip()


def rand_credit():
    return '91140' + ''.join(random.choices('0123456789ABCDEFGHJKLMNPQRTUWXY', k=13))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default=os.environ.get('TS_BASE', 'http://localhost:8080'))
    ap.add_argument('--redis-pwd', default=os.environ.get('TS_REDIS_PASSWORD', 'trustspace123'))
    a = ap.parse_args()
    suffix = ''.join(random.choices(string.ascii_uppercase, k=4))
    FIN = {'X-Space-Id': '1001'}

    print('== 1. 登录')
    admin = Client(a.base, a.redis_pwd); admin.login('ts_admin', 'admin123'); admin.s.headers.update(FIN)
    mgr = Client(a.base, a.redis_pwd); mgr.login('ts_manager1', 'admin123'); mgr.s.headers.update(FIN)
    mgr3 = Client(a.base, a.redis_pwd); mgr3.login('ts_manager3', 'admin123'); mgr3.s.headers.update(FIN)
    seller = Client(a.base, a.redis_pwd); seller.login('ts_seller', 'admin123'); seller.s.headers.update(FIN)
    ok('四账号登录', all([admin.token, mgr.token, mgr3.token, seller.token]))

    print('== 2. 入驻申请队列（P14）')
    r = admin.get('/trustspace/partner/apply/list', pageNum=1, pageSize=10, spaceId=0) if False else None
    all_ = Client(a.base, a.redis_pwd); all_.login('ts_admin', 'admin123')  # 无 X-Space-Id → 全空间
    r = all_.get('/trustspace/partner/apply/list', pageNum=1, pageSize=10)
    ok('全空间申请 ≥45 条（种子 45 + 冒烟遗留）', r.get('code') == 200 and r.get('total', 0) >= 45, str(r)[:200])
    r = all_.get('/trustspace/partner/apply/list', pageNum=1, pageSize=10, auditStatusList='PENDING')
    ok('待审核 ≥8 条', r.get('total', 0) >= 8, str(r)[:200])
    ok('默认排序待审核优先', all(x['auditStatus'] == 'PENDING' for x in (r.get('rows') or [])[:8]))
    r = admin.get('/trustspace/partner/apply/list', pageNum=1, pageSize=10)
    ok('X-Space-Id=1001 仅 FIN 空间', r.get('code') == 200 and all(x['spaceId'] == 1001 for x in r.get('rows') or []), str(r)[:200])
    fin_total = r.get('total')
    r = all_.get('/trustspace/partner/apply/list', pageNum=1, pageSize=10, joinChannels='INVEST,REFERRAL')
    ok('渠道过滤 INVEST,REFERRAL', r.get('code') == 200 and all(x['joinChannel'] in ('INVEST', 'REFERRAL') for x in r.get('rows') or []))
    row = (all_.get('/trustspace/partner/apply/list', pageNum=1, pageSize=1, auditStatusList='APPROVED').get('rows') or [{}])[0]
    ok('列表手机号掩码', '****' in (row.get('contactPhone') or ''), row.get('contactPhone'))
    ok('列表信用代码掩码', '********' in (row.get('creditCode') or ''), row.get('creditCode'))
    ok('列表含资质数 qualCount', (row.get('qualCount') or 0) >= 1, str(row.get('qualCount')))
    r = mgr3.get('/trustspace/partner/apply/list', pageNum=1, pageSize=10)
    ok('客户经理仅看本人代填', r.get('code') == 200 and r.get('total', 99) < fin_total, str(r)[:200])
    r = seller.get('/trustspace/partner/apply/list', pageNum=1, pageSize=10)
    ok('卖方无入驻审核权限（应 403/失败）', r.get('code') != 200, str(r)[:120])
    d = admin.get(f"/trustspace/partner/apply/{row['applyId']}")
    ok('详情含资质 / 流转日志字段', d.get('code') == 200 and 'qualifications' in d['data'] and 'logs' in d['data'], str(d)[:200])
    q = admin.get(f"/trustspace/partner/apply/{row['applyId']}/qualifications")
    ok('资质材料接口', q.get('code') == 200 and len(q.get('data') or []) >= 1, str(q)[:200])
    cnt = psql(f"select count(*) from ts_sensitive_view_log where obj_type='PARTNER_APPLY' and obj_id={row['applyId']} and action='ENTER_PREVIEW'")
    ok('资质预览已留痕 ENTER_PREVIEW', cnt.isdigit() and int(cnt) >= 1, cnt)

    print('== 3. 代填 → 提交 → 审核通过（P15 → P14）')
    credit = rand_credit()
    body = {'subjectName': f'冒烟科技有限公司{suffix}', 'creditCode': credit, 'subjectType': 'DATA_SERVICE', 'applyRole': 'SERVICE_PROVIDER',
            'industryCodes': 'FIN,CUL', 'legalPerson': '冒烟法人', 'contactName': '冒烟联系人', 'contactPhone': '13900001234',
            'contactEmail': f'smoke{suffix.lower()}@test.cn', 'registerAddress': '太原市小店区测试路 1 号', 'registerCapital': 1000,
            'establishDate': '2020-01-01', 'businessScope': '数据服务', 'capabilityDesc': '冒烟能力', 'joinChannel': 'INVEST',
            'joinDesc': '冒烟代填', 'qualifications': [
                {'qualType': 'LICENSE', 'qualName': '营业执照', 'certNo': 'SMK' + suffix, 'issuer': '山西省市场监督管理局', 'validFrom': '2020-01-01', 'validUntil': '2030-01-01', 'ossId': 5003},
                {'qualType': 'CERT', 'qualName': 'ISO27001', 'certNo': 'ISO' + suffix, 'validUntil': '2027-01-10', 'ossId': 5003}]}
    r = mgr.post('/trustspace/partner/apply/submit', dict(body, joinChannel='SELF'))
    ok('代填渠道 SELF 应被拒绝', r.get('code') != 200, str(r)[:160])
    r = mgr.post('/trustspace/partner/apply/submit', dict(body, qualifications=[body['qualifications'][1]]))
    ok('缺营业执照提交应失败', r.get('code') != 200, str(r)[:160])
    r = mgr.post('/trustspace/partner/apply/submit', dict(body, joinChannel='REFERRAL'))
    ok('推荐渠道未选推荐伙伴应失败', r.get('code') != 200, str(r)[:160])
    r = mgr.post('/trustspace/partner/apply/save', {'subjectName': body['subjectName'], 'creditCode': credit, 'joinChannel': 'INVEST'})
    ok('保存缺必填字段应失败（Bean 校验）', r.get('code') != 200, str(r)[:160])
    r = mgr.post('/trustspace/partner/apply/save', dict(body, qualifications=[]))
    ok('保存待提交 UNSUBMITTED（无资质亦可）', r.get('code') == 200 and r.get('data'), str(r)[:200])
    draft_id = r.get('data')
    d = mgr.get(f'/trustspace/partner/apply/{draft_id}')
    ok('待提交状态 & RZ 编号 & canEdit', d['data']['auditStatus'] == 'UNSUBMITTED' and str(d['data']['applyNo']).startswith('RZ') and d['data'].get('canEdit') is True, str(d)[:200])
    r = mgr3.get(f'/trustspace/partner/apply/{draft_id}')
    ok('其他客户经理不可看他人申请', r.get('code') != 200, str(r)[:120])
    r = mgr.post('/trustspace/partner/apply/submit', dict(body, applyId=draft_id))
    ok('提交审核', r.get('code') == 200, str(r)[:300])
    apply_id = r.get('data') or draft_id
    d = mgr.get(f'/trustspace/partner/apply/{apply_id}')
    ok('状态 PENDING，资质 2 条', d['data']['auditStatus'] == 'PENDING' and len(d['data']['qualifications']) == 2, str(d)[:200])
    todo = admin.get('/trustspace/todo/list', endType='SPACE', spaceId=1001, limit=50)
    ok('管理员待办含该申请', any(t.get('bizId') == apply_id or str(t.get('bizId')) == str(apply_id) for t in todo.get('data') or []), str(todo)[:200])
    r = mgr.post('/trustspace/partner/apply/submit', dict(body, applyId=None))
    ok('同主体重复提交应失败', r.get('code') != 200, str(r)[:160])
    r = mgr.post('/trustspace/partner/apply/approve', {'applyId': apply_id})
    ok('客户经理无审核权限', r.get('code') != 200, str(r)[:120])
    r = admin.post('/trustspace/partner/apply/reject', {'applyId': apply_id})
    ok('驳回不填意见应失败', r.get('code') != 200, str(r)[:160])
    unread_before = seller.get('/trustspace/message/unreadCount').get('data', 0)
    r = admin.post('/trustspace/partner/apply/approve', {'applyId': apply_id, 'opinion': '冒烟通过', 'accountUserId': None, 'partnerLevel': 'CORE'})
    ok('管理员审核通过', r.get('code') == 200 and r.get('data'), str(r)[:300])
    partner_id = r.get('data')
    d = admin.get(f'/trustspace/partner/apply/{apply_id}')
    ok('申请 APPROVED 并关联 partnerNo HB-FIN-', d['data']['auditStatus'] == 'APPROVED' and str(d['data'].get('partnerNo', '')).startswith('HB-FIN-'), str(d['data'].get('partnerNo')))
    ok('流转日志 ≥ 3 条', len(d['data'].get('logs') or []) >= 3, str(d['data'].get('logs'))[:200])
    p = admin.get(f'/trustspace/partner/{partner_id}')
    ok('伙伴档案：CORE / ACTIVE / 资质 2 条回填', p.get('code') == 200 and p['data']['partnerLevel'] == 'CORE' and p['data']['coopStatus'] == 'ACTIVE'
       and len(p['data'].get('qualifications') or []) == 2, str(p)[:300])
    ok('伙伴资质到期取最早 2027-01-10 → EXPIRING/VALID 计算', p['data'].get('qualExpireDate', '').startswith('2027-01-10'), str(p['data'].get('qualExpireDate')))
    ok('伙伴档案手机掩码 139****1234', p['data'].get('contactPhone') == '139****1234', p['data'].get('contactPhone'))
    done = psql(f"select status from ts_todo where biz_type='PARTNER_APPLY' and biz_id={apply_id}")
    ok('待办已办结 DONE', done == 'DONE', done)
    msg = psql(f"select count(*) from ts_message where biz_type='PARTNER_APPLY' and biz_id={apply_id} and msg_type='AUDIT_RESULT'")
    ok('已发审核结果消息', msg == '1', msg)
    r = mgr.get('/trustspace/message/list', pageNum=1, pageSize=5, unreadOnly='true')
    ok('代填人收件箱有未读审核结果', r.get('code') == 200 and any(m.get('bizId') == apply_id for m in r.get('rows') or []), str(r)[:200])
    r = admin.post('/trustspace/partner/apply/approve', {'applyId': apply_id, 'opinion': '再审'})
    ok('非 PENDING 不可重复审核', r.get('code') != 200, str(r)[:120])

    print('== 4. 驳回分支 + 绑定账号授角色')
    body2 = dict(body, subjectName=f'冒烟驳回公司{suffix}', creditCode=rand_credit(), contactEmail=f'rj{suffix.lower()}@test.cn')
    aid2 = mgr.post('/trustspace/partner/apply/submit', body2).get('data')
    r = admin.post('/trustspace/partner/apply/reject', {'applyId': aid2, 'opinion': '材料不全'})
    ok('驳回成功', r.get('code') == 200, str(r)[:160])
    d = mgr.get(f'/trustspace/partner/apply/{aid2}')
    ok('REJECTED + rejectReason + canEdit', d['data']['auditStatus'] == 'REJECTED' and d['data']['rejectReason'] == '材料不全' and d['data'].get('canEdit') is True, str(d)[:200])
    r = mgr.post('/trustspace/partner/apply/submit', dict(body2, applyId=aid2))
    ok('驳回后可重新提交', r.get('code') == 200, str(r)[:160])
    # 绑定 ts_portal(1008) 授 SELLER 角色 15 —— 先解绑上一次冒烟遗留，保证脚本可重复运行
    psql("update ts_partner set account_user_id=null where account_user_id=1008 and partner_name like '冒烟绑定公司%'")
    psql("delete from sys_user_role where user_id=1008 and role_id=15")
    body3 = dict(body, subjectName=f'冒烟绑定公司{suffix}', creditCode=rand_credit(), applyRole='SELLER', contactEmail=f'bd{suffix.lower()}@test.cn')
    aid3 = mgr.post('/trustspace/partner/apply/submit', body3).get('data')
    r = admin.post('/trustspace/partner/apply/approve', {'applyId': aid3, 'accountUserId': 1006})
    ok('已绑定账号(ts_seller)再绑应失败', r.get('code') != 200, str(r)[:160])
    r = admin.post('/trustspace/partner/apply/approve', {'applyId': aid3, 'accountUserId': 1008})
    ok('通过并绑定 ts_portal 账号', r.get('code') == 200, str(r)[:200])
    roles = psql("select string_agg(role_id::text, ',' order by role_id) from sys_user_role where user_id=1008")
    ok('ts_portal 已授卖方角色 15', '15' in roles.split(','), roles)
    portal = Client(a.base, a.redis_pwd); portal.login('ts_portal', 'admin123')
    r = portal.get('/trustspace/partner/mine')
    ok('绑定账号 /partner/mine 返回伙伴', r.get('code') == 200 and (r.get('data') or {}).get('partnerId') == r.get('data', {}).get('partnerId') and r.get('data'), str(r)[:200])
    r = mgr.delete(f'/trustspace/partner/apply/{aid3}')
    ok('已通过申请不可删除', r.get('code') != 200, str(r)[:120])

    print('== 5. 伙伴档案（P16）/ 伙伴管理（P18）')
    r = all_.get('/trustspace/partner/list', pageNum=1, pageSize=10)
    ok('全空间伙伴 ≥ 37（35 种子 + 2 新增）', r.get('code') == 200 and r.get('total', 0) >= 37, str(r.get('total')))
    r = admin.get('/trustspace/partner/list', pageNum=1, pageSize=10, keyword='HB-FIN-00001')
    row = (r.get('rows') or [{}])[0]
    ok('编号检索 HB-FIN-00001 金信征信', row.get('partnerName', '').startswith('山西金信'), str(row)[:120])
    ok('列表手机号 138****1006', row.get('contactPhone') == '138****1006', row.get('contactPhone'))
    pid = row.get('partnerId')
    r = admin.get('/trustspace/partner/list', pageNum=1, pageSize=10, partnerLevels='STRATEGIC', coopStatusList='ACTIVE')
    ok('分级 + 状态过滤', r.get('code') == 200 and all(x['partnerLevel'] == 'STRATEGIC' and x['coopStatus'] == 'ACTIVE' for x in r.get('rows') or []))
    r = all_.get('/trustspace/partner/list', pageNum=1, pageSize=10, expiringOnly='true')
    ok('资质预警过滤 expiringOnly', r.get('code') == 200 and all(x['qualStatus'] in ('EXPIRING', 'EXPIRED') for x in r.get('rows') or []), str(r)[:200])
    r = admin.get('/trustspace/partner/list', pageNum=1, pageSize=5, orderByColumn='ratingScore', isAsc='desc')
    rows = r.get('rows') or []
    scores = [float(x['ratingScore']) for x in rows if x.get('ratingScore') is not None]
    ok('排序白名单 ratingScore desc', r.get('code') == 200 and scores == sorted(scores, reverse=True), str(scores))
    before = psql(f"select count(*) from ts_sensitive_view_log where obj_type='PARTNER' and obj_id={pid} and action='VIEW_PLAIN'")
    r = admin.get(f'/trustspace/partner/{pid}/full')
    ok('查看完整联系方式返回明文', r.get('code') == 200 and r['data'].get('contactPhone') == '13801001006', str(r)[:200])
    after = psql(f"select count(*) from ts_sensitive_view_log where obj_type='PARTNER' and obj_id={pid} and action='VIEW_PLAIN'")
    ok('ts_sensitive_view_log 留痕 +1', int(after) == int(before) + 1, f'{before}->{after}')
    r = mgr3.get(f'/trustspace/partner/{pid}/full')
    ok('客户经理无 viewContact 权限', r.get('code') != 200, str(r)[:120])
    r = seller.get('/trustspace/partner/list', pageNum=1, pageSize=10)
    ok('卖方无伙伴列表权限', r.get('code') != 200, str(r)[:120])
    r = seller.get('/trustspace/partner/mine')
    ok('卖方 /mine 绑定金信征信', r.get('code') == 200 and (r.get('data') or {}).get('partnerNo') == 'HB-FIN-00001', str(r)[:160])
    d = admin.get(f'/trustspace/partner/{pid}')
    ok('详情 4 页签字段齐全', all(k in d['data'] for k in ('qualifications', 'coopLogs', 'levelLogs')), str(d)[:200])
    r = admin.put('/trustspace/partner/edit', {'partnerId': pid, 'capabilityTags': '风控模型,API服务,冒烟标签', 'regionCity': '太原市', 'intro': '冒烟编辑'})
    ok('编辑档案', r.get('code') == 200, str(r)[:160])
    r = admin.put('/trustspace/partner/edit', {'partnerId': pid, 'capabilityTags': ','.join(f't{i}' for i in range(11))})
    ok('能力标签 >10 应失败', r.get('code') != 200, str(r)[:120])
    cur = admin.get(f'/trustspace/partner/{pid}')['data']['partnerLevel']
    r = admin.put(f'/trustspace/partner/{pid}/level', {'toLevel': cur, 'reason': '同级'})
    ok('同级调整应失败', r.get('code') != 200, str(r)[:120])
    target = 'CORE' if cur != 'CORE' else 'NORMAL'
    r = admin.put(f'/trustspace/partner/{pid}/level', {'toLevel': target, 'reason': '冒烟调级'})
    ok('分级调整', r.get('code') == 200, str(r)[:160])
    d = admin.get(f'/trustspace/partner/{pid}')
    ok('level_log 新增 & 等级变更', d['data']['partnerLevel'] == target and any(l['toLevel'] == target for l in d['data']['levelLogs']), str(d['data']['levelLogs'])[:200])
    admin.put(f'/trustspace/partner/{pid}/level', {'toLevel': cur, 'reason': '冒烟还原'})
    r = admin.put(f'/trustspace/partner/{partner_id}/status', {'coopStatus': 'PAUSED', 'reason': '冒烟暂停'})
    ok('合作状态 → PAUSED', r.get('code') == 200, str(r)[:160])
    r = admin.get(f'/trustspace/partner/{partner_id}/coop', logType='STATUS')
    ok('合作记录含 STATUS', r.get('code') == 200 and any('PAUSED' == x.get('result') for x in r.get('data') or []), str(r)[:200])
    r = admin.post(f'/trustspace/partner/{partner_id}/coop', {'logType': 'RATING', 'title': '冒烟评级', 'score': 4.5, 'content': '表现良好'})
    ok('录入评级', r.get('code') == 200, str(r)[:160])
    d = admin.get(f'/trustspace/partner/{partner_id}')
    ok('评分回写 4.5', str(d['data'].get('ratingScore')) in ('4.5', '4.50'), str(d['data'].get('ratingScore')))
    r = admin.post(f'/trustspace/partner/{partner_id}/coop', {'logType': 'RATING', 'title': '无分', 'content': 'x'})
    ok('评级缺评分应失败', r.get('code') != 200, str(r)[:120])
    resp = admin.s.post(a.base + '/trustspace/partner/export', headers=admin._h(), params={'partnerLevels': 'STRATEGIC'})
    ok('导出 Excel', resp.status_code == 200 and 'sheet' in resp.headers.get('Content-Type', '') or resp.content[:2] == b'PK', resp.headers.get('Content-Type'))

    print('== 6. 消息中心（P19）')
    r = seller.get('/trustspace/message/unreadCount')
    ok('unreadCount 返回 data:number', r.get('code') == 200 and isinstance(r.get('data'), int), str(r)[:120])
    n0 = r.get('data')
    r = seller.get('/trustspace/message/list', pageNum=1, pageSize=20)
    ok('收件箱列表 readFlag 字段', r.get('code') == 200 and all('readFlag' in m for m in r.get('rows') or []), str(r)[:200])
    r = seller.get('/trustspace/message/list', pageNum=1, pageSize=20, unreadOnly='true')
    ok('仅未读数量 == unreadCount', r.get('total') == n0, f'{r.get("total")} vs {n0}')
    unread = (r.get('rows') or [{}])[0]
    if unread.get('messageId'):
        r = seller.put(f"/trustspace/message/{unread['messageId']}/read")
        ok('标记已读', r.get('code') == 200, str(r)[:120])
        ok('未读数 -1', seller.get('/trustspace/message/unreadCount').get('data') == n0 - 1)
    r = admin.put('/trustspace/message/999999999/read')
    ok('标记不存在/非本人消息应失败', r.get('code') != 200, str(r)[:120])
    r = seller.get('/trustspace/message/list', pageNum=1, pageSize=20, msgTypes='TASK_REMIND')
    ok('类型过滤 TASK_REMIND', r.get('code') == 200 and all(m['msgType'] == 'TASK_REMIND' for m in r.get('rows') or []))
    r = seller.post('/trustspace/message/publish', {'msgType': 'NOTICE', 'title': 'x', 'targetType': 'ALL'})
    ok('卖方无发布权限', r.get('code') != 200, str(r)[:120])
    m_before = mgr.get('/trustspace/message/unreadCount').get('data')
    l_before = Client(a.base, a.redis_pwd); l_before.login('ts_leader', 'admin123')
    lb = l_before.get('/trustspace/message/unreadCount').get('data')
    r = admin.post('/trustspace/message/publish', {'msgType': 'NOTICE', 'title': f'冒烟 ROLE 通知 {suffix}', 'content': '仅客户经理可见', 'targetType': 'ROLE', 'targetIds': ['ts_account_manager']})
    ok('发布 ROLE 通知', r.get('code') == 200 and r.get('data'), str(r)[:160])
    ok('目标角色未读 +1', mgr.get('/trustspace/message/unreadCount').get('data') == m_before + 1)
    ok('非目标角色未读不变', l_before.get('/trustspace/message/unreadCount').get('data') == lb)
    r = admin.get('/trustspace/message/list', pageNum=1, pageSize=5, sentByMe='true')
    ok('我发布的含触达/已读统计', r.get('code') == 200 and (r.get('rows') or [{}])[0].get('targetCount', 0) >= 4, str(r)[:200])
    r = admin.post('/trustspace/message/publish', {'msgType': 'NOTICE', 'title': 'x', 'targetType': 'USER', 'targetIds': []})
    ok('USER 目标为空应失败', r.get('code') != 200, str(r)[:120])
    r = admin.post('/trustspace/message/publish', {'msgType': 'BAD', 'title': 'x', 'targetType': 'ALL'})
    ok('非法消息类型应失败', r.get('code') != 200, str(r)[:120])
    r = admin.post('/trustspace/message/publish', {'msgType': 'NOTICE', 'title': f'冒烟 SPACE 通知 {suffix}', 'targetType': 'SPACE'})
    ok('发布 SPACE 通知（X-Space-Id=1001）', r.get('code') == 200, str(r)[:160])
    r = mgr.put('/trustspace/message/readAll')
    ok('全部已读', r.get('code') == 200 and r.get('data', 0) >= 1, str(r)[:120])
    ok('全部已读后未读 0', mgr.get('/trustspace/message/unreadCount').get('data') == 0)

    print(f'\n== 结果：PASS={PASS} FAIL={FAIL}')
    sys.exit(1 if FAIL else 0)


if __name__ == '__main__':
    main()
