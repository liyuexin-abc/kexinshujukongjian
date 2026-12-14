-- =====================================================================
-- 标题：      modules/e10_recommend_obj.sql
-- 功能：      E-10 / U-06 门户配置「推荐产品 / 推荐方案」增量建表（已折入 01_schema_core.sql §1.7b，本文件供已建库环境幂等补表）
-- 说明：      仅 int8 / varchar / int4 / timestamp，create table if not exists，金仓 V8R6 可执行。
-- 版本：v2.0.0   创建：AI研发（架构师）   日期：2026-12-14
-- =====================================================================
create table if not exists ts_space_portal_recommend_obj (
    rec_id        int8          not null,
    space_id      int8          not null,
    obj_type      varchar(10)   not null,
    obj_id        int8          not null,
    sort_no       int4          not null default 0,
    create_by     int8,
    create_time   timestamp,
    primary key (rec_id)
);
create unique index if not exists uk_ts_recommend_obj on ts_space_portal_recommend_obj (space_id, obj_type, obj_id);
comment on table  ts_space_portal_recommend_obj          is '子空间门户推荐对象（PRODUCT 一期产品 / SOLUTION 场景方案）';
comment on column ts_space_portal_recommend_obj.obj_type is 'PRODUCT / SOLUTION';
comment on column ts_space_portal_recommend_obj.obj_id   is 'PRODUCT=一期产品 ID（须在本空间在架）/ SOLUTION=ts_solution.solution_id（须已发布）';
