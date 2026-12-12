<!--
  标题：      ecoAdmin/crm/dashboard/index.vue
  功能：      P13 多维分析看板（生态管理端 · 商机管理，菜单 3304）
  说明：      汇总卡 → 转化漏斗（线索→商机→方案报价→商务谈判→赢单）+ 月度趋势（新增商机 / 赢单 / 签约额）
              → 维度分布（行业 / 区域 / 阶段 / 负责人，点击下钻到 W5 线索 / 商机列表页带参数）→ 交叉表（行业 × 阶段）。
              接口 /trustspace/perf/board；数据范围按角色收敛。
  当前版本：   2.0
  创建信息：   AI研发(W7) 2026-12-12
-->
<template>
  <div class="list-page p-4 board-page">
    <div class="page-head">
      <div>
        <div class="page-head__title">多维分析看板</div>
        <div class="page-head__desc">从时间、行业、区域、阶段、负责人维度交叉分析商机总量、转化率与签约额；点击维度行可下钻到商机列表。数据范围：{{ board?.scopeName || '—' }}。</div>
      </div>
    </div>

    <el-card shadow="never" class="query-card mb-4">
      <el-form inline label-width="60px" @submit.prevent="load">
        <el-form-item label="时间">
          <el-radio-group v-model="query.period" @change="onPeriodChange">
            <el-radio-button value="THIS_MONTH">本月</el-radio-button>
            <el-radio-button value="THIS_QUARTER">本季</el-radio-button>
            <el-radio-button value="YEAR">本年</el-radio-button>
            <el-radio-button value="90D">近 90 天</el-radio-button>
            <el-radio-button value="CUSTOM">自定义</el-radio-button>
          </el-radio-group>
          <el-date-picker v-if="query.period === 'CUSTOM'" v-model="range" type="daterange" value-format="YYYY-MM-DD" start-placeholder="开始" end-placeholder="结束" class="ml-2" style="width: 240px" @change="load" />
        </el-form-item>
        <el-form-item label="维度">
          <el-radio-group v-model="query.dim" @change="load">
            <el-radio-button value="INDUSTRY">行业</el-radio-button>
            <el-radio-button value="REGION">区域</el-radio-button>
            <el-radio-button value="STAGE">阶段</el-radio-button>
            <el-radio-button value="OWNER">负责人</el-radio-button>
          </el-radio-group>
        </el-form-item>
        <el-form-item><el-button type="primary" icon="Refresh" :loading="loading" @click="load">应用筛选</el-button></el-form-item>
      </el-form>
    </el-card>

    <el-row :gutter="16" class="mb-4">
      <el-col :span="6"><div class="stat-card"><div class="stat-card__label">商机总量</div><div class="stat-card__value">{{ total.oppCount }}<span class="stat-card__unit">个</span></div><div class="stat-card__hint">线索 {{ total.clueCount }} 条 · 转化率 {{ pct(total.convertRate) }}</div></div></el-col>
      <el-col :span="6"><div class="stat-card"><div class="stat-card__label">赢单</div><div class="stat-card__value">{{ total.wonCount }}<span class="stat-card__unit">单</span></div><div class="stat-card__hint">赢单率 {{ pct(total.winRate) }} · 输单 {{ total.lostCount }}</div></div></el-col>
      <el-col :span="6"><div class="stat-card"><div class="stat-card__label">签约额（元）</div><div class="stat-card__value" style="font-size: 22px">{{ fmtAmount(total.signAmount) }}</div><div class="stat-card__hint">环比 <span :class="ratioClass(total.ratio)">{{ ratioText(total.ratio) }}</span></div></div></el-col>
      <el-col :span="6"><div class="stat-card"><div class="stat-card__label">商机金额（元）</div><div class="stat-card__value" style="font-size: 22px">{{ fmtAmount(total.oppAmount) }}</div><div class="stat-card__hint">{{ board?.periodStart }} ~ {{ board?.periodEnd }}</div></div></el-col>
    </el-row>

    <el-row :gutter="16" class="mb-4">
      <el-col :span="10">
        <el-card shadow="never"><template #header><b>转化漏斗</b><span class="text-xs ml-2" style="color: #8c8c8c">以线索数为 100%</span></template>
          <div class="funnel">
            <div v-for="(f, i) in board?.funnel || []" :key="f.name" class="funnel__row">
              <span class="funnel__name">{{ f.name }}</span>
              <div class="funnel__bar" :style="{ width: `${Math.max(8, f.percent)}%`, background: FUNNEL_COLORS[i] }">{{ f.value }}{{ f.amount != null ? ` · ${fmtAmount(f.amount)} 元` : '' }}</div>
              <span class="funnel__pct">{{ f.percent }}%</span>
            </div>
            <div v-if="!board?.funnel?.length" class="empty-tip">暂无数据</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="14">
        <el-card shadow="never"><template #header><b>商机总量与赢单趋势（月）</b></template><div ref="trendRef" class="chart" /></el-card>
      </el-col>
    </el-row>

    <el-row :gutter="16" class="mb-4">
      <el-col :span="14">
        <el-card shadow="never" class="table-card">
          <template #header><b>{{ DIM_LABEL[query.dim] }}分布</b><span class="text-xs ml-2" style="color: #8c8c8c">点击行下钻到商机列表</span></template>
          <el-table v-loading="loading" :data="board?.rows || []" border size="small" class="dim-table" @row-click="drill">
            <el-table-column label="#" width="44" align="center"><template #default="{ row }">{{ row.rank }}</template></el-table-column>
            <el-table-column :label="DIM_LABEL[query.dim]" min-width="140"><template #default="{ row }"><span class="flex items-center gap-2"><span class="dotc" :style="{ background: row.color || '#409eff' }" /><b class="link">{{ row.dimName }}</b></span></template></el-table-column>
            <el-table-column v-if="query.dim !== 'REGION' && query.dim !== 'STAGE'" prop="clueCount" label="线索" width="70" align="right" />
            <el-table-column prop="oppCount" label="商机" width="70" align="right" />
            <el-table-column prop="wonCount" label="赢单" width="70" align="right" />
            <el-table-column v-if="query.dim !== 'STAGE'" label="赢单率" width="90" align="right"><template #default="{ row }">{{ pct(row.winRate) }}</template></el-table-column>
            <el-table-column label="签约额（元）" width="130" align="right"><template #default="{ row }"><b>{{ fmtAmount(row.signAmount) }}</b></template></el-table-column>
            <el-table-column label="占比" width="120"><template #default="{ row }"><el-progress :percentage="share(row)" :stroke-width="6" :color="row.color || '#409eff'" /></template></el-table-column>
            <el-table-column v-if="query.dim !== 'STAGE'" label="环比" width="90" align="right"><template #default="{ row }"><span :class="ratioClass(row.ratio)">{{ ratioText(row.ratio) }}</span></template></el-table-column>
            <template #empty><div class="empty-tip">期内暂无数据</div></template>
          </el-table>
        </el-card>
      </el-col>
      <el-col :span="10">
        <el-card shadow="never"><template #header><b>{{ DIM_LABEL[query.dim] }}签约额分布</b></template><div ref="dimRef" class="chart" /></el-card>
      </el-col>
    </el-row>

    <el-card shadow="never" class="table-card">
      <template #header><b>交叉分析：行业 × 阶段（期内新建商机数）</b></template>
      <el-table :data="board?.cross || []" border size="small">
        <el-table-column label="行业" min-width="120"><template #default="{ row }"><b class="link" @click="drillIndustry(row.industryCode)">{{ row.industryName }}</b></template></el-table-column>
        <el-table-column v-for="s in STAGES" :key="s.code" :label="s.label" width="100" align="right"><template #default="{ row }"><span :class="{ 'text-muted': !row[s.code] }">{{ row[s.code] || 0 }}</span></template></el-table-column>
        <el-table-column prop="total" label="合计" width="90" align="right"><template #default="{ row }"><b>{{ row.total }}</b></template></el-table-column>
        <template #empty><div class="empty-tip">期内暂无商机</div></template>
      </el-table>
      <div v-if="insight" class="text-sm mt-2" style="color: #606266">洞察：{{ insight }}</div>
    </el-card>
  </div>
