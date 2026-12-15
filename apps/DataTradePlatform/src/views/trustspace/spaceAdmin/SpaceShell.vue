<!--
  标题：      views/trustspace/spaceAdmin/SpaceShell.vue
  功能：      行业空间模块「二级目录壳」：顶部一条 ts-space-bar（当前空间徽标 + 切换空间下拉 + 未读消息入口），下方 <router-view> 渲染三级页面。
  说明：      R12 一期融合（docs/13 D4 / 工作包 WC）：二期原 Navbar / Sidebar 承担的「空间切换」「消息铃铛」在一期 Platform 内不可改一期外壳，
              统一由本壳承接；WB 的二级目录菜单（行业空间管理 / 上架 / 运营资源库 / 生态管理 / 经营分析）component 指向 trustspace/spaceAdmin/SpaceShell。
              - 空间列表：useSpaceStore.loadMySpaces（首次进入即加载，保证子页首个请求携带 X-Space-Id）；切换：setCurrentSpace（子页 watch currentSpaceId 自行刷新）。
              - 未读数：useTsMessageStore.refreshUnread（silent，接口异常角标为 0）；点击跳消息中心（本模块 eco/message，按当前路由前缀解析根路径）。
              - 一期 Layout 的 keep-alive 以 route.path 为 key，壳内 router-view 不再二次 keep-alive。
              E2E 选择器：.ts-space-bar、.ts-space-bar__switch、.ts-space-bar__msg、.ts-space-bar .el-badge__content。
  当前版本：   1.0
  创建信息：   AI研发（WC） 2026-12-15
  修改记录：   -
-->
<template>
  <div class="ts-space-shell">
    <div class="ts-space-bar">
      <div class="ts-space-bar__left">
        <span class="ts-space-bar__label">当前空间</span>
        <el-dropdown v-if="spaceStore.mySpaces.length" trigger="click" class="ts-space-bar__switch" @command="onSwitch">
          <span class="ts-space-bar__current">
            <SpaceBadge v-if="spaceStore.currentSpace" />
            <span v-else class="ts-tag">未选择空间</span>
            <el-icon class="ts-space-bar__arrow"><arrow-down /></el-icon>
          </span>
          <template #dropdown>
            <el-dropdown-menu>
              <el-dropdown-item
                v-for="s in spaceStore.mySpaces"
                :key="s.spaceId"
                :command="String(s.spaceId)"
                :class="{ 'is-current': String(s.spaceId) === String(spaceStore.currentSpaceId) }"
              >
                <span class="dotc mr-1" :style="{ background: s.themeColor || industryOf(s.industryCode)?.color }" />{{ s.spaceName }}
                <span v-if="String(s.spaceId) === String(spaceStore.currentSpaceId)" class="ts-space-bar__cur">（当前）</span>
              </el-dropdown-item>
            </el-dropdown-menu>
          </template>
        </el-dropdown>
        <span v-else class="ts-space-bar__none">{{ loaded ? '您暂未加入任何子空间' : '加载中…' }}</span>
      </div>
      <div class="ts-space-bar__right">
        <el-tooltip content="消息中心" placement="bottom">
          <el-badge :value="unreadCount > 0 ? unreadCount : ''" :max="99" class="ts-space-bar__msg" @click="goMessage">
            <el-button text circle class="ts-space-bar__msg-btn"><el-icon :size="18"><bell /></el-icon></el-button>
          </el-badge>
        </el-tooltip>
      </div>
    </div>
    <div class="ts-space-shell__body">
      <router-view v-slot="{ Component }">
        <component :is="Component" :key="route.path" />
      </router-view>
    </div>
  </div>
</template>

<script setup lang="ts">
import '@/trustspace/styles/index.scss';
import { ArrowDown, Bell } from '@element-plus/icons-vue';
import SpaceBadge from '@/trustspace/components/SpaceBadge.vue';
import { useSpaceStore } from '@/trustspace/store/space';
import { useTsMessageStore } from '@/trustspace/store/tsMessage';
import { industryOf } from '@/trustspace/enums';

const route = useRoute();
const router = useRouter();
const spaceStore = useSpaceStore();
const messageStore = useTsMessageStore();
const loaded = ref(false);

const unreadCount = computed(() => messageStore.unreadCount);

onMounted(async () => {
  try {
    await spaceStore.loadMySpaces();
  } catch {
    // 接口异常（如卖方 / 服务商无空间）：空列表，页面各自兜底
  } finally {
    loaded.value = true;
  }
  messageStore.refreshUnread();
});

const onSwitch = (id: string) => {
  if (String(id) !== String(spaceStore.currentSpaceId)) spaceStore.setCurrentSpace(id);
};

/** 行业空间顶级目录 path（sys_menu 2000 = space-admin）；按当前路由首段解析，WB 改名也不受影响 */
const rootPath = computed(() => '/' + (route.path.split('/').filter(Boolean)[0] || 'space-admin'));

const goMessage = () => {
  const target = rootPath.value + '/eco/message';
  if (route.path !== target) router.push(target);
};
</script>

<style lang="scss" scoped>
.ts-space-shell {
  display: flex;
  flex-direction: column;
  min-height: 100%;
}
.ts-space-bar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  height: 44px;
  padding: 0 var(--ts-content-padding, 16px);
  background: var(--el-bg-color);
  border-bottom: 1px solid var(--el-border-color-lighter);
  flex-shrink: 0;

  &__left,
  &__right {
    display: flex;
    align-items: center;
    gap: 8px;
    min-width: 0;
  }
  &__label {
    font-size: 13px;
    color: var(--el-text-color-secondary);
    white-space: nowrap;
  }
  &__current {
    display: inline-flex;
    align-items: center;
    gap: 4px;
    cursor: pointer;
    outline: none;
    :deep(.space-badge) {
      cursor: pointer;
    }
  }
  &__arrow {
    font-size: 12px;
    color: var(--el-text-color-secondary);
  }
  &__none {
    font-size: 13px;
    color: var(--el-text-color-placeholder);
  }
  &__cur {
    color: var(--el-text-color-secondary);
    font-size: 12px;
  }
  &__msg {
    cursor: pointer;
    :deep(.el-badge__content.is-fixed) {
      top: 6px;
      right: 10px;
    }
  }
  &__msg-btn {
    color: var(--el-text-color-regular);
  }
}
.ts-space-shell__body {
  flex: 1;
  min-height: 0;
}
:global(.el-dropdown-menu__item.is-current) {
  color: var(--el-color-primary);
  font-weight: 600;
}
</style>
