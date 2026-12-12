<!--
  标题：      spaceAdmin/shelf/components/ItemDetailDrawer.vue
  功能：      在架对象详情抽屉：在架信息 / 一期对象快照 / 最近一次申请与流转时间线 / 发起下架（在架且有权限）
  说明：      数据来源 GET /trustspace/shelf/item/{id}；下架 PUT /trustspace/shelf/item/{id}/off（生成 OFF 申请，审批通过后生效）；成功 emit('changed')。
  当前版本：   2.0
  创建信息：   AI研发（W1） 2026-12-12
-->
<template>
  <el-drawer :model-value="modelValue" size="760px" destroy-on-close @update:model-value="emit('update:modelValue', $event)">
    <template #header>
      <div class="flex items-center gap-2">
        <el-tag size="small" :type="d?.objType === 'PRODUCT' ? 'success' : 'primary'">{{ dictLabel(ts_shelf_obj_type, d?.objType) }}</el-tag>
        <b class="text-base">{{ d?.objName || '在架详情' }}</b>
        <span v-if="d" :class="pillClass(d.shelfStatus)">{{ dictLabel(ts_shelf_status, d.shelfStatus) }}</span>
      </div>
    </template>

    <div v-loading="loading">
      <template v-if="d">
        <el-descriptions :column="2" border size="small" class="mb-4">
          <el-descriptions-item label="对象编码">{{ d.objCode || '—' }}</el-descriptions-item>
          <el-descriptions-item label="所属主体">{{ d.subjectName || '—' }}</el-descriptions-item>
          <el-descriptions-item label="版本">{{ d.productVersion || '—' }}</el-descriptions-item>
          <el-descriptions-item label="上架人">{{ d.shelfUserName || '—' }}</el-descriptions-item>
          <el-descriptions-item label="上架时间">{{ fmtTime(d.shelfTime) }}</el-descriptions-item>
          <el-descriptions-item label="下架时间">{{ fmtTime(d.offTime) }}</el-descriptions-item>
          <el-descriptions-item label="上架说明" :span="2">{{ d.shelfDesc || '—' }}</el-descriptions-item>
        </el-descriptions>

        <el-tabs v-model="tab">
          <el-tab-pane label="一期对象快照" name="snapshot">
            <div v-if="!d.objSnapshot" class="empty-tip">一期对象不存在或已下架</div>
            <el-descriptions v-else :column="2" border size="small">
              <template v-if="d.objType === 'PRODUCT'">
                <el-descriptions-item label="产品名称">{{ snap.productName }}</el-descriptions-item>
                <el-descriptions-item label="产品编码">{{ snap.productCode }}</el-descriptions-item>
                <el-descriptions-item label="所属行业">{{ industryOf(snap.industryCode)?.name || snap.industryCode || '—' }}</el-descriptions-item>
                <el-descriptions-item label="交付方式">{{ dictLabel(ts_delivery_mode, snap.deliveryMode) }}</el-descriptions-item>
                <el-descriptions-item label="价格">{{ fmtPrice(snap.priceType, snap.price, snap.priceUnit) }}</el-descriptions-item>
                <el-descriptions-item label="交易量 / 交易额">{{ snap.tradeCount || 0 }} 笔 / {{ fmtAmount(snap.tradeAmount) }} 元</el-descriptions-item>
                <el-descriptions-item label="数据范围" :span="2">{{ snap.dataScope || '—' }}</el-descriptions-item>
                <el-descriptions-item label="规格说明" :span="2">{{ snap.specDesc || '—' }}</el-descriptions-item>
              </template>
              <template v-else>
                <el-descriptions-item label="资源名称">{{ snap.resourceName }}</el-descriptions-item>
                <el-descriptions-item label="资源编码">{{ snap.resourceCode }}</el-descriptions-item>
                <el-descriptions-item label="资源类型">{{ snap.resourceType || '—' }}</el-descriptions-item>
                <el-descriptions-item label="分类">{{ [snap.categoryL1, snap.categoryL2].filter(Boolean).join(' / ') || '—' }}</el-descriptions-item>
                <el-descriptions-item label="来源部门">{{ snap.sourceDept || '—' }}</el-descriptions-item>
                <el-descriptions-item label="安全等级">{{ snap.securityLevel || '—' }}</el-descriptions-item>
                <el-descriptions-item label="业务含义" :span="2">{{ snap.businessDesc || '—' }}</el-descriptions-item>
              </template>
            </el-descriptions>
          </el-tab-pane>
          <el-tab-pane label="最近申请与流转" name="apply">
            <div v-if="!d.lastApply" class="empty-tip">暂无申请记录</div>
            <template v-else>
              <el-descriptions :column="2" border size="small" class="mb-3">
                <el-descriptions-item label="申请编号">{{ d.lastApply.applyNo }}</el-descriptions-item>
                <el-descriptions-item label="申请类型"><el-tag size="small" :type="d.lastApply.applyType === 'OFF' ? 'danger' : 'success'" effect="plain">{{ dictLabel(ts_apply_type, d.lastApply.applyType) }}</el-tag></el-descriptions-item>
                <el-descriptions-item label="申请人">{{ d.lastApply.applicantName || '—' }}</el-descriptions-item>
                <el-descriptions-item label="审批状态"><span :class="pillClass(d.lastApply.auditStatus)">{{ dictLabel(ts_audit_status, d.lastApply.auditStatus) }}</span></el-descriptions-item>
                <el-descriptions-item v-if="d.lastApply.auditRemark" label="审批意见" :span="2">{{ d.lastApply.auditRemark }}</el-descriptions-item>
              </el-descriptions>
              <el-timeline v-if="d.logs?.length">
                <el-timeline-item v-for="l in d.logs" :key="l.logId" :timestamp="fmtTime(l.operateTime)" placement="top">
                  <b>{{ l.nodeName }}</b> · {{ l.operatorName || '系统' }}
                  <span class="text-gray-400 ml-1">{{ l.fromStatus || '' }}{{ l.fromStatus ? ' → ' : '' }}{{ l.toStatus || '' }}</span>
                  <div v-if="l.opinion" class="text-gray-500 text-sm">{{ l.opinion }}</div>
                </el-timeline-item>
              </el-timeline>
            </template>
          </el-tab-pane>
        </el-tabs>
      </template>
    </div>

    <template #footer>
      <div class="flex items-center">
        <span class="flex-1" />
        <el-button @click="emit('update:modelValue', false)">关闭</el-button>
        <el-button v-if="d?.canOff" v-hasPermi="['ts:shelf:offline']" type="danger" :loading="saving" @click="doOff">发起下架</el-button>
      </div>
    </template>
  </el-drawer>
