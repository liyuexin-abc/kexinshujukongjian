<!--
  标题：      ecoAdmin/demand/market/index.vue
  功能：      P03 需求超市（生态管理端 · 需求域）
  说明：      三页签：待认领（按本部门 owner_dept_id，管理员全量）/ 已认领 / 我认领的；卡片网格 + 认领 / 释放（原因必填）；
              认领成功后跳转需求库详情（/eco-admin/demand/library?demandId=）。数据来源 GET /trustspace/demand/market/list?tab=。
              复用需求库详情抽屉（library/detail.vue）查看详情。
  当前版本：   2.0
  创建信息：   AI研发（W4） 2026-12-12
-->
<template>
  <div class="list-page p-4">
    <div class="page-head">
      <div>
        <div class="page-head__title">需求超市</div>
        <div class="page-head__desc">门户发布 / 业务员录入的需求按归属部门进入待认领队列；认领后由您负责跟进、匹配资源并转为线索。认领后他人不可再认领，可释放回队列。</div>
      </div>
    </div>

    <el-card shadow="never" class="query-card mb-4">
      <el-tabs v-model="tab" class="market-tabs" @tab-change="onTabChange">
        <el-tab-pane v-for="t in TABS" :key="t.key" :name="t.key">
          <template #label>{{ t.label }} <el-badge v-if="counts[t.key] != null" :value="counts[t.key]" :max="99" type="primary" class="ml-1" /></template>
        </el-tab-pane>
      </el-tabs>
      <el-form :model="query" inline label-width="70px" class="mt-2" @submit.prevent="search">
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="需求名称 / 编号 / 提出方 / 标签" clearable style="width: 220px" @keyup.enter="search" /></el-form-item>
        <el-form-item label="行业">
          <el-select v-model="query.industryCodes" multiple collapse-tags clearable placeholder="全部" style="width: 180px">
            <el-option v-for="i in INDUSTRIES" :key="i.code" :label="i.name" :value="i.code" />
          </el-select>
        </el-form-item>
        <el-form-item label="类型">
          <el-select v-model="query.demandTypes" multiple collapse-tags clearable placeholder="全部" style="width: 160px">
            <el-option v-for="d in ts_demand_type" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="紧急度">
          <el-select v-model="query.urgencyList" multiple collapse-tags clearable placeholder="全部" style="width: 140px">
            <el-option v-for="d in ts_urgency" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" :loading="loading" @click="search">查询</el-button>
          <el-button icon="Refresh" @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card shadow="never" class="table-card">
      <div class="table-toolbar">
        <b>{{ currentTab.label }}</b>
        <span class="ml-2 text-xs text-gray-400">共 {{ total }} 条 · {{ currentTab.hint }}</span>
        <span class="flex-1" />
        <el-radio-group v-model="view" size="small">
          <el-radio-button value="card">卡片</el-radio-button>
          <el-radio-button value="table">表格</el-radio-button>
        </el-radio-group>
      </div>

      <div v-loading="loading">
        <div v-if="!rows.length && !loading" class="empty-tip">{{ currentTab.empty }}</div>

        <!-- 卡片 -->
        <div v-else-if="view === 'card'" class="card-grid">
          <div v-for="row in rows" :key="row.demandId" class="obj-card" @click="openDetail(row)">
            <div class="obj-card__title">
              <span class="dotc" :style="{ background: industryOf(row.industryCode)?.color }" />
              <span class="flex-1 truncate">{{ row.demandName }}</span>
              <dict-tag :options="ts_urgency" :value="row.urgency" />
            </div>
            <div class="obj-card__desc">{{ row.description }}</div>
            <div class="obj-card__meta">
              <span>{{ row.demandNo }}</span>
              <span>{{ row.industryName }} · {{ dictLabel(ts_demand_type, row.demandType) }}</span>
              <span>{{ row.proposerName }}</span>
              <span v-if="row.budgetMax">预算 {{ fmtAmount(row.budgetMin) }} ~ {{ fmtAmount(row.budgetMax) }}</span>
              <span v-if="row.expectedDate">期望 {{ row.expectedDate }}</span>
            </div>
            <div v-if="row.tags" class="flex flex-wrap gap-1">
              <el-tag v-for="t in splitTags(row.tags)" :key="t" size="small" type="info" effect="plain">{{ t }}</el-tag>
            </div>
            <div v-if="isRejected(row)" class="shelf-reject" :title="row.shelfAuditRemark">
              <el-icon><WarningFilled /></el-icon> 需求超市发布被驳回：{{ row.shelfAuditRemark || '—' }}
            </div>
            <div v-else-if="row.shelfStatus === 'ON'" class="shelf-on"><el-icon><CircleCheckFilled /></el-icon> 已在需求超市上架</div>
            <div v-else-if="row.shelfStatus === 'AUDITING'" class="shelf-auditing"><el-icon><Clock /></el-icon> 发布审核中</div>
            <div class="obj-card__foot">
              <span>
                <dict-tag :options="ts_demand_source" :value="row.demandSource" />
                <span class="ml-2">{{ row.ownerDeptName || '—' }}</span>
                <span v-if="row.claimUserName" class="ml-2">认领：{{ row.claimUserName }}</span>
                <span v-if="row.claimTime" class="ml-1 text-gray-400">{{ fmtTime(row.claimTime, '{m}-{d} {h}:{i}') }}</span>
              </span>
              <span @click.stop>
                <el-button v-if="row.canClaim" v-hasPermi="['ts:demandMarket:claim']" type="success" size="small" @click="doClaim(row)">认领</el-button>
                <el-button v-if="row.canRelease" v-hasPermi="['ts:demandMarket:release']" type="warning" size="small" plain @click="doRelease(row)">释放</el-button>
                <el-button v-if="row.canFollow" type="primary" size="small" link @click="goLibrary(row)">去跟进</el-button>
                <el-button v-if="isRejected(row) && row.canPublish" v-hasPermi="['ts:demand:publish']" type="danger" size="small" plain @click="doRepublish(row)">重新发布</el-button>
              </span>
            </div>
          </div>
        </div>

        <!-- 表格 -->
        <el-table v-else :data="rows" border>
          <el-table-column prop="demandNo" label="需求编号" width="170" />
          <el-table-column label="需求名称" min-width="220">
            <template #default="{ row }">
              <div class="flex items-center gap-2"><span class="dotc" :style="{ background: industryOf(row.industryCode)?.color }" /><b class="link" @click="openDetail(row)">{{ row.demandName }}</b></div>
            </template>
          </el-table-column>
          <el-table-column prop="proposerName" label="提出方" min-width="150" show-overflow-tooltip />
          <el-table-column prop="industryName" label="行业" width="90" />
          <el-table-column label="类型" width="100"><template #default="{ row }">{{ dictLabel(ts_demand_type, row.demandType) }}</template></el-table-column>
          <el-table-column label="紧急度" width="90"><template #default="{ row }"><dict-tag :options="ts_urgency" :value="row.urgency" /></template></el-table-column>
          <el-table-column label="来源" width="100"><template #default="{ row }"><dict-tag :options="ts_demand_source" :value="row.demandSource" /></template></el-table-column>
          <el-table-column prop="ownerDeptName" label="归属部门" width="120" />
          <el-table-column label="认领人" width="150">
            <template #default="{ row }">
              <span v-if="row.claimUserName">{{ row.claimUserName }} <span class="text-xs text-gray-400">{{ fmtTime(row.claimTime, '{m}-{d}') }}</span></span>
              <span v-else class="text-gray-400">—</span>
            </template>
          </el-table-column>
          <el-table-column label="状态" width="100"><template #default="{ row }"><span :class="pillClass(row.demandStatus)">{{ dictLabel(ts_demand_status, row.demandStatus) }}</span></template></el-table-column>
          <el-table-column label="超市上架" width="130">
            <template #default="{ row }">
              <el-tooltip v-if="isRejected(row)" :content="`驳回原因：${row.shelfAuditRemark || '—'}`" placement="top">
                <el-tag type="danger" size="small">已驳回</el-tag>
              </el-tooltip>
              <el-tag v-else-if="row.shelfStatus === 'ON'" type="success" size="small">已上架</el-tag>
              <el-tag v-else-if="row.shelfStatus === 'AUDITING'" type="warning" size="small">审核中</el-tag>
              <span v-else class="text-gray-400">—</span>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="260" fixed="right">
            <template #default="{ row }">
              <el-button type="primary" link @click="openDetail(row)">详情</el-button>
              <el-button v-if="row.canClaim" v-hasPermi="['ts:demandMarket:claim']" type="success" link @click="doClaim(row)">认领</el-button>
              <el-button v-if="row.canRelease" v-hasPermi="['ts:demandMarket:release']" type="warning" link @click="doRelease(row)">释放</el-button>
              <el-button v-if="row.canFollow" type="primary" link @click="goLibrary(row)">去跟进</el-button>
              <el-button v-if="isRejected(row) && row.canPublish" v-hasPermi="['ts:demand:publish']" type="danger" link @click="doRepublish(row)">重新发布</el-button>
            </template>
          </el-table-column>
        </el-table>
      </div>
      <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
    </el-card>

    <demand-detail-drawer v-model="detail.visible" :demand-id="detail.id" @changed="refreshAll" />
  </div>
