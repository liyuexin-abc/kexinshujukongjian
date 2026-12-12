<!--
  标题：      ecoAdmin/demand/insight/index.vue
  功能：      P04 需求洞察（生态管理端 · 需求管理）
  说明：      周期 / 行业 / 类型筛选 → 结论摘要（规则模板）+ 4 指标卡 → 热门领域排行（环比 / 占比）+ 需求趋势
              + 类型分布（饼）+ 同类需求 Top10（标签聚类）+ 价格走势（一期订单，经 Gateway）+ 供需缺口（需求数 − 在架产品数）
              + 「生成需求热点分析报告」跳转报告中心（TOPIC 模板）。图表 ECharts，结构复用黄金样板页头 / stat-card。
  当前版本：   2.0
  创建信息：   AI研发(W7) 2026-12-12
-->
<template>
  <div class="list-page p-4 insight-page">
    <!-- 页头 -->
    <div class="page-head">
      <div>
        <div class="page-head__title">需求洞察</div>
        <div class="page-head__desc">基于需求库、需求超市与一期交易数据的自动分析：热门领域、趋势、类型分布、同类需求、价格走势与供需缺口。结论由规则模板生成，可复核。</div>
      </div>
      <el-button v-hasPermi="['ts:insight:report']" type="primary" icon="Document" @click="goReport">生成需求热点分析报告</el-button>
    </div>

    <!-- 筛选 -->
    <el-card shadow="never" class="query-card mb-4">
      <el-form inline label-width="60px" @submit.prevent="loadAll">
        <el-form-item label="周期">
          <el-radio-group v-model="query.period" @change="onPeriodChange">
            <el-radio-button value="7D">近 7 天</el-radio-button>
            <el-radio-button value="30D">近 30 天</el-radio-button>
            <el-radio-button value="90D">近 90 天</el-radio-button>
            <el-radio-button value="YEAR">本年</el-radio-button>
            <el-radio-button value="CUSTOM">自定义</el-radio-button>
          </el-radio-group>
          <el-date-picker v-if="query.period === 'CUSTOM'" v-model="range" type="daterange" value-format="YYYY-MM-DD" start-placeholder="开始" end-placeholder="结束" class="ml-2" style="width: 240px" @change="loadAll" />
        </el-form-item>
        <el-form-item label="行业">
          <el-select v-model="query.industryCode" clearable placeholder="全部行业" style="width: 150px" @change="loadAll">
            <el-option v-for="i in INDUSTRIES" :key="i.code" :label="i.name" :value="i.code" />
          </el-select>
        </el-form-item>
        <el-form-item label="类型">
          <el-select v-model="query.demandType" clearable placeholder="全部类型" style="width: 150px" @change="loadAll">
            <el-option v-for="d in ts_demand_type" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Refresh" :loading="loading" @click="loadAll">刷新</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 指标卡 -->
    <el-row v-loading="loading" :gutter="16" class="mb-4">
      <el-col :span="6">
        <div class="stat-card">
          <div class="stat-card__label">新增需求</div>
          <div class="stat-card__value">{{ summary?.totalDemands ?? 0 }}<span class="stat-card__unit">条</span></div>
          <div class="stat-card__hint">环比 <span :class="ratioClass(summary?.ratio)">{{ ratioText(summary?.ratio) }}</span>（上期 {{ summary?.prevDemands ?? 0 }} 条）</div>
        </div>
      </el-col>
      <el-col :span="6">
        <div class="stat-card">
          <div class="stat-card__label">需求转化商机</div>
          <div class="stat-card__value">{{ summary?.convertedOpps ?? 0 }}<span class="stat-card__unit">个</span></div>
          <div class="stat-card__hint">转化率 {{ summary?.convertRate != null ? `${summary.convertRate}%` : '—' }} · 预期价值合计 {{ fmtAmount(summary?.totalExpectedValue) }} 元</div>
        </div>
      </el-col>
      <el-col :span="6">
        <div class="stat-card">
          <div class="stat-card__label">热门领域</div>
          <div class="stat-card__value" style="font-size: 22px">{{ summary?.hotIndustryName || '—' }}</div>
          <div class="stat-card__hint">主要类型：{{ summary?.hotTypeName || '—' }}</div>
        </div>
      </el-col>
      <el-col :span="6">
        <div class="stat-card">
          <div class="stat-card__label">待认领 / 跟进中</div>
          <div class="stat-card__value">{{ summary?.unclaimed ?? 0 }}<span class="stat-card__unit">/ {{ summary?.following ?? 0 }}</span></div>
          <div class="stat-card__hint">最大缺口：{{ summary?.gapIndustryName || '—' }}{{ summary?.gapValue != null ? `（${summary.gapValue}）` : '' }}</div>
        </div>
      </el-col>
    </el-row>

    <!-- 结论摘要 -->
    <el-card shadow="never" class="mb-4 summary-card">
      <template #header><b>结论摘要</b><span class="text-xs ml-2" style="color: #8c8c8c">{{ summary?.periodStart }} ~ {{ summary?.periodEnd }} · 规则模板自动生成</span></template>
      <el-row :gutter="24">
        <el-col :span="14">
          <div class="summary-title">结论</div>
          <ol class="summary-list"><li v-for="(c, i) in summary?.conclusions || []" :key="i">{{ c }}</li></ol>
        </el-col>
        <el-col :span="10">
          <div class="summary-title">建议</div>
          <ul class="summary-list summary-list--tip"><li v-for="(s, i) in summary?.suggestions || []" :key="i">{{ s }}</li></ul>
        </el-col>
      </el-row>
    </el-card>

    <el-row :gutter="16" class="mb-4">
      <!-- 热门领域 -->
      <el-col :span="10">
        <el-card shadow="never" class="chart-card">
          <template #header><b>热门领域 · 热度排行</b></template>
          <el-table :data="hot" size="small" :show-header="true" max-height="360">
            <el-table-column label="#" width="44" align="center"><template #default="{ row }"><span class="rank" :class="{ top: (row.rank || 9) <= 3 }">{{ row.rank }}</span></template></el-table-column>
            <el-table-column label="领域" min-width="110">
              <template #default="{ row }"><span class="flex items-center gap-2"><span class="dotc" :style="{ background: industryOf(row.code)?.color }" /><b class="link" @click="drill(row.code)">{{ row.name }}</b></span></template>
            </el-table-column>
            <el-table-column prop="count" label="需求数" width="70" align="right" />
            <el-table-column label="占比" width="110"><template #default="{ row }"><el-progress :percentage="Number(row.share || 0)" :stroke-width="6" :color="industryOf(row.code)?.color" /></template></el-table-column>
            <el-table-column label="环比" width="80" align="right"><template #default="{ row }"><span :class="ratioClass(row.ratio)">{{ ratioText(row.ratio) }}</span></template></el-table-column>
          </el-table>
        </el-card>
      </el-col>
      <!-- 趋势 -->
      <el-col :span="14">
        <el-card shadow="never" class="chart-card">
          <template #header><b>需求趋势</b><span class="text-xs ml-2" style="color: #8c8c8c">{{ GRAN_LABEL[trend?.granularity || 'DAY'] }}</span></template>
          <div ref="trendRef" class="chart" />
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="16" class="mb-4">
      <el-col :span="8">
        <el-card shadow="never" class="chart-card">
          <template #header><b>类型分布</b><span class="text-xs ml-2" style="color: #8c8c8c">转化率 = 该类型转化商机数 / 需求数</span></template>
          <div ref="typeRef" class="chart chart--sm" />
          <el-table :data="types" size="small" class="type-table">
            <el-table-column prop="name" label="需求类型" min-width="90" />
            <el-table-column prop="count" label="数量" width="60" align="right" />
            <el-table-column label="占比" width="64" align="right"><template #default="{ row }">{{ row.share != null ? `${row.share}%` : '—' }}</template></el-table-column>
            <el-table-column label="转化商机" width="76" align="right"><template #default="{ row }">{{ row.convertedOpps ?? 0 }}</template></el-table-column>
            <el-table-column label="转化率" width="70" align="right"><template #default="{ row }"><b :style="{ color: row.convertRate != null && row.convertRate > 0 ? '#52c41a' : undefined }">{{ row.convertRate != null ? `${row.convertRate}%` : '—' }}</b></template></el-table-column>
          </el-table>
        </el-card>
      </el-col>
      <el-col :span="8">
        <el-card shadow="never" class="chart-card">
          <template #header><b>同类需求 Top10</b><span class="text-xs ml-2" style="color: #8c8c8c">按标签聚类</span></template>
          <el-table :data="similar" size="small" max-height="320">
            <el-table-column label="#" width="40" align="center"><template #default="{ row }">{{ row.rank }}</template></el-table-column>
            <el-table-column prop="name" label="标签" width="90"><template #default="{ row }"><el-tag size="small" effect="plain">{{ row.name }}</el-tag></template></el-table-column>
            <el-table-column prop="count" label="次数" width="56" align="right" />
            <el-table-column prop="extra" label="代表需求" min-width="120" show-overflow-tooltip />
          </el-table>
          <div v-if="!similar.length" class="empty-tip">期内暂无带标签的需求</div>
        </el-card>
      </el-col>
      <el-col :span="8">
        <el-card shadow="never" class="chart-card">
          <template #header><b>价格走势</b><span class="text-xs ml-2" style="color: #8c8c8c">一期订单 · 客单价 / 交易额</span></template>
          <div ref="priceRef" class="chart" />
        </el-card>
      </el-col>
    </el-row>

    <!-- 供需缺口 -->
    <el-card shadow="never" class="chart-card">
      <template #header>
        <b>供需缺口</b><span class="text-xs ml-2" style="color: #8c8c8c">缺口 = 有效需求数 − 在架产品数（按行业）；&gt;0 供给不足、=0 均衡、&lt;0 供给充足</span>
      </template>
      <el-row :gutter="16">
        <el-col :span="12"><div ref="gapRef" class="chart" style="height: 300px" /></el-col>
        <el-col :span="12">
          <el-table :data="gaps" size="small" border>
            <el-table-column label="行业" width="110"><template #default="{ row }"><span class="flex items-center gap-2"><span class="dotc" :style="{ background: row.color }" />{{ row.industryName }}</span></template></el-table-column>
            <el-table-column prop="demandCount" label="需求数" width="80" align="right" />
            <el-table-column prop="shelfProductCount" label="在架产品" width="80" align="right" />
            <el-table-column prop="shelfResourceCount" label="在架资源" width="80" align="right" />
            <el-table-column prop="gap" label="缺口" width="70" align="right"><template #default="{ row }"><b :style="{ color: row.gap > 0 ? '#f5222d' : row.gap < 0 ? '#52c41a' : '#8c8c8c' }">{{ row.gap > 0 ? '+' : '' }}{{ row.gap }}</b></template></el-table-column>
            <el-table-column label="判定" min-width="90"><template #default="{ row }"><span :class="pillClass(GAP_PILL[row.level])">{{ GAP_LABEL[row.level] }}</span></template></el-table-column>
          </el-table>
        </el-col>
      </el-row>
    </el-card>
  </div>