</template>

<script setup lang="ts" name="CrmDashboard">
import * as echarts from 'echarts';
import { getPerfBoard } from '@/api/trustspace/insight';
import type { PerfDim, PerfPeriod, TsPerfBoardVo, TsPerfQuery, TsPerfRowVo } from '@/api/trustspace/insight/types';
import { fmtAmount, ratioClass, ratioText } from '@/utils/trustspace/format';

const router = useRouter();
const DIM_LABEL: Record<PerfDim, string> = { INDUSTRY: '行业', REGION: '区域', STAGE: '阶段', OWNER: '负责人' };
const STAGES = [
  { code: 'CONTACT', label: '初步接触' },
  { code: 'CONFIRM', label: '需求确认' },
  { code: 'QUOTE', label: '方案报价' },
  { code: 'NEGOTIATE', label: '商务谈判' },
  { code: 'WON', label: '赢单' },
  { code: 'LOST', label: '输单' }
];
const FUNNEL_COLORS = ['#409EFF', '#66b1ff', '#79bbff', '#a0cfff', '#67C23A'];
const PALETTE = ['#409EFF', '#67C23A', '#E6A23C', '#F56C6C', '#722ed1', '#13c2c2', '#fa8c16', '#2f54eb', '#eb2f96', '#909399'];

