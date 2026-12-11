/**
 * 标题：      spacePortal.ts
 * 功能：      子空间门户路由 /space/:spaceCode/*（免登录）
 * 说明：      7 个行业子空间共用 SpacePortalLayout，按 :spaceCode（fin/cul/med/ind/geo/met/log）切换主题与数据；
 *             栏目与后端 ts_space_portal_config.columns_json 的 code 对应：home / trade / demand / merchant / about / join。
 *             W2（门户）在此补全各栏目页面；此处登记骨架与占位。
 * 当前版本：   2.0
 * 创建信息：   AI研发 2026-12-11
 */
import type { RouteRecordRaw } from 'vue-router';
import SpacePortalLayout from '@/layout/space/SpacePortalLayout.vue';

const col = (path: string, name: string, title: string, view: string): RouteRecordRaw => ({
  path,
  name,
  component: () => import(`@/views/spacePortal/${view}/index.vue`),
  meta: { title }
});

const routes: RouteRecordRaw[] = [
  {
    path: '/space/:spaceCode([a-z0-9]+)',
    component: SpacePortalLayout,
    redirect: (to) => `/space/${to.params.spaceCode}/home`,
    hidden: true,
    children: [
      col('home', 'SpacePortalHome', '首页', 'home'),
      col('trade', 'SpacePortalTrade', '交易大厅', 'trade'),
      col('demand', 'SpacePortalDemand', '需求大厅', 'demand'),
      col('merchant', 'SpacePortalMerchant', '数商大厅', 'merchant'),
      col('about', 'SpacePortalAbout', '空间介绍', 'about'),
      col('join', 'SpacePortalJoin', '入驻申请', 'join')
    ]
  }
];

export default routes;
