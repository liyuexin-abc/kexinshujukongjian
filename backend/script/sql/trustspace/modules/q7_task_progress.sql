-- =====================================================================
-- 标题：      modules/q7_task_progress.sql
-- 功能：      Q-7 / P2-06 任务协同进度由受理人填报：ts_task_receiver 增 progress / progress_time（已折入 02_schema_eco.sql，本文件供已建库环境幂等补列）
-- 说明：      add column if not exists；已有行：已提交 / 已完成受理人回填 100。金仓 V8R6 可执行。
-- 版本：v2.0.0   创建：AI研发（架构师）   日期：2026-12-14
-- =====================================================================
alter table ts_task_receiver add column if not exists progress int4 not null default 0;
alter table ts_task_receiver add column if not exists progress_time timestamp;
comment on column ts_task_receiver.progress      is 'Q-7 受理人自填进度 0–100（受理 0 / 提交验收自动 100）；任务进度 = 活跃受理人均值';
comment on column ts_task_receiver.progress_time is '最近一次进度填报时间';
update ts_task_receiver set progress = 100 where status in ('SUBMITTED', 'DONE') and progress < 100;
