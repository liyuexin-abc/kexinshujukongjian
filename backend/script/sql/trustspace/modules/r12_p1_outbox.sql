-- =====================================================================
-- 标题：      modules/r12_p1_outbox.sql
-- 功能：      R12 一期写操作暂存箱 ts_p1_outbox（已折入 03_schema_biz.sql §15，本文件供已建库环境幂等补建）。金仓 V8R6 可执行。
-- 版本：v2.1.0   创建：AI研发（架构师）   日期：2026-12-15
-- =====================================================================
create table if not exists ts_p1_outbox (
    outbox_id    int8          not null,
    biz_type     varchar(40)   not null,
    http_method  varchar(10)   not null,
    api_path     varchar(500)  not null,
    body_json    text,
    space_id     int8,
    status       varchar(10)   not null default 'PENDING',
    retry_count  int4          not null default 0,
    last_error   varchar(500),
    result_json  text,
    create_by    int8,
    create_time  timestamp,
    done_time    timestamp,
    primary key (outbox_id)
);
create index if not exists idx_ts_p1_outbox_status on ts_p1_outbox (status, create_time);
