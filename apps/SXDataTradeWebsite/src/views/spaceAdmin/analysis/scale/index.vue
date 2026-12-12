<!--
  标题：      spaceAdmin/analysis/scale/index.vue
  功能：      P23 规模与增长：指标 × 同比/环比切换、目标达成率（实际/目标，进度条）、增长曲线（当期 vs 对比期）、帕累托贡献度、结构变化（≤30 维，超出归其他）、维护经营目标抽屉
  说明：      数据来源 GET /trustspace/stat/growth（含 dim 拆解维度）；目标 GET/PUT /trustspace/stat/target（权限 ts:scale:target，管理员）；
              达成率 = current / targetValue；period=YEAR 命中年度目标，其他周期按覆盖月份目标折算；页面标注分母仅含当前可见范围。
  当前版本：   2.0
  创建信息：   AI研发（W6） 2026-12-12
-->
<template>
  <div class="list-page p-4 scale-page">
    <div class="page-head">
      <div>
        <div class="page-head__title">规模与增长</div>
        <div class="page-head__desc">
          {{ spaceLabel }} · 当期 {{ g?.periodStart || '—' }} ~ {{ g?.periodEnd || '—' }} vs {{ compare === 'YOY' ? '去年同期' : '上一周期' }} {{ g?.compareStart || '—' }} ~ {{ g?.compareEnd || '—' }}；分母仅含当前可见范围。
        </div>
      </div>
      <div class="flex items-center gap-2 flex-wrap justify-end">
        <el-select v-model="spaceId" style="width: 180px" @change="load">
          <el-option v-if="isAdmin" label="全部空间" value="0" />
          <el-option v-for="s in spaceStore.mySpaces" :key="s.spaceId" :label="s.spaceName" :value="String(s.spaceId)" />
        </el-select>
        <el-select v-model="metric" style="width: 130px" @change="load">
          <el-option v-for="m in METRIC_OPTIONS" :key="m.key" :label="m.label" :value="m.key" />
        </el-select>
        <el-radio-group v-model="compare" @change="load">
          <el-radio-button value="MOM">环比</el-radio-button>
          <el-radio-button value="YOY">同比</el-radio-button>
        </el-radio-group>
        <el-radio-group v-model="period" class="period-group" @change="onPeriodChange">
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
        <el-button icon="Refresh" :loading="loading" circle @click="load" />
        <el-button v-hasPermi="['ts:scale:target']" type="primary" icon="Aim" @click="openTarget">维护经营目标</el-button>
      </div>
    </div>

    <!-- 指标卡 -->
    <el-row v-loading="loading && !g" :gutter="16" class="mb-2">
      <el-col :xs="12" :sm="8" :lg="6" class="mb-3">
        <div class="stat-card">
          <div class="stat-card__label">{{ g?.metricLabel || metricMeta.label }} · 当期</div>
          <div class="stat-card__value">{{ fmtVal(g?.current) }}</div>
          <div class="stat-card__hint">
            <span :class="ratioClass(num(g?.growthRate))">{{ ratioText(g?.growthRate === null || g?.growthRate === undefined ? null : num(g?.growthRate)) }}</span>
            {{ compare === 'YOY' ? '同比' : '环比' }}
          </div>
        </div>
      </el-col>
      <el-col :xs="12" :sm="8" :lg="6" class="mb-3">
        <div class="stat-card">
          <div class="stat-card__label">对比期</div>
          <div class="stat-card__value">{{ fmtVal(g?.compareValue) }}</div>
          <div class="stat-card__hint">{{ g?.compareStart }} ~ {{ g?.compareEnd }}</div>
        </div>
      </el-col>
      <el-col :xs="12" :sm="8" :lg="6" class="mb-3">
        <div class="stat-card">
          <div class="stat-card__label">目标（{{ g?.targetPeriodType === 'YEAR' ? '年度' : '月度折算' }} {{ g?.targetPeriodValue || '' }}）</div>
          <div class="stat-card__value">{{ g?.targetValue === null || g?.targetValue === undefined ? '未设置' : fmtVal(g?.targetValue) }}</div>
          <div class="stat-card__hint">{{ g?.targetValue ? '来源 ts_stat_target' : '请在「维护经营目标」中设置' }}</div>
        </div>
      </el-col>
      <el-col :xs="12" :sm="8" :lg="6" class="mb-3">
        <div class="stat-card achieve-card">
          <div class="stat-card__label">目标达成率</div>
          <div class="stat-card__value">{{ g?.achieveRate === null || g?.achieveRate === undefined ? '—' : `${num(g?.achieveRate).toFixed(1)}%` }}</div>
          <el-progress :percentage="Math.min(100, num(g?.achieveRate))" :stroke-width="10" :status="achieveStatus" :show-text="false" class="mt-1" />
          <div class="stat-card__hint">实际 / 目标</div>
        </div>
      </el-col>
    </el-row>

    <el-row :gutter="16">
      <el-col :xs="24" :lg="14" class="mb-4">
        <el-card shadow="never" class="table-card h-full">
          <div class="table-toolbar"><b>增长曲线</b><span class="text-xs text-gray-400 ml-2">{{ metricMeta.label }}：当期（实线）vs 对比期（虚线），按{{ curveLabel }}对齐</span></div>
          <stat-chart :option="curveOption" :empty="!g?.curve?.length" height="320px" />
        </el-card>
      </el-col>
      <el-col :xs="24" :lg="10" class="mb-4">
        <el-card shadow="never" class="table-card h-full">
          <div class="table-toolbar">
            <b>贡献度（帕累托）</b>
            <el-radio-group v-model="dim" size="small" class="ml-3" @change="load">
              <el-radio-button value="INDUSTRY">行业</el-radio-button>
              <el-radio-button value="REGION">区域</el-radio-button>
              <el-radio-button value="PARTNER">伙伴</el-radio-button>
              <el-radio-button value="PRODUCT">产品</el-radio-button>
            </el-radio-group>
          </div>
          <div v-if="g && g.contributionMetric !== g.metric" class="text-xs text-gray-400 mb-1">该维度仅支持订单口径，已按「订单数」展示</div>
          <stat-chart :option="paretoOption" :empty="!g?.contribution?.length" height="296px" />
        </el-card>
      </el-col>
    </el-row>

    <el-card shadow="never" class="table-card">
      <div class="table-toolbar"><b>结构变化</b><span class="text-xs text-gray-400 ml-2">{{ dimLabel }}维度 ≤30（超出归入「其他」），按占比变化绝对值倒序</span></div>
      <el-row :gutter="16">
        <el-col :xs="24" :lg="10"><stat-chart :option="structureOption" :empty="!g?.structure?.length" height="320px" /></el-col>
        <el-col :xs="24" :lg="14">
          <el-table :data="g?.structure || []" size="small" border max-height="320" class="structure-table">
            <el-table-column prop="dimName" :label="dimLabel" min-width="140" show-overflow-tooltip />
            <el-table-column prop="current" label="当期" width="120" align="right"><template #default="{ row }">{{ fmtContrib(row.current) }}</template></el-table-column>
            <el-table-column prop="currentPercent" label="当期占比" width="90" align="right"><template #default="{ row }">{{ pctText(row.currentPercent) }}</template></el-table-column>
            <el-table-column prop="compareValue" label="对比期" width="120" align="right"><template #default="{ row }">{{ fmtContrib(row.compareValue) }}</template></el-table-column>
            <el-table-column prop="comparePercent" label="对比期占比" width="100" align="right"><template #default="{ row }">{{ pctText(row.comparePercent) }}</template></el-table-column>
            <el-table-column prop="percentDelta" label="占比变化" width="100" align="right">
              <template #default="{ row }"><span :class="ratioClass(num(row.percentDelta))">{{ row.percentDelta === null || row.percentDelta === undefined ? '—' : `${num(row.percentDelta) > 0 ? '+' : ''}${num(row.percentDelta).toFixed(1)}pp` }}</span></template>
            </el-table-column>
          </el-table>
        </el-col>
      </el-row>
    </el-card>

    <!-- 维护经营目标 -->
    <el-drawer v-model="target.visible" title="维护经营目标" size="640px" class="target-drawer" destroy-on-close>
      <el-form :model="target.form" :rules="targetRules" ref="targetFormRef" label-width="90px" inline class="target-form">
        <el-form-item label="空间" prop="spaceId">
          <el-select v-model="target.form.spaceId" style="width: 170px" @change="loadTargets">
            <el-option label="全部空间" :value="0" />
            <el-option v-for="s in spaceStore.mySpaces" :key="s.spaceId" :label="s.spaceName" :value="Number(s.spaceId)" />
          </el-select>
        </el-form-item>
        <el-form-item label="周期类型" prop="periodType">
          <el-select v-model="target.form.periodType" style="width: 110px" @change="onTargetTypeChange">
            <el-option label="月度" value="MONTH" />
            <el-option label="季度" value="QUARTER" />
            <el-option label="年度" value="YEAR" />
          </el-select>
        </el-form-item>
        <el-form-item label="周期值" prop="periodValue">
          <el-date-picker v-if="target.form.periodType === 'MONTH'" v-model="target.form.periodValue" type="month" value-format="YYYY-MM" placeholder="选择月份" style="width: 140px" />
          <el-date-picker v-else-if="target.form.periodType === 'YEAR'" v-model="target.form.periodValue" type="year" value-format="YYYY" placeholder="选择年份" style="width: 140px" />
          <el-input v-else v-model="target.form.periodValue" placeholder="如 2026-Q1" style="width: 140px" />
        </el-form-item>
        <el-form-item label="指标" prop="metric">
          <el-select v-model="target.form.metric" style="width: 170px">
            <el-option v-for="m in METRIC_OPTIONS" :key="m.target" :label="m.label" :value="m.target" />
          </el-select>
        </el-form-item>
        <el-form-item label="目标值" prop="targetValue">
          <el-input-number v-model="target.form.targetValue" :min="0" :precision="2" :controls="false" style="width: 170px" placeholder="金额单位：元" />
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input v-model="target.form.remark" maxlength="200" style="width: 340px" placeholder="选填" />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" :loading="target.saving" @click="saveTarget">保存目标</el-button>
          <el-button @click="resetTargetForm">清空</el-button>
        </el-form-item>
      </el-form>
      <el-divider content-position="left">已设置目标（{{ target.form.periodType === 'YEAR' ? '年度' : target.form.periodType === 'QUARTER' ? '季度' : '月度' }} · {{ target.prefix }}）</el-divider>
      <div class="flex items-center gap-2 mb-2">
        <el-date-picker v-model="target.prefix" type="year" value-format="YYYY" :clearable="false" style="width: 120px" @change="loadTargets" />
        <span class="text-xs text-gray-400">点击行回填到表单修改</span>
      </div>
      <el-table v-loading="target.loading" :data="target.rows" size="small" border max-height="420" @row-click="fillTarget">
        <el-table-column prop="periodValue" label="周期" width="100" />
        <el-table-column prop="metric" label="指标" width="110"><template #default="{ row }">{{ METRIC_OPTIONS.find((m) => m.target === row.metric)?.label || row.metric }}</template></el-table-column>
        <el-table-column prop="targetValue" label="目标值" min-width="120" align="right"><template #default="{ row }">{{ Number(row.targetValue).toLocaleString('zh-CN') }}</template></el-table-column>
        <el-table-column prop="remark" label="备注" min-width="120" show-overflow-tooltip />
        <el-table-column prop="updateTime" label="更新时间" width="150"><template #default="{ row }">{{ fmtTime(row.updateTime) }}</template></el-table-column>
      </el-table>
    </el-drawer>
  </div>
