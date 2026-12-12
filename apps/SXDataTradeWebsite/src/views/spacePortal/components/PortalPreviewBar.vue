<!--
  标题：      spacePortal/components/PortalPreviewBar.vue
  功能：      子空间门户 · 预览模式提示条（?preview=1 且已登录时显示，读取未发布的门户配置）
  说明：      仅展示；配置来源由 usePortal → store.enterPortal(slug, true) 决定。颜色全部来自 var(--sp-*)。
  当前版本：   1.0
  创建信息：   AI研发（W2） 2026-12-12
-->
<template>
  <div v-if="preview" class="sp-preview-bar" data-testid="portal-preview-bar">
    <el-icon><View /></el-icon>
    <span>预览模式：当前展示的是<b>未发布</b>的门户配置，仅配置人员可见</span>
    <a class="sp-preview-bar__exit" @click="exit">退出预览</a>
  </div>
</template>

<script setup lang="ts">
import { View } from '@element-plus/icons-vue';
import { useRoute, useRouter } from 'vue-router';

defineProps<{ preview: boolean }>();
const route = useRoute();
const router = useRouter();
const exit = () => {
  const q = { ...route.query };
  delete q.preview;
  router.replace({ path: route.path, query: q }).then(() => window.location.reload());
};
</script>

<style lang="scss" scoped>
.sp-preview-bar {
  display: flex; align-items: center; justify-content: center; gap: 8px; padding: 8px 16px;
  background: var(--sp-primary-lighter); color: var(--sp-primary-darker); font-size: 13px;
  border-bottom: 1px solid var(--sp-primary-light);
  b { font-weight: 600; margin: 0 2px; }
  &__exit { margin-left: 12px; color: var(--sp-primary); cursor: pointer; text-decoration: underline; }
}
</style>
