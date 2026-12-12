<!--
  标题：      spacePortal/demand/index.vue
  功能：      子空间门户 · 需求大厅：类型 / 紧急度 / 关键字筛选 + 需求卡片 + 「加载更多」（每次 10 条）
  说明：      数据来源 GET /trustspace/portal/{slug}/demand（匿名，仅已上架需求，提出方 / 联系人已脱敏）；点击进入 /space/:code/demand/:id。
  当前版本：   2.0
  创建信息：   AI研发（W2） 2026-12-11
  修改记录：   2026-12-12 AI研发（W2）移动端断点、total=0 隐藏加载更多；2026-12-12 第 5 轮：进入列表页埋点 COLUMN
-->
<template>
  <div class="sp-demand">
    <div class="sp-demand__banner">
      <div class="sp-demand__banner-inner">
        <h1>需求大厅</h1>
        <p>{{ space?.spaceName || '可信数据空间' }} · 已发布的数据采购 / 加工 / 咨询 / 集成需求，欢迎数商响应对接</p>
      </div>
    </div>
    <div class="sp-demand__body">
      <div class="bar">
        <div class="bar__group"><span class="bar__label">类型</span>
          <span class="bar__opt" :class="{ 'is-active': !query.demandType }" @click="set('demandType', '')">全部</span>
          <span v-for="o in DEMAND_TYPE_OPTIONS" :key="o.value" class="bar__opt" :class="{ 'is-active': query.demandType === o.value }" @click="set('demandType', o.value)">{{ o.label }}</span>
        </div>
        <div class="bar__group"><span class="bar__label">紧急度</span>
          <span class="bar__opt" :class="{ 'is-active': !query.urgency }" @click="set('urgency', '')">全部</span>
          <span v-for="o in URGENCY_OPTIONS" :key="o.value" class="bar__opt" :class="{ 'is-active': query.urgency === o.value }" @click="set('urgency', o.value)">{{ o.label }}</span>
        </div>
        <div class="bar__search">
          <el-input v-model="query.keyword" placeholder="搜索需求名称 / 提出方 / 标签" clearable maxlength="50" @keyup.enter="search" @clear="search">
            <template #append><el-button @click="search">搜索</el-button></template>
          </el-input>
          <span class="bar__total">共 <b>{{ total }}</b> 条</span>
        </div>
      </div>
      <div v-loading="loading" class="grid-wrap">
        <portal-error v-if="error" :msg="error.msg" :slug="slug" />
        <div v-else-if="rows.length" class="grid">
          <demand-card v-for="d in rows" :key="d.shelfId" :item="d" :slug="slug" />
        </div>
        <div v-else-if="!loading" class="empty-tip">暂无符合条件的需求</div>
      </div>
      <div v-if="total > 0 && rows.length < total" class="more">
        <el-button class="more__btn" round :loading="loading" @click="loadMore">加载更多（已显示 {{ rows.length }} / {{ total }}）</el-button>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { listPortalDemand } from '@/api/trustspace/portal';
import type { PortalDemandQuery, PortalDemandVo } from '@/api/trustspace/portal/types';
import { usePortal } from '../components/usePortal';
import PortalError from '../components/PortalError.vue';
import DemandCard from '../components/DemandCard.vue';
import { DEMAND_TYPE_OPTIONS, URGENCY_OPTIONS } from '../components/portalLabels';

type Q = Omit<PortalDemandQuery, 'pageNum' | 'pageSize'>;
const { slug, space, loading, error, load, visitColumn } = usePortal();
visitColumn('demand');
const pageSize = 10;
const pageNum = ref(1);
const total = ref(0);
const rows = ref<PortalDemandVo[]>([]);
const query = reactive<Q>({ demandType: '', urgency: '', keyword: '' });

const fetch = (append = false) =>
  load(async () => {
    const res = await listPortalDemand(slug.value, { ...query, pageNum: pageNum.value, pageSize });
    rows.value = append ? [...rows.value, ...(res.rows || [])] : res.rows || [];
    total.value = res.total || 0;
  });
const search = () => { pageNum.value = 1; fetch(); };
const set = <K extends keyof Q>(k: K, v: Q[K]) => { query[k] = v; search(); };
const loadMore = () => { pageNum.value += 1; fetch(true); };
watch(slug, search, { immediate: true });
</script>

<style lang="scss" scoped>
.sp-demand {
  &__banner { background: var(--sp-hero-gradient); color: #fff; }
  &__banner-inner { max-width: 1200px; margin: 0 auto; padding: 40px 24px; h1 { margin: 0 0 8px; font-size: 30px; } p { margin: 0; opacity: 0.9; font-size: 14px; } }
  &__body { max-width: 1200px; margin: 24px auto 48px; padding: 0 24px; }
}
.bar {
  padding: 8px 20px; background: #fff; border-radius: 10px; border: 1px solid #eef0f4; margin-bottom: 16px;
  &__group { display: flex; align-items: center; flex-wrap: wrap; gap: 6px; padding: 8px 0; border-bottom: 1px dashed #f0f0f0; }
  &__label { width: 52px; font-size: 13px; color: #8c8c8c; }
  &__opt { padding: 3px 12px; border-radius: 4px; font-size: 13px; color: #606266; cursor: pointer; &:hover { color: var(--sp-primary); } &.is-active { background: var(--sp-primary); color: #fff; } }
  &__search { display: flex; align-items: center; gap: 16px; padding: 10px 0 8px; .el-input { width: 320px; } }
  &__total { margin-left: auto; font-size: 13px; color: #8c8c8c; b { color: var(--sp-primary); } }
}
.grid-wrap { min-height: 320px; }
.grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 16px; > * { min-width: 0; } }
.more { display: flex; justify-content: center; margin-top: 24px; &__btn.el-button { color: var(--sp-primary); border-color: var(--sp-primary-light); background: var(--sp-primary-lighter); padding: 0 32px; } }
@media (max-width: 768px) {
  .sp-demand__banner-inner { padding: 24px 16px; h1 { font-size: 22px; } }
  .sp-demand__body { padding: 0 16px; margin-top: 16px; }
}
@media (max-width: 768px) {
  .bar { padding: 6px 12px; &__label { width: 100%; padding-top: 4px; } &__search { flex-wrap: wrap; .el-input { width: 100%; } } &__total { margin-left: 0; } }
  .grid { grid-template-columns: 1fr; }
}
</style>
