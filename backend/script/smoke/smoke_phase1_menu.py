#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
山西（太原）可信数据空间 · 二期 — R12 WB 冒烟：一期库菜单 / 字典 / 角色交付脚本对账

功能：
  校验 gen_menu_dict.py 生成的 phase1/04_phase1_menu_role.sql + 05_phase1_dict.sql 导入一期（模拟）库后的结果：
    1. 生成器源（MENUS / DICTS / ROLES）与库内行数一致（menu / 按钮 / 字典类型 / 字典项 / 角色）；
    2. 两棵树「行业空间」「生态管理」：根存在、parent 链完整（无孤儿）、恰为三级（根 → 二级目录 → 三级页面 → 按钮）；
       「生态管理」复用一期 2129884137703661570（path ecosystem、remark 保留）且一期原有「需求库」仍在其下；
    3. 行业空间下五个二级目录 component = trustspace/spaceAdmin/SpaceShell，生态管理下二级目录 component 为空；
    4. ts_admin（role 11）在一期库 sys_role_menu 中能看到两棵树全部目录 / 页面；卖方 / 服务商为最小菜单集且不含审核类按钮；
    5. 一期原有 212 行菜单一行不少、一字未改（除生态管理根的 name / icon / order）；
    6. 页面 component 对应 apps/DataTradePlatform/src/views/<component>.vue 文件存在（WC / WD 合入前允许缺失 → WARN 不计 FAIL）；
    7. --api：另经二期后端 GET /system/menu/getRouters（ts_admin 登录）校验返回含「行业空间」「生态管理」两棵三级树
       （架构师将 system 模块 Mapper 切到 p1 后，此项即为对一期库的端到端校验；切换前读的是项目库 04_menu_role.sql，仅校验结构）。
说明：
  - 默认 SQL 模式只读 trustspace_p1，不写任何数据，天然可重复运行；--api 模式只登录 / 读接口，无副作用。
  - 第三方库仅用 requests（CI 预装）；smoke_space_flow.Client 复用登录逻辑。
