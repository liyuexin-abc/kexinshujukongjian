<!--
  标题：      ecoAdmin/demand/customer/index.vue
  功能：      P05 客户需求画像（生态管理端 · 需求管理，菜单 3104）
  说明：      列表（标签字典 ts_profile_tag、活跃度、行业、需求数 / 成交数区间筛选、排序白名单）+ 详情抽屉（画像指标、
              联系人脱敏 + 「查看完整」调 withContacts=true 并提示已留痕、关联需求 / 商机 / 跟进）+ 「立即刷新」（ts:customerProfile:refresh）。
              结构复用黄金样板 page-head / stat-card / query-card / table-card（usePageList + pillClass + useConfirmAction）。
  当前版本：   2.0
  创建信息：   AI研发(W7) 2026-12-12
-->
<template>
  <div class="list-page p-4 customer-page">
    <div class="page-head">
      <div>
        <div class="page-head__title">客户需求画像</div>
        <div class="page-head__desc">以客户名称归并需求库 × 商机 × 跟进记录（近 90 天），自动打标 高潜 / 稳定 / 流失预警；每日 01:10 自动刷新，可手动立即刷新。</div>
      </div>
      <el-button v-hasPermi="['ts:customerProfile:refresh']" type="primary" icon="Refresh" :loading="refreshing" @click="handleRefresh">立即刷新</el-button>
    </div>

    <!-- 指标卡 -->
    <el-row :gutter="16" class="mb-4">
      <el-col v-for="s in stats" :key="s.key" :span="6">
        <div class="stat-card" :class="{ 'stat-card--active': query.profileTags?.length === 1 && query.profileTags[0] === s.key }" style="cursor: pointer" @click="quickTag(s.key)">
          <div class="stat-card__label">{{ s.label }}</div>
          <div class="stat-card__value">{{ s.value }}<span class="stat-card__unit">家</span></div>
          <div class="stat-card__hint">{{ s.hint }}</div>
        </div>
      </el-col>
    </el-row>

    <!-- 筛选 -->
    <el-card shadow="never" class="query-card mb-4">
      <el-form inline label-width="70px" @submit.prevent="search">
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="客户名称" clearable style="width: 200px" @keyup.enter="search" /></el-form-item>
        <el-form-item label="画像标签">
          <el-select v-model="query.profileTags" multiple collapse-tags clearable placeholder="全部" style="width: 180px">
            <el-option v-for="d in ts_profile_tag" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="活跃度">
          <el-select v-model="query.activityLevels" multiple collapse-tags clearable placeholder="全部" style="width: 160px">
            <el-option v-for="(l, k) in ACTIVITY" :key="k" :label="l" :value="k" />
          </el-select>
        </el-form-item>
        <el-form-item label="行业">
          <el-select v-model="query.industryCodes" multiple collapse-tags clearable placeholder="全部行业" style="width: 180px">
            <el-option v-for="i in INDUSTRIES" :key="i.code" :label="i.name" :value="i.code" />
          </el-select>
        </el-form-item>
        <el-form-item label="需求数 ≥"><el-input-number v-model="query.minDemandCount" :min="0" :max="999" controls-position="right" style="width: 110px" /></el-form-item>
        <el-form-item label="成交数 ≥"><el-input-number v-model="query.minDealCount" :min="0" :max="999" controls-position="right" style="width: 110px" /></el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" @click="search">查询</el-button>
          <el-button icon="Refresh" @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 列表 -->
    <el-card shadow="never" class="table-card">
      <div class="table-toolbar">
        <span class="text-sm" style="color: #8c8c8c">共 {{ total }} 位客户 · 数据来源：需求库 × 商机 × 跟进记录 · 最近刷新 {{ lastRefresh || '—' }}</span>
      </div>
      <el-table v-loading="loading" :data="rows" border @sort-change="onSortChange">
        <el-table-column label="客户" min-width="220" fixed="left">
          <template #default="{ row }">
            <div class="flex items-center gap-2">
              <span class="avat" :style="{ background: industryOf(row.industryCode)?.color || '#909399' }">{{ (row.customerName || '?')[0] }}</span>
              <div>
                <b class="link" @click="openDetail(row)">{{ row.customerName }}</b>
                <div class="text-xs" style="color: #8c8c8c">{{ row.industryName || industryOf(row.industryCode)?.name || '-' }}{{ row.companyScale ? ' · ' + row.companyScale : '' }}</div>
              </div>
            </div>
          </template>
        </el-table-column>
        <el-table-column label="画像标签" width="110">
          <template #default="{ row }"><span :class="pillClass(TAG_PILL[row.profileTag || ''])">{{ dictLabel(ts_profile_tag.value, row.profileTag) }}</span></template>
        </el-table-column>
        <el-table-column label="活跃度" width="90">
          <template #default="{ row }"><span class="flex items-center gap-1"><span class="dotc" :style="{ background: ACT_COLOR[row.activityLevel || ''] || '#c0c4cc' }" />{{ ACTIVITY[row.activityLevel || ''] || '-' }}</span></template>
        </el-table-column>
        <el-table-column prop="demandCount" label="累计需求" width="100" align="right" sortable="custom" />
        <el-table-column prop="demandAmount" label="需求预期（元）" width="140" align="right" sortable="custom"><template #default="{ row }">{{ fmtAmount(row.demandAmount) }}</template></el-table-column>
        <el-table-column prop="dealCount" label="累计成交" width="100" align="right" sortable="custom" />
        <el-table-column prop="dealAmount" label="成交金额（元）" width="140" align="right" sortable="custom"><template #default="{ row }">{{ fmtAmount(row.dealAmount) }}</template></el-table-column>
        <el-table-column label="主要需求类型" min-width="160">
          <template #default="{ row }"><el-tag v-for="t in (row.typePreferenceList || []).slice(0, 3)" :key="t" size="small" effect="plain" class="mr-1">{{ dictLabel(ts_demand_type.value, t) }}</el-tag><span v-if="!row.typePreferenceList?.length">-</span></template>
        </el-table-column>
        <el-table-column prop="lastTouchTime" label="最近触达" width="160" sortable="custom"><template #default="{ row }">{{ parseTime(row.lastTouchTime) || '-' }}</template></el-table-column>
        <el-table-column label="操作" width="100" fixed="right">
          <template #default="{ row }"><el-button v-hasPermi="['ts:customerProfile:detail']" type="primary" link @click="openDetail(row)">画像详情</el-button></template>
        </el-table-column>
      </el-table>
      <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
    </el-card>

    <!-- 详情抽屉 -->
    <el-drawer v-model="detail.visible" :title="`客户需求画像 · ${detail.data?.customerName || ''}`" size="760px" destroy-on-close class="customer-detail-drawer">
      <template v-if="detail.data">
        <div class="detail-head">
          <span :class="pillClass(TAG_PILL[detail.data.profileTag || ''])">{{ dictLabel(ts_profile_tag.value, detail.data.profileTag) }}</span>
          <span class="text-sm ml-2" style="color: #606266">{{ detail.data.tagReason || '' }}</span>
        </div>
        <el-row :gutter="12" class="mb-4">
          <el-col v-for="m in detailMetrics" :key="m.label" :span="6">
            <div class="mini-stat"><div class="mini-stat__label">{{ m.label }}</div><div class="mini-stat__value">{{ m.value }}</div></div>
          </el-col>
        </el-row>
        <el-descriptions :column="2" border size="small" class="mb-4">
          <el-descriptions-item label="行业">{{ detail.data.industryName || industryOf(detail.data.industryCode)?.name || '-' }}</el-descriptions-item>
          <el-descriptions-item label="企业规模">{{ detail.data.companyScale || '-' }}</el-descriptions-item>
          <el-descriptions-item label="活跃度">{{ ACTIVITY[detail.data.activityLevel || ''] || '-' }}（闲置 {{ detail.data.idleDays ?? '-' }} 天）</el-descriptions-item>
          <el-descriptions-item label="预算区间">{{ detail.data.budgetRange || '-' }}</el-descriptions-item>
          <el-descriptions-item label="需求类型偏好" :span="2"><el-tag v-for="t in detail.data.typePreferenceList || []" :key="t" size="small" effect="plain" class="mr-1">{{ dictLabel(ts_demand_type.value, t) }}</el-tag><span v-if="!detail.data.typePreferenceList?.length">-</span></el-descriptions-item>
          <el-descriptions-item label="最近触达" :span="2">{{ parseTime(detail.data.lastTouchTime) || '-' }}　{{ detail.data.lastTouchDesc || '' }}</el-descriptions-item>
          <el-descriptions-item label="画像刷新时间" :span="2">{{ parseTime(detail.data.refreshTime) || '-' }}</el-descriptions-item>
        </el-descriptions>

        <div class="sec-title">联系人
          <el-button v-if="!detail.plain" v-hasPermi="['ts:customerProfile:detail']" type="primary" link size="small" :loading="detail.loadingPlain" class="ml-2" @click="viewPlain">查看完整</el-button>
          <span v-else class="text-xs ml-2" style="color: #e6a23c">已显示完整号码，本次查看已记录敏感操作日志</span>
        </div>
        <el-table :data="detail.data.contacts || []" size="small" border class="mb-4 contacts-table">
          <el-table-column prop="name" label="姓名" width="120" />
          <el-table-column prop="title" label="职务" width="140" />
          <el-table-column prop="phone" label="手机号"><template #default="{ row }"><span class="contact-phone">{{ row.phone || '-' }}</span></template></el-table-column>
          <template #empty><div class="empty-tip">暂无联系人</div></template>
        </el-table>

        <el-tabs v-model="detail.tab">
          <el-tab-pane :label="`关联需求（${detail.data.recentDemands?.length || 0}）`" name="demand">
            <el-table :data="detail.data.recentDemands || []" size="small" border>
              <el-table-column prop="demandNo" label="编号" width="150"><template #default="{ row }"><b class="link" @click="goDemand(row)">{{ row.demandNo || row.demandId }}</b></template></el-table-column>
              <el-table-column prop="demandTitle" label="需求标题" min-width="180" show-overflow-tooltip />
              <el-table-column label="类型" width="100"><template #default="{ row }">{{ dictLabel(ts_demand_type.value, row.demandType) }}</template></el-table-column>
              <el-table-column label="状态" width="110"><template #default="{ row }"><span :class="pillClass(row.demandStatus)">{{ dictLabel(ts_demand_status.value, row.demandStatus) }}</span></template></el-table-column>
              <el-table-column label="预期价值" width="120" align="right"><template #default="{ row }">{{ fmtAmount(row.expectedValue) }}</template></el-table-column>
              <el-table-column label="提出时间" width="110"><template #default="{ row }">{{ parseTime(row.createTime, '{y}-{m}-{d}') || '-' }}</template></el-table-column>
              <template #empty><div class="empty-tip">近 90 天无需求</div></template>
            </el-table>
          </el-tab-pane>
          <el-tab-pane :label="`关联商机（${detail.data.recentOpportunities?.length || 0}）`" name="opp">
            <el-table :data="detail.data.recentOpportunities || []" size="small" border>
              <el-table-column prop="oppNo" label="编号" width="150"><template #default="{ row }"><b class="link" @click="goOpportunity(row)">{{ row.oppNo || row.opportunityId }}</b></template></el-table-column>
              <el-table-column prop="oppName" label="商机名称" min-width="180" show-overflow-tooltip />
              <el-table-column label="阶段" width="110"><template #default="{ row }"><span :class="pillClass(row.stage)">{{ dictLabel(ts_opp_stage.value, row.stage) }}</span></template></el-table-column>
              <el-table-column label="预计金额" width="120" align="right"><template #default="{ row }">{{ fmtAmount(row.expectedAmount) }}</template></el-table-column>
              <el-table-column label="签约金额" width="120" align="right"><template #default="{ row }">{{ fmtAmount(row.signAmount) }}</template></el-table-column>
              <el-table-column prop="ownerName" label="负责人" width="90" />
              <template #empty><div class="empty-tip">暂无商机</div></template>
            </el-table>
          </el-tab-pane>
          <el-tab-pane :label="`跟进记录（${detail.data.recentFollows?.length || 0}）`" name="follow">
            <el-timeline v-if="detail.data.recentFollows?.length">
              <el-timeline-item v-for="(f, i) in detail.data.recentFollows" :key="i" :timestamp="parseTime(f.followTime || f.createTime) || ''" placement="top">
                <div class="text-sm"><b>{{ f.followerName || f.createByName || '' }}</b> {{ f.followType ? `[${f.followType}]` : '' }} {{ f.content || f.followContent || '' }}</div>
              </el-timeline-item>
            </el-timeline>
            <div v-else class="empty-tip">暂无跟进记录</div>
          </el-tab-pane>
        </el-tabs>
      </template>
    </el-drawer>
  </div>
