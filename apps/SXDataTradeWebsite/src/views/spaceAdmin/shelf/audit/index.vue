<!--
  标题：      spaceAdmin/shelf/audit/index.vue
  功能：      P06 上下架审批：资源 / 产品 / 需求 三页签待审队列（待审优先）；多选批量通过；逐条驳回（意见必填）；详情抽屉（对象快照 + 流转日志）；
              需求页签：审核通过 / 驳回 / 下架；支持 ?applyId= 直达打开抽屉（待办跳转）；导出当前视图。
  说明：      数据来源 /trustspace/shelf/apply/*、/trustspace/shelf/demand/*；空间取 X-Space-Id（store/modules/space.ts 自动附加）。
  当前版本：   2.0
  创建信息：   AI研发（W1） 2026-12-12
-->
<template>
  <div class="list-page p-4">
    <div class="page-head">
      <div>
        <div class="page-head__title">上下架审批</div>
        <div class="page-head__desc">审核本空间资源 / 产品的上架、下架申请及需求超市发布；通过后对象即在门户展示，驳回须填写意见。</div>
      </div>
      <el-tag v-if="space" effect="plain" size="large"><span class="dotc mr-1" :style="{ background: space.themeColor }" />{{ space.spaceName }}</el-tag>
    </div>

    <el-tabs v-model="tab" class="mb-2" @tab-change="onTabChange">
      <el-tab-pane name="RESOURCE"><template #label>数据资源 <el-badge v-if="pendingCount.RESOURCE" :value="pendingCount.RESOURCE" class="ml-1" /></template></el-tab-pane>
      <el-tab-pane name="PRODUCT"><template #label>数据产品 <el-badge v-if="pendingCount.PRODUCT" :value="pendingCount.PRODUCT" class="ml-1" /></template></el-tab-pane>
      <el-tab-pane name="DEMAND"><template #label>数据需求 <el-badge v-if="pendingCount.DEMAND" :value="pendingCount.DEMAND" class="ml-1" /></template></el-tab-pane>
    </el-tabs>

    <!-- ============ 资源 / 产品 ============ -->
    <template v-if="tab !== 'DEMAND'">
      <el-card shadow="never" class="query-card mb-4">
        <el-form :model="query" inline label-width="80px" @submit.prevent="search">
          <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="对象名称 / 编码 / 申请单号" clearable maxlength="50" style="width: 220px" @keyup.enter="search" /></el-form-item>
          <el-form-item label="审批状态">
            <el-select v-model="query.auditStatusList" multiple collapse-tags clearable placeholder="全部" style="width: 200px">
              <el-option v-for="s in ts_audit_status" :key="s.value" :label="s.label" :value="s.value" />
            </el-select>
          </el-form-item>
          <el-form-item label="申请类型">
            <el-select v-model="query.applyType" clearable placeholder="全部" style="width: 120px">
              <el-option v-for="s in ts_apply_type" :key="s.value" :label="s.label" :value="s.value" />
            </el-select>
          </el-form-item>
          <el-form-item label="申请时间"><el-date-picker v-model="dateRange" type="daterange" value-format="YYYY-MM-DD" start-placeholder="开始" end-placeholder="结束" style="width: 240px" /></el-form-item>
          <el-form-item>
            <el-button type="primary" icon="Search" :loading="loading" @click="search">查询</el-button>
            <el-button icon="Refresh" @click="handleReset">重置</el-button>
          </el-form-item>
        </el-form>
      </el-card>

      <el-card shadow="never" class="table-card">
        <div class="table-toolbar">
          <el-button v-hasPermi="['ts:shelfAudit:batch']" type="primary" icon="Select" :disabled="!selectedPending.length" :loading="batching" @click="handleBatchApprove">
            批量通过<span v-if="selectedPending.length">（{{ selectedPending.length }}）</span>
          </el-button>
          <el-button v-hasPermi="['ts:shelfAudit:export']" icon="Download" @click="handleExport">导出</el-button>
          <span class="flex-1" />
          <span class="text-xs text-gray-400">共 {{ total }} 条，默认待审批优先</span>
        </div>
        <el-table ref="tableRef" v-loading="loading" :data="rows" border row-key="applyId" @selection-change="onSelection" @sort-change="onSortChange">
          <el-table-column type="selection" width="44" :selectable="(row: TsShelfApplyVo) => row.auditStatus === 'PENDING'" />
          <el-table-column prop="applyNo" label="申请单号" width="170" />
          <el-table-column prop="objName" label="对象" min-width="220" sortable="custom">
            <template #default="{ row }">
              <el-link type="primary" :underline="false" @click="openDetail(row.applyId)">{{ row.objName }}</el-link>
              <div class="text-xs text-gray-400">{{ row.objCode }}<span v-if="row.productVersion"> · {{ row.productVersion }}</span></div>
            </template>
          </el-table-column>
          <el-table-column prop="applyType" label="类型" width="80" align="center">
            <template #default="{ row }"><el-tag size="small" :type="row.applyType === 'OFF' ? 'danger' : 'success'" effect="plain">{{ dictLabel(ts_apply_type, row.applyType) }}</el-tag></template>
          </el-table-column>
          <el-table-column prop="subjectName" label="所属主体" min-width="160" show-overflow-tooltip />
          <el-table-column prop="applicantName" label="申请人" width="110" />
          <el-table-column prop="applyTime" label="申请时间" width="150" sortable="custom"><template #default="{ row }">{{ fmtTime(row.applyTime) }}</template></el-table-column>
          <el-table-column prop="auditStatus" label="状态" width="100">
            <template #default="{ row }"><span :class="pillClass(row.auditStatus)">{{ auditLabel(row.auditStatus) }}</span></template>
          </el-table-column>
          <el-table-column prop="auditTime" label="审批人 / 时间" width="190" sortable="custom">
            <template #default="{ row }"><span v-if="row.auditUserName">{{ row.auditUserName }} {{ fmtTime(row.auditTime) }}</span><span v-else class="text-gray-400">—</span></template>
          </el-table-column>
          <el-table-column label="操作" width="200" fixed="right">
            <template #default="{ row }">
              <el-button link type="primary" icon="View" @click="openDetail(row.applyId)">详情</el-button>
              <template v-if="row.auditStatus === 'PENDING'">
                <el-button v-hasPermi="['ts:shelfAudit:approve']" link type="success" icon="Check" @click="handleApprove(row)">通过</el-button>
                <el-button v-hasPermi="['ts:shelfAudit:reject']" link type="danger" icon="Close" @click="handleReject(row)">驳回</el-button>
              </template>
            </template>
          </el-table-column>
        </el-table>
        <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
      </el-card>
    </template>

    <!-- ============ 需求 ============ -->
    <template v-else>
      <el-card shadow="never" class="query-card mb-4">
        <el-form :model="dq" inline label-width="80px" @submit.prevent="dSearch">
          <el-form-item label="关键字"><el-input v-model="dq.keyword" placeholder="需求名称 / 编号" clearable maxlength="50" style="width: 200px" @keyup.enter="dSearch" /></el-form-item>
          <el-form-item label="审核状态">
            <el-select v-model="dq.auditStatusList" multiple collapse-tags clearable placeholder="全部" style="width: 200px">
              <el-option v-for="s in ts_audit_status" :key="s.value" :label="s.label" :value="s.value" />
            </el-select>
          </el-form-item>
          <el-form-item label="在架状态">
            <el-select v-model="dq.shelfStatusList" multiple collapse-tags clearable placeholder="全部" style="width: 200px">
              <el-option v-for="s in ts_shelf_status" :key="s.value" :label="s.label" :value="s.value" />
            </el-select>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" icon="Search" :loading="dLoading" @click="dSearch">查询</el-button>
            <el-button icon="Refresh" @click="dReset">重置</el-button>
          </el-form-item>
        </el-form>
      </el-card>
      <el-card shadow="never" class="table-card">
        <el-table v-loading="dLoading" :data="dRows" border row-key="shelfId">
          <el-table-column prop="demandNo" label="需求编号" width="170" />
          <el-table-column prop="demandName" label="需求名称" min-width="220" show-overflow-tooltip />
          <el-table-column prop="proposerName" label="提出方" min-width="150" show-overflow-tooltip />
          <el-table-column prop="urgency" label="紧急度" width="90" align="center">
            <template #default="{ row }"><el-tag size="small" :type="urgencyType(row.urgency)" effect="plain">{{ dictLabel(ts_urgency, row.urgency) }}</el-tag></template>
          </el-table-column>
          <el-table-column prop="validUntil" label="有效期至" width="110" />
          <el-table-column prop="auditStatus" label="审核状态" width="100"><template #default="{ row }"><span :class="pillClass(row.auditStatus)">{{ dictLabel(ts_audit_status, row.auditStatus) }}</span></template></el-table-column>
          <el-table-column prop="shelfStatus" label="在架状态" width="100"><template #default="{ row }"><span :class="pillClass(row.shelfStatus)">{{ dictLabel(ts_shelf_status, row.shelfStatus) }}</span></template></el-table-column>
          <el-table-column prop="publishTime" label="发布时间" width="150"><template #default="{ row }">{{ fmtTime(row.publishTime) }}</template></el-table-column>
          <el-table-column prop="auditRemark" label="审核意见" min-width="160" show-overflow-tooltip />
          <el-table-column label="操作" width="180" fixed="right">
            <template #default="{ row }">
              <template v-if="row.auditStatus === 'PENDING'">
                <el-button v-hasPermi="['ts:shelfAudit:demandApprove']" link type="success" icon="Check" @click="handleDemandApprove(row)">通过</el-button>
                <el-button v-hasPermi="['ts:shelfAudit:demandReject']" link type="danger" icon="Close" @click="handleDemandReject(row)">驳回</el-button>
              </template>
              <el-button v-else-if="row.shelfStatus === 'ON'" v-hasPermi="['ts:shelfAudit:demandOffline']" link type="warning" icon="Bottom" @click="handleDemandOffline(row)">下架</el-button>
            </template>
          </el-table-column>
        </el-table>
        <pagination v-show="dTotal > 0" v-model:page="dPageNum" v-model:limit="dPageSize" :total="dTotal" @pagination="dLoad" />
      </el-card>
    </template>

    <apply-detail-drawer v-model="detail.visible" :apply-id="detail.id" @changed="afterChanged" />
  </div>
</template>

<script setup lang="ts" name="ShelfAudit">
import {
  approveDemandShelf, approveShelfApply, batchApproveShelfApply, listDemandShelf, listShelfApply, offlineDemandShelf, rejectDemandShelf,
  rejectShelfApply, SHELF_APPLY_EXPORT_URL, normalizeShelfQuery
} from '@/api/trustspace/shelf';
import type { ShelfObjType, TsDemandShelfQuery, TsDemandShelfVo, TsShelfApplyQuery, TsShelfApplyVo } from '@/api/trustspace/shelf/types';
import { pillClass } from '@/enums/trustspace';
import { usePageList } from '@/hooks/trustspace';
import { useSpaceStore } from '@/store/modules/space';
import { fmtTime } from '@/utils/trustspace/format';
import { ElMessage, ElMessageBox } from 'element-plus';
import type { TableInstance } from 'element-plus';
import ApplyDetailDrawer from '../components/ApplyDetailDrawer.vue';

type Tab = ShelfObjType | 'DEMAND';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_audit_status, ts_apply_type, ts_shelf_status, ts_urgency } = toRefs<any>(proxy?.useDict('ts_audit_status', 'ts_apply_type', 'ts_shelf_status', 'ts_urgency'));
const dictLabel = (dict: DictDataOption[] | undefined, v?: string | null) => dict?.find((o) => o.value === v)?.label ?? v ?? '—';
const auditLabel = (s?: string) => (s === 'WITHDRAWN' ? '已撤回' : dictLabel(ts_audit_status.value, s));
const urgencyType = (u?: string) => (({ URGENT: 'danger', HIGH: 'warning', MEDIUM: 'primary', LOW: 'info' }) as Record<string, any>)[u || ''] || 'info';

const route = useRoute();
const spaceStore = useSpaceStore();
const space = computed(() => spaceStore.currentSpace);

const tab = ref<Tab>((route.query.tab as Tab) || 'RESOURCE');
const pendingCount = reactive<Record<Tab, number>>({ RESOURCE: 0, PRODUCT: 0, DEMAND: 0 });
/** 页签角标计数：单个页签无权限（403）或失败时只记 0，不让整页 mounted 抛未处理异常（卖方直达 URL / 仅有部分审核权限的角色） */
const safeTotal = (p: Promise<{ total?: number }>) => p.then((r) => r.total || 0).catch(() => 0);
const refreshPending = async () => {
  const [r, p, d] = await Promise.all([
    safeTotal(listShelfApply({ pageNum: 1, pageSize: 1, objType: 'RESOURCE', auditStatusList: ['PENDING'] })),
    safeTotal(listShelfApply({ pageNum: 1, pageSize: 1, objType: 'PRODUCT', auditStatusList: ['PENDING'] })),
    safeTotal(listDemandShelf({ pageNum: 1, pageSize: 1, auditStatusList: ['PENDING'] }))
  ]);
  pendingCount.RESOURCE = r;
  pendingCount.PRODUCT = p;
  pendingCount.DEMAND = d;
};

