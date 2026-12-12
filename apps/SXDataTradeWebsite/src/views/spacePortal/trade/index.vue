<!--
  标题：      spacePortal/trade/index.vue
  功能：      子空间门户 · 交易大厅：左侧筛选（对象类型 / 子类型 / 价格类型 / 价格区间 / 更新频率 / 关键字）+ 排序 + 卡片网格 + 分页
  说明：      数据来源 GET /trustspace/portal/{slug}/trade（匿名）；筛选条件同步到 URL query，便于分享 / E2E；
              点击卡片进入 /space/:code/trade/product/:id 或 /trade/resource/:id。
  当前版本：   2.0
  创建信息：   AI研发（W2） 2026-12-11
  修改记录：   2026-12-12 AI研发（W2）移动端断点、total=0 隐藏分页；2026-12-12 第 5 轮：进入列表页埋点 COLUMN
-->
<template>
  <div class="sp-trade">
    <div class="sp-trade__banner">
      <div class="sp-trade__banner-inner">
        <h1>交易大厅</h1>
        <p>{{ space?.spaceName || '可信数据空间' }} · 在架数据产品与数据资源，支持 API / 数据集 / 报告 / 模型等多种交付形态</p>
      </div>
    </div>
    <div class="sp-trade__body">
      <aside class="filter">
        <div class="filter__group">
          <div class="filter__title">对象类型</div>
          <div class="filter__opts">
            <span class="filter__opt" :class="{ 'is-active': !query.objType }" @click="setType('')">全部</span>
            <span class="filter__opt" :class="{ 'is-active': query.objType === 'PRODUCT' }" @click="setType('PRODUCT')">数据产品</span>
            <span class="filter__opt" :class="{ 'is-active': query.objType === 'RESOURCE' }" @click="setType('RESOURCE')">数据资源</span>
          </div>
        </div>
        <div class="filter__group">
          <div class="filter__title">{{ query.objType === 'RESOURCE' ? '资源类型' : '产品形态' }}</div>
          <div class="filter__opts">
            <span class="filter__opt" :class="{ 'is-active': !query.subType }" @click="set('subType', '')">全部</span>
            <span v-for="o in subTypeOptions" :key="o.value" class="filter__opt" :class="{ 'is-active': query.subType === o.value }" @click="set('subType', o.value)">{{ o.label }}</span>
          </div>
        </div>
        <div class="filter__group">
          <div class="filter__title">价格</div>
          <div class="filter__opts">
            <span class="filter__opt" :class="{ 'is-active': !query.priceType }" @click="set('priceType', '')">全部</span>
            <span class="filter__opt" :class="{ 'is-active': query.priceType === 'FIXED' }" @click="set('priceType', 'FIXED')">固定价</span>
            <span class="filter__opt" :class="{ 'is-active': query.priceType === 'NEGOTIABLE' }" @click="set('priceType', 'NEGOTIABLE')">面议</span>
          </div>
          <div class="filter__range">
            <el-input-number v-model="query.priceMin" :min="0" :controls="false" placeholder="最低" size="small" />
            <span>–</span>
            <el-input-number v-model="query.priceMax" :min="0" :controls="false" placeholder="最高" size="small" />
            <el-button size="small" class="filter__apply" @click="search">确定</el-button>
          </div>
        </div>
        <div v-if="query.objType !== 'PRODUCT'" class="filter__group">
          <div class="filter__title">更新频率</div>
          <div class="filter__opts">
            <span class="filter__opt" :class="{ 'is-active': !query.updateFreq }" @click="set('updateFreq', '')">全部</span>
            <span v-for="f in UPDATE_FREQ_OPTIONS" :key="f" class="filter__opt" :class="{ 'is-active': query.updateFreq === f }" @click="set('updateFreq', f)">{{ f }}</span>
          </div>
        </div>
        <el-button class="filter__reset" text @click="reset">清空筛选</el-button>
      </aside>

      <main class="list">
        <div class="list__bar">
          <el-input v-model="query.keyword" class="list__search" placeholder="搜索产品 / 资源 / 提供方" clearable maxlength="50" @keyup.enter="search" @clear="search">
            <template #append><el-button @click="search">搜索</el-button></template>
          </el-input>
          <div class="list__sort">
            <span v-for="o in SORTS" :key="o.value" class="list__sort-item" :class="{ 'is-active': (query.orderBy || 'hot') === o.value }" @click="set('orderBy', o.value)">{{ o.label }}</span>
          </div>
          <span class="list__total">共 <b>{{ total }}</b> 项</span>
        </div>
        <div v-loading="loading" class="list__grid-wrap">
          <portal-error v-if="error" :msg="error.msg" :slug="slug" />
          <div v-else-if="rows.length" class="list__grid">
            <trade-card v-for="it in rows" :key="it.itemId" :item="it" :slug="slug" />
          </div>
          <div v-else-if="!loading" class="empty-tip">没有符合条件的在架对象，试试调整筛选条件</div>
        </div>
        <div v-if="total > 0 && total > pageSize" class="list__page">
          <el-pagination v-model:current-page="pageNum" :page-size="pageSize" :total="total" layout="prev, pager, next, jumper" background @current-change="fetch" />
        </div>
      </main>
    </div>
  </div>
</template>

<script setup lang="ts">
import { listPortalTrade } from '@/api/trustspace/portal';
import type { PortalTradeItemVo, PortalTradeQuery } from '@/api/trustspace/portal/types';
import { usePortal } from '../components/usePortal';
import PortalError from '../components/PortalError.vue';
import TradeCard from '../components/TradeCard.vue';
import { PRODUCT_TYPE_OPTIONS, RESOURCE_TYPE_OPTIONS, UPDATE_FREQ_OPTIONS } from '../components/portalLabels';

