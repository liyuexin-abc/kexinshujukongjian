/**
 * 标题：      store/modules/space.ts
 * 功能：      子空间上下文 store（管理端「当前空间」+ 门户端「当前门户空间」）
 * 说明：      管理端：mySpaces 为当前用户可操作的空间列表，currentSpaceId 持久化到 localStorage，
 *             请求拦截器据此附加 X-Space-Id 请求头（TsConstants.SPACE_HEADER）。
 *             门户端：按 slug（fin/cul/...）加载公开门户配置，提供主题变量。
 * 当前版本：   2.0
 * 创建信息：   AI研发 2026-12-11
 */
import { defineStore } from 'pinia';
import { useStorage } from '@vueuse/core';
import { listMySpaces, listEffectiveSpaces } from '@/api/trustspace/space';
import type { TsSpaceVo } from '@/api/trustspace/space/types';
import { industryBySlug, industryOf, type IndustryMeta } from '@/enums/trustspace';

export const SPACE_HEADER = 'X-Space-Id';

export const useSpaceStore = defineStore('tsSpace', () => {
  // ------------------------------------------------------------ 管理端
  const mySpaces = ref<TsSpaceVo[]>([]);
  const loaded = ref(false);
  const currentSpaceId = useStorage<string>('ts-current-space-id', '');

  const currentSpace = computed(() => mySpaces.value.find((s) => String(s.spaceId) === String(currentSpaceId.value)));
  const currentIndustry = computed<IndustryMeta | undefined>(() => industryOf(currentSpace.value?.industryCode));

  const loadMySpaces = async (force = false) => {
    if (loaded.value && !force) return mySpaces.value;
    const res = await listMySpaces();
    mySpaces.value = res.data || [];
    loaded.value = true;
    if (!currentSpace.value && mySpaces.value.length) {
      currentSpaceId.value = String(mySpaces.value[0].spaceId);
    }
    return mySpaces.value;
  };

  const setCurrentSpace = (spaceId: number | string) => {
    currentSpaceId.value = String(spaceId);
  };

  const reset = () => {
    mySpaces.value = [];
    loaded.value = false;
    currentSpaceId.value = '';
  };

  // ------------------------------------------------------------ 门户端
  const portalSpaces = ref<TsSpaceVo[]>([]);
  const portalSlug = ref('');
  const portalSpace = computed(() => {
    const ind = industryBySlug(portalSlug.value);
    return portalSpaces.value.find((s) => s.spaceCode.toLowerCase() === portalSlug.value) || (ind && portalSpaces.value.find((s) => s.industryCode === ind.code));
  });
  const portalIndustry = computed<IndustryMeta | undefined>(() => industryBySlug(portalSlug.value) || industryOf(portalSpace.value?.industryCode));
  const portalThemeColor = computed(() => portalSpace.value?.themeColor || portalIndustry.value?.color || '#177FFF');

  const enterPortal = async (slug: string) => {
    portalSlug.value = (slug || '').toLowerCase();
    if (!portalSpaces.value.length) {
      try {
        const res = await listEffectiveSpaces();
        portalSpaces.value = res.data || [];
      } catch {
        portalSpaces.value = [];
      }
    }
    return portalSpace.value;
  };

  return {
    mySpaces,
    currentSpaceId,
    currentSpace,
    currentIndustry,
    loadMySpaces,
    setCurrentSpace,
    reset,
    portalSpaces,
    portalSlug,
    portalSpace,
    portalIndustry,
    portalThemeColor,
    enterPortal
  };
});
