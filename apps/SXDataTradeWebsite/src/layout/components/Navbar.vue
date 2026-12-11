<!--
  标题：         Navbar.vue
  功能：         管理端顶部导航栏（行业空间端 / 生态管理端共用）
  说明：         左侧品牌 Logo；右侧：站内消息、「官网」按钮（回门户）、「工作台」按钮（在两端间切换）、用户菜单。
                 视觉规格沿用一期 DataTradePlatform（高 50px、白底、灰底圆角切换按钮、首字头像）。
  当前版本：     2.0
  创建信息：     移植自一期 DataTradePlatform/Navbar.vue，去除 4A 登出 / 工作台 SSO / 身份认证相关逻辑
  修改记录：
    - 2026-12-11：二期初始化（AI研发）
-->
<template>
  <div class="navbar" :class="'nav' + navType">
    <div v-if="navType == NavTypeEnum.LEFT && showLogo" class="navbar-brand">
      <img :src="logoTitle" class="sidebarLogoTitle" alt="logo" />
    </div>

    <top-nav v-if="navType == NavTypeEnum.MIX" id="topmenu-container" class="topmenu-container" />

    <div class="right-menu flex align-center">
      <!-- 站内消息 -->
      <el-tooltip content="消息中心" effect="dark" placement="bottom">
        <el-badge :value="unreadCount > 0 ? unreadCount : ''" :max="99" class="message-badge">
          <div class="right-menu-item hover-effect" @click="goMessageCenter"><svg-icon icon-class="message" /></div>
        </el-badge>
      </el-tooltip>

      <el-button class="portal-switch-btn" @click="handleBackToPortal"> 官网 </el-button>

      <el-dropdown v-if="switchableEnds.length > 0" trigger="click" @command="handleSwitchEnd">
        <el-button class="portal-switch-btn portal-switch-btn--with-icon">
          工作台
          <el-icon class="portal-switch-btn__icon"><arrow-down /></el-icon>
        </el-button>
        <template #dropdown>
          <el-dropdown-menu>
            <el-dropdown-item v-for="end in switchableEnds" :key="end.code" :command="end.workbenchPath" :disabled="end.code === currentEnd?.code">
              {{ end.title }}<span v-if="end.code === currentEnd?.code" class="current-tag">（当前）</span>
            </el-dropdown-item>
          </el-dropdown-menu>
        </template>
      </el-dropdown>

      <div class="avatar-container">
        <el-dropdown trigger="click" @command="handleCommand">
          <div class="avatar-wrapper">
            <div class="user-avatar">{{ avatarText }}</div>
            <span class="user-name">{{ displayName }}</span>
            <el-icon class="dropdown-icon"><arrow-down /></el-icon>
          </div>
          <template #dropdown>
            <el-dropdown-menu>
              <router-link to="/user/profile">
                <el-dropdown-item>个人中心</el-dropdown-item>
              </router-link>
              <el-dropdown-item v-if="settingsStore.showSettings" command="setLayout">
                <span>布局设置</span>
              </el-dropdown-item>
              <el-dropdown-item divided command="logout">
                <span>退出登录</span>
              </el-dropdown-item>
            </el-dropdown-menu>
          </template>
        </el-dropdown>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { useUserStore } from '@/store/modules/user';
import { useSettingsStore } from '@/store/modules/settings';
import { ElMessageBoxOptions } from 'element-plus/es/components/message-box/src/message-box.type';
import { NavTypeEnum } from '@/enums/NavTypeEnum';
import logoTitle from '@/assets/logo/logoTitle.png';
import { accessibleAdminEnds, resolveAdminEnd } from '@/utils/trustspace/adminEnd';
import { useTsMessageStore } from '@/store/modules/tsMessage';

const route = useRoute();
const router = useRouter();
const userStore = useUserStore();
const settingsStore = useSettingsStore();
const messageStore = useTsMessageStore();

const { proxy } = getCurrentInstance() as ComponentInternalInstance;

const navType = computed(() => settingsStore.navType);
const showLogo = computed(() => settingsStore.sidebarLogo);
const displayName = computed(() => userStore.nickname || '');
const avatarText = computed(() => {
  const name = displayName.value;
  return name ? name.charAt(0) : '';
});
const unreadCount = computed(() => messageStore.unreadCount);

const currentEnd = computed(() => resolveAdminEnd(route.path));
const switchableEnds = computed(() => accessibleAdminEnds(userStore.permissions));

onMounted(() => {
  messageStore.refreshUnread();
});

/** 回门户官网（首页） */
const handleBackToPortal = () => {
  router.push('/portal/home');
};

