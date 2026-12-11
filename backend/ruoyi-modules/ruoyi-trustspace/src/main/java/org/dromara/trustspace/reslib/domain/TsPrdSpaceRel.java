package org.dromara.trustspace.reslib.domain;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.io.Serial;
import java.io.Serializable;
import java.util.Date;

/**
 * 产品-空间绑定 ts_prd_space_rel（热度标签 / 预置）
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
@TableName("ts_prd_space_rel")
public class TsPrdSpaceRel implements Serializable {

    @Serial
    private static final long serialVersionUID = 1L;

    @TableId
    private Long relId;
    private Long spaceId;
    private Long productId;
    /** HOT / ACTIVE / NEW */
    private String heatTag;
    private String presetFlag;
    private Long createBy;
    private Date createTime;
}