</template>

<script setup lang="ts" name="ShelfItemDetailDrawer">
import { getShelfItem, offShelfItem } from '@/api/trustspace/shelf';
import type { TsShelfItemDetailVo } from '@/api/trustspace/shelf/types';
import { industryOf, pillClass } from '@/enums/trustspace';
import { fmtAmount, fmtPrice, fmtTime } from '@/utils/trustspace/format';
import { ElMessage, ElMessageBox } from 'element-plus';

const props = defineProps<{ modelValue: boolean; itemId?: number | string }>();
const emit = defineEmits<{ (e: 'update:modelValue', v: boolean): void; (e: 'changed'): void }>();

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_shelf_obj_type, ts_shelf_status, ts_apply_type, ts_audit_status, ts_delivery_mode } =
  toRefs<any>(proxy?.useDict('ts_shelf_obj_type', 'ts_shelf_status', 'ts_apply_type', 'ts_audit_status', 'ts_delivery_mode'));
const dictLabel = (dict: DictDataOption[] | undefined, v?: string | null) => dict?.find((o) => o.value === v)?.label ?? v ?? '—';

const loading = ref(false);
const saving = ref(false);
const d = ref<TsShelfItemDetailVo | null>(null);
const tab = ref('snapshot');
const snap = computed<Record<string, any>>(() => d.value?.objSnapshot || {});

const load = async () => {
  if (!props.itemId) return;
  loading.value = true;
  try {
    d.value = (await getShelfItem(props.itemId)).data;
    tab.value = 'snapshot';
  } finally {
    loading.value = false;
  }
};
watch(() => [props.modelValue, props.itemId], ([v]) => { if (v) load(); }, { immediate: true });

const doOff = async () => {
  if (!d.value) return;
  let reason = '';
  try {
    reason = ((await ElMessageBox.prompt('请填写下架原因（可选，≤300 字）', `发起下架「${d.value.objName}」`, {
      inputType: 'textarea', confirmButtonText: '提交下架申请', cancelButtonText: '取消', type: 'warning',
      inputValidator: (v: string) => (!v || v.length <= 300 ? true : '下架原因 ≤300 字')
    })) as { value: string }).value || '';
  } catch { return; }
  saving.value = true;
  try {
    await offShelfItem(d.value.itemId, reason.trim() || undefined);
    ElMessage.success('下架申请已提交，待审批通过后生效');
    emit('changed');
    emit('update:modelValue', false);
  } finally {
    saving.value = false;
  }
};
</script>
