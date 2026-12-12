<!--
  标题：      ecoAdmin/demand/library/index.vue
  功能：      P02 需求库（生态管理端 · 需求域）
  说明：      页头 + 统计卡（/trustspace/demand/stats）+ 查询区 + 列表（来源/状态 pill/紧急度/认领人/超市上架状态/已转线索）
              + 录入/编辑弹窗（form.vue）+ 详情抽屉（detail.vue：跟进 / 认领 / 匹配 / 转线索 / 发布 / 关闭）。
              URL ?demandId= 直接打开详情，?action=create 打开录入。结构复制黄金样板 P02/P03。
  当前版本：   2.0
  创建信息：   AI研发（W4） 2026-12-11
-->
<template>
  <div class="list-page p-4">
    <div class="page-head">
      <div>
        <div class="page-head__title">需求库</div>
        <div class="page-head__desc">汇聚门户发布 / 业务员录入 / 一期同步的客户需求；录入后进入部门待认领队列，认领后跟进、匹配资源并可转为线索。</div>
      </div>
      <el-button v-hasPermi="['ts:demand:add']" type="primary" icon="Plus" @click="openForm()">录入客户需求</el-button>
    </div>

    <el-row :gutter="16" class="mb-4">
      <el-col v-for="s in statCards" :key="s.key" :span="6">
        <div class="stat-card stat-card--clickable" @click="quickFilter(s.key)">
          <div class="stat-card__label">{{ s.label }}</div>
          <div class="stat-card__value">{{ stats[s.key] ?? 0 }}<span class="stat-card__unit">条</span></div>
          <div class="stat-card__hint">{{ s.hint }}</div>
        </div>
      </el-col>
    </el-row>

    <el-card shadow="never" class="query-card mb-4">
      <el-form :model="query" inline label-width="80px" @submit.prevent="search">
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="需求名称 / 编号 / 提出方 / 标签" clearable style="width: 220px" @keyup.enter="search" /></el-form-item>
        <el-form-item label="所属行业">
          <el-select v-model="query.industryCodes" multiple collapse-tags clearable placeholder="全部" style="width: 200px">
            <el-option v-for="i in INDUSTRIES" :key="i.code" :label="i.name" :value="i.code" />
          </el-select>
        </el-form-item>
        <el-form-item label="状态">
          <el-select v-model="query.demandStatusList" multiple collapse-tags clearable placeholder="全部" style="width: 180px">
            <el-option v-for="d in ts_demand_status" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="需求类型">
          <el-select v-model="query.demandTypes" multiple collapse-tags clearable placeholder="全部" style="width: 180px">
            <el-option v-for="d in ts_demand_type" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="来源">
          <el-select v-model="query.demandSources" multiple collapse-tags clearable placeholder="全部" style="width: 160px">
            <el-option v-for="d in ts_demand_source" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="创建时间">
          <el-date-picker v-model="dateRange" type="daterange" value-format="YYYY-MM-DD" start-placeholder="开始" end-placeholder="结束" style="width: 240px" />
        </el-form-item>
        <el-form-item label="仅看我的"><el-switch v-model="query.mineOnly" @change="search" /></el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" :loading="loading" @click="search">查询</el-button>
          <el-button icon="Refresh" @click="handleReset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card shadow="never" class="table-card">
      <div class="table-toolbar">
        <b>需求列表</b>
        <span class="ml-2 text-xs text-gray-400">共 {{ total }} 条</span>
        <span class="flex-1" />
      </div>
      <el-table v-loading="loading" :data="rows" border @sort-change="onSortChange">
        <el-table-column prop="demandNo" label="需求编号" width="170" fixed="left" />
        <el-table-column label="需求名称" min-width="220" fixed="left">
          <template #default="{ row }">
            <div class="flex items-center gap-2">
              <span class="dotc" :style="{ background: industryOf(row.industryCode)?.color }" />
              <b class="link" @click="openDetail(row)">{{ row.demandName }}</b>
            </div>
            <div v-if="row.tags" class="text-xs text-gray-400 mt-1">
              <el-tag v-for="t in splitTags(row.tags)" :key="t" size="small" type="info" effect="plain" class="mr-1">{{ t }}</el-tag>
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="proposerName" label="提出方" min-width="160" show-overflow-tooltip />
        <el-table-column prop="industryName" label="行业" width="90" />
        <el-table-column label="类型" width="100">
          <template #default="{ row }">{{ dictLabel(ts_demand_type, row.demandType) }}</template>
        </el-table-column>
        <el-table-column prop="urgency" label="紧急度" width="90" sortable="custom">
          <template #default="{ row }"><dict-tag :options="ts_urgency" :value="row.urgency" /></template>
        </el-table-column>
        <el-table-column label="来源" width="100">
          <template #default="{ row }"><dict-tag :options="ts_demand_source" :value="row.demandSource" /></template>
        </el-table-column>
        <el-table-column prop="demandStatus" label="状态" width="100" sortable="custom">
          <template #default="{ row }"><span :class="pillClass(row.demandStatus)">{{ dictLabel(ts_demand_status, row.demandStatus) }}</span></template>
        </el-table-column>
        <el-table-column label="归属 / 认领" min-width="170">
          <template #default="{ row }">
            <div class="text-xs text-gray-500">{{ row.ownerDeptName || '—' }}</div>
            <div v-if="row.claimUserName">{{ row.claimUserName }} <span class="text-xs text-gray-400">{{ row.claimDeptName }}</span></div>
            <div v-else class="text-gray-400">未认领</div>
          </template>
        </el-table-column>
        <el-table-column label="跟进" width="110" prop="lastFollowTime" sortable="custom">
          <template #default="{ row }">
            <div>{{ row.followCount || 0 }} 次</div>
            <div class="text-xs text-gray-400">{{ fmtTime(row.lastFollowTime, '{m}-{d} {h}:{i}') }}</div>
          </template>
        </el-table-column>
        <el-table-column label="超市" width="90">
          <template #default="{ row }">
            <span v-if="row.shelfStatus" :class="pillClass(row.shelfStatus)">{{ shelfLabel(row.shelfStatus) }}</span>
            <span v-else class="text-gray-400">—</span>
          </template>
        </el-table-column>
        <el-table-column label="线索" width="150">
          <template #default="{ row }">
            <el-link v-if="row.clueNo" type="primary" :underline="false" @click="goClue(row)">{{ row.clueNo }}</el-link>
            <span v-else class="text-gray-400">—</span>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="创建时间" width="150" sortable="custom">
          <template #default="{ row }">{{ fmtTime(row.createTime) }}</template>
        </el-table-column>
        <el-table-column label="操作" width="220" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" link @click="openDetail(row)">详情</el-button>
            <el-button v-if="row.canClaim" v-hasPermi="['ts:demandMarket:claim']" type="success" link @click="doClaim(row)">认领</el-button>
            <el-button v-if="row.canFollow" v-hasPermi="['ts:demand:follow']" type="primary" link @click="openDetail(row, 'follow')">跟进</el-button>
            <el-button v-if="row.canEdit" v-hasPermi="['ts:demand:edit']" type="primary" link @click="openForm(row)">编辑</el-button>
            <el-button v-if="row.demandStatus === 'DRAFT' && row.canEdit" v-hasPermi="['ts:demand:remove']" type="danger" link @click="doRemove(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
    </el-card>

    <demand-form v-model="form.visible" :demand-id="form.id" @saved="afterChange" />
    <demand-detail-drawer v-model="detail.visible" :demand-id="detail.id" :initial-tab="detail.tab" @changed="afterChange" @edit="(id: number | string) => openForm({ demandId: id } as TsDemandVo)" />
  </div>
