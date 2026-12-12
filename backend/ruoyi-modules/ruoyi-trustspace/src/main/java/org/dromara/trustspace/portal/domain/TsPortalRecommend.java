package org.dromara.trustspace.portal.domain;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.io.Serial;
import java.io.Serializable;
import java.util.Date;

/**
 * 子空间门户推荐数商 ts_space_portal_recommend（门户只读；W1 的 TsSpacePortalRecommend 合入后由架构师收口）
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发（W2）  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
@TableName("ts_space_portal_recommend")
public class TsPortalRecommend implements Serializable {
    @Serial
    private static final long serialVersionUID = 1L;

    @TableId
    private Long recommendId;
    private Long spaceId;
    private Long partnerId;
    private Integer sortNo;
    private Long createBy;
    private Date createTime;
}
