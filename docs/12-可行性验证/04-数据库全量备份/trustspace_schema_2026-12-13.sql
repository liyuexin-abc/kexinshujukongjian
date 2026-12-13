--
-- PostgreSQL database dump
--

\restrict Mj7rPB2lzFWdCa4YkiYp5frhC00YpTFvjBy2awaorEnVFr1opmSKy2tA5qosUC2

-- Dumped from database version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: cast_varchar_to_timestamp(character varying); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cast_varchar_to_timestamp(character varying) RETURNS timestamp with time zone
    LANGUAGE sql STRICT
    AS $_$
select to_timestamp($1, 'yyyy-mm-dd hh24:mi:ss');
$_$;


--
-- Name: CAST (character varying AS timestamp with time zone); Type: CAST; Schema: -; Owner: -
--

CREATE CAST (character varying AS timestamp with time zone) WITH FUNCTION public.cast_varchar_to_timestamp(character varying) AS IMPLICIT;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: gen_table; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.gen_table (
    table_id bigint NOT NULL,
    data_name character varying(200) DEFAULT ''::character varying,
    table_name character varying(200) DEFAULT ''::character varying,
    table_comment character varying(500) DEFAULT ''::character varying,
    sub_table_name character varying(64) DEFAULT ''::character varying,
    sub_table_fk_name character varying(64) DEFAULT ''::character varying,
    class_name character varying(100) DEFAULT ''::character varying,
    tpl_category character varying(200) DEFAULT 'crud'::character varying,
    package_name character varying(100) DEFAULT NULL::character varying,
    module_name character varying(30) DEFAULT NULL::character varying,
    business_name character varying(30) DEFAULT NULL::character varying,
    function_name character varying(50) DEFAULT NULL::character varying,
    function_author character varying(50) DEFAULT NULL::character varying,
    gen_type character(1) DEFAULT '0'::bpchar NOT NULL,
    gen_path character varying(200) DEFAULT '/'::character varying,
    options character varying(1000) DEFAULT NULL::character varying,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    remark character varying(500) DEFAULT NULL::character varying
);


--
-- Name: TABLE gen_table; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.gen_table IS '代码生成业务表';


--
-- Name: COLUMN gen_table.table_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.table_id IS '编号';


--
-- Name: COLUMN gen_table.data_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.data_name IS '数据源名称';


--
-- Name: COLUMN gen_table.table_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.table_name IS '表名称';


--
-- Name: COLUMN gen_table.table_comment; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.table_comment IS '表描述';


--
-- Name: COLUMN gen_table.sub_table_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.sub_table_name IS '关联子表的表名';


--
-- Name: COLUMN gen_table.sub_table_fk_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.sub_table_fk_name IS '子表关联的外键名';


--
-- Name: COLUMN gen_table.class_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.class_name IS '实体类名称';


--
-- Name: COLUMN gen_table.tpl_category; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.tpl_category IS '使用的模板（CRUD单表操作 TREE树表操作）';


--
-- Name: COLUMN gen_table.package_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.package_name IS '生成包路径';


--
-- Name: COLUMN gen_table.module_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.module_name IS '生成模块名';


--
-- Name: COLUMN gen_table.business_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.business_name IS '生成业务名';


--
-- Name: COLUMN gen_table.function_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.function_name IS '生成功能名';


--
-- Name: COLUMN gen_table.function_author; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.function_author IS '生成功能作者';


--
-- Name: COLUMN gen_table.gen_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.gen_type IS '生成代码方式（0zip压缩包 1自定义路径）';


--
-- Name: COLUMN gen_table.gen_path; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.gen_path IS '生成路径（不填默认项目路径）';


--
-- Name: COLUMN gen_table.options; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.options IS '其它生成选项';


--
-- Name: COLUMN gen_table.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.create_dept IS '创建部门';


--
-- Name: COLUMN gen_table.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.create_by IS '创建者';


--
-- Name: COLUMN gen_table.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.create_time IS '创建时间';


--
-- Name: COLUMN gen_table.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.update_by IS '更新者';


--
-- Name: COLUMN gen_table.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.update_time IS '更新时间';


--
-- Name: COLUMN gen_table.remark; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table.remark IS '备注';


