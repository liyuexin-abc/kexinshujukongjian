<!--
  标题：      spaceAdmin/shelf/components/ApplyDetailDrawer.vue
  功能：      上下架申请详情抽屉：申请信息 / 一期对象快照（资源 / 产品）/ 流转时间线；审批人可通过 / 驳回（意见必填），本人可撤回。
  说明：      数据来源 GET /trustspace/shelf/apply/{id}（含 logs / objSnapshot / canAudit / canWithdraw）；P06 审批页与 P07 上架管理共用。
  当前版本：   2.0
  创建信息：   AI研发（W1） 2026-12-12
-->
<template>
  <el-drawer :model-value="modelValue" size="760px" destroy-on-close @update:model-value="emit('update:modelValue', $event)">
    <template #header>
      <div class="flex items-center gap-2">
        <el-tag size="small" :type="d?.objType === 'PRODUCT' ? 'success' : 'primary'" effect="plain">{{ dictLabel(ts_shelf_obj_type, d?.objType) }}</el-tag>
        <el-tag size="small" :type="d?.applyType === 'OFF' ? 'danger' : 'success'" effect="dark">{{ dictLabel(ts_apply_type, d?.applyType) }}</el-tag>
        <b class="text-base">{{ d?.objName || '申请详情' }}</b>
        <span v-if="d" :class="pillClass(d.auditStatus)">{{ auditLabel(d.auditStatus) }}</span>
      </div>
    </template>

    <div v-loading="loading">
      <template v-if="d">
        <el-steps :active="stepActive" :process-status="d.auditStatus === 'REJECTED' ? 'error' : 'process'" finish-status="success" align-center class="mb-4">
          <el-step title="提交申请" :description="`${d.applicantName || ''} ${fmtTime(d.applyTime)}`" />
          <el-step title="空间审批" :description="d.auditUserName ? `${d.auditUserName} ${fmtTime(d.auditTime)}` : '待审批'" />
          <el-step :title="d.applyType === 'OFF' ? '执行下架' : '发布到门户'" />
        </el-steps>

        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="申请编号">{{ d.applyNo }}</el-descriptions-item>
          <el-descriptions-item label="对象编码">{{ d.objCode || '—' }}</el-descriptions-item>
          <el-descriptions-item label="对象分类">{{ d.objCategory || '—' }}</el-descriptions-item>
          <el-descriptions-item label="所属主体">{{ d.subjectName || '—' }}</el-descriptions-item>
          <el-descriptions-item label="来源部门">{{ d.sourceDept || '—' }}</el-descriptions-item>
          <el-descriptions-item label="版本">{{ d.productVersion || '—' }}</el-descriptions-item>
          <el-descriptions-item label="申请人">{{ d.applicantName || '—' }} {{ d.applicantPhone || '' }}</el-descriptions-item>
          <el-descriptions-item label="申请时间">{{ fmtTime(d.applyTime) }}</el-descriptions-item>
          <el-descriptions-item label="上架说明" :span="2">{{ d.shelfDesc || '—' }}</el-descriptions-item>
          <el-descriptions-item v-if="d.auditRemark" label="审批意见" :span="2">{{ d.auditRemark }}</el-descriptions-item>
          <!-- R5 台账 W1-R4-3：证明材料（文件名 + 下载） -->
          <el-descriptions-item label="证明材料" :span="2">
            <template v-if="d.attachments?.length">
              <div class="proof-list">
                <el-link v-for="a in d.attachments" :key="a.attachmentId" type="primary" :href="a.url" target="_blank" :underline="false" class="proof-item" icon="Document">
                  {{ a.fileName }}<span v-if="a.fileSize" class="text-xs text-gray-400 ml-1">({{ fmtSize(a.fileSize) }})</span>
                </el-link>
              </div>
            </template>
            <span v-else class="text-gray-400">未提供</span>
          </el-descriptions-item>
        </el-descriptions>

        <div class="mt-4 mb-2 font-600">一期对象快照</div>
        <el-descriptions v-if="snap" :column="2" border size="small">
          <template v-if="d.objType === 'PRODUCT'">
            <el-descriptions-item label="产品名称">{{ snap.productName }}</el-descriptions-item>
            <el-descriptions-item label="产品类型">{{ snap.productType || '—' }}</el-descriptions-item>
            <el-descriptions-item label="交付方式">{{ snap.deliveryMode || '—' }}</el-descriptions-item>
            <el-descriptions-item label="价格">{{ fmtPrice(snap.priceType, snap.price, snap.priceUnit) }}</el-descriptions-item>
            <el-descriptions-item label="交易量 / 交易额">{{ snap.tradeCount || 0 }} 笔 / {{ fmtAmount(snap.tradeAmount) }} 元</el-descriptions-item>
            <el-descriptions-item label="一期更新">{{ fmtTime(snap.updateTime) }}</el-descriptions-item>
            <el-descriptions-item label="数据范围" :span="2">{{ snap.dataScope || '—' }}</el-descriptions-item>
            <el-descriptions-item label="规格说明" :span="2">{{ ellipsis(snap.specDesc, 200) || '—' }}</el-descriptions-item>
          </template>
          <template v-else>
            <el-descriptions-item label="资源名称">{{ snap.resourceName }}</el-descriptions-item>
            <el-descriptions-item label="资源类型">{{ snap.resourceType || '—' }}</el-descriptions-item>
            <el-descriptions-item label="分类">{{ [snap.categoryL1, snap.categoryL2].filter(Boolean).join(' / ') || '—' }}</el-descriptions-item>
            <el-descriptions-item label="安全等级">{{ snap.securityLevel || '—' }}</el-descriptions-item>
            <el-descriptions-item label="更新频率">{{ snap.updateFreq || '—' }}</el-descriptions-item>
            <el-descriptions-item label="数据规模">{{ snap.dataScaleDesc || snap.dataScale || '—' }}</el-descriptions-item>
            <el-descriptions-item label="业务含义" :span="2">{{ ellipsis(snap.businessDesc, 200) || '—' }}</el-descriptions-item>
          </template>
        </el-descriptions>
        <div v-else class="empty-tip" style="padding: 16px 0">一期对象不存在或已下架，无法获取快照</div>

        <div class="mt-4 mb-2 font-600">流转记录</div>
        <el-timeline v-if="d.logs?.length">
          <el-timeline-item v-for="l in d.logs" :key="l.logId" :timestamp="fmtTime(l.operateTime)" placement="top">
            <b>{{ l.nodeName }}</b> · {{ l.operatorName || '—' }}
            <span class="text-gray-400">{{ l.fromStatus || '' }}{{ l.fromStatus ? ' → ' : '' }}{{ l.toStatus || '' }}</span>
            <div v-if="l.opinion" class="text-gray-500">{{ l.opinion }}</div>
          </el-timeline-item>
        </el-timeline>
        <div v-else class="empty-tip" style="padding: 16px 0">暂无流转记录</div>

        <el-form v-if="d.canAudit" :model="audit" class="mt-2">
          <el-form-item label="审批意见"><el-input v-model="audit.remark" type="textarea" :rows="3" maxlength="500" show-word-limit placeholder="驳回时必填" /></el-form-item>
        </el-form>
      </template>
    </div>

    <template #footer>
      <div class="flex items-center justify-end gap-2">
        <el-button @click="emit('update:modelValue', false)">关闭</el-button>
        <template v-if="d?.canAudit">
          <el-button v-hasPermi="['ts:shelfAudit:reject']" type="danger" :loading="audit.saving" @click="doReject">驳回</el-button>
          <el-button v-hasPermi="['ts:shelfAudit:approve']" type="primary" :loading="audit.saving" @click="doApprove">审批通过</el-button>
        </template>
        <el-button v-else-if="d?.canWithdraw" type="warning" :loading="audit.saving" @click="doWithdraw">撤回申请</el-button>
      </div>
    </template>
  </el-drawer>
