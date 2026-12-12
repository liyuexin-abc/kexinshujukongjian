<!--
  标题：      spaceAdmin/shelf/manage/index.vue
  功能：      P07 上架管理：资源 / 产品 / 需求 三页签。资源 / 产品：在架列表（状态筛选、排序白名单）、发起上架（候选检索弹窗 → 说明 → 批量提交）、
              在架详情抽屉、发起下架（单个 / 批量）、导出；需求页签：本空间需求超市上架记录只读（发布侧由 W4 需求模块提供）。
  说明：      数据来源 /trustspace/shelf/item/*、/trustspace/shelf/apply/*、/trustspace/shelf/demand/list；卖方 / 服务商由后端限定仅本主体对象。
  当前版本：   2.0
  创建信息：   AI研发（W1） 2026-12-12
-->
<template>
  <div class="list-page p-4">
    <div class="page-head">
      <div>
        <div class="page-head__title">上架管理</div>
        <div class="page-head__desc">从一期已上架对象中选择资源 / 产品上架到本空间门户（需审批）；在架对象可发起下架；卖方 / 服务商仅见本主体对象。</div>
      </div>
      <div class="flex items-center gap-2">
        <el-tag v-if="space" effect="plain" size="large"><span class="dotc mr-1" :style="{ background: space.themeColor }" />{{ space.spaceName }}</el-tag>
        <el-button v-if="tab !== 'DEMAND'" v-hasPermi="['ts:shelf:add', 'ts:shelf:batchAdd']" type="primary" icon="Plus" @click="submitDlg.visible = true">发起{{ typeLabel }}上架</el-button>
      </div>
    </div>

    <el-tabs v-model="tab" class="mb-2" @tab-change="onTabChange">
      <el-tab-pane label="数据资源" name="RESOURCE" />
      <el-tab-pane label="数据产品" name="PRODUCT" />
      <el-tab-pane label="数据需求" name="DEMAND" />
    </el-tabs>

    <!-- ============ 资源 / 产品 ============ -->
    <template v-if="tab !== 'DEMAND'">
      <el-row :gutter="12" class="mb-4">
        <el-col :span="6"><div class="stat-card"><div class="stat-card__label">在架</div><div class="stat-card__value">{{ stats.ON }}</div></div></el-col>
        <el-col :span="6"><div class="stat-card"><div class="stat-card__label">审批中</div><div class="stat-card__value">{{ stats.AUDITING }}</div></div></el-col>
        <el-col :span="6"><div class="stat-card"><div class="stat-card__label">已下架</div><div class="stat-card__value">{{ stats.OFF }}</div></div></el-col>
        <el-col :span="6"><div class="stat-card"><div class="stat-card__label">我的待审批申请</div><div class="stat-card__value">{{ stats.myPending }}</div></div></el-col>
      </el-row>

      <el-card shadow="never" class="query-card mb-4">
        <el-form :model="query" inline label-width="80px" @submit.prevent="search">
          <el-form-item label="关键字"><el-input v-model="query.keyword" :placeholder="`${typeLabel}名称 / 编码`" clearable maxlength="50" style="width: 200px" @keyup.enter="search" /></el-form-item>
          <el-form-item label="在架状态">
            <el-select v-model="query.shelfStatusList" multiple collapse-tags clearable placeholder="全部" style="width: 200px">
              <el-option v-for="s in ts_shelf_status.filter((x: DictDataOption) => x.value !== 'EXPIRED')" :key="s.value" :label="s.label" :value="s.value" />
            </el-select>
          </el-form-item>
          <el-form-item label="上架时间"><el-date-picker v-model="dateRange" type="daterange" value-format="YYYY-MM-DD" start-placeholder="开始" end-placeholder="结束" style="width: 240px" /></el-form-item>
          <el-form-item>
            <el-button type="primary" icon="Search" :loading="loading" @click="search">查询</el-button>
            <el-button icon="Refresh" @click="handleReset">重置</el-button>
          </el-form-item>
        </el-form>
      </el-card>

      <el-card shadow="never" class="table-card">
        <div class="table-toolbar">
          <el-button v-hasPermi="['ts:shelf:offline']" type="warning" plain icon="Bottom" :disabled="!selectedOn.length" :loading="batching" @click="handleBatchOff">
            批量下架<span v-if="selectedOn.length">（{{ selectedOn.length }}）</span>
          </el-button>
          <el-button v-hasPermi="['ts:shelf:export']" icon="Download" @click="handleExport">导出</el-button>
          <el-button link type="primary" icon="Tickets" @click="applyDlg.visible = true">我的申请记录</el-button>
          <span class="flex-1" />
          <span class="text-xs text-gray-400">共 {{ total }} 条</span>
        </div>
        <el-table ref="tableRef" v-loading="loading" :data="rows" border row-key="itemId" @selection-change="onSelection" @sort-change="onSortChange">
          <el-table-column type="selection" width="44" :selectable="(row: TsShelfItemVo) => row.shelfStatus === 'ON'" />
          <el-table-column prop="objName" label="对象" min-width="240" sortable="custom">
            <template #default="{ row }">
              <el-link type="primary" :underline="false" @click="openDetail(row.itemId)">{{ row.objName }}</el-link>
              <div class="text-xs text-gray-400">{{ row.objCode }}<span v-if="row.productVersion"> · {{ row.productVersion }}</span></div>
            </template>
          </el-table-column>
          <el-table-column prop="subjectName" label="所属主体" min-width="170" show-overflow-tooltip />
          <el-table-column prop="shelfStatus" label="状态" width="100" sortable="custom">
            <template #default="{ row }"><span :class="pillClass(row.shelfStatus)">{{ dictLabel(ts_shelf_status, row.shelfStatus) }}</span></template>
          </el-table-column>
          <el-table-column prop="shelfTime" label="上架时间" width="150" sortable="custom"><template #default="{ row }">{{ fmtTime(row.shelfTime) }}</template></el-table-column>
          <el-table-column prop="shelfUserName" label="审批人" width="100"><template #default="{ row }">{{ row.shelfUserName || '—' }}</template></el-table-column>
          <el-table-column prop="offTime" label="下架时间" width="150"><template #default="{ row }">{{ fmtTime(row.offTime) }}</template></el-table-column>
          <el-table-column prop="shelfDesc" label="上架说明" min-width="180" show-overflow-tooltip />
          <el-table-column label="操作" width="190" fixed="right">
            <template #default="{ row }">
              <el-button v-hasPermi="['ts:shelf:detail']" link type="primary" icon="View" @click="openDetail(row.itemId)">详情</el-button>
              <el-button v-if="row.shelfStatus === 'ON'" v-hasPermi="['ts:shelf:offline']" link type="warning" icon="Bottom" @click="handleOff(row)">下架</el-button>
              <el-button v-else-if="row.shelfStatus === 'AUDITING' && row.lastApplyId" link type="info" icon="Clock" @click="openApply(row.lastApplyId)">审批中</el-button>
            </template>
          </el-table-column>
        </el-table>
        <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
      </el-card>
    </template>

    <!-- ============ 需求（只读） ============ -->
    <template v-else>
      <el-alert type="info" :closable="false" show-icon class="mb-4" title="需求超市上架由需求管理模块发起（需求库 → 发布到需求超市），此处展示本空间的上架记录；审核在「上下架审批 · 数据需求」页签。" />
      <el-card shadow="never" class="query-card mb-4">
        <el-form :model="dq" inline label-width="80px" @submit.prevent="dSearch">
          <el-form-item label="关键字"><el-input v-model="dq.keyword" placeholder="需求名称 / 编号" clearable maxlength="50" style="width: 200px" @keyup.enter="dSearch" /></el-form-item>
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
          <el-table-column prop="urgency" label="紧急度" width="90" align="center"><template #default="{ row }">{{ dictLabel(ts_urgency, row.urgency) }}</template></el-table-column>
          <el-table-column prop="validUntil" label="有效期至" width="110" />
          <el-table-column prop="auditStatus" label="审核状态" width="100"><template #default="{ row }"><span :class="pillClass(row.auditStatus)">{{ dictLabel(ts_audit_status, row.auditStatus) }}</span></template></el-table-column>
          <el-table-column prop="shelfStatus" label="在架状态" width="100"><template #default="{ row }"><span :class="pillClass(row.shelfStatus)">{{ dictLabel(ts_shelf_status, row.shelfStatus) }}</span></template></el-table-column>
          <el-table-column prop="publishTime" label="发布时间" width="150"><template #default="{ row }">{{ fmtTime(row.publishTime) }}</template></el-table-column>
          <el-table-column prop="shelfDesc" label="上架说明" min-width="180" show-overflow-tooltip />
        </el-table>
        <pagination v-show="dTotal > 0" v-model:page="dPageNum" v-model:limit="dPageSize" :total="dTotal" @pagination="dLoad" />
      </el-card>
    </template>

    <!-- 我的申请记录 -->
    <el-dialog v-model="applyDlg.visible" :title="`${typeLabel}上下架申请记录`" width="1000px" destroy-on-close append-to-body @open="aLoad">
      <el-form :model="aq" inline label-width="70px" @submit.prevent="aSearch">
        <el-form-item label="关键字"><el-input v-model="aq.keyword" placeholder="对象 / 单号" clearable style="width: 180px" @keyup.enter="aSearch" /></el-form-item>
        <el-form-item label="状态">
          <el-select v-model="aq.auditStatusList" multiple collapse-tags clearable placeholder="全部" style="width: 180px">
            <el-option v-for="s in ts_audit_status" :key="s.value" :label="s.label" :value="s.value" />
          </el-select>
        </el-form-item>
        <el-form-item><el-checkbox v-model="aq.mineOnly" @change="aSearch">仅本人</el-checkbox></el-form-item>
        <el-form-item><el-button type="primary" icon="Search" :loading="aLoading" @click="aSearch">查询</el-button></el-form-item>
      </el-form>
      <el-table v-loading="aLoading" :data="aRows" border max-height="420">
        <el-table-column prop="applyNo" label="申请单号" width="170" />
        <el-table-column prop="objName" label="对象" min-width="200" show-overflow-tooltip />
        <el-table-column prop="applyType" label="类型" width="70" align="center"><template #default="{ row }">{{ dictLabel(ts_apply_type, row.applyType) }}</template></el-table-column>
        <el-table-column prop="applicantName" label="申请人" width="100" />
        <el-table-column prop="applyTime" label="申请时间" width="150"><template #default="{ row }">{{ fmtTime(row.applyTime) }}</template></el-table-column>
        <el-table-column prop="auditStatus" label="状态" width="100"><template #default="{ row }"><span :class="pillClass(row.auditStatus)">{{ row.auditStatus === 'WITHDRAWN' ? '已撤回' : dictLabel(ts_audit_status, row.auditStatus) }}</span></template></el-table-column>
        <el-table-column prop="auditRemark" label="审批意见" min-width="160" show-overflow-tooltip />
        <el-table-column label="操作" width="90" fixed="right"><template #default="{ row }"><el-button link type="primary" @click="openApply(row.applyId)">详情</el-button></template></el-table-column>
      </el-table>
      <pagination v-show="aTotal > 0" v-model:page="aPageNum" v-model:limit="aPageSize" :total="aTotal" layout="total, prev, pager, next" @pagination="aLoad" />
    </el-dialog>

    <submit-shelf-dialog v-model="submitDlg.visible" :obj-type="objType" @submitted="afterChanged" />
    <item-detail-drawer v-model="detail.visible" :item-id="detail.id" @changed="afterChanged" @open-apply="openApply" />
    <apply-detail-drawer v-model="applyDetail.visible" :apply-id="applyDetail.id" @changed="afterChanged" />
  </div>
</template>

<script setup lang="ts" name="ShelfManage">
import { listDemandShelf, listShelfApply, listShelfItem, normalizeShelfQuery, offShelfItem, SHELF_ITEM_EXPORT_URL } from '@/api/trustspace/shelf';
import type { ShelfObjType, TsDemandShelfQuery, TsDemandShelfVo, TsShelfApplyQuery, TsShelfApplyVo, TsShelfItemQuery, TsShelfItemVo } from '@/api/trustspace/shelf/types';
import { pillClass } from '@/enums/trustspace';
import { usePageList } from '@/hooks/trustspace';
import { useSpaceStore } from '@/store/modules/space';
import { fmtTime } from '@/utils/trustspace/format';
import { ElMessage, ElMessageBox } from 'element-plus';
import type { TableInstance } from 'element-plus';
import ApplyDetailDrawer from '../components/ApplyDetailDrawer.vue';
import ItemDetailDrawer from '../components/ItemDetailDrawer.vue';
import SubmitShelfDialog from '../components/SubmitShelfDialog.vue';

type Tab = ShelfObjType | 'DEMAND';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_shelf_status, ts_audit_status, ts_apply_type, ts_urgency } = toRefs<any>(proxy?.useDict('ts_shelf_status', 'ts_audit_status', 'ts_apply_type', 'ts_urgency'));
const dictLabel = (dict: DictDataOption[] | undefined, v?: string | null) => dict?.find((o) => o.value === v)?.label ?? v ?? '—';

const route = useRoute();
const spaceStore = useSpaceStore();
const space = computed(() => spaceStore.currentSpace);
const tab = ref<Tab>((route.query.tab as Tab) || 'RESOURCE');
const objType = computed<ShelfObjType>(() => (tab.value === 'PRODUCT' ? 'PRODUCT' : 'RESOURCE'));
const typeLabel = computed(() => (objType.value === 'PRODUCT' ? '产品' : '资源'));

// ---------------------------------------------------------------- 在架列表
const dateRange = ref<[string, string] | null>(null);
const tableRef = ref<TableInstance>();
const { loading, rows, total, pageNum, pageSize, query, load, search, reset, onSortChange, buildParams } = usePageList<TsShelfItemQuery, TsShelfItemVo>({
  fetcher: (q) => listShelfItem({ ...q, objType: objType.value, shelfFrom: dateRange.value?.[0], shelfTo: dateRange.value?.[1] }),
  initialQuery: () => ({ keyword: '', shelfStatusList: [] }),
  sortable: ['shelfTime', 'objName', 'shelfStatus'],
  immediate: false
});
const handleReset = () => { dateRange.value = null; return reset(); };

const stats = reactive({ ON: 0, AUDITING: 0, OFF: 0, myPending: 0 });
const refreshStats = async () => {
  const [on, au, off, mine] = await Promise.all([
    listShelfItem({ pageNum: 1, pageSize: 1, objType: objType.value, shelfStatusList: ['ON'] }),
    listShelfItem({ pageNum: 1, pageSize: 1, objType: objType.value, shelfStatusList: ['AUDITING'] }),
    listShelfItem({ pageNum: 1, pageSize: 1, objType: objType.value, shelfStatusList: ['OFF'] }),
    listShelfApply({ pageNum: 1, pageSize: 1, objType: objType.value, auditStatusList: ['PENDING'], mineOnly: true })
  ]);
  stats.ON = on.total || 0;
  stats.AUDITING = au.total || 0;
  stats.OFF = off.total || 0;
  stats.myPending = mine.total || 0;
};

const selected = ref<TsShelfItemVo[]>([]);
const onSelection = (list: TsShelfItemVo[]) => (selected.value = list);
const selectedOn = computed(() => selected.value.filter((r) => r.shelfStatus === 'ON'));
const batching = ref(false);

const afterChanged = async () => {
  if (tab.value === 'DEMAND') return dLoad();
  await Promise.all([load(), refreshStats()]);
};
const promptReason = async (title: string, msg: string) => {
  try {
    const { value } = await ElMessageBox.prompt(msg, title, {
      inputType: 'textarea', inputPlaceholder: '下架原因（可选，≤300 字）', confirmButtonText: '提交下架申请', cancelButtonText: '取消',
      inputValidator: (v: string) => !v || v.length <= 300 || '≤300 字'
    });
    return (value || '').trim();
  } catch { return null; }
};
const handleOff = async (row: TsShelfItemVo) => {
  const reason = await promptReason('发起下架', `将「${row.objName}」从本空间下架，需经审批后生效。`);
  if (reason === null) return;
  await offShelfItem(row.itemId, reason || undefined);
  ElMessage.success('下架申请已提交，等待审批');
  await afterChanged();
};
const handleBatchOff = async () => {
  const list = selectedOn.value;
  if (!list.length) return;
  const reason = await promptReason('批量下架', `将选中的 ${list.length} 个在架对象发起下架申请，需经审批后生效。`);
  if (reason === null) return;
  batching.value = true;
  try {
    let okCnt = 0;
    for (const row of list) {
      try {
        await offShelfItem(row.itemId, reason || undefined);
        okCnt++;
      } catch { /* 单条失败不中断，request.ts 已提示 */ }
    }
    ElMessage.success(`已提交 ${okCnt}/${list.length} 条下架申请`);
    tableRef.value?.clearSelection();
    await afterChanged();
  } finally {
    batching.value = false;
  }
};
const handleExport = () => {
  const params = normalizeShelfQuery({ ...buildParams(), objType: objType.value, shelfFrom: dateRange.value?.[0], shelfTo: dateRange.value?.[1] });
  proxy?.download(SHELF_ITEM_EXPORT_URL, params, `在架${typeLabel.value}_${Date.now()}.xlsx`);
};

