<!--
  标题：      ecoAdmin/support/knowledge/index.vue
  功能：      P07 知识体系支撑（生态管理端 · 支撑）—— 左 9 栏目知识树 + 右列表 + 富文本编辑弹窗（Editor）+ 详情抽屉
  说明：      置顶 ≤3（后端拦截，前端超出时提示）；阅读量 = 打开详情时后端 +1；他人草稿不可见；
              P08/P09 政策法规详情为 column=POLICY 的详情页路由 /eco-admin/support/knowledge/:id（detail.vue 页面态）。
              URL ?columnCode= 预选栏目，?knowledgeId= 直开详情抽屉，?action=create 直开发布。
  当前版本：   2.0
  创建信息：   AI研发（W4） 2026-12-12
-->
<template>
  <div class="list-page p-4">
    <div class="page-head">
      <div>
        <div class="page-head__title">知识体系支撑</div>
        <div class="page-head__desc">9 大栏目沉淀行业知识 / 案例 / 百科 / 指导 / 资源支撑 / 动态 / 培训 / 政策法规 / 营销素材，支持富文本与附件，置顶最多 3 条。</div>
      </div>
      <el-button v-hasPermi="['ts:knowledge:add']" type="primary" icon="Plus" @click="openForm()">发布知识</el-button>
    </div>

    <el-row :gutter="16">
      <!-- 左：栏目树 -->
      <el-col :span="5">
        <el-card shadow="never" class="tree-card">
          <div class="table-toolbar"><b>知识栏目</b><span class="flex-1" /><span class="text-xs text-gray-400">已发布 / 草稿</span></div>
          <ul class="col-tree">
            <li :class="['col-tree__item', { 'is-active': !activeColumn }]" @click="selectColumn('')">
              <span>全部</span><span class="col-tree__cnt">{{ totalPublished }} / {{ totalDraft }}</span>
            </li>
            <li v-for="n in tree" :key="n.columnCode" :class="['col-tree__item', { 'is-active': activeColumn === n.columnCode }]" @click="selectColumn(n.columnCode)">
              <span>{{ n.columnName }} <el-icon v-if="n.topCount" class="text-orange-400"><Top /></el-icon></span>
              <span class="col-tree__cnt">{{ n.publishedCount }} / {{ n.draftCount }}</span>
            </li>
          </ul>
        </el-card>
      </el-col>

      <!-- 右：列表 -->
      <el-col :span="19">
        <el-card shadow="never" class="query-card mb-4">
          <el-form :model="query" inline label-width="70px" @submit.prevent="search">
            <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="标题 / 摘要 / 标签 / 来源" clearable style="width: 220px" @keyup.enter="search" /></el-form-item>
            <el-form-item label="状态">
              <el-select v-model="query.publishStatusList" multiple collapse-tags clearable placeholder="全部" style="width: 160px">
                <el-option label="已发布" value="PUBLISHED" /><el-option label="草稿" value="DRAFT" />
              </el-select>
            </el-form-item>
            <el-form-item label="仅置顶"><el-switch v-model="onlyTop" @change="search" /></el-form-item>
            <el-form-item label="仅我的"><el-switch v-model="query.mineOnly" @change="search" /></el-form-item>
            <el-form-item>
              <el-button type="primary" icon="Search" :loading="loading" @click="search">查询</el-button>
              <el-button icon="Refresh" @click="handleReset">重置</el-button>
            </el-form-item>
          </el-form>
        </el-card>

        <el-card shadow="never" class="table-card">
          <div class="table-toolbar">
            <b>{{ activeColumnName }}</b>
            <span class="ml-2 text-xs text-gray-400">共 {{ total }} 条 · 置顶 {{ topTotal }}/3</span>
            <span class="flex-1" />
          </div>
          <el-table v-loading="loading" :data="rows" border @sort-change="onSortChange">
            <el-table-column label="标题" min-width="280">
              <template #default="{ row }">
                <div class="flex items-center gap-2">
                  <el-tag v-if="row.topFlag === '1'" size="small" type="warning" effect="dark">置顶</el-tag>
                  <b class="link" @click="openDetail(row)">{{ row.title }}</b>
                </div>
                <div v-if="row.summary" class="text-xs text-gray-400 mt-1 ellipsis-2">{{ row.summary }}</div>
              </template>
            </el-table-column>
            <el-table-column prop="columnName" label="栏目" width="100" />
            <el-table-column prop="source" label="来源" width="140" show-overflow-tooltip />
            <el-table-column prop="effectiveDate" label="生效日期" width="110" sortable="custom" />
            <el-table-column label="标签" min-width="150">
              <template #default="{ row }"><el-tag v-for="t in splitTags(row.tags)" :key="t" size="small" type="info" effect="plain" class="mr-1">{{ t }}</el-tag></template>
            </el-table-column>
            <el-table-column prop="readCount" label="阅读" width="80" sortable="custom" />
            <el-table-column label="附件" width="60"><template #default="{ row }">{{ row.attachmentCount || 0 }}</template></el-table-column>
            <el-table-column label="状态" width="90">
              <template #default="{ row }"><el-tag size="small" :type="row.publishStatus === 'PUBLISHED' ? 'success' : 'info'">{{ row.publishStatus === 'PUBLISHED' ? '已发布' : '草稿' }}</el-tag></template>
            </el-table-column>
            <el-table-column prop="createByName" label="发布人" width="90" />
            <el-table-column prop="createTime" label="发布时间" width="150" sortable="custom"><template #default="{ row }">{{ fmtTime(row.createTime) }}</template></el-table-column>
            <el-table-column label="操作" width="230" fixed="right">
              <template #default="{ row }">
                <el-button type="primary" link @click="openDetail(row)">详情</el-button>
                <el-button v-if="row.canEdit" v-hasPermi="['ts:knowledge:edit']" type="primary" link @click="openForm(row)">编辑</el-button>
                <el-button v-if="row.publishStatus === 'DRAFT' && row.canEdit" v-hasPermi="['ts:knowledge:edit']" type="success" link @click="doPublish(row, true)">发布</el-button>
                <template v-else-if="row.publishStatus === 'PUBLISHED'">
                  <el-button v-if="row.topFlag !== '1'" v-hasPermi="['ts:knowledge:top']" type="warning" link @click="doTop(row, true)">置顶</el-button>
                  <el-button v-else v-hasPermi="['ts:knowledge:top']" type="info" link @click="doTop(row, false)">取消置顶</el-button>
                </template>
                <el-button v-if="row.canEdit" v-hasPermi="['ts:knowledge:remove']" type="danger" link @click="doRemove(row)">删除</el-button>
              </template>
            </el-table-column>
          </el-table>
          <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
        </el-card>
      </el-col>
    </el-row>

    <knowledge-form v-model="form.visible" :knowledge-id="form.id" :default-column="activeColumn" @saved="refreshAll" />
    <knowledge-detail v-model="detail.visible" :knowledge-id="detail.id" @changed="refreshAll" @edit="(id: number | string) => openForm({ knowledgeId: id } as TsKnowledgeVo)" />
  </div>
