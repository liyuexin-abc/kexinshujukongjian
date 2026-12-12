<!--
  标题：      spaceAdmin/analysis/report/index.vue
  功能：      P24 报告中心（行业空间端 · 经营分析）
  说明：      页头 + 4 统计卡 + 查询区 + 任务列表（状态 pill / 进度条 / 重试 / 取消 / 预览 / 下载）
              + 创建抽屉（模板 × 周期 × 空间范围 × 章节勾选 × 收件人）+ 进度轮询（RUNNING/QUEUED 每 2s）
              + 章节在线预览抽屉（目录 + HTML + ECharts 简图）+ 30 分钟临时下载链接。
              结构复制黄金样板 P02/P03（usePageList + pillClass + useConfirmAction）。
  当前版本：   2.0
  创建信息：   AI研发(W7) 2026-12-12
-->
<template>
  <div class="list-page p-4">
    <!-- 页头 -->
    <div class="page-head">
      <div>
        <div class="page-head__title">报告中心</div>
        <div class="page-head__desc">按模板（日 / 周 / 月 / 季 / 专题）勾选章节生成经营报告；生成任务异步执行，完成后可在线预览并下载（下载链接 30 分钟有效）。</div>
      </div>
      <el-button v-hasPermi="['ts:report:generate']" type="primary" icon="Plus" @click="openCreate()">生成报告</el-button>
    </div>

    <!-- 统计卡 -->
    <el-row :gutter="16" class="mb-4">
      <el-col v-for="s in stats" :key="s.label" :span="6">
        <div class="stat-card">
          <div class="stat-card__label">{{ s.label }}</div>
          <div class="stat-card__value">{{ s.value }}<span class="stat-card__unit">{{ s.unit }}</span></div>
          <div class="stat-card__hint">{{ s.hint }}</div>
        </div>
      </el-col>
    </el-row>

    <!-- 查询区 -->
    <el-card shadow="never" class="query-card mb-4">
      <el-form :model="query" inline label-width="80px" @submit.prevent="search">
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="任务编号 / 报告标题" clearable style="width: 220px" @keyup.enter="search" /></el-form-item>
        <el-form-item label="模板">
          <el-select v-model="query.templateCodes" multiple collapse-tags clearable placeholder="全部" style="width: 200px">
            <el-option v-for="d in ts_report_template" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="状态">
          <el-select v-model="query.statusList" multiple collapse-tags clearable placeholder="全部" style="width: 200px">
            <el-option v-for="d in ts_report_task_status" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="创建时间">
          <el-date-picker v-model="dateRange" type="daterange" value-format="YYYY-MM-DD" start-placeholder="开始" end-placeholder="结束" style="width: 240px" />
        </el-form-item>
        <el-form-item label-width="0">
          <el-checkbox v-model="query.mineOnly" @change="search">仅看我创建的</el-checkbox>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" :loading="loading" @click="search">查询</el-button>
          <el-button icon="Refresh" @click="handleReset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 列表 -->
    <el-card shadow="never" class="table-card">
      <div class="table-toolbar">
        <b>报告任务</b>
        <span v-if="pollingIds.size" class="ml-2 text-xs" style="color: #8c8c8c">（{{ pollingIds.size }} 个任务生成中，自动刷新）</span>
        <span class="flex-1" />
        <el-button icon="Refresh" link @click="load">刷新</el-button>
      </div>
      <el-table v-loading="loading" :data="rows" border @sort-change="onSortChange">
        <el-table-column prop="taskNo" label="任务编号" width="170" sortable="custom" fixed="left">
          <template #default="{ row }"><b class="link" @click="openTaskDetail(row)">{{ row.taskNo }}</b></template>
        </el-table-column>
        <el-table-column prop="reportTitle" label="报告标题" min-width="240" show-overflow-tooltip />
        <el-table-column prop="templateCode" label="模板" width="100">
          <template #default="{ row }">{{ dictLabel(ts_report_template, row.templateCode) }}</template>
        </el-table-column>
        <el-table-column prop="periodValue" label="统计周期" width="150" sortable="custom" />
        <el-table-column prop="spaceName" label="空间范围" width="150" show-overflow-tooltip />
        <el-table-column label="章节" width="80" align="center">
          <template #default="{ row }">
            <el-tooltip :content="(row.sectionList || []).map(sectionTitle).join(' / ')"><span>{{ row.sectionList?.length || 0 }}</span></el-tooltip>
          </template>
        </el-table-column>
        <el-table-column prop="taskStatus" label="状态" width="100" sortable="custom">
          <template #default="{ row }"><span :class="isCanceled(row) ? pillClass('CANCELED') : pillClass(row.taskStatus)">{{ statusText(row) }}</span></template>
        </el-table-column>
        <el-table-column label="进度" width="170">
          <template #default="{ row }">
            <el-progress
              :percentage="row.progress || 0"
              :stroke-width="8"
              :status="row.taskStatus === 'FAILED' ? 'exception' : row.taskStatus === 'SUCCESS' ? 'success' : undefined"
            />
          </template>
        </el-table-column>
        <el-table-column label="失败原因" min-width="160" show-overflow-tooltip>
          <template #default="{ row }">
            <span v-if="isCanceled(row)" style="color: #909399">用户取消<span v-if="row.retryCount">（已重试 {{ row.retryCount }} 次）</span></span>
            <span v-else-if="row.taskStatus === 'FAILED'" style="color: #f56c6c">{{ row.failReason || '-' }}<span v-if="row.retryCount">（已重试 {{ row.retryCount }} 次）</span></span>
            <span v-else>-</span>
          </template>
        </el-table-column>
        <el-table-column prop="createByName" label="创建人" width="90" />
        <el-table-column prop="createTime" label="创建时间" width="160" sortable="custom">
          <template #default="{ row }">{{ parseTime(row.createTime, '{y}-{m}-{d} {h}:{i}') || '-' }}</template>
        </el-table-column>
        <el-table-column label="操作" width="270" fixed="right">
          <template #default="{ row }">
            <el-button v-if="row.taskStatus === 'SUCCESS' && row.reportId" v-hasPermi="['ts:report:preview']" type="primary" link @click="openPreview(row)">预览</el-button>
            <el-button v-if="row.taskStatus === 'SUCCESS' && row.reportId" v-hasPermi="['ts:report:download']" type="primary" link @click="handleDownload(row.reportId)">下载</el-button>
            <el-button v-if="row.canRetry" v-hasPermi="['ts:report:retry']" type="warning" link @click="handleRetry(row)">重试</el-button>
            <el-button v-if="row.canCancel" v-hasPermi="['ts:report:retry']" type="danger" link @click="handleCancel(row)">取消</el-button>
            <el-button type="primary" link @click="openTaskDetail(row)">详情</el-button>
            <el-button v-if="row.taskStatus !== 'RUNNING'" v-hasPermi="['ts:report:remove']" type="danger" link @click="handleRemove(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
    </el-card>

    <!-- 创建抽屉 -->
    <el-drawer v-model="form.visible" title="生成报告" size="640px" destroy-on-close class="report-create-drawer">
      <el-form ref="formRef" :model="form.data" :rules="rules" label-width="96px">
        <el-form-item label="报告模板" prop="templateCode">
          <el-radio-group v-model="form.data.templateCode" @change="onTemplateChange">
            <el-radio-button v-for="t in templates" :key="t.templateCode" :value="t.templateCode">{{ t.templateName }}</el-radio-button>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="统计周期" prop="periodValue">
          <el-date-picker
            v-if="form.data.templateCode === 'DAILY'"
            v-model="form.data.periodValue"
            type="date"
            value-format="YYYY-MM-DD"
            placeholder="选择日期"
            :disabled-date="(d: Date) => d.getTime() > Date.now()"
            style="width: 240px"
          />
          <el-date-picker v-else-if="form.data.templateCode === 'MONTHLY'" v-model="form.data.periodValue" type="month" value-format="YYYY-MM" placeholder="选择月份" style="width: 240px" />
          <el-date-picker
            v-else-if="form.data.templateCode === 'TOPIC'"
            v-model="topicRange"
            type="daterange"
            value-format="YYYYMMDD"
            start-placeholder="开始"
            end-placeholder="结束"
            style="width: 280px"
            @change="onTopicRange"
          />
          <el-input v-else v-model="form.data.periodValue" :placeholder="currentTemplate?.periodExample" style="width: 240px" />
          <span class="ml-2 text-xs" style="color: #8c8c8c">格式：{{ currentTemplate?.periodFormat }}，示例 {{ currentTemplate?.periodExample }}</span>
        </el-form-item>
        <el-form-item label="空间范围" prop="spaceScope">
          <el-radio-group v-model="form.data.spaceScope">
            <el-radio value="ALL">全部空间</el-radio>
            <el-radio value="SPACE">指定子空间</el-radio>
          </el-radio-group>
          <el-select v-if="form.data.spaceScope === 'SPACE'" v-model="form.data.spaceId" placeholder="选择子空间" filterable class="ml-3" style="width: 220px">
            <el-option v-for="s in spaceStore.mySpaces" :key="s.spaceId" :label="s.spaceName" :value="s.spaceId" />
          </el-select>
        </el-form-item>
        <el-form-item label="报告章节" prop="sections">
          <el-checkbox-group v-model="form.data.sections" class="section-group">
            <el-checkbox v-for="s in currentTemplate?.sections || []" :key="s.code" :value="s.code" class="section-item">
              <b>{{ s.title }}</b><span class="section-item__desc">{{ s.desc }}</span>
            </el-checkbox>
          </el-checkbox-group>
          <div class="text-xs mt-1" style="color: #8c8c8c">已选 {{ form.data.sections.length }} 章；正文按模板固定顺序排列。</div>
        </el-form-item>
        <el-form-item label="报告标题" prop="reportTitle">
          <el-input v-model="form.data.reportTitle" maxlength="100" show-word-limit :placeholder="defaultTitle || '留空按模板自动生成'" />
        </el-form-item>
        <el-form-item label="导出格式" prop="exportFormat">
          <el-radio-group v-model="form.data.exportFormat">
            <el-radio v-for="d in ts_export_format" :key="d.value" :value="d.value" :disabled="d.value !== 'PDF'">{{ d.label }}<span v-if="d.value !== 'PDF'" class="text-xs ml-1" style="color: #bfbfbf">(待开放)</span></el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="通知收件人">
          <el-select v-model="form.data.notifyUserIds" multiple filterable remote reserve-keyword :remote-method="searchUsers" :loading="userLoading" placeholder="输入姓名搜索（可多选）" style="width: 100%">
            <el-option v-for="u in userOptions" :key="u.userId" :label="`${u.nickName}（${u.deptName || '-'}）`" :value="u.userId" />
          </el-select>
          <div class="text-xs mt-1" style="color: #8c8c8c">生成完成或失败后以站内消息通知创建人与收件人。</div>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="form.visible = false">取消</el-button>
        <el-button type="primary" :loading="form.submitting" @click="submitCreate">开始生成</el-button>
      </template>
    </el-drawer>

    <!-- 任务详情抽屉 -->
    <el-drawer v-model="detail.visible" :title="`报告任务 · ${detail.data?.taskNo || ''}`" size="560px" destroy-on-close>
      <template v-if="detail.data">
        <el-steps :active="stepOf(detail.data.taskStatus)" :finish-status="detail.data.taskStatus === 'FAILED' ? 'error' : 'success'" simple class="mb-4">
          <el-step title="排队中" />
          <el-step title="生成中" />
          <el-step :title="isCanceled(detail.data) ? '已取消' : detail.data.taskStatus === 'FAILED' ? '失败' : '成功'" />
        </el-steps>
        <el-descriptions :column="2" border>
          <el-descriptions-item label="报告标题" :span="2">{{ detail.data.reportTitle }}</el-descriptions-item>
          <el-descriptions-item label="模板">{{ dictLabel(ts_report_template, detail.data.templateCode) }}</el-descriptions-item>
          <el-descriptions-item label="统计周期">{{ detail.data.periodValue }}</el-descriptions-item>
          <el-descriptions-item label="空间范围">{{ detail.data.spaceName }}</el-descriptions-item>
          <el-descriptions-item label="导出格式">{{ detail.data.exportFormat }}</el-descriptions-item>
          <el-descriptions-item label="状态"><span :class="isCanceled(detail.data) ? pillClass('CANCELED') : pillClass(detail.data.taskStatus)">{{ statusText(detail.data) }}</span></el-descriptions-item>
          <el-descriptions-item label="进度"><el-progress :percentage="detail.data.progress || 0" :stroke-width="8" /></el-descriptions-item>
          <el-descriptions-item label="章节" :span="2">
            <el-tag v-for="c in detail.data.sectionList" :key="c" size="small" class="mr-1">{{ sectionTitle(c) }}</el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="创建人">{{ detail.data.createByName }}</el-descriptions-item>
          <el-descriptions-item label="创建时间">{{ parseTime(detail.data.createTime) || '-' }}</el-descriptions-item>
          <el-descriptions-item label="开始时间">{{ parseTime(detail.data.startTime) || '-' }}</el-descriptions-item>
          <el-descriptions-item label="结束时间">{{ parseTime(detail.data.endTime) || '-' }}</el-descriptions-item>
          <el-descriptions-item label="耗时">{{ detail.data.costSeconds != null ? `${detail.data.costSeconds} 秒` : '-' }}</el-descriptions-item>
          <el-descriptions-item label="重试次数">{{ detail.data.retryCount || 0 }} / 3</el-descriptions-item>
          <el-descriptions-item v-if="detail.data.failReason" label="失败原因" :span="2"><span style="color: #f56c6c">{{ detail.data.failReason }}</span></el-descriptions-item>
        </el-descriptions>
        <div class="mt-4 flex gap-2">
          <el-button v-if="detail.data.taskStatus === 'SUCCESS' && detail.data.reportId" v-hasPermi="['ts:report:preview']" type="primary" @click="openPreview(detail.data)">在线预览</el-button>
          <el-button v-if="detail.data.taskStatus === 'SUCCESS' && detail.data.reportId" v-hasPermi="['ts:report:download']" icon="Download" @click="handleDownload(detail.data.reportId!)">下载</el-button>
          <el-button v-if="detail.data.canRetry" v-hasPermi="['ts:report:retry']" type="warning" @click="handleRetry(detail.data)">重试</el-button>
          <el-button v-if="detail.data.canCancel" v-hasPermi="['ts:report:retry']" type="danger" @click="handleCancel(detail.data)">取消任务</el-button>
        </div>
      </template>
    </el-drawer>

    <!-- 章节预览抽屉 -->
    <el-drawer v-model="preview.visible" :title="`报告预览 · ${preview.report?.reportTitle || ''}`" size="920px" destroy-on-close class="report-preview-drawer" @opened="renderAllCharts">
      <template v-if="preview.report">
        <div class="preview-meta">
          <span>{{ dictLabel(ts_report_template, preview.report.templateCode) }}</span>
          <el-divider direction="vertical" />
          <span>{{ preview.report.periodValue }}</span>
          <el-divider direction="vertical" />
          <span>{{ preview.report.spaceName }}</span>
          <el-divider direction="vertical" />
          <span>{{ preview.report.generateUserName }} 生成于 {{ parseTime(preview.report.generateTime, '{y}-{m}-{d} {h}:{i}') }}</span>
          <el-divider direction="vertical" />
          <span>{{ preview.report.pageCount || '-' }} 页 · {{ fmtSize(preview.report.fileSize) }}</span>
          <span class="flex-1" />
          <el-button v-hasPermi="['ts:report:download']" type="primary" size="small" icon="Download" :disabled="!preview.report.fileReady" @click="handleDownload(preview.report.reportId)">下载 PDF</el-button>
        </div>
        <div class="preview-body">
          <div class="preview-toc">
            <div class="preview-toc__title">目录</div>
            <a v-for="(s, i) in preview.sections" :key="s.sectionId" class="preview-toc__item" :class="{ active: preview.active === s.sectionCode }" @click="scrollTo(s.sectionCode)">{{ i + 1 }}. {{ s.title }}</a>
          </div>
          <div ref="previewContentRef" class="preview-content" @scroll="onPreviewScroll">
            <section v-for="s in preview.sections" :id="`rpt-sec-${s.sectionCode}`" :key="s.sectionId" class="preview-section" :data-code="s.sectionCode">
              <div class="rpt-html" v-html="s.contentHtml" />
              <div v-if="s.chartJson" :ref="(el) => setChartRef(s.sectionCode, el as HTMLDivElement | null)" class="rpt-chart" />
            </section>
            <div v-if="!preview.sections.length" class="empty-tip">暂无章节内容</div>
          </div>
        </div>
      </template>
    </el-drawer>
  </div>
