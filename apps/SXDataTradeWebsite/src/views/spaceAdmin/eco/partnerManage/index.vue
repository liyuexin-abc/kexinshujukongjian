<!--
  标题：      spaceAdmin/eco/partnerManage/index.vue
  功能：      P18 伙伴管理（行业空间端 · 生态管理）
  说明：      伙伴状态列表 + 合作状态流转（ACTIVE / PAUSED / TERMINATED，原因必填，PAUSED/TERMINATED 影响任务受理资格）
              + 贡献明细抽屉（订单经 Phase1OrderGateway 聚合 / 手工贡献 / 评级 / 任务）+ 录入评级 / 贡献（写 ts_partner_coop_log）
              + 评级调整（写 ts_partner_level_log）。共用 /trustspace/partner/** 接口。
  当前版本：   2.0
  创建信息：   AI研发(W3) 2026-12-12
-->
<template>
  <div class="list-page p-4">
    <div class="page-head">
      <div>
        <div class="page-head__title">伙伴管理</div>
        <div class="page-head__desc">维护合作状态与分级评价：「暂停」「终止」的伙伴不可被分派任务；评级与贡献记录进入合作记录并影响服务评分。</div>
      </div>
    </div>

    <el-card shadow="never" class="query-card mb-4">
      <el-form :model="query" inline label-width="80px" @submit.prevent="search">
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="伙伴名称 / 编号" clearable style="width: 200px" @keyup.enter="search" /></el-form-item>
        <el-form-item label="合作状态">
          <el-radio-group v-model="statusFilter" @change="onStatusChange">
            <el-radio-button value="">全部</el-radio-button>
            <el-radio-button v-for="d in ts_coop_status" :key="d.value" :value="d.value">{{ d.label }}</el-radio-button>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="分级">
          <el-select v-model="query.partnerLevels" multiple collapse-tags clearable placeholder="全部" style="width: 160px">
            <el-option v-for="d in ts_partner_level" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" :loading="loading" @click="search">查询</el-button>
          <el-button icon="Refresh" @click="handleReset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card shadow="never" class="table-card">
      <el-table v-loading="loading" :data="rows" border @sort-change="onSortChange">
        <el-table-column prop="partnerNo" label="伙伴编号" width="140" fixed="left" />
        <el-table-column prop="partnerName" label="伙伴名称" min-width="200" sortable="custom">
          <template #default="{ row }"><b class="link" @click="openContribution(row)">{{ row.partnerName }}</b></template>
        </el-table-column>
        <el-table-column prop="roles" label="身份" width="130">
          <template #default="{ row }"><el-tag v-for="r in (row.roles || '').split(',').filter(Boolean)" :key="r" size="small" class="mr-1">{{ dictLabel(ts_partner_role, r) }}</el-tag></template>
        </el-table-column>
        <el-table-column prop="partnerLevel" label="分级" width="80" sortable="custom">
          <template #default="{ row }"><el-tag :type="levelTag(row.partnerLevel)" size="small" effect="plain">{{ dictLabel(ts_partner_level, row.partnerLevel) }}</el-tag></template>
        </el-table-column>
        <el-table-column prop="coopStatus" label="合作状态" width="100" sortable="custom">
          <template #default="{ row }"><span :class="pillClass(row.coopStatus)">{{ dictLabel(ts_coop_status, row.coopStatus) }}</span></template>
        </el-table-column>
        <el-table-column prop="ratingScore" label="评分" width="90" sortable="custom">
          <template #default="{ row }"><el-rate v-if="row.ratingScore != null" :model-value="Number(row.ratingScore)" disabled size="small" :max="5" allow-half /><span v-else>-</span></template>
        </el-table-column>
        <el-table-column prop="managerName" label="客户经理" width="90" />
        <el-table-column prop="coopStartDate" label="合作开始" width="110" />
        <el-table-column prop="lastCoopTime" label="最近合作" width="110" sortable="custom"><template #default="{ row }">{{ parseTime(row.lastCoopTime, '{y}-{m}-{d}') || '-' }}</template></el-table-column>
        <el-table-column prop="accountUserName" label="登录账号" width="100"><template #default="{ row }">{{ row.accountUserName || '未绑定' }}</template></el-table-column>
        <el-table-column label="操作" width="240" fixed="right">
          <template #default="{ row }">
            <el-button v-hasPermi="['ts:partnerManage:record']" type="primary" link @click="openContribution(row)">贡献</el-button>
            <el-button v-if="row.coopStatus !== 'TERMINATED'" v-hasPermi="['ts:partnerManage:status']" type="warning" link @click="openStatus(row)">状态</el-button>
            <el-button v-hasPermi="['ts:partnerManage:rating']" type="primary" link @click="openRating(row)">评级</el-button>
            <el-button v-hasPermi="['ts:partnerManage:rating']" type="primary" link @click="openLevel(row)">调级</el-button>
          </template>
        </el-table-column>
      </el-table>
      <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
    </el-card>

    <!-- 贡献明细抽屉 -->
    <el-drawer v-model="contrib.visible" :title="`贡献明细 · ${contrib.row?.partnerName || ''}`" size="720px" destroy-on-close>
      <template v-if="contrib.data">
        <el-row :gutter="12" class="mb-4">
          <el-col :span="6"><div class="kpi"><div class="kpi__label">累计订单</div><div class="kpi__value">{{ contrib.data.orderCount }}</div></div></el-col>
          <el-col :span="6"><div class="kpi"><div class="kpi__label">累计交易额</div><div class="kpi__value">¥{{ fmt(contrib.data.orderAmount) }}</div></div></el-col>
          <el-col :span="6"><div class="kpi"><div class="kpi__label">近 90 天订单</div><div class="kpi__value">{{ contrib.data.recentOrderCount }}</div></div></el-col>
          <el-col :span="6"><div class="kpi"><div class="kpi__label">近 90 天交易额</div><div class="kpi__value">¥{{ fmt(contrib.data.recentOrderAmount) }}</div></div></el-col>
        </el-row>
        <el-row :gutter="12" class="mb-4">
          <el-col :span="8"><div class="kpi kpi--soft"><div class="kpi__label">手工录入贡献</div><div class="kpi__value">¥{{ fmt(contrib.data.manualContribution) }}</div></div></el-col>
          <el-col :span="8"><div class="kpi kpi--soft"><div class="kpi__label">评级（次 / 均分）</div><div class="kpi__value">{{ contrib.data.ratingCount }} / {{ contrib.data.ratingScore ?? '-' }}</div></div></el-col>
          <el-col :span="8"><div class="kpi kpi--soft"><div class="kpi__label">任务（验收 / 总数）</div><div class="kpi__value">{{ contrib.data.taskAccepted }} / {{ contrib.data.taskTotal }}</div></div></el-col>
        </el-row>
        <el-tabs v-model="contrib.tab">
          <el-tab-pane label="最近订单（一期）" name="orders">
            <el-table :data="contrib.data.recentOrders" border size="small">
              <el-table-column prop="orderNo" label="订单号" width="170" />
              <el-table-column prop="productName" label="产品" min-width="160" show-overflow-tooltip />
              <el-table-column prop="buyerName" label="买方" width="140" show-overflow-tooltip />
              <el-table-column prop="amount" label="金额" width="110" align="right"><template #default="{ row }">¥{{ fmt(row.amount) }}</template></el-table-column>
              <el-table-column prop="orderStatus" label="状态" width="90" />
              <el-table-column prop="orderTime" label="下单时间" width="150"><template #default="{ row }">{{ parseTime(row.orderTime, '{y}-{m}-{d} {h}:{i}') }}</template></el-table-column>
            </el-table>
            <div v-if="!contrib.data.subjectId" class="text-gray-400 mt-2">该伙伴未关联一期主体，暂无订单数据。</div>
          </el-tab-pane>
          <el-tab-pane label="合作记录" name="logs">
            <div class="mb-2">
              <el-radio-group v-model="contrib.logType" size="small" @change="loadCoop">
                <el-radio-button value="">全部</el-radio-button>
                <el-radio-button value="STATUS">状态</el-radio-button>
                <el-radio-button value="RATING">评级</el-radio-button>
                <el-radio-button value="CONTRIBUTION">贡献</el-radio-button>
                <el-radio-button value="TASK">任务</el-radio-button>
              </el-radio-group>
            </div>
            <el-timeline v-if="contrib.logs.length">
              <el-timeline-item v-for="l in contrib.logs" :key="l.logId" :timestamp="parseTime(l.logTime) || ''" placement="top">
                <b>{{ coopTypeLabel(l.logType) }}</b> · {{ l.title }}
                <span v-if="l.score != null" class="ml-2 text-orange-500">评分 {{ l.score }}</span>
                <span v-if="l.amount != null" class="ml-2 text-green-600">¥{{ fmt(l.amount) }}</span>
                <div class="text-gray-500 text-12px">{{ l.operatorName }}<span v-if="l.result"> · {{ l.result }}</span><span v-if="l.content"> · {{ l.content }}</span></div>
              </el-timeline-item>
            </el-timeline>
            <el-empty v-else description="暂无记录" :image-size="60" />
          </el-tab-pane>
        </el-tabs>
      </template>
    </el-drawer>

    <!-- 合作状态流转 -->
    <el-dialog v-model="status.visible" :title="`合作状态 · ${status.row?.partnerName || ''}`" width="480px" destroy-on-close append-to-body>
      <el-form ref="statusRef" :model="status.data" :rules="statusRules" label-width="90px">
        <el-form-item label="当前状态"><span :class="pillClass(status.row?.coopStatus)">{{ dictLabel(ts_coop_status, status.row?.coopStatus) }}</span></el-form-item>
        <el-form-item label="目标状态" prop="coopStatus">
          <el-radio-group v-model="status.data.coopStatus">
            <el-radio-button v-for="d in ts_coop_status" :key="d.value" :value="d.value" :disabled="d.value === status.row?.coopStatus">{{ d.label }}</el-radio-button>
          </el-radio-group>
        </el-form-item>
        <el-alert v-if="status.data.coopStatus === 'TERMINATED'" type="error" :closable="false" show-icon class="mb-3" title="终止后不可再恢复，且该伙伴不再出现在任务分派候选中。" />
        <el-alert v-else-if="status.data.coopStatus === 'PAUSED'" type="warning" :closable="false" show-icon class="mb-3" title="暂停期间不可被分派新任务，已有任务不受影响。" />
        <el-form-item label="变更原因" prop="reason"><el-input v-model="status.data.reason" type="textarea" :rows="3" maxlength="500" show-word-limit placeholder="必填，写入合作记录" /></el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="status.visible = false">取消</el-button>
        <el-button type="primary" :loading="status.saving" @click="saveStatus">确定</el-button>
      </template>
    </el-dialog>

    <!-- 录入评级 / 贡献 -->
    <el-dialog v-model="rating.visible" :title="`录入评级 / 贡献 · ${rating.row?.partnerName || ''}`" width="520px" destroy-on-close append-to-body>
      <el-form ref="ratingRef" :model="rating.data" :rules="ratingRules" label-width="90px">
        <el-form-item label="记录类型" prop="logType">
          <el-radio-group v-model="rating.data.logType">
            <el-radio-button value="RATING">服务评级</el-radio-button>
            <el-radio-button value="CONTRIBUTION">贡献记录</el-radio-button>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="标题" prop="title"><el-input v-model="rating.data.title" maxlength="200" placeholder="如：Q4 服务评价 / 促成某项目签约" /></el-form-item>
        <el-form-item v-if="rating.data.logType === 'RATING'" label="评分" prop="score">
          <el-rate v-model="rating.data.score" :max="5" allow-half show-score />
        </el-form-item>
        <el-form-item v-else label="贡献金额" prop="amount"><el-input-number v-model="rating.data.amount" :min="0" :precision="2" controls-position="right" style="width: 100%" /></el-form-item>
        <el-form-item label="结果" prop="result"><el-input v-model="rating.data.result" maxlength="20" placeholder="选填，如 优秀 / 达标" /></el-form-item>
        <el-form-item label="说明" prop="content"><el-input v-model="rating.data.content" type="textarea" :rows="3" maxlength="1000" show-word-limit /></el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="rating.visible = false">取消</el-button>
        <el-button type="primary" :loading="rating.saving" @click="saveRating">保存</el-button>
      </template>
    </el-dialog>

    <!-- 调整分级 -->
    <el-dialog v-model="level.visible" :title="`调整分级 · ${level.row?.partnerName || ''}`" width="480px" destroy-on-close append-to-body>
      <el-form ref="levelRef" :model="level.data" :rules="levelRules" label-width="90px">
        <el-form-item label="当前分级"><el-tag :type="levelTag(level.row?.partnerLevel)">{{ dictLabel(ts_partner_level, level.row?.partnerLevel) }}</el-tag></el-form-item>
        <el-form-item label="目标分级" prop="toLevel">
          <el-radio-group v-model="level.data.toLevel">
            <el-radio-button v-for="d in ts_partner_level" :key="d.value" :value="d.value" :disabled="d.value === level.row?.partnerLevel">{{ d.label }}</el-radio-button>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="调整原因" prop="reason"><el-input v-model="level.data.reason" type="textarea" :rows="3" maxlength="500" show-word-limit placeholder="必填，写入评级流水" /></el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="level.visible = false">取消</el-button>
        <el-button type="primary" :loading="level.saving" @click="saveLevel">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts" name="EcoPartnerManage">
import { listPartner, getPartnerContribution, listPartnerCoop, changePartnerStatus, changePartnerLevel, addPartnerCoop } from '@/api/trustspace/partner';
import type { TsPartnerContributionVo, TsPartnerCoopLogBo, TsPartnerCoopLogVo, TsPartnerLevelBo, TsPartnerQuery, TsPartnerStatusBo, TsPartnerVo, PartnerLevel, CoopStatus } from '@/api/trustspace/partner/types';
import { pillClass } from '@/enums/trustspace';
import { usePageList } from '@/hooks/trustspace';
import { parseTime } from '@/utils/ruoyi';
import type { FormInstance, FormRules } from 'element-plus';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_partner_level, ts_coop_status, ts_partner_role } = toRefs<any>(proxy?.useDict('ts_partner_level', 'ts_coop_status', 'ts_partner_role'));
const dictLabel = (opts: DictDataOption[] | undefined, v?: string) => opts?.find((o) => o.value === v)?.label || v || '-';
const levelTag = (l?: string) => (l === 'STRATEGIC' ? 'danger' : l === 'CORE' ? 'warning' : 'info');
const coopTypeLabel = (t?: string) => ({ STATUS: '状态变更', TASK: '任务', DELIVERY: '交付', ACCEPT: '验收', RATING: '评级', CONTRIBUTION: '贡献' })[t || ''] || t || '-';
const fmt = (n?: number | null) => (n == null ? '0.00' : Number(n).toLocaleString('zh-CN', { minimumFractionDigits: 2, maximumFractionDigits: 2 }));

const statusFilter = ref<string>('');
const { loading, rows, total, pageNum, pageSize, query, load, search, reset, onSortChange } = usePageList<TsPartnerQuery, TsPartnerVo>({
  fetcher: (q) => listPartner({ ...q, coopStatusList: statusFilter.value ? [statusFilter.value] : [] }),
  initialQuery: () => ({ keyword: '', partnerLevels: [] }),
  sortable: ['partnerName', 'partnerLevel', 'coopStatus', 'ratingScore', 'lastCoopTime', 'createTime']
});
const onStatusChange = () => search();
const handleReset = () => {
  statusFilter.value = '';
  reset();
};

// ---------------------------------------------------------------- 贡献明细
const contrib = reactive<{ visible: boolean; tab: string; row?: TsPartnerVo; data?: TsPartnerContributionVo; logType: string; logs: TsPartnerCoopLogVo[] }>({
  visible: false, tab: 'orders', logType: '', logs: []
});
const loadCoop = async () => {
  if (!contrib.row) return;
  contrib.logs = (await listPartnerCoop(contrib.row.partnerId, contrib.logType || undefined)).data || [];
};
const openContribution = async (row: TsPartnerVo) => {
  contrib.row = row;
  contrib.tab = 'orders';
  contrib.logType = '';
  contrib.data = (await getPartnerContribution(row.partnerId)).data;
  await loadCoop();
  contrib.visible = true;
};

// ---------------------------------------------------------------- 合作状态
const statusRef = ref<FormInstance>();
const status = reactive<{ visible: boolean; saving: boolean; row?: TsPartnerVo; data: TsPartnerStatusBo }>({ visible: false, saving: false, data: { coopStatus: 'PAUSED', reason: '' } });
const statusRules: FormRules = {
  coopStatus: [{ required: true, message: '请选择目标状态', trigger: 'change' }],
  reason: [{ required: true, message: '请填写变更原因', trigger: 'blur' }]
};
const openStatus = (row: TsPartnerVo) => {
  status.row = row;
  status.data = { coopStatus: (row.coopStatus === 'ACTIVE' ? 'PAUSED' : 'ACTIVE') as CoopStatus, reason: '' };
  status.visible = true;
};
const saveStatus = async () => {
  await statusRef.value?.validate();
  if (status.data.coopStatus === 'TERMINATED') {
    try {
      await ElMessageBox.confirm('终止合作后不可恢复，是否继续？', '确认终止', { type: 'error' });
    } catch {
      return;
    }
  }
  status.saving = true;
  try {
    await changePartnerStatus(status.row!.partnerId, status.data);
    ElMessage.success('合作状态已更新');
    status.visible = false;
    load();
  } finally {
    status.saving = false;
  }
};

// ---------------------------------------------------------------- 评级 / 贡献
const ratingRef = ref<FormInstance>();
const rating = reactive<{ visible: boolean; saving: boolean; row?: TsPartnerVo; data: TsPartnerCoopLogBo }>({ visible: false, saving: false, data: { logType: 'RATING', title: '', score: 4 } });
const ratingRules: FormRules = {
  title: [{ required: true, message: '请输入标题', trigger: 'blur' }],
  score: [{ validator: (_r, v, cb) => (rating.data.logType === 'RATING' && !(v > 0) ? cb(new Error('请评分')) : cb()), trigger: 'change' }],
  amount: [{ validator: (_r, v, cb) => (rating.data.logType === 'CONTRIBUTION' && (v == null || v < 0) ? cb(new Error('请输入贡献金额')) : cb()), trigger: 'change' }]
};
const openRating = (row: TsPartnerVo) => {
  rating.row = row;
  rating.data = { logType: 'RATING', title: '', score: 4, amount: undefined, result: '', content: '' };
  rating.visible = true;
};
const saveRating = async () => {
  await ratingRef.value?.validate();
  rating.saving = true;
  try {
    const bo = { ...rating.data };
    if (bo.logType === 'RATING') delete bo.amount;
    else delete bo.score;
    await addPartnerCoop(rating.row!.partnerId, bo);
    ElMessage.success('已记录');
    rating.visible = false;
    load();
  } finally {
    rating.saving = false;
  }
};

// ---------------------------------------------------------------- 调级
const levelRef = ref<FormInstance>();
const level = reactive<{ visible: boolean; saving: boolean; row?: TsPartnerVo; data: TsPartnerLevelBo }>({ visible: false, saving: false, data: { toLevel: 'NORMAL', reason: '' } });
const levelRules: FormRules = {
  toLevel: [{ required: true, message: '请选择目标分级', trigger: 'change' }],
  reason: [{ required: true, message: '请填写调整原因', trigger: 'blur' }]
};
const openLevel = (row: TsPartnerVo) => {
  level.row = row;
  level.data = { toLevel: (row.partnerLevel === 'NORMAL' ? 'CORE' : 'NORMAL') as PartnerLevel, reason: '' };
  level.visible = true;
};
const saveLevel = async () => {
  await levelRef.value?.validate();
  level.saving = true;
  try {
    await changePartnerLevel(level.row!.partnerId, level.data);
    ElMessage.success('分级已调整，已写入评级流水');
    level.visible = false;
    load();
  } finally {
    level.saving = false;
  }
};
</script>

<style lang="scss" scoped>
.page-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  margin-bottom: 16px;
  &__title { font-size: 18px; font-weight: 600; color: #262626; }
  &__desc { margin-top: 4px; font-size: 13px; color: #8c8c8c; }
}
.link { cursor: pointer; color: #262626; &:hover { color: var(--el-color-primary); } }
.text-12px { font-size: 12px; }
.kpi {
  padding: 12px 14px; border-radius: 6px; background: #f0f5ff;
  &__label { font-size: 12px; color: #8c8c8c; }
  &__value { margin-top: 4px; font-size: 20px; font-weight: 600; color: #262626; }
  &--soft { background: #fafafa; }
}
</style>
