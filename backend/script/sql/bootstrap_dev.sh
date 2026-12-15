#!/usr/bin/env bash
# =====================================================================
# 标题：      backend/script/sql/bootstrap_dev.sh
# 功能：      开发 / 测试环境一键重建两套库（R12 一期融合形态）：
#             ① 项目库 trustspace（master）：RuoYi 基础表 → 二期 01~03 DDL → 04/05/06（菜单 / 字典 / 种子）→ modules/*.sql
#             ② 一期模拟库 trustspace_p1（p1，只读数据源）：89 张一期表 → 一期 sys_menu 212 行
#             ③ 迁移：项目库 8 张 sys_*（dept/user/role/dict_type/dict_data/user_role/role_menu/role_dept）→ p1；
#                二期菜单 / 角色 / 字典（04/05，过渡版；WB 交付 phase1/04、05 后换用）→ p1；然后从项目库删除 9 张重叠表（含 sys_menu）
# 说明：      执行后：登录 / 菜单 / 字典 / 用户 / 角色全部来自 p1（system 模块 Mapper 已 @DS("p1")，写操作被 P1ReadOnlyInterceptor 拦截）；
#             ts_* 业务表在项目库。一期业务表（data_product / trader_order …）在 WA 交付 03_phase1_seed.sql 前为空（页面空态、不报错）。
#             ※ 会 drop 并重建项目库、重置 p1（SKIP_P1_RESET=1 保留 p1 现有数据）；执行前后端需停止（脚本会强断连接）。仅限开发 / 测试环境。
#             环境变量：PGHOST PGPORT PGUSER PGPASSWORD P2_DB(默认 trustspace) P1_DB(默认 trustspace_p1) SKIP_P1_RESET=1
# 版本：v1.0   创建：AI研发（架构师）   日期：2026-12-15
# 修改记录：v1.0 2026-12-15 新建（替代 R12 提示词里手工 psql 串；Worker 环境段统一改为执行本脚本）
# =====================================================================
set -euo pipefail
: "${PGHOST:=127.0.0.1}" "${PGPORT:=5432}" "${PGUSER:=trustspace}" "${PGPASSWORD:=trustspace123}" "${P2_DB:=trustspace}" "${P1_DB:=trustspace_p1}"
export PGPASSWORD
HERE="$(cd "$(dirname "$0")" && pwd)"
psql0() { psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d postgres -v ON_ERROR_STOP=1 -Atq "$@"; }
psql2() { psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$P2_DB" -v ON_ERROR_STOP=1 -q "$@"; }
psql1() { psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$P1_DB" -v ON_ERROR_STOP=1 -q "$@"; }

echo "== 1/4 项目库 $P2_DB：重建（RuoYi 基础脚本非幂等：sys_social / sys_client 无 if not exists）→ 二期 01~06 + modules"
psql0 -c "select pg_terminate_backend(pid) from pg_stat_activity where datname in ('$P2_DB','$P1_DB') and pid <> pg_backend_pid()" >/dev/null
psql0 -c "drop database if exists $P2_DB"
psql0 -c "create database $P2_DB"
psql2 -f "$HERE/postgres/postgres_ry_vue_5.X.sql"
for f in 01_schema_core 02_schema_eco 03_schema_biz 04_menu_role 05_dict 06_seed; do psql2 -f "$HERE/trustspace/$f.sql"; done
for f in "$HERE"/trustspace/modules/*.sql; do psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$P2_DB" -q -f "$f" || echo "   (modules) $f 有警告，忽略"; done

echo "== 2/4 一期模拟库 $P1_DB：89 张一期表 + sys_menu 212 行"
if [ "$(psql0 -c "select 1 from pg_database where datname='$P1_DB'")" != "1" ]; then psql0 -c "create database $P1_DB"; fi
if [ "${SKIP_P1_RESET:-0}" != "1" ]; then
  psql1 -f "$HERE/phase1/01_phase1_schema.sql"
  psql1 -f "$HERE/phase1/02_phase1_sys_menu.sql"
fi

echo "== 3/4 迁移 sys_* → $P1_DB；二期菜单 / 角色 / 字典（过渡版 04/05）→ $P1_DB；删项目库重叠表"
# 过渡：WB 交付 phase1/04_phase1_menu_role.sql + 05_phase1_dict.sql 前，先把项目库版本（短 ID 段 2000~3999，仅 ts_* 字典）导入 p1，范围受限、不碰一期原有行
# 顺序：先导菜单 / 角色 / 字典（04/05 会 delete 二期 ID 段与 7 个角色的 user_role），再迁移 sys_*（只补缺失行，补回 ts_* 用户的角色）
if [ -f "$HERE/phase1/04_phase1_menu_role.sql" ]; then psql1 -f "$HERE/phase1/04_phase1_menu_role.sql"; else psql1 -f "$HERE/trustspace/04_menu_role.sql"; fi
if [ -f "$HERE/phase1/05_phase1_dict.sql" ]; then psql1 -f "$HERE/phase1/05_phase1_dict.sql"; else psql1 -f "$HERE/trustspace/05_dict.sql"; fi
PGHOST="$PGHOST" PGPORT="$PGPORT" PGUSER="$PGUSER" PGPASSWORD="$PGPASSWORD" P2_DB="$P2_DB" P1_DB="$P1_DB" bash "$HERE/phase1/03_migrate_sys_from_p2.sh"
if [ -f "$HERE/phase1/03_phase1_seed.sql" ]; then echo "   导入一期业务种子 03_phase1_seed.sql"; psql1 -f "$HERE/phase1/03_phase1_seed.sql"; fi

echo "== 4/4 校验"
echo "   项目库 sys_* 剩余：$(psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$P2_DB" -Atq -c "select string_agg(tablename, ' ' order by tablename) from pg_tables where schemaname='public' and tablename like 'sys_%'")"
for t in sys_user sys_dept sys_role sys_menu sys_dict_type sys_dict_data sys_user_role sys_role_menu; do
  printf "   p1.%-14s %s\n" "$t" "$(psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$P1_DB" -Atq -c "select count(*) from $t")"
done
echo "   p1 二期菜单（2000~3999）：$(psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$P1_DB" -Atq -c "select count(*) from sys_menu where menu_id between 2000 and 3999")"
echo "done."
