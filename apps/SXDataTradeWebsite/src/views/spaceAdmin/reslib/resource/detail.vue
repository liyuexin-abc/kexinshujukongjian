<!--
  标题：      spaceAdmin/reslib/resource/detail.vue
  功能：      P09 数据资源详情抽屉：基本信息 / 字段清单（>50 条虚拟滚动）/ 样例数据 / 关联产品（≤6，仅本空间在架）
  说明：      v-model 控制可见，resourceId 变化即加载 GET /trustspace/reslib/resource/{id}（后端埋访问点，仅本空间在架 ON 可见）。
  当前版本：   2.1
  创建信息：   AI研发 2026-12-11
  修改记录：   2026-12-13 v2.1 架构师 F-7：移除申请记录 / 便捷申请表单 / 预置到本空间（上架申请统一走 P07 候选）
-->
<template>
  <el-drawer :model-value="modelValue" size="860px" destroy-on-close @update:model-value="emit('update:modelValue', $event)">
    <template #header>
      <div class="flex items-center gap-2">
        <el-tag v-if="d" size="small" effect="plain">{{ dictLabel(ts_resource_type, d.resourceType) }}</el-tag>
        <b class="text-base">{{ d?.resourceName || '资源详情' }}</b>
        <span v-if="d?.spaceShelfStatus" :class="pillClass(d.spaceShelfStatus)">{{ shelfLabel(d.spaceShelfStatus) }}</span>
      </div>
    </template>

    <div v-loading="loading">
      <template v-if="d">
        <el-descriptions :column="3" border size="small" class="mb-4">
          <el-descriptions-item label="资源编码">{{ d.resourceCode }}</el-descriptions-item>
          <el-descriptions-item label="资源分类">{{ d.categoryL1 }}<template v-if="d.categoryL2"> / {{ d.categoryL2 }}</template></el-descriptions-item>
          <el-descriptions-item label="所属行业">{{ industryOf(d.industryCode)?.name || d.industryCode || '—' }}</el-descriptions-item>
          <el-descriptions-item label="来源部门">{{ d.sourceDept || '—' }}</el-descriptions-item>
          <el-descriptions-item label="更新频率">{{ dictLabel(ts_update_freq, d.updateFreq) }}</el-descriptions-item>
          <el-descriptions-item label="数据量级">{{ d.dataScaleDesc || dictLabel(ts_data_scale, d.dataScale) }}</el-descriptions-item>
          <el-descriptions-item label="安全等级"><el-tag size="small" :type="secType(d.securityLevel)">{{ dictLabel(ts_security_level, d.securityLevel) }}</el-tag></el-descriptions-item>
          <el-descriptions-item label="近 30 天访问">{{ d.visitCount }}</el-descriptions-item>
          <el-descriptions-item label="更新时间">{{ fmtTime(d.updateTime) }}</el-descriptions-item>
          <el-descriptions-item label="提供者" :span="2">{{ d.providerName || d.subjectName || '—' }} <span class="text-gray-400 ml-2">{{ d.providerContactMasked || '' }}</span></el-descriptions-item>
          <el-descriptions-item label="业务含义" :span="3">{{ d.businessDesc || '—' }}</el-descriptions-item>
        </el-descriptions>

        <el-tabs v-model="tab">
          <el-tab-pane :label="`字段清单 (${d.fields.length})`" name="fields">
            <el-table :data="d.fields" size="small" border max-height="360">
              <el-table-column type="index" width="50" />
              <el-table-column prop="fieldName" label="字段名" min-width="160" />
              <el-table-column prop="fieldType" label="类型" width="110" />
              <el-table-column label="敏感" width="70"><template #default="{ row }"><el-tag v-if="row.sensitive" size="small" type="danger">敏感</el-tag><span v-else>—</span></template></el-table-column>
              <el-table-column prop="fieldDesc" label="业务说明" min-width="220" show-overflow-tooltip />
            </el-table>
          </el-tab-pane>
          <el-tab-pane label="样例数据" name="sample">
            <pre class="sample">{{ prettyJson(d.sampleJson) }}</pre>
          </el-tab-pane>
          <el-tab-pane :label="`关联产品 (${d.relatedProducts.length})`" name="products">
            <div v-if="!d.relatedProducts.length" class="empty-tip">暂无关联产品</div>
            <div v-else class="card-grid" style="grid-template-columns: repeat(auto-fill, minmax(240px, 1fr))">
              <div v-for="p in d.relatedProducts" :key="p.productId" class="obj-card" @click="goProduct(p.productId)">
                <div class="obj-card__title"><span class="truncate">{{ p.productName }}</span></div>
                <div class="obj-card__meta"><span>{{ dictLabel(ts_delivery_mode, p.deliveryMode) }}</span><span>{{ fmtPrice(p.priceType, p.price, p.priceUnit) }}</span></div>
                <div class="obj-card__foot"><span>交易 {{ p.tradeCount || 0 }} 笔</span><span>{{ fmtAmount(p.tradeAmount) }} 元</span></div>
              </div>
            </div>
          </el-tab-pane>
        </el-tabs>

      </template>
    </div>

    <template #footer>
      <el-button @click="emit('update:modelValue', false)">关闭</el-button>
    </template>
  </el-drawer>
</template>

<script setup lang="ts">
import { getResourceDetail } from '@/api/trustspace/reslib';
import type { TsResourceDetailVo } from '@/api/trustspace/reslib/types';
import { industryOf, pillClass } from '@/enums/trustspace';
import { fmtAmount, fmtPrice, fmtTime } from '@/utils/trustspace/format';

const props = defineProps<{ modelValue: boolean; resourceId?: number | string }>();
const emit = defineEmits<{ (e: 'update:modelValue', v: boolean): void }>();

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_resource_type, ts_security_level, ts_update_freq, ts_data_scale, ts_delivery_mode } = toRefs<any>(
  proxy?.useDict('ts_resource_type', 'ts_security_level', 'ts_update_freq', 'ts_data_scale', 'ts_delivery_mode')
);
const dictLabel = (dict: any[], v?: string) => dict?.find((x) => x.value === v)?.label ?? v ?? '—';
const router = useRouter();

const loading = ref(false);
const d = ref<TsResourceDetailVo>();
const tab = ref('fields');

const load = async () => {
  if (!props.resourceId) return;
  loading.value = true;
  try {
    const res = await getResourceDetail(props.resourceId);
    d.value = res.data;
    tab.value = 'fields';
  } finally {
    loading.value = false;
  }
};
watch(() => [props.modelValue, props.resourceId], ([v]) => v && load(), { immediate: true });

const goProduct = (id: number | string) => {
  emit('update:modelValue', false);
  router.push({ path: '/space-admin/reslib/product', query: { productId: String(id) } });
};
const prettyJson = (s?: string) => {
  if (!s) return '—';
  try { return JSON.stringify(JSON.parse(s), null, 2); } catch { return s; }
};
const secType = (lv?: string) => (lv === 'CORE' ? 'danger' : lv === 'SENSITIVE' ? 'warning' : lv === 'INTERNAL' ? 'info' : 'success');
const shelfLabel = (s?: string | null) => ({ ON: '本空间在架', OFF: '已下架', AUDITING: '上架审批中' } as Record<string, string>)[s || ''] || '';
</script>

<style lang="scss" scoped>
.sample { background: #fafafa; border: 1px solid #f0f0f0; border-radius: 6px; padding: 12px; font-size: 12px; max-height: 320px; overflow: auto; }
.truncate { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
</style>
