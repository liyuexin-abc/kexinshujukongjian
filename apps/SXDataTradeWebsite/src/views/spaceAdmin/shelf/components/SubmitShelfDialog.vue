<!--
  标题：      spaceAdmin/shelf/components/SubmitShelfDialog.vue
  功能：      发起上架弹窗：两步 —— ① 候选检索（经一期 Gateway，叠加本空间在架状态，仅 selectable 可勾选，支持跨页累计选择）② 填写上架说明 → 批量提交。
  说明：      数据来源 GET /trustspace/shelf/candidate/{resources|products}；提交 POST /trustspace/shelf/apply/submit（objIds ≤50）。
              卖方 / 服务商由后端自动限定本主体。
  当前版本：   2.0
  创建信息：   AI研发（W1） 2026-12-12
-->
<template>
  <el-dialog :model-value="modelValue" :title="`发起${typeLabel}上架`" width="960px" destroy-on-close append-to-body @update:model-value="emit('update:modelValue', $event)">
    <el-steps :active="step" simple class="mb-4">
      <el-step title="选择对象" icon="Search" />
      <el-step title="填写说明并提交" icon="Edit" />
    </el-steps>

    <!-- step 1 -->
    <div v-show="step === 0">
      <el-form :model="query" inline label-width="70px" @submit.prevent="search">
        <el-form-item label="关键字"><el-input v-model="query.keyword" :placeholder="`${typeLabel}名称 / 编码`" clearable maxlength="50" style="width: 220px" @keyup.enter="search" /></el-form-item>
        <el-form-item label="所属行业">
          <el-select v-model="query.industryCode" clearable placeholder="全部" style="width: 140px">
            <el-option v-for="i in INDUSTRIES" :key="i.code" :label="i.name" :value="i.code" />
          </el-select>
        </el-form-item>
        <el-form-item><el-checkbox v-model="query.selectableOnly" @change="search">仅看可上架</el-checkbox></el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" :loading="loading" @click="search">检索</el-button>
          <el-button icon="Refresh" @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
      <el-table ref="tableRef" v-loading="loading" :data="rows" border row-key="objId" max-height="380" @select="onSelect" @select-all="onSelectAll">
        <el-table-column type="selection" width="44" :selectable="(row: TsShelfCandidateVo) => !!row.selectable" reserve-selection />
        <el-table-column prop="objName" label="名称" min-width="220">
          <template #default="{ row }">
            <div>{{ row.objName }}</div>
            <div class="text-xs text-gray-400">{{ row.objCode }}<span v-if="row.version"> · {{ row.version }}</span></div>
          </template>
        </el-table-column>
        <el-table-column prop="category" label="分类" min-width="120" show-overflow-tooltip />
        <el-table-column prop="subjectName" label="所属主体" min-width="160" show-overflow-tooltip />
        <el-table-column prop="updateTime" label="一期更新" width="150"><template #default="{ row }">{{ fmtTime(row.updateTime) }}</template></el-table-column>
        <el-table-column label="本空间状态" width="120">
          <template #default="{ row }">
            <span v-if="row.spaceShelfStatus" :class="pillClass(row.spaceShelfStatus)">{{ dictLabel(ts_shelf_status, row.spaceShelfStatus) }}</span>
            <span v-else class="text-gray-400">未上架</span>
          </template>
        </el-table-column>
      </el-table>
      <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" :page-sizes="[10, 20, 50]" layout="total, sizes, prev, pager, next" @pagination="load" />
    </div>

    <!-- step 2 -->
    <div v-show="step === 1">
      <div class="mb-2 text-sm text-gray-500">已选 {{ picked.length }} 个{{ typeLabel }}（单次最多 50 个）</div>
      <div class="picked-box mb-4">
        <el-tag v-for="c in picked" :key="c.objId" closable class="mr-2 mb-2" @close="unpick(c)">{{ c.objName }}</el-tag>
      </div>
      <el-form ref="formRef" :model="form" :rules="rules" label-width="90px">
        <el-form-item label="上架说明" prop="shelfDesc">
          <el-input v-model="form.shelfDesc" type="textarea" :rows="4" maxlength="300" show-word-limit placeholder="说明上架目的、数据脱敏与质量校验情况等（≤300 字），供审批参考" />
        </el-form-item>
      </el-form>
    </div>

    <template #footer>
      <el-button @click="emit('update:modelValue', false)">取消</el-button>
      <el-button v-if="step === 1" @click="step = 0">上一步</el-button>
      <el-button v-if="step === 0" type="primary" :disabled="!picked.length" @click="goNext">下一步<span v-if="picked.length">（{{ picked.length }}）</span></el-button>
      <el-button v-else type="primary" :loading="saving" @click="submit">提交上架申请</el-button>
    </template>
  </el-dialog>
