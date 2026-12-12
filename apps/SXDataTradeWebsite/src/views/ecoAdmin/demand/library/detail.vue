<!--
  标题：      ecoAdmin/demand/library/detail.vue
  功能：      需求详情抽屉：基本信息 / 联系方式（明文留痕）/ 页签：跟进记录（含添加跟进）· 需求匹配（执行 + Top10 分数与理由 + 发起咨询 + 引用方案）· 认领记录 · 附件
              底部操作：认领 / 释放 / 发布到需求超市 / 撤回发布 / 转为线索 / 关闭 / 编辑。
  说明：      数据来源 GET /trustspace/demand/{id}；按钮显隐由后端 can* 标志 + v-hasPermi 双重控制；状态值用枚举，文案走字典。
  当前版本：   2.0
  创建信息：   AI研发（W4） 2026-12-11
-->
<template>
  <el-drawer :model-value="modelValue" size="900px" destroy-on-close @update:model-value="emit('update:modelValue', $event)">
    <template #header>
      <div class="flex items-center gap-2">
        <b class="text-base">{{ d?.demandName || '需求详情' }}</b>
        <span v-if="d" :class="pillClass(d.demandStatus)">{{ dictLabel(ts_demand_status, d.demandStatus) }}</span>
        <dict-tag v-if="d" :options="ts_urgency" :value="d.urgency" />
        <span v-if="d?.industryCode" class="flex items-center gap-1 text-sm text-gray-500">
          <span class="dotc" :style="{ background: industryOf(d.industryCode)?.color }" />{{ industryOf(d.industryCode)?.name || d.industryCode }}
        </span>
      </div>
    </template>

    <div v-loading="loading">
      <template v-if="d">
        <el-alert v-if="d.demandStatus === 'CLOSED'" type="info" show-icon :closable="false" class="mb-3" :title="`已关闭：${d.closeReason || '—'}`" />
        <el-alert v-else-if="d.shelfStatus === 'AUDITING'" type="warning" show-icon :closable="false" class="mb-3" title="已发布到需求超市，等待空间管理员审核。" />
        <el-alert v-else-if="d.shelfAuditStatus === 'REJECTED' && d.shelfStatus === 'OFF'" type="error" show-icon :closable="false" class="mb-3" :title="`需求超市发布被驳回：${d.shelfAuditRemark || '—'}`" />

        <el-descriptions :column="3" border size="small" class="mb-4">
          <el-descriptions-item label="需求编号">{{ d.demandNo }}</el-descriptions-item>
          <el-descriptions-item label="来源"><dict-tag :options="ts_demand_source" :value="d.demandSource" /></el-descriptions-item>
          <el-descriptions-item label="需求类型">{{ dictLabel(ts_demand_type, d.demandType) }}</el-descriptions-item>
          <el-descriptions-item label="提出方" :span="2">{{ d.proposerName }} <span class="text-xs text-gray-400">{{ dictLabel(ts_proposer_type, d.proposerType) }}</span></el-descriptions-item>
          <el-descriptions-item label="预期价值">{{ fmtAmount(d.expectedValue) }}</el-descriptions-item>
          <el-descriptions-item label="预算区间">{{ budgetText }}</el-descriptions-item>
          <el-descriptions-item label="期望完成">{{ d.expectedDate || '—' }}</el-descriptions-item>
          <el-descriptions-item label="归属部门">{{ d.ownerDeptName || '—' }}</el-descriptions-item>
          <el-descriptions-item label="认领人">{{ d.claimUserName ? `${d.claimUserName}（${d.claimDeptName}）` : '未认领' }}</el-descriptions-item>
          <el-descriptions-item label="认领时间">{{ fmtTime(d.claimTime) }}</el-descriptions-item>
          <el-descriptions-item label="跟进">{{ d.followCount || 0 }} 次 · 最近 {{ fmtTime(d.lastFollowTime) }}</el-descriptions-item>
          <el-descriptions-item label="联系人">{{ d.contactName || '—' }}</el-descriptions-item>
          <el-descriptions-item label="联系电话" :span="2">
            <span>{{ plainPhone || d.contactPhone || '—' }}</span>
            <el-button v-if="d.contactPhone && !plainPhone" link type="primary" size="small" class="ml-2" @click="viewPhone">查看明文</el-button>
          </el-descriptions-item>
          <el-descriptions-item label="需求超市">
            <span v-if="d.shelfStatus" :class="pillClass(d.shelfStatus)">{{ shelfLabel(d.shelfStatus) }}</span><span v-else>未发布</span>
          </el-descriptions-item>
          <el-descriptions-item label="已转线索">
            <el-link v-if="d.clueNo" type="primary" :underline="false" @click="goClue">{{ d.clueNo }}</el-link><span v-else>—</span>
          </el-descriptions-item>
          <el-descriptions-item label="录入人 / 时间">{{ d.createByName || '—' }} · {{ fmtTime(d.createTime) }}</el-descriptions-item>
          <el-descriptions-item label="标签" :span="3">
            <template v-if="tags.length"><el-tag v-for="t in tags" :key="t" size="small" type="info" effect="plain" class="mr-1">{{ t }}</el-tag></template>
            <span v-else>—</span>
          </el-descriptions-item>
          <el-descriptions-item label="需求描述" :span="3"><div class="pre-wrap">{{ d.description || '—' }}</div></el-descriptions-item>
        </el-descriptions>

        <el-tabs v-model="tab">
          <!-- 跟进 -->
          <el-tab-pane :label="`跟进记录 (${d.follows?.length || 0})`" name="follow">
            <el-form v-if="d.canFollow" v-hasPermi="['ts:demand:follow']" :model="follow" inline class="follow-form mb-3">
              <el-form-item label="方式">
                <el-select v-model="follow.followType" style="width: 120px"><el-option v-for="d2 in ts_follow_type" :key="d2.value" :label="d2.label" :value="d2.value" /></el-select>
              </el-form-item>
              <el-form-item label="下次跟进"><el-date-picker v-model="follow.nextTime" type="datetime" value-format="YYYY-MM-DD HH:mm:ss" style="width: 190px" /></el-form-item>
              <el-form-item label="内容" class="flex-1"><el-input v-model="follow.content" maxlength="1000" placeholder="沟通要点 / 客户反馈 / 下一步" style="width: 320px" @keyup.enter="doFollow" /></el-form-item>
              <el-form-item><el-button type="primary" :loading="follow.saving" @click="doFollow">添加跟进</el-button></el-form-item>
            </el-form>
            <div v-if="!d.follows?.length" class="empty-tip">暂无跟进记录</div>
            <el-timeline v-else>
              <el-timeline-item v-for="f in d.follows" :key="f.followId" :timestamp="fmtTime(f.followTime)" placement="top" :type="followTagType(f.followType)" :hollow="f.followType === 'SYSTEM'">
                <div class="flex items-center gap-2">
                  <!-- 跟进方式：后端按 FollowTypeEnum 回填 followTypeName（含字典外的 CONSULT 发起咨询 / SYSTEM 系统），字典 ts_follow_type 兜底 -->
                  <el-tag size="small" :type="followTagType(f.followType)" effect="plain" class="follow-type">{{ f.followTypeName || dictLabel(ts_follow_type, f.followType) }}</el-tag>
                  <b>{{ f.followUserName || '系统' }}</b>
                  <span v-if="f.nextTime" class="text-xs text-gray-400">下次：{{ fmtTime(f.nextTime) }}</span>
                </div>
                <div class="text-gray-600 mt-1 pre-wrap">{{ f.content }}</div>
              </el-timeline-item>
            </el-timeline>
          </el-tab-pane>

          <!-- 匹配 -->
          <el-tab-pane name="match">
            <template #label>需求匹配 <el-badge v-if="matchResults.length" :value="matchResults.length" type="primary" class="ml-1" /></template>
            <div class="flex items-center mb-3">
              <span class="text-xs text-gray-500">规则：行业一致 +40 · 标签命中每个 +15 · 类型匹配 +20 · 预算区间 +10 · 近 90 天成交 +15；每类 Top10</span>
              <span class="flex-1" />
              <span v-if="d.lastMatch" class="text-xs text-gray-400 mr-3">上次：{{ d.lastMatch.matchUserName || '—' }} {{ fmtTime(d.lastMatch.matchTime) }}</span>
              <el-button v-hasPermi="['ts:demand:match']" type="primary" :loading="matching" :disabled="d.demandStatus === 'DRAFT'" @click="doMatch">{{ d.lastMatch ? '重新匹配' : '开始匹配' }}</el-button>
            </div>
            <div v-if="!matchResults.length" class="empty-tip">{{ d.lastMatch ? '上次匹配无结果，请补充标签后重试' : '尚未匹配，点击「开始匹配」' }}</div>
            <el-tabs v-else v-model="matchTab" type="card">
              <el-tab-pane v-for="g in matchGroups" :key="g.type" :label="`${g.label} (${g.items.length})`" :name="g.type">
                <el-table :data="g.items" size="small" border>
                  <el-table-column type="index" width="48" />
                  <el-table-column label="名称" min-width="200">
                    <template #default="{ row }">
                      <b>{{ row.objName }}</b>
                      <div class="text-xs text-gray-400">{{ row.subTitle || '' }}</div>
                    </template>
                  </el-table-column>
                  <el-table-column label="匹配分" width="140" sortable prop="score">
                    <template #default="{ row }">
                      <div class="flex items-center gap-2"><el-progress :percentage="Math.min(100, row.score)" :stroke-width="8" :show-text="false" class="flex-1" /><b>{{ row.score }}</b></div>
                    </template>
                  </el-table-column>
                  <el-table-column label="命中理由" min-width="240">
                    <template #default="{ row }"><el-tag v-for="r in row.reasons" :key="r" size="small" effect="plain" class="mr-1 mb-1">{{ r }}</el-tag></template>
                  </el-table-column>
                  <el-table-column label="操作" width="170">
                    <template #default="{ row }">
                      <el-button v-if="row.objType === 'SOLUTION'" v-hasPermi="['ts:solution:reference']" link type="primary" @click="doReference(row)">引用方案</el-button>
                      <el-button v-hasPermi="['ts:demand:consult']" link type="primary" :disabled="!d.canFollow" @click="doConsult(row)">发起咨询</el-button>
                    </template>
                  </el-table-column>
                </el-table>
              </el-tab-pane>
            </el-tabs>
          </el-tab-pane>

          <!-- 认领记录 -->
          <el-tab-pane :label="`认领记录 (${d.claims?.length || 0})`" name="claims">
            <div v-if="!d.claims?.length" class="empty-tip">暂无认领记录</div>
            <el-table v-else :data="d.claims" size="small" border>
              <el-table-column prop="claimUserName" label="认领人" width="120" />
              <el-table-column prop="claimDeptName" label="部门" width="140" />
              <el-table-column label="认领时间" width="160"><template #default="{ row }">{{ fmtTime(row.claimTime) }}</template></el-table-column>
              <el-table-column label="释放时间" width="160"><template #default="{ row }">{{ fmtTime(row.releaseTime) }}</template></el-table-column>
              <el-table-column prop="releaseReason" label="释放原因" min-width="160" show-overflow-tooltip />
            </el-table>
          </el-tab-pane>

          <!-- 关联方案（W3 方案库「引用方案到需求」） -->
          <el-tab-pane name="solutions">
            <template #label>关联方案 <el-badge v-if="d.refSolutions?.length" :value="d.refSolutions.length" type="primary" class="ml-1" /></template>
            <div v-if="!d.refSolutions?.length" class="empty-tip">暂无关联方案；可在「需求匹配」中对方案点「引用方案」</div>
            <el-table v-else :data="d.refSolutions" size="small" border class="ref-solutions">
              <el-table-column prop="solutionNo" label="方案编号" width="170" />
              <el-table-column label="方案名称" min-width="220">
                <template #default="{ row }">
                  <b>{{ row.solutionName || '（方案已删除）' }}</b>
                  <div class="text-xs text-gray-400 truncate">{{ row.sceneSummary }}</div>
                </template>
              </el-table-column>
              <el-table-column prop="industryName" label="行业" width="90" />
              <el-table-column prop="ownerName" label="方案负责人" width="110" />
              <el-table-column prop="refUserName" label="引用人" width="110" />
              <el-table-column label="引用时间" width="160"><template #default="{ row }">{{ fmtTime(row.refTime) }}</template></el-table-column>
            </el-table>
          </el-tab-pane>

          <!-- 附件 -->
          <el-tab-pane :label="`附件 (${d.attachments?.length || 0})`" name="files">
            <div v-if="!d.attachments?.length" class="empty-tip">暂无附件</div>
            <ul v-else class="files">
              <li v-for="a in d.attachments" :key="a.attachmentId">
                <el-icon><Document /></el-icon>
                <a v-if="a.url" :href="a.url" target="_blank" rel="noopener" class="link">{{ a.fileName }}</a>
                <span v-else>{{ a.fileName }}</span>
              </li>
            </ul>
          </el-tab-pane>
        </el-tabs>
      </template>
    </div>

    <template #footer>
      <div class="flex items-center">
        <template v-if="d">
          <el-button v-if="d.canClose" v-hasPermi="['ts:demand:close']" type="danger" plain class="mr-auto" @click="doClose">关闭需求</el-button>
        </template>
        <span class="flex-1" />
        <el-button @click="emit('update:modelValue', false)">关闭</el-button>
        <template v-if="d">
          <el-button v-if="d.canEdit" v-hasPermi="['ts:demand:edit']" @click="emit('edit', d.demandId)">编辑</el-button>
          <el-button v-if="d.canClaim" v-hasPermi="['ts:demandMarket:claim']" type="success" @click="doClaim">认领</el-button>
          <el-button v-if="d.canRelease" v-hasPermi="['ts:demandMarket:release']" type="warning" plain @click="doRelease">释放认领</el-button>
          <el-button v-if="d.canWithdrawPublish" v-hasPermi="['ts:demand:publish']" type="warning" plain @click="doWithdrawPublish">撤回发布</el-button>
          <el-button v-else-if="d.canPublish" v-hasPermi="['ts:demand:publish']" @click="publish.visible = true">发布到需求超市</el-button>
          <el-button v-if="d.canToClue" v-hasPermi="['ts:demand:toClue']" type="primary" @click="openToClue">转为线索</el-button>
        </template>
      </div>
    </template>

    <!-- 发布到需求超市 -->
    <el-dialog v-model="publish.visible" title="发布到需求超市" width="520px" append-to-body destroy-on-close>
      <el-alert type="info" :closable="false" show-icon class="mb-3" title="提交后进入空间管理员审核队列（上下架审批 · 需求），审核通过后在子空间门户「需求」栏目公开展示。" />
      <el-form :model="publish" label-width="90px">
        <el-form-item label="有效期至"><el-date-picker v-model="publish.validUntil" type="date" value-format="YYYY-MM-DD" style="width: 100%" /></el-form-item>
        <el-form-item label="上架说明"><el-input v-model="publish.shelfDesc" type="textarea" :rows="3" maxlength="300" show-word-limit placeholder="默认取需求描述前 300 字" /></el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="publish.visible = false">取消</el-button>
        <el-button type="primary" :loading="publish.saving" @click="doPublish">提交审核</el-button>
      </template>
    </el-dialog>

    <!-- 转为线索 -->
    <el-dialog v-model="clue.visible" title="转为线索" width="640px" append-to-body destroy-on-close>
      <el-alert type="info" :closable="false" show-icon class="mb-3" title="将在 CRM 线索池创建线索（XS 编号）并回填到本需求；线索负责人默认为认领人。" />
      <el-form ref="clueRef" :model="clue.data" :rules="clueRules" label-width="100px">
        <el-row :gutter="16">
          <el-col :span="24"><el-form-item label="线索名称" prop="clueName"><el-input v-model="clue.data.clueName" maxlength="60" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="联系人" prop="contactName"><el-input v-model="clue.data.contactName" maxlength="30" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="职务"><el-input v-model="clue.data.contactTitle" maxlength="30" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="联系电话" prop="contactPhone"><el-input v-model="clue.data.contactPhone" maxlength="11" :placeholder="d?.contactPhone ? `留空沿用需求联系电话 ${d.contactPhone}` : '11 位手机号'" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="线索等级">
            <el-radio-group v-model="clue.data.clueLevel"><el-radio-button v-for="l in ts_clue_level" :key="l.value" :value="l.value">{{ l.label }}</el-radio-button></el-radio-group>
          </el-form-item></el-col>
          <el-col :span="12"><el-form-item label="预算"><el-input-number v-model="clue.data.budget" :min="0" :step="10000" :controls="false" style="width: 100%" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="预计成交"><el-date-picker v-model="clue.data.expectedDealDate" type="date" value-format="YYYY-MM-DD" style="width: 100%" /></el-form-item></el-col>
          <el-col :span="24"><el-form-item label="线索负责人">
            <el-select v-model="clue.data.ownerUserId" filterable remote :remote-method="searchUsers" :loading="userLoading" placeholder="默认认领人" clearable style="width: 100%">
              <el-option v-for="u in userOptions" :key="u.userId" :label="`${u.nickName}（${u.deptName || u.userName}）`" :value="u.userId" />
            </el-select>
          </el-form-item></el-col>
          <el-col :span="24"><el-form-item label="合作意向"><el-input v-model="clue.data.intention" type="textarea" :rows="3" maxlength="1000" show-word-limit placeholder="默认取需求描述" /></el-form-item></el-col>
        </el-row>
      </el-form>
      <template #footer>
        <el-button @click="clue.visible = false">取消</el-button>
        <el-button type="primary" :loading="clue.saving" @click="doToClue">确认转线索</el-button>
      </template>
    </el-dialog>
  </el-drawer>
