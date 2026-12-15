-- =====================================================================
-- 山西（太原）可信数据空间 · 一期模拟库（trustspace-dt-cloud 主库镜像，89 张表）
-- 文件：01_phase1_schema.sql  ※ 由 phase1/gen_phase1_schema.py 依《库表说明.md》生成，禁止手改
-- 版本：v1.0   创建：AI研发（架构师）   日期：2026-12-14
-- 用途：二期后端第二数据源（只读查询）；写操作一律走一期 API。
-- =====================================================================

-- sys_dept  部门表
drop table if exists sys_dept;
create table sys_dept (
    dept_id                      int8,
    parent_id                    int8,
    dept_name                    varchar,
    dept_category                varchar,
    order_num                    int4,
    leader                       int8,
    phone                        varchar,
    email                        varchar,
    status                       varchar,
    del_flag                     varchar,
    ancestors                    varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    tenant_id                    varchar,
    primary key (dept_id)
);
comment on table sys_dept is '部门表';
comment on column sys_dept.dept_id is '主键。部门ID';
comment on column sys_dept.parent_id is '父部门ID';
comment on column sys_dept.dept_name is '部门名称';
comment on column sys_dept.dept_category is '部门类别编码';
comment on column sys_dept.order_num is '显示顺序';
comment on column sys_dept.leader is '负责人';
comment on column sys_dept.phone is '联系电话';
comment on column sys_dept.email is '邮箱';
comment on column sys_dept.status is '部门状态:0正常,1停用';
comment on column sys_dept.del_flag is '删除标志（0代表存在 1代表删除）';
comment on column sys_dept.ancestors is '祖级列表';
comment on column sys_dept.create_dept is '创建部门';
comment on column sys_dept.create_by is '创建人';
comment on column sys_dept.create_time is '创建时间';
comment on column sys_dept.update_by is '更新人';
comment on column sys_dept.update_time is '更新时间';
comment on column sys_dept.tenant_id is '租户编号';

-- sys_dict_data  字典数据表
drop table if exists sys_dict_data;
create table sys_dict_data (
    dict_code                    int8,
    dict_sort                    int4,
    dict_label                   varchar,
    dict_value                   varchar,
    dict_type                    varchar,
    css_class                    varchar,
    list_class                   varchar,
    is_default                   varchar,
    remark                       varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    tenant_id                    varchar,
    primary key (dict_code)
);
comment on table sys_dict_data is '字典数据表';
comment on column sys_dict_data.dict_code is '主键。字典编码';
comment on column sys_dict_data.dict_sort is '字典排序';
comment on column sys_dict_data.dict_label is '字典标签';
comment on column sys_dict_data.dict_value is '字典键值';
comment on column sys_dict_data.dict_type is '字典类型';
comment on column sys_dict_data.css_class is '样式属性（其他样式扩展）';
comment on column sys_dict_data.list_class is '表格字典样式';
comment on column sys_dict_data.is_default is '是否默认（Y是 N否）';
comment on column sys_dict_data.remark is '备注';
comment on column sys_dict_data.create_dept is '创建部门';
comment on column sys_dict_data.create_by is '创建人';
comment on column sys_dict_data.create_time is '创建时间';
comment on column sys_dict_data.update_by is '更新人';
comment on column sys_dict_data.update_time is '更新时间';
comment on column sys_dict_data.tenant_id is '租户编号';

-- sys_dict_type  字典类型表
drop table if exists sys_dict_type;
create table sys_dict_type (
    dict_id                      int8,
    dict_name                    varchar,
    dict_type                    varchar,
    remark                       varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    tenant_id                    varchar
);
comment on table sys_dict_type is '字典类型表';
comment on column sys_dict_type.dict_id is '字典主键';
comment on column sys_dict_type.dict_name is '字典名称';
comment on column sys_dict_type.dict_type is '字典类型';
comment on column sys_dict_type.remark is '备注';
comment on column sys_dict_type.create_dept is '创建部门';
comment on column sys_dict_type.create_by is '创建人';
comment on column sys_dict_type.create_time is '创建时间';
comment on column sys_dict_type.update_by is '更新人';
comment on column sys_dict_type.update_time is '更新时间';
comment on column sys_dict_type.tenant_id is '租户编号';

-- sys_menu  菜单权限表
drop table if exists sys_menu;
create table sys_menu (
    menu_id                      int8,
    parent_id                    int8,
    menu_name                    varchar,
    order_num                    int4,
    path                         varchar,
    component                    varchar,
    query_param                  varchar,
    is_frame                     varchar,
    is_cache                     varchar,
    menu_type                    varchar,
    visible                      varchar,
    status                       varchar,
    perms                        varchar,
    icon                         varchar,
    remark                       varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (menu_id)
);
comment on table sys_menu is '菜单权限表';
comment on column sys_menu.menu_id is '主键。菜单ID';
comment on column sys_menu.parent_id is '父菜单ID';
comment on column sys_menu.menu_name is '菜单名称';
comment on column sys_menu.order_num is '显示顺序';
comment on column sys_menu.path is '路由地址';
comment on column sys_menu.component is '组件路径';
comment on column sys_menu.query_param is '路由参数';
comment on column sys_menu.is_frame is '是否为外链（0是 1否）';
comment on column sys_menu.is_cache is '是否缓存（0缓存 1不缓存）';
comment on column sys_menu.menu_type is '类型（M目录 C菜单 F按钮）';
comment on column sys_menu.visible is '显示状态（0显示 1隐藏）';
comment on column sys_menu.status is '菜单状态（0正常 1停用）';
comment on column sys_menu.perms is '权限字符串';
comment on column sys_menu.icon is '菜单图标';
comment on column sys_menu.remark is '备注';
comment on column sys_menu.create_dept is '创建部门';
comment on column sys_menu.create_by is '创建人';
comment on column sys_menu.create_time is '创建时间';
comment on column sys_menu.update_by is '更新人';
comment on column sys_menu.update_time is '更新时间';

-- sys_role  角色表
drop table if exists sys_role;
create table sys_role (
    role_id                      int8,
    role_name                    varchar,
    role_key                     varchar,
    role_sort                    int4,
    data_scope                   varchar,
    menu_check_strictly          bool,
    dept_check_strictly          bool,
    status                       varchar,
    del_flag                     varchar,
    remark                       varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    tenant_id                    varchar,
    primary key (role_id)
);
comment on table sys_role is '角色表';
comment on column sys_role.role_id is '主键。角色ID';
comment on column sys_role.role_name is '角色名称';
comment on column sys_role.role_key is '角色权限';
comment on column sys_role.role_sort is '角色排序';
comment on column sys_role.data_scope is '数据范围（1：全部数据权限 2：自定数据权限 3：本部门数据权限 4：本部门及以下数据权限 5：仅本人数据权限 6：部门及以下或本人数据权限）';
comment on column sys_role.menu_check_strictly is '菜单树选择项是否关联显示（ 0：父子不互相关联显示 1：父子互相关联显示）';
comment on column sys_role.dept_check_strictly is '部门树选择项是否关联显示（0：父子不互相关联显示 1：父子互相关联显示 ）';
comment on column sys_role.status is '角色状态（0正常 1停用）';
comment on column sys_role.del_flag is '删除标志（0代表存在 1代表删除）';
comment on column sys_role.remark is '备注';
comment on column sys_role.create_dept is '创建部门';
comment on column sys_role.create_by is '创建人';
comment on column sys_role.create_time is '创建时间';
comment on column sys_role.update_by is '更新人';
comment on column sys_role.update_time is '更新时间';
comment on column sys_role.tenant_id is '租户编号';

-- sys_role_dept  角色和部门关联
drop table if exists sys_role_dept;
create table sys_role_dept (
    role_id                      int8,
    dept_id                      int8,
    primary key (role_id, dept_id)
);
comment on table sys_role_dept is '角色和部门关联';
comment on column sys_role_dept.role_id is '主键。角色ID';
comment on column sys_role_dept.dept_id is '部门ID';

-- sys_role_menu  角色和菜单关联
drop table if exists sys_role_menu;
create table sys_role_menu (
    role_id                      int8,
    menu_id                      int8,
    primary key (role_id, menu_id)
);
comment on table sys_role_menu is '角色和菜单关联';
comment on column sys_role_menu.role_id is '主键。角色ID';
comment on column sys_role_menu.menu_id is '菜单ID';

-- sys_user  用户
drop table if exists sys_user;
create table sys_user (
    user_id                      int8,
    dept_id                      int8,
    user_name                    varchar,
    nick_name                    varchar,
    user_type                    varchar,
    email                        varchar,
    phonenumber                  varchar,
    sex                          varchar,
    avatar                       varchar(1000),
    password                     varchar,
    status                       varchar,
    del_flag                     varchar,
    login_ip                     varchar,
    login_date                   timestamp,
    remark                       varchar,
    person_or_company            varchar,
    enroll_type                  varchar,
    verification                 varchar,
    identity_id                  varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    tenant_id                    varchar,
    primary key (user_id)
);
comment on table sys_user is '用户';
comment on column sys_user.user_id is '主键。用户ID';
comment on column sys_user.dept_id is '部门ID';
comment on column sys_user.user_name is '用户账号';
comment on column sys_user.nick_name is '用户昵称';
comment on column sys_user.user_type is '用户类型（sys_user系统用户）';
comment on column sys_user.email is '用户邮箱';
comment on column sys_user.phonenumber is '手机号码';
comment on column sys_user.sex is '用户性别';
comment on column sys_user.avatar is '用户头像。本系统上传时存文件编号，4A 登录时存头像 URL。';
comment on column sys_user.password is '密码';
comment on column sys_user.status is '账号状态（0正常 1停用）';
comment on column sys_user.del_flag is '删除标志（0代表存在 1代表删除）';
comment on column sys_user.login_ip is '最后登录IP';
comment on column sys_user.login_date is '最后登录时间';
comment on column sys_user.remark is '备注';
comment on column sys_user.person_or_company is '个人或企业（0个人 1企业）';
comment on column sys_user.enroll_type is '认证状态（字典 user_auth_status：0审批通过 1审核中 2未认证 3驳回）';
comment on column sys_user.verification is '是否已核验（0否 1是）';
comment on column sys_user.identity_id is '主体身份标识';
comment on column sys_user.create_dept is '创建部门';
comment on column sys_user.create_by is '创建人';
comment on column sys_user.create_time is '创建时间';
comment on column sys_user.update_by is '更新人';
comment on column sys_user.update_time is '更新时间';
comment on column sys_user.tenant_id is '租户编号';

-- sys_user_role  用户和角色关联
drop table if exists sys_user_role;
create table sys_user_role (
    user_id                      int8,
    role_id                      int8,
    primary key (user_id, role_id)
);
comment on table sys_user_role is '用户和角色关联';
comment on column sys_user_role.user_id is '主键。用户ID';
comment on column sys_user_role.role_id is '角色ID';

-- sys_message_template  站内信消息模板
drop table if exists sys_message_template;
create table sys_message_template (
    id                           int8,
    template_code                varchar,
    title                        varchar,
    content                      varchar,
    msg_type                     int4,
    platform                     varchar,
    module1                      varchar,
    module2                      varchar,
    scene                        varchar,
    target_user                  varchar,
    send_method                  varchar,
    status                       int4,
    create_time                  timestamp,
    primary key (id)
);
comment on table sys_message_template is '站内信消息模板';
comment on column sys_message_template.id is '主键';
comment on column sys_message_template.template_code is '模板编码（唯一标识）';
comment on column sys_message_template.title is '消息标题';
comment on column sys_message_template.content is '消息内容模板（支持 {0},{1} 占位符）';
comment on column sys_message_template.msg_type is '消息类型：1=系统通知 2=审核通知 3=待办通知 4=咨询通知';
comment on column sys_message_template.platform is '平台';
comment on column sys_message_template.module1 is '一级模块';
comment on column sys_message_template.module2 is '二级模块';
comment on column sys_message_template.scene is '通知场景';
comment on column sys_message_template.target_user is '通知对象';
comment on column sys_message_template.send_method is '通知方式';
comment on column sys_message_template.status is '状态：1=启用 0=停用';
comment on column sys_message_template.create_time is '创建时间';

-- sys_message_user  站内信用户消息
drop table if exists sys_message_user;
create table sys_message_user (
    id                           int8,
    sender_id                    int8,
    user_id                      int8,
    recipient_identity           varchar,
    template_code                varchar,
    title                        varchar,
    content                      varchar,
    msg_type                     int4,
    biz_type                     varchar,
    biz_id                       varchar,
    status                       int4,
    read_time                    timestamp,
    create_time                  timestamp,
    primary key (id)
);
comment on table sys_message_user is '站内信用户消息';
comment on column sys_message_user.id is '主键';
comment on column sys_message_user.sender_id is '发送人ID，系统或异步消息允许为空';
comment on column sys_message_user.user_id is '接收人用户ID';
comment on column sys_message_user.recipient_identity is '接收人在数据交易平台的身份快照： buyer=买方，seller=卖方，buyer_seller=同时具备买卖方身份，other=其他身份';
comment on column sys_message_user.template_code is '消息模板编码';
comment on column sys_message_user.title is '消息标题（渲染后）';
comment on column sys_message_user.content is '消息内容（渲染后）';
comment on column sys_message_user.msg_type is '消息类型：1=系统通知 2=审核通知 3=待办通知 4=咨询通知';
comment on column sys_message_user.biz_type is '业务类型（用于查看详情跳转）';
comment on column sys_message_user.biz_id is '业务ID（用于查看详情跳转）';
comment on column sys_message_user.status is '阅读状态：0=未读 1=已读';
comment on column sys_message_user.read_time is '阅读时间';
comment on column sys_message_user.create_time is '创建时间';

-- industry_category  行业分类
drop table if exists industry_category;
create table industry_category (
    id                           int8,
    code                         varchar,
    name                         varchar,
    parent_id                    int8,
    level                        int4,
    remark                       varchar,
    sort                         int4,
    create_time                  timestamp,
    update_time                  timestamp,
    del_flag                     varchar,
    primary key (id)
);
comment on table industry_category is '行业分类';
comment on column industry_category.id is '主键';
comment on column industry_category.code is '完整行业编码 a0111';
comment on column industry_category.name is '行业名称';
comment on column industry_category.parent_id is '父分类ID，根节点为 null';
comment on column industry_category.level is '层级';
comment on column industry_category.remark is '行业注释、业务说明';
comment on column industry_category.sort is '排序值';
comment on column industry_category.create_time is '创建时间';
comment on column industry_category.update_time is '更新时间';
comment on column industry_category.del_flag is '删除标志：0未删除 1已删除';

-- province_city_area  省市区查询表
drop table if exists province_city_area;
create table province_city_area (
    parent_code                  varchar,
    name                         varchar,
    primary key (parent_code)
);
comment on table province_city_area is '省市区查询表';
comment on column province_city_area.parent_code is '主键ID（区域编码，如: 110000） / @TableId(type = IdType.ASSIGN_ID) // 如果你的ID是自增的，请改成 IdType.AUTO private String code; /** 父级ID（省级为0，市级为省ID，区级为市ID）';
comment on column province_city_area.name is '区域名称（如: 北京市、朝阳区）';

-- region  区域编码信息
drop table if exists region;
create table region (
    id                           int8,
    name                         varchar,
    statis_code                  varchar,
    code                         varchar,
    full_name                    varchar,
    region_type                  int4,
    sort                         int4,
    parent_id                    int8,
    del_flag                     int4,
    lat                          float8,
    lng                          float8,
    primary key (id)
);
comment on table region is '区域编码信息';
comment on column region.id is '主键。ID';
comment on column region.name is '名称';
comment on column region.statis_code is '国标编码';
comment on column region.code is '编码';
comment on column region.full_name is '全称';
comment on column region.region_type is '区域类型';
comment on column region.sort is '排序';
comment on column region.parent_id is '父级ID';
comment on column region.del_flag is '删除标志';
comment on column region.lat is '纬度';
comment on column region.lng is '经度';

-- dt_business_identity  认证用户业务身份管理表
drop table if exists dt_business_identity;
create table dt_business_identity (
    business_identity_id         int8,
    user_id                      int8,
    identity_id                  varchar(128),
    role_id                      int8,
    role_key                     varchar(100),
    identity_type                varchar(32),
    identity_name                varchar(64),
    status                       char(1),
    remark                       varchar(500),
    del_flag                     char(1),
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp
);
comment on table dt_business_identity is '认证用户业务身份管理表';
comment on column dt_business_identity.business_identity_id is '业务身份主键';
comment on column dt_business_identity.user_id is '用户ID，对应 sys_user.user_id';
comment on column dt_business_identity.identity_id is '主体身份标识';
comment on column dt_business_identity.role_id is '角色ID，对应 sys_role.role_id';
comment on column dt_business_identity.role_key is '角色权限字符，对应 sys_role.role_key';
comment on column dt_business_identity.identity_type is '业务身份类型：consumer使用方、provider提供方、service服务商';
comment on column dt_business_identity.identity_name is '业务身份名称';
comment on column dt_business_identity.status is '状态（0启用 1停用）';
comment on column dt_business_identity.remark is '备注';
comment on column dt_business_identity.del_flag is '删除标志（0存在 1删除）';
comment on column dt_business_identity.create_dept is '创建部门';
comment on column dt_business_identity.create_by is '创建人';
comment on column dt_business_identity.create_time is '创建时间';
comment on column dt_business_identity.update_by is '更新人';
comment on column dt_business_identity.update_time is '更新时间';

-- dt_company_auth_apply  数据交易平台-公司/法人主体认证申请
drop table if exists dt_company_auth_apply;
create table dt_company_auth_apply (
    apply_id                     int8,
    user_id                      int8,
    referrer_user_id             varchar,
    approve_type                 varchar,
    identity_id                  varchar,
    user_type                    varchar,
    business_license_url         varchar,
    org_name                     varchar,
    credit_code                  varchar,
    org_type                     varchar,
    establish_date               timestamp,
    business_term_start          timestamp,
    business_term_end            timestamp,
    business_term_long_term      varchar(1),
    business_scope               varchar,
    registered_address           varchar,
    registered_capital           varchar,
    industry_type                varchar,
    industry_type_small          varchar,
    company_text                 varchar,
    legal_rep_cert_front_url     varchar,
    legal_rep_cert_back_url      varchar,
    legal_rep_name               varchar,
    legal_rep_cert_no            varchar,
    legal_rep_phone              varchar,
    legal_rep_email              varchar,
    legal_rep_auth_method        varchar,
    legal_rep_auth_level         varchar,
    legal_rep_auth_type          varchar,
    legal_rep_auth_time          timestamp,
    social_card                  varchar,
    social_card_address          varchar,
    consumer_skip                varchar,
    consumer_trade_url           varchar,
    consumer_security_url        varchar,
    consumer_flow_instance_id    int8,
    consumer_submit_time         timestamp,
    consumer_certified           varchar,
    consumer_certified_time      timestamp,
    provider_skip                varchar,
    provider_trade_url           varchar,
    provider_security_url        varchar,
    provider_flow_instance_id    int8,
    provider_submit_time         timestamp,
    provider_certified           varchar,
    provider_certified_time      timestamp,
    service_skip                 varchar,
    dt_service_type              varchar,
    service_capability_url       varchar,
    service_credit_url           varchar,
    service_other_url            varchar,
    provider_other_url           varchar,
    consumer_other_url           varchar,
    service_flow_instance_id     int8,
    service_submit_time          timestamp,
    service_certified            varchar,
    service_certified_time       timestamp,
    auth_status                  varchar,
    trade_approval_status        varchar(20),
    flow_instance_id             int8,
    approve_no                   varchar,
    process_node_code            varchar,
    submit_time                  timestamp,
    del_flag                     varchar,
    remark                       varchar,
    cert_text                    varchar,
    public_key                   varchar,
    private_key                  varchar,
    issued_cert                  varchar,
    data1                        varchar,
    data2                        varchar,
    data3                        varchar,
    logo                         varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp
);
comment on table dt_company_auth_apply is '数据交易平台-公司/法人主体认证申请';
comment on column dt_company_auth_apply.apply_id is '申请主键';
comment on column dt_company_auth_apply.user_id is '法人用户ID，关联 sys_user.user_id';
comment on column dt_company_auth_apply.referrer_user_id is '推荐人用户ID，关联 sys_user.user_id（客户经理，多选逗号分隔）';
comment on column dt_company_auth_apply.approve_type is '申请类型（0注册 1更新 2注销）';
comment on column dt_company_auth_apply.identity_id is '唯一凭证（基础支撑平台生成，唯一标识法人身份）';
comment on column dt_company_auth_apply.user_type is '法人身份状态（0-不可用 1-可用）';
comment on column dt_company_auth_apply.business_license_url is '电子营业执照（可选）';
comment on column dt_company_auth_apply.org_name is '法人名称';
comment on column dt_company_auth_apply.credit_code is '法人统一社会信用代码（唯一）';
comment on column dt_company_auth_apply.org_type is '法人类型（字典 dt_org_type）';
comment on column dt_company_auth_apply.establish_date is '注册日期（可选）';
comment on column dt_company_auth_apply.business_term_start is '经营期限起始';
comment on column dt_company_auth_apply.business_term_end is '经营期限截止';
comment on column dt_company_auth_apply.business_term_long_term is '营业执照有效期是否长期（0否 1是）';
comment on column dt_company_auth_apply.business_scope is '经营范围';
comment on column dt_company_auth_apply.registered_address is '法人注册地址（可选）';
comment on column dt_company_auth_apply.registered_capital is '注册金额（可选）';
comment on column dt_company_auth_apply.industry_type is '行业类型（可选，参照 GB/T 4754—2017）';
comment on column dt_company_auth_apply.industry_type_small is '行业小类（可选，参照 GB/T 4754—2017）';
comment on column dt_company_auth_apply.company_text is '企业介绍';
comment on column dt_company_auth_apply.legal_rep_cert_front_url is '法定代表人证件人像面';
comment on column dt_company_auth_apply.legal_rep_cert_back_url is '法定代表人证件国徽面';
comment on column dt_company_auth_apply.legal_rep_name is '法定代表人姓名';
comment on column dt_company_auth_apply.legal_rep_cert_no is '法定代表人证件号（公民身份号码）';
comment on column dt_company_auth_apply.legal_rep_phone is '法定代表人手机号';
comment on column dt_company_auth_apply.legal_rep_email is '法定代表人邮箱';
comment on column dt_company_auth_apply.legal_rep_auth_method is '法定代表人实名认证方式（字典 trade_auth_method）';
comment on column dt_company_auth_apply.legal_rep_auth_level is '法定代表人实名等级（字典 dt_auth_level）';
comment on column dt_company_auth_apply.legal_rep_auth_type is '实名认证状态（0-未认证 1-已认证）';
comment on column dt_company_auth_apply.legal_rep_auth_time is '实名认证时间';
comment on column dt_company_auth_apply.social_card is '社保卡卡号（采用社保卡认证时需提供）';
comment on column dt_company_auth_apply.social_card_address is '社保卡地址（采用社保卡认证时需提供）';
comment on column dt_company_auth_apply.consumer_skip is '使用方是否暂不认证（0否 1是）';
comment on column dt_company_auth_apply.consumer_trade_url is '数据交易承诺函-使用方';
comment on column dt_company_auth_apply.consumer_security_url is '数据安全承诺书-使用方';
comment on column dt_company_auth_apply.consumer_flow_instance_id is '使用方单独认证流程实例ID；与主流程一并提交时为空，走 flow_instance_id';
comment on column dt_company_auth_apply.consumer_submit_time is '使用方认证提交时间';
comment on column dt_company_auth_apply.consumer_certified is '使用方是否已认证（0否 1是）';
comment on column dt_company_auth_apply.consumer_certified_time is '使用方认证通过时间';
comment on column dt_company_auth_apply.provider_skip is '提供方是否暂不认证（0否 1是）';
comment on column dt_company_auth_apply.provider_trade_url is '数据交易承诺函-提供方';
comment on column dt_company_auth_apply.provider_security_url is '数据安全承诺书-提供方';
comment on column dt_company_auth_apply.provider_flow_instance_id is '提供方单独认证流程实例ID；与主流程一并提交时为空，走 flow_instance_id';
comment on column dt_company_auth_apply.provider_submit_time is '提供方认证提交时间';
comment on column dt_company_auth_apply.provider_certified is '提供方是否已认证（0否 1是）';
comment on column dt_company_auth_apply.provider_certified_time is '提供方认证通过时间';
comment on column dt_company_auth_apply.service_skip is '服务商是否暂不认证（0否 1是）';
comment on column dt_company_auth_apply.dt_service_type is '服务商类型（字典 dt_service_type，多选逗号分隔）';
comment on column dt_company_auth_apply.service_capability_url is '数据服务能力证明文件';
comment on column dt_company_auth_apply.service_credit_url is '信用证明文件';
comment on column dt_company_auth_apply.service_other_url is '其他文件';
comment on column dt_company_auth_apply.provider_other_url is '其他文件（存 OSS ID）';
comment on column dt_company_auth_apply.consumer_other_url is '其他文件（存 OSS ID）';
comment on column dt_company_auth_apply.service_flow_instance_id is '服务商单独认证流程实例ID；与主流程一并提交时为空，走 flow_instance_id';
comment on column dt_company_auth_apply.service_submit_time is '服务商认证提交时间';
comment on column dt_company_auth_apply.service_certified is '服务商是否已认证（0否 1是）';
comment on column dt_company_auth_apply.service_certified_time is '服务商认证通过时间';
comment on column dt_company_auth_apply.auth_status is '总审批状态（数据交易 + 基础支撑）';
comment on column dt_company_auth_apply.trade_approval_status is '数据交易本平台审批状态';
comment on column dt_company_auth_apply.flow_instance_id is '主体认证总流程实例ID；一次提交多个身份时共用此ID';
comment on column dt_company_auth_apply.approve_no is '审批编号（后端生成，注册接入时写入）';
comment on column dt_company_auth_apply.process_node_code is '当前审批节点编码';
comment on column dt_company_auth_apply.submit_time is '主体认证总流程提交时间';
comment on column dt_company_auth_apply.del_flag is '删除标志（0存在 1删除）';
comment on column dt_company_auth_apply.remark is '备注';
comment on column dt_company_auth_apply.cert_text is '注册时生成的 CSR PEM（审批签发输入；非最终下发凭证）';
comment on column dt_company_auth_apply.public_key is '公钥（PEM）';
comment on column dt_company_auth_apply.private_key is '私钥（PEM）';
comment on column dt_company_auth_apply.issued_cert is '审批通过后 CA 签发的证书 PEM（真正下发给用户的凭证）';
comment on column dt_company_auth_apply.data1 is '预留字段1';
comment on column dt_company_auth_apply.data2 is '预留字段2';
comment on column dt_company_auth_apply.data3 is '预留字段3';
comment on column dt_company_auth_apply.logo is '企业logo';
comment on column dt_company_auth_apply.create_dept is '创建部门';
comment on column dt_company_auth_apply.create_by is '创建人';
comment on column dt_company_auth_apply.create_time is '创建时间';
comment on column dt_company_auth_apply.update_by is '更新人';
comment on column dt_company_auth_apply.update_time is '更新时间';

