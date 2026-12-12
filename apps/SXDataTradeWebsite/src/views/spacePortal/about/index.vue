<!--
  标题：      spacePortal/about/index.vue
  功能：      子空间门户 · 空间介绍：空间定位（positioning）/ 简介（intro）/ 主要数据来源（main_sources）/ 运营主体 / 统计 / 核心优势 / 战略与核心伙伴
  说明：      数据来源 GET /trustspace/portal/{slug}/about（匿名）；联系人 / 电话由后端按 MaskUtils 脱敏（赵* / 138****1003），前端不做二次处理。
  当前版本：   2.1
  创建信息：   AI研发（W2） 2026-12-11
  修改记录：   2026-12-12 AI研发（W2）移动端断点；联系信息（脱敏）
-->
<template>
  <div v-loading="loading" class="sp-about">
    <portal-error v-if="error" :msg="error.msg" />
    <template v-else-if="d">
      <div class="sp-about__banner">
        <div class="sp-about__banner-inner">
          <div class="sp-about__tags"><span v-for="t in d.industryTagList" :key="t" class="sp-about__tag">{{ t }}</span></div>
          <h1>{{ d.config.portalTitle || d.config.spaceName }}</h1>
          <p>{{ d.config.slogan }}</p>
        </div>
      </div>
      <div class="sp-about__body">
        <section class="blk">
          <h2 class="blk__title">空间定位</h2>
          <p class="blk__text">{{ d.config.positioning || d.config.intro || '暂无介绍' }}</p>
          <p v-if="d.config.positioning && d.config.intro" class="blk__text blk__text--sub">{{ d.config.intro }}</p>
          <div class="blk__kv">
            <div><span>运营主体</span><b>{{ d.config.operatorSubject || '—' }}</b></div>
            <div><span>空间负责人</span><b data-testid="about-contact">{{ d.contactName || '—' }}<template v-if="d.contactPhone"> · {{ d.contactPhone }}</template></b></div>
            <div><span>空间编码</span><b>{{ d.config.spaceCode }}</b></div>
            <div><span>生效时间</span><b>{{ fmtDate(d.config.effectiveTime) }}</b></div>
            <div><span>门户发布</span><b>{{ fmtDate(d.config.publishTime) }}</b></div>
          </div>
        </section>
        <section v-if="d.config.stats" class="stats">
          <div v-for="s in statItems" :key="s.label" class="stats__item"><b>{{ s.value }}</b><span>{{ s.label }}</span></div>
        </section>
        <section class="blk">
          <h2 class="blk__title">主要数据来源</h2>
          <div v-if="d.mainSourceList.length" class="sources"><div v-for="(s, i) in d.mainSourceList" :key="s" class="sources__item"><span class="sources__idx">{{ i + 1 }}</span>{{ s }}</div></div>
          <p v-else class="blk__text">暂未公开</p>
        </section>
        <section class="blk">
          <h2 class="blk__title">核心优势</h2>
          <div class="adv-grid">
            <div v-for="a in d.advantages" :key="a.title" class="adv"><div class="adv__title">{{ a.title }}</div><div class="adv__desc">{{ a.desc }}</div></div>
          </div>
        </section>
        <section v-if="d.strategicPartners.length" class="blk">
          <h2 class="blk__title">战略与核心伙伴</h2>
          <div class="pgrid"><partner-card v-for="p in d.strategicPartners" :key="p.partnerId" :item="p" @open="openPartner" /></div>
        </section>
        <section class="cta">
          <div><div class="cta__title">加入{{ d.config.spaceName }}</div><div class="cta__desc">成为数据商 / 服务商，发布产品、响应需求、共建行业数据生态</div></div>
          <el-button size="large" class="cta__btn" round @click="go('join')">申请入驻</el-button>
        </section>
      </div>
    </template>
  </div>
</template>

<script setup lang="ts">
import { getPortalAbout } from '@/api/trustspace/portal';
import type { PortalAboutVo, PortalPartnerVo } from '@/api/trustspace/portal/types';
import { fmtAmount, fmtDate } from '@/utils/trustspace/format';
import { usePortal } from '../components/usePortal';
import PortalError from '../components/PortalError.vue';
import PartnerCard from '../components/PartnerCard.vue';