</template>

<script setup lang="ts" name="DemandDetailDrawer">
import {
  claimDemand, closeDemand, demandToClue, followDemand, getDemand, getDemandContact, matchDemand, publishDemand,
  referenceSolutionToDemand, releaseDemand, withdrawDemandPublish
} from '@/api/trustspace/demand';
import type { TsDemandFollowBo, TsDemandToClueBo, TsDemandVo, TsMatchResultVo } from '@/api/trustspace/demand/types';
import { searchUserOptions } from '@/api/trustspace/common';
import type { TsUserOptionVo } from '@/api/trustspace/types';
import { industryOf, pillClass } from '@/enums/trustspace';
import { useConfirmAction } from '@/hooks/trustspace';
import { fmtAmount, fmtTime } from '@/utils/trustspace/format';
import type { FormInstance, FormRules } from 'element-plus';

const props = defineProps<{ modelValue: boolean; demandId?: number | string; initialTab?: string }>();
const emit = defineEmits<{ (e: 'update:modelValue', v: boolean): void; (e: 'changed'): void; (e: 'edit', id: number | string): void }>();

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const { ts_demand_status, ts_demand_type, ts_demand_source, ts_urgency, ts_follow_type, ts_proposer_type, ts_clue_level } = toRefs<any>(
  proxy?.useDict('ts_demand_status', 'ts_demand_type', 'ts_demand_source', 'ts_urgency', 'ts_follow_type', 'ts_proposer_type', 'ts_clue_level')
);
const dictLabel = (dict: any[], v?: string) => dict?.find((x) => x.value === v)?.label ?? v ?? '—';
/** FollowTypeEnum → 标签色（PHONE/VISIT/WECHAT/EMAIL/MEETING 为人工跟进；CONSULT 匹配后发起咨询；SYSTEM 认领/释放等系统留痕） */
const FOLLOW_TAG: Record<string, 'primary' | 'success' | 'warning' | 'info' | 'danger'> = {
  PHONE: 'primary', VISIT: 'success', WECHAT: 'success', EMAIL: 'primary', MEETING: 'warning', CONSULT: 'warning', SYSTEM: 'info'
};
const followTagType = (t?: string) => FOLLOW_TAG[t || ''] || 'primary';
const shelfLabel = (s?: string) => ({ AUDITING: '审核中', ON: '在架', OFF: '已下架', EXPIRED: '已过期' } as Record<string, string>)[s || ''] || s || '—';
const router = useRouter();

