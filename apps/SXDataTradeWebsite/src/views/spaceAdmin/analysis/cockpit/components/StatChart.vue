<!--
  标题：      analysis/cockpit/components/StatChart.vue
  功能：      经营分析通用 ECharts 容器：接收 option 渲染，自适应 resize，卸载时 dispose；支持点击事件（下钻）
  说明：      所有 P21/P22/P23 图表统一经本组件渲染，避免各页重复 init/dispose；空数据时显示 empty-tip。
  当前版本：   2.0
  创建信息：   AI研发（W6） 2026-12-12
-->
<template>
  <div class="stat-chart" :style="{ height }">
    <div v-if="empty" class="empty-tip">{{ emptyText }}</div>
    <div v-show="!empty" ref="el" class="stat-chart__canvas" />
  </div>
</template>

<script setup lang="ts">
import * as echarts from 'echarts';

const props = withDefaults(defineProps<{ option?: echarts.EChartsOption | null; height?: string; empty?: boolean; emptyText?: string }>(), {
  option: null,
  height: '300px',
  empty: false,
  emptyText: '暂无数据'
});
const emit = defineEmits<{ (e: 'click', params: echarts.ECElementEvent): void }>();

const el = ref<HTMLDivElement>();
let chart: echarts.ECharts | null = null;

const render = () => {
  if (!el.value || props.empty || !props.option) return;
  if (!chart) {
    chart = echarts.init(el.value);
    chart.on('click', (p) => emit('click', p as echarts.ECElementEvent));
  }
  chart.setOption(props.option, true);
  nextTick(() => chart?.resize());
};
const onResize = () => chart?.resize();

watch(() => [props.option, props.empty], () => nextTick(render), { deep: true });
onMounted(() => {
  render();
  window.addEventListener('resize', onResize);
});
onBeforeUnmount(() => {
  window.removeEventListener('resize', onResize);
  chart?.dispose();
  chart = null;
});
</script>

<style lang="scss" scoped>
.stat-chart {
  width: 100%;
  position: relative;
  &__canvas { width: 100%; height: 100%; }
}
</style>
