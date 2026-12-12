/**
 * 标题：      ecoAdmin.ts
 * 功能：      生态管理端静态路由（动态菜单的兜底 + 隐藏详情页）
 * 说明：      一级目录 /eco-admin 使用管理端 Layout；列表页由后端 sys_menu 动态下发（3000–3399 段）。
 *             Worker（W5 需求域 / W6 CRM / W7 支撑）在此追加 hidden 详情页 children。
 * 当前版本：   2.0
 * 创建信息：   AI研发 2026-12-11
 */
import type { RouteRecordRaw } from 'vue-router';
import Layout from '@/layout/index.vue';

const routes: RouteRecordRaw[] = [
  {
    path: '/eco-admin',
    component: Layout,
    redirect: '/eco-admin/workbench',
    hidden: true,
    meta: { title: '生态管理端' },
    children: [
      {
        path: 'workbench',
        name: 'EcoWorkbench',
        component: () => import('@/views/ecoAdmin/workbench/index.vue'),
        meta: { title: '工作台', icon: 'dashboard', noCache: true }
      },
      // ---- W4 需求域 / 支撑：hidden 详情页 ----
      {
        path: 'support/knowledge/:id',
        name: 'KnowledgeDetail',
        component: () => import('@/views/ecoAdmin/support/knowledge/detail.vue'),
        hidden: true,
        meta: { title: '知识详情', activeMenu: '/eco-admin/support/knowledge', noCache: true }
      }
    ]
  }
];

export default routes;