-- dt_company_auth_apply_kz  企业主体认证申请快照
drop table if exists dt_company_auth_apply_kz;
create table dt_company_auth_apply_kz (
    apply_id                     int8,
    user_id                      int8,
    referrer_user_id             varchar,
    approve_type                 varchar,
    identity_id                  varchar,
    user_type                    varchar,
    business_license_url         varchar,
    org_name                     varchar,
    credit_code                  varchar,
    org_type                     varchar,
    establish_date               timestamp,
    business_term_start          timestamp,
    business_term_end            timestamp,
    business_term_long_term      varchar(1),
    business_scope               varchar,
    registered_address           varchar,
    registered_capital           varchar,
    industry_type                varchar,
    industry_type_small          varchar,
    company_text                 varchar,
    legal_rep_cert_front_url     varchar,
    legal_rep_cert_back_url      varchar,
    legal_rep_name               varchar,
    legal_rep_cert_no            varchar,
    legal_rep_phone              varchar,
    legal_rep_email              varchar,
    legal_rep_auth_method        varchar,
    legal_rep_auth_level         varchar,
    legal_rep_auth_type          varchar,
    legal_rep_auth_time          timestamp,
    social_card                  varchar,
    social_card_address          varchar,
    consumer_skip                varchar,
    consumer_trade_url           varchar,
    consumer_security_url        varchar,
    consumer_flow_instance_id    int8,
    consumer_submit_time         timestamp,
    consumer_certified           varchar,
    consumer_certified_time      timestamp,
    provider_skip                varchar,
    provider_trade_url           varchar,
    provider_security_url        varchar,
    provider_flow_instance_id    int8,
    provider_submit_time         timestamp,
    provider_certified           varchar,
    provider_certified_time      timestamp,
    service_skip                 varchar,
    dt_service_type              varchar,
    service_capability_url       varchar,
    service_credit_url           varchar,
    service_other_url            varchar,
    provider_other_url           varchar,
    consumer_other_url           varchar,
    service_flow_instance_id     int8,
    service_submit_time          timestamp,
    service_certified            varchar,
    service_certified_time       timestamp,
    auth_status                  varchar,
    trade_approval_status        varchar(20),
    flow_instance_id             int8,
    approve_no                   varchar,
    process_node_code            varchar,
    submit_time                  timestamp,
    del_flag                     varchar,
    remark                       varchar,
    identity_open                varchar(1),
    dt_company_auth_apply_id     int8,
    dt_company_auth_apply_json   varchar,
    cert_text                    varchar,
    public_key                   varchar,
    private_key                  varchar,
    issued_cert                  varchar,
    data1                        varchar,
    data2                        varchar,
    data3                        varchar,
    logo                         varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp
);
comment on table dt_company_auth_apply_kz is '企业主体认证申请快照';
comment on column dt_company_auth_apply_kz.apply_id is '申请主键';
comment on column dt_company_auth_apply_kz.user_id is '法人用户ID，关联 sys_user.user_id';
comment on column dt_company_auth_apply_kz.referrer_user_id is '推荐人用户ID，关联 sys_user.user_id（客户经理，多选逗号分隔）';
comment on column dt_company_auth_apply_kz.approve_type is '申请类型（0注册 1更新 2注销）';
comment on column dt_company_auth_apply_kz.identity_id is '唯一凭证（基础支撑平台生成，唯一标识法人身份）';
comment on column dt_company_auth_apply_kz.user_type is '法人身份状态（0-不可用 1-可用）';
comment on column dt_company_auth_apply_kz.business_license_url is '电子营业执照（可选）';
comment on column dt_company_auth_apply_kz.org_name is '法人名称';
comment on column dt_company_auth_apply_kz.credit_code is '法人统一社会信用代码（唯一）';
comment on column dt_company_auth_apply_kz.org_type is '法人类型（字典 dt_org_type）';
comment on column dt_company_auth_apply_kz.establish_date is '注册日期（可选）';
comment on column dt_company_auth_apply_kz.business_term_start is '经营期限起始';
comment on column dt_company_auth_apply_kz.business_term_end is '经营期限截止';
comment on column dt_company_auth_apply_kz.business_term_long_term is '营业执照有效期是否长期（0否 1是）';
comment on column dt_company_auth_apply_kz.business_scope is '经营范围';
comment on column dt_company_auth_apply_kz.registered_address is '法人注册地址（可选）';
comment on column dt_company_auth_apply_kz.registered_capital is '注册金额（可选）';
comment on column dt_company_auth_apply_kz.industry_type is '行业类型（可选，参照 GB/T 4754—2017）';
comment on column dt_company_auth_apply_kz.industry_type_small is '行业小类（可选，参照 GB/T 4754—2017）';
comment on column dt_company_auth_apply_kz.company_text is '企业介绍';
comment on column dt_company_auth_apply_kz.legal_rep_cert_front_url is '法定代表人证件人像面';
comment on column dt_company_auth_apply_kz.legal_rep_cert_back_url is '法定代表人证件国徽面';
comment on column dt_company_auth_apply_kz.legal_rep_name is '法定代表人姓名';
comment on column dt_company_auth_apply_kz.legal_rep_cert_no is '法定代表人证件号（公民身份号码）';
comment on column dt_company_auth_apply_kz.legal_rep_phone is '法定代表人手机号';
comment on column dt_company_auth_apply_kz.legal_rep_email is '法定代表人邮箱';
comment on column dt_company_auth_apply_kz.legal_rep_auth_method is '法定代表人实名认证方式（字典 trade_auth_method）';
comment on column dt_company_auth_apply_kz.legal_rep_auth_level is '法定代表人实名等级（字典 dt_auth_level）';
comment on column dt_company_auth_apply_kz.legal_rep_auth_type is '实名认证状态（0-未认证 1-已认证）';
comment on column dt_company_auth_apply_kz.legal_rep_auth_time is '实名认证时间';
comment on column dt_company_auth_apply_kz.social_card is '社保卡卡号（采用社保卡认证时需提供）';
comment on column dt_company_auth_apply_kz.social_card_address is '社保卡地址（采用社保卡认证时需提供）';
comment on column dt_company_auth_apply_kz.consumer_skip is '使用方是否暂不认证（0否 1是）';
comment on column dt_company_auth_apply_kz.consumer_trade_url is '数据交易承诺函-使用方';
comment on column dt_company_auth_apply_kz.consumer_security_url is '数据安全承诺书-使用方';
comment on column dt_company_auth_apply_kz.consumer_flow_instance_id is '使用方单独认证流程实例ID；与主流程一并提交时为空，走 flow_instance_id';
comment on column dt_company_auth_apply_kz.consumer_submit_time is '使用方认证提交时间';
comment on column dt_company_auth_apply_kz.consumer_certified is '使用方是否已认证（0否 1是）';
comment on column dt_company_auth_apply_kz.consumer_certified_time is '使用方认证通过时间';
comment on column dt_company_auth_apply_kz.provider_skip is '提供方是否暂不认证（0否 1是）';
comment on column dt_company_auth_apply_kz.provider_trade_url is '数据交易承诺函-提供方';
comment on column dt_company_auth_apply_kz.provider_security_url is '数据安全承诺书-提供方';
comment on column dt_company_auth_apply_kz.provider_flow_instance_id is '提供方单独认证流程实例ID；与主流程一并提交时为空，走 flow_instance_id';
comment on column dt_company_auth_apply_kz.provider_submit_time is '提供方认证提交时间';
comment on column dt_company_auth_apply_kz.provider_certified is '提供方是否已认证（0否 1是）';
comment on column dt_company_auth_apply_kz.provider_certified_time is '提供方认证通过时间';
comment on column dt_company_auth_apply_kz.service_skip is '服务商是否暂不认证（0否 1是）';
comment on column dt_company_auth_apply_kz.dt_service_type is '服务商类型（字典 dt_service_type，多选逗号分隔）';
comment on column dt_company_auth_apply_kz.service_capability_url is '数据服务能力证明文件';
comment on column dt_company_auth_apply_kz.service_credit_url is '信用证明文件';
comment on column dt_company_auth_apply_kz.service_other_url is '其他文件';
comment on column dt_company_auth_apply_kz.provider_other_url is '其他文件（存 OSS ID）';
comment on column dt_company_auth_apply_kz.consumer_other_url is '其他文件（存 OSS ID）';
comment on column dt_company_auth_apply_kz.service_flow_instance_id is '服务商单独认证流程实例ID；与主流程一并提交时为空，走 flow_instance_id';
comment on column dt_company_auth_apply_kz.service_submit_time is '服务商认证提交时间';
comment on column dt_company_auth_apply_kz.service_certified is '服务商是否已认证（0否 1是）';
comment on column dt_company_auth_apply_kz.service_certified_time is '服务商认证通过时间';
comment on column dt_company_auth_apply_kz.auth_status is '总审批状态（数据交易+基础支撑）：waiting 整单未完、finish 双方通过、back 任一方驳回、cancel 撤销';
comment on column dt_company_auth_apply_kz.trade_approval_status is '数据交易本平台审批状态：waiting 交易待审、finish 交易已通过、back 交易驳回、cancel 交易撤销';
comment on column dt_company_auth_apply_kz.flow_instance_id is '主体认证总流程实例ID；一次提交多个身份时共用此ID';
comment on column dt_company_auth_apply_kz.approve_no is '审批编号（后端生成，注册接入时写入）';
comment on column dt_company_auth_apply_kz.process_node_code is '当前审批节点编码';
comment on column dt_company_auth_apply_kz.submit_time is '主体认证总流程提交时间';
comment on column dt_company_auth_apply_kz.del_flag is '删除标志（0存在 1删除）';
comment on column dt_company_auth_apply_kz.remark is '备注';
comment on column dt_company_auth_apply_kz.identity_open is '是否开通身份（0否 1是）';
comment on column dt_company_auth_apply_kz.dt_company_auth_apply_id is '主表 apply_id（更新/注销时关联）';
comment on column dt_company_auth_apply_kz.dt_company_auth_apply_json is '变更前主表 JSON 快照';
comment on column dt_company_auth_apply_kz.cert_text is '注册时生成的 CSR PEM（审批签发输入；非最终下发凭证）';
comment on column dt_company_auth_apply_kz.public_key is '公钥（PEM）';
comment on column dt_company_auth_apply_kz.private_key is '私钥（PEM）';
comment on column dt_company_auth_apply_kz.issued_cert is '审批通过后 CA 签发的证书 PEM（真正下发给用户的凭证）';
comment on column dt_company_auth_apply_kz.data1 is '预留字段1';
comment on column dt_company_auth_apply_kz.data2 is '预留字段2';
comment on column dt_company_auth_apply_kz.data3 is '预留字段3';
comment on column dt_company_auth_apply_kz.logo is '企业logo';
comment on column dt_company_auth_apply_kz.create_dept is '创建部门';
comment on column dt_company_auth_apply_kz.create_by is '创建人';
comment on column dt_company_auth_apply_kz.create_time is '创建时间';
comment on column dt_company_auth_apply_kz.update_by is '更新人';
comment on column dt_company_auth_apply_kz.update_time is '更新时间';

-- dt_person_auth_apply  数据交易平台-个人主体认证申请
drop table if exists dt_person_auth_apply;
create table dt_person_auth_apply (
    apply_id                     int8,
    user_id                      int8,
    referrer_user_id             varchar,
    cert_type                    varchar,
    cert_front_url               varchar,
    cert_back_url                varchar,
    real_name                    varchar,
    cert_no                      varchar,
    phonenumber                  varchar,
    cert_valid_start             timestamp,
    cert_valid_end               timestamp,
    cert_valid_long_term         varchar,
    contact_address              varchar,
    email                        varchar,
    auth_method                  varchar,
    trade_commitment_url         varchar,
    security_commitment_url      varchar,
    consumer_other_url           varchar(500),
    auth_status                  varchar,
    trade_approval_status        varchar(20),
    flow_instance_id             int8,
    submit_time                  timestamp,
    approve_by                   int8,
    approve_time                 timestamp,
    approve_node_name            varchar,
    process_node_code            varchar,
    approve_remark               varchar,
    approve_no                   varchar,
    del_flag                     varchar,
    remark                       varchar,
    approve_type                 varchar,
    identity_id                  varchar,
    user_type                    varchar,
    cert_text                    varchar,
    public_key                   varchar,
    private_key                  varchar,
    issued_cert                  varchar,
    data1                        varchar,
    data2                        varchar,
    data3                        varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp
);
comment on table dt_person_auth_apply is '数据交易平台-个人主体认证申请';
comment on column dt_person_auth_apply.apply_id is '申请主键';
comment on column dt_person_auth_apply.user_id is '申请人用户ID，关联 sys_user.user_id';
comment on column dt_person_auth_apply.referrer_user_id is '推荐人用户ID，关联 sys_user.user_id（客户经理，多选逗号分隔）';
comment on column dt_person_auth_apply.cert_type is '证件类型（字典 trade_certtype，如 id_card 身份证）';
comment on column dt_person_auth_apply.cert_front_url is '证件人像面文件访问地址';
comment on column dt_person_auth_apply.cert_back_url is '证件国徽面文件访问地址';
comment on column dt_person_auth_apply.real_name is '真实姓名';
comment on column dt_person_auth_apply.cert_no is '证件号码';
comment on column dt_person_auth_apply.phonenumber is '手机号（与注册账号一致，冗余快照）';
comment on column dt_person_auth_apply.cert_valid_start is '证件有效期开始日期';
comment on column dt_person_auth_apply.cert_valid_end is '证件有效期结束日期';
comment on column dt_person_auth_apply.cert_valid_long_term is '证件是否长期有效（0否 1是）';
comment on column dt_person_auth_apply.contact_address is '联系地址';
comment on column dt_person_auth_apply.email is '电子邮箱';
comment on column dt_person_auth_apply.auth_method is '个人认证方式（trade_auth_method字典）';
comment on column dt_person_auth_apply.trade_commitment_url is '数据交易承诺函文件访问地址';
comment on column dt_person_auth_apply.security_commitment_url is '数据安全承诺书文件访问地址';
comment on column dt_person_auth_apply.consumer_other_url is '其他文件-使用方（存 OSS ID）';
comment on column dt_person_auth_apply.auth_status is '总审批状态（数据交易 + 基础支撑）';
comment on column dt_person_auth_apply.trade_approval_status is '数据交易本平台审批状态';
comment on column dt_person_auth_apply.flow_instance_id is '工作流实例ID（对接 workflow 时使用）';
comment on column dt_person_auth_apply.submit_time is '提交认证时间';
comment on column dt_person_auth_apply.approve_by is '审核人用户ID';
comment on column dt_person_auth_apply.approve_time is '审核时间';
comment on column dt_person_auth_apply.approve_node_name is '审批节点名称';
comment on column dt_person_auth_apply.process_node_code is '当前审批节点编码';
comment on column dt_person_auth_apply.approve_remark is '审核意见/驳回原因';
comment on column dt_person_auth_apply.approve_no is '审批编号（后端生成，注册接入时写入）';
comment on column dt_person_auth_apply.del_flag is '删除标志（0存在 1删除）';
comment on column dt_person_auth_apply.remark is '备注';
comment on column dt_person_auth_apply.approve_type is '申请类型（0注册 1更新 2注销）';
comment on column dt_person_auth_apply.identity_id is '身份标识（基础支撑平台生成，唯一标识用户身份）';
comment on column dt_person_auth_apply.user_type is '当前身份状态 0不可用 1可用';
comment on column dt_person_auth_apply.cert_text is '注册时生成的 CSR PEM（审批签发输入；非最终下发凭证）';
comment on column dt_person_auth_apply.public_key is '公钥（PEM）';
comment on column dt_person_auth_apply.private_key is '私钥（PEM）';
comment on column dt_person_auth_apply.issued_cert is '审批通过后 CA 签发的证书 PEM（真正下发给用户的凭证）';
comment on column dt_person_auth_apply.data1 is '预留字段1';
comment on column dt_person_auth_apply.data2 is '预留字段2';
comment on column dt_person_auth_apply.data3 is '预留字段3';
comment on column dt_person_auth_apply.create_dept is '创建部门';
comment on column dt_person_auth_apply.create_by is '创建人';
comment on column dt_person_auth_apply.create_time is '创建时间';
comment on column dt_person_auth_apply.update_by is '更新人';
comment on column dt_person_auth_apply.update_time is '更新时间';

-- dt_person_auth_apply_kz  个人主体认证申请快照
drop table if exists dt_person_auth_apply_kz;
create table dt_person_auth_apply_kz (
    apply_id                     int8,
    user_id                      int8,
    referrer_user_id             varchar,
    cert_type                    varchar,
    cert_front_url               varchar,
    cert_back_url                varchar,
    real_name                    varchar,
    cert_no                      varchar,
    phonenumber                  varchar,
    cert_valid_start             timestamp,
    cert_valid_end               timestamp,
    cert_valid_long_term         varchar,
    contact_address              varchar,
    email                        varchar,
    auth_method                  varchar,
    trade_commitment_url         varchar,
    security_commitment_url      varchar,
    consumer_other_url           varchar(500),
    auth_status                  varchar,
    trade_approval_status        varchar(20),
    flow_instance_id             int8,
    submit_time                  timestamp,
    approve_by                   int8,
    approve_time                 timestamp,
    approve_node_name            varchar,
    process_node_code            varchar,
    approve_remark               varchar,
    approve_no                   varchar,
    del_flag                     varchar,
    remark                       varchar,
    approve_type                 varchar,
    identity_open                varchar(1),
    auth_grade                   varchar,
    auth_grade_time              timestamp,
    social_card                  varchar,
    social_card_address          varchar,
    identity_id                  varchar,
    user_type                    varchar,
    nationality                  varchar,
    gender                       varchar,
    birth_date                   timestamp,
    alipay_account               varchar,
    wechat_account               varchar,
    dt_person_auth_apply_id      int8,
    dt_person_auth_apply_json    varchar,
    cert_text                    varchar,
    public_key                   varchar,
    private_key                  varchar,
    issued_cert                  varchar,
    data1                        varchar,
    data2                        varchar,
    data3                        varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (apply_id)
);
comment on table dt_person_auth_apply_kz is '个人主体认证申请快照';
comment on column dt_person_auth_apply_kz.apply_id is '主键';
comment on column dt_person_auth_apply_kz.user_id is '用户ID';
comment on column dt_person_auth_apply_kz.referrer_user_id is '推荐人用户ID（客户经理，多选逗号分隔）';
comment on column dt_person_auth_apply_kz.cert_type is '证件类型';
comment on column dt_person_auth_apply_kz.cert_front_url is '证件正面地址';
comment on column dt_person_auth_apply_kz.cert_back_url is '证件反面地址';
comment on column dt_person_auth_apply_kz.real_name is '真实姓名';
comment on column dt_person_auth_apply_kz.cert_no is '证件号码';
comment on column dt_person_auth_apply_kz.phonenumber is '手机号';
comment on column dt_person_auth_apply_kz.cert_valid_start is '证件有效期开始';
comment on column dt_person_auth_apply_kz.cert_valid_end is '证件有效期结束';
comment on column dt_person_auth_apply_kz.cert_valid_long_term is '证件是否长期有效（0否 1是）';
comment on column dt_person_auth_apply_kz.contact_address is '联系地址';
comment on column dt_person_auth_apply_kz.email is '邮箱';
comment on column dt_person_auth_apply_kz.auth_method is '认证方式';
comment on column dt_person_auth_apply_kz.trade_commitment_url is '交易承诺书地址';
comment on column dt_person_auth_apply_kz.security_commitment_url is '安全承诺书地址';
comment on column dt_person_auth_apply_kz.consumer_other_url is '其他文件-使用方（存 OSS ID）';
comment on column dt_person_auth_apply_kz.auth_status is '总审批状态（数据交易+基础支撑）：waiting 整单未完、finish 双方通过、back 任一方驳回、cancel 撤销';
comment on column dt_person_auth_apply_kz.trade_approval_status is '数据交易本平台审批状态：waiting 交易待审、finish 交易已通过、back 交易驳回、cancel 交易撤销';
comment on column dt_person_auth_apply_kz.flow_instance_id is '流程实例ID';
comment on column dt_person_auth_apply_kz.submit_time is '提交时间';
comment on column dt_person_auth_apply_kz.approve_by is '审批人';
comment on column dt_person_auth_apply_kz.approve_time is '审批时间';
comment on column dt_person_auth_apply_kz.approve_node_name is '审批节点名称';
comment on column dt_person_auth_apply_kz.process_node_code is '当前流程节点编码';
comment on column dt_person_auth_apply_kz.approve_remark is '审批意见';
comment on column dt_person_auth_apply_kz.approve_no is '审批编号（后端生成，注册接入时写入）';
comment on column dt_person_auth_apply_kz.del_flag is '删除标志（0代表存在，1代表删除）';
comment on column dt_person_auth_apply_kz.remark is '备注';
comment on column dt_person_auth_apply_kz.approve_type is '审批类型';
comment on column dt_person_auth_apply_kz.identity_open is '是否开通身份（0否 1是）';
comment on column dt_person_auth_apply_kz.auth_grade is '认证等级';
comment on column dt_person_auth_apply_kz.auth_grade_time is '认证等级认定时间';
comment on column dt_person_auth_apply_kz.social_card is '社保卡号';
comment on column dt_person_auth_apply_kz.social_card_address is '社保卡地址';
comment on column dt_person_auth_apply_kz.identity_id is '主体身份标识';
comment on column dt_person_auth_apply_kz.user_type is '用户类型';
comment on column dt_person_auth_apply_kz.nationality is '国籍';
comment on column dt_person_auth_apply_kz.gender is '性别';
comment on column dt_person_auth_apply_kz.birth_date is '出生日期';
comment on column dt_person_auth_apply_kz.alipay_account is '支付宝账号';
comment on column dt_person_auth_apply_kz.wechat_account is '微信账号';
comment on column dt_person_auth_apply_kz.dt_person_auth_apply_id is '主表 apply_id（更新/注销时关联）';
comment on column dt_person_auth_apply_kz.dt_person_auth_apply_json is '变更前主表 JSON 快照';
comment on column dt_person_auth_apply_kz.cert_text is '注册时生成的 CSR PEM（审批签发输入；非最终下发凭证）';
comment on column dt_person_auth_apply_kz.public_key is '公钥（PEM）';
comment on column dt_person_auth_apply_kz.private_key is '私钥（PEM）';
comment on column dt_person_auth_apply_kz.issued_cert is '审批通过后 CA 签发的证书 PEM（真正下发给用户的凭证）';
comment on column dt_person_auth_apply_kz.data1 is '预留字段1';
comment on column dt_person_auth_apply_kz.data2 is '预留字段2';
comment on column dt_person_auth_apply_kz.data3 is '预留字段3';
comment on column dt_person_auth_apply_kz.create_dept is '创建部门';
comment on column dt_person_auth_apply_kz.create_by is '创建人';
comment on column dt_person_auth_apply_kz.create_time is '创建时间';
comment on column dt_person_auth_apply_kz.update_by is '更新人';
comment on column dt_person_auth_apply_kz.update_time is '更新时间';

