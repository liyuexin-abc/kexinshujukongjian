#!/usr/bin/env bash
# =====================================================================
# 标题：      backend/script/sql/phase1/03_migrate_sys_from_p2.sh
# 功能：      R12 重叠表迁移：把二期项目库中的 9 张 sys_*（dept / user / role / menu / dict_type / dict_data / user_role / role_menu / role_dept）
#             数据迁入一期（模拟）库 p1（一期已有行以一期为准，仅补二期新增行；sys_menu 由 04 交付脚本处理、此处不迁），然后从项目库删除这 9 张表。
# 说明：      仅用于开发 / 测试环境（一期模拟库）。生产环境一期库为真实库，sys_* 由一期维护，只需执行 04_phase1_menu_role_delivery.sql（菜单 / 角色 / 字典交付）。
#             环境变量：PGHOST PGPORT PGUSER PGPASSWORD P2_DB(默认 trustspace) P1_DB(默认 trustspace_p1)
# 版本：v1.0   创建：AI研发（架构师）   日期：2026-12-15
# =====================================================================
set -euo pipefail
: "${PGHOST:=127.0.0.1}" "${PGPORT:=5432}" "${PGUSER:=trustspace}" "${PGPASSWORD:=trustspace123}" "${P2_DB:=trustspace}" "${P1_DB:=trustspace_p1}"
export PGPASSWORD
psql2() { psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$P2_DB" -v ON_ERROR_STOP=1 -Atq "$@"; }
psql1() { psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$P1_DB" -v ON_ERROR_STOP=1 -Atq "$@"; }
TMP=$(mktemp -d)
# 一期库 sys_user 比二期多 4 列（enroll_type / identity_id / person_or_company / verification），按列名交集迁移
for t in sys_dept sys_role sys_dict_type sys_dict_data sys_user sys_user_role sys_role_menu sys_role_dept; do
  cols=$(psql2 -c "select string_agg(c2.column_name, ',' order by c2.ordinal_position) from information_schema.columns c2 join (select column_name from information_schema.columns where table_name='$t') x on x.column_name=c2.column_name where c2.table_name='$t'")
  pk=$(case $t in sys_user_role) echo "user_id, role_id";; sys_role_menu) echo "role_id, menu_id";; sys_role_dept) echo "role_id, dept_id";; sys_dept) echo dept_id;; sys_role) echo role_id;; sys_dict_type) echo dict_id;; sys_dict_data) echo dict_code;; sys_user) echo user_id;; esac)
  psql2 -c "\copy (select $cols from $t) to '$TMP/$t.csv' csv"
  psql1 -c "create temp table tmp_$t as select $cols from $t where 1=0; \copy tmp_$t from '$TMP/$t.csv' csv; insert into $t ($cols) select $cols from tmp_$t on conflict do nothing;" 2>/dev/null || \
  psql1 -c "create temp table tmp_$t as select $cols from $t where 1=0; \copy tmp_$t from '$TMP/$t.csv' csv; insert into $t ($cols) select s.$(echo $cols | sed 's/,/, s./g') from tmp_$t s where not exists (select 1 from $t d where ($(echo "$pk" | sed 's/\([a-z_]*\)/d.\1 = s.\1/g;s/,/ and/g')));"
  echo "$t: p2=$(psql2 -c "select count(*) from $t") -> p1=$(psql1 -c "select count(*) from $t")"
done
echo "-- 从项目库删除重叠表（sys_menu 一并删除：二期菜单由 04 交付脚本写入一期库）"
psql2 -c "drop table if exists sys_role_menu, sys_role_dept, sys_user_role, sys_user, sys_role, sys_menu, sys_dict_data, sys_dict_type, sys_dept cascade;"
echo "done. remaining tables in $P2_DB: $(psql2 -c "select count(*) from pg_tables where schemaname='public'")"
rm -rf "$TMP"