</template>

<script setup lang="ts" name="DemandInsight">
import * as echarts from 'echarts';
import { getInsightGap, getInsightHot, getInsightPrice, getInsightSimilarTop, getInsightSummary, getInsightTrend, getInsightTypeDist } from '@/api/trustspace/insight';
import type { InsightPeriod, TsInsightGapVo, TsInsightItemVo, TsInsightQuery, TsInsightSummaryVo, TsInsightTrendVo } from '@/api/trustspace/insight/types';
import { INDUSTRIES, industryOf, pillClass } from '@/enums/trustspace';
import { fmtAmount, ratioClass, ratioText } from '@/utils/trustspace/format';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const router = useRouter();
const { ts_demand_type } = toRefs<any>(proxy?.useDict('ts_demand_type'));

const GRAN_LABEL: Record<string, string> = { DAY: '按日', WEEK: '按周', MONTH: '按月', TOTAL: '累计' };
const GAP_LABEL: Record<string, string> = { SHORT: '供给不足', BALANCED: '供需均衡', SURPLUS: '供给充足' };
/** 缺口等级映射到 status-pill 语义色（枚举值复用 enums/trustspace 已有键） */
const GAP_PILL: Record<string, string> = { SHORT: 'FAILED', BALANCED: 'PENDING', SURPLUS: 'SUCCESS' };