</template>

<script setup lang="ts" name="AnalysisReport">
import * as echarts from 'echarts';
import type { FormInstance, FormRules } from 'element-plus';
import {
  cancelReportTask,
  removeReportTask,
  createReportTask,
  getReport,
  getReportDownloadUrl,
  getReportTask,
  listReportSections,
  listReportTask,
  listReportTemplates,
  retryReportTask,
  absoluteReportFileUrl
} from '@/api/trustspace/report';
import type { TsReportSectionVo, TsReportTaskBo, TsReportTaskQuery, TsReportTaskVo, TsReportTemplateVo, TsReportVo } from '@/api/trustspace/report/types';
import { searchUserOptions } from '@/api/trustspace/common';
import type { TsUserOptionVo } from '@/api/trustspace/types';
import { pillClass } from '@/enums/trustspace';
import { usePageList, useConfirmAction } from '@/hooks/trustspace';
import { useRoute } from 'vue-router';
import { useSpaceStore } from '@/store/modules/space';
import { parseTime } from '@/utils/ruoyi';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_report_template, ts_report_task_status, ts_export_format } = toRefs<any>(proxy?.useDict('ts_report_template', 'ts_report_task_status', 'ts_export_format'));
const spaceStore = useSpaceStore();
const dictLabel = (opts: DictDataOption[] | undefined, v?: string) => opts?.find((o) => o.value === v)?.label || v || '-';

