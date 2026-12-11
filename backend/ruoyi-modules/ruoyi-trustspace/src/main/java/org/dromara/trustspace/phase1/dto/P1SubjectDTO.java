package org.dromara.trustspace.phase1.dto;

import lombok.Data;

import java.io.Serial;
import java.io.Serializable;
import java.util.Date;

/**
 * 一期主体 DTO
 * <p>
 * 版本：v2.0.0-m0  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
public class P1SubjectDTO implements Serializable {
    @Serial
    private static final long serialVersionUID = 1L;

    private Long subjectId;
    private String subjectName;
    private String creditCode;
    private String subjectType;
    private String industryName;
    private String regionProvince;
    private String regionCity;
    private String legalPerson;
    private String contactName;
    private String contactPhone;
    private Date registerDate;
    private String intro;
    private Long logoOssId;
}
