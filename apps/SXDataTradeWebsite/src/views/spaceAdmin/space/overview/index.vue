<!--
  标题：      spaceAdmin/space/overview/index.vue
  功能：      P02 子空间总览（行业空间端 · 行业空间管理）
  说明：      页头 + 4 统计卡 + 查询区 + 列表（行业色点/状态 pill/三项开通进度/操作）+ 详情抽屉 + 停用启用 + 导出；
              「发起申请」跳转 P03。视觉沿用一期 DataTradePlatform 列表页规范（.list-page / .table-card / status-pill）。
              作为黄金样板：Worker 新建列表页请复制本页结构（usePageList + pillClass + useConfirmAction）。
  当前版本：   2.0
  创建信息：   AI研发 2026-12-11
-->
<template>
  <div class="list-page p-4">
    <!-- 页头 -->
    <div class="page-head">
      <div>
        <div class="page-head__title">子空间总览</div>
        <div class="page-head__desc">子空间创建申请审核通过后，系统自动开通子空间门户与配套运营中心。当前预置 {{ INDUSTRIES.length }} 类行业子空间。</div>
      </div>
      <el-button v-hasPermi="['ts:spaceApply:add']" type="primary" icon="Plus" @click="goApply">发起子空间创建申请</el-button>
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
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="空间名称 / 编码" clearable style="width: 200px" @keyup.enter="search" /></el-form-item>
        <el-form-item label="所属行业">
          <el-select v-model="query.industryCodes" multiple collapse-tags clearable placeholder="全部" style="width: 220px">
            <el-option v-for="i in INDUSTRIES" :key="i.code" :label="i.name" :value="i.code" />
          </el-select>
        </el-form-item>
        <el-form-item label="状态">
          <el-select v-model="query.statusList" multiple collapse-tags clearable placeholder="全部" style="width: 200px">
            <el-option v-for="d in ts_space_status" :key="d.value" :label="d.label" :value="d.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="创建时间">
          <el-date-picker v-model="dateRange" type="daterange" value-format="YYYY-MM-DD" start-placeholder="开始" end-placeholder="结束" style="width: 240px" />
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
        <b>子空间列表</b>
        <span class="flex-1" />
        <el-button v-hasPermi="['ts:space:export']" icon="Download" @click="handleExport">导出</el-button>
      </div>
      <el-table v-loading="loading" :data="rows" border @sort-change="onSortChange">
        <el-table-column label="子空间" min-width="220" fixed="left">
          <template #default="{ row }">
            <span class="flex items-center gap-2">
              <span class="dotc" :style="{ background: row.themeColor || industryOf(row.industryCode)?.color }" />
              <b class="link" @click="openDetail(row)">{{ row.spaceName }}</b>
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="spaceCode" label="空间标识" width="110" />
        <el-table-column prop="industryName" label="行业" width="100" />
        <el-table-column prop="status" label="状态" width="100" sortable="custom">
          <template #default="{ row }"><span :class="pillClass(row.status)">{{ dictLabel(ts_space_status, row.status) }}</span></template>
        </el-table-column>
        <el-table-column label="开通进度" width="200">
          <template #default="{ row }">
            <el-tooltip :content="`门户 ${flag(row.progressPortal)} · 运营中心 ${flag(row.progressCenter)} · 首批上架 ${flag(row.progressShelf)}`">
              <el-progress :percentage="Math.round(((row.progressCount || 0) / 3) * 100)" :stroke-width="8" :format="() => `${row.progressCount || 0}/3`" />
            </el-tooltip>
          </template>
        </el-table-column>
        <el-table-column prop="ownerName" label="空间负责人" width="110" />
        <el-table-column prop="operatorSubject" label="运营主体" min-width="180" show-overflow-tooltip />
        <el-table-column prop="mainSources" label="主要数据来源" min-width="180" show-overflow-tooltip />
        <el-table-column prop="effectiveTime" label="开通时间" width="170" sortable="custom">
          <template #default="{ row }">{{ parseTime(row.effectiveTime, '{y}-{m}-{d} {h}:{i}') || '-' }}</template>
        </el-table-column>
        <el-table-column label="操作" width="260" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" link @click="openDetail(row)">详情</el-button>
            <el-button v-if="row.status === SpaceStatus.EFFECTIVE" type="primary" link @click="openPortal(row)">访问门户</el-button>
            <el-button v-hasPermi="['ts:portalConfig:edit']" type="primary" link @click="goPortalConfig(row)">门户配置</el-button>
            <el-button
              v-if="row.status === SpaceStatus.EFFECTIVE"
              v-hasPermi="['ts:space:toggle']"
              type="danger"
              link
              @click="handleToggle(row, false)"
              >停用</el-button
            >
            <el-button v-else-if="row.status === SpaceStatus.DISABLED" v-hasPermi="['ts:space:toggle']" type="success" link @click="handleToggle(row, true)">启用</el-button>
          </template>
        </el-table-column>
      </el-table>
      <pagination v-show="total > 0" v-model:page="pageNum" v-model:limit="pageSize" :total="total" @pagination="load" />
    </el-card>

    <!-- 详情抽屉 -->
    <el-drawer v-model="detail.visible" :title="`子空间详情 · ${detail.data?.spaceName || ''}`" size="560px" destroy-on-close>
      <template v-if="detail.data">
        <el-descriptions :column="2" border>
          <el-descriptions-item label="空间名称">{{ detail.data.spaceName }}</el-descriptions-item>
          <el-descriptions-item label="空间标识">{{ detail.data.spaceCode }}</el-descriptions-item>
          <el-descriptions-item label="行业类别">{{ detail.data.industryName }}</el-descriptions-item>
          <el-descriptions-item label="状态"><span :class="pillClass(detail.data.status)">{{ dictLabel(ts_space_status, detail.data.status) }}</span></el-descriptions-item>
          <el-descriptions-item label="运营主体" :span="2">{{ detail.data.operatorSubject || '-' }}</el-descriptions-item>
          <el-descriptions-item label="空间负责人">{{ detail.data.ownerName || '-' }}</el-descriptions-item>
          <el-descriptions-item label="联系电话">{{ detail.data.ownerPhone || '-' }}</el-descriptions-item>
          <el-descriptions-item label="门户地址" :span="2">
            <el-link v-if="detail.data.portalUrl" type="primary" @click="openPortal(detail.data!)">{{ detail.data.portalUrl }}</el-link>
            <span v-else>-</span>
          </el-descriptions-item>
          <el-descriptions-item label="主题色">
            <span class="flex items-center gap-2"><span class="dotc" :style="{ background: detail.data.themeColor }" />{{ detail.data.themeColor }}</span>
          </el-descriptions-item>
          <el-descriptions-item label="开通时间">{{ parseTime(detail.data.effectiveTime) || '-' }}</el-descriptions-item>
          <el-descriptions-item label="空间标语" :span="2">{{ detail.data.intro || '-' }}</el-descriptions-item>
          <el-descriptions-item label="空间定位" :span="2">{{ detail.data.positioning || '-' }}</el-descriptions-item>
          <el-descriptions-item label="主要数据来源" :span="2">{{ detail.data.mainSources || '-' }}</el-descriptions-item>
          <el-descriptions-item label="开通进度" :span="2">
            <el-steps :active="detail.data.progressCount || 0" finish-status="success" simple>
              <el-step title="门户站点" />
              <el-step title="运营中心" />
              <el-step title="首批上架" />
            </el-steps>
          </el-descriptions-item>
          <el-descriptions-item v-if="detail.data.status === SpaceStatus.DISABLED" label="停用时间" :span="2">{{ parseTime(detail.data.disableTime) || '-' }}</el-descriptions-item>
          <el-descriptions-item v-if="detail.data.remark" label="备注" :span="2">{{ detail.data.remark }}</el-descriptions-item>
        </el-descriptions>
      </template>
    </el-drawer>
  </div>