</template>

<script setup lang="ts" name="SupportKnowledge">
import { getKnowledgeTree, listKnowledge, publishKnowledge, removeKnowledge, topKnowledge } from '@/api/trustspace/knowledge';
import type { KnowledgeColumn, TsKnowledgeQuery, TsKnowledgeTreeVo, TsKnowledgeVo } from '@/api/trustspace/knowledge/types';
import { useConfirmAction, usePageList } from '@/hooks/trustspace';
import { fmtTime } from '@/utils/trustspace/format';
import KnowledgeForm from './form.vue';
import KnowledgeDetail from './detail.vue';

const route = useRoute();
const splitTags = (t?: string) => (t || '').split(/[,，;；\s]+/).filter(Boolean).slice(0, 4);

const tree = ref<TsKnowledgeTreeVo[]>([]);
const activeColumn = ref<KnowledgeColumn | ''>((route.query.columnCode as KnowledgeColumn) || '');
const activeColumnName = computed(() => tree.value.find((n) => n.columnCode === activeColumn.value)?.columnName || '全部知识');
const totalPublished = computed(() => tree.value.reduce((s, n) => s + (n.publishedCount || 0), 0));
const totalDraft = computed(() => tree.value.reduce((s, n) => s + (n.draftCount || 0), 0));
const topTotal = computed(() => tree.value.reduce((s, n) => s + (n.topCount || 0), 0));
const onlyTop = ref(false);

