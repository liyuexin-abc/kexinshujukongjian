<!--
  标题：      spacePortal/merchant/index.vue
  功能：      子空间门户 · 数商大厅：等级 / 身份 / 主体类型 / 关键字筛选 + 伙伴卡片网格 + 分页 + 数商主页抽屉（档案 / 能力 / 在架产品 / 发起合作咨询）
  说明：      数据来源 GET /trustspace/portal/{slug}/merchant[/{id}]（匿名，联系方式后端已脱敏）；?id= 直接打开抽屉（首页推荐 / 产品详情跳入）。
  当前版本：   2.0
  创建信息：   AI研发（W2） 2026-12-11
  修改记录：   2026-12-12 AI研发（W2）移动端断点、total=0 隐藏分页、抽屉全宽；打开数商主页抽屉调用 visit 埋点一次（PARTNER）；2026-12-12 第 5 轮：进入列表页埋点 COLUMN
-->
<template>
  <div class="sp-merchant">
    <div class="sp-merchant__banner">
      <div class="sp-merchant__banner-inner">
        <h1>数商大厅</h1>
        <p>{{ space?.spaceName || '可信数据空间' }} · 已入驻的数据商 / 服务商 / 第三方机构，按战略、核心、普通三级分层</p>
      </div>
    </div>
    <div class="sp-merchant__body">
      <div class="bar">
        <div class="bar__group"><span class="bar__label">等级</span>
          <span class="bar__opt" :class="{ 'is-active': !query.partnerLevel }" @click="set('partnerLevel', '')">全部</span>
          <span v-for="o in PARTNER_LEVEL_OPTIONS" :key="o.value" class="bar__opt" :class="{ 'is-active': query.partnerLevel === o.value }" @click="set('partnerLevel', o.value)">{{ o.label }}</span>
        </div>
        <div class="bar__group"><span class="bar__label">身份</span>
          <span class="bar__opt" :class="{ 'is-active': !query.role }" @click="set('role', '')">全部</span>
          <span v-for="o in PARTNER_ROLE_OPTIONS" :key="o.value" class="bar__opt" :class="{ 'is-active': query.role === o.value }" @click="set('role', o.value)">{{ o.label }}</span>
        </div>
        <div class="bar__group"><span class="bar__label">类型</span>
          <span class="bar__opt" :class="{ 'is-active': !query.subjectType }" @click="set('subjectType', '')">全部</span>
          <span v-for="o in SUBJECT_TYPE_OPTIONS" :key="o.value" class="bar__opt" :class="{ 'is-active': query.subjectType === o.value }" @click="set('subjectType', o.value)">{{ o.label }}</span>
        </div>
        <div class="bar__search">
          <el-input v-model="query.keyword" placeholder="搜索数商名称 / 能力标签" clearable maxlength="50" @keyup.enter="search" @clear="search">
            <template #append><el-button @click="search">搜索</el-button></template>
          </el-input>
          <span class="bar__total">共 <b>{{ total }}</b> 家</span>
        </div>
      </div>
      <div v-loading="loading" class="grid-wrap">
        <portal-error v-if="error" :msg="error.msg" :slug="slug" />
        <div v-else-if="rows.length" class="grid">
          <partner-card v-for="p in rows" :key="p.partnerId" :item="p" @open="openDetail(p.partnerId)" />
        </div>
        <div v-else-if="!loading" class="empty-tip">没有符合条件的数商</div>
      </div>
      <div v-if="total > 0 && total > pageSize" class="page">
        <el-pagination v-model:current-page="pageNum" :page-size="pageSize" :total="total" layout="prev, pager, next" background @current-change="fetch" />
      </div>
    </div>

    <el-drawer v-model="drawer" :size="drawerSize" :with-header="false" destroy-on-close @closed="onDrawerClosed">
      <div v-loading="detailLoading" class="pd">
        <template v-if="detail">
          <div class="pd__head">
            <img v-if="detail.logoUrl" :src="detail.logoUrl" class="pd__logo" alt="" />
            <span v-else class="pd__logo pd__logo--text">{{ (detail.displayName || detail.partnerName)[0] }}</span>
            <div class="pd__name-wrap">
              <div class="pd__name">{{ detail.partnerName }}</div>
              <div class="pd__sub">
                <span class="pd__level" :class="`is-${(detail.partnerLevel || 'NORMAL').toLowerCase()}`">{{ label(PARTNER_LEVEL_LABEL, detail.partnerLevel) }}</span>
                <span v-for="r in detail.roles" :key="r" class="pd__role">{{ label(PARTNER_ROLE_LABEL, r) }}</span>
                <span v-if="detail.recommended" class="pd__rec">空间推荐</span>
              </div>
            </div>
            <div class="pd__score"><b>{{ detail.ratingScore ? Number(detail.ratingScore).toFixed(1) : '—' }}</b><span>服务评分</span></div>
          </div>
          <div class="pd__intro">{{ detail.intro || detail.capabilityDesc || '暂无简介' }}</div>
          <div class="pd__tags"><span v-for="t in detail.capabilityTags" :key="t" class="pd__tag">{{ t }}</span></div>
          <el-descriptions :column="2" border size="small" class="pd__desc">
            <el-descriptions-item label="伙伴编号">{{ detail.partnerNo }}</el-descriptions-item>
            <el-descriptions-item label="主体类型">{{ label(SUBJECT_TYPE_LABEL, detail.subjectType) }}</el-descriptions-item>
            <el-descriptions-item label="信用代码">{{ detail.creditCode || '—' }}</el-descriptions-item>
            <el-descriptions-item label="所在地">{{ detail.regionCity || '—' }}</el-descriptions-item>
            <el-descriptions-item label="注册资本">{{ detail.registerCapital ? fmtAmount(detail.registerCapital) + ' 元' : '—' }}</el-descriptions-item>
            <el-descriptions-item label="成立日期">{{ fmtDate(detail.establishDate) }}</el-descriptions-item>
            <el-descriptions-item label="联系人">{{ detail.contactName || '—' }}</el-descriptions-item>
            <el-descriptions-item label="联系电话">{{ detail.contactPhone || '—' }}</el-descriptions-item>
            <el-descriptions-item label="合作起始">{{ fmtDate(detail.coopStartDate) }}</el-descriptions-item>
            <el-descriptions-item label="浏览量">{{ fmtCount(detail.visitCount) }}</el-descriptions-item>
            <el-descriptions-item v-if="detail.businessScope" label="经营范围" :span="2">{{ detail.businessScope }}</el-descriptions-item>
            <el-descriptions-item v-if="detail.capabilityDesc" label="能力描述" :span="2">{{ detail.capabilityDesc }}</el-descriptions-item>
          </el-descriptions>
          <div class="pd__sec-title">在架产品（{{ detail.products?.length || 0 }}）</div>
          <div v-if="detail.products?.length" class="pd__products">
            <trade-card v-for="p in detail.products" :key="p.itemId" :item="p" :slug="slug" />
          </div>
          <div v-else class="empty-tip">该数商暂无在架产品</div>
          <div class="pd__foot">
            <el-button type="primary" size="large" class="pd__btn" @click="consultRef?.open()">发起合作咨询</el-button>
            <span class="pd__hint">联系方式已脱敏，通过咨询由运营人员对接</span>
          </div>
          <consult-dialog ref="consultRef" :slug="slug" obj-type="PARTNER" :obj-id="detail.partnerId" :obj-name="detail.partnerName" title="合作咨询" placeholder="请描述合作意向、数据需求或服务需求" />
        </template>
        <portal-error v-else-if="detailError" :msg="detailError" :slug="slug" />
      </div>
    </el-drawer>
  </div>
