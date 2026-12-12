<!--
  标题：      spaceAdmin/analysis/topic/index.vue
  功能：      P22 深度专题分析：4 专题（交易 / 需求 / 伙伴 / 产品）× 维度（行业 / 区域 / 类型 / 时间）切换，Top20 / Top50 表格 + 柱图，导出 Excel（即当前筛选视图）
  说明：      数据来源 GET /trustspace/stat/topic；导出 POST /trustspace/stat/topic/export（proxy.download，行数 ≤50）；
              维度随专题联动（PRD：每个专题最多 3 个可选维度 + 时间）；页面标注仅统计当前可见范围；点击行下钻到 P21（带 spaceId / 行业）。
  当前版本：   2.0
  创建信息：   AI研发（W6） 2026-12-12
-->
<template>
  <div class="list-page p-4 topic-page">
    <div class="page-head">
      <div>
        <div class="page-head__title">深度专题分析</div>
        <div class="page-head__desc">
          仅统计当前可见范围（{{ spaceLabel }}）· 周期 {{ data?.periodStart || '—' }} ~ {{ data?.periodEnd || '—' }} · 排名默认按主指标倒序，Top50 为明细上限，超出请缩小筛选范围。
        </div>
      </div>
      <div class="flex items-center gap-2">
        <el-button icon="Refresh" :loading="loading" @click="load">刷新</el-button>
        <el-button v-hasPermi="['ts:topic:export']" type="primary" icon="Download" :disabled="!data?.rows?.length" @click="onExport">导出 Excel</el-button>
      </div>
    </div>

    <el-card shadow="never" class="query-card mb-4">
      <div class="flex items-center gap-3 flex-wrap">
        <span class="text-sm text-gray-500">专题</span>
        <el-radio-group v-model="topic" class="topic-group" @change="onTopicChange">
          <el-radio-button v-for="t in TOPICS" :key="t.value" :value="t.value">{{ t.label }}</el-radio-button>
        </el-radio-group>
        <span class="text-sm text-gray-500 ml-2">维度</span>
        <el-radio-group v-model="dim" class="dim-group" @change="load">
          <el-radio-button v-for="d in dimOptions" :key="d.value" :value="d.value">{{ d.label }}</el-radio-button>
        </el-radio-group>
        <span class="flex-1" />
        <el-select v-model="spaceId" style="width: 180px" @change="load">
          <el-option v-if="isAdmin" label="全部空间" value="0" />
          <el-option v-for="s in spaceStore.mySpaces" :key="s.spaceId" :label="s.spaceName" :value="String(s.spaceId)" />
        </el-select>
        <el-radio-group v-model="period" size="default" class="period-group" @change="onPeriodChange">
          <el-radio-button v-for="o in periodOptions" :key="o.value" :value="o.value">{{ o.label }}</el-radio-button>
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
          @change="load"
        />
        <el-radio-group v-model="limit" size="default" @change="load">
          <el-radio-button :value="20">Top 20</el-radio-button>
          <el-radio-button :value="50">Top 50</el-radio-button>
        </el-radio-group>
      </div>
    </el-card>

    <el-row :gutter="16" class="mb-4">
      <el-col :xs="12" :sm="8" :lg="6" class="mb-3">
        <div class="stat-card">
          <div class="stat-card__label">{{ topicMeta.label }} · 合计{{ primaryLabel }}</div>
          <div class="stat-card__value">{{ primaryIsAmount ? fmtAmount(data?.totalAmount) : fmtNum(data?.totalCount) }}</div>
          <div class="stat-card__hint">{{ dimMeta.label }}维度共 {{ data?.rows?.length || 0 }} 项</div>
        </div>
      </el-col>
      <el-col v-if="!primaryIsAmount" :xs="12" :sm="8" :lg="6" class="mb-3">
        <div class="stat-card">
          <div class="stat-card__label">关联交易额</div>
          <div class="stat-card__value">{{ fmtAmount(data?.totalAmount) }}</div>
          <div class="stat-card__hint">同周期内订单交易额（元）</div>
        </div>
      </el-col>
      <el-col :xs="12" :sm="8" :lg="6" class="mb-3">
        <div class="stat-card">
          <div class="stat-card__label">头部集中度</div>
          <div class="stat-card__value">{{ top3Percent }}%</div>
          <div class="stat-card__hint">Top3 占比（按{{ primaryLabel }}）</div>
        </div>
      </el-col>
      <el-col :xs="12" :sm="8" :lg="6" class="mb-3">
        <div class="stat-card">
          <div class="stat-card__label">第一名</div>
          <div class="stat-card__value text-ellipsis" style="font-size: 18px">{{ data?.rows?.[0]?.objName || '—' }}</div>
          <div class="stat-card__hint">{{ data?.rows?.[0] ? fmtPrimary(data.rows[0]) : '暂无数据' }}</div>
        </div>
      </el-col>
    </el-row>

    <el-row :gutter="16">
      <el-col :xs="24" :lg="10" class="mb-4">
        <el-card shadow="never" class="table-card h-full">
          <div class="table-toolbar"><b>{{ topicMeta.label }} × {{ dimMeta.label }}</b><span class="text-xs text-gray-400 ml-2">按{{ primaryLabel }}</span></div>
          <stat-chart :option="chartOption" :empty="!data?.rows?.length" :height="chartHeight" @click="onBarClick" />
        </el-card>
      </el-col>
      <el-col :xs="24" :lg="14" class="mb-4">
        <el-card shadow="never" class="table-card h-full">
          <div class="table-toolbar">
            <b>排名明细</b>
            <el-tag size="small" type="info" class="ml-2 sort-tag">按{{ SORT_LABEL[sortBy] }}排序</el-tag>
            <span class="flex-1" /><span class="text-xs text-gray-400">点击「交易额 / 订单数 / 环比」表头切换排序；点击行下钻到总览</span>
          </div>
          <el-table v-loading="loading" :data="data?.rows || []" size="small" border max-height="560" class="topic-table" :default-sort="defaultSort" @row-click="drill" @sort-change="onSortChange">
            <el-table-column prop="rank" label="#" width="48" align="center" />
            <el-table-column prop="objName" :label="dimMeta.label" min-width="180" show-overflow-tooltip>
              <template #default="{ row }">
                <span v-if="dim === 'INDUSTRY'" class="dotc mr-1" :style="{ background: industryOf(row.industryCode || row.objId)?.color }" />
                <b class="link">{{ row.objName }}</b>
              </template>
            </el-table-column>
            <el-table-column v-if="dim !== 'INDUSTRY' && dim !== 'TIME'" prop="spaceName" label="所属空间" min-width="130" show-overflow-tooltip />
            <el-table-column prop="orderCount" label="订单数" width="90" align="right" sortable="custom" :sort-orders="['descending']" />
            <el-table-column prop="orderAmount" label="交易额" width="130" align="right" sortable="custom" :sort-orders="['descending']"><template #default="{ row }">{{ fmtAmount(row.orderAmount) }}</template></el-table-column>
            <el-table-column v-if="topic === 'DEMAND'" prop="demandCount" label="需求数" width="80" align="right" />
            <el-table-column v-if="topic === 'PARTNER'" prop="partnerCount" label="伙伴数" width="80" align="right" />
            <el-table-column prop="momRate" label="环比" width="100" align="right" sortable="custom" :sort-orders="['descending']">
              <template #default="{ row }">
                <span v-if="sortBy !== 'MOM'" class="text-gray-300">—</span>
                <span v-else :class="ratioClass(row.momRate === null || row.momRate === undefined ? null : Number(row.momRate))">{{ ratioText(row.momRate === null || row.momRate === undefined ? null : Number(row.momRate)) }}</span>
              </template>
            </el-table-column>
            <el-table-column prop="percent" label="占比" width="140">
              <template #default="{ row }">
                <el-progress :percentage="Math.min(100, Number(row.percent || 0))" :stroke-width="8" :format="(p: number) => p.toFixed(1) + '%'" />
              </template>
            </el-table-column>
            <el-table-column prop="cumPercent" label="累计" width="70" align="right"><template #default="{ row }">{{ Number(row.cumPercent || 0).toFixed(1) }}%</template></el-table-column>
          </el-table>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import type { EChartsOption } from 'echarts';
