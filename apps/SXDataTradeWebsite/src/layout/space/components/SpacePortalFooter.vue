<!--
  标题：         SpacePortalFooter.vue
  功能：         子空间门户底部：联系方式 / 快捷导航 / 帮助支持 / 版权
  说明：         文案与一期门户底部对齐（联系电话、邮箱、地址），快捷导航跟随当前空间 slug。
  当前版本：     2.0
  创建信息：     AI研发 2026-12-11
-->
<template>
  <footer class="sp-footer">
    <div class="sp-footer__inner">
      <div class="sp-footer__col sp-footer__col--contact">
        <div class="sp-footer__title">联系方式</div>
        <div class="sp-footer__phone">0351-8687082</div>
        <div class="sp-footer__text">工作日 8:30-18:00</div>
        <div class="sp-footer__text">电子邮箱：service@sxdataex.com</div>
        <div class="sp-footer__text">地址：山西省太原市杏花岭区三桥街道山西国际贸易中心B座26层</div>
      </div>
      <div class="sp-footer__col">
        <div class="sp-footer__title">快捷导航</div>
        <router-link v-for="c in links" :key="c.code" :to="`/space/${slug}/${c.code}`" class="sp-footer__link">{{ c.name }}</router-link>
      </div>
      <div class="sp-footer__col">
        <div class="sp-footer__title">核心优势</div>
        <span class="sp-footer__link">数据交易</span>
        <span class="sp-footer__link">合规服务</span>
        <span class="sp-footer__link">数据资产</span>
        <span class="sp-footer__link">AI 赋能</span>
      </div>
      <div class="sp-footer__col">
        <div class="sp-footer__title">帮助支持</div>
        <router-link to="/portal/notice" class="sp-footer__link">系统公告</router-link>
        <router-link :to="`/space/${slug}/join`" class="sp-footer__link">机构入驻</router-link>
        <router-link to="/portal/about" class="sp-footer__link">关于我们</router-link>
      </div>
    </div>
    <div class="sp-footer__copyright">山西（太原）可信数据空间 · {{ title }} ｜ 晋ICP备 XXXXXXXX 号</div>
  </footer>
</template>

<script setup lang="ts">
import { useSpaceTheme } from '@/hooks/trustspace';

const route = useRoute();
const { space, industry } = useSpaceTheme();
const slug = computed(() => String(route.params.spaceCode || ''));
const title = computed(() => space.value?.spaceName || (industry.value ? `${industry.value.name}可信数据空间` : ''));
const links = [
  { code: 'home', name: '首页' },
  { code: 'trade', name: '交易大厅' },
  { code: 'demand', name: '需求大厅' },
  { code: 'merchant', name: '数商大厅' }
];
</script>

<style lang="scss" scoped>
.sp-footer {
  background: #0b1f3a;
  color: rgba(255, 255, 255, 0.75);
  font-size: 13px;

  &__inner {
    max-width: 1400px;
    margin: 0 auto;
    padding: 40px 24px 28px;
    display: grid;
    grid-template-columns: 2fr 1fr 1fr 1fr;
    gap: 32px;
  }

  &__col {
    display: flex;
    flex-direction: column;
    gap: 10px;
  }

  &__title {
    color: #fff;
    font-size: 15px;
    font-weight: 600;
    margin-bottom: 6px;
  }

  &__phone {
    font-size: 22px;
    color: #fff;
    font-weight: 600;
  }

  &__text {
    line-height: 1.7;
  }

  &__link {
    color: rgba(255, 255, 255, 0.75);
    text-decoration: none;
    cursor: pointer;

    &:hover {
      color: #fff;
    }
  }

  &__copyright {
    border-top: 1px solid rgba(255, 255, 255, 0.1);
    text-align: center;
    padding: 14px 0;
    color: rgba(255, 255, 255, 0.5);
  }
}
</style>
