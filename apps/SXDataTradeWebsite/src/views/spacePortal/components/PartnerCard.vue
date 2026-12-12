<!--
  标题：      spacePortal/components/PartnerCard.vue
  功能：      数商卡片：Logo / 名称 / 等级标签 / 身份 / 能力标签 / 评分 / 在架产品数（联系方式后端已脱敏，此处不展示）
  当前版本：   2.0
  创建信息：   AI研发（W2） 2026-12-11
-->
<template>
  <div class="pcard" @click="emit('open', item)">
    <div class="pcard__head">
      <img v-if="item.logoUrl" :src="item.logoUrl" class="pcard__logo" alt="" />
      <span v-else class="pcard__logo pcard__logo--text">{{ (item.displayName || item.partnerName)[0] }}</span>
      <div class="pcard__name-wrap">
        <div class="pcard__name" :title="item.partnerName">{{ item.displayName || item.partnerName }}</div>
        <div class="pcard__sub">{{ label(SUBJECT_TYPE_LABEL, item.subjectType) }}<span v-if="item.regionCity"> · {{ item.regionCity }}</span></div>
      </div>
      <span class="pcard__level" :class="`pcard__level--${(item.partnerLevel || 'NORMAL').toLowerCase()}`">{{ label(PARTNER_LEVEL_LABEL, item.partnerLevel) }}</span>
    </div>
    <div class="pcard__roles">
      <span v-for="r in item.roles" :key="r" class="pcard__role">{{ label(PARTNER_ROLE_LABEL, r) }}</span>
      <span v-if="item.recommended" class="pcard__rec">推荐</span>
    </div>
    <div class="pcard__tags">
      <span v-for="t in item.capabilityTags.slice(0, 5)" :key="t" class="pcard__tag">{{ t }}</span>
      <span v-if="!item.capabilityTags.length" class="pcard__tag pcard__tag--empty">暂无能力标签</span>
    </div>
    <div class="pcard__foot">
      <span>评分 <b>{{ item.ratingScore ? Number(item.ratingScore).toFixed(1) : '—' }}</b></span>
      <span>在架产品 <b>{{ item.productCount ?? 0 }}</b></span>
      <span>浏览 <b>{{ fmtCount(item.visitCount) }}</b></span>
    </div>
  </div>
</template>

<script setup lang="ts">
import type { PortalPartnerVo } from '@/api/trustspace/portal/types';
import { fmtCount } from '@/utils/trustspace/format';
import { PARTNER_LEVEL_LABEL, PARTNER_ROLE_LABEL, SUBJECT_TYPE_LABEL, label } from './portalLabels';

defineProps<{ item: PortalPartnerVo }>();
const emit = defineEmits<{ (e: 'open', item: PortalPartnerVo): void }>();
</script>

<style lang="scss" scoped>
.pcard {
  display: flex;
  flex-direction: column;
  gap: 12px;
  padding: 18px;
  background: #fff;
  border: 1px solid #eef0f4;
  border-radius: 10px;
  cursor: pointer;
  transition: box-shadow 0.2s, transform 0.2s;
  &:hover { box-shadow: 0 8px 24px rgba(0, 0, 0, 0.08); transform: translateY(-2px); }
  &__head { display: flex; align-items: center; gap: 12px; }
  &__logo { width: 48px; height: 48px; border-radius: 10px; object-fit: cover; flex-shrink: 0; &--text { display: inline-flex; align-items: center; justify-content: center; background: var(--sp-hero-gradient); color: #fff; font-size: 20px; font-weight: 600; } }
  &__name-wrap { flex: 1; min-width: 0; }
  &__name { font-size: 16px; font-weight: 600; color: #1f2d3d; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  &__sub { font-size: 12px; color: #8c8c8c; margin-top: 2px; }
  &__level { flex-shrink: 0; padding: 2px 10px; border-radius: 12px; font-size: 12px; background: #f5f5f5; color: #8c8c8c;
    &--strategic { background: #fff7e6; color: #d46b08; } &--core { background: var(--sp-primary-lighter); color: var(--sp-primary-dark); } }
  &__roles { display: flex; gap: 6px; flex-wrap: wrap; }
  &__role { padding: 1px 8px; border: 1px solid var(--sp-primary-light); border-radius: 4px; font-size: 12px; color: var(--sp-primary); }
  &__rec { padding: 1px 8px; border-radius: 4px; font-size: 12px; background: #f6ffed; color: #389e0d; }
  &__tags { display: flex; gap: 6px; flex-wrap: wrap; min-height: 22px; }
  &__tag { padding: 1px 8px; border-radius: 4px; background: #f5f7fa; font-size: 12px; color: #606266; &--empty { color: #bfbfbf; } }
  &__foot { display: flex; gap: 16px; padding-top: 10px; border-top: 1px dashed #f0f0f0; font-size: 12px; color: #8c8c8c; b { color: #1f2d3d; font-weight: 600; } }
}
</style>
