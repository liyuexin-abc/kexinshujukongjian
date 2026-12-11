<!--
  标题：         Logo.vue
  功能：         管理端侧栏顶部：当前端标题 + 折叠按钮
  说明：         标题按当前路由所属端计算（行业空间端 / 生态管理端），折叠时仅保留折叠按钮
  当前版本：     2.0
  创建信息：     移植自一期 DataTradePlatform，去除按角色计算买卖身份标题逻辑
  修改记录：
    - 2026-12-11：二期初始化（AI研发）
-->
<template>
  <div class="sidebar-logo-container" :class="{ collapse: collapse }">
    <transition mode="out-in">
      <div v-if="collapse" key="collapse" class="sidebar-logo-content is-collapsed">
        <hamburger class="sidebar-fold" :is-active="false" @toggle-click="toggleSideBar" />
      </div>
      <div v-else key="expand" class="sidebar-logo-content">
        <div class="sidebar-title">{{ sidebarTitle }}</div>
        <hamburger class="sidebar-fold" :is-active="true" @toggle-click="toggleSideBar" />
      </div>
    </transition>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue';
import { useAppStore } from '@/store/modules/app';
import { resolveAdminEnd } from '@/utils/trustspace/adminEnd';

defineProps({
  collapse: {
    type: Boolean,
    required: true
  }
});

const route = useRoute();
const appStore = useAppStore();
const toggleSideBar = () => {
  appStore.toggleSideBar(false);
};

const sidebarTitle = computed(() => resolveAdminEnd(route.path)?.title || import.meta.env.VITE_APP_LOGO_TITLE);
</script>

<style lang="scss" scoped>
.sidebar-logo-container {
  position: relative;
  height: var(--sidebar-logo-height, 40px);
  background: var(--sidebar-bg);
  overflow: hidden;
  display: flex;
  align-items: center;
  padding: 0 16px 4px;
  box-sizing: border-box;

  & .sidebar-logo-content {
    display: flex;
    align-items: center;
    height: 100%;
    width: 100%;
    cursor: default;
    user-select: none;

    & .sidebar-title {
      font-family: var(--app-font-family);
      font-size: 18px;
      color: #262626;
      line-height: 27px;
      text-align: left;
      flex-shrink: 0;
      white-space: nowrap;
    }

    &.is-collapsed {
      justify-content: center;
    }

    :deep(.sidebar-fold.hamburger-wrap) {
      margin-left: auto;
      flex-shrink: 0;
      padding: 0 0 0 8px;
      cursor: pointer;
    }

    &.is-collapsed :deep(.sidebar-fold.hamburger-wrap) {
      padding: 0;
      margin-left: 13px;
    }
  }

  &.collapse {
    padding-right: 0;
    padding-left: 0;
    justify-content: center;
  }
}
</style>
