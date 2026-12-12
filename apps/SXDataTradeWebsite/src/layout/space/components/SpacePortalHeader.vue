<!--
  标题：         SpacePortalHeader.vue
  功能：         子空间门户头部：顶沿渐变条 + 空间 Logo/标题 + 栏目导航 + 右侧「工作台 / 登录」
  说明：         栏目来自门户公开配置 GET /trustspace/portal/{slug}/config 的 columns（P04 维护开关与排序），为空时回退默认 6 栏目；
                 已登录用户显示「工作台」直达行业空间端，未登录显示「登录」。
  当前版本：     2.0
  创建信息：     AI研发 2026-12-11
-->
<template>
  <header class="sp-header">
    <div class="sp-header__gradient" />
    <div class="sp-header__inner">
      <router-link :to="`/space/${slug}/home`" class="sp-header__brand">
        <img v-if="logoUrl" :src="logoUrl" class="sp-header__logo" alt="logo" />
        <span v-else class="sp-header__logo sp-header__logo--text">{{ (industry?.short || '数')[0] }}</span>
        <span class="sp-header__title">{{ title }}</span>
        <span class="sp-header__sub">太原可信数据空间</span>
      </router-link>
      <nav class="sp-header__nav">
        <router-link
          v-for="c in columns"
          :key="c.code"
          :to="`/space/${slug}/${c.code}`"
          class="sp-header__nav-item"
          :class="{ 'is-active': isActive(c.code) }"
        >
          {{ c.name }}
        </router-link>
      </nav>
      <div class="sp-header__right">
        <el-button v-if="hasToken" class="sp-header__btn" @click="goWorkbench">工作台</el-button>
        <el-button v-else class="sp-header__btn" @click="goLogin">登录</el-button>
        <router-link to="/portal/home" class="sp-header__link">返回总门户</router-link>
      </div>
    </div>
  </header>
</template>

<script setup lang="ts">
import { getToken } from '@/utils/auth';
import { useSpaceTheme } from '@/hooks/trustspace';
import { useSpaceStore } from '@/store/modules/space';

const route = useRoute();
const router = useRouter();
const { space, industry } = useSpaceTheme();
const spaceStore = useSpaceStore();

const slug = computed(() => String(route.params.spaceCode || ''));
const title = computed(() => space.value?.spaceName || (industry.value ? `${industry.value.name}可信数据空间` : '可信数据空间'));
const logoUrl = computed<string | undefined>(() => space.value?.logoUrl || undefined);
const hasToken = computed(() => !!getToken());

const DEFAULT_COLUMNS = [
  { code: 'home', name: '首页' },
  { code: 'trade', name: '交易大厅' },
  { code: 'demand', name: '需求大厅' },
  { code: 'merchant', name: '数商大厅' },
  { code: 'about', name: '空间介绍' },
  { code: 'join', name: '入驻申请' }
];
/** 栏目优先取门户配置（P04 维护，含开关与排序），为空时回退默认 6 栏目；只保留有对应路由的 code */
const KNOWN = new Set(DEFAULT_COLUMNS.map((c) => c.code));
const columns = computed(() => {
  const cfg = spaceStore.portalColumns.filter((c) => KNOWN.has(c.code));
  if (!cfg.length) return DEFAULT_COLUMNS;
  return [...cfg].sort((a, b) => (a.sort ?? 0) - (b.sort ?? 0)).map((c) => ({ code: c.code, name: c.name || DEFAULT_COLUMNS.find((d) => d.code === c.code)!.name }));
});

const isActive = (code: string) => route.path === `/space/${slug.value}/${code}` || route.path.startsWith(`/space/${slug.value}/${code}/`);
const goWorkbench = () => router.push('/space-admin/workbench');
const goLogin = () => router.push({ path: '/login', query: { redirect: route.fullPath } });
</script>

<style lang="scss" scoped>
.sp-header {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  height: 78px;
  background: #fff;
  box-shadow: 0 2px 12px rgba(15, 23, 42, 0.06);
  z-index: 100;

  &__gradient {
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: 6px;
    background: var(--sp-gradient);
  }

  &__inner {
    max-width: 1400px;
    height: 100%;
    margin: 0 auto;
    padding: 6px 24px 0;
    display: flex;
    align-items: center;
    gap: 32px;
  }

  &__brand {
    display: flex;
    align-items: baseline;
    gap: 10px;
    text-decoration: none;
    flex-shrink: 0;
  }

  &__logo {
    width: 36px;
    height: 36px;
    border-radius: 8px;
    align-self: center;
    object-fit: cover;

    &--text {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      background: var(--sp-hero-gradient);
      color: #fff;
      font-weight: 600;
      font-size: 18px;
    }
  }

  &__title {
    font-size: 20px;
    font-weight: 600;
    color: var(--sp-primary-darker);
    white-space: nowrap;
  }

  &__sub {
    font-size: 12px;
    color: #909399;
    white-space: nowrap;
  }

  &__nav {
    display: flex;
    align-items: center;
    gap: 36px;
    margin-left: 16px;
    height: 100%;
  }

  &__nav-item {
    position: relative;
    font-size: 16px;
    color: #303133;
    text-decoration: none;
    line-height: 72px;
    white-space: nowrap;
    transition: color 0.2s;

    &:hover {
      color: var(--sp-primary);
    }

    &.is-active {
      color: var(--sp-primary);
      font-weight: 600;

      &::after {
        content: '';
        position: absolute;
        left: 0;
        right: 0;
        bottom: 14px;
        height: 3px;
        border-radius: 2px;
        background: var(--sp-primary);
      }
    }
  }

  &__right {
    margin-left: auto;
    display: flex;
    align-items: center;
    gap: 16px;
    flex-shrink: 0;
  }

  &__btn.el-button {
    background: var(--sp-primary);
    border-color: var(--sp-primary);
    color: #fff;
    border-radius: 18px;
    padding: 0 20px;
    height: 34px;

    &:hover {
      background: var(--sp-primary-dark);
      border-color: var(--sp-primary-dark);
    }
  }

  &__link {
    font-size: 13px;
    color: #909399;
    text-decoration: none;

    &:hover {
      color: var(--sp-primary);
    }
  }

  /* 移动端 ≤768px：品牌缩短、栏目导航横向滚动（不换行、不溢出页面）、隐藏次要链接 —— 仅样式调整（W2） */
  @media (max-width: 768px) {
    &__inner {
      padding: 6px 12px 0;
      gap: 12px;
      min-width: 0;
    }

    &__brand {
      gap: 6px;
      min-width: 0;
    }

    &__logo {
      width: 28px;
      height: 28px;
      font-size: 14px;
    }

    &__title {
      font-size: 15px;
      max-width: 120px;
      overflow: hidden;
      text-overflow: ellipsis;
    }

    &__sub {
      display: none;
    }

    &__nav {
      flex: 1 1 auto;
      min-width: 0;
      margin-left: 0;
      gap: 18px;
      overflow-x: auto;
      overflow-y: hidden;
      -webkit-overflow-scrolling: touch;
      scrollbar-width: none;

      &::-webkit-scrollbar {
        display: none;
      }
    }

    &__nav-item {
      font-size: 14px;
      flex-shrink: 0;
    }

    &__right {
      gap: 8px;
    }

    &__btn.el-button {
      padding: 0 12px;
      height: 30px;
      font-size: 13px;
    }

    &__link {
      display: none;
    }
  }
}
</style>