const d = ref<TsDemandVo>();
const loading = ref(false);
const tab = ref('follow');
const plainPhone = ref('');
const tags = computed(() => (d.value?.tags || '').split(/[,，;；\s]+/).filter(Boolean));
const budgetText = computed(() => {
  const x = d.value;
  if (!x || (x.budgetMin == null && x.budgetMax == null)) return '—';
  return `${fmtAmount(x.budgetMin)} ~ ${fmtAmount(x.budgetMax)}`;
});

const load = async () => {
  if (!props.demandId) return;
  loading.value = true;
  plainPhone.value = '';
  try {
    d.value = (await getDemand(props.demandId)).data;
    matchResults.value = d.value.lastMatch?.results || [];
    if (!matchGroups.value.find((g) => g.type === matchTab.value)) matchTab.value = matchGroups.value[0]?.type || 'PRODUCT';
  } finally {
    loading.value = false;
  }
};
watch(() => [props.modelValue, props.demandId], ([v]) => { if (v) { tab.value = props.initialTab || 'follow'; load(); } }, { immediate: true });
const after = async () => { await load(); emit('changed'); };
const { run } = useConfirmAction();

// ---------------------------------------------------------------- 联系方式（留痕）
const viewPhone = async () => { plainPhone.value = (await getDemandContact(d.value!.demandId)).data; };
const goClue = () => router.push({ path: '/eco-admin/crm/clue', query: { clueId: String(d.value?.clueId) } });

