package org.dromara.trustspace.space.domain;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.io.Serial;
import java.io.Serializable;
import java.util.Date;

/**
 * 门户推荐对象 ts_space_portal_recommend_obj（E-10 / U-06：PRODUCT 一期产品 / SOLUTION 场景方案）
 * <p>
 * 版本：v2.0.0  创建：AI研发（架构师）  日期：2026-12-14
 *
 * @author 蚂蚁
 */
@Data
@TableName("ts_space_portal_recommend_obj")
public class TsSpacePortalRecommendObj implements Serializable {
    @Serial
    private static final long serialVersionUID = 1L;
    @TableId
    private Long recId;
    private Long spaceId;
    /** PRODUCT / SOLUTION */
    private String objType;
    private Long objId;
    private Integer sortNo;
    private Long createBy;
    private Date createTime;
}