import { getStatTopic, TOPIC_EXPORT_URL } from '@/api/trustspace/stat';
import { TOPIC_PERIODS } from '@/api/trustspace/stat/types';
import type { StatDim, StatPeriod, StatSortBy, StatTopic, TsStatTopicVo, TsStatTopItemVo } from '@/api/trustspace/stat/types';
import { usePeriodOptions } from '../usePeriodOptions';
import { industryOf } from '@/enums/trustspace';
import { useSpaceStore } from '@/store/modules/space';
import { useUserStore } from '@/store/modules/user';
import { checkRole } from '@/utils/permission';
import { fmtAmount, ratioClass, ratioText } from '@/utils/trustspace/format';
import StatChart from '../cockpit/components/StatChart.vue';

defineOptions({ name: 'AnalysisTopic' });

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const router = useRouter();
const route = useRoute();
const spaceStore = useSpaceStore();
const userStore = useUserStore();
const isAdmin = computed(() => checkRole(['superadmin', 'ts_admin', 'ts_operator']) || userStore.roles.includes('admin'));

const TOPICS: { value: StatTopic; label: string; dims: StatDim[]; primary: string }[] = [
  { value: 'TRADE', label: '交易专题', dims: ['INDUSTRY', 'REGION', 'TYPE', 'TIME'], primary: '交易额' },
  { value: 'DEMAND', label: '需求专题', dims: ['INDUSTRY', 'REGION', 'TYPE', 'TIME'], primary: '需求数' },
  { value: 'PARTNER', label: '伙伴专题', dims: ['INDUSTRY', 'REGION', 'TYPE', 'TIME'], primary: '伙伴数' },
  { value: 'PRODUCT', label: '产品专题', dims: ['INDUSTRY', 'REGION', 'TYPE', 'TIME'], primary: '交易额' }
];
const DIM_LABEL: Record<StatTopic, Record<StatDim, string>> = {
  TRADE: { INDUSTRY: '行业', REGION: '区域', TYPE: '产品', TIME: '时间' },
  DEMAND: { INDUSTRY: '行业', REGION: '区域', TYPE: '需求类型', TIME: '时间' },
  PARTNER: { INDUSTRY: '行业', REGION: '区域', TYPE: '主体类型', TIME: '时间' },
  PRODUCT: { INDUSTRY: '行业', REGION: '区域', TYPE: '产品', TIME: '时间' }
};