</template>

<script setup lang="ts">
import { getPortalMerchant, listPortalMerchant } from '@/api/trustspace/portal';
import type { PortalPartnerQuery, PortalPartnerVo } from '@/api/trustspace/portal/types';
import { fmtAmount, fmtCount, fmtDate } from '@/utils/trustspace/format';
import { usePortal } from '../components/usePortal';
import PortalError from '../components/PortalError.vue';
import PartnerCard from '../components/PartnerCard.vue';
import TradeCard from '../components/TradeCard.vue';
import ConsultDialog from '../components/ConsultDialog.vue';
import { PARTNER_LEVEL_LABEL, PARTNER_LEVEL_OPTIONS, PARTNER_ROLE_LABEL, PARTNER_ROLE_OPTIONS, SUBJECT_TYPE_LABEL, SUBJECT_TYPE_OPTIONS, label } from '../components/portalLabels';

type Q = Omit<PortalPartnerQuery, 'pageNum' | 'pageSize'>;
const { slug, space, route, router, loading, error, load, visit, visitColumn } = usePortal();
visitColumn('merchant');
const pageSize = 12;
const pageNum = ref(1);
const total = ref(0);
const rows = ref<PortalPartnerVo[]>([]);
const query = reactive<Q>({ partnerLevel: (route.query.partnerLevel as string) || '', role: (route.query.role as string) || '', subjectType: (route.query.subjectType as string) || '', keyword: (route.query.keyword as string) || '' });

const fetch = () =>
  load(async () => {
    const res = await listPortalMerchant(slug.value, { ...query, pageNum: pageNum.value, pageSize });
    rows.value = res.rows || [];
    total.value = res.total || 0;
  });
const search = () => {
  pageNum.value = 1;
  const q: Record<string, string> = {};
  Object.entries(query).forEach(([k, v]) => { if (v) q[k] = String(v); });
  if (route.query.id) q.id = String(route.query.id);
  router.replace({ query: q });
  fetch();
};
const set = <K extends keyof Q>(k: K, v: Q[K]) => { query[k] = v; search(); };

