<!--
  标题：      spaceAdmin/analysis/cockpit/index.vue
  功能：      P21 生态经营总览：空间范围 + 统计周期 + 对比口径 + 7 指标卡（含环比箭头）+ 交易趋势 + 行业/区域分布 + Top10 产品/伙伴 + 60s 自动刷新 + 下钻
  说明：      数据来源 GET /trustspace/stat/{overview,trend,distribution,top}（spaceId=0 全部空间，仅管理员可选）；
              指标口径 = ts_stat_daily（订单经一期 Gateway 汇总），页面标注分母仅含当前可见范围；
              自动刷新定时器在 onBeforeUnmount 清理；下钻跳转目标页 query 以目标页 queryParams 为准。
  当前版本：   2.0
  创建信息：   AI研发（W6） 2026-12-12
-->
<template>
  <div class="list-page p-4 cockpit-page">
    <div class="page-head">
      <div class="flex items-center gap-3">
        <span class="dotc" style="width: 14px; height: 14px" :style="{ background: headColor }" />
        <div>
          <div class="page-head__title">
            生态经营总览
            <span v-if="overview" class="text-xs text-gray-400 font-normal ml-2">{{ overview.spaceName }}</span>
          </div>
          <div class="page-head__desc">
            统计周期 {{ overview?.periodStart }} ~ {{ overview?.periodEnd }}；{{ compare === 'YOY' ? '同比' : '环比' }}对比 {{ overview?.prevStart }} ~ {{ overview?.prevEnd }}；
            分母仅含当前可见范围（{{ overview?.spaceCount || 0 }} 个空间），订单与交易额取自一期，汇总至 {{ overview?.lastStatDate || '—' }}。
          </div>
        </div>
      </div>
      <div class="flex items-center gap-2 flex-wrap justify-end">
        <el-select v-model="spaceId" class="space-select" placeholder="空间范围" style="width: 200px" @change="loadAll">
          <el-option v-if="isAdmin" label="全部空间" value="0" />
          <el-option v-for="s in spaceStore.mySpaces" :key="s.spaceId" :label="s.spaceName" :value="String(s.spaceId)" />
        </el-select>
        <el-radio-group v-model="period" v-hasPermi="['ts:cockpit:period']" size="default" @change="onPeriodChange">
          <el-radio-button value="TODAY">今日</el-radio-button>
          <el-radio-button value="7D">近 7 天</el-radio-button>
          <el-radio-button value="30D">近 30 天</el-radio-button>
          <el-radio-button value="90D">近 90 天</el-radio-button>
          <el-radio-button value="YEAR">本年</el-radio-button>
          <el-radio-button value="CUSTOM">自定义</el-radio-button>
        </el-radio-group>
        <el-date-picker
          v-if="period === 'CUSTOM'"
          v-model="range"
          type="daterange"
          value-format="YYYY-MM-DD"
          start-placeholder="开始"
          end-placeholder="结束"
          :disabled-date="(d: Date) => d.getTime() > Date.now()"
          style="width: 240px"
          @change="loadAll"
        />
        <el-select v-model="compare" style="width: 90px" @change="loadAll">
          <el-option label="环比" value="MOM" />
          <el-option label="同比" value="YOY" />
        </el-select>
        <el-tooltip :content="autoRefresh ? '自动刷新开启（60s）' : '自动刷新已关闭'">
          <el-switch v-model="autoRefresh" inline-prompt active-text="自动" inactive-text="手动" @change="setupTimer" />
        </el-tooltip>
        <el-button icon="Refresh" circle :loading="loading" @click="loadAll" />
        <el-button v-hasPermi="['ts:cockpit:rebuild']" :loading="rebuilding" @click="onRebuild">手动重算</el-button>
      </div>
    </div>

    <!-- 指标卡 -->
    <el-row v-loading="loading && !overview" :gutter="16" class="mb-2 metric-row">
      <el-col v-for="m in overview?.metrics || []" :key="m.key" :xs="12" :sm="8" :md="6" :lg="3" class="mb-3">
        <div class="stat-card metric-card" :class="{ 'stat-card--clickable': canJump(m) }" :data-key="m.key" @click="jump(m)">
          <div class="stat-card__label">{{ m.label }}</div>
          <div class="stat-card__value">{{ fmtMetric(m) }}</div>
          <div class="stat-card__hint">
            <template v-if="m.ratio !== null && m.ratio !== undefined">
              <span :class="ratioClass(Number(m.ratio))">{{ ratioText(Number(m.ratio)) }}</span> 较{{ compare === 'YOY' ? '去年同期' : '上期' }}
            </template>
            <template v-else>上期 {{ fmtNum(m.prevValue) }}</template>
          </div>
        </div>
      </el-col>
    </el-row>

    <el-row :gutter="16">
      <el-col :xs="24" :lg="14" class="mb-4">
        <el-card shadow="never" class="table-card h-full">
          <div class="table-toolbar">
            <b>交易趋势</b>
            <span class="text-xs text-gray-400 ml-2">按{{ granularityLabel }}聚合：订单数（柱）/ 交易额（线，元）</span>
            <span class="flex-1" />
            <el-radio-group v-model="trendMetric" size="small">
              <el-radio-button value="trade">交易</el-radio-button>
              <el-radio-button value="eco">生态</el-radio-button>
            </el-radio-group>
          </div>
          <stat-chart :option="trendOption" :empty="!trend.length" height="320px" />
        </el-card>
      </el-col>
      <el-col :xs="24" :lg="10" class="mb-4">
        <el-card shadow="never" class="table-card h-full">
          <div class="table-toolbar">
            <b>行业分布</b><span class="text-xs text-gray-400 ml-2">按交易额占比，点击扇区切换到该空间</span>
          </div>
          <stat-chart :option="industryOption" :empty="!industry.length" height="320px" @click="onIndustryClick" />
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="16">
      <el-col :xs="24" :lg="10" class="mb-4">
        <el-card shadow="never" class="table-card h-full">
          <div class="table-toolbar">
            <b>区域分布</b>
            <span class="text-xs text-gray-400 ml-2">{{ region.length }} 个地市，按交易额</span>
          </div>
          <div v-if="region.length === 1" class="region-single">
            <div class="region-single__name">{{ region[0].dimName || region[0].dimValue }}</div>
            <div class="region-single__value">{{ fmtAmount(region[0].orderAmount) }}</div>
            <div class="text-xs text-gray-400">当前范围内订单仅来自该地市（{{ fmtNum(region[0].orderCount) }} 单，占比 100%）</div>
          </div>
          <stat-chart v-else :option="regionOption" :empty="!region.length" height="320px" />
        </el-card>
      </el-col>
      <el-col :xs="24" :lg="14" class="mb-4">
        <el-card shadow="never" class="table-card h-full">
          <div class="table-toolbar">
            <b>Top 10 排行</b>
            <el-radio-group v-model="topType" size="small" class="ml-3" @change="loadTop">
              <el-radio-button value="PRODUCT">热门产品</el-radio-button>
              <el-radio-button value="PARTNER">重点伙伴</el-radio-button>
            </el-radio-group>
            <span class="flex-1" />
            <span class="text-xs text-gray-400">点击行下钻到明细</span>
          </div>
          <el-table v-loading="topLoading" :data="top" size="small" border :empty-text="'暂无数据'" class="top-table" @row-click="drillTop">
            <el-table-column prop="rank" label="#" width="48" align="center">
              <template #default="{ row }"><span class="rank-badge" :class="{ 'rank-badge--top': row.rank <= 3 }">{{ row.rank }}</span></template>
            </el-table-column>
            <el-table-column prop="objName" :label="topType === 'PRODUCT' ? '产品' : '伙伴'" min-width="200" show-overflow-tooltip>
              <template #default="{ row }"><b class="link">{{ row.objName }}</b></template>
            </el-table-column>
            <el-table-column prop="spaceName" label="所属空间" min-width="130" show-overflow-tooltip>
              <template #default="{ row }">
                <span class="dotc mr-1" :style="{ background: industryOf(row.industryCode || undefined)?.color }" />{{ row.spaceName }}
              </template>
            </el-table-column>
            <el-table-column prop="orderCount" label="订单数" width="80" align="right" />
            <el-table-column prop="orderAmount" label="交易额" width="120" align="right">
              <template #default="{ row }">{{ fmtAmount(row.orderAmount) }}</template>
            </el-table-column>
            <el-table-column prop="percent" label="占比" width="120">
              <template #default="{ row }">
                <el-progress :percentage="Math.min(100, Number(row.percent || 0))" :stroke-width="8" :format="(p: number) => p.toFixed(1) + '%'" />
              </template>
            </el-table-column>
          </el-table>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import type { EChartsOption } from 'echarts';