const loading = ref(false);
const query = reactive<{ period: PerfPeriod; dim: PerfDim }>({ period: 'THIS_QUARTER', dim: 'INDUSTRY' });
const range = ref<[string, string] | null>(null);
const board = ref<TsPerfBoardVo>();
const total = computed<TsPerfRowVo>(() => board.value?.total || ({ clueCount: 0, oppCount: 0, wonCount: 0, lostCount: 0, oppAmount: 0, signAmount: 0, prevSignAmount: 0, memberCount: 0, projectCount: 0 } as TsPerfRowVo));
const pct = (v?: number | null) => (v === null || v === undefined ? '—' : `${Number(v).toFixed(1)}%`);
const share = (row: TsPerfRowVo) => {
  const sum = (board.value?.rows || []).reduce((a, r) => a + Number(r.signAmount || 0), 0) || (board.value?.rows || []).reduce((a, r) => a + r.oppCount, 0);
  const v = sum ? (Number(row.signAmount || 0) || row.oppCount) / sum : 0;
  return Math.round(v * 1000) / 10;
};
const insight = computed(() => {
  const rows = board.value?.rows || [];
  if (!rows.length) return '';
  const top = rows[0];
  const t = total.value;
  const parts = [`${DIM_LABEL[query.dim]}「${top.dimName}」签约额最高（${fmtAmount(top.signAmount)} 元，占 ${share(top)}%）`];
  if (t.convertRate != null) parts.push(`整体线索→商机转化率 ${pct(t.convertRate)}`);
  if (t.winRate != null) parts.push(`赢单率 ${pct(t.winRate)}`);
  return parts.join('；') + '。';
});

const params = (): TsPerfQuery => ({
  period: query.period,
  start: query.period === 'CUSTOM' ? range.value?.[0] : undefined,
  end: query.period === 'CUSTOM' ? range.value?.[1] : undefined,
  dim: query.dim,
  limit: 20
});
const onPeriodChange = () => {
  if (query.period !== 'CUSTOM') {
    range.value = null;
    load();
  }
};

