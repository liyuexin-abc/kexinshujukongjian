package org.dromara.trustspace.reslib.domain.vo;

import io.github.linpeilie.annotations.AutoMapper;
import lombok.Data;
import org.dromara.trustspace.common.domain.AttachmentVo;
import org.dromara.trustspace.reslib.domain.TsResApply;

import java.io.Serial;
import java.io.Serializable;
import java.time.LocalDate;
import java.util.Date;
import java.util.List;

/**
 * 资源便捷申请 Vo
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
@AutoMapper(target = TsResApply.class)
public class TsResApplyVo implements Serializable {

    @Serial
    private static final long serialVersionUID = 1L;

    private Long applyId;
    private String applyNo;
    private Long spaceId;
    private Long resourceId;
    private String resourceName;
    private String purpose;
    private LocalDate periodFrom;
    private LocalDate periodTo;
    private String useScope;
    private String contactName;
    /** 掩码 */
    private String contactPhone;
    private String needConsult;
    private String applyStatus;
    private String auditRemark;
    private Date applyTime;
    private Long createBy;
    private Date createTime;
    private List<AttachmentVo> attachments;
}
