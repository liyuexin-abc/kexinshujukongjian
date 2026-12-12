<!--
  标题：      spacePortal/components/PortalSection.vue
  功能：      门户区块容器：标题 + 副标题 + 右侧「更多」链接 + 内容插槽；empty=true 时渲染 #empty 插槽（默认空态文案）
  当前版本：   2.0
  创建信息：   AI研发（W2） 2026-12-11
  修改记录：   2026-12-12 AI研发（W2）增加 empty 空态插槽与移动端断点
-->
<template>
  <section class="sp-section" :class="{ 'sp-section--tint': tint }">
    <div class="sp-section__inner">
      <div class="sp-section__head">
        <div>
          <h2 class="sp-section__title">{{ title }}</h2>
          <p v-if="subtitle" class="sp-section__sub">{{ subtitle }}</p>
        </div>
        <router-link v-if="more" :to="more" class="sp-section__more">查看更多 →</router-link>
      </div>
      <div v-if="empty" class="sp-section__empty">
        <slot name="empty"><div class="empty-tip">{{ emptyText || '暂无数据' }}</div></slot>
      </div>
      <slot v-else />
    </div>
  </section>
</template>

<script setup lang="ts">
defineProps<{ title: string; subtitle?: string; more?: string; tint?: boolean; empty?: boolean; emptyText?: string }>();
</script>

<style lang="scss" scoped>
.sp-section {
  padding: 48px 0;
  &--tint { background: var(--sp-primary-lighter); }
  &__inner { max-width: 1200px; margin: 0 auto; padding: 0 24px; }
  &__head { display: flex; align-items: flex-end; justify-content: space-between; margin-bottom: 24px; }
  &__title {
    position: relative;
    margin: 0;
    padding-left: 14px;
    font-size: 24px;
    font-weight: 600;
    color: #1f2d3d;
    &::before { content: ''; position: absolute; left: 0; top: 4px; bottom: 4px; width: 4px; border-radius: 2px; background: var(--sp-gradient); }
  }
  &__sub { margin: 6px 0 0 14px; font-size: 13px; color: #8c8c8c; }
  &__more { font-size: 14px; color: var(--sp-primary); text-decoration: none; white-space: nowrap; &:hover { color: var(--sp-primary-dark); } }
  &__empty { background: #fff; border: 1px dashed #e4e7ed; border-radius: 10px; }
}
@media (max-width: 768px) {
  .sp-section { padding: 28px 0; &__inner { padding: 0 16px; } &__title { font-size: 20px; } }
}
</style>
