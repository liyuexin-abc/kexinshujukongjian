<!--
  标题：      ecoAdmin/support/knowledge/detail.vue
  功能：      知识详情（P07 抽屉态 / P08·P09 政策法规详情页面态）
  说明：      有 modelValue 属性时为抽屉（index.vue 内嵌）；作为路由页 /eco-admin/support/knowledge/:id 使用时取 route.params.id 渲染整页。
              打开即调 GET /trustspace/knowledge/{id}（后端阅读量 +1 并写 ts_visit_log KNOWLEDGE）；富文本过滤脚本后 v-html。
  当前版本：   2.0
  创建信息：   AI研发（W4） 2026-12-12
-->
<template>
  <component :is="asPage ? 'div' : ElDrawer" v-bind="asPage ? { class: 'list-page p-4' } : { modelValue, size: '860px', destroyOnClose: true, 'onUpdate:modelValue': (v: boolean) => emit('update:modelValue', v) }">
    <template v-if="!asPage" #header>
      <div class="flex items-center gap-2">
        <el-tag v-if="d?.topFlag === '1'" size="small" type="warning" effect="dark">置顶</el-tag>
        <b class="text-base">{{ d?.title || '知识详情' }}</b>
        <el-tag v-if="d" size="small" :type="d.publishStatus === 'PUBLISHED' ? 'success' : 'info'">{{ d.publishStatus === 'PUBLISHED' ? '已发布' : '草稿' }}</el-tag>
      </div>
    </template>

    <div v-loading="loading" class="k-detail">
      <template v-if="d">
        <div v-if="asPage" class="page-head">
          <div>
            <div class="page-head__title flex items-center gap-2">
              <el-tag v-if="d.topFlag === '1'" size="small" type="warning" effect="dark">置顶</el-tag>{{ d.title }}
            </div>
            <div class="page-head__desc">{{ d.columnName }} · {{ d.source || '—' }} · 生效 {{ d.effectiveDate || '—' }} · 阅读 {{ d.readCount || 0 }}</div>
          </div>
          <el-button @click="router.back()">返回</el-button>
        </div>
        <el-card shadow="never" :class="{ 'mb-4': asPage }">
          <el-descriptions :column="3" border size="small" class="mb-4">
            <el-descriptions-item label="栏目">{{ d.columnName }}</el-descriptions-item>
            <el-descriptions-item label="来源">{{ d.source || '—' }}</el-descriptions-item>
            <el-descriptions-item label="生效日期">{{ d.effectiveDate || '—' }}</el-descriptions-item>
            <el-descriptions-item label="发布人">{{ d.createByName || '—' }}</el-descriptions-item>
            <el-descriptions-item label="发布时间">{{ fmtTime(d.createTime) }}</el-descriptions-item>
            <el-descriptions-item label="阅读量">{{ d.readCount || 0 }}</el-descriptions-item>
            <el-descriptions-item label="标签" :span="3">
              <template v-if="tags.length"><el-tag v-for="t in tags" :key="t" size="small" type="info" effect="plain" class="mr-1">{{ t }}</el-tag></template><span v-else>—</span>
            </el-descriptions-item>
            <el-descriptions-item v-if="d.summary" label="摘要" :span="3"><div class="pre-wrap">{{ d.summary }}</div></el-descriptions-item>
          </el-descriptions>
          <div class="rich" v-html="safeHtml(d.content)" />
          <div v-if="d.attachments?.length" class="mt-4">
            <div class="font-600 mb-2">附件（{{ d.attachments.length }}）</div>
            <ul class="files">
              <li v-for="a in d.attachments" :key="a.attachmentId">
                <el-icon><Document /></el-icon>
                <a v-if="a.url" v-hasPermi="['ts:knowledge:download']" :href="a.url" target="_blank" rel="noopener" class="link">{{ a.fileName }}</a>
                <span v-else>{{ a.fileName }}</span>
              </li>
            </ul>
          </div>
        </el-card>
      </template>
    </div>

    <template v-if="!asPage" #footer>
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
  </component>
</template>

<script setup lang="ts" name="KnowledgeDetail">
import { ElDrawer } from 'element-plus';
import { getKnowledge, publishKnowledge, removeKnowledge, topKnowledge } from '@/api/trustspace/knowledge';
import type { TsKnowledgeVo } from '@/api/trustspace/knowledge/types';
import { useConfirmAction } from '@/hooks/trustspace';
import { fmtTime } from '@/utils/trustspace/format';

const props = defineProps<{ modelValue?: boolean; knowledgeId?: number | string }>();
const emit = defineEmits<{ (e: 'update:modelValue', v: boolean): void; (e: 'changed'): void; (e: 'edit', id: number | string): void }>();
const route = useRoute();
const router = useRouter();

/** 作为路由页使用（P08/P09 政策法规详情） */
const asPage = computed(() => props.modelValue === undefined && !!route.params.id);
const id = computed(() => props.knowledgeId ?? (route.params.id as string));

const d = ref<TsKnowledgeVo>();
const loading = ref(false);
const tags = computed(() => (d.value?.tags || '').split(/[,，;；\s]+/).filter(Boolean));
const safeHtml = (html?: string) =>
  (html || '').replace(/<\s*(script|iframe|object|embed|style)[^>]*>[\s\S]*?<\s*\/\s*\1\s*>/gi, '').replace(/\son\w+\s*=\s*("[^"]*"|'[^']*'|[^\s>]+)/gi, '').replace(/javascript:/gi, '');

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

<style lang="scss" scoped>
.pre-wrap { white-space: pre-wrap; word-break: break-word; line-height: 1.7; }
.font-600 { font-weight: 600; }
.rich { line-height: 1.9; color: #262626; word-break: break-word; :deep(img) { max-width: 100%; } :deep(h2) { font-size: 17px; margin: 14px 0 8px; } :deep(h3) { font-size: 15px; margin: 12px 0 6px; } :deep(p) { margin: 6px 0; } :deep(table) { border-collapse: collapse; td, th { border: 1px solid #ebeef5; padding: 4px 8px; } } }
.files { list-style: none; padding: 0; margin: 0; li { display: flex; align-items: center; gap: 6px; padding: 6px 0; border-bottom: 1px dashed #f0f0f0; } }
</style>
