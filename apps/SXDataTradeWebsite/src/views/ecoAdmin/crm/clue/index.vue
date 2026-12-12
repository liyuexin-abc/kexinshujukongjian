<!--
  标题：      ecoAdmin/crm/clue/index.vue
  功能：      P10 线索管理（生态管理端 · 商机管理）：快捷筛选 MINE/DEPT/OVERDUE + 查询区 + 列表（超期 7 天黄 / 15 天红、电话脱敏 + 查看完整留痕）
              + 登记/编辑弹窗（searchUserOptions 选负责人；来源 PARTNER 时伙伴选择器）+ 详情抽屉（跟进时间线 + 跟进表单 + 转商机弹窗 + 标记失效 + 改派）。
  说明：      数据来源 /trustspace/clue/**；状态值用 api/trustspace/clue/types 的 CLUE_STATUS 与字典 ts_clue_status / ts_clue_source / ts_clue_level / ts_follow_type。
              ?clueId= 直接打开详情抽屉；?action=create 直接打开登记弹窗（工作台 / 待办跳转）。
  当前版本：   2.0
  创建信息：   AI研发 2026-12-12
-->
<template>
  <div class="list-page p-4">
    <div class="page-head">
      <div>
        <div class="page-head__title">线索管理</div>
        <div class="page-head__desc">登记并跟进销售线索；7 天未跟进标黄、15 天标红；确认意向后转为商机，由商机看板继续推进。</div>
      </div>
      <div class="flex gap-2">
        <el-button v-hasPermi="['ts:clue:query']" icon="Download" @click="handleExport">导出</el-button>
        <el-button v-hasPermi="['ts:clue:add']" type="primary" icon="Plus" @click="openForm()">登记线索</el-button>
      </div>
    </div>

    <el-card shadow="never" class="query-card mb-4">
      <div class="quick-bar mb-3">
        <el-check-tag v-for="q in QUICKS" :key="q.value" :checked="query.quick === q.value" class="mr-2" @change="toggleQuick(q.value)">{{ q.label }}</el-check-tag>
      </div>
      <el-form :model="query" inline label-width="70px" @submit.prevent="search">
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="线索 / 客户 / 编号 / 联系人" clearable maxlength="50" style="width: 220px" @keyup.enter="search" /></el-form-item>
        <el-form-item label="状态">
          <el-select v-model="query.statusList" multiple collapse-tags clearable placeholder="全部" style="width: 180px">
            <el-option v-for="d in ts_clue_status" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="来源">
          <el-select v-model="query.sourceList" multiple collapse-tags clearable placeholder="全部" style="width: 160px">
            <el-option v-for="d in ts_clue_source" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="等级">
          <el-select v-model="query.levelList" multiple clearable placeholder="全部" style="width: 120px">
            <el-option v-for="d in ts_clue_level" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="行业">
          <el-select v-model="query.industryCodes" multiple collapse-tags clearable placeholder="全部" style="width: 160px">
            <el-option v-for="i in INDUSTRIES" :key="i.code" :label="i.name" :value="i.code" />
          </el-select>
        </el-form-item>
        <el-form-item label="登记时间"><el-date-picker v-model="dateRange" type="daterange" value-format="YYYY-MM-DD" start-placeholder="开始" end-placeholder="结束" style="width: 240px" /></el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" :loading="loading" @click="search">查询</el-button>
          <el-button icon="Refresh" @click="handleReset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card shadow="never" class="table-card">
      <div class="table-toolbar">
        <b>线索列表</b><span class="text-xs text-gray-400 ml-2">共 {{ total }} 条</span>
        <span class="ml-auto text-xs text-gray-400"><span class="od-dot od-dot--warn" /> 7 天未跟进 <span class="od-dot od-dot--danger ml-2" /> 15 天未跟进</span>
      </div>
      <el-table v-loading="loading" :data="rows" border :row-class-name="rowClass" @sort-change="onSortChange">
        <el-table-column label="线索" min-width="240" fixed="left">
          <template #default="{ row }">
            <b class="link" @click="openDetail(row)">{{ row.clueName }}</b>
            <div class="text-xs text-gray-400">{{ row.clueNo }}</div>
          </template>
        </el-table-column>
        <el-table-column prop="customerName" label="客户" min-width="160" show-overflow-tooltip />
        <el-table-column label="行业" width="100">
          <template #default="{ row }"><span class="flex items-center gap-1"><span class="dotc" :style="{ background: industryOf(row.industryCode)?.color }" />{{ row.industryName }}</span></template>
        </el-table-column>
        <el-table-column label="来源" width="110">
          <template #default="{ row }">
            {{ dictLabel(ts_clue_source, row.clueSource) }}
            <div v-if="row.referrerPartnerName" class="text-xs text-gray-400">{{ row.referrerPartnerName }}</div>
          </template>
        </el-table-column>
        <el-table-column label="联系人" width="150">
          <template #default="{ row }">{{ row.contactName }}<div class="text-xs text-gray-400">{{ row.contactPhone }}</div></template>
        </el-table-column>
        <el-table-column prop="budget" label="预算(元)" width="110" align="right" sortable="custom"><template #default="{ row }">{{ fmtAmount(row.budget) }}</template></el-table-column>
        <el-table-column prop="clueLevel" label="等级" width="70" align="center" sortable="custom">
          <template #default="{ row }"><el-tag size="small" :type="levelType(row.clueLevel)" effect="plain">{{ row.clueLevel }}</el-tag></template>
        </el-table-column>
        <el-table-column prop="clueStatus" label="状态" width="100" sortable="custom">
          <template #default="{ row }"><span :class="pillClass(row.clueStatus)">{{ dictLabel(ts_clue_status, row.clueStatus) }}</span></template>
        </el-table-column>
        <el-table-column prop="lastFollowTime" label="跟进" width="150" sortable="custom">
          <template #default="{ row }">
            <span :class="overdueClass(row.overdueLevel)">{{ row.followCount }} 次 · {{ row.idleDays }} 天未跟进</span>
            <div class="text-xs text-gray-400">{{ fmtTime(row.lastFollowTime) }}</div>
          </template>
        </el-table-column>
        <el-table-column label="负责人" width="110"><template #default="{ row }">{{ row.ownerName }}<div class="text-xs text-gray-400">{{ row.ownerDeptName || '' }}</div></template></el-table-column>
        <el-table-column prop="createTime" label="登记时间" width="150" sortable="custom"><template #default="{ row }">{{ fmtTime(row.createTime) }}</template></el-table-column>
        <el-table-column label="操作" width="220" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" @click="openDetail(row)">详情</el-button>
            <el-button v-if="row.canEdit" v-hasPermi="['ts:clue:follow']" link type="primary" @click="openDetail(row, 'follow')">跟进</el-button>
            <el-button v-if="row.canEdit" v-hasPermi="['ts:clue:edit']" link type="primary" @click="openForm(row)">编辑</el-button>
            <el-button v-if="row.canEdit" v-hasPermi="['ts:clue:toOpportunity']" link type="success" @click="openConvert(row)">转商机</el-button>
            <el-button v-if="row.canEdit" v-hasPermi="['ts:clue:invalid']" link type="danger" @click="openInvalid(row)">失效</el-button>
          </template>
        </el-table-column>
      </el-table>
      <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
    </el-card>

    <!-- 登记 / 编辑 -->
    <el-dialog v-model="form.visible" :title="form.data.clueId ? '编辑线索' : '登记线索'" width="760px" destroy-on-close append-to-body>
      <el-form ref="formRef" :model="form.data" :rules="rules" label-width="100px">
        <el-row :gutter="16">
          <el-col :span="12"><el-form-item label="线索名称" prop="clueName"><el-input v-model="form.data.clueName" maxlength="60" show-word-limit placeholder="如：某集团-供应链金融数据服务" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="客户名称" prop="customerName"><el-input v-model="form.data.customerName" maxlength="100" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="线索来源" prop="clueSource">
            <el-select v-model="form.data.clueSource" placeholder="请选择" @change="onSourceChange"><el-option v-for="d in ts_clue_source" :key="d.value" :label="d.label" :value="d.value" /></el-select>
          </el-form-item></el-col>
          <el-col v-if="form.data.clueSource === 'PARTNER'" :span="12"><el-form-item label="推荐伙伴" prop="referrerPartnerId">
            <el-select v-model="form.data.referrerPartnerId" filterable remote :remote-method="searchPartners" :loading="partnerLoading" placeholder="输入伙伴名称搜索" @change="onPartnerChange">
              <el-option v-for="p in partnerOptions" :key="p.partnerId" :label="p.partnerName" :value="p.partnerId" />
            </el-select>
          </el-form-item></el-col>
          <el-col :span="12"><el-form-item label="所属行业" prop="industryCode">
            <el-select v-model="form.data.industryCode" placeholder="请选择"><el-option v-for="i in INDUSTRIES" :key="i.code" :label="i.name" :value="i.code"><span class="flex items-center gap-2"><span class="dotc" :style="{ background: i.color }" />{{ i.name }}</span></el-option></el-select>
          </el-form-item></el-col>
          <el-col :span="12"><el-form-item label="线索等级" prop="clueLevel">
            <el-radio-group v-model="form.data.clueLevel"><el-radio-button v-for="d in ts_clue_level" :key="d.value" :value="d.value">{{ d.label }}</el-radio-button></el-radio-group>
          </el-form-item></el-col>
          <el-col :span="12"><el-form-item label="联系人" prop="contactName"><el-input v-model="form.data.contactName" maxlength="30" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="职务" prop="contactTitle"><el-input v-model="form.data.contactTitle" maxlength="30" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="联系电话" prop="contactPhone"><el-input v-model="form.data.contactPhone" maxlength="11" placeholder="11 位手机号" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="预算(元)" prop="budget"><el-input-number v-model="form.data.budget" :min="0" :precision="2" :controls="false" style="width: 100%" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="预计成交" prop="expectedDealDate"><el-date-picker v-model="form.data.expectedDealDate" type="date" value-format="YYYY-MM-DD" style="width: 100%" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="负责人" prop="ownerUserId">
            <el-select v-model="form.data.ownerUserId" filterable remote :remote-method="searchUsers" :loading="userLoading" :disabled="!!form.data.clueId && !canReassign" placeholder="默认本人">
              <el-option v-for="u in userOptions" :key="u.userId" :label="`${u.nickName}（${u.deptName || u.userName}）`" :value="u.userId" />
            </el-select>
          </el-form-item></el-col>
          <el-col :span="24"><el-form-item label="需求意向" prop="intention"><el-input v-model="form.data.intention" type="textarea" :rows="3" maxlength="1000" show-word-limit placeholder="客户的数据需求、应用场景、决策链等" /></el-form-item></el-col>
        </el-row>
      </el-form>
      <template #footer>
        <el-button @click="form.visible = false">取消</el-button>
        <el-button type="primary" :loading="form.saving" @click="saveForm">{{ form.data.clueId ? '保存' : '登记' }}</el-button>
      </template>
    </el-dialog>

    <!-- 详情抽屉 -->
    <el-drawer v-model="detail.visible" size="820px" destroy-on-close>
      <template #header>
        <div class="flex items-center gap-2">
          <b class="text-base">{{ detail.data?.clueName || '线索详情' }}</b>
          <span v-if="detail.data" :class="pillClass(detail.data.clueStatus)">{{ dictLabel(ts_clue_status, detail.data.clueStatus) }}</span>
          <el-tag v-if="detail.data" size="small" :type="levelType(detail.data.clueLevel)" effect="plain">{{ detail.data.clueLevel }} 级</el-tag>
          <span v-if="detail.data && detail.data.overdueLevel !== 'NONE'" :class="overdueClass(detail.data.overdueLevel)">{{ detail.data.idleDays }} 天未跟进</span>
        </div>
      </template>
      <div v-loading="detail.loading">
        <template v-if="detail.data">
          <el-alert v-if="detail.data.clueStatus === CLUE_STATUS.CONVERTED" type="success" show-icon :closable="false" class="mb-3"
            :title="`已转为商机 ${detail.data.opportunityNo || ''}`">
            <template #default><el-link type="primary" @click="goOpportunity(detail.data!)">前往商机管理查看</el-link></template>
          </el-alert>
          <el-alert v-if="detail.data.clueStatus === CLUE_STATUS.INVALID" type="info" show-icon :closable="false" class="mb-3" :title="`已失效：${detail.data.invalidReason || ''}`" />
          <el-descriptions :column="3" border size="small" class="mb-4">
            <el-descriptions-item label="线索编号">{{ detail.data.clueNo }}</el-descriptions-item>
            <el-descriptions-item label="客户" :span="2">{{ detail.data.customerName }}</el-descriptions-item>
            <el-descriptions-item label="行业"><span class="flex items-center gap-1"><span class="dotc" :style="{ background: industryOf(detail.data.industryCode)?.color }" />{{ detail.data.industryName }}</span></el-descriptions-item>
            <el-descriptions-item label="来源">{{ dictLabel(ts_clue_source, detail.data.clueSource) }}{{ detail.data.referrerPartnerName ? ` · ${detail.data.referrerPartnerName}` : '' }}</el-descriptions-item>
            <el-descriptions-item label="负责人">{{ detail.data.ownerName }}（{{ detail.data.ownerDeptName || '—' }}）</el-descriptions-item>
            <el-descriptions-item label="联系人">{{ detail.data.contactName }} {{ detail.data.contactTitle || '' }}</el-descriptions-item>
            <el-descriptions-item label="联系电话" :span="2">
              {{ detail.data.contactPhone }}
              <el-button v-if="!detail.plain" link type="primary" size="small" class="ml-2" @click="viewPlain">查看完整</el-button>
              <span v-else class="text-xs text-gray-400 ml-2">（已留痕）</span>
            </el-descriptions-item>
            <el-descriptions-item label="预算">{{ fmtAmount(detail.data.budget) }} 元</el-descriptions-item>
            <el-descriptions-item label="预计成交">{{ detail.data.expectedDealDate || '—' }}</el-descriptions-item>
            <el-descriptions-item label="下次跟进">{{ fmtTime(detail.data.nextFollowTime) }}</el-descriptions-item>
            <el-descriptions-item label="登记">{{ detail.data.createByName || '—' }} · {{ fmtTime(detail.data.createTime) }}</el-descriptions-item>
            <el-descriptions-item label="最近跟进" :span="2">{{ fmtTime(detail.data.lastFollowTime) }}（共 {{ detail.data.followCount }} 次）</el-descriptions-item>
            <el-descriptions-item label="需求意向" :span="3"><div class="pre-wrap">{{ detail.data.intention }}</div></el-descriptions-item>
          </el-descriptions>

          <el-card v-if="detail.data.canEdit && hasPermi('ts:clue:follow')" shadow="never" class="mb-4 follow-card">
            <template #header><b>新增跟进</b></template>
            <el-form ref="followRef" :model="follow.data" :rules="followRules" label-width="80px">
              <el-row :gutter="16">
                <el-col :span="8"><el-form-item label="方式" prop="followType">
                  <el-select v-model="follow.data.followType"><el-option v-for="d in ts_follow_type" :key="d.value" :label="d.label" :value="d.value" /></el-select>
                </el-form-item></el-col>
                <el-col :span="8"><el-form-item label="下次跟进" prop="nextFollowTime"><el-date-picker v-model="follow.data.nextFollowTime" type="datetime" value-format="YYYY-MM-DD HH:mm:ss" style="width: 100%" /></el-form-item></el-col>
                <el-col :span="8"><el-form-item label="调整等级" prop="clueLevel">
                  <el-radio-group v-model="follow.data.clueLevel"><el-radio-button v-for="d in ts_clue_level" :key="d.value" :value="d.value">{{ d.label }}</el-radio-button></el-radio-group>
                </el-form-item></el-col>
                <el-col :span="24"><el-form-item label="内容" prop="content"><el-input v-model="follow.data.content" type="textarea" :rows="2" maxlength="1000" show-word-limit placeholder="沟通要点 / 客户反馈 / 下一步" /></el-form-item></el-col>
              </el-row>
              <div class="text-right"><el-button type="primary" :loading="follow.saving" @click="saveFollow">提交跟进</el-button></div>
            </el-form>
          </el-card>

          <div class="mb-2 font-600">跟进记录</div>
          <el-timeline v-if="detail.data.follows?.length">
            <el-timeline-item v-for="f in detail.data.follows" :key="f.followId" :timestamp="fmtTime(f.followTime)" placement="top">
              <el-tag size="small" effect="plain" class="mr-2">{{ dictLabel(ts_follow_type, f.followType) }}</el-tag><b>{{ f.followUserName }}</b>
              <div class="pre-wrap text-gray-600 mt-1">{{ f.content }}</div>
              <div v-if="f.nextFollowTime" class="text-xs text-gray-400">下次跟进：{{ fmtTime(f.nextFollowTime) }}</div>
            </el-timeline-item>
          </el-timeline>
          <div v-else class="empty-tip">暂无跟进记录</div>
        </template>
      </div>
      <template #footer>
        <div class="flex justify-between w-full">
          <div>
            <el-button v-if="detail.data?.canEdit && canReassign" v-hasPermi="['ts:clue:reassign']" @click="openReassign">改派</el-button>
          </div>
          <div>
            <el-button @click="detail.visible = false">关闭</el-button>
            <template v-if="detail.data?.canEdit">
              <el-button v-hasPermi="['ts:clue:edit']" @click="openForm(detail.data!)">编辑</el-button>
              <el-button v-hasPermi="['ts:clue:invalid']" type="danger" plain @click="openInvalid(detail.data!)">标记失效</el-button>
              <el-button v-hasPermi="['ts:clue:toOpportunity']" type="success" @click="openConvert(detail.data!)">转为商机</el-button>
            </template>
          </div>
        </div>
      </template>
    </el-drawer>

    <!-- 转商机 -->
    <el-dialog v-model="convert.visible" title="转为商机" width="680px" destroy-on-close append-to-body>
      <el-alert type="info" :closable="false" show-icon class="mb-4" title="转化后线索状态变为「已转商机」且不可再编辑；商机从「初步接触」阶段开始，客户 / 行业 / 负责人沿用线索。" />
      <el-form ref="convertRef" :model="convert.data" :rules="convertRules" label-width="100px">
        <el-form-item label="商机名称" prop="opportunityName"><el-input v-model="convert.data.opportunityName" maxlength="60" show-word-limit /></el-form-item>
        <el-row :gutter="16">
          <el-col :span="12"><el-form-item label="预计金额(元)" prop="expectedAmount"><el-input-number v-model="convert.data.expectedAmount" :min="0.01" :precision="2" :controls="false" style="width: 100%" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="预计签约" prop="expectedSignDate"><el-date-picker v-model="convert.data.expectedSignDate" type="date" value-format="YYYY-MM-DD" style="width: 100%" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="决策人" prop="decisionMaker"><el-input v-model="convert.data.decisionMaker" maxlength="30" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="决策人职务" prop="decisionTitle"><el-input v-model="convert.data.decisionTitle" maxlength="30" /></el-form-item></el-col>
          <el-col :span="24"><el-form-item label="竞争对手" prop="competitors"><el-input v-model="convert.data.competitors" maxlength="200" /></el-form-item></el-col>
          <el-col :span="24"><el-form-item label="协同人" prop="memberUserIds">
            <el-select v-model="convert.data.memberUserIds" multiple filterable remote :remote-method="searchUsers" :loading="userLoading" :multiple-limit="5" placeholder="输入姓名搜索，最多 5 人" style="width: 100%">
              <el-option v-for="u in userOptions" :key="u.userId" :label="`${u.nickName}（${u.deptName || u.userName}）`" :value="u.userId" />
            </el-select>
          </el-form-item></el-col>
        </el-row>
      </el-form>
      <template #footer>
        <el-button @click="convert.visible = false">取消</el-button>
        <el-button type="success" :loading="convert.saving" @click="doConvert">确认转化</el-button>
      </template>
    </el-dialog>

    <!-- 失效 -->
    <el-dialog v-model="invalid.visible" title="标记失效" width="520px" destroy-on-close append-to-body>
      <el-form ref="invalidRef" :model="invalid.data" :rules="{ invalidReason: [{ required: true, message: '请填写失效原因', trigger: 'blur' }] }" label-width="80px">
        <el-form-item label="失效原因" prop="invalidReason"><el-input v-model="invalid.data.invalidReason" type="textarea" :rows="3" maxlength="500" show-word-limit placeholder="如：客户预算取消 / 需求不匹配 / 联系不上" /></el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="invalid.visible = false">取消</el-button>
        <el-button type="danger" :loading="invalid.saving" @click="doInvalid">确认失效</el-button>
      </template>
    </el-dialog>

    <!-- 改派 -->
    <el-dialog v-model="reassign.visible" title="改派负责人" width="480px" destroy-on-close append-to-body>
      <el-form label-width="80px">
        <el-form-item label="新负责人">
          <el-select v-model="reassign.ownerUserId" filterable remote :remote-method="searchUsers" :loading="userLoading" placeholder="输入姓名搜索" style="width: 100%">
            <el-option v-for="u in userOptions" :key="u.userId" :label="`${u.nickName}（${u.deptName || u.userName}）`" :value="u.userId" />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="reassign.visible = false">取消</el-button>
        <el-button type="primary" :loading="reassign.saving" :disabled="!reassign.ownerUserId" @click="doReassign">确认改派</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts" name="CrmClue">
import { addClue, convertClue, editClue, exportClue, followClue, getClue, invalidClue, listClue, listPartnerOptions, reassignClue } from '@/api/trustspace/clue';
import { CLUE_STATUS } from '@/api/trustspace/clue/types';
import type { ClueQuick, PartnerOption, TsClueBo, TsClueConvertBo, TsClueFollowBo, TsClueQuery, TsClueVo } from '@/api/trustspace/clue/types';
import { searchUserOptions } from '@/api/trustspace/common';
import type { TsUserOptionVo } from '@/api/trustspace/types';
import { INDUSTRIES, industryOf, pillClass } from '@/enums/trustspace';
import { useConfirmAction, usePageList } from '@/hooks/trustspace';
import { fmtAmount, fmtTime } from '@/utils/trustspace/format';
import { useUserStore } from '@/store/modules/user';
import type { FormInstance, FormRules } from 'element-plus';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const route = useRoute();
const router = useRouter();
const userStore = useUserStore();
const { ts_clue_status, ts_clue_source, ts_clue_level, ts_follow_type } = toRefs<any>(proxy?.useDict('ts_clue_status', 'ts_clue_source', 'ts_clue_level', 'ts_follow_type'));
const dictLabel = (dict: any[] | undefined, v?: string) => dict?.find((d) => d.value === v)?.label ?? v ?? '—';
const hasPermi = (p: string) => !!proxy?.$auth.hasPermi(p);
/** 改派仅管理员 / 部门负责人（与后端 CrmScope.isLeaderOrAbove 一致，按钮权限 ts:clue:reassign 收口） */
const canReassign = computed(() => hasPermi('ts:clue:reassign'));