</template>

<script setup lang="ts" name="DemandMarket">
import { CircleCheckFilled, Clock, WarningFilled } from '@element-plus/icons-vue';
import { claimDemand, listMarketDemand, publishDemand, releaseDemand } from '@/api/trustspace/demand';
import type { MarketTab, TsDemandQuery, TsDemandVo } from '@/api/trustspace/demand/types';
import { INDUSTRIES, industryOf, pillClass } from '@/enums/trustspace';
import { useConfirmAction, usePageList } from '@/hooks/trustspace';
import { fmtAmount, fmtTime } from '@/utils/trustspace/format';
import DemandDetailDrawer from '../library/detail.vue';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_demand_status, ts_demand_type, ts_demand_source, ts_urgency } = toRefs<any>(proxy?.useDict('ts_demand_status', 'ts_demand_type', 'ts_demand_source', 'ts_urgency'));
const dictLabel = (dict: any[], v?: string) => dict?.find((d) => d.value === v)?.label ?? v ?? '—';
const splitTags = (t?: string) => (t || '').split(/[,，;；\s]+/).filter(Boolean).slice(0, 4);
const router = useRouter();
const route = useRoute();

const TABS: { key: MarketTab; label: string; hint: string; empty: string }[] = [
  { key: 'UNCLAIMED', label: '待认领', hint: '按本部门归属分发（管理员可见全部）', empty: '本部门暂无待认领需求' },
  { key: 'CLAIMED', label: '已认领', hint: '本部门已认领、跟进中', empty: '暂无已认领需求' },
  { key: 'MINE', label: '我认领的', hint: '由我负责跟进（含已关闭）', empty: '您还没有认领需求，去「待认领」看看' }
];
const tab = ref<MarketTab>((route.query.tab as MarketTab) || 'UNCLAIMED');
const currentTab = computed(() => TABS.find((t) => t.key === tab.value) || TABS[0]);
const view = ref<'card' | 'table'>('card');

