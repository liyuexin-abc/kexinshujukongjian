package org.dromara.trustspace.portal.domain.bo;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.io.Serial;
import java.io.Serializable;

/**
 * 访问埋点入参
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发（W2）  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
public class TsPortalVisitBo implements Serializable {
    @Serial
    private static final long serialVersionUID = 1L;

    /** RESOURCE / PRODUCT / SOLUTION / KNOWLEDGE / PARTNER / DEMAND */
    @NotBlank(message = "对象类型不能为空")
    private String objType;
    @NotNull(message = "对象 ID 不能为空")
    private Long objId;
}