import { getStatDistribution, getStatOverview, getStatTop, getStatTrend, rebuildStat } from '@/api/trustspace/stat';
import type { StatCompare, StatPeriod, StatTopType, TsStatDistributionVo, TsStatMetricVo, TsStatOverviewVo, TsStatTopItemVo, TsStatTrendPointVo } from '@/api/trustspace/stat/types';
import { industryOf } from '@/enums/trustspace';
import { useSpaceStore } from '@/store/modules/space';
import { useUserStore } from '@/store/modules/user';
import { checkPermi, checkRole } from '@/utils/permission';
import { fmtAmount, ratioClass, ratioText } from '@/utils/trustspace/format';
import StatChart from './components/StatChart.vue';

defineOptions({ name: 'AnalysisCockpit' });

const REFRESH_MS = 60_000;
const router = useRouter();
const spaceStore = useSpaceStore();
const userStore = useUserStore();

const isAdmin = computed(() => checkRole(['superadmin', 'ts_admin', 'ts_operator']) || userStore.roles.includes('admin'));

const spaceId = ref<string>('');
const period = ref<StatPeriod>('30D');
const range = ref<[string, string] | null>(null);
const compare = ref<StatCompare>('MOM');
const autoRefresh = ref(true);
const loading = ref(false);
const topLoading = ref(false);
const rebuilding = ref(false);

