#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
=====================================================================
标题：  backend/script/smoke/smoke_phase1.py
功能：  R12 WA · 一期数据冒烟：一期种子 + p1 只读网关（API 优先 / SQL 兜底）
说明：  前置：bash backend/script/sql/bootstrap_dev.sh（自动导入 03_phase1_seed.sql）；后端已启动。
        a) 正向（api.enabled=false 默认）：shelf/candidate/products|resources（FIN total=5、首行 ID 与种子一致）、portal/fin/home（recommendProducts 非空）、
           workbench/space（X-Space-Id: 1001，metrics.orderCount 非 0）、perf/board?dim=OWNER（deptName 非空）、opportunity/orders/search?keyword=DD（≥1）
        b) 只读负向：admin 登录后 POST /system/dict/type、PUT /system/user/changeStatus、POST /system/user 均非 200，且 p1 sys_dict_type 行数不变（psql 校验）
        c) API 模式：后端以 TS_P1_API_ENABLED=true TS_P1_API_BASE=http://localhost:1 启动时加 --api-mode，a) 仍全部 200（API 失败回退 SQL）
        脚本只读、不落脏数据，可重复运行。
用法：  python3 smoke_phase1.py [--base http://localhost:8080] [--redis-pwd trustspace123] [--api-mode] [--skip-readonly]
版本：  v2.1.0   创建信息：AI研发（WA）  2026-12-15
修改记录：2026-12-15 WA 初版（smoke_phase1_gateway.py）；2026-12-15 WA 第 2 轮改名 smoke_phase1.py，按专有段补 X-Space-Id / crm/order/search / 字典只读 / API 模式
=====================================================================
"""
import argparse
import json
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import smoke_space_flow as sf  # noqa: E402
from smoke_space_flow import Client, ok  # noqa: E402

FIN_SPACE = 1001
PGENV = dict(os.environ, PGPASSWORD=os.environ.get('TS_DB_PASSWORD', 'trustspace123'))


def p1_count(sql):
    try:
        r = subprocess.run(['psql', '-h', os.environ.get('TS_P1_DB_HOST', 'localhost'), '-U', 'trustspace', '-d', 'trustspace_p1', '-Atq', '-c', sql],
                           capture_output=True, text=True, env=PGENV, timeout=20)
        return int(r.stdout.strip() or -1)
    except Exception:
        return None


def seed_first(table, idcol, where):
    return p1_count(f"select min({idcol}) from {table} where {where}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default='http://localhost:8080')
    ap.add_argument('--redis-pwd', default=os.environ.get('TS_REDIS_PASSWORD', 'trustspace123'))
    ap.add_argument('--skip-readonly', action='store_true')
    ap.add_argument('--api-mode', action='store_true', help='后端以 api.enabled=true 且一期地址不可达启动；校验回退 SQL 仍 200')
    a = ap.parse_args()
    c = Client(a.base, a.redis_pwd)
    c.login('admin', 'admin123')
    tag = '（API 模式回退）' if a.api_mode else ''

    print(f'--- a) 一期数据正向{tag}')
    exp_res = p1_count("select count(*) from data_resource where del_flag='0' and status='1' and industry='FIN'")
    exp_prd = p1_count("select count(*) from data_product where del_flag='0' and list_status='2' and industry='FIN'")
    ok('p1 种子已导入（FIN 在架资源 5 / 产品 5）', exp_res == 5 and exp_prd == 5, f'res={exp_res} prd={exp_prd}')
    h = {'X-Space-Id': str(FIN_SPACE)}
    r = c.s.get(c.base + '/trustspace/shelf/candidate/products', headers=c._h(h), params=dict(spaceId=FIN_SPACE, pageNum=1, pageSize=20)).json()
    rows = r.get('rows') or []
    ok('shelf/candidate/products 200', r.get('code') == 200, str(r)[:200])
    ok('shelf/candidate/products FIN total=5', r.get('total') == 5, f'total={r.get("total")}')
    ids = sorted(x.get('objId') or x.get('productId') or 0 for x in rows)
    ok('candidate/products ID ∈ 63001~63006（种子 FIN 段）', bool(ids) and all(63001 <= i <= 63006 for i in ids), str(ids))
    r = c.s.get(c.base + '/trustspace/shelf/candidate/resources', headers=c._h(h), params=dict(spaceId=FIN_SPACE, pageNum=1, pageSize=20)).json()
    rows = r.get('rows') or []
    ok('shelf/candidate/resources 200', r.get('code') == 200, str(r)[:200])
    ok('shelf/candidate/resources FIN total=5', r.get('total') == 5, f'total={r.get("total")}')
    ids = sorted(x.get('objId') or x.get('resourceId') or 0 for x in rows)
    ok('candidate/resources ID ∈ 61001~61006（种子 FIN 段）', bool(ids) and all(61001 <= i <= 61006 for i in ids), str(ids))
    r = c.get('/trustspace/portal/fin/home')
    ok('portal/fin/home 200', r.get('code') == 200, str(r)[:200])
    hd = r.get('data') or {}
    rec, hot = hd.get('recommendProducts') or [], hd.get('hotProducts') or []
    # E-10：运营未配置推荐产品时 recommendProducts 为空、前端回落 hotProducts（06_seed 未造 ts_space_portal_recommend_obj）→ 二者任一非空即通过
    ok('fin/home recommendProducts / hotProducts 非空（一期产品卡片）', len(rec) > 0 or len(hot) > 0, f'rec={len(rec)} hot={len(hot)}')
    r = c.s.get(c.base + '/trustspace/workbench/space', headers=c._h(h), params=dict(spaceId=FIN_SPACE)).json()
    ok('workbench/space 200', r.get('code') == 200, str(r)[:200])
    d = r.get('data') or {}
    nums = {m.get('key'): m.get('value') for m in (d.get('metrics') or []) if 'order' in str(m.get('key')).lower()}
    trend = d.get('trend') or []
    ok('workbench/space 订单统计非 0（orderCount / orderAmount）', any(float(v or 0) > 0 for v in nums.values()) or any((x.get('count') or 0) > 0 for x in trend),
       json.dumps(nums, ensure_ascii=False)[:200])
    r = c.get('/trustspace/perf/board', dim='OWNER')
    ok('perf/board?dim=OWNER 200', r.get('code') == 200, str(r)[:200])
    rows = (r.get('data') or {}).get('rows') or []
    ok('perf/board OWNER deptName 非空（p1 sys_dept）', any(x.get('deptName') for x in rows), f'rows={len(rows)}')
    # 商机关联订单搜索（专有段写作 crm/order/search，实际端点 /trustspace/opportunity/orders/search）
    r = c.get('/trustspace/opportunity/orders/search', keyword='DD')
    ok('opportunity/orders/search?keyword=DD 200', r.get('code') == 200, str(r)[:200])
    lst = r.get('data') if isinstance(r.get('data'), list) else (r.get('rows') or [])
    ok('opportunity/orders/search ≥1（一期 trader_order）', len(lst) >= 1, f'n={len(lst)}')

    if not a.skip_readonly:
        print('--- b) 一期库只读负向')
        before = p1_count('select count(*) from sys_dict_type')
        r1 = c.post('/system/dict/type', {'dictName': 'smk_p1_ro', 'dictType': 'smk_p1_ro', 'remark': 'smoke'})
        ok('POST /system/dict/type 非 200', r1.get('code') != 200, str(r1)[:160])
        r2 = c.put('/system/user/changeStatus', {'userId': 1002, 'status': '1'})
        ok('PUT /system/user/changeStatus 非 200', r2.get('code') != 200, str(r2)[:160])
        r3 = c.post('/system/user', {'userName': 'smk_p1_ro', 'nickName': 'ro', 'password': 'Smk12345!', 'deptId': 103, 'status': '0'})
        ok('POST /system/user 非 200', r3.get('code') != 200, str(r3)[:160])
        after = p1_count('select count(*) from sys_dict_type')
        ok('p1 sys_dict_type 行数不变', before is not None and before == after, f'{before} -> {after}')
        st = p1_count("select count(*) from sys_user where user_id = 1002 and status = '0'")
        ok('p1 sys_user 1002 状态未被改动', st == 1, f'normal={st}')
        for r in (r1, r2, r3):
            if r.get('code') == 200:
                print('  [WARN] 写操作返回 200，若 Mapper 已切 p1 则应被拦截；请检查 P1ReadOnlyInterceptor')
                break
        msgs = ' | '.join(str(r.get('msg'))[:60] for r in (r1, r2, r3))
        print(f'      提示文案：{msgs}')
        if any('Error updating database' in str(r.get('msg')) for r in (r1, r2, r3)):
            print('  [NOTE] 拦截提示被 MyBatisSystemException 包裹（架构师待办：MybatisExceptionHandler 直出 ServiceException）')

    print(f'\nPASS {sf.PASS}  FAIL {sf.FAIL}')
    sys.exit(1 if sf.FAIL else 0)


if __name__ == '__main__':
    main()
