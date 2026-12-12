<!--
  标题：      ecoAdmin/crm/opportunity/index.vue
  功能：      P11 商机管理（生态管理端 · 商机管理）：列表 / 看板切换；看板 6 列按 stage（原生 dragstart/drop 拖拽改阶段 → 确认弹窗可改赢率）；
              加权金额合计；新建/编辑弹窗；详情抽屉（阶段日志时间线、协同人维护、一期订单搜索并关联、赢单 / 输单弹窗、跟进）。
  说明：      数据来源 /trustspace/opportunity/**；阶段值 OPP_STAGES（api/trustspace/opportunity/types，与后端 OppStage 一致），展示走字典 ts_opp_stage / ts_lose_reason。
              赢单必须关联一期订单（orders/search 经 Gateway），成功后自动生成项目并提示前往项目管理。?opportunityId= 直接打开详情。
  当前版本：   2.0
  创建信息：   AI研发 2026-12-12
-->
<template>
  <div class="list-page p-4">
    <div class="page-head">
      <div>
        <div class="page-head__title">商机管理</div>
        <div class="page-head__desc">按「初步接触 → 需求确认 → 方案报价 → 商务谈判 → 赢单 / 输单」推进商机；赢单须关联一期订单并自动生成交付项目。</div>
      </div>
      <div class="flex gap-2">
        <el-radio-group v-model="view" size="default">
          <el-radio-button value="list">列表</el-radio-button>
          <el-radio-button v-if="hasPermi('ts:opportunity:board')" value="board">看板</el-radio-button>
        </el-radio-group>
        <el-button v-hasPermi="['ts:opportunity:query']" icon="Download" @click="handleExport">导出</el-button>
        <el-button v-hasPermi="['ts:opportunity:add']" type="primary" icon="Plus" @click="openForm()">新建商机</el-button>
      </div>
    </div>

    <el-card shadow="never" class="query-card mb-4">
      <div class="quick-bar mb-3">
        <el-check-tag v-for="q in QUICKS" :key="q.value" :checked="query.quick === q.value" class="mr-2" @change="toggleQuick(q.value)">{{ q.label }}</el-check-tag>
        <el-tag v-for="t in drillTags" :key="t" closable size="small" type="info" class="mr-2 drill-tag" @close="clearDrill(t)">{{ t }}</el-tag>
        <span class="ml-auto text-sm text-gray-500">进行中加权金额合计：<b class="text-base">{{ fmtAmount(weightedSum) }}</b> 元</span>
      </div>
      <el-form :model="query" inline label-width="70px" @submit.prevent="refresh">
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="商机 / 客户 / 编号" clearable maxlength="50" style="width: 200px" @keyup.enter="refresh" /></el-form-item>
        <el-form-item v-if="view === 'list'" label="阶段">
          <el-select v-model="query.stageList" multiple collapse-tags clearable placeholder="全部" style="width: 200px">
            <el-option v-for="d in ts_opp_stage" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="行业">
          <el-select v-model="query.industryCodes" multiple collapse-tags clearable placeholder="全部" style="width: 160px">
            <el-option v-for="i in INDUSTRIES" :key="i.code" :label="i.name" :value="i.code" />
          </el-select>
        </el-form-item>
        <el-form-item label="预计签约"><el-date-picker v-model="dateRange" type="daterange" value-format="YYYY-MM-DD" start-placeholder="开始" end-placeholder="结束" style="width: 240px" /></el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" :loading="loading || boardLoading" @click="refresh">查询</el-button>
          <el-button icon="Refresh" @click="handleReset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 列表视图 -->
    <el-card v-if="view === 'list'" shadow="never" class="table-card">
      <div class="table-toolbar"><b>商机列表</b><span class="text-xs text-gray-400 ml-2">共 {{ total }} 条</span></div>
      <el-table v-loading="loading" :data="rows" border @sort-change="onSortChange">
        <el-table-column label="商机" min-width="240" fixed="left">
          <template #default="{ row }"><b class="link" @click="openDetail(row.opportunityId)">{{ row.opportunityName }}</b><div class="text-xs text-gray-400">{{ row.opportunityNo }}</div></template>
        </el-table-column>
        <el-table-column prop="customerName" label="客户" min-width="160" show-overflow-tooltip />
        <el-table-column label="行业" width="100"><template #default="{ row }"><span class="flex items-center gap-1"><span class="dotc" :style="{ background: industryOf(row.industryCode)?.color }" />{{ row.industryName }}</span></template></el-table-column>
        <el-table-column prop="stage" label="阶段" width="110" sortable="custom"><template #default="{ row }"><span :class="pillClass(row.stage)">{{ dictLabel(ts_opp_stage, row.stage) }}</span></template></el-table-column>
        <el-table-column label="赢率" width="90" align="center"><template #default="{ row }"><el-progress :percentage="row.winRate" :stroke-width="6" :color="stageColor(row.stage)" /></template></el-table-column>
        <el-table-column prop="expectedAmount" label="预计金额(元)" width="130" align="right" sortable="custom"><template #default="{ row }">{{ fmtAmount(row.expectedAmount) }}</template></el-table-column>
        <el-table-column prop="weightedAmount" label="加权金额(元)" width="130" align="right" sortable="custom"><template #default="{ row }">{{ fmtAmount(row.weightedAmount) }}</template></el-table-column>
        <el-table-column prop="expectedSignDate" label="预计签约" width="110" sortable="custom" />
        <el-table-column label="订单 / 签约" width="170">
          <template #default="{ row }">
            <template v-if="row.orderNo"><div class="text-xs">{{ row.orderNo }}</div><div v-if="row.signAmount" class="text-xs text-gray-400">{{ fmtAmount(row.signAmount) }} 元 · {{ row.signDate }}</div></template>
            <span v-else class="text-gray-300">—</span>
          </template>
        </el-table-column>
        <el-table-column label="负责人" width="100"><template #default="{ row }">{{ row.ownerName }}</template></el-table-column>
        <el-table-column prop="lastPushTime" label="最近推进" width="150" sortable="custom"><template #default="{ row }">{{ fmtTime(row.lastPushTime) }}<div class="text-xs text-gray-400">停留 {{ row.stageDays }} 天</div></template></el-table-column>
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" @click="openDetail(row.opportunityId)">详情</el-button>
            <el-button v-if="row.canEdit" v-hasPermi="['ts:opportunity:push']" link type="primary" @click="openStage(row)">推进</el-button>
            <el-button v-if="row.canEdit" v-hasPermi="['ts:opportunity:edit']" link type="primary" @click="openForm(row)">编辑</el-button>
            <el-button v-if="row.canEdit" v-hasPermi="['ts:opportunity:push']" link type="success" @click="openWin(row)">赢单</el-button>
          </template>
        </el-table-column>
      </el-table>
      <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
    </el-card>

    <!-- 看板视图 -->
    <div v-else v-loading="boardLoading" class="board">
      <div v-for="s in OPP_STAGES" :key="s.code" class="board-col" :class="{ 'board-col--over': dragOver === s.code && canDropTo(s.code), 'board-col--final': s.final }"
        @dragover.prevent="onDragOver(s.code)" @dragleave="dragOver = ''" @drop.prevent="onDrop(s.code)">
        <div class="board-col__head" :style="{ borderTopColor: stageColor(s.code) }">
          <b>{{ dictLabel(ts_opp_stage, s.code) }}</b><span class="text-xs text-gray-400 ml-1">{{ s.winRate }}%</span>
          <span class="ml-auto text-xs text-gray-500">{{ boardGroups[s.code]?.length || 0 }} 个 · {{ fmtAmount(sumBy(boardGroups[s.code], 'expectedAmount')) }}</span>
        </div>
        <div class="board-col__body">
          <div v-for="o in boardGroups[s.code]" :key="o.opportunityId" class="opp-card" :class="{ 'opp-card--draggable': o.canEdit && !s.final }"
            :draggable="o.canEdit && !s.final" @dragstart="onDragStart(o, $event)" @dragend="dragging = undefined; dragOver = ''" @click="openDetail(o.opportunityId)">
            <div class="opp-card__title">{{ o.opportunityName }}</div>
            <div class="opp-card__meta"><span class="dotc" :style="{ background: industryOf(o.industryCode)?.color }" />{{ o.customerName }}</div>
            <div class="opp-card__amount"><b>{{ fmtAmount(o.expectedAmount) }}</b> 元<span v-if="!s.final" class="text-xs text-gray-400 ml-1">加权 {{ fmtAmount(o.weightedAmount) }}</span></div>
            <div class="opp-card__foot"><span>{{ o.ownerName }}</span><span :class="{ 'text-red-500': o.stageDays > 30 }">停留 {{ o.stageDays }} 天</span></div>
          </div>
          <div v-if="!boardGroups[s.code]?.length" class="empty-tip">暂无</div>
        </div>
      </div>
    </div>

    <!-- 新建 / 编辑 -->
    <el-dialog v-model="form.visible" :title="form.data.opportunityId ? '编辑商机' : '新建商机'" width="760px" destroy-on-close append-to-body>
      <el-form ref="formRef" :model="form.data" :rules="rules" label-width="110px">
        <el-row :gutter="16">
          <el-col :span="12"><el-form-item label="商机名称" prop="opportunityName"><el-input v-model="form.data.opportunityName" maxlength="60" show-word-limit /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="客户名称" prop="customerName"><el-input v-model="form.data.customerName" maxlength="100" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="所属行业" prop="industryCode">
            <el-select v-model="form.data.industryCode" placeholder="请选择"><el-option v-for="i in INDUSTRIES" :key="i.code" :label="i.name" :value="i.code" /></el-select>
          </el-form-item></el-col>
          <el-col :span="12"><el-form-item label="负责人" prop="ownerUserId">
            <el-select v-model="form.data.ownerUserId" filterable remote :remote-method="searchUsers" :loading="userLoading" :disabled="!!form.data.opportunityId && !canReassign" placeholder="默认本人">
              <el-option v-for="u in userOptions" :key="u.userId" :label="`${u.nickName}（${u.deptName || u.userName}）`" :value="u.userId" />
            </el-select>
          </el-form-item></el-col>
          <el-col :span="12"><el-form-item label="预计金额(元)" prop="expectedAmount"><el-input-number v-model="form.data.expectedAmount" :min="0.01" :precision="2" :controls="false" style="width: 100%" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="预计签约" prop="expectedSignDate"><el-date-picker v-model="form.data.expectedSignDate" type="date" value-format="YYYY-MM-DD" style="width: 100%" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="决策人" prop="decisionMaker"><el-input v-model="form.data.decisionMaker" maxlength="30" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="决策人职务" prop="decisionTitle"><el-input v-model="form.data.decisionTitle" maxlength="30" /></el-form-item></el-col>
          <el-col :span="24"><el-form-item label="竞争对手" prop="competitors"><el-input v-model="form.data.competitors" maxlength="200" /></el-form-item></el-col>
          <el-col :span="24"><el-form-item label="协同人" prop="memberUserIds">
            <el-select v-model="form.data.memberUserIds" multiple filterable remote :remote-method="searchUsers" :loading="userLoading" :multiple-limit="5" placeholder="最多 5 人" style="width: 100%">
              <el-option v-for="u in userOptions" :key="u.userId" :label="`${u.nickName}（${u.deptName || u.userName}）`" :value="u.userId" />
            </el-select>
          </el-form-item></el-col>
        </el-row>
      </el-form>
      <template #footer>
        <el-button @click="form.visible = false">取消</el-button>
        <el-button type="primary" :loading="form.saving" @click="saveForm">保存</el-button>
      </template>
    </el-dialog>

    <!-- 阶段推进（含拖拽确认） -->
    <el-dialog v-model="stage.visible" title="变更阶段" width="520px" destroy-on-close append-to-body>
      <el-form ref="stageRef" :model="stage.data" :rules="stageRules" label-width="90px">
        <el-form-item label="商机">{{ stage.name }}</el-form-item>
        <el-form-item label="目标阶段" prop="toStage">
          <el-select v-model="stage.data.toStage" @change="(v: OppStage) => (stage.data.winRate = oppStageOf(v)?.winRate)">
            <el-option v-for="s in OPP_STAGES.filter((x) => !x.final)" :key="s.code" :label="`${dictLabel(ts_opp_stage, s.code)}（默认赢率 ${s.winRate}%）`" :value="s.code" />
          </el-select>
        </el-form-item>
        <el-form-item label="赢率 %" prop="winRate"><el-slider v-model="stage.data.winRate" :min="0" :max="100" :step="5" show-input /></el-form-item>
        <el-form-item label="预计金额" prop="expectedAmount"><el-input-number v-model="stage.data.expectedAmount" :min="0.01" :precision="2" :controls="false" style="width: 100%" placeholder="不改则留空" /></el-form-item>
        <el-form-item label="说明" prop="description"><el-input v-model="stage.data.description" type="textarea" :rows="2" maxlength="500" show-word-limit placeholder="本次阶段变更的依据" /></el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="stage.visible = false">取消</el-button>
        <el-button type="primary" :loading="stage.saving" @click="doStage">确认变更</el-button>
      </template>
    </el-dialog>

    <!-- 详情抽屉 -->
    <el-drawer v-model="detail.visible" size="860px" destroy-on-close>
      <template #header>
        <div class="flex items-center gap-2">
          <b class="text-base">{{ detail.data?.opportunityName || '商机详情' }}</b>
          <span v-if="detail.data" :class="pillClass(detail.data.stage)">{{ dictLabel(ts_opp_stage, detail.data.stage) }}</span>
          <span v-if="detail.data" class="text-sm text-gray-500">赢率 {{ detail.data.winRate }}%</span>
        </div>
      </template>
      <div v-loading="detail.loading">
        <template v-if="detail.data">
          <el-steps :active="stepActive" :process-status="detail.data.stage === 'LOST' ? 'error' : 'process'" finish-status="success" align-center class="mb-4">
            <el-step v-for="s in OPP_STAGES.filter((x) => x.code !== 'LOST')" :key="s.code" :title="dictLabel(ts_opp_stage, s.code)" />
          </el-steps>
          <el-alert v-if="detail.data.stage === 'WON'" type="success" show-icon :closable="false" class="mb-3"
            :title="`已赢单：订单 ${detail.data.orderNo}，签约 ${fmtAmount(detail.data.signAmount)} 元（${detail.data.signDate}）；项目 ${detail.data.projectNo || '生成中'}`">
            <template #default><el-link v-if="detail.data.projectId" type="primary" @click="router.push({ path: '/eco-admin/crm/project', query: { projectId: String(detail.data!.projectId) } })">前往项目管理</el-link></template>
          </el-alert>
          <el-alert v-if="detail.data.stage === 'LOST'" type="info" show-icon :closable="false" class="mb-3" :title="`已输单：${dictLabel(ts_lose_reason, detail.data.loseReason)} ${detail.data.loseDesc || ''}`" />
          <el-descriptions :column="3" border size="small" class="mb-4">
            <el-descriptions-item label="商机编号">{{ detail.data.opportunityNo }}</el-descriptions-item>
            <el-descriptions-item label="客户" :span="2">{{ detail.data.customerName }}</el-descriptions-item>
            <el-descriptions-item label="行业"><span class="flex items-center gap-1"><span class="dotc" :style="{ background: industryOf(detail.data.industryCode)?.color }" />{{ detail.data.industryName }}</span></el-descriptions-item>
            <el-descriptions-item label="负责人">{{ detail.data.ownerName }}（{{ detail.data.ownerDeptName || '—' }}）</el-descriptions-item>
            <el-descriptions-item label="来源线索"><el-link v-if="detail.data.clueId" type="primary" @click="router.push({ path: '/eco-admin/crm/clue', query: { clueId: String(detail.data!.clueId) } })">{{ detail.data.clueNo || detail.data.clueId }}</el-link><span v-else>—</span></el-descriptions-item>
            <el-descriptions-item label="预计金额">{{ fmtAmount(detail.data.expectedAmount) }} 元</el-descriptions-item>
            <el-descriptions-item label="加权金额">{{ fmtAmount(detail.data.weightedAmount) }} 元</el-descriptions-item>
            <el-descriptions-item label="预计签约">{{ detail.data.expectedSignDate }}</el-descriptions-item>
            <el-descriptions-item label="决策人">{{ detail.data.decisionMaker || '—' }} {{ detail.data.decisionTitle || '' }}</el-descriptions-item>
            <el-descriptions-item label="竞争对手" :span="2">{{ detail.data.competitors || '—' }}</el-descriptions-item>
            <el-descriptions-item label="关联订单" :span="3">
              <template v-if="detail.data.orderNo">{{ detail.data.orderNo }}</template><span v-else class="text-gray-400">未关联</span>
              <el-button v-if="detail.data.canEdit" v-hasPermi="['ts:opportunity:linkOrder']" link type="primary" size="small" class="ml-2" @click="openLink">{{ detail.data.orderNo ? '更换' : '关联订单' }}</el-button>
            </el-descriptions-item>
          </el-descriptions>

          <div class="flex items-center mb-2"><b>协同人</b>
            <el-button v-if="detail.data.canEdit" v-hasPermi="['ts:opportunity:edit']" link type="primary" size="small" class="ml-2" @click="openMembers">维护</el-button>
          </div>
          <div class="mb-4"><el-tag v-for="m in detail.data.members" :key="m.id" class="mr-2" :type="m.memberRole === 'OWNER' ? 'primary' : 'info'" effect="plain">{{ m.userName }}{{ m.memberRole === 'OWNER' ? '（负责人）' : '' }}</el-tag></div>

          <el-card v-if="detail.data.canEdit && hasPermi('ts:opportunity:push')" shadow="never" class="mb-4">
            <div class="flex gap-2">
              <el-input v-model="followContent" placeholder="记录一次跟进（不改阶段）" maxlength="500" @keyup.enter="doFollow" />
              <el-button type="primary" :loading="followSaving" :disabled="!followContent.trim()" @click="doFollow">记录跟进</el-button>
            </div>
          </el-card>

          <div class="mb-2 font-600">阶段 / 跟进记录</div>
          <el-timeline v-if="detail.data.stageLogs?.length">
            <el-timeline-item v-for="l in detail.data.stageLogs" :key="l.logId" :timestamp="fmtTime(l.operateTime)" placement="top" :type="l.toStage === 'WON' ? 'success' : l.toStage === 'LOST' ? 'danger' : l.fromStage !== l.toStage ? 'primary' : undefined">
              <b>{{ l.operatorName }}</b>
              <span v-if="l.fromStage !== l.toStage" class="ml-2 text-gray-500">{{ l.fromStage ? dictLabel(ts_opp_stage, l.fromStage) + ' → ' : '' }}{{ dictLabel(ts_opp_stage, l.toStage) }}</span>
              <span v-if="l.amountBefore != null && l.amountAfter != null && Number(l.amountBefore) !== Number(l.amountAfter)" class="ml-2 text-xs text-gray-400">金额 {{ fmtAmount(l.amountBefore) }} → {{ fmtAmount(l.amountAfter) }}</span>
              <div class="pre-wrap text-gray-600 mt-1">{{ l.description }}</div>
            </el-timeline-item>
          </el-timeline>
          <div v-else class="empty-tip">暂无记录</div>
        </template>
      </div>
      <template #footer>
        <div class="flex justify-end gap-2 w-full">
          <el-button @click="detail.visible = false">关闭</el-button>
          <template v-if="detail.data?.canEdit">
            <el-button v-hasPermi="['ts:opportunity:edit']" @click="openForm(detail.data!)">编辑</el-button>
            <el-button v-hasPermi="['ts:opportunity:push']" type="primary" plain @click="openStage(detail.data!)">变更阶段</el-button>
            <el-button v-hasPermi="['ts:opportunity:push']" type="danger" plain @click="openLose(detail.data!)">输单</el-button>
            <el-button v-hasPermi="['ts:opportunity:push']" type="success" @click="openWin(detail.data!)">赢单</el-button>
          </template>
        </div>
      </template>
    </el-drawer>

    <!-- 关联订单 -->
    <el-dialog v-model="link.visible" title="关联一期订单" width="640px" destroy-on-close append-to-body>
      <order-picker v-model="link.orderNo" />
      <template #footer>
        <el-button @click="link.visible = false">取消</el-button>
        <el-button type="primary" :loading="link.saving" :disabled="!link.orderNo" @click="doLink">确认关联</el-button>
      </template>
    </el-dialog>

    <!-- 协同人 -->
    <el-dialog v-model="members.visible" title="维护协同人" width="520px" destroy-on-close append-to-body>
      <el-select v-model="members.ids" multiple filterable remote :remote-method="searchUsers" :loading="userLoading" :multiple-limit="5" placeholder="输入姓名搜索，最多 5 人" style="width: 100%">
        <el-option v-for="u in userOptions" :key="u.userId" :label="`${u.nickName}（${u.deptName || u.userName}）`" :value="u.userId" />
      </el-select>
      <template #footer>
        <el-button @click="members.visible = false">取消</el-button>
        <el-button type="primary" :loading="members.saving" @click="doMembers">保存</el-button>
      </template>
    </el-dialog>

    <!-- 赢单 -->
    <el-dialog v-model="win.visible" title="赢单" width="720px" destroy-on-close append-to-body>
      <el-alert type="success" :closable="false" show-icon class="mb-4" title="赢单必须关联一期订单；确认后回填签约金额/日期，并自动生成「待交付」项目，负责人收到制定交付计划的待办。" />
      <el-form ref="winRef" :model="win.data" :rules="winRules" label-width="110px">
        <el-form-item label="一期订单" prop="orderNo"><order-picker v-model="win.data.orderNo" @picked="(o) => { if (!win.data.signAmount) win.data.signAmount = o.amount; }" /></el-form-item>
        <el-row :gutter="16">
          <el-col :span="12"><el-form-item label="签约金额(元)" prop="signAmount"><el-input-number v-model="win.data.signAmount" :min="0.01" :precision="2" :controls="false" style="width: 100%" placeholder="默认订单金额" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="签约日期" prop="signDate"><el-date-picker v-model="win.data.signDate" type="date" value-format="YYYY-MM-DD" style="width: 100%" placeholder="默认今日" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="计划开始" prop="planStartDate"><el-date-picker v-model="win.data.planStartDate" type="date" value-format="YYYY-MM-DD" style="width: 100%" placeholder="默认签约日" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="计划结束" prop="planEndDate"><el-date-picker v-model="win.data.planEndDate" type="date" value-format="YYYY-MM-DD" style="width: 100%" placeholder="默认开始 + 90 天" /></el-form-item></el-col>
          <el-col :span="24"><el-form-item label="交付内容" prop="deliveryContent"><el-input v-model="win.data.deliveryContent" type="textarea" :rows="3" maxlength="2000" show-word-limit placeholder="默认按订单约定交付" /></el-form-item></el-col>
        </el-row>
      </el-form>
      <template #footer>
        <el-button @click="win.visible = false">取消</el-button>
        <el-button type="success" :loading="win.saving" @click="doWin">确认赢单</el-button>
      </template>
    </el-dialog>

    <!-- 输单 -->
    <el-dialog v-model="lose.visible" title="输单" width="520px" destroy-on-close append-to-body>
      <el-form ref="loseRef" :model="lose.data" :rules="loseRules" label-width="90px">
        <el-form-item label="输单原因" prop="loseReason">
          <el-radio-group v-model="lose.data.loseReason"><el-radio v-for="d in ts_lose_reason" :key="d.value" :value="d.value">{{ d.label }}</el-radio></el-radio-group>
        </el-form-item>
        <el-form-item label="说明" prop="loseDesc"><el-input v-model="lose.data.loseDesc" type="textarea" :rows="3" maxlength="500" show-word-limit :placeholder="lose.data.loseReason === 'OTHER' ? '原因为「其他」时必填' : '选填'" /></el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="lose.visible = false">取消</el-button>
        <el-button type="danger" :loading="lose.saving" @click="doLose">确认输单</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts" name="CrmOpportunity">
import {
  addOpportunity, boardOpportunity, changeOpportunityStage, editOpportunity, followOpportunity, getOpportunity, linkOpportunityOrder, listOpportunity, loseOpportunity, setOpportunityMembers, winOpportunity
} from '@/api/trustspace/opportunity';
import { OPP_STAGES, oppStageOf } from '@/api/trustspace/opportunity/types';
import type { OppQuick, OppStage, TsOpportunityBo, TsOpportunityLoseBo, TsOpportunityQuery, TsOpportunityStageBo, TsOpportunityVo, TsOpportunityWinBo } from '@/api/trustspace/opportunity/types';
import { searchUserOptions } from '@/api/trustspace/common';
import type { TsUserOptionVo } from '@/api/trustspace/types';
import { INDUSTRIES, industryOf, pillClass } from '@/enums/trustspace';
import { usePageList } from '@/hooks/trustspace';
import { fmtAmount, fmtTime } from '@/utils/trustspace/format';
import { useUserStore } from '@/store/modules/user';
import type { FormInstance, FormRules } from 'element-plus';
import OrderPicker from './orderPicker.vue';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const route = useRoute();
const router = useRouter();
const userStore = useUserStore();
const { ts_opp_stage, ts_lose_reason } = toRefs<any>(proxy?.useDict('ts_opp_stage', 'ts_lose_reason'));
const dictLabel = (dict: any[] | undefined, v?: string | null) => dict?.find((d) => d.value === v)?.label ?? v ?? '—';
const hasPermi = (p: string) => !!proxy?.$auth.hasPermi(p);
const canReassign = computed(() => hasPermi('ts:opportunity:reassign'));
const QUICKS: { label: string; value: OppQuick }[] = [
  { label: '我负责的', value: 'MINE' },
  { label: '本部门', value: 'DEPT' },
  { label: '我协同的', value: 'ASSIST' }
];
const STAGE_COLORS: Record<string, string> = { CONTACT: '#8c8c8c', CONFIRM: '#1890ff', QUOTE: '#177fff', NEGOTIATE: '#fa8c16', WON: '#52c41a', LOST: '#bfbfbf' };
const stageColor = (s?: string) => STAGE_COLORS[s || ''] || '#8c8c8c';
const sumBy = (list: TsOpportunityVo[] | undefined, k: 'expectedAmount' | 'weightedAmount') => (list || []).reduce((a, b) => a + Number(b[k] || 0), 0);

// ---------------------------------------------------------------- 列表 / 看板
const view = ref<'list' | 'board'>('list');
const dateRange = ref<[string, string] | null>(null);
const { loading, rows, total, pageNum, pageSize, query, load: rawLoad, search: rawSearch, reset, onSortChange } = usePageList<TsOpportunityQuery, TsOpportunityVo>({
  fetcher: listOpportunity,
  initialQuery: () => ({ keyword: '', stageList: [], industryCodes: [], quick: '' }),
  sortable: ['expectedAmount', 'weightedAmount', 'expectedSignDate', 'stage', 'createTime', 'lastPushTime'],
  pageSize: 20,
  immediate: false
});
const syncQuery = () => { query.expectedSignFrom = dateRange.value?.[0]; query.expectedSignTo = dateRange.value?.[1]; };
const boardRows = ref<TsOpportunityVo[]>([]);
const boardLoading = ref(false);
const boardGroups = computed(() => {
  const g: Record<string, TsOpportunityVo[]> = {};
  boardRows.value.forEach((o) => (g[o.stage] ||= []).push(o));
  return g;
});
const loadBoard = async () => {
  boardLoading.value = true;
  try {
    syncQuery();
    const { pageNum: _p, pageSize: _s, stageList: _st, ...q } = { ...(query as TsOpportunityQuery), pageNum: 0, pageSize: 0 };
    boardRows.value = (await boardOpportunity(q)).data || [];
  } finally {
    boardLoading.value = false;
  }
};
const load = () => (view.value === 'board' ? loadBoard() : (syncQuery(), rawLoad()));
const refresh = () => (view.value === 'board' ? loadBoard() : (syncQuery(), rawSearch()));
const handleReset = () => { dateRange.value = null; return view.value === 'board' ? (reset(), loadBoard()) : reset(); };
const toggleQuick = (v: OppQuick) => { query.quick = query.quick === v ? '' : v; refresh(); };
watch(view, () => refresh());
const weightedSum = computed(() => (view.value === 'board' ? boardRows.value : rows.value).filter((o) => !oppStageOf(o.stage)?.final).reduce((a, o) => a + Number(o.weightedAmount || 0), 0));
const handleExport = () => proxy?.download('/trustspace/opportunity/export', { ...query, pageNum: undefined, pageSize: undefined }, `商机_${new Date().getTime()}.xlsx`);

// ---------------------------------------------------------------- 拖拽
const dragging = ref<TsOpportunityVo>();
const dragOver = ref('');
const canDropTo = (to: string) => !!dragging.value && dragging.value.stage !== to && !oppStageOf(to)?.final;
const onDragStart = (o: TsOpportunityVo, e: DragEvent) => { dragging.value = o; e.dataTransfer?.setData('text/plain', String(o.opportunityId)); if (e.dataTransfer) e.dataTransfer.effectAllowed = 'move'; };
const onDragOver = (to: string) => { dragOver.value = to; };
const onDrop = (to: string) => {
  const o = dragging.value;
  dragOver.value = '';
  if (!o) return;
  if (oppStageOf(to)?.final) { ElMessage.warning(to === 'WON' ? '赢单请在详情中关联订单后操作' : '输单请在详情中填写原因'); dragging.value = undefined; return; }
  if (o.stage !== to) openStage(o, to as OppStage);
  dragging.value = undefined;
};

// ---------------------------------------------------------------- 选人
const userOptions = ref<TsUserOptionVo[]>([]);
const userLoading = ref(false);
const searchUsers = async (kw: string) => {
  userLoading.value = true;
  try { userOptions.value = (await searchUserOptions({ keyword: kw, limit: 20 })).data || []; } finally { userLoading.value = false; }
};

// ---------------------------------------------------------------- 新建 / 编辑
const formRef = ref<FormInstance>();
const emptyForm = (): TsOpportunityBo => ({ opportunityName: '', customerName: '', industryCode: '', memberUserIds: [] });
const form = reactive<{ visible: boolean; saving: boolean; data: TsOpportunityBo }>({ visible: false, saving: false, data: emptyForm() });
const rules: FormRules = {
  opportunityName: [{ required: true, message: '请输入商机名称', trigger: 'blur' }, { min: 2, max: 60, message: '2–60 字', trigger: 'blur' }],
  customerName: [{ required: true, message: '请输入客户名称', trigger: 'blur' }],
  industryCode: [{ required: true, message: '请选择行业', trigger: 'change' }],
  expectedAmount: [{ required: true, message: '请输入预计金额', trigger: 'blur' }],
  expectedSignDate: [{ required: true, message: '请选择预计签约日期', trigger: 'change' }]
};
const openForm = async (row?: TsOpportunityVo) => {
  form.data = emptyForm();
  if (row) {
    const d = (await getOpportunity(row.opportunityId)).data;
    form.data = {
      opportunityId: d.opportunityId, opportunityName: d.opportunityName, customerName: d.customerName, industryCode: d.industryCode, expectedAmount: d.expectedAmount, expectedSignDate: d.expectedSignDate,
      competitors: d.competitors, decisionMaker: d.decisionMaker, decisionTitle: d.decisionTitle, ownerUserId: d.ownerUserId, clueId: d.clueId, demandId: d.demandId,
      memberUserIds: (d.members || []).filter((m) => m.memberRole === 'ASSIST').map((m) => m.userId)
    };
    userOptions.value = [{ userId: d.ownerUserId, nickName: d.ownerName || '', userName: '', deptName: d.ownerDeptName }, ...(d.members || []).filter((m) => m.memberRole === 'ASSIST').map((m) => ({ userId: m.userId, nickName: m.userName || '', userName: '' }))];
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
    await (form.data.opportunityId ? editOpportunity(form.data) : addOpportunity(form.data));
    ElMessage.success(form.data.opportunityId ? '已保存' : '商机已创建');
    form.visible = false;
    if (detail.visible && detail.data) await loadDetail(detail.data.opportunityId);
    load();
  } finally { form.saving = false; }
};

// ---------------------------------------------------------------- 阶段
const stageRef = ref<FormInstance>();
const stage = reactive<{ visible: boolean; saving: boolean; name: string; data: TsOpportunityStageBo }>({ visible: false, saving: false, name: '', data: { opportunityId: '', toStage: 'CONFIRM', description: '' } });
const stageRules: FormRules = { toStage: [{ required: true, message: '请选择目标阶段', trigger: 'change' }], description: [{ required: true, message: '请填写阶段说明', trigger: 'blur' }] };
const openStage = (o: TsOpportunityVo, to?: OppStage) => {
  const cur = OPP_STAGES.findIndex((s) => s.code === o.stage);
  const next = to || (OPP_STAGES[Math.min(cur + 1, 3)]?.code as OppStage);
  stage.name = o.opportunityName;
  stage.data = { opportunityId: o.opportunityId, toStage: next, winRate: oppStageOf(next)?.winRate, description: '' };
  stage.visible = true;
};
const doStage = async () => {
  await stageRef.value?.validate();
  stage.saving = true;
  try {
    await changeOpportunityStage(stage.data);
    ElMessage.success(`已变更为「${dictLabel(ts_opp_stage.value, stage.data.toStage)}」`);
    stage.visible = false;
    if (detail.visible && detail.data) await loadDetail(detail.data.opportunityId);
    load();
  } finally { stage.saving = false; }
};

// ---------------------------------------------------------------- 详情
const detail = reactive<{ visible: boolean; loading: boolean; data?: TsOpportunityVo }>({ visible: false, loading: false });
const stepActive = computed(() => {
  const s = detail.data?.stage;
  if (!s) return 0;
  if (s === 'WON') return 5;
  if (s === 'LOST') return OPP_STAGES.findIndex((x) => x.code === (detail.data?.stageLogs?.[0]?.fromStage || 'CONTACT'));
  return OPP_STAGES.findIndex((x) => x.code === s);
});
const loadDetail = async (id: number | string) => {
  detail.loading = true;
  try { detail.data = (await getOpportunity(id)).data; } finally { detail.loading = false; }
};
const openDetail = async (id: number | string) => { detail.visible = true; followContent.value = ''; await loadDetail(id); };
const followContent = ref('');
const followSaving = ref(false);
const doFollow = async () => {
  if (!followContent.value.trim() || !detail.data) return;
  followSaving.value = true;
  try {
    await followOpportunity({ opportunityId: detail.data.opportunityId, content: followContent.value.trim() });
    ElMessage.success('跟进已记录');
    followContent.value = '';
    await loadDetail(detail.data.opportunityId);
  } finally { followSaving.value = false; }
};

// ---------------------------------------------------------------- 关联订单 / 协同人
const link = reactive({ visible: false, saving: false, orderNo: '' });
const openLink = () => { link.orderNo = detail.data?.orderNo || ''; link.visible = true; };
const doLink = async () => {
  link.saving = true;
  try {
    await linkOpportunityOrder({ opportunityId: detail.data!.opportunityId, orderNo: link.orderNo });
    ElMessage.success('已关联订单');
    link.visible = false;
    await loadDetail(detail.data!.opportunityId);
    load();
  } finally { link.saving = false; }
};
const members = reactive<{ visible: boolean; saving: boolean; ids: (number | string)[] }>({ visible: false, saving: false, ids: [] });
const openMembers = () => {
  const assist = (detail.data?.members || []).filter((m) => m.memberRole === 'ASSIST');
  members.ids = assist.map((m) => m.userId);
  userOptions.value = assist.map((m) => ({ userId: m.userId, nickName: m.userName || '', userName: '' }));
  members.visible = true;
};
const doMembers = async () => {
  members.saving = true;
  try {
    await setOpportunityMembers({ opportunityId: detail.data!.opportunityId, memberUserIds: members.ids });
    ElMessage.success('协同人已更新');
    members.visible = false;
    await loadDetail(detail.data!.opportunityId);
  } finally { members.saving = false; }
};

// ---------------------------------------------------------------- 赢单 / 输单
const winRef = ref<FormInstance>();
const win = reactive<{ visible: boolean; saving: boolean; data: TsOpportunityWinBo }>({ visible: false, saving: false, data: { opportunityId: '', orderNo: '' } });
const winRules: FormRules = { orderNo: [{ required: true, message: '赢单必须关联一期订单', trigger: 'change' }] };
const openWin = (o: TsOpportunityVo) => { win.data = { opportunityId: o.opportunityId, orderNo: o.orderNo || '', signAmount: o.signAmount }; win.visible = true; };
const doWin = async () => {
  await winRef.value?.validate();
  win.saving = true;
  try {
    const projectId = (await winOpportunity(win.data)).data;
    win.visible = false;
    if (detail.visible) await loadDetail(win.data.opportunityId);
    load();
    try {
      await ElMessageBox.confirm('已赢单并自动生成交付项目，是否前往项目管理制定交付计划？', '赢单成功', { type: 'success', confirmButtonText: '前往项目', cancelButtonText: '留在本页' });
      router.push({ path: '/eco-admin/crm/project', query: { projectId: String(projectId) } });
    } catch { /* 留在本页 */ }
  } finally { win.saving = false; }
};
const loseRef = ref<FormInstance>();
const lose = reactive<{ visible: boolean; saving: boolean; data: TsOpportunityLoseBo }>({ visible: false, saving: false, data: { opportunityId: '', loseReason: '' } });
const loseRules = computed<FormRules>(() => ({
  loseReason: [{ required: true, message: '请选择输单原因', trigger: 'change' }],
  loseDesc: lose.data.loseReason === 'OTHER' ? [{ required: true, message: '原因为「其他」时须填写说明', trigger: 'blur' }] : []
}));
const openLose = (o: TsOpportunityVo) => { lose.data = { opportunityId: o.opportunityId, loseReason: '', loseDesc: '' }; lose.visible = true; };
const doLose = async () => {
  await loseRef.value?.validate();
  lose.saving = true;
  try {
    await loseOpportunity(lose.data);
    ElMessage.success('已标记输单');
    lose.visible = false;
    if (detail.visible) await loadDetail(lose.data.opportunityId);
    load();
  } finally { lose.saving = false; }
};

