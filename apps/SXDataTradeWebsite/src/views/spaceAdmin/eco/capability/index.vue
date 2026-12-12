<!--
  标题：      spaceAdmin/eco/capability/index.vue
  功能：      P17 生态能力目录（行业空间端 · 生态管理）
  说明：      列表（来源 / 类型 / 场景标签 / 状态筛选，联系电话脱敏）+ 登记 / 编辑弹窗（内部能力选提供人 searchUserOptions；
              伙伴能力选伙伴）+ 详情抽屉（提供人列表）+ 启用 / 停用。NL 编号由后端 BizNoService 生成。
  当前版本：   2.0
  创建信息：   AI研发(W3) 2026-12-12
-->
<template>
  <div class="list-page p-4">
    <div class="page-head">
      <div>
        <div class="page-head__title">生态能力目录</div>
        <div class="page-head__desc">沉淀内部团队与生态伙伴的服务能力（产权登记 / 资产评估 / 撮合 / 方案 / 技术 / 咨询 / 培训），供需求匹配与方案引用。</div>
      </div>
      <el-button v-hasPermi="['ts:ecoCapability:add']" type="primary" icon="Plus" @click="openForm()">登记能力</el-button>
    </div>

    <el-card shadow="never" class="query-card mb-4">
      <el-form :model="query" inline label-width="80px" @submit.prevent="search">
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="能力名称 / 编号 / 服务内容 / 提供人" clearable style="width: 240px" @keyup.enter="search" /></el-form-item>
        <el-form-item label="来源">
          <el-radio-group v-model="query.capSource" @change="search">
            <el-radio-button value="">全部</el-radio-button>
            <el-radio-button value="INTERNAL">内部</el-radio-button>
            <el-radio-button value="PARTNER">生态伙伴</el-radio-button>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="能力类型">
          <el-select v-model="query.capabilityTypes" multiple collapse-tags clearable placeholder="全部" style="width: 200px">
            <el-option v-for="d in ts_capability_type" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="场景标签"><el-input v-model="query.sceneTag" placeholder="如 风控" clearable style="width: 120px" @keyup.enter="search" /></el-form-item>
        <el-form-item label="状态">
          <el-select v-model="query.status" clearable placeholder="全部" style="width: 100px">
            <el-option label="启用" value="0" /><el-option label="停用" value="1" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" :loading="loading" @click="search">查询</el-button>
          <el-button icon="Refresh" @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card shadow="never" class="table-card">
      <el-table v-loading="loading" :data="rows" border @sort-change="onSortChange">
        <el-table-column prop="capabilityNo" label="能力编号" width="170" fixed="left" />
        <el-table-column prop="capabilityName" label="能力名称" min-width="180" sortable="custom">
          <template #default="{ row }"><b class="link" @click="openDetail(row)">{{ row.capabilityName }}</b></template>
        </el-table-column>
        <el-table-column prop="capSource" label="来源" width="100" sortable="custom">
          <template #default="{ row }"><el-tag size="small" :type="row.capSource === 'INTERNAL' ? 'primary' : 'success'" effect="plain">{{ row.capSource === 'INTERNAL' ? '内部' : '生态伙伴' }}</el-tag></template>
        </el-table-column>
        <el-table-column prop="capabilityType" label="类型" width="100" sortable="custom"><template #default="{ row }">{{ dictLabel(ts_capability_type, row.capabilityType) }}</template></el-table-column>
        <el-table-column prop="providerNames" label="提供方" min-width="160" show-overflow-tooltip>
          <template #default="{ row }">{{ row.providerNames }}<span v-if="row.providerDept" class="text-gray-400"> · {{ row.providerDept }}</span></template>
        </el-table-column>
        <el-table-column prop="sceneTags" label="适用场景" min-width="160">
          <template #default="{ row }"><el-tag v-for="t in (row.sceneTags || '').split(',').filter(Boolean)" :key="t" size="small" class="mr-1" type="info">{{ t }}</el-tag></template>
        </el-table-column>
        <el-table-column prop="contactPhone" label="联系电话" width="120" />
        <el-table-column prop="updateTime" label="更新时间" width="150" sortable="custom"><template #default="{ row }">{{ parseTime(row.updateTime, '{y}-{m}-{d} {h}:{i}') }}</template></el-table-column>
        <el-table-column prop="status" label="状态" width="80" sortable="custom">
          <template #default="{ row }"><span :class="pillClass(row.status === '0' ? 'ACTIVE' : 'DISABLED')">{{ row.status === '0' ? '启用' : '停用' }}</span></template>
        </el-table-column>
        <el-table-column label="操作" width="160" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" link @click="openDetail(row)">详情</el-button>
            <el-button v-hasPermi="['ts:ecoCapability:edit']" type="primary" link @click="openForm(row)">编辑</el-button>
            <el-button v-if="row.status === '0'" v-hasPermi="['ts:ecoCapability:toggle']" type="danger" link @click="handleToggle(row, false)">停用</el-button>
            <el-button v-else v-hasPermi="['ts:ecoCapability:toggle']" type="success" link @click="handleToggle(row, true)">启用</el-button>
          </template>
        </el-table-column>
      </el-table>
      <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
    </el-card>

    <!-- 登记 / 编辑 -->
    <el-dialog v-model="form.visible" :title="form.data.capabilityId ? '编辑能力' : '登记能力'" width="720px" destroy-on-close append-to-body>
      <el-form ref="formRef" :model="form.data" :rules="rules" label-width="100px">
        <el-form-item label="能力来源" prop="capSource">
          <el-radio-group v-model="form.data.capSource" :disabled="!!form.data.capabilityId">
            <el-radio-button value="INTERNAL">内部能力</el-radio-button>
            <el-radio-button value="PARTNER">生态伙伴能力</el-radio-button>
          </el-radio-group>
        </el-form-item>
        <el-form-item v-if="form.data.capSource === 'PARTNER'" label="所属伙伴" prop="partnerId">
          <el-select v-model="form.data.partnerId" filterable remote :remote-method="searchPartners" :loading="partnerLoading" placeholder="输入伙伴名称搜索" style="width: 100%">
            <el-option v-for="p in partnerOptions" :key="p.partnerId" :label="`${p.partnerName}（${p.partnerNo}）`" :value="p.partnerId" />
          </el-select>
        </el-form-item>
        <el-form-item v-else label="提供人" prop="providerUserIds">
          <el-select v-model="form.data.providerUserIds" multiple filterable remote :remote-method="searchUsers" :loading="userLoading" placeholder="输入姓名搜索，可多选" style="width: 100%">
            <el-option v-for="u in userOptions" :key="u.userId" :label="`${u.nickName}（${u.deptName || u.userName}）`" :value="u.userId" />
          </el-select>
        </el-form-item>
        <el-row :gutter="16">
          <el-col :span="12"><el-form-item label="能力名称" prop="capabilityName"><el-input v-model="form.data.capabilityName" maxlength="40" show-word-limit /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="能力类型" prop="capabilityType">
            <el-select v-model="form.data.capabilityType" placeholder="请选择"><el-option v-for="d in ts_capability_type" :key="d.value" :label="d.label" :value="d.value" /></el-select>
          </el-form-item></el-col>
        </el-row>
        <el-form-item label="服务内容" prop="serviceContent"><el-input v-model="form.data.serviceContent" type="textarea" :rows="4" maxlength="1000" show-word-limit placeholder="服务范围、交付形式、典型案例…" /></el-form-item>
        <el-form-item label="适用场景" prop="sceneTags">
          <el-select v-model="form.tags" multiple filterable allow-create default-first-option :multiple-limit="5" placeholder="输入后回车，最多 5 个" style="width: 100%">
            <el-option v-for="t in form.tags" :key="t" :label="t" :value="t" />
          </el-select>
        </el-form-item>
        <el-row :gutter="16">
          <el-col :span="12"><el-form-item label="联系电话" prop="contactPhone"><el-input v-model="form.data.contactPhone" maxlength="11" placeholder="伙伴能力留空则取伙伴联系电话" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="备注" prop="remark"><el-input v-model="form.data.remark" maxlength="500" /></el-form-item></el-col>
        </el-row>
      </el-form>
      <template #footer>
        <el-button @click="form.visible = false">取消</el-button>
        <el-button type="primary" :loading="form.saving" @click="save">保存</el-button>
      </template>
    </el-dialog>

    <!-- 详情 -->
    <el-drawer v-model="detail.visible" :title="`能力档案 · ${detail.data?.capabilityNo || ''}`" size="560px" destroy-on-close>
      <template v-if="detail.data">
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="能力名称" :span="2">{{ detail.data.capabilityName }}</el-descriptions-item>
          <el-descriptions-item label="来源">{{ detail.data.capSource === 'INTERNAL' ? '内部' : '生态伙伴' }}</el-descriptions-item>
          <el-descriptions-item label="类型">{{ dictLabel(ts_capability_type, detail.data.capabilityType) }}</el-descriptions-item>
          <el-descriptions-item label="所属空间">{{ detail.data.spaceName || '-' }}</el-descriptions-item>
          <el-descriptions-item label="状态"><span :class="pillClass(detail.data.status === '0' ? 'ACTIVE' : 'DISABLED')">{{ detail.data.status === '0' ? '启用' : '停用' }}</span></el-descriptions-item>
          <el-descriptions-item v-if="detail.data.partnerName" label="所属伙伴" :span="2">{{ detail.data.partnerName }}（{{ detail.data.partnerNo }}）</el-descriptions-item>
          <el-descriptions-item label="提供方" :span="2">{{ detail.data.providerNames || '-' }}<span v-if="detail.data.providerDept"> · {{ detail.data.providerDept }}</span></el-descriptions-item>
          <el-descriptions-item label="联系电话">{{ detail.data.contactPhone || '-' }}</el-descriptions-item>
          <el-descriptions-item label="登记人">{{ detail.data.createByName || '-' }}</el-descriptions-item>
          <el-descriptions-item label="适用场景" :span="2">
            <el-tag v-for="t in (detail.data.sceneTags || '').split(',').filter(Boolean)" :key="t" size="small" class="mr-1" type="info">{{ t }}</el-tag>
            <span v-if="!detail.data.sceneTags">-</span>
          </el-descriptions-item>
          <el-descriptions-item label="服务内容" :span="2"><div class="pre-wrap">{{ detail.data.serviceContent }}</div></el-descriptions-item>
          <el-descriptions-item label="备注" :span="2">{{ detail.data.remark || '-' }}</el-descriptions-item>
        </el-descriptions>
        <template v-if="detail.data.providers?.length">
          <div class="mt-4 mb-2 font-600">提供人</div>
          <el-table :data="detail.data.providers" border size="small">
            <el-table-column prop="userName" label="姓名" width="120" />
            <el-table-column prop="deptName" label="部门" />
          </el-table>
        </template>
      </template>
    </el-drawer>
  </div>
