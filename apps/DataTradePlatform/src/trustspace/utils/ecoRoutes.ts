/**
 * 标题：      ecoRoutes.ts（DataTradePlatform · 二期生态管理路由常量）
 * 功能：      生态管理模块（views/trustspace/ecoAdmin/**）页面间跳转路径的唯一出处：根前缀 + 各页面路径 + 跨模块入口（消息中心 / 分析报告）。
 * 说明：      R12 融合后页面由一期 sys_menu 动态下发，根路径取决于 WB 的菜单交付脚本：
 *               - 项目库 04_menu_role.sql（过渡 / CI）：顶级 3000 path = 'ecosystem'；
 *               - 一期库 04_phase1_menu_role.sql：复用一期顶级「生态管理端」path = 'ecosystem'。
 *             二者切换只需改 ECO_ROOT 一处；页面内禁止再写死 '/ecosystem/...'。
 *             消息中心（2305）与分析报告（2203）属行业空间模块（WC），路径随 04 菜单，本文件只做引用。
 * 当前版本：   1.0
 * 创建信息：   AI研发（WD） 2026-12-15
 * 修改记录：   -
 */

/** 生态管理顶级菜单根路径（与 sys_menu 顶级 path 一致） */
export const ECO_ROOT = '/ecosystem';

/** 行业空间顶级菜单根路径（跨模块入口用） */
export const SPACE_ROOT = '/space-admin';

const eco = (sub: string) => `${ECO_ROOT}/${sub}`;

/** 生态管理各页面完整路径（key 与菜单 path 对应） */
export const ECO = {
  workbench: eco('workbench'),
  demandLibrary: eco('demand/library'),
  demandMarket: eco('demand/market'),
  demandInsight: eco('demand/insight'),
  demandCustomer: eco('demand/customer'),
  capability: eco('support/capability'),
  knowledge: eco('support/knowledge'),
  clue: eco('crm/clue'),
  opportunity: eco('crm/opportunity'),
  performance: eco('crm/performance'),
  dashboard: eco('crm/dashboard'),
  project: eco('crm/project'),
  acceptance: eco('crm/acceptance'),
  projectStat: eco('crm/project-stat'),
  /** 伙伴侧「我的任务」（隐藏菜单；ts_todo / ts_message 的 route_path 指向此处） */
  myTask: eco('task/my'),
  /** 消息中心（行业空间 › 生态管理 › 消息中心，菜单 2305） */
  message: `${SPACE_ROOT}/eco/message`,
  /** 分析报告（行业空间 › 经营分析 › 分析报告，菜单 2203） */
  analysisReport: `${SPACE_ROOT}/analysis/report`
} as const;

/** 知识详情独立页：Platform 内无静态 hidden 路由，用列表页 ?view=page&knowledgeId= 渲染页面态（见 support/knowledge/index.vue） */
export const knowledgePagePath = (knowledgeId: string | number) => ({ path: ECO.knowledge, query: { view: 'page', knowledgeId: String(knowledgeId) } });