/** 消费 W7 P13 业绩分析下钻参数（industryCodes / stageList 逗号分隔；ownerUserId / region 单值）——参数名以 W7 为准，勿改 */
const applyDrillQuery = () => {
  const q = route.query;
  const splitCsv = (v: unknown) => String(v ?? '').split(',').map((x) => x.trim()).filter(Boolean);
  if (q.industryCodes) query.industryCodes = splitCsv(q.industryCodes);
  if (q.stageList) query.stageList = splitCsv(q.stageList);
  if (q.ownerUserId) query.ownerUserId = String(q.ownerUserId);
  if (q.region) query.region = String(q.region);
  if (q.stage && !q.stageList) query.stageList = splitCsv(q.stage); // 兼容工作台 ?stage=WON
};
const drillTags = computed(() => {
  const tags: string[] = [];
  if (query.ownerUserId) tags.push(`负责人 #${query.ownerUserId}`);
  if (query.region) tags.push(`区域 ${query.region}`);
  return tags;
});
const clearDrill = (tag: string) => {
  if (tag.startsWith('负责人')) query.ownerUserId = undefined;
  if (tag.startsWith('区域')) query.region = undefined;
  refresh();
};

onMounted(async () => {
  if (route.query.view === 'board') view.value = 'board';
  applyDrillQuery();
  await load();
  if (route.query.opportunityId) openDetail(String(route.query.opportunityId));
});
</script>