</template>

<script setup lang="ts" name="SpaceOverview">
import { listSpace, getSpace, toggleSpace, exportSpace } from '@/api/trustspace/space';
import type { TsSpaceQuery, TsSpaceVo } from '@/api/trustspace/space/types';
import { INDUSTRIES, SpaceStatus, industryOf, pillClass } from '@/enums/trustspace';
import { usePageList, useConfirmAction } from '@/hooks/trustspace';
import { parseTime } from '@/utils/ruoyi';

const { proxy } = getCurrentInstance() as ComponentInternalInstance;
const router = useRouter();
const { ts_space_status } = toRefs<any>(proxy?.useDict('ts_space_status'));

const dateRange = ref<string[]>([]);
const { loading, rows, total, pageNum, pageSize, query, load, search, reset, onSortChange, buildParams } = usePageList<TsSpaceQuery, TsSpaceVo>({
  fetcher: (q) => listSpace({ ...q, createTimeFrom: dateRange.value?.[0], createTimeTo: dateRange.value?.[1] ? dateRange.value[1] + ' 23:59:59' : undefined }),
  initialQuery: () => ({ keyword: '', industryCodes: [], statusList: [] }),
  sortable: ['status', 'effectiveTime', 'createTime']
});

const handleReset = () => {
  dateRange.value = [];
  reset();
};