-- dt_person_company_agent  经办人
drop table if exists dt_person_company_agent;
create table dt_person_company_agent (
    agent_id                     int8,
    company_user_id              int8,
    company_identity_id          varchar,
    company_name                 varchar,
    person_user_id               int8,
    person_identity_id           varchar,
    person_name                  varchar,
    person_phone                 varchar,
    menu_perms                   varchar,
    data_scope                   varchar,
    identity_id                  varchar,
    data2                        varchar,
    data3                        varchar,
    status                       varchar,
    del_flag                     varchar,
    remark                       varchar,
    public_key                   varchar,
    private_key                  varchar,
    issued_cert                  varchar,
    credential_file              varchar,
    source                       varchar,
    business_node_id             varchar,
    business_node_name           varchar,
    issue_time                   timestamp,
    expiration_time              timestamp,
    permissions_json             varchar,
    proof_json                   varchar,
    extend_json                  varchar,
    approve_type                 varchar,
    approval_status              varchar,
    flow_instance_id             int8,
    caller_node_id               varchar,
    support_process_id           varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (agent_id)
);
comment on table dt_person_company_agent is '经办人';
comment on column dt_person_company_agent.agent_id is '主键';
comment on column dt_person_company_agent.company_user_id is '关联企业法人用户ID，sys_user.user_id';
comment on column dt_person_company_agent.company_identity_id is '关联企业主体identity_id';
comment on column dt_person_company_agent.company_name is '企业名称';
comment on column dt_person_company_agent.person_user_id is '关联个人认证用户ID，sys_user.user_id';
comment on column dt_person_company_agent.person_identity_id is '关联个人认证主体identity_id';
comment on column dt_person_company_agent.person_name is '经办人名称';
comment on column dt_person_company_agent.person_phone is '经办人手机号';
comment on column dt_person_company_agent.menu_perms is '业务菜单权限，逗号分隔存本表。字典 dt_agent_menu_perms';
comment on column dt_person_company_agent.data_scope is '数据权限。字典 dt_agent_menu_dataScope：0=查看和操作经办组织的全部数据；1=查看和操作经办人自己经办的数据；2=无权限';
comment on column dt_person_company_agent.identity_id is '经办人标识';
comment on column dt_person_company_agent.data2 is '预留冗余字段2';
comment on column dt_person_company_agent.data3 is '预留冗余字段3';
comment on column dt_person_company_agent.status is '状态：0正常 1已注销 2新增待审 3注销待审 4审批拒绝';
comment on column dt_person_company_agent.del_flag is '删除标志：0存在 1删除';
comment on column dt_person_company_agent.remark is '备注';
comment on column dt_person_company_agent.public_key is '公钥（PEM）';
comment on column dt_person_company_agent.private_key is '私钥（PEM）';
comment on column dt_person_company_agent.issued_cert is '签发后的证书（PEM）';
comment on column dt_person_company_agent.credential_file is '经办人凭证全文 JSON';
comment on column dt_person_company_agent.source is '来源，交易平台为 DATA_TRADE';
comment on column dt_person_company_agent.business_node_id is '来源业务节点标识';
comment on column dt_person_company_agent.business_node_name is '来源业务节点名称';
comment on column dt_person_company_agent.issue_time is '颁发时间';
comment on column dt_person_company_agent.expiration_time is '过期时间';
comment on column dt_person_company_agent.permissions_json is '国标 permissions 数组原文';
comment on column dt_person_company_agent.proof_json is '签发信息原文';
comment on column dt_person_company_agent.extend_json is '扩展信息原文';
comment on column dt_person_company_agent.approve_type is '申请类型：0新增 2注销';
comment on column dt_person_company_agent.approval_status is '审批状态';
comment on column dt_person_company_agent.flow_instance_id is '审批流实例ID，国标 processId';
comment on column dt_person_company_agent.caller_node_id is '调用方节点ID';
comment on column dt_person_company_agent.support_process_id is '支撑审批流实例ID，即国标 processId';
comment on column dt_person_company_agent.create_dept is '创建部门';
comment on column dt_person_company_agent.create_by is '创建人';
comment on column dt_person_company_agent.create_time is '创建时间';
comment on column dt_person_company_agent.update_by is '更新人';
comment on column dt_person_company_agent.update_time is '更新时间';

-- dt_user_center_badge_record  用户中心业务数字红点记录
drop table if exists dt_user_center_badge_record;
create table dt_user_center_badge_record (
    id                           int8,
    biz_id                       int8,
    recipient_user_id            int8,
    recipient_type               int2,
    business_type                int2,
    read_status                  int2,
    read_time                    timestamp,
    create_time                  timestamp
);
comment on table dt_user_center_badge_record is '用户中心业务数字红点记录';
comment on column dt_user_center_badge_record.id is '记录主键';
comment on column dt_user_center_badge_record.biz_id is '本次新增业务数据的主键。';
comment on column dt_user_center_badge_record.recipient_user_id is '实际接收红点的登录用户ID。';
comment on column dt_user_center_badge_record.recipient_type is '接收身份：1买方，2卖方，3平台管理员';
comment on column dt_user_center_badge_record.business_type is '业务类型：1订单，2产品，3咨询，4需求，5评价，6收藏';
comment on column dt_user_center_badge_record.read_status is '读取状态：0未读，1已读';
comment on column dt_user_center_badge_record.read_time is '读取时间';
comment on column dt_user_center_badge_record.create_time is '创建时间';

-- basic_conn_connector  连接器主表
drop table if exists basic_conn_connector;
create table basic_conn_connector (
    connector_id                 int8,
    connector_name               varchar(200),
    connector_join_type          int8,
    owner_identity_name          varchar(200),
    owner_identity_id            varchar(100),
    connector_type               int8,
    connector_mac                varchar(500),
    access_addr                  varchar(500),
    connector_sn                 varchar(200),
    connector_version            varchar(100),
    physical_device_id           varchar(200),
    supplier_name                varchar(200),
    supplier_code                varchar(100),
    identity_id                  varchar(100),
    company_id                   int8,
    login_url                    varchar(500),
    redirect_uri                 varchar(1000),
    csr_oss_id                   varchar(64),
    operation_desc               varchar(1000),
    status                       varchar(20),
    running_status               int4,
    apply_code                   varchar(100),
    approval_status              varchar(20),
    overall_approval_status      varchar(20),
    source                       varchar(32),
    join_time                    timestamp,
    apply_time                   timestamp,
    cert_oss_id                  varchar(64),
    last_heartbeat_time          timestamp,
    last_online_time             timestamp,
    last_offline_time            timestamp,
    status_since_time            timestamp,
    last_online_duration_min     int4,
    last_offline_duration_min    int4,
    del_flag                     char(1),
    version                      int8,
    resubmit_from_connector_id   int8,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    tenant_id                    varchar(40)
);
comment on table basic_conn_connector is '连接器主表';
comment on column basic_conn_connector.connector_id is '连接器主键，跨库与基础支撑保持一致';
comment on column basic_conn_connector.connector_name is '连接器名称';
comment on column basic_conn_connector.connector_join_type is '网络接入类型（字典编码:network_access_type）';
comment on column basic_conn_connector.owner_identity_name is '所属接入主体名称';
comment on column basic_conn_connector.owner_identity_id is '所属接入主体身份标识';
comment on column basic_conn_connector.connector_type is '连接器类型（字典编码:connector_type）';
comment on column basic_conn_connector.connector_mac is '物理设备唯一标识（MAC），多MAC逗号分隔';
comment on column basic_conn_connector.access_addr is '接入连接器地址';
comment on column basic_conn_connector.connector_sn is '产品SN号（非必填）';
comment on column basic_conn_connector.connector_version is '连接器版本';
comment on column basic_conn_connector.physical_device_id is '物理设备标识';
comment on column basic_conn_connector.supplier_name is '供应商名称';
comment on column basic_conn_connector.supplier_code is '供应商统一社会信用代码';
comment on column basic_conn_connector.identity_id is '连接器身份标识，由基础支撑审批通过后生成并轮询回写';
comment on column basic_conn_connector.company_id is 'SAAS 连接器租户/企业 ID（4.1 返回，4.2 激活必传）';
comment on column basic_conn_connector.login_url is '连接器登录地址（4.1 loginUrl）';
comment on column basic_conn_connector.redirect_uri is 'SAAS 连接器单点登录跳转地址（4.1 redirectUri）';
comment on column basic_conn_connector.csr_oss_id is 'CSR 文件 OSS 主键';
comment on column basic_conn_connector.operation_desc is '更新/注销说明';
comment on column basic_conn_connector.status is '连接器状态（0禁用 1启用 2注销），双方审批通过后才启用';
comment on column basic_conn_connector.running_status is '运行状态（1在线 2离线 3异常）';
comment on column basic_conn_connector.apply_code is '申请编码';
comment on column basic_conn_connector.approval_status is '审核状态（字典编码：wf_business_status），数据交易本平台审批状态';
comment on column basic_conn_connector.overall_approval_status is '总审批状态（数据交易 + 基础支撑）：waiting 待双方完成、finish 均通过、back 任一方驳回';
comment on column basic_conn_connector.source is '来源：BASIC_SUPPORT 管理端直增（注册由交易先审，通过后再起支撑流）；DATA_TRADE 本平台发起';
comment on column basic_conn_connector.join_time is '接入时间';
comment on column basic_conn_connector.apply_time is '申请时间';
comment on column basic_conn_connector.cert_oss_id is '证书 OSS 主键，由基础支撑签发后轮询回写';
comment on column basic_conn_connector.last_heartbeat_time is '最后心跳时间';
comment on column basic_conn_connector.last_online_time is '最近上线时间';
comment on column basic_conn_connector.last_offline_time is '最近离线/异常时间';
comment on column basic_conn_connector.status_since_time is '当前运行状态起始时间';
comment on column basic_conn_connector.last_online_duration_min is '上一段在线会话时长（分钟）';
comment on column basic_conn_connector.last_offline_duration_min is '上一段离线/异常会话时长（分钟）';
comment on column basic_conn_connector.del_flag is '删除标志（0代表存在 1代表删除）';
comment on column basic_conn_connector.version is '乐观锁版本号';
comment on column basic_conn_connector.resubmit_from_connector_id is '重新认证来源连接器主键（新插记录指向被替代的驳回/撤销单）';
comment on column basic_conn_connector.create_dept is '创建部门';
comment on column basic_conn_connector.create_by is '创建人';
comment on column basic_conn_connector.create_time is '创建时间';
comment on column basic_conn_connector.update_by is '更新人';
comment on column basic_conn_connector.update_time is '更新时间';
comment on column basic_conn_connector.tenant_id is '租户编号';

-- basic_conn_connector_apply  连接器申请表
drop table if exists basic_conn_connector_apply;
create table basic_conn_connector_apply (
    apply_id                     int8,
    connector_id                 int8,
    apply_type                   varchar(20),
    connector_name               varchar(200),
    connector_join_type          int8,
    owner_identity_name          varchar(200),
    owner_identity_id            varchar(100),
    connector_type               int8,
    connector_mac                varchar(500),
    access_addr                  varchar(500),
    connector_sn                 varchar(200),
    connector_version            varchar(100),
    physical_device_id           varchar(200),
    supplier_name                varchar(200),
    supplier_code                varchar(100),
    company_id                   int8,
    login_url                    varchar(500),
    redirect_uri                 varchar(1000),
    csr_oss_id                   varchar(64),
    identity_id                  varchar(100),
    cert_oss_id                  varchar(64),
    join_time                    timestamp,
    operation_desc               varchar(1000),
    version                      int8,
    apply_code                   varchar(100),
    apply_time                   timestamp,
    approval_status              varchar(20),
    overall_approval_status      varchar(20),
    source                       varchar(32),
    del_flag                     char(1),
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    tenant_id                    varchar(40)
);
comment on table basic_conn_connector_apply is '连接器申请表';
comment on column basic_conn_connector_apply.apply_id is '申请主键（工作流 businessId）';
comment on column basic_conn_connector_apply.connector_id is '关联连接器主键 basic_conn_connector.connector_id';
comment on column basic_conn_connector_apply.apply_type is '申请类型（0注册 1编辑 2注销），见 {@link org.dromara.datatrade.enums.ConnectorApplyType}';
comment on column basic_conn_connector_apply.connector_name is '连接器名称';
comment on column basic_conn_connector_apply.connector_join_type is '网络接入类型（字典编码:network_access_type）';
comment on column basic_conn_connector_apply.owner_identity_name is '所属接入主体名称';
comment on column basic_conn_connector_apply.owner_identity_id is '所属接入主体身份标识';
comment on column basic_conn_connector_apply.connector_type is '连接器类型（字典编码:connector_type）';
comment on column basic_conn_connector_apply.connector_mac is '物理设备唯一标识（MAC），多 MAC 逗号分隔';
comment on column basic_conn_connector_apply.access_addr is '接入连接器地址';
comment on column basic_conn_connector_apply.connector_sn is '产品 SN 号';
comment on column basic_conn_connector_apply.connector_version is '连接器版本号';
comment on column basic_conn_connector_apply.physical_device_id is '物理设备标识';
comment on column basic_conn_connector_apply.supplier_name is '供应商名称';
comment on column basic_conn_connector_apply.supplier_code is '供应商统一社会信用代码';
comment on column basic_conn_connector_apply.company_id is 'SAAS 连接器租户/企业 ID';
comment on column basic_conn_connector_apply.login_url is '连接器登录地址';
comment on column basic_conn_connector_apply.redirect_uri is 'SAAS 连接器单点登录跳转地址（4.1 redirectUri）';
comment on column basic_conn_connector_apply.csr_oss_id is 'CSR 文件 OSS 主键';
comment on column basic_conn_connector_apply.identity_id is '连接器身份标识（注册审批通过后生成并回写）';
comment on column basic_conn_connector_apply.cert_oss_id is '连接器凭证文件 OSS 主键（审批通过签发后回写）';
comment on column basic_conn_connector_apply.join_time is '接入时间（注册审批通过后回写）';
comment on column basic_conn_connector_apply.operation_desc is '更新/注销说明';
comment on column basic_conn_connector_apply.version is '乐观锁版本号（申请单自身，不与主表 version 同步）';
comment on column basic_conn_connector_apply.apply_code is '申请编码 / 审核单号';
comment on column basic_conn_connector_apply.apply_time is '申请时间';
comment on column basic_conn_connector_apply.approval_status is '审核状态（字典编码：wf_business_status），数据交易本平台审批状态';
comment on column basic_conn_connector_apply.overall_approval_status is '总审批状态：提交=waiting；交易驳回/撤销=back/cancel；交易通过仍=waiting；轮询基础支撑通过=finish';
comment on column basic_conn_connector_apply.source is '来源：BASIC_SUPPORT 管理端直增（注册无审批流）；DATA_TRADE 本平台发起；后续编辑/注销仍走审批';
comment on column basic_conn_connector_apply.del_flag is '删除标志（0代表存在 1代表删除）';
comment on column basic_conn_connector_apply.create_dept is '创建部门';
comment on column basic_conn_connector_apply.create_by is '创建人';
comment on column basic_conn_connector_apply.create_time is '创建时间';
comment on column basic_conn_connector_apply.update_by is '更新人';
comment on column basic_conn_connector_apply.update_time is '更新时间';
comment on column basic_conn_connector_apply.tenant_id is '租户编号';

-- data_resource  数据资源
drop table if exists data_resource;
create table data_resource (
    resource_id                  int8,
    resource_no                  varchar,
    cat_id                       int8,
    industry                     varchar,
    resource_name                varchar,
    identity_id                  varchar,
    resource_owner               varchar,
    contacter                    varchar,
    contact_information          varchar,
    resource_abstract            varchar,
    resource_format              varchar,
    item_list_str                varchar,
    data_source                  varchar,
    personal_information         int8,
    others                       varchar,
    register_type                varchar,
    operation_desc               varchar,
    status                       varchar,
    del_flag                     varchar,
    flow_instance_id             int8,
    approve_remark               varchar,
    register_source              varchar,
    node_id                      varchar,
    is_publish                   varchar,
    is_publicity                 int4,
    is_certificate               int4,
    publish_approval_status      varchar,
    submit_time                  timestamp,
    approve_by                   int8,
    approve_time                 timestamp,
    approve_node_name            varchar,
    business_code                varchar,
    register_time                timestamp,
    change_time                  timestamp,
    register_status              varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (resource_id)
);
comment on table data_resource is '数据资源';
comment on column data_resource.resource_id is '主键ID';
comment on column data_resource.resource_no is '唯一标识';
comment on column data_resource.cat_id is '分类ID';
comment on column data_resource.industry is '行业分类';
comment on column data_resource.resource_name is '资源名称';
comment on column data_resource.identity_id is '资源持有方身份标识（数商唯一标识符）';
comment on column data_resource.resource_owner is '资源持有方';
comment on column data_resource.contacter is '联系人';
comment on column data_resource.contact_information is '联系方式';
comment on column data_resource.resource_abstract is '资源摘要';
comment on column data_resource.resource_format is '资源格式 电子表格存储格式：et、xls、xlsx等； 数据库类存储格式：Dm、KingbaseES、access、dbf、dbase、sysbase、oracle、sqlserver、db2等； 图形图像类存储格式：jpg、gif、bmp等； 流媒体类存储格式：swf、rm、mpg等； 自描述格式：由持有方提出其特殊行业领域的通用格式。';
comment on column data_resource.item_list_str is '信息项';
comment on column data_resource.data_source is '数据来源 01:原始取得 02:收集取得 03:交易取得 04:其他';
comment on column data_resource.personal_information is '是否涉及个人信息';
comment on column data_resource.others is '其他';
comment on column data_resource.register_type is '登记类型 1 首次登记 2 变更登记 3 注销登记 4-续期登记';
comment on column data_resource.operation_desc is '操作说明';
comment on column data_resource.status is '审批状态0-审批中，1-审核通过,2-审批驳回，3-已撤回';
comment on column data_resource.del_flag is '0-未删除1-已经删除';
comment on column data_resource.flow_instance_id is '工作流实例ID（对接 workflow 时使用）';
comment on column data_resource.approve_remark is '审核意见/驳回原因';
comment on column data_resource.register_source is '注册来源（1-连接器，2-业务节点）';
comment on column data_resource.node_id is '业务节点唯一标识符/连接器唯一标识符';
comment on column data_resource.is_publish is '是否公示';
comment on column data_resource.is_publicity is '基础支撑公示数据是否已同步：0-否，1-是。';
comment on column data_resource.is_certificate is '基础支撑证书数据是否已同步：0-否，1-是。';
comment on column data_resource.publish_approval_status is '公示审批状态';
comment on column data_resource.submit_time is '提交时间';
comment on column data_resource.approve_by is '审核人用户ID';
comment on column data_resource.approve_time is '审核时间';
comment on column data_resource.approve_node_name is '流程节点名称';
comment on column data_resource.business_code is '审批编号/业务流程编码（workflow监控查看用）';
comment on column data_resource.register_time is '登记时间';
comment on column data_resource.change_time is '变更时间';
comment on column data_resource.register_status is '登记状态(总状态)：01 待登记/审批中 ，02 已登记（审核通过），03 已注销(撤回-驳回)';
comment on column data_resource.create_dept is '创建部门';
comment on column data_resource.create_by is '创建人';
comment on column data_resource.create_time is '创建时间';
comment on column data_resource.update_by is '更新人';
comment on column data_resource.update_time is '更新时间';

-- data_resource_draft  数据交易侧数据资源登记草稿
drop table if exists data_resource_draft;
create table data_resource_draft (
    draft_id                     int8,
    resource_name                varchar(200),
    data_type                    varchar(64),
    identity_id                  varchar(100),
    record_id                    int8,
    approval_extension_json      text,
    resource_english_name        varchar(200),
    data_form                    varchar(100),
    resource_scale_type          varchar(100),
    resource_scale               numeric(20,6),
    resource_scale_unit          varchar(50),
    resource_quality             varchar(100),
    data_security_level          varchar(100),
    meta_data                    text,
    sign_value                   text,
    industry                     varchar(100),
    node_id                      varchar(200),
    register_source              varchar(100),
    resource_owner               varchar(300),
    contacter                    varchar(100),
    contact_information          varchar(100),
    resource_abstract            text,
    resource_format              varchar(100),
    item_list_json               text,
    data_source                  varchar(100),
    personal_information         int4,
    others                       text,
    request_process_id           int8,
    draft_content                text,
    submit_status                varchar(20),
    approval_status              varchar(32),
    process_id                   varchar(64),
    error_message                varchar(1000),
    del_flag                     char(1),
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (draft_id)
);
comment on table data_resource_draft is '数据交易侧数据资源登记草稿';
comment on column data_resource_draft.draft_id is '主键';
comment on column data_resource_draft.resource_name is '资源名称';
comment on column data_resource_draft.data_type is '数据类型';
comment on column data_resource_draft.identity_id is '资源持有方身份标识（数商唯一标识符）';
comment on column data_resource_draft.record_id is '登记记录ID';
comment on column data_resource_draft.approval_extension_json is '审批协同扩展请求JSON';
comment on column data_resource_draft.resource_english_name is '资源英文名称';
comment on column data_resource_draft.data_form is '数据形态';
comment on column data_resource_draft.resource_scale_type is '资源规模类型';
comment on column data_resource_draft.resource_scale is '资源规模';
comment on column data_resource_draft.resource_scale_unit is '资源规模单位';
comment on column data_resource_draft.resource_quality is '数据质量';
comment on column data_resource_draft.data_security_level is '数据安全分级分类';
comment on column data_resource_draft.meta_data is '扩展元数据';
comment on column data_resource_draft.sign_value is '签名值';
comment on column data_resource_draft.industry is '行业分类';
comment on column data_resource_draft.node_id is '业务节点唯一标识符/连接器唯一标识符';
comment on column data_resource_draft.register_source is '注册来源（1-连接器，2-业务节点）';
comment on column data_resource_draft.resource_owner is '资源持有方';
comment on column data_resource_draft.contacter is '联系人';
comment on column data_resource_draft.contact_information is '联系方式';
comment on column data_resource_draft.resource_abstract is '资源摘要';
comment on column data_resource_draft.resource_format is '资源格式 电子表格存储格式：et、xls、xlsx等； 数据库类存储格式：Dm、KingbaseES、access、dbf、dbase、sysbase、oracle、sqlserver、db2等； 图形图像类存储格式：jpg、gif、bmp等； 流媒体类存储格式：swf、rm、mpg等； 自描述格式：由持有方提出其特殊行业领域的通用格式。';
comment on column data_resource_draft.item_list_json is '资源字段列表JSON';
comment on column data_resource_draft.data_source is '数据来源 01:原始取得 02:收集取得 03:交易取得 04:其他';
comment on column data_resource_draft.personal_information is '是否涉及个人信息';
comment on column data_resource_draft.others is '其他';
comment on column data_resource_draft.request_process_id is '暂存入参中的流程ID';
comment on column data_resource_draft.draft_content is '完整登记请求 JSON。';
comment on column data_resource_draft.submit_status is 'DRAFT、SUBMITTING、FAILED、SUBMITTED。';
comment on column data_resource_draft.approval_status is '基础支撑返回的登记审核状态：waiting/finish/back。';
comment on column data_resource_draft.process_id is '基础支撑受理后返回的流程ID';
comment on column data_resource_draft.error_message is '失败原因';
comment on column data_resource_draft.del_flag is '0-未删除1-已经删除';
comment on column data_resource_draft.create_dept is '创建部门';
comment on column data_resource_draft.create_by is '创建人';
comment on column data_resource_draft.create_time is '创建时间';
comment on column data_resource_draft.update_by is '更新人';
comment on column data_resource_draft.update_time is '更新时间';

-- data_resource_register_approve  数据交易平台数据资源登记审批记录
drop table if exists data_resource_register_approve;
create table data_resource_register_approve (
    record_id                    int8,
    resource_id                  int8,
    resource_record_id           int8,
    approval_by                  int8,
    approval_time                timestamp,
    approval_status              varchar,
    appoval_opinion              varchar,
    approval_type                varchar,
    approval_no                  varchar,
    change_description           varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (record_id)
);
comment on table data_resource_register_approve is '数据交易平台数据资源登记审批记录';
comment on column data_resource_register_approve.record_id is '主键。登记记录ID';
comment on column data_resource_register_approve.resource_id is '数据资源主表ID，对应data_resource.resource_id';
comment on column data_resource_register_approve.resource_record_id is '数据资源登记记录ID，对应data_resource_register_record.record_id';
comment on column data_resource_register_approve.approval_by is '审批人';
comment on column data_resource_register_approve.approval_time is '审批时间';
comment on column data_resource_register_approve.approval_status is '审批状态';
comment on column data_resource_register_approve.appoval_opinion is '审批意见';
comment on column data_resource_register_approve.approval_type is '审批类型';
comment on column data_resource_register_approve.approval_no is '审批编号';
comment on column data_resource_register_approve.change_description is '变更说明';
comment on column data_resource_register_approve.create_dept is '创建部门';
comment on column data_resource_register_approve.create_by is '创建人';
comment on column data_resource_register_approve.create_time is '创建时间';
comment on column data_resource_register_approve.update_by is '更新人';
comment on column data_resource_register_approve.update_time is '更新时间';

-- data_resource_register_record  数据资源登记审批快照，对应
drop table if exists data_resource_register_record;
create table data_resource_register_record (
    record_id                    int8,
    resource_id                  int8,
    resource_no                  varchar,
    cat_id                       int8,
    industry                     varchar,
    resource_name                varchar,
    identity_id                  varchar,
    resource_owner               varchar,
    contacter                    varchar,
    contact_information          varchar,
    resource_abstract            varchar,
    resource_format              varchar,
    item_list_str                varchar,
    data_source                  varchar,
    personal_information         int8,
    others                       varchar,
    register_status              varchar,
    register_type                varchar,
    register_source              varchar,
    operation_desc               varchar,
    del_flag                     varchar,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    process_id                   int8,
    primary key (record_id, resource_id)
);
comment on table data_resource_register_record is '数据资源登记审批快照，对应';
comment on column data_resource_register_record.record_id is '主键。登记记录ID';
comment on column data_resource_register_record.resource_id is '主键ID';
comment on column data_resource_register_record.resource_no is '基础支撑登记接口返回的流程记录 ID。';
comment on column data_resource_register_record.cat_id is '分类ID';
comment on column data_resource_register_record.industry is '行业分类';
comment on column data_resource_register_record.resource_name is '资源名称';
comment on column data_resource_register_record.identity_id is '资源持有方身份标识（数商唯一标识符）';
comment on column data_resource_register_record.resource_owner is '资源持有方';
comment on column data_resource_register_record.contacter is '联系人';
comment on column data_resource_register_record.contact_information is '联系方式';
comment on column data_resource_register_record.resource_abstract is '资源摘要';
comment on column data_resource_register_record.resource_format is '资源格式 电子表格存储格式：et、xls、xlsx等； 数据库类存储格式：Dm、KingbaseES、access、dbf、dbase、sysbase、oracle、sqlserver、db2等； 图形图像类存储格式：jpg、gif、bmp等； 流媒体类存储格式：swf、rm、mpg等； 自描述格式：由持有方提出其特殊行业领域的通用格式。';
comment on column data_resource_register_record.item_list_str is '信息项';
comment on column data_resource_register_record.data_source is '数据来源 01:原始取得 02:收集取得 03:交易取得 04:其他';
comment on column data_resource_register_record.personal_information is '是否涉及个人信息';
comment on column data_resource_register_record.others is '其他';
comment on column data_resource_register_record.register_status is '登记状态：0未登记/审批中，1已登记，2已注销/驳回。';
comment on column data_resource_register_record.register_type is '登记类型 1 首次登记 2 变更登记 3 注销登记 4-续期登记';
comment on column data_resource_register_record.register_source is '注册来源（1-连接器，2-业务节点）';
comment on column data_resource_register_record.operation_desc is '操作说明';
comment on column data_resource_register_record.del_flag is '0-未删除1-已经删除';
comment on column data_resource_register_record.create_by is '创建人';
comment on column data_resource_register_record.create_time is '创建时间';
comment on column data_resource_register_record.update_by is '更新人';
comment on column data_resource_register_record.update_time is '更新时间';
comment on column data_resource_register_record.process_id is '业务 ID，对应交易平台的data_resource_register_record.record_id,交易向支撑平台同步用';

