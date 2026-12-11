package org.dromara.trustspace.phase1.dto;

import lombok.Data;

import java.io.Serial;
import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

/**
 * 一期数据产品 DTO
 * <p>
 * 版本：v2.0.0-m0  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
public class P1ProductDTO implements Serializable {
    @Serial
    private static final long serialVersionUID = 1L;

    private Long productId;
    private String productCode;
    private String productName;
    private String productType;
    private String industryCode;
    private Long subjectId;
    private String subjectName;
    /** API / DATASET / REPORT / SERVICE */
    private String deliveryMode;
    /** FIXED / NEGOTIABLE */
    private String priceType;
    private BigDecimal price;
    private String priceUnit;
    private String specDesc;
    private String productDesc;
    private String dataScope;
    private String apiDoc;
    private String sampleJson;
    private String scenesJson;
    private String casesJson;
    private String version;
    private Long tradeCount;
    private BigDecimal tradeAmount;
    private String shelfStatus;
    private Date updateTime;
}
