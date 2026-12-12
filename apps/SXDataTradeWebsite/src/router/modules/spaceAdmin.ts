/**
 * 标题：      spaceAdmin.ts
 * 功能：      行业空间端静态路由（动态菜单的兜底 + 隐藏详情页）
 * 说明：      一级目录 /space-admin 使用管理端 Layout；工作台为默认重定向；
 *             列表页主要由后端 sys_menu 动态下发（见 gen_menu_dict.py 2000–2499 段），
 *             此处仅登记：工作台兜底、不进菜单的详情/编辑页（hidden）。
 *             Worker 在各自模块追加 children 时，path 与 sys_menu 保持一致，name 全局唯一。
 * 当前版本：   2.0
 * 创建信息：   AI研发 2026-12-11
 */
import type { RouteRecordRaw } from 'vue-router';
import Layout from '@/layout/index.vue';

const routes: RouteRecordRaw[] = [
  {
    path: '/space-admin',
    component: Layout,
    redirect: '/space-admin/workbench',
    hidden: true,
    meta: { title: '行业空间端' },
    children: [
      {
        path: 'workbench',
        name: 'SpaceWorkbench',
        component: () => import('@/views/spaceAdmin/workbench/index.vue'),
        meta: { title: '工作台', icon: 'dashboard', noCache: true }
      },
      // ---- 行业空间管理（黄金样板 P02/P03，静态登记保证无菜单权限时也可直达） ----
      {
        path: 'space/overview',
        name: 'SpaceOverview',
        component: () => import('@/views/spaceAdmin/space/overview/index.vue'),
        meta: { title: '子空间总览', activeMenu: '/space-admin/space/overview' }
      },
      {
        path: 'space/apply',
        name: 'SpaceApply',
        component: () => import('@/views/spaceAdmin/space/apply/index.vue'),
        meta: { title: '空间创建申请', activeMenu: '/space-admin/space/apply' }
      },
      // ---- 生态管理（W3）：列表页由后端菜单下发，此处静态登记保证直达 ----
      {
        path: 'eco/entry',
        name: 'EcoEntry',
        component: () => import('@/views/spaceAdmin/eco/entry/index.vue'),
        meta: { title: '入驻与资质审核', activeMenu: '/space-admin/eco/entry' }
      },
      {
        path: 'eco/partner',
        name: 'EcoPartner',
        component: () => import('@/views/spaceAdmin/eco/partner/index.vue'),
        meta: { title: '伙伴档案', activeMenu: '/space-admin/eco/partner' }
      },
      {
        path: 'eco/message',
        name: 'EcoMessage',
        component: () => import('@/views/spaceAdmin/eco/message/index.vue'),
        meta: { title: '消息中心', activeMenu: '/space-admin/eco/message' }
      },
      {
        path: 'eco/capability',
        name: 'EcoCapability',
        component: () => import('@/views/spaceAdmin/eco/capability/index.vue'),
        meta: { title: '生态能力目录', activeMenu: '/space-admin/eco/capability' }
      },
      {
        path: 'eco/partner-manage',
        name: 'EcoPartnerManage',
        component: () => import('@/views/spaceAdmin/eco/partnerManage/index.vue'),
        meta: { title: '伙伴管理', activeMenu: '/space-admin/eco/partner-manage' }
      },
      {
        path: 'eco/task',
        name: 'EcoTask',
        component: () => import('@/views/spaceAdmin/eco/task/index.vue'),
        meta: { title: '任务协同', activeMenu: '/space-admin/eco/task' }
      },
      {
        path: 'space/apply/detail/:applyId',
        name: 'SpaceApplyDetail',
        component: () => import('@/views/spaceAdmin/space/apply/detail.vue'),
        hidden: true,
        meta: { title: '申请详情', activeMenu: '/space-admin/space/apply' }
      }
    ]
  }
];

export default routes;