const loading = ref(false);
const query = reactive<{ period: InsightPeriod; industryCode?: string; demandType?: string }>({ period: '30D', industryCode: undefined, demandType: undefined });
const range = ref<[string, string] | null>(null);
const summary = ref<TsInsightSummaryVo>();
const hot = ref<TsInsightItemVo[]>([]);
const trend = ref<TsInsightTrendVo>();
const types = ref<TsInsightItemVo[]>([]);
const similar = ref<TsInsightItemVo[]>([]);
const price = ref<TsInsightTrendVo>();
const gaps = ref<TsInsightGapVo[]>([]);

const trendRef = ref<HTMLDivElement>();
const typeRef = ref<HTMLDivElement>();
const priceRef = ref<HTMLDivElement>();
const gapRef = ref<HTMLDivElement>();
const charts: echarts.ECharts[] = [];
const chartOf = (el?: HTMLDivElement) => {
  if (!el) return null;
  let c = echarts.getInstanceByDom(el);
  if (!c) {
    c = echarts.init(el);
    charts.push(c);
  }
  return c;
};

const params = (): TsInsightQuery => ({
  period: query.period,
  start: query.period === 'CUSTOM' ? range.value?.[0] : undefined,
  end: query.period === 'CUSTOM' ? range.value?.[1] : undefined,
  industryCode: query.industryCode || undefined,
  demandType: query.demandType || undefined
});