-- data_product  数据产品
drop table if exists data_product;
create table data_product (
    prod_id                      int8,
    prod_no                      varchar,
    cert_acct_id                 varchar,
    node_id                      varchar,
    change_description           varchar,
    product_name                 varchar,
    product_type                 varchar,
    data_subject                 varchar,
    data_size                    float8,
    data_size_unit               varchar,
    update_frequency             int4,
    update_frequency_unit        varchar,
    identity_id                  varchar,
    industry                     varchar,
    industry_id                  varchar,
    data_type                    varchar,
    product_region               varchar,
    provider_name                varchar,
    submit_time                  timestamp,
    time_range_start             timestamp,
    time_range_end               timestamp,
    personal_information         varchar,
    description                  varchar,
    text_introduction            text,
    limitations                  varchar,
    operator_name                varchar,
    operator_telephone           varchar,
    operator_idcard              varchar,
    certificate_no               varchar,
    register_approval_status     varchar,
    publish_approval_status      varchar,
    is_publish                   varchar,
    is_publicity                 int4,
    is_certificate               int4,
    publish_time                 timestamp,
    list_status                  varchar,
    list_time                    timestamp,
    delivery_method              varchar,
    pricing_way                  varchar,
    pricing_amount               numeric,
    available_times              int8,
    pricing_unit                 varchar,
    del_flag                     varchar,
    listing_oss_ids              varchar,
    register_status              varchar(2),
    register_time                timestamp,
    change_time                  timestamp,
    register_type                varchar,
    authorize                    int4,
    others                       varchar,
    provider_type                varchar,
    entity_information           varchar,
    provider_desc                varchar,
    publish_days                 int4,
    list_update_time             timestamp,
    is_endorse                   varchar,
    is_endorse_time              timestamp,
    register_source              varchar,
    product_label                varchar,
    experience                   int4,
    parent_prod_no               varchar,
    listing_node_name            varchar,
    listing_node_id              varchar,
    listing_node_location        varchar(255),
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (prod_id)
);
comment on table data_product is '数据产品';
comment on column data_product.prod_id is '主键ID';
comment on column data_product.prod_no is '唯一标识';
comment on column data_product.cert_acct_id is '数据持有方组织ID';
comment on column data_product.node_id is '业务节点ID';
comment on column data_product.change_description is '变更说明';
comment on column data_product.product_name is '商品/数据产品名称';
comment on column data_product.product_type is '产品类型：01 数据集，02 API产品，03 数据应用，04 数据报告，05 其他，06 解决方案，07 数据服务';
comment on column data_product.data_subject is '数据主体';
comment on column data_product.data_size is '数据规模';
comment on column data_product.data_size_unit is '数据规模单位';
comment on column data_product.update_frequency is '更新频率。';
comment on column data_product.update_frequency_unit is '更新频率单位';
comment on column data_product.identity_id is '主体身份标识';
comment on column data_product.industry is '行业分类';
comment on column data_product.industry_id is '行业分类ID';
comment on column data_product.data_type is '数据类型';
comment on column data_product.product_region is '产品所在地区';
comment on column data_product.provider_name is '数据产品提供方名称';
comment on column data_product.submit_time is '提交时间';
comment on column data_product.time_range_start is '时间范围开始';
comment on column data_product.time_range_end is '时间范围结束';
comment on column data_product.personal_information is '是否涉及个人信息：0-否 1-是';
comment on column data_product.description is '产品描述';
comment on column data_product.text_introduction is '产品文字简介。';
comment on column data_product.limitations is '产品限制';
comment on column data_product.operator_name is '经办人姓名';
comment on column data_product.operator_telephone is '经办人手机号';
comment on column data_product.operator_idcard is '经办人身份证号';
comment on column data_product.certificate_no is '产品证书编号';
comment on column data_product.register_approval_status is '登记审批状态';
comment on column data_product.publish_approval_status is '公示审批状态';
comment on column data_product.is_publish is '是否公示';
comment on column data_product.is_publicity is '基础支撑公示数据是否已同步：0-否，1-是。';
comment on column data_product.is_certificate is '基础支撑证书数据是否已同步：0-否，1-是。';
comment on column data_product.publish_time is '产品发布时间';
comment on column data_product.list_status is '上架状态：0 未上架，1 待审核，2 已审核，3 已驳回，4 已撤回';
comment on column data_product.list_time is '上架时间';
comment on column data_product.delivery_method is '交付方式：01 文件传输，02 数据流传输，03 API传输';
comment on column data_product.pricing_way is '计价方式';
comment on column data_product.pricing_amount is '计价金额';
comment on column data_product.available_times is '产品可用次数';
comment on column data_product.pricing_unit is '计价单位';
comment on column data_product.del_flag is '删除标志：0 未删除，1 已删除';
comment on column data_product.listing_oss_ids is '上架附件ids';
comment on column data_product.register_status is '登记状态：0未登记/审批中 ，1 已登记（审核通过），2 已注销(撤回-驳回)';
comment on column data_product.register_time is '登记时间';
comment on column data_product.change_time is '变更时间';
comment on column data_product.register_type is '登记类型：0 首次登记，1 转让登记，2 变更登记，3 续期登记，4 注销登记。';
comment on column data_product.authorize is '授权方式：0 否，1 是。';
comment on column data_product.others is '其他';
comment on column data_product.provider_type is '提供方类型 01自然人 02法人 03非法人组织';
comment on column data_product.entity_information is '法人信息';
comment on column data_product.provider_desc is '提供方描述';
comment on column data_product.publish_days is '公示天数';
comment on column data_product.list_update_time is '上架更新时间';
comment on column data_product.is_endorse is '是否推荐中文显示（是/否）';
comment on column data_product.is_endorse_time is '推荐/取消推荐时间';
comment on column data_product.register_source is '注册来源';
comment on column data_product.product_label is '标签';
comment on column data_product.experience is '是否支持体验';
comment on column data_product.parent_prod_no is '父产品编号';
comment on column data_product.listing_node_name is '上架业务节点名称。';
comment on column data_product.listing_node_id is '上架业务节点ID。';
comment on column data_product.listing_node_location is '上架业务节点位置。';
comment on column data_product.create_dept is '创建部门';
comment on column data_product.create_by is '创建人';
comment on column data_product.create_time is '创建时间';
comment on column data_product.update_by is '更新人';
comment on column data_product.update_time is '更新时间';

-- data_product_draft  数据交易侧数据产品登记草稿
drop table if exists data_product_draft;
create table data_product_draft (
    draft_id                     int8,
    product_name                 varchar(200),
    product_type                 varchar(20),
    access_method                varchar(64),
    data_type                    varchar(64),
    identity_id                  varchar(100),
    approval_extension_json      text,
    product_english_name         varchar(200),
    product_label                varchar(100),
    time_range                   varchar(100),
    industry                     varchar(100),
    product_region               varchar(100),
    personal_information         int4,
    description                  text,
    product_source               varchar(100),
    text_introduction            text,
    image_introduction           text,
    delivery_method              varchar(100),
    limitations                  text,
    meta_data                    text,
    authorize                    int4,
    secondary_processing         int4,
    data_security_level          varchar(100),
    data_subject                 varchar(200),
    data_size                    numeric(20,6),
    data_size_unit               varchar(50),
    update_frequency             int4,
    update_frequency_unit        varchar(50),
    resource_ids_json            text,
    others                       text,
    provider_name                varchar(300),
    provider_type                varchar(100),
    entity_information           text,
    provider_desc                text,
    operator_name                varchar(100),
    operator_telephone           varchar(100),
    operator_id_card             varchar(100),
    commission                   text,
    data_sample                  text,
    compliance_and_legal_statement text,
    data_source_statement        text,
    safe_level                   text,
    evaluation_report            text,
    compliance_self_check_manual text,
    other_attachment             text,
    product_img_json             text,
    submit_status                varchar(20),
    approval_status              varchar(32),
    process_id                   varchar(64),
    error_message                varchar(1000),
    del_flag                     char(1),
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    migration_key                varchar(64),
    source_company_id            varchar(100),
    migration_node_id            varchar(200),
    image_introduction_file_name varchar(500),
    commission_file_name         varchar(500),
    data_sample_file_name        varchar(500),
    compliance_and_legal_statement_file_name varchar(500),
    data_source_statement_file_name varchar(500),
    safe_level_file_name         varchar(500),
    evaluation_report_file_name  varchar(500),
    compliance_self_check_manual_file_name varchar(500),
    other_attachment_file_name   varchar(500),
    primary key (draft_id)
);
comment on table data_product_draft is '数据交易侧数据产品登记草稿';
comment on column data_product_draft.draft_id is '主键';
comment on column data_product_draft.product_name is '商品/数据产品名称';
comment on column data_product_draft.product_type is '产品类型：01 数据集，02 API产品，03 数据应用，04 数据报告，05 其他，06 解决方案，07 数据服务';
comment on column data_product_draft.access_method is '接入方式';
comment on column data_product_draft.data_type is '数据类型';
comment on column data_product_draft.identity_id is '主体身份标识';
comment on column data_product_draft.approval_extension_json is '审批协同扩展请求JSON';
comment on column data_product_draft.product_english_name is '产品英文名称';
comment on column data_product_draft.product_label is '标签';
comment on column data_product_draft.time_range is '数据覆盖时间范围';
comment on column data_product_draft.industry is '行业分类';
comment on column data_product_draft.product_region is '产品所在地区';
comment on column data_product_draft.personal_information is '是否涉及个人信息：0-否 1-是';
comment on column data_product_draft.description is '产品描述';
comment on column data_product_draft.product_source is '产品来源';
comment on column data_product_draft.text_introduction is '产品文字简介。';
comment on column data_product_draft.image_introduction is '产品图片介绍附件OSS标识。';
comment on column data_product_draft.delivery_method is '交付方式：01 文件传输，02 数据流传输，03 API传输';
comment on column data_product_draft.limitations is '产品限制';
comment on column data_product_draft.meta_data is '扩展元数据';
comment on column data_product_draft.authorize is '授权方式：0 否，1 是。';
comment on column data_product_draft.secondary_processing is '是否允许二次加工：1 是，0 否';
comment on column data_product_draft.data_security_level is '数据安全分级分类';
comment on column data_product_draft.data_subject is '数据主体';
comment on column data_product_draft.data_size is '数据规模';
comment on column data_product_draft.data_size_unit is '数据规模单位';
comment on column data_product_draft.update_frequency is '更新频率。';
comment on column data_product_draft.update_frequency_unit is '更新频率单位';
comment on column data_product_draft.resource_ids_json is '关联资源ID列表JSON';
comment on column data_product_draft.others is '其他';
comment on column data_product_draft.provider_name is '数据产品提供方名称';
comment on column data_product_draft.provider_type is '提供方类型 01自然人 02法人 03非法人组织';
comment on column data_product_draft.entity_information is '法人信息';
comment on column data_product_draft.provider_desc is '提供方描述';
comment on column data_product_draft.operator_name is '经办人姓名';
comment on column data_product_draft.operator_telephone is '经办人手机号';
comment on column data_product_draft.operator_id_card is '经办人证件号码';
comment on column data_product_draft.commission is '数据产权或授权材料OSS标识。';
comment on column data_product_draft.data_sample is '数据产权或授权材料原文件名。 */ /** 数据样例附件OSS标识。';
comment on column data_product_draft.compliance_and_legal_statement is '数据样例附件原文件名。 */ /** 合法合规声明附件OSS标识。';
comment on column data_product_draft.data_source_statement is '合法合规声明附件原文件名。 */ /** 数据来源声明附件OSS标识。';
comment on column data_product_draft.safe_level is '数据来源声明附件原文件名。 */ /** 安全分级分类附件OSS标识。';
comment on column data_product_draft.evaluation_report is '安全分级分类附件原文件名。 */ /** 数据质量及产品价值评估报告OSS标识。';
comment on column data_product_draft.compliance_self_check_manual is '数据质量及产品价值评估报告原文件名。 */ /** 合规自查手册附件OSS标识。';
comment on column data_product_draft.other_attachment is '其它附件 OSS ID 原始字符串，迁移场景可包含多个 ID。';
comment on column data_product_draft.product_img_json is '其他附件原文件名。 */ /** 产品图标OSS标识列表JSON。';
comment on column data_product_draft.submit_status is 'DRAFT、SUBMITTING、FAILED、SUBMITTED。';
comment on column data_product_draft.approval_status is '基础支撑返回的登记审核状态：waiting/finish/back。';
comment on column data_product_draft.process_id is '基础支撑受理后返回的登记记录ID。';
comment on column data_product_draft.error_message is '失败原因';
comment on column data_product_draft.del_flag is '删除标志：0 未删除，1 已删除';
comment on column data_product_draft.create_dept is '创建部门';
comment on column data_product_draft.create_by is '创建人';
comment on column data_product_draft.create_time is '创建时间';
comment on column data_product_draft.update_by is '更新人';
comment on column data_product_draft.update_time is '更新时间';
comment on column data_product_draft.migration_key is '旧产品迁移稳定幂等键，普通登记为空';
comment on column data_product_draft.source_company_id is '旧系统企业ID，仅用于迁移追溯';
comment on column data_product_draft.migration_node_id is '迁移登记使用的连接器nodeId';
comment on column data_product_draft.image_introduction_file_name is '产品图片介绍附件原文件名';
comment on column data_product_draft.commission_file_name is '数据产权或授权材料原文件名';
comment on column data_product_draft.data_sample_file_name is '数据样例附件原文件名';
comment on column data_product_draft.compliance_and_legal_statement_file_name is '合法合规声明附件原文件名';
comment on column data_product_draft.data_source_statement_file_name is '数据来源声明附件原文件名';
comment on column data_product_draft.safe_level_file_name is '安全分级分类附件原文件名';
comment on column data_product_draft.evaluation_report_file_name is '数据质量及产品价值评估报告原文件名';
comment on column data_product_draft.compliance_self_check_manual_file_name is '合规自查手册附件原文件名';
comment on column data_product_draft.other_attachment_file_name is '其他附件原文件名';

-- data_product_experience  数据产品体验配置表
drop table if exists data_product_experience;
create table data_product_experience (
    experience_id                int8,
    prod_id                      int8,
    experience_limit             int4,
    charge_type                  varchar(20),
    experience_price             numeric(18,2),
    listing_time                 timestamp,
    experience_status            varchar(20),
    experience_count             int8,
    del_flag                     char(1),
    tenant_id                    varchar(40),
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp
);
comment on table data_product_experience is '数据产品体验配置表';
comment on column data_product_experience.experience_id is '体验配置主键ID。';
comment on column data_product_experience.prod_id is '数据产品主表ID，对应data_product.prod_id';
comment on column data_product_experience.experience_limit is '单个用户允许体验的次数。';
comment on column data_product_experience.charge_type is '收费类型：FREE免费，PAID收费。';
comment on column data_product_experience.experience_price is '单次体验价格，单位：元';
comment on column data_product_experience.listing_time is '体验产品上架时间。';
comment on column data_product_experience.experience_status is '体验产品状态：0未上架，1已上架；2审核中由待审记录动态计算，不落此字段';
comment on column data_product_experience.experience_count is '累计体验次数。';
comment on column data_product_experience.del_flag is '删除标志：0正常，1删除';
comment on column data_product_experience.tenant_id is '租户ID。';
comment on column data_product_experience.create_dept is '创建部门';
comment on column data_product_experience.create_by is '创建人';
comment on column data_product_experience.create_time is '创建时间';
comment on column data_product_experience.update_by is '更新人';
comment on column data_product_experience.update_time is '更新时间';

-- data_product_experience_approval  数据产品体验审核表
drop table if exists data_product_experience_approval;
create table data_product_experience_approval (
    record_id                    int8,
    approval_no                  varchar(64),
    prod_id                      int8,
    experience_id                int8,
    approval_type                varchar(20),
    approval_status              varchar(20),
    experience_limit             int4,
    charge_type                  varchar(10),
    experience_price             numeric(18,2),
    listing_time                 timestamp,
    operation_description        varchar(500),
    approval_by                  int8,
    approval_time                timestamp,
    approval_opinion             varchar(500),
    del_flag                     char(1),
    tenant_id                    varchar(20),
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp
);
comment on table data_product_experience_approval is '数据产品体验审核表';
comment on column data_product_experience_approval.record_id is '审批记录主键ID。';
comment on column data_product_experience_approval.approval_no is '审批单号。';
comment on column data_product_experience_approval.prod_id is '数据产品ID。';
comment on column data_product_experience_approval.experience_id is '体验配置ID。';
comment on column data_product_experience_approval.approval_type is '审批类型：ONLINE上架，UPDATE更新，OFFLINE下架。';
comment on column data_product_experience_approval.approval_status is '审核状态：waiting审核中、finish通过、back驳回、cancel撤回';
comment on column data_product_experience_approval.experience_limit is '体验次数快照。';
comment on column data_product_experience_approval.charge_type is '收费类型：FREE免费、PAID收费';
comment on column data_product_experience_approval.experience_price is '体验价格快照。';
comment on column data_product_experience_approval.listing_time is '本次申请的体验产品上架时间快照。';
comment on column data_product_experience_approval.operation_description is '上架说明、更新说明或下架说明';
comment on column data_product_experience_approval.approval_by is '审核人用户ID。';
comment on column data_product_experience_approval.approval_time is '审核完成时间。';
comment on column data_product_experience_approval.approval_opinion is '审核意见。';
comment on column data_product_experience_approval.del_flag is '删除标志。';
comment on column data_product_experience_approval.tenant_id is '租户ID。';
comment on column data_product_experience_approval.create_dept is '创建部门';
comment on column data_product_experience_approval.create_by is '创建人';
comment on column data_product_experience_approval.create_time is '创建时间';
comment on column data_product_experience_approval.update_by is '更新人';
comment on column data_product_experience_approval.update_time is '更新时间';

-- data_product_list_approve  数据产品审批流转记录
drop table if exists data_product_list_approve;
create table data_product_list_approve (
    record_id                    int8,
    prod_id                      int8,
    approval_by                  int8,
    approval_time                timestamp,
    approval_status              varchar,
    appoval_opinion              varchar,
    approval_type                varchar,
    approval_no                  varchar,
    instance_id                  int8,
    listing_node_name            varchar,
    listing_node_id              varchar,
    listing_node_location        varchar,
    connector_node_id            varchar,
    create_by                    int8,
    update_by                    int8,
    listing_oss_ids              varchar,
    pricing_way                  varchar,
    pricing_amount               numeric,
    available_times              int8,
    pricing_unit                 varchar,
    change_description           varchar,
    create_dept                  int8,
    create_time                  timestamp,
    update_time                  timestamp,
    primary key (record_id)
);
comment on table data_product_list_approve is '数据产品审批流转记录';
comment on column data_product_list_approve.record_id is '主键ID';
comment on column data_product_list_approve.prod_id is '审批单ID';
comment on column data_product_list_approve.approval_by is '处理人ID';
comment on column data_product_list_approve.approval_time is '处理时间';
comment on column data_product_list_approve.approval_status is '处理状态';
comment on column data_product_list_approve.appoval_opinion is '处理意见';
comment on column data_product_list_approve.approval_type is '审批类型';
comment on column data_product_list_approve.approval_no is '审批单号';
comment on column data_product_list_approve.instance_id is '审批实例id';
comment on column data_product_list_approve.listing_node_name is '上架业务节点名称';
comment on column data_product_list_approve.listing_node_id is '上架业务节点ID';
comment on column data_product_list_approve.listing_node_location is '上架业务节点位置。';
comment on column data_product_list_approve.connector_node_id is '本次上架申请选择的连接器节点ID，审批通过后写入产品主表 node_id。';
comment on column data_product_list_approve.create_by is '创建者';
comment on column data_product_list_approve.update_by is '更新者';
comment on column data_product_list_approve.listing_oss_ids is '上架附件id';
comment on column data_product_list_approve.pricing_way is '计量方式';
comment on column data_product_list_approve.pricing_amount is '价格';
comment on column data_product_list_approve.available_times is '本次上架或更新申请的可用次数快照';
comment on column data_product_list_approve.pricing_unit is '计量单位';
comment on column data_product_list_approve.change_description is '变更说明';
comment on column data_product_list_approve.create_dept is '创建部门';
comment on column data_product_list_approve.create_time is '创建时间';
comment on column data_product_list_approve.update_time is '更新时间';

-- data_product_others  数据产品附件及声明信息
drop table if exists data_product_others;
create table data_product_others (
    others_id                    int8,
    prod_id                      int8,
    commission                   varchar,
    data_sample                  varchar,
    compliance_and_legal_statement varchar,
    datasource_statement         varchar,
    safe_level                   varchar,
    evaluation_report            varchar,
    commission_filename          varchar,
    data_sample_filename         varchar,
    compliance_and_legal_statement_filename varchar,
    datasource_statement_filename varchar,
    safe_level_filename          varchar,
    evaluation_report_filename   varchar,
    create_time                  timestamp,
    update_time                  timestamp,
    commission_oss_id            int8,
    data_sample_oss_id           int8,
    compliance_and_legal_statement_oss_id int8,
    datasource_statement_oss_id  int8,
    safe_level_oss_id            int8,
    evaluation_report_oss_id     int8,
    other_attachment             text,
    product_img_oss_id           varchar,
    product_img                  varchar,
    product_img_name             varchar,
    image_introduction           text,
    image_introduction_oss_id    int8,
    image_introduction_name      varchar(255),
    primary key (others_id)
);
comment on table data_product_others is '数据产品附件及声明信息';
comment on column data_product_others.others_id is '主键。附件信息ID';
comment on column data_product_others.prod_id is '数据产品ID';
comment on column data_product_others.commission is '数据产权或授权材料';
comment on column data_product_others.data_sample is '数据样例';
comment on column data_product_others.compliance_and_legal_statement is '合法合规声明';
comment on column data_product_others.datasource_statement is '数据来源声明';
comment on column data_product_others.safe_level is '安全分级分类附件';
comment on column data_product_others.evaluation_report is '数据质量及产品价值评估报告';
comment on column data_product_others.commission_filename is '数据产权或授权材料文件名';
comment on column data_product_others.data_sample_filename is '数据样例文件名';
comment on column data_product_others.compliance_and_legal_statement_filename is '合法合规声明文件名';
comment on column data_product_others.datasource_statement_filename is '数据来源声明文件名';
comment on column data_product_others.safe_level_filename is '安全分级分类附件文件名';
comment on column data_product_others.evaluation_report_filename is '数据质量及产品价值评估报告文件名';
comment on column data_product_others.create_time is '创建时间';
comment on column data_product_others.update_time is '更新时间';
comment on column data_product_others.commission_oss_id is '数据产权或授权材料的文件编号';
comment on column data_product_others.data_sample_oss_id is '数据样例的文件编号';
comment on column data_product_others.compliance_and_legal_statement_oss_id is '合法合规声明的文件编号';
comment on column data_product_others.datasource_statement_oss_id is '数据来源声明的文件编号';
comment on column data_product_others.safe_level_oss_id is '安全分级分类附件的文件编号';
comment on column data_product_others.evaluation_report_oss_id is '数据质量及产品价值评估报告的文件编号';
comment on column data_product_others.other_attachment is '其它附件 OSS ID 原始字符串，迁移场景可包含多个 ID。';
comment on column data_product_others.product_img_oss_id is 'Evaluation report OSS ID, related to product_img_oss_id';
comment on column data_product_others.product_img is '产品图';
comment on column data_product_others.product_img_name is 'Evaluation report file name.';
comment on column data_product_others.image_introduction is '产品图片简介原始 Base64。';
comment on column data_product_others.image_introduction_oss_id is '产品图片简介 OSS ID。';
comment on column data_product_others.image_introduction_name is '产品图片简介文件名。';

-- data_product_others_record  数据产品附件及声明信息
drop table if exists data_product_others_record;
create table data_product_others_record (
    record_id                    int8,
    others_id                    int8,
    prod_id                      int8,
    commission                   varchar,
    data_sample                  varchar,
    compliance_and_legal_statement varchar,
    datasource_statement         varchar,
    safe_level                   varchar,
    evaluation_report            varchar,
    commission_filename          varchar,
    data_sample_filename         varchar,
    compliance_and_legal_statement_filename varchar,
    datasource_statement_filename varchar,
    safe_level_filename          varchar,
    evaluation_report_filename   varchar,
    create_time                  timestamp,
    update_time                  timestamp,
    commission_oss_id            int8,
    data_sample_oss_id           int8,
    compliance_and_legal_statement_oss_id int8,
    datasource_statement_oss_id  int8,
    safe_level_oss_id            int8,
    evaluation_report_oss_id     int8,
    product_img_oss_id           varchar,
    product_img                  varchar,
    product_img_name             varchar,
    image_introduction           text,
    image_introduction_oss_id    int8,
    image_introduction_name      varchar(255),
    primary key (record_id, prod_id)
);
comment on table data_product_others_record is '数据产品附件及声明信息';
comment on column data_product_others_record.record_id is '主键。登记记录ID';
comment on column data_product_others_record.others_id is '附件信息ID';
comment on column data_product_others_record.prod_id is '主键ID';
comment on column data_product_others_record.commission is '数据产权或授权材料';
comment on column data_product_others_record.data_sample is '数据样例';
comment on column data_product_others_record.compliance_and_legal_statement is '合法合规声明';
comment on column data_product_others_record.datasource_statement is '数据来源声明';
comment on column data_product_others_record.safe_level is '安全分级分类附件';
comment on column data_product_others_record.evaluation_report is '数据质量及产品价值评估报告';
comment on column data_product_others_record.commission_filename is '数据产权或授权材料文件名';
comment on column data_product_others_record.data_sample_filename is '数据样例文件名';
comment on column data_product_others_record.compliance_and_legal_statement_filename is '合法合规声明文件名';
comment on column data_product_others_record.datasource_statement_filename is '数据来源声明文件名';
comment on column data_product_others_record.safe_level_filename is '安全分级分类附件文件名';
comment on column data_product_others_record.evaluation_report_filename is '数据质量及产品价值评估报告文件名';
comment on column data_product_others_record.create_time is '创建时间';
comment on column data_product_others_record.update_time is '更新时间';
comment on column data_product_others_record.commission_oss_id is '数据产权或授权材料的文件编号';
comment on column data_product_others_record.data_sample_oss_id is '数据样例的文件编号';
comment on column data_product_others_record.compliance_and_legal_statement_oss_id is '合法合规声明的文件编号';
comment on column data_product_others_record.datasource_statement_oss_id is '数据来源声明的文件编号';
comment on column data_product_others_record.safe_level_oss_id is '安全分级分类附件的文件编号';
comment on column data_product_others_record.evaluation_report_oss_id is '数据质量及产品价值评估报告的文件编号';
comment on column data_product_others_record.product_img_oss_id is 'Evaluation report OSS ID, related to product_img_oss_id';
comment on column data_product_others_record.product_img is '产品图';
comment on column data_product_others_record.product_img_name is 'Evaluation report file name.';
comment on column data_product_others_record.image_introduction is '产品图片简介原始 Base64。';
comment on column data_product_others_record.image_introduction_oss_id is '产品图片简介 OSS ID。';
comment on column data_product_others_record.image_introduction_name is '产品图片简介文件名。';

