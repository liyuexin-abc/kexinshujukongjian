<!--
  标题：      spaceAdmin/shelf/manage/index.vue
  功能：      P07 上架管理：资源 / 产品 / 需求 三页签；在架列表（状态筛选 / 关键字 / 排序）；「发起上架」候选检索弹窗（批量）；在架详情抽屉；
              发起下架（单条 / 批量）；导出上架清单；「我的申请」快捷查看本人上下架申请。卖方 / 服务商仅见本主体对象（后端数据权限）。
  说明：      数据来源 /trustspace/shelf/item/*、/trustspace/shelf/candidate/*、/trustspace/shelf/apply/*；需求页签为需求超市在架需求只读（上架需求由 W4 需求域发起）。
  当前版本：   2.0
  创建信息：   AI研发（W1） 2026-12-12
-->
<template>
  <div class="list-page p-4">
    <div class="page-head">
      <div>
        <div class="page-head__title">上架管理</div>
        <div class="page-head__desc">维护本空间在架的数据资源 / 数据产品：从一期已上架对象中检索并发起上架，查看在架详情，发起下架；申请提交后进入「上下架审批」。</div>
      </div>
      <div class="flex gap-2">
        <el-button v-if="tab !== 'DEMAND'" v-hasPermi="['ts:shelf:export']" icon="Download" @click="handleExport">导出上架清单</el-button>
        <el-button v-if="tab !== 'DEMAND'" v-hasPermi="['ts:shelf:add', 'ts:shelf:batchAdd']" type="primary" icon="Plus" @click="picker.visible = true">发起上架</el-button>
      </div>
    </div>

    <el-tabs v-model="tab" class="mb-2" @tab-change="onTabChange">
      <el-tab-pane label="数据资源" name="RESOURCE" />
      <el-tab-pane label="数据产品" name="PRODUCT" />
      <el-tab-pane label="数据需求" name="DEMAND" />
    </el-tabs>

    <!-- ============ 资源 / 产品 ============ -->
    <template v-if="tab !== 'DEMAND'">
      <div class="stat-row mb-4">
        <div v-for="s in stats" :key="s.key" class="stat-card" :class="{ active: query.shelfStatusList?.length === 1 && query.shelfStatusList[0] === s.key }" @click="quickStatus(s.key)">
          <div class="stat-card__label">{{ s.label }}</div>
          <div class="stat-card__value">{{ s.value }}</div>
        </div>
        <div class="stat-card" :class="{ active: !query.shelfStatusList?.length }" @click="quickStatus('')">
          <div class="stat-card__label">全部</div>
          <div class="stat-card__value">{{ stats.reduce((a, s) => a + s.value, 0) }}</div>
        </div>
      </div>

      <el-card shadow="never" class="query-card mb-4">
        <el-form :model="query" inline label-width="80px" @submit.prevent="search">
          <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="对象名称 / 编码" clearable maxlength="50" style="width: 200px" @keyup.enter="search" /></el-form-item>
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
          <el-button v-hasPermi="['ts:shelf:offline']" type="danger" plain icon="Bottom" :disabled="!selectedOn.length" :loading="batching" @click="handleBatchOff">
            批量下架<span v-if="selectedOn.length">（{{ selectedOn.length }}）</span>
          </el-button>
          <el-button icon="Tickets" @click="openMyApplies">我的申请</el-button>
          <span class="flex-1" />
          <b>共 {{ total }} 条</b>
        </div>
        <el-table ref="tableRef" v-loading="loading" :data="rows" border row-key="itemId" @selection-change="onSelection" @sort-change="onSortChange">
          <el-table-column type="selection" width="44" :selectable="(row: TsShelfItemVo) => row.shelfStatus === 'ON'" />
          <el-table-column prop="objName" label="对象名称" min-width="220" sortable="custom" show-overflow-tooltip>
            <template #default="{ row }">
              <el-link type="primary" :underline="false" @click="openDetail(row.itemId)">{{ row.objName }}</el-link>
              <div class="text-xs text-gray-400">{{ row.objCode }}</div>
            </template>
          </el-table-column>
          <el-table-column prop="subjectName" label="所属主体" min-width="160" show-overflow-tooltip />
          <el-table-column prop="productVersion" label="版本" width="80"><template #default="{ row }">{{ row.productVersion || '—' }}</template></el-table-column>
          <el-table-column prop="shelfStatus" label="在架状态" width="100" sortable="custom">
            <template #default="{ row }"><span :class="pillClass(row.shelfStatus)">{{ dictLabel(ts_shelf_status, row.shelfStatus) }}</span></template>
          </el-table-column>
          <el-table-column prop="shelfUserName" label="上架人" width="100"><template #default="{ row }">{{ row.shelfUserName || '—' }}</template></el-table-column>
          <el-table-column prop="shelfTime" label="上架时间" width="150" sortable="custom"><template #default="{ row }">{{ fmtTime(row.shelfTime) }}</template></el-table-column>
          <el-table-column prop="offTime" label="下架时间" width="150"><template #default="{ row }">{{ fmtTime(row.offTime) }}</template></el-table-column>
          <el-table-column label="操作" width="170" fixed="right">
            <template #default="{ row }">
              <el-button v-hasPermi="['ts:shelf:detail']" link type="primary" @click="openDetail(row.itemId)">详情</el-button>
              <el-button v-if="row.shelfStatus === 'ON'" v-hasPermi="['ts:shelf:offline']" link type="danger" @click="handleOff(row)">下架</el-button>
              <el-button v-else-if="row.shelfStatus === 'AUDITING' && row.lastApplyId" link type="warning" @click="openApply(row.lastApplyId)">审批中</el-button>
              <el-button v-else-if="row.shelfStatus === 'OFF'" v-hasPermi="['ts:shelf:add']" link type="success" @click="handleReOn(row)">重新上架</el-button>
            </template>
          </el-table-column>
        </el-table>
        <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
      </el-card>
    </template>

    <!-- ============ 需求（需求超市在架需求，只读） ============ -->
    <template v-else>
      <el-alert type="info" :closable="false" class="mb-3" title="需求超市上架由需求域「需求库」发起（上架数据需求），此处展示本空间在架 / 审核中的需求；审核在「上下架审批 · 数据需求」页签完成。" />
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
        <div class="table-toolbar"><span class="flex-1" /><b>共 {{ dTotal }} 条</b></div>
        <el-table v-loading="dLoading" :data="dRows" border row-key="shelfId">
          <el-table-column prop="demandNo" label="需求编号" width="170" />
          <el-table-column prop="demandName" label="需求名称" min-width="220" show-overflow-tooltip><template #default="{ row }">{{ row.demandName || `需求 #${row.demandId}` }}</template></el-table-column>
          <el-table-column prop="proposerName" label="提出方" min-width="140" show-overflow-tooltip />
          <el-table-column prop="urgency" label="紧急度" width="90"><template #default="{ row }">{{ dictLabel(ts_urgency, row.urgency) }}</template></el-table-column>
          <el-table-column prop="validUntil" label="有效期至" width="110" />
          <el-table-column prop="shelfStatus" label="在架状态" width="100"><template #default="{ row }"><span :class="pillClass(row.shelfStatus)">{{ dictLabel(ts_shelf_status, row.shelfStatus) }}</span></template></el-table-column>
          <el-table-column prop="publishTime" label="发布时间" width="150"><template #default="{ row }">{{ fmtTime(row.publishTime) }}</template></el-table-column>
        </el-table>
        <pagination v-show="dTotal > 0" v-model:page="dPageNum" v-model:limit="dPageSize" :total="dTotal" @pagination="dLoad" />
      </el-card>
    </template>

    <!-- 我的申请 -->
    <el-drawer v-model="mine.visible" title="我的上下架申请" size="720px" destroy-on-close>
      <el-table v-loading="mine.loading" :data="mine.rows" border>
        <el-table-column prop="applyNo" label="申请编号" width="170" />
        <el-table-column prop="objName" label="对象" min-width="180" show-overflow-tooltip />
        <el-table-column prop="applyType" label="类型" width="70"><template #default="{ row }">{{ dictLabel(ts_apply_type, row.applyType) }}</template></el-table-column>
        <el-table-column prop="auditStatus" label="状态" width="90"><template #default="{ row }"><span :class="pillClass(row.auditStatus)">{{ row.auditStatus === 'WITHDRAWN' ? '已撤回' : dictLabel(ts_audit_status, row.auditStatus) }}</span></template></el-table-column>
        <el-table-column prop="applyTime" label="申请时间" width="140"><template #default="{ row }">{{ fmtTime(row.applyTime) }}</template></el-table-column>
        <el-table-column label="操作" width="70"><template #default="{ row }"><el-button link type="primary" @click="openApply(row.applyId)">详情</el-button></template></el-table-column>
      </el-table>
    </el-drawer>

    <candidate-picker-dialog v-model="picker.visible" :obj-type="tab === 'DEMAND' ? 'RESOURCE' : tab" @submitted="afterChange" />
    <item-detail-drawer v-model="detail.visible" :item-id="detail.id" @changed="afterChange" />
    <apply-detail-drawer v-model="applyDetail.visible" :apply-id="applyDetail.id" @changed="afterChange" />
  </div>
</template>

<script setup lang="ts" name="ShelfManage">
import { listDemandShelf, listShelfApply, listShelfItem, offShelfItem, SHELF_ITEM_EXPORT_URL, submitShelfApply } from '@/api/trustspace/shelf';
import type { TsDemandShelfQuery, TsDemandShelfVo, TsShelfApplyVo, TsShelfItemQuery, TsShelfItemVo } from '@/api/trustspace/shelf/types';
import { pillClass } from '@/enums/trustspace';
import { usePageList } from '@/hooks/trustspace';
import { useSpaceStore } from '@/store/modules/space';
import { fmtTime } from '@/utils/trustspace/format';
import { ElMessage, ElMessageBox } from 'element-plus';
import type { TableInstance } from 'element-plus';
import ApplyDetailDrawer from '../components/ApplyDetailDrawer.vue';
import CandidatePickerDialog from '../components/CandidatePickerDialog.vue';
import ItemDetailDrawer from '../components/ItemDetailDrawer.vue';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_shelf_status, ts_apply_type, ts_audit_status, ts_urgency } = toRefs<any>(proxy?.useDict('ts_shelf_status', 'ts_apply_type', 'ts_audit_status', 'ts_urgency'));
const dictLabel = (dict: DictDataOption[] | undefined, v?: string | null) => dict?.find((o) => o.value === v)?.label ?? v ?? '—';
const route = useRoute();
const spaceStore = useSpaceStore();

type Tab = 'RESOURCE' | 'PRODUCT' | 'DEMAND';
const tab = ref<Tab>('RESOURCE');
const tableRef = ref<TableInstance>();
const dateRange = ref<[string, string] | null>(null);

// ---------------------------------------------------------------- 在架列表
const { loading, rows, total, pageNum, pageSize, query, load, search, reset, onSortChange, buildParams } = usePageList<TsShelfItemQuery, TsShelfItemVo>({
  fetcher: (q) => listShelfItem({ ...q, objType: tab.value === 'DEMAND' ? 'RESOURCE' : tab.value, shelfFrom: dateRange.value?.[0], shelfTo: dateRange.value?.[1] }),
  initialQuery: () => ({ keyword: '', shelfStatusList: [] }),
  sortable: ['shelfTime', 'objName', 'shelfStatus'],
  immediate: false
});
const handleReset = () => { dateRange.value = null; return reset(); };
const quickStatus = (s: string) => { query.shelfStatusList = s ? [s as 'ON'] : []; search(); };

const stats = ref<{ key: 'ON' | 'AUDITING' | 'OFF'; label: string; value: number }[]>([
  { key: 'ON', label: '在架', value: 0 }, { key: 'AUDITING', label: '审批中', value: 0 }, { key: 'OFF', label: '已下架', value: 0 }
]);
const refreshStats = async () => {
  if (tab.value === 'DEMAND') return;
  const objType = tab.value;
  const res = await Promise.all(stats.value.map((s) => listShelfItem({ pageNum: 1, pageSize: 1, objType, shelfStatusList: [s.key] })));
  res.forEach((r, i) => (stats.value[i].value = r.total || 0));
};

const selected = ref<TsShelfItemVo[]>([]);
const onSelection = (list: TsShelfItemVo[]) => { selected.value = list; };
const selectedOn = computed(() => selected.value.filter((r) => r.shelfStatus === 'ON'));
const batching = ref(false);

const promptReason = (title: string) =>
  ElMessageBox.prompt('请填写下架原因（可选，≤300 字）', title, {
    inputType: 'textarea', confirmButtonText: '提交下架申请', cancelButtonText: '取消', type: 'warning',
    inputValidator: (v: string) => (!v || v.length <= 300 ? true : '下架原因 ≤300 字')
  });
const handleOff = async (row: TsShelfItemVo) => {
  let reason = '';
  try { reason = ((await promptReason(`发起下架「${row.objName}」`)) as { value: string }).value || ''; } catch { return; }
  await offShelfItem(row.itemId, reason.trim() || undefined);
  ElMessage.success('下架申请已提交，待审批通过后生效');
  afterChange();
};
const handleBatchOff = async () => {
  const list = selectedOn.value;
  if (!list.length) return;
  let reason = '';
  try { reason = ((await promptReason(`批量下架 ${list.length} 个对象`)) as { value: string }).value || ''; } catch { return; }
  batching.value = true;
  try {
    // 逐条提交（后端无批量下架端点），单条失败不中断；结束后汇总成功 / 失败及原因
    const failed: { name: string; msg: string }[] = [];
    let okCnt = 0;
    for (const row of list) {
      try {
        await offShelfItem(row.itemId, reason.trim() || '批量下架');
        okCnt++;
      } catch (e: any) {
        failed.push({ name: row.objName, msg: (e && e.message) || (typeof e === 'string' ? e : '提交失败') });
      }
    }
    tableRef.value?.clearSelection();
    if (!failed.length) {
      ElMessage.success(`已提交 ${okCnt} 条下架申请`);
    } else {
      const lines = failed.map((f) => `<li><b>${f.name}</b>：${f.msg}</li>`).join('');
      await ElMessageBox.alert(
        `<div>成功 <b style="color:var(--el-color-success)">${okCnt}</b> 条，失败 <b style="color:var(--el-color-danger)">${failed.length}</b> 条：</div><ul style="margin:8px 0 0 18px;line-height:1.8">${lines}</ul>`,
        '批量下架结果', { dangerouslyUseHTMLString: true, confirmButtonText: '知道了', type: failed.length === list.length ? 'error' : 'warning' }
      ).catch(() => undefined);
    }
    await afterChange();
  } finally {
    batching.value = false;
  }
};
const handleReOn = async (row: TsShelfItemVo) => {
  let desc = '';
  try {
    desc = ((await ElMessageBox.prompt('请填写上架说明（可选，≤300 字）', `重新上架「${row.objName}」`, {
      inputType: 'textarea', confirmButtonText: '提交上架申请', cancelButtonText: '取消',
      inputValidator: (v: string) => (!v || v.length <= 300 ? true : '上架说明 ≤300 字')
    })) as { value: string }).value || '';
  } catch { return; }
  await submitShelfApply({ objType: row.objType, objIds: [row.objId], applyType: 'ON', shelfDesc: desc.trim() || undefined });
  ElMessage.success('上架申请已提交');
  afterChange();
};
const handleExport = () => {
  proxy?.download(SHELF_ITEM_EXPORT_URL, { ...buildParams(), objType: tab.value }, `上架清单_${tab.value}_${Date.now()}.xlsx`);
};

// ---------------------------------------------------------------- 需求（只读）
const { loading: dLoading, rows: dRows, total: dTotal, pageNum: dPageNum, pageSize: dPageSize, query: dq, load: dLoad, search: dSearch, reset: dReset } =
  usePageList<TsDemandShelfQuery, TsDemandShelfVo>({ fetcher: listDemandShelf, initialQuery: () => ({ keyword: '', shelfStatusList: [] }), immediate: false });

// ---------------------------------------------------------------- 我的申请 / 弹窗 / 抽屉
const mine = reactive<{ visible: boolean; loading: boolean; rows: TsShelfApplyVo[] }>({ visible: false, loading: false, rows: [] });
const openMyApplies = async () => {
  mine.visible = true;
  mine.loading = true;
  try {
    mine.rows = (await listShelfApply({ pageNum: 1, pageSize: 50, objType: tab.value === 'DEMAND' ? undefined : tab.value, mineOnly: true })).rows || [];
  } finally {
    mine.loading = false;
  }
};
const picker = reactive({ visible: false });
const detail = reactive<{ visible: boolean; id?: number | string }>({ visible: false });
const applyDetail = reactive<{ visible: boolean; id?: number | string }>({ visible: false });
const openDetail = (id: number | string) => { detail.id = id; detail.visible = true; };
const openApply = (id: number | string) => { applyDetail.id = id; applyDetail.visible = true; };

const onTabChange = () => (tab.value === 'DEMAND' ? dSearch() : Promise.all([search(), refreshStats()]));
const afterChange = async () => { await onTabChange(); };

watch(() => spaceStore.currentSpaceId, () => onTabChange());

onMounted(async () => {
  if (route.query.objType === 'PRODUCT' || route.query.objType === 'DEMAND') tab.value = route.query.objType;
  await onTabChange();
  if (route.query.itemId) openDetail(String(route.query.itemId));
  if (route.query.action === 'create' && tab.value !== 'DEMAND') picker.visible = true;
});
</script>

<style lang="scss" scoped>
.stat-row { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; }
.stat-card { cursor: pointer; transition: box-shadow 0.2s; &.active { box-shadow: 0 0 0 2px var(--el-color-primary) inset; } }
</style>