</template>

<script setup lang="ts" name="DemandLibrary">
import { claimDemand, getDemandStats, listDemand, removeDemandDraft } from '@/api/trustspace/demand';
import type { DemandStats, TsDemandQuery, TsDemandVo } from '@/api/trustspace/demand/types';
import { INDUSTRIES, industryOf, pillClass } from '@/enums/trustspace';
import { useConfirmAction, usePageList } from '@/hooks/trustspace';
import { fmtTime } from '@/utils/trustspace/format';
import DemandForm from './form.vue';
import DemandDetailDrawer from './detail.vue';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_demand_status, ts_demand_type, ts_demand_source, ts_urgency } = toRefs<any>(
  proxy?.useDict('ts_demand_status', 'ts_demand_type', 'ts_demand_source', 'ts_urgency')
);
const dictLabel = (dict: any[], v?: string) => dict?.find((d) => d.value === v)?.label ?? v ?? '—';
const shelfLabel = (s?: string) => ({ AUDITING: '审核中', ON: '在架', OFF: '已下架', EXPIRED: '已过期' } as Record<string, string>)[s || ''] || s || '—';
const splitTags = (t?: string) => (t || '').split(/[,，;；\s]+/).filter(Boolean).slice(0, 4);
const route = useRoute();
const router = useRouter();

