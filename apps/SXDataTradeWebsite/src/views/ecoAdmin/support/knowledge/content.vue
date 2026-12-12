<!--
  标题：      ecoAdmin/support/knowledge/content.vue
  功能：      知识正文区块（描述表 + 富文本 + 附件），被 detail.vue 的抽屉态与路由页态共用
  说明：      富文本过滤 script / iframe / on* 后 v-html；附件下载按钮权限 ts:knowledge:download。
  当前版本：   2.0
  创建信息：   AI研发（W4） 2026-12-12
-->
<template>
  <div>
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
  </div>
</template>

<script setup lang="ts" name="KnowledgeContent">
import type { TsKnowledgeVo } from '@/api/trustspace/knowledge/types';
import { fmtTime } from '@/utils/trustspace/format';

const props = defineProps<{ d: TsKnowledgeVo }>();
const tags = computed(() => (props.d.tags || '').split(/[,，;；\s]+/).filter(Boolean));
const safeHtml = (html?: string) =>
  (html || '').replace(/<\s*(script|iframe|object|embed|style)[^>]*>[\s\S]*?<\s*\/\s*\1\s*>/gi, '').replace(/\son\w+\s*=\s*("[^"]*"|'[^']*'|[^\s>]+)/gi, '').replace(/javascript:/gi, '');
</script>

<style lang="scss" scoped>
.pre-wrap { white-space: pre-wrap; word-break: break-word; line-height: 1.7; }
.font-600 { font-weight: 600; }
.rich { line-height: 1.9; color: #262626; word-break: break-word; :deep(img) { max-width: 100%; } :deep(h2) { font-size: 17px; margin: 14px 0 8px; } :deep(h3) { font-size: 15px; margin: 12px 0 6px; } :deep(p) { margin: 6px 0; } :deep(table) { border-collapse: collapse; td, th { border: 1px solid #ebeef5; padding: 4px 8px; } } }
.files { list-style: none; padding: 0; margin: 0; li { display: flex; align-items: center; gap: 6px; padding: 6px 0; border-bottom: 1px dashed #f0f0f0; } }
</style>
