#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
山西（太原）可信数据空间 · 二期 — W4 需求域接口冒烟（P02 需求库 / P03 需求超市 / 匹配 / 发布 / 转线索）

用途：
  复用 smoke_space_flow.Client（RSA/AES 加密登录 + 验证码直读 Redis），覆盖：
    1. 需求库列表 / 统计 / 详情 / 数据权限（ts_manager1 一部 vs ts_manager3 二部）
    2. 录入（STAFF）→ 待认领 → 部门待办 → 一部认领 → 二部不可认领 / 已认领他人不可再认领
    3. 跟进（计数 + 最近跟进时间）→ 匹配（分数 + 理由 + ts_match_log）→ 转线索（ts_clue + clue_id 回填 + 重复拦截）
    4. 发布到需求超市（ts_demand_shelf PENDING/AUDITING + ts_admin 待办）→ 重复发布拦截 → 撤回
    5. 释放（原因必填）/ 关闭（原因必填、关闭后不可编辑）/ 草稿删除 / 负向校验（行业非法、预算倒挂、手机号格式）
用法：python3 smoke_w4_demand.py [--base http://localhost:8080] [--redis-pwd trustspace123]
注意：脚本新增若干需求（名称前缀「冒烟W4」）、1 条线索、1 条上架记录；还原执行 06_seed.sql。

版本：v2.0.0-m1   创建：AI研发（W4）   日期：2026-12-11
"""
import argparse
import os
import random
import string
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import smoke_space_flow as base  # noqa: E402
from smoke_space_flow import Client, ok  # noqa: E402


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default=os.environ.get('TS_BASE', 'http://localhost:8080'))
    ap.add_argument('--redis-pwd', default=os.environ.get('TS_REDIS_PASSWORD', 'trustspace123'))
    a = ap.parse_args()
    sfx = ''.join(random.choices(string.ascii_uppercase, k=4))

    print('== 1. 登录')
    m1 = Client(a.base, a.redis_pwd); m1.login('ts_manager1', 'admin123')   # 一部 客户经理
    m2 = Client(a.base, a.redis_pwd); m2.login('ts_manager2', 'admin123')   # 一部 客户经理（同部门他人）
    m3 = Client(a.base, a.redis_pwd); m3.login('ts_manager3', 'admin123')   # 二部 客户经理
    ld = Client(a.base, a.redis_pwd); ld.login('ts_leader', 'admin123')     # 一部 部门负责人
    adm = Client(a.base, a.redis_pwd); adm.login('ts_admin', 'admin123')    # 管理员
    ok('五个账号登录成功', all(c.token for c in (m1, m2, m3, ld, adm)))

    print('== 2. 需求库只读 / 数据权限')
    r = adm.get('/trustspace/demand/list', pageNum=1, pageSize=10)
    all_cnt = r.get('total', 0)
    ok('管理员需求库列表 ≥27（29 种子 - 2 他人草稿 + 其它冒烟遗留）', r.get('code') == 200 and all_cnt >= 27, str(r)[:200])
    ok('列表手机号脱敏', all('****' in (x.get('contactPhone') or '****') for x in r.get('rows', [])), str([x.get('contactPhone') for x in r.get('rows', [])])[:120])
    r = adm.get('/trustspace/demand/list', pageNum=1, pageSize=10, demandStatusList='UNCLAIMED')
    unclaimed_cnt = r.get('total', 0)
    ok('按状态过滤 UNCLAIMED ≥7 且 < 全量', 7 <= unclaimed_cnt < all_cnt, str(r)[:200])
    r = adm.get('/trustspace/demand/list', pageNum=1, pageSize=10, keyword='XQ2026')
    ok('关键字匹配编号', r.get('total', 0) > 0, str(r)[:200])
    r = adm.get('/trustspace/demand/list', pageNum=1, pageSize=10, orderByColumn='urgency', isAsc='asc')
    ok('排序白名单列 urgency 可用', r.get('code') == 200, str(r)[:200])
    r = adm.get('/trustspace/demand/list', pageNum=1, pageSize=500)
    ok('pageSize 上限 100', r.get('code') == 200 and len(r.get('rows', [])) <= 100)
    r = adm.get('/trustspace/demand/stats')
    ok('统计卡 total/UNCLAIMED 与列表一致', r.get('code') == 200 and r['data'].get('total') == all_cnt and r['data'].get('UNCLAIMED') == unclaimed_cnt, str(r)[:200])
    r1 = m1.get('/trustspace/demand/list', pageNum=1, pageSize=100)
    r3 = m3.get('/trustspace/demand/list', pageNum=1, pageSize=100)
    ok('一部客户经理可见 ≥ 本部门 16 条（含本人录入 / 本部门认领）', r1.get('code') == 200 and r1.get('total', 0) >= 16, str(r1.get('total')))
    ok('二部客户经理可见 ≥ 本部门 13 条且 < 全量', r3.get('code') == 200 and 13 <= r3.get('total', 0) < 27, str(r3.get('total')))
    d = adm.get('/trustspace/demand/110001')
    ok('详情含跟进记录 / 认领记录 / 最近匹配', d.get('code') == 200 and len(d['data'].get('follows') or []) >= 2
       and len(d['data'].get('claims') or []) >= 1 and d['data'].get('lastMatch') is not None, str(d)[:300])
    ok('详情 lastMatch.results 已解析', len((d['data'].get('lastMatch') or {}).get('results') or []) > 0)
    r = m3.get('/trustspace/demand/110001')
    ok('二部查看一部跟进中需求被拒', r.get('code') != 200, str(r)[:200])
    r = m1.get('/trustspace/demand/110001/contact')
    ok('认领人查看手机号明文（留痕）', r.get('code') == 200 and r.get('data', '').startswith('1') and '*' not in r.get('data', ''), str(r)[:200])

    print('== 3. 录入 → 待认领 → 认领（部门约束 / 防重复）')
    body = {'demandName': f'冒烟W4采购需求{sfx}', 'proposerType': 'CUSTOMER', 'proposerName': '冒烟测试客户', 'industryCode': 'FIN',
            'demandType': 'PURCHASE', 'urgency': 'HIGH', 'expectedValue': 500000, 'budgetMin': 50000, 'budgetMax': 200000,
            'description': '用于自动化冒烟测试的需求，可随时删除。需要小微企业征信评分数据。', 'expectedDate': '2027-03-01',
            'tags': '小微企业,征信,风控', 'contactName': '冒烟联系人', 'contactPhone': '13900000001', 'spaceId': 1001}
    r = m1.post('/trustspace/demand/add', body)
    ok('一部录入需求', r.get('code') == 200 and r.get('data'), str(r)[:300])
    did = r.get('data')
    d = m1.get(f'/trustspace/demand/{did}')['data']
    ok('编号 XQ 前缀 / 来源 STAFF / 状态 UNCLAIMED / 归属一部', d.get('demandNo', '').startswith('XQ') and d.get('demandSource') == 'STAFF'
       and d.get('demandStatus') == 'UNCLAIMED' and d.get('ownerDeptId') == 201, str(d)[:300])
    todos = ld.get('/trustspace/todo/list', endType='ECO', limit=50)
    ok('部门负责人收到待认领待办', any(t.get('bizId') == did and t.get('todoType') == 'DEMAND_CLAIM' for t in todos.get('data') or []), str(todos)[:200])
    r = m3.get('/trustspace/demand/market/list', pageNum=1, pageSize=100, tab='UNCLAIMED')
    ok('二部超市待认领不含一部需求', r.get('code') == 200 and all(x['demandId'] != did for x in r.get('rows', [])), str(r.get('total')))
    r = m1.get('/trustspace/demand/market/list', pageNum=1, pageSize=100, tab='UNCLAIMED')
    ok('一部超市待认领包含该需求', any(x['demandId'] == did for x in r.get('rows', [])), str(r.get('total')))
    r = m3.post('/trustspace/demand/claim', {'demandId': did})
    ok('二部认领一部需求被拒', r.get('code') != 200, str(r)[:200])
    r = m1.post('/trustspace/demand/claim', {'demandId': did})
    ok('一部认领成功', r.get('code') == 200, str(r)[:200])
    r = m2.post('/trustspace/demand/claim', {'demandId': did})
    ok('已认领后他人不可再认领', r.get('code') != 200, str(r)[:200])
    d = m1.get(f'/trustspace/demand/{did}')['data']
    ok('状态 FOLLOWING / 认领人赵强 / 认领记录 1 条', d.get('demandStatus') == 'FOLLOWING' and d.get('claimUserName') == '赵强' and len(d.get('claims') or []) == 1, str(d)[:300])
    r = m1.get('/trustspace/demand/market/list', pageNum=1, pageSize=100, tab='MINE')
    ok('我认领的页签包含该需求', any(x['demandId'] == did for x in r.get('rows', [])))
    todos = ld.get('/trustspace/todo/list', endType='ECO', limit=50)
    ok('认领后待办已办结', all(not (t.get('bizId') == did and t.get('status') == 'PENDING') for t in todos.get('data') or []))

    print('== 4. 跟进 / 匹配 / 转线索')
    r = m2.post('/trustspace/demand/follow', {'demandId': did, 'followType': 'PHONE', 'content': '非认领人跟进'})
    ok('非认领人跟进被拒', r.get('code') != 200, str(r)[:200])
    r = m1.post('/trustspace/demand/follow', {'demandId': did, 'followType': 'PHONE', 'content': '电话沟通需求细节', 'nextTime': '2026-12-20 10:00:00'})
    ok('认领人添加跟进', r.get('code') == 200, str(r)[:200])
    r = ld.post('/trustspace/demand/follow', {'demandId': did, 'followType': 'MEETING', 'content': '部门负责人参与会议'})
    ok('部门负责人可跟进', r.get('code') == 200, str(r)[:200])
    r = m1.post('/trustspace/demand/follow', {'demandId': did, 'followType': 'SYSTEM', 'content': '伪造系统记录'})
    ok('SYSTEM 跟进方式被拒', r.get('code') != 200, str(r)[:200])
    d = m1.get(f'/trustspace/demand/{did}')['data']
    ok('followCount=2 且 lastFollowTime 已更新', d.get('followCount') == 2 and d.get('lastFollowTime'), str(d.get('followCount')))
    r = m1.post(f'/trustspace/demand/{did}/match')
    ok('执行匹配', r.get('code') == 200 and r['data'].get('resultCount', 0) > 0, str(r)[:300])
    res = r['data'].get('results') or []
    ok('结果含 PRODUCT 与 PARTNER 两类', {x['objType'] for x in res} >= {'PRODUCT', 'PARTNER'}, str({x['objType'] for x in res}))
    ok('每类 ≤10 且含分数与理由', all(x.get('score', 0) > 0 and x.get('reasons') for x in res)
       and all(sum(1 for x in res if x['objType'] == t) <= 10 for t in ('PRODUCT', 'SOLUTION', 'PARTNER')))
    ok('行业一致项得分 ≥40', any('行业一致' in x['reasons'] and x['score'] >= 40 for x in res))
    ok('标签命中计分', any(any(rs.startswith('标签命中') for rs in x['reasons']) for x in res))
    ok('按分数降序', all(res[i]['score'] >= res[i + 1]['score'] for i in range(len(res) - 1) if res[i]['objType'] == res[i + 1]['objType']))
    h = m1.get(f'/trustspace/demand/{did}/match/history')
    ok('匹配历史写入 ts_match_log', h.get('code') == 200 and len(h['data']) == 1 and h['data'][0].get('matchUserName') == '赵强', str(h)[:200])
    r = m2.post('/trustspace/demand/toClue', {'demandId': did})
    ok('非认领人转线索被拒', r.get('code') != 200, str(r)[:200])
    r = m1.post('/trustspace/demand/toClue', {'demandId': did, 'clueLevel': 'B', 'contactTitle': '采购总监'})
    ok('认领人转线索', r.get('code') == 200 and r.get('data'), str(r)[:300])
    clue_id = r.get('data')
    d = m1.get(f'/trustspace/demand/{did}')['data']
    ok('clue_id 回填 + clueNo XS 前缀', d.get('clueId') == clue_id and (d.get('clueNo') or '').startswith('XS'), str(d.get('clueNo')))
    ok('转线索后 canToClue=false', d.get('canToClue') is False)
    r = m1.post('/trustspace/demand/toClue', {'demandId': did})
    ok('重复转线索被拒', r.get('code') != 200, str(r)[:200])

    print('== 5. 发布到需求超市 / 撤回')
    r = m1.post('/trustspace/demand/publish', {'demandId': did, 'shelfDesc': '冒烟发布', 'validUntil': '2027-06-30'})
    ok('发布到需求超市', r.get('code') == 200 and r.get('data'), str(r)[:300])
    shelf_id = r.get('data')
    d = m1.get(f'/trustspace/demand/{did}')['data']
    ok('shelfStatus=AUDITING / auditStatus=PENDING', d.get('shelfStatus') == 'AUDITING' and d.get('shelfAuditStatus') == 'PENDING', str(d)[:300])
    r = m1.post('/trustspace/demand/publish', {'demandId': did})
    ok('重复发布被拒', r.get('code') != 200, str(r)[:200])
    todos = adm.get('/trustspace/todo/list', endType='ECO', limit=50)
    ok('管理员收到 DEMAND_SHELF 待办', any(t.get('bizId') == shelf_id and t.get('todoType') == 'DEMAND_SHELF' and t.get('perms') == 'ts:shelfAudit:demandApprove'
                                             for t in todos.get('data') or []), str(todos)[:200])
    r = m2.put(f'/trustspace/demand/{did}/withdrawPublish')
    ok('非发布人撤回被拒', r.get('code') != 200, str(r)[:200])
    r = m1.put(f'/trustspace/demand/{did}/withdrawPublish')
    ok('发布人撤回', r.get('code') == 200, str(r)[:200])
    d = m1.get(f'/trustspace/demand/{did}')['data']
    ok('撤回后 shelfStatus=OFF 且 canPublish=true', d.get('shelfStatus') == 'OFF' and d.get('canPublish') is True, str(d)[:200])
    r = m1.post('/trustspace/demand/publish', {'demandId': did})
    ok('撤回后可再次发布（复用同一上架记录）', r.get('code') == 200 and r.get('data') == shelf_id, str(r)[:200])

    print('== 6. 释放 / 关闭 / 草稿 / 负向校验')
    body2 = dict(body, demandName=f'冒烟W4释放{sfx}', contactPhone='')
    did2 = m1.post('/trustspace/demand/add', body2).get('data')
    m1.post('/trustspace/demand/claim', {'demandId': did2})
    r = ld.post('/trustspace/demand/release', {'demandId': did2})
    ok('释放不填原因被拒', r.get('code') != 200, str(r)[:200])
    r = m3.post('/trustspace/demand/release', {'demandId': did2, 'reason': '越权'})
    ok('非认领人释放被拒', r.get('code') != 200, str(r)[:200])
    r = m1.post('/trustspace/demand/release', {'demandId': did2, 'reason': '工作调整'})
    if r.get('code') == 403:  # 客户经理无 release 按钮权限（按权限矩阵 ADMIN_LIKE|部门负责人），改由部门负责人释放
        r = ld.post('/trustspace/demand/release', {'demandId': did2, 'reason': '工作调整'})
    ok('认领人 / 部门负责人释放', r.get('code') == 200, str(r)[:200])
    d = m1.get(f'/trustspace/demand/{did2}')['data']
    ok('释放后回到 UNCLAIMED、认领人清空、认领记录含释放时间', d.get('demandStatus') == 'UNCLAIMED' and not d.get('claimUserId')
       and d['claims'][0].get('releaseTime'), str(d)[:300])
    r = m1.post('/trustspace/demand/toClue', {'demandId': did2})
    ok('待认领需求不可转线索', r.get('code') != 200, str(r)[:200])
    r = m1.post('/trustspace/demand/close', {'demandId': did2})
    ok('关闭不填原因被拒', r.get('code') != 200, str(r)[:200])
    r = m1.post('/trustspace/demand/close', {'demandId': did2, 'reason': '客户取消'})
    ok('关闭需求', r.get('code') == 200, str(r)[:200])
    r = m1.put('/trustspace/demand/edit', dict(body2, demandId=did2, demandName='改名'))
    ok('关闭后不可编辑', r.get('code') != 200, str(r)[:200])
    r = m1.post('/trustspace/demand/publish', {'demandId': did2})
    ok('关闭后不可发布', r.get('code') != 200, str(r)[:200])
    did3 = m1.post('/trustspace/demand/add', dict(body, demandName=f'冒烟W4草稿{sfx}', saveAsDraft=True)).get('data')
    d = m1.get(f'/trustspace/demand/{did3}')['data']
    ok('草稿状态 DRAFT', d.get('demandStatus') == 'DRAFT')
    r = adm.get('/trustspace/demand/list', pageNum=1, pageSize=100, demandStatusList='DRAFT')
    ok('他人草稿对管理员不可见', all(x['demandId'] != did3 for x in r.get('rows', [])))
    r = m1.post(f'/trustspace/demand/{did3}/match')
    ok('草稿不可匹配', r.get('code') != 200, str(r)[:200])
    r = m1.put('/trustspace/demand/edit', dict(body, demandId=did3, demandName=f'冒烟W4草稿提交{sfx}'))
    ok('草稿编辑提交 → UNCLAIMED', r.get('code') == 200 and m1.get(f'/trustspace/demand/{did3}')['data'].get('demandStatus') == 'UNCLAIMED', str(r)[:200])
    r = m1.delete(f'/trustspace/demand/{did3}')
    ok('非草稿不可删除', r.get('code') != 200, str(r)[:200])
    did4 = m1.post('/trustspace/demand/add', dict(body, demandName=f'冒烟W4删草稿{sfx}', saveAsDraft=True)).get('data')
    r = m2.delete(f'/trustspace/demand/{did4}')
    ok('他人不可删草稿', r.get('code') != 200, str(r)[:200])
    r = m1.delete(f'/trustspace/demand/{did4}')
    if r.get('code') == 403:  # 客户经理无 remove 按钮权限时由管理员删除
        r = adm.delete(f'/trustspace/demand/{did4}')
    ok('删除草稿', r.get('code') == 200, str(r)[:200])
    r = m1.post('/trustspace/demand/add', dict(body, industryCode='XXX'))
    ok('行业非法被拒', r.get('code') != 200, str(r)[:200])
    r = m1.post('/trustspace/demand/add', dict(body, budgetMin=300000, budgetMax=1000))
    ok('预算倒挂被拒', r.get('code') != 200, str(r)[:200])
    r = m1.post('/trustspace/demand/add', dict(body, contactPhone='12345'))
    ok('手机号格式被拒', r.get('code') != 200, str(r)[:200])
    r = m1.post('/trustspace/demand/add', dict(body, demandName='x'))
    ok('名称过短被拒', r.get('code') != 200, str(r)[:200])
    r = m1.post('/trustspace/demand/add', dict(body, demandType='BAD'))
    ok('需求类型非法被拒', r.get('code') != 200, str(r)[:200])

    print(f'\n== 结果：PASS={base.PASS} FAIL={base.FAIL}')
    sys.exit(1 if base.FAIL else 0)


if __name__ == '__main__':
    main()
