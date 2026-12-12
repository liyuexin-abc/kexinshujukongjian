<!--
  标题：      spaceAdmin/eco/entry/index.vue
  功能：      P14 入驻与资质审核 + P15 入驻申请表代填（行业空间端 · 生态管理）
  说明：      列表（渠道 / 状态 / 身份筛选 + 待审核优先）+ 代填弹窗（招商 / 伙伴推荐渠道，主体信息 + 资质表格 + 附件，保存待提交 / 提交）
              + 详情审核弹窗（三步进度 + 主体描述 + 资质材料预览(留痕) / 打包下载 + 流转时间线 + 审核：分级 / 绑定账号 / 客户经理 / 通过 / 驳回(意见必填)）。
              复制黄金样板 P03 结构；状态值用 enums/trustspace，展示走字典 ts_partner_audit_status / ts_join_channel / ts_partner_role / ts_subject_type。
  当前版本：   2.0
  创建信息：   AI研发(W3) 2026-12-11
-->
<template>
  <div class="list-page p-4">
    <div class="page-head">
      <div>
        <div class="page-head__title">入驻与资质审核</div>
        <div class="page-head__desc">审核通过后自动完成：①生成伙伴编号 HB-{行业}-xxxxx 建立伙伴档案 ②资质材料归档 ③绑定登录账号并授予卖方 / 服务商角色。</div>
      </div>
      <el-button v-hasPermi="['ts:partnerApply:add']" type="primary" icon="Plus" @click="openForm()">录入入驻申请</el-button>
    </div>

    <el-card shadow="never" class="query-card mb-4">
      <el-form :model="query" inline label-width="80px" @submit.prevent="search">
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="主体名称 / 申请编号 / 信用代码" clearable style="width: 220px" @keyup.enter="search" /></el-form-item>
        <el-form-item label="入驻渠道">
          <el-select v-model="query.joinChannels" multiple collapse-tags clearable placeholder="全部" style="width: 180px">
            <el-option v-for="d in ts_join_channel" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="审核状态">
          <el-select v-model="query.auditStatusList" multiple collapse-tags clearable placeholder="全部" style="width: 180px">
            <el-option v-for="d in ts_partner_audit_status" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="申请身份">
          <el-select v-model="query.applyRoles" multiple collapse-tags clearable placeholder="全部" style="width: 160px">
            <el-option v-for="d in ts_partner_role" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="申请时间">
          <el-date-picker v-model="dateRange" type="daterange" value-format="YYYY-MM-DD" start-placeholder="开始" end-placeholder="结束" style="width: 240px" />
        </el-form-item>
        <el-form-item label="仅看我的"><el-switch v-model="query.mineOnly" @change="search" /></el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" :loading="loading" @click="search">查询</el-button>
          <el-button icon="Refresh" @click="handleReset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card shadow="never" class="table-card">
      <el-table v-loading="loading" :data="rows" border @sort-change="onSortChange">
        <el-table-column prop="applyNo" label="申请编号" width="170" fixed="left" />
        <el-table-column prop="subjectName" label="主体名称" min-width="200" sortable="custom">
          <template #default="{ row }"><b class="link" @click="openDetail(row)">{{ row.subjectName }}</b></template>
        </el-table-column>
        <el-table-column prop="subjectType" label="主体类型" width="110">
          <template #default="{ row }">{{ dictLabel(ts_subject_type, row.subjectType) }}</template>
        </el-table-column>
        <el-table-column prop="applyRole" label="申请身份" width="90">
          <template #default="{ row }">{{ dictLabel(ts_partner_role, row.applyRole) }}</template>
        </el-table-column>
        <el-table-column prop="industryNames" label="所属行业" width="120" show-overflow-tooltip />
        <el-table-column prop="joinChannel" label="渠道" width="100">
          <template #default="{ row }">
            <span>{{ dictLabel(ts_join_channel, row.joinChannel) }}</span>
            <el-tooltip v-if="row.recommenderName" :content="`推荐：${row.recommenderName}`"><el-icon class="ml-1 text-gray-400"><InfoFilled /></el-icon></el-tooltip>
          </template>
        </el-table-column>
        <el-table-column prop="contactPhone" label="联系人" width="150">
          <template #default="{ row }">{{ row.contactName }} {{ row.contactPhone }}</template>
        </el-table-column>
        <el-table-column prop="qualCount" label="资质" width="70" align="center" />
        <el-table-column prop="createByName" label="代填 / 申请人" width="110" />
        <el-table-column prop="applyTime" label="申请时间" width="150" sortable="custom">
          <template #default="{ row }">{{ parseTime(row.applyTime || row.createTime, '{y}-{m}-{d} {h}:{i}') }}</template>
        </el-table-column>
        <el-table-column prop="auditStatus" label="状态" width="100" sortable="custom">
          <template #default="{ row }"><span :class="pillClass(row.auditStatus)">{{ dictLabel(ts_partner_audit_status, row.auditStatus) }}</span></template>
        </el-table-column>
        <el-table-column label="操作" width="170" fixed="right">
          <template #default="{ row }">
            <el-button v-if="row.auditStatus === ApproveStatus.PENDING && canApprove" type="primary" link @click="openDetail(row)">审核</el-button>
            <el-button v-else type="primary" link @click="openDetail(row)">详情</el-button>
            <el-button v-if="row.canEdit" type="primary" link @click="openForm(row)">编辑</el-button>
            <el-button v-if="row.canEdit" type="danger" link @click="handleRemove(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
    </el-card>

    <!-- 代填 / 编辑 入驻申请（P15） -->
    <el-dialog v-model="form.visible" :title="form.data.applyId ? '编辑入驻申请' : '录入入驻申请（招商 / 推荐）'" width="860px" destroy-on-close append-to-body>
      <el-alert type="info" :closable="false" show-icon class="mb-4" title="由客户经理代企业填写。提交后进入管理员审核队列；审核通过将自动建立伙伴档案并生成 HB 编号。" />
      <el-form ref="formRef" :model="form.data" :rules="rules" label-width="110px">
        <el-divider content-position="left">主体信息</el-divider>
        <el-row :gutter="16">
          <el-col :span="12"><el-form-item label="主体名称" prop="subjectName"><el-input v-model="form.data.subjectName" maxlength="100" placeholder="企业 / 机构全称" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="信用代码" prop="creditCode"><el-input v-model="form.data.creditCode" maxlength="18" placeholder="18 位统一社会信用代码" @input="(v: string) => (form.data.creditCode = v.toUpperCase())" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="主体类型" prop="subjectType">
            <el-select v-model="form.data.subjectType" placeholder="请选择"><el-option v-for="d in ts_subject_type" :key="d.value" :label="d.label" :value="d.value" /></el-select>
          </el-form-item></el-col>
          <el-col :span="12"><el-form-item label="申请身份" prop="applyRole">
            <el-select v-model="form.data.applyRole" placeholder="请选择"><el-option v-for="d in ts_partner_role" :key="d.value" :label="d.label" :value="d.value" /></el-select>
          </el-form-item></el-col>
          <el-col :span="12"><el-form-item label="所属行业" prop="industryCodes">
            <el-select v-model="form.industries" multiple :multiple-limit="3" placeholder="最多 3 个">
              <el-option v-for="i in INDUSTRIES" :key="i.code" :label="i.name" :value="i.code">
                <span class="flex items-center gap-2"><span class="dotc" :style="{ background: i.color }" />{{ i.name }}</span>
              </el-option>
            </el-select>
          </el-form-item></el-col>
          <el-col :span="12"><el-form-item label="法定代表人" prop="legalPerson"><el-input v-model="form.data.legalPerson" maxlength="20" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="注册资本(万)" prop="registerCapital"><el-input-number v-model="form.data.registerCapital" :min="0" :precision="2" controls-position="right" style="width: 100%" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="成立日期" prop="establishDate"><el-date-picker v-model="form.data.establishDate" type="date" value-format="YYYY-MM-DD" style="width: 100%" /></el-form-item></el-col>
          <el-col :span="24"><el-form-item label="注册地址" prop="registerAddress"><el-input v-model="form.data.registerAddress" maxlength="200" /></el-form-item></el-col>
          <el-col :span="24"><el-form-item label="经营范围" prop="businessScope"><el-input v-model="form.data.businessScope" type="textarea" :rows="2" maxlength="1000" show-word-limit /></el-form-item></el-col>
          <el-col :span="24"><el-form-item label="能力描述" prop="capabilityDesc"><el-input v-model="form.data.capabilityDesc" type="textarea" :rows="2" maxlength="1000" show-word-limit placeholder="数据资源、技术能力、服务案例…" /></el-form-item></el-col>
        </el-row>
        <el-divider content-position="left">联系人与渠道</el-divider>
        <el-row :gutter="16">
          <el-col :span="8"><el-form-item label="联系人" prop="contactName"><el-input v-model="form.data.contactName" maxlength="30" /></el-form-item></el-col>
          <el-col :span="8"><el-form-item label="联系电话" prop="contactPhone"><el-input v-model="form.data.contactPhone" maxlength="11" /></el-form-item></el-col>
          <el-col :span="8"><el-form-item label="联系邮箱" prop="contactEmail"><el-input v-model="form.data.contactEmail" maxlength="60" /></el-form-item></el-col>
          <el-col :span="8"><el-form-item label="入驻渠道" prop="joinChannel">
            <el-radio-group v-model="form.data.joinChannel">
              <el-radio-button value="INVEST">招商</el-radio-button>
              <el-radio-button value="REFERRAL">伙伴推荐</el-radio-button>
            </el-radio-group>
          </el-form-item></el-col>
          <el-col v-if="form.data.joinChannel === 'REFERRAL'" :span="16"><el-form-item label="推荐伙伴" prop="recommenderId">
            <el-select v-model="form.data.recommenderId" filterable remote :remote-method="searchPartners" :loading="partnerLoading" placeholder="输入伙伴名称搜索">
              <el-option v-for="p in partnerOptions" :key="p.partnerId" :label="`${p.partnerName}（${p.partnerNo}）`" :value="p.partnerId" />
            </el-select>
          </el-form-item></el-col>
          <el-col :span="24"><el-form-item label="入驻说明" prop="joinDesc"><el-input v-model="form.data.joinDesc" type="textarea" :rows="2" maxlength="500" show-word-limit placeholder="合作意向、推荐理由等" /></el-form-item></el-col>
        </el-row>
        <el-divider content-position="left">资质材料 <span class="text-gray-400 text-12px">（提交时至少 1 份营业执照）</span></el-divider>
        <el-table :data="form.data.qualifications" border size="small" class="mb-2">
          <el-table-column label="类型" width="130">
            <template #default="{ row }">
              <el-select v-model="row.qualType" size="small"><el-option v-for="q in QUAL_TYPES" :key="q.value" :label="q.label" :value="q.value" /></el-select>
            </template>
          </el-table-column>
          <el-table-column label="资质名称" min-width="150"><template #default="{ row }"><el-input v-model="row.qualName" size="small" maxlength="100" /></template></el-table-column>
          <el-table-column label="证书编号" width="140"><template #default="{ row }"><el-input v-model="row.certNo" size="small" maxlength="60" /></template></el-table-column>
          <el-table-column label="发证机构" width="150"><template #default="{ row }"><el-input v-model="row.issuer" size="small" maxlength="100" /></template></el-table-column>
          <el-table-column label="有效期止" width="150"><template #default="{ row }"><el-date-picker v-model="row.validUntil" type="date" value-format="YYYY-MM-DD" size="small" style="width: 100%" /></template></el-table-column>
          <el-table-column label="关联文件" width="150">
            <template #default="{ $index }">
              <el-tooltip v-if="qualFileName($index)" :content="qualFileName($index)"><el-tag size="small" type="success" class="file-tag">{{ qualFileName($index) }}</el-tag></el-tooltip>
              <span v-else class="text-gray-400">第 {{ $index + 1 }} 个上传文件</span>
            </template>
          </el-table-column>
          <el-table-column label="" width="60" align="center">
            <template #default="{ $index }"><el-button type="danger" link icon="Delete" @click="form.data.qualifications.splice($index, 1)" /></template>
          </el-table-column>
        </el-table>
        <el-button size="small" icon="Plus" @click="addQual">添加资质</el-button>
        <el-form-item label="资质文件" class="mt-3" prop="attachmentOssIds">
          <file-upload v-model="form.attachments" :limit="10" :file-size="20" :file-type="['pdf', 'png', 'jpg', 'jpeg']" />
          <div class="text-gray-400 text-12px">上传的文件按顺序依次关联到上方资质行；多余文件作为其他附件保存。</div>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="form.visible = false">取消</el-button>
        <el-button :loading="form.saving" @click="save(false)">保存待提交</el-button>
        <el-button type="primary" :loading="form.saving" @click="save(true)">提交审核</el-button>
      </template>
    </el-dialog>

    <!-- 详情 / 审核（P14） -->
    <el-dialog v-model="detail.visible" :title="`入驻申请 · ${detail.data?.applyNo || ''}`" width="900px" destroy-on-close append-to-body>
      <template v-if="detail.data">
        <el-steps :active="stepActive" :process-status="detail.data.auditStatus === ApproveStatus.REJECTED ? 'error' : 'process'" finish-status="success" align-center class="mb-4">
          <el-step title="提交申请" :description="parseTime(detail.data.applyTime, '{y}-{m}-{d} {h}:{i}') || ''" />
          <el-step title="资质审核" :description="detail.data.auditUserName ? `${detail.data.auditUserName} ${parseTime(detail.data.auditTime, '{y}-{m}-{d} {h}:{i}')}` : ''" />
          <el-step title="建档开通" :description="detail.data.partnerNo || ''" />
        </el-steps>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="主体名称">{{ detail.data.subjectName }}</el-descriptions-item>
          <el-descriptions-item label="信用代码">{{ detail.data.creditCode }}</el-descriptions-item>
          <el-descriptions-item label="主体类型">{{ dictLabel(ts_subject_type, detail.data.subjectType) }}</el-descriptions-item>
          <el-descriptions-item label="申请身份">{{ dictLabel(ts_partner_role, detail.data.applyRole) }}</el-descriptions-item>
          <el-descriptions-item label="所属行业">{{ detail.data.industryNames }}</el-descriptions-item>
          <el-descriptions-item label="状态"><span :class="pillClass(detail.data.auditStatus)">{{ dictLabel(ts_partner_audit_status, detail.data.auditStatus) }}</span></el-descriptions-item>
          <el-descriptions-item label="法定代表人">{{ detail.data.legalPerson || '-' }}</el-descriptions-item>
          <el-descriptions-item label="注册资本 / 成立">{{ detail.data.registerCapital ?? '-' }} 万 / {{ detail.data.establishDate || '-' }}</el-descriptions-item>
          <el-descriptions-item label="联系人">{{ detail.data.contactName }} {{ detail.data.contactPhone }}</el-descriptions-item>
          <el-descriptions-item label="邮箱">{{ detail.data.contactEmail || '-' }}</el-descriptions-item>
          <el-descriptions-item label="入驻渠道">{{ dictLabel(ts_join_channel, detail.data.joinChannel) }}<span v-if="detail.data.recommenderName">（推荐：{{ detail.data.recommenderName }}）</span></el-descriptions-item>
          <el-descriptions-item label="代填 / 申请人">{{ detail.data.createByName || '-' }}</el-descriptions-item>
          <el-descriptions-item label="注册地址" :span="2">{{ detail.data.registerAddress || '-' }}</el-descriptions-item>
          <el-descriptions-item label="经营范围" :span="2">{{ detail.data.businessScope || '-' }}</el-descriptions-item>
          <el-descriptions-item label="能力描述" :span="2">{{ detail.data.capabilityDesc || '-' }}</el-descriptions-item>
          <el-descriptions-item label="入驻说明" :span="2">{{ detail.data.joinDesc || '-' }}</el-descriptions-item>
          <el-descriptions-item v-if="detail.data.rejectReason" label="驳回原因" :span="2"><span class="text-red-500">{{ detail.data.rejectReason }}</span></el-descriptions-item>
        </el-descriptions>

        <div class="mt-4 mb-2 flex items-center justify-between">
          <span class="font-600">资质材料（{{ detail.data.qualifications?.length || 0 }}）</span>
          <span>
            <el-button v-hasPermi="['ts:partnerApply:viewQual']" size="small" :loading="detail.qualLoading" @click="previewQuals">预览（留痕）</el-button>
            <el-button v-hasPermi="['ts:partnerApply:downloadQual']" size="small" icon="Download" :loading="detail.downloading" @click="downloadQuals">打包下载</el-button>
          </span>
        </div>
        <el-table :data="detail.data.qualifications || []" border size="small">
          <el-table-column prop="qualType" label="类型" width="110"><template #default="{ row }">{{ QUAL_TYPES.find((q) => q.value === row.qualType)?.label || row.qualType }}</template></el-table-column>
          <el-table-column prop="qualName" label="资质名称" min-width="160" />
          <el-table-column prop="certNo" label="证书编号" width="140" />
          <el-table-column prop="issuer" label="发证机构" width="160" show-overflow-tooltip />
          <el-table-column prop="validUntil" label="有效期止" width="110" />
          <el-table-column prop="status" label="状态" width="100"><template #default="{ row }"><span :class="pillClass(row.status)">{{ dictLabel(ts_qual_status, row.status) }}</span></template></el-table-column>
          <el-table-column label="文件" width="120">
            <template #default="{ row }"><el-link v-if="row.url && detail.previewed" type="primary" :href="row.url" target="_blank">{{ row.fileName || '查看' }}</el-link><span v-else class="text-gray-400">{{ row.ossId ? '预览后可查看' : '-' }}</span></template>
          </el-table-column>
        </el-table>
        <div v-if="detail.data.attachments?.length" class="mt-2">
          其他附件：<el-link v-for="a in detail.data.attachments" :key="a.attachmentId" type="primary" :href="a.url" target="_blank" class="mr-3">{{ a.fileName }}</el-link>
        </div>

        <div class="mt-4 mb-2 font-600">流转记录</div>
        <el-timeline>
          <el-timeline-item v-for="l in detail.data.logs" :key="l.logId" :timestamp="parseTime(l.operateTime) || ''" placement="top">
            <b>{{ l.nodeName }}</b> · {{ l.operatorName }} <span class="text-gray-400">{{ l.fromStatus || '' }}{{ l.fromStatus ? ' → ' : '' }}{{ l.toStatus || '' }}</span>
            <div v-if="l.opinion" class="text-gray-500">{{ l.opinion }}</div>
          </el-timeline-item>
        </el-timeline>

        <el-form v-if="canAudit" :model="audit" label-width="90px" class="mt-2 audit-form">
          <el-row :gutter="16">
            <el-col :span="8"><el-form-item label="初始分级">
              <el-select v-model="audit.partnerLevel"><el-option v-for="d in ts_partner_level" :key="d.value" :label="d.label" :value="d.value" /></el-select>
            </el-form-item></el-col>
            <el-col :span="8"><el-form-item label="绑定账号">
              <el-select v-model="audit.accountUserId" filterable remote clearable :remote-method="searchUsers" :loading="userLoading" placeholder="选填：企业登录账号">
                <el-option v-for="u in userOptions" :key="u.userId" :label="`${u.nickName}（${u.userName}）`" :value="u.userId" />
              </el-select>
            </el-form-item></el-col>
            <el-col :span="8"><el-form-item label="客户经理">
              <el-select v-model="audit.managerUserId" filterable remote clearable :remote-method="searchUsers" :loading="userLoading" placeholder="默认代填人">
                <el-option v-for="u in userOptions" :key="u.userId" :label="`${u.nickName}（${u.userName}）`" :value="u.userId" />
              </el-select>
            </el-form-item></el-col>
          </el-row>
          <el-form-item label="审核意见"><el-input v-model="audit.opinion" type="textarea" :rows="3" maxlength="500" show-word-limit placeholder="驳回时必填" /></el-form-item>
        </el-form>
      </template>
      <template #footer>
        <el-button @click="detail.visible = false">关闭</el-button>
        <template v-if="canAudit">
          <el-button v-hasPermi="['ts:partnerApply:reject']" type="danger" :loading="audit.saving" @click="doAudit(false)">驳回</el-button>
          <el-button v-hasPermi="['ts:partnerApply:approve']" type="primary" :loading="audit.saving" @click="doAudit(true)">审核通过</el-button>
        </template>
        <el-button v-else-if="detail.data?.canEdit" type="primary" @click="openForm(detail.data!)">编辑并重新提交</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts" name="EcoEntry">
