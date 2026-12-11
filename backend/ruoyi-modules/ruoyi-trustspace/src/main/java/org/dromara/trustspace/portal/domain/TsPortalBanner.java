package org.dromara.trustspace.portal.domain;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.io.Serial;
import java.io.Serializable;
import java.util.Date;

/**
 * 子空间门户轮播图 ts_space_portal_banner（门户只读；W1 的 TsSpacePortalBanner 合入后由架构师收口）
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发（W2）  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
@TableName("ts_space_portal_banner")
public class TsPortalBanner implements Serializable {
    @Serial
    private static final long serialVersionUID = 1L;

    @TableId
    private Long bannerId;
    private Long spaceId;
    private Long ossId;
    private String title;
    private String linkUrl;
    private Integer sortNo;
    private Long createBy;
    private Date createTime;
}
