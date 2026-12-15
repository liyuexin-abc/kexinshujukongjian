#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
=====================================================================
标题：  backend/script/sql/phase1/gen_phase1_seed.py
功能：  R12 WA · 一期模拟库种子生成器 → 03_phase1_seed.sql
说明：  把二期 06_seed.sql 中 gen_p1() 产出的 ts_p1_* 镜像数据（7 行业 × 主体 5 / 资源 6 / 产品 6 + 240 单 + 买方主体）
        改写为一期真实表 insert（dt_company_auth_apply / data_resource / data_product / trader_order / industry_category），
        并把 06_seed.sql 的 sys_dept / sys_user / sys_user_role、04_menu_role.sql 的 sys_role、05_dict.sql 的 sys_dict_*
        原样搬入一期模拟库（sys_user 补 enroll_type / person_or_company / identity_id），另补 RuoYi 基础行（admin / 部门 100~109 / superadmin）。
        ★ 直接解析 06/04/05 的 insert 语句而非重新随机生成，保证 ID 与 ts_shelf_item.obj_id / ts_prd_space_rel 等引用完全一致。
        输出 PG / 金仓兼容 SQL（delete-then-insert，可重复执行）。
用法：  python3 gen_phase1_seed.py   （先执行 ../trustspace/gen/gen_seed.py 以保证 06_seed.sql 最新）
版本：  v2.1.0   创建信息：AI研发（WA）  2026-12-15
修改记录：2026-12-15 WA 初版
=====================================================================
"""
import json
import os
import re
from datetime import datetime, timedelta

HERE = os.path.dirname(os.path.abspath(__file__))
TS = os.path.join(HERE, '..', 'trustspace')
OUT = os.path.join(HERE, '03_phase1_seed.sql')
PWD = '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2'  # admin123
IND_NAME = {'FIN': '金融', 'CUL': '文旅', 'MED': '医疗健康', 'IND': '工业能源', 'GEO': '地理时空', 'MET': '气象', 'LOG': '物流运输'}
IND_CODES = list(IND_NAME)
CAT_L2 = ['基础数据', '业务数据', '统计数据', '监测数据']
PRODUCT_TYPE = {'API': '02', 'DATASET': '01', 'REPORT': '04', 'MODEL': '03'}
DELIVERY = {'API接口': '03', '文件下载': '01', '隐私计算': '02'}
ORDER_STATUS = {'FINISHED': (9, '1'), 'DELIVERING': (9, '2'), 'PAID': (5, '0'), 'CREATED': (0, '0'), 'CLOSED': (-2, '0')}

LINES, COUNTS = [], {}


class Raw(str):
    """SQL 原样表达式（如 now()）"""


def q(v):
    if v is None:
        return 'null'
    if isinstance(v, Raw):
        return str(v)
    if isinstance(v, bool):
        return 'true' if v else 'false'
    if isinstance(v, (int, float)):
        return str(v)
    if isinstance(v, datetime):
        return "'" + v.strftime('%Y-%m-%d %H:%M:%S') + "'"
    if isinstance(v, (dict, list)):
        v = json.dumps(v, ensure_ascii=False)
    return "'" + str(v).replace("'", "''") + "'"


def ins(table, **cols):
    LINES.append(f"insert into {table} ({', '.join(cols)}) values ({', '.join(q(v) for v in cols.values())});")
    COUNTS[table] = COUNTS.get(table, 0) + 1


def section(t):
    LINES.extend(['', f'-- ===================== {t} ====================='])


# ----------------------------------------------------------------------------- SQL insert 解析
def split_values(s):
    """解析 values(...) 内部：'..'(含 '' 转义) / null / 数字 / now() / true|false"""
    out, i, n = [], 0, len(s)
    while i < n:
        while i < n and s[i] in ' \t\n':
            i += 1
        if i >= n:
            break
        if s[i] == "'":
            j, buf = i + 1, []
            while j < n:
                if s[j] == "'":
                    if j + 1 < n and s[j + 1] == "'":
                        buf.append("'")
                        j += 2
                        continue
                    break
                buf.append(s[j])
                j += 1
            out.append(''.join(buf))
            i = j + 1
        else:
            j = i
            depth = 0
            while j < n and (s[j] != ',' or depth > 0):
                depth += {'(': 1, ')': -1}.get(s[j], 0)
                j += 1
            tok = s[i:j].strip()
            i = j
            if tok.lower() == 'null':
                out.append(None)
            elif tok.lower() in ('true', 'false'):
                out.append(tok.lower() == 'true')
            elif re.fullmatch(r'-?\d+', tok):
                out.append(int(tok))
            elif re.fullmatch(r'-?\d+\.\d+', tok):
                out.append(float(tok))
            else:
                out.append(Raw(tok))
        while i < n and s[i] in ' \t\n':
            i += 1
        if i < n and s[i] == ',':
            i += 1
    return out


INS_RE = re.compile(r"^insert into (\w+) \(([^)]*)\) values \((.*)\);$", re.I)
INS_POS_RE = re.compile(r"^insert into (\w+) values\s*\((.*)\);$", re.I)


def parse_named(path, tables):
    rows = {t: [] for t in tables}
    with open(path, encoding='utf-8') as f:
        for line in f:
            m = INS_RE.match(line.strip())
            if not m or m.group(1) not in rows:
                continue
            cols = [c.strip() for c in m.group(2).split(',')]
            vals = split_values(m.group(3))
            assert len(cols) == len(vals), (path, line[:80])
            rows[m.group(1)].append(dict(zip(cols, vals)))
    return rows


def parse_dt(v):
    return datetime.strptime(v, '%Y-%m-%d %H:%M:%S') if isinstance(v, str) and len(v) == 19 else None


# ----------------------------------------------------------------------------- 0. 基础 sys_*
def gen_sys(seed, menu_role, dict_sql):
    section('0. RuoYi 基础行（admin / 部门 / superadmin）+ 二期 sys_dept / sys_user / sys_role / sys_dict_*')
    for t in ['sys_user_role', 'sys_role_dept', 'sys_user', 'sys_dept', 'sys_dict_data', 'sys_dict_type']:
        LINES.append(f'delete from {t};')
    LINES.append('delete from sys_role where role_id in (1, 3, 4) or role_id between 11 and 17;')
    LINES.append("delete from sys_role_menu where role_id in (1, 3, 4) or role_id between 11 and 17;")
    now = datetime.now().replace(microsecond=0)
    for did, pid, anc, name, order in [(100, 0, '0', '山西可信数据空间', 0), (101, 100, '0,100', '太原运营中心', 1), (103, 101, '0,100,101', '研发部门', 1),
                                       (104, 101, '0,100,101', '市场部门', 2)]:
        ins('sys_dept', dept_id=did, tenant_id='000000', parent_id=pid, ancestors=anc, dept_name=name, order_num=order, status='0', del_flag='0',
            create_dept=103, create_by=1, create_time=now)
    ins('sys_user', user_id=1, tenant_id='000000', dept_id=103, user_name='admin', nick_name='超级管理员', user_type='sys_user', email='admin@trustspace.cn',
        phonenumber='15888888888', sex='1', password=PWD, status='0', del_flag='0', login_ip='127.0.0.1', login_date=now, remark='管理员',
        person_or_company='1', enroll_type='0', verification='1', create_dept=103, create_by=1, create_time=now)
    ins('sys_role', role_id=1, tenant_id='000000', role_name='超级管理员', role_key='superadmin', role_sort=1, data_scope='1', menu_check_strictly=True,
        dept_check_strictly=True, status='0', del_flag='0', create_dept=103, create_by=1, create_time=now, remark='超级管理员')
    ins('sys_user_role', user_id=1, role_id=1)
    # 二期部门（06_seed）
    for r in seed['sys_dept']:
        ins('sys_dept', **r)
    # 二期用户：补一期专有列；ts_seller(1006) / ts_provider(1007) 绑定主体 60001 / 60003（与 06 ts_partner.account_user_id 一致）
    ident = {1006: 'ID60001', 1007: 'ID60003'}
    for r in seed['sys_user']:
        uid = r['user_id']
        r = dict(r, person_or_company='1', enroll_type='0', verification='1', identity_id=ident.get(uid))
        ins('sys_user', **r)
    for r in seed['sys_user_role']:
        ins('sys_user_role', **r)
    for r in menu_role['sys_role']:
        ins('sys_role', **r)
    # 角色-菜单：一期库 sys_menu 为一期真实菜单（02），二期菜单 / 角色菜单由 WB 交付脚本写入 → 此处只保留超级管理员
    for r in dict_sql['sys_dict_type']:
        ins('sys_dict_type', **r)
    for r in dict_sql['sys_dict_data']:
        ins('sys_dict_data', **r)
    # 基础字典（RuoYi 内置 sys_* 字典，positional insert → 列名化）
    pos = {'sys_dict_type': ['dict_id', 'tenant_id', 'dict_name', 'dict_type', 'create_dept', 'create_by', 'create_time', 'update_by', 'update_time', 'remark'],
           'sys_dict_data': ['dict_code', 'tenant_id', 'dict_sort', 'dict_label', 'dict_value', 'dict_type', 'css_class', 'list_class', 'is_default',
                             'create_dept', 'create_by', 'create_time', 'update_by', 'update_time', 'remark']}
    with open(os.path.join(HERE, '..', 'postgres', 'postgres_ry_vue_5.X.sql'), encoding='utf-8') as f:
        for line in f:
            m = INS_POS_RE.match(line.strip())
            if m and m.group(1) in pos:
                vals = split_values(m.group(2))
                ins(m.group(1), **dict(zip(pos[m.group(1)], vals)))


# ----------------------------------------------------------------------------- 1. 主体 / 行业分类
def gen_subject(p1):
    section('1. 主体 dt_company_auth_apply（apply_id = 原 subject_id，identity_id = ID+subject_id）')
    LINES.append('delete from dt_company_auth_apply where apply_id between 60001 and 60999;')
    LINES.append('delete from dt_person_auth_apply where apply_id between 60001 and 60999;')
    for r in p1['ts_p1_subject']:
        sid = r['subject_id']
        prov = r['subject_type'] in ('DATA_TRADER',)
        serv = r['subject_type'] == 'DATA_SERVICE'
        ins('dt_company_auth_apply', apply_id=sid, identity_id=f'ID{sid}', approve_type='0', user_type='1', org_name=r['subject_name'], credit_code=r['credit_code'],
            org_type='有限责任公司', establish_date=r.get('register_date'), registered_address=f"{r.get('region_province') or '山西省'}{r.get('region_city') or '太原市'}",
            industry_type=r.get('industry_name'), company_text=r.get('intro'), legal_rep_name=r.get('legal_person'), legal_rep_phone=r.get('contact_phone'),
            logo=str(r['logo_oss_id']) if r.get('logo_oss_id') else None, consumer_certified='1', provider_certified='1' if prov else '0',
            service_certified='1' if serv else '0', auth_status='1', del_flag='0', create_dept=103, create_by=1,
            create_time=parse_dt(r.get('create_time')), update_time=parse_dt(r.get('update_time')))
    section('1.1 行业分类 industry_category（二期 7 行业 → 两级）')
    LINES.append('delete from industry_category where id between 9001 and 9999;')
    for i, code in enumerate(IND_CODES, 1):
        ins('industry_category', id=9000 + i, code=code, name=IND_NAME[code], parent_id=None, level=1, sort=i, del_flag='0')
        for j, l2 in enumerate(CAT_L2, 1):
            ins('industry_category', id=9000 + i * 10 + j + 100, code=f'{code}{j:02d}', name=l2, parent_id=9000 + i, level=2, sort=j, del_flag='0')


def cat_id(code, l2):
    return 9000 + (IND_CODES.index(code) + 1) * 10 + CAT_L2.index(l2) + 1 + 100


# ----------------------------------------------------------------------------- 2. 资源 / 产品
def gen_resource(p1):
    section('2. 资源 data_resource（上架 = register_status 02 + status 1）')
    LINES.append('delete from data_resource where resource_id between 61001 and 61999;')
    fields = {}
    for f in p1['ts_p1_resource_field']:
        fields.setdefault(f['resource_id'], []).append({'name': f['field_name'], 'type': f['field_type'], 'desc': f['field_desc'], 'sensitive': f['is_sensitive']})
    fmt = {'DATASET': 'KingbaseES', 'API': 'api', 'FILE': 'xlsx'}
    for r in p1['ts_p1_resource']:
        on = r['shelf_status'] == 'ON'
        ins('data_resource', resource_id=r['resource_id'], resource_no=r['resource_code'], cat_id=cat_id(r['industry_code'], r['category_l2']), industry=r['industry_code'],
            resource_name=r['resource_name'], identity_id=f"ID{r['subject_id']}", resource_owner=r['subject_name'], contacter=r.get('provider_name'),
            contact_information=r.get('provider_contact'), resource_abstract=r.get('business_desc'), resource_format=fmt.get(r['resource_type'], 'xlsx'),
            item_list_str=fields.get(r['resource_id'], []), data_source='01', personal_information=1 if r['security_level'] in ('SENSITIVE', 'CORE') else 0,
            register_status='02' if on else '03', status='1', del_flag='0', register_time=parse_dt(r.get('create_time')),
            create_dept=103, create_by=1, create_time=parse_dt(r.get('create_time')), update_time=parse_dt(r.get('update_time')))


def gen_product(p1):
    section('3. 产品 data_product（上架 = list_status 2）')
    LINES.append('delete from data_product where prod_id between 63001 and 63999;')
    for r in p1['ts_p1_product']:
        on = r['shelf_status'] == 'ON'
        ins('data_product', prod_id=r['product_id'], prod_no=r['product_code'], product_name=r['product_name'], product_type=PRODUCT_TYPE[r['product_type']],
            data_subject=r.get('spec_desc'), identity_id=f"ID{r['subject_id']}", industry=r['industry_code'], industry_id=r['industry_code'], provider_name=r['subject_name'],
            product_region=r.get('data_scope'), description=r.get('product_desc'), text_introduction=r.get('product_desc'), delivery_method=DELIVERY.get(r['delivery_mode'], '01'),
            pricing_way=r['price_type'], pricing_amount=r.get('price'), pricing_unit=r.get('price_unit'), list_status='2' if on else '0', list_time=parse_dt(r.get('update_time')),
            register_status='1', change_description=r.get('version'), del_flag='0', create_dept=103, create_by=1,
            create_time=parse_dt(r.get('create_time')), update_time=parse_dt(r.get('update_time')))


# ----------------------------------------------------------------------------- 3. 订单
def gen_order(p1):
    section('4. 订单 trader_order（状态映射 FINISHED→9+交付1 / DELIVERING→9+交付2 / PAID→5 / CREATED→0 / CLOSED→-2）')
    LINES.append('delete from trader_order where order_id between 70001 and 79999;')
    prod = {r['product_id']: r for r in p1['ts_p1_product']}
    subj = {r['subject_id']: r['subject_name'] for r in p1['ts_p1_subject']}
    for r in p1['ts_p1_order']:
        st, dl = ORDER_STATUS[r['order_status']]
        p = prod.get(r['product_id'], {})
        ot = parse_dt(r.get('order_time'))
        ins('trader_order', order_id=r['order_id'], order_no=r['order_no'], product_id=r['product_id'], product_no=p.get('product_code'), product_name=r['product_name'],
            product_type=PRODUCT_TYPE.get(p.get('product_type'), '01'), buyer_id=r['buyer_subject'], buyer_name=subj.get(r['buyer_subject'], r.get('buyer_name')),
            seller_company_no=f"ID{r['seller_subject']}", seller_company_name=subj.get(r['seller_subject']), seller_company_type='1', total_amount=r['amount'],
            currency='CNY', order_type='1', order_status=st, delivery_method=DELIVERY.get(p.get('delivery_mode'), '01'), delivery_status=dl,
            delivery_time=parse_dt(r.get('finish_time')), industry_cat_code=r['industry_code'], industry_cat_name=IND_NAME[r['industry_code']],
            up_time=parse_dt(r.get('pay_time')), quantity=1, remark=r.get('region_city'), del_flag='0', create_dept=103, create_by=1,
            create_time=ot, update_time=ot or (datetime.now() - timedelta(days=1)))


def main():
    seed = parse_named(os.path.join(TS, '06_seed.sql'), ['sys_dept', 'sys_user', 'sys_user_role', 'ts_p1_subject', 'ts_p1_resource', 'ts_p1_resource_field',
                                                        'ts_p1_product', 'ts_p1_order'])
    menu_role = parse_named(os.path.join(TS, '04_menu_role.sql'), ['sys_role'])
    dict_sql = parse_named(os.path.join(TS, '05_dict.sql'), ['sys_dict_type', 'sys_dict_data'])
    LINES.extend(['-- ============================================================================',
                  '-- 山西（太原）可信数据空间 · 二期 — 一期模拟库种子（03_phase1_seed.sql，执行于 trustspace_p1）',
                  '-- 由 phase1/gen_phase1_seed.py 生成，请勿手工修改；重新生成：python3 gen_phase1_seed.py',
                  f'-- 生成时间：{datetime.now().replace(microsecond=0)}  来源：06_seed.sql ts_p1_* + sys_*、04 sys_role、05 sys_dict_*',
                  '-- 依赖：01_phase1_schema / 02_phase1_sys_menu 已执行。可重复执行（先 delete 再 insert）。测试账号密码统一 admin123。',
                  '-- ============================================================================', 'begin;'])
    gen_sys(seed, menu_role, dict_sql)
    gen_subject(seed)
    gen_resource(seed)
    gen_product(seed)
    gen_order(seed)
    LINES.extend(['', 'commit;'])
    with open(OUT, 'w', encoding='utf-8') as f:
        f.write('\n'.join(LINES) + '\n')
    for t in sorted(COUNTS):
        print(f'{t:28s} {COUNTS[t]:6d}')
    print(f'-> {os.path.abspath(OUT)}')


if __name__ == '__main__':
    main()
