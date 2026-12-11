package org.dromara.trustspace.reslib.domain.bo;

import io.github.linpeilie.annotations.AutoMapper;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Data;
import org.dromara.trustspace.reslib.domain.TsResApply;

import java.time.LocalDate;
import java.util.List;

/**
 * 资源便捷申请提交 Bo
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
@AutoMapper(target = TsResApply.class, reverseConvertGenerate = false)
public class TsResApplyBo {

    @NotNull(message = "资源 ID 不能为空")
    private Long resourceId;
    private Long spaceId;
    @NotBlank(message = "申请用途不能为空")
    @Size(min = 10, max = 500, message = "申请用途 10–500 字")
    private String purpose;
    @NotNull(message = "申请开始日期不能为空")
    private LocalDate periodFrom;
    @NotNull(message = "申请结束日期不能为空")
    private LocalDate periodTo;
    @NotBlank(message = "使用范围不能为空")
    @Pattern(regexp = "DEPT|CROSS_DEPT|EXTERNAL", message = "使用范围取值非法")
    private String useScope;
    @NotBlank(message = "联系人不能为空")
    @Size(max = 30)
    private String contactName;
    @NotBlank(message = "联系电话不能为空")
    @Pattern(regexp = "^1\\d{10}$", message = "手机号须为 11 位")
    private String contactPhone;
    private Boolean needConsult;
    /** 申请材料 ossId，≤5 */
    @Size(max = 5, message = "申请材料最多 5 个")
    private List<Long> attachmentIds;
}
