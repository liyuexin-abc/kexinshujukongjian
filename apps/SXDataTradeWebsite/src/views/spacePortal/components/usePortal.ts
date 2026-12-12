/**
 * 标题：      spacePortal/components/usePortal.ts
 * 功能：      门户页面公共组合式函数：当前 slug / 空间 / 路径拼接 / 匿名接口加载态与 404 友好错误 / 预览模式
 * 说明：      所有门户页只经由 /trustspace/portal/{slug}/** 取数（匿名，silent），不得触发管理端请求。
 *             ?preview=1 且已登录时按 store.enterPortal(slug, true) 读取未发布 / 停用空间配置（主题、栏目、标题随之刷新）。
 * 当前版本：   2.0
 * 创建信息：   AI研发（W2） 2026-12-11
 * 修改记录：   2026-12-12 AI研发（W2）增加预览模式
 */
import { useSpaceTheme } from '@/hooks/trustspace';
import { useSpaceStore } from '@/store/modules/space';
import { getToken } from '@/utils/auth';

export interface PortalError {
  code: number;
  msg: string;
}

export const usePortal = () => {
  const route = useRoute();
  const router = useRouter();
  const { space, industry, primary } = useSpaceTheme();
  const slug = computed(() => String(route.params.spaceCode || '').toLowerCase());
  const to = (sub: string) => `/space/${slug.value}/${sub.replace(/^\//, '')}`;
  const go = (sub: string) => router.push(to(sub));
  const loading = ref(false);
  const error = ref<PortalError | null>(null);
  /** 预览模式：?preview=1 且已登录（匿名忽略该参数） */
  const preview = computed(() => String(route.query.preview || '') === '1' && !!getToken());
  const spaceStore = useSpaceStore();
  watch(
    [slug, preview],
    ([s, p]) => {
      if (s && p) spaceStore.enterPortal(s, true);
    },
    { immediate: true }
  );

  /** 统一包装匿名加载：request.ts 对非 200 直接 reject('error')，此处按空间状态兜底文案 */
  const load = async <T>(fn: () => Promise<T>): Promise<T | undefined> => {
    loading.value = true;
    error.value = null;
    try {
      return await fn();
    } catch (e: unknown) {
      const msg = typeof e === 'string' ? e : (e as Error)?.message || '';
      error.value = { code: 404, msg: msg && msg !== 'error' ? msg : '该空间不存在或已停用' };
      return undefined;
    } finally {
      loading.value = false;
    }
  };

  return { route, router, slug, space, industry, primary, preview, to, go, loading, error, load };
};