<style lang="scss" scoped>
.quick-bar { display: flex; align-items: center; }
.font-600 { font-weight: 600; }
.pre-wrap { white-space: pre-wrap; word-break: break-all; }
.board { display: grid; grid-template-columns: repeat(6, minmax(200px, 1fr)); gap: 12px; min-height: 420px; }
.board-col {
  background: #f5f7fa; border-radius: 8px; display: flex; flex-direction: column; border: 2px dashed transparent; transition: border-color 0.15s, background 0.15s;
  &--over { border-color: var(--el-color-primary); background: #ecf5ff; }
  &--final { background: #fafafa; }
  &__head { display: flex; align-items: center; padding: 10px 12px; background: #fff; border-top: 3px solid #8c8c8c; border-radius: 8px 8px 0 0; font-size: 13px; }
  &__body { padding: 8px; display: flex; flex-direction: column; gap: 8px; flex: 1; max-height: 70vh; overflow-y: auto; }
}
.opp-card {
  background: #fff; border: 1px solid #f0f0f0; border-radius: 6px; padding: 10px 12px; cursor: pointer; font-size: 13px; transition: box-shadow 0.15s;
  &:hover { box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08); }
  &--draggable { cursor: grab; &:active { cursor: grabbing; } }
  &__title { font-weight: 600; color: #262626; margin-bottom: 4px; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }
  &__meta { color: #8c8c8c; font-size: 12px; display: flex; align-items: center; gap: 4px; }
  &__amount { margin: 6px 0; color: #262626; }
  &__foot { display: flex; justify-content: space-between; font-size: 12px; color: #8c8c8c; border-top: 1px dashed #f0f0f0; padding-top: 6px; }
}
</style>