const trendRef = ref<HTMLDivElement>();
const dimRef = ref<HTMLDivElement>();
const chartOf = (el?: HTMLDivElement) => (el ? echarts.getInstanceByDom(el) || echarts.init(el) : null);
const renderCharts = () => {
  const tr = board.value?.trend || [];
  chartOf(trendRef.value)?.setOption({
    grid: { left: 8, right: 16, top: 36, bottom: 8, containLabel: true },
    legend: { top: 0 },
    tooltip: { trigger: 'axis' },
    xAxis: { type: 'category', data: tr.map((t) => t.label) },
    yAxis: [{ type: 'value', name: '个', minInterval: 1 }, { type: 'value', name: '元', axisLabel: { formatter: (v: number) => (v >= 10000 ? `${(v / 10000).toFixed(0)}万` : v) } }],
    series: [
      { name: '新增商机', type: 'bar', data: tr.map((t) => t.oppCount), barMaxWidth: 22, itemStyle: { color: '#409EFF' } },
      { name: '赢单', type: 'bar', data: tr.map((t) => t.wonCount), barMaxWidth: 22, itemStyle: { color: '#67C23A' } },
      { name: '签约额', type: 'line', yAxisIndex: 1, smooth: true, data: tr.map((t) => t.signAmount), itemStyle: { color: '#E6A23C' } }
    ]
  }, true);
  const rows = board.value?.rows || [];
  const useAmount = rows.some((r) => Number(r.signAmount) > 0);
  chartOf(dimRef.value)?.setOption({
    tooltip: { trigger: 'item', valueFormatter: (v: any) => (useAmount ? fmtAmount(v) + ' 元' : v + ' 个') },
    legend: { bottom: 0, type: 'scroll' },
    series: [{ type: 'pie', radius: ['40%', '68%'], center: ['50%', '44%'], data: rows.map((r, i) => ({ name: r.dimName, value: useAmount ? r.signAmount : r.oppCount, itemStyle: { color: r.color || PALETTE[i % PALETTE.length] } })), label: { formatter: '{b}\n{d}%' } }]
  }, true);
};

const load = async () => {
  if (query.period === 'CUSTOM' && !range.value) return;
  loading.value = true;
  try {
    const res = await getPerfBoard(params());
    board.value = res.data;
    await nextTick();
    renderCharts();
  } finally {
    loading.value = false;
  }
};

/** 下钻：带维度参数跳 W5 商机列表（industryCodes / stageList / keyword(负责人) / region 由列表页按支持程度消费） */
const drill = (row: TsPerfRowVo) => {
  const q: Record<string, string> = { from: 'dashboard', period: query.period };
  if (query.dim === 'INDUSTRY') q.industryCodes = row.dimValue || '';
  else if (query.dim === 'STAGE') q.stageList = row.dimValue || '';
  else if (query.dim === 'OWNER') q.ownerUserId = row.dimValue || '';
  else q.region = row.dimValue || '';
  router.push({ path: '/eco-admin/crm/opportunity', query: q });
};
const drillIndustry = (code: string) => router.push({ path: '/eco-admin/crm/opportunity', query: { from: 'dashboard', industryCodes: code } });

const onResize = () => [trendRef.value, dimRef.value].forEach((el) => el && echarts.getInstanceByDom(el)?.resize());
onMounted(() => {
  load();
  window.addEventListener('resize', onResize);
});
onBeforeUnmount(() => window.removeEventListener('resize', onResize));
</script>

<style lang="scss" scoped>
.chart {
  height: 260px;
}
.funnel {
  padding: 4px 0;
  &__row {
    display: flex;
    align-items: center;
    gap: 10px;
    margin: 8px 0;
  }
  &__name {
    width: 64px;
    font-size: 12.5px;
    color: #8c8c8c;
    text-align: right;
  }
  &__bar {
    height: 30px;
    line-height: 30px;
    border-radius: 4px;
    color: #fff;
    padding-left: 10px;
    font-size: 12.5px;
    white-space: nowrap;
    transition: width 0.3s;
  }
  &__pct {
    width: 48px;
    font-size: 12px;
    color: #8c8c8c;
  }
}
.dim-table :deep(tbody tr) {
  cursor: pointer;
}
.text-muted {
  color: #c0c4cc;
}
</style>