const QUICKS: { label: string; value: ClueQuick }[] = [
  { label: '我的线索', value: 'MINE' },
  { label: '本部门', value: 'DEPT' },
  { label: '超期未跟进', value: 'OVERDUE' }
];
const levelType = (l?: string) => (l === 'A' ? 'danger' : l === 'B' ? 'warning' : 'info');
const overdueClass = (lv?: string) => ['od-text', lv === 'DANGER' ? 'od-text--danger' : lv === 'WARN' ? 'od-text--warn' : ''];
const rowClass = ({ row }: { row: TsClueVo }) => (row.overdueLevel === 'DANGER' ? 'row-od-danger' : row.overdueLevel === 'WARN' ? 'row-od-warn' : '');

// ---------------------------------------------------------------- 列表
const dateRange = ref<[string, string] | null>(null);
const { loading, rows, total, pageNum, pageSize, query, load: rawLoad, search: rawSearch, reset, onSortChange } = usePageList<TsClueQuery, TsClueVo>({
  fetcher: listClue,
  initialQuery: () => ({ keyword: '', statusList: [], sourceList: [], levelList: [], industryCodes: [], quick: '' }),
  sortable: ['createTime', 'lastFollowTime', 'nextFollowTime', 'budget', 'clueLevel', 'clueStatus'],
  pageSize: 20,
  immediate: false
});
const syncQuery = () => {
  query.createTimeFrom = dateRange.value?.[0] ? dateRange.value[0] + ' 00:00:00' : undefined;
  query.createTimeTo = dateRange.value?.[1] ? dateRange.value[1] + ' 23:59:59' : undefined;
};
const load = () => { syncQuery(); return rawLoad(); };
const search = () => { syncQuery(); return rawSearch(); };
const handleReset = () => { dateRange.value = null; return reset(); };
const toggleQuick = (v: ClueQuick) => { query.quick = query.quick === v ? '' : v; search(); };
const handleExport = () => proxy?.download('/trustspace/clue/export', { ...query, pageNum: undefined, pageSize: undefined }, `线索_${new Date().getTime()}.xlsx`);
void exportClue;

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
const partnerOptions = ref<PartnerOption[]>([]);
const partnerLoading = ref(false);
const searchPartners = async (kw: string) => {
  partnerLoading.value = true;
  try {
    partnerOptions.value = (await listPartnerOptions(kw)).data || [];
  } finally {
    partnerLoading.value = false;
  }
};