// ---------------------------------------------------------------- 列表
const dateRange = ref<string[]>([]);
const { loading, rows, total, pageNum, pageSize, query, load, search, reset, onSortChange } = usePageList<TsReportTaskQuery, TsReportTaskVo>({
  fetcher: (q) => listReportTask({ ...q, createTimeFrom: dateRange.value?.[0], createTimeTo: dateRange.value?.[1] ? dateRange.value[1] + ' 23:59:59' : undefined }),
  initialQuery: () => ({ keyword: '', templateCodes: [], statusList: [], mineOnly: false }),
  sortable: ['taskNo', 'taskStatus', 'periodValue', 'endTime', 'createTime']
});
const handleReset = () => {
  dateRange.value = [];
  reset();
};

const stats = computed(() => {
  const all = rows.value;
  const by = (s: string) => all.filter((r) => r.taskStatus === s).length;
  return [
    { label: '本页任务', value: all.length, unit: '个', hint: `共 ${total.value} 个` },
    { label: '生成中', value: by('QUEUED') + by('RUNNING'), unit: '个', hint: '排队中 / 生成中' },
    { label: '已完成', value: by('SUCCESS'), unit: '个', hint: '可预览 / 下载' },
    { label: '失败', value: by('FAILED'), unit: '个', hint: '可重试（≤3 次）' }
  ];
});