-- data_product_register_approve  数据产品登记审批记录
drop table if exists data_product_register_approve;
create table data_product_register_approve (
    record_id                    int8,
    prod_id                      int8,
    prod_record_id               int8,
    approval_by                  int8,
    approval_time                timestamp,
    approval_status              varchar,
    appoval_opinion              varchar,
    approval_type                varchar,
    approval_no                  varchar,
    change_description           varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (record_id)
);
comment on table data_product_register_approve is '数据产品登记审批记录';
comment on column data_product_register_approve.record_id is '主键。登记记录ID';
comment on column data_product_register_approve.prod_id is '数据产品ID';
comment on column data_product_register_approve.prod_record_id is '产品登记记录ID';
comment on column data_product_register_approve.approval_by is '审批人';
comment on column data_product_register_approve.approval_time is '审批时间';
comment on column data_product_register_approve.approval_status is '审批状态';
comment on column data_product_register_approve.appoval_opinion is '审批意见';
comment on column data_product_register_approve.approval_type is '产品登记类型：0首次登记，1转让登记，2变更登记，3续期登记，4注销登记';
comment on column data_product_register_approve.approval_no is '审批编号';
comment on column data_product_register_approve.change_description is '变更说明';
comment on column data_product_register_approve.create_dept is '创建部门';
comment on column data_product_register_approve.create_by is '创建人';
comment on column data_product_register_approve.create_time is '创建时间';
comment on column data_product_register_approve.update_by is '更新人';
comment on column data_product_register_approve.update_time is '更新时间';

-- data_product_register_record  数据资源历史记录实体
drop table if exists data_product_register_record;
create table data_product_register_record (
    record_id                    int8,
    prod_id                      int8,
    prod_no                      varchar,
    cert_acct_id                 int8,
    node_id                      varchar,
    product_name                 varchar,
    product_type                 varchar,
    time_range_start             timestamp,
    time_range_end               timestamp,
    industry                     varchar,
    industry_id                  varchar,
    data_type                    varchar,
    product_region               varchar,
    personal_information         varchar,
    description                  varchar,
    text_introduction            text,
    delivery_method              varchar,
    limitations                  varchar,
    authorize                    int4,
    data_subject                 varchar,
    data_size                    float8,
    data_size_unit               varchar,
    update_frequency             int4,
    update_frequency_unit        varchar,
    others                       varchar,
    provider_name                varchar,
    provider_type                varchar,
    entity_information           varchar,
    identity_id                  varchar,
    provider_desc                varchar,
    operator_name                varchar,
    operator_telephone           varchar,
    operator_idcard              varchar,
    certificate_no               varchar,
    register_approval_status     varchar,
    publish_approval_status      varchar,
    is_publish                   varchar,
    publish_time                 timestamp,
    list_status                  varchar,
    list_time                    timestamp,
    pricing_way                  varchar,
    pricing_amount               numeric,
    pricing_unit                 varchar,
    publish_days                 int4,
    publish_begin_time           timestamp,
    publish_end_time             timestamp,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    del_flag                     varchar,
    flow_instance_id             int8,
    submit_time                  timestamp,
    register_type                varchar,
    register_source              varchar,
    change_description           varchar,
    approve_remark               varchar,
    business_code                varchar,
    listing_oss_ids              varchar,
    register_status              varchar(2),
    register_time                timestamp,
    change_time                  timestamp,
    product_label                varchar,
    primary key (record_id, prod_id)
);
comment on table data_product_register_record is '数据资源历史记录实体';
comment on column data_product_register_record.record_id is '主键。登记记录ID';
comment on column data_product_register_record.prod_id is '主键ID';
comment on column data_product_register_record.prod_no is '数据产品唯一标识码，';
comment on column data_product_register_record.cert_acct_id is '数据持有方组织 ID。';
comment on column data_product_register_record.node_id is '业务节点 ID。';
comment on column data_product_register_record.product_name is '数据产品名称。';
comment on column data_product_register_record.product_type is '产品类型：01-数据集、02-API产品、03-数据应用、04-数据报告、05-其他。';
comment on column data_product_register_record.time_range_start is '数据覆盖开始时间，由 timeRange 拆分得到。';
comment on column data_product_register_record.time_range_end is '数据覆盖结束时间，由 timeRange 拆分得到。';
comment on column data_product_register_record.industry is '行业分类门类代码。';
comment on column data_product_register_record.industry_id is '行业分类 ID。';
comment on column data_product_register_record.data_type is '数据类型。';
comment on column data_product_register_record.product_region is '产品地域分类。';
comment on column data_product_register_record.personal_information is '是否涉及个人信息：0-否、1-是。';
comment on column data_product_register_record.description is '数据产品详细描述。';
comment on column data_product_register_record.text_introduction is '产品文字简介。';
comment on column data_product_register_record.delivery_method is '交付方式：01-文件传输、02-数据流传输、03-API传输。';
comment on column data_product_register_record.limitations is '使用限制说明。';
comment on column data_product_register_record.authorize is '是否授权使用：0-否、1-是。';
comment on column data_product_register_record.data_subject is '数据主体：01-个人信息、02-企业数据、03-公共数据。';
comment on column data_product_register_record.data_size is '数据规模。';
comment on column data_product_register_record.data_size_unit is '数据规模单位：1-MB、2-GB、3-TB 等。';
comment on column data_product_register_record.update_frequency is '更新频率数值。';
comment on column data_product_register_record.update_frequency_unit is '更新频率单位：1-次/天、2-次/周、3-次/月、4-次/季度、5-次/年、6-其他。';
comment on column data_product_register_record.others is '其他扩展信息。';
comment on column data_product_register_record.provider_name is '数据产品提供方名称。';
comment on column data_product_register_record.provider_type is '提供方主体类型：01-自然人、02-法人、03-非法人组织。';
comment on column data_product_register_record.entity_information is '主体信息 JSON 字符串。';
comment on column data_product_register_record.identity_id is '提供方身份标识。';
comment on column data_product_register_record.provider_desc is '提供方简介。';
comment on column data_product_register_record.operator_name is '法人经办人姓名。';
comment on column data_product_register_record.operator_telephone is '法人经办人电话。';
comment on column data_product_register_record.operator_idcard is '法人经办人身份证号。';
comment on column data_product_register_record.certificate_no is '产品证书编号。';
comment on column data_product_register_record.register_approval_status is '登记审批状态，0 表示待审核。';
comment on column data_product_register_record.publish_approval_status is '公示审批状态。';
comment on column data_product_register_record.is_publish is '是否公示。';
comment on column data_product_register_record.publish_time is '产品发布时间。';
comment on column data_product_register_record.list_status is '上架状态。';
comment on column data_product_register_record.list_time is '上架时间。';
comment on column data_product_register_record.pricing_way is '计价方式。';
comment on column data_product_register_record.pricing_amount is '计价金额。';
comment on column data_product_register_record.pricing_unit is '计价单位。';
comment on column data_product_register_record.publish_days is '公示天数。';
comment on column data_product_register_record.publish_begin_time is '公示开始时间。';
comment on column data_product_register_record.publish_end_time is '公示结束时间。';
comment on column data_product_register_record.create_by is '创建者 ID。';
comment on column data_product_register_record.create_time is '创建时间。';
comment on column data_product_register_record.update_by is '更新者 ID。';
comment on column data_product_register_record.update_time is '更新时间。';
comment on column data_product_register_record.del_flag is '删除标志：0-未删除、1-已删除。';
comment on column data_product_register_record.flow_instance_id is '工作流实例 ID（对接 workflow 时使用）。';
comment on column data_product_register_record.submit_time is '提交时间（对接 workflow 时使用）。';
comment on column data_product_register_record.register_type is '登记类型：0 首次登记，1 转让登记，2 变更登记，3 续期登记，4 注销登记。';
comment on column data_product_register_record.register_source is '注册来源：1 连接器，2 业务节点。';
comment on column data_product_register_record.change_description is '变更说明';
comment on column data_product_register_record.approve_remark is '审核意见/驳回原因';
comment on column data_product_register_record.business_code is '审批编号，审批编号/业务流程编码（workflow监控查看用）';
comment on column data_product_register_record.listing_oss_ids is '上架附件ids';
comment on column data_product_register_record.register_status is '登记状态：0未登记/审批中 ，1 已登记（审核通过），2 已注销(撤回-驳回)';
comment on column data_product_register_record.register_time is '登记时间';
comment on column data_product_register_record.change_time is '变更时间';
comment on column data_product_register_record.product_label is '产品标签。';

-- data_product_resource  数据产品与数据资源关联
drop table if exists data_product_resource;
create table data_product_resource (
    prod_resource_id             int8,
    prod_id                      int8,
    resource_no                  varchar,
    resource_id                  int8,
    primary key (prod_resource_id)
);
comment on table data_product_resource is '数据产品与数据资源关联';
comment on column data_product_resource.prod_resource_id is '主键';
comment on column data_product_resource.prod_id is '数据产品ID';
comment on column data_product_resource.resource_no is '数据资源编号';
comment on column data_product_resource.resource_id is '数据资源ID';

-- data_product_certificate  数据产品证书同步表
drop table if exists data_product_certificate;
create table data_product_certificate (
    certificate_id               int8,
    certificate_no               varchar(200),
    product_name                 varchar(500),
    provider_name                varchar(500),
    expire_date                  timestamp,
    prod_id                      int8,
    credit_code                  varchar(100),
    product_type_name            varchar(200),
    data_subject                 varchar(1000),
    update_freq                  varchar(100),
    data_scale                   varchar(100),
    file_oss_id                  varchar(1000),
    certificate_status           char(1),
    cancel_by                    int8,
    cancel_time                  timestamp,
    cancel_reason                varchar(1000),
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    del_flag                     char(1),
    certificate_file_name        varchar(500),
    primary key (certificate_id)
);
comment on table data_product_certificate is '数据产品证书同步表';
comment on column data_product_certificate.certificate_id is '主键。证书ID';
comment on column data_product_certificate.certificate_no is '证书编号';
comment on column data_product_certificate.product_name is '数据产品名称';
comment on column data_product_certificate.provider_name is '数据持有方名称';
comment on column data_product_certificate.expire_date is '证书到期时间';
comment on column data_product_certificate.prod_id is '产品ID';
comment on column data_product_certificate.credit_code is '统一社会信用代码';
comment on column data_product_certificate.product_type_name is '产品类型名称';
comment on column data_product_certificate.data_subject is '数据主体';
comment on column data_product_certificate.update_freq is '更新频率';
comment on column data_product_certificate.data_scale is '数据规模';
comment on column data_product_certificate.file_oss_id is '// * 证书哈希值 // */ // private String certHash; /** 证书文件路径';
comment on column data_product_certificate.certificate_status is '证书状态：1-有效 2-过期 3-注销';
comment on column data_product_certificate.cancel_by is '注销操作人ID';
comment on column data_product_certificate.cancel_time is '注销时间';
comment on column data_product_certificate.cancel_reason is '注销原因';
comment on column data_product_certificate.create_by is '创建人ID';
comment on column data_product_certificate.create_time is '创建时间（颁证时间）';
comment on column data_product_certificate.update_by is '// * 数据资源证书编号 // */ // private String dataResourceCertificateNo; /** 更新者';
comment on column data_product_certificate.update_time is '更新时间';
comment on column data_product_certificate.del_flag is '删除标志：0-未删除 1-已删除';
comment on column data_product_certificate.certificate_file_name is '证书文件名称';

-- data_product_publicity  数据产品公示表
drop table if exists data_product_publicity;
create table data_product_publicity (
    publicity_id                 int8,
    prod_id                      int8,
    status                       varchar(20),
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    tenant_id                    varchar(40),
    publicity_no                 varchar(100),
    record_id                    int8,
    asset_no                     varchar(100),
    asset_name                   varchar(500),
    holder_name                  varchar(500),
    asset_abstract               varchar(2000),
    industry                     varchar(100),
    data_source                  varchar(50),
    publicity_start_at           timestamp,
    publicity_end_at             timestamp,
    pause_started_at             timestamp,
    total_paused_seconds         int8,
    publicity_days               int8,
    publish_at                   timestamp,
    invalid_reason               varchar(500),
    invalid_time                 timestamp,
    invalid_by                   int8,
    certificate_no               varchar(200),
    certificate_status           varchar(20),
    certificate_issue_time       timestamp,
    certificate_expire_time      timestamp,
    del_flag                     char(1),
    primary key (publicity_id)
);
comment on table data_product_publicity is '数据产品公示表';
comment on column data_product_publicity.publicity_id is '主键。公示ID';
comment on column data_product_publicity.prod_id is '数据产品ID';
comment on column data_product_publicity.status is '公示状态：0公示中、1异议处理中、2已作废、3已公示、4已颁证';
comment on column data_product_publicity.create_dept is '创建部门ID';
comment on column data_product_publicity.create_by is '创建人ID';
comment on column data_product_publicity.create_time is '创建时间';
comment on column data_product_publicity.update_by is '更新人ID';
comment on column data_product_publicity.update_time is '更新时间';
comment on column data_product_publicity.tenant_id is '租户ID';
comment on column data_product_publicity.publicity_no is '公示编号';
comment on column data_product_publicity.record_id is '登记记录ID';
comment on column data_product_publicity.asset_no is '产品编码';
comment on column data_product_publicity.asset_name is '产品名称';
comment on column data_product_publicity.holder_name is '数据持有方名称';
comment on column data_product_publicity.asset_abstract is '产品摘要';
comment on column data_product_publicity.industry is '行业分类';
comment on column data_product_publicity.data_source is '数据来源';
comment on column data_product_publicity.publicity_start_at is '公示开始时间';
comment on column data_product_publicity.publicity_end_at is '公示结束时间';
comment on column data_product_publicity.pause_started_at is '暂停开始时间';
comment on column data_product_publicity.total_paused_seconds is '累计暂停秒数';
comment on column data_product_publicity.publicity_days is '公示天数';
comment on column data_product_publicity.publish_at is '发布时间';
comment on column data_product_publicity.invalid_reason is '作废原因';
comment on column data_product_publicity.invalid_time is '作废时间';
comment on column data_product_publicity.invalid_by is '作废人ID';
comment on column data_product_publicity.certificate_no is '证书编号';
comment on column data_product_publicity.certificate_status is '证书状态';
comment on column data_product_publicity.certificate_issue_time is '证书颁发时间';
comment on column data_product_publicity.certificate_expire_time is '证书到期时间';
comment on column data_product_publicity.del_flag is '删除标志：0未删除、1已删除';

-- data_product_publicity_objection  数据产品公示异议表
drop table if exists data_product_publicity_objection;
create table data_product_publicity_objection (
    objection_id                 int8,
    publicity_id                 int8,
    objector_user_id             int8,
    objector_name                varchar(200),
    contact_phone                varchar(50),
    objection_content            varchar(2000),
    evidence_oss_ids             varchar(1000),
    handle_status                varchar(20),
    handle_opinion               varchar(2000),
    submit_time                  timestamp,
    handle_time                  timestamp,
    handle_by                    int8,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    del_flag                     char(1),
    tenant_id                    varchar(40),
    primary key (objection_id)
);
comment on table data_product_publicity_objection is '数据产品公示异议表';
comment on column data_product_publicity_objection.objection_id is '主键。异议ID';
comment on column data_product_publicity_objection.publicity_id is '公示ID';
comment on column data_product_publicity_objection.objector_user_id is '异议人用户ID';
comment on column data_product_publicity_objection.objector_name is '异议人名称';
comment on column data_product_publicity_objection.contact_phone is '联系电话';
comment on column data_product_publicity_objection.objection_content is '异议内容';
comment on column data_product_publicity_objection.evidence_oss_ids is '证据文件OSS ID';
comment on column data_product_publicity_objection.handle_status is '处理状态：SUBMITTED待处理、VALID有效、INVALID无效、WITHDRAWN已撤回';
comment on column data_product_publicity_objection.handle_opinion is '处理意见';
comment on column data_product_publicity_objection.submit_time is '提交时间';
comment on column data_product_publicity_objection.handle_time is '处理时间';
comment on column data_product_publicity_objection.handle_by is '处理人ID';
comment on column data_product_publicity_objection.create_dept is '创建部门ID';
comment on column data_product_publicity_objection.create_by is '创建人ID';
comment on column data_product_publicity_objection.create_time is '创建时间';
comment on column data_product_publicity_objection.update_by is '更新人ID';
comment on column data_product_publicity_objection.update_time is '更新时间';
comment on column data_product_publicity_objection.del_flag is '删除标志：0未删除、1已删除';
comment on column data_product_publicity_objection.tenant_id is '租户ID';

-- data_resource_certificate  数据资源证书同步表
drop table if exists data_resource_certificate;
create table data_resource_certificate (
    certificate_id               int8,
    certificate_no               varchar(200),
    resource_id                  int8,
    publicity_id                 int8,
    issue_time                   timestamp,
    expire_time                  timestamp,
    certificate_status           varchar(20),
    certificate_oss_id           int8,
    certificate_hash             varchar(200),
    issuer_name                  varchar(500),
    cancel_by                    int8,
    cancel_time                  timestamp,
    cancel_reason                varchar(1000),
    del_flag                     char(1),
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    tenant_id                    varchar(40),
    primary key (certificate_id)
);
comment on table data_resource_certificate is '数据资源证书同步表';
comment on column data_resource_certificate.certificate_id is '主键。证书ID';
comment on column data_resource_certificate.certificate_no is '证书编号';
comment on column data_resource_certificate.resource_id is '资源ID';
comment on column data_resource_certificate.publicity_id is '公示ID';
comment on column data_resource_certificate.issue_time is '证书颁发时间';
comment on column data_resource_certificate.expire_time is '证书到期时间';
comment on column data_resource_certificate.certificate_status is '证书状态';
comment on column data_resource_certificate.certificate_oss_id is '证书文件OSS ID';
comment on column data_resource_certificate.certificate_hash is '证书哈希';
comment on column data_resource_certificate.issuer_name is '颁发机构名称';
comment on column data_resource_certificate.cancel_by is '注销人ID';
comment on column data_resource_certificate.cancel_time is '注销时间';
comment on column data_resource_certificate.cancel_reason is '注销原因';
comment on column data_resource_certificate.del_flag is '删除标志：0未删除、1已删除';
comment on column data_resource_certificate.create_dept is '创建部门ID';
comment on column data_resource_certificate.create_by is '创建人ID';
comment on column data_resource_certificate.create_time is '创建时间';
comment on column data_resource_certificate.update_by is '更新人ID';
comment on column data_resource_certificate.update_time is '更新时间';
comment on column data_resource_certificate.tenant_id is '租户ID';

-- data_resource_publicity  数据资源公示表
drop table if exists data_resource_publicity;
create table data_resource_publicity (
    publicity_id                 int8,
    publicity_no                 varchar(100),
    publicity_type               varchar(20),
    resource_id                  int8,
    acct_cert_id                 int8,
    record_id                    int8,
    asset_no                     varchar(100),
    asset_name                   varchar(500),
    holder_name                  varchar(500),
    asset_abstract               varchar(2000),
    industry                     varchar(100),
    data_source                  varchar(50),
    publicity_start_at           timestamp,
    publicity_end_at             timestamp,
    pause_started_at             timestamp,
    total_paused_seconds         int8,
    publicity_days               int8,
    publish_at                   timestamp,
    status                       varchar(20),
    unhandled_count              int8,
    objection_count              int8,
    allow_early_end              int8,
    certificate_no               varchar(200),
    certificate_status           varchar(20),
    certificate_issue_time       timestamp,
    certificate_expire_time      timestamp,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    del_flag                     char(1),
    tenant_id                    varchar(40),
    primary key (publicity_id)
);
comment on table data_resource_publicity is '数据资源公示表';
comment on column data_resource_publicity.publicity_id is '主键。公示ID';
comment on column data_resource_publicity.publicity_no is '公示编号';
comment on column data_resource_publicity.publicity_type is '公示类型';
comment on column data_resource_publicity.resource_id is '数据资源ID';
comment on column data_resource_publicity.acct_cert_id is '账户认证ID';
comment on column data_resource_publicity.record_id is '登记记录ID';
comment on column data_resource_publicity.asset_no is '资源编码';
comment on column data_resource_publicity.asset_name is '资源名称';
comment on column data_resource_publicity.holder_name is '数据持有方名称';
comment on column data_resource_publicity.asset_abstract is '资源摘要';
comment on column data_resource_publicity.industry is '行业分类';
comment on column data_resource_publicity.data_source is '数据来源';
comment on column data_resource_publicity.publicity_start_at is '公示开始时间';
comment on column data_resource_publicity.publicity_end_at is '公示结束时间';
comment on column data_resource_publicity.pause_started_at is '暂停开始时间';
comment on column data_resource_publicity.total_paused_seconds is '累计暂停秒数';
comment on column data_resource_publicity.publicity_days is '公示天数';
comment on column data_resource_publicity.publish_at is '发布时间';
comment on column data_resource_publicity.status is '公示状态：0公示中、1异议处理中、2已作废、3已公示、4已颁证';
comment on column data_resource_publicity.unhandled_count is '未处理异议数';
comment on column data_resource_publicity.objection_count is '异议总数';
comment on column data_resource_publicity.allow_early_end is '是否允许提前结束';
comment on column data_resource_publicity.certificate_no is '证书编号';
comment on column data_resource_publicity.certificate_status is '证书状态';
comment on column data_resource_publicity.certificate_issue_time is '证书颁发时间';
comment on column data_resource_publicity.certificate_expire_time is '证书到期时间';
comment on column data_resource_publicity.create_dept is '创建部门ID';
comment on column data_resource_publicity.create_by is '创建人ID';
comment on column data_resource_publicity.create_time is '创建时间';
comment on column data_resource_publicity.update_by is '更新人ID';
comment on column data_resource_publicity.update_time is '更新时间';
comment on column data_resource_publicity.del_flag is '删除标志：0未删除、1已删除';
comment on column data_resource_publicity.tenant_id is '租户ID';

-- data_resource_publicity_objection  数据资源公示异议表
drop table if exists data_resource_publicity_objection;
create table data_resource_publicity_objection (
    objection_id                 int8,
    publicity_id                 int8,
    objector_user_id             int8,
    objector_name                varchar(200),
    contact_phone                varchar(50),
    objection_content            varchar(2000),
    evidence_oss_ids             varchar(1000),
    handle_status                varchar(20),
    handle_opinion               varchar(2000),
    handle_time                  timestamp,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    del_flag                     char(1),
    tenant_id                    varchar(40),
    primary key (objection_id)
);
comment on table data_resource_publicity_objection is '数据资源公示异议表';
comment on column data_resource_publicity_objection.objection_id is '主键。异议ID';
comment on column data_resource_publicity_objection.publicity_id is '公示ID';
comment on column data_resource_publicity_objection.objector_user_id is '异议人用户ID';
comment on column data_resource_publicity_objection.objector_name is '异议人名称';
comment on column data_resource_publicity_objection.contact_phone is '联系电话';
comment on column data_resource_publicity_objection.objection_content is '异议内容';
comment on column data_resource_publicity_objection.evidence_oss_ids is '证据文件OSS ID';
comment on column data_resource_publicity_objection.handle_status is '处理状态：0待处理、1有效、2无效、3已撤回';
comment on column data_resource_publicity_objection.handle_opinion is '处理意见';
comment on column data_resource_publicity_objection.handle_time is '处理时间';
comment on column data_resource_publicity_objection.create_dept is '创建部门ID';
comment on column data_resource_publicity_objection.create_by is '创建人ID';
comment on column data_resource_publicity_objection.create_time is '创建时间';
comment on column data_resource_publicity_objection.update_by is '更新人ID';
comment on column data_resource_publicity_objection.update_time is '更新时间';
comment on column data_resource_publicity_objection.del_flag is '删除标志：0未删除、1已删除';
comment on column data_resource_publicity_objection.tenant_id is '租户ID';