import {
  listPartnerApply,
  getPartnerApply,
  savePartnerApply,
  submitPartnerApply,
  approvePartnerApply,
  rejectPartnerApply,
  removePartnerApply,
  listApplyQualifications,
  downloadApplyQualifications,
  listPartner
} from '@/api/trustspace/partner';
import type { TsPartnerApplyBo, TsPartnerApplyQuery, TsPartnerApplyVo, TsPartnerQualificationBo, TsPartnerVo, PartnerLevel } from '@/api/trustspace/partner/types';
import { ApproveStatus, INDUSTRIES, pillClass } from '@/enums/trustspace';
import { usePageList, useConfirmAction } from '@/hooks/trustspace';
import { parseTime } from '@/utils/ruoyi';
import { searchUserOptions } from '@/api/trustspace/common';
import type { TsUserOptionVo } from '@/api/trustspace/types';
import { useUserStore } from '@/store/modules/user';
import { listByIds } from '@/api/system/oss';
import type { FormInstance, FormRules } from 'element-plus';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const route = useRoute();
const userStore = useUserStore();
const { ts_partner_audit_status, ts_join_channel, ts_partner_role, ts_subject_type, ts_qual_status, ts_partner_level } = toRefs<any>(
  proxy?.useDict('ts_partner_audit_status', 'ts_join_channel', 'ts_partner_role', 'ts_subject_type', 'ts_qual_status', 'ts_partner_level')
);
const dictLabel = (opts: DictDataOption[] | undefined, v?: string) => opts?.find((o) => o.value === v)?.label || v || '-';
const QUAL_TYPES = [
  { value: 'LICENSE', label: '营业执照' },
  { value: 'CERT', label: '资质证明' },
  { value: 'OTHER', label: '其他' }
] as const;