// ---------------------------------------------------------------- 模板
const route = useRoute();
const templates = ref<TsReportTemplateVo[]>([]);
const sectionMap = computed(() => {
  const m: Record<string, string> = {};
  templates.value.forEach((t) => t.sections.forEach((s) => (m[s.code] = s.title)));
  return m;
});
const sectionTitle = (code: string) => sectionMap.value[code] || code;
const loadTemplates = async () => {
  if (templates.value.length) return;
  const res = await listReportTemplates();
  templates.value = res.data || [];
};

// ---------------------------------------------------------------- 进度轮询
const pollingIds = reactive(new Set<string>());
let pollTimer: ReturnType<typeof setInterval> | null = null;
const syncPolling = () => {
  pollingIds.clear();
  rows.value.filter((r) => r.taskStatus === 'QUEUED' || r.taskStatus === 'RUNNING').forEach((r) => pollingIds.add(String(r.taskId)));
  if (pollingIds.size && !pollTimer) pollTimer = setInterval(pollOnce, 2000);
  if (!pollingIds.size && pollTimer) {
    clearInterval(pollTimer);
    pollTimer = null;
  }
};
const pollOnce = async () => {
  for (const id of Array.from(pollingIds)) {
    try {
      const res = await getReportTask(id, true);
      const idx = rows.value.findIndex((r) => String(r.taskId) === id);
      if (idx >= 0) rows.value[idx] = res.data;
      if (detail.visible && String(detail.data?.taskId) === id) detail.data = res.data;
      if (res.data.taskStatus === 'SUCCESS' || res.data.taskStatus === 'FAILED') {
        pollingIds.delete(id);
        proxy?.$modal.msg(res.data.taskStatus === 'SUCCESS' ? `报告「${res.data.reportTitle}」已生成` : `报告「${res.data.reportTitle}」生成失败：${res.data.failReason || ''}`);
      }
    } catch {
      pollingIds.delete(id);
    }
  }
  if (!pollingIds.size && pollTimer) {
    clearInterval(pollTimer);
    pollTimer = null;
  }
};
watch(rows, syncPolling);
onBeforeUnmount(() => pollTimer && clearInterval(pollTimer));

