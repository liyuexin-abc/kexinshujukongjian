<!--
  标题：      ecoAdmin/support/capability/index.vue
  功能：      P06 能力资源库（生态管理端 · 支撑）—— 只读检索 + 详情抽屉 + 联系留痕
  说明：      内部能力 + 生态伙伴能力共表（ts_capability）；本页只读：来源页签 / 能力类型 / 场景标签云筛选、卡片列表、详情抽屉；
              「联系」按钮调 /trustspace/capability/query/{id}/contact 取明文并由后端 SensitiveLogService 留痕。
              登记 / 编辑 / 启停 走 W3 的能力写接口（本页仅在有权限时显示入口提示）。
  当前版本：   2.0
  创建信息：   AI研发（W4） 2026-12-12
-->
<template>
  <div class="list-page p-4">
    <div class="page-head">
      <div>
        <div class="page-head__title">能力资源库</div>
        <div class="page-head__desc">沉淀内部团队与生态伙伴的服务能力（产权登记 / 资产评估 / 撮合 / 方案 / 技术 / 咨询 / 培训），按场景标签快速检索并联系提供方。</div>
      </div>
    </div>

    <el-card shadow="never" class="query-card mb-4">
      <el-tabs v-model="sourceTab" class="src-tabs" @tab-change="search">
        <el-tab-pane label="全部能力" name="" />
        <el-tab-pane label="内部能力" name="INTERNAL" />
        <el-tab-pane label="生态伙伴能力" name="PARTNER" />
      </el-tabs>
      <el-form :model="query" inline label-width="70px" class="mt-2" @submit.prevent="search">
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="能力名称 / 编号 / 服务内容 / 提供方" clearable style="width: 240px" @keyup.enter="search" /></el-form-item>
        <el-form-item label="能力类型">
          <el-select v-model="query.capabilityTypes" multiple collapse-tags clearable placeholder="全部" style="width: 200px">
            <el-option v-for="d in ts_capability_type" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="含停用"><el-switch v-model="includeInactive" @change="search" /></el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" :loading="loading" @click="search">查询</el-button>
          <el-button icon="Refresh" @click="handleReset">重置</el-button>
        </el-form-item>
      </el-form>
      <div v-if="tagCloud.length" class="tag-cloud">
        <span class="text-xs text-gray-500 mr-2">场景标签：</span>
        <el-check-tag v-for="t in tagCloud" :key="t.tag" :checked="selectedTags.includes(t.tag)" class="mr-2 mb-1" @change="toggleTag(t.tag)">{{ t.tag }} <span class="text-gray-400">{{ t.count }}</span></el-check-tag>
      </div>
    </el-card>

    <el-card shadow="never" class="table-card">
      <div class="table-toolbar">
        <b>能力列表</b>
        <span class="ml-2 text-xs text-gray-400">共 {{ total }} 项</span>
        <span class="flex-1" />
        <el-radio-group v-model="view" size="small">
          <el-radio-button value="card">卡片</el-radio-button>
          <el-radio-button value="table">表格</el-radio-button>
        </el-radio-group>
      </div>
      <div v-loading="loading">
        <div v-if="!rows.length && !loading" class="empty-tip">没有符合条件的能力</div>
        <div v-else-if="view === 'card'" class="card-grid">
          <div v-for="row in rows" :key="row.capabilityId" class="obj-card" @click="openDetail(row)">
            <div class="obj-card__title">
              <el-tag size="small" :type="row.capSource === 'INTERNAL' ? 'primary' : 'success'" effect="dark">{{ row.capSource === 'INTERNAL' ? '内部' : '伙伴' }}</el-tag>
              <span class="flex-1 truncate">{{ row.capabilityName }}</span>
              <el-tag v-if="row.status === '1'" size="small" type="info">停用</el-tag>
            </div>
            <div class="obj-card__desc">{{ row.serviceContent }}</div>
            <div class="obj-card__meta">
              <span>{{ dictLabel(ts_capability_type, row.capabilityType) }}</span>
              <span>{{ row.capSource === 'INTERNAL' ? row.providerDept || row.providerNames : row.partnerName || row.providerNames }}</span>
              <span>{{ row.capabilityNo }}</span>
            </div>
            <div v-if="row.sceneTags" class="flex flex-wrap gap-1">
              <el-tag v-for="t in splitTags(row.sceneTags)" :key="t" size="small" type="info" effect="plain">{{ t }}</el-tag>
            </div>
            <div class="obj-card__foot">
              <span>{{ row.contactPhone || '—' }}</span>
              <span @click.stop>
                <el-button v-hasPermi="['ts:capability:viewContact']" type="primary" size="small" @click="doContact(row)">联系</el-button>
              </span>
            </div>
          </div>
        </div>
        <el-table v-else :data="rows" border @sort-change="onSortChange">
          <el-table-column prop="capabilityNo" label="编号" width="170" />
          <el-table-column prop="capabilityName" label="能力名称" min-width="200" sortable="custom">
            <template #default="{ row }"><b class="link" @click="openDetail(row)">{{ row.capabilityName }}</b></template>
          </el-table-column>
          <el-table-column label="来源" width="90"><template #default="{ row }"><el-tag size="small" :type="row.capSource === 'INTERNAL' ? 'primary' : 'success'">{{ row.capSource === 'INTERNAL' ? '内部' : '伙伴' }}</el-tag></template></el-table-column>
          <el-table-column label="类型" width="110" prop="capabilityType" sortable="custom"><template #default="{ row }">{{ dictLabel(ts_capability_type, row.capabilityType) }}</template></el-table-column>
          <el-table-column label="提供方" min-width="160" show-overflow-tooltip>
            <template #default="{ row }">{{ row.capSource === 'INTERNAL' ? `${row.providerNames || ''}${row.providerDept ? '（' + row.providerDept + '）' : ''}` : row.partnerName || row.providerNames }}</template>
          </el-table-column>
          <el-table-column prop="sceneTags" label="场景标签" min-width="160" show-overflow-tooltip />
          <el-table-column prop="contactPhone" label="联系电话" width="130" />
          <el-table-column label="状态" width="80"><template #default="{ row }"><el-tag size="small" :type="row.status === '0' ? 'success' : 'info'">{{ row.status === '0' ? '启用' : '停用' }}</el-tag></template></el-table-column>
          <el-table-column prop="updateTime" label="更新时间" width="150" sortable="custom"><template #default="{ row }">{{ fmtTime(row.updateTime) }}</template></el-table-column>
          <el-table-column label="操作" width="140" fixed="right">
            <template #default="{ row }">
              <el-button type="primary" link @click="openDetail(row)">详情</el-button>
              <el-button v-hasPermi="['ts:capability:viewContact']" type="primary" link @click="doContact(row)">联系</el-button>
            </template>
          </el-table-column>
        </el-table>
      </div>
      <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
    </el-card>

    <!-- 详情抽屉 -->
    <el-drawer v-model="detail.visible" size="640px" destroy-on-close>
      <template #header>
        <div class="flex items-center gap-2">
          <b class="text-base">{{ detail.data?.capabilityName || '能力详情' }}</b>
          <el-tag v-if="detail.data" size="small" :type="detail.data.capSource === 'INTERNAL' ? 'primary' : 'success'">{{ detail.data.capSource === 'INTERNAL' ? '内部能力' : '生态伙伴能力' }}</el-tag>
          <el-tag v-if="detail.data?.status === '1'" size="small" type="info">停用</el-tag>
        </div>
      </template>
      <div v-loading="detail.loading">
        <template v-if="detail.data">
          <el-descriptions :column="2" border size="small">
            <el-descriptions-item label="能力编号">{{ detail.data.capabilityNo }}</el-descriptions-item>
            <el-descriptions-item label="能力类型">{{ dictLabel(ts_capability_type, detail.data.capabilityType) }}</el-descriptions-item>
            <el-descriptions-item v-if="detail.data.capSource === 'PARTNER'" label="所属伙伴" :span="2">{{ detail.data.partnerName || detail.data.providerNames || '—' }}</el-descriptions-item>
            <el-descriptions-item v-else label="提供部门" :span="2">{{ detail.data.providerDept || '—' }}</el-descriptions-item>
            <el-descriptions-item label="提供人" :span="2">
              <template v-if="detail.data.providers?.length"><el-tag v-for="p in detail.data.providers" :key="p.userId" size="small" effect="plain" class="mr-1">{{ p.userName }}<span v-if="p.deptName" class="text-gray-400">（{{ p.deptName }}）</span></el-tag></template>
              <span v-else>{{ detail.data.providerNames || '—' }}</span>
            </el-descriptions-item>
            <el-descriptions-item label="联系电话" :span="2">
              <span>{{ detail.plainPhone || detail.data.contactPhone || '—' }}</span>
              <el-button v-if="detail.data.contactPhone && !detail.plainPhone" v-hasPermi="['ts:capability:viewContact']" link type="primary" size="small" class="ml-2" @click="doContact(detail.data, true)">查看明文</el-button>
            </el-descriptions-item>
            <el-descriptions-item label="场景标签" :span="2">
              <template v-if="detail.data.sceneTags"><el-tag v-for="t in splitTags(detail.data.sceneTags)" :key="t" size="small" type="info" effect="plain" class="mr-1">{{ t }}</el-tag></template>
              <span v-else>—</span>
            </el-descriptions-item>
            <el-descriptions-item label="服务内容" :span="2"><div class="pre-wrap">{{ detail.data.serviceContent }}</div></el-descriptions-item>
            <el-descriptions-item v-if="detail.data.remark" label="备注" :span="2">{{ detail.data.remark }}</el-descriptions-item>
            <el-descriptions-item label="登记时间">{{ fmtTime(detail.data.createTime) }}</el-descriptions-item>
            <el-descriptions-item label="更新时间">{{ fmtTime(detail.data.updateTime) }}</el-descriptions-item>
          </el-descriptions>
        </template>
      </div>
      <template #footer>
        <el-button @click="detail.visible = false">关闭</el-button>
        <el-button v-if="detail.data" v-hasPermi="['ts:capability:viewContact']" type="primary" @click="doContact(detail.data!, true)">联系提供方</el-button>
      </template>
    </el-drawer>
  </div>
