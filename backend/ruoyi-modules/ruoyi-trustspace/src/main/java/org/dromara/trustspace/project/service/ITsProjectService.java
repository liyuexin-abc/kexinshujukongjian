package org.dromara.trustspace.project.service;

import org.dromara.trustspace.opportunity.domain.TsOpportunity;
import org.dromara.trustspace.project.domain.TsProject;

import java.util.Date;

/**
 * 项目服务（第 1 轮：仅赢单自动建项目；第 2 轮扩展列表 / 里程碑 / 周报 / 验收 / 结项）
 * <p>
 * 版本：v2.0.0-m0  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
public interface ITsProjectService {

    /**
     * 商机赢单后自动生成项目（PENDING 待交付）；同一商机已有项目时直接返回已有项目
     *
     * @param opp             已赢单商机（order_no / order_id / sign_amount / sign_date 已回填）
     * @param planStartDate   计划开始（空 = 签约日）
     * @param planEndDate     计划结束（空 = 开始 + 90 天）
     * @param deliveryContent 交付内容（空 = 由商机名称生成）
     */
    TsProject createFromOpportunity(TsOpportunity opp, Date planStartDate, Date planEndDate, String deliveryContent);

    TsProject getByOpportunityId(Long opportunityId);
}