</template>

<script setup lang="ts" name="EcoCapability">
import { listCapability, getCapability, addCapability, editCapability, toggleCapability } from '@/api/trustspace/capability';
import type { TsCapabilityBo, TsCapabilityQuery, TsCapabilityVo } from '@/api/trustspace/capability/types';
import { listPartner } from '@/api/trustspace/partner';
import type { TsPartnerVo } from '@/api/trustspace/partner/types';
import { pillClass } from '@/enums/trustspace';
import { usePageList, useConfirmAction } from '@/hooks/trustspace';
import { parseTime } from '@/utils/ruoyi';
import { searchUserOptions } from '@/api/trustspace/common';
import type { TsUserOptionVo } from '@/api/trustspace/types';
import type { FormInstance, FormRules } from 'element-plus';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_capability_type } = toRefs<any>(proxy?.useDict('ts_capability_type'));
const dictLabel = (opts: DictDataOption[] | undefined, v?: string) => opts?.find((o) => o.value === v)?.label || v || '-';

const { loading, rows, total, pageNum, pageSize, query, load, search, reset, onSortChange } = usePageList<TsCapabilityQuery, TsCapabilityVo>({
  fetcher: listCapability,
  initialQuery: () => ({ keyword: '', capSource: '', capabilityTypes: [], sceneTag: '', status: '' }),
  sortable: ['capabilityName', 'capabilityType', 'capSource', 'status', 'updateTime', 'createTime']
});

