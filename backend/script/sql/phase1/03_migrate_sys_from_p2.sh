#!/usr/bin/env bash
# =====================================================================
# 标题：      backend/script/sql/phase1/03_migrate_sys_from_p2.sh
# 功能：      R12 重叠表迁移：把二期项目库中的 8 张 sys_*（dept / user / role / dict_type / dict_data / user_role / role_menu / role_dept）
#             数据迁入一期（模拟）库 p1（一期已有行以一期为准，仅补二期新增行；sys_menu 由 04 交付脚本处理、此处不迁），然后从项目库删除 9 张重叠表（含 sys_menu）。
# 说明：      仅用于开发 / 测试环境（一期模拟库）。生产环境一期库为真实库，sys_* 由一期维护，只需执行 04_phase1_menu_role_delivery.sql。
#             环境变量：PGHOST PGPORT PGUSER PGPASSWORD P2_DB(默认 trustspace) P1_DB(默认 trustspace_p1)
# 版本：v1.0   创建：AI研发（架构师）   日期：2026-12-15
# =====================================================================
set -euo pipefail
: "${PGHOST:=127.0.0.1}" "${PGPORT:=5432}" "${PGUSER:=trustspace}" "${PGPASSWORD:=trustspace123}" "${P2_DB:=trustspace}" "${P1_DB:=trustspace_p1}"
export PGPASSWORD
psql2() { psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$P2_DB" -v ON_ERROR_STOP=1 -Atq "$@"; }
psql1() { psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$P1_DB" -v ON_ERROR_STOP=1 -Atq "$@"; }
TMP=$(mktemp -d)
declare -A PK=([sys_dept]="dept_id" [sys_role]="role_id" [sys_dict_type]="dict_id" [sys_dict_data]="dict_code" [sys_user]="user_id"
               [sys_user_role]="user_id,role_id" [sys_role_menu]="role_id,menu_id" [sys_role_dept]="role_id,dept_id")
for t in sys_dept sys_role sys_dict_type sys_dict_data sys_user sys_user_role sys_role_menu sys_role_dept; do
  # 列名交集（一期 sys_user 多 4 列：enroll_type / identity_id / person_or_company / verification）
  cols=$(psql2 -c "select string_agg(c2.column_name, ',' order by c2.ordinal_position) from information_schema.columns c2 where c2.table_name='$t'
                    and c2.table_schema='public' and exists (select 1 from information_schema.columns c1 where c1.table_name='$t' and c1.column_name=c2.column_name)")
  p1cols=$(psql1 -c "select string_agg(column_name, ',') from information_schema.columns where table_name='$t' and table_schema='public'")
  cols=$(python3 - "$cols" "$p1cols" <<'PY'
import sys
a=sys.argv[1].split(','); b=set(sys.argv[2].split(',')); print(','.join(c for c in a if c in b))
PY
)
  psql2 -c "\copy (select $cols from $t) to '$TMP/$t.csv' csv"
  where=$(echo "${PK[$t]}" | tr ',' '\n' | sed 's/.*/d.& = s.&/' | paste -sd '&' | sed 's/&/ and /g')
  psql1 <<SQL
create temp table tmp_$t as select $cols from $t where 1=0;
\copy tmp_$t from '$TMP/$t.csv' csv
insert into $t ($cols) select $cols from tmp_$t s where not exists (select 1 from $t d where $where);
SQL
  echo "$t: p2=$(psql2 -c "select count(*) from $t") -> p1=$(psql1 -c "select count(*) from $t")"
done
echo "-- 从项目库删除重叠表（含 sys_menu：二期菜单由 04 交付脚本写入一期库）"
psql2 -c "drop table if exists sys_role_menu, sys_role_dept, sys_user_role, sys_user, sys_role, sys_menu, sys_dict_data, sys_dict_type, sys_dept cascade;"
echo "done. remaining tables in $P2_DB: $(psql2 -c "select count(*) from pg_tables where schemaname='public'")"
rm -rf "$TMP"