</template>

<script setup lang="ts" name="SupportCapability">
import { getCapability, getCapabilityContact, getCapabilitySceneTags, listCapabilities } from '@/api/trustspace/capabilityQuery';
import type { CapSource, SceneTagItem, TsCapabilityQuery, TsCapabilityViewVo } from '@/api/trustspace/capabilityQuery/types';
import { usePageList } from '@/hooks/trustspace';
import { fmtTime } from '@/utils/trustspace/format';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_capability_type } = toRefs<any>(proxy?.useDict('ts_capability_type'));
const dictLabel = (dict: any[], v?: string) => dict?.find((d) => d.value === v)?.label ?? v ?? '—';
const splitTags = (t?: string) => (t || '').split(/[,，;；\s]+/).filter(Boolean).slice(0, 5);
const route = useRoute();

const sourceTab = ref<CapSource | ''>('');
const includeInactive = ref(false);
const selectedTags = ref<string[]>([]);
const view = ref<'card' | 'table'>('card');

const { loading, rows, total, pageNum, pageSize, query, load: rawLoad, search: rawSearch, reset, onSortChange } = usePageList<TsCapabilityQuery, TsCapabilityViewVo>({
  fetcher: listCapabilities,
  initialQuery: () => ({ keyword: '', capabilityTypes: [], sceneTags: [], capSource: '', activeOnly: true }),
  sortable: ['capabilityName', 'capabilityType', 'updateTime', 'createTime'],
  pageSize: 12,
  immediate: false
});
const sync = () => {
  query.capSource = sourceTab.value || undefined;
  query.sceneTags = [...selectedTags.value];
  query.activeOnly = !includeInactive.value;
};
const load = () => { sync(); return rawLoad(); };
const search = () => { sync(); return rawSearch(); };
const handleReset = () => { sourceTab.value = ''; includeInactive.value = false; selectedTags.value = []; sync(); return reset(); };
const toggleTag = (t: string) => {
  selectedTags.value = selectedTags.value.includes(t) ? selectedTags.value.filter((x) => x !== t) : [...selectedTags.value, t];
  search();
};

