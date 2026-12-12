<!--
  标题：      spacePortal/components/TradeCard.vue
  功能：      交易大厅 / 首页 热门产品 统一卡片（产品 / 资源）：类型徽标、热度标签、主体、价格或面议、交易量/访问量/评分
  说明：      点击进入 /space/:code/trade/product/:id 或 /trade/resource/:id；只用 var(--sp-*) 取色。
  当前版本：   2.0
  创建信息：   AI研发（W2） 2026-12-11
-->
<template>
  <div class="tcard" :class="`tcard--${item.objType.toLowerCase()}`" @click="open">
    <div class="tcard__top">
      <span class="tcard__type">{{ subTypeLabel(item.objType, item.objSubType) }}</span>
      <span v-if="item.heatTag" class="tcard__heat">{{ label(HEAT_TAG_LABEL, item.heatTag) }}</span>
      <span class="tcard__obj">{{ label(OBJ_TYPE_LABEL, item.objType) }}</span>
    </div>
    <div class="tcard__title" :title="item.objName">{{ item.objName }}</div>
    <div class="tcard__desc">{{ item.summary || item.shelfDesc || '暂无简介' }}</div>
    <div class="tcard__meta">
      <span v-if="item.subjectName">{{ item.subjectName }}</span>
      <span v-if="item.objType === 'PRODUCT' && item.deliveryMode">{{ item.deliveryMode }}</span>
      <span v-if="item.objType === 'RESOURCE' && item.updateFreq">更新：{{ item.updateFreq }}</span>
      <span v-if="item.objType === 'RESOURCE' && item.dataScale">规模：{{ item.dataScale }}</span>
    </div>
    <div class="tcard__foot">
      <span class="tcard__price" :class="{ 'is-neg': !isFixed }">{{ priceText }}</span>
      <span class="tcard__stats">
        <span v-if="item.objType === 'PRODUCT'">成交 {{ fmtCount(item.tradeCount) }}</span>
        <span>浏览 {{ fmtCount(item.visitCount) }}</span>
        <span v-if="item.reviewScore">★ {{ Number(item.reviewScore).toFixed(1) }}</span>
      </span>
    </div>
  </div>
</template>

<script setup lang="ts">
import type { PortalTradeItemVo } from '@/api/trustspace/portal/types';
import { fmtCount, fmtPrice } from '@/utils/trustspace/format';
import { HEAT_TAG_LABEL, OBJ_TYPE_LABEL, label, subTypeLabel } from './portalLabels';

const props = defineProps<{ item: PortalTradeItemVo; slug: string }>();
const router = useRouter();
const isFixed = computed(() => props.item.priceType === 'FIXED' && props.item.price !== null && props.item.price !== undefined);
const priceText = computed(() => fmtPrice(props.item.priceType, props.item.price, props.item.priceUnit));
const open = () => router.push(`/space/${props.slug}/trade/${props.item.objType === 'RESOURCE' ? 'resource' : 'product'}/${props.item.objId}`);
</script>

<style lang="scss" scoped>
.tcard {
  display: flex;
  flex-direction: column;
  gap: 10px;
  padding: 18px;
  background: #fff;
  border: 1px solid #eef0f4;
  border-radius: 10px;
  cursor: pointer;
  transition: box-shadow 0.2s, transform 0.2s, border-color 0.2s;
  &:hover { border-color: var(--sp-primary-light); box-shadow: 0 8px 24px rgba(0, 0, 0, 0.08); transform: translateY(-2px); }
  &__top { display: flex; align-items: center; gap: 8px; font-size: 12px; }
  &__type { padding: 2px 8px; border-radius: 4px; background: var(--sp-primary-lighter); color: var(--sp-primary-dark); }
  &__heat { padding: 2px 8px; border-radius: 4px; background: #fff1f0; color: #f5222d; }
  &__obj { margin-left: auto; color: #bfbfbf; }
  &__title { font-size: 16px; font-weight: 600; color: #1f2d3d; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  &__desc { font-size: 13px; color: #8c8c8c; line-height: 1.6; height: 42px; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }
  &__meta { display: flex; flex-wrap: wrap; gap: 4px 12px; font-size: 12px; color: #8c8c8c; }
  &__foot { display: flex; align-items: center; justify-content: space-between; padding-top: 10px; border-top: 1px dashed #f0f0f0; }
  &__price { font-size: 18px; font-weight: 600; color: var(--sp-primary); &.is-neg { font-size: 15px; color: #fa8c16; } }
  &__stats { display: flex; gap: 10px; font-size: 12px; color: #8c8c8c; }
}
</style>