-- data_property  数据资产信息表
drop table if exists data_property;
create table data_property (
    property_id                  int8,
    old_property_id              int8,
    property_no                  varchar,
    version                      int8,
    data_name                    varchar,
    industry_code                varchar,
    data_source                  varchar,
    update_frequency             varchar,
    data_volume                  int4,
    data_volume_unit             varchar,
    registration_type            varchar,
    data_format                  varchar,
    power_text                   varchar,
    data_text                    varchar,
    geographical_scope           varchar,
    limit_scope                  varchar,
    oss_id                       varchar,
    start_time                   timestamp,
    end_time                     timestamp,
    property_status              varchar,
    remark                       varchar,
    renew_time                   timestamp,
    del_flag                     varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (property_id)
);
comment on table data_property is '数据资产信息表';
comment on column data_property.property_id is '主键ID';
comment on column data_property.old_property_id is '原产权ID（变更/转让/续期/注销前的 data_property 主键ID，首次登记为 null）';
comment on column data_property.property_no is '申请编号';
comment on column data_property.version is '业务版本号（乐观锁，首次新增由 MP 自动设为0，每次 updateById 自动 +1）';
comment on column data_property.data_name is '数据名称';
comment on column data_property.industry_code is '所属行业编码,参考 industry_category 表';
comment on column data_property.data_source is '数据来源,0:采集生成,1:通过自动化,2:协议取得,3:衍生创造';
comment on column data_property.update_frequency is '更新频率,0:按天更新,1:按周更新,2:按月更新,3:按年更新,4:按需更新,5:实时更新,6:其他';
comment on column data_property.data_volume is '数据量';
comment on column data_property.data_volume_unit is '数据量单位 MG GB TB';
comment on column data_property.registration_type is '登记类型,0:首次登记,1:转让登记,2:变更登记,3:续期登记,4:注销登记';
comment on column data_property.data_format is '数据形态';
comment on column data_property.power_text is '权力配置说明';
comment on column data_property.data_text is '数据概述';
comment on column data_property.geographical_scope is '地域范围';
comment on column data_property.limit_scope is '限制范围';
comment on column data_property.oss_id is '证明文件 ossId';
comment on column data_property.start_time is '时域范围-开始时间';
comment on column data_property.end_time is '时域范围-结束时间';
comment on column data_property.property_status is '状态,0:待审批,1:公示中,2:异议处理中,3:已撤回,4:已注销,5:已颁证, 6:已驳回,7:已过期,8:已作废,9:待受让方处理';
comment on column data_property.remark is '续期/注销事由（续期登记或注销登记时填写）、转让时表示补充约定说明';
comment on column data_property.renew_time is '申请续期时间';
comment on column data_property.del_flag is '逻辑删除：0正常，1已删除';
comment on column data_property.create_dept is '创建部门';
comment on column data_property.create_by is '创建人';
comment on column data_property.create_time is '创建时间';
comment on column data_property.update_by is '更新人';
comment on column data_property.update_time is '更新时间';

-- data_property_banner  Banner管理
drop table if exists data_property_banner;
create table data_property_banner (
    banner_id                    int8,
    bannert_title                varchar,
    oss_id                       varchar,
    jump_link                    varchar,
    sort                         int4,
    status                       varchar,
    del_flag                     varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (banner_id)
);
comment on table data_property_banner is 'Banner管理';
comment on column data_property_banner.banner_id is '主键ID';
comment on column data_property_banner.bannert_title is '标题（页面必填）';
comment on column data_property_banner.oss_id is '文件地址 ossId';
comment on column data_property_banner.jump_link is '跳转链接，为空则不跳转';
comment on column data_property_banner.sort is '排序序号，升序展示';
comment on column data_property_banner.status is '启用状态：1开启，0关闭（页面开关）';
comment on column data_property_banner.del_flag is '逻辑删除：0正常，1已删除';
comment on column data_property_banner.create_dept is '创建部门';
comment on column data_property_banner.create_by is '创建人';
comment on column data_property_banner.create_time is '创建时间';
comment on column data_property_banner.update_by is '更新人';
comment on column data_property_banner.update_time is '更新时间';

-- data_property_certificate  证书表
drop table if exists data_property_certificate;
create table data_property_certificate (
    certificate_id               int8,
    certificate_no               varchar,
    property_id                  int8,
    version                      int8,
    cert_start_time              timestamp,
    cert_end_time                timestamp,
    long_term_flag               varchar,
    certificate_status           varchar,
    registration_type            varchar,
    property_trans_id            int8,
    credit_code                  varchar,
    chain_hash                   varchar,
    del_flag                     varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (certificate_id)
);
comment on table data_property_certificate is '证书表';
comment on column data_property_certificate.certificate_id is '主键。证书id';
comment on column data_property_certificate.certificate_no is '证书编号';
comment on column data_property_certificate.property_id is '产权id';
comment on column data_property_certificate.version is '业务版本号（乐观锁，首次新增由 MP 自动设为0，每次 updateById 自动 +1）';
comment on column data_property_certificate.cert_start_time is '证书开始时间';
comment on column data_property_certificate.cert_end_time is '证书过期时间';
comment on column data_property_certificate.long_term_flag is '长期有效标识,0:短期,1:长期';
comment on column data_property_certificate.certificate_status is '状态,0:有效,1:已过期,2:已注销';
comment on column data_property_certificate.registration_type is '登记类型（冗余字段，来自 data_property.registration_type）';
comment on column data_property_certificate.property_trans_id is '转让记录ID，关联 data_property_trans.trans_property_id';
comment on column data_property_certificate.credit_code is '企业统一社会信用代码';
comment on column data_property_certificate.chain_hash is '上链哈希（基础支撑平台蚂蚁链存证返回）';
comment on column data_property_certificate.del_flag is '逻辑删除：0正常，1已删除';
comment on column data_property_certificate.create_dept is '创建部门';
comment on column data_property_certificate.create_by is '创建人';
comment on column data_property_certificate.create_time is '创建时间';
comment on column data_property_certificate.update_by is '更新人';
comment on column data_property_certificate.update_time is '更新时间';

-- data_property_help_center  帮助中心文档
drop table if exists data_property_help_center;
create table data_property_help_center (
    center_id                    int8,
    center_title                 varchar,
    oss_id                       varchar,
    sort                         int4,
    status                       varchar,
    del_flag                     varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (center_id)
);
comment on table data_property_help_center is '帮助中心文档';
comment on column data_property_help_center.center_id is '主键ID';
comment on column data_property_help_center.center_title is '文档标题（页面必填）';
comment on column data_property_help_center.oss_id is '文件地址 ossId';
comment on column data_property_help_center.sort is '排序序号，升序展示';
comment on column data_property_help_center.status is '启用状态：1开启，0关闭（页面开关）';
comment on column data_property_help_center.del_flag is '逻辑删除：0正常，1已删除';
comment on column data_property_help_center.create_dept is '创建部门';
comment on column data_property_help_center.create_by is '创建人';
comment on column data_property_help_center.create_time is '创建时间';
comment on column data_property_help_center.update_by is '更新人';
comment on column data_property_help_center.update_time is '更新时间';

-- data_property_instance  数据产权登记审批表
drop table if exists data_property_instance;
create table data_property_instance (
    instance_id                  int8,
    property_id                  int8,
    instance_status              varchar,
    registration_type            varchar,
    version                      int8,
    message                      varchar,
    del_flag                     varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp
);
comment on table data_property_instance is '数据产权登记审批表';
comment on column data_property_instance.instance_id is '审批流程实例id（即主键）';
comment on column data_property_instance.property_id is '产权id';
comment on column data_property_instance.instance_status is '审批状态,0:待审批,1:审批通过,2:审批驳回,3:已撤回';
comment on column data_property_instance.registration_type is '登记类型,0:首次登记,1:转让登记,2:变更登记,3:续期登记,4:注销登记';
comment on column data_property_instance.version is '业务版本号（乐观锁，首次新增由 MP 自动设为0，每次 updateById 自动 +1）';
comment on column data_property_instance.message is '审批意见';
comment on column data_property_instance.del_flag is '逻辑删除：0正常，1已删除';
comment on column data_property_instance.create_dept is '创建部门';
comment on column data_property_instance.create_by is '创建人';
comment on column data_property_instance.create_time is '创建时间';
comment on column data_property_instance.update_by is '更新人';
comment on column data_property_instance.update_time is '更新时间';

-- data_property_objection  数据产权异议表
drop table if exists data_property_objection;
create table data_property_objection (
    objection_id                 int8,
    publicity_id                 int8,
    property_id                  int8,
    version                      int8,
    oss_id                       varchar,
    objection_text               varchar,
    objection_name               varchar,
    objection_phone              varchar,
    objection_status             varchar,
    registration_type            varchar,
    handle_text                  varchar,
    del_flag                     varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp
);
comment on table data_property_objection is '数据产权异议表';
comment on column data_property_objection.objection_id is '异议id(主键)';
comment on column data_property_objection.publicity_id is '公示ID，data_property_publicity 表';
comment on column data_property_objection.property_id is '产权ID，data_property 表';
comment on column data_property_objection.version is '业务版本号（乐观锁，首次新增由 MP 自动设为0，每次 updateById 自动 +1）';
comment on column data_property_objection.oss_id is '证明文件 ossId';
comment on column data_property_objection.objection_text is '异议说明';
comment on column data_property_objection.objection_name is '异议人姓名';
comment on column data_property_objection.objection_phone is '异议人联系电话';
comment on column data_property_objection.objection_status is '异议状态,0:待处理,1:已审定(无效),2:已审定(有效)';
comment on column data_property_objection.registration_type is '登记类型,0:首次登记,1:转让登记,2:变更登记,3:续期登记,4:注销登记';
comment on column data_property_objection.handle_text is '审定说明';
comment on column data_property_objection.del_flag is '逻辑删除：0正常，1已删除';
comment on column data_property_objection.create_dept is '创建部门';
comment on column data_property_objection.create_by is '创建人';
comment on column data_property_objection.create_time is '创建时间';
comment on column data_property_objection.update_by is '更新人';
comment on column data_property_objection.update_time is '更新时间';

-- data_property_oss_config  OSS 文件配置表
drop table if exists data_property_oss_config;
create table data_property_oss_config (
    data_pro_oss_id              int8,
    file_type                    varchar,
    business_type                varchar,
    max_file_size                int8,
    del_flag                     varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (data_pro_oss_id)
);
comment on table data_property_oss_config is 'OSS 文件配置表';
comment on column data_property_oss_config.data_pro_oss_id is '主键ID';
comment on column data_property_oss_config.file_type is '文件类型：多个类型用英文逗号隔开（如 png,jpg,pdf）';
comment on column data_property_oss_config.business_type is '业务类型';
comment on column data_property_oss_config.max_file_size is '文件最大值（KB）';
comment on column data_property_oss_config.del_flag is '逻辑删除：0正常，1已删除';
comment on column data_property_oss_config.create_dept is '创建部门';
comment on column data_property_oss_config.create_by is '创建人';
comment on column data_property_oss_config.create_time is '创建时间';
comment on column data_property_oss_config.update_by is '更新人';
comment on column data_property_oss_config.update_time is '更新时间';

-- data_property_partner  合作伙伴管理
drop table if exists data_property_partner;
create table data_property_partner (
    parter_id                    int8,
    parter_title                 varchar,
    oss_id                       varchar,
    jump_link                    varchar,
    sort                         int4,
    status                       varchar,
    del_flag                     varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (parter_id)
);
comment on table data_property_partner is '合作伙伴管理';
comment on column data_property_partner.parter_id is '主键ID';
comment on column data_property_partner.parter_title is '标题（页面必填）';
comment on column data_property_partner.oss_id is '文件地址 ossId';
comment on column data_property_partner.jump_link is '跳转链接，为空则不跳转';
comment on column data_property_partner.sort is '排序序号，升序展示';
comment on column data_property_partner.status is '启用状态：1开启，0关闭（页面开关）';
comment on column data_property_partner.del_flag is '逻辑删除：0正常，1已删除';
comment on column data_property_partner.create_dept is '创建部门';
comment on column data_property_partner.create_by is '创建人';
comment on column data_property_partner.create_time is '创建时间';
comment on column data_property_partner.update_by is '更新人';
comment on column data_property_partner.update_time is '更新时间';

-- data_property_publicity  数据资产公示表
drop table if exists data_property_publicity;
create table data_property_publicity (
    publicity_id                 int8,
    property_id                  int8,
    registration_type            varchar,
    publicity_status             varchar,
    version                      int8,
    start_time                   timestamp,
    end_time                     timestamp,
    publicity_days               int4,
    del_flag                     varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp
);
comment on table data_property_publicity is '数据资产公示表';
comment on column data_property_publicity.publicity_id is '公示主键ID';
comment on column data_property_publicity.property_id is '数据资产主键ID';
comment on column data_property_publicity.registration_type is '登记类型,0:首次登记,1:转让登记,2:变更登记,3:续期登记,4:注销登记';
comment on column data_property_publicity.publicity_status is '公示状态：0-公示中，1-异议处理中，2-公示结束，3-公示撤销';
comment on column data_property_publicity.version is '业务版本号（乐观锁，首次新增由 MP 自动设为0，每次 updateById 自动 +1）';
comment on column data_property_publicity.start_time is '公示开始时间';
comment on column data_property_publicity.end_time is '公示结束时间';
comment on column data_property_publicity.publicity_days is '公示天数';
comment on column data_property_publicity.del_flag is '逻辑删除：0正常，1已删除';
comment on column data_property_publicity.create_dept is '创建部门';
comment on column data_property_publicity.create_by is '创建人';
comment on column data_property_publicity.create_time is '创建时间';
comment on column data_property_publicity.update_by is '更新人';
comment on column data_property_publicity.update_time is '更新时间';

-- data_property_trans  数据资产转让记录表
drop table if exists data_property_trans;
create table data_property_trans (
    property_trans_id            int8,
    old_property_trans_id        int8,
    applicant_name               varchar,
    applicant_type               varchar,
    applicant_cert_no            varchar,
    applicant_contact_name       varchar,
    applicant_phone              varchar,
    applicant_address            varchar,
    transfer_scope_of_data       varchar,
    transfer_geographical_scope  varchar,
    property_id                  int8,
    remark                       varchar,
    type_info                    varchar,
    credit_code                  varchar,
    oss_id                       varchar,
    other_oss_id                 varchar,
    version                      int8,
    del_flag                     varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (property_trans_id)
);
comment on table data_property_trans is '数据资产转让记录表';
comment on column data_property_trans.property_trans_id is '主键。转让记录id';
comment on column data_property_trans.old_property_trans_id is '上一次转让记录id';
comment on column data_property_trans.applicant_name is '第三方申请人名称';
comment on column data_property_trans.applicant_type is '第三方申请人类型';
comment on column data_property_trans.applicant_cert_no is '第三方申请人证件号码';
comment on column data_property_trans.applicant_contact_name is '第三方申请联系人';
comment on column data_property_trans.applicant_phone is '第三方申请联系电话';
comment on column data_property_trans.applicant_address is '第三方申请联系地址';
comment on column data_property_trans.transfer_scope_of_data is '转让数据范围';
comment on column data_property_trans.transfer_geographical_scope is '转让权利行使范围';
comment on column data_property_trans.property_id is '产权id';
comment on column data_property_trans.remark is '持有权，0:否，1:是 / private String ownership = "0"; /** 使用权，0:否，1:是 / private String usageRights = "0"; /** 经营权，0:否，1:是 / private String managementRights = "0"; /** 补充约定说明';
comment on column data_property_trans.type_info is '权利类型变更记录';
comment on column data_property_trans.credit_code is '企业统一社会信用代码';
comment on column data_property_trans.oss_id is '上传证明文件';
comment on column data_property_trans.other_oss_id is '其他文件';
comment on column data_property_trans.version is '分页列表查询（用于对当前公司将所有权利类型转让审批通过之后，不应该在分页列表中查询出制定字段）， 0:审批通过之后，针对于ownership、usage_rights、management_rights都为0时，将数据更新为0，1:默认为1 / @TableField("query_type_flag") private String queryTypeFlag = "1"; /** 版本号';
comment on column data_property_trans.del_flag is '逻辑删除：0正常，1已删除';
comment on column data_property_trans.create_dept is '创建部门';
comment on column data_property_trans.create_by is '创建人';
comment on column data_property_trans.create_time is '创建时间';
comment on column data_property_trans.update_by is '更新人';
comment on column data_property_trans.update_time is '更新时间';

-- data_property_website  网站管理
drop table if exists data_property_website;
create table data_property_website (
    website_id                   int8,
    site_name                    varchar,
    icp_record                   varchar,
    copyright_text               varchar,
    oss_id                       varchar,
    contact_phone                varchar,
    contact_email                varchar,
    contact_address              varchar,
    user_agreement               varchar,
    privacy_policy               varchar,
    del_flag                     varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (website_id)
);
comment on table data_property_website is '网站管理';
comment on column data_property_website.website_id is '主键ID，全局仅存1条数据';
comment on column data_property_website.site_name is '网站名称（必填）';
comment on column data_property_website.icp_record is 'ICP备案号';
comment on column data_property_website.copyright_text is '底部版权信息';
comment on column data_property_website.oss_id is '网站Logo访问地址 ossId，仅支持jpg/png，≤500kb';
comment on column data_property_website.contact_phone is '联系电话/400热线';
comment on column data_property_website.contact_email is '联系邮箱';
comment on column data_property_website.contact_address is '联系地址';
comment on column data_property_website.user_agreement is '用户协议富文本内容';
comment on column data_property_website.privacy_policy is '隐私政策富文本内容';
comment on column data_property_website.del_flag is '逻辑删除：0正常，1已删除';
comment on column data_property_website.create_dept is '创建部门';
comment on column data_property_website.create_by is '创建人';
comment on column data_property_website.create_time is '创建时间';
comment on column data_property_website.update_by is '更新人';
comment on column data_property_website.update_time is '更新时间';

-- bill_usage_detail  账单用量明细
drop table if exists bill_usage_detail;
create table bill_usage_detail (
    id                           int8,
    order_id                     int8,
    contract_no                  varchar,
    execute_time                 timestamp,
    execute_by                   int8,
    usage_amount                 int8,
    create_time                  timestamp,
    primary key (id)
);
comment on table bill_usage_detail is '账单用量明细';
comment on column bill_usage_detail.id is '主键id';
comment on column bill_usage_detail.order_id is '订单号（对应 trader_order.order_id）';
comment on column bill_usage_detail.contract_no is '合约编号';
comment on column bill_usage_detail.execute_time is '调用时间';
comment on column bill_usage_detail.execute_by is '调用方';
comment on column bill_usage_detail.usage_amount is '用量';
comment on column bill_usage_detail.create_time is '创建时间';

-- dt_contract_template  合同模版
drop table if exists dt_contract_template;
create table dt_contract_template (
    id                           int8,
    template_no                  varchar,
    template_name                varchar,
    year                         int8,
    template_type                varchar,
    industry                     varchar,
    file_name                    varchar,
    file_url_oss_id              varchar,
    status                       varchar,
    source_type                  varchar,
    version                      int8,
    reserve1                     varchar,
    reserve2                     varchar,
    reserve3                     varchar,
    reserve4                     varchar,
    reserve5                     varchar,
    del_flag                     varchar,
    create_company_id            int8,
    remark                       varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (id)
);
comment on table dt_contract_template is '合同模版';
comment on column dt_contract_template.id is '主键ID';
comment on column dt_contract_template.template_no is '合同模版编号，如 HTMB-2025-052102';
comment on column dt_contract_template.template_name is '合同名称';
comment on column dt_contract_template.year is '年份';
comment on column dt_contract_template.template_type is '类型（字典 dt_contract_template_type）';
comment on column dt_contract_template.industry is '行业（行业编码）';
comment on column dt_contract_template.file_name is '合同文件名';
comment on column dt_contract_template.file_url_oss_id is '合同文件OSS ID';
comment on column dt_contract_template.status is '状态（0草稿 1已发布）';
comment on column dt_contract_template.source_type is '来源（字典 0管理员 1数商）';
comment on column dt_contract_template.version is '版本号（整数，首次发布为1，每次发布自动+1）';
comment on column dt_contract_template.reserve1 is '预留字段1';
comment on column dt_contract_template.reserve2 is '预留字段2';
comment on column dt_contract_template.reserve3 is '预留字段3';
comment on column dt_contract_template.reserve4 is '预留字段4';
comment on column dt_contract_template.reserve5 is '预留字段5';
comment on column dt_contract_template.del_flag is '删除标志（0存在 1删除）';
comment on column dt_contract_template.create_company_id is '创建公司id';
comment on column dt_contract_template.remark is '备注';
comment on column dt_contract_template.create_dept is '创建部门';
comment on column dt_contract_template.create_by is '创建人';
comment on column dt_contract_template.create_time is '创建时间';
comment on column dt_contract_template.update_by is '更新人';
comment on column dt_contract_template.update_time is '更新时间';

-- trade_cart  购物车
drop table if exists trade_cart;
create table trade_cart (
    id                           int8,
    user_id                      int8,
    create_time                  timestamp,
    update_time                  timestamp,
    primary key (id)
);
comment on table trade_cart is '购物车';
comment on column trade_cart.id is '主键id';
comment on column trade_cart.user_id is '用户id';
comment on column trade_cart.create_time is '创建时间';
comment on column trade_cart.update_time is '更新时间';

-- trade_cart_item  购物车项
drop table if exists trade_cart_item;
create table trade_cart_item (
    id                           int8,
    cart_id                      int8,
    product_id                   int8,
    product_snapshot             varchar,
    create_time                  timestamp,
    update_time                  timestamp,
    status                       int4,
    del_flag                     varchar,
    primary key (id)
);
comment on table trade_cart_item is '购物车项';
comment on column trade_cart_item.id is '主键id';
comment on column trade_cart_item.cart_id is '购物车id';
comment on column trade_cart_item.product_id is '产品id';
comment on column trade_cart_item.product_snapshot is '产品信息快照';
comment on column trade_cart_item.create_time is '创建时间';
comment on column trade_cart_item.update_time is '更新时间';
comment on column trade_cart_item.status is '状态';
comment on column trade_cart_item.del_flag is '删除标志：0正常，1删除';

-- trader_order  数据交易平台-订单管理
drop table if exists trader_order;
create table trader_order (
    order_id                     int8,
    order_no                     varchar,
    product_id                   int8,
    product_no                   varchar,
    product_name                 varchar,
    product_type                 varchar(20),
    buyer_id                     int8,
    buyer_name                   varchar,
    seller_company_no            varchar,
    seller_company_name          varchar,
    seller_company_type          varchar,
    total_amount                 numeric,
    usage                        varchar,
    currency                     varchar,
    order_type                   varchar,
    order_status                 int4,
    delivery_method              varchar,
    delivery_status              varchar,
    delivery_time                timestamp,
    industry_cat_code            varchar,
    industry_cat_name            varchar,
    buyer_conn_no                varchar,
    seller_conn_no               varchar,
    up_time                      timestamp,
    valid_start_time             timestamp,
    valid_end_time               timestamp,
    quantity                     int4,
    is_read                      bool,
    remark                       varchar,
    del_flag                     varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (order_id)
);
comment on table trader_order is '数据交易平台-订单管理';
comment on column trader_order.order_id is '主键。orderId';
comment on column trader_order.order_no is '订单编号';
comment on column trader_order.product_id is '产品ID';
comment on column trader_order.product_no is '产品编号';
comment on column trader_order.product_name is '产品名称';
comment on column trader_order.product_type is '产品类型快照（字典 product_type）。下单时从产品复制，之后不随产品变更。 06 解决方案、07 数据服务：跳过数字合约，开通即交付完成。';
comment on column trader_order.buyer_id is '买家ID';
comment on column trader_order.buyer_name is '买家名称(可能为企业名称或个人姓名)';
comment on column trader_order.seller_company_no is '卖方主体身份标识';
comment on column trader_order.seller_company_name is '卖方主体名称（可能为企业名称或个人姓名）';
comment on column trader_order.seller_company_type is '卖方主体类型：0个人,1企业;';
comment on column trader_order.total_amount is '订单金额';
comment on column trader_order.usage is '使用目的';
comment on column trader_order.currency is '货币，默认CNY';
comment on column trader_order.order_type is '订单类型：1正式订单；2体验订单';
comment on column trader_order.order_status is '订单状态： 0卖方审核中；1数字合约签署中；2合同签署中；3合同审核中；4待上传凭证；5卖方确认凭证中；6财务审核中； 7管理员审核中；8待开通；9已开通； -1订单驳回；-2订单终止；-3凭证驳回';
comment on column trader_order.delivery_method is '交付方式（01文件交付/02数据流交付/03API交付；对外 transferMode 为 pull/push/all）';
comment on column trader_order.delivery_status is '交易合约交付状态：0未开始交付；1交付完成；2交付中 数据集等由连接器按数字合约号上报。产品类型 06/07 在订单开通时直接写成交付完成。';
comment on column trader_order.delivery_time is '交付时间（首次「交付中」写入；「交付完成」时更新；按周期出账以此为计费起点）';
comment on column trader_order.industry_cat_code is '行业分类code';
comment on column trader_order.industry_cat_name is '行业分类名称';
comment on column trader_order.buyer_conn_no is '买方连接器标识';
comment on column trader_order.seller_conn_no is '卖方连接器标识';
comment on column trader_order.up_time is '上架时间';
comment on column trader_order.valid_start_time is '有效期开始时间';
comment on column trader_order.valid_end_time is '有效期结束时间';
comment on column trader_order.quantity is '数量';
comment on column trader_order.is_read is '是否已读协议';
comment on column trader_order.remark is '备注';
comment on column trader_order.del_flag is '逻辑删除：0正常，1已删除';
comment on column trader_order.create_dept is '创建部门';
comment on column trader_order.create_by is '创建人';
comment on column trader_order.create_time is '创建时间';
comment on column trader_order.update_by is '更新人';
comment on column trader_order.update_time is '更新时间';