// ---------------------------------------------------------------- 创建
const formRef = ref<FormInstance>();
const topicRange = ref<string[]>([]);
const form = reactive<{ visible: boolean; submitting: boolean; data: TsReportTaskBo }>({
  visible: false,
  submitting: false,
  data: { templateCode: 'MONTHLY', periodValue: '', spaceScope: 'ALL', spaceId: null, sections: [], exportFormat: 'PDF', reportTitle: '', notifyUserIds: [] }
});
const currentTemplate = computed(() => templates.value.find((t) => t.templateCode === form.data.templateCode));
const rules: FormRules = {
  templateCode: [{ required: true, message: '请选择报告模板', trigger: 'change' }],
  periodValue: [{ required: true, message: '请填写统计周期', trigger: 'change' }],
  spaceScope: [{ required: true, message: '请选择空间范围', trigger: 'change' }],
  sections: [{ type: 'array', required: true, min: 1, message: '请至少勾选一个章节', trigger: 'change' }],
  reportTitle: [{ max: 100, message: '不超过 100 字', trigger: 'blur' }]
};
const scopeName = computed(() => (form.data.spaceScope === 'SPACE' ? spaceStore.mySpaces.find((s) => String(s.spaceId) === String(form.data.spaceId))?.spaceName || '' : '全部空间'));
const defaultTitle = computed(() => {
  const t = currentTemplate.value;
  if (!t || !form.data.periodValue) return '';
  const name = { DAILY: '运营日报', WEEKLY: '运营周报', MONTHLY: '运营月报', QUARTERLY: '运营季报', TOPIC: '专题报告' }[t.templateCode];
  return `${scopeName.value}${name}（${form.data.periodValue}）`;
});
const onTemplateChange = () => {
  const t = currentTemplate.value;
  form.data.periodValue = t?.periodExample || '';
  form.data.sections = [...(t?.defaultSections || [])];
  topicRange.value = t?.templateCode === 'TOPIC' && t.periodExample.includes('-') ? t.periodExample.split('-') : [];
};
const onTopicRange = (v: string[] | null) => {
  form.data.periodValue = v && v.length === 2 ? `${v[0]}-${v[1]}` : '';
};
/** 取消 = FAILED + fail_reason「用户取消」（架构师裁定不改 DDL，前端单独呈现为「已取消」） */
const isCanceled = (row?: TsReportTaskVo | null) => !!row && row.taskStatus === 'FAILED' && row.failReason === '用户取消';
const statusText = (row: TsReportTaskVo) => (isCanceled(row) ? '已取消' : dictLabel(ts_report_task_status.value, row.taskStatus));
const openCreate = async (templateCode?: string) => {
  await Promise.all([loadTemplates(), spaceStore.loadMySpaces()]);
  const tpl = (templateCode && templates.value.some((t) => t.templateCode === templateCode) ? templateCode : 'MONTHLY') as TsReportTaskBo['templateCode'];
  form.data = { templateCode: tpl, periodValue: '', spaceScope: 'ALL', spaceId: null, sections: [], exportFormat: 'PDF', reportTitle: '', notifyUserIds: [] };
  onTemplateChange();
  form.visible = true;
};
const submitCreate = async () => {
  await formRef.value?.validate();
  if (form.data.spaceScope === 'SPACE' && !form.data.spaceId) {
    proxy?.$modal.msgWarning('请选择子空间');
    return;
  }
  form.submitting = true;
  try {
    await createReportTask({ ...form.data, spaceId: form.data.spaceScope === 'SPACE' ? form.data.spaceId : null });
    proxy?.$modal.msgSuccess('任务已创建，正在生成');
    form.visible = false;
    query.mineOnly = false;
    await search();
  } finally {
    form.submitting = false;
  }
};

