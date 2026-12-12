<!--
  标题：      spacePortal/components/ConsultDialog.vue
  功能：      门户「发起咨询」弹窗（产品订购咨询 / 需求响应 / 资源 / 数商）；未登录需留资姓名 + 手机号
  说明：      POST /trustspace/portal/{slug}/consult；校验与后端 TsPortalConsultBo 一致（内容 5–1000 字，手机号 1[3-9]xxxxxxxxx）。
  当前版本：   2.0
  创建信息：   AI研发（W2） 2026-12-11
-->
<template>
  <el-dialog v-model="visible" :title="title" width="560px" destroy-on-close append-to-body @closed="reset">
    <div class="consult__obj">咨询对象：<b>{{ objName }}</b></div>
    <el-form ref="formRef" :model="form" :rules="rules" label-width="90px">
      <template v-if="!loggedIn">
        <el-form-item label="您的姓名" prop="consultName"><el-input v-model="form.consultName" maxlength="60" placeholder="请输入姓名 / 单位联系人" /></el-form-item>
        <el-form-item label="手机号" prop="consultPhone"><el-input v-model="form.consultPhone" maxlength="11" placeholder="用于运营人员回访" /></el-form-item>
      </template>
      <el-form-item label="咨询内容" prop="content">
        <el-input v-model="form.content" type="textarea" :rows="5" maxlength="1000" show-word-limit :placeholder="placeholder" />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="visible = false">取消</el-button>
      <el-button type="primary" :loading="submitting" @click="submit">提交咨询</el-button>
    </template>
  </el-dialog>
</template>

<script setup lang="ts">
import type { FormInstance, FormRules } from 'element-plus';
import { ElMessage } from 'element-plus';
import { getToken } from '@/utils/auth';
import { submitPortalConsult } from '@/api/trustspace/portal';
import type { PortalConsultBo } from '@/api/trustspace/portal/types';

const props = defineProps<{ slug: string; objType: PortalConsultBo['objType']; objId: number | string; objName: string; title?: string; placeholder?: string }>();
const emit = defineEmits<{ (e: 'success', id: number): void }>();

const visible = ref(false);
const submitting = ref(false);
const formRef = ref<FormInstance>();
const loggedIn = computed(() => !!getToken());
const form = reactive({ consultName: '', consultPhone: '', content: '' });
const rules: FormRules = {
  consultName: [{ required: true, message: '请输入姓名', trigger: 'blur' }],
  consultPhone: [
    { required: true, message: '请输入手机号', trigger: 'blur' },
    { pattern: /^1[3-9]\d{9}$/, message: '手机号格式不正确', trigger: 'blur' }
  ],
  content: [
    { required: true, message: '请输入咨询内容', trigger: 'blur' },
    { min: 5, max: 1000, message: '咨询内容 5–1000 字', trigger: 'blur' }
  ]
};
const title = computed(() => props.title || '发起咨询');
const placeholder = computed(() => props.placeholder || '请描述您的需求、预期用途、数据范围等，运营人员将尽快与您联系');

const open = () => {
  visible.value = true;
};
const reset = () => {
  form.consultName = '';
  form.consultPhone = '';
  form.content = '';
};
const submit = async () => {
  await formRef.value?.validate();
  submitting.value = true;
  try {
    const body: PortalConsultBo = { objType: props.objType, objId: props.objId, content: form.content.trim() };
    if (!loggedIn.value) {
      body.consultName = form.consultName.trim();
      body.consultPhone = form.consultPhone.trim();
    }
    const res = await submitPortalConsult(props.slug, body);
    ElMessage.success(res.msg || '咨询已提交');
    visible.value = false;
    emit('success', Number(res.data));
  } finally {
    submitting.value = false;
  }
};
defineExpose({ open });
</script>

<style lang="scss" scoped>
.consult__obj { margin-bottom: 14px; padding: 10px 12px; border-radius: 6px; background: var(--sp-primary-lighter); color: #606266; font-size: 13px; b { color: var(--sp-primary-dark); } }
</style>