-- trader_order_agreement  订单合同
drop table if exists trader_order_agreement;
create table trader_order_agreement (
    id                           int8,
    order_id                     int8,
    order_no                     varchar,
    agreement_no                 varchar,
    agreement_name               varchar,
    agreement_amount             numeric,
    buyer_sign_time              timestamp,
    seller_sign_time             timestamp,
    valid_start_time             timestamp,
    valid_end_time               timestamp,
    buyer_agreement_oss_id       varchar,
    seller_agreement_oss_id      varchar,
    buyer_file_name              varchar,
    seller_file_name             varchar,
    sign_type                    varchar,
    contract_template_no         varchar,
    status                       varchar,
    payment_method               varchar,
    prepaid_amount               numeric,
    payment_stages               varchar,
    billing_cycle                varchar,
    pricing_way                  varchar,
    price                        numeric,
    pricing_unit                 varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (id)
);
comment on table trader_order_agreement is '订单合同';
comment on column trader_order_agreement.id is '主键ID';
comment on column trader_order_agreement.order_id is '订单ID';
comment on column trader_order_agreement.order_no is '订单编号';
comment on column trader_order_agreement.agreement_no is '合同编号';
comment on column trader_order_agreement.agreement_name is '合同名称';
comment on column trader_order_agreement.agreement_amount is '合同金额';
comment on column trader_order_agreement.buyer_sign_time is '买方签订时间';
comment on column trader_order_agreement.seller_sign_time is '卖方签订时间';
comment on column trader_order_agreement.valid_start_time is '有效期开始时间';
comment on column trader_order_agreement.valid_end_time is '有效期结束时间';
comment on column trader_order_agreement.buyer_agreement_oss_id is '买方合同文件ossId';
comment on column trader_order_agreement.seller_agreement_oss_id is '卖方合同文件ossId';
comment on column trader_order_agreement.buyer_file_name is '买方合同文件名称';
comment on column trader_order_agreement.seller_file_name is '卖方合同文件名称';
comment on column trader_order_agreement.sign_type is '合同签署方式：1线上，2线下';
comment on column trader_order_agreement.contract_template_no is '合同模板编号';
comment on column trader_order_agreement.status is '合同状态：0待签定；1已签订；2已归档；';
comment on column trader_order_agreement.payment_method is '付款方式：1全款（默认）；2预付款；3按量计费';
comment on column trader_order_agreement.prepaid_amount is '预付金额（付款方式为预付款时，取付款阶段首笔金额）';
comment on column trader_order_agreement.payment_stages is '预付款付款阶段 JSON（各阶段金额之和等于合同金额；首付款无 payTime）： [{"stageName":"首付款金额","amount":500},{"stageName":"第2笔付款金额","amount":500,"payTime":"yyyy-MM-dd"}]';
comment on column trader_order_agreement.billing_cycle is '出账周期：1按月；2按季；3半年；4按年（按量计费时使用；预付款无出账周期）';
comment on column trader_order_agreement.pricing_way is '计量方式（字典 data_product_pricing_way）';
comment on column trader_order_agreement.price is '单价（定价信息）';
comment on column trader_order_agreement.pricing_unit is '计量单位（字典 data_product_pricing_unit；按周期时仅可选 4/5/6）';
comment on column trader_order_agreement.create_dept is '创建部门';
comment on column trader_order_agreement.create_by is '创建人';
comment on column trader_order_agreement.create_time is '创建时间';
comment on column trader_order_agreement.update_by is '更新人';
comment on column trader_order_agreement.update_time is '更新时间';

-- trader_order_agreement_confirm  订单合同确认信息
drop table if exists trader_order_agreement_confirm;
create table trader_order_agreement_confirm (
    id                           int8,
    order_id                     int8,
    agreement_id                 int8,
    party_role                   varchar,
    agreement_amount             numeric,
    payment_method               varchar,
    prepaid_amount               numeric,
    payment_stages               varchar,
    billing_cycle                varchar,
    pricing_way                  varchar,
    price                        numeric,
    pricing_unit                 varchar,
    valid_start_time             timestamp,
    valid_end_time               timestamp,
    del_flag                     varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (id)
);
comment on table trader_order_agreement_confirm is '订单合同确认信息';
comment on column trader_order_agreement_confirm.id is '主键';
comment on column trader_order_agreement_confirm.order_id is '订单ID';
comment on column trader_order_agreement_confirm.agreement_id is '合同ID';
comment on column trader_order_agreement_confirm.party_role is '确认方：buyer / seller';
comment on column trader_order_agreement_confirm.agreement_amount is '合同金额';
comment on column trader_order_agreement_confirm.payment_method is '付款方式：1全款；2预付款；3按量计费';
comment on column trader_order_agreement_confirm.prepaid_amount is '预付金额（全款/按量计费时可为 null，需允许更新为 null）';
comment on column trader_order_agreement_confirm.payment_stages is '预付款付款阶段 JSON（各阶段金额之和等于合同金额；非预付款时可为 null，需允许更新为 null）';
comment on column trader_order_agreement_confirm.billing_cycle is '出账周期：1按月；2按季；3半年；4按年（按量计费使用；全款/预付款可为 null，需允许更新为 null）';
comment on column trader_order_agreement_confirm.pricing_way is '计量方式（字典 data_product_pricing_way；全款时可为 null，需允许更新为 null）';
comment on column trader_order_agreement_confirm.price is '单价（定价信息；全款时可为 null，需允许更新为 null）';
comment on column trader_order_agreement_confirm.pricing_unit is '计量单位（字典 data_product_pricing_unit；按周期时仅可选 4/5/6）';
comment on column trader_order_agreement_confirm.valid_start_time is '有效期开始时间';
comment on column trader_order_agreement_confirm.valid_end_time is '有效期结束时间';
comment on column trader_order_agreement_confirm.del_flag is '删除标志（0代表存在，1代表删除）';
comment on column trader_order_agreement_confirm.create_dept is '创建部门';
comment on column trader_order_agreement_confirm.create_by is '创建人';
comment on column trader_order_agreement_confirm.create_time is '创建时间';
comment on column trader_order_agreement_confirm.update_by is '更新人';
comment on column trader_order_agreement_confirm.update_time is '更新时间';

-- trader_order_audit  订单独立审批单
drop table if exists trader_order_audit;
create table trader_order_audit (
    id                           int8,
    audit_no                     varchar,
    order_id                     int8,
    order_no                     varchar,
    type                         varchar,
    version                      int4,
    status                       varchar,
    is_current                   varchar,
    flow_code                    varchar,
    instance_id                  int8,
    biz_ref_id                   int8,
    del_flag                     varchar,
    remark                       varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (id)
);
comment on table trader_order_audit is '订单独立审批单';
comment on column trader_order_audit.id is '主键（Warm-Flow businessId）';
comment on column trader_order_audit.audit_no is '审批单号（按 type 分段独立编号）';
comment on column trader_order_audit.order_id is '订单ID';
comment on column trader_order_audit.order_no is '订单编号';
comment on column trader_order_audit.type is '审批类型：CONTRACT合同；SERVICE_FEE服务费；VOUCHER凭证';
comment on column trader_order_audit.version is '同订单同类型轮次，从1递增（驳回重提+1）';
comment on column trader_order_audit.status is '流程业务状态（wf_business_status）：draft/waiting/finish/back/cancel/reject/invalid/termination';
comment on column trader_order_audit.is_current is '是否当前有效轮次：0否；1是';
comment on column trader_order_audit.flow_code is 'Warm-Flow 流程定义编码';
comment on column trader_order_audit.instance_id is 'Warm-Flow 流程实例ID（冗余）';
comment on column trader_order_audit.biz_ref_id is '业务关联主键（如服务费草稿ID，可选）';
comment on column trader_order_audit.del_flag is '删除标志：0正常；1删除';
comment on column trader_order_audit.remark is '备注/审批意见摘要';
comment on column trader_order_audit.create_dept is '创建部门';
comment on column trader_order_audit.create_by is '创建人';
comment on column trader_order_audit.create_time is '创建时间';
comment on column trader_order_audit.update_by is '更新人';
comment on column trader_order_audit.update_time is '更新时间';

-- trader_order_contract  订单电子合约
drop table if exists trader_order_contract;
create table trader_order_contract (
    id                           int8,
    order_id                     int8,
    order_no                     varchar,
    contract_no                  varchar,
    status                       varchar,
    contract_name                varchar,
    file_name                    varchar,
    contract_oss_id              int8,
    contract_json                varchar,
    sign_time                    timestamp,
    valid_start_time             timestamp,
    valid_end_time               timestamp,
    del_flag                     varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (id)
);
comment on table trader_order_contract is '订单电子合约';
comment on column trader_order_contract.id is '主键ID';
comment on column trader_order_contract.order_id is '订单ID';
comment on column trader_order_contract.order_no is '订单编号';
comment on column trader_order_contract.contract_no is '合约标识';
comment on column trader_order_contract.status is '合约状态：draft草稿；negotiating协商中；pending_buyer_sign待买方签署； filed已备案；performing履行中；terminated已终止';
comment on column trader_order_contract.contract_name is '合约名称';
comment on column trader_order_contract.file_name is '文件名称';
comment on column trader_order_contract.contract_oss_id is '合约ossId';
comment on column trader_order_contract.contract_json is '合约JSON字符串';
comment on column trader_order_contract.sign_time is '签署时间';
comment on column trader_order_contract.valid_start_time is '有效期开始时间';
comment on column trader_order_contract.valid_end_time is '有效期结束时间';
comment on column trader_order_contract.del_flag is '逻辑删除：0正常，1已删除';
comment on column trader_order_contract.create_dept is '创建部门';
comment on column trader_order_contract.create_by is '创建人';
comment on column trader_order_contract.create_time is '创建时间';
comment on column trader_order_contract.update_by is '更新人';
comment on column trader_order_contract.update_time is '更新时间';

-- trader_order_document  订单文档快照
drop table if exists trader_order_document;
create table trader_order_document (
    id                           int8,
    order_id                     int8,
    order_no                     varchar,
    doc_type                     varchar,
    oss_id                       int8,
    doc_name                     varchar,
    original_name                varchar,
    file_suffix                  varchar,
    file_size                    int8,
    doc_url                      varchar,
    version                      int4,
    is_current                   varchar,
    del_flag                     varchar,
    remark                       varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (id)
);
comment on table trader_order_document is '订单文档快照';
comment on column trader_order_document.id is '主键';
comment on column trader_order_document.order_id is '订单ID';
comment on column trader_order_document.order_no is '订单编号';
comment on column trader_order_document.doc_type is '文档类型';
comment on column trader_order_document.oss_id is '文件编号';
comment on column trader_order_document.doc_name is '文档名称';
comment on column trader_order_document.original_name is '原始文件名';
comment on column trader_order_document.file_suffix is '文件后缀';
comment on column trader_order_document.file_size is '文件大小';
comment on column trader_order_document.doc_url is '文档URL（冗余缓存，主数据以 oss_id 为准）';
comment on column trader_order_document.version is '版本号';
comment on column trader_order_document.is_current is '是否当前版本：0-历史；1-当前';
comment on column trader_order_document.del_flag is '删除标志（0代表存在，1代表删除）';
comment on column trader_order_document.remark is '备注';
comment on column trader_order_document.create_dept is '创建部门';
comment on column trader_order_document.create_by is '创建人';
comment on column trader_order_document.create_time is '创建时间';
comment on column trader_order_document.update_by is '更新人';
comment on column trader_order_document.update_time is '更新时间';

-- trader_order_file  订单文件凭证
drop table if exists trader_order_file;
create table trader_order_file (
    id                           int8,
    order_id                     int8,
    order_no                     varchar,
    file_type                    varchar,
    file_name                    varchar,
    oss_id                       int8,
    original_name                varchar,
    file_suffix                  varchar,
    file_size                    int8,
    version                      int4,
    is_current                   varchar,
    del_flag                     varchar,
    remark                       varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (id)
);
comment on table trader_order_file is '订单文件凭证';
comment on column trader_order_file.id is '主键ID';
comment on column trader_order_file.order_id is '订单ID';
comment on column trader_order_file.order_no is '订单编号';
comment on column trader_order_file.file_type is '文件类型：payment_buyer-买方支付凭证；payment_seller-卖方支付凭证；payment-买方支付凭证（兼容）； service_fee_buyer-买方服务费凭证；service_fee_seller-卖方服务费凭证； agreement_buyer-买方合同；agreement_seller-卖方合同';
comment on column trader_order_file.file_name is '文件名称';
comment on column trader_order_file.oss_id is 'OSS对象存储主键，关联 sys_oss.oss_id';
comment on column trader_order_file.original_name is '文件原始名称';
comment on column trader_order_file.file_suffix is '文件后缀名';
comment on column trader_order_file.file_size is '文件大小（字节）';
comment on column trader_order_file.version is '文件版本号，同订单同类型递增';
comment on column trader_order_file.is_current is '是否当前版本：0-历史版本；1-当前版本';
comment on column trader_order_file.del_flag is '删除标志：0-正常；1-删除';
comment on column trader_order_file.remark is '备注';
comment on column trader_order_file.create_dept is '创建部门';
comment on column trader_order_file.create_by is '创建人';
comment on column trader_order_file.create_time is '创建时间';
comment on column trader_order_file.update_by is '更新人';
comment on column trader_order_file.update_time is '更新时间';

-- trader_order_service_fee  订单服务费配置
drop table if exists trader_order_service_fee;
create table trader_order_service_fee (
    id                           int8,
    order_id                     int8,
    order_no                     varchar,
    buyer_fee_amount             numeric,
    seller_fee_amount            numeric,
    buyer_fee_proportion         numeric,
    seller_fee_proportion        numeric,
    fee_type                     varchar,
    version                      varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (id)
);
comment on table trader_order_service_fee is '订单服务费配置';
comment on column trader_order_service_fee.id is '主键ID';
comment on column trader_order_service_fee.order_id is '订单ID';
comment on column trader_order_service_fee.order_no is '订单编号';
comment on column trader_order_service_fee.buyer_fee_amount is '买方服务费金额';
comment on column trader_order_service_fee.seller_fee_amount is '卖方服务费金额';
comment on column trader_order_service_fee.buyer_fee_proportion is '买方服务费比例';
comment on column trader_order_service_fee.seller_fee_proportion is '卖方服务费比例';
comment on column trader_order_service_fee.fee_type is '服务费收取类型：1按照比例；2自定义金额；';
comment on column trader_order_service_fee.version is '版本号';
comment on column trader_order_service_fee.create_dept is '创建部门';
comment on column trader_order_service_fee.create_by is '创建人';
comment on column trader_order_service_fee.create_time is '创建时间';
comment on column trader_order_service_fee.update_by is '更新人';
comment on column trader_order_service_fee.update_time is '更新时间';

-- trader_order_workflow  订单流程记录
drop table if exists trader_order_workflow;
create table trader_order_workflow (
    id                           int8,
    order_id                     int8,
    order_no                     varchar,
    status                       int4,
    status_name                  varchar,
    operator_id                  int8,
    operator_name                varchar,
    operator_role                varchar,
    operator                     varchar,
    annex_id                     varchar,
    del_flag                     varchar,
    remark                       varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (id)
);
comment on table trader_order_workflow is '订单流程记录';
comment on column trader_order_workflow.id is '主键ID';
comment on column trader_order_workflow.order_id is '订单ID';
comment on column trader_order_workflow.order_no is '订单编号';
comment on column trader_order_workflow.status is '订单状态';
comment on column trader_order_workflow.status_name is '状态名称';
comment on column trader_order_workflow.operator_id is '操作人ID';
comment on column trader_order_workflow.operator_name is '操作人姓名';
comment on column trader_order_workflow.operator_role is '操作人角色：buyer-买方；seller-卖方；platform-平台方';
comment on column trader_order_workflow.operator is '操作';
comment on column trader_order_workflow.annex_id is '附件ID（上传类操作关联的 OSS 文件主键 ossId，可多个时逗号分隔）';
comment on column trader_order_workflow.del_flag is '逻辑删除：0正常，1已删除';
comment on column trader_order_workflow.remark is '审批意见';
comment on column trader_order_workflow.create_dept is '创建部门';
comment on column trader_order_workflow.create_by is '创建人';
comment on column trader_order_workflow.create_time is '创建时间';
comment on column trader_order_workflow.update_by is '更新人';
comment on column trader_order_workflow.update_time is '更新时间';

-- user_bill  用户账单对象 订单/产品等通过关联查询
drop table if exists user_bill;
create table user_bill (
    id                           int8,
    order_id                     int8,
    bill_period                  varchar,
    contract_no                  varchar,
    total_usage                  int8,
    bill_amount                  numeric,
    payment_status               varchar,
    buyer_payment_voucher_oss_id varchar,
    buyer_payment_voucher_name   varchar,
    buyer_service_fee_voucher_oss_id varchar,
    buyer_service_fee_voucher_name varchar,
    seller_service_fee_voucher_oss_id varchar,
    seller_service_fee_voucher_name varchar,
    del_flag                     varchar,
    remark                       varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (id)
);
comment on table user_bill is '用户账单对象 订单/产品等通过关联查询';
comment on column user_bill.id is '主键id';
comment on column user_bill.order_id is '订单ID（关联 trader_order）';
comment on column user_bill.bill_period is '账单账期：按月 yyyy-MM；按季 yyyy-Qn；半年 yyyy-Hn；按年 yyyy';
comment on column user_bill.contract_no is '数字合约标识（出账时从订单电子合约快照）';
comment on column user_bill.total_usage is '账期用量合计（出账时快照）';
comment on column user_bill.bill_amount is '账单金额（出账时快照）';
comment on column user_bill.payment_status is '支付状态： 0待支付/待上传；5卖方确认凭证中；6财务审核中；7管理员审核中；1已支付；-3凭证驳回';
comment on column user_bill.buyer_payment_voucher_oss_id is '买方支付凭证ossId（持久化主键）';
comment on column user_bill.buyer_payment_voucher_name is '买方支付凭证文件名';
comment on column user_bill.buyer_service_fee_voucher_oss_id is '买方服务费凭证ossId（持久化主键）';
comment on column user_bill.buyer_service_fee_voucher_name is '买方服务费凭证文件名';
comment on column user_bill.seller_service_fee_voucher_oss_id is '卖方服务费凭证ossId（持久化主键）';
comment on column user_bill.seller_service_fee_voucher_name is '卖方服务费凭证文件名';
comment on column user_bill.del_flag is '删除标志：0正常；1删除';
comment on column user_bill.remark is '备注';
comment on column user_bill.create_dept is '创建部门';
comment on column user_bill.create_by is '创建人';
comment on column user_bill.create_time is '创建时间';
comment on column user_bill.update_by is '更新人';
comment on column user_bill.update_time is '更新时间';

-- user_bill_audit  账单支付凭证审批单
drop table if exists user_bill_audit;
create table user_bill_audit (
    id                           int8,
    audit_no                     varchar,
    bill_id                      int8,
    order_id                     int8,
    order_no                     varchar,
    type                         varchar,
    version                      int4,
    status                       varchar,
    is_current                   varchar,
    flow_code                    varchar,
    instance_id                  int8,
    biz_ref_id                   int8,
    del_flag                     varchar,
    remark                       varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (id)
);
comment on table user_bill_audit is '账单支付凭证审批单';
comment on column user_bill_audit.id is '主键（Warm-Flow businessId）';
comment on column user_bill_audit.audit_no is '审批单号';
comment on column user_bill_audit.bill_id is '账单ID';
comment on column user_bill_audit.order_id is '订单ID';
comment on column user_bill_audit.order_no is '订单编号';
comment on column user_bill_audit.type is 'BILL_VOUCHER / BILL_SERVICE_FEE';
comment on column user_bill_audit.version is '版本号';
comment on column user_bill_audit.status is 'draft/waiting/finish/back/cancel/reject/invalid/termination';
comment on column user_bill_audit.is_current is '1当前；0历史';
comment on column user_bill_audit.flow_code is 'billVoucherAudit / billServiceFeeAudit';
comment on column user_bill_audit.instance_id is '流程实例ID';
comment on column user_bill_audit.biz_ref_id is '业务关联主键（服务费待生效配置行 ID）';
comment on column user_bill_audit.del_flag is '删除标志（0代表存在，1代表删除）';
comment on column user_bill_audit.remark is '备注';
comment on column user_bill_audit.create_dept is '创建部门';
comment on column user_bill_audit.create_by is '创建人';
comment on column user_bill_audit.create_time is '创建时间';
comment on column user_bill_audit.update_by is '更新人';
comment on column user_bill_audit.update_time is '更新时间';

-- user_bill_file  账单凭证文件
drop table if exists user_bill_file;
create table user_bill_file (
    id                           int8,
    bill_id                      int8,
    order_id                     int8,
    order_no                     varchar,
    file_type                    varchar,
    file_name                    varchar,
    oss_id                       int8,
    original_name                varchar,
    file_suffix                  varchar,
    file_size                    int8,
    version                      int4,
    is_current                   varchar,
    del_flag                     varchar,
    remark                       varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp
);
comment on table user_bill_file is '账单凭证文件';
comment on column user_bill_file.id is '账单凭证文件视图（user_bill_file） 上传备注落在 {@code remark}；URL 按需由调用方按 ossId 实时换取。 / @Data @AutoMapper(target = UserBillFile.class) public class UserBillFileVo implements Serializable { @Serial private static final long serialVersionUID = 1L; /** 主键';
comment on column user_bill_file.bill_id is '账单ID';
comment on column user_bill_file.order_id is '订单ID';
comment on column user_bill_file.order_no is '订单编号';
comment on column user_bill_file.file_type is 'payment_buyer / service_fee_buyer / service_fee_seller';
comment on column user_bill_file.file_name is '展示文件名';
comment on column user_bill_file.oss_id is 'OSS 文件主键';
comment on column user_bill_file.original_name is '原始文件名';
comment on column user_bill_file.file_suffix is '文件后缀';
comment on column user_bill_file.file_size is '文件大小（字节）';
comment on column user_bill_file.version is '版本号（同类型递增）';
comment on column user_bill_file.is_current is '1当前；0历史';
comment on column user_bill_file.del_flag is '删除标志（0代表存在，1代表删除）';
comment on column user_bill_file.remark is '上传备注（每次上传/版本独立）';
comment on column user_bill_file.create_dept is '创建部门';
comment on column user_bill_file.create_by is '创建人';
comment on column user_bill_file.create_time is '创建时间';
comment on column user_bill_file.update_by is '更新人';
comment on column user_bill_file.update_time is '更新时间';

-- user_bill_service_fee  账单服务费配置对象 正式生效版本为数字字符串
drop table if exists user_bill_service_fee;
create table user_bill_service_fee (
    id                           int8,
    bill_id                      int8,
    order_id                     int8,
    order_no                     varchar,
    fee_type                     varchar,
    buyer_fee_proportion         numeric,
    seller_fee_proportion        numeric,
    buyer_fee_amount             numeric,
    seller_fee_amount            numeric,
    version                      varchar,
    del_flag                     varchar,
    remark                       varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (id)
);
comment on table user_bill_service_fee is '账单服务费配置对象 正式生效版本为数字字符串';
comment on column user_bill_service_fee.id is '主键';
comment on column user_bill_service_fee.bill_id is '账单ID';
comment on column user_bill_service_fee.order_id is '订单ID';
comment on column user_bill_service_fee.order_no is '订单编号';
comment on column user_bill_service_fee.fee_type is '1按比例；2自定义金额';
comment on column user_bill_service_fee.buyer_fee_proportion is '买方服务费比例';
comment on column user_bill_service_fee.seller_fee_proportion is '卖方服务费比例';
comment on column user_bill_service_fee.buyer_fee_amount is '买方服务费金额';
comment on column user_bill_service_fee.seller_fee_amount is '卖方服务费金额';
comment on column user_bill_service_fee.version is 'draft=审批中；数字=正式版';
comment on column user_bill_service_fee.del_flag is '删除标志（0代表存在，1代表删除）';
comment on column user_bill_service_fee.remark is '备注';
comment on column user_bill_service_fee.create_dept is '创建部门';
comment on column user_bill_service_fee.create_by is '创建人';
comment on column user_bill_service_fee.create_time is '创建时间';
comment on column user_bill_service_fee.update_by is '更新人';
comment on column user_bill_service_fee.update_time is '更新时间';

-- user_bill_workflow  账单操作流水
drop table if exists user_bill_workflow;
create table user_bill_workflow (
    id                           int8,
    bill_id                      int8,
    order_id                     int8,
    order_no                     varchar,
    status                       varchar,
    status_name                  varchar,
    operator_id                  int8,
    operator_name                varchar,
    operator_role                varchar,
    operator                     varchar,
    annex_id                     varchar,
    del_flag                     varchar,
    remark                       varchar,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (id)
);
comment on table user_bill_workflow is '账单操作流水';
comment on column user_bill_workflow.id is '主键';
comment on column user_bill_workflow.bill_id is '账单ID';
comment on column user_bill_workflow.order_id is '订单ID';
comment on column user_bill_workflow.order_no is '订单编号';
comment on column user_bill_workflow.status is '对应 user_bill.payment_status';
comment on column user_bill_workflow.status_name is '状态名称';
comment on column user_bill_workflow.operator_id is '操作人ID';
comment on column user_bill_workflow.operator_name is '操作人名称';
comment on column user_bill_workflow.operator_role is 'buyer / seller / platform';
comment on column user_bill_workflow.operator is '操作人';
comment on column user_bill_workflow.annex_id is '附件编号';
comment on column user_bill_workflow.del_flag is '删除标志（0代表存在，1代表删除）';
comment on column user_bill_workflow.remark is '备注';
comment on column user_bill_workflow.create_dept is '创建部门';
comment on column user_bill_workflow.create_by is '创建人';
comment on column user_bill_workflow.create_time is '创建时间';
comment on column user_bill_workflow.update_by is '更新人';
comment on column user_bill_workflow.update_time is '更新时间';

