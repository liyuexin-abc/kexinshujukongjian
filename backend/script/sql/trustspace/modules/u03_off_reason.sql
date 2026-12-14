-- =====================================================================
-- 标题：      modules/u03_off_reason.sql
-- 功能：      U-03 / E-14 下架弹窗统一：原因字典下拉 + 计划下架时间。ts_shelf_apply 增 reason_code / plan_off_time；
--             ts_demand_shelf 增 off_reason_code / off_remark（已折入 01_schema_core.sql，本文件供已建库环境幂等补列）。
-- 说明：      add column if not exists；字典 ts_off_reason 由 gen/gen_menu_dict.py 生成（05_dict.sql），此处同步补插（存在则跳过）。金仓 V8R6 可执行。
-- 版本：v2.0.0   创建：AI研发（架构师）   日期：2026-12-14
-- =====================================================================
alter table ts_shelf_apply add column if not exists reason_code varchar(20);
alter table ts_shelf_apply add column if not exists plan_off_time timestamp;
comment on column ts_shelf_apply.reason_code   is 'U-03/E-14 下架原因（字典 ts_off_reason），仅 OFF 申请';
comment on column ts_shelf_apply.plan_off_time is 'U-03/E-14 计划下架时间（可选，审批通过后按此时间展示给门户）';

alter table ts_demand_shelf add column if not exists off_reason_code varchar(20);
alter table ts_demand_shelf add column if not exists off_remark varchar(300);
comment on column ts_demand_shelf.off_reason_code is 'U-03/E-14 下架原因（字典 ts_off_reason）';
comment on column ts_demand_shelf.off_remark      is 'U-03/E-14 下架补充说明（≤300 字）';

-- 字典 ts_off_reason（与 05_dict.sql 同 ID 段；已存在则不重复插入）
insert into sys_dict_type (dict_id, tenant_id, dict_name, dict_type, create_dept, create_by, create_time, update_by, update_time, remark)
select 2061, '000000', '下架原因', 'ts_off_reason', 103, 1, '2026-12-14 00:00:00', null, null, '下架原因列表'
where not exists (select 1 from sys_dict_type where dict_type = 'ts_off_reason');
insert into sys_dict_data (dict_code, tenant_id, dict_sort, dict_label, dict_value, dict_type, css_class, list_class, is_default, create_dept, create_by, create_time, update_by, update_time, remark)
select 200240, '000000', 1, '合约到期', 'EXPIRED', 'ts_off_reason', '', 'info', 'N', 103, 1, '2026-12-14 00:00:00', null, null, ''
where not exists (select 1 from sys_dict_data where dict_type = 'ts_off_reason' and dict_value = 'EXPIRED');
insert into sys_dict_data (dict_code, tenant_id, dict_sort, dict_label, dict_value, dict_type, css_class, list_class, is_default, create_dept, create_by, create_time, update_by, update_time, remark)
select 200241, '000000', 2, '质量 / 合规问题', 'QUALITY', 'ts_off_reason', '', 'danger', 'N', 103, 1, '2026-12-14 00:00:00', null, null, ''
where not exists (select 1 from sys_dict_data where dict_type = 'ts_off_reason' and dict_value = 'QUALITY');
insert into sys_dict_data (dict_code, tenant_id, dict_sort, dict_label, dict_value, dict_type, css_class, list_class, is_default, create_dept, create_by, create_time, update_by, update_time, remark)
select 200242, '000000', 3, '升级替换', 'UPGRADE', 'ts_off_reason', '', 'primary', 'N', 103, 1, '2026-12-14 00:00:00', null, null, ''
where not exists (select 1 from sys_dict_data where dict_type = 'ts_off_reason' and dict_value = 'UPGRADE');
insert into sys_dict_data (dict_code, tenant_id, dict_sort, dict_label, dict_value, dict_type, css_class, list_class, is_default, create_dept, create_by, create_time, update_by, update_time, remark)
select 200243, '000000', 4, '业务调整', 'BIZ_ADJUST', 'ts_off_reason', '', 'warning', 'N', 103, 1, '2026-12-14 00:00:00', null, null, ''
where not exists (select 1 from sys_dict_data where dict_type = 'ts_off_reason' and dict_value = 'BIZ_ADJUST');
insert into sys_dict_data (dict_code, tenant_id, dict_sort, dict_label, dict_value, dict_type, css_class, list_class, is_default, create_dept, create_by, create_time, update_by, update_time, remark)
select 200244, '000000', 5, '其他', 'OTHER', 'ts_off_reason', '', 'default', 'N', 103, 1, '2026-12-14 00:00:00', null, null, ''
where not exists (select 1 from sys_dict_data where dict_type = 'ts_off_reason' and dict_value = 'OTHER');
