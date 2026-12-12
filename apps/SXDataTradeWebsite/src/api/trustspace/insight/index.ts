/**
 * 标题：      api/trustspace/insight/index.ts
 * 功能：      需求洞察接口（P04）
 * 说明：      路由前缀 /trustspace/insight/**，与 TsInsightController 一致。
 * 当前版本：   2.0
 * 创建信息：   AI研发(W7) 2026-12-12
 */
import request from '@/utils/request';
import type { AxiosPromise } from 'axios';
import type { TsInsightGapVo, TsInsightItemVo, TsInsightQuery, TsInsightSummaryVo, TsInsightTrendVo, TsPerfBoardVo, TsPerfQuery, TsPerfRowVo } from './types';

const BASE = '/trustspace/insight';

export const getInsightHot = (params: TsInsightQuery): AxiosPromise<TsInsightItemVo[]> => request({ url: `${BASE}/hot`, method: 'get', params });
export const getInsightTrend = (params: TsInsightQuery): AxiosPromise<TsInsightTrendVo> => request({ url: `${BASE}/trend`, method: 'get', params });
export const getInsightTypeDist = (params: TsInsightQuery): AxiosPromise<TsInsightItemVo[]> => request({ url: `${BASE}/typeDist`, method: 'get', params });
export const getInsightSimilarTop = (params: TsInsightQuery): AxiosPromise<TsInsightItemVo[]> => request({ url: `${BASE}/similarTop`, method: 'get', params });
export const getInsightSummary = (params: TsInsightQuery): AxiosPromise<TsInsightSummaryVo> => request({ url: `${BASE}/summary`, method: 'get', params });
export const getInsightPrice = (params: TsInsightQuery): AxiosPromise<TsInsightTrendVo> => request({ url: `${BASE}/price`, method: 'get', params });
export const getInsightGap = (params: TsInsightQuery): AxiosPromise<TsInsightGapVo[]> => request({ url: `${BASE}/gap`, method: 'get', params });

// P12 / P13 业绩分析（TsPerfController）
const PERF = '/trustspace/perf';
export const getPerfTeam = (params: TsPerfQuery): AxiosPromise<TsPerfRowVo[]> => request({ url: `${PERF}/team`, method: 'get', params });
export const getPerfChannel = (params: TsPerfQuery): AxiosPromise<TsPerfRowVo[]> => request({ url: `${PERF}/channel`, method: 'get', params });
export const getPerfBoard = (params: TsPerfQuery): AxiosPromise<TsPerfBoardVo> => request({ url: `${PERF}/board`, method: 'get', params });
