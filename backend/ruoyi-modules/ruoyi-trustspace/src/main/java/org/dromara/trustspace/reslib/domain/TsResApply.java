package org.dromara.trustspace.reslib.domain;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;
import org.dromara.common.mybatis.core.domain.BaseEntity;

import java.io.Serial;
import java.time.LocalDate;
import java.util.Date;

/**
 * 资源便捷申请 ts_res_apply
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("ts_res_apply")
public class TsResApply extends BaseEntity {

    @Serial
    private static final long serialVersionUID = 1L;

    @TableId
    private Long applyId;
    private String applyNo;
    private Long spaceId;
    private Long resourceId;
    private String resourceName;
    private String purpose;
    private LocalDate periodFrom;
    private LocalDate periodTo;
    /** DEPT / CROSS_DEPT / EXTERNAL */
    private String useScope;
    private String contactName;
    private String contactPhone;
    private String needConsult;
    /** PENDING / APPROVED / REJECTED */
    private String applyStatus;
    private String auditRemark;
    private Date applyTime;
}
