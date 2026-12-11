package org.dromara.trustspace.portal.domain;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableLogic;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;
import org.dromara.common.mybatis.core.domain.BaseEntity;

import java.io.Serial;
import java.math.BigDecimal;
import java.util.Date;

/**
 * 需求 ts_demand（门户只读视图；W4/W5 的完整实体合入后由架构师收口，类名加 Portal 前缀避免 MyBatis 别名冲突）
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发（W2）  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("ts_demand")
public class TsPortalDemand extends BaseEntity {
    @Serial
    private static final long serialVersionUID = 1L;

    @TableId
    private Long demandId;
    private String demandNo;
    private Long spaceId;
    private String demandSource;
    private Long phase1Id;
    private String demandName;
    private String proposerType;
    private Long proposerId;
    private String proposerName;
    private String industryCode;
    private String demandType;
    private String urgency;
    private BigDecimal expectedValue;
    private BigDecimal budgetMin;
    private BigDecimal budgetMax;
    private String description;
    private Date expectedDate;
    private Long ownerDeptId;
    private String ownerDeptName;
    private String marketFlag;
    private String demandStatus;
    private Long claimDeptId;
    private String claimDeptName;
    private Long claimUserId;
    private String claimUserName;
    private Date claimTime;
    private Integer followCount;
    private Date lastFollowTime;
    private Long clueId;
    private String tags;
    private String contactName;
    private String contactPhone;
    private Long publishUserId;
    private Date publishTime;
    private String closeReason;
    @TableLogic
    private String delFlag;
}