const topic = ref<StatTopic>((route.query.topic as StatTopic) || 'TRADE');
const dim = ref<StatDim>((route.query.dim as StatDim) || 'INDUSTRY');
const period = ref<StatPeriod>('90D');
const range = ref<[string, string] | null>(null);
const limit = ref<20 | 50>(20);
const sortBy = ref<StatSortBy>('AMOUNT');
const SORT_LABEL: Record<StatSortBy, string> = { AMOUNT: '交易额', COUNT: '订单量', MOM: '环比增幅' };
const SORT_PROP: Record<StatSortBy, string> = { AMOUNT: 'orderAmount', COUNT: 'orderCount', MOM: 'momRate' };
const defaultSort = computed(() => ({ prop: SORT_PROP[sortBy.value], order: 'descending' as const }));
const periodOptions = usePeriodOptions(TOPIC_PERIODS);
const spaceId = ref('');
const loading = ref(false);
const data = ref<TsStatTopicVo>();

const topicMeta = computed(() => TOPICS.find((t) => t.value === topic.value)!);
const dimOptions = computed(() => topicMeta.value.dims.map((d) => ({ value: d, label: DIM_LABEL[topic.value][d] })));
const dimMeta = computed(() => dimOptions.value.find((d) => d.value === dim.value) || dimOptions.value[0]);
const primaryIsAmount = computed(() => data.value?.primaryMetric === 'orderAmount');
const primaryLabel = computed(() => topicMeta.value.primary);
const spaceLabel = computed(() => (spaceId.value === '0' ? '全部空间' : spaceStore.mySpaces.find((s) => String(s.spaceId) === spaceId.value)?.spaceName || '当前空间'));
const chartHeight = computed(() => `${Math.max(320, Math.min(560, (data.value?.rows?.length || 0) * 26 + 60))}px`);

const fmtNum = (v?: number | string | null) => Number(v ?? 0).toLocaleString('zh-CN');
const primaryValue = (r: TsStatTopItemVo) => Number(r[(data.value?.primaryMetric || 'orderAmount') as keyof TsStatTopItemVo] ?? 0);
const fmtPrimary = (r: TsStatTopItemVo) => (primaryIsAmount.value ? `${fmtAmount(primaryValue(r))} 元` : `${fmtNum(primaryValue(r))} · 占比 ${Number(r.percent || 0).toFixed(1)}%`);
const top3Percent = computed(() => (data.value?.rows || []).slice(0, 3).reduce((s, r) => s + Number(r.percent || 0), 0).toFixed(1));