</template>

<script setup lang="ts">
import type { EChartsOption } from 'echarts';
import type { FormInstance, FormRules } from 'element-plus';
import { getStatGrowth, listStatTarget, saveStatTarget } from '@/api/trustspace/stat';
import { METRIC_OPTIONS, SCALE_PERIODS } from '@/api/trustspace/stat/types';
import { usePeriodOptions } from '../usePeriodOptions';
import type { StatCompare, StatGrowthDim, StatMetricKey, StatPeriod, StatTargetMetric, StatTargetPeriodType, TsStatGrowthVo, TsStatTargetVo } from '@/api/trustspace/stat/types';
import { useSpaceStore } from '@/store/modules/space';
import { useUserStore } from '@/store/modules/user';
import { checkRole } from '@/utils/permission';
import { fmtAmount, fmtTime, ratioClass, ratioText } from '@/utils/trustspace/format';
import StatChart from '../cockpit/components/StatChart.vue';

defineOptions({ name: 'AnalysisScale' });

const spaceStore = useSpaceStore();
const userStore = useUserStore();
const isAdmin = computed(() => checkRole(['superadmin', 'ts_admin', 'ts_operator']) || userStore.roles.includes('admin'));
const periodOptions = usePeriodOptions(SCALE_PERIODS);

const spaceId = ref('');
const metric = ref<StatMetricKey>('orderAmount');
const compare = ref<StatCompare>('MOM');
const period = ref<StatPeriod>('YEAR');
const range = ref<[string, string] | null>(null);
const dim = ref<StatGrowthDim>('INDUSTRY');
const loading = ref(false);
const g = ref<TsStatGrowthVo>();

