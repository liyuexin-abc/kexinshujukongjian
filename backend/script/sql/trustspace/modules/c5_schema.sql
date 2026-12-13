-- =====================================================================
-- 标题：      modules/c5_schema.sql
-- 功能：      阶段 C.5 增量 DDL：子空间新闻 ts_space_news（F-3 / Q-F3：每子空间一套新闻，门户顶部 tab「新闻中心」）
-- 说明：      金仓兼容（无 jsonb / 数组 / serial）；可重复执行（drop if exists）。执行顺序在 01~06 之后、按文件名顺序。
-- 当前版本：   1.0
-- 创建信息：   AI研发（架构师） 2026-12-13
-- 修改记录：   -
-- =====================================================================
drop table if exists ts_space_news;
create table ts_space_news (
    news_id        int8          not null,
    space_id       int8          not null,
    title          varchar(100)  not null,
    summary        varchar(300),
    cover_oss_id   int8,
    content        text          not null,
    source         varchar(100),
    author         varchar(50),
    publish_time   timestamp,
    top_flag       char(1)       not null default '0',
    read_count     int8          not null default 0,
    publish_status varchar(10)   not null default 'DRAFT',
    del_flag       char(1)       not null default '0',
    create_dept    int8,
    create_by      int8,
    create_time    timestamp,
    update_by      int8,
    update_time    timestamp,
    primary key (news_id)
);
create index idx_ts_space_news_q on ts_space_news (space_id, publish_status, top_flag, publish_time);
comment on table  ts_space_news                is '子空间新闻（每子空间一套；门户「新闻中心」栏目 / 首页资讯区块）';
comment on column ts_space_news.news_id        is '主键（雪花）';
comment on column ts_space_news.space_id       is '所属子空间';
comment on column ts_space_news.title          is '标题';
comment on column ts_space_news.summary        is '摘要（≤300）';
comment on column ts_space_news.cover_oss_id   is '封面图 sys_oss.oss_id（可空）';
comment on column ts_space_news.content        is '正文富文本 HTML（后端 sanitize）';
comment on column ts_space_news.source         is '来源';
comment on column ts_space_news.author         is '作者 / 发布人展示名';
comment on column ts_space_news.publish_time   is '发布时间（首次发布写入；撤回不清空）';
comment on column ts_space_news.top_flag       is '置顶 0/1，同空间 ≤3';
comment on column ts_space_news.read_count     is '阅读量（门户详情 +1 并写 ts_visit_log NEWS）';
comment on column ts_space_news.publish_status is 'DRAFT 草稿 / PUBLISHED 已发布 / OFFLINE 已下线';
comment on column ts_space_news.del_flag       is '0 正常 / 2 删除';
