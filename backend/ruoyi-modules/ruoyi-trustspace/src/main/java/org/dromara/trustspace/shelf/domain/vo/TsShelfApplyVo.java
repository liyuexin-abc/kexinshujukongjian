package org.dromara.trustspace.shelf.domain.vo;

import io.github.linpeilie.annotations.AutoMapper;
import lombok.Data;
import org.dromara.trustspace.shelf.domain.TsShelfApply;

import java.io.Serial;
import java.io.Serializable;
import java.util.Date;

/**
 * 上下架申请 Vo
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
@AutoMapper(target = TsShelfApply.class)
public class TsShelfApplyVo implements Serializable {

    @Serial
    private static final long serialVersionUID = 1L;

    private Long applyId;
    private String applyNo;
    private Long spaceId;
    private String objType;
    private Long objId;
    private String objCode;
    private String objName;
    private String objCategory;
    private String sourceDept;
    private Long subjectId;
    private String subjectName;
    private String productVersion;
    private String applyType;
    private String shelfDesc;
    private Long applicantId;
    private String applicantName;
    private String applicantPhone;
    private String auditStatus;
    private Long auditUserId;
    private String auditUserName;
    private Date auditTime;
    private String auditRemark;
    private Date applyTime;
    private Date createTime;
}