</template>

<script setup lang="ts" name="DemandCustomer">
import { getCustomerProfile, listCustomerProfile, refreshCustomerProfile } from '@/api/trustspace/profile';
import type { TsCustomerProfileQuery, TsCustomerProfileVo } from '@/api/trustspace/profile/types';
import { INDUSTRIES, industryOf, pillClass } from '@/enums/trustspace';
import { usePageList, useConfirmAction } from '@/hooks/trustspace';
import { fmtAmount } from '@/utils/trustspace/format';
import { parseTime } from '@/utils/ruoyi';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const router = useRouter();
const { ts_profile_tag, ts_demand_type, ts_demand_status, ts_opp_stage } = toRefs<any>(proxy?.useDict('ts_profile_tag', 'ts_demand_type', 'ts_demand_status', 'ts_opp_stage'));
const dictLabel = (opts: DictDataOption[] | undefined, v?: string | null) => opts?.find((o) => o.value === v)?.label || v || '-';

const ACTIVITY: Record<string, string> = { HIGH: '高', MEDIUM: '中', LOW: '低' };
const ACT_COLOR: Record<string, string> = { HIGH: '#52c41a', MEDIUM: '#faad14', LOW: '#bfbfbf' };
/** 画像标签 → status-pill 语义色 */
const TAG_PILL: Record<string, string> = { HIGH_POTENTIAL: 'SUCCESS', STABLE: 'RUNNING', CHURN_RISK: 'FAILED' };

