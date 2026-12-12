<!--
  标题：      ecoAdmin/support/knowledge/detail.vue
  功能：      知识详情（P07 抽屉态 / P08·P09 政策法规详情页面态）
  说明：      有 modelValue 属性时为抽屉（index.vue 内嵌）；作为路由页 /eco-admin/support/knowledge/:id 使用时取 route.params.id 渲染整页。
              打开即调 GET /trustspace/knowledge/{id}（后端阅读量 +1 并写 ts_visit_log KNOWLEDGE）；正文区块见 content.vue。
  当前版本：   2.0
  创建信息：   AI研发（W4） 2026-12-12
-->
<template>
  <!-- 路由页态 -->
  <div v-if="asPage" class="list-page p-4" v-loading="loading">
    <template v-if="d">
      <div class="page-head">
        <div>
          <div class="page-head__title flex items-center gap-2">
            <el-tag v-if="d.topFlag === '1'" size="small" type="warning" effect="dark">置顶</el-tag>{{ d.title }}
          </div>
          <div class="page-head__desc">{{ d.columnName }} · {{ d.source || '—' }} · 生效 {{ d.effectiveDate || '—' }} · 阅读 {{ d.readCount || 0 }}</div>
        </div>
        <el-button @click="router.push('/eco-admin/support/knowledge')">返回列表</el-button>
      </div>
      <el-card shadow="never"><knowledge-content :d="d" /></el-card>
    </template>
  </div>

  <!-- 抽屉态 -->
  <el-drawer v-else :model-value="modelValue" size="860px" destroy-on-close @update:model-value="emit('update:modelValue', $event)">
    <template #header>
      <div class="flex items-center gap-2">
        <el-tag v-if="d?.topFlag === '1'" size="small" type="warning" effect="dark">置顶</el-tag>
        <b class="text-base">{{ d?.title || '知识详情' }}</b>
        <el-tag v-if="d" size="small" :type="d.publishStatus === 'PUBLISHED' ? 'success' : 'info'">{{ d.publishStatus === 'PUBLISHED' ? '已发布' : '草稿' }}</el-tag>
      </div>
    </template>
    <div v-loading="loading"><knowledge-content v-if="d" :d="d" /></div>
    <template #footer>
      <div class="flex items-center">
        <el-button v-if="d?.canEdit" v-hasPermi="['ts:knowledge:remove']" type="danger" plain class="mr-auto" @click="doRemove">删除</el-button>
        <span class="flex-1" />
        <el-button @click="emit('update:modelValue', false)">关闭</el-button>
        <el-button v-if="d" type="primary" plain @click="openPage">独立页面</el-button>
        <el-button v-if="d?.canEdit" v-hasPermi="['ts:knowledge:edit']" @click="emit('edit', d!.knowledgeId)">编辑</el-button>
        <template v-if="d?.publishStatus === 'PUBLISHED'">
          <el-button v-if="d.topFlag !== '1'" v-hasPermi="['ts:knowledge:top']" type="warning" @click="doTop(true)">置顶</el-button>
          <el-button v-else v-hasPermi="['ts:knowledge:top']" type="info" @click="doTop(false)">取消置顶</el-button>
        </template>
        <el-button v-else-if="d?.canEdit" v-hasPermi="['ts:knowledge:edit']" type="success" @click="doPublish">发布</el-button>
      </div>
    </template>
  </el-drawer>
</template>

<script setup lang="ts" name="KnowledgeDetail">
import { getKnowledge, publishKnowledge, removeKnowledge, topKnowledge } from '@/api/trustspace/knowledge';
import type { TsKnowledgeVo } from '@/api/trustspace/knowledge/types';
import { useConfirmAction } from '@/hooks/trustspace';
import KnowledgeContent from './content.vue';

const props = defineProps<{ modelValue?: boolean; knowledgeId?: number | string }>();
const emit = defineEmits<{ (e: 'update:modelValue', v: boolean): void; (e: 'changed'): void; (e: 'edit', id: number | string): void }>();
const route = useRoute();
const router = useRouter();

/** 作为路由页使用（P08/P09 政策法规详情） */
const asPage = computed(() => props.knowledgeId === undefined && !!route.params.id);
const id = computed(() => props.knowledgeId ?? (route.params.id as string));

const d = ref<TsKnowledgeVo>();
const loading = ref(false);
const load = async () => {
  if (!id.value) return;
  loading.value = true;
  try { d.value = (await getKnowledge(id.value)).data; } finally { loading.value = false; }
};
watch(() => [props.modelValue, id.value], ([v]) => { if (asPage.value || v) load(); }, { immediate: true });

const after = async () => { await load(); emit('changed'); };
const { run } = useConfirmAction();
const doPublish = () => run({ message: `确认发布「${d.value!.title}」？`, successText: '已发布' }, () => publishKnowledge(d.value!.knowledgeId, true), after);
const doTop = async (top: boolean) => {
  await topKnowledge(d.value!.knowledgeId, top);
  ElMessage.success(top ? '已置顶' : '已取消置顶');
  await after();
};
const doRemove = () => run({ message: `确认删除「${d.value!.title}」？不可恢复。`, type: 'error', successText: '已删除' }, () => removeKnowledge(d.value!.knowledgeId), () => { emit('changed'); emit('update:modelValue', false); });
const openPage = () => { emit('update:modelValue', false); router.push(`/eco-admin/support/knowledge/${d.value!.knowledgeId}`); };
</script>