const tagCloud = ref<SceneTagItem[]>([]);
const loadTags = async () => {
  try { tagCloud.value = (await getCapabilitySceneTags()).data || []; } catch { tagCloud.value = []; }
};

// ---------------------------------------------------------------- 详情 / 联系
const detail = reactive<{ visible: boolean; loading: boolean; data?: TsCapabilityViewVo; plainPhone: string }>({ visible: false, loading: false, plainPhone: '' });
const openDetail = async (row: TsCapabilityViewVo) => {
  detail.visible = true;
  detail.loading = true;
  detail.plainPhone = '';
  try { detail.data = (await getCapability(row.capabilityId)).data; } finally { detail.loading = false; }
};
/** 联系：取明文（后端留痕）并以消息框展示 */
const doContact = async (row: TsCapabilityViewVo, inDrawer = false) => {
  const phone = (await getCapabilityContact(row.capabilityId)).data;
  if (inDrawer) detail.plainPhone = phone;
  const who = row.capSource === 'INTERNAL' ? row.providerNames || row.providerDept : row.partnerName || row.providerNames;
  ElMessageBox.alert(`<div style="line-height:1.9"><b>${row.capabilityName}</b><br/>提供方：${who || '—'}<br/>联系电话：<b style="font-size:16px">${phone}</b><br/><span style="color:#8c8c8c;font-size:12px">本次查看已留痕</span></div>`,
    '联系提供方', { dangerouslyUseHTMLString: true, confirmButtonText: '知道了' }).catch(() => undefined);
};

onMounted(async () => {
  if (route.query.capSource) sourceTab.value = String(route.query.capSource) as CapSource;
  await Promise.all([load(), loadTags()]);
  if (route.query.capabilityId) openDetail({ capabilityId: String(route.query.capabilityId) } as TsCapabilityViewVo);
});
</script>

<style lang="scss" scoped>
.src-tabs :deep(.el-tabs__header) { margin-bottom: 0; }
.tag-cloud { padding-top: 8px; border-top: 1px dashed #f0f0f0; display: flex; flex-wrap: wrap; align-items: center; }
.truncate { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.pre-wrap { white-space: pre-wrap; word-break: break-word; line-height: 1.7; }
</style>
