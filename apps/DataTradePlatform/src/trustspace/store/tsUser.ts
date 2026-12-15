/**
 * 标题：      tsUser.ts（DataTradePlatform · 二期用户补充信息 store）
 * 功能：      一期 useUserStore 不暴露 deptName / roleName（二期旧 store 曾扩展这两个字段）；本 store 懒加载 GET /system/user/getInfo 一次，
 *             补齐 deptName（页面「当前数据范围：本部门」文案）与 roleName，供二期页面只读使用。
 * 说明：      不改一期 store/modules/user.ts（禁止改原有文件）；接口异常时静默为空串。
 * 当前版本：   1.0
 * 创建信息：   AI研发（WD） 2026-12-15
 * 修改记录：   -
 */
import { defineStore } from 'pinia';
import { getInfo } from '@/api/login';

export const useTsUserStore = defineStore('tsUser', () => {
  const deptName = ref('');
  const roleName = ref('');
  const loaded = ref(false);

  /** 懒加载一次（可 force 刷新） */
  const ensure = async (force = false) => {
    if (loaded.value && !force) return;
    loaded.value = true;
    try {
      const res: any = await getInfo();
      const user = res?.data?.user || {};
      deptName.value = user.deptName || user.dept?.deptName || '';
      roleName.value = res?.data?.roles?.[0] ? user.roles?.[0]?.roleName || '' : '';
    } catch {
      deptName.value = '';
      roleName.value = '';
    }
  };

  return { deptName, roleName, ensure };
});