用法：
  python3 smoke_phase1_menu.py [--p1-db trustspace_p1] [--api] [--base http://localhost:8080] [--redis-pwd trustspace123]
  环境变量：TS_DB_HOST / TS_DB_USER / TS_DB_PASSWORD / TS_P1_DB_NAME

版本：v1.1.0   创建：AI研发（R12 WB）   日期：2026-12-15
修改记录：
  2026-12-15 v1.0.0 首版
  2026-12-15 v1.1.0 适配架构师 00942c3：3002「我的任务」为生态管理根下直挂页面（仅卖方 / 服务商）——结构断言把它与工作台一并列为
                    根下二级页例外；新增 3002 可见性断言（ts_seller / ts_service_provider 可见、ts_manager1 等 ALL_STAFF 不可见）、
                    role 17 权限集断言（仅 oss×3 + ts:message:query/read，不含任何 M/C 菜单）；--api 增加 ts_seller 看到「我的任务」、
                    ts_manager1 看不到、ts_portal getRouters 为空
"""
import argparse
import importlib.util
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
GEN_PY = os.path.join(ROOT, 'backend', 'script', 'sql', 'trustspace', 'gen', 'gen_menu_dict.py')
VIEWS_DIR = os.path.join(ROOT, 'apps', 'DataTradePlatform', 'src', 'views')

sys.path.insert(0, HERE)

PASS = 0
FAIL = 0
WARN = 0


def ok(name, cond, detail=''):
    global PASS, FAIL
    if cond:
        PASS += 1
        print(f'  [PASS] {name}')
    else:
        FAIL += 1
        print(f'  [FAIL] {name}  {detail}')


def warn(name, detail=''):
    global WARN
    WARN += 1
    print(f'  [WARN] {name}  {detail}')


def load_gen():
    spec = importlib.util.spec_from_file_location('gmd', GEN_PY)
    gmd = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(gmd)
    return gmd


class P1:
    def __init__(self, db):
        self.db = db
        self.env = dict(os.environ, PGPASSWORD=os.environ.get('TS_DB_PASSWORD', 'trustspace123'))

    def q(self, sql):
        r = subprocess.run(['psql', '-h', os.environ.get('TS_DB_HOST', 'localhost'), '-U', os.environ.get('TS_DB_USER', 'trustspace'),
                            '-d', self.db, '-tA', '-F', '\t', '-c', sql], capture_output=True, text=True, env=self.env)
        if r.returncode != 0:
            raise RuntimeError(r.stderr.strip())
        return [line.split('\t') for line in r.stdout.strip().split('\n') if line]

    def one(self, sql):
        rows = self.q(sql)
        return rows[0][0] if rows and rows[0] else None


def check_sql(a, gmd):
    db = P1(a.p1_db)
    BASE, ECO, SPACE_ROOT = gmd.P1_MENU_BASE, gmd.P1_ECO_ROOT_ID, gmd.p1_menu_id(2000)
    menus = gmd.MENUS
    by_short = {m['id']: m for m in menus}
    rows = {int(r[0]): dict(id=int(r[0]), name=r[1], parent=int(r[2]), order=int(r[3]), path=r[4], component=r[5], type=r[6],
                            perms=r[7], visible=r[8], remark=r[9])
            for r in db.q("select menu_id, menu_name, parent_id, order_num, path, coalesce(component,''), menu_type, coalesce(perms,''), visible, coalesce(remark,'') "
                          f"from sys_menu where menu_id >= {BASE} or menu_id = {ECO}")}

    print('== 1. 行数对账（生成器源 ↔ 一期库）')
    p2_rows = [r for r in rows.values() if r['id'] >= BASE and r['id'] not in (gmd.p1_menu_id(b[0]) for b in gmd.P1_OSS_BUTTONS)]
    ok('二期菜单 / 按钮行数 = MENUS 数 - 1（生态管理根复用一期行）', len(p2_rows) == len(menus) - 1, f'{len(p2_rows)} vs {len(menus) - 1}')
    for t, label in (('M', '目录'), ('C', '页面'), ('F', '按钮')):
        exp = len([m for m in menus if m['type'] == t and m['id'] != gmd.P1_ECO_ROOT_SHORT])
        got = len([r for r in p2_rows if r['type'] == t])
        ok(f'{label}数 {got} = {exp}', got == exp)
    for m in menus:
        if m['id'] == gmd.P1_ECO_ROOT_SHORT:
            continue
        r = rows.get(gmd.p1_menu_id(m['id']))
        if not r:
            ok(f'菜单 {m["id"]} {m["name"]} 存在于一期库', False, 'missing')
            break
        bad = []
        if r['name'] != m['name']:
            bad.append('name')
        if r['parent'] != gmd.p1_menu_id(m['parent']):
            bad.append('parent')
        if r['path'] != (m['path'] or ''):
            bad.append('path')
        if r['perms'] != (m['perms'] or ''):
            bad.append('perms')
        if r['remark'] != f'p2MenuId={m["id"]}':
            bad.append('remark')
        if bad:
            ok(f'菜单 {m["id"]} {m["name"]} 字段一致', False, ','.join(bad))
            break
    else:
        ok('全部二期菜单 name / parent / path / perms / remark(p2MenuId) 与生成器一致', True)
    oss = db.q("select perms, parent_id, menu_id from sys_menu where perms in ('system:oss:query','system:oss:upload','system:oss:download') order by perms")
    oss_parent = db.one("select min(menu_id) from sys_menu where perms='system:oss:list' and menu_type='C'")
    ok('system:oss:query/upload/download 三个按钮存在且挂在一期「文件管理」下', len(oss) == 3 and all(r[1] == oss_parent for r in oss), str(oss))

    print('== 2. 两棵树：根 / parent 链 / 三级结构')
    eco = rows.get(ECO)
    ok(f'「生态管理」复用一期根 {ECO}', bool(eco) and eco['name'] == '生态管理' and eco['path'] == 'ecosystem' and eco['parent'] == 0, str(eco))
    ok('一期根 remark(fouraMenuId=…) 保留', bool(eco) and eco['remark'].startswith('fouraMenuId='), eco and eco['remark'])
    ok('一期原有「需求库」仍在生态管理根下', db.one(f"select count(*) from sys_menu where parent_id={ECO} and path='requirementPool' and menu_id < {BASE}") == '1')
    sp = rows.get(SPACE_ROOT)
    ok(f'「行业空间」根 {SPACE_ROOT} 存在（path space-admin）', bool(sp) and sp['name'] == '行业空间' and sp['path'] == 'space-admin' and sp['parent'] == 0, str(sp))
    orphans = db.one("select count(*) from sys_menu m where m.parent_id <> 0 and not exists (select 1 from sys_menu p where p.menu_id = m.parent_id)")
    ok('全库无孤儿菜单（parent 链完整）', orphans == '0', f'orphans={orphans}')

    def depth(mid):
        d, cur = 0, rows.get(mid)
        while cur and cur['parent'] != 0:
            d += 1
            cur = rows.get(cur['parent'])
            if d > 10:
                break
        return d

    # 例外：两端「工作台」(workbench) 与卖方「我的任务」(3002, task/my) 是根下二级页面（不属于任何二级目录），其按钮随之挂二级；其余页面必须三级
    ROOT_PAGES = {gmd.p1_menu_id(2001), gmd.p1_menu_id(3001), gmd.p1_menu_id(3002)}

    def is_root_page(r):
        return r['id'] in ROOT_PAGES or (r['type'] == 'F' and r['parent'] in ROOT_PAGES)

    bad_depth = []
    for r in p2_rows:
        exp = {'M': (0, 1), 'C': (2,), 'F': (3,)}[r['type']]
        if is_root_page(r):
            exp = {'C': (1,), 'F': (2,)}[r['type']]
        if depth(r['id']) not in exp:
            bad_depth.append((r['id'], r['name'], r['type'], depth(r['id'])))
    ok('三级结构：一级根 / 二级目录 / 三级页面 / 按钮挂三级（工作台 ×2、我的任务 为根下二级页例外）', not bad_depth, str(bad_depth[:5]))
    wb = [r for r in p2_rows if r['type'] == 'C' and depth(r['id']) == 1]
    ok('根下直挂页面仅 两端「工作台」+「我的任务」', sorted(r['path'] for r in wb) == ['task/my', 'workbench', 'workbench'], str([(r['name'], r['path']) for r in wb]))
    my_task = rows.get(gmd.p1_menu_id(3002))
    ok('3002「我的任务」挂生态管理根下，component trustspace/ecoAdmin/task/my/index',
       bool(my_task) and my_task['parent'] == ECO and my_task['component'] == 'trustspace/ecoAdmin/task/my/index' and my_task['type'] == 'C', str(my_task))
    one_level_dirs = [r for r in p2_rows if r['type'] == 'M' and r['parent'] == 0]
    ok('二期新建顶级仅「行业空间」一个（生态管理复用一期）', [r['name'] for r in one_level_dirs] == ['行业空间'], str([r['name'] for r in one_level_dirs]))

    print('== 3. 二级目录 component')
    space_dirs = [r for r in p2_rows if r['type'] == 'M' and r['parent'] == SPACE_ROOT]
    ok(f'行业空间下 {len(space_dirs)} 个二级目录 component = {gmd.P1_SPACE_SHELL}',
       len(space_dirs) == 5 and all(r['component'] == gmd.P1_SPACE_SHELL for r in space_dirs),
       str([(r['name'], r['component']) for r in space_dirs]))
    eco_dirs = [r for r in p2_rows if r['type'] == 'M' and r['parent'] == ECO]
    ok(f'生态管理下 {len(eco_dirs)} 个二级目录 component 为空（ParentView）', len(eco_dirs) == 3 and all(r['component'] == '' for r in eco_dirs),
       str([(r['name'], r['component']) for r in eco_dirs]))
    req_order = int(db.one(f"select order_num from sys_menu where parent_id={ECO} and path='requirementPool'"))
    ok('二期二级目录 order 排在一期「需求库」之后', all(r['order'] > req_order for r in [x for x in p2_rows if x['parent'] == ECO]))

    print('== 4. 角色 / 角色菜单')
    roles = {r[1]: int(r[0]) for r in db.q("select role_id, role_key from sys_role where role_key like 'ts_%'")}
    ok('7 个 ts_* 角色存在', len(roles) == 7 and set(roles) == {r[2] for r in gmd.ROLES}, str(roles))
    admin_id = roles.get('ts_admin', gmd.p1_role_id(11))
    admin_menus = {int(r[0]) for r in db.q(f"select menu_id from sys_role_menu where role_id={admin_id}")}
    # 3002「我的任务」是卖方 / 服务商专属页（生成器 roles=SELLER_LIKE），不在 ts_admin 的"全部目录 / 页面"口径内
    tree_nodes = {r['id'] for r in p2_rows if r['type'] in ('M', 'C') and r['id'] != gmd.p1_menu_id(3002)} | {ECO}
    ok('ts_admin 拥有两棵树全部目录 / 页面（含复用的生态管理根；不含卖方专属「我的任务」）', tree_nodes <= admin_menus, str(sorted(tree_nodes - admin_menus)[:5]))
    ok('ts_admin 可见「行业空间」「生态管理」两个一级', SPACE_ROOT in admin_menus and ECO in admin_menus)
    my_task_roles = {int(r[0]) for r in db.q(f"select role_id from sys_role_menu where menu_id={gmd.p1_menu_id(3002)}")}
    ok('3002「我的任务」仅 ts_seller / ts_service_provider 可见（ts_admin / ts_manager 等 ALL_STAFF 不可见）',
       my_task_roles == {roles['ts_seller'], roles['ts_service_provider']}, str(sorted(my_task_roles)))
    for key in ('ts_seller', 'ts_service_provider'):
        ok(f'{key} 同时拥有「我的任务」的祖先「生态管理」根（否则 getRouters 不出树）', (roles[key], ECO) in {(int(r[0]), int(r[1])) for r in db.q(f"select role_id, menu_id from sys_role_menu where role_id={roles[key]} and menu_id={ECO}")})
    # role 17 用户端：仅 oss×3 + message query/read 两个按钮，不含任何 M / C 菜单（PRD：不进运营平台，getRouters 应为空）
    p17 = sorted(r[0] for r in db.q(f"select coalesce(m.perms, '<' || m.menu_type || ':' || m.menu_name || '>') from sys_role_menu rm join sys_menu m on m.menu_id=rm.menu_id where rm.role_id={roles['ts_portal_user']}"))
    ok('ts_portal_user(17) 权限集 = system:oss:download/query/upload + ts:message:query/read，且无任何目录 / 页面',
       p17 == ['system:oss:download', 'system:oss:query', 'system:oss:upload', 'ts:message:query', 'ts:message:read'], str(p17))
    expected_pairs = {(gmd.p1_role_id(rid), gmd.p1_menu_id(mid)) for rid, mid in gmd.p1_role_menu_pairs() if mid not in (b[0] for b in gmd.P1_OSS_BUTTONS)}
    got_pairs = {(int(r[0]), int(r[1])) for r in db.q(f"select role_id, menu_id from sys_role_menu where role_id in ({','.join(str(v) for v in roles.values())}) and menu_id >= {BASE} or menu_id = {ECO}")}
    got_pairs = {p for p in got_pairs if p[1] not in (gmd.p1_menu_id(b[0]) for b in gmd.P1_OSS_BUTTONS)}
    ok('sys_role_menu 与生成器 roles 位图 / 最小菜单集完全一致', expected_pairs == got_pairs,
       f'missing={sorted(expected_pairs - got_pairs)[:3]} extra={sorted(got_pairs - expected_pairs)[:3]}')
    for key in ('ts_seller', 'ts_service_provider'):
        rid = roles.get(key)
        pages = {int(r[0]) for r in db.q(f"select m.menu_id from sys_role_menu rm join sys_menu m on m.menu_id=rm.menu_id where rm.role_id={rid} and m.menu_type='C'")}
        exp_pages = {gmd.p1_menu_id(p) for p in gmd.SELLER_MIN_PAGES}
        ok(f'{key} 最小菜单集页面 = 上架管理 / 消息中心 / 任务协同', pages == exp_pages, str(sorted(pages)))
        audit = db.one(f"select count(*) from sys_role_menu rm join sys_menu m on m.menu_id=rm.menu_id where rm.role_id={rid} and m.perms like 'ts:shelfAudit:%'")
        ok(f'{key} 不含上下架审批权限', audit == '0', audit)
        oss_cnt = db.one(f"select count(*) from sys_role_menu rm join sys_menu m on m.menu_id=rm.menu_id where rm.role_id={rid} and m.perms in ('system:oss:query','system:oss:upload','system:oss:download')")
        ok(f'{key} 拥有附件 query/upload/download', oss_cnt == '3', oss_cnt)
    ok('sys_user_role 未被交付脚本触碰（脚本不含 sys_user_role 语句）',
       'sys_user_role' not in open(os.path.join(ROOT, 'backend', 'script', 'sql', 'phase1', '04_phase1_menu_role.sql'), encoding='utf-8').read().split('-- ---------------- 1.')[1])

    print('== 5. 一期原有行不受影响')
    ok('一期原有菜单 212 行仍在（menu_id < 偏移段）', db.one(f"select count(*) from sys_menu where menu_id < {BASE}") == '212')
    p1_sql = open(os.path.join(ROOT, 'backend', 'script', 'sql', 'phase1', '02_phase1_sys_menu.sql'), encoding='utf-8').read()
    touched = db.q(f"select menu_id, menu_name, path from sys_menu where menu_id < {BASE} and update_time >= '2026-12-15' and menu_id <> {ECO}")
    ok('除生态管理根外无一期行被更新', not touched, str(touched[:3]))
    ok('02_phase1_sys_menu.sql 原始「生态管理端」行仍可追溯（path ecosystem）', "'ecosystem'" in p1_sql)

    print('== 6. 字典')
    dt = int(db.one("select count(*) from sys_dict_type where dict_type like 'ts_%'"))
    dd = int(db.one("select count(*) from sys_dict_data where dict_type like 'ts_%'"))
    ok(f'ts_* 字典类型 {dt} = DICTS {len(gmd.DICTS)}', dt == len(gmd.DICTS))
    ok(f'ts_* 字典项 {dd} = {sum(len(d[2]) for d in gmd.DICTS)}', dd == sum(len(d[2]) for d in gmd.DICTS))
    for need in ('ts_source_channel', 'ts_follow_type', 'ts_capability_type', 'ts_task_type', 'ts_demand_type', 'ts_demand_status', 'ts_qual_status'):
        ok(f'Excel 所需字典 {need} 存在', db.one(f"select count(*) from sys_dict_type where dict_type='{need}'") == '1')
    ok('字典 ID 全部位于 2130500… 偏移段', db.one(f"select count(*) from sys_dict_data where dict_type like 'ts_%' and dict_code < {gmd.P1_DICT_BASE}") == '0')
    ok('无重复 dict_type（一期 / 二期）', db.one("select count(*) from (select dict_type from sys_dict_type group by dict_type having count(*) > 1) t") == '0')

    print('== 7. 页面 component 文件存在性（WC / WD 合入前允许缺失）')
    missing = []
    comps = sorted({r['component'] for r in p2_rows if r['type'] in ('C', 'M') and r['component']})
    for c in comps:
        if not os.path.exists(os.path.join(VIEWS_DIR, c + '.vue')):
            missing.append(c)
    if missing:
        warn(f'{len(missing)}/{len(comps)} 个 component 文件尚不存在于 apps/DataTradePlatform/src/views/（WC/WD 合入后应为 0）', ', '.join(missing[:6]) + (' …' if len(missing) > 6 else ''))
    else:
        ok(f'{len(comps)} 个 component 文件全部存在', True)

    print('== 8. 三级清单（名称 / path / component）')
    def dump(root_id, prefix):
        for d in sorted([r for r in rows.values() if r['parent'] == root_id and r['type'] == 'M'], key=lambda x: x['order']):
            print(f'    {prefix}/{d["path"]}  [{d["name"]}]  component={d["component"] or "(ParentView)"}')
            for p in sorted([r for r in rows.values() if r['parent'] == d['id'] and r['type'] == 'C'], key=lambda x: x['order']):
                btn = len([r for r in rows.values() if r['parent'] == p['id'] and r['type'] == 'F'])
                print(f'        {prefix}/{d["path"]}/{p["path"]}  [{p["name"]}{"(隐藏)" if p["visible"] == "1" else ""}]  {p["component"]}  按钮 {btn}')
        for p in sorted([r for r in rows.values() if r['parent'] == root_id and r['type'] == 'C'], key=lambda x: x['order']):
            print(f'    {prefix}/{p["path"]}  [{p["name"]}]  {p["component"]}  （二级页面{"，一期原有" if p["id"] < BASE else ""}）')
    print(f'  行业空间 (/space-admin, id {SPACE_ROOT})')
    dump(SPACE_ROOT, '/space-admin')
    print(f'  生态管理 (/ecosystem, id {ECO}, 复用一期)')
    dump(ECO, '/ecosystem')


def check_api(a):
    from smoke_space_flow import Client  # noqa: E402
    print('== 9. API：GET /system/menu/getRouters（ts_admin）')
    c = Client(a.base, a.redis_pwd)
    c.login('ts_admin', 'admin123')
    r = c.get('/system/menu/getRouters')
    ok('getRouters 200', r.get('code') == 200, str(r)[:200])
    routers = r.get('data') or []
    top = {x.get('meta', {}).get('title'): x for x in routers}
    for name in ('行业空间', '生态管理'):
        node = top.get(name)
        ok(f'顶级含「{name}」', node is not None, str(list(top)))
        if not node:
            continue
        dirs = [ch for ch in node.get('children', []) if ch.get('children')]
        pages = [p for d in dirs for p in d.get('children', [])]
        ok(f'「{name}」为三级树：二级目录 {len(dirs)} 个、三级页面 {len(pages)} 个', len(dirs) >= 3 and len(pages) >= 5)
        comps = [p.get('component') for p in pages if p.get('component')]
        ok(f'「{name}」三级页面 component 全部为 trustspace/**', comps and all(str(x).startswith('trustspace/') for x in comps), str(comps[:3]))
    src = 'p1（一期库）' if any(str(x.get('path', '')) == '/ecosystem' or x.get('meta', {}).get('title') == '生态管理' and x.get('path') == '/ecosystem' for x in routers) else 'master（项目库，架构师切 p1 后变为一期库）'
    print(f'  [INFO] getRouters 当前数据源判定：{src}')

    def walk(nodes):
        for n in nodes or []:
            yield n
            yield from walk(n.get('children'))

    def titles(routers):
        return {str(n.get('meta', {}).get('title', '')) for n in walk(routers)}

    print('== 10. API：getRouters 角色差异（ts_seller / ts_manager1 / ts_portal）')
    # /auth/code 限流 10 次 / 分钟，Client.captcha 已带退避；三个账号连续登录在限额内
    s = Client(a.base, a.redis_pwd); s.login('ts_seller', 'admin123')
    rs = s.get('/system/menu/getRouters'); ts = titles(rs.get('data'))
    ok('ts_seller(15) getRouters 200', rs.get('code') == 200, str(rs)[:160])
    ok('ts_seller 可见「我的任务」(3002)', '我的任务' in ts, str(sorted(ts))[:200])
    ok('ts_seller 可见「生态管理」根（我的任务的父级）', '生态管理' in ts)
    ok('ts_seller 最小菜单集：可见 上架管理 / 消息中心 / 任务协同，不可见 空间创建申请 / 需求库(二期) / 线索管理',
       {'上架管理', '消息中心', '任务协同'} <= ts and not ({'空间创建申请', '线索管理', '需求超市'} & ts), str(sorted(ts))[:300])
    m1 = Client(a.base, a.redis_pwd); m1.login('ts_manager1', 'admin123')
    rm = m1.get('/system/menu/getRouters'); tm = titles(rm.get('data'))
    ok('ts_manager1(13) getRouters 200', rm.get('code') == 200, str(rm)[:160])
    ok('ts_manager1 不可见「我的任务」', '我的任务' not in tm)
    ok('ts_manager1 可见「行业空间」「生态管理」两棵树', {'行业空间', '生态管理', '需求域', '商机管理'} <= tm, str(sorted(tm))[:200])
    p = Client(a.base, a.redis_pwd); p.login('ts_portal', 'admin123')
    rp = p.get('/system/menu/getRouters')
    ok('ts_portal(17) getRouters 200', rp.get('code') == 200, str(rp)[:160])
    ok('ts_portal getRouters 为空（无任何目录 / 页面，不进运营平台）', (rp.get('data') or []) == [], str(rp.get('data'))[:160])
    info = p.get('/system/user/getInfo')
    perms = set(info.get('data', {}).get('permissions') or [])
    ok('ts_portal getInfo.permissions = oss query/upload/download + message query/read',
       perms == {'system:oss:query', 'system:oss:upload', 'system:oss:download', 'ts:message:query', 'ts:message:read'}, str(sorted(perms)))
    ok('ts_portal 可读 /trustspace/message/list，不可 publish',
       p.get('/trustspace/message/list', pageNum=1, pageSize=1).get('code') == 200
       and p.post('/trustspace/message/publish', {'title': 'x', 'content': 'x', 'msgType': 'NOTICE'}).get('code') == 403)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--p1-db', default=os.environ.get('TS_P1_DB_NAME', 'trustspace_p1'))
    ap.add_argument('--api', action='store_true', help='另经二期后端 getRouters 校验（需后端 8080 运行）')
    ap.add_argument('--base', default=os.environ.get('TS_BASE', 'http://localhost:8080'))
    ap.add_argument('--redis-pwd', default=os.environ.get('TS_REDIS_PASSWORD', 'trustspace123'))
    a = ap.parse_args()
    gmd = load_gen()
    check_sql(a, gmd)
    if a.api:
        try:
            check_api(a)
        except Exception as e:  # 后端未起 / 登录失败视为 FAIL（--api 为显式要求）
            ok('API 校验执行', False, repr(e))
    print(f'\n== 结果：PASS {PASS} / FAIL {FAIL} / WARN {WARN}')
    sys.exit(1 if FAIL else 0)


if __name__ == '__main__':
    main()
