package org.dromara.trustspace.opportunity.domain.bo;

import lombok.Data;

import java.io.Serial;
import java.io.Serializable;
import java.util.Date;
import java.util.List;

/**
 * 商机列表 / 看板查询条件
 * <p>
 * 版本：v2.0.0-m0  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
public class TsOpportunityQueryBo implements Serializable {
    @Serial
    private static final long serialVersionUID = 1L;

    /** 商机名称 / 客户名称 / 编号 */
    private String keyword;
    private List<String> industryCodes;
    private List<String> stageList;
    private Long ownerUserId;
    /** 区域（W7 P13 下钻口径：商机客户名 = 伙伴档案 partner_name → ts_partner.region_city；无法关联的商机不命中） */
    private String region;
    private Date expectedSignFrom;
    private Date expectedSignTo;
    /** 快捷筛选：MINE 我的 / DEPT 本部门 / ASSIST 我协同的 */
    private String quick;
}