const { loading, rows, total, pageNum, pageSize, query, load: rawLoad, search: rawSearch, reset: rawReset } = usePageList<TsDemandQuery, TsDemandVo>({
  fetcher: listMarketDemand,
  initialQuery: () => ({ keyword: '', industryCodes: [], demandTypes: [], urgencyList: [], tab: tab.value }),
  pageSize: 12,
  immediate: false
});
const sync = () => { query.tab = tab.value; };
const load = () => { sync(); return rawLoad(); };
const search = () => { sync(); return rawSearch(); };
const reset = () => { sync(); return rawReset().then(() => { query.tab = tab.value; }); };
const onTabChange = () => { search(); loadCounts(); };

// 页签角标：各页签 total（轻量，pageSize=1）
const counts = reactive<Partial<Record<MarketTab, number>>>({});
const loadCounts = async () => {
  await Promise.all(TABS.map(async (t) => {
    try { counts[t.key] = (await listMarketDemand({ tab: t.key, pageNum: 1, pageSize: 1 })).total ?? 0; } catch { counts[t.key] = undefined; }
  }));
};
const refreshAll = () => { load(); loadCounts(); };

const detail = reactive<{ visible: boolean; id?: number | string }>({ visible: false });
const openDetail = (row: TsDemandVo) => { detail.id = row.demandId; detail.visible = true; };
const goLibrary = (row: TsDemandVo) => router.push({ path: '/eco-admin/demand/library', query: { demandId: String(row.demandId) } });

const { run } = useConfirmAction();
const doClaim = (row: TsDemandVo) =>
  run({ message: `确认认领「${row.demandName}」？认领后由您负责跟进，其他人不可再认领。`, successText: '已认领，进入跟进' }, () => claimDemand({ demandId: row.demandId }), () => { goLibrary(row); });
const doRelease = async (row: TsDemandVo) => {
  let reason: string;
  try {
    const r = await ElMessageBox.prompt('释放后需求回到待认领队列，请填写原因', '释放认领', {
      inputType: 'textarea', inputPlaceholder: '必填', inputValidator: (v) => (!!v && !!v.trim()) || '请填写释放原因', confirmButtonText: '确定', cancelButtonText: '取消'
    });
    reason = r.value.trim();
  } catch {
    return;
  }
  await releaseDemand({ demandId: row.demandId, reason });
  ElMessage.success('已释放');
  refreshAll();
};

/** W1 P06 驳回：shelfAuditStatus=REJECTED 且 shelfStatus=OFF；复用同一 shelf 记录重新提交审核（后端 publish 会清空审核字段） */
const isRejected = (row: TsDemandVo) => row.shelfAuditStatus === 'REJECTED' && row.shelfStatus === 'OFF';
const doRepublish = (row: TsDemandVo) =>
  run(
    { message: `上次发布被驳回：「${row.shelfAuditRemark || '—'}」。确认按原内容重新提交需求超市审核？如需修改说明请到需求库详情操作。`, successText: '已重新提交审核' },
    () => publishDemand({ demandId: row.demandId }),
    refreshAll
  );

onMounted(async () => {
  await Promise.all([load(), loadCounts()]);
  if (route.query.demandId) { detail.id = String(route.query.demandId); detail.visible = true; }
});
</script>

<style lang="scss" scoped>
.market-tabs :deep(.el-tabs__header) { margin-bottom: 0; }
.shelf-reject, .shelf-on, .shelf-auditing { display: flex; align-items: center; gap: 4px; font-size: 12px; padding: 4px 8px; border-radius: 4px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.shelf-reject { color: var(--el-color-danger); background: var(--el-color-danger-light-9); }
.shelf-on { color: var(--el-color-success); background: var(--el-color-success-light-9); }
.shelf-auditing { color: var(--el-color-warning); background: var(--el-color-warning-light-9); }
.truncate { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
</style>