const { loading, rows, total, pageNum, pageSize, query, load, search, reset, onSortChange } = usePageList<TsCustomerProfileQuery, TsCustomerProfileVo>({
  fetcher: listCustomerProfile,
  initialQuery: () => ({ keyword: '', industryCodes: [], profileTags: [], activityLevels: [], minDemandCount: undefined, minDealCount: undefined }),
  sortable: ['demandCount', 'demandAmount', 'dealCount', 'dealAmount', 'lastTouchTime'],
  pageSize: 20
});

// ---------------------------------------------------------------- 指标卡（标签分布，取全量一次）
const tagCount = reactive<Record<string, number>>({ HIGH_POTENTIAL: 0, STABLE: 0, CHURN_RISK: 0, ALL: 0 });
const lastRefresh = ref('');
const stats = computed(() => [
  { key: '', label: '画像客户总数', value: tagCount.ALL, hint: '需求提出方 ∪ 商机客户' },
  { key: 'HIGH_POTENTIAL', label: '高潜客户', value: tagCount.HIGH_POTENTIAL, hint: '近 90 天需求 ≥3 或预期 ≥50 万 或商机 ≥30 万' },
  { key: 'STABLE', label: '稳定客户', value: tagCount.STABLE, hint: '持续有触达且未触发预警' },
  { key: 'CHURN_RISK', label: '流失预警', value: tagCount.CHURN_RISK, hint: '60 天无触达 或 45 天内有需求但无跟进' }
]);
const loadStats = async () => {
  const res = await listCustomerProfile({ pageNum: 1, pageSize: 500 });
  const all = res.rows || [];
  tagCount.ALL = res.total || all.length;
  tagCount.HIGH_POTENTIAL = all.filter((r) => r.profileTag === 'HIGH_POTENTIAL').length;
  tagCount.STABLE = all.filter((r) => r.profileTag === 'STABLE').length;
  tagCount.CHURN_RISK = all.filter((r) => r.profileTag === 'CHURN_RISK').length;
  const rt = all.map((r) => r.refreshTime).filter(Boolean).sort().pop();
  lastRefresh.value = parseTime(rt) || '';
};
const quickTag = (tag: string) => {
  query.profileTags = tag ? [tag] : [];
  search();
};