const dateRange = ref<[string, string] | null>(null);
const { loading, rows, total, pageNum, pageSize, query, load: rawLoad, search: rawSearch, reset, onSortChange } = usePageList<TsDemandQuery, TsDemandVo>({
  fetcher: listDemand,
  initialQuery: () => ({ keyword: '', industryCodes: [], demandStatusList: [], demandTypes: [], demandSources: [], mineOnly: false }),
  sortable: ['createTime', 'urgency', 'demandStatus', 'lastFollowTime', 'expectedValue', 'claimTime'],
  pageSize: 20,
  immediate: false
});
const syncQuery = () => {
  query.createTimeFrom = dateRange.value?.[0];
  query.createTimeTo = dateRange.value?.[1] ? dateRange.value[1] + ' 23:59:59' : undefined;
};
const load = () => { syncQuery(); return rawLoad(); };
const search = () => { syncQuery(); return rawSearch(); };
const handleReset = () => { dateRange.value = null; return reset(); };

// ---------------------------------------------------------------- 统计卡
const stats = ref<Partial<DemandStats>>({});
const statCards: { key: keyof DemandStats; label: string; hint: string }[] = [
  { key: 'total', label: '需求总数', hint: '当前数据范围内' },
  { key: 'UNCLAIMED', label: '待认领', hint: '进入部门待认领队列' },
  { key: 'FOLLOWING', label: '跟进中', hint: '已认领并跟进' },
  { key: 'toClue', label: '已转线索', hint: '进入 CRM 线索池' }
];
const loadStats = async () => {
  try { stats.value = (await getDemandStats()).data || {}; } catch { stats.value = {}; }
};
const quickFilter = (key: keyof DemandStats) => {
  query.demandStatusList = key === 'UNCLAIMED' || key === 'FOLLOWING' ? [key] : [];
  search();
};
const afterChange = () => { load(); loadStats(); };

// ---------------------------------------------------------------- 弹窗 / 抽屉
const form = reactive<{ visible: boolean; id?: number | string }>({ visible: false });
const openForm = (row?: TsDemandVo) => { form.id = row?.demandId; form.visible = true; };
const detail = reactive<{ visible: boolean; id?: number | string; tab: string }>({ visible: false, tab: 'follow' });
const openDetail = (row: TsDemandVo, tab = 'follow') => { detail.id = row.demandId; detail.tab = tab; detail.visible = true; };
const goClue = (row: TsDemandVo) => router.push({ path: '/eco-admin/crm/clue', query: { clueId: String(row.clueId) } });

const { run } = useConfirmAction();
const doClaim = (row: TsDemandVo) =>
  run({ message: `确认认领需求「${row.demandName}」？认领后由您负责跟进，其他人不可再认领。`, successText: '已认领，进入跟进' }, () => claimDemand({ demandId: row.demandId }), afterChange);
const doRemove = (row: TsDemandVo) =>
  run({ message: `确认删除草稿「${row.demandName}」？不可恢复。`, type: 'error', successText: '已删除' }, () => removeDemandDraft(row.demandId), afterChange);

onMounted(async () => {
  await Promise.all([load(), loadStats()]);
  if (route.query.demandId) { detail.id = String(route.query.demandId); detail.visible = true; }
  if (route.query.action === 'create') openForm();
});
</script>
