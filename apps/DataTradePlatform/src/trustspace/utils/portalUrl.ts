/**
 * 标题：      src/trustspace/utils/portalUrl.ts
 * 功能：      子空间门户（DataTradePortal，WE）地址拼接：Platform 内「访问门户 / 预览门户 / 伙伴门户」统一经此生成跨应用链接。
 * 说明：      R12 一期融合后门户不在 Platform 内（/space/** 在 Platform 为 404），改读 VITE_APP_PORTAL_URL（.env.* 配置，默认 http://localhost:5176）；
 *             env.d.ts 为一期文件不可改，故以 Record 方式读取。portalPath 形如 /space/fin/home 或 space/fin/trade?preview=1。
 * 当前版本：   1.0
 * 创建信息：   AI研发（WC） 2026-12-15
 * 修改记录：   -
 */

/** 门户应用根地址（无尾斜杠） */
export const portalBase = (): string => {
  const env = import.meta.env as unknown as Record<string, string | undefined>;
  return (env.VITE_APP_PORTAL_URL || 'http://localhost:5176').replace(/\/+$/, '');
};

/** 拼接门户完整地址 */
export const portalUrl = (portalPath: string): string => `${portalBase()}/${String(portalPath || '').replace(/^\/+/, '')}`;

/** 新窗口打开门户页 */
export const openPortal = (portalPath: string): void => {
  window.open(portalUrl(portalPath), '_blank', 'noopener');
};
