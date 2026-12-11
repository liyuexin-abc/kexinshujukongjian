package org.dromara.trustspace.project.domain.vo;

import io.github.linpeilie.annotations.AutoMapper;
import lombok.Data;
import org.dromara.trustspace.project.domain.TsProject;

import java.io.Serial;
import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

/**
 * 项目视图对象（第 1 轮仅供商机赢单回显；第 2 轮项目管理扩展详情字段）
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
    private Date createTime;
    private Date updateTime;
}