const overview = ref<TsStatOverviewVo>();
const trend = ref<TsStatTrendPointVo[]>([]);
const industry = ref<TsStatDistributionVo[]>([]);
const region = ref<TsStatDistributionVo[]>([]);
const top = ref<TsStatTopItemVo[]>([]);
const topType = ref<StatTopType>('PRODUCT');
const trendMetric = ref<'trade' | 'eco'>('trade');
let timer: ReturnType<typeof setInterval> | null = null;

const headColor = computed(() => overview.value?.themeColor || industryOf(overview.value?.industryCode)?.color || '#177FFF');
const granularityLabel = computed(() => (trend.value.length && trend.value[0].label?.length === 7 ? '月' : trend.value[0]?.label?.includes('-W') ? '周' : '日'));

const baseParams = () => ({
  spaceId: spaceId.value === '' ? undefined : spaceId.value,
  period: period.value,
  start: period.value === 'CUSTOM' ? range.value?.[0] : undefined,
  end: period.value === 'CUSTOM' ? range.value?.[1] : undefined
});

const fmtNum = (v?: number | string | null) => Number(v ?? 0).toLocaleString('zh-CN');
const fmtMetric = (m: TsStatMetricVo) => (m.unit === 'AMOUNT' ? fmtAmount(m.value) : m.unit === 'PERCENT' ? `${m.value}%` : fmtNum(m.value));

const loadTop = async () => {
  topLoading.value = true;
  try {
    top.value = (await getStatTop({ ...baseParams(), type: topType.value, limit: 10 })).data || [];
  } finally {
    topLoading.value = false;
  }
};

