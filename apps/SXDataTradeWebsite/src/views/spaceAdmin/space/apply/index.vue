<!--
  标题：      spaceAdmin/space/apply/index.vue
  功能：      P03 空间创建申请（行业空间端 · 行业空间管理）
  说明：      列表（状态 pill / 本人申请过滤）+ 发起/编辑申请弹窗（表单 + 行业模板带出主题色 + 附件 FileUpload，草稿/提交）
              + 详情/审核弹窗（四步进度条 + 描述 + 附件 + 流转日志 + 审核通过/驳回/撤回）。
              URL ?action=create 直接打开新建弹窗（P02「发起申请」跳转）。作为黄金样板：Worker 的审批类页面请复制本页结构。
  当前版本：   2.0
  创建信息：   AI研发 2026-12-11
-->
<template>
  <div class="list-page p-4">
    <div class="page-head">
      <div>
        <div class="page-head__title">空间创建申请</div>
        <div class="page-head__desc">审核通过后自动完成：①子空间档案创建 ②门户站点开通 ③运营中心开通并授予空间管理员角色。</div>
      </div>
      <el-button v-hasPermi="['ts:spaceApply:add']" type="primary" icon="Plus" @click="openForm()">发起申请</el-button>
    </div>

    <el-card shadow="never" class="query-card mb-4">
      <el-form :model="query" inline label-width="80px" @submit.prevent="search">
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="空间名称 / 编码 / 申请编号" clearable style="width: 220px" @keyup.enter="search" /></el-form-item>
        <el-form-item label="申请状态">
          <el-select v-model="query.applyStatusList" multiple collapse-tags clearable placeholder="全部" style="width: 200px">
            <el-option v-for="d in ts_space_apply_status" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="申请时间">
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
      <el-table v-loading="loading" :data="rows" border>
        <el-table-column prop="applyNo" label="申请编号" width="180" fixed="left" />
        <el-table-column prop="spaceName" label="子空间名称" min-width="180">
          <template #default="{ row }"><b class="link" @click="openDetail(row)">{{ row.spaceName }}</b></template>
        </el-table-column>
        <el-table-column prop="spaceCode" label="空间标识" width="100" />
        <el-table-column prop="industryName" label="行业" width="100" />
        <el-table-column prop="operatorSubject" label="运营主体" min-width="160" show-overflow-tooltip />
        <el-table-column prop="ownerName" label="空间负责人" width="110" />
        <el-table-column prop="createByName" label="申请人" width="100" />
        <el-table-column prop="submitTime" label="申请时间" width="170">
          <template #default="{ row }">{{ parseTime(row.submitTime || row.createTime, '{y}-{m}-{d} {h}:{i}') }}</template>
        </el-table-column>
        <el-table-column prop="applyStatus" label="状态" width="100">
          <template #default="{ row }"><span :class="pillClass(row.applyStatus)">{{ dictLabel(ts_space_apply_status, row.applyStatus) }}</span></template>
        </el-table-column>
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
            <el-button v-if="row.applyStatus === SpaceApplyStatus.PENDING" v-hasPermi="['ts:spaceApply:approve']" type="primary" link @click="openDetail(row)">审核</el-button>
            <el-button v-else type="primary" link @click="openDetail(row)">详情</el-button>
            <el-button v-if="row.canEdit" type="primary" link @click="openForm(row)">编辑</el-button>
            <el-button v-if="row.canWithdraw" type="warning" link @click="handleWithdraw(row)">撤回</el-button>
            <el-button v-if="row.canEdit" type="danger" link @click="handleRemove(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
    </el-card>

    <!-- 发起 / 编辑申请 -->
    <el-dialog v-model="form.visible" :title="form.data.applyId ? '编辑申请' : '发起子空间创建申请'" width="760px" destroy-on-close append-to-body>
      <el-alert type="info" :closable="false" show-icon class="mb-4" title="申请审核通过后，系统将自动创建该子空间的门户站点与配套运营中心，并授予空间负责人「管理员」角色。" />
      <el-form ref="formRef" :model="form.data" :rules="rules" label-width="110px">
        <el-row :gutter="16">
          <el-col :span="12"><el-form-item label="行业类别" prop="industryCode">
            <el-select v-model="form.data.industryCode" placeholder="选择后带出模板与主题色" @change="onIndustryChange">
              <el-option v-for="t in templates" :key="t.templateCode" :label="t.industryName" :value="t.industryCode">
                <span class="flex items-center gap-2"><span class="dotc" :style="{ background: t.themeColor }" />{{ t.industryName }}</span>
              </el-option>
            </el-select>
          </el-form-item></el-col>
          <el-col :span="12"><el-form-item label="主题色" prop="themeColor"><el-color-picker v-model="form.data.themeColor" /><span class="ml-2 text-gray-400">{{ form.data.themeColor }}</span></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="子空间名称" prop="spaceName"><el-input v-model="form.data.spaceName" maxlength="30" show-word-limit placeholder="如：能源化工可信数据空间" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="空间标识" prop="spaceCode"><el-input v-model="form.data.spaceCode" maxlength="20" placeholder="4–20 位大写字母/数字，如 CHEM" @input="(v: string) => (form.data.spaceCode = v.toUpperCase())" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="门户标题" prop="portalTitle"><el-input v-model="form.data.portalTitle" maxlength="20" placeholder="默认同空间名称" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="运营主体" prop="operatorSubject"><el-input v-model="form.data.operatorSubject" maxlength="100" placeholder="负责子空间日常运营的主体" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="空间负责人" prop="ownerUserId">
            <el-select v-model="form.data.ownerUserId" filterable remote :remote-method="searchUsers" :loading="userLoading" placeholder="输入姓名搜索" @change="onOwnerChange">
              <el-option v-for="u in userOptions" :key="u.userId" :label="`${u.nickName}（${u.userName}）`" :value="u.userId" />
            </el-select>
          </el-form-item></el-col>
          <el-col :span="12"><el-form-item label="负责人手机" prop="ownerPhone"><el-input v-model="form.data.ownerPhone" maxlength="11" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="计划开通日期" prop="plannedOpenDate"><el-date-picker v-model="form.data.plannedOpenDate" type="date" value-format="YYYY-MM-DD" style="width: 100%" /></el-form-item></el-col>
          <el-col :span="24"><el-form-item label="空间标语" prop="intro"><el-input v-model="form.data.intro" maxlength="60" show-word-limit placeholder="展示在门户首页的一句话标语" /></el-form-item></el-col>
          <el-col :span="24"><el-form-item label="空间定位与说明" prop="positioning"><el-input v-model="form.data.positioning" type="textarea" :rows="3" maxlength="500" show-word-limit placeholder="说明子空间的服务对象、主要数据来源与运营规划…" /></el-form-item></el-col>
          <el-col :span="24"><el-form-item label="附件" prop="attachmentOssIds"><file-upload v-model="form.attachments" :limit="5" :file-size="20" :file-type="['pdf', 'doc', 'docx', 'png', 'jpg']" /></el-form-item></el-col>
        </el-row>
      </el-form>
      <template #footer>
        <el-button @click="form.visible = false">取消</el-button>
        <el-button v-hasPermi="['ts:spaceApply:edit']" :loading="form.saving" @click="save(true)">保存草稿</el-button>
        <el-button type="primary" :loading="form.saving" @click="save(false)">提交申请</el-button>
      </template>
    </el-dialog>

    <!-- 详情 / 审核 -->
    <el-dialog v-model="detail.visible" :title="`空间创建申请 · ${detail.data?.applyNo || ''}`" width="820px" destroy-on-close append-to-body>
      <template v-if="detail.data">
        <el-steps :active="stepActive" :process-status="detail.data.applyStatus === SpaceApplyStatus.REJECTED ? 'error' : 'process'" finish-status="success" align-center class="mb-4">
          <el-step title="提交申请" :description="parseTime(detail.data.submitTime, '{y}-{m}-{d} {h}:{i}') || ''" />
          <el-step title="平台审核" :description="detail.data.auditUserName ? `${detail.data.auditUserName} ${parseTime(detail.data.auditTime, '{y}-{m}-{d} {h}:{i}')}` : ''" />
          <el-step title="开通门户" />
          <el-step title="开通运营中心" />
        </el-steps>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="子空间名称">{{ detail.data.spaceName }}</el-descriptions-item>
          <el-descriptions-item label="空间标识">{{ detail.data.spaceCode }}</el-descriptions-item>
          <el-descriptions-item label="行业类别">{{ detail.data.industryName }}</el-descriptions-item>
          <el-descriptions-item label="状态"><span :class="pillClass(detail.data.applyStatus)">{{ dictLabel(ts_space_apply_status, detail.data.applyStatus) }}</span></el-descriptions-item>
          <el-descriptions-item label="运营主体">{{ detail.data.operatorSubject || '-' }}</el-descriptions-item>
          <el-descriptions-item label="空间负责人">{{ detail.data.ownerName }} {{ detail.data.ownerPhone }}</el-descriptions-item>
          <el-descriptions-item label="计划开通">{{ detail.data.plannedOpenDate || '-' }}</el-descriptions-item>
          <el-descriptions-item label="主题色"><span class="flex items-center gap-2"><span class="dotc" :style="{ background: detail.data.themeColor }" />{{ detail.data.themeColor }}</span></el-descriptions-item>
          <el-descriptions-item label="空间标语" :span="2">{{ detail.data.intro || '-' }}</el-descriptions-item>
          <el-descriptions-item label="定位与说明" :span="2">{{ detail.data.positioning || '-' }}</el-descriptions-item>
          <el-descriptions-item label="附件" :span="2">
            <template v-if="detail.data.attachments?.length">
              <el-link v-for="a in detail.data.attachments" :key="a.attachmentId" type="primary" :href="a.url" target="_blank" class="mr-3">{{ a.fileName }}</el-link>
            </template>
            <span v-else>-</span>
          </el-descriptions-item>
          <el-descriptions-item v-if="detail.data.auditRemark" label="审核意见" :span="2">{{ detail.data.auditRemark }}</el-descriptions-item>
        </el-descriptions>
        <div class="mt-4 mb-2 font-600">流转记录</div>
        <el-timeline>
          <el-timeline-item v-for="l in detail.data.logs" :key="l.logId" :timestamp="parseTime(l.operateTime) || ''" placement="top">
            <b>{{ l.nodeName }}</b> · {{ l.operatorName }} <span class="text-gray-400">{{ l.fromStatus || '' }}{{ l.fromStatus ? ' → ' : '' }}{{ l.toStatus || '' }}</span>
            <div v-if="l.opinion" class="text-gray-500">{{ l.opinion }}</div>
          </el-timeline-item>
        </el-timeline>
        <el-form v-if="canAudit" :model="audit" class="mt-2">
          <el-form-item label="审核意见"><el-input v-model="audit.opinion" type="textarea" :rows="3" maxlength="200" show-word-limit placeholder="驳回时必填" /></el-form-item>
        </el-form>
      </template>
      <template #footer>
        <el-button @click="detail.visible = false">关闭</el-button>
        <template v-if="canAudit">
          <el-button type="danger" :loading="audit.saving" @click="doAudit(false)">驳回</el-button>
          <el-button type="primary" :loading="audit.saving" @click="doAudit(true)">审核通过</el-button>
        </template>
        <el-button v-else-if="detail.data?.canWithdraw" type="warning" @click="handleWithdraw(detail.data!)">撤回</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts" name="SpaceApply">