// ---------------------------------------------------------------- 跟进
const follow = reactive<TsDemandFollowBo & { saving: boolean }>({ demandId: '', followType: 'PHONE', content: '', nextTime: undefined, saving: false });
const doFollow = async () => {
  if (!follow.content.trim()) return ElMessage.warning('请填写跟进内容');
  follow.saving = true;
  try {
    await followDemand({ demandId: d.value!.demandId, followType: follow.followType, content: follow.content.trim(), nextTime: follow.nextTime });
    follow.content = '';
    follow.nextTime = undefined;
    ElMessage.success('已添加跟进');
    await after();
  } finally {
    follow.saving = false;
  }
};

// ---------------------------------------------------------------- 匹配
const matching = ref(false);
const matchResults = ref<TsMatchResultVo[]>([]);
const matchTab = ref('PRODUCT');
const GROUPS: { type: string; label: string }[] = [{ type: 'PRODUCT', label: '数据产品' }, { type: 'SOLUTION', label: '场景方案' }, { type: 'PARTNER', label: '生态伙伴' }];
const matchGroups = computed(() => GROUPS.map((g) => ({ ...g, items: matchResults.value.filter((r) => r.objType === g.type) })).filter((g) => g.items.length));
const doMatch = async () => {
  matching.value = true;
  try {
    const res = (await matchDemand(d.value!.demandId)).data;
    matchResults.value = res.results || [];
    d.value!.lastMatch = res;
    matchTab.value = matchGroups.value[0]?.type || 'PRODUCT';
    ElMessage.success(`匹配完成，共 ${res.resultCount || 0} 项`);
    emit('changed');
  } finally {
    matching.value = false;
  }
};
const doReference = (row: TsMatchResultVo) =>
  run({ message: `将方案「${row.objName}」引用到本需求？`, successText: '已引用' }, () => referenceSolutionToDemand(row.objId, d.value!.demandId), after);