</template>

<script setup lang="ts" name="ShelfApplyDetailDrawer">
import { approveShelfApply, getShelfApply, rejectShelfApply, withdrawShelfApply } from '@/api/trustspace/shelf';
import type { TsShelfApplyDetailVo } from '@/api/trustspace/shelf/types';
import { pillClass } from '@/enums/trustspace';
import { ellipsis, fmtAmount, fmtPrice, fmtTime } from '@/utils/trustspace/format';
import { ElMessage, ElMessageBox } from 'element-plus';

const props = defineProps<{ modelValue: boolean; applyId?: number | string }>();
const emit = defineEmits<{ (e: 'update:modelValue', v: boolean): void; (e: 'changed'): void }>();

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_shelf_obj_type, ts_apply_type, ts_audit_status } = toRefs<any>(proxy?.useDict('ts_shelf_obj_type', 'ts_apply_type', 'ts_audit_status'));
const dictLabel = (dict: DictDataOption[] | undefined, v?: string | null) => dict?.find((o) => o.value === v)?.label ?? v ?? '—';
const auditLabel = (s?: string) => (s === 'WITHDRAWN' ? '已撤回' : dictLabel(ts_audit_status.value, s));

const loading = ref(false);
const d = ref<TsShelfApplyDetailVo | null>(null);
const snap = computed(() => (d.value?.objSnapshot as Record<string, any> | null) ?? null);
const audit = reactive({ remark: '', saving: false });
const stepActive = computed(() => {
  const s = d.value?.auditStatus;
  if (s === 'APPROVED') return 3;
  if (s === 'REJECTED') return 1;
  return 1;
});

const load = async () => {
  if (!props.applyId) return;
  loading.value = true;
  try {
    d.value = (await getShelfApply(props.applyId)).data;
    audit.remark = '';
  } finally {
    loading.value = false;
  }
};
watch(() => [props.modelValue, props.applyId], ([v]) => { if (v) load(); }, { immediate: true });

const finish = (msg: string) => {
  ElMessage.success(msg);
  emit('changed');
  emit('update:modelValue', false);
};
const doApprove = async () => {
  if (!d.value) return;
  audit.saving = true;
  try {
    await approveShelfApply({ applyId: d.value.applyId, remark: audit.remark || undefined });
    finish('审批通过');
  } finally {
    audit.saving = false;
  }
};
const doReject = async () => {
  if (!d.value) return;
  if (!audit.remark.trim()) {
    ElMessage.warning('驳回时审批意见必填');
    return;
  }
  audit.saving = true;
  try {
    await rejectShelfApply({ applyId: d.value.applyId, remark: audit.remark.trim() });
    finish('已驳回');
  } finally {
    audit.saving = false;
  }
};
const doWithdraw = async () => {
  if (!d.value) return;
  try {
    await ElMessageBox.confirm(`确定撤回申请「${d.value.applyNo}」？`, '提示', { type: 'warning' });
  } catch {
    return;
  }
  audit.saving = true;
  try {
    await withdrawShelfApply(d.value.applyId);
    finish('已撤回');
  } finally {
    audit.saving = false;
  }
};

const fmtSize = (n?: number) => (!n ? '' : n < 1024 * 1024 ? `${Math.max(1, Math.round(n / 1024))} KB` : `${(n / 1024 / 1024).toFixed(1)} MB`);
</script>

<style lang="scss" scoped>
.proof-list { display: flex; flex-wrap: wrap; gap: 4px 16px; }
.proof-item { max-width: 100%; }
.font-600 { font-weight: 600; }
</style>