// ---------------------------------------------------------------- 资源 / 产品 申请
const dateRange = ref<[string, string] | null>(null);
const tableRef = ref<TableInstance>();
const { loading, rows, total, pageNum, pageSize, query, load, search, reset, onSortChange, buildParams } = usePageList<TsShelfApplyQuery, TsShelfApplyVo>({
  fetcher: (q) => listShelfApply({ ...q, objType: tab.value === 'DEMAND' ? undefined : tab.value, applyFrom: dateRange.value?.[0], applyTo: dateRange.value?.[1] }),
  initialQuery: () => ({ keyword: '', auditStatusList: [], applyType: undefined }),
  sortable: ['applyTime', 'auditTime', 'objName'],
  immediate: false
});
const handleReset = () => { dateRange.value = null; return reset(); };

const selected = ref<TsShelfApplyVo[]>([]);
const onSelection = (list: TsShelfApplyVo[]) => (selected.value = list);
const selectedPending = computed(() => selected.value.filter((r) => r.auditStatus === 'PENDING'));
const batching = ref(false);

const afterChanged = async () => {
  await Promise.all([tab.value === 'DEMAND' ? dLoad() : load(), refreshPending()]);
};
const handleApprove = async (row: TsShelfApplyVo) => {
  try {
    await ElMessageBox.confirm(`确定通过「${row.objName}」的${dictLabel(ts_apply_type.value, row.applyType)}申请？`, '审批通过', { type: 'info', confirmButtonText: '通过' });
  } catch { return; }
  await approveShelfApply({ applyId: row.applyId });
  ElMessage.success('审批通过');
  await afterChanged();
};
const promptReason = async (title: string, msg: string) => {
  try {
    const { value } = await ElMessageBox.prompt(msg, title, {
      inputType: 'textarea', inputPlaceholder: '请填写意见（必填，≤500 字）', confirmButtonText: '确定', cancelButtonText: '取消',
      inputValidator: (v: string) => (!!v && !!v.trim() && v.trim().length <= 500) || '意见必填且不超过 500 字'
    });
    return (value || '').trim();
  } catch { return null; }
};
const handleReject = async (row: TsShelfApplyVo) => {
  const remark = await promptReason('驳回申请', `驳回「${row.objName}」的${dictLabel(ts_apply_type.value, row.applyType)}申请，请填写驳回意见：`);
  if (remark === null) return;
  await rejectShelfApply({ applyId: row.applyId, remark });
  ElMessage.success('已驳回');
  await afterChanged();
};
const handleBatchApprove = async () => {
  const ids = selectedPending.value.map((r) => r.applyId);
  if (!ids.length) return;
  try {
    await ElMessageBox.confirm(`确定批量通过选中的 ${ids.length} 条待审批申请？任一条失败将整体回滚。`, '批量通过', { type: 'warning', confirmButtonText: '通过' });
  } catch { return; }
  batching.value = true;
  try {
    const n = (await batchApproveShelfApply({ applyIds: ids, remark: '批量通过' })).data;
    ElMessage.success(`已通过 ${n} 条`);
    tableRef.value?.clearSelection();
    await afterChanged();
  } finally {
    batching.value = false;
  }
};
const handleExport = () => {
  const params = normalizeShelfQuery({ ...buildParams(), objType: tab.value, applyFrom: dateRange.value?.[0], applyTo: dateRange.value?.[1] });
  proxy?.download(SHELF_APPLY_EXPORT_URL, params, `上下架申请_${tab.value}_${Date.now()}.xlsx`);
};

