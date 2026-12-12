<!--
  标题：      spaceAdmin/eco/partner/index.vue
  功能：      P16 伙伴档案（行业空间端 · 生态管理）
  说明：      列表（分级 / 合作状态 / 资质状态 / 到期预警筛选，手机号 / 信用代码脱敏）+ 详情抽屉 4 页签
              （基本 / 资质含 EXPIRING 30 天标红 / 合作记录 / 评级流水）+「查看完整」调 /{id}/full（后端留痕）+ 编辑 + 调整分级 + 导出。
              复制黄金样板 P02 结构；状态展示走字典 ts_partner_level / ts_coop_status / ts_qual_status / ts_subject_type。
  当前版本：   2.0
  创建信息：   AI研发(W3) 2026-12-12
-->
<template>
  <div class="list-page p-4">
    <div class="page-head">
      <div>
        <div class="page-head__title">伙伴档案</div>
        <div class="page-head__desc">入驻审核通过后自动建档。联系方式默认脱敏，「查看完整」将记录到敏感信息查看留痕；资质到期前 30 天标为「即将到期」。</div>
      </div>
      <el-button v-hasPermi="['ts:partner:export']" icon="Download" @click="handleExport">导出名单</el-button>
    </div>

    <el-row :gutter="16" class="mb-4">
      <el-col v-for="c in cards" :key="c.label" :span="6">
        <el-card shadow="never" class="stat-card" :class="{ 'stat-card--warn': c.warn }">
          <div class="stat-card__label">{{ c.label }}</div>
          <div class="stat-card__value">{{ c.value }}</div>
        </el-card>
      </el-col>
    </el-row>

    <el-card shadow="never" class="query-card mb-4">
      <el-form :model="query" inline label-width="80px" @submit.prevent="search">
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="伙伴名称 / 编号 / 信用代码" clearable style="width: 220px" @keyup.enter="search" /></el-form-item>
        <el-form-item label="伙伴分级">
          <el-select v-model="query.partnerLevels" multiple collapse-tags clearable placeholder="全部" style="width: 160px">
            <el-option v-for="d in ts_partner_level" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="合作状态">
          <el-select v-model="query.coopStatusList" multiple collapse-tags clearable placeholder="全部" style="width: 160px">
            <el-option v-for="d in ts_coop_status" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="身份">
          <el-select v-model="query.role" clearable placeholder="全部" style="width: 120px">
            <el-option v-for="d in ts_partner_role" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="到期预警"><el-switch v-model="query.expiringOnly" @change="search" /></el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" :loading="loading" @click="search">查询</el-button>
          <el-button icon="Refresh" @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card shadow="never" class="table-card">
      <el-table v-loading="loading" :data="rows" border @sort-change="onSortChange">
        <el-table-column prop="partnerNo" label="伙伴编号" width="140" fixed="left" />
        <el-table-column prop="partnerName" label="伙伴名称" min-width="200" sortable="custom">
          <template #default="{ row }"><b class="link" @click="openDetail(row)">{{ row.partnerName }}</b></template>
        </el-table-column>
        <el-table-column prop="subjectType" label="主体类型" width="110"><template #default="{ row }">{{ dictLabel(ts_subject_type, row.subjectType) }}</template></el-table-column>
        <el-table-column prop="roles" label="身份" width="130">
          <template #default="{ row }"><el-tag v-for="r in (row.roles || '').split(',').filter(Boolean)" :key="r" size="small" class="mr-1">{{ dictLabel(ts_partner_role, r) }}</el-tag></template>
        </el-table-column>
        <el-table-column prop="industryNames" label="行业" width="100" show-overflow-tooltip />
        <el-table-column prop="partnerLevel" label="分级" width="80" sortable="custom">
          <template #default="{ row }"><el-tag :type="levelTag(row.partnerLevel)" size="small" effect="plain">{{ dictLabel(ts_partner_level, row.partnerLevel) }}</el-tag></template>
        </el-table-column>
        <el-table-column prop="coopStatus" label="合作状态" width="100" sortable="custom">
          <template #default="{ row }"><span :class="pillClass(row.coopStatus)">{{ dictLabel(ts_coop_status, row.coopStatus) }}</span></template>
        </el-table-column>
        <el-table-column prop="contactPhone" label="联系人" width="160"><template #default="{ row }">{{ row.contactName }} {{ row.contactPhone }}</template></el-table-column>
        <el-table-column prop="managerName" label="客户经理" width="90" />
        <el-table-column prop="ratingScore" label="评分" width="80" sortable="custom"><template #default="{ row }">{{ row.ratingScore ?? '-' }}</template></el-table-column>
        <el-table-column prop="qualExpireDate" label="资质到期" width="150" sortable="custom">
          <template #default="{ row }">
            <span :class="{ 'text-red-500 font-600': row.qualStatus !== 'VALID' }">{{ row.qualExpireDate || '-' }}</span>
            <el-tag v-if="row.qualStatus !== 'VALID'" size="small" :type="row.qualStatus === 'EXPIRED' ? 'danger' : 'warning'" class="ml-1">{{ dictLabel(ts_qual_status, row.qualStatus) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="150" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" link @click="openDetail(row)">详情</el-button>
            <el-button v-hasPermi="['ts:partner:edit']" type="primary" link @click="openEdit(row)">编辑</el-button>
            <el-button v-hasPermi="['ts:partner:level']" type="warning" link @click="openLevel(row)">调级</el-button>
          </template>
        </el-table-column>
      </el-table>
      <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
    </el-card>

    <!-- 详情抽屉：4 页签 -->
    <el-drawer v-model="detail.visible" :title="`伙伴档案 · ${detail.data?.partnerNo || ''}`" size="760px" destroy-on-close>
      <template v-if="detail.data">
        <div class="flex items-center gap-3 mb-3">
          <span class="text-16px font-600">{{ detail.data.partnerName }}</span>
          <el-tag :type="levelTag(detail.data.partnerLevel)" size="small">{{ dictLabel(ts_partner_level, detail.data.partnerLevel) }}</el-tag>
          <span :class="pillClass(detail.data.coopStatus)">{{ dictLabel(ts_coop_status, detail.data.coopStatus) }}</span>
          <span class="flex-1" />
          <el-button v-hasPermi="['ts:partner:viewContact']" size="small" :type="full.data ? 'default' : 'primary'" :loading="full.loading" @click="viewFull">
            {{ full.data ? '已显示完整信息' : '查看完整' }}
          </el-button>
        </div>
        <el-tabs v-model="detail.tab">
          <el-tab-pane label="基本信息" name="basic">
            <el-descriptions :column="2" border size="small">
              <el-descriptions-item label="伙伴编号">{{ detail.data.partnerNo }}</el-descriptions-item>
              <el-descriptions-item label="所属空间">{{ detail.data.spaceName || '-' }}</el-descriptions-item>
              <el-descriptions-item label="展示名称">{{ detail.data.displayName || '-' }}</el-descriptions-item>
              <el-descriptions-item label="主体类型">{{ dictLabel(ts_subject_type, detail.data.subjectType) }}</el-descriptions-item>
              <el-descriptions-item label="信用代码">{{ full.data?.creditCode || detail.data.creditCode }}</el-descriptions-item>
              <el-descriptions-item label="法定代表人">{{ full.data?.legalPerson || detail.data.legalPerson || '-' }}</el-descriptions-item>
              <el-descriptions-item label="联系人">{{ full.data?.contactName || detail.data.contactName }} {{ full.data?.contactPhone || detail.data.contactPhone }}</el-descriptions-item>
              <el-descriptions-item label="邮箱">{{ full.data?.contactEmail || detail.data.contactEmail || '-' }}</el-descriptions-item>
              <el-descriptions-item label="身份">{{ (detail.data.roles || '').split(',').filter(Boolean).map((r) => dictLabel(ts_partner_role, r)).join('、') || '-' }}</el-descriptions-item>
              <el-descriptions-item label="所属行业">{{ detail.data.industryNames || '-' }}</el-descriptions-item>
              <el-descriptions-item label="客户经理">{{ detail.data.managerName || '-' }}</el-descriptions-item>
              <el-descriptions-item label="登录账号">{{ detail.data.accountUserName || '未绑定' }}</el-descriptions-item>
              <el-descriptions-item label="合作开始">{{ detail.data.coopStartDate || '-' }}</el-descriptions-item>
              <el-descriptions-item label="最近合作">{{ parseTime(detail.data.lastCoopTime, '{y}-{m}-{d}') || '-' }}</el-descriptions-item>
              <el-descriptions-item label="服务评分">{{ detail.data.ratingScore ?? '-' }}</el-descriptions-item>
              <el-descriptions-item label="所在城市">{{ detail.data.regionCity || '-' }}</el-descriptions-item>
              <el-descriptions-item label="注册资本 / 成立">{{ detail.data.registerCapital ?? '-' }} 万 / {{ detail.data.establishDate || '-' }}</el-descriptions-item>
              <el-descriptions-item label="注册地址">{{ detail.data.registerAddress || '-' }}</el-descriptions-item>
              <el-descriptions-item label="能力标签" :span="2">
                <el-tag v-for="t in (detail.data.capabilityTags || '').split(',').filter(Boolean)" :key="t" size="small" class="mr-1">{{ t }}</el-tag>
                <span v-if="!detail.data.capabilityTags">-</span>
              </el-descriptions-item>
              <el-descriptions-item label="经营范围" :span="2">{{ detail.data.businessScope || '-' }}</el-descriptions-item>
              <el-descriptions-item label="能力描述" :span="2">{{ detail.data.capabilityDesc || '-' }}</el-descriptions-item>
              <el-descriptions-item label="简介" :span="2">{{ detail.data.intro || '-' }}</el-descriptions-item>
              <el-descriptions-item label="备注" :span="2">{{ detail.data.remark || '-' }}</el-descriptions-item>
            </el-descriptions>
          </el-tab-pane>
          <el-tab-pane :label="`资质（${detail.data.qualifications?.length || 0}）`" name="qual">
            <el-alert v-if="expiringCount" type="warning" :closable="false" show-icon class="mb-2" :title="`${expiringCount} 项资质即将到期或已过期，请提醒伙伴更新`" />
            <el-table :data="detail.data.qualifications || []" border size="small" :row-class-name="qualRowClass">
              <el-table-column prop="qualType" label="类型" width="100"><template #default="{ row }">{{ qualTypeLabel(row.qualType) }}</template></el-table-column>
              <el-table-column prop="qualName" label="资质名称" min-width="160" />
              <el-table-column prop="certNo" label="证书编号" width="140" />
              <el-table-column prop="issuer" label="发证机构" width="160" show-overflow-tooltip />
              <el-table-column prop="validUntil" label="有效期止" width="110" />
              <el-table-column prop="status" label="状态" width="100"><template #default="{ row }"><span :class="pillClass(row.status)">{{ dictLabel(ts_qual_status, row.status) }}</span></template></el-table-column>
              <el-table-column label="文件" width="100"><template #default="{ row }"><el-link v-if="row.url" type="primary" :href="row.url" target="_blank">{{ row.fileName || '查看' }}</el-link><span v-else>-</span></template></el-table-column>
            </el-table>
          </el-tab-pane>
          <el-tab-pane :label="`合作记录（${detail.data.coopLogs?.length || 0}）`" name="coop">
            <el-timeline v-if="detail.data.coopLogs?.length">
              <el-timeline-item v-for="l in detail.data.coopLogs" :key="l.logId" :timestamp="parseTime(l.logTime) || ''" placement="top" :type="coopTone(l.logType)">
                <b>{{ coopTypeLabel(l.logType) }}</b> · {{ l.title }}
                <span v-if="l.score != null" class="ml-2 text-orange-500">评分 {{ l.score }}</span>
                <span v-if="l.amount != null" class="ml-2 text-green-600">金额 ¥{{ l.amount }}</span>
                <div class="text-gray-500 text-12px">{{ l.operatorName }}<span v-if="l.result"> · {{ l.result }}</span><span v-if="l.content"> · {{ l.content }}</span></div>
              </el-timeline-item>
            </el-timeline>
            <el-empty v-else description="暂无合作记录" :image-size="60" />
          </el-tab-pane>
          <el-tab-pane :label="`评级流水（${detail.data.levelLogs?.length || 0}）`" name="level">
            <el-table :data="detail.data.levelLogs || []" border size="small">
              <el-table-column prop="operateTime" label="时间" width="160"><template #default="{ row }">{{ parseTime(row.operateTime, '{y}-{m}-{d} {h}:{i}') }}</template></el-table-column>
              <el-table-column label="变更" width="160"><template #default="{ row }">{{ dictLabel(ts_partner_level, row.fromLevel) }} → <b>{{ dictLabel(ts_partner_level, row.toLevel) }}</b></template></el-table-column>
              <el-table-column prop="reason" label="原因" min-width="200" show-overflow-tooltip />
              <el-table-column prop="operatorName" label="操作人" width="100" />
            </el-table>
          </el-tab-pane>
        </el-tabs>
      </template>
    </el-drawer>

    <!-- 编辑档案 -->
    <el-dialog v-model="edit.visible" title="编辑伙伴档案" width="720px" destroy-on-close append-to-body>
      <el-form ref="editRef" :model="edit.data" :rules="editRules" label-width="100px">
        <el-row :gutter="16">
          <el-col :span="12"><el-form-item label="展示名称" prop="displayName"><el-input v-model="edit.data.displayName" maxlength="100" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="客户经理" prop="managerUserId">
            <el-select v-model="edit.data.managerUserId" filterable remote clearable :remote-method="searchUsers" :loading="userLoading" placeholder="输入姓名搜索" @change="onManagerChange">
              <el-option v-for="u in userOptions" :key="u.userId" :label="`${u.nickName}（${u.userName}）`" :value="u.userId" />
            </el-select>
          </el-form-item></el-col>
          <el-col :span="24"><el-form-item label="能力标签" prop="capabilityTags">
            <el-select v-model="edit.tags" multiple filterable allow-create default-first-option :multiple-limit="10" placeholder="输入后回车，最多 10 个" style="width: 100%">
              <el-option v-for="t in edit.tags" :key="t" :label="t" :value="t" />
            </el-select>
          </el-form-item></el-col>
          <el-col :span="8"><el-form-item label="联系人" prop="contactName"><el-input v-model="edit.data.contactName" maxlength="30" /></el-form-item></el-col>
          <el-col :span="8"><el-form-item label="联系电话" prop="contactPhone"><el-input v-model="edit.data.contactPhone" maxlength="11" placeholder="留空不修改" /></el-form-item></el-col>
          <el-col :span="8"><el-form-item label="联系邮箱" prop="contactEmail"><el-input v-model="edit.data.contactEmail" maxlength="60" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="所在城市" prop="regionCity"><el-input v-model="edit.data.regionCity" maxlength="30" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="注册地址" prop="registerAddress"><el-input v-model="edit.data.registerAddress" maxlength="200" /></el-form-item></el-col>
          <el-col :span="24"><el-form-item label="简介" prop="intro"><el-input v-model="edit.data.intro" type="textarea" :rows="3" maxlength="1000" show-word-limit /></el-form-item></el-col>
          <el-col :span="24"><el-form-item label="备注" prop="remark"><el-input v-model="edit.data.remark" type="textarea" :rows="2" maxlength="500" show-word-limit /></el-form-item></el-col>
        </el-row>
      </el-form>
      <template #footer>
        <el-button @click="edit.visible = false">取消</el-button>
        <el-button type="primary" :loading="edit.saving" @click="saveEdit">保存</el-button>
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
        <el-form-item label="调整原因" prop="reason"><el-input v-model="level.data.reason" type="textarea" :rows="3" maxlength="500" show-word-limit placeholder="必填，将写入评级流水" /></el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="level.visible = false">取消</el-button>
        <el-button type="primary" :loading="level.saving" @click="saveLevel">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts" name="EcoPartner">
import { listPartner, getPartner, getPartnerFull, editPartner, changePartnerLevel } from '@/api/trustspace/partner';
import type { TsPartnerBo, TsPartnerContactVo, TsPartnerLevelBo, TsPartnerQuery, TsPartnerVo, PartnerLevel } from '@/api/trustspace/partner/types';
import { pillClass } from '@/enums/trustspace';
import { usePageList } from '@/hooks/trustspace';
import { parseTime } from '@/utils/ruoyi';
import { searchUserOptions } from '@/api/trustspace/common';
import type { TsUserOptionVo } from '@/api/trustspace/types';
import type { FormInstance, FormRules } from 'element-plus';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_partner_level, ts_coop_status, ts_qual_status, ts_subject_type, ts_partner_role } = toRefs<any>(
  proxy?.useDict('ts_partner_level', 'ts_coop_status', 'ts_qual_status', 'ts_subject_type', 'ts_partner_role')
);
const dictLabel = (opts: DictDataOption[] | undefined, v?: string) => opts?.find((o) => o.value === v)?.label || v || '-';
const levelTag = (l?: string) => (l === 'STRATEGIC' ? 'danger' : l === 'CORE' ? 'warning' : 'info');
const qualTypeLabel = (t?: string) => ({ LICENSE: '营业执照', CERT: '资质证明', OTHER: '其他' })[t || ''] || t || '-';
const coopTypeLabel = (t?: string) => ({ STATUS: '状态变更', TASK: '任务', DELIVERY: '交付', ACCEPT: '验收', RATING: '评级', CONTRIBUTION: '贡献' })[t || ''] || t || '-';
const coopTone = (t?: string) => (t === 'RATING' ? 'warning' : t === 'CONTRIBUTION' ? 'success' : t === 'STATUS' ? 'info' : 'primary');

const { loading, rows, total, pageNum, pageSize, query, load, search, reset, onSortChange, buildParams } = usePageList<TsPartnerQuery, TsPartnerVo>({
  fetcher: listPartner,
  initialQuery: () => ({ keyword: '', partnerLevels: [], coopStatusList: [], role: '', expiringOnly: false }),
  sortable: ['partnerName', 'partnerLevel', 'coopStatus', 'ratingScore', 'qualExpireDate', 'lastCoopTime', 'createTime']
});

// ---------------------------------------------------------------- 统计卡（基于当前空间全量，一次拉 100 条近似）
const stats = reactive({ total: 0, active: 0, strategic: 0, expiring: 0 });
const cards = computed(() => [
  { label: '伙伴总数', value: stats.total, warn: false },
  { label: '合作中', value: stats.active, warn: false },
  { label: '战略 / 核心伙伴', value: stats.strategic, warn: false },
  { label: '资质到期预警', value: stats.expiring, warn: stats.expiring > 0 }
]);
const loadStats = async () => {
  const res = await listPartner({ pageNum: 1, pageSize: 100 });
  const all = res.rows || [];
  stats.total = res.total || 0;
  stats.active = all.filter((p) => p.coopStatus === 'ACTIVE').length;
  stats.strategic = all.filter((p) => p.partnerLevel !== 'NORMAL').length;
  stats.expiring = all.filter((p) => p.qualStatus && p.qualStatus !== 'VALID').length;
};
onMounted(loadStats);

// ---------------------------------------------------------------- 详情 / 查看完整
const detail = reactive<{ visible: boolean; tab: string; data?: TsPartnerVo }>({ visible: false, tab: 'basic' });
const full = reactive<{ loading: boolean; data?: TsPartnerContactVo }>({ loading: false });
const expiringCount = computed(() => (detail.data?.qualifications || []).filter((q) => q.status && q.status !== 'VALID').length);
const qualRowClass = ({ row }: { row: { status?: string } }) => (row.status === 'EXPIRED' ? 'row-expired' : row.status === 'EXPIRING' ? 'row-expiring' : '');
const openDetail = async (row: TsPartnerVo) => {
  detail.data = (await getPartner(row.partnerId)).data;
  detail.tab = 'basic';
  full.data = undefined;
  detail.visible = true;
};
const viewFull = async () => {
  if (!detail.data || full.data) return;
  full.loading = true;
  try {
    full.data = (await getPartnerFull(detail.data.partnerId)).data;
    ElMessage.success('已显示完整联系方式，本次查看已留痕');
  } finally {
    full.loading = false;
  }
};

// ---------------------------------------------------------------- 编辑
const editRef = ref<FormInstance>();
const edit = reactive<{ visible: boolean; saving: boolean; data: TsPartnerBo; tags: string[] }>({ visible: false, saving: false, data: { partnerId: '' }, tags: [] });
const editRules: FormRules = {
  contactPhone: [{ pattern: /^$|^1\d{10}$/, message: '手机号须为 11 位', trigger: 'blur' }],
  contactEmail: [{ type: 'email', message: '邮箱格式不正确', trigger: 'blur' }]
};
const userOptions = ref<TsUserOptionVo[]>([]);
const userLoading = ref(false);
const searchUsers = async (kw: string) => {
  userLoading.value = true;
  try {
    userOptions.value = (await searchUserOptions({ keyword: kw, limit: 20 })).data || [];
  } finally {
    userLoading.value = false;
  }
};
const onManagerChange = (uid: number | string) => {
  const u = userOptions.value.find((x) => x.userId === uid);
  edit.data.managerName = u?.nickName;
};
const openEdit = async (row: TsPartnerVo) => {
  const d = (await getPartner(row.partnerId)).data;
  edit.data = {
    partnerId: d.partnerId, displayName: d.displayName, managerUserId: d.managerUserId, managerName: d.managerName, contactName: d.contactName,
    contactPhone: '', contactEmail: '', regionCity: d.regionCity, registerAddress: d.registerAddress, intro: d.intro, remark: d.remark
  };
  edit.tags = (d.capabilityTags || '').split(',').filter(Boolean);
  if (d.managerUserId) userOptions.value = [{ userId: d.managerUserId, nickName: d.managerName || '', userName: '' }];
  edit.visible = true;
};
const saveEdit = async () => {
  await editRef.value?.validate();
  edit.saving = true;
  try {
    const bo: TsPartnerBo = { ...edit.data, capabilityTags: edit.tags.join(',') };
    // 脱敏字段留空表示不修改
    if (!bo.contactPhone) delete bo.contactPhone;
    if (!bo.contactEmail) delete bo.contactEmail;
    await editPartner(bo);
    ElMessage.success('已保存');
    edit.visible = false;
    load();
    if (detail.visible && detail.data) detail.data = (await getPartner(detail.data.partnerId)).data;
  } finally {
    edit.saving = false;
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
    loadStats();
  } finally {
    level.saving = false;
  }
};

// ---------------------------------------------------------------- 导出
const handleExport = () => {
  const p = buildParams() as Record<string, any>;
  Object.keys(p).forEach((k) => Array.isArray(p[k]) && (p[k] = p[k].join(',')));
  proxy?.download('/trustspace/partner/export', p, `伙伴名单_${new Date().getTime()}.xlsx`);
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
.stat-card {
  &__label { font-size: 13px; color: #8c8c8c; }
  &__value { margin-top: 6px; font-size: 24px; font-weight: 600; color: #262626; }
  &--warn &__value { color: #f56c6c; }
}
.link { cursor: pointer; color: #262626; &:hover { color: var(--el-color-primary); } }
.font-600 { font-weight: 600; }
.text-12px { font-size: 12px; }
.text-16px { font-size: 16px; }
:deep(.row-expiring) td { background: #fdf6ec !important; color: #e6a23c; }
:deep(.row-expired) td { background: #fef0f0 !important; color: #f56c6c; }
</style>