-- trade_demand  需求表
drop table if exists trade_demand;
create table trade_demand (
    demand_id                    int8,
    demand_no                    varchar,
    order_id                     int8,
    industry_cat_id              varchar,
    demand_title                 varchar,
    demand_type                  varchar,
    product_type                 varchar,
    demand_priority              int4,
    demand_budget_min            numeric,
    demand_budget_max            numeric,
    demand_overview              varchar,
    demand_describe              varchar,
    demand_background            varchar,
    demand_deadline              timestamp,
    demand_person_privacy        int4,
    demand_private_way           varchar,
    demand_data_start            timestamp,
    demand_data_end              timestamp,
    demand_update_period         varchar,
    demand_limit_into            varchar,
    demand_other                 varchar,
    demand_requester_name        varchar,
    demand_contact_name          varchar,
    demand_contact_phone         varchar,
    demand_contact_email         varchar,
    demand_contact_address       varchar,
    demand_status                int4,
    publish_org_id               int8,
    publish_source               int4,
    is_shelf                     int4,
    view_count                   int8,
    response_count               int8,
    audit_status                 int4,
    flow_instance_id             int8,
    process_node_code            varchar,
    approve_node_name            varchar,
    auth_status                  varchar,
    flow_audit_status            varchar,
    approve_remark               varchar,
    approve_by                   int8,
    approve_time                 timestamp,
    submit_time                  timestamp,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    del_flag                     varchar,
    up_status                    int4,
    down_status                  int4,
    last_audit_type              varchar,
    primary key (demand_id)
);
comment on table trade_demand is '需求表';
comment on column trade_demand.demand_id is '主键。需求ID';
comment on column trade_demand.demand_no is '需求编号';
comment on column trade_demand.order_id is '订单ID';
comment on column trade_demand.industry_cat_id is '行业分类ID';
comment on column trade_demand.demand_title is '需求标题';
comment on column trade_demand.demand_type is '需求类型';
comment on column trade_demand.product_type is '产品类型';
comment on column trade_demand.demand_priority is '需求优先级';
comment on column trade_demand.demand_budget_min is '预算区间最小值';
comment on column trade_demand.demand_budget_max is '预算区间最大值';
comment on column trade_demand.demand_overview is '需求概述';
comment on column trade_demand.demand_describe is '需求详细描述';
comment on column trade_demand.demand_background is '需求背景';
comment on column trade_demand.demand_deadline is '需求截止时间';
comment on column trade_demand.demand_person_privacy is '是否涉及个人隐私 0否 1是';
comment on column trade_demand.demand_private_way is '交付方式';
comment on column trade_demand.demand_data_start is '数据时间范围-开始';
comment on column trade_demand.demand_data_end is '数据时间范围-结束';
comment on column trade_demand.demand_update_period is '数据更新周期';
comment on column trade_demand.demand_limit_into is '需求限制说明';
comment on column trade_demand.demand_other is '其他补充说明';
comment on column trade_demand.demand_requester_name is '需求提出方名称';
comment on column trade_demand.demand_contact_name is '需求联系人';
comment on column trade_demand.demand_contact_phone is '需求联系电话';
comment on column trade_demand.demand_contact_email is '需求联系邮箱';
comment on column trade_demand.demand_contact_address is '需求联系地址';
comment on column trade_demand.demand_status is '需求全局状态';
comment on column trade_demand.publish_org_id is '发布企业ID';
comment on column trade_demand.publish_source is '发布来源 1-需求大厅 2-买方后台';
comment on column trade_demand.is_shelf is '是否上架大厅 0否 1是';
comment on column trade_demand.view_count is '需求浏览量';
comment on column trade_demand.response_count is '收到商家响应次数';
comment on column trade_demand.audit_status is '需求审核状态';
comment on column trade_demand.flow_instance_id is '需求主流程实例ID';
comment on column trade_demand.process_node_code is '当前流程节点编码';
comment on column trade_demand.approve_node_name is '当前审批节点名称';
comment on column trade_demand.auth_status is '需求审核结果 pass通过 / back驳回';
comment on column trade_demand.flow_audit_status is '流程审核状态 wait/pass/reject/cancel';
comment on column trade_demand.approve_remark is '平台审批意见';
comment on column trade_demand.approve_by is '审批管理员ID';
comment on column trade_demand.approve_time is '审批操作时间';
comment on column trade_demand.submit_time is '需求提交审核时间';
comment on column trade_demand.create_by is '创建人';
comment on column trade_demand.create_time is '创建时间';
comment on column trade_demand.update_by is '更新人';
comment on column trade_demand.update_time is '更新时间';
comment on column trade_demand.del_flag is '逻辑删除 0未删 1已删';
comment on column trade_demand.up_status is '是否允许上架 1是 0否（可选）';
comment on column trade_demand.down_status is '是否允许下架 1是 0否（可选）';
comment on column trade_demand.last_audit_type is '最近一次管理方审核类型：common/up/down 发起发布/上架/下架审核时写入，供审核列表正确展示历史类型';

-- trade_demand_audit  需求独立审批单
drop table if exists trade_demand_audit;
create table trade_demand_audit (
    id                           int8,
    audit_no                     varchar,
    demand_id                    int8,
    demand_no                    varchar,
    type                         varchar,
    version                      int4,
    status                       varchar,
    is_current                   varchar,
    flow_code                    varchar,
    instance_id                  int8,
    remark                       varchar,
    del_flag                     varchar,
    primary key (id)
);
comment on table trade_demand_audit is '需求独立审批单';
comment on column trade_demand_audit.id is '主键（Warm-Flow businessId）';
comment on column trade_demand_audit.audit_no is '审批单号（APR + yyMMdd + 4位序号）';
comment on column trade_demand_audit.demand_id is '需求ID';
comment on column trade_demand_audit.demand_no is '需求编号';
comment on column trade_demand_audit.type is '审批类型：common-发布审核；up-上架审核；down-下架审核';
comment on column trade_demand_audit.version is '同需求同类型轮次，从1递增（驳回重提+1）';
comment on column trade_demand_audit.status is '流程业务状态（wf_business_status）';
comment on column trade_demand_audit.is_current is '是否当前有效轮次：0否；1是';
comment on column trade_demand_audit.flow_code is 'Warm-Flow 流程定义编码';
comment on column trade_demand_audit.instance_id is 'Warm-Flow 流程实例ID（冗余）';
comment on column trade_demand_audit.remark is '备注/审批意见摘要';
comment on column trade_demand_audit.del_flag is '删除标志：0正常；1删除';

-- trade_demand_file  需求文件表
drop table if exists trade_demand_file;
create table trade_demand_file (
    file_id                      int8,
    demand_id                    int8,
    file_url                     varchar,
    del_flag                     varchar,
    create_by                    int8,
    create_dept                  int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    oss_id                       int8,
    original_name                varchar,
    file_name                    varchar,
    file_suffix                  varchar,
    file_size                    int8,
    primary key (file_id)
);
comment on table trade_demand_file is '需求文件表';
comment on column trade_demand_file.file_id is '主键';
comment on column trade_demand_file.demand_id is '需求ID';
comment on column trade_demand_file.file_url is '文件地址';
comment on column trade_demand_file.del_flag is '删除标志（0代表存在，1代表删除）';
comment on column trade_demand_file.create_by is '创建人';
comment on column trade_demand_file.create_dept is '创建部门';
comment on column trade_demand_file.create_time is '创建时间';
comment on column trade_demand_file.update_by is '更新人';
comment on column trade_demand_file.update_time is '更新时间';
comment on column trade_demand_file.oss_id is '文件编号';
comment on column trade_demand_file.original_name is '原始文件名';
comment on column trade_demand_file.file_name is '文件名';
comment on column trade_demand_file.file_suffix is '文件后缀';
comment on column trade_demand_file.file_size is '文件大小';

-- trade_demand_response  需求响应表
drop table if exists trade_demand_response;
create table trade_demand_response (
    response_id                  int8,
    demand_id                    int8,
    demand_res_no                varchar,
    supplier_user_id             int8,
    supplier_org_id              int8,
    response_type                int4,
    flow_audit_status            varchar,
    company_name                 varchar,
    contact_name                 varchar,
    contact_phone                varchar,
    quote_price                  numeric,
    solution_desc                varchar,
    supplement_desc              varchar,
    response_status              int4,
    flow_instance_id             int8,
    flow_task_id                 int8,
    audit_result                 varchar,
    audit_opinion                varchar,
    audit_user_id                int8,
    audit_time                   timestamp,
    buyer_result                 varchar,
    buyer_opinion                varchar,
    buyer_operate_time           timestamp,
    order_id                     int8,
    accept_evaluate              varchar,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    del_flag                     varchar,
    product_id                   int8,
    auth_status                  varchar,
    node_code                    varchar,
    node_name                    varchar,
    response_time                timestamp,
    handle_time                  timestamp,
    handler_by                   int8,
    commit_status                int4,
    primary key (response_id)
);
comment on table trade_demand_response is '需求响应表';
comment on column trade_demand_response.response_id is '主键';
comment on column trade_demand_response.demand_id is '关联需求主键ID';
comment on column trade_demand_response.demand_res_no is '需求响应编号';
comment on column trade_demand_response.supplier_user_id is '提交响应的供应商用户ID';
comment on column trade_demand_response.supplier_org_id is '供应商企业ID，用于数据隔离';
comment on column trade_demand_response.response_type is '响应类型 1主动大厅承接 2平台管理员指派';
comment on column trade_demand_response.flow_audit_status is '需求审核状态';
comment on column trade_demand_response.company_name is '供应商企业名称';
comment on column trade_demand_response.contact_name is '对接联系人';
comment on column trade_demand_response.contact_phone is '联系手机号';
comment on column trade_demand_response.quote_price is '方案报价金额';
comment on column trade_demand_response.solution_desc is '数据方案详细说明';
comment on column trade_demand_response.supplement_desc is '方案补充说明';
comment on column trade_demand_response.response_status is '响应状态';
comment on column trade_demand_response.flow_instance_id is '本条响应子流程实例ID';
comment on column trade_demand_response.flow_task_id is '当前待办流程任务ID';
comment on column trade_demand_response.audit_result is '管理员审核结果 pass通过 / back驳回';
comment on column trade_demand_response.audit_opinion is '管理员审核意见';
comment on column trade_demand_response.audit_user_id is '操作审核的管理员用户ID';
comment on column trade_demand_response.audit_time is '管理员审核时间';
comment on column trade_demand_response.buyer_result is '买方操作结果 confirm确认成交 / reject驳回方案';
comment on column trade_demand_response.buyer_opinion is '买方确认/驳回意见';
comment on column trade_demand_response.buyer_operate_time is '买方操作时间';
comment on column trade_demand_response.order_id is '成交后生成订单ID';
comment on column trade_demand_response.accept_evaluate is '商家承接评估填写内容';
comment on column trade_demand_response.create_by is '创建人';
comment on column trade_demand_response.create_time is '创建时间';
comment on column trade_demand_response.update_by is '更新人';
comment on column trade_demand_response.update_time is '更新时间';
comment on column trade_demand_response.del_flag is '逻辑删除 0未删 1已删';
comment on column trade_demand_response.product_id is '关联数据产品ID';
comment on column trade_demand_response.auth_status is '流程状态';
comment on column trade_demand_response.node_code is '流程节点编码';
comment on column trade_demand_response.node_name is '流程节点名称';
comment on column trade_demand_response.response_time is '响应时间';
comment on column trade_demand_response.handle_time is '处理时间';
comment on column trade_demand_response.handler_by is '处理人ID';
comment on column trade_demand_response.commit_status is '是否允许提交方案 1是 0否';

-- collect  收藏
drop table if exists collect;
create table collect (
    id                           int8,
    user_id                      int8,
    item_id                      int8,
    data_type                    int4,
    create_time                  timestamp,
    update_time                  timestamp,
    del_flag                     varchar,
    primary key (id)
);
comment on table collect is '收藏';
comment on column collect.id is '主键ID，雪花算法';
comment on column collect.user_id is '用户ID';
comment on column collect.item_id is '数据产品/资源ID';
comment on column collect.data_type is '数据类型 1: 数据产品 2: 数据资源';
comment on column collect.create_time is '创建时间';
comment on column collect.update_time is '更新时间';
comment on column collect.del_flag is '删除标志';

-- comment  评论
drop table if exists comment;
create table comment (
    id                           int8,
    user_id                      int8,
    product_id                   int8,
    order_id                     int8,
    original_content             varchar,
    content                      varchar,
    grade                        int4,
    status                       int4,
    create_time                  timestamp,
    update_time                  timestamp,
    del_flag                     varchar,
    product_type                 int4,
    company_identity_id          varchar,
    primary key (id)
);
comment on table comment is '评论';
comment on column comment.id is '主键ID，雪花算法';
comment on column comment.user_id is '用户ID';
comment on column comment.product_id is '产品ID';
comment on column comment.order_id is '订单ID';
comment on column comment.original_content is '原始内容';
comment on column comment.content is '内容';
comment on column comment.grade is '评分';
comment on column comment.status is '状态';
comment on column comment.create_time is '创建时间';
comment on column comment.update_time is '更新时间';
comment on column comment.del_flag is '删除标志';
comment on column comment.product_type is '产品类型（1:正式产品 2：体验产品）';
comment on column comment.company_identity_id is '企业主体标识';

-- comment_his  评论历史对象 comment
drop table if exists comment_his;
create table comment_his (
    id                           int8,
    comment_id                   int8,
    original_content             varchar,
    content                      varchar,
    grade                        int4,
    create_time                  timestamp
);
comment on table comment_his is '评论历史对象 comment';
comment on column comment_his.id is '自增主键';
comment on column comment_his.comment_id is '评论id';
comment on column comment_his.original_content is '原始内容';
comment on column comment_his.content is '评论内容';
comment on column comment_his.grade is '评分';
comment on column comment_his.create_time is '创建时间';

-- consult  咨询
drop table if exists consult;
create table consult (
    id                           int8,
    no                           varchar,
    user_id                      int8,
    order_id                     int8,
    product_id                   int8,
    original_content             varchar,
    content                      varchar,
    type                         int4,
    data_type                    int4,
    status                       int4,
    create_time                  timestamp,
    update_time                  timestamp,
    del_flag                     varchar,
    platform                     varchar,
    company_identity_id          varchar,
    primary key (id)
);
comment on table consult is '咨询';
comment on column consult.id is '主键ID';
comment on column consult.no is '咨询单号';
comment on column consult.user_id is '用户ID';
comment on column consult.order_id is '订单ID';
comment on column consult.product_id is '数据产品ID or 数据资源ID';
comment on column consult.original_content is '原始咨询内容';
comment on column consult.content is '咨询内容';
comment on column consult.type is '咨询类型';
comment on column consult.data_type is '数据类型';
comment on column consult.status is '状态';
comment on column consult.create_time is '创建时间';
comment on column consult.update_time is '更新时间';
comment on column consult.del_flag is '删除标志';
comment on column consult.platform is '平台标识';
comment on column consult.company_identity_id is '企业主体标识';

-- consult_reply  咨询回复
drop table if exists consult_reply;
create table consult_reply (
    id                           int8,
    consult_id                   int8,
    reply_user_id                int8,
    original_content             varchar,
    content                      varchar,
    create_time                  timestamp,
    update_time                  timestamp,
    del_flag                     varchar,
    primary key (id)
);
comment on table consult_reply is '咨询回复';
comment on column consult_reply.id is '主键ID';
comment on column consult_reply.consult_id is '咨询ID';
comment on column consult_reply.reply_user_id is '回复人ID';
comment on column consult_reply.original_content is '原始回复';
comment on column consult_reply.content is '回复内容';
comment on column consult_reply.create_time is '创建时间';
comment on column consult_reply.update_time is '更新时间';
comment on column consult_reply.del_flag is '删除标志';

-- dt_special_zone  特色专区管理
drop table if exists dt_special_zone;
create table dt_special_zone (
    zone_id                      int8,
    zone_title                   varchar,
    zone_desc                    varchar,
    background_url               varchar,
    banner_url                   varchar,
    sort_order                   int8,
    publish_status               varchar,
    publish_time                 timestamp,
    reserve1                     varchar,
    reserve2                     varchar,
    reserve3                     varchar,
    del_flag                     varchar,
    version                      int8,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp
);
comment on table dt_special_zone is '特色专区管理';
comment on column dt_special_zone.zone_id is '专区主键';
comment on column dt_special_zone.zone_title is '专区标题';
comment on column dt_special_zone.zone_desc is '专区描述';
comment on column dt_special_zone.background_url is '背景图地址';
comment on column dt_special_zone.banner_url is 'Banner图地址（OSS ID）';
comment on column dt_special_zone.sort_order is '序号（排序）';
comment on column dt_special_zone.publish_status is '发布状态（0草稿 1已发布 2已下架）';
comment on column dt_special_zone.publish_time is '发布时间';
comment on column dt_special_zone.reserve1 is '预留字段1';
comment on column dt_special_zone.reserve2 is '预留字段2';
comment on column dt_special_zone.reserve3 is '预留字段3';
comment on column dt_special_zone.del_flag is '删除标志（0代表存在 1代表删除）';
comment on column dt_special_zone.version is '乐观锁版本号';
comment on column dt_special_zone.create_dept is '创建部门';
comment on column dt_special_zone.create_by is '创建人';
comment on column dt_special_zone.create_time is '创建时间';
comment on column dt_special_zone.update_by is '更新人';
comment on column dt_special_zone.update_time is '更新时间';

-- dt_special_zone_product  专区-数据产品关联
drop table if exists dt_special_zone_product;
create table dt_special_zone_product (
    id                           int8,
    zone_id                      int8,
    prod_id                      int8,
    is_recommend                 varchar,
    sort_order                   int8,
    del_flag                     varchar,
    version                      int8,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (id)
);
comment on table dt_special_zone_product is '专区-数据产品关联';
comment on column dt_special_zone_product.id is '主键';
comment on column dt_special_zone_product.zone_id is '专区主键';
comment on column dt_special_zone_product.prod_id is '数据产品主键（data_product.prod_id）';
comment on column dt_special_zone_product.is_recommend is '是否推荐（0否 1是，专区维度）';
comment on column dt_special_zone_product.sort_order is '排序号';
comment on column dt_special_zone_product.del_flag is '删除标志（0代表存在 1代表删除）';
comment on column dt_special_zone_product.version is '乐观锁版本号';
comment on column dt_special_zone_product.create_dept is '创建部门';
comment on column dt_special_zone_product.create_by is '创建人';
comment on column dt_special_zone_product.create_time is '创建时间';
comment on column dt_special_zone_product.update_by is '更新人';
comment on column dt_special_zone_product.update_time is '更新时间';

-- dt_website_banner  数据交易门户Banner配置
drop table if exists dt_website_banner;
create table dt_website_banner (
    banner_id                    int8,
    banner_type                  int4,
    oss_id                       int8,
    banner_name                  varchar(200),
    sort_num                     int4,
    status                       int4,
    del_flag                     char(1),
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp
);
comment on table dt_website_banner is '数据交易门户Banner配置';
comment on column dt_website_banner.banner_id is 'Banner主键ID。';
comment on column dt_website_banner.banner_type is 'Banner类型：1首页、2特色专区、3新闻中心、4公示大厅。';
comment on column dt_website_banner.oss_id is 'Banner图片在公共文件服务中的OSS ID。';
comment on column dt_website_banner.banner_name is 'Banner名称。';
comment on column dt_website_banner.sort_num is '展示排序，数字越小越靠前。';
comment on column dt_website_banner.status is '启用状态：0未启用、1启用。';
comment on column dt_website_banner.del_flag is '逻辑删除标志：0正常、1删除。';
comment on column dt_website_banner.create_dept is '创建部门ID';
comment on column dt_website_banner.create_by is '创建人ID';
comment on column dt_website_banner.create_time is '创建时间';
comment on column dt_website_banner.update_by is '更新人ID';
comment on column dt_website_banner.update_time is '更新时间';

-- dt_website_file_config  数据交易门户协议与模板文件配置
drop table if exists dt_website_file_config;
create table dt_website_file_config (
    file_config_id               int8,
    config_type                  int4,
    config_file_type             int4,
    oss_id                       int8,
    file_name                    varchar(500),
    status                       int4,
    update_name                  varchar(200),
    del_flag                     char(1),
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp
);
comment on table dt_website_file_config is '数据交易门户协议与模板文件配置';
comment on column dt_website_file_config.file_config_id is '文件配置主键ID。';
comment on column dt_website_file_config.config_type is '配置类型：1协议、2模板。';
comment on column dt_website_file_config.config_file_type is '文件类型 协议： 1.用户协议 2.数据交易协议 模板： 1.数据产品交付方式说明模板 2.使用方认证指南模板 3.提供方认证指南模板 4.服务商认证指南模板';
comment on column dt_website_file_config.oss_id is '公共文件服务OSS ID，下载统一调用SysOssController.download';
comment on column dt_website_file_config.file_name is '从公共文件服务元数据取得的原始文件名。';
comment on column dt_website_file_config.status is '启用状态：0未启用、1启用。';
comment on column dt_website_file_config.update_name is '更新人名称快照，更新人ID使用BaseEntity.updateBy。';
comment on column dt_website_file_config.del_flag is '逻辑删除标志：0正常、1删除。';
comment on column dt_website_file_config.create_dept is '创建部门ID';
comment on column dt_website_file_config.create_by is '创建人ID';
comment on column dt_website_file_config.create_time is '创建时间';
comment on column dt_website_file_config.update_by is '更新人ID';
comment on column dt_website_file_config.update_time is '更新时间';

-- dt_website_portal_info  数据交易门户底部信息配置
drop table if exists dt_website_portal_info;
create table dt_website_portal_info (
    info_id                      int8,
    config_key                   varchar(32),
    contact_email                varchar(200),
    contact_phone                varchar(100),
    work_time                    varchar(200),
    contact_address              varchar(1000),
    official_account_oss_id      int8,
    mini_program_oss_id          int8,
    del_flag                     char(1),
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp
);
comment on table dt_website_portal_info is '数据交易门户底部信息配置';
comment on column dt_website_portal_info.info_id is '门户底部信息主键ID。';
comment on column dt_website_portal_info.config_key is '单例配置键，固定为GLOBAL。';
comment on column dt_website_portal_info.contact_email is '联系邮箱。';
comment on column dt_website_portal_info.contact_phone is '联系电话。';
comment on column dt_website_portal_info.work_time is '工作时间。';
comment on column dt_website_portal_info.contact_address is '联系地址。';
comment on column dt_website_portal_info.official_account_oss_id is '微信公众号二维码在公共文件服务中的OSS ID。';
comment on column dt_website_portal_info.mini_program_oss_id is '小程序码在公共文件服务中的OSS ID。';
comment on column dt_website_portal_info.del_flag is '逻辑删除标志：0正常、1删除。';
comment on column dt_website_portal_info.create_dept is '创建部门ID';
comment on column dt_website_portal_info.create_by is '创建人ID';
comment on column dt_website_portal_info.create_time is '创建时间';
comment on column dt_website_portal_info.update_by is '更新人ID';
comment on column dt_website_portal_info.update_time is '更新时间';

-- dt_website_service_fee_config  数据交易平台默认服务费与收款账户配置
drop table if exists dt_website_service_fee_config;
create table dt_website_service_fee_config (
    config_id                    int8,
    config_key                   varchar(32),
    default_fee_rate             numeric(7,4),
    account_name                 varchar(200),
    bank_name                    varchar(300),
    bank_account                 varchar(100),
    del_flag                     char(1),
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp
);
comment on table dt_website_service_fee_config is '数据交易平台默认服务费与收款账户配置';
comment on column dt_website_service_fee_config.config_id is '服务费配置主键ID。';
comment on column dt_website_service_fee_config.config_key is '单例配置键，固定为GLOBAL。';
comment on column dt_website_service_fee_config.default_fee_rate is '订单默认服务费收费比例，单位为百分比。';
comment on column dt_website_service_fee_config.account_name is '收款户名。';
comment on column dt_website_service_fee_config.bank_name is '开户银行。';
comment on column dt_website_service_fee_config.bank_account is '银行账号。';
comment on column dt_website_service_fee_config.del_flag is '逻辑删除标志：0正常、1删除。';
comment on column dt_website_service_fee_config.create_dept is '创建部门ID';
comment on column dt_website_service_fee_config.create_by is '创建人ID';
comment on column dt_website_service_fee_config.create_time is '创建时间';
comment on column dt_website_service_fee_config.update_by is '更新人ID';
comment on column dt_website_service_fee_config.update_time is '更新时间';

-- news_info  新闻
drop table if exists news_info;
create table news_info (
    info_id                      int8,
    category                     varchar,
    news_title                   varchar,
    cover_img                    varchar,
    cover_video                  varchar,
    attachment                   varchar,
    author                       varchar,
    news_summary                 varchar,
    news_content                 varchar,
    news_source                  varchar,
    sort_num                     int8,
    publish_status               varchar,
    view_count                   int8,
    del_flag                     varchar,
    publish_time                 timestamp,
    create_dept                  int8,
    create_by                    int8,
    create_time                  timestamp,
    update_by                    int8,
    update_time                  timestamp,
    primary key (info_id)
);
comment on table news_info is '新闻';
comment on column news_info.info_id is '主键ID';
comment on column news_info.category is '分类';
comment on column news_info.news_title is '新闻标题';
comment on column news_info.cover_img is '封面图片';
comment on column news_info.cover_video is '封面视频';
comment on column news_info.attachment is '附件';
comment on column news_info.author is '作者';
comment on column news_info.news_summary is '新闻摘要';
comment on column news_info.news_content is '新闻正文';
comment on column news_info.news_source is '新闻来源';
comment on column news_info.sort_num is '排序值';
comment on column news_info.publish_status is '上架状态：0未上架，1已上架';
comment on column news_info.view_count is '浏览量';
comment on column news_info.del_flag is '删除标志';
comment on column news_info.publish_time is '发布时间';
comment on column news_info.create_dept is '创建部门';
comment on column news_info.create_by is '创建人';
comment on column news_info.create_time is '创建时间';
comment on column news_info.update_by is '更新人';
comment on column news_info.update_time is '更新时间';

-- search_keyword  用户搜索关键词
drop table if exists search_keyword;
create table search_keyword (
    id                           int8,
    type                         int4,
    keyword                      varchar,
    user_id                      int8,
    create_time                  timestamp,
    update_time                  timestamp,
    del_flag                     varchar,
    primary key (id)
);
comment on table search_keyword is '用户搜索关键词';
comment on column search_keyword.id is '主键';
comment on column search_keyword.type is '类型，1-数据产品，2-数据资源';
comment on column search_keyword.keyword is '关键词';
comment on column search_keyword.user_id is '用户ID';
comment on column search_keyword.create_time is '创建时间';
comment on column search_keyword.update_time is '更新时间';
comment on column search_keyword.del_flag is '删除标志';