import {
  listSpaceApply,
  getSpaceApply,
  saveSpaceApplyDraft,
  submitSpaceApply,
  approveSpaceApply,
  rejectSpaceApply,
  withdrawSpaceApply,
  removeSpaceApply,
  listSpaceTemplates
} from '@/api/trustspace/space';
import type { TsSpaceApplyBo, TsSpaceApplyQuery, TsSpaceApplyVo, TsSpaceTemplateVo } from '@/api/trustspace/space/types';
import { SpaceApplyStatus, pillClass } from '@/enums/trustspace';
import { usePageList, useConfirmAction } from '@/hooks/trustspace';
import { parseTime } from '@/utils/ruoyi';
import { searchUserOptions } from '@/api/trustspace/common';
import type { TsUserOptionVo } from '@/api/trustspace/types';
import { useUserStore } from '@/store/modules/user';
import type { FormInstance, FormRules } from 'element-plus';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const route = useRoute();
const userStore = useUserStore();
const { ts_space_apply_status } = toRefs<any>(proxy?.useDict('ts_space_apply_status'));
const dictLabel = (opts: DictDataOption[] | undefined, v?: string) => opts?.find((o) => o.value === v)?.label || v || '-';

const dateRange = ref<string[]>([]);
const { loading, rows, total, pageNum, pageSize, query, load, search, reset } = usePageList<TsSpaceApplyQuery, TsSpaceApplyVo>({
  fetcher: (q) => listSpaceApply({ ...q, applyTimeFrom: dateRange.value?.[0], applyTimeTo: dateRange.value?.[1] ? dateRange.value[1] + ' 23:59:59' : undefined }),
  initialQuery: () => ({ keyword: '', applyStatusList: [], mineOnly: false })
});
const handleReset = () => {
  dateRange.value = [];
  reset();
};

