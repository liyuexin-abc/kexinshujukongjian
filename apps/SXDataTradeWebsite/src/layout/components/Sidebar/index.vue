<!--
  标题：         Sidebar/index.vue
  功能：         管理端左侧主导航（行业空间端 / 生态管理端共用）
  说明：         浅色侧栏（theme-light），位于顶栏之下；菜单数据来自 permissionStore.getSidebarRoutes()，
                 仅展示当前端（/space-admin 或 /eco-admin）下的菜单，其它端通过顶栏「工作台」切换。
  当前版本：     2.0
  创建信息：     移植自一期 DataTradePlatform，去除买卖双角色分组逻辑
  修改记录：
    - 2026-12-11：二期初始化（AI研发）
-->
<template>
  <div :class="['sidebar-container', sideTheme, { 'has-logo': showSidebarLogo }]">
    <logo v-if="showSidebarLogo" :collapse="isCollapse" />
    <el-scrollbar wrap-class="scrollbar-wrapper">
      <transition mode="out-in">
        <el-menu
          :default-active="activeMenu"
          :collapse="isCollapse"
          background-color="transparent"
          :text-color="'var(--sidebar-text)'"
          :unique-opened="true"
          :active-text-color="'var(--menu-active-text)'"
          :collapse-transition="false"
          :popper-offset="12"
          mode="vertical"
        >
          <sidebar-item v-for="(r, index) in sidebarRouters" :key="r.path + index" :item="r" :base-path="r.path" />
        </el-menu>
      </transition>
    </el-scrollbar>
  </div>
</template>

<script setup lang="ts">
import Logo from './Logo.vue';
import SidebarItem from './SidebarItem.vue';
import { useAppStore } from '@/store/modules/app';
import { useSettingsStore } from '@/store/modules/settings';
import { usePermissionStore } from '@/store/modules/permission';
import { NavTypeEnum } from '@/enums/NavTypeEnum';
import { RouteRecordRaw } from 'vue-router';
import { resolveAdminEnd } from '@/utils/trustspace/adminEnd';

const route = useRoute();
const appStore = useAppStore();
const settingsStore = useSettingsStore();
const permissionStore = usePermissionStore();

/** 仅展示当前端根目录下的子菜单（/space-admin/** 或 /eco-admin/**） */
const sidebarRouters = computed<RouteRecordRaw[]>(() => {
  const end = resolveAdminEnd(route.path);
  const all = permissionStore.getSidebarRoutes();
  if (!end) return all;
  const root = all.find((r) => r.path === end.rootPath);
  if (!root?.children?.length) return all;
  return root.children.map((child) => ({
    ...child,
    path: child.path.startsWith('/') ? child.path : `${end.rootPath}/${child.path}`
  }));
});

const showLogo = computed(() => settingsStore.sidebarLogo);
const showSidebarLogo = computed(() => {
  if (!showLogo.value) return false;
  return settingsStore.navType === NavTypeEnum.LEFT || settingsStore.navType === NavTypeEnum.MIX;
});
const sideTheme = computed(() => settingsStore.sideTheme);
const isCollapse = computed(() => !appStore.sidebar.opened);

const activeMenu = computed(() => {
  const { meta, path, query } = route;
  if (typeof query.activeMenu === 'string') {
    return query.activeMenu;
  }
  if (meta.activeMenu) {
    return meta.activeMenu as string;
  }
  return path;
});
</script>