const DIM_LABELS: Record<StatGrowthDim, string> = { INDUSTRY: '行业', REGION: '区域', PARTNER: '伙伴', PRODUCT: '产品' };
const metricMeta = computed(() => METRIC_OPTIONS.find((m) => m.key === metric.value)!);
const dimLabel = computed(() => DIM_LABELS[dim.value]);
const spaceLabel = computed(() => (spaceId.value === '0' ? '全部空间' : spaceStore.mySpaces.find((s) => String(s.spaceId) === spaceId.value)?.spaceName || '当前空间'));
const curveLabel = computed(() => (g.value?.curve?.[0]?.label?.length === 7 ? '月' : g.value?.curve?.[0]?.label?.includes('-W') ? '周' : '日'));
const achieveStatus = computed(() => (num(g.value?.achieveRate) >= 100 ? 'success' : num(g.value?.achieveRate) >= 60 ? undefined : 'exception'));

const num = (v?: number | string | null) => Number(v ?? 0);
const fmtVal = (v?: number | string | null) => (metricMeta.value.unit === 'AMOUNT' ? fmtAmount(v) : num(v).toLocaleString('zh-CN'));
const fmtContrib = (v?: number | string | null) => (g.value?.contributionMetric === 'orderAmount' ? fmtAmount(v) : num(v).toLocaleString('zh-CN'));
const pctText = (v?: number | string | null) => (v === null || v === undefined ? '—' : `${num(v).toFixed(1)}%`);

