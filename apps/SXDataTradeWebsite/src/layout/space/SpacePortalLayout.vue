<!--
  标题：         SpacePortalLayout.vue
  功能：         子空间门户布局（/space/:spaceCode/*），7 个行业子空间共用
  说明：         进入时按 :spaceCode 加载门户空间上下文，将行业主题 CSS 变量（--sp-*、--el-color-primary*）挂在根节点；
                 结构 = 顶部渐变条 + 门户头部（Logo/标题/栏目导航/工作台·登录）+ 内容区 + 底部；
                 视觉沿用一期门户（78px 顶栏、顶沿 6px 渐变条、白底卡片），主色改为行业色。
  当前版本：     2.0
  创建信息：     AI研发 2026-12-11
-->
<template>
  <div class="space-portal" :style="vars">
    <space-portal-header />
    <main class="space-portal__main">
      <router-view v-slot="{ Component }">
        <component :is="Component" :key="route.fullPath" />
      </router-view>
    </main>
    <space-portal-footer />
  </div>
</template>

<script setup lang="ts">
import SpacePortalHeader from './components/SpacePortalHeader.vue';
import SpacePortalFooter from './components/SpacePortalFooter.vue';
import { useSpaceStore } from '@/store/modules/space';
import { useSpaceTheme } from '@/hooks/trustspace';
import { useSettingsStore } from '@/store/modules/settings';

const route = useRoute();
const spaceStore = useSpaceStore();
const { vars, space, industry } = useSpaceTheme();

watch(
  () => route.params.spaceCode as string,
  async (slug) => {
    if (!slug) return;
    await spaceStore.enterPortal(slug);
    const title = space.value?.spaceName || (industry.value ? `${industry.value.name}可信数据空间` : '可信数据空间');
    useSettingsStore().setTitle(title);
  },
  { immediate: true }
);
</script>

<style lang="scss" scoped>
.space-portal {
  display: flex;
  flex-direction: column;
  min-height: 100vh;
  background: #f5f7fb;
  color: #303133;
}

.space-portal__main {
  flex: 1;
  width: 100%;
  margin-top: 78px;
  min-height: calc(100vh - 78px - 220px);
}
</style>
