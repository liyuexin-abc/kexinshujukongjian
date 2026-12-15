#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
标题：      backend/script/sql/phase1/gen_phase1_schema.py
功能：      由《trustspace-dt-cloud-库表说明.md》（一期主库 89 张表）生成一期模拟库 DDL 01_phase1_schema.sql，
            并把甲方提供的 sys_menu.sql（一期菜单真实数据）规整为 02_phase1_sys_menu.sql（去 public. 前缀 + 先清后插）。
说明：      类型映射：BIGINT→int8 INTEGER→int4 SMALLINT→int2 VARCHAR→varchar VARCHAR(n)→varchar(n) TEXT→text
            TIMESTAMP→timestamp NUMERIC[(p,s)]→numeric DOUBLE→float8 BOOLEAN→bool CHAR(1)→char(1)；
            主键 = 含义以「主键」开头的字段（关联表无主键则不建）。所有表/列加 comment。PG / 金仓均可执行。
            用法：python3 gen_phase1_schema.py <库表说明.md> <sys_menu.sql>
版本：v1.0   创建：AI研发（架构师）   日期：2026-12-14
"""
import re, sys, os

DOC = sys.argv[1] if len(sys.argv) > 1 else '/home/user/uploaded_files/trustspace-dt-cloud-库表说明.md'
MENU = sys.argv[2] if len(sys.argv) > 2 else '/home/user/uploaded_files/sys_menu.sql'
OUT = os.path.dirname(os.path.abspath(__file__))

TYPE_MAP = {'BIGINT': 'int8', 'INTEGER': 'int4', 'SMALLINT': 'int2', 'TEXT': 'text', 'TIMESTAMP': 'timestamp',
            'NUMERIC': 'numeric', 'DOUBLE': 'float8', 'BOOLEAN': 'bool', 'VARCHAR': 'varchar', 'DATE': 'date'}

def map_type(t):
    t = t.strip().upper()
    m = re.match(r'^(VARCHAR|CHAR|NUMERIC)\((\d+(?:,\d+)?)\)$', t)
    if m:
        return f'{m.group(1).lower()}({m.group(2)})'
    return TYPE_MAP.get(t, 'varchar')

# 源文档中列名缺失（写成反斜杠）的两处，按含义补名并在 docs/13 登记，待甲方确认真实列名
COL_FIX = {('industry_category', '\\'): 'level', ('bill_usage_detail', '\\'): 'usage_amount'}

def q(s):
    return s.replace("'", "''")

txt = open(DOC, encoding='utf-8').read().replace('\r', '')
# 目录区的分组说明：表名 -> 中文说明
desc = dict(re.findall(r'^\| \[(\w+)\]\(#\w+\) \| ([^|]+) \|$', txt, re.M))
sections = re.split(r'\n### ', txt)[1:]
lines = ["-- =====================================================================",
         "-- 山西（太原）可信数据空间 · 一期模拟库（trustspace-dt-cloud 主库镜像，89 张表）",
         "-- 文件：01_phase1_schema.sql  ※ 由 phase1/gen_phase1_schema.py 依《库表说明.md》生成，禁止手改",
         "-- 版本：v1.0   创建：AI研发（架构师）   日期：2026-12-14",
         "-- 用途：二期后端第二数据源（只读查询）；写操作一律走一期 API。",
         "-- =====================================================================", ""]
count = 0
for s in sections:
    name = s.split('\n', 1)[0].strip()
    cols = re.findall(r'^\| `([^`]+)` \| ([^|]+) \| (.*?) \|$', s, re.M)
    if not cols:
        continue
    cols = [(COL_FIX.get((name, c), c), t, m) for c, t, m in cols]
    count += 1
    pks = [c for c, t, m in cols if m.strip().startswith('主键')]
    # 关联表为复合主键（文档仅标注首列）：按 RuoYi 约定补全
    COMPOSITE = {'sys_user_role': ['user_id', 'role_id'], 'sys_role_menu': ['role_id', 'menu_id'], 'sys_role_dept': ['role_id', 'dept_id'],
                 'sys_user_post': ['user_id', 'post_id']}
    if name in COMPOSITE:
        pks = COMPOSITE[name]
    lines.append(f'-- {name}  {desc.get(name, "").strip()}')
    lines.append(f'drop table if exists {name};')
    lines.append(f'create table {name} (')
    body = [f'    {c:<28} {map_type(t)}' for c, t, m in cols]
    if pks:
        body.append(f'    primary key ({", ".join(pks)})')
    lines.append(',\n'.join(body))
    lines.append(');')
    lines.append(f"comment on table {name} is '{q(desc.get(name, name).strip())}';")
    for c, t, m in cols:
        mm = m.strip()
        if mm:
            lines.append(f"comment on column {name}.{c} is '{q(mm)}';")
    lines.append('')
open(os.path.join(OUT, '01_phase1_schema.sql'), 'w', encoding='utf-8').write('\n'.join(lines))
print('01_phase1_schema.sql tables =', count)

# sys_menu：去 public. 前缀；先清空再插入（一期真实数据为准）
menu_lines = ["-- =====================================================================",
              "-- 一期菜单真实数据（甲方提供 sys_menu.sql，2026-12-14）→ 一期模拟库 sys_menu",
              "-- 文件：02_phase1_sys_menu.sql  ※ 由 phase1/gen_phase1_schema.py 规整（去 public. 前缀，先清后插）",
              "-- =====================================================================",
              "delete from sys_menu;"]
n = 0
for l in open(MENU, encoding='utf-8'):
    l = l.strip()
    if l.startswith('INSERT INTO'):
        menu_lines.append(l.replace('INSERT INTO public.sys_menu', 'insert into sys_menu', 1))
        n += 1
open(os.path.join(OUT, '02_phase1_sys_menu.sql'), 'w', encoding='utf-8').write('\n'.join(menu_lines) + '\n')
print('02_phase1_sys_menu.sql rows =', n)
