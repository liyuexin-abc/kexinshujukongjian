package org.dromara.trustspace.portal.domain;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;
import org.dromara.common.mybatis.core.domain.BaseEntity;

import java.io.Serial;
import java.util.Date;

/**
 * 需求上架关系 ts_demand_shelf（门户只读视图；W1 的 TsDemandShelf 合入后由架构师收口）
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发（W2）  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("ts_demand_shelf")
public class TsPortalDemandShelf extends BaseEntity {
    @Serial
    private static final long serialVersionUID = 1L;

    @TableId
    private Long shelfId;
    private Long spaceId;
    private Long demandId;
    private Integer sortNo;
    private Date validUntil;
    private String shelfDesc;
    private String auditStatus;
    private Long auditUserId;
    private Date auditTime;
    private String auditRemark;
    /** AUDITING / ON / OFF / EXPIRED */
    private String shelfStatus;
    private Date publishTime;
    private Date offTime;
}