// ---------------------------------------------------------------- 申请记录弹窗
const applyDlg = reactive({ visible: false });
const { loading: aLoading, rows: aRows, total: aTotal, pageNum: aPageNum, pageSize: aPageSize, query: aq, load: aLoad, search: aSearch } =
  usePageList<TsShelfApplyQuery, TsShelfApplyVo>({
    fetcher: (q) => listShelfApply({ ...q, objType: objType.value }),
    initialQuery: () => ({ keyword: '', auditStatusList: [], mineOnly: false }),
    immediate: false
  });

// ---------------------------------------------------------------- 需求（只读）
const { loading: dLoading, rows: dRows, total: dTotal, pageNum: dPageNum, pageSize: dPageSize, query: dq, load: dLoad, search: dSearch, reset: dReset } =
  usePageList<TsDemandShelfQuery, TsDemandShelfVo>({ fetcher: listDemandShelf, initialQuery: () => ({ keyword: '', shelfStatusList: [] }), immediate: false });

// ---------------------------------------------------------------- 弹窗 / 抽屉
const submitDlg = reactive({ visible: false });
const detail = reactive<{ visible: boolean; id?: number | string }>({ visible: false });
const openDetail = (id: number | string) => { detail.id = id; detail.visible = true; };
const applyDetail = reactive<{ visible: boolean; id?: number | string }>({ visible: false });
const openApply = (id: number | string) => { applyDetail.id = id; applyDetail.visible = true; };

const onTabChange = () => { selected.value = []; return tab.value === 'DEMAND' ? dSearch() : Promise.all([search(), refreshStats()]); };
watch(() => spaceStore.currentSpaceId, () => onTabChange());
onMounted(async () => {
  await onTabChange();
  if (route.query.itemId) openDetail(String(route.query.itemId));
  if (route.query.action === 'create' && tab.value !== 'DEMAND') submitDlg.visible = true;
});
</script>