const params = () => ({
  spaceId: spaceId.value === '' ? undefined : spaceId.value,
  period: period.value,
  start: period.value === 'CUSTOM' ? range.value?.[0] : undefined,
  end: period.value === 'CUSTOM' ? range.value?.[1] : undefined,
  topic: topic.value,
  dim: dim.value,
  limit: limit.value,
  sortBy: sortBy.value
});

const load = async () => {
  if (period.value === 'CUSTOM' && !range.value) return;
  loading.value = true;
  try {
    data.value = (await getStatTopic(params())).data;
  } finally {
    loading.value = false;
  }
};
/** 表头排序 → 服务端 sortBy（只允许降序；再次点击同列不变） */
const onSortChange = ({ prop }: { prop?: string; order?: string | null }) => {
  const next = (Object.keys(SORT_PROP) as StatSortBy[]).find((k) => SORT_PROP[k] === prop);
  if (!next || next === sortBy.value) return;
  sortBy.value = next;
  load();
};
const onTopicChange = () => {
  if (!topicMeta.value.dims.includes(dim.value)) dim.value = topicMeta.value.dims[0];
  load();
};
const onPeriodChange = () => {
  if (period.value !== 'CUSTOM') {
    range.value = null;
    load();
  }
};
const onExport = () => {
  proxy?.download(TOPIC_EXPORT_URL, params(), `专题分析_${topic.value}_${dim.value}_${Date.now()}.xlsx`);
};
const drill = (row: TsStatTopItemVo) => {
  if (row.spaceId && String(row.spaceId) !== '0') spaceStore.setCurrentSpace(row.spaceId);
  router.push({ path: '/space-admin/analysis/cockpit', query: { spaceId: String(row.spaceId || spaceId.value || 0), topic: topic.value, dim: dim.value } });
};
const onBarClick = (p: { dataIndex?: number }) => {
  const rows = data.value?.rows || [];
  const r = rows[rows.length - 1 - (p.dataIndex ?? -1)];
  if (r) drill(r);
};

const chartOption = computed<EChartsOption>(() => {
  const rows = [...(data.value?.rows || [])].reverse();
  return {
    tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' }, formatter: (ps: any) => `${ps[0].name}<br/>${primaryLabel.value} ${primaryIsAmount.value ? fmtAmount(ps[0].value) : ps[0].value} · 占比 ${rows[ps[0].dataIndex]?.percent ?? 0}%` },
    grid: { left: 110, right: 40, top: 8, bottom: 24 },
    xAxis: { type: 'value', splitLine: { lineStyle: { color: '#f0f0f0' } }, axisLabel: { color: '#8c8c8c', formatter: (v: number) => (v >= 10000 ? `${(v / 10000).toFixed(0)}万` : String(v)) } },
    yAxis: { type: 'category', data: rows.map((r) => r.objName), axisLabel: { color: '#595959', width: 100, overflow: 'truncate' }, axisLine: { lineStyle: { color: '#e8e8e8' } } },
    series: [{ type: 'bar', data: rows.map((r) => ({ value: primaryValue(r), itemStyle: { color: dim.value === 'INDUSTRY' ? industryOf(r.industryCode || r.objId)?.color : undefined } })), barMaxWidth: 18, itemStyle: { color: '#177FFF', borderRadius: [0, 3, 3, 0] }, label: { show: true, position: 'right', color: '#8c8c8c', fontSize: 11, formatter: (p: any) => (primaryIsAmount.value ? fmtAmount(p.value) : p.value) } }]
  };
});

onMounted(async () => {
  await spaceStore.loadMySpaces();
  spaceId.value = isAdmin.value ? '0' : spaceStore.currentSpaceId || String(spaceStore.mySpaces[0]?.spaceId || '');
  if (!topicMeta.value.dims.includes(dim.value)) dim.value = 'INDUSTRY';
  await load();
});
</script>

<style lang="scss" scoped>
.topic-table :deep(.el-table__row) { cursor: pointer; }
.text-ellipsis { white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
</style>
