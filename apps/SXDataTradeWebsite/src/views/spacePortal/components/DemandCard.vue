<!--
  标题：      spacePortal/components/DemandCard.vue
  功能：      需求卡片：类型 / 紧急度 / 名称 / 预算 / 提出方（脱敏）/ 期望日期 / 浏览
  当前版本：   2.0
  创建信息：   AI研发（W2） 2026-12-11
-->
<template>
  <div class="dcard" @click="$router.push(`/space/${slug}/demand/${item.demandId}`)">
    <div class="dcard__top">
      <span class="dcard__type">{{ label(DEMAND_TYPE_LABEL, item.demandType) }}</span>
      <span class="dcard__urg" :class="`is-${(item.urgency || 'MEDIUM').toLowerCase()}`">{{ label(URGENCY_LABEL, item.urgency) }}</span>
      <span class="dcard__no">{{ item.demandNo }}</span>
    </div>
    <div class="dcard__title" :title="item.demandName">{{ item.demandName }}</div>
    <div class="dcard__desc">{{ item.description }}</div>
    <div class="dcard__foot">
      <span class="dcard__budget">{{ budget }}</span>
      <span class="dcard__meta">{{ item.proposerName }} · 期望 {{ fmtDate(item.expectedDate) }} · 浏览 {{ fmtCount(item.visitCount) }}</span>
    </div>
  </div>
</template>

<script setup lang="ts">
import type { PortalDemandVo } from '@/api/trustspace/portal/types';
import { fmtAmount, fmtCount, fmtDate } from '@/utils/trustspace/format';
import { DEMAND_TYPE_LABEL, URGENCY_LABEL, label } from './portalLabels';

const props = defineProps<{ item: PortalDemandVo; slug: string }>();
const budget = computed(() => {
  const { budgetMin, budgetMax } = props.item;
  if (budgetMin == null && budgetMax == null) return '预算面议';
  return `预算 ${fmtAmount(budgetMin ?? 0)} – ${fmtAmount(budgetMax ?? budgetMin ?? 0)} 元`;
});
</script>

<style lang="scss" scoped>
.dcard {
  display: flex; flex-direction: column; gap: 10px; padding: 18px; background: #fff; border: 1px solid #eef0f4; border-radius: 10px; cursor: pointer;
  transition: box-shadow 0.2s, transform 0.2s;
  &:hover { box-shadow: 0 8px 24px rgba(0, 0, 0, 0.08); transform: translateY(-2px); }
  &__top { display: flex; align-items: center; gap: 8px; font-size: 12px; min-width: 0; }
  &__type { padding: 2px 8px; border-radius: 4px; background: var(--sp-primary-lighter); color: var(--sp-primary-dark); }
  &__urg { padding: 2px 8px; border-radius: 4px; background: #f5f5f5; color: #8c8c8c; &.is-urgent { background: #fff1f0; color: #f5222d; } &.is-high { background: #fff7e6; color: #d46b08; } }
  &__no { margin-left: auto; color: #bfbfbf; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  &__title { font-size: 16px; font-weight: 600; color: #1f2d3d; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  &__desc { font-size: 13px; color: #8c8c8c; line-height: 1.6; height: 42px; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }
  &__foot { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding-top: 10px; border-top: 1px dashed #f0f0f0; font-size: 12px; }
  &__budget { color: var(--sp-primary); font-weight: 600; font-size: 14px; white-space: nowrap; }
  &__meta { color: #8c8c8c; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
}
</style>
