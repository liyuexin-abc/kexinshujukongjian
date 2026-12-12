package org.dromara.trustspace.project.service.impl;

import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import lombok.RequiredArgsConstructor;
import org.dromara.common.core.utils.StringUtils;
import org.dromara.common.satoken.utils.LoginHelper;
import org.dromara.trustspace.common.constant.TsConstants;
import org.dromara.trustspace.common.service.BizNoService;
import org.dromara.trustspace.common.service.TodoService;
import org.dromara.trustspace.opportunity.domain.TsOpportunity;
import org.dromara.trustspace.project.domain.TsProject;
import org.dromara.trustspace.project.domain.TsProjectMember;
import org.dromara.trustspace.project.mapper.TsProjectMapper;
import org.dromara.trustspace.project.mapper.TsProjectMemberMapper;
import org.dromara.trustspace.project.service.ITsProjectService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Calendar;
import java.util.Date;

/**
 * 项目服务实现（第 1 轮：赢单自动建项目）
 * <p>
 * 版本：v2.0.0-m0  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Service
@RequiredArgsConstructor
public class TsProjectServiceImpl implements ITsProjectService {

    /** 项目状态：待交付 */
    public static final String STATUS_PENDING = "PENDING";
    private static final int DEFAULT_PLAN_DAYS = 90;
    private static final String ROUTE_PROJECT = "/eco-admin/crm/project";

    private final TsProjectMapper projectMapper;
    private final TsProjectMemberMapper memberMapper;
    private final BizNoService bizNoService;
    private final TodoService todoService;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public TsProject createFromOpportunity(TsOpportunity opp, Date planStartDate, Date planEndDate, String deliveryContent) {
        TsProject exists = getByOpportunityId(opp.getOpportunityId());
        if (exists != null) {
            return exists;
        }
        Date start = planStartDate != null ? planStartDate : (opp.getSignDate() != null ? opp.getSignDate() : new Date());
        Date end = planEndDate != null ? planEndDate : plusDays(start, DEFAULT_PLAN_DAYS);
        TsProject p = new TsProject();
        p.setProjectNo(bizNoService.nextDaily(TsConstants.SeqKey.PROJECT));
        p.setProjectName(StringUtils.substring(opp.getOpportunityName(), 0, 60));
        p.setOpportunityId(opp.getOpportunityId());
        p.setOrderId(opp.getOrderId());
        p.setOrderNo(opp.getOrderNo());
        p.setCustomerName(opp.getCustomerName());
        p.setSignAmount(opp.getSignAmount());
        p.setOwnerUserId(opp.getOwnerUserId());
        p.setOwnerName(opp.getOwnerName());
        p.setOwnerDeptId(opp.getOwnerDeptId());
        p.setPlanStartDate(start);
        p.setPlanEndDate(end);
        p.setDeliveryContent(StringUtils.isNotBlank(deliveryContent) ? deliveryContent
            : "按订单「" + opp.getOrderNo() + "」约定交付：" + opp.getOpportunityName());
        p.setProjectStatus(STATUS_PENDING);
        p.setProgress(0);
        p.setRiskFlag(TsConstants.NO);
        p.setMilestoneTotal(0);
        p.setMilestoneDone(0);
        projectMapper.insert(p);

        TsProjectMember m = new TsProjectMember();
        m.setProjectId(p.getProjectId());
        m.setUserId(opp.getOwnerUserId());
        m.setUserName(opp.getOwnerName());
        m.setRoleName("项目经理");
        memberMapper.insert(m);

        todoService.createForUser(TsConstants.EndType.ECO, null, "PROJECT_START",
            "项目「" + p.getProjectName() + "」已自动生成，请制定交付计划", TsConstants.TodoBiz.PROJECT, p.getProjectId(), p.getProjectNo(),
            ROUTE_PROJECT, "ts:project:plan", opp.getOwnerUserId(), LoginHelper.getUserId());
        return p;
    }

    @Override
    public TsProject getByOpportunityId(Long opportunityId) {
        return projectMapper.selectOne(Wrappers.<TsProject>lambdaQuery()
            .eq(TsProject::getOpportunityId, opportunityId).last("limit 1"));
    }

    private static Date plusDays(Date d, int days) {
        Calendar c = Calendar.getInstance();
        c.setTime(d);
        c.add(Calendar.DAY_OF_MONTH, days);
        return c.getTime();
    }
}
