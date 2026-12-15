#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
=====================================================================
标题：  backend/script/smoke/smoke_phase1_gateway.py
功能：  R12 WA · 一期网关 gateway=p1 冒烟：核心只读端点不得 500；一期数据来自 p1（模拟库）
说明：  前置：后端以 TS_P1_GATEWAY=p1 启动，且 trustspace_p1 已执行 01/02/03_phase1_seed。
        覆盖：shelf/candidate/products|resources（数量 / 首行 ID）、portal/fin/home（recommendProducts）、workbench/space（订单统计）、
        perf/board?dim=OWNER（deptName）、负向：/system/user 新增 → 必须得到「一期库只读」提示（可用 --skip-readonly 跳过）。
        可带 --compare <json> 读取 local 模式下保存的基线做数量对比（允许差异，仅打印）。脚本只读不落脏数据，可重复运行。
用法：  python3 smoke_phase1_gateway.py [--base http://localhost:8080] [--redis-pwd trustspace123] [--skip-readonly] [--save out.json]
版本：  v2.1.0   创建信息：AI研发（WA）  2026-12-15
修改记录：2026-12-15 WA 初版
=====================================================================
"""
import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import smoke_space_flow as sf  # noqa: E402
from smoke_space_flow import Client, ok  # noqa: E402


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default='http://localhost:8080')
    ap.add_argument('--redis-pwd', default=os.environ.get('TS_REDIS_PASSWORD', 'trustspace123'))
    ap.add_argument('--skip-readonly', action='store_true')
    ap.add_argument('--save')
    ap.add_argument('--compare')
    a = ap.parse_args()
    c = Client(a.base, a.redis_pwd)
    c.login('admin', 'admin123')
    out = {}
    sp = c.get('/trustspace/space/list', pageNum=1, pageSize=1)
    sid = (sp.get('rows') or [{}])[0].get('spaceId')
    ok('空间列表可用', sid is not None, str(sp)[:200])

    print('--- 一期数据端点（gateway=p1）')
    for key, path, kw in [('cand_products', '/trustspace/shelf/candidate/products', dict(spaceId=sid, pageNum=1, pageSize=10)),
                          ('cand_resources', '/trustspace/shelf/candidate/resources', dict(spaceId=sid, pageNum=1, pageSize=10))]:
        r = c.get(path, **kw)
        rows = r.get('rows') or []
        ok(f'{path} 200', r.get('code') == 200, str(r)[:200])
        ok(f'{path} 有候选行', len(rows) > 0, f'total={r.get("total")}')
        first = rows[0] if rows else {}
        out[key] = {'total': r.get('total'), 'first': first.get('objId') or first.get('productId') or first.get('resourceId')}
        print(f'      total={out[key]["total"]} first={out[key]["first"]}')
    r = c.get('/trustspace/portal/fin/home')
    ok('/trustspace/portal/fin/home 200', r.get('code') == 200, str(r)[:200])
    rec = (r.get('data') or {}).get('recommendProducts') or []
    ok('fin/home recommendProducts 非空', len(rec) > 0, f'n={len(rec)}')
    out['fin_home_recommend'] = len(rec)
    r = c.get('/trustspace/workbench/space', spaceId=sid)
    ok('/trustspace/workbench/space 200', r.get('code') == 200, str(r)[:200])
    d = r.get('data') or {}
    cnt = sum(v for k, v in d.items() if isinstance(v, (int, float)) and 'order' in k.lower())
    ok('workbench/space 订单统计非 0', cnt > 0 or any(x.get('orderCount') for x in (d.get('trend') or [])), json.dumps({k: v for k, v in d.items() if 'rder' in k}, ensure_ascii=False)[:200])
    out['workbench'] = {k: v for k, v in d.items() if isinstance(v, (int, float))}
    r = c.get('/trustspace/perf/board', dim='OWNER')
    ok('/trustspace/perf/board?dim=OWNER 200', r.get('code') == 200, str(r)[:200])
    rows = (r.get('data') or {}).get('rows') or []
    ok('perf/board OWNER deptName 非空（p1 sys_dept）', any(x.get('deptName') for x in rows), f'rows={len(rows)}')
    out['perf_rows'] = len(rows)

    if not a.skip_readonly:
        print('--- 负向：一期库只读')
        r = c.post('/system/user', {'userName': 'smk_p1_ro', 'nickName': 'ro', 'password': 'Smk12345!', 'deptId': 103, 'status': '0'})
        ok('/system/user 新增被拒绝（一期库只读）', r.get('code') != 200 and ('只读' in str(r.get('msg')) or 'read-only' in str(r.get('msg')).lower()), str(r)[:200])
    if a.save:
        json.dump(out, open(a.save, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    if a.compare and os.path.exists(a.compare):
        base = json.load(open(a.compare, encoding='utf-8'))
        for k in out:
            if k in base and base[k] != out[k]:
                print(f'  [DIFF] {k}: local={base[k]} p1={out[k]}')
    print(f'\nPASS {sf.PASS}  FAIL {sf.FAIL}')
    sys.exit(1 if sf.FAIL else 0)


if __name__ == '__main__':
    main()
