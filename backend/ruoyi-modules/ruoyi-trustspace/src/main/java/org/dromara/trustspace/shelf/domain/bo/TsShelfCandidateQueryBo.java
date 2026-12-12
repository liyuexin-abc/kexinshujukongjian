package org.dromara.trustspace.shelf.domain.bo;

import lombok.Data;

/**
 * 可上架候选对象检索（经一期 Gateway）
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发（W1）  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
public class TsShelfCandidateQueryBo {
    private Long spaceId;
    /** 名称 / 编码 右模糊 */
    private String keyword;
    private String industryCode;
    private Long subjectId;
    /** 仅返回可勾选（未上架 / 已下架）的对象 */
    private Boolean selectableOnly;
}