</template>

<script setup lang="ts" name="SubmitShelfDialog">
import { listShelfCandidates, submitShelfApply } from '@/api/trustspace/shelf';
import type { ShelfObjType, TsShelfCandidateQuery, TsShelfCandidateVo } from '@/api/trustspace/shelf/types';
import { INDUSTRIES, pillClass } from '@/enums/trustspace';
import { usePageList } from '@/hooks/trustspace';
import { fmtTime } from '@/utils/trustspace/format';
import { ElMessage } from 'element-plus';
import type { FormInstance, FormRules, TableInstance } from 'element-plus';

const props = defineProps<{ modelValue: boolean; objType: ShelfObjType }>();
const emit = defineEmits<{ (e: 'update:modelValue', v: boolean): void; (e: 'submitted', ids: (number | string)[]): void }>();

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_shelf_status } = toRefs<any>(proxy?.useDict('ts_shelf_status'));
const dictLabel = (dict: DictDataOption[] | undefined, v?: string | null) => dict?.find((o) => o.value === v)?.label ?? v ?? '—';
const typeLabel = computed(() => (props.objType === 'PRODUCT' ? '产品' : '资源'));

const step = ref(0);
const tableRef = ref<TableInstance>();
const { loading, rows, total, pageNum, pageSize, query, load, search, reset } = usePageList<TsShelfCandidateQuery, TsShelfCandidateVo>({
  fetcher: (q) => listShelfCandidates(props.objType, q),
  initialQuery: () => ({ keyword: '', industryCode: undefined, selectableOnly: true }),
  immediate: false
});

/** 跨页累计选择（reserve-selection 由 row-key 保证） */
const picked = ref<TsShelfCandidateVo[]>([]);
const onSelect = (selection: TsShelfCandidateVo[]) => (picked.value = selection.filter((c) => c.selectable));
const onSelectAll = (selection: TsShelfCandidateVo[]) => (picked.value = selection.filter((c) => c.selectable));
const unpick = (c: TsShelfCandidateVo) => {
  picked.value = picked.value.filter((x) => x.objId !== c.objId);
  const row = rows.value.find((r) => r.objId === c.objId);
  if (row) tableRef.value?.toggleRowSelection(row, false);
};
const goNext = () => {
  if (picked.value.length > 50) {
    ElMessage.warning('单次最多 50 个');
    return;
  }
  step.value = 1;
};

const formRef = ref<FormInstance>();
const form = reactive({ shelfDesc: '' });
const rules: FormRules = { shelfDesc: [{ max: 300, message: '≤300 字', trigger: 'blur' }] };
const saving = ref(false);
const submit = async () => {
  await formRef.value?.validate();
  saving.value = true;
  try {
    const ids = (await submitShelfApply({ objType: props.objType, objIds: picked.value.map((c) => c.objId), applyType: 'ON', shelfDesc: form.shelfDesc || undefined })).data;
    ElMessage.success(`已提交 ${ids.length} 条上架申请，等待审批`);
    emit('submitted', ids);
    emit('update:modelValue', false);
  } finally {
    saving.value = false;
  }
};

watch(() => props.modelValue, (v) => {
  if (v) {
    step.value = 0;
    picked.value = [];
    form.shelfDesc = '';
    reset();
  }
});
</script>

<style lang="scss" scoped>
.picked-box { min-height: 40px; padding: 8px 8px 0; border: 1px dashed var(--el-border-color); border-radius: 4px; }
</style>