// ---------------------------------------------------------------- 刷新
const refreshing = ref(false);
const { run } = useConfirmAction();
const handleRefresh = () =>
  run({ message: '立即重算全部客户画像（按近 90 天需求 / 商机 / 跟进重新打标）？', successText: '画像已刷新' }, async () => {
    refreshing.value = true;
    try {
      const res = await refreshCustomerProfile();
      const d = res.data;
      proxy?.$modal.msgSuccess(`已刷新 ${d.total} 位客户：高潜 ${d.highPotential} / 稳定 ${d.stable} / 流失预警 ${d.churnRisk}（${d.costMs} ms）`);
    } finally {
      refreshing.value = false;
    }
  }, async () => {
    await Promise.all([load(), loadStats()]);
  });

// ---------------------------------------------------------------- 详情
const detail = reactive<{ visible: boolean; data: TsCustomerProfileVo | null; plain: boolean; loadingPlain: boolean; tab: string }>({ visible: false, data: null, plain: false, loadingPlain: false, tab: 'demand' });
const detailMetrics = computed(() => {
  const d = detail.data;
  if (!d) return [];
  return [
    { label: '累计需求', value: `${d.demandCount} 条` },
    { label: '需求预期（元）', value: fmtAmount(d.demandAmount) },
    { label: '累计成交', value: `${d.dealCount} 单` },
    { label: '成交金额（元）', value: fmtAmount(d.dealAmount) }
  ];
});
const openDetail = async (row: TsCustomerProfileVo) => {
  const res = await getCustomerProfile(row.profileId, false);
  detail.data = res.data;
  detail.plain = false;
  detail.tab = 'demand';
  detail.visible = true;
};
/** 查看完整联系人：withContacts=true → 后端返回明文并写敏感操作留痕 */
const viewPlain = async () => {
  if (!detail.data) return;
  detail.loadingPlain = true;
  try {
    const res = await getCustomerProfile(detail.data.profileId, true);
    detail.data = res.data;
    detail.plain = true;
    proxy?.$modal.msgWarning('已显示完整手机号，本次查看已记录敏感操作日志');
  } finally {
    detail.loadingPlain = false;
  }
};
const goDemand = (row: Record<string, any>) => router.push({ path: '/eco-admin/demand/library', query: { keyword: row.demandNo || row.demandTitle } });
const goOpportunity = (row: Record<string, any>) => router.push({ path: '/eco-admin/crm/opportunity', query: { keyword: row.oppNo || row.oppName } });

onMounted(loadStats);
</script>

<style lang="scss" scoped>
.avat {
  display: inline-flex;
  width: 28px;
  height: 28px;
  border-radius: 50%;
  align-items: center;
  justify-content: center;
  color: #fff;
  font-size: 12px;
  flex-shrink: 0;
}
.stat-card--active {
  outline: 2px solid #409eff;
}
.detail-head {
  margin-bottom: 12px;
}
.mini-stat {
  background: #f5f7fa;
  border-radius: 6px;
  padding: 10px 12px;
  &__label {
    font-size: 12px;
    color: #8c8c8c;
  }
  &__value {
    font-size: 18px;
    font-weight: 600;
    color: #1f2d3d;
    margin-top: 2px;
  }
}
.sec-title {
  font-weight: 600;
  margin: 8px 0;
  display: flex;
  align-items: center;
}
.contact-phone {
  font-family: Menlo, Consolas, monospace;
}
</style>