// ---------------------------------------------------------------- 登记 / 编辑
const formRef = ref<FormInstance>();
const emptyForm = (): TsClueBo => ({ clueName: '', customerName: '', clueSource: '', industryCode: '', contactName: '', contactPhone: '', intention: '', clueLevel: 'C' });
const form = reactive<{ visible: boolean; saving: boolean; data: TsClueBo }>({ visible: false, saving: false, data: emptyForm() });
const rules: FormRules = {
  clueName: [{ required: true, message: '请输入线索名称', trigger: 'blur' }, { min: 2, max: 60, message: '2–60 字', trigger: 'blur' }],
  customerName: [{ required: true, message: '请输入客户名称', trigger: 'blur' }],
  clueSource: [{ required: true, message: '请选择来源', trigger: 'change' }],
  referrerPartnerId: [{ required: true, message: '来源为伙伴推荐时须选择推荐伙伴', trigger: 'change' }],
  industryCode: [{ required: true, message: '请选择行业', trigger: 'change' }],
  contactName: [{ required: true, message: '请输入联系人', trigger: 'blur' }],
  contactPhone: [{ required: true, message: '请输入联系电话', trigger: 'blur' }, { pattern: /^1\d{10}$/, message: '手机号须为 11 位', trigger: 'blur' }],
  intention: [{ required: true, message: '请填写需求意向', trigger: 'blur' }]
};
const onSourceChange = (v: string) => {
  if (v !== 'PARTNER') {
    form.data.referrerPartnerId = undefined;
    form.data.referrerPartnerName = undefined;
  } else if (!partnerOptions.value.length) {
    searchPartners('');
  }
};
const onPartnerChange = (id: number | string) => {
  form.data.referrerPartnerName = partnerOptions.value.find((p) => p.partnerId === id)?.partnerName;
};
const openForm = async (row?: TsClueVo) => {
  form.data = emptyForm();
  if (row) {
    const d = (await getClue(row.clueId)).data;
    form.data = {
      clueId: d.clueId, clueName: d.clueName, customerName: d.customerName, clueSource: d.clueSource, referrerPartnerId: d.referrerPartnerId, referrerPartnerName: d.referrerPartnerName,
      industryCode: d.industryCode, contactName: d.contactName, contactTitle: d.contactTitle, contactPhone: d.contactPhone.includes('*') ? '' : d.contactPhone, intention: d.intention,
      budget: d.budget, expectedDealDate: d.expectedDealDate, ownerUserId: d.ownerUserId, clueLevel: d.clueLevel, nextFollowTime: d.nextFollowTime, demandId: d.demandId
    };
    if (d.contactPhone.includes('*')) {
      // 编辑需完整号码：走 plain 查看（留痕）
      form.data.contactPhone = (await getClue(row.clueId, true)).data.contactPhone;
    }
    userOptions.value = [{ userId: d.ownerUserId, nickName: d.ownerName || '', userName: '', deptName: d.ownerDeptName }];
    if (d.referrerPartnerId) partnerOptions.value = [{ partnerId: d.referrerPartnerId, partnerName: d.referrerPartnerName || '' }];
  } else {
    userOptions.value = [{ userId: userStore.userId, nickName: userStore.nickname, userName: '' }];
    form.data.ownerUserId = userStore.userId;
  }
  form.visible = true;
};
const saveForm = async () => {
  await formRef.value?.validate();
  form.saving = true;
  try {
    if (form.data.clueId) {
      await editClue(form.data);
      ElMessage.success('已保存');
    } else {
      await addClue(form.data);
      ElMessage.success('线索已登记');
    }
    form.visible = false;
    detail.visible = false;
    load();
  } finally {
    form.saving = false;
  }
};

