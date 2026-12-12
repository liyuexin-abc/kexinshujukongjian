<!--
  标题：      ecoAdmin/crm/opportunity/orderPicker.vue
  功能：      一期订单选择器（关联订单 / 赢单共用）：按订单号 / 买方 / 产品名远程搜索（/trustspace/opportunity/orders/search，经 Phase1OrderGateway），
              选中后 v-model 为订单号并 emit picked(订单对象) 供带出金额。
  当前版本：   2.0
  创建信息：   AI研发 2026-12-12
-->
<template>
  <div class="order-picker">
    <el-select :model-value="modelValue" filterable remote clearable :remote-method="search" :loading="loading" placeholder="输入订单号 / 买方 / 产品名搜索一期订单" style="width: 100%"
      @update:model-value="onChange" @visible-change="(v: boolean) => v && !options.length && search('')">
      <el-option v-for="o in options" :key="o.orderNo" :label="`${o.orderNo} · ${o.buyerName || ''} · ${fmtAmount(o.amount)} 元`" :value="o.orderNo">
        <div class="flex items-center justify-between gap-4">
          <span><b>{{ o.orderNo }}</b> <span class="text-gray-500 text-xs ml-1">{{ o.buyerName }}</span></span>
          <span class="text-xs text-gray-400">{{ o.productName }} · {{ fmtAmount(o.amount) }} 元 · {{ o.orderStatus }}</span>
        </div>
      </el-option>
    </el-select>
    <div v-if="picked" class="text-xs text-gray-500 mt-1">产品：{{ picked.productName || '—' }}　买方：{{ picked.buyerName || '—' }}　金额：{{ fmtAmount(picked.amount) }} 元　下单：{{ fmtTime(picked.orderTime) }}</div>
  </div>
</template>

<script setup lang="ts" name="CrmOrderPicker">
import { searchP1Orders } from '@/api/trustspace/opportunity';
import type { P1OrderVo } from '@/api/trustspace/opportunity/types';
import { fmtAmount, fmtTime } from '@/utils/trustspace/format';

const props = defineProps<{ modelValue: string }>();
const emit = defineEmits<{ (e: 'update:modelValue', v: string): void; (e: 'picked', o: P1OrderVo): void }>();

const options = ref<P1OrderVo[]>([]);
const loading = ref(false);
const picked = computed(() => options.value.find((o) => o.orderNo === props.modelValue));
const search = async (kw: string) => {
  loading.value = true;
  try {
    options.value = (await searchP1Orders(kw || undefined)).data || [];
  } finally {
    loading.value = false;
  }
};
const onChange = (v: string) => {
  emit('update:modelValue', v || '');
  const o = options.value.find((x) => x.orderNo === v);
  if (o) emit('picked', o);
};
onMounted(() => {
  if (props.modelValue) search(props.modelValue);
});
</script>