// 选人
const userOptions = ref<TsUserOptionVo[]>([]);
const userLoading = ref(false);
const searchUsers = async (keyword: string) => {
  if (!keyword) return;
  userLoading.value = true;
  try {
    const res = await searchUserOptions({ keyword, limit: 20 });
    userOptions.value = res.data || [];
  } finally {
    userLoading.value = false;
  }
};

// ---------------------------------------------------------------- 详情 / 重试 / 取消
const detail = reactive<{ visible: boolean; data?: TsReportTaskVo }>({ visible: false });
const openTaskDetail = async (row: TsReportTaskVo) => {
  await loadTemplates();
  const res = await getReportTask(row.taskId);
  detail.data = res.data;
  detail.visible = true;
};
const stepOf = (s: string) => ({ QUEUED: 0, RUNNING: 1, SUCCESS: 3, FAILED: 3 })[s] ?? 0;
const { run } = useConfirmAction();
const handleRetry = (row: TsReportTaskVo) =>
  run({ message: `确定重试任务「${row.taskNo}」？（已重试 ${row.retryCount || 0} / 3 次）`, successText: '已重新排队' }, () => retryReportTask(row.taskId), async () => {
    detail.visible = false;
    await load();
  });
const handleRemove = (row: TsReportTaskVo) =>
  run({ message: `确定删除任务「${row.taskNo}」？将同时删除已生成的报告文件，不可恢复。`, successText: '已删除' }, () => removeReportTask(row.taskId), async () => {
    detail.visible = false;
    await load();
  });