const { slug, to, go, router, loading, error, load } = usePortal();
const d = ref<PortalAboutVo>();
const statItems = computed(() => {
  const s = d.value?.config.stats;
  if (!s) return [];
  return [
    { label: '在架产品', value: s.productCount },
    { label: '在架资源', value: s.resourceCount },
    { label: '合作数商', value: s.partnerCount },
    { label: '发布需求', value: s.demandCount },
    { label: '累计订单', value: s.orderCount },
    { label: '累计交易额（元）', value: fmtAmount(s.tradeAmount) }
  ];
});
const openPartner = (p: PortalPartnerVo) => router.push({ path: to('merchant'), query: { id: String(p.partnerId) } });
const fetch = () => load(async () => (d.value = (await getPortalAbout(slug.value)).data));
watch(slug, fetch, { immediate: true });
</script>

<style lang="scss" scoped>
.sp-about {
  min-height: 60vh;
  &__banner { background: var(--sp-hero-gradient); color: #fff; }
  &__banner-inner { max-width: 1200px; margin: 0 auto; padding: 56px 24px; h1 { margin: 0 0 10px; font-size: 36px; } p { margin: 0; font-size: 16px; opacity: 0.9; } }
  &__tags { display: flex; gap: 8px; margin-bottom: 14px; }
  &__tag { padding: 2px 10px; border-radius: 12px; background: rgba(255, 255, 255, 0.18); font-size: 12px; }
  &__body { max-width: 1200px; margin: 24px auto 48px; padding: 0 24px; display: flex; flex-direction: column; gap: 20px; }
}
.blk { padding: 28px; background: #fff; border-radius: 12px; border: 1px solid #eef0f4;
  &__title { position: relative; margin: 0 0 16px; padding-left: 14px; font-size: 20px; font-weight: 600; color: #1f2d3d; &::before { content: ''; position: absolute; left: 0; top: 4px; bottom: 4px; width: 4px; border-radius: 2px; background: var(--sp-gradient); } }
  &__text { margin: 0; font-size: 15px; line-height: 1.9; color: #606266; &--sub { margin-top: 10px; color: #8c8c8c; font-size: 14px; } }
  &__kv { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; margin-top: 20px; div { padding: 12px 14px; border-radius: 8px; background: var(--sp-primary-lighter); display: flex; flex-direction: column; gap: 4px; } span { font-size: 12px; color: #8c8c8c; } b { font-size: 14px; color: #1f2d3d; font-weight: 600; } } }
.stats { display: grid; grid-template-columns: repeat(6, 1fr); gap: 12px; &__item { padding: 18px; border-radius: 12px; background: #fff; border: 1px solid #eef0f4; text-align: center; b { display: block; font-size: 26px; color: var(--sp-primary); font-weight: 700; } span { font-size: 12px; color: #8c8c8c; } } }
.sources { display: grid; grid-template-columns: repeat(2, 1fr); gap: 10px; &__item { display: flex; align-items: center; gap: 10px; padding: 12px 14px; border-radius: 8px; background: #fafbfd; border: 1px solid #f0f0f0; font-size: 14px; color: #303133; } &__idx { width: 24px; height: 24px; border-radius: 50%; display: inline-flex; align-items: center; justify-content: center; background: var(--sp-primary); color: #fff; font-size: 12px; flex-shrink: 0; } }
.adv-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; }
.adv { padding: 16px; border-radius: 8px; background: var(--sp-primary-lighter); &__title { font-weight: 600; color: var(--sp-primary-darker); margin-bottom: 6px; } &__desc { font-size: 13px; color: #606266; line-height: 1.7; } }
.pgrid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; }
.cta { display: flex; align-items: center; justify-content: space-between; padding: 28px 32px; border-radius: 12px; background: var(--sp-hero-gradient); color: #fff;
  &__title { font-size: 22px; font-weight: 600; margin-bottom: 6px; } &__desc { font-size: 14px; opacity: 0.9; }
  &__btn.el-button { background: #fff; border-color: #fff; color: var(--sp-primary-dark); padding: 0 32px; height: 44px; } }
@media (max-width: 1024px) { .stats { grid-template-columns: repeat(3, 1fr); } .blk__kv, .adv-grid { grid-template-columns: repeat(2, 1fr); } .pgrid, .sources { grid-template-columns: 1fr; } }
@media (max-width: 768px) {
  .sp-about__banner-inner { padding: 32px 16px; h1 { font-size: 24px; } }
  .sp-about__body { padding: 0 16px; }
  .blk { padding: 16px; }
  .stats { grid-template-columns: repeat(2, 1fr); }
  .blk__kv, .adv-grid { grid-template-columns: 1fr; }
  .cta { flex-direction: column; gap: 16px; text-align: center; padding: 20px; }
}
</style>