// ---------------------------------------------------------------- 需求
const { loading: dLoading, rows: dRows, total: dTotal, pageNum: dPageNum, pageSize: dPageSize, query: dq, load: dLoad, search: dSearch, reset: dReset } =
  usePageList<TsDemandShelfQuery, TsDemandShelfVo>({ fetcher: listDemandShelf, initialQuery: () => ({ keyword: '', auditStatusList: [], shelfStatusList: [] }), immediate: false });
const handleDemandApprove = async (row: TsDemandShelfVo) => {
  try {
    await ElMessageBox.confirm(`确定通过需求「${row.demandName}」发布到需求超市？`, '审核通过', { type: 'info', confirmButtonText: '通过' });
  } catch { return; }
  await approveDemandShelf({ shelfId: row.shelfId });
  ElMessage.success('审核通过');
  await afterChanged();
};
const handleDemandReject = async (row: TsDemandShelfVo) => {
  const remark = await promptReason('驳回需求发布', `驳回需求「${row.demandName}」的发布申请，请填写驳回意见：`);
  if (remark === null) return;
  await rejectDemandShelf({ shelfId: row.shelfId, remark });
  ElMessage.success('已驳回');
  await afterChanged();
};
const handleDemandOffline = async (row: TsDemandShelfVo) => {
  const reason = await promptReason('下架需求', `将需求「${row.demandName}」从需求超市下架，请填写原因：`);
  if (reason === null) return;
  await offlineDemandShelf(row.shelfId, reason);
  ElMessage.success('已下架');
  await afterChanged();
};

// ---------------------------------------------------------------- 详情 / 页签 / 直达
const detail = reactive<{ visible: boolean; id?: number | string }>({ visible: false });
const openDetail = (id: number | string) => { detail.id = id; detail.visible = true; };
const onTabChange = () => { selected.value = []; return tab.value === 'DEMAND' ? dSearch() : search(); };

watch(() => spaceStore.currentSpaceId, () => afterChanged());
onMounted(async () => {
  await Promise.all([tab.value === 'DEMAND' ? dLoad() : load(), refreshPending()]);
  if (route.query.applyId) openDetail(String(route.query.applyId));
});
</script>