// ---------------------------------------------------------------- 详情 / 跟进
const detail = reactive<{ visible: boolean; loading: boolean; plain: boolean; data?: TsClueVo }>({ visible: false, loading: false, plain: false });
const followRef = ref<FormInstance>();
const follow = reactive<{ saving: boolean; data: TsClueFollowBo }>({ saving: false, data: { clueId: '', followType: 'PHONE', content: '', clueLevel: '' } });
const followRules: FormRules = {
  followType: [{ required: true, message: '请选择跟进方式', trigger: 'change' }],
  content: [{ required: true, message: '请填写跟进内容', trigger: 'blur' }]
};
const loadDetail = async (clueId: number | string, plain = false) => {
  detail.loading = true;
  try {
    detail.data = (await getClue(clueId, plain)).data;
    detail.plain = plain;
  } finally {
    detail.loading = false;
  }
};
const openDetail = async (row: TsClueVo, focus?: 'follow') => {
  follow.data = { clueId: row.clueId, followType: 'PHONE', content: '', clueLevel: '' };
  detail.visible = true;
  await loadDetail(row.clueId);
  if (focus === 'follow') nextTick(() => document.querySelector<HTMLTextAreaElement>('.follow-card textarea')?.focus());
};
const viewPlain = () => detail.data && loadDetail(detail.data.clueId, true);
const saveFollow = async () => {
  await followRef.value?.validate();
  follow.saving = true;
  try {
    await followClue({ ...follow.data, clueLevel: follow.data.clueLevel || undefined });
    ElMessage.success('跟进已记录');
    follow.data.content = '';
    follow.data.nextFollowTime = undefined;
    await loadDetail(follow.data.clueId, detail.plain);
    load();
  } finally {
    follow.saving = false;
  }
};
const goOpportunity = (d: TsClueVo) => router.push({ path: '/eco-admin/crm/opportunity', query: { opportunityId: String(d.opportunityId) } });

