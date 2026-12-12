package org.dromara.trustspace.project.domain.vo;

import io.github.linpeilie.annotations.AutoMapper;
import lombok.Data;
import org.dromara.trustspace.project.domain.TsProject;

import java.io.Serial;
import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

/**
 * 项目视图对象（列表 / 详情共用；详情含成员 / 里程碑 / 周报 / 交付物 / 纪要 / 验收记录）
 * <p>
 * 版本：v2.0.0-m0  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
@AutoMapper(target = TsProject.class)
public class TsProjectVo implements Serializable {
    @Serial
    private static final long serialVersionUID = 1L;

    private Long projectId;
    private String projectNo;
    private String projectName;
    private Long opportunityId;
    private Long orderId;
    private String orderNo;
    private String customerName;
    private BigDecimal signAmount;
    private Long ownerUserId;
    private String ownerName;
    private Long ownerDeptId;
    private Date planStartDate;
    private Date planEndDate;
    private Date actualEndDate;
    private String deliveryContent;
    private String projectStatus;
    private Integer progress;
    private String riskFlag;
    private String riskDesc;
    private Integer milestoneTotal;
    private Integer milestoneDone;
    private String acceptanceStatus;
    private String closeDesc;
    private Date closeTime;
    private Long createBy;
    private String createByName;
    private Date createTime;
    private Date updateTime;

    private String ownerDeptName;
    private String opportunityNo;
    /** 距计划结束剩余天数（负数 = 已超期） */
    private Integer remainDays;
    /** 已超计划结束且未 CLOSED/TERMINATED */
    private Boolean overdue;
    /** 当前登录人可写（负责人 / 成员 / 本部门负责人 / 管理员 且 非只读态） */
    private Boolean canEdit;
    /** 当前登录人可确认验收 / 结项（ts_dept_leader 或 ADMIN_LIKE 且存在待确认记录） */
    private Boolean canConfirm;
    /** 本周年周 yyyyWww（前端周报表单默认值） */
    private String currentYearWeek;
    private List<TsProjectMemberVo> members;
    private List<TsProjectMilestoneVo> milestones;
    private List<TsProjectWeeklyVo> weeklies;
    private List<TsProjectDeliverableVo> deliverables;
    private List<TsProjectMinutesVo> minutes;
    private List<TsProjectAcceptanceVo> acceptances;
}