const canApprove = computed(() => proxy?.$auth.hasPermi('ts:partnerApply:approve'));
const dateRange = ref<string[]>([]);
const { loading, rows, total, pageNum, pageSize, query, load, search, reset, onSortChange } = usePageList<TsPartnerApplyQuery, TsPartnerApplyVo>({
  fetcher: (q) => listPartnerApply({ ...q, applyTimeFrom: dateRange.value?.[0], applyTimeTo: dateRange.value?.[1] ? dateRange.value[1] + ' 23:59:59' : undefined }),
  initialQuery: () => ({ keyword: '', joinChannels: [], auditStatusList: [], applyRoles: [], mineOnly: false }),
  sortable: ['applyTime', 'subjectName', 'auditStatus', 'createTime']
});
const handleReset = () => {
  dateRange.value = [];
  reset();
};

// ---------------------------------------------------------------- 选人 / 选伙伴
const userOptions = ref<TsUserOptionVo[]>([]);
const userLoading = ref(false);
const searchUsers = async (kw: string) => {
  userLoading.value = true;
  try {
    userOptions.value = (await searchUserOptions({ keyword: kw, limit: 20 })).data || [];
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

// ---------------------------------------------------------------- 代填表单（P15）
const formRef = ref<FormInstance>();
const emptyQual = (): TsPartnerQualificationBo => ({ qualType: 'LICENSE', qualName: '营业执照', certNo: '', issuer: '', validUntil: undefined });
const emptyForm = (): TsPartnerApplyBo => ({
  subjectName: '', creditCode: '', subjectType: '', applyRole: '', industryCodes: '', legalPerson: '', contactName: '', contactPhone: '', contactEmail: '',
  joinChannel: 'INVEST', qualifications: [emptyQual()], attachmentOssIds: []
});
const form = reactive<{ visible: boolean; saving: boolean; data: TsPartnerApplyBo; industries: string[]; attachments: string; savedFiles: Record<string, string> }>({
  visible: false, saving: false, data: emptyForm(), industries: [], attachments: '', savedFiles: {}
});
const rules: FormRules = {
  subjectName: [{ required: true, message: '请输入主体名称', trigger: 'blur' }, { max: 100, message: '不超过 100 字', trigger: 'blur' }],
  creditCode: [{ required: true, message: '请输入统一社会信用代码', trigger: 'blur' }, { pattern: /^[0-9A-Z]{18}$/, message: '18 位大写字母与数字', trigger: 'blur' }],
  subjectType: [{ required: true, message: '请选择主体类型', trigger: 'change' }],
  applyRole: [{ required: true, message: '请选择申请身份', trigger: 'change' }],
  industryCodes: [{ validator: (_r, _v, cb) => (form.industries.length ? cb() : cb(new Error('请选择所属行业'))), trigger: 'change' }],
  legalPerson: [{ required: true, message: '请输入法定代表人', trigger: 'blur' }],
  contactName: [{ required: true, message: '请输入联系人', trigger: 'blur' }],
  contactPhone: [{ required: true, message: '请输入联系电话', trigger: 'blur' }, { pattern: /^1\d{10}$/, message: '手机号须为 11 位', trigger: 'blur' }],
  contactEmail: [{ required: true, message: '请输入联系邮箱', trigger: 'blur' }, { type: 'email', message: '邮箱格式不正确', trigger: 'blur' }],
  joinChannel: [{ required: true, message: '请选择入驻渠道', trigger: 'change' }],
  recommenderId: [{ validator: (_r, v, cb) => (form.data.joinChannel === 'REFERRAL' && !v ? cb(new Error('请选择推荐伙伴')) : cb()), trigger: 'change' }]
};
const addQual = () => form.data.qualifications.push({ qualType: 'CERT', qualName: '', certNo: '', issuer: '' });
/** 第 i 个资质行关联到的文件名：按上传顺序取第 i 个 ossId（文件名经 listByIds 解析缓存到 savedFiles） */
const uploadedIds = computed(() => (form.attachments ? form.attachments.split(',').filter(Boolean) : []));
const qualFileName = (i: number): string => {
  const id = uploadedIds.value[i] ?? form.data.qualifications[i]?.ossId;
  return id ? form.savedFiles[String(id)] || `文件#${id}` : '';
};
watch(uploadedIds, async (ids) => {
  const missing = ids.filter((id) => !form.savedFiles[id]);
  if (!missing.length) return;
  const res = await listByIds(missing.join(','));
  (res.data || []).forEach((o) => (form.savedFiles[String(o.ossId)] = o.originalName));
});
const openForm = async (row?: TsPartnerApplyVo) => {
  form.data = emptyForm();
  form.industries = [];
  form.attachments = '';
  form.savedFiles = {};
  if (row) {
    const d = (await getPartnerApply(row.applyId)).data;
    (d.qualifications || []).forEach((q) => q.ossId && (form.savedFiles[String(q.ossId)] = q.fileName || ''));
    form.data = {
      ...d,
      qualifications: (d.qualifications || []).map((q) => ({ qualId: q.qualId, qualType: q.qualType, qualName: q.qualName, certNo: q.certNo, issuer: q.issuer, validFrom: q.validFrom, validUntil: q.validUntil, ossId: q.ossId })),
      attachmentOssIds: (d.attachments || []).map((a) => a.ossId)
    } as TsPartnerApplyBo;
    form.industries = (d.industryCodes || '').split(',').filter(Boolean);
    form.attachments = [...(d.qualifications || []).map((q) => q.ossId), ...(d.attachments || []).map((a) => a.ossId)].filter(Boolean).join(',');
    if (d.recommenderId) partnerOptions.value = [{ partnerId: d.recommenderId, partnerName: d.recommenderName || '', partnerNo: '' } as TsPartnerVo];
    detail.visible = false;
  }
  form.visible = true;
};
const save = async (submit: boolean) => {
  await formRef.value?.validate();
  form.saving = true;
  try {
    form.data.industryCodes = form.industries.join(',');
    // 上传文件按顺序关联到资质行，其余作为附件
    const oss = form.attachments ? form.attachments.split(',').filter(Boolean) : [];
    form.data.qualifications.forEach((q, i) => (q.ossId = oss[i] ?? q.ossId));
    form.data.attachmentOssIds = oss.slice(form.data.qualifications.length);
    await (submit ? submitPartnerApply(form.data) : savePartnerApply(form.data));
    ElMessage.success(submit ? '申请已提交，等待管理员审核' : '已保存为待提交');
    form.visible = false;
    load();
  } finally {
    form.saving = false;
  }
};

// ---------------------------------------------------------------- 详情 / 审核（P14）
const detail = reactive<{ visible: boolean; data?: TsPartnerApplyVo; previewed: boolean; qualLoading: boolean; downloading: boolean }>({
  visible: false, previewed: false, qualLoading: false, downloading: false
});
const audit = reactive<{ opinion: string; partnerLevel: PartnerLevel; accountUserId?: number | string; managerUserId?: number | string; saving: boolean }>({
  opinion: '', partnerLevel: 'NORMAL', saving: false
});
const stepActive = computed(() => {
  const d = detail.data;
  if (!d) return 0;
  if (d.auditStatus === ApproveStatus.APPROVED) return 3;
  if (d.auditStatus === ApproveStatus.PENDING || d.auditStatus === ApproveStatus.REJECTED) return 1;
  return 0;
});
const canAudit = computed(() => detail.data?.auditStatus === ApproveStatus.PENDING && canApprove.value && String(detail.data?.createBy) !== String(userStore.userId));
const openDetail = async (row: TsPartnerApplyVo) => {
  detail.data = (await getPartnerApply(row.applyId)).data;
  detail.previewed = false;
  Object.assign(audit, { opinion: '', partnerLevel: 'NORMAL', accountUserId: undefined, managerUserId: undefined });
  detail.visible = true;
};
const previewQuals = async () => {
  if (!detail.data) return;
  detail.qualLoading = true;
  try {
    detail.data.qualifications = (await listApplyQualifications(detail.data.applyId)).data || [];
    detail.previewed = true;
    ElMessage.success('已进入预览态并留痕');
  } finally {
    detail.qualLoading = false;
  }
};
const downloadQuals = async () => {
  if (!detail.data) return;
  detail.downloading = true;
  try {
    const res: any = await downloadApplyQualifications(detail.data.applyId);
    const blob = new Blob([res], { type: 'application/zip' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `${detail.data.applyNo}-资质材料.zip`;
    a.click();
    URL.revokeObjectURL(url);
  } finally {
    detail.downloading = false;
  }
};
const doAudit = async (pass: boolean) => {
  if (!pass && !audit.opinion.trim()) return ElMessage.warning('驳回时请填写审核意见');
  if (pass) {
    try {
      await ElMessageBox.confirm('审核通过后将立即建立伙伴档案、生成伙伴编号并归档资质；如已选择绑定账号将授予相应角色，是否继续？', '确认通过', { type: 'warning' });
    } catch {
      return;
    }
  }
  audit.saving = true;
  try {
    const bo = { applyId: detail.data!.applyId, opinion: audit.opinion || undefined, partnerLevel: audit.partnerLevel, accountUserId: audit.accountUserId || undefined, managerUserId: audit.managerUserId || undefined };
    await (pass ? approvePartnerApply(bo) : rejectPartnerApply(bo));
    ElMessage.success(pass ? '已通过，伙伴档案已建立' : '已驳回');
    detail.visible = false;
    load();
  } finally {
    audit.saving = false;
  }
};

const { run } = useConfirmAction();
const handleRemove = (row: TsPartnerApplyVo) => run({ message: `确定删除申请「${row.subjectName}」？`, successText: '已删除' }, () => removePartnerApply(row.applyId), load);

onMounted(() => {
  if (route.query.action === 'create') openForm();
});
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
.dotc { display: inline-block; width: 10px; height: 10px; border-radius: 50%; flex-shrink: 0; }
.link { cursor: pointer; color: #262626; &:hover { color: var(--el-color-primary); } }
.font-600 { font-weight: 600; }
.text-12px { font-size: 12px; }
.audit-form { background: #fafafa; padding: 12px 12px 0; border-radius: 4px; }
.file-tag { max-width: 130px; overflow: hidden; text-overflow: ellipsis; }
</style>
