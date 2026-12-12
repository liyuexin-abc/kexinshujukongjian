package org.dromara.trustspace.portal.domain.vo;

import lombok.Data;

import java.io.Serial;
import java.io.Serializable;
import java.util.List;

/**
 * 空间介绍页（intro / positioning / main_sources + 运营主体 + 统计 + 核心优势）
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发（W2）  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
public class TsPortalAboutVo implements Serializable {
    @Serial
    private static final long serialVersionUID = 1L;

    private TsPortalSpaceVo config;
    private List<String> mainSourceList;
    private List<String> industryTagList;
    private List<TsPortalHomeVo.AdvantageVo> advantages;
    private List<TsPortalPartnerVo> strategicPartners;
}