/** 在行业空间端 / 生态管理端之间切换 */
const handleSwitchEnd = (path: string) => {
  if (path && path !== route.path) {
    router.push(path);
  }
};

const goMessageCenter = () => {
  const end = currentEnd.value;
  router.push(end?.code === 'ECO' ? '/eco-admin/workbench?tab=message' : '/space-admin/eco/message');
};

const logout = async () => {
  await ElMessageBox.confirm('确定注销并退出系统吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  } as ElMessageBoxOptions);
  await userStore.logout();
  proxy?.$tab.closeAllPage();
  window.location.href = import.meta.env.VITE_APP_CONTEXT_PATH + 'portal/home';
};

const emits = defineEmits(['setLayout']);
const setLayout = () => {
  emits('setLayout');
};
const commandMap: { [key: string]: any } = {
  setLayout,
  logout
};
const handleCommand = (command: string) => {
  if (commandMap[command]) {
    commandMap[command]();
  }
};
</script>

<style lang="scss" scoped>
.flex {
  display: flex;
}

.align-center {
  align-items: center;
}

.navbar {
  height: 50px;
  overflow: hidden;
  position: relative;
  background: var(--el-bg-color);
  border-bottom: none;
  box-shadow: none;
  display: flex;
  align-items: center;
  padding: 0 16px;
  box-sizing: border-box;

  .navbar-brand {
    display: flex;
    align-items: center;
    gap: 10px;
    flex-shrink: 0;
    margin-right: 12px;
    cursor: default;
    user-select: none;

    .sidebarLogoTitle {
      height: 28px;
      width: auto;
      display: block;
    }
  }

  .topmenu-container {
    position: absolute;
    left: 50px;
  }

  .right-menu {
    height: 100%;
    display: flex;
    align-items: center;
    margin-left: auto;

    &:focus {
      outline: none;
    }

    .message-badge {
      margin-right: 16px;
      :deep(.el-badge__content.is-fixed) {
        top: 6px;
        right: 12px;
      }
    }

    .right-menu-item {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      padding: 0 8px;
      height: 32px;
      font-size: 18px;
      color: var(--el-text-color-regular);
      border-radius: var(--app-radius-md);

      &.hover-effect {
        cursor: pointer;
        transition:
          background 0.2s ease,
          color 0.2s ease;

        &:hover {
          background: var(--el-fill-color-light);
          color: var(--el-color-primary);
        }
      }
    }

    .portal-switch-btn.el-button {
      --el-button-size: 26px;
      box-sizing: border-box;
      display: inline-flex;
      align-items: center;
      justify-content: center;
      height: 26px;
      min-height: 26px;
      max-height: 26px;
      line-height: 26px;
      padding: 0 16px;
      align-self: center;
      border: 1px solid transparent;
      border-radius: 8px;
      background: #f5f5f5;
      font-size: 14px;
      font-weight: 400;
      color: #999999;
      cursor: pointer;
      white-space: nowrap;
      margin-left: 0;
      margin-right: 16px;
      box-shadow: none;
      transition:
        background-color 0.2s ease,
        color 0.2s ease;

      &:hover,
      &:focus,
      &:focus-visible,
      &:active {
        background: #ebebeb;
        color: #666666;
        border-color: transparent;
        box-shadow: none;
        outline: none;
      }

      :deep(span) {
        line-height: 1;
      }

      &--with-icon {
        gap: 4px;
        padding-right: 12px;
      }

      &__icon {
        margin-left: 2px;
        font-size: 12px;
        color: inherit;
      }
    }

    .avatar-container {
      margin-right: 8px;

      .avatar-wrapper {
        display: flex;
        align-items: center;
        gap: 8px;
        cursor: pointer;
        padding: 4px 8px;
        border-radius: var(--app-radius-md);
        transition: background 0.2s ease;

        &:hover {
          background: var(--el-fill-color-light);
        }

        .user-avatar {
          width: 28px;
          height: 28px;
          border-radius: 50%;
          background: var(--el-color-primary);
          color: #fff;
          font-size: 14px;
          display: inline-flex;
          align-items: center;
          justify-content: center;
          flex-shrink: 0;
        }

        .user-name {
          font-size: 14px;
          color: #262626;
          max-width: 120px;
          overflow: hidden;
          text-overflow: ellipsis;
          white-space: nowrap;
        }

        .dropdown-icon {
          font-size: 12px;
          color: #999;
        }
      }
    }
  }
}

.current-tag {
  color: var(--el-text-color-secondary);
  font-size: 12px;
}
</style>
