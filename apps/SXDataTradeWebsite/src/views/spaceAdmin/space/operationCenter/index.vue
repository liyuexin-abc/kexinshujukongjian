<!--
  标题：      spaceAdmin/space/operationCenter/index.vue
  功能：      P05 子空间运营中心：顶部空间切换器（useSpaceStore.setCurrentSpace）；空间概览卡（成员 / 资源 / 产品 / 伙伴 / 需求 / 待审批 / 我的待办，可跳转）；
              成员管理（新增 = searchUserOptions 选人 + 角色；停用 / 启用 / 移除；负责人行按钮禁用）；行业预置模板只读浏览。
  说明：      数据来源 GET /trustspace/space/opcenter/overview、/trustspace/space/member/*、/trustspace/space/templates；空间列表由 permission.ts 登录后自动加载，页面不再自行加载。
  当前版本：   2.0
  创建信息：   AI研发（W1） 2026-12-12
-->
<template>
  <div class="list-page p-4">
    <div class="page-head">
      <div>
        <div class="page-head__title">子空间运营中心</div>
        <div class="page-head__desc">查看当前空间建设概况，维护空间成员与角色，浏览行业预置模板。</div>
      </div>
      <div class="flex items-center gap-2">
        <span class="text-sm text-gray-500">当前空间</span>
        <el-select :model-value="spaceStore.currentSpaceId" placeholder="选择空间" style="width: 220px" @change="onSwitch">
          <el-option v-for="s in spaceStore.mySpaces" :key="s.spaceId" :label="s.spaceName" :value="String(s.spaceId)">
            <span class="flex items-center gap-2"><span class="dotc" :style="{ background: industryOf(s.industryCode)?.color }" />{{ s.spaceName }}<span class="text-xs text-gray-400 ml-auto">{{ s.spaceCode }}</span></span>
          </el-option>
        </el-select>
        <el-button v-if="ov?.space?.portalUrl" icon="Link" @click="openPortal">访问门户</el-button>
        <el-button v-hasPermi="['ts:portalConfig:list']" icon="Edit" @click="router.push('/space-admin/space/portal-config')">门户配置</el-button>
      </div>
    </div>

    <div v-loading="loading">
      <!-- 空间概览 -->
      <el-card v-if="ov" shadow="never" class="mb-4">
        <div class="flex items-center gap-3 mb-3">
          <span class="dotc" style="width: 14px; height: 14px" :style="{ background: ov.space.themeColor || industryOf(ov.space.industryCode)?.color }" />
          <b class="text-lg">{{ ov.space.spaceName }}</b>
          <el-tag size="small" effect="plain">{{ ov.space.spaceCode }}</el-tag>
          <span :class="pillClass(ov.space.status)">{{ dictLabel(ts_space_status, ov.space.status) }}</span>
          <span class="text-sm text-gray-500">负责人：{{ ov.space.ownerName || '—' }} {{ ov.space.ownerPhone || '' }}</span>
          <span class="text-sm text-gray-500">生效：{{ fmtDate(ov.space.effectiveTime) }}</span>
          <span class="flex-1" />
          <span class="text-sm text-gray-500">建设进度</span>
          <el-progress :percentage="Math.round(((ov.space.progressCount || 0) / 3) * 100)" :stroke-width="10" style="width: 160px" />
        </div>
        <div class="stat-grid">
          <div v-for="c in cards" :key="c.key" class="stat-card stat-card--clickable" @click="c.to && router.push(c.to)">
            <div class="stat-card__label">{{ c.label }}</div>
            <div class="stat-card__value">{{ c.value }}<span class="stat-card__unit">{{ c.unit }}</span></div>
            <div class="stat-card__hint">{{ c.hint }}</div>
          </div>
        </div>
      </el-card>

      <el-tabs v-model="tab">
        <!-- 成员管理 -->
        <el-tab-pane :label="`空间成员 (${members.length})`" name="members">
          <el-card shadow="never">
            <div class="table-toolbar">
              <el-input v-model="mq.keyword" placeholder="按姓名搜索" clearable maxlength="30" style="width: 180px" @keyup.enter="loadMembers" @clear="loadMembers" />
              <el-select v-model="mq.memberRole" clearable placeholder="全部角色" style="width: 140px" class="ml-2" @change="loadMembers">
                <el-option v-for="r in ts_member_role" :key="r.value" :label="r.label" :value="r.value" />
              </el-select>
              <el-button class="ml-2" icon="Search" @click="loadMembers">查询</el-button>
              <span class="flex-1" />
              <el-button v-hasPermi="['ts:opCenter:member']" type="primary" icon="Plus" :disabled="!editable" @click="openAdd">新增成员</el-button>
            </div>
            <el-table v-loading="mLoading" :data="members" border row-key="memberId">
              <el-table-column prop="userName" label="姓名" min-width="140">
                <template #default="{ row }">{{ row.userName }}<el-tag v-if="row.owner" size="small" type="warning" effect="plain" class="ml-2">空间负责人</el-tag></template>
              </el-table-column>
              <el-table-column prop="deptName" label="部门" min-width="140"><template #default="{ row }">{{ row.deptName || '—' }}</template></el-table-column>
              <el-table-column prop="phone" label="手机号" width="130"><template #default="{ row }">{{ row.phone || '—' }}</template></el-table-column>
              <el-table-column prop="memberRole" label="成员角色" width="120">
                <template #default="{ row }"><el-tag size="small" :type="roleTagType(row.memberRole)">{{ dictLabel(ts_member_role, row.memberRole) }}</el-tag></template>
              </el-table-column>
              <el-table-column prop="status" label="状态" width="90">
                <template #default="{ row }"><span :class="row.status === '0' ? 'status-pill status-pill--processing' : 'status-pill status-pill--canceled'">{{ row.status === '0' ? '正常' : '已停用' }}</span></template>
              </el-table-column>
              <el-table-column prop="joinTime" label="加入时间" width="150"><template #default="{ row }">{{ fmtTime(row.joinTime) }}</template></el-table-column>
              <el-table-column prop="remark" label="备注" min-width="140" show-overflow-tooltip><template #default="{ row }">{{ row.remark || '—' }}</template></el-table-column>
              <el-table-column label="操作" width="150" fixed="right">
                <template #default="{ row }">
                  <el-tooltip :disabled="!row.owner" content="空间负责人不可停用 / 移除" placement="top">
                    <span>
                      <el-button v-hasPermi="['ts:opCenter:member']" link :type="row.status === '0' ? 'warning' : 'success'" :disabled="row.owner || !editable" @click="handleToggle(row)">
                        {{ row.status === '0' ? '停用' : '启用' }}
                      </el-button>
                      <el-button v-hasPermi="['ts:opCenter:member']" link type="danger" :disabled="row.owner || !editable" @click="handleRemove(row)">移除</el-button>
                    </span>
                  </el-tooltip>
                </template>
              </el-table-column>
            </el-table>
          </el-card>
        </el-tab-pane>

        <!-- 预置模板（只读） -->
        <el-tab-pane label="行业预置模板" name="templates">
          <div class="card-grid" style="grid-template-columns: repeat(auto-fill, minmax(280px, 1fr))">
            <div v-for="t in templates" :key="t.templateCode" class="obj-card" :class="{ 'obj-card--current': t.templateCode === ov?.space?.templateCode }" style="cursor: default">
              <div class="obj-card__title">
                <span class="dotc" :style="{ background: t.themeColor }" />
                <span>{{ t.industryName }}</span>
                <el-tag size="small" effect="plain">{{ t.templateCode }}</el-tag>
                <el-tag v-if="t.templateCode === ov?.space?.templateCode" size="small" type="success">当前空间</el-tag>
              </div>
              <div class="obj-card__desc">默认标题：{{ t.defaultTitle || '—' }}</div>
              <div class="obj-card__meta">
                <span>主题色 {{ t.themeColor }}</span>
                <span>栏目 {{ parseColumns(t.defaultColumns).length }} 个</span>
              </div>
              <div class="obj-card__foot">
                <span class="flex flex-wrap gap-1">
                  <el-tag v-for="c in parseColumns(t.defaultColumns)" :key="c" size="small" type="info" effect="plain">{{ c }}</el-tag>
                </span>
              </div>
              <div v-if="t.industryTags" class="text-xs text-gray-400 mt-2">标签：{{ t.industryTags }}</div>
            </div>
          </div>
        </el-tab-pane>

        <!-- 咨询 / 订购意向（R5 台账 W2-R4-6：只读 W2 的 ts_portal_consult，运营回复仅写 reply_content / reply_time / status） -->
        <el-tab-pane v-if="checkPermi(['ts:opCenter:consult'])" name="consults">
          <template #label>咨询 / 订购意向<el-badge v-if="cPending" :value="cPending" class="ml-1" type="warning" /></template>
          <div class="table-toolbar consult-toolbar">
            <el-select v-model="cq.consultType" placeholder="类型" clearable style="width: 150px" @change="cSearch">
              <el-option v-for="o in ts_consult_type" :key="o.value" :label="o.label" :value="o.value" />
            </el-select>
            <el-select v-model="cq.status" placeholder="状态" clearable style="width: 130px" @change="cSearch">
              <el-option v-for="o in ts_consult_status" :key="o.value" :label="o.label" :value="o.value" />
            </el-select>
            <el-input v-model="cq.keyword" placeholder="对象名称 / 内容" clearable maxlength="50" style="width: 220px" @keyup.enter="cSearch" @clear="cSearch" />
            <el-button icon="Search" @click="cSearch">查询</el-button>
            <el-button icon="Refresh" @click="cReset">重置</el-button>
          </div>
          <el-table v-loading="cLoading" :data="cRows" border row-key="consultId" class="consult-table" @sort-change="cSort">
            <el-table-column prop="consultType" label="类型" width="130">
              <template #default="{ row }"><el-tag size="small" :type="row.consultType === 'ORDER' ? 'warning' : 'info'">{{ dictLabel(ts_consult_type, row.consultType) }}</el-tag></template>
            </el-table-column>
            <el-table-column prop="objName" label="对象" min-width="180" show-overflow-tooltip>
              <template #default="{ row }"><span class="text-xs text-gray-400 mr-1">{{ objTypeLabel(row.objType) }}</span>{{ row.objName || '—' }}</template>
            </el-table-column>
            <el-table-column label="联系人" width="170">
              <template #default="{ row }">{{ row.consultName || '—' }}<span v-if="row.consultPhone" class="text-xs text-gray-400 ml-1">{{ row.consultPhone }}</span></template>
            </el-table-column>
            <el-table-column prop="content" label="内容" min-width="240" show-overflow-tooltip />
            <el-table-column prop="status" label="状态" width="100" sortable="custom">
              <template #default="{ row }"><span :class="pillClass(row.status)">{{ dictLabel(ts_consult_status, row.status) }}</span></template>
            </el-table-column>
            <el-table-column prop="createTime" label="时间" width="150" sortable="custom"><template #default="{ row }">{{ fmtTime(row.createTime) }}</template></el-table-column>
            <el-table-column label="操作" width="110" fixed="right">
              <template #default="{ row }">
                <el-button v-if="row.status === 'PENDING'" link type="primary" icon="ChatLineSquare" @click="openReply(row)">回复</el-button>
                <el-button v-else link type="info" icon="View" @click="openReply(row)">查看</el-button>
              </template>
            </el-table-column>
          </el-table>
          <pagination v-show="cTotal > 0" v-model:page="cPageNum" v-model:limit="cPageSize" :total="cTotal" @pagination="cLoad" />
        </el-tab-pane>
      </el-tabs>
    </div>

    <!-- 新增成员 -->
    <!-- 回复咨询 / 订购意向 -->
    <el-dialog v-model="reply.visible" :title="reply.row?.status === 'PENDING' ? '回复咨询 / 订购意向' : '咨询详情'" width="560px" destroy-on-close append-to-body class="consult-reply-dialog">
      <el-descriptions v-if="reply.row" :column="1" border size="small" class="mb-3">
        <el-descriptions-item label="类型">{{ dictLabel(ts_consult_type, reply.row.consultType) }}</el-descriptions-item>
        <el-descriptions-item label="对象">{{ objTypeLabel(reply.row.objType) }} · {{ reply.row.objName || '—' }}</el-descriptions-item>
        <el-descriptions-item label="联系人">{{ reply.row.consultName || '—' }} {{ reply.row.consultPhone || '' }}</el-descriptions-item>
        <el-descriptions-item label="内容">{{ reply.row.content }}</el-descriptions-item>
        <el-descriptions-item label="提交时间">{{ fmtTime(reply.row.createTime) }}</el-descriptions-item>
        <el-descriptions-item v-if="reply.row.status !== 'PENDING'" label="回复">{{ reply.row.replyContent || '—' }}<span class="text-xs text-gray-400 ml-2">{{ fmtTime(reply.row.replyTime) }}</span></el-descriptions-item>
      </el-descriptions>
      <el-form v-if="reply.row?.status === 'PENDING'" ref="replyFormRef" :model="reply" :rules="replyRules" label-width="70px">
        <el-form-item label="回复" prop="content">
          <el-input v-model="reply.content" type="textarea" :rows="4" maxlength="1000" show-word-limit placeholder="跟进结果 / 联系方式说明等（≤1000 字）" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="reply.visible = false">{{ reply.row?.status === 'PENDING' ? '取消' : '关闭' }}</el-button>
        <el-button v-if="reply.row?.status === 'PENDING'" type="primary" :loading="reply.saving" @click="submitReply">提交回复</el-button>
      </template>
    </el-dialog>

    <el-dialog v-model="add.visible" title="新增空间成员" width="520px" destroy-on-close append-to-body>
      <el-form ref="addFormRef" :model="add.form" :rules="addRules" label-width="90px">
        <el-form-item label="选择用户" prop="userId">
          <el-select v-model="add.form.userId" filterable remote :remote-method="searchUsers" :loading="userLoading" placeholder="输入姓名搜索" style="width: 100%">
            <el-option v-for="u in userOptions" :key="u.userId" :label="`${u.nickName}（${u.deptName || '—'}）`" :value="u.userId" />
          </el-select>
        </el-form-item>
        <el-form-item label="成员角色" prop="memberRole">
          <el-radio-group v-model="add.form.memberRole">
            <el-radio v-for="r in ts_member_role" :key="r.value" :value="r.value">{{ r.label }}</el-radio>
          </el-radio-group>
          <div class="text-xs text-gray-400 mt-1">空间管理员将自动获得平台「管理员」角色，可审批本空间上下架申请。</div>
        </el-form-item>
        <el-form-item label="备注" prop="remark"><el-input v-model="add.form.remark" maxlength="255" show-word-limit placeholder="可选" /></el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="add.visible = false">取消</el-button>
        <el-button type="primary" :loading="add.saving" @click="submitAdd">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts" name="SpaceOperationCenter">
import { searchUserOptions } from '@/api/trustspace/common';
import { addSpaceMember, getOpCenterOverview, listSpaceConsults, listSpaceMembers, removeSpaceMember, replySpaceConsult, toggleSpaceMember } from '@/api/trustspace/member';
import type { MemberRole, TsOpCenterOverviewVo, TsSpaceConsultQuery, TsSpaceConsultVo, TsSpaceMemberVo } from '@/api/trustspace/member/types';
import type { PageQuery } from '@/api/trustspace/types';
import { listSpaceTemplates } from '@/api/trustspace/space';
import type { TsSpaceTemplateVo } from '@/api/trustspace/space/types';
import type { TsUserOptionVo } from '@/api/trustspace/types';
import { SpaceStatus, industryOf, pillClass } from '@/enums/trustspace';
import { useConfirmAction, usePageList } from '@/hooks/trustspace';
import { checkPermi } from '@/utils/permission';
import { useSpaceStore } from '@/store/modules/space';
import { fmtDate, fmtTime } from '@/utils/trustspace/format';
import { ElMessage } from 'element-plus';
import type { FormInstance, FormRules } from 'element-plus';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_space_status, ts_member_role, ts_consult_type, ts_consult_status } = toRefs<any>(proxy?.useDict('ts_space_status', 'ts_member_role', 'ts_consult_type', 'ts_consult_status'));
const dictLabel = (dict: DictDataOption[] | undefined, v?: string | null) => dict?.find((o) => o.value === v)?.label ?? v ?? '—';
const router = useRouter();
const spaceStore = useSpaceStore();
const { run } = useConfirmAction();

const loading = ref(false);
const ov = ref<TsOpCenterOverviewVo | null>(null);
const tab = ref('members');
const editable = computed(() => ov.value?.space?.status === SpaceStatus.EFFECTIVE);

const cards = computed(() => {
  const o = ov.value;
  if (!o) return [];
  return [
    { key: 'member', label: '空间成员', value: o.memberCount, unit: '人', hint: '正常状态成员', to: '' },
    { key: 'resource', label: '在架资源', value: o.resourceCount, unit: '项', hint: '数据资源', to: '/space-admin/shelf/manage?objType=RESOURCE' },
    { key: 'product', label: '在架产品', value: o.productCount, unit: '项', hint: '数据产品', to: '/space-admin/shelf/manage?objType=PRODUCT' },
    { key: 'partner', label: '生态伙伴', value: o.partnerCount, unit: '家', hint: '合作中', to: '/space-admin/eco/partner' },
    { key: 'demand', label: '需求', value: o.demandCount, unit: '条', hint: '非草稿需求', to: '/space-admin/demand/pool' },
    { key: 'pendingShelf', label: '待审批上架', value: o.pendingShelfCount, unit: '条', hint: '资源 / 产品 / 需求', to: '/space-admin/shelf/audit' },
    { key: 'todo', label: '我的待办', value: o.pendingTodoCount, unit: '条', hint: '本空间', to: '/space-admin/workbench' }
  ];
});

const loadOverview = async () => {
  if (!spaceStore.currentSpaceId) return;
  loading.value = true;
  try {
    ov.value = (await getOpCenterOverview(spaceStore.currentSpaceId)).data;
  } finally {
    loading.value = false;
  }
};

// ---------------------------------------------------------------- 成员
const members = ref<TsSpaceMemberVo[]>([]);
const mLoading = ref(false);
const mq = reactive<{ keyword: string; memberRole: MemberRole | '' }>({ keyword: '', memberRole: '' });
const loadMembers = async () => {
  if (!spaceStore.currentSpaceId) return;
  mLoading.value = true;
  try {
    members.value = (await listSpaceMembers({ spaceId: spaceStore.currentSpaceId, keyword: mq.keyword || undefined, memberRole: mq.memberRole || undefined })).data || [];
  } finally {
    mLoading.value = false;
  }
};
const roleTagType = (r: MemberRole) => (r === 'SPACE_ADMIN' ? 'danger' : r === 'OPERATOR' ? 'primary' : 'info');
const refreshAll = async () => { await Promise.all([loadOverview(), loadMembers(), loadConsultPending(), tab.value === 'consults' ? cLoad() : Promise.resolve()]); };

const handleToggle = (row: TsSpaceMemberVo) => {
  const enable = row.status !== '0';
  run({ message: `确认${enable ? '启用' : '停用'}成员「${row.userName}」？${enable ? '' : '停用后该用户将不可见本空间。'}`, successText: enable ? '已启用' : '已停用' },
    () => toggleSpaceMember(row.memberId, enable), refreshAll);
};
const handleRemove = (row: TsSpaceMemberVo) => {
  run({ message: `确认移除成员「${row.userName}」？移除后该用户将不可见本空间。`, type: 'error', successText: '已移除', confirmButtonText: '移除' },
    () => removeSpaceMember(row.memberId), refreshAll);
};

const addFormRef = ref<FormInstance>();
const add = reactive<{ visible: boolean; saving: boolean; form: { userId?: number | string; memberRole: MemberRole; remark: string } }>({
  visible: false, saving: false, form: { userId: undefined, memberRole: 'OPERATOR', remark: '' }
});
const addRules: FormRules = {
  userId: [{ required: true, message: '请选择用户', trigger: 'change' }],
  memberRole: [{ required: true, message: '请选择成员角色', trigger: 'change' }]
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
const openAdd = () => {
  add.form = { userId: undefined, memberRole: 'OPERATOR', remark: '' };
  userOptions.value = [];
  add.visible = true;
  searchUsers('');
};
const submitAdd = async () => {
  await addFormRef.value?.validate();
  add.saving = true;
  try {
    await addSpaceMember({ spaceId: spaceStore.currentSpaceId, userId: add.form.userId!, memberRole: add.form.memberRole, remark: add.form.remark || undefined });
    ElMessage.success('成员已添加');
    add.visible = false;
    await refreshAll();
  } finally {
    add.saving = false;
  }
};

// ---------------------------------------------------------------- 咨询 / 订购意向（R5）
const OBJ_TYPE_LABEL: Record<string, string> = { PRODUCT: '产品', RESOURCE: '资源', DEMAND: '需求', PARTNER: '数商' };
const objTypeLabel = (t?: string) => (t ? OBJ_TYPE_LABEL[t] || t : '');
const { loading: cLoading, rows: cRows, total: cTotal, pageNum: cPageNum, pageSize: cPageSize, query: cq, load: cLoad, search: cSearch, reset: cReset, onSortChange: cSort } =
  usePageList<TsSpaceConsultQuery & PageQuery, TsSpaceConsultVo>({
    fetcher: (q) => listSpaceConsults({ ...q, spaceId: spaceStore.currentSpaceId || undefined }),
    initialQuery: () => ({ consultType: '', status: '', keyword: '' }) as any,
    sortable: ['createTime', 'replyTime', 'status'],
    immediate: false
  });
const cPending = ref(0);
const loadConsultPending = async () => {
  if (!spaceStore.currentSpaceId || !checkPermi(['ts:opCenter:consult'])) { cPending.value = 0; return; }
  try {
    const res: any = await listSpaceConsults({ pageNum: 1, pageSize: 1, status: 'PENDING', spaceId: spaceStore.currentSpaceId });
    cPending.value = res.total || 0;
  } catch { cPending.value = 0; }
};
const replyFormRef = ref<FormInstance>();
const reply = reactive<{ visible: boolean; saving: boolean; row: TsSpaceConsultVo | null; content: string }>({ visible: false, saving: false, row: null, content: '' });
const replyRules: FormRules = { content: [{ required: true, message: '请填写回复内容', trigger: 'blur' }, { max: 1000, message: '回复 ≤1000 字', trigger: 'blur' }] };
const openReply = (row: TsSpaceConsultVo) => { reply.row = row; reply.content = ''; reply.visible = true; };
const submitReply = async () => {
  await replyFormRef.value?.validate();
  if (!reply.row) return;
  reply.saving = true;
  try {
    await replySpaceConsult(reply.row.consultId, reply.content.trim());
    ElMessage.success('已回复');
    reply.visible = false;
    await Promise.all([cLoad(), loadConsultPending()]);
  } finally {
    reply.saving = false;
  }
};
watch(tab, (t) => { if (t === 'consults' && !cRows.value.length) cLoad(); });

// ---------------------------------------------------------------- 模板 / 切换 / 门户
const templates = ref<TsSpaceTemplateVo[]>([]);
const parseColumns = (json?: string): string[] => {
  if (!json) return [];
  try {
    const arr = JSON.parse(json);
    return Array.isArray(arr) ? arr.map((c: any) => c?.name || c?.label || c?.code).filter(Boolean) : [];
  } catch {
    return [];
  }
};
const onSwitch = (id: string) => { spaceStore.setCurrentSpace(id); };
const openPortal = () => { if (ov.value?.space?.portalUrl) window.open(ov.value.space.portalUrl, '_blank'); };

watch(() => spaceStore.currentSpaceId, () => refreshAll());

onMounted(async () => {
  templates.value = (await listSpaceTemplates()).data || [];
  await refreshAll();
});
</script>

<style lang="scss" scoped>
.stat-grid { display: grid; grid-template-columns: repeat(7, 1fr); gap: 12px; }
.obj-card--current { box-shadow: 0 0 0 2px var(--el-color-success) inset; }
.consult-toolbar { display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 12px; }
</style>