const params = () => ({
  spaceId: spaceId.value === '' ? undefined : spaceId.value,
  period: period.value,
  start: period.value === 'CUSTOM' ? range.value?.[0] : undefined,
  end: period.value === 'CUSTOM' ? range.value?.[1] : undefined,
  metric: metric.value,
  compare: compare.value,
  dim: dim.value
});
const load = async () => {
  if (period.value === 'CUSTOM' && !range.value) return;
  loading.value = true;
  try {
    g.value = (await getStatGrowth(params())).data;
  } finally {
    loading.value = false;
  }
};
const onPeriodChange = () => {
  if (period.value !== 'CUSTOM') {
    range.value = null;
    load();
  }
};

// ---------------------------------------------------------------- 图表
const metricOf = (p: any) => Number(p?.[metric.value] ?? 0);
const curveOption = computed<EChartsOption>(() => {
  const cur = g.value?.curve || [];
  const cmp = g.value?.compareCurve || [];
  const x = cur.map((p) => (p.label?.length === 10 ? p.label.slice(5) : p.label));
  return {
    tooltip: { trigger: 'axis', formatter: (ps: any[]) => ps.map((p) => `${p.marker}${p.seriesName}（${p.seriesIndex === 0 ? cur[p.dataIndex]?.label : cmp[p.dataIndex]?.label || '—'}）: ${metricMeta.value.unit === 'AMOUNT' ? fmtAmount(p.value) : p.value}`).join('<br/>') },
    legend: { data: ['当期', '对比期'], top: 0 },
    grid: { left: 56, right: 24, top: 32, bottom: 32 },
    xAxis: { type: 'category', data: x, axisLine: { lineStyle: { color: '#e8e8e8' } }, axisLabel: { color: '#8c8c8c' } },
    yAxis: { type: 'value', splitLine: { lineStyle: { color: '#f0f0f0' } }, axisLabel: { formatter: (v: number) => (v >= 10000 ? `${(v / 10000).toFixed(0)}万` : String(v)) } },
    series: [
      { name: '当期', type: 'line', smooth: true, data: cur.map(metricOf), itemStyle: { color: '#177FFF' }, areaStyle: { color: '#177FFF14' } },
      { name: '对比期', type: 'line', smooth: true, data: cmp.map(metricOf), itemStyle: { color: '#bfbfbf' }, lineStyle: { type: 'dashed' } }
    ]
  };
});
const paretoOption = computed<EChartsOption>(() => {
  const rows = g.value?.contribution || [];
  const isAmt = g.value?.contributionMetric === 'orderAmount';
  return {
    tooltip: { trigger: 'axis', formatter: (ps: any[]) => `${ps[0].name}<br/>${isAmt ? fmtAmount(ps[0].value) : ps[0].value}（${rows[ps[0].dataIndex]?.percent ?? 0}%）<br/>累计 ${rows[ps[0].dataIndex]?.cumPercent ?? 0}%` },
    grid: { left: 56, right: 48, top: 24, bottom: 56 },
    xAxis: { type: 'category', data: rows.map((r) => r.objName), axisLabel: { color: '#8c8c8c', rotate: rows.length > 8 ? 30 : 0, width: 72, overflow: 'truncate' }, axisLine: { lineStyle: { color: '#e8e8e8' } } },
    yAxis: [
      { type: 'value', splitLine: { lineStyle: { color: '#f0f0f0' } }, axisLabel: { formatter: (v: number) => (v >= 10000 ? `${(v / 10000).toFixed(0)}万` : String(v)) } },
      { type: 'value', max: 100, axisLabel: { formatter: '{value}%' }, splitLine: { show: false } }
    ],
    series: [
      { type: 'bar', data: rows.map((r) => Number(r[(g.value?.contributionMetric || 'orderAmount') as 'orderAmount'] ?? 0)), barMaxWidth: 24, itemStyle: { color: '#177FFF99', borderRadius: [3, 3, 0, 0] } },
      { type: 'line', yAxisIndex: 1, data: rows.map((r) => Number(r.cumPercent ?? 0)), smooth: true, itemStyle: { color: '#FA8C16' }, markLine: { silent: true, symbol: 'none', data: [{ yAxis: 80 }], lineStyle: { color: '#FA8C16', type: 'dashed' }, label: { formatter: '80%' } } }
    ]
  };
});
const structureOption = computed<EChartsOption>(() => {
  const rows = g.value?.structure || [];
  return {
    tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
    legend: { data: ['当期占比', '对比期占比'], top: 0 },
    grid: { left: 90, right: 24, top: 32, bottom: 24 },
    xAxis: { type: 'value', max: 100, axisLabel: { formatter: '{value}%' }, splitLine: { lineStyle: { color: '#f0f0f0' } } },
    yAxis: { type: 'category', data: rows.map((r) => r.dimName || r.dimValue).reverse(), axisLabel: { width: 80, overflow: 'truncate', color: '#595959' } },
    series: [
      { name: '当期占比', type: 'bar', data: rows.map((r) => num(r.currentPercent)).reverse(), barMaxWidth: 12, itemStyle: { color: '#177FFF' } },
      { name: '对比期占比', type: 'bar', data: rows.map((r) => num(r.comparePercent)).reverse(), barMaxWidth: 12, itemStyle: { color: '#d9d9d9' } }
    ]
  };
});