const onPeriodChange = () => {
  if (query.period !== 'CUSTOM') {
    range.value = null;
    loadAll();
  }
};

const loadAll = async () => {
  if (query.period === 'CUSTOM' && !range.value) return;
  loading.value = true;
  try {
    const p = params();
    const [s, h, t, ty, si, pr, g] = await Promise.all([
      getInsightSummary(p),
      getInsightHot(p),
      getInsightTrend(p),
      getInsightTypeDist(p),
      getInsightSimilarTop({ ...p, top: 10 }),
      getInsightPrice(p),
      getInsightGap(p)
    ]);
    summary.value = s.data;
    hot.value = h.data || [];
    trend.value = t.data;
    types.value = ty.data || [];
    similar.value = si.data || [];
    price.value = pr.data;
    gaps.value = g.data || [];
    await nextTick();
    renderCharts();
  } finally {
    loading.value = false;
  }
};

const renderCharts = () => {
  const axisStyle = { axisLine: { lineStyle: { color: '#e8e8e8' } }, axisLabel: { color: '#8c8c8c' } };
  // 趋势：柱（需求数）+ 线（预期价值）
  const tc = chartOf(trendRef.value);
  if (tc && trend.value) {
    const [cnt, amt] = trend.value.series;
    tc.setOption({
      tooltip: { trigger: 'axis' },
      legend: { top: 0 },
      grid: { left: 48, right: 64, top: 36, bottom: 28 },
      xAxis: { type: 'category', data: trend.value.x, ...axisStyle },
      yAxis: [
        { type: 'value', name: '需求数', minInterval: 1, splitLine: { lineStyle: { color: '#f0f0f0' } } },
        { type: 'value', name: '预期价值(元)', splitLine: { show: false } }
      ],
      series: [
        { name: cnt?.name, type: 'bar', data: cnt?.data || [], itemStyle: { color: '#177FFF99', borderRadius: [3, 3, 0, 0] }, barMaxWidth: 26 },
        { name: amt?.name, type: 'line', yAxisIndex: 1, smooth: true, data: amt?.data || [], itemStyle: { color: '#52c41a' }, areaStyle: { color: '#52c41a14' } }
      ]
    }, true);
  }
  // 类型分布：环形饼
  const yc = chartOf(typeRef.value);
  if (yc) {
    yc.setOption({
      tooltip: { trigger: 'item', formatter: '{b}: {c} 条 ({d}%)' },
      legend: { bottom: 0, type: 'scroll' },
      series: [{ type: 'pie', radius: ['38%', '66%'], center: ['50%', '45%'], data: types.value.map((t) => ({ name: t.name, value: t.count })), label: { formatter: '{b}\n{d}%' } }]
    }, true);
  }
  // 价格走势
  const pc = chartOf(priceRef.value);
  if (pc && price.value) {
    const s = price.value.series;
    pc.setOption({
      tooltip: { trigger: 'axis' },
      legend: { top: 0, data: s.map((x) => x.name) },
      grid: { left: 56, right: 56, top: 36, bottom: 28 },
      xAxis: { type: 'category', data: price.value.x, ...axisStyle },
      yAxis: [{ type: 'value', name: '客单价', splitLine: { lineStyle: { color: '#f0f0f0' } } }, { type: 'value', name: '交易额', splitLine: { show: false } }],
      series: s.map((x, i) => ({
        name: x.name,
        type: i === 2 ? 'bar' : 'line',
        yAxisIndex: i === 1 ? 1 : 0,
        smooth: true,
        data: x.data,
        barMaxWidth: 18,
        itemStyle: { color: ['#fa8c16', '#177FFF', '#d9d9d9'][i] },
        ...(i === 2 ? { yAxisIndex: 1 } : {})
      }))
    }, true);
  }
  // 供需缺口：双向条形
  const gc = chartOf(gapRef.value);
  if (gc) {
    const g = [...gaps.value].reverse();
    gc.setOption({
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
      legend: { top: 0 },
      grid: { left: 70, right: 24, top: 36, bottom: 20 },
      xAxis: { type: 'value', minInterval: 1, ...axisStyle },
      yAxis: { type: 'category', data: g.map((x) => x.industryName), axisLabel: { color: '#595959' } },
      series: [
        { name: '需求数', type: 'bar', data: g.map((x) => x.demandCount), itemStyle: { color: '#177FFF' }, barMaxWidth: 14 },
        { name: '在架产品', type: 'bar', data: g.map((x) => x.shelfProductCount), itemStyle: { color: '#52c41a' }, barMaxWidth: 14 },
        { name: '缺口', type: 'bar', data: g.map((x) => x.gap), itemStyle: { color: (p: any) => (p.value > 0 ? '#f5222d' : '#bfbfbf') }, barMaxWidth: 14, label: { show: true, position: 'right', formatter: (p: any) => (p.value > 0 ? '+' : '') + p.value } }
      ]
    }, true);
  }
};

