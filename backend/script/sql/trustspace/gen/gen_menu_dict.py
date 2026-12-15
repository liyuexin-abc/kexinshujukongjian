#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
山西（太原）可信数据空间 · 二期 — 菜单 / 按钮权限 / 角色 / 字典 SQL 生成器

用途：
  统一维护三端菜单树、按钮权限字符、8 个系统角色及其默认权限矩阵、全部业务字典，
  同一份 MENUS / DICTS 源一次产出两套 SQL（PostgreSQL / KingbaseES 兼容）：
    ① 项目库输出（CI / 过渡用）：trustspace/04_menu_role.sql、trustspace/05_dict.sql  —— 短 ID 2000~3999 / 11~17 / 2001~
    ② 一期库交付输出（R12 起以此为准）：phase1/04_phase1_menu_role.sql、phase1/05_phase1_dict.sql
       - 菜单 / 按钮 ID = P1_MENU_BASE(2130300000000000000) + 短 ID（可逆对账）；顶级「生态管理」复用一期已有
         menu_id 2129884137703661570（path ecosystem / remark 保留，仅 update 名称 / 图标 / 顺序）；
       - 角色 role_id 默认保持 11~17（SQL 内含 DO 守卫：被一期占用即报错中止）；环境变量 P1_ROLE_ID_MODE=offset
         时改为 P1_ROLE_BASE(2130400000000000000) + 11~17；
       - 字典 dict_id / dict_code = P1_DICT_BASE(2130500000000000000) + 短 ID；
       - 全部 delete-then-insert，范围只限二期 ID 段与 7 个 ts_* 角色，不触碰一期原有行（sys_user_role 也不删）；
       - ts_seller / ts_service_provider 在一期库按 Excel #10「使能菜单项」收敛为最小菜单集（上架 + 我的任务 + 消息）。
  Worker 新增按钮权限时：只允许在本文件对应模块的 BUTTONS 列表追加，再重新生成；禁止手改 SQL。

菜单 ID 分段（预留，禁止跨段）：
  2000–2099 行业空间端 根 / 工作台 / 行业空间管理
  2100–2199 行业空间端 上架
  2200–2299 行业空间端 运营资源库
  2300–2399 行业空间端 生态管理
  2400–2499 行业空间端 经营分析
  3000–3099 生态管理端 根 / 工作台
  3100–3199 生态管理端 需求域
  3200–3299 生态管理端 支撑
  3300–3399 生态管理端 商机管理
  按钮 ID = 页面 ID * 100 + 序号（如 2011 页面的按钮为 201101…）

角色 ID：11 管理员 / 12 操作员 / 13 客户经理 / 14 部门负责人 / 15 卖方 / 16 服务商 / 17 用户端
（超级管理员沿用 RuoYi role_id=1 superadmin，拥有全部菜单，无需写 sys_role_menu）

版本：v2.1.0-r12   创建：AI研发   日期：2026-12-11
修改记录：
  2026-12-15 R12 WB：新增一期库交付输出（phase1/04、05），项目库输出降级为 CI / 过渡用；新增字典 ts_source_channel