// ---------------------------------------------------------------- 选人 / 选伙伴
const userOptions = ref<TsUserOptionVo[]>([]);
const userLoading = ref(false);
const searchUsers = async (kw: string) => {
  userLoading.value = true;
  try {
    userOptions.value = (await searchUserOptions({ keyword: kw, limit: 30 })).data || [];
  } finally {
    userLoading.value = false;
  }
};
const partnerOptions = ref<TsPartnerVo[]>([]);
const partnerLoading = ref(false);
const searchPartners = async (kw: string) => {
  partnerLoading.value = true;
  try {
    partnerOptions.value = (await listPartner({ pageNum: 1, pageSize: 20, keyword: kw, coopStatusList: ['ACTIVE'] })).rows || [];
  } finally {
    partnerLoading.value = false;
  }
};

// ---------------------------------------------------------------- 表单
const formRef = ref<FormInstance>();
const emptyForm = (): TsCapabilityBo => ({ capSource: 'INTERNAL', capabilityName: '', capabilityType: '', serviceContent: '', sceneTags: '', contactPhone: '', remark: '', providerUserIds: [] });
const form = reactive<{ visible: boolean; saving: boolean; data: TsCapabilityBo; tags: string[] }>({ visible: false, saving: false, data: emptyForm(), tags: [] });
const rules: FormRules = {
  capSource: [{ required: true, message: '请选择能力来源', trigger: 'change' }],
  partnerId: [{ validator: (_r, v, cb) => (form.data.capSource === 'PARTNER' && !v ? cb(new Error('请选择所属伙伴')) : cb()), trigger: 'change' }],
  providerUserIds: [{ validator: (_r, v, cb) => (form.data.capSource === 'INTERNAL' && !(v && v.length) ? cb(new Error('请至少选择 1 名提供人')) : cb()), trigger: 'change' }],
  capabilityName: [{ required: true, message: '请输入能力名称', trigger: 'blur' }, { max: 40, message: '不超过 40 字', trigger: 'blur' }],
  capabilityType: [{ required: true, message: '请选择能力类型', trigger: 'change' }],
  serviceContent: [{ required: true, message: '请输入服务内容', trigger: 'blur' }],
  contactPhone: [{ pattern: /^$|^1\d{10}$/, message: '手机号须为 11 位', trigger: 'blur' }]
};
const openForm = async (row?: TsCapabilityVo) => {
  form.data = emptyForm();
  form.tags = [];
  if (row) {
    const d = (await getCapability(row.capabilityId)).data;
    form.data = {
      capabilityId: d.capabilityId, capSource: d.capSource, partnerId: d.partnerId, capabilityName: d.capabilityName, capabilityType: d.capabilityType,
      serviceContent: d.serviceContent, sceneTags: d.sceneTags, contactPhone: '', remark: d.remark, providerUserIds: (d.providers || []).map((p) => p.userId)
    };
    form.tags = (d.sceneTags || '').split(',').filter(Boolean);
    if (d.partnerId) partnerOptions.value = [{ partnerId: d.partnerId, partnerName: d.partnerName || '', partnerNo: d.partnerNo || '' } as TsPartnerVo];
    userOptions.value = (d.providers || []).map((p) => ({ userId: p.userId, nickName: p.userName || '', userName: '', deptName: p.deptName }));
  }
  form.visible = true;
};
const save = async () => {
  await formRef.value?.validate();
  form.saving = true;
  try {
    form.data.sceneTags = form.tags.join(',');
    await (form.data.capabilityId ? editCapability(form.data) : addCapability(form.data));
    ElMessage.success(form.data.capabilityId ? '已保存' : '能力已登记');
    form.visible = false;
    load();
  } finally {
    form.saving = false;
  }
};

// ---------------------------------------------------------------- 详情 / 启停
const detail = reactive<{ visible: boolean; data?: TsCapabilityVo }>({ visible: false });
const openDetail = async (row: TsCapabilityVo) => {
  detail.data = (await getCapability(row.capabilityId)).data;
  detail.visible = true;
};
const { run } = useConfirmAction();
const handleToggle = (row: TsCapabilityVo, enable: boolean) =>
  run({ message: `确定${enable ? '启用' : '停用'}能力「${row.capabilityName}」？${enable ? '' : '停用后不再参与需求匹配与方案引用。'}`, successText: enable ? '已启用' : '已停用' }, () => toggleCapability(row.capabilityId, enable), load);
</script>

<style lang="scss" scoped>
.page-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  margin-bottom: 16px;
  &__title { font-size: 18px; font-weight: 600; color: #262626; }
  &__desc { margin-top: 4px; font-size: 13px; color: #8c8c8c; }
}
.link { cursor: pointer; color: #262626; &:hover { color: var(--el-color-primary); } }
.font-600 { font-weight: 600; }
.pre-wrap { white-space: pre-wrap; }
</style>