// ---------------------------------------------------------------- 转商机
const convertRef = ref<FormInstance>();
const convert = reactive<{ visible: boolean; saving: boolean; data: TsClueConvertBo }>({ visible: false, saving: false, data: { clueId: '' } });
const convertRules: FormRules = {
  expectedAmount: [{ required: true, message: '请输入预计金额', trigger: 'blur' }],
  expectedSignDate: [{ required: true, message: '请选择预计签约日期', trigger: 'change' }]
};
const openConvert = (row: TsClueVo) => {
  convert.data = { clueId: row.clueId, opportunityName: row.clueName.slice(0, 60), expectedAmount: row.budget || undefined, expectedSignDate: row.expectedDealDate, decisionMaker: row.contactName, decisionTitle: row.contactTitle, memberUserIds: [] };
  convert.visible = true;
};
const doConvert = async () => {
  await convertRef.value?.validate();
  convert.saving = true;
  try {
    const oppId = (await convertClue(convert.data)).data;
    convert.visible = false;
    detail.visible = false;
    load();
    try {
      await ElMessageBox.confirm('已转为商机，是否前往商机管理继续推进？', '转化成功', { type: 'success', confirmButtonText: '前往商机', cancelButtonText: '留在本页' });
      router.push({ path: '/eco-admin/crm/opportunity', query: { opportunityId: String(oppId) } });
    } catch {
      /* 留在本页 */
    }
  } finally {
    convert.saving = false;
  }
};