const doConsult = (row: TsMatchResultVo) =>
  run(
    { message: `向「${row.objName}」发起咨询？将记录一条「发起咨询」跟进。`, successText: '已记录咨询' },
    () => followDemand({ demandId: d.value!.demandId, followType: 'CONSULT', content: `发起咨询：${GROUPS.find((g) => g.type === row.objType)?.label || row.objType}「${row.objName}」（匹配分 ${row.score}）` }),
    after
  );

// ---------------------------------------------------------------- 认领 / 释放 / 关闭 / 发布
const doClaim = () => run({ message: `确认认领「${d.value!.demandName}」？认领后由您负责跟进。`, successText: '已认领' }, () => claimDemand({ demandId: d.value!.demandId }), after);
const promptReason = async (title: string, tip: string) => {
  try {
    const { value } = await ElMessageBox.prompt(tip, title, { inputType: 'textarea', inputPlaceholder: '必填', inputValidator: (v) => (!!v && !!v.trim()) || '请填写原因', confirmButtonText: '确定', cancelButtonText: '取消' });
    return value.trim();
  } catch {
    return null;
  }
};
const doRelease = async () => {
  const reason = await promptReason('释放认领', '释放后需求回到待认领队列，请填写原因');
  if (reason === null) return;
  await releaseDemand({ demandId: d.value!.demandId, reason });
  ElMessage.success('已释放');
  await after();
};
const doClose = async () => {
  const reason = await promptReason('关闭需求', '关闭后不可编辑 / 发布，请填写关闭原因');
  if (reason === null) return;
  await closeDemand({ demandId: d.value!.demandId, reason });
  ElMessage.success('已关闭');
  await after();
};
const publish = reactive({ visible: false, saving: false, validUntil: '', shelfDesc: '' });
const doPublish = async () => {
  publish.saving = true;
  try {
    await publishDemand({ demandId: d.value!.demandId, validUntil: publish.validUntil || undefined, shelfDesc: publish.shelfDesc || undefined });
    ElMessage.success('已提交审核');
    publish.visible = false;
    await after();
  } finally {
    publish.saving = false;
  }
};
const doWithdrawPublish = () => run({ message: '确认撤回需求超市发布？', successText: '已撤回' }, () => withdrawDemandPublish(d.value!.demandId), after);