// ---------------------------------------------------------------- 目标维护
const targetFormRef = ref<FormInstance>();
const emptyForm = () => ({
  spaceId: Number(spaceId.value || 0),
  periodType: 'MONTH' as StatTargetPeriodType,
  periodValue: new Date().toISOString().slice(0, 7),
  metric: metricMeta.value.target as StatTargetMetric,
  targetValue: undefined as number | undefined,
  remark: ''
});
const target = reactive({ visible: false, loading: false, saving: false, prefix: String(new Date().getFullYear()), rows: [] as TsStatTargetVo[], form: emptyForm() });
const targetRules: FormRules = {
  spaceId: [{ required: true, message: '请选择空间', trigger: 'change' }],
  periodType: [{ required: true, message: '请选择周期类型', trigger: 'change' }],
  periodValue: [
    { required: true, message: '请选择周期值', trigger: 'change' },
    {
      validator: (_r, v, cb) => {
        const t = target.form.periodType;
        const ok = (t === 'MONTH' && /^\d{4}-(0[1-9]|1[0-2])$/.test(v)) || (t === 'QUARTER' && /^\d{4}-Q[1-4]$/.test(v)) || (t === 'YEAR' && /^\d{4}$/.test(v));
        cb(ok ? undefined : new Error('周期值与类型不匹配（YYYY-MM / YYYY-Qn / YYYY）'));
      },
      trigger: 'blur'
    }
  ],
  metric: [{ required: true, message: '请选择指标', trigger: 'change' }],
  targetValue: [{ required: true, message: '请输入目标值', trigger: 'blur' }]
};
const openTarget = () => {
  target.form = emptyForm();
  target.visible = true;
  loadTargets();
};
const onTargetTypeChange = () => {
  const y = target.prefix;
  target.form.periodValue = target.form.periodType === 'YEAR' ? y : target.form.periodType === 'QUARTER' ? `${y}-Q1` : `${y}-01`;
};
const loadTargets = async () => {
  target.loading = true;
  try {
    target.rows = (await listStatTarget({ spaceId: target.form.spaceId, periodType: target.form.periodType, periodPrefix: target.prefix })).data || [];
  } finally {
    target.loading = false;
  }
};
watch(() => target.form.periodType, () => target.visible && loadTargets());
const fillTarget = (row: TsStatTargetVo) => {
  target.form.periodValue = row.periodValue;
  target.form.metric = row.metric;
  target.form.targetValue = Number(row.targetValue);
  target.form.remark = row.remark || '';
};
const resetTargetForm = () => {
  target.form = { ...emptyForm(), spaceId: target.form.spaceId, periodType: target.form.periodType };
};
const saveTarget = async () => {
  await targetFormRef.value?.validate();
  target.saving = true;
  try {
    await saveStatTarget({ ...target.form, targetValue: Number(target.form.targetValue) });
    ElMessage.success('目标已保存');
    await Promise.all([loadTargets(), load()]);
  } finally {
    target.saving = false;
  }
};

onMounted(async () => {
  await spaceStore.loadMySpaces();
  spaceId.value = isAdmin.value ? '0' : spaceStore.currentSpaceId || String(spaceStore.mySpaces[0]?.spaceId || '');
  await load();
});
</script>

<style lang="scss" scoped>
.achieve-card :deep(.el-progress) { margin: 4px 0; }
.target-form :deep(.el-form-item) { margin-right: 12px; }
</style>