// ---------------------------------------------------------------- 模板 / 用户
const templates = ref<TsSpaceTemplateVo[]>([]);
onMounted(async () => {
  templates.value = (await listSpaceTemplates()).data || [];
  if (route.query.action === 'create') openForm();
  // W1 R4：待办 / 消息直达 ?applyId=xxx → 自动打开详情审核弹窗（docs/00 四节遗留项；仅此一处改动）
  if (route.query.applyId) openDetail({ applyId: String(route.query.applyId) } as TsSpaceApplyVo);
});
const userOptions = ref<TsUserOptionVo[]>([]);
const userLoading = ref(false);
const searchUsers = async (kw: string) => {
  userLoading.value = true;
  try {
    const res = await searchUserOptions({ keyword: kw, withPhone: true, limit: 20 });
    userOptions.value = res.data || [];
  } finally {
    userLoading.value = false;
  }
};

// ---------------------------------------------------------------- 表单
const formRef = ref<FormInstance>();
const emptyForm = (): TsSpaceApplyBo => ({ spaceName: '', spaceCode: '', industryCode: '', templateCode: '', themeColor: '#177FFF', portalTitle: '', attachmentOssIds: [] });
const form = reactive<{ visible: boolean; saving: boolean; data: TsSpaceApplyBo; attachments: string }>({ visible: false, saving: false, data: emptyForm(), attachments: '' });
const rules: FormRules = {
  industryCode: [{ required: true, message: '请选择行业类别', trigger: 'change' }],
  spaceName: [{ required: true, message: '请输入空间名称', trigger: 'blur' }, { min: 2, max: 30, message: '2–30 字', trigger: 'blur' }],
  spaceCode: [{ required: true, message: '请输入空间标识', trigger: 'blur' }, { pattern: /^[A-Z0-9]{4,20}$/, message: '4–20 位大写字母与数字', trigger: 'blur' }],
  ownerUserId: [{ required: true, message: '请选择空间负责人', trigger: 'change' }],
  ownerPhone: [{ required: true, message: '请输入手机号', trigger: 'blur' }, { pattern: /^1\d{10}$/, message: '手机号须为 11 位', trigger: 'blur' }]
};
const onIndustryChange = (code: string) => {
  const t = templates.value.find((x) => x.industryCode === code);
  if (!t) return;
  form.data.templateCode = t.templateCode;
  form.data.themeColor = t.themeColor;
  if (!form.data.spaceName) form.data.spaceName = t.defaultTitle;
  if (!form.data.portalTitle) form.data.portalTitle = t.defaultTitle.slice(0, 20);
};
const onOwnerChange = (uid: number | string) => {
  const u = userOptions.value.find((x) => x.userId === uid);
  if (u) {
    form.data.ownerName = u.nickName;
    form.data.ownerPhone = u.phonenumber || form.data.ownerPhone;
  }
};
const openForm = async (row?: TsSpaceApplyVo) => {
  form.data = emptyForm();
  form.attachments = '';
  if (row) {
    const d = (await getSpaceApply(row.applyId)).data;
    form.data = { ...d, attachmentOssIds: (d.attachments || []).map((a) => a.ossId) } as TsSpaceApplyBo;
    form.attachments = (d.attachments || []).map((a) => a.ossId).join(',');
    if (d.ownerUserId) userOptions.value = [{ userId: d.ownerUserId, nickName: d.ownerName || '', userName: '' }];
  } else {
    userOptions.value = [{ userId: userStore.userId, nickName: userStore.nickname, userName: '' }];
  }
  form.visible = true;
};
const save = async (draft: boolean) => {
  if (!draft) await formRef.value?.validate();
  form.saving = true;
  try {
    form.data.attachmentOssIds = form.attachments ? form.attachments.split(',').filter(Boolean) : [];
    if (!form.data.portalTitle) form.data.portalTitle = form.data.spaceName.slice(0, 20);
    await (draft ? saveSpaceApplyDraft(form.data) : submitSpaceApply(form.data));
    ElMessage.success(draft ? '草稿已保存' : '申请已提交，等待平台审核');
    form.visible = false;
    load();
  } finally {
    form.saving = false;
  }
};