// ---------------------------------------------------------------- 转线索
const clueRef = ref<FormInstance>();
const clue = reactive<{ visible: boolean; saving: boolean; data: TsDemandToClueBo }>({ visible: false, saving: false, data: { demandId: '' } });
const clueRules: FormRules = {
  clueName: [{ required: true, message: '请输入线索名称', trigger: 'blur' }, { max: 60, message: '不超过 60 字', trigger: 'blur' }],
  contactName: [{ required: true, message: '请输入联系人', trigger: 'blur' }],
  contactPhone: [{ pattern: /^$|^1\d{10}$/, message: '手机号须为 11 位', trigger: 'blur' }]
};
const userOptions = ref<TsUserOptionVo[]>([]);
const userLoading = ref(false);
const searchUsers = async (kw: string) => {
  userLoading.value = true;
  try { userOptions.value = (await searchUserOptions({ keyword: kw, limit: 20 })).data || []; } finally { userLoading.value = false; }
};
const openToClue = () => {
  const x = d.value!;
  clue.data = { demandId: x.demandId, clueName: x.demandName.slice(0, 60), contactName: x.contactName || '', contactTitle: '', contactPhone: '', clueLevel: 'C', budget: x.budgetMax ?? x.expectedValue, expectedDealDate: x.expectedDate, intention: '', ownerUserId: undefined };
  userOptions.value = x.claimUserId ? [{ userId: x.claimUserId, nickName: x.claimUserName || '', userName: '', deptName: x.claimDeptName }] : [];
  clue.visible = true;
};
const doToClue = async () => {
  await clueRef.value?.validate();
  clue.saving = true;
  try {
    await demandToClue({ ...clue.data, clueLevel: clue.data.clueLevel || undefined, contactPhone: clue.data.contactPhone || undefined });
    ElMessage.success('已转为线索');
    clue.visible = false;
    await after();
  } finally {
    clue.saving = false;
  }
};
</script>

<style lang="scss" scoped>
.pre-wrap { white-space: pre-wrap; word-break: break-word; line-height: 1.7; }
.follow-form { background: #fafafa; border-radius: 6px; padding: 12px 12px 0; }
.files { list-style: none; padding: 0; margin: 0; li { display: flex; align-items: center; gap: 6px; padding: 6px 0; border-bottom: 1px dashed #f0f0f0; } }
</style>
