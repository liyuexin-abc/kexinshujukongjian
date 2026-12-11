#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
山西（太原）可信数据空间 · 二期 — 接口冒烟：运营资源库（P08–P13）+ 两端工作台 + 通用待办
版本：v2.0.0-m1  创建：AI研发  日期：2026-12-11

覆盖：
  资源目录分页/分类树/详情(字段/关联产品/申请记录)/排序白名单/便捷申请(校验+成功)/申请列表数据权限/预置上架(生成申请+待办+重复拦截)
  产品目录分页/热度筛选/预置筛选/详情/批量卡片/预置/热度标签
  方案列表(非管理员不见他人草稿)/已发布/详情/新建(校验)/编辑/发布/下架/删除/引用
  空间端工作台(指标/趋势/待办/周期校验/跨空间越权)、生态端工作台(ALL/SELF 范围)、待办 list/count

用法：python3 smoke_reslib_workbench.py [--base http://localhost:8080] [--redis-pwd trustspace123]
依赖：同 smoke_space_flow.py（复用其 Client）
"""
import argparse
import datetime as dt
import os
import random
import string
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from smoke_space_flow import Client  # noqa: E402

PASS = FAIL = 0


def check(name, cond, detail=''):
    global PASS, FAIL
    if cond:
        PASS += 1
        print(f'  [ ok ] {name}')
    else:
        FAIL += 1
        print(f'  [FAIL] {name}  {str(detail)[:300]}')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default=os.environ.get('TS_BASE', 'http://localhost:8080'))
    ap.add_argument('--redis-pwd', default=os.environ.get('TS_REDIS_PASSWORD', 'trustspace123'))
    a = ap.parse_args()
    suffix = ''.join(random.choices(string.ascii_uppercase, k=4))

    admin = Client(a.base, a.redis_pwd); admin.login('ts_admin', 'admin123')
    mgr = Client(a.base, a.redis_pwd); mgr.login('ts_manager1', 'admin123')
    op = Client(a.base, a.redis_pwd); op.login('ts_operator', 'admin123')
    # 纯客户经理（ts_manager1 在黄金样板审批后已被授予 ts_admin，不能用于权限负向断言）
    pure = Client(a.base, a.redis_pwd); pure.login('ts_manager3', 'admin123'); pure.s.headers.update({'X-Space-Id': '1003'})
    # 当前空间：金融 FIN = 1001
    SP = {'X-Space-Id': '1001'}
    for c in (admin, mgr, op):
        c.s.headers.update(SP)

    print('== 1. 数据资源目录')
    r = mgr.get('/trustspace/reslib/resource/list', pageNum=1, pageSize=12)
    check('资源目录分页返回 rows/total', r.get('code') == 200 and r['total'] > 0 and len(r['rows']) <= 12, r)
    row0 = r['rows'][0]
    check('卡片含二期字段 visitCount/spaceShelfStatus', 'visitCount' in row0 and 'spaceShelfStatus' in row0, row0)
    r = mgr.get('/trustspace/reslib/resource/list', pageNum=1, pageSize=5, types='API,FILE')
    check('按资源类型多选过滤', r['code'] == 200 and all(x['resourceType'] in ('API', 'FILE') for x in r['rows']), r)
    r = mgr.get('/trustspace/reslib/resource/list', pageNum=1, pageSize=5, orderBy='visitCount', asc='false')
    vc = [x['visitCount'] for x in r['rows']]
    check('按访问量倒序', vc == sorted(vc, reverse=True), vc)
    r = mgr.get('/trustspace/reslib/resource/list', pageNum=1, pageSize=5, orderBy='drop_table', asc='false')
    check('非白名单排序被忽略不报错', r['code'] == 200, r)
    r = mgr.get('/trustspace/reslib/resource/list', pageNum=1, pageSize=200)
    check('分页上限 100', r['code'] == 200 and len(r['rows']) <= 100, len(r['rows']))
    r = mgr.get('/trustspace/reslib/resource/list', pageNum=1, pageSize=5, onShelfOnly='true')
    check('仅看本空间在架', r['code'] == 200 and all(x['spaceShelfStatus'] == 'ON' for x in r['rows']), r)
    r = mgr.get('/trustspace/reslib/resource/categoryTree')
    check('分类树', r['code'] == 200 and isinstance(r['data'], list) and len(r['data']) > 0, r)
    rid = row0['resourceId']
    r = mgr.get(f'/trustspace/reslib/resource/{rid}')
    d = r.get('data', {})
    check('资源详情含字段清单', r['code'] == 200 and isinstance(d.get('fields'), list) and len(d['fields']) > 0, r)
    check('资源详情联系方式已脱敏', d.get('providerContactMasked') is None or '*' in d['providerContactMasked'], d.get('providerContactMasked'))
    check('资源详情关联产品 ≤6', isinstance(d.get('relatedProducts'), list) and len(d['relatedProducts']) <= 6, d.get('relatedProducts'))
    r = mgr.get(f'/trustspace/reslib/resource/{rid}')
    check('详情访问后 visitCount +1（埋点异步，允许相等）', r['data']['visitCount'] >= d['visitCount'], (d['visitCount'], r['data']['visitCount']))
    r = mgr.get('/trustspace/reslib/resource/999999999')
    check('不存在资源返回业务错误', r['code'] != 200, r)

    print('== 2. 便捷申请')
    today = dt.date.today()
    body = {'resourceId': rid, 'purpose': '冒烟' + suffix + '：用于客户经理风控画像建模验证，核对字段口径', 'periodFrom': str(today),
            'periodTo': str(today + dt.timedelta(days=30)), 'useScope': 'DEPT', 'contactName': '赵强', 'contactPhone': '13800000001', 'needConsult': True}
    r = mgr.post('/trustspace/reslib/resource/apply', dict(body, purpose='太短'))
    check('申请用途 <10 字被拦截', r['code'] != 200, r)
    r = mgr.post('/trustspace/reslib/resource/apply', dict(body, contactPhone='123'))
    check('手机号非 11 位被拦截', r['code'] != 200, r)
    r = mgr.post('/trustspace/reslib/resource/apply', dict(body, periodTo=str(today - dt.timedelta(days=1))))
    check('结束早于开始被拦截', r['code'] != 200, r)
    r = mgr.post('/trustspace/reslib/resource/apply', dict(body, periodTo=str(today + dt.timedelta(days=400))))
    check('期限 >12 个月被拦截', r['code'] != 200, r)
    r = mgr.post('/trustspace/reslib/resource/apply', body)
    check('便捷申请成功返回 ZY 单号', r['code'] == 200 and str(r['data']).startswith('ZY'), r)
    apply_no = r.get('data')
    r = mgr.get('/trustspace/reslib/resource/apply/list', resourceId=rid, pageNum=1, pageSize=10)
    check('本人可见刚提交申请且手机号脱敏', any(x['applyNo'] == apply_no and '*' in x['contactPhone'] for x in r['rows']), r)
    r2 = Client(a.base, a.redis_pwd); r2.login('ts_manager3', 'admin123'); r2.s.headers.update(SP)
    r = r2.get('/trustspace/reslib/resource/apply/list', resourceId=rid, pageNum=1, pageSize=50)
    check('其他客户经理看不到该申请（数据权限）', all(x['applyNo'] != apply_no for x in r['rows']), r)
    r = admin.get('/trustspace/reslib/resource/apply/list', resourceId=rid, pageNum=1, pageSize=50)
    check('管理员可见全部申请', any(x['applyNo'] == apply_no for x in r['rows']), r)
    r = op.get('/trustspace/todo/list', endType='SPACE', limit=50)
    check('操作员收到便捷申请待办', r['code'] == 200 and any(t['bizNo'] == apply_no for t in r['data']), r)

    print('== 3. 预置资源到本空间')
    r = pure.post(f'/trustspace/reslib/resource/{rid}/preset')
    check('纯客户经理无 preset 权限', r['code'] != 200, r)
    # 找一个本空间未上架的资源
    cand = None
    for x in mgr.get('/trustspace/reslib/resource/list', pageNum=1, pageSize=100)['rows']:
        if not x['spaceShelfStatus']:
            cand = x['resourceId']; break
    check('找到未上架资源用于预置', cand is not None)
    before = admin.get('/trustspace/workbench/space')['data']
    pend_before = next(m['value'] for m in before['metrics'] if m['key'] == 'pendingShelf')
    r = admin.post(f'/trustspace/reslib/resource/{cand}/preset', shelfDesc='冒烟预置' + suffix)
    check('管理员预置成功返回 applyId', r['code'] == 200 and r['data'], r)
    r = admin.get(f'/trustspace/reslib/resource/{cand}')
    check('预置后资源在本空间状态 AUDITING', r['data']['spaceShelfStatus'] == 'AUDITING', r['data'].get('spaceShelfStatus'))
    r = admin.post(f'/trustspace/reslib/resource/{cand}/preset')
    check('重复预置被拦截', r['code'] != 200, r)
    after = admin.get('/trustspace/workbench/space')['data']
    pend_after = next(m['value'] for m in after['metrics'] if m['key'] == 'pendingShelf')
    check('工作台待处理上架申请 +1', float(pend_after) == float(pend_before) + 1, (pend_before, pend_after))
    r = admin.s.post(a.base + f'/trustspace/reslib/resource/{cand}/preset', headers=admin._h({'X-Space-Id': '1008'})).json()
    check('停用空间不可预置', r['code'] != 200, r)

    print('== 4. 数据产品目录')
    r = mgr.get('/trustspace/reslib/product/list', pageNum=1, pageSize=12)
    check('产品目录分页', r['code'] == 200 and r['total'] > 0, r)
    p0 = r['rows'][0]
    check('产品卡片含 heatTag/preset/visitCount', all(k in p0 for k in ('heatTag', 'preset', 'visitCount')), p0)
    r = mgr.get('/trustspace/reslib/product/list', pageNum=1, pageSize=50, heatTag='HOT')
    check('热度 HOT 快捷筛选', r['code'] == 200 and len(r['rows']) > 0 and all(x['heatTag'] == 'HOT' for x in r['rows']), r)
    r = mgr.get('/trustspace/reslib/product/list', pageNum=1, pageSize=50, presetOnly='true')
    check('仅预置筛选', r['code'] == 200 and all(x['preset'] for x in r['rows']), r)
    r = mgr.get('/trustspace/reslib/product/list', pageNum=1, pageSize=5, orderBy='tradeAmount', asc='false')
    ta = [float(x['tradeAmount'] or 0) for x in r['rows']]
    check('按交易额倒序', ta == sorted(ta, reverse=True), ta)
    r = mgr.get('/trustspace/reslib/product/list', pageNum=1, pageSize=5, deliveryModes='API')
    check('交付方式过滤', r['code'] == 200 and all(x['deliveryMode'] == 'API' for x in r['rows']), r)
    pid = p0['productId']
    r = mgr.get(f'/trustspace/reslib/product/{pid}')
    check('产品详情含 scenesJson/casesJson/relatedProducts', r['code'] == 200 and 'scenesJson' in r['data'] and isinstance(r['data']['relatedProducts'], list), r)
    ids = ','.join(str(x['productId']) for x in mgr.get('/trustspace/reslib/product/list', pageNum=1, pageSize=3)['rows'])
    r = mgr.get('/trustspace/reslib/product/cards', ids=ids)
    check('批量卡片按入参顺序', r['code'] == 200 and [str(x['productId']) for x in r['data']] == ids.split(','), r)
    candp = next((x['productId'] for x in mgr.get('/trustspace/reslib/product/list', pageNum=1, pageSize=100)['rows'] if not x['spaceShelfStatus']), None)
    check('找到未上架产品', candp is not None)
    r = admin.post(f'/trustspace/reslib/product/{candp}/preset')
    check('预置产品成功', r['code'] == 200, r)
    r = admin.get(f'/trustspace/reslib/product/{candp}')
    check('预置后 preset=true 且 AUDITING', r['data']['preset'] is True and r['data']['spaceShelfStatus'] == 'AUDITING', r['data'])
    r = admin.put(f'/trustspace/reslib/product/{candp}/heatTag', heatTag='NEW')
    check('设置热度标签', r['code'] == 200, r)
    check('热度标签回显 NEW', admin.get(f'/trustspace/reslib/product/{candp}')['data']['heatTag'] == 'NEW')
    r = admin.put(f'/trustspace/reslib/product/{candp}/heatTag', heatTag='BAD')
    check('非法热度标签被拦截', r['code'] != 200, r)

    print('== 5. 场景解决方案')
    r = mgr.get('/trustspace/reslib/solution/list', pageNum=1, pageSize=20)
    check('方案列表', r['code'] == 200 and r['total'] > 0, r)
    s0 = r['rows'][0]
    check('列表含统计字段且不下发正文', 'productCount' in s0 and s0.get('approach') is None, s0)
    r = mgr.get('/trustspace/reslib/solution/published', industryCode='FIN', limit=5)
    check('已发布方案接口', r['code'] == 200 and all(x['publishStatus'] == 'PUBLISHED' for x in r['data']), r)
    r = mgr.get(f"/trustspace/reslib/solution/{s0['solutionId']}")
    check('方案详情含 products/resources/attachments', r['code'] == 200 and all(k in r['data'] for k in ('products', 'resources', 'attachments')), r)
    prd_ids = [x['productId'] for x in mgr.get('/trustspace/reslib/product/list', pageNum=1, pageSize=2)['rows']]
    res_ids = [x['resourceId'] for x in mgr.get('/trustspace/reslib/resource/list', pageNum=1, pageSize=2)['rows']]
    sb = {'solutionName': '冒烟方案' + suffix, 'industryCode': 'FIN', 'sceneSummary': '面向中小微企业信贷风控的场景化数据方案，整合征信与经营数据。',
          'approach': '通过多源数据融合与模型评分，输出企业信用画像与预警指标，支撑银行授信决策流程。', 'productIds': prd_ids, 'resourceIds': res_ids}
    r = mgr.post('/trustspace/reslib/solution', dict(sb, solutionName='A'))
    check('方案名称 <2 字被拦截', r['code'] != 200, r)
    r = mgr.post('/trustspace/reslib/solution', dict(sb, industryCode='XXX'))
    check('非法行业被拦截', r['code'] != 200, r)
    r = mgr.post('/trustspace/reslib/solution', dict(sb, productIds=[999999999]))
    check('不存在产品被拦截', r['code'] != 200, r)
    r = mgr.post('/trustspace/reslib/solution', sb)
    check('新建方案成功', r['code'] == 200 and r['data'], r)
    sid = r['data']
    r = mgr.get(f'/trustspace/reslib/solution/{sid}')
    check('新建为草稿且关联数正确', r['data']['publishStatus'] == 'DRAFT' and r['data']['productCount'] == 2 and r['data']['resourceCount'] == 2, r['data'])
    r = r2.get('/trustspace/reslib/solution/list', pageNum=1, pageSize=100, keyword='冒烟方案' + suffix)
    check('他人看不到我的草稿', r['total'] == 0, r)
    r = r2.get(f'/trustspace/reslib/solution/{sid}')
    check('他人不能打开我的草稿', r['code'] != 200, r)
    r = mgr.put('/trustspace/reslib/solution', dict(sb, solutionId=sid, solutionName='冒烟方案' + suffix + '改', productIds=prd_ids[:1]))
    check('编辑方案', r['code'] == 200, r)
    check('编辑后关联产品数 1', mgr.get(f'/trustspace/reslib/solution/{sid}')['data']['productCount'] == 1)
    r = pure.put(f'/trustspace/reslib/solution/{sid}/publish')
    check('纯客户经理无发布权限', r['code'] != 200, r)
    r = admin.put(f'/trustspace/reslib/solution/{sid}/publish')
    check('管理员发布', r['code'] == 200, r)
    r = r2.get('/trustspace/reslib/solution/list', pageNum=1, pageSize=100, keyword='冒烟方案' + suffix)
    check('发布后全域可见', r['total'] == 1, r)
    r = mgr.put('/trustspace/reslib/solution', dict(sb, solutionId=sid))
    check('已发布不可编辑', r['code'] != 200, r)
    r = mgr.post(f'/trustspace/reslib/solution/{sid}/reference', demandId=110001)
    check('引用方案到需求', r['code'] == 200, r)
    check('refCount=1', mgr.get(f'/trustspace/reslib/solution/{sid}')['data']['refCount'] == 1)
    r = mgr.delete(f'/trustspace/reslib/solution/{sid}')
    check('已发布不可删除', r['code'] != 200, r)
    r = admin.put(f'/trustspace/reslib/solution/{sid}/offline')
    check('下架', r['code'] == 200, r)
    r = mgr.get('/trustspace/reslib/solution/list', pageNum=1, pageSize=100, relObjName=prd_ids and mgr.get(f'/trustspace/reslib/product/{prd_ids[0]}')['data']['productName'][:4])
    check('按关联产品名反查', r['code'] == 200 and any(x['solutionId'] == sid for x in r['rows']), r)
    r = mgr.post('/trustspace/reslib/solution', dict(sb, solutionName='冒烟草稿' + suffix))
    draft = r['data']
    r = mgr.delete(f'/trustspace/reslib/solution/{draft}')
    check('删除草稿', r['code'] == 200, r)

    print('== 6. 行业空间端工作台')
    r = admin.get('/trustspace/workbench/space')
    d = r['data']
    keys = [m['key'] for m in d['metrics']]
    check('空间工作台 7 指标卡', r['code'] == 200 and keys == ['shelfResource', 'shelfProduct', 'pendingShelf', 'orderCount', 'orderAmount', 'newDemand', 'partner'], keys)
    check('默认近 7 天趋势 7 点', d['period'] == '7D' and len(d['trend']) == 7, (d['period'], len(d['trend'])))
    check('空间头信息', d['spaceCode'] == 'FIN' and d['themeColor'], d)
    check('待办 ≤10 且 total ≥ len', len(d['todos']) <= 10 and d['todoTotal'] >= len(d['todos']), (len(d['todos']), d['todoTotal']))
    oc = next(m for m in d['metrics'] if m['key'] == 'orderCount')
    check('订单指标含环比字段', 'ratio' in oc and 'prevValue' in oc, oc)
    r = admin.get('/trustspace/workbench/space', period='30D')
    check('近 30 天趋势 30 点', len(r['data']['trend']) == 30, len(r['data']['trend']))
    check('30 天订单数 ≥ 7 天', float(next(m['value'] for m in r['data']['metrics'] if m['key'] == 'orderCount')) >= float(oc['value']))
    r = admin.get('/trustspace/workbench/space', period='CUSTOM')
    check('自定义缺开始日期报错', r['code'] != 200, r)
    r = admin.get('/trustspace/workbench/space', period='CUSTOM', start='2025-01-01', end='2026-12-11')
    check('自定义跨度 >365 报错', r['code'] != 200, r)
    r = admin.get('/trustspace/workbench/space', period='CUSTOM', start='2026-09-01', end='2026-09-30')
    check('自定义区间 30 点', r['code'] == 200 and len(r['data']['trend']) == 30, r)
    r = pure.s.get(a.base + '/trustspace/workbench/space', headers=pure._h({'X-Space-Id': '1002'})).json()
    check('纯客户经理访问非本人空间被拒', r['code'] != 200, r)
    r = pure.get('/trustspace/workbench/space')
    check('纯客户经理访问本人空间 1003 成功', r['code'] == 200 and r['data']['spaceId'] == 1003, r)
    r = mgr.s.get(a.base + '/trustspace/workbench/space', headers=mgr._h({'X-Space-Id': ''})).json()
    check('未选空间提示', r['code'] != 200 and '空间' in r.get('msg', ''), r)

    print('== 7. 生态管理端工作台')
    r = admin.get('/trustspace/workbench/eco')
    d = r['data']
    check('生态工作台 ALL 范围 9 指标', r['code'] == 200 and d['scope'] == 'ALL' and len(d['metrics']) == 9, d.get('scope'))
    check('默认 30D 趋势 30 点', d['period'] == '30D' and len(d['trend']) == 30, (d['period'], len(d['trend'])))
    wr = next(m for m in d['metrics'] if m['key'] == 'winRate')
    check('赢单率为百分比 0–100', 0 <= float(wr['value']) <= 100, wr)
    r = pure.get('/trustspace/workbench/eco', period='90D')
    check('纯客户经理 SELF 范围', r['code'] == 200 and r['data']['scope'] == 'SELF', r['data'].get('scope'))
    selfclue = float(next(m['value'] for m in pure.get('/trustspace/workbench/eco', period='YEAR')['data']['metrics'] if m['key'] == 'clue'))
    ld = Client(a.base, a.redis_pwd); ld.login('ts_leader', 'admin123')
    r = ld.get('/trustspace/workbench/eco', period='YEAR')
    check('部门负责人 DEPT 范围', r['code'] == 200 and r['data']['scope'] == 'DEPT', r['data'].get('scope'))
    allclue = float(next(m['value'] for m in admin.get('/trustspace/workbench/eco', period='YEAR')['data']['metrics'] if m['key'] == 'clue'))
    deptclue = float(next(m['value'] for m in r['data']['metrics'] if m['key'] == 'clue'))
    check('本人 ≤ 部门 ≤ 全量', selfclue <= allclue and deptclue <= allclue, (selfclue, deptclue, allclue))
    r = admin.get('/trustspace/workbench/eco', period='CUSTOM', start='2024-01-01', end='2026-12-11')
    check('生态自定义 >24 个月报错', r['code'] != 200, r)

    print('== 8. 通用待办')
    r = admin.get('/trustspace/todo/count', endType='SPACE')
    check('SPACE 待办计数', r['code'] == 200 and isinstance(r['data'], int), r)
    r = admin.get('/trustspace/todo/count')
    check('全部待办计数 ≥ SPACE', r['code'] == 200 and r['data'] >= admin.get('/trustspace/todo/count', endType='SPACE')['data'], r)
    r = admin.get('/trustspace/todo/list', endType='ECO', limit=500)
    check('ECO 待办 limit 收敛至 100', r['code'] == 200 and len(r['data']) <= 100, len(r['data']))
    check('待办含 routePath/perms', all('routePath' in t and 'perms' in t for t in r['data']))

    print(f'\n== 结果：PASS={PASS} FAIL={FAIL}')
    sys.exit(1 if FAIL else 0)


if __name__ == '__main__':
    main()
