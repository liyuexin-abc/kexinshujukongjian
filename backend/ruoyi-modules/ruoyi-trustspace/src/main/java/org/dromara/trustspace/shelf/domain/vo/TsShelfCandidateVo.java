package org.dromara.trustspace.shelf.domain.vo;

import lombok.Data;

import java.io.Serial;
import java.io.Serializable;
import java.util.Date;

/**
 * 可上架候选对象（一期检索结果 + 本空间状态）
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发（W1）  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
public class TsShelfCandidateVo implements Serializable {
    @Serial
    private static final long serialVersionUID = 1L;
    private Long objId;
    private String objCode;
    private String objName;
    private String objType;
    private String category;
    private String sourceDept;
    private Long subjectId;
    private String subjectName;
    private String version;
    private Date updateTime;
    /** null 未上架 / ON / OFF / AUDITING */
    private String spaceShelfStatus;
    private Boolean selectable;
}