// ---- 详情抽屉
const drawer = ref(false);
const drawerSize = computed(() => (typeof window !== 'undefined' && window.innerWidth <= 768 ? '100%' : '640px'));
const detailLoading = ref(false);
const detail = ref<PortalPartnerVo>();
const detailError = ref('');
const consultRef = ref<InstanceType<typeof ConsultDialog>>();
const openDetail = async (id: number | string) => {
  drawer.value = true;
  detail.value = undefined;
  detailError.value = '';
  detailLoading.value = true;
  if (String(route.query.id) !== String(id)) router.replace({ query: { ...route.query, id: String(id) } });
  try {
    detail.value = (await getPortalMerchant(slug.value, id)).data;
    visit('PARTNER', detail.value?.partnerId ?? id);
  } catch {
    detailError.value = '该数商不存在或未在本空间合作';
  } finally {
    detailLoading.value = false;
  }
};
const onDrawerClosed = () => {
  if (route.query.id) {
    const q = { ...route.query };
    delete q.id;
    router.replace({ query: q });
  }
};
watch(slug, () => { pageNum.value = 1; fetch(); if (route.query.id) openDetail(String(route.query.id)); }, { immediate: true });
</script>

<style lang="scss" scoped>
.sp-merchant {
  &__banner { background: var(--sp-hero-gradient); color: #fff; }
  &__banner-inner { max-width: 1200px; margin: 0 auto; padding: 40px 24px; h1 { margin: 0 0 8px; font-size: 30px; } p { margin: 0; opacity: 0.9; font-size: 14px; } }
  &__body { max-width: 1200px; margin: 24px auto 48px; padding: 0 24px; }
}
.bar {
  padding: 8px 20px; background: #fff; border-radius: 10px; border: 1px solid #eef0f4; margin-bottom: 16px;
  &__group { display: flex; align-items: center; flex-wrap: wrap; gap: 6px; padding: 8px 0; border-bottom: 1px dashed #f0f0f0; }
  &__label { width: 48px; font-size: 13px; color: #8c8c8c; }
  &__opt { padding: 3px 12px; border-radius: 4px; font-size: 13px; color: #606266; cursor: pointer; &:hover { color: var(--sp-primary); } &.is-active { background: var(--sp-primary); color: #fff; } }
  &__search { display: flex; align-items: center; gap: 16px; padding: 10px 0 8px; .el-input { width: 320px; } }
  &__total { margin-left: auto; font-size: 13px; color: #8c8c8c; b { color: var(--sp-primary); } }
}
.grid-wrap { min-height: 320px; }
.grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; }
.page { display: flex; justify-content: center; margin-top: 24px; }
.pd {
  padding: 8px 4px; min-height: 300px;
  &__head { display: flex; align-items: center; gap: 14px; }
  &__logo { width: 64px; height: 64px; border-radius: 12px; object-fit: cover; &--text { display: inline-flex; align-items: center; justify-content: center; background: var(--sp-hero-gradient); color: #fff; font-size: 26px; font-weight: 600; } }
  &__name-wrap { flex: 1; min-width: 0; }
  &__name { font-size: 20px; font-weight: 600; color: #1f2d3d; }
  &__sub { display: flex; gap: 6px; flex-wrap: wrap; margin-top: 6px; font-size: 12px; }
  &__level { padding: 1px 10px; border-radius: 10px; background: #f5f5f5; color: #8c8c8c; &.is-strategic { background: #fff7e6; color: #d46b08; } &.is-core { background: var(--sp-primary-lighter); color: var(--sp-primary-dark); } }
  &__role { padding: 1px 8px; border: 1px solid var(--sp-primary-light); border-radius: 4px; color: var(--sp-primary); }
  &__rec { padding: 1px 8px; border-radius: 4px; background: #f6ffed; color: #389e0d; }
  &__score { text-align: center; b { display: block; font-size: 28px; color: var(--sp-primary); } span { font-size: 12px; color: #8c8c8c; } }
  &__intro { margin: 16px 0 10px; font-size: 14px; color: #606266; line-height: 1.8; }
  &__tags { display: flex; gap: 6px; flex-wrap: wrap; margin-bottom: 16px; }
  &__tag { padding: 2px 10px; border-radius: 4px; background: var(--sp-primary-lighter); color: var(--sp-primary-dark); font-size: 12px; }
  &__sec-title { margin: 20px 0 10px; font-size: 15px; font-weight: 600; color: #1f2d3d; }
  &__products { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
  &__foot { display: flex; align-items: center; gap: 12px; margin-top: 24px; padding-top: 16px; border-top: 1px solid #f0f0f0; }
  &__btn.el-button { background: var(--sp-primary); border-color: var(--sp-primary); }
  &__hint { font-size: 12px; color: #bfbfbf; }
}
@media (max-width: 1024px) { .grid { grid-template-columns: repeat(2, 1fr); } }
@media (max-width: 768px) {
  .sp-merchant__banner-inner { padding: 24px 16px; h1 { font-size: 22px; } }
  .sp-merchant__body { padding: 0 16px; margin-top: 16px; }
  .pd__products { grid-template-columns: 1fr; }
}
@media (max-width: 768px) {
  .bar { padding: 6px 12px; &__label { width: 100%; padding-top: 4px; } &__search { flex-wrap: wrap; .el-input { width: 100%; } } &__total { margin-left: 0; } }
  .grid { grid-template-columns: 1fr; }
}
</style>