const loadTree = async () => {
  try { tree.value = (await getKnowledgeTree()).data || []; } catch { tree.value = []; }
};

const { loading, rows, total, pageNum, pageSize, query, load: rawLoad, search: rawSearch, reset, onSortChange } = usePageList<TsKnowledgeQuery, TsKnowledgeVo>({
  fetcher: listKnowledge,
  initialQuery: () => ({ keyword: '', publishStatusList: [], mineOnly: false, columnCode: activeColumn.value }),
  sortable: ['readCount', 'effectiveDate', 'createTime'],
  pageSize: 20,
  immediate: false
});
const sync = () => { query.columnCode = activeColumn.value; query.topFlag = onlyTop.value ? '1' : undefined; };
const load = () => { sync(); return rawLoad(); };
const search = () => { sync(); return rawSearch(); };
const handleReset = () => { onlyTop.value = false; return reset().then(() => { sync(); return rawSearch(); }); };
const selectColumn = (c: KnowledgeColumn | '') => { activeColumn.value = c; search(); };
const refreshAll = () => { load(); loadTree(); };

const form = reactive<{ visible: boolean; id?: number | string }>({ visible: false });
const openForm = (row?: TsKnowledgeVo) => { form.id = row?.knowledgeId; form.visible = true; };
const detail = reactive<{ visible: boolean; id?: number | string }>({ visible: false });
const openDetail = (row: TsKnowledgeVo) => { detail.id = row.knowledgeId; detail.visible = true; };

const { run } = useConfirmAction();
const doPublish = (row: TsKnowledgeVo, publish: boolean) =>
  run({ message: `确认发布「${row.title}」？发布后全员可见。`, successText: '已发布' }, () => publishKnowledge(row.knowledgeId, publish), refreshAll);
const doTop = async (row: TsKnowledgeVo, top: boolean) => {
  if (top && topTotal.value >= 3) {
    ElMessage.warning('置顶数量已达上限 3 条，请先取消其他置顶');
    return;
  }
  await topKnowledge(row.knowledgeId, top);
  ElMessage.success(top ? '已置顶' : '已取消置顶');
  refreshAll();
};
const doRemove = (row: TsKnowledgeVo) =>
  run({ message: `确认删除「${row.title}」？不可恢复。`, type: 'error', successText: '已删除' }, () => removeKnowledge(row.knowledgeId), refreshAll);

onMounted(async () => {
  await Promise.all([load(), loadTree()]);
  if (route.query.knowledgeId) { detail.id = String(route.query.knowledgeId); detail.visible = true; }
  if (route.query.action === 'create') openForm();
});
</script>

<style lang="scss" scoped>
.tree-card { min-height: 480px; }
.col-tree {
  list-style: none; margin: 0; padding: 0;
  &__item {
    display: flex; align-items: center; justify-content: space-between; padding: 9px 10px; border-radius: 6px; cursor: pointer; font-size: 14px; color: #262626;
    &:hover { background: #f5f7fa; }
    &.is-active { background: var(--el-color-primary-light-9); color: var(--el-color-primary); font-weight: 600; }
  }
  &__cnt { font-size: 12px; color: #8c8c8c; }
}
.ellipsis-2 { display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }
</style>