const drill = (industryCode: string) => router.push({ path: '/eco-admin/demand/library', query: { industryCode } });
const goReport = () => router.push({ path: '/space-admin/analysis/report', query: { action: 'create', template: 'TOPIC' } });

const onResize = () => charts.forEach((c) => c.resize());
onMounted(async () => {
  await loadAll();
  window.addEventListener('resize', onResize);
});
onBeforeUnmount(() => {
  window.removeEventListener('resize', onResize);
  charts.forEach((c) => c.dispose());
  charts.length = 0;
});
</script>

<style lang="scss" scoped>
.chart-card {
  :deep(.el-card__header) {
    padding: 12px 16px;
  }
  .chart {
    height: 320px;
  }
}
.summary-card {
  :deep(.el-card__header) {
    padding: 12px 16px;
  }
}
.summary-title {
  font-weight: 600;
  margin-bottom: 6px;
  color: #262626;
}
.summary-list {
  margin: 0;
  padding-left: 20px;
  line-height: 1.9;
  color: #434343;
  &--tip li::marker {
    color: #fa8c16;
  }
}
.rank {
  display: inline-block;
  width: 20px;
  height: 20px;
  line-height: 20px;
  border-radius: 4px;
  background: #f0f0f0;
  color: #8c8c8c;
  font-size: 12px;
  &.top {
    background: #fff1f0;
    color: #f5222d;
    font-weight: 600;
  }
}
.chart--sm {
  height: 170px;
}
.type-table {
  margin-top: 4px;
}
</style>