const handleCancel = (row: TsReportTaskVo) =>
  run({ message: `确定取消任务「${row.taskNo}」？取消后可重试。`, successText: '已取消' }, () => cancelReportTask(row.taskId), async () => {
    detail.visible = false;
    await load();
  });

// ---------------------------------------------------------------- 下载
const handleDownload = async (reportId: number | string) => {
  const res = await getReportDownloadUrl(reportId);
  const url = absoluteReportFileUrl(res.data.url);
  proxy?.$modal.msgSuccess(`下载链接已生成，${parseTime(res.data.expireAt, '{h}:{i}')} 前有效`);
  window.open(url, '_blank');
};
const fmtSize = (n?: number | null) => (!n ? '-' : n > 1024 * 1024 ? `${(n / 1024 / 1024).toFixed(1)} MB` : `${Math.max(1, Math.round(n / 1024))} KB`);

// ---------------------------------------------------------------- 预览
const preview = reactive<{ visible: boolean; report?: TsReportVo; sections: TsReportSectionVo[]; active: string }>({ visible: false, sections: [], active: '' });
const previewContentRef = ref<HTMLDivElement>();
const chartRefs = new Map<string, HTMLDivElement>();
const charts = new Map<string, echarts.ECharts>();
const setChartRef = (code: string, el: HTMLDivElement | null) => {
  if (el) chartRefs.set(code, el);
  else chartRefs.delete(code);
};
const openPreview = async (row: TsReportTaskVo | TsReportVo) => {
  const rid = (row as TsReportTaskVo).reportId ?? (row as TsReportVo).reportId;
  const [r, s] = await Promise.all([getReport(rid as number | string), listReportSections(rid as number | string)]);
  preview.report = r.data;
  preview.sections = s.data || [];
  preview.active = preview.sections[0]?.sectionCode || '';
  detail.visible = false;
  preview.visible = true;
};
const renderAllCharts = () => {
  charts.forEach((c) => c.dispose());
  charts.clear();
  preview.sections.forEach((s) => {
    const el = chartRefs.get(s.sectionCode);
    if (!el || !s.chartJson) return;
    try {
      const cfg = JSON.parse(s.chartJson) as { type: string; x?: string[]; series?: { name: string; data: number[] }[]; data?: { name: string; value: number }[] };
      const chart = echarts.init(el);
      if (cfg.type === 'pie') {
        chart.setOption({ tooltip: { trigger: 'item' }, legend: { bottom: 0, type: 'scroll' }, series: [{ type: 'pie', radius: ['35%', '65%'], data: cfg.data || [], label: { formatter: '{b} {d}%' } }] });
      } else {
        const multi = (cfg.series || []).length > 1;
        chart.setOption({
          tooltip: { trigger: 'axis' },
          legend: { top: 0 },
          grid: { left: 56, right: multi ? 56 : 24, top: 36, bottom: 32 },
          xAxis: { type: 'category', data: cfg.x || [], axisLabel: { color: '#8c8c8c' } },
          yAxis: multi ? [{ type: 'value' }, { type: 'value', splitLine: { show: false } }] : [{ type: 'value' }],
          series: (cfg.series || []).map((se, i) => ({ name: se.name, type: i === 0 ? cfg.type : 'line', yAxisIndex: multi && i > 0 ? 1 : 0, smooth: true, data: se.data, barMaxWidth: 32, itemStyle: { color: ['#177FFF', '#52c41a', '#fa8c16'][i % 3] } }))
        });
      }
      charts.set(s.sectionCode, chart);
    } catch {
      /* 非法图表配置忽略 */
    }
  });
};
const scrollTo = (code: string) => {
  preview.active = code;
  previewContentRef.value?.querySelector(`#rpt-sec-${code}`)?.scrollIntoView({ behavior: 'smooth', block: 'start' });
};
const onPreviewScroll = () => {
  const box = previewContentRef.value;
  if (!box) return;
  const top = box.getBoundingClientRect().top;
  let cur = preview.active;
  box.querySelectorAll<HTMLElement>('.preview-section').forEach((sec) => {
    if (sec.getBoundingClientRect().top - top <= 40) cur = sec.dataset.code || cur;
  });
  preview.active = cur;
};
watch(
  () => preview.visible,
  (v) => {
    if (!v) {
      charts.forEach((c) => c.dispose());
      charts.clear();
      chartRefs.clear();
    }
  }
);