/** 统计卡：由当前列表（管理员可见全部）汇总，接口未就绪时不额外请求 */
const stats = computed(() => {
  const all = rows.value;
  const eff = all.filter((s) => s.status === SpaceStatus.EFFECTIVE).length;
  const pending = all.filter((s) => s.status === SpaceStatus.PENDING || s.status === SpaceStatus.DRAFT).length;
  const disabled = all.filter((s) => s.status === SpaceStatus.DISABLED).length;
  const full = all.filter((s) => (s.progressCount || 0) >= 3).length;
  return [
    { label: '运行中子空间', value: eff, unit: '个', hint: '已生效' },
    { label: '建设中子空间', value: pending, unit: '个', hint: '申请中 / 草稿' },
    { label: '已停用子空间', value: disabled, unit: '个', hint: '可重新启用' },
    { label: '三项全部开通', value: full, unit: '个', hint: '门户 / 运营中心 / 首批上架' }
  ];
});

const dictLabel = (opts: DictDataOption[] | undefined, v?: string) => opts?.find((o) => o.value === v)?.label || v || '-';
const flag = (v?: string) => (v === '1' ? '✓' : '✗');

const detail = reactive<{ visible: boolean; data?: TsSpaceVo }>({ visible: false });
const openDetail = async (row: TsSpaceVo) => {
  const res = await getSpace(row.spaceId);
  detail.data = res.data;
  detail.visible = true;
};

const openPortal = (row: TsSpaceVo) => {
  const url = row.portalUrl || `/space/${row.spaceCode.toLowerCase()}/home`;
  window.open(import.meta.env.VITE_APP_CONTEXT_PATH.replace(/\/$/, '') + url, '_blank');
};
const goPortalConfig = (row: TsSpaceVo) => router.push({ path: '/space-admin/space/portal-config', query: { spaceId: String(row.spaceId) } });
const goApply = () => router.push({ path: '/space-admin/space/apply', query: { action: 'create' } });

const { run } = useConfirmAction();
const handleToggle = (row: TsSpaceVo, enable: boolean) =>
  run(
    {
      message: enable ? `确定启用「${row.spaceName}」？启用后门户恢复访问。` : `确定停用「${row.spaceName}」？停用后门户不可访问、运营中心只读。`,
      successText: enable ? '已启用' : '已停用'
    },
    () => toggleSpace(row.spaceId, enable),
    load
  );

const handleExport = () => {
  proxy?.download('/trustspace/space/export', buildParams(), `子空间_${new Date().getTime()}.xlsx`);
};
void exportSpace;
</script>

<style lang="scss" scoped>
.page-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  margin-bottom: 16px;
  &__title {
    font-size: 18px;
    font-weight: 600;
    color: #262626;
  }
  &__desc {
    margin-top: 4px;
    font-size: 13px;
    color: #8c8c8c;
  }
}
.stat-card {
  background: #fff;
  border-radius: var(--app-radius-md);
  padding: 16px 20px;
  box-shadow: var(--app-shadow-sm);
  &__label {
    font-size: 13px;
    color: #8c8c8c;
  }
  &__value {
    font-size: 28px;
    font-weight: 600;
    color: #262626;
    margin: 6px 0 2px;
  }
  &__unit {
    font-size: 13px;
    color: #8c8c8c;
    margin-left: 4px;
    font-weight: 400;
  }
  &__hint {
    font-size: 12px;
    color: #bfbfbf;
  }
}
.table-toolbar {
  display: flex;
  align-items: center;
  margin-bottom: 12px;
}
.dotc {
  display: inline-block;
  width: 10px;
  height: 10px;
  border-radius: 50%;
  flex-shrink: 0;
}
.link {
  cursor: pointer;
  color: #262626;
  &:hover {
    color: var(--el-color-primary);
  }
}
</style>