"""
import os

OUT_DIR = os.path.join(os.path.dirname(__file__), '..')
P1_OUT_DIR = os.path.join(os.path.dirname(__file__), '..', '..', 'phase1')
NOW = "'2026-12-11 00:00:00'"
P1_NOW = "'2026-12-15 00:00:00'"

# ----------------------------------------------------------------------------
# 一期库交付常量（R12 WB）
# ----------------------------------------------------------------------------
P1_MENU_BASE = 2130300000000000000     # 一期库菜单 / 按钮 ID 偏移（一期雪花 ID 已用段 2120~2130226…，本段 2130300… 不碰撞）
P1_ROLE_BASE = 2130400000000000000     # P1_ROLE_ID_MODE=offset 时的角色 ID 偏移
P1_DICT_BASE = 2130500000000000000     # 一期库 dict_id / dict_code 偏移
P1_ECO_ROOT_ID = 2129884137703661570   # 一期已有顶级「生态管理端」(path ecosystem)，复用为二期顶级「生态管理」
P1_ECO_ROOT_SHORT = 3000               # 对应二期短 ID
P1_ECO_CHILD_ORDER_OFFSET = 10         # 生态管理根下二期二级目录 order 后移，排在一期原有「需求库」(order 2) 之后
P1_SPACE_SHELL = 'trustspace/spaceAdmin/SpaceShell'   # 行业空间下五个二级目录的壳组件（WC 提供）
P1_ROOT_ICON = {2000: 'workbenchOperation', 3000: 'fuwushang'}  # 一期前端 svg 图标集（assets/icons/svg）里实际存在的图标
P1_ROOT_ORDER = {2000: 1, 3000: 2}
P1_OSS_BUTTONS = [  # 一期 sys_menu 仅有 system:oss:list，二期附件上传所需三个按钮权限挂到一期「文件管理」菜单下（parent 由 perms 反查）
    (1600, '文件查询', 'system:oss:query'),
    (1601, '文件上传', 'system:oss:upload'),
    (1602, '文件下载', 'system:oss:download'),
]
SELLER_MIN_PAGES = {2102, 2305, 2306, 3002}  # Excel #10 使能菜单项：上架管理 / 消息中心 / 任务协同 + 我的任务（R12）

# ----------------------------------------------------------------------------
# 角色
# ----------------------------------------------------------------------------
ROLES = [
    # id, name, key, sort, data_scope(1 全部 2 自定义 3 本部门 4 本部门及以下 5 仅本人), remark
    (11, '管理员',     'ts_admin',           11, '1', '被分配到的菜单与数据，空间创建管理可审核'),
    (12, '操作员',     'ts_operator',        12, '1', '与管理员一致'),
    (13, '客户经理',   'ts_account_manager', 13, '5', '创建子空间、跟踪本人申请，只创建不审核'),
    (14, '部门负责人', 'ts_dept_leader',     14, '4', '与客户经理一致，范围含本部门创建的空间'),
    (15, '卖方',       'ts_seller',          15, '5', '只有上架管理，仅本人主体上架的对象'),
    (16, '服务商',     'ts_service_provider',16, '5', '与卖方一致'),
    (17, '用户端',     'ts_portal_user',     17, '5', '仅在门户内可用，预览公开数据、发布需求，不进运营平台'),
]
ADMIN_LIKE = {11, 12}        # 管理员 / 操作员：全部审核与运营菜单
MANAGER_LIKE = {13, 14}      # 客户经理 / 部门负责人
SELLER_LIKE = {15, 16}       # 卖方 / 服务商
ALL_STAFF = ADMIN_LIKE | MANAGER_LIKE
SYS_EXTRA_MENUS = (1600, 1601, 1602)  # RuoYi: system:oss:query（ImageUpload 回显 listByIds）/ upload / download（见 gen_menu 末尾）

# ----------------------------------------------------------------------------
# 菜单树
# 每个页面：(id, name, path, component, perms, icon, order, roles, buttons)
# buttons: [(seq, name, perm_suffix, roles)]  → perms = module:page:suffix
# roles 为可见该菜单 / 按钮的角色集合（不含超管）
# ----------------------------------------------------------------------------
MENUS = []

def dir_menu(mid, name, parent, path, icon, order, roles):
    MENUS.append(dict(id=mid, name=name, parent=parent, path=path, component=None,
                      type='M', perms=None, icon=icon, order=order, roles=roles))

def page(mid, name, parent, path, component, perms, icon, order, roles, buttons, visible='0'):
    # visible：sys_menu.visible（'0' 显示 / '1' 隐藏）；R7 W1 F-5：2101 审批页并入 P07 后保留权限码但隐藏菜单
    MENUS.append(dict(id=mid, name=name, parent=parent, path=path, component=component,
                      type='C', perms=perms, icon=icon, order=order, roles=roles, visible=visible))
    base = perms.rsplit(':', 1)[0]
    for seq, bname, suffix, broles in buttons:
        MENUS.append(dict(id=mid * 100 + seq, name=bname, parent=mid, path='', component=None,
                          type='F', perms=f'{base}:{suffix}', icon='#', order=seq, roles=broles))

# ============================ 行业空间端 ============================
dir_menu(2000, '行业空间', 0, 'space-admin', 'monitor', 10, ALL_STAFF | SELLER_LIKE)

page(2001, '工作台', 2000, 'workbench', 'trustspace/spaceAdmin/workbench/index', 'ts:workbench:list', 'dashboard', 1,
     ALL_STAFF | SELLER_LIKE, [
         (1, '查看指标卡', 'metrics', ALL_STAFF),
         (2, '切换统计周期', 'period', ALL_STAFF),
         (3, '查看待办', 'todo', ALL_STAFF | SELLER_LIKE),
         (4, '进入待办办理页', 'todoEnter', ALL_STAFF | SELLER_LIKE),
         (5, '批量办理待办', 'todoBatch', ADMIN_LIKE),
         (6, '进入其他端', 'crossEnd', ALL_STAFF),
     ])

dir_menu(2010, '行业空间管理', 2000, 'space', 'tree', 2, ALL_STAFF)
page(2011, '子空间总览', 2010, 'overview', 'trustspace/spaceAdmin/space/overview/index', 'ts:space:list', 'tree-table', 1,
     ALL_STAFF, [
         (1, '查看子空间列表', 'query', ALL_STAFF),
         (2, '进入子空间运营中心', 'enter', ALL_STAFF),
         (3, '切换门户预览', 'preview', ALL_STAFF),
         (4, '导出子空间名单', 'export', ADMIN_LIKE | {14}),
         (5, '发起子空间创建申请', 'apply', ALL_STAFF),
         (6, '停用/启用子空间', 'toggle', ADMIN_LIKE),
     ])
page(2012, '空间创建申请', 2010, 'apply', 'trustspace/spaceAdmin/space/apply/index', 'ts:spaceApply:list', 'form', 2,
     ALL_STAFF, [
         (1, '查看申请列表', 'query', ALL_STAFF),
         (2, '提交子空间创建申请', 'add', ALL_STAFF),
         (3, '编辑申请/保存草稿', 'edit', ALL_STAFF),
         (4, '上传运营方案附件', 'upload', ALL_STAFF),
         (5, '查看申请详情', 'detail', ALL_STAFF),
         (6, '审核通过', 'approve', ADMIN_LIKE),
         (7, '驳回申请', 'reject', ADMIN_LIKE),
         (8, '撤回申请', 'withdraw', ALL_STAFF),
         (9, '删除草稿', 'remove', ALL_STAFF),
     ])
# ---- W1 负责：2013/2014/2101/2102（buttons 末尾追加，勿改已有编号） ----
page(2013, '门户配置', 2010, 'portal-config', 'trustspace/spaceAdmin/space/portalConfig/index', 'ts:portalConfig:list', 'edit', 3,
     ALL_STAFF, [
         (1, '查看门户配置项', 'query', ALL_STAFF),
         (2, '保存门户配置', 'edit', ADMIN_LIKE | {14}),
         (3, '上传门户图', 'upload', ADMIN_LIKE | {14}),
         (4, '勾选推荐数仓', 'recommend', ADMIN_LIKE | {14}),
         (5, '预览门户效果', 'preview', ALL_STAFF),
     ])
# ---- 阶段 C.5（架构师）：F-3 子空间新闻；R7 W1：独立管理页 views/spaceAdmin/space/news/index.vue ----
page(2015, '子空间新闻', 2010, 'space-news', 'trustspace/spaceAdmin/space/news/index', 'ts:spaceNews:list', 'documentation', 9,
     ALL_STAFF, [
         (1, '查看新闻', 'query', ALL_STAFF),
         (2, '新增新闻', 'add', ADMIN_LIKE | {14}),
         (3, '编辑新闻', 'edit', ADMIN_LIKE | {14}),
         (4, '发布 / 下线新闻', 'publish', ADMIN_LIKE | {14}),
         (5, '置顶新闻', 'top', ADMIN_LIKE | {14}),
         (6, '删除新闻', 'remove', ADMIN_LIKE | {14}),
     ])
page(2014, '子空间运营中心', 2010, 'operation-center', 'trustspace/spaceAdmin/space/operationCenter/index', 'ts:opCenter:list', 'international', 4,
     ALL_STAFF, [
         (1, '查看空间概览', 'query', ALL_STAFF),
         (2, '切换空间', 'switch', ALL_STAFF),
         (3, '跳转各模块', 'jump', ALL_STAFF),
         (4, '空间成员管理', 'member', ADMIN_LIKE | {14}),
         (5, '查看行业预置模板', 'template', ALL_STAFF),
         (6, '处理咨询意向', 'consult', ADMIN_LIKE | {14}),   # R5 台账 W2-R4-6：P05 咨询/订购意向页签（list + reply）
     ])

dir_menu(2100, '上架', 2000, 'shelf', 'shopping', 3, ALL_STAFF | SELLER_LIKE)
# ---- R7 W1 F-5：P06 并入 P07。菜单 2101 保留（9 个 ts:shelfAudit:* 权限码后端 @SaCheckPermission 与待办 perms 在用，不得改名），改为隐藏菜单 ----
page(2101, '上下架审批（已并入上架管理）', 2100, 'audit', 'trustspace/spaceAdmin/shelf/manage/index', 'ts:shelfAudit:list', 'checkbox', 1,
     ADMIN_LIKE, [
         (1, '查看审批队列', 'query', ADMIN_LIKE),
         (2, '审批通过', 'approve', ADMIN_LIKE),
         (3, '审批驳回', 'reject', ADMIN_LIKE),
         (4, '批量审批', 'batch', ADMIN_LIKE),
         (5, '查看需求审核队列', 'demandQuery', ADMIN_LIKE),
         (6, '审核通过需求', 'demandApprove', ADMIN_LIKE),
         (7, '驳回需求', 'demandReject', ADMIN_LIKE),
         (8, '下架需求', 'demandOffline', ADMIN_LIKE),
         (9, '导出审批清单', 'export', ADMIN_LIKE),
     ], visible='1')
page(2102, '上架管理', 2100, 'manage', 'trustspace/spaceAdmin/shelf/manage/index', 'ts:shelf:list', 'list', 2,
     ALL_STAFF | SELLER_LIKE, [
         (1, '查看已上架对象列表', 'query', ALL_STAFF | SELLER_LIKE),
         (2, '检索一期已上架对象', 'search', ALL_STAFF | SELLER_LIKE),
         (3, '发起上架（单个）', 'add', ALL_STAFF | SELLER_LIKE),
         (4, '发起上架（批量）', 'batchAdd', ALL_STAFF | SELLER_LIKE),
         (5, '发起下架申请', 'offline', ALL_STAFF | SELLER_LIKE),
         (6, '查看在架详情', 'detail', ALL_STAFF | SELLER_LIKE),
         (7, '导出上架清单', 'export', ALL_STAFF),
         (8, '上架数据需求', 'demandAdd', ALL_STAFF),
     ])

# ---- 架构师负责：2200–2203 ----
dir_menu(2200, '运营资源库', 2000, 'reslib', 'documentation', 4, ALL_STAFF)
page(2201, '数据资源目录', 2200, 'resource', 'trustspace/spaceAdmin/reslib/resource/index', 'ts:resource:list', 'table', 1,
     ALL_STAFF, [
         (1, '检索资源', 'query', ALL_STAFF),
         (2, '查看资源详情', 'detail', ALL_STAFF),
     ])
page(2202, '数据产品目录', 2200, 'product', 'trustspace/spaceAdmin/reslib/product/index', 'ts:product:list', 'component', 2,
     ALL_STAFF, [
         (1, '检索产品', 'query', ALL_STAFF),
         (2, '查看产品详情', 'detail', ALL_STAFF),
         (3, '维护热度标签', 'heatTag', ADMIN_LIKE | {14}),
     ])
page(2203, '场景解决方案', 2200, 'solution', 'trustspace/spaceAdmin/reslib/solution/index', 'ts:solution:list', 'star', 3,
     ALL_STAFF, [
         (1, '查看方案列表', 'query', ALL_STAFF),
         (2, '新建场景方案', 'add', ALL_STAFF),
         (3, '编辑场景方案', 'edit', ALL_STAFF),
         (4, '发布方案', 'publish', ADMIN_LIKE | {14}),
         (5, '下架方案', 'offline', ADMIN_LIKE | {14}),
         (6, '引用方案到需求', 'reference', ALL_STAFF),
         (7, '删除草稿', 'remove', ALL_STAFF),
     ])

# ---- W3 负责：2300–2306 ----
dir_menu(2300, '生态管理', 2000, 'eco', 'peoples', 5, ALL_STAFF | SELLER_LIKE)
page(2301, '入驻与资质审核', 2300, 'entry', 'trustspace/spaceAdmin/eco/entry/index', 'ts:partnerApply:list', 'validCode', 1,
     ALL_STAFF, [
         (1, '查看入驻申请列表', 'query', ALL_STAFF),
         (2, '查看入驻详情', 'detail', ALL_STAFF),
         (3, '查看资质材料', 'viewQual', ALL_STAFF),
         (4, '下载资质附件', 'downloadQual', ADMIN_LIKE),
         (5, '审核通过', 'approve', ADMIN_LIKE),
         (6, '驳回申请', 'reject', ADMIN_LIKE),
         (7, '录入入驻申请（招商）', 'add', ALL_STAFF),
     ])
page(2302, '伙伴档案', 2300, 'partner', 'trustspace/spaceAdmin/eco/partner/index', 'ts:partner:list', 'user', 2,
     ALL_STAFF, [
         (1, '查看伙伴列表', 'query', ALL_STAFF),
         (2, '查看伙伴档案详情', 'detail', ALL_STAFF),
         (3, '查看联系方式明文', 'viewContact', ADMIN_LIKE),
         (4, '编辑伙伴档案', 'edit', ADMIN_LIKE),
         (5, '调整伙伴分级', 'level', ADMIN_LIKE),
         (6, '导出伙伴名单', 'export', ADMIN_LIKE | {14}),
         (7, '账号权限管理', 'account', ADMIN_LIKE),
     ])
page(2303, '生态能力目录', 2300, 'capability', 'trustspace/spaceAdmin/eco/capability/index', 'ts:ecoCapability:list', 'skill', 3,
     ALL_STAFF, [
         (1, '查看能力目录', 'query', ALL_STAFF),
         (2, '查看能力档案', 'detail', ALL_STAFF),
         (3, '登记能力', 'add', ALL_STAFF),
         (4, '编辑能力', 'edit', ADMIN_LIKE),
         (5, '启用/停用', 'toggle', ADMIN_LIKE),
     ])
page(2304, '伙伴管理', 2300, 'partner-manage', 'trustspace/spaceAdmin/eco/partnerManage/index', 'ts:partnerManage:list', 'people', 4,
     ALL_STAFF, [
         (1, '查看伙伴状态列表', 'query', ALL_STAFF),
         (2, '维护伙伴合作状态', 'status', ADMIN_LIKE),
         (3, '查看合作记录', 'record', ALL_STAFF),
         (4, '录入评级/贡献', 'rating', ADMIN_LIKE),
     ])
page(2305, '消息中心', 2300, 'message', 'trustspace/spaceAdmin/eco/message/index', 'ts:message:list', 'message', 5,
     ALL_STAFF | SELLER_LIKE, [
         # R12 WB（2026-12-15）：用户端 17 只授 query / read 两个按钮权限、不授页面菜单（PRD：用户端不进运营平台，F 型不生成路由）；
         # 原因：入驻审核结果 AUDIT_RESULT 发给门户申请人（TsPartnerApplyServiceImpl.sendToUsers），门户读 /trustspace/message/list 曾 403
         (1, '查看消息列表', 'query', ALL_STAFF | SELLER_LIKE | {17}),
         (2, '标记已读', 'read', ALL_STAFF | SELLER_LIKE | {17}),
         (3, '跳转业务详情', 'jump', ALL_STAFF | SELLER_LIKE),
         (4, '发布通知', 'publish', ADMIN_LIKE),
     ])
page(2306, '任务协同', 2300, 'task', 'trustspace/spaceAdmin/eco/task/index', 'ts:task:list', 'job', 6,
     ALL_STAFF | SELLER_LIKE, [
         (1, '查看任务列表', 'query', ALL_STAFF | SELLER_LIKE),
         (2, '分派任务', 'assign', ADMIN_LIKE | {14}),
         (3, '转交任务', 'transfer', ADMIN_LIKE | {14}),
         (4, '查看交付物', 'viewDeliverable', ALL_STAFF | SELLER_LIKE),
         (5, '验收通过', 'pass', ADMIN_LIKE | {14}),
         (6, '驳回交付物', 'reject', ADMIN_LIKE | {14}),
         (7, '受理任务', 'accept', SELLER_LIKE),
         (8, '上传交付物', 'upload', SELLER_LIKE),
         (9, '提交验收', 'submit', SELLER_LIKE),
         (10, '进入伙伴门户预览', 'preview', ADMIN_LIKE),
         (11, '逾期扫描', 'scan', ADMIN_LIKE),
     ])

# ---- W6 负责：2400–2404（波次 2） ----
dir_menu(2400, '经营分析', 2000, 'analysis', 'chart', 6, ALL_STAFF)
page(2401, '生态经营总览', 2400, 'cockpit', 'trustspace/spaceAdmin/analysis/cockpit/index', 'ts:cockpit:list', 'dashboard', 1,
     ALL_STAFF, [
         (1, '查看总览指标', 'query', ALL_STAFF),
         (2, '切换周期/维度', 'period', ALL_STAFF),
         (3, '下钻到明细列表', 'drill', ALL_STAFF),
         (4, '手动重算', 'rebuild', ADMIN_LIKE),
     ])
page(2402, '深度专题分析', 2400, 'topic', 'trustspace/spaceAdmin/analysis/topic/index', 'ts:topic:list', 'search', 2,
     ALL_STAFF, [
         (1, '查看专题', 'query', ALL_STAFF),
         (2, '下钻明细', 'drill', ALL_STAFF),
         (3, '导出专题数据', 'export', ADMIN_LIKE | {14}),
     ])
page(2403, '规模与增长', 2400, 'scale', 'trustspace/spaceAdmin/analysis/scale/index', 'ts:scale:list', 'rate', 3,
     ALL_STAFF, [
         (1, '查看增长指标', 'query', ALL_STAFF),
         (2, '查看重点伙伴排行', 'rank', ALL_STAFF),
         (3, '维护经营目标', 'target', ADMIN_LIKE),
     ])
page(2404, '报告中心', 2400, 'report', 'trustspace/spaceAdmin/analysis/report/index', 'ts:report:list', 'excel', 4,
     ALL_STAFF, [
         (1, '查看报告列表', 'query', ALL_STAFF),
         (2, '生成报告', 'generate', ADMIN_LIKE | {14}),
         (3, '下载报告', 'download', ALL_STAFF),
         (4, '删除报告', 'remove', ADMIN_LIKE),
         (5, '查看生成进度/重试', 'retry', ADMIN_LIKE | {14}),
         (6, '报告预览', 'preview', ALL_STAFF),
     ])

# ============================ 生态管理端 ============================
dir_menu(3000, '生态管理', 0, 'ecosystem', 'peoples', 11, ALL_STAFF | SELLER_LIKE)  # R12：path 与一期顶级「生态管理端」一致；卖方 / 服务商可见（挂「我的任务」）
page(3001, '工作台', 3000, 'workbench', 'trustspace/ecoAdmin/workbench/index', 'ts:ecoWorkbench:list', 'dashboard', 1,
     ALL_STAFF, [
         (1, '查看业务核心指标', 'metrics', ALL_STAFF),
         (2, '查看待办', 'todo', ALL_STAFF),
         (3, '进入待办办理页', 'todoEnter', ALL_STAFF),
         (4, '批量办理待办', 'todoBatch', ADMIN_LIKE | {14}),
         (5, '进入其他端', 'crossEnd', ALL_STAFF),
     ])

# R12：伙伴侧「我的任务」从旧应用静态 hidden 路由改为菜单页（ts_todo / ts_message 的 route_path = /ecosystem/task/my）；
#      卖方 / 服务商可见（Excel #10 使能菜单项之一），内部员工隐藏（员工走 行业空间 › 生态管理 › 任务协同）。按钮权限复用 2306 的 ts:task:*。
page(3002, '我的任务', 3000, 'task/my', 'trustspace/ecoAdmin/task/my/index', 'ts:myTask:list', 'job', 9, SELLER_LIKE, [])

# ---- W4 负责：3100–3104 ----
dir_menu(3100, '需求域', 3000, 'demand', 'clipboard', 2, ALL_STAFF)
page(3101, '需求库', 3100, 'library', 'trustspace/ecoAdmin/demand/library/index', 'ts:demand:list', 'documentation', 1,
     ALL_STAFF, [
         (1, '查看需求库', 'query', ALL_STAFF),
         (2, '录入客户需求', 'add', ALL_STAFF),
         (3, '编辑需求', 'edit', ALL_STAFF),
         (4, '删除需求', 'remove', ALL_STAFF),  # 架构师 R2 决策：客户经理可删本人草稿，归属校验在 Service
         (5, '需求跟进', 'follow', ALL_STAFF),
         (6, '发布到需求超市', 'publish', ALL_STAFF),
         (7, '需求匹配', 'match', ALL_STAFF),
         (8, '发起咨询', 'consult', ALL_STAFF),
         (9, '转为线索', 'toClue', ALL_STAFF),
         (10, '关闭需求', 'close', ALL_STAFF),
     ])
page(3102, '需求超市', 3100, 'market', 'trustspace/ecoAdmin/demand/market/index', 'ts:demandMarket:list', 'shopping', 2,
     ALL_STAFF, [
         (1, '查看需求超市', 'query', ALL_STAFF),
         (2, '认领需求', 'claim', ALL_STAFF),
         (3, '释放认领', 'release', ALL_STAFF),  # 架构师 R2 决策：客户经理可释放本人认领，归属校验在 Service
     ])
page(3103, '需求洞察', 3100, 'insight', 'trustspace/ecoAdmin/demand/insight/index', 'ts:insight:list', 'chart', 3,
     ALL_STAFF, [
         (1, '查看洞察', 'query', ALL_STAFF),
         (2, '查看领域需求明细', 'detail', ALL_STAFF),
         (3, '生成需求热点分析报告', 'report', ADMIN_LIKE | {14}),
     ])
page(3104, '客户需求画像', 3100, 'customer', 'trustspace/ecoAdmin/demand/customer/index', 'ts:customerProfile:list', 'user', 4,
     ALL_STAFF, [
         (1, '查看画像列表', 'query', ALL_STAFF),
         (2, '查看画像详情', 'detail', ALL_STAFF),
         (3, '刷新画像', 'refresh', ADMIN_LIKE | {14}),
     ])

# ---- W4 负责：3200–3202 ----
dir_menu(3200, '支撑', 3000, 'support', 'tool', 3, ALL_STAFF)
page(3201, '能力资源库', 3200, 'capability', 'trustspace/ecoAdmin/support/capability/index', 'ts:capability:list', 'skill', 1,
     ALL_STAFF, [
         (1, '查看能力库', 'query', ALL_STAFF),
         (2, '登记能力', 'add', ALL_STAFF),
         (3, '编辑能力', 'edit', ALL_STAFF),
         (4, '启用/停用', 'toggle', ADMIN_LIKE | {14}),
         (5, '查看能力详情', 'detail', ALL_STAFF),
         (6, '查看联系方式明文', 'viewContact', ALL_STAFF),
     ])
page(3202, '知识体系支撑', 3200, 'knowledge', 'trustspace/ecoAdmin/support/knowledge/index', 'ts:knowledge:list', 'education', 2,
     ALL_STAFF, [
         (1, '查看知识列表', 'query', ALL_STAFF),
         (2, '发布知识', 'add', ALL_STAFF),
         (3, '编辑知识', 'edit', ALL_STAFF),
         (4, '删除知识', 'remove', ADMIN_LIKE | {14}),
         (5, '置顶', 'top', ADMIN_LIKE | {14}),
         (6, '查看详情', 'detail', ALL_STAFF),
         (7, '下载附件', 'download', ALL_STAFF),
     ])

# ---- W5 负责：3300–3307 ----
dir_menu(3300, '商机管理', 3000, 'crm', 'money', 4, ALL_STAFF)
page(3301, '线索管理', 3300, 'clue', 'trustspace/ecoAdmin/crm/clue/index', 'ts:clue:list', 'guide', 1,
     ALL_STAFF, [
         (1, '查看线索', 'query', ALL_STAFF),
         (2, '登记线索', 'add', ALL_STAFF),
         (3, '编辑线索', 'edit', ALL_STAFF),
         (4, '线索跟进', 'follow', ALL_STAFF),
         (5, '转为商机', 'toOpportunity', ALL_STAFF),
         (6, '标记失效', 'invalid', ALL_STAFF),
         (7, '改派负责人', 'reassign', ADMIN_LIKE | {14}),
         (8, '查看详情', 'detail', ALL_STAFF),
     ])
page(3302, '商机管理', 3300, 'opportunity', 'trustspace/ecoAdmin/crm/opportunity/index', 'ts:opportunity:list', 'money', 2,
     ALL_STAFF, [
         (1, '查看商机', 'query', ALL_STAFF),
         (2, '新建商机', 'add', ALL_STAFF),
         (3, '编辑商机', 'edit', ALL_STAFF),
         (4, '商机跟进/阶段推进', 'push', ALL_STAFF),
         (5, '关联订单', 'linkOrder', ALL_STAFF),
         (6, '查看详情', 'detail', ALL_STAFF),
         (7, '看板视图', 'board', ALL_STAFF),
         (8, '改派负责人', 'reassign', ADMIN_LIKE | {14}),  # 架构师 R2 决策：商机独立权限字符，不再复用 ts:clue:reassign
     ])
page(3303, '业绩分析', 3300, 'performance', 'trustspace/ecoAdmin/crm/performance/index', 'ts:performance:list', 'chart', 3,
     ALL_STAFF, [
         (1, '查看业绩分析', 'query', ALL_STAFF),
         (2, '导出', 'export', ADMIN_LIKE | {14}),
     ])
page(3304, '多维分析看板', 3300, 'dashboard', 'trustspace/ecoAdmin/crm/dashboard/index', 'ts:crmDashboard:list', 'monitor', 4,
     ALL_STAFF, [
         (1, '查看看板', 'query', ALL_STAFF),
         (2, '导出', 'export', ADMIN_LIKE | {14}),
     ])
page(3305, '项目管理', 3300, 'project', 'trustspace/ecoAdmin/crm/project/index', 'ts:project:list', 'tree-table', 5,
     ALL_STAFF, [
         (1, '查看项目', 'query', ALL_STAFF),
         (2, '新建项目', 'add', ALL_STAFF),
         (3, '编辑项目', 'edit', ALL_STAFF),
         (4, '新建计划/里程碑', 'plan', ALL_STAFF),
         (5, '周报填报', 'weekly', ALL_STAFF),
         (6, '添加交付物', 'deliverable', ALL_STAFF),
         (7, '添加沟通纪要', 'minutes', ALL_STAFF),
         (8, '发起验收', 'acceptance', ALL_STAFF),
         (9, '查看详情', 'detail', ALL_STAFF),
         (10, '终止项目', 'terminate', ADMIN_LIKE | {14}),
         (11, '超期扫描', 'scan', ADMIN_LIKE),
     ])
page(3306, '交付与结项', 3300, 'acceptance', 'trustspace/ecoAdmin/crm/acceptance/index', 'ts:projectClose:list', 'checkbox', 6,
     ALL_STAFF, [
         (1, '查看待结项', 'query', ALL_STAFF),
         (2, '发起结项', 'close', ALL_STAFF),
         (3, '确认验收/结项', 'confirm', ADMIN_LIKE | {14}),
         (4, '查看详情', 'detail', ALL_STAFF),
     ])
page(3307, '项目统计', 3300, 'project-stat', 'trustspace/ecoAdmin/crm/projectStat/index', 'ts:projectStat:list', 'chart', 7,
     ALL_STAFF, [
         (1, '查看项目统计', 'query', ALL_STAFF),
         (2, '下钻', 'drill', ALL_STAFF),
         (3, '导出 Excel', 'export', ADMIN_LIKE | {14}),
     ])

# ----------------------------------------------------------------------------
# 字典
# ----------------------------------------------------------------------------
DICTS = [
    # (dict_type, dict_name, [(value, label, css_class)])
    ('ts_industry', '所属行业', [('FIN', '金融', 'primary'), ('CUL', '文旅', 'success'), ('MED', '医疗健康', 'danger'),
                                ('IND', '工业能源', 'warning'), ('GEO', '地理时空', 'info'), ('MET', '气象', 'primary'),
                                ('LOG', '物流运输', 'success')]),
    ('ts_space_status', '空间状态', [('DRAFT', '草稿', 'info'), ('PENDING', '待审批', 'warning'),
                                    ('EFFECTIVE', '已生效', 'success'), ('DISABLED', '已停用', 'danger')]),
    ('ts_approve_status', '审批状态', [('UNSUBMITTED', '未提交', 'info'), ('APPROVING', '审批中', 'warning'),
                                      ('APPROVED', '通过', 'success'), ('REJECTED', '驳回', 'danger')]),
    ('ts_space_apply_status', '空间申请状态', [('DRAFT', '草稿', 'info'), ('PENDING', '待审批', 'warning'),
                                             ('APPROVED', '已通过', 'success'), ('REJECTED', '已驳回', 'danger'),
                                             ('WITHDRAWN', '已撤回', 'info')]),
    ('ts_stat_period', '统计周期', [('TODAY', '今日', ''), ('7D', '近 7 天', ''), ('30D', '近 30 天', ''),
                                   ('90D', '近 90 天', ''), ('THIS_WEEK', '本周', ''), ('THIS_MONTH', '本月', ''),
                                   ('THIS_QUARTER', '本季', ''), ('YEAR', '本年', ''), ('CUSTOM', '自定义', '')]),
    ('ts_member_role', '空间成员角色', [('SPACE_ADMIN', '空间管理员', 'danger'), ('OPERATOR', '操作员', 'primary'),
                                      ('VIEWER', '只读', 'info')]),
    ('ts_shelf_obj_type', '上架对象类型', [('RESOURCE', '数据资源', 'primary'), ('PRODUCT', '数据产品', 'success'),
                                         ('DEMAND', '数据需求', 'warning')]),
    ('ts_apply_type', '上下架申请类型', [('ON', '上架', 'success'), ('OFF', '下架', 'danger')]),
    ('ts_audit_status', '审核状态', [('PENDING', '待审批', 'warning'), ('APPROVED', '通过', 'success'),
                                    ('REJECTED', '驳回', 'danger')]),
    ('ts_shelf_status', '在架状态', [('ON', '在架', 'success'), ('OFF', '下架', 'info'),
                                    ('AUDITING', '审批中', 'warning'), ('EXPIRED', '已过期', 'danger')]),
    ('ts_resource_type', '资源类型', [('DATASET', '数据集', 'primary'), ('API', 'API', 'success'), ('FILE', '文件', 'info')]),
    ('ts_update_freq', '更新频率', [('REALTIME', '实时', ''), ('DAILY', '日', ''), ('WEEKLY', '周', ''), ('MONTHLY', '月', '')]),
    ('ts_data_scale', '数据量级', [('W', '万级', ''), ('SW', '十万级', ''), ('BW', '百万级', ''), ('QW', '千万级以上', '')]),
    ('ts_security_level', '安全等级', [('PUBLIC', '公开', 'success'), ('INTERNAL', '内部', 'primary'),
                                      ('SENSITIVE', '敏感', 'warning'), ('CORE', '核心', 'danger')]),
    ('ts_delivery_mode', '交付方式', [('API', 'API', 'primary'), ('DATASET', '数据集', 'success'),
                                     ('REPORT', '报告', 'warning'), ('SERVICE', '服务', 'info')]),
    ('ts_price_type', '定价方式', [('FIXED', '固定价格', ''), ('NEGOTIABLE', '面议', '')]),
    ('ts_heat_tag', '热度标签', [('HOT', '高频使用', 'danger'), ('ACTIVE', '近期活跃', 'warning'), ('NEW', '新品', 'success')]),
    ('ts_solution_status', '方案状态', [('DRAFT', '草稿', 'info'), ('PUBLISHED', '已发布', 'success'), ('OFFLINE', '已下架', 'danger')]),
    ('ts_subject_type', '主体类型', [('DATA_SERVICE', '数据服务商', 'primary'), ('DATA_TRADER', '数据商', 'success'),
                                    ('THIRD_PARTY', '第三方机构', 'warning'), ('EXPERT', '专家', 'info')]),
    ('ts_partner_role', '伙伴身份', [('SELLER', '卖方', 'primary'), ('SERVICE_PROVIDER', '服务商', 'success'), ('BUYER', '买方', 'info')]),
    ('ts_join_channel', '入驻渠道', [('INVEST', '招商', 'primary'), ('REFERRAL', '伙伴推荐', 'success'), ('SELF', '自主申请', 'info')]),
    ('ts_partner_audit_status', '入驻审核状态', [('UNSUBMITTED', '待提交', 'info'), ('PENDING', '审核中', 'warning'),
                                               ('APPROVED', '已通过', 'success'), ('REJECTED', '已驳回', 'danger')]),
    ('ts_partner_level', '伙伴分级', [('STRATEGIC', '战略', 'danger'), ('CORE', '核心', 'warning'), ('NORMAL', '普通', 'info')]),
    ('ts_coop_status', '合作状态', [('ACTIVE', '合作中', 'success'), ('PAUSED', '暂停', 'warning'), ('TERMINATED', '终止', 'danger')]),
    ('ts_qual_status', '资质状态', [('VALID', '正常', 'success'), ('EXPIRING', '即将到期', 'warning'), ('EXPIRED', '已过期', 'danger')]),
    ('ts_capability_source', '能力来源', [('INTERNAL', '内部能力', 'primary'), ('PARTNER', '生态伙伴', 'success')]),
    ('ts_capability_type', '能力类型', [('REGISTER', '产权登记', ''), ('EVALUATE', '资产评估', ''), ('MATCH', '撮合', ''),
                                       ('SOLUTION', '方案', ''), ('TECH', '技术', ''), ('CONSULT', '咨询', ''), ('TRAIN', '培训', '')]),
    ('ts_msg_type', '消息类型', [('AUDIT_RESULT', '审核结果', 'success'), ('TASK_REMIND', '任务提醒', 'warning'),
                                ('DEMAND_MATCH', '需求匹配', 'primary'), ('NOTICE', '系统公告', 'info'), ('PLATFORM', '平台通知', 'info')]),
    ('ts_task_type', '任务类型', [('MATERIAL', '资料补充', ''), ('DEMAND', '需求响应', ''), ('PRODUCT', '产品完善', ''),
                                 ('RECTIFY', '验收整改', ''), ('OTHER', '其他', '')]),
    ('ts_task_status', '任务状态', [('PENDING_ACCEPT', '待受理', 'info'), ('IN_PROGRESS', '进行中', 'primary'),
                                   ('PENDING_ACCEPTANCE', '待验收', 'warning'), ('DONE', '已完成', 'success'),
                                   ('REJECTED', '已驳回', 'danger'), ('OVERDUE', '已逾期', 'danger')]),
    ('ts_priority', '优先级', [('HIGH', '高', 'danger'), ('MEDIUM', '中', 'warning'), ('LOW', '低', 'info')]),
    ('ts_deliverable_status', '交付物状态', [('SUBMITTED', '已提交', 'primary'), ('ACCEPTED', '已验收', 'success'), ('REJECTED', '已驳回', 'danger')]),
    ('ts_demand_source', '需求来源', [('PORTAL', '门户发布', 'primary'), ('STAFF', '业务员录入', 'success'), ('PHASE1', '一期同步', 'info')]),
    ('ts_proposer_type', '提出方类型', [('PARTNER', '生态伙伴', ''), ('CUSTOMER', '客户', '')]),
    ('ts_demand_type', '需求类型', [('PURCHASE', '数据采购', ''), ('PROCESS', '数据加工', ''), ('CONSULT', '方案咨询', ''),
                                   ('INTEGRATE', '系统集成', ''), ('OTHER', '其他', '')]),
    ('ts_urgency', '紧急程度', [('URGENT', '紧急', 'danger'), ('HIGH', '高', 'warning'), ('MEDIUM', '中', 'primary'), ('LOW', '低', 'info')]),
    ('ts_demand_status', '需求状态', [('DRAFT', '草稿', 'info'), ('UNCLAIMED', '待认领', 'warning'),
                                     ('FOLLOWING', '跟进中', 'primary'), ('CLOSED', '已关闭', 'info')]),
    ('ts_follow_type', '跟进方式', [('PHONE', '电话', ''), ('VISIT', '拜访', ''), ('WECHAT', '微信', ''),
                                   ('EMAIL', '邮件', ''), ('MEETING', '会议', '')]),
    ('ts_match_type', '匹配类型', [('RESOURCE', '资源', ''), ('PRODUCT', '产品', ''), ('SOLUTION', '方案', ''), ('PROVIDER', '服务商', '')]),
    ('ts_profile_tag', '画像标签', [('HIGH_POTENTIAL', '高潜', 'success'), ('STABLE', '稳定', 'primary'), ('CHURN_RISK', '流失预警', 'danger')]),
    ('ts_knowledge_column', '知识栏目', [('INDUSTRY', '行业知识', ''), ('CASE', '行业案例', ''), ('WIKI', '公司百科', ''),
                                        ('GUIDE', '业务指导', ''), ('SUPPORT', '资源支撑', ''), ('NEWS', '行业动态', ''),
                                        ('TRAINING', '专题培训', ''), ('POLICY', '政策法规', ''), ('MARKETING', '营销素材', '')]),
    ('ts_clue_source', '线索来源', [('PARTNER', '伙伴推荐', ''), ('WEBSITE', '官网咨询', ''), ('EXPO', '展会', ''),
                                   ('PHONE', '电话拜访', ''), ('REFERRAL', '老客户转介绍', ''), ('OTHER', '其他', '')]),
    ('ts_clue_level', '线索等级', [('A', 'A', 'danger'), ('B', 'B', 'warning'), ('C', 'C', 'info')]),
    ('ts_clue_status', '线索状态', [('PENDING', '待跟进', 'warning'), ('FOLLOWING', '跟进中', 'primary'),
                                   ('CONVERTED', '已转商机', 'success'), ('INVALID', '已失效', 'info')]),
    ('ts_opp_stage', '商机阶段', [('CONTACT', '初步接触', 'info'), ('CONFIRM', '需求确认', 'primary'), ('QUOTE', '方案报价', 'primary'),
                                 ('NEGOTIATE', '商务谈判', 'warning'), ('WON', '赢单', 'success'), ('LOST', '输单', 'info')]),
    ('ts_lose_reason', '输单原因', [('PRICE', '价格', ''), ('MISMATCH', '方案不匹配', ''), ('BUDGET_CANCEL', '客户预算取消', ''),
                                   ('COMPETITOR', '竞品替代', ''), ('OTHER', '其他', '')]),
    ('ts_project_status', '项目状态', [('PENDING', '待启动', 'info'), ('IN_PROGRESS', '进行中', 'primary'), ('DELAYED', '已延期', 'danger'),
                                      ('DELIVERED', '已交付', 'warning'), ('CLOSED', '已结项', 'success'), ('TERMINATED', '已终止', 'info')]),
    ('ts_project_deliverable_type', '项目交付物类型', [('DELIVERABLE', '交付物', ''), ('ACCEPTANCE', '验收单', ''), ('CLOSE', '结项报告', '')]),
    ('ts_report_template', '报告模板', [('DAILY', '经营日报', ''), ('WEEKLY', '经营周报', ''), ('MONTHLY', '经营月报', ''), ('QUARTERLY', '经营季报', ''), ('TOPIC', '专题报告', '')]),  # QUARTERLY：种子 140005 与 W7 ReportTemplateRegistry 已用，架构师 2026-12-12 补齐字典
    ('ts_report_task_status', '报告任务状态', [('QUEUED', '排队中', 'info'), ('RUNNING', '生成中', 'primary'),
                                             ('SUCCESS', '成功', 'success'), ('FAILED', '失败', 'danger')]),
    ('ts_export_format', '导出格式', [('PDF', 'PDF', ''), ('DOCX', 'DOCX', '')]),
    ('ts_space_scope', '空间范围', [('ALL', '全部子空间', ''), ('SPACE', '指定子空间', '')]),
    ('ts_topic_type', '专题类型', [('INDUSTRY', '行业专题', ''), ('REGION', '区域专题', ''), ('PARTNER', '伙伴专题', ''), ('PRODUCT', '产品专题', '')]),
    ('ts_consult_type', '门户咨询类型', [('CONSULT', '咨询', ''), ('ORDER', '订购·申请使用', 'warning')]),  # W2 R4 折入（架构师）
    ('ts_compare_mode', '对比方式', [('MOM', '环比', ''), ('YOY', '同比', ''), ('TARGET', '与目标对比', '')]),
    ('ts_growth_line', '增长主线', [('SUBJECT', '主体规模', ''), ('PRODUCT', '产品规模', ''), ('TRADE', '交易规模', ''), ('ACTIVITY', '活跃度', '')]),
    ('ts_perf_dim', '统计维度', [('DEPT', '部门', ''), ('USER', '人员', ''), ('INDUSTRY', '行业', ''), ('PARTNER_SOURCE', '伙伴来源', '')]),
    ('ts_perf_period', '业绩统计周期', [('MONTH', '月', ''), ('QUARTER', '季', ''), ('YEAR', '年', ''), ('CUSTOM', '自定义', '')]),
    ('ts_consult_status', '咨询状态', [('PENDING', '待回复', 'warning'), ('REPLIED', '已回复', 'success'), ('CLOSED', '已关闭', 'info')]),
    ('ts_order_status', '订单状态', [('CREATED', '已创建', 'info'), ('PAID', '已支付', 'primary'), ('DELIVERING', '交付中', 'warning'),
                                    ('FINISHED', '已完成', 'success'), ('CLOSED', '已关闭', 'info')]),
    # U-03 / E-14（2026-12-14）：下架原因下拉，资源 / 产品 / 需求三类下架共用
    ('ts_off_reason', '下架原因', [('EXPIRED', '合约到期', 'info'), ('QUALITY', '质量 / 合规问题', 'danger'),
                                  ('UPGRADE', '升级替换', 'primary'), ('BIZ_ADJUST', '业务调整', 'warning'),
                                  ('OTHER', '其他', 'default')]),
    # R12 WB（2026-12-15）：Excel #2 / #25「来源渠道」——门户入驻申请与线索登记共用；ts_follow_type（#23）已存在不再新增
    ('ts_source_channel', '来源渠道', [('PORTAL', '门户自主', 'primary'), ('INVEST', '招商拓展', 'success'), ('PARTNER', '伙伴推荐', 'success'),
                                      ('EXPO', '展会活动', 'warning'), ('PHONE', '电话拜访', ''), ('REFERRAL', '老客户转介绍', ''),
                                      ('GOV', '政府 / 园区推荐', 'info'), ('OTHER', '其他', '')]),
]


def q(v):
    if v is None:
        return 'null'
    return "'" + str(v).replace("'", "''") + "'"


def gen_menu_role():
    lines = [
        "-- =====================================================================",
        "-- 山西（太原）可信数据空间 · 二期  —  菜单 / 按钮权限 / 角色 / 角色菜单（PG / 金仓兼容）",
        "-- 文件：04_menu_role.sql  ※ 由 gen/gen_menu_dict.py 生成，禁止手改",
        "-- 版本：v2.1.0-r12   创建：AI研发   日期：2026-12-11   修改：2026-12-15 R12 WB",
        "-- 说明：R12 起菜单 / 角色以 phase1/04_phase1_menu_role.sql（一期库交付）为准；本文件仅供 CI / 过渡期项目库使用，",
        "--       项目库 sys_* 重叠表迁出后（phase1/03_migrate_sys_from_p2.sh）不再执行。",
        "-- =====================================================================",
        "",
        "delete from sys_role_menu where menu_id between 2000 and 3999 or menu_id between 200000 and 399999;",
        "delete from sys_menu where menu_id between 2000 and 3999 or menu_id between 200000 and 399999;",
        "",
        "-- ---------------- 菜单 ----------------",
    ]
    for m in MENUS:
        is_frame = '1'
        is_cache = '0' if m['type'] == 'C' else '0'
        lines.append(
            "insert into sys_menu (menu_id, menu_name, parent_id, order_num, path, component, query_param, is_frame, is_cache, "
            "menu_type, visible, status, perms, icon, create_dept, create_by, create_time, update_by, update_time, remark) values "
            f"({m['id']}, {q(m['name'])}, {m['parent']}, {m['order']}, {q(m['path'])}, {q(m['component'])}, null, '{is_frame}', '{is_cache}', "
            f"'{m['type']}', '{m.get('visible', '0')}', '0', {q(m['perms'])}, {q(m['icon'])}, 103, 1, {NOW}, null, null, '');"
        )
    lines += ["", "-- ---------------- 角色 ----------------",
              "delete from sys_user_role where role_id between 11 and 17;",
              "delete from sys_role_menu where role_id between 11 and 17;",
              "delete from sys_role where role_id between 11 and 17;"]
    for rid, name, key, sort, scope, remark in ROLES:
        lines.append(
            "insert into sys_role (role_id, tenant_id, role_name, role_key, role_sort, data_scope, menu_check_strictly, dept_check_strictly, "
            "status, del_flag, create_dept, create_by, create_time, update_by, update_time, remark) values "
            f"({rid}, '000000', {q(name)}, {q(key)}, {sort}, '{scope}', true, true, '0', '0', 103, 1, {NOW}, null, null, {q(remark)});"
        )
    lines += ["", "-- ---------------- 角色-菜单（默认权限矩阵初稿，见 docs/04-权限矩阵.md） ----------------"]
    for m in MENUS:
        for rid in sorted(m['roles']):
            lines.append(f"insert into sys_role_menu (role_id, menu_id) values ({rid}, {m['id']});")
    # RuoYi 系统菜单的按钮权限：二期所有业务角色都有附件上传场景（上架说明 / 入驻资质 / 方案附件 / 交付物 / 申请材料），
    # 统一授予 system:oss:query(1600，ImageUpload 回显 listByIds) / upload(1601) / download(1602)；不授 oss 删除/配置
    lines += ["", "-- ---------------- RuoYi 系统按钮权限（附件上传 / 下载）----------------"]
    for rid in sorted(r[0] for r in ROLES):  # 11–17 全部二期角色，含 ts_portal_user（门户入驻需上传营业执照）
        for mid in SYS_EXTRA_MENUS:
            lines.append(f"insert into sys_role_menu (role_id, menu_id) values ({rid}, {mid});")
    lines.append("")
    with open(os.path.join(OUT_DIR, '04_menu_role.sql'), 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines))
    print('04_menu_role.sql: menus=%d' % len(MENUS))


def gen_dict():
    lines = [
        "-- =====================================================================",
        "-- 山西（太原）可信数据空间 · 二期  —  业务字典（PG / 金仓兼容）",
        "-- 文件：05_dict.sql  ※ 由 gen/gen_menu_dict.py 生成，禁止手改",
        "-- 版本：v2.1.0-r12   创建：AI研发   日期：2026-12-11   修改：2026-12-15 R12 WB",
        "-- 说明：R12 起字典以 phase1/05_phase1_dict.sql（一期库交付）为准；本文件仅供 CI / 过渡期项目库使用。",
        "-- =====================================================================",
        "",
        "delete from sys_dict_data where dict_type like 'ts_%';",
        "delete from sys_dict_type where dict_type like 'ts_%';",
        "",
    ]
    type_id = 2000
    code = 200000
    for dtype, dname, items in DICTS:
        type_id += 1
        lines.append(
            "insert into sys_dict_type (dict_id, tenant_id, dict_name, dict_type, create_dept, create_by, create_time, update_by, update_time, remark) values "
            f"({type_id}, '000000', {q(dname)}, {q(dtype)}, 103, 1, {NOW}, null, null, {q(dname + '列表')});"
        )
        for i, (val, label, css) in enumerate(items, 1):
            code += 1
            lines.append(
                "insert into sys_dict_data (dict_code, tenant_id, dict_sort, dict_label, dict_value, dict_type, css_class, list_class, is_default, "
                "create_dept, create_by, create_time, update_by, update_time, remark) values "
                f"({code}, '000000', {i}, {q(label)}, {q(val)}, {q(dtype)}, '', {q(css or 'default')}, 'N', 103, 1, {NOW}, null, null, '');"
            )
        lines.append("")
    with open(os.path.join(OUT_DIR, '05_dict.sql'), 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines))
    print('05_dict.sql: types=%d' % len(DICTS))


# ----------------------------------------------------------------------------
# 一期库交付输出（R12 WB）
# ----------------------------------------------------------------------------
ROLE_ID_MODE = os.environ.get('P1_ROLE_ID_MODE', 'keep')   # keep：role_id 11~17；offset：P1_ROLE_BASE + 11~17
P1_MENU_LO = P1_MENU_BASE + 1000          # 二期在一期库的菜单 ID 段 [LO, HI]：覆盖 1600~1602 / 2000~3999 / 200000~399999
P1_MENU_HI = P1_MENU_BASE + 999999


def p1_menu_id(short_id):
    """二期短 ID → 一期库 menu_id（顶级「生态管理」复用一期已有 ID，其余 = 偏移 + 短 ID，可逆）"""
    if short_id == P1_ECO_ROOT_SHORT:
        return P1_ECO_ROOT_ID
    return P1_MENU_BASE + short_id if short_id else 0


def p1_role_id(rid):
    return P1_ROLE_BASE + rid if ROLE_ID_MODE == 'offset' else rid


def p1_menu_rows():
    """把 MENUS 投影成一期库行：ID 偏移、生态管理根复用、二级目录壳组件、生态管理下 order 后移、根图标"""
    rows = []
    for m in MENUS:
        if m['id'] == P1_ECO_ROOT_SHORT:
            continue  # 复用一期行，走 update
        r = dict(m)
        r['p1_id'] = p1_menu_id(m['id'])
        r['p1_parent'] = p1_menu_id(m['parent'])
        r['p1_order'] = m['order'] + (P1_ECO_CHILD_ORDER_OFFSET if m['parent'] == P1_ECO_ROOT_SHORT else 0)
        if m['parent'] == 0:
            r['p1_order'] = P1_ROOT_ORDER.get(m['id'], m['order'])
        r['p1_icon'] = P1_ROOT_ICON.get(m['id'], m['icon'])
        comp = m['component']
        if m['type'] == 'M' and m['parent'] == 2000:
            comp = P1_SPACE_SHELL          # 行业空间下五个二级目录：空间切换壳 + router-view（WC 提供）
        elif m['type'] == 'M' and m['parent'] == P1_ECO_ROOT_SHORT:
            comp = None                    # 生态管理下二级目录：RuoYi 默认 ParentView
        r['p1_component'] = comp
        rows.append(r)
    return rows


def _menu_ancestors(by_id, mid):
    out = []
    cur = by_id.get(mid)
    while cur and cur['parent']:
        out.append(cur['parent'])
        cur = by_id.get(cur['parent'])
    return out


def p1_role_menu_pairs():
    """一期库 sys_role_menu：(role_id 短, menu_id 短) 集合。
    管理员 / 操作员 / 客户经理 / 部门负责人 / 用户端：按 MENUS 的 roles 位图；
    卖方 / 服务商：按 Excel #10「伙伴档案-账号权限-使能菜单项」收敛为最小菜单集（上架管理 + 任务协同(我的任务) + 消息中心）
    = SELLER_MIN_PAGES 及其祖先目录 + 该页面下位图含本角色的按钮；全部角色另授 system:oss:query/upload/download。"""
    by_id = {m['id']: m for m in MENUS}
    pairs = set()
    for m in MENUS:
        for rid in m['roles']:
            if rid in SELLER_LIKE:
                continue
            pairs.add((rid, m['id']))
    for rid in SELLER_LIKE:
        for pid in SELLER_MIN_PAGES:
            pairs.add((rid, pid))
            for anc in _menu_ancestors(by_id, pid):
                pairs.add((rid, anc))
            for b in MENUS:
                if b['type'] == 'F' and b['parent'] == pid and rid in b['roles']:
                    pairs.add((rid, b['id']))
    for rid, *_ in ROLES:
        for bid, _n, _p in P1_OSS_BUTTONS:
            pairs.add((rid, bid))
    return sorted(pairs)


def gen_p1_menu_role():
    role_ids = [p1_role_id(r[0]) for r in ROLES]
    role_keys = ', '.join(q(r[2]) for r in ROLES)
    role_id_list = ', '.join(str(x) for x in role_ids)
    rows = p1_menu_rows()
    lines = [
        "-- =====================================================================",
        "-- 山西（太原）可信数据空间 · 二期  —  一期库交付：菜单 / 按钮权限 / 角色 / 角色菜单（PG / 金仓兼容）",
        "-- 文件：phase1/04_phase1_menu_role.sql  ※ 由 trustspace/gen/gen_menu_dict.py 生成，禁止手改",
        "-- 版本：v2.1.0-r12   创建：AI研发（R12 WB）   日期：2026-12-15",
        "-- 说明：",
        f"--   1) 执行对象：一期库（开发期为模拟库 trustspace_p1）。全部 delete-then-insert，可重复执行；",
        f"--   2) 二期菜单 / 按钮 menu_id = {P1_MENU_BASE} + 二期短 ID（如 2011 → {P1_MENU_BASE + 2011}），remark 'p2MenuId=<短 ID>' 便于对账；",
        f"--      删除范围严格限定 [{P1_MENU_LO}, {P1_MENU_HI}]，不触碰一期原有任何行；",
        f"--   3) 顶级「生态管理」复用一期已有 menu_id {P1_ECO_ROOT_ID}（path ecosystem，remark 保留），仅更新名称 / 图标 / 顺序；",
        "--      其下一期原有「需求库」(requirementPool) 保留，二期二级目录 order 排在其后；",
        f"--   4) 顶级「行业空间」新建 menu_id {p1_menu_id(2000)}（path space-admin）；行业空间下二级目录 component = {P1_SPACE_SHELL}，",
        "--      生态管理下二级目录 component 留空（RuoYi ParentView）；",
        f"--   5) sys_role：7 个 ts_* 角色，role_id {'= ' + str(P1_ROLE_BASE) + ' + 11~17（P1_ROLE_ID_MODE=offset）' if ROLE_ID_MODE == 'offset' else '保持 11~17（开头 DO 块守卫：若被一期非 ts_* 角色占用则报错中止，请改用 P1_ROLE_ID_MODE=offset 重新生成）'}；",
        "--      sys_user_role 不删不改（一期用户-角色关系由一期维护）；sys_role_menu 仅清理 7 个角色与二期菜单段；",
        "--   6) 卖方 / 服务商在一期库按 Excel #10「使能菜单项」收敛为最小菜单集（上架管理 + 任务协同 + 消息中心）；",
        "--   7) 一期 sys_menu 仅有 system:oss:list，二期附件上传所需 system:oss:query/upload/download 三个按钮挂到一期「文件管理」下；",
        "--   8) 执行后需清理一期 Redis 缓存（sys_dict:* / 登录态菜单缓存）或重新登录，GET /system/menu/getRouters 方可见新菜单。",
        "-- =====================================================================",
        "",
        "-- ---------------- 0. 守卫：角色 ID 段 ----------------",
    ]
    if ROLE_ID_MODE != 'offset':
        lines += [
            "do $$",
            "begin",
            f"  if exists (select 1 from sys_role where role_id between 11 and 17 and role_key not in ({role_keys})) then",
            "    raise exception 'R12 WB: sys_role role_id 11~17 已被一期非 ts_* 角色占用，请设置 P1_ROLE_ID_MODE=offset 重新生成本脚本';",
            "  end if;",
            "end $$;",
        ]
    else:
        lines.append("-- （offset 模式：角色 ID 不与一期短 ID 碰撞，无需守卫）")
    lines += [
        "",
        "-- ---------------- 1. 清理（仅二期 ID 段与 7 个 ts_* 角色） ----------------",
        f"delete from sys_role_menu where menu_id between {P1_MENU_LO} and {P1_MENU_HI};",
        f"delete from sys_role_menu where role_id in ({role_id_list});",
        f"delete from sys_menu where menu_id between {P1_MENU_LO} and {P1_MENU_HI};",
        f"delete from sys_role where role_id in ({role_id_list});",
        "",
        "-- ---------------- 2. 顶级「生态管理」：复用一期「生态管理端」行 ----------------",
        "insert into sys_menu (menu_id, menu_name, parent_id, order_num, path, component, query_param, is_frame, is_cache, menu_type, visible, status, perms, icon, "
        "create_dept, create_by, create_time, update_by, update_time, remark)",
        f"select {P1_ECO_ROOT_ID}, '生态管理', 0, {P1_ROOT_ORDER[3000]}, 'ecosystem', '', null, '1', '1', 'M', '0', '0', null, {q(P1_ROOT_ICON[3000])}, null, 0, {P1_NOW}, 0, {P1_NOW}, 'p2MenuId=3000'",
        f"where not exists (select 1 from sys_menu where menu_id = {P1_ECO_ROOT_ID});  -- 一期库缺该行时兜底，正常不触发",
        f"update sys_menu set menu_name = '生态管理', icon = {q(P1_ROOT_ICON[3000])}, order_num = {P1_ROOT_ORDER[3000]}, status = '0', visible = '0', update_by = 0, update_time = {P1_NOW} "
        f"where menu_id = {P1_ECO_ROOT_ID};",
        "",
        "-- ---------------- 3. 二期菜单 / 按钮 ----------------",
    ]
    for r in rows:
        lines.append(
            "insert into sys_menu (menu_id, menu_name, parent_id, order_num, path, component, query_param, is_frame, is_cache, "
            "menu_type, visible, status, perms, icon, create_dept, create_by, create_time, update_by, update_time, remark) values "
            f"({r['p1_id']}, {q(r['name'])}, {r['p1_parent']}, {r['p1_order']}, {q(r['path'])}, {q(r['p1_component'])}, null, '1', '0', "
            f"'{r['type']}', '{r.get('visible', '0')}', '0', {q(r['perms'])}, {q(r['p1_icon'])}, null, 0, {P1_NOW}, null, null, {q('p2MenuId=' + str(r['id']))});"
        )
    lines += ["", "-- ---------------- 4. 附件按钮权限：挂到一期「文件管理」(perms system:oss:list) 下 ----------------"]
    for bid, bname, perm in P1_OSS_BUTTONS:
        lines.append(
            "insert into sys_menu (menu_id, menu_name, parent_id, order_num, path, component, query_param, is_frame, is_cache, "
            "menu_type, visible, status, perms, icon, create_dept, create_by, create_time, update_by, update_time, remark) "
            f"select {p1_menu_id(bid)}, {q(bname)}, coalesce((select min(menu_id) from sys_menu where perms = 'system:oss:list' and menu_type = 'C'), 0), {bid - 1599}, '', null, null, '1', '0', "
            f"'F', '0', '0', {q(perm)}, '#', null, 0, {P1_NOW}, null, null, {q('p2MenuId=' + str(bid))} "
            f"where not exists (select 1 from sys_menu where perms = {q(perm)});  -- 一期已有同权限字符按钮则跳过"
        )
    lines += ["", "-- ---------------- 5. 角色 ----------------"]
    for rid, name, key, sort, scope, remark in ROLES:
        lines.append(
            "insert into sys_role (role_id, tenant_id, role_name, role_key, role_sort, data_scope, menu_check_strictly, dept_check_strictly, "
            "status, del_flag, create_dept, create_by, create_time, update_by, update_time, remark) values "
            f"({p1_role_id(rid)}, '000000', {q(name)}, {q(key)}, {sort}, '{scope}', true, true, '0', '0', null, 0, {P1_NOW}, null, null, {q('[二期] ' + remark)});"
        )
    lines += ["", "-- ---------------- 6. 角色-菜单（见 docs/04-权限矩阵.md；卖方 / 服务商为最小菜单集） ----------------"]
    pairs = p1_role_menu_pairs()
    for rid, mid in pairs:
        if mid in (b[0] for b in P1_OSS_BUTTONS):
            perm = next(b[2] for b in P1_OSS_BUTTONS if b[0] == mid)
            # 一期若已有同权限字符按钮（第 4 节跳过插入），则授权指向一期那一行
            lines.append(f"insert into sys_role_menu (role_id, menu_id) select {p1_role_id(rid)}, min(menu_id) from sys_menu where perms = {q(perm)} "
                         f"having min(menu_id) is not null;")
        else:
            lines.append(f"insert into sys_role_menu (role_id, menu_id) values ({p1_role_id(rid)}, {p1_menu_id(mid)});")
    lines.append("")
    os.makedirs(P1_OUT_DIR, exist_ok=True)
    with open(os.path.join(P1_OUT_DIR, '04_phase1_menu_role.sql'), 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines))
    print('phase1/04_phase1_menu_role.sql: menus=%d(+eco root reuse) oss_btn=%d roles=%d role_menu=%d' % (len(rows), len(P1_OSS_BUTTONS), len(ROLES), len(pairs)))


def p1_dict_rows():
    """DICTS → [(dict_id, dict_type, dict_name, [(dict_code, sort, label, value, css)])]，ID = P1_DICT_BASE + 项目库短 ID"""
    out = []
    type_id = 2000
    code = 200000
    for dtype, dname, items in DICTS:
        type_id += 1
        data = []
        for i, (val, label, css) in enumerate(items, 1):
            code += 1
            data.append((P1_DICT_BASE + code, i, label, val, css))
        out.append((P1_DICT_BASE + type_id, dtype, dname, data))
    return out


def gen_p1_dict():
    rows = p1_dict_rows()
    types = ', '.join(q(r[1]) for r in rows)
    lines = [
        "-- =====================================================================",
        "-- 山西（太原）可信数据空间 · 二期  —  一期库交付：业务字典 sys_dict_type / sys_dict_data（PG / 金仓兼容）",
        "-- 文件：phase1/05_phase1_dict.sql  ※ 由 trustspace/gen/gen_menu_dict.py 生成，禁止手改",
        "-- 版本：v2.1.0-r12   创建：AI研发（R12 WB）   日期：2026-12-15",
        "-- 说明：",
        f"--   1) 执行对象：一期库（开发期为模拟库 trustspace_p1）。dict_id = {P1_DICT_BASE} + 2001~ / dict_code = {P1_DICT_BASE} + 200001~；",
        "--   2) 删除范围：仅二期 ID 段 + 二期 ts_* 字典类型；一期原有字典不受影响；",
        "--   3) 前端一律经一期 useDict → GET /system/dict/data/type/{dictType}（或 /app/common/dict/data/type/{dictType}）读取；",
        "--      执行后需清理一期 Redis 缓存 sys_dict:* 方可生效；",
        f"--   4) 含 Excel 补充字典：ts_source_channel（来源渠道，#2/#25）、ts_follow_type（跟进方式，#23）等共 {len(rows)} 类。",
        "-- =====================================================================",
        "",
        f"delete from sys_dict_data where dict_code between {P1_DICT_BASE + 200000} and {P1_DICT_BASE + 299999} or dict_type in ({types});",
        f"delete from sys_dict_type where dict_id between {P1_DICT_BASE + 2000} and {P1_DICT_BASE + 2999} or dict_type in ({types});",
        "",
    ]
    n = 0
    for did, dtype, dname, data in rows:
        lines.append(
            "insert into sys_dict_type (dict_id, tenant_id, dict_name, dict_type, create_dept, create_by, create_time, update_by, update_time, remark) values "
            f"({did}, '000000', {q(dname)}, {q(dtype)}, null, 0, {P1_NOW}, null, null, {q('[二期] ' + dname + '列表')});"
        )
        for code, i, label, val, css in data:
            n += 1
            lines.append(
                "insert into sys_dict_data (dict_code, tenant_id, dict_sort, dict_label, dict_value, dict_type, css_class, list_class, is_default, "
                "create_dept, create_by, create_time, update_by, update_time, remark) values "
                f"({code}, '000000', {i}, {q(label)}, {q(val)}, {q(dtype)}, '', {q(css or 'default')}, 'N', null, 0, {P1_NOW}, null, null, '');"
            )
        lines.append("")
    with open(os.path.join(P1_OUT_DIR, '05_phase1_dict.sql'), 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines))
    print('phase1/05_phase1_dict.sql: types=%d data=%d' % (len(rows), n))


if __name__ == '__main__':
    gen_menu_role()
    gen_dict()
    gen_p1_menu_role()
    gen_p1_dict()