type Q = Omit<PortalTradeQuery, 'pageNum' | 'pageSize'>;
const SORTS: { value: NonNullable<PortalTradeQuery['orderBy']>; label: string }[] = [
  { value: 'hot', label: '综合' },
  { value: 'new', label: '最新上架' },
  { value: 'visit', label: '最多浏览' },
  { value: 'priceAsc', label: '价格 ↑' },
  { value: 'priceDesc', label: '价格 ↓' }
];

const { slug, space, route, router, loading, error, load, visitColumn } = usePortal();
visitColumn('trade');
const pageSize = 12;
const pageNum = ref(1);
const total = ref(0);
const rows = ref<PortalTradeItemVo[]>([]);
const fromQuery = (): Q => {
  const q = route.query;
  const num = (v: unknown) => (v === undefined || v === '' ? undefined : Number(v));
  return {
    objType: (q.objType as Q['objType']) || '',
    subType: (q.subType as string) || '',
    priceType: (q.priceType as Q['priceType']) || '',
    priceMin: num(q.priceMin),
    priceMax: num(q.priceMax),
    updateFreq: (q.updateFreq as string) || '',
    keyword: (q.keyword as string) || '',
    orderBy: (q.orderBy as Q['orderBy']) || 'hot'
  };
};
const query = reactive<Q>(fromQuery());
const subTypeOptions = computed(() => (query.objType === 'RESOURCE' ? RESOURCE_TYPE_OPTIONS : PRODUCT_TYPE_OPTIONS));

const fetch = () =>
  load(async () => {
    const res = await listPortalTrade(slug.value, { ...query, pageNum: pageNum.value, pageSize });
    rows.value = res.rows || [];
    total.value = res.total || 0;
  });
const syncUrl = () => {
  const q: Record<string, string> = {};
  Object.entries(query).forEach(([k, v]) => {
    if (v !== '' && v !== undefined && v !== null && !(k === 'orderBy' && v === 'hot')) q[k] = String(v);
  });
  router.replace({ query: q });
};
const search = () => {
  pageNum.value = 1;
  syncUrl();
  fetch();
};
const set = <K extends keyof Q>(k: K, v: Q[K]) => {
  query[k] = v;
  search();
};
const setType = (v: Q['objType']) => {
  query.objType = v;
  query.subType = '';
  if (v === 'PRODUCT') query.updateFreq = '';
  search();
};
const reset = () => {
  Object.assign(query, { objType: '', subType: '', priceType: '', priceMin: undefined, priceMax: undefined, updateFreq: '', keyword: '', orderBy: 'hot' });
  search();
};
watch(slug, () => { pageNum.value = 1; fetch(); }, { immediate: true });
</script>

<style lang="scss" scoped>
.sp-trade {
  &__banner { background: var(--sp-hero-gradient); color: #fff; }
  &__banner-inner { max-width: 1200px; margin: 0 auto; padding: 40px 24px; h1 { margin: 0 0 8px; font-size: 30px; } p { margin: 0; opacity: 0.9; font-size: 14px; } }
  &__body { max-width: 1200px; margin: 24px auto 48px; padding: 0 24px; display: grid; grid-template-columns: 240px 1fr; gap: 20px; align-items: start; }
}
.filter {
  position: sticky; top: 94px; padding: 18px; background: #fff; border-radius: 10px; border: 1px solid #eef0f4;
  &__group { padding-bottom: 14px; margin-bottom: 14px; border-bottom: 1px dashed #f0f0f0; }
  &__title { font-size: 13px; font-weight: 600; color: #1f2d3d; margin-bottom: 10px; }
  &__opts { display: flex; flex-wrap: wrap; gap: 6px; }
  &__opt { padding: 3px 10px; border-radius: 4px; font-size: 13px; color: #606266; background: #f5f7fa; cursor: pointer; transition: all 0.15s;
    &:hover { color: var(--sp-primary); } &.is-active { background: var(--sp-primary); color: #fff; } }
  &__range { display: flex; align-items: center; gap: 6px; margin-top: 10px; :deep(.el-input-number) { width: 70px; } }
  &__apply.el-button { background: var(--sp-primary-lighter); border-color: var(--sp-primary-light); color: var(--sp-primary-dark); }
  &__reset.el-button { color: #8c8c8c; padding: 0; }
}
.list {
  &__bar { display: flex; align-items: center; gap: 16px; padding: 12px 16px; background: #fff; border-radius: 10px; border: 1px solid #eef0f4; margin-bottom: 16px; }
  &__search { width: 320px; }
  &__sort { display: flex; gap: 4px; }
  &__sort-item { padding: 4px 12px; border-radius: 4px; font-size: 13px; color: #606266; cursor: pointer; &:hover { color: var(--sp-primary); } &.is-active { color: var(--sp-primary); font-weight: 600; background: var(--sp-primary-lighter); } }
  &__total { margin-left: auto; font-size: 13px; color: #8c8c8c; b { color: var(--sp-primary); } }
  &__grid-wrap { min-height: 320px; }
  &__grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; }
  &__page { display: flex; justify-content: center; margin-top: 24px; }
}
@media (max-width: 1024px) { .sp-trade__body { grid-template-columns: 1fr; } .filter { position: static; } .list__grid { grid-template-columns: repeat(2, 1fr); } }
@media (max-width: 768px) {
  .sp-trade__banner-inner { padding: 24px 16px; h1 { font-size: 22px; } }
  .sp-trade__body { padding: 0 16px; margin-top: 16px; }
  .list__bar { flex-wrap: wrap; gap: 8px; }
  .list__search { width: 100%; }
  .list__sort { flex-wrap: wrap; }
  .list__total { margin-left: 0; width: 100%; }
  .list__grid { grid-template-columns: 1fr; }
}
</style>