// ---------------------------------------------------------------- 详情 / 审核
const detail = reactive<{ visible: boolean; data?: TsSpaceApplyVo }>({ visible: false });
const audit = reactive({ opinion: '', saving: false });
const stepActive = computed(() => {
  const d = detail.data;
  if (!d) return 0;
  if (d.applyStatus === SpaceApplyStatus.APPROVED) return 4;
  if (d.applyStatus === SpaceApplyStatus.PENDING) return 1;
  if (d.applyStatus === SpaceApplyStatus.REJECTED) return 1;
  return 0;
});
const canAudit = computed(
  () => detail.data?.applyStatus === SpaceApplyStatus.PENDING && proxy?.$auth.hasPermi('ts:spaceApply:approve') && String(detail.data?.createBy) !== String(userStore.userId)
);
const openDetail = async (row: TsSpaceApplyVo) => {
  detail.data = (await getSpaceApply(row.applyId)).data;
  audit.opinion = '';
  detail.visible = true;
};
const doAudit = async (pass: boolean) => {
  if (!pass && !audit.opinion.trim()) return ElMessage.warning('驳回时请填写审核意见');
  if (pass) {
    try {
      await ElMessageBox.confirm('审核通过后将立即创建子空间、开通门户与运营中心，并授予负责人管理员角色，是否继续？', '确认通过', { type: 'warning' });
    } catch {
      return;
    }
  }
  audit.saving = true;
  try {
    const bo = { applyId: detail.data!.applyId, opinion: audit.opinion || undefined };
    await (pass ? approveSpaceApply(bo) : rejectSpaceApply(bo));
    ElMessage.success(pass ? '已通过，子空间已生效' : '已驳回');
    detail.visible = false;
    load();
  } finally {
    audit.saving = false;
  }
};

const { run } = useConfirmAction();
const handleWithdraw = (row: TsSpaceApplyVo) =>
  run({ message: `确定撤回申请「${row.spaceName}」？撤回后可编辑并重新提交。`, successText: '已撤回' }, () => withdrawSpaceApply(row.applyId), () => {
    detail.visible = false;
    load();
  });
const handleRemove = (row: TsSpaceApplyVo) => run({ message: `确定删除申请「${row.spaceName}」？`, successText: '已删除' }, () => removeSpaceApply(row.applyId), load);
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
.dotc { display: inline-block; width: 10px; height: 10px; border-radius: 50%; flex-shrink: 0; }
.link { cursor: pointer; color: #262626; &:hover { color: var(--el-color-primary); } }
.font-600 { font-weight: 600; }
</style>