const loadAll = async () => {
  if (period.value === 'CUSTOM' && !range.value) return;
  if (!spaceId.value && !spaceStore.currentSpaceId && !isAdmin.value) return;
  loading.value = true;
  try {
    const p = baseParams();
    const [ov, tr, ind, reg] = await Promise.all([
      getStatOverview({ ...p, compare: compare.value }),
      getStatTrend(p),
      getStatDistribution({ ...p, dim: 'INDUSTRY' }),
      getStatDistribution({ ...p, dim: 'REGION' })
    ]);
    overview.value = ov.data;
    trend.value = tr.data || [];
    industry.value = ind.data || [];
    region.value = reg.data || [];
    await loadTop();
    // 同步 store 当前空间（非全部时），便于其他页面延续
    if (spaceId.value && spaceId.value !== '0') spaceStore.setCurrentSpace(spaceId.value);
  } finally {
    loading.value = false;
  }
};

const onPeriodChange = () => {
  if (period.value !== 'CUSTOM') {
    range.value = null;
    loadAll();
  }
};

const setupTimer = () => {
  if (timer) {
    clearInterval(timer);
    timer = null;
  }
  if (autoRefresh.value) timer = setInterval(() => loadAll(), REFRESH_MS);
};

const onRebuild = async () => {
  try {
    await ElMessageBox.confirm('将重算昨日 ts_stat_daily / ts_stat_dim_daily（仅该日期 delete-then-insert），确认继续？', '手动重算', { type: 'warning' });
  } catch {
    return;
  }
  rebuilding.value = true;
  try {
    const r = (await rebuildStat()).data;
    ElMessage.success(`已重算 ${r.statDate}：日表 ${r.dailyRows} 行 / 维度 ${r.dimRows} 行，用时 ${r.costMs}ms`);
    await loadAll();
  } finally {
    rebuilding.value = false;
  }
};

// ---------------------------------------------------------------- 下钻
const canJump = (m: TsStatMetricVo) => !!m.route && (!m.perms || checkPermi([m.perms]));
const jump = (m: TsStatMetricVo) => {
  if (canJump(m)) router.push(m.route as string);
};
const drillTop = (row: TsStatTopItemVo) => {
  if (row.spaceId && String(row.spaceId) !== '0') spaceStore.setCurrentSpace(row.spaceId);
  if (topType.value === 'PRODUCT') {
    router.push({ path: '/space-admin/shelf/manage', query: { objType: 'PRODUCT', keyword: row.objName } });
  } else {
    router.push({ path: '/space-admin/eco/partner', query: { keyword: row.objName } });
  }
};
const onIndustryClick = (p: { dataIndex?: number }) => {
  const d = industry.value[p.dataIndex ?? -1];
  if (!d?.spaceId) return;
  if (!isAdmin.value && !spaceStore.mySpaces.some((s) => String(s.spaceId) === String(d.spaceId))) return;
  spaceId.value = String(d.spaceId);
  loadAll();
};