// ---------------------------------------------------------------- 失效 / 改派
const invalidRef = ref<FormInstance>();
const invalid = reactive({ visible: false, saving: false, data: { clueId: '' as number | string, invalidReason: '' } });
const openInvalid = (row: TsClueVo) => { invalid.data = { clueId: row.clueId, invalidReason: '' }; invalid.visible = true; };
const doInvalid = async () => {
  await invalidRef.value?.validate();
  invalid.saving = true;
  try {
    await invalidClue(invalid.data);
    ElMessage.success('已标记失效');
    invalid.visible = false;
    detail.visible = false;
    load();
  } finally {
    invalid.saving = false;
  }
};
const { run } = useConfirmAction();
const reassign = reactive<{ visible: boolean; saving: boolean; ownerUserId?: number | string }>({ visible: false, saving: false });
const openReassign = () => { reassign.ownerUserId = undefined; userOptions.value = []; reassign.visible = true; };
const doReassign = () =>
  run({ message: '确定改派该线索？原负责人待办将取消并通知新负责人。', successText: '已改派' }, () => reassignClue(detail.data!.clueId, reassign.ownerUserId!), async () => {
    reassign.visible = false;
    await loadDetail(detail.data!.clueId);
    load();
  });

onMounted(async () => {
  await load();
  if (route.query.clueId) openDetail({ clueId: String(route.query.clueId) } as TsClueVo);
  if (route.query.action === 'create') openForm();
});
</script>

<style lang="scss" scoped>
.quick-bar { display: flex; align-items: center; }
.font-600 { font-weight: 600; }
.pre-wrap { white-space: pre-wrap; word-break: break-all; }
.od-text { font-size: 13px; color: #595959; }
.od-text--warn { color: #d48806; font-weight: 600; }
.od-text--danger { color: #cf1322; font-weight: 600; }
.od-dot { display: inline-block; width: 10px; height: 10px; border-radius: 2px; vertical-align: middle; }
.od-dot--warn { background: #fffbe6; border: 1px solid #ffe58f; }
.od-dot--danger { background: #fff1f0; border: 1px solid #ffa39e; }
:deep(.el-table .row-od-warn) td { background: #fffbe6 !important; }
:deep(.el-table .row-od-danger) td { background: #fff1f0 !important; }
</style>