--
-- Name: gen_table_column; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.gen_table_column (
    column_id bigint NOT NULL,
    table_id bigint,
    column_name character varying(200) DEFAULT NULL::character varying,
    column_comment character varying(500) DEFAULT NULL::character varying,
    column_type character varying(100) DEFAULT NULL::character varying,
    java_type character varying(500) DEFAULT NULL::character varying,
    java_field character varying(200) DEFAULT NULL::character varying,
    is_pk character(1) DEFAULT NULL::bpchar,
    is_increment character(1) DEFAULT NULL::bpchar,
    is_required character(1) DEFAULT NULL::bpchar,
    is_insert character(1) DEFAULT NULL::bpchar,
    is_edit character(1) DEFAULT NULL::bpchar,
    is_list character(1) DEFAULT NULL::bpchar,
    is_query character(1) DEFAULT NULL::bpchar,
    query_type character varying(200) DEFAULT 'EQ'::character varying,
    html_type character varying(200) DEFAULT NULL::character varying,
    dict_type character varying(200) DEFAULT ''::character varying,
    sort integer,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE gen_table_column; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.gen_table_column IS '代码生成业务表字段';


--
-- Name: COLUMN gen_table_column.column_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.column_id IS '编号';


--
-- Name: COLUMN gen_table_column.table_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.table_id IS '归属表编号';


--
-- Name: COLUMN gen_table_column.column_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.column_name IS '列名称';


--
-- Name: COLUMN gen_table_column.column_comment; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.column_comment IS '列描述';


--
-- Name: COLUMN gen_table_column.column_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.column_type IS '列类型';


--
-- Name: COLUMN gen_table_column.java_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.java_type IS 'JAVA类型';


--
-- Name: COLUMN gen_table_column.java_field; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.java_field IS 'JAVA字段名';


--
-- Name: COLUMN gen_table_column.is_pk; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.is_pk IS '是否主键（1是）';


--
-- Name: COLUMN gen_table_column.is_increment; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.is_increment IS '是否自增（1是）';


--
-- Name: COLUMN gen_table_column.is_required; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.is_required IS '是否必填（1是）';


--
-- Name: COLUMN gen_table_column.is_insert; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.is_insert IS '是否为插入字段（1是）';


--
-- Name: COLUMN gen_table_column.is_edit; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.is_edit IS '是否编辑字段（1是）';


--
-- Name: COLUMN gen_table_column.is_list; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.is_list IS '是否列表字段（1是）';


--
-- Name: COLUMN gen_table_column.is_query; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.is_query IS '是否查询字段（1是）';


--
-- Name: COLUMN gen_table_column.query_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.query_type IS '查询方式（等于、不等于、大于、小于、范围）';


--
-- Name: COLUMN gen_table_column.html_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.html_type IS '显示类型（文本框、文本域、下拉框、复选框、单选框、日期控件）';


--
-- Name: COLUMN gen_table_column.dict_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.dict_type IS '字典类型';


--
-- Name: COLUMN gen_table_column.sort; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.sort IS '排序';


--
-- Name: COLUMN gen_table_column.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.create_dept IS '创建部门';


--
-- Name: COLUMN gen_table_column.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.create_by IS '创建者';


--
-- Name: COLUMN gen_table_column.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.create_time IS '创建时间';


--
-- Name: COLUMN gen_table_column.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.update_by IS '更新者';


--
-- Name: COLUMN gen_table_column.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.gen_table_column.update_time IS '更新时间';


--
-- Name: sys_client; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_client (
    id bigint NOT NULL,
    client_id character varying(64) DEFAULT ''::character varying,
    client_key character varying(32) DEFAULT ''::character varying,
    client_secret character varying(255) DEFAULT ''::character varying,
    grant_type character varying(255) DEFAULT ''::character varying,
    device_type character varying(32) DEFAULT ''::character varying,
    active_timeout integer DEFAULT 1800,
    timeout integer DEFAULT 604800,
    status character(1) DEFAULT '0'::bpchar,
    del_flag character(1) DEFAULT '0'::bpchar,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE sys_client; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_client IS '系统授权表';


--
-- Name: COLUMN sys_client.id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_client.id IS '主键';


--
-- Name: COLUMN sys_client.client_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_client.client_id IS '客户端id';


--
-- Name: COLUMN sys_client.client_key; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_client.client_key IS '客户端key';


--
-- Name: COLUMN sys_client.client_secret; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_client.client_secret IS '客户端秘钥';


--
-- Name: COLUMN sys_client.grant_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_client.grant_type IS '授权类型';


--
-- Name: COLUMN sys_client.device_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_client.device_type IS '设备类型';


--
-- Name: COLUMN sys_client.active_timeout; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_client.active_timeout IS 'token活跃超时时间';


--
-- Name: COLUMN sys_client.timeout; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_client.timeout IS 'token固定超时';


--
-- Name: COLUMN sys_client.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_client.status IS '状态（0正常 1停用）';


--
-- Name: COLUMN sys_client.del_flag; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_client.del_flag IS '删除标志（0代表存在 1代表删除）';


--
-- Name: COLUMN sys_client.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_client.create_dept IS '创建部门';


--
-- Name: COLUMN sys_client.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_client.create_by IS '创建者';


--
-- Name: COLUMN sys_client.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_client.create_time IS '创建时间';


--
-- Name: COLUMN sys_client.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_client.update_by IS '更新者';


--
-- Name: COLUMN sys_client.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_client.update_time IS '更新时间';


--
-- Name: sys_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_config (
    config_id bigint NOT NULL,
    tenant_id character varying(20) DEFAULT '000000'::character varying,
    config_name character varying(100) DEFAULT ''::character varying,
    config_key character varying(100) DEFAULT ''::character varying,
    config_value character varying(500) DEFAULT ''::character varying,
    config_type character(1) DEFAULT 'N'::bpchar,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    remark character varying(500) DEFAULT NULL::character varying
);


--
-- Name: TABLE sys_config; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_config IS '参数配置表';


--
-- Name: COLUMN sys_config.config_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_config.config_id IS '参数主键';


--
-- Name: COLUMN sys_config.tenant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_config.tenant_id IS '租户编号';


--
-- Name: COLUMN sys_config.config_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_config.config_name IS '参数名称';


--
-- Name: COLUMN sys_config.config_key; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_config.config_key IS '参数键名';


--
-- Name: COLUMN sys_config.config_value; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_config.config_value IS '参数键值';


--
-- Name: COLUMN sys_config.config_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_config.config_type IS '系统内置（Y是 N否）';


--
-- Name: COLUMN sys_config.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_config.create_dept IS '创建部门';


--
-- Name: COLUMN sys_config.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_config.create_by IS '创建者';


--
-- Name: COLUMN sys_config.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_config.create_time IS '创建时间';


--
-- Name: COLUMN sys_config.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_config.update_by IS '更新者';


--
-- Name: COLUMN sys_config.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_config.update_time IS '更新时间';


--
-- Name: COLUMN sys_config.remark; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_config.remark IS '备注';


--
-- Name: sys_dept; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_dept (
    dept_id bigint NOT NULL,
    tenant_id character varying(20) DEFAULT '000000'::character varying,
    parent_id bigint DEFAULT 0,
    ancestors character varying(500) DEFAULT ''::character varying,
    dept_name character varying(30) DEFAULT ''::character varying,
    dept_category character varying(100) DEFAULT NULL::character varying,
    order_num integer DEFAULT 0,
    leader bigint,
    phone character varying(11) DEFAULT NULL::character varying,
    email character varying(50) DEFAULT NULL::character varying,
    status character(1) DEFAULT '0'::bpchar,
    del_flag character(1) DEFAULT '0'::bpchar,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE sys_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_dept IS '部门表';


--
-- Name: COLUMN sys_dept.dept_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.dept_id IS '部门ID';


--
-- Name: COLUMN sys_dept.tenant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.tenant_id IS '租户编号';


--
-- Name: COLUMN sys_dept.parent_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.parent_id IS '父部门ID';


--
-- Name: COLUMN sys_dept.ancestors; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.ancestors IS '祖级列表';


--
-- Name: COLUMN sys_dept.dept_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.dept_name IS '部门名称';


--
-- Name: COLUMN sys_dept.dept_category; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.dept_category IS '部门类别编码';


--
-- Name: COLUMN sys_dept.order_num; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.order_num IS '显示顺序';


--
-- Name: COLUMN sys_dept.leader; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.leader IS '负责人';


--
-- Name: COLUMN sys_dept.phone; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.phone IS '联系电话';


--
-- Name: COLUMN sys_dept.email; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.email IS '邮箱';


--
-- Name: COLUMN sys_dept.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.status IS '部门状态（0正常 1停用）';


--
-- Name: COLUMN sys_dept.del_flag; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.del_flag IS '删除标志（0代表存在 1代表删除）';


--
-- Name: COLUMN sys_dept.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.create_dept IS '创建部门';


--
-- Name: COLUMN sys_dept.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.create_by IS '创建者';


--
-- Name: COLUMN sys_dept.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.create_time IS '创建时间';


--
-- Name: COLUMN sys_dept.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.update_by IS '更新者';


--
-- Name: COLUMN sys_dept.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dept.update_time IS '更新时间';


--
-- Name: sys_dict_data; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_dict_data (
    dict_code bigint NOT NULL,
    tenant_id character varying(20) DEFAULT '000000'::character varying,
    dict_sort integer DEFAULT 0,
    dict_label character varying(100) DEFAULT ''::character varying,
    dict_value character varying(100) DEFAULT ''::character varying,
    dict_type character varying(100) DEFAULT ''::character varying,
    css_class character varying(100) DEFAULT NULL::character varying,
    list_class character varying(100) DEFAULT NULL::character varying,
    is_default character(1) DEFAULT 'N'::bpchar,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    remark character varying(500) DEFAULT NULL::character varying
);


--
-- Name: TABLE sys_dict_data; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_dict_data IS '字典数据表';


--
-- Name: COLUMN sys_dict_data.dict_code; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_data.dict_code IS '字典编码';


--
-- Name: COLUMN sys_dict_data.dict_sort; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_data.dict_sort IS '字典排序';


--
-- Name: COLUMN sys_dict_data.dict_label; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_data.dict_label IS '字典标签';


--
-- Name: COLUMN sys_dict_data.dict_value; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_data.dict_value IS '字典键值';


--
-- Name: COLUMN sys_dict_data.dict_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_data.dict_type IS '字典类型';


--
-- Name: COLUMN sys_dict_data.css_class; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_data.css_class IS '样式属性（其他样式扩展）';


--
-- Name: COLUMN sys_dict_data.list_class; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_data.list_class IS '表格回显样式';


--
-- Name: COLUMN sys_dict_data.is_default; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_data.is_default IS '是否默认（Y是 N否）';


--
-- Name: COLUMN sys_dict_data.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_data.create_dept IS '创建部门';


--
-- Name: COLUMN sys_dict_data.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_data.create_by IS '创建者';


--
-- Name: COLUMN sys_dict_data.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_data.create_time IS '创建时间';


--
-- Name: COLUMN sys_dict_data.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_data.update_by IS '更新者';


--
-- Name: COLUMN sys_dict_data.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_data.update_time IS '更新时间';


--
-- Name: COLUMN sys_dict_data.remark; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_data.remark IS '备注';


--
-- Name: sys_dict_type; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_dict_type (
    dict_id bigint NOT NULL,
    tenant_id character varying(20) DEFAULT '000000'::character varying,
    dict_name character varying(100) DEFAULT ''::character varying,
    dict_type character varying(100) DEFAULT ''::character varying,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    remark character varying(500) DEFAULT NULL::character varying
);


--
-- Name: TABLE sys_dict_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_dict_type IS '字典类型表';


--
-- Name: COLUMN sys_dict_type.dict_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_type.dict_id IS '字典主键';


--
-- Name: COLUMN sys_dict_type.tenant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_type.tenant_id IS '租户编号';


--
-- Name: COLUMN sys_dict_type.dict_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_type.dict_name IS '字典名称';


--
-- Name: COLUMN sys_dict_type.dict_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_type.dict_type IS '字典类型';


--
-- Name: COLUMN sys_dict_type.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_type.create_dept IS '创建部门';


--
-- Name: COLUMN sys_dict_type.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_type.create_by IS '创建者';


--
-- Name: COLUMN sys_dict_type.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_type.create_time IS '创建时间';


--
-- Name: COLUMN sys_dict_type.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_type.update_by IS '更新者';


--
-- Name: COLUMN sys_dict_type.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_type.update_time IS '更新时间';


--
-- Name: COLUMN sys_dict_type.remark; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_dict_type.remark IS '备注';


--
-- Name: sys_logininfor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_logininfor (
    info_id bigint NOT NULL,
    tenant_id character varying(20) DEFAULT '000000'::character varying,
    user_name character varying(50) DEFAULT ''::character varying,
    client_key character varying(32) DEFAULT ''::character varying,
    device_type character varying(32) DEFAULT ''::character varying,
    ipaddr character varying(128) DEFAULT ''::character varying,
    login_location character varying(255) DEFAULT ''::character varying,
    browser character varying(50) DEFAULT ''::character varying,
    os character varying(50) DEFAULT ''::character varying,
    status character(1) DEFAULT '0'::bpchar,
    msg character varying(255) DEFAULT ''::character varying,
    login_time timestamp without time zone
);


--
-- Name: TABLE sys_logininfor; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_logininfor IS '系统访问记录';


--
-- Name: COLUMN sys_logininfor.info_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_logininfor.info_id IS '访问ID';


--
-- Name: COLUMN sys_logininfor.tenant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_logininfor.tenant_id IS '租户编号';


--
-- Name: COLUMN sys_logininfor.user_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_logininfor.user_name IS '用户账号';


--
-- Name: COLUMN sys_logininfor.client_key; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_logininfor.client_key IS '客户端';


--
-- Name: COLUMN sys_logininfor.device_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_logininfor.device_type IS '设备类型';


--
-- Name: COLUMN sys_logininfor.ipaddr; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_logininfor.ipaddr IS '登录IP地址';


--
-- Name: COLUMN sys_logininfor.login_location; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_logininfor.login_location IS '登录地点';


--
-- Name: COLUMN sys_logininfor.browser; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_logininfor.browser IS '浏览器类型';


--
-- Name: COLUMN sys_logininfor.os; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_logininfor.os IS '操作系统';


--
-- Name: COLUMN sys_logininfor.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_logininfor.status IS '登录状态（0成功 1失败）';


--
-- Name: COLUMN sys_logininfor.msg; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_logininfor.msg IS '提示消息';


--
-- Name: COLUMN sys_logininfor.login_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_logininfor.login_time IS '访问时间';


--
-- Name: sys_menu; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_menu (
    menu_id bigint NOT NULL,
    menu_name character varying(50) NOT NULL,
    parent_id bigint DEFAULT 0,
    order_num integer DEFAULT 0,
    path character varying(200) DEFAULT ''::character varying,
    component character varying(255) DEFAULT NULL::character varying,
    query_param character varying(255) DEFAULT NULL::character varying,
    is_frame character(1) DEFAULT '1'::bpchar,
    is_cache character(1) DEFAULT '0'::bpchar,
    menu_type character(1) DEFAULT ''::bpchar,
    visible character(1) DEFAULT '0'::bpchar,
    status character(1) DEFAULT '0'::bpchar,
    perms character varying(100) DEFAULT NULL::character varying,
    icon character varying(100) DEFAULT '#'::character varying,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    remark character varying(500) DEFAULT ''::character varying
);


--
-- Name: TABLE sys_menu; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_menu IS '菜单权限表';


--
-- Name: COLUMN sys_menu.menu_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.menu_id IS '菜单ID';


--
-- Name: COLUMN sys_menu.menu_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.menu_name IS '菜单名称';


--
-- Name: COLUMN sys_menu.parent_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.parent_id IS '父菜单ID';


--
-- Name: COLUMN sys_menu.order_num; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.order_num IS '显示顺序';


--
-- Name: COLUMN sys_menu.path; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.path IS '路由地址';


--
-- Name: COLUMN sys_menu.component; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.component IS '组件路径';


--
-- Name: COLUMN sys_menu.query_param; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.query_param IS '路由参数';


--
-- Name: COLUMN sys_menu.is_frame; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.is_frame IS '是否为外链（0是 1否）';


--
-- Name: COLUMN sys_menu.is_cache; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.is_cache IS '是否缓存（0缓存 1不缓存）';


--
-- Name: COLUMN sys_menu.menu_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.menu_type IS '菜单类型（M目录 C菜单 F按钮）';


--
-- Name: COLUMN sys_menu.visible; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.visible IS '显示状态（0显示 1隐藏）';


--
-- Name: COLUMN sys_menu.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.status IS '菜单状态（0正常 1停用）';


--
-- Name: COLUMN sys_menu.perms; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.perms IS '权限标识';


--
-- Name: COLUMN sys_menu.icon; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.icon IS '菜单图标';


--
-- Name: COLUMN sys_menu.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.create_dept IS '创建部门';


--
-- Name: COLUMN sys_menu.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.create_by IS '创建者';


--
-- Name: COLUMN sys_menu.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.create_time IS '创建时间';


--
-- Name: COLUMN sys_menu.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.update_by IS '更新者';


--
-- Name: COLUMN sys_menu.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.update_time IS '更新时间';


--
-- Name: COLUMN sys_menu.remark; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_menu.remark IS '备注';


--
-- Name: sys_notice; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_notice (
    notice_id bigint NOT NULL,
    tenant_id character varying(20) DEFAULT '000000'::character varying,
    notice_title character varying(50) NOT NULL,
    notice_type character(1) NOT NULL,
    notice_content text,
    status character(1) DEFAULT '0'::bpchar,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    remark character varying(255) DEFAULT NULL::character varying
);


--
-- Name: TABLE sys_notice; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_notice IS '通知公告表';


--
-- Name: COLUMN sys_notice.notice_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_notice.notice_id IS '公告ID';


--
-- Name: COLUMN sys_notice.tenant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_notice.tenant_id IS '租户编号';


--
-- Name: COLUMN sys_notice.notice_title; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_notice.notice_title IS '公告标题';


--
-- Name: COLUMN sys_notice.notice_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_notice.notice_type IS '公告类型（1通知 2公告）';


--
-- Name: COLUMN sys_notice.notice_content; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_notice.notice_content IS '公告内容';


--
-- Name: COLUMN sys_notice.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_notice.status IS '公告状态（0正常 1关闭）';


--
-- Name: COLUMN sys_notice.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_notice.create_dept IS '创建部门';


--
-- Name: COLUMN sys_notice.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_notice.create_by IS '创建者';


--
-- Name: COLUMN sys_notice.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_notice.create_time IS '创建时间';


--
-- Name: COLUMN sys_notice.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_notice.update_by IS '更新者';


--
-- Name: COLUMN sys_notice.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_notice.update_time IS '更新时间';


--
-- Name: COLUMN sys_notice.remark; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_notice.remark IS '备注';


--
-- Name: sys_oper_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_oper_log (
    oper_id bigint NOT NULL,
    tenant_id character varying(20) DEFAULT '000000'::character varying,
    title character varying(50) DEFAULT ''::character varying,
    business_type integer DEFAULT 0,
    method character varying(100) DEFAULT ''::character varying,
    request_method character varying(10) DEFAULT ''::character varying,
    operator_type integer DEFAULT 0,
    oper_name character varying(50) DEFAULT ''::character varying,
    dept_name character varying(50) DEFAULT ''::character varying,
    oper_url character varying(255) DEFAULT ''::character varying,
    oper_ip character varying(128) DEFAULT ''::character varying,
    oper_location character varying(255) DEFAULT ''::character varying,
    oper_param character varying(4000) DEFAULT ''::character varying,
    json_result character varying(4000) DEFAULT ''::character varying,
    status integer DEFAULT 0,
    error_msg character varying(4000) DEFAULT ''::character varying,
    oper_time timestamp without time zone,
    cost_time bigint DEFAULT 0
);


--
-- Name: TABLE sys_oper_log; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_oper_log IS '操作日志记录';


--
-- Name: COLUMN sys_oper_log.oper_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.oper_id IS '日志主键';


--
-- Name: COLUMN sys_oper_log.tenant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.tenant_id IS '租户编号';


--
-- Name: COLUMN sys_oper_log.title; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.title IS '模块标题';


--
-- Name: COLUMN sys_oper_log.business_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.business_type IS '业务类型（0其它 1新增 2修改 3删除）';


--
-- Name: COLUMN sys_oper_log.method; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.method IS '方法名称';


--
-- Name: COLUMN sys_oper_log.request_method; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.request_method IS '请求方式';


--
-- Name: COLUMN sys_oper_log.operator_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.operator_type IS '操作类别（0其它 1后台用户 2手机端用户）';


--
-- Name: COLUMN sys_oper_log.oper_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.oper_name IS '操作人员';


--
-- Name: COLUMN sys_oper_log.dept_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.dept_name IS '部门名称';


--
-- Name: COLUMN sys_oper_log.oper_url; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.oper_url IS '请求URL';


--
-- Name: COLUMN sys_oper_log.oper_ip; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.oper_ip IS '主机地址';


--
-- Name: COLUMN sys_oper_log.oper_location; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.oper_location IS '操作地点';


--
-- Name: COLUMN sys_oper_log.oper_param; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.oper_param IS '请求参数';


--
-- Name: COLUMN sys_oper_log.json_result; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.json_result IS '返回参数';


--
-- Name: COLUMN sys_oper_log.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.status IS '操作状态（0正常 1异常）';


--
-- Name: COLUMN sys_oper_log.error_msg; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.error_msg IS '错误消息';


--
-- Name: COLUMN sys_oper_log.oper_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.oper_time IS '操作时间';


--
-- Name: COLUMN sys_oper_log.cost_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oper_log.cost_time IS '消耗时间';


--
-- Name: sys_oss; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_oss (
    oss_id bigint NOT NULL,
    tenant_id character varying(20) DEFAULT '000000'::character varying,
    file_name character varying(255) DEFAULT ''::character varying NOT NULL,
    original_name character varying(255) DEFAULT ''::character varying NOT NULL,
    file_suffix character varying(10) DEFAULT ''::character varying NOT NULL,
    url character varying(500) DEFAULT ''::character varying NOT NULL,
    ext1 character varying(500) DEFAULT ''::character varying,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    service character varying(20) DEFAULT 'minio'::character varying
);


--
-- Name: TABLE sys_oss; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_oss IS 'OSS对象存储表';


--
-- Name: COLUMN sys_oss.oss_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss.oss_id IS '对象存储主键';


--
-- Name: COLUMN sys_oss.tenant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss.tenant_id IS '租户编码';


--
-- Name: COLUMN sys_oss.file_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss.file_name IS '文件名';


--
-- Name: COLUMN sys_oss.original_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss.original_name IS '原名';


--
-- Name: COLUMN sys_oss.file_suffix; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss.file_suffix IS '文件后缀名';


--
-- Name: COLUMN sys_oss.url; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss.url IS 'URL地址';


--
-- Name: COLUMN sys_oss.ext1; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss.ext1 IS '扩展字段';


--
-- Name: COLUMN sys_oss.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss.create_dept IS '创建部门';


--
-- Name: COLUMN sys_oss.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss.create_by IS '上传人';


--
-- Name: COLUMN sys_oss.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss.create_time IS '创建时间';


--
-- Name: COLUMN sys_oss.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss.update_by IS '更新者';


--
-- Name: COLUMN sys_oss.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss.update_time IS '更新时间';


--
-- Name: COLUMN sys_oss.service; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss.service IS '服务商';


--
-- Name: sys_oss_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_oss_config (
    oss_config_id bigint NOT NULL,
    tenant_id character varying(20) DEFAULT '000000'::character varying,
    config_key character varying(20) DEFAULT ''::character varying NOT NULL,
    access_key character varying(255) DEFAULT ''::character varying,
    secret_key character varying(255) DEFAULT ''::character varying,
    bucket_name character varying(255) DEFAULT ''::character varying,
    prefix character varying(255) DEFAULT ''::character varying,
    endpoint character varying(255) DEFAULT ''::character varying,
    domain character varying(255) DEFAULT ''::character varying,
    is_https character(1) DEFAULT 'N'::bpchar,
    region character varying(255) DEFAULT ''::character varying,
    access_policy character(1) DEFAULT '1'::bpchar NOT NULL,
    status character(1) DEFAULT '1'::bpchar,
    ext1 character varying(255) DEFAULT ''::character varying,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    remark character varying(500) DEFAULT ''::character varying
);


--
-- Name: TABLE sys_oss_config; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_oss_config IS '对象存储配置表';


--
-- Name: COLUMN sys_oss_config.oss_config_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.oss_config_id IS '主键';


--
-- Name: COLUMN sys_oss_config.tenant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.tenant_id IS '租户编码';


--
-- Name: COLUMN sys_oss_config.config_key; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.config_key IS '配置key';


--
-- Name: COLUMN sys_oss_config.access_key; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.access_key IS 'accessKey';


--
-- Name: COLUMN sys_oss_config.secret_key; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.secret_key IS '秘钥';


--
-- Name: COLUMN sys_oss_config.bucket_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.bucket_name IS '桶名称';


--
-- Name: COLUMN sys_oss_config.prefix; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.prefix IS '前缀';


--
-- Name: COLUMN sys_oss_config.endpoint; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.endpoint IS '访问站点';


--
-- Name: COLUMN sys_oss_config.domain; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.domain IS '自定义域名';


--
-- Name: COLUMN sys_oss_config.is_https; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.is_https IS '是否https（Y=是,N=否）';


--
-- Name: COLUMN sys_oss_config.region; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.region IS '域';


--
-- Name: COLUMN sys_oss_config.access_policy; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.access_policy IS '桶权限类型(0=private 1=public 2=custom)';


--
-- Name: COLUMN sys_oss_config.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.status IS '是否默认（0=是,1=否）';


--
-- Name: COLUMN sys_oss_config.ext1; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.ext1 IS '扩展字段';


--
-- Name: COLUMN sys_oss_config.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.create_dept IS '创建部门';


--
-- Name: COLUMN sys_oss_config.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.create_by IS '创建者';


--
-- Name: COLUMN sys_oss_config.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.create_time IS '创建时间';


--
-- Name: COLUMN sys_oss_config.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.update_by IS '更新者';


--
-- Name: COLUMN sys_oss_config.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.update_time IS '更新时间';


--
-- Name: COLUMN sys_oss_config.remark; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_oss_config.remark IS '备注';


--
-- Name: sys_post; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_post (
    post_id bigint NOT NULL,
    tenant_id character varying(20) DEFAULT '000000'::character varying,
    dept_id bigint,
    post_code character varying(64) NOT NULL,
    post_category character varying(100) DEFAULT NULL::character varying,
    post_name character varying(50) NOT NULL,
    post_sort integer NOT NULL,
    status character(1) NOT NULL,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    remark character varying(500) DEFAULT NULL::character varying
);


--
-- Name: TABLE sys_post; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_post IS '岗位信息表';


--
-- Name: COLUMN sys_post.post_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_post.post_id IS '岗位ID';


--
-- Name: COLUMN sys_post.tenant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_post.tenant_id IS '租户编号';


--
-- Name: COLUMN sys_post.dept_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_post.dept_id IS '部门id';


--
-- Name: COLUMN sys_post.post_code; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_post.post_code IS '岗位编码';


--
-- Name: COLUMN sys_post.post_category; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_post.post_category IS '岗位类别编码';


--
-- Name: COLUMN sys_post.post_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_post.post_name IS '岗位名称';


--
-- Name: COLUMN sys_post.post_sort; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_post.post_sort IS '显示顺序';


--
-- Name: COLUMN sys_post.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_post.status IS '状态（0正常 1停用）';


--
-- Name: COLUMN sys_post.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_post.create_dept IS '创建部门';


--
-- Name: COLUMN sys_post.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_post.create_by IS '创建者';


--
-- Name: COLUMN sys_post.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_post.create_time IS '创建时间';


--
-- Name: COLUMN sys_post.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_post.update_by IS '更新者';


--
-- Name: COLUMN sys_post.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_post.update_time IS '更新时间';


--
-- Name: COLUMN sys_post.remark; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_post.remark IS '备注';


--
-- Name: sys_role; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_role (
    role_id bigint NOT NULL,
    tenant_id character varying(20) DEFAULT '000000'::character varying,
    role_name character varying(30) NOT NULL,
    role_key character varying(100) NOT NULL,
    role_sort integer NOT NULL,
    data_scope character(1) DEFAULT '1'::bpchar,
    menu_check_strictly boolean DEFAULT true,
    dept_check_strictly boolean DEFAULT true,
    status character(1) NOT NULL,
    del_flag character(1) DEFAULT '0'::bpchar,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    remark character varying(500) DEFAULT NULL::character varying
);


--
-- Name: TABLE sys_role; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_role IS '角色信息表';


--
-- Name: COLUMN sys_role.role_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.role_id IS '角色ID';


--
-- Name: COLUMN sys_role.tenant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.tenant_id IS '租户编号';


--
-- Name: COLUMN sys_role.role_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.role_name IS '角色名称';


--
-- Name: COLUMN sys_role.role_key; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.role_key IS '角色权限字符串';


--
-- Name: COLUMN sys_role.role_sort; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.role_sort IS '显示顺序';


--
-- Name: COLUMN sys_role.data_scope; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.data_scope IS '数据范围（1：全部数据权限 2：自定数据权限 3：本部门数据权限 4：本部门及以下数据权限 5：仅本人数据权限 6：部门及以下或本人数据权限）';


--
-- Name: COLUMN sys_role.menu_check_strictly; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.menu_check_strictly IS '菜单树选择项是否关联显示';


--
-- Name: COLUMN sys_role.dept_check_strictly; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.dept_check_strictly IS '部门树选择项是否关联显示';


--
-- Name: COLUMN sys_role.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.status IS '角色状态（0正常 1停用）';


--
-- Name: COLUMN sys_role.del_flag; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.del_flag IS '删除标志（0代表存在 1代表删除）';


--
-- Name: COLUMN sys_role.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.create_dept IS '创建部门';


--
-- Name: COLUMN sys_role.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.create_by IS '创建者';


--
-- Name: COLUMN sys_role.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.create_time IS '创建时间';


--
-- Name: COLUMN sys_role.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.update_by IS '更新者';


--
-- Name: COLUMN sys_role.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.update_time IS '更新时间';


--
-- Name: COLUMN sys_role.remark; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role.remark IS '备注';


--
-- Name: sys_role_dept; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_role_dept (
    role_id bigint NOT NULL,
    dept_id bigint NOT NULL
);


--
-- Name: TABLE sys_role_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_role_dept IS '角色和部门关联表';


--
-- Name: COLUMN sys_role_dept.role_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role_dept.role_id IS '角色ID';


--
-- Name: COLUMN sys_role_dept.dept_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role_dept.dept_id IS '部门ID';


--
-- Name: sys_role_menu; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_role_menu (
    role_id bigint NOT NULL,
    menu_id bigint NOT NULL
);


--
-- Name: TABLE sys_role_menu; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_role_menu IS '角色和菜单关联表';


--
-- Name: COLUMN sys_role_menu.role_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role_menu.role_id IS '角色ID';


--
-- Name: COLUMN sys_role_menu.menu_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_role_menu.menu_id IS '菜单ID';


--
-- Name: sys_social; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_social (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    tenant_id character varying(20) DEFAULT '000000'::character varying,
    auth_id character varying(255) NOT NULL,
    source character varying(255) NOT NULL,
    open_id character varying(255) DEFAULT NULL::character varying,
    user_name character varying(30) NOT NULL,
    nick_name character varying(30) DEFAULT ''::character varying,
    email character varying(255) DEFAULT ''::character varying,
    avatar character varying(500) DEFAULT ''::character varying,
    access_token character varying(2000) NOT NULL,
    expire_in bigint,
    refresh_token character varying(2000) DEFAULT NULL::character varying,
    access_code character varying(255) DEFAULT NULL::character varying,
    union_id character varying(255) DEFAULT NULL::character varying,
    scope character varying(255) DEFAULT NULL::character varying,
    token_type character varying(255) DEFAULT NULL::character varying,
    id_token character varying(2000) DEFAULT NULL::character varying,
    mac_algorithm character varying(255) DEFAULT NULL::character varying,
    mac_key character varying(255) DEFAULT NULL::character varying,
    code character varying(255) DEFAULT NULL::character varying,
    oauth_token character varying(255) DEFAULT NULL::character varying,
    oauth_token_secret character varying(255) DEFAULT NULL::character varying,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    del_flag character(1) DEFAULT '0'::bpchar
);


--
-- Name: TABLE sys_social; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_social IS '社会化关系表';


--
-- Name: COLUMN sys_social.id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.id IS '主键';


--
-- Name: COLUMN sys_social.user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.user_id IS '用户ID';


--
-- Name: COLUMN sys_social.tenant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.tenant_id IS '租户id';


--
-- Name: COLUMN sys_social.auth_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.auth_id IS '平台+平台唯一id';


--
-- Name: COLUMN sys_social.source; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.source IS '用户来源';


--
-- Name: COLUMN sys_social.open_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.open_id IS '平台编号唯一id';


--
-- Name: COLUMN sys_social.user_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.user_name IS '登录账号';


--
-- Name: COLUMN sys_social.nick_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.nick_name IS '用户昵称';


--
-- Name: COLUMN sys_social.email; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.email IS '用户邮箱';


--
-- Name: COLUMN sys_social.avatar; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.avatar IS '头像地址';


--
-- Name: COLUMN sys_social.access_token; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.access_token IS '用户的授权令牌';


--
-- Name: COLUMN sys_social.expire_in; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.expire_in IS '用户的授权令牌的有效期，部分平台可能没有';


--
-- Name: COLUMN sys_social.refresh_token; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.refresh_token IS '刷新令牌，部分平台可能没有';


--
-- Name: COLUMN sys_social.access_code; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.access_code IS '平台的授权信息，部分平台可能没有';


--
-- Name: COLUMN sys_social.union_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.union_id IS '用户的 unionid';


--
-- Name: COLUMN sys_social.scope; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.scope IS '授予的权限，部分平台可能没有';


--
-- Name: COLUMN sys_social.token_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.token_type IS '个别平台的授权信息，部分平台可能没有';


--
-- Name: COLUMN sys_social.id_token; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.id_token IS 'id token，部分平台可能没有';


--
-- Name: COLUMN sys_social.mac_algorithm; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.mac_algorithm IS '小米平台用户的附带属性，部分平台可能没有';


--
-- Name: COLUMN sys_social.mac_key; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.mac_key IS '小米平台用户的附带属性，部分平台可能没有';


--
-- Name: COLUMN sys_social.code; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.code IS '用户的授权code，部分平台可能没有';


--
-- Name: COLUMN sys_social.oauth_token; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.oauth_token IS 'Twitter平台用户的附带属性，部分平台可能没有';


--
-- Name: COLUMN sys_social.oauth_token_secret; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.oauth_token_secret IS 'Twitter平台用户的附带属性，部分平台可能没有';


--
-- Name: COLUMN sys_social.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.create_dept IS '创建部门';


--
-- Name: COLUMN sys_social.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.create_by IS '创建者';


--
-- Name: COLUMN sys_social.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.create_time IS '创建时间';


--
-- Name: COLUMN sys_social.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.update_by IS '更新者';


--
-- Name: COLUMN sys_social.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.update_time IS '更新时间';


--
-- Name: COLUMN sys_social.del_flag; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_social.del_flag IS '删除标志（0代表存在 1代表删除）';


--
-- Name: sys_tenant; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_tenant (
    id bigint NOT NULL,
    tenant_id character varying(20) NOT NULL,
    contact_user_name character varying(20) DEFAULT NULL::character varying,
    contact_phone character varying(20) DEFAULT NULL::character varying,
    company_name character varying(30) DEFAULT NULL::character varying,
    license_number character varying(30) DEFAULT NULL::character varying,
    address character varying(200) DEFAULT NULL::character varying,
    intro character varying(200) DEFAULT NULL::character varying,
    domain character varying(200) DEFAULT NULL::character varying,
    remark character varying(200) DEFAULT NULL::character varying,
    package_id bigint,
    expire_time timestamp without time zone,
    account_count integer DEFAULT '-1'::integer,
    status character(1) DEFAULT '0'::bpchar,
    del_flag character(1) DEFAULT '0'::bpchar,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE sys_tenant; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_tenant IS '租户表';


--
-- Name: COLUMN sys_tenant.tenant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.tenant_id IS '租户编号';


--
-- Name: COLUMN sys_tenant.contact_phone; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.contact_phone IS '联系电话';


--
-- Name: COLUMN sys_tenant.company_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.company_name IS '联系人';


--
-- Name: COLUMN sys_tenant.license_number; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.license_number IS '统一社会信用代码';


--
-- Name: COLUMN sys_tenant.address; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.address IS '地址';


--
-- Name: COLUMN sys_tenant.intro; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.intro IS '企业简介';


--
-- Name: COLUMN sys_tenant.domain; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.domain IS '域名';


--
-- Name: COLUMN sys_tenant.remark; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.remark IS '备注';


--
-- Name: COLUMN sys_tenant.package_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.package_id IS '租户套餐编号';


--
-- Name: COLUMN sys_tenant.expire_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.expire_time IS '过期时间';


--
-- Name: COLUMN sys_tenant.account_count; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.account_count IS '用户数量（-1不限制）';


--
-- Name: COLUMN sys_tenant.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.status IS '租户状态（0正常 1停用）';


--
-- Name: COLUMN sys_tenant.del_flag; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.del_flag IS '删除标志（0代表存在 1代表删除）';


--
-- Name: COLUMN sys_tenant.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.create_dept IS '创建部门';


--
-- Name: COLUMN sys_tenant.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.create_by IS '创建者';


--
-- Name: COLUMN sys_tenant.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.create_time IS '创建时间';


--
-- Name: COLUMN sys_tenant.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.update_by IS '更新者';


--
-- Name: COLUMN sys_tenant.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant.update_time IS '更新时间';


--
-- Name: sys_tenant_package; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_tenant_package (
    package_id bigint NOT NULL,
    package_name character varying(20) DEFAULT ''::character varying,
    menu_ids character varying(3000) DEFAULT ''::character varying,
    remark character varying(200) DEFAULT ''::character varying,
    menu_check_strictly boolean DEFAULT true,
    status character(1) DEFAULT '0'::bpchar,
    del_flag character(1) DEFAULT '0'::bpchar,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE sys_tenant_package; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_tenant_package IS '租户套餐表';


--
-- Name: COLUMN sys_tenant_package.package_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant_package.package_id IS '租户套餐id';


--
-- Name: COLUMN sys_tenant_package.package_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant_package.package_name IS '套餐名称';


--
-- Name: COLUMN sys_tenant_package.menu_ids; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant_package.menu_ids IS '关联菜单id';


--
-- Name: COLUMN sys_tenant_package.remark; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant_package.remark IS '备注';


--
-- Name: COLUMN sys_tenant_package.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant_package.status IS '状态（0正常 1停用）';


--
-- Name: COLUMN sys_tenant_package.del_flag; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant_package.del_flag IS '删除标志（0代表存在 1代表删除）';


--
-- Name: COLUMN sys_tenant_package.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant_package.create_dept IS '创建部门';


--
-- Name: COLUMN sys_tenant_package.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant_package.create_by IS '创建者';


--
-- Name: COLUMN sys_tenant_package.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant_package.create_time IS '创建时间';


--
-- Name: COLUMN sys_tenant_package.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant_package.update_by IS '更新者';


--
-- Name: COLUMN sys_tenant_package.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_tenant_package.update_time IS '更新时间';


--
-- Name: sys_user; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_user (
    user_id bigint NOT NULL,
    tenant_id character varying(20) DEFAULT '000000'::character varying,
    dept_id bigint,
    user_name character varying(30) NOT NULL,
    nick_name character varying(30) NOT NULL,
    user_type character varying(10) DEFAULT 'sys_user'::character varying,
    email character varying(50) DEFAULT ''::character varying,
    phonenumber character varying(11) DEFAULT ''::character varying,
    sex character(1) DEFAULT '0'::bpchar,
    avatar bigint,
    password character varying(100) DEFAULT ''::character varying,
    status character(1) DEFAULT '0'::bpchar,
    del_flag character(1) DEFAULT '0'::bpchar,
    login_ip character varying(128) DEFAULT ''::character varying,
    login_date timestamp without time zone,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    remark character varying(500) DEFAULT NULL::character varying
);


--
-- Name: TABLE sys_user; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_user IS '用户信息表';


--
-- Name: COLUMN sys_user.user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.user_id IS '用户ID';


--
-- Name: COLUMN sys_user.tenant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.tenant_id IS '租户编号';


--
-- Name: COLUMN sys_user.dept_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.dept_id IS '部门ID';


--
-- Name: COLUMN sys_user.user_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.user_name IS '用户账号';


--
-- Name: COLUMN sys_user.nick_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.nick_name IS '用户昵称';


--
-- Name: COLUMN sys_user.user_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.user_type IS '用户类型（sys_user系统用户）';


--
-- Name: COLUMN sys_user.email; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.email IS '用户邮箱';


--
-- Name: COLUMN sys_user.phonenumber; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.phonenumber IS '手机号码';


--
-- Name: COLUMN sys_user.sex; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.sex IS '用户性别（0男 1女 2未知）';


--
-- Name: COLUMN sys_user.avatar; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.avatar IS '头像地址';


--
-- Name: COLUMN sys_user.password; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.password IS '密码';


--
-- Name: COLUMN sys_user.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.status IS '账号状态（0正常 1停用）';


--
-- Name: COLUMN sys_user.del_flag; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.del_flag IS '删除标志（0代表存在 1代表删除）';


--
-- Name: COLUMN sys_user.login_ip; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.login_ip IS '最后登陆IP';


--
-- Name: COLUMN sys_user.login_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.login_date IS '最后登陆时间';


--
-- Name: COLUMN sys_user.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.create_dept IS '创建部门';


--
-- Name: COLUMN sys_user.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.create_by IS '创建者';


--
-- Name: COLUMN sys_user.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.create_time IS '创建时间';


--
-- Name: COLUMN sys_user.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.update_by IS '更新者';


--
-- Name: COLUMN sys_user.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.update_time IS '更新时间';


--
-- Name: COLUMN sys_user.remark; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user.remark IS '备注';


--
-- Name: sys_user_post; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_user_post (
    user_id bigint NOT NULL,
    post_id bigint NOT NULL
);


--
-- Name: TABLE sys_user_post; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_user_post IS '用户与岗位关联表';


--
-- Name: COLUMN sys_user_post.user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user_post.user_id IS '用户ID';


--
-- Name: COLUMN sys_user_post.post_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user_post.post_id IS '岗位ID';


--
-- Name: sys_user_role; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sys_user_role (
    user_id bigint NOT NULL,
    role_id bigint NOT NULL
);


--
-- Name: TABLE sys_user_role; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sys_user_role IS '用户和角色关联表';


--
-- Name: COLUMN sys_user_role.user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user_role.user_id IS '用户ID';


--
-- Name: COLUMN sys_user_role.role_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sys_user_role.role_id IS '角色ID';


--
-- Name: test_demo; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.test_demo (
    id bigint,
    tenant_id character varying(20) DEFAULT '000000'::character varying,
    dept_id bigint,
    user_id bigint,
    order_num integer DEFAULT 0,
    test_key character varying(255),
    value character varying(255),
    version integer DEFAULT 0,
    create_dept bigint,
    create_time timestamp without time zone,
    create_by bigint,
    update_time timestamp without time zone,
    update_by bigint,
    del_flag integer DEFAULT 0
);


--
-- Name: TABLE test_demo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.test_demo IS '测试单表';


--
-- Name: COLUMN test_demo.id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_demo.id IS '主键';


--
-- Name: COLUMN test_demo.tenant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_demo.tenant_id IS '租户编号';


--
-- Name: COLUMN test_demo.dept_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_demo.dept_id IS '部门id';


--
-- Name: COLUMN test_demo.user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_demo.user_id IS '用户id';


--
-- Name: COLUMN test_demo.order_num; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_demo.order_num IS '排序号';


--
-- Name: COLUMN test_demo.test_key; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_demo.test_key IS 'key键';


--
-- Name: COLUMN test_demo.value; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_demo.value IS '值';


--
-- Name: COLUMN test_demo.version; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_demo.version IS '版本';


--
-- Name: COLUMN test_demo.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_demo.create_dept IS '创建部门';


--
-- Name: COLUMN test_demo.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_demo.create_time IS '创建时间';


--
-- Name: COLUMN test_demo.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_demo.create_by IS '创建人';


--
-- Name: COLUMN test_demo.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_demo.update_time IS '更新时间';


--
-- Name: COLUMN test_demo.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_demo.update_by IS '更新人';


--
-- Name: COLUMN test_demo.del_flag; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_demo.del_flag IS '删除标志';


--
-- Name: test_tree; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.test_tree (
    id bigint,
    tenant_id character varying(20) DEFAULT '000000'::character varying,
    parent_id bigint DEFAULT 0,
    dept_id bigint,
    user_id bigint,
    tree_name character varying(255),
    version integer DEFAULT 0,
    create_dept bigint,
    create_time timestamp without time zone,
    create_by bigint,
    update_time timestamp without time zone,
    update_by bigint,
    del_flag integer DEFAULT 0
);


--
-- Name: TABLE test_tree; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.test_tree IS '测试树表';


--
-- Name: COLUMN test_tree.id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_tree.id IS '主键';


--
-- Name: COLUMN test_tree.tenant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_tree.tenant_id IS '租户编号';


--
-- Name: COLUMN test_tree.parent_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_tree.parent_id IS '父id';


--
-- Name: COLUMN test_tree.dept_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_tree.dept_id IS '部门id';


--
-- Name: COLUMN test_tree.user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_tree.user_id IS '用户id';


--
-- Name: COLUMN test_tree.tree_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_tree.tree_name IS '值';


--
-- Name: COLUMN test_tree.version; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_tree.version IS '版本';


--
-- Name: COLUMN test_tree.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_tree.create_dept IS '创建部门';


--
-- Name: COLUMN test_tree.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_tree.create_time IS '创建时间';


--
-- Name: COLUMN test_tree.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_tree.create_by IS '创建人';


--
-- Name: COLUMN test_tree.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_tree.update_time IS '更新时间';


--
-- Name: COLUMN test_tree.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_tree.update_by IS '更新人';


--
-- Name: COLUMN test_tree.del_flag; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.test_tree.del_flag IS '删除标志';


--
-- Name: ts_approve_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_approve_log (
    log_id bigint NOT NULL,
    biz_type character varying(30) NOT NULL,
    biz_id bigint NOT NULL,
    node_name character varying(40) NOT NULL,
    action character varying(20) NOT NULL,
    from_status character varying(20),
    to_status character varying(20),
    opinion character varying(500),
    operator_id bigint,
    operator_name character varying(60),
    operate_time timestamp without time zone NOT NULL
);


--
-- Name: TABLE ts_approve_log; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_approve_log IS '审批流转日志（空间申请/上架申请/入驻申请/需求审核等共用）';


--
-- Name: COLUMN ts_approve_log.action; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_approve_log.action IS 'SUBMIT 提交 / APPROVE 通过 / REJECT 驳回 / WITHDRAW 撤回 / OPEN_PORTAL 开通门户 / OPEN_CENTER 开通运营中心 / OFFLINE 下架';


--
-- Name: ts_attachment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_attachment (
    attachment_id bigint NOT NULL,
    biz_type character varying(40) NOT NULL,
    biz_id bigint NOT NULL,
    biz_field character varying(40) DEFAULT 'default'::character varying,
    oss_id bigint NOT NULL,
    file_name character varying(255),
    file_size bigint,
    file_suffix character varying(20),
    sort_no integer DEFAULT 0,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_attachment; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_attachment IS '通用附件关联表';


--
-- Name: COLUMN ts_attachment.biz_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_attachment.biz_type IS '业务类型：SPACE_APPLY/SHELF_APPLY/PARTNER_APPLY/QUALIFICATION/SOLUTION/TASK_DELIVERABLE/DEMAND/CLUE/PROJECT/KNOWLEDGE/CAPABILITY/REPORT 等';


--
-- Name: COLUMN ts_attachment.biz_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_attachment.biz_id IS '业务主键';


--
-- Name: COLUMN ts_attachment.biz_field; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_attachment.biz_field IS '业务字段：如 logo/banner/proof/archDiagram/attachment';


--
-- Name: COLUMN ts_attachment.oss_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_attachment.oss_id IS 'sys_oss 主键';


--
-- Name: ts_capability; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_capability (
    capability_id bigint NOT NULL,
    capability_no character varying(30) NOT NULL,
    space_id bigint,
    cap_source character varying(10) NOT NULL,
    partner_id bigint,
    capability_name character varying(40) NOT NULL,
    capability_type character varying(20) NOT NULL,
    service_content character varying(1000) NOT NULL,
    provider_names character varying(200),
    provider_dept_id bigint,
    provider_dept character varying(100),
    scene_tags character varying(200),
    contact_phone character varying(20),
    status character(1) DEFAULT '0'::bpchar NOT NULL,
    del_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    remark character varying(500)
);


--
-- Name: TABLE ts_capability; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_capability IS '能力库（内部能力库 / 生态伙伴能力库）';


--
-- Name: COLUMN ts_capability.cap_source; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_capability.cap_source IS 'INTERNAL 内部 / PARTNER 生态伙伴';


--
-- Name: COLUMN ts_capability.capability_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_capability.capability_type IS 'REGISTER 产权登记 / EVALUATE 资产评估 / MATCH 撮合 / SOLUTION 方案 / TECH 技术 / CONSULT 咨询 / TRAIN 培训';


--
-- Name: COLUMN ts_capability.scene_tags; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_capability.scene_tags IS '适用场景标签，最多 5 个';


--
-- Name: ts_capability_provider; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_capability_provider (
    id bigint NOT NULL,
    capability_id bigint NOT NULL,
    user_id bigint NOT NULL,
    user_name character varying(60),
    dept_id bigint,
    dept_name character varying(100),
    sort_no integer DEFAULT 0
);


--
-- Name: TABLE ts_capability_provider; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_capability_provider IS '能力提供人';


--
-- Name: ts_clue; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_clue (
    clue_id bigint NOT NULL,
    clue_no character varying(30) NOT NULL,
    clue_name character varying(60) NOT NULL,
    customer_name character varying(100) NOT NULL,
    clue_source character varying(20) NOT NULL,
    referrer_partner_id bigint,
    referrer_partner_name character varying(100),
    industry_code character varying(10) NOT NULL,
    contact_name character varying(30) NOT NULL,
    contact_title character varying(30),
    contact_phone character varying(20) NOT NULL,
    intention character varying(1000) NOT NULL,
    budget numeric(18,2),
    expected_deal_date date,
    owner_user_id bigint NOT NULL,
    owner_name character varying(60),
    owner_dept_id bigint,
    clue_level character(1) DEFAULT 'C'::bpchar NOT NULL,
    clue_status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    follow_count integer DEFAULT 0 NOT NULL,
    last_follow_time timestamp without time zone,
    next_follow_time timestamp without time zone,
    demand_id bigint,
    opportunity_id bigint,
    invalid_reason character varying(500),
    del_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_clue; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_clue IS '线索';


--
-- Name: COLUMN ts_clue.clue_no; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_clue.clue_no IS 'XS+yyyyMMdd+6 位';


--
-- Name: COLUMN ts_clue.clue_source; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_clue.clue_source IS 'PARTNER 伙伴推荐 / WEBSITE 官网咨询 / EXPO 展会 / PHONE 电话拜访 / REFERRAL 老客户转介绍 / OTHER 其他';


--
-- Name: COLUMN ts_clue.clue_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_clue.clue_status IS 'PENDING 待跟进 / FOLLOWING 跟进中 / CONVERTED 已转商机 / INVALID 已失效';


--
-- Name: ts_clue_follow; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_clue_follow (
    follow_id bigint NOT NULL,
    clue_id bigint NOT NULL,
    follow_type character varying(20) NOT NULL,
    content character varying(1000) NOT NULL,
    next_follow_time timestamp without time zone,
    follow_user_id bigint,
    follow_user_name character varying(60),
    follow_time timestamp without time zone NOT NULL
);


--
-- Name: TABLE ts_clue_follow; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_clue_follow IS '线索跟进记录（最近 30 条一次返回）';


--
-- Name: ts_customer_profile; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_customer_profile (
    profile_id bigint NOT NULL,
    customer_name character varying(100) NOT NULL,
    subject_id bigint,
    partner_id bigint,
    industry_code character varying(10),
    company_scale character varying(20),
    type_preference character varying(200),
    budget_range character varying(20),
    activity_level character varying(10),
    profile_tag character varying(20),
    demand_count integer DEFAULT 0,
    demand_amount numeric(18,2) DEFAULT 0,
    deal_count integer DEFAULT 0,
    deal_amount numeric(18,2) DEFAULT 0,
    last_touch_time timestamp without time zone,
    last_touch_desc character varying(200),
    contacts_json character varying(2000),
    refresh_time timestamp without time zone
);


--
-- Name: TABLE ts_customer_profile; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_customer_profile IS '客户需求画像（聚合）';


--
-- Name: COLUMN ts_customer_profile.profile_tag; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_customer_profile.profile_tag IS 'HIGH_POTENTIAL 高潜 / STABLE 稳定 / CHURN_RISK 流失预警';


--
-- Name: ts_demand; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_demand (
    demand_id bigint NOT NULL,
    demand_no character varying(30) NOT NULL,
    space_id bigint,
    demand_source character varying(10) NOT NULL,
    phase1_id bigint,
    demand_name character varying(60) NOT NULL,
    proposer_type character varying(10),
    proposer_id bigint,
    proposer_name character varying(100) NOT NULL,
    industry_code character varying(10) NOT NULL,
    demand_type character varying(20) NOT NULL,
    urgency character varying(10) DEFAULT 'MEDIUM'::character varying NOT NULL,
    expected_value numeric(18,2),
    budget_min numeric(18,2),
    budget_max numeric(18,2),
    description character varying(2000) NOT NULL,
    expected_date date,
    owner_dept_id bigint,
    owner_dept_name character varying(100),
    market_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    demand_status character varying(10) DEFAULT 'DRAFT'::character varying NOT NULL,
    claim_dept_id bigint,
    claim_dept_name character varying(100),
    claim_user_id bigint,
    claim_user_name character varying(60),
    claim_time timestamp without time zone,
    follow_count integer DEFAULT 0 NOT NULL,
    last_follow_time timestamp without time zone,
    clue_id bigint,
    tags character varying(200),
    contact_name character varying(30),
    contact_phone character varying(20),
    publish_user_id bigint,
    publish_time timestamp without time zone,
    close_reason character varying(500),
    del_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_demand; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_demand IS '需求（需求库 / 需求超市 / 门户需求 统一）';


--
-- Name: COLUMN ts_demand.demand_no; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_demand.demand_no IS '需求编号 XQ+yyyyMMdd+6 位';


--
-- Name: COLUMN ts_demand.demand_source; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_demand.demand_source IS 'PORTAL 门户发布 / STAFF 业务员录入 / PHASE1 一期同步';


--
-- Name: COLUMN ts_demand.proposer_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_demand.proposer_type IS 'PARTNER 生态伙伴 / CUSTOMER 客户';


--
-- Name: COLUMN ts_demand.demand_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_demand.demand_type IS 'PURCHASE 数据采购 / PROCESS 数据加工 / CONSULT 方案咨询 / INTEGRATE 系统集成 / OTHER 其他';


--
-- Name: COLUMN ts_demand.urgency; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_demand.urgency IS 'URGENT 紧急 / HIGH 高 / MEDIUM 中 / LOW 低';


--
-- Name: COLUMN ts_demand.market_flag; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_demand.market_flag IS '是否发布到需求超市 0 否 / 1 是';


--
-- Name: COLUMN ts_demand.demand_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_demand.demand_status IS 'DRAFT 草稿 / UNCLAIMED 待认领 / FOLLOWING 跟进中 / CLOSED 已关闭';


--
-- Name: ts_demand_claim; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_demand_claim (
    claim_id bigint NOT NULL,
    demand_id bigint NOT NULL,
    claim_dept_id bigint NOT NULL,
    claim_dept_name character varying(100),
    claim_user_id bigint NOT NULL,
    claim_user_name character varying(60),
    claim_time timestamp without time zone NOT NULL,
    release_time timestamp without time zone,
    release_reason character varying(500)
);


--
-- Name: TABLE ts_demand_claim; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_demand_claim IS '需求认领记录';


--
-- Name: ts_demand_follow; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_demand_follow (
    follow_id bigint NOT NULL,
    demand_id bigint NOT NULL,
    follow_type character varying(20) NOT NULL,
    content character varying(1000) NOT NULL,
    next_time timestamp without time zone,
    follow_user_id bigint,
    follow_user_name character varying(60),
    follow_time timestamp without time zone NOT NULL,
    create_time timestamp without time zone
);


--
-- Name: TABLE ts_demand_follow; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_demand_follow IS '需求跟进记录';


--
-- Name: COLUMN ts_demand_follow.follow_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_demand_follow.follow_type IS 'PHONE 电话 / VISIT 拜访 / WECHAT 微信 / EMAIL 邮件 / MEETING 会议 / CONSULT 发起咨询 / SYSTEM 系统';


--
-- Name: ts_demand_shelf; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_demand_shelf (
    shelf_id bigint NOT NULL,
    space_id bigint NOT NULL,
    demand_id bigint NOT NULL,
    sort_no integer DEFAULT 100 NOT NULL,
    valid_until date,
    shelf_desc character varying(300),
    audit_status character varying(10) DEFAULT 'PENDING'::character varying NOT NULL,
    audit_user_id bigint,
    audit_time timestamp without time zone,
    audit_remark character varying(500),
    shelf_status character varying(10) DEFAULT 'AUDITING'::character varying NOT NULL,
    publish_time timestamp without time zone,
    off_time timestamp without time zone,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_demand_shelf; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_demand_shelf IS '需求上架关系（需求审核队列）';


--
-- Name: COLUMN ts_demand_shelf.audit_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_demand_shelf.audit_status IS 'PENDING 待审核 / APPROVED 通过 / REJECTED 驳回';


--
-- Name: COLUMN ts_demand_shelf.shelf_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_demand_shelf.shelf_status IS 'AUDITING 审核中 / ON 在架 / OFF 已下架 / EXPIRED 已过期';


--
-- Name: ts_knowledge; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_knowledge (
    knowledge_id bigint NOT NULL,
    column_code character varying(20) NOT NULL,
    title character varying(100) NOT NULL,
    summary character varying(300),
    content text NOT NULL,
    source character varying(100),
    effective_date date,
    tags character varying(200),
    top_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    attachment_count integer DEFAULT 0 NOT NULL,
    read_count bigint DEFAULT 0 NOT NULL,
    publish_status character varying(10) DEFAULT 'PUBLISHED'::character varying NOT NULL,
    del_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_knowledge; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_knowledge IS '知识条目';


--
-- Name: COLUMN ts_knowledge.column_code; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_knowledge.column_code IS 'INDUSTRY 行业知识 / CASE 行业案例 / WIKI 公司百科 / GUIDE 业务指导 / SUPPORT 资源支撑 / NEWS 行业动态 / TRAINING 专题培训 / POLICY 政策法规 / MARKETING 营销素材';


--
-- Name: ts_match_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_match_log (
    log_id bigint NOT NULL,
    demand_id bigint NOT NULL,
    match_type character varying(20),
    result_json text,
    result_count integer,
    match_user_id bigint,
    match_time timestamp without time zone NOT NULL
);


--
-- Name: TABLE ts_match_log; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_match_log IS '需求匹配执行日志（结果快照）';


--
-- Name: COLUMN ts_match_log.result_json; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_match_log.result_json IS '[{objType,objId,objName,score,reasons[],source}]';


--
-- Name: ts_message; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_message (
    message_id bigint NOT NULL,
    space_id bigint,
    msg_type character varying(20) NOT NULL,
    title character varying(200) NOT NULL,
    content character varying(2000),
    sender_id bigint,
    sender_name character varying(60) DEFAULT '平台'::character varying,
    biz_type character varying(40),
    biz_id bigint,
    route_path character varying(200),
    target_type character varying(10) DEFAULT 'USER'::character varying NOT NULL,
    target_ids character varying(2000),
    send_time timestamp without time zone NOT NULL,
    del_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    create_by bigint,
    create_time timestamp without time zone
);


--
-- Name: TABLE ts_message; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_message IS '站内消息';


--
-- Name: COLUMN ts_message.msg_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_message.msg_type IS 'AUDIT_RESULT 审核结果 / TASK_REMIND 任务提醒 / DEMAND_MATCH 需求匹配 / NOTICE 系统公告 / PLATFORM 平台通知';


--
-- Name: COLUMN ts_message.target_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_message.target_type IS 'USER 指定用户 / ROLE 角色 / SPACE 全空间 / ALL 全员';


--
-- Name: COLUMN ts_message.target_ids; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_message.target_ids IS '目标 ID 列表，逗号分隔';


--
-- Name: ts_message_read; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_message_read (
    id bigint NOT NULL,
    message_id bigint NOT NULL,
    user_id bigint NOT NULL,
    read_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    read_time timestamp without time zone
);


--
-- Name: TABLE ts_message_read; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_message_read IS '消息已读状态（按人）';


--
-- Name: ts_opportunity; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_opportunity (
    opportunity_id bigint NOT NULL,
    opportunity_no character varying(30) NOT NULL,
    opportunity_name character varying(60) NOT NULL,
    clue_id bigint,
    demand_id bigint,
    customer_name character varying(100) NOT NULL,
    industry_code character varying(10) NOT NULL,
    stage character varying(20) DEFAULT 'CONTACT'::character varying NOT NULL,
    win_rate smallint DEFAULT 20 NOT NULL,
    expected_amount numeric(18,2) NOT NULL,
    weighted_amount numeric(18,2),
    expected_sign_date date NOT NULL,
    competitors character varying(200),
    decision_maker character varying(30),
    decision_title character varying(30),
    product_ids character varying(500),
    owner_user_id bigint NOT NULL,
    owner_name character varying(60),
    owner_dept_id bigint,
    order_no character varying(40),
    order_id bigint,
    lose_reason character varying(20),
    lose_desc character varying(500),
    sign_amount numeric(18,2),
    sign_date date,
    last_push_time timestamp without time zone,
    del_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_opportunity; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_opportunity IS '商机';


--
-- Name: COLUMN ts_opportunity.opportunity_no; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_opportunity.opportunity_no IS 'SJ+yyyyMMdd+6 位';


--
-- Name: COLUMN ts_opportunity.stage; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_opportunity.stage IS 'CONTACT 初步接触(20) / CONFIRM 需求确认(40) / QUOTE 方案报价(60) / NEGOTIATE 商务谈判(80) / WON 赢单(100) / LOST 输单(0)';


--
-- Name: COLUMN ts_opportunity.lose_reason; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_opportunity.lose_reason IS 'PRICE 价格 / MISMATCH 方案不匹配 / BUDGET_CANCEL 客户预算取消 / COMPETITOR 竞品替代 / OTHER';


--
-- Name: ts_opportunity_member; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_opportunity_member (
    id bigint NOT NULL,
    opportunity_id bigint NOT NULL,
    user_id bigint NOT NULL,
    user_name character varying(60),
    member_role character varying(10) DEFAULT 'ASSIST'::character varying NOT NULL
);


--
-- Name: TABLE ts_opportunity_member; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_opportunity_member IS '商机协同人（≤5）';


--
-- Name: COLUMN ts_opportunity_member.member_role; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_opportunity_member.member_role IS 'OWNER 负责人 / ASSIST 协同人';


--
-- Name: ts_opportunity_stage_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_opportunity_stage_log (
    log_id bigint NOT NULL,
    opportunity_id bigint NOT NULL,
    from_stage character varying(20),
    to_stage character varying(20) NOT NULL,
    amount_before numeric(18,2),
    amount_after numeric(18,2),
    description character varying(500) NOT NULL,
    operator_id bigint,
    operator_name character varying(60),
    operate_time timestamp without time zone NOT NULL
);


--
-- Name: TABLE ts_opportunity_stage_log; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_opportunity_stage_log IS '商机阶段变更历史';


--
-- Name: ts_p1_order; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_p1_order (
    order_id bigint NOT NULL,
    order_no character varying(40) NOT NULL,
    space_id bigint,
    product_id bigint NOT NULL,
    product_name character varying(200),
    seller_subject bigint,
    buyer_subject bigint,
    buyer_name character varying(100),
    buyer_user_id bigint,
    amount numeric(18,2) DEFAULT 0 NOT NULL,
    order_status character varying(20) NOT NULL,
    region_city character varying(30),
    industry_code character varying(10),
    order_time timestamp without time zone NOT NULL,
    pay_time timestamp without time zone,
    finish_time timestamp without time zone,
    create_time timestamp without time zone,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_p1_order; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_p1_order IS '一期订单（本地镜像 / 种子；门户下单经适配层写入）';


--
-- Name: COLUMN ts_p1_order.space_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_p1_order.space_id IS '订单归属子空间（无标签的一期数据不计入二期统计）';


--
-- Name: COLUMN ts_p1_order.order_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_p1_order.order_status IS 'CREATED 已创建 / PAID 已支付 / DELIVERING 交付中 / FINISHED 已完成 / CLOSED 已关闭';


--
-- Name: ts_p1_product; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_p1_product (
    product_id bigint NOT NULL,
    product_code character varying(60) NOT NULL,
    product_name character varying(200) NOT NULL,
    product_type character varying(20),
    industry_code character varying(10),
    subject_id bigint,
    subject_name character varying(100),
    delivery_mode character varying(20),
    price_type character varying(10) DEFAULT 'FIXED'::character varying,
    price numeric(18,2),
    price_unit character varying(20),
    spec_desc character varying(500),
    product_desc text,
    data_scope character varying(500),
    api_doc text,
    sample_json text,
    scenes_json character varying(2000),
    cases_json character varying(2000),
    version character varying(20),
    trade_count bigint DEFAULT 0,
    trade_amount numeric(18,2) DEFAULT 0,
    shelf_status character varying(10) DEFAULT 'ON'::character varying NOT NULL,
    phase1_updated timestamp without time zone,
    create_time timestamp without time zone,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_p1_product; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_p1_product IS '一期数据产品（本地镜像 / 种子）';


--
-- Name: COLUMN ts_p1_product.delivery_mode; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_p1_product.delivery_mode IS 'API / DATASET 数据集 / REPORT 报告 / SERVICE 服务';


--
-- Name: COLUMN ts_p1_product.price_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_p1_product.price_type IS 'FIXED 固定 / NEGOTIABLE 面议';


--
-- Name: COLUMN ts_p1_product.scenes_json; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_p1_product.scenes_json IS '应用场景 [{title,desc}] 最多 6 条';


--
-- Name: COLUMN ts_p1_product.cases_json; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_p1_product.cases_json IS '客户案例 [{customer,summary,date}]';


--
-- Name: ts_p1_resource; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_p1_resource (
    resource_id bigint NOT NULL,
    resource_code character varying(60) NOT NULL,
    resource_name character varying(200) NOT NULL,
    resource_type character varying(20) NOT NULL,
    category_l1 character varying(60),
    category_l2 character varying(60),
    industry_code character varying(10),
    source_dept character varying(100),
    subject_id bigint,
    subject_name character varying(100),
    business_desc character varying(1000),
    update_freq character varying(20),
    data_scale character varying(20),
    data_scale_desc character varying(60),
    security_level character varying(20),
    provider_name character varying(100),
    provider_contact character varying(60),
    sample_json text,
    shelf_status character varying(10) DEFAULT 'ON'::character varying NOT NULL,
    phase1_updated timestamp without time zone,
    create_time timestamp without time zone,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_p1_resource; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_p1_resource IS '一期数据资源（本地镜像 / 种子）';


--
-- Name: COLUMN ts_p1_resource.resource_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_p1_resource.resource_type IS 'DATASET 数据集 / API / FILE 文件';


--
-- Name: COLUMN ts_p1_resource.update_freq; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_p1_resource.update_freq IS 'REALTIME / DAILY / WEEKLY / MONTHLY';


--
-- Name: COLUMN ts_p1_resource.data_scale; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_p1_resource.data_scale IS 'W 万级 / SW 十万级 / BW 百万级 / QW 千万级以上';


--
-- Name: COLUMN ts_p1_resource.security_level; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_p1_resource.security_level IS 'PUBLIC 公开 / INTERNAL 内部 / SENSITIVE 敏感 / CORE 核心';


--
-- Name: ts_p1_resource_field; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_p1_resource_field (
    field_id bigint NOT NULL,
    resource_id bigint NOT NULL,
    field_name character varying(60) NOT NULL,
    field_type character varying(30),
    is_sensitive character(1) DEFAULT '0'::bpchar,
    field_desc character varying(255),
    sort_no integer DEFAULT 0
);


--
-- Name: TABLE ts_p1_resource_field; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_p1_resource_field IS '一期资源字段清单';


--
-- Name: ts_p1_subject; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_p1_subject (
    subject_id bigint NOT NULL,
    subject_name character varying(100) NOT NULL,
    credit_code character varying(18),
    subject_type character varying(20),
    industry_name character varying(60),
    region_province character varying(30),
    region_city character varying(30),
    legal_person character varying(30),
    contact_name character varying(30),
    contact_phone character varying(20),
    register_date date,
    intro character varying(1000),
    logo_oss_id bigint,
    create_time timestamp without time zone,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_p1_subject; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_p1_subject IS '一期主体（本地镜像 / 种子）';


--
-- Name: ts_partner; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_partner (
    partner_id bigint NOT NULL,
    partner_no character varying(30) NOT NULL,
    space_id bigint NOT NULL,
    subject_id bigint,
    partner_name character varying(100) NOT NULL,
    display_name character varying(100),
    credit_code character varying(18) NOT NULL,
    subject_type character varying(20) NOT NULL,
    roles character varying(100),
    industry_codes character varying(40),
    capability_tags character varying(500),
    partner_level character varying(10) DEFAULT 'NORMAL'::character varying NOT NULL,
    coop_status character varying(10) DEFAULT 'ACTIVE'::character varying NOT NULL,
    coop_start_date date,
    last_coop_time timestamp without time zone,
    manager_user_id bigint,
    manager_name character varying(60),
    legal_person character varying(20),
    contact_name character varying(30),
    contact_phone character varying(20),
    contact_email character varying(60),
    register_address character varying(200),
    region_city character varying(30),
    register_capital numeric(18,2),
    establish_date date,
    business_scope character varying(1000),
    capability_desc character varying(1000),
    intro character varying(1000),
    logo_oss_id bigint,
    rating_score numeric(3,1),
    qual_status character varying(10) DEFAULT 'VALID'::character varying NOT NULL,
    qual_expire_date date,
    account_user_id bigint,
    del_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    remark character varying(500)
);


--
-- Name: TABLE ts_partner; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_partner IS '伙伴档案';


--
-- Name: COLUMN ts_partner.partner_no; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner.partner_no IS '伙伴编号 HB-{行业码}-{5 位序号}';


--
-- Name: COLUMN ts_partner.roles; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner.roles IS '身份：SELLER/SERVICE_PROVIDER/BUYER，逗号分隔';


--
-- Name: COLUMN ts_partner.capability_tags; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner.capability_tags IS '能力标签，最多 10 个，逗号分隔';


--
-- Name: COLUMN ts_partner.partner_level; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner.partner_level IS 'STRATEGIC 战略 / CORE 核心 / NORMAL 普通';


--
-- Name: COLUMN ts_partner.coop_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner.coop_status IS 'ACTIVE 合作中 / PAUSED 暂停 / TERMINATED 终止（影响任务受理资格）';


--
-- Name: COLUMN ts_partner.rating_score; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner.rating_score IS '服务评价分 0–5 一位小数';


--
-- Name: COLUMN ts_partner.account_user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner.account_user_id IS '伙伴登录账号（sys_user）';


--
-- Name: ts_partner_apply; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_partner_apply (
    apply_id bigint NOT NULL,
    apply_no character varying(30) NOT NULL,
    space_id bigint NOT NULL,
    subject_id bigint,
    subject_name character varying(100) NOT NULL,
    credit_code character varying(18) NOT NULL,
    subject_type character varying(20) NOT NULL,
    apply_role character varying(20) NOT NULL,
    opened_roles character varying(100),
    industry_codes character varying(40) NOT NULL,
    register_capital numeric(18,2),
    establish_date date,
    legal_person character varying(20) NOT NULL,
    contact_name character varying(30) NOT NULL,
    contact_phone character varying(20) NOT NULL,
    contact_email character varying(60) NOT NULL,
    register_address character varying(200),
    business_scope character varying(1000),
    capability_desc character varying(1000),
    join_channel character varying(20) DEFAULT 'SELF'::character varying NOT NULL,
    recommender_id bigint,
    recommender_name character varying(60),
    recommend_dept_id bigint,
    join_desc character varying(500),
    audit_status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    audit_user_id bigint,
    audit_user_name character varying(60),
    audit_time timestamp without time zone,
    reject_reason character varying(500),
    partner_id bigint,
    apply_time timestamp without time zone,
    apply_user_id bigint,
    del_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_partner_apply; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_partner_apply IS '入驻申请';


--
-- Name: COLUMN ts_partner_apply.subject_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner_apply.subject_type IS 'DATA_SERVICE 数据服务商 / DATA_TRADER 数据商 / THIRD_PARTY 第三方机构 / EXPERT 专家';


--
-- Name: COLUMN ts_partner_apply.apply_role; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner_apply.apply_role IS '本次申请身份：SELLER 卖方 / SERVICE_PROVIDER 服务商 / BUYER 买方';


--
-- Name: COLUMN ts_partner_apply.opened_roles; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner_apply.opened_roles IS '已开通身份，逗号分隔';


--
-- Name: COLUMN ts_partner_apply.industry_codes; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner_apply.industry_codes IS '所属行业，最多 3 个，逗号分隔';


--
-- Name: COLUMN ts_partner_apply.join_channel; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner_apply.join_channel IS 'INVEST 招商 / REFERRAL 伙伴推荐 / SELF 自主申请';


--
-- Name: COLUMN ts_partner_apply.audit_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner_apply.audit_status IS 'UNSUBMITTED 待提交 / PENDING 审核中 / APPROVED 已通过 / REJECTED 已驳回';


--
-- Name: ts_partner_coop_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_partner_coop_log (
    log_id bigint NOT NULL,
    partner_id bigint NOT NULL,
    log_type character varying(20) NOT NULL,
    ref_type character varying(20),
    ref_id bigint,
    title character varying(200),
    score numeric(3,1),
    amount numeric(18,2),
    result character varying(20),
    content character varying(1000),
    operator_id bigint,
    operator_name character varying(60),
    log_time timestamp without time zone NOT NULL
);


--
-- Name: TABLE ts_partner_coop_log; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_partner_coop_log IS '伙伴合作记录 / 贡献明细 / 评级记录 / 状态变更';


--
-- Name: COLUMN ts_partner_coop_log.log_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner_coop_log.log_type IS 'STATUS 状态变更 / TASK 任务 / DELIVERY 交付 / ACCEPT 验收 / RATING 评级 / CONTRIBUTION 贡献';


--
-- Name: ts_partner_level_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_partner_level_log (
    log_id bigint NOT NULL,
    partner_id bigint NOT NULL,
    from_level character varying(10),
    to_level character varying(10) NOT NULL,
    reason character varying(500),
    operator_id bigint,
    operator_name character varying(60),
    operate_time timestamp without time zone NOT NULL
);


--
-- Name: TABLE ts_partner_level_log; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_partner_level_log IS '伙伴分级变更流水';


--
-- Name: ts_partner_qualification; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_partner_qualification (
    qual_id bigint NOT NULL,
    apply_id bigint,
    partner_id bigint,
    qual_type character varying(20) NOT NULL,
    qual_name character varying(100) NOT NULL,
    cert_no character varying(60),
    issuer character varying(100),
    valid_from date,
    valid_until date,
    oss_id bigint,
    status character varying(10) DEFAULT 'VALID'::character varying NOT NULL,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_partner_qualification; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_partner_qualification IS '伙伴资质证书';


--
-- Name: COLUMN ts_partner_qualification.qual_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner_qualification.qual_type IS 'LICENSE 营业执照 / CERT 资质证明 / OTHER';


--
-- Name: COLUMN ts_partner_qualification.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_partner_qualification.status IS 'VALID 正常 / EXPIRING 即将到期 / EXPIRED 已过期';


--
-- Name: ts_portal_consult; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_portal_consult (
    consult_id bigint NOT NULL,
    space_id bigint NOT NULL,
    obj_type character varying(10) NOT NULL,
    obj_id bigint NOT NULL,
    obj_name character varying(200),
    consult_type character varying(10) DEFAULT 'CONSULT'::character varying NOT NULL,
    consult_user_id bigint,
    consult_name character varying(60),
    consult_phone character varying(20),
    content character varying(1000) NOT NULL,
    reply_content character varying(1000),
    reply_time timestamp without time zone,
    status character varying(10) DEFAULT 'PENDING'::character varying NOT NULL,
    create_time timestamp without time zone
);


--
-- Name: TABLE ts_portal_consult; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_portal_consult IS '门户咨询（产品 / 需求响应 / 资源咨询提供方）';


--
-- Name: COLUMN ts_portal_consult.obj_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_portal_consult.obj_type IS 'PRODUCT / DEMAND / RESOURCE / PARTNER';


--
-- Name: COLUMN ts_portal_consult.consult_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_portal_consult.consult_type IS 'CONSULT 咨询 / ORDER 订购·申请使用意向（二期不做下单，由运营跟进）';


--
-- Name: ts_portal_review; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_portal_review (
    review_id bigint NOT NULL,
    space_id bigint NOT NULL,
    product_id bigint NOT NULL,
    order_id bigint,
    reviewer_name character varying(100),
    reviewer_user_id bigint,
    score smallint NOT NULL,
    content character varying(500),
    review_time timestamp without time zone NOT NULL,
    status character(1) DEFAULT '0'::bpchar NOT NULL
);


--
-- Name: TABLE ts_portal_review; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_portal_review IS '门户产品客户评价';


--
-- Name: ts_prd_space_rel; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_prd_space_rel (
    rel_id bigint NOT NULL,
    space_id bigint NOT NULL,
    product_id bigint NOT NULL,
    heat_tag character varying(20),
    preset_flag character(1) DEFAULT '0'::bpchar,
    create_by bigint,
    create_time timestamp without time zone
);


--
-- Name: TABLE ts_prd_space_rel; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_prd_space_rel IS '产品-空间绑定';


--
-- Name: COLUMN ts_prd_space_rel.heat_tag; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_prd_space_rel.heat_tag IS 'HOT 高频使用 / ACTIVE 近期活跃 / NEW 新品';


--
-- Name: ts_project; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_project (
    project_id bigint NOT NULL,
    project_no character varying(30) NOT NULL,
    project_name character varying(60) NOT NULL,
    opportunity_id bigint,
    order_id bigint NOT NULL,
    order_no character varying(40) NOT NULL,
    customer_name character varying(100) NOT NULL,
    sign_amount numeric(18,2) NOT NULL,
    owner_user_id bigint NOT NULL,
    owner_name character varying(60),
    owner_dept_id bigint,
    plan_start_date date NOT NULL,
    plan_end_date date NOT NULL,
    actual_end_date date,
    delivery_content character varying(2000) NOT NULL,
    project_status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    progress smallint DEFAULT 0 NOT NULL,
    risk_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    risk_desc character varying(500),
    milestone_total integer DEFAULT 0 NOT NULL,
    milestone_done integer DEFAULT 0 NOT NULL,
    acceptance_status character varying(20),
    close_desc character varying(500),
    close_time timestamp without time zone,
    del_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_project; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_project IS '项目';


--
-- Name: COLUMN ts_project.project_no; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_project.project_no IS 'XM+yyyyMMdd+6 位';


--
-- Name: COLUMN ts_project.project_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_project.project_status IS 'PENDING 待启动(待交付) / IN_PROGRESS 进行中(交付中) / DELAYED 已延期 / DELIVERED 已交付 / CLOSED 已结项 / TERMINATED 已终止';


--
-- Name: ts_project_acceptance; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_project_acceptance (
    acceptance_id bigint NOT NULL,
    project_id bigint NOT NULL,
    acceptance_type character varying(10) NOT NULL,
    initiate_user_id bigint,
    initiate_time timestamp without time zone NOT NULL,
    result character varying(10),
    opinion character varying(500),
    confirm_user_id bigint,
    confirm_time timestamp without time zone
);


--
-- Name: TABLE ts_project_acceptance; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_project_acceptance IS '项目验收 / 结项记录';


--
-- Name: COLUMN ts_project_acceptance.acceptance_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_project_acceptance.acceptance_type IS 'ACCEPT 验收 / CLOSE 结项';


--
-- Name: COLUMN ts_project_acceptance.result; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_project_acceptance.result IS 'PASS 通过 / REJECT 不通过';


--
-- Name: ts_project_deliverable; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_project_deliverable (
    deliverable_id bigint NOT NULL,
    project_id bigint NOT NULL,
    deliverable_type character varying(20) NOT NULL,
    title character varying(100) NOT NULL,
    oss_id bigint,
    description character varying(500),
    upload_user_id bigint,
    upload_time timestamp without time zone NOT NULL
);


--
-- Name: TABLE ts_project_deliverable; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_project_deliverable IS '项目交付物 / 结项附件';


--
-- Name: COLUMN ts_project_deliverable.deliverable_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_project_deliverable.deliverable_type IS 'DELIVERABLE 交付物 / ACCEPTANCE 验收单 / CLOSE 结项报告';


--
-- Name: ts_project_member; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_project_member (
    id bigint NOT NULL,
    project_id bigint NOT NULL,
    user_id bigint NOT NULL,
    user_name character varying(60),
    role_name character varying(30)
);


--
-- Name: TABLE ts_project_member; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_project_member IS '项目成员（≤20）';


--
-- Name: ts_project_milestone; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_project_milestone (
    milestone_id bigint NOT NULL,
    project_id bigint NOT NULL,
    milestone_name character varying(60) NOT NULL,
    plan_date date NOT NULL,
    owner_user_id bigint,
    owner_name character varying(60),
    done_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    done_date date,
    sort_no integer DEFAULT 0
);


--
-- Name: TABLE ts_project_milestone; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_project_milestone IS '项目里程碑（≤10）';


--
-- Name: ts_project_minutes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_project_minutes (
    minutes_id bigint NOT NULL,
    project_id bigint NOT NULL,
    title character varying(100) NOT NULL,
    content character varying(2000) NOT NULL,
    attendees character varying(300),
    meeting_time timestamp without time zone NOT NULL,
    record_user_id bigint,
    record_user_name character varying(60),
    create_time timestamp without time zone
);


--
-- Name: TABLE ts_project_minutes; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_project_minutes IS '项目沟通纪要';


--
-- Name: ts_project_weekly; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_project_weekly (
    weekly_id bigint NOT NULL,
    project_id bigint NOT NULL,
    year_week character varying(8) NOT NULL,
    progress smallint NOT NULL,
    done_content character varying(1000) NOT NULL,
    next_plan character varying(1000),
    risk_issue character varying(500),
    report_user_id bigint,
    report_user_name character varying(60),
    report_time timestamp without time zone NOT NULL
);


--
-- Name: TABLE ts_project_weekly; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_project_weekly IS '项目周报（同项目同周唯一，可覆盖）';


--
-- Name: COLUMN ts_project_weekly.year_week; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_project_weekly.year_week IS '年周 yyyyWww，如 2026W50';


--
-- Name: ts_report; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_report (
    report_id bigint NOT NULL,
    task_id bigint NOT NULL,
    report_title character varying(100) NOT NULL,
    template_code character varying(20) NOT NULL,
    period_value character varying(20) NOT NULL,
    space_scope character varying(10) NOT NULL,
    space_id bigint,
    export_format character varying(10) NOT NULL,
    oss_id bigint,
    file_size bigint,
    page_count integer,
    structure_json text,
    generate_user_id bigint,
    generate_user_name character varying(60),
    generate_time timestamp without time zone NOT NULL,
    del_flag character(1) DEFAULT '0'::bpchar NOT NULL
);


--
-- Name: TABLE ts_report; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_report IS '报告';


--
-- Name: COLUMN ts_report.structure_json; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_report.structure_json IS '正文结构：[{sectionCode,title,order}]（在线预览目录）';


--
-- Name: ts_report_section; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_report_section (
    section_id bigint NOT NULL,
    report_id bigint NOT NULL,
    section_code character varying(30) NOT NULL,
    title character varying(100) NOT NULL,
    sort_no integer DEFAULT 0 NOT NULL,
    content_html text,
    chart_json text,
    metrics_json text
);


--
-- Name: TABLE ts_report_section; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_report_section IS '报告章节（按章节分页加载）';


--
-- Name: ts_report_task; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_report_task (
    task_id bigint NOT NULL,
    task_no character varying(30) NOT NULL,
    template_code character varying(20) NOT NULL,
    period_value character varying(20) NOT NULL,
    space_scope character varying(10) DEFAULT 'ALL'::character varying NOT NULL,
    space_id bigint,
    sections character varying(500) NOT NULL,
    export_format character varying(10) DEFAULT 'PDF'::character varying NOT NULL,
    report_title character varying(100),
    notify_user_ids character varying(500),
    task_status character varying(10) DEFAULT 'QUEUED'::character varying NOT NULL,
    progress smallint DEFAULT 0 NOT NULL,
    fail_reason character varying(500),
    retry_count smallint DEFAULT 0 NOT NULL,
    report_id bigint,
    start_time timestamp without time zone,
    end_time timestamp without time zone,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_report_task; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_report_task IS '报告生成任务（防重复提交：同模板+周期+范围+格式+人 唯一）';


--
-- Name: COLUMN ts_report_task.template_code; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_report_task.template_code IS 'DAILY 日报 / WEEKLY 周报 / MONTHLY 月报 / TOPIC 专题';


--
-- Name: COLUMN ts_report_task.task_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_report_task.task_status IS 'QUEUED 排队中 / RUNNING 生成中 / SUCCESS 成功 / FAILED 失败';


--
-- Name: ts_res_apply; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_res_apply (
    apply_id bigint NOT NULL,
    apply_no character varying(30) NOT NULL,
    space_id bigint,
    resource_id bigint NOT NULL,
    resource_name character varying(200),
    purpose character varying(500) NOT NULL,
    period_from date NOT NULL,
    period_to date NOT NULL,
    use_scope character varying(20) NOT NULL,
    contact_name character varying(30) NOT NULL,
    contact_phone character varying(20) NOT NULL,
    need_consult character(1) DEFAULT '0'::bpchar,
    apply_status character varying(10) DEFAULT 'PENDING'::character varying NOT NULL,
    audit_remark character varying(500),
    apply_time timestamp without time zone,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_res_apply; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_res_apply IS '资源便捷申请';


--
-- Name: COLUMN ts_res_apply.use_scope; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_res_apply.use_scope IS 'DEPT 本部门内部 / CROSS_DEPT 跨部门 / EXTERNAL 对外服务';


--
-- Name: ts_sensitive_view_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_sensitive_view_log (
    log_id bigint NOT NULL,
    action character varying(30) NOT NULL,
    obj_type character varying(30) NOT NULL,
    obj_id bigint NOT NULL,
    field_name character varying(60),
    space_id bigint,
    user_id bigint NOT NULL,
    user_name character varying(60),
    view_ip character varying(64),
    view_time timestamp without time zone NOT NULL,
    remark character varying(255)
);


--
-- Name: TABLE ts_sensitive_view_log; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_sensitive_view_log IS '敏感信息查看 / 下载留痕';


--
-- Name: COLUMN ts_sensitive_view_log.action; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_sensitive_view_log.action IS 'VIEW_PLAIN 查看明文 / PREVIEW 在线预览 / DOWNLOAD 下载 / ENTER_PREVIEW 进入预览态';


--
-- Name: ts_seq; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_seq (
    seq_key character varying(40) NOT NULL,
    seq_date character varying(8) NOT NULL,
    seq_value bigint DEFAULT 0 NOT NULL,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_seq; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_seq IS '业务编号序列表（前缀+日期维度自增）';


--
-- Name: COLUMN ts_seq.seq_key; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_seq.seq_key IS '序列键，如 SH / CP / HB';


--
-- Name: COLUMN ts_seq.seq_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_seq.seq_date IS '日期 yyyyMMdd';


--
-- Name: COLUMN ts_seq.seq_value; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_seq.seq_value IS '当前序号';


--
-- Name: ts_shelf_apply; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_shelf_apply (
    apply_id bigint NOT NULL,
    apply_no character varying(30) NOT NULL,
    space_id bigint NOT NULL,
    obj_type character varying(10) NOT NULL,
    obj_id bigint NOT NULL,
    obj_code character varying(60),
    obj_name character varying(200) NOT NULL,
    obj_category character varying(100),
    source_dept character varying(100),
    subject_id bigint,
    subject_name character varying(100),
    product_version character varying(20),
    apply_type character varying(10) NOT NULL,
    shelf_desc character varying(300),
    applicant_id bigint,
    applicant_name character varying(60),
    applicant_phone character varying(20),
    audit_status character varying(10) DEFAULT 'PENDING'::character varying NOT NULL,
    audit_user_id bigint,
    audit_user_name character varying(60),
    audit_time timestamp without time zone,
    audit_remark character varying(500),
    apply_time timestamp without time zone,
    del_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_shelf_apply; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_shelf_apply IS '上下架申请（资源 SH- / 产品 CP-）';


--
-- Name: COLUMN ts_shelf_apply.obj_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_shelf_apply.obj_type IS 'RESOURCE 数据资源 / PRODUCT 数据产品';


--
-- Name: COLUMN ts_shelf_apply.obj_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_shelf_apply.obj_id IS '一期对象 ID（经适配层）';


--
-- Name: COLUMN ts_shelf_apply.subject_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_shelf_apply.subject_id IS '对象所属主体（卖方 / 服务商按主体过滤）';


--
-- Name: COLUMN ts_shelf_apply.apply_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_shelf_apply.apply_type IS 'ON 上架 / OFF 下架';


--
-- Name: COLUMN ts_shelf_apply.audit_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_shelf_apply.audit_status IS 'PENDING 待审批 / APPROVED 通过 / REJECTED 驳回';


--
-- Name: ts_shelf_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_shelf_item (
    item_id bigint NOT NULL,
    space_id bigint NOT NULL,
    obj_type character varying(10) NOT NULL,
    obj_id bigint NOT NULL,
    obj_code character varying(60),
    obj_name character varying(200) NOT NULL,
    subject_id bigint,
    subject_name character varying(100),
    product_version character varying(20),
    shelf_desc character varying(300),
    shelf_status character varying(10) DEFAULT 'ON'::character varying NOT NULL,
    shelf_time timestamp without time zone,
    off_time timestamp without time zone,
    shelf_user_id bigint,
    shelf_user_name character varying(60),
    last_apply_id bigint,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_shelf_item; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_shelf_item IS '本空间在架对象';


--
-- Name: COLUMN ts_shelf_item.shelf_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_shelf_item.shelf_status IS 'ON 在架 / OFF 下架 / AUDITING 审批中';


--
-- Name: ts_solution; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_solution (
    solution_id bigint NOT NULL,
    solution_no character varying(30) NOT NULL,
    space_id bigint,
    solution_name character varying(60) NOT NULL,
    industry_code character varying(10) NOT NULL,
    scene_summary character varying(1000) NOT NULL,
    approach text NOT NULL,
    arch_oss_id bigint,
    case_desc character varying(1000),
    publish_status character varying(10) DEFAULT 'DRAFT'::character varying NOT NULL,
    publish_time timestamp without time zone,
    owner_user_id bigint,
    owner_name character varying(60),
    owner_dept_id bigint,
    del_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_solution; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_solution IS '场景解决方案';


--
-- Name: COLUMN ts_solution.publish_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_solution.publish_status IS 'DRAFT 草稿 / PUBLISHED 已发布 / OFFLINE 已下架';


--
-- Name: ts_solution_ref; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_solution_ref (
    ref_id bigint NOT NULL,
    solution_id bigint NOT NULL,
    demand_id bigint NOT NULL,
    ref_user_id bigint,
    ref_time timestamp without time zone NOT NULL
);


--
-- Name: TABLE ts_solution_ref; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_solution_ref IS '方案引用到需求的记录';


--
-- Name: ts_solution_rel; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_solution_rel (
    rel_id bigint NOT NULL,
    solution_id bigint NOT NULL,
    rel_type character varying(10) NOT NULL,
    obj_id bigint NOT NULL,
    obj_name character varying(200),
    sort_no integer DEFAULT 0
);


--
-- Name: TABLE ts_solution_rel; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_solution_rel IS '方案关联的一期产品 / 资源（各 ≤20）';


--
-- Name: COLUMN ts_solution_rel.rel_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_solution_rel.rel_type IS 'PRODUCT / RESOURCE';


--
-- Name: ts_space; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_space (
    space_id bigint NOT NULL,
    space_name character varying(30) NOT NULL,
    space_code character varying(20) NOT NULL,
    industry_code character varying(10) NOT NULL,
    template_code character varying(10),
    portal_url character varying(255),
    owner_user_id bigint,
    owner_name character varying(60),
    owner_phone character varying(20),
    operator_subject character varying(100),
    intro character varying(200),
    positioning character varying(1000),
    main_sources character varying(500),
    theme_color character varying(9),
    status character varying(10) DEFAULT 'DRAFT'::character varying NOT NULL,
    approve_status character varying(10) DEFAULT 'UNSUBMITTED'::character varying NOT NULL,
    approve_remark character varying(500),
    progress_portal character(1) DEFAULT '0'::bpchar NOT NULL,
    progress_center character(1) DEFAULT '0'::bpchar NOT NULL,
    progress_shelf character(1) DEFAULT '0'::bpchar NOT NULL,
    effective_time timestamp without time zone,
    disable_time timestamp without time zone,
    sort_no integer DEFAULT 100,
    del_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    remark character varying(500)
);


--
-- Name: TABLE ts_space; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_space IS '子空间';


--
-- Name: COLUMN ts_space.space_code; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space.space_code IS '空间编码 4–20 位大写字母数字，创建后不可改';


--
-- Name: COLUMN ts_space.industry_code; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space.industry_code IS '所属行业：FIN/CUL/MED/IND/GEO/MET/LOG';


--
-- Name: COLUMN ts_space.portal_url; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space.portal_url IS '门户地址（生效后生成）';


--
-- Name: COLUMN ts_space.owner_user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space.owner_user_id IS '空间负责人（一期已注册用户）';


--
-- Name: COLUMN ts_space.operator_subject; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space.operator_subject IS '运营主体';


--
-- Name: COLUMN ts_space.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space.status IS 'DRAFT 草稿 / PENDING 待审批 / EFFECTIVE 已生效 / DISABLED 已停用';


--
-- Name: COLUMN ts_space.approve_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space.approve_status IS 'UNSUBMITTED 未提交 / APPROVING 审批中 / APPROVED 通过 / REJECTED 驳回';


--
-- Name: COLUMN ts_space.progress_portal; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space.progress_portal IS '建设进度-门户 0 未完成 / 1 完成';


--
-- Name: COLUMN ts_space.progress_center; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space.progress_center IS '建设进度-运营中心';


--
-- Name: COLUMN ts_space.progress_shelf; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space.progress_shelf IS '建设进度-资源上架';


--
-- Name: ts_space_apply; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_space_apply (
    apply_id bigint NOT NULL,
    apply_no character varying(30) NOT NULL,
    space_id bigint,
    space_name character varying(30) NOT NULL,
    space_code character varying(20) NOT NULL,
    industry_code character varying(10) NOT NULL,
    template_code character varying(10),
    operator_subject character varying(100),
    owner_user_id bigint,
    owner_name character varying(60),
    owner_phone character varying(20),
    planned_open_date date,
    positioning character varying(1000),
    intro character varying(200),
    portal_title character varying(20),
    theme_color character varying(9),
    apply_status character varying(10) DEFAULT 'DRAFT'::character varying NOT NULL,
    current_step smallint DEFAULT 1 NOT NULL,
    audit_user_id bigint,
    audit_user_name character varying(60),
    audit_time timestamp without time zone,
    audit_remark character varying(500),
    submit_time timestamp without time zone,
    del_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_space_apply; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_space_apply IS '子空间创建申请';


--
-- Name: COLUMN ts_space_apply.apply_no; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space_apply.apply_no IS '申请单号 KJ+yyyyMMdd+6 位';


--
-- Name: COLUMN ts_space_apply.apply_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space_apply.apply_status IS 'DRAFT 草稿 / PENDING 待审批 / APPROVED 已通过 / REJECTED 已驳回 / WITHDRAWN 已撤回';


--
-- Name: COLUMN ts_space_apply.current_step; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space_apply.current_step IS '流程步骤 1 提交申请 / 2 平台审核 / 3 开通门户 / 4 开通运营中心';


--
-- Name: ts_space_member; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_space_member (
    member_id bigint NOT NULL,
    space_id bigint NOT NULL,
    user_id bigint NOT NULL,
    user_name character varying(60),
    phone character varying(20),
    dept_id bigint,
    member_role character varying(20) DEFAULT 'OPERATOR'::character varying NOT NULL,
    status character(1) DEFAULT '0'::bpchar NOT NULL,
    join_time timestamp without time zone,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone,
    remark character varying(255)
);


--
-- Name: TABLE ts_space_member; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_space_member IS '子空间成员';


--
-- Name: COLUMN ts_space_member.member_role; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space_member.member_role IS 'SPACE_ADMIN 空间管理员 / OPERATOR 操作员 / VIEWER 只读';


--
-- Name: ts_space_portal_banner; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_space_portal_banner (
    banner_id bigint NOT NULL,
    space_id bigint NOT NULL,
    oss_id bigint NOT NULL,
    title character varying(60),
    link_url character varying(255),
    sort_no integer DEFAULT 0 NOT NULL,
    create_by bigint,
    create_time timestamp without time zone
);


--
-- Name: TABLE ts_space_portal_banner; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_space_portal_banner IS '子空间门户轮播图';


--
-- Name: ts_space_portal_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_space_portal_config (
    config_id bigint NOT NULL,
    space_id bigint NOT NULL,
    portal_title character varying(20) NOT NULL,
    logo_oss_id bigint,
    theme_color character varying(9),
    slogan character varying(100),
    intro character varying(200),
    columns_json character varying(1000),
    publish_time timestamp without time zone,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_space_portal_config; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_space_portal_config IS '子空间门户配置';


--
-- Name: COLUMN ts_space_portal_config.columns_json; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space_portal_config.columns_json IS '门户栏目 JSON（由模板带入，可改）';


--
-- Name: ts_space_portal_recommend; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_space_portal_recommend (
    recommend_id bigint NOT NULL,
    space_id bigint NOT NULL,
    partner_id bigint NOT NULL,
    sort_no integer DEFAULT 0 NOT NULL,
    create_by bigint,
    create_time timestamp without time zone
);


--
-- Name: TABLE ts_space_portal_recommend; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_space_portal_recommend IS '子空间门户推荐数仓（伙伴）';


--
-- Name: ts_space_template; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_space_template (
    template_id bigint NOT NULL,
    template_code character varying(10) NOT NULL,
    industry_code character varying(10) NOT NULL,
    industry_name character varying(30) NOT NULL,
    theme_color character varying(9) NOT NULL,
    default_title character varying(40),
    default_columns character varying(1000),
    industry_tags character varying(200),
    preview_url character varying(255),
    sort_no integer DEFAULT 0 NOT NULL,
    status character(1) DEFAULT '0'::bpchar NOT NULL,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_space_template; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_space_template IS '子空间行业预置模板（1.3 子空间预置）';


--
-- Name: COLUMN ts_space_template.template_code; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space_template.template_code IS '模板编码：FIN/CUL/MED/IND/GEO/MET/LOG';


--
-- Name: COLUMN ts_space_template.theme_color; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space_template.theme_color IS '默认配色 十六进制';


--
-- Name: COLUMN ts_space_template.default_columns; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space_template.default_columns IS '默认栏目 JSON 数组：[{code,name,sort}]';


--
-- Name: COLUMN ts_space_template.industry_tags; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_space_template.industry_tags IS '行业标签，逗号分隔';


--
-- Name: ts_stat_daily; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_stat_daily (
    stat_date date NOT NULL,
    space_id bigint NOT NULL,
    industry_code character varying(10),
    region_city character varying(30),
    order_count bigint DEFAULT 0 NOT NULL,
    order_amount numeric(18,2) DEFAULT 0 NOT NULL,
    active_users bigint DEFAULT 0 NOT NULL,
    new_demands bigint DEFAULT 0 NOT NULL,
    new_partners bigint DEFAULT 0 NOT NULL,
    new_solutions bigint DEFAULT 0 NOT NULL,
    shelf_resources bigint DEFAULT 0 NOT NULL,
    shelf_products bigint DEFAULT 0 NOT NULL,
    visit_count bigint DEFAULT 0 NOT NULL,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_stat_daily; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_stat_daily IS '经营日汇总（按空间；定时任务 T+1 生成，当日实时补算）';


--
-- Name: ts_stat_dim_daily; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_stat_dim_daily (
    stat_date date NOT NULL,
    space_id bigint NOT NULL,
    dim_type character varying(20) NOT NULL,
    dim_value character varying(60) NOT NULL,
    dim_name character varying(100),
    order_count bigint DEFAULT 0 NOT NULL,
    order_amount numeric(18,2) DEFAULT 0 NOT NULL,
    demand_count bigint DEFAULT 0 NOT NULL,
    partner_count bigint DEFAULT 0 NOT NULL,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_stat_dim_daily; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_stat_dim_daily IS '经营维度日汇总（行业 / 区域 / 伙伴 / 产品）';


--
-- Name: COLUMN ts_stat_dim_daily.dim_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_stat_dim_daily.dim_type IS 'INDUSTRY / REGION / PARTNER / PRODUCT';


--
-- Name: ts_stat_target; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_stat_target (
    target_id bigint NOT NULL,
    space_id bigint DEFAULT 0 NOT NULL,
    period_type character varying(10) DEFAULT 'MONTH'::character varying NOT NULL,
    period_value character varying(20) NOT NULL,
    metric character varying(30) NOT NULL,
    target_value numeric(18,2) DEFAULT 0 NOT NULL,
    remark character varying(200),
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_stat_target; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_stat_target IS '经营目标值（P23 目标达成率分母；空间 × 周期 × 指标 唯一）';


--
-- Name: COLUMN ts_stat_target.target_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_stat_target.target_id IS '主键（雪花 ID；种子段 250000–259999）';


--
-- Name: COLUMN ts_stat_target.space_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_stat_target.space_id IS '空间 ID；0 = 全部空间';


--
-- Name: COLUMN ts_stat_target.period_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_stat_target.period_type IS 'MONTH 月 / QUARTER 季 / YEAR 年';


--
-- Name: COLUMN ts_stat_target.period_value; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_stat_target.period_value IS '周期值：YYYY-MM / YYYY-Qn / YYYY';


--
-- Name: COLUMN ts_stat_target.metric; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_stat_target.metric IS '指标键，与 ts_stat_daily 列名一致：order_count / order_amount / active_users / new_demands / new_partners / new_solutions / visit_count';


--
-- Name: COLUMN ts_stat_target.target_value; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_stat_target.target_value IS '目标值（金额单位元）';


--
-- Name: COLUMN ts_stat_target.remark; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_stat_target.remark IS '备注';


--
-- Name: COLUMN ts_stat_target.create_dept; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_stat_target.create_dept IS '创建部门';


--
-- Name: COLUMN ts_stat_target.create_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_stat_target.create_by IS '创建人';


--
-- Name: COLUMN ts_stat_target.create_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_stat_target.create_time IS '创建时间';


--
-- Name: COLUMN ts_stat_target.update_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_stat_target.update_by IS '更新人';


--
-- Name: COLUMN ts_stat_target.update_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_stat_target.update_time IS '更新时间';


--
-- Name: ts_task; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_task (
    task_id bigint NOT NULL,
    task_no character varying(30) NOT NULL,
    space_id bigint NOT NULL,
    title character varying(60) NOT NULL,
    task_type character varying(20) NOT NULL,
    ref_type character varying(20),
    ref_id bigint,
    ref_name character varying(200),
    description character varying(1000) NOT NULL,
    priority character varying(10) DEFAULT 'MEDIUM'::character varying NOT NULL,
    deadline timestamp without time zone NOT NULL,
    assigner_id bigint,
    assigner_name character varying(60),
    task_status character varying(20) DEFAULT 'PENDING_ACCEPT'::character varying NOT NULL,
    finish_time timestamp without time zone,
    del_flag character(1) DEFAULT '0'::bpchar NOT NULL,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_task; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_task IS '协同任务';


--
-- Name: COLUMN ts_task.task_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_task.task_type IS 'MATERIAL 资料补充 / DEMAND 需求响应 / PRODUCT 产品完善 / RECTIFY 验收整改 / OTHER 其他';


--
-- Name: COLUMN ts_task.ref_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_task.ref_type IS '关联对象：PARTNER / PRODUCT / DEMAND / OPPORTUNITY';


--
-- Name: COLUMN ts_task.task_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_task.task_status IS 'PENDING_ACCEPT 待受理 / IN_PROGRESS 进行中 / PENDING_ACCEPTANCE 待验收 / DONE 已完成 / REJECTED 已驳回 / OVERDUE 已逾期';


--
-- Name: ts_task_deliverable; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_task_deliverable (
    deliverable_id bigint NOT NULL,
    task_id bigint NOT NULL,
    receiver_id bigint NOT NULL,
    oss_id bigint NOT NULL,
    file_name character varying(255),
    file_size bigint,
    version_no integer DEFAULT 1 NOT NULL,
    status character varying(10) DEFAULT 'SUBMITTED'::character varying NOT NULL,
    reject_reason character varying(500),
    upload_time timestamp without time zone NOT NULL,
    review_time timestamp without time zone
);


--
-- Name: TABLE ts_task_deliverable; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_task_deliverable IS '任务交付物（逐项驳回，仅被驳回项失效）';


--
-- Name: COLUMN ts_task_deliverable.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_task_deliverable.status IS 'SUBMITTED 已提交 / ACCEPTED 已验收 / REJECTED 已驳回';


--
-- Name: ts_task_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_task_log (
    log_id bigint NOT NULL,
    task_id bigint NOT NULL,
    action character varying(20) NOT NULL,
    content character varying(1000),
    operator_id bigint,
    operator_name character varying(60),
    operate_time timestamp without time zone NOT NULL
);


--
-- Name: TABLE ts_task_log; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_task_log IS '任务操作日志';


--
-- Name: COLUMN ts_task_log.action; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_task_log.action IS 'ASSIGN 分派 / TRANSFER 转交 / ACCEPT 受理 / UPLOAD 上传 / SUBMIT 提交验收 / ACCEPTANCE_PASS 验收通过 / ACCEPTANCE_REJECT 验收驳回 / RATING 评分 / OVERDUE 逾期标记（以 task 包代码为准，2026-12-12 架构师对齐 W3-R4-8）';


--
-- Name: ts_task_receiver; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_task_receiver (
    id bigint NOT NULL,
    task_id bigint NOT NULL,
    receiver_type character varying(10) NOT NULL,
    receiver_id bigint NOT NULL,
    receiver_name character varying(100),
    partner_id bigint,
    status character varying(20) DEFAULT 'PENDING_ACCEPT'::character varying NOT NULL,
    accept_time timestamp without time zone,
    submit_time timestamp without time zone,
    finish_time timestamp without time zone,
    transferred_from bigint
);


--
-- Name: TABLE ts_task_receiver; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_task_receiver IS '任务接收方（多人任务展示完成比例）';


--
-- Name: COLUMN ts_task_receiver.receiver_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_task_receiver.receiver_type IS 'PARTNER 伙伴账号 / STAFF 内部员工';


--
-- Name: ts_todo; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_todo (
    todo_id bigint NOT NULL,
    space_id bigint,
    end_type character varying(20) NOT NULL,
    todo_type character varying(40) NOT NULL,
    title character varying(200) NOT NULL,
    biz_type character varying(40) NOT NULL,
    biz_id bigint NOT NULL,
    biz_no character varying(40),
    route_path character varying(200),
    perms character varying(100),
    assignee_type character varying(10) DEFAULT 'ROLE'::character varying NOT NULL,
    assignee_id character varying(60),
    submitter_id bigint,
    priority character varying(10) DEFAULT 'MEDIUM'::character varying,
    status character varying(10) DEFAULT 'PENDING'::character varying NOT NULL,
    done_by bigint,
    done_time timestamp without time zone,
    create_dept bigint,
    create_by bigint,
    create_time timestamp without time zone,
    update_by bigint,
    update_time timestamp without time zone
);


--
-- Name: TABLE ts_todo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_todo IS '统一待办';


--
-- Name: COLUMN ts_todo.end_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_todo.end_type IS '所属端：SPACE 行业空间端 / ECO 生态管理端';


--
-- Name: COLUMN ts_todo.todo_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_todo.todo_type IS '待办类型：SPACE_APPLY/SHELF_APPLY/DEMAND_AUDIT/PARTNER_APPLY/TASK_ACCEPT/CLUE_FOLLOW 等';


--
-- Name: COLUMN ts_todo.route_path; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_todo.route_path IS '前端办理页路由';


--
-- Name: COLUMN ts_todo.perms; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_todo.perms IS '办理所需按钮权限字符（跳转后再判一次）';


--
-- Name: COLUMN ts_todo.assignee_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_todo.assignee_type IS '受理人类型：ROLE 角色 / USER 用户 / DEPT 部门';


--
-- Name: COLUMN ts_todo.assignee_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_todo.assignee_id IS '受理人标识（角色 key / 用户 ID / 部门 ID）';


--
-- Name: COLUMN ts_todo.submitter_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_todo.submitter_id IS '提交人（客户经理只看本人提交的待办）';


--
-- Name: COLUMN ts_todo.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_todo.status IS 'PENDING 待办 / DONE 已办 / CANCELED 已取消';


--
-- Name: ts_visit_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ts_visit_log (
    visit_id bigint NOT NULL,
    obj_type character varying(20) NOT NULL,
    obj_id bigint NOT NULL,
    space_id bigint,
    user_id bigint,
    visit_ip character varying(64),
    visit_time timestamp without time zone NOT NULL
);


--
-- Name: TABLE ts_visit_log; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ts_visit_log IS '访问埋点';


--
-- Name: COLUMN ts_visit_log.obj_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ts_visit_log.obj_type IS 'RESOURCE / PRODUCT / KNOWLEDGE / SOLUTION / PARTNER / DEMAND';


--
-- Name: gen_table_column gen_table_column_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gen_table_column
    ADD CONSTRAINT gen_table_column_pk PRIMARY KEY (column_id);


--
-- Name: gen_table gen_table_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gen_table
    ADD CONSTRAINT gen_table_pk PRIMARY KEY (table_id);


--
-- Name: sys_social pk_sys_social; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_social
    ADD CONSTRAINT pk_sys_social PRIMARY KEY (id);


--
-- Name: sys_tenant pk_sys_tenant; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_tenant
    ADD CONSTRAINT pk_sys_tenant PRIMARY KEY (id);


--
-- Name: sys_tenant_package pk_sys_tenant_package; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_tenant_package
    ADD CONSTRAINT pk_sys_tenant_package PRIMARY KEY (package_id);


--
-- Name: sys_client sys_client_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_client
    ADD CONSTRAINT sys_client_pk PRIMARY KEY (id);


--
-- Name: sys_config sys_config_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_config
    ADD CONSTRAINT sys_config_pk PRIMARY KEY (config_id);


--
-- Name: sys_dept sys_dept_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_dept
    ADD CONSTRAINT sys_dept_pk PRIMARY KEY (dept_id);


--
-- Name: sys_dict_data sys_dict_data_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_dict_data
    ADD CONSTRAINT sys_dict_data_pk PRIMARY KEY (dict_code);


--
-- Name: sys_dict_type sys_dict_type_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_dict_type
    ADD CONSTRAINT sys_dict_type_pk PRIMARY KEY (dict_id);


--
-- Name: sys_logininfor sys_logininfor_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_logininfor
    ADD CONSTRAINT sys_logininfor_pk PRIMARY KEY (info_id);


--
-- Name: sys_menu sys_menu_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_menu
    ADD CONSTRAINT sys_menu_pk PRIMARY KEY (menu_id);


--
-- Name: sys_notice sys_notice_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_notice
    ADD CONSTRAINT sys_notice_pk PRIMARY KEY (notice_id);


--
-- Name: sys_oper_log sys_oper_log_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_oper_log
    ADD CONSTRAINT sys_oper_log_pk PRIMARY KEY (oper_id);


--
-- Name: sys_oss_config sys_oss_config_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_oss_config
    ADD CONSTRAINT sys_oss_config_pk PRIMARY KEY (oss_config_id);


--
-- Name: sys_oss sys_oss_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_oss
    ADD CONSTRAINT sys_oss_pk PRIMARY KEY (oss_id);


--
-- Name: sys_post sys_post_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_post
    ADD CONSTRAINT sys_post_pk PRIMARY KEY (post_id);


--
-- Name: sys_role_dept sys_role_dept_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_role_dept
    ADD CONSTRAINT sys_role_dept_pk PRIMARY KEY (role_id, dept_id);


--
-- Name: sys_role_menu sys_role_menu_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_role_menu
    ADD CONSTRAINT sys_role_menu_pk PRIMARY KEY (role_id, menu_id);


--
-- Name: sys_role sys_role_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_role
    ADD CONSTRAINT sys_role_pk PRIMARY KEY (role_id);


--
-- Name: sys_user sys_user_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_user
    ADD CONSTRAINT sys_user_pk PRIMARY KEY (user_id);


--
-- Name: sys_user_post sys_user_post_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_user_post
    ADD CONSTRAINT sys_user_post_pk PRIMARY KEY (user_id, post_id);


--
-- Name: sys_user_role sys_user_role_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sys_user_role
    ADD CONSTRAINT sys_user_role_pk PRIMARY KEY (user_id, role_id);


--
-- Name: ts_approve_log ts_approve_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_approve_log
    ADD CONSTRAINT ts_approve_log_pkey PRIMARY KEY (log_id);


--
-- Name: ts_attachment ts_attachment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_attachment
    ADD CONSTRAINT ts_attachment_pkey PRIMARY KEY (attachment_id);


--
-- Name: ts_capability ts_capability_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_capability
    ADD CONSTRAINT ts_capability_pkey PRIMARY KEY (capability_id);


--
-- Name: ts_capability_provider ts_capability_provider_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_capability_provider
    ADD CONSTRAINT ts_capability_provider_pkey PRIMARY KEY (id);


--
-- Name: ts_clue_follow ts_clue_follow_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_clue_follow
    ADD CONSTRAINT ts_clue_follow_pkey PRIMARY KEY (follow_id);


--
-- Name: ts_clue ts_clue_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_clue
    ADD CONSTRAINT ts_clue_pkey PRIMARY KEY (clue_id);


--
-- Name: ts_customer_profile ts_customer_profile_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_customer_profile
    ADD CONSTRAINT ts_customer_profile_pkey PRIMARY KEY (profile_id);


--
-- Name: ts_demand_claim ts_demand_claim_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_demand_claim
    ADD CONSTRAINT ts_demand_claim_pkey PRIMARY KEY (claim_id);


--
-- Name: ts_demand_follow ts_demand_follow_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_demand_follow
    ADD CONSTRAINT ts_demand_follow_pkey PRIMARY KEY (follow_id);


--
-- Name: ts_demand ts_demand_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_demand
    ADD CONSTRAINT ts_demand_pkey PRIMARY KEY (demand_id);


--
-- Name: ts_demand_shelf ts_demand_shelf_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_demand_shelf
    ADD CONSTRAINT ts_demand_shelf_pkey PRIMARY KEY (shelf_id);


--
-- Name: ts_knowledge ts_knowledge_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_knowledge
    ADD CONSTRAINT ts_knowledge_pkey PRIMARY KEY (knowledge_id);


--
-- Name: ts_match_log ts_match_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_match_log
    ADD CONSTRAINT ts_match_log_pkey PRIMARY KEY (log_id);


--
-- Name: ts_message ts_message_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_message
    ADD CONSTRAINT ts_message_pkey PRIMARY KEY (message_id);


--
-- Name: ts_message_read ts_message_read_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_message_read
    ADD CONSTRAINT ts_message_read_pkey PRIMARY KEY (id);


--
-- Name: ts_opportunity_member ts_opportunity_member_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_opportunity_member
    ADD CONSTRAINT ts_opportunity_member_pkey PRIMARY KEY (id);


--
-- Name: ts_opportunity ts_opportunity_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_opportunity
    ADD CONSTRAINT ts_opportunity_pkey PRIMARY KEY (opportunity_id);


--
-- Name: ts_opportunity_stage_log ts_opportunity_stage_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_opportunity_stage_log
    ADD CONSTRAINT ts_opportunity_stage_log_pkey PRIMARY KEY (log_id);


--
-- Name: ts_p1_order ts_p1_order_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_p1_order
    ADD CONSTRAINT ts_p1_order_pkey PRIMARY KEY (order_id);


--
-- Name: ts_p1_product ts_p1_product_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_p1_product
    ADD CONSTRAINT ts_p1_product_pkey PRIMARY KEY (product_id);


--
-- Name: ts_p1_resource_field ts_p1_resource_field_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_p1_resource_field
    ADD CONSTRAINT ts_p1_resource_field_pkey PRIMARY KEY (field_id);


--
-- Name: ts_p1_resource ts_p1_resource_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_p1_resource
    ADD CONSTRAINT ts_p1_resource_pkey PRIMARY KEY (resource_id);


--
-- Name: ts_p1_subject ts_p1_subject_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_p1_subject
    ADD CONSTRAINT ts_p1_subject_pkey PRIMARY KEY (subject_id);


--
-- Name: ts_partner_apply ts_partner_apply_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_partner_apply
    ADD CONSTRAINT ts_partner_apply_pkey PRIMARY KEY (apply_id);


--
-- Name: ts_partner_coop_log ts_partner_coop_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_partner_coop_log
    ADD CONSTRAINT ts_partner_coop_log_pkey PRIMARY KEY (log_id);


--
-- Name: ts_partner_level_log ts_partner_level_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_partner_level_log
    ADD CONSTRAINT ts_partner_level_log_pkey PRIMARY KEY (log_id);


--
-- Name: ts_partner ts_partner_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_partner
    ADD CONSTRAINT ts_partner_pkey PRIMARY KEY (partner_id);


--
-- Name: ts_partner_qualification ts_partner_qualification_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_partner_qualification
    ADD CONSTRAINT ts_partner_qualification_pkey PRIMARY KEY (qual_id);


--
-- Name: ts_portal_consult ts_portal_consult_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_portal_consult
    ADD CONSTRAINT ts_portal_consult_pkey PRIMARY KEY (consult_id);


--
-- Name: ts_portal_review ts_portal_review_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_portal_review
    ADD CONSTRAINT ts_portal_review_pkey PRIMARY KEY (review_id);


--
-- Name: ts_prd_space_rel ts_prd_space_rel_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_prd_space_rel
    ADD CONSTRAINT ts_prd_space_rel_pkey PRIMARY KEY (rel_id);


--
-- Name: ts_project_acceptance ts_project_acceptance_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_project_acceptance
    ADD CONSTRAINT ts_project_acceptance_pkey PRIMARY KEY (acceptance_id);


--
-- Name: ts_project_deliverable ts_project_deliverable_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_project_deliverable
    ADD CONSTRAINT ts_project_deliverable_pkey PRIMARY KEY (deliverable_id);


--
-- Name: ts_project_member ts_project_member_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_project_member
    ADD CONSTRAINT ts_project_member_pkey PRIMARY KEY (id);


--
-- Name: ts_project_milestone ts_project_milestone_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_project_milestone
    ADD CONSTRAINT ts_project_milestone_pkey PRIMARY KEY (milestone_id);


--
-- Name: ts_project_minutes ts_project_minutes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_project_minutes
    ADD CONSTRAINT ts_project_minutes_pkey PRIMARY KEY (minutes_id);


--
-- Name: ts_project ts_project_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_project
    ADD CONSTRAINT ts_project_pkey PRIMARY KEY (project_id);


--
-- Name: ts_project_weekly ts_project_weekly_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_project_weekly
    ADD CONSTRAINT ts_project_weekly_pkey PRIMARY KEY (weekly_id);


--
-- Name: ts_report ts_report_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_report
    ADD CONSTRAINT ts_report_pkey PRIMARY KEY (report_id);


--
-- Name: ts_report_section ts_report_section_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_report_section
    ADD CONSTRAINT ts_report_section_pkey PRIMARY KEY (section_id);


--
-- Name: ts_report_task ts_report_task_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_report_task
    ADD CONSTRAINT ts_report_task_pkey PRIMARY KEY (task_id);


--
-- Name: ts_res_apply ts_res_apply_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_res_apply
    ADD CONSTRAINT ts_res_apply_pkey PRIMARY KEY (apply_id);


--
-- Name: ts_sensitive_view_log ts_sensitive_view_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_sensitive_view_log
    ADD CONSTRAINT ts_sensitive_view_log_pkey PRIMARY KEY (log_id);


--
-- Name: ts_seq ts_seq_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_seq
    ADD CONSTRAINT ts_seq_pkey PRIMARY KEY (seq_key, seq_date);


--
-- Name: ts_shelf_apply ts_shelf_apply_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_shelf_apply
    ADD CONSTRAINT ts_shelf_apply_pkey PRIMARY KEY (apply_id);


--
-- Name: ts_shelf_item ts_shelf_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_shelf_item
    ADD CONSTRAINT ts_shelf_item_pkey PRIMARY KEY (item_id);


--
-- Name: ts_solution ts_solution_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_solution
    ADD CONSTRAINT ts_solution_pkey PRIMARY KEY (solution_id);


--
-- Name: ts_solution_ref ts_solution_ref_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_solution_ref
    ADD CONSTRAINT ts_solution_ref_pkey PRIMARY KEY (ref_id);


--
-- Name: ts_solution_rel ts_solution_rel_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_solution_rel
    ADD CONSTRAINT ts_solution_rel_pkey PRIMARY KEY (rel_id);


--
-- Name: ts_space_apply ts_space_apply_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_space_apply
    ADD CONSTRAINT ts_space_apply_pkey PRIMARY KEY (apply_id);


--
-- Name: ts_space_member ts_space_member_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_space_member
    ADD CONSTRAINT ts_space_member_pkey PRIMARY KEY (member_id);


--
-- Name: ts_space ts_space_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_space
    ADD CONSTRAINT ts_space_pkey PRIMARY KEY (space_id);


--
-- Name: ts_space_portal_banner ts_space_portal_banner_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_space_portal_banner
    ADD CONSTRAINT ts_space_portal_banner_pkey PRIMARY KEY (banner_id);


--
-- Name: ts_space_portal_config ts_space_portal_config_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_space_portal_config
    ADD CONSTRAINT ts_space_portal_config_pkey PRIMARY KEY (config_id);


--
-- Name: ts_space_portal_recommend ts_space_portal_recommend_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_space_portal_recommend
    ADD CONSTRAINT ts_space_portal_recommend_pkey PRIMARY KEY (recommend_id);


--
-- Name: ts_space_template ts_space_template_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_space_template
    ADD CONSTRAINT ts_space_template_pkey PRIMARY KEY (template_id);


--
-- Name: ts_stat_daily ts_stat_daily_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_stat_daily
    ADD CONSTRAINT ts_stat_daily_pkey PRIMARY KEY (stat_date, space_id);


--
-- Name: ts_stat_dim_daily ts_stat_dim_daily_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_stat_dim_daily
    ADD CONSTRAINT ts_stat_dim_daily_pkey PRIMARY KEY (stat_date, space_id, dim_type, dim_value);


--
-- Name: ts_stat_target ts_stat_target_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_stat_target
    ADD CONSTRAINT ts_stat_target_pkey PRIMARY KEY (target_id);


--
-- Name: ts_task_deliverable ts_task_deliverable_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_task_deliverable
    ADD CONSTRAINT ts_task_deliverable_pkey PRIMARY KEY (deliverable_id);


--
-- Name: ts_task_log ts_task_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_task_log
    ADD CONSTRAINT ts_task_log_pkey PRIMARY KEY (log_id);


--
-- Name: ts_task ts_task_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_task
    ADD CONSTRAINT ts_task_pkey PRIMARY KEY (task_id);


--
-- Name: ts_task_receiver ts_task_receiver_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_task_receiver
    ADD CONSTRAINT ts_task_receiver_pkey PRIMARY KEY (id);


--
-- Name: ts_todo ts_todo_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_todo
    ADD CONSTRAINT ts_todo_pkey PRIMARY KEY (todo_id);


--
-- Name: ts_visit_log ts_visit_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ts_visit_log
    ADD CONSTRAINT ts_visit_log_pkey PRIMARY KEY (visit_id);


--
-- Name: idx_sys_logininfor_lt; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sys_logininfor_lt ON public.sys_logininfor USING btree (login_time);


--
-- Name: idx_sys_logininfor_s; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sys_logininfor_s ON public.sys_logininfor USING btree (status);


--
-- Name: idx_sys_oper_log_bt; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sys_oper_log_bt ON public.sys_oper_log USING btree (business_type);


--
-- Name: idx_sys_oper_log_ot; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sys_oper_log_ot ON public.sys_oper_log USING btree (oper_time);


--
-- Name: idx_sys_oper_log_s; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sys_oper_log_s ON public.sys_oper_log USING btree (status);


--
-- Name: idx_ts_approve_log_biz; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_approve_log_biz ON public.ts_approve_log USING btree (biz_type, biz_id, operate_time);


--
-- Name: idx_ts_attachment_biz; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_attachment_biz ON public.ts_attachment USING btree (biz_type, biz_id, biz_field);


--
-- Name: idx_ts_banner_space; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_banner_space ON public.ts_space_portal_banner USING btree (space_id, sort_no);


--
-- Name: idx_ts_cap_provider; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_cap_provider ON public.ts_capability_provider USING btree (capability_id);


--
-- Name: idx_ts_capability_q; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_capability_q ON public.ts_capability USING btree (cap_source, capability_type, status, update_time);


--
-- Name: idx_ts_clue_follow; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_clue_follow ON public.ts_clue_follow USING btree (clue_id, follow_time);


--
-- Name: idx_ts_clue_q; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_clue_q ON public.ts_clue USING btree (owner_user_id, clue_status, last_follow_time);


--
-- Name: idx_ts_coop_log_partner; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_coop_log_partner ON public.ts_partner_coop_log USING btree (partner_id, log_time);


--
-- Name: idx_ts_deliverable_task; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_deliverable_task ON public.ts_task_deliverable USING btree (task_id, receiver_id);


--
-- Name: idx_ts_demand_claim; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_demand_claim ON public.ts_demand_claim USING btree (demand_id, claim_time);


--
-- Name: idx_ts_demand_follow; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_demand_follow ON public.ts_demand_follow USING btree (demand_id, follow_time);


--
-- Name: idx_ts_demand_market; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_demand_market ON public.ts_demand USING btree (market_flag, demand_status);


--
-- Name: idx_ts_demand_q; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_demand_q ON public.ts_demand USING btree (owner_dept_id, demand_status, industry_code, create_time);


--
-- Name: idx_ts_demand_shelf_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_demand_shelf_status ON public.ts_demand_shelf USING btree (space_id, shelf_status, sort_no, publish_time);


--
-- Name: idx_ts_demand_space; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_demand_space ON public.ts_demand USING btree (space_id, demand_status);


--
-- Name: idx_ts_knowledge_q; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_knowledge_q ON public.ts_knowledge USING btree (column_code, top_flag, update_time);


--
-- Name: idx_ts_level_log_partner; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_level_log_partner ON public.ts_partner_level_log USING btree (partner_id, operate_time);


--
-- Name: idx_ts_match_log; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_match_log ON public.ts_match_log USING btree (demand_id, match_time);


--
-- Name: idx_ts_message_q; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_message_q ON public.ts_message USING btree (space_id, msg_type, send_time);


--
-- Name: idx_ts_message_read_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_message_read_user ON public.ts_message_read USING btree (user_id, read_flag);


--
-- Name: idx_ts_milestone; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_milestone ON public.ts_project_milestone USING btree (project_id, sort_no);


--
-- Name: idx_ts_opp_member; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_opp_member ON public.ts_opportunity_member USING btree (opportunity_id);


--
-- Name: idx_ts_opp_stage_log; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_opp_stage_log ON public.ts_opportunity_stage_log USING btree (opportunity_id, operate_time);


--
-- Name: idx_ts_opportunity_q; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_opportunity_q ON public.ts_opportunity USING btree (owner_user_id, stage, expected_sign_date);


--
-- Name: idx_ts_p1_field_res; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_p1_field_res ON public.ts_p1_resource_field USING btree (resource_id, sort_no);


--
-- Name: idx_ts_p1_order_product; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_p1_order_product ON public.ts_p1_order USING btree (product_id, order_time);


--
-- Name: idx_ts_p1_order_space; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_p1_order_space ON public.ts_p1_order USING btree (space_id, order_time);


--
-- Name: idx_ts_p1_product_q; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_p1_product_q ON public.ts_p1_product USING btree (industry_code, delivery_mode, subject_id);


--
-- Name: idx_ts_p1_resource_q; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_p1_resource_q ON public.ts_p1_resource USING btree (resource_type, security_level, industry_code);


--
-- Name: idx_ts_partner_apply_credit; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_partner_apply_credit ON public.ts_partner_apply USING btree (credit_code);


--
-- Name: idx_ts_partner_apply_q; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_partner_apply_q ON public.ts_partner_apply USING btree (space_id, audit_status, join_channel, apply_time);


--
-- Name: idx_ts_partner_q; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_partner_q ON public.ts_partner USING btree (space_id, partner_level, coop_status, subject_type);


--
-- Name: idx_ts_portal_consult; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_portal_consult ON public.ts_portal_consult USING btree (space_id, status, create_time);


--
-- Name: idx_ts_portal_consult_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_portal_consult_type ON public.ts_portal_consult USING btree (space_id, consult_type, create_time);


--
-- Name: idx_ts_portal_review; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_portal_review ON public.ts_portal_review USING btree (product_id, review_time);


--
-- Name: idx_ts_project_acceptance; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_project_acceptance ON public.ts_project_acceptance USING btree (project_id, initiate_time);


--
-- Name: idx_ts_project_deliverable; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_project_deliverable ON public.ts_project_deliverable USING btree (project_id, upload_time);


--
-- Name: idx_ts_project_member; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_project_member ON public.ts_project_member USING btree (project_id);


--
-- Name: idx_ts_project_minutes; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_project_minutes ON public.ts_project_minutes USING btree (project_id, meeting_time);


--
-- Name: idx_ts_project_q; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_project_q ON public.ts_project USING btree (owner_user_id, project_status, plan_end_date);


--
-- Name: idx_ts_qual_apply; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_qual_apply ON public.ts_partner_qualification USING btree (apply_id);


--
-- Name: idx_ts_qual_partner; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_qual_partner ON public.ts_partner_qualification USING btree (partner_id, valid_until);


--
-- Name: idx_ts_report_q; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_report_q ON public.ts_report USING btree (template_code, period_value, generate_time);


--
-- Name: idx_ts_report_section; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_report_section ON public.ts_report_section USING btree (report_id, sort_no);


--
-- Name: idx_ts_report_task_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_report_task_status ON public.ts_report_task USING btree (task_status, create_time);


--
-- Name: idx_ts_res_apply_res; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_res_apply_res ON public.ts_res_apply USING btree (resource_id, apply_time);


--
-- Name: idx_ts_sensitive_obj; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_sensitive_obj ON public.ts_sensitive_view_log USING btree (obj_type, obj_id, view_time);


--
-- Name: idx_ts_shelf_apply_obj; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_shelf_apply_obj ON public.ts_shelf_apply USING btree (obj_type, obj_id);


--
-- Name: idx_ts_shelf_apply_space; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_shelf_apply_space ON public.ts_shelf_apply USING btree (space_id, obj_type, audit_status, apply_time);


--
-- Name: idx_ts_shelf_item_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_shelf_item_status ON public.ts_shelf_item USING btree (obj_type, shelf_status, shelf_time);


--
-- Name: idx_ts_solution_q; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_solution_q ON public.ts_solution USING btree (industry_code, publish_status, update_time);


--
-- Name: idx_ts_solution_ref; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_solution_ref ON public.ts_solution_ref USING btree (solution_id);


--
-- Name: idx_ts_solution_rel; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_solution_rel ON public.ts_solution_rel USING btree (solution_id, rel_type);


--
-- Name: idx_ts_solution_rel_obj; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_solution_rel_obj ON public.ts_solution_rel USING btree (rel_type, obj_id);


--
-- Name: idx_ts_space_apply_creator; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_space_apply_creator ON public.ts_space_apply USING btree (create_by, apply_status);


--
-- Name: idx_ts_space_apply_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_space_apply_status ON public.ts_space_apply USING btree (apply_status, submit_time);


--
-- Name: idx_ts_space_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_space_status ON public.ts_space USING btree (status, approve_status, create_time);


--
-- Name: idx_ts_stat_daily_ind; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_stat_daily_ind ON public.ts_stat_daily USING btree (industry_code, stat_date);


--
-- Name: idx_ts_task_log; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_task_log ON public.ts_task_log USING btree (task_id, operate_time);


--
-- Name: idx_ts_task_q; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_task_q ON public.ts_task USING btree (space_id, task_status, deadline);


--
-- Name: idx_ts_task_receiver; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_task_receiver ON public.ts_task_receiver USING btree (task_id, receiver_id);


--
-- Name: idx_ts_task_receiver_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_task_receiver_user ON public.ts_task_receiver USING btree (receiver_id, status);


--
-- Name: idx_ts_todo_assignee; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_todo_assignee ON public.ts_todo USING btree (assignee_type, assignee_id, status);


--
-- Name: idx_ts_todo_space_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_todo_space_status ON public.ts_todo USING btree (space_id, status, create_time);


--
-- Name: idx_ts_visit_obj; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ts_visit_obj ON public.ts_visit_log USING btree (obj_type, obj_id, visit_time);


--
-- Name: sys_dict_type_index1; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX sys_dict_type_index1 ON public.sys_dict_type USING btree (tenant_id, dict_type);


--
-- Name: uk_ts_capability_no; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_capability_no ON public.ts_capability USING btree (capability_no);


--
-- Name: uk_ts_clue_no; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_clue_no ON public.ts_clue USING btree (clue_no);


--
-- Name: uk_ts_customer_profile; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_customer_profile ON public.ts_customer_profile USING btree (customer_name);


--
-- Name: uk_ts_demand_no; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_demand_no ON public.ts_demand USING btree (demand_no);


--
-- Name: uk_ts_demand_shelf; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_demand_shelf ON public.ts_demand_shelf USING btree (space_id, demand_id);


--
-- Name: uk_ts_message_read; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_message_read ON public.ts_message_read USING btree (message_id, user_id);


--
-- Name: uk_ts_opportunity_no; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_opportunity_no ON public.ts_opportunity USING btree (opportunity_no);


--
-- Name: uk_ts_p1_order_no; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_p1_order_no ON public.ts_p1_order USING btree (order_no);


--
-- Name: uk_ts_p1_product_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_p1_product_code ON public.ts_p1_product USING btree (product_code);


--
-- Name: uk_ts_p1_resource_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_p1_resource_code ON public.ts_p1_resource USING btree (resource_code);


--
-- Name: uk_ts_p1_subject_credit; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_p1_subject_credit ON public.ts_p1_subject USING btree (credit_code);


--
-- Name: uk_ts_partner_apply_no; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_partner_apply_no ON public.ts_partner_apply USING btree (apply_no);


--
-- Name: uk_ts_partner_no; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_partner_no ON public.ts_partner USING btree (partner_no);


--
-- Name: uk_ts_partner_space_credit; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_partner_space_credit ON public.ts_partner USING btree (space_id, credit_code);


--
-- Name: uk_ts_portal_config_space; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_portal_config_space ON public.ts_space_portal_config USING btree (space_id);


--
-- Name: uk_ts_prd_space; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_prd_space ON public.ts_prd_space_rel USING btree (space_id, product_id);


--
-- Name: uk_ts_project_no; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_project_no ON public.ts_project USING btree (project_no);


--
-- Name: uk_ts_project_weekly; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_project_weekly ON public.ts_project_weekly USING btree (project_id, year_week);


--
-- Name: uk_ts_recommend; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_recommend ON public.ts_space_portal_recommend USING btree (space_id, partner_id);


--
-- Name: uk_ts_report_task_dedup; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_report_task_dedup ON public.ts_report_task USING btree (template_code, period_value, space_scope, space_id, export_format, create_by);


--
-- Name: uk_ts_report_task_no; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_report_task_no ON public.ts_report_task USING btree (task_no);


--
-- Name: uk_ts_res_apply_no; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_res_apply_no ON public.ts_res_apply USING btree (apply_no);


--
-- Name: uk_ts_shelf_apply_no; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_shelf_apply_no ON public.ts_shelf_apply USING btree (apply_no);


--
-- Name: uk_ts_shelf_item; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_shelf_item ON public.ts_shelf_item USING btree (space_id, obj_type, obj_id);


--
-- Name: uk_ts_solution_no; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_solution_no ON public.ts_solution USING btree (solution_no);


--
-- Name: uk_ts_space_apply_no; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_space_apply_no ON public.ts_space_apply USING btree (apply_no);


--
-- Name: uk_ts_space_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_space_code ON public.ts_space USING btree (space_code);


--
-- Name: uk_ts_space_member; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_space_member ON public.ts_space_member USING btree (space_id, user_id);


--
-- Name: uk_ts_space_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_space_name ON public.ts_space USING btree (space_name);


--
-- Name: uk_ts_space_template_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_space_template_code ON public.ts_space_template USING btree (template_code);


--
-- Name: uk_ts_stat_target; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_stat_target ON public.ts_stat_target USING btree (space_id, period_type, period_value, metric);


--
-- Name: uk_ts_task_no; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_ts_task_no ON public.ts_task USING btree (task_no);


--
-- PostgreSQL database dump complete
--

\unrestrict Mj7rPB2lzFWdCa4YkiYp5frhC00YpTFvjBy2awaorEnVFr1opmSKy2tA5qosUC2