// ---------------------------------------------------------------- 图表 option
const axisStyle = { axisLine: { lineStyle: { color: '#e8e8e8' } }, axisLabel: { color: '#8c8c8c' } };
const trendOption = computed<EChartsOption>(() => {
  const color = headColor.value;
  const x = trend.value.map((p) => (p.label?.length === 10 ? p.label.slice(5) : p.label));
  if (trendMetric.value === 'eco') {
    return {
      tooltip: { trigger: 'axis' },
      legend: { data: ['新增需求', '新增伙伴', '活跃用户'], top: 0 },
      grid: { left: 48, right: 24, top: 32, bottom: 32 },
      xAxis: { type: 'category', data: x, ...axisStyle },
      yAxis: { type: 'value', minInterval: 1, splitLine: { lineStyle: { color: '#f0f0f0' } } },
      series: [
        { name: '新增需求', type: 'line', smooth: true, data: trend.value.map((p) => Number(p.newDemands)) },
        { name: '新增伙伴', type: 'line', smooth: true, data: trend.value.map((p) => Number(p.newPartners)) },
        { name: '活跃用户', type: 'line', smooth: true, data: trend.value.map((p) => Number(p.activeUsers)) }
      ]
    };
  }
  return {
    tooltip: { trigger: 'axis' },
    legend: { data: ['订单数', '交易额'], top: 0 },
    grid: { left: 48, right: 64, top: 32, bottom: 32 },
    xAxis: { type: 'category', data: x, ...axisStyle },
    yAxis: [
      { type: 'value', name: '订单数', minInterval: 1, splitLine: { lineStyle: { color: '#f0f0f0' } } },
      { type: 'value', name: '交易额(元)', splitLine: { show: false } }
    ],
    series: [
      { name: '订单数', type: 'bar', data: trend.value.map((p) => Number(p.orderCount)), itemStyle: { color: color + '99', borderRadius: [3, 3, 0, 0] }, barMaxWidth: 28 },
      { name: '交易额', type: 'line', yAxisIndex: 1, smooth: true, data: trend.value.map((p) => Number(p.orderAmount)), itemStyle: { color }, areaStyle: { color: color + '14' } }
    ]
  };
});
const industryOption = computed<EChartsOption>(() => ({
  tooltip: { trigger: 'item', formatter: (p: any) => `${p.name}<br/>交易额 ${fmtAmount(p.value)} 元（${p.percent}%）<br/>订单 ${industry.value[p.dataIndex]?.orderCount} 单` },
  legend: { orient: 'vertical', right: 8, top: 'middle', textStyle: { color: '#595959' } },
  series: [
    {
      type: 'pie',
      radius: ['42%', '70%'],
      center: ['38%', '50%'],
      itemStyle: { borderColor: '#fff', borderWidth: 2 },
      label: { show: false },
      data: industry.value.map((d) => ({ name: d.dimName || d.dimValue, value: Number(d.orderAmount), itemStyle: { color: d.color || undefined } }))
    }
  ]
}));
const regionOption = computed<EChartsOption>(() => {
  const rows = [...region.value].reverse();
  return {
    tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' }, formatter: (ps: any) => `${ps[0].name}<br/>交易额 ${fmtAmount(ps[0].value)} 元 · 占比 ${rows[ps[0].dataIndex]?.percent ?? 0}%` },
    grid: { left: 70, right: 24, top: 8, bottom: 24 },
    xAxis: { type: 'value', splitLine: { lineStyle: { color: '#f0f0f0' } }, axisLabel: { color: '#8c8c8c', formatter: (v: number) => (v >= 10000 ? `${(v / 10000).toFixed(0)}万` : String(v)) } },
    yAxis: { type: 'category', data: rows.map((d) => d.dimName || d.dimValue), ...axisStyle },
    series: [{ type: 'bar', data: rows.map((d) => Number(d.orderAmount)), barMaxWidth: 18, itemStyle: { color: headColor.value, borderRadius: [0, 3, 3, 0] } }]
  };
});

onMounted(async () => {
  await spaceStore.loadMySpaces();
  spaceId.value = isAdmin.value ? '0' : spaceStore.currentSpaceId || String(spaceStore.mySpaces[0]?.spaceId || '');
  await loadAll();
  setupTimer();
});
onBeforeUnmount(() => {
  if (timer) clearInterval(timer);
  timer = null;
});
</script>

<style lang="scss" scoped>
.metric-card { min-height: 92px; }
.rank-badge {
  display: inline-block;
  min-width: 20px;
  line-height: 20px;
  border-radius: 10px;
  background: #f0f0f0;
  color: #595959;
  font-size: 12px;
  &--top { background: var(--el-color-primary); color: #fff; }
}
.top-table :deep(.el-table__row) { cursor: pointer; }
.region-single {
  height: 320px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 8px;
  &__name { font-size: 18px; font-weight: 600; color: #262626; }
  &__value { font-size: 28px; font-weight: 700; color: var(--el-color-primary); }
}
</style>