onMounted(async () => {
  await loadTemplates();
  // P04 需求洞察「生成需求热点分析报告」入口：/space-admin/analysis/report?action=create&template=TOPIC
  if (route.query.action === 'create') {
    openCreate(String(route.query.template || ''));
  }
});
</script>

<style lang="scss" scoped>
.section-group {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 4px 16px;
  width: 100%;
}
.section-item {
  height: auto;
  align-items: flex-start;
  margin-right: 0;
  :deep(.el-checkbox__label) {
    display: flex;
    flex-direction: column;
    line-height: 1.5;
    white-space: normal;
  }
  &__desc {
    font-size: 12px;
    color: #8c8c8c;
  }
}
.preview-meta {
  display: flex;
  align-items: center;
  font-size: 13px;
  color: #595959;
  padding-bottom: 12px;
  border-bottom: 1px solid #f0f0f0;
}
.preview-body {
  display: flex;
  gap: 16px;
  height: calc(100vh - 150px);
}
.preview-toc {
  width: 160px;
  flex: none;
  border-right: 1px solid #f0f0f0;
  padding-right: 8px;
  &__title {
    font-weight: 600;
    margin: 12px 0 8px;
  }
  &__item {
    display: block;
    padding: 6px 8px;
    border-radius: 4px;
    cursor: pointer;
    color: #595959;
    font-size: 13px;
    &:hover,
    &.active {
      background: #e6f1ff;
      color: #177fff;
    }
  }
}
.preview-content {
  flex: 1;
  overflow: auto;
  padding: 12px 8px 40px;
}
.preview-section {
  margin-bottom: 28px;
}
.rpt-chart {
  height: 300px;
  margin-top: 8px;
}
.rpt-html {
  line-height: 1.8;
  color: #262626;
  :deep(h3) {
    font-size: 16px;
    margin: 0 0 8px;
    padding-left: 10px;
    border-left: 3px solid #177fff;
  }
  :deep(table.rpt-table) {
    width: 100%;
    border-collapse: collapse;
    margin: 8px 0;
    font-size: 13px;
    th,
    td {
      border: 1px solid #ebeef5;
      padding: 6px 10px;
      text-align: left;
    }
    th {
      background: #fafafa;
      font-weight: 600;
    }
  }
  :deep(p.empty) {
    color: #bfbfbf;
  }
  :deep(ol) {
    padding-left: 20px;
  }
}
</style>
