/**
 * 标题：      api/trustspace/insight/types.ts
 * 功能：      需求洞察契约（与后端 insight/domain/vo、bo 一致）
 * 当前版本：   2.0
 * 创建信息：   AI研发(W7) 2026-12-12
 */
export type InsightPeriod = 'TODAY' | '7D' | '30D' | '90D' | 'YEAR' | 'CUSTOM';

export interface TsInsightQuery {
  period?: InsightPeriod;
  start?: string;
  end?: string;
  industryCode?: string;
  demandType?: string;
  spaceId?: number | string;
  productId?: number | string;
  top?: number;
}

export interface TsInsightItemVo {
  code: string;
  name: string;
  count: number;
  amount?: number | null;
  prevCount?: number | null;
  ratio?: number | null;
  share?: number | null;
  rank?: number;
  extra?: string | null;
}

export interface TsInsightSeries {
  name: string;
  key: string;
  data: number[];
}

export interface TsInsightTrendVo {
  period: string;
  periodStart: string;
  periodEnd: string;
  granularity: 'DAY' | 'WEEK' | 'MONTH' | 'TOTAL';
  x: string[];
  series: TsInsightSeries[];
}

export interface TsInsightSummaryVo {
  period: string;
  periodStart: string;
  periodEnd: string;
  totalDemands: number;
  prevDemands: number;
  ratio?: number | null;
  totalExpectedValue: number;
  unclaimed: number;
  following: number;
  hotIndustryCode?: string | null;
  hotIndustryName?: string | null;
  hotTypeCode?: string | null;
  hotTypeName?: string | null;
  gapIndustryName?: string | null;
  gapValue?: number | null;
  conclusions: string[];
  suggestions: string[];
}

export type GapLevel = 'SHORT' | 'BALANCED' | 'SURPLUS';

export interface TsInsightGapVo {
  industryCode: string;
  industryName: string;
  color: string;
  demandCount: number;
  shelfProductCount: number;
  shelfResourceCount: number;
  gap: number;
  level: GapLevel;
}
