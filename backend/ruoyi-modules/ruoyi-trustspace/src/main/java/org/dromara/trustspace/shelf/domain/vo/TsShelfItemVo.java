package org.dromara.trustspace.shelf.domain.vo;

import io.github.linpeilie.annotations.AutoMapper;
import lombok.Data;
import org.dromara.trustspace.shelf.domain.TsShelfItem;

import java.io.Serial;
import java.io.Serializable;
import java.util.Date;

/**
 * 在架对象 Vo
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
@AutoMapper(target = TsShelfItem.class)
public class TsShelfItemVo implements Serializable {

    @Serial
    private static final long serialVersionUID = 1L;

    private Long itemId;
    private Long spaceId;
    private String objType;
    private Long objId;
    private String objCode;
    private String objName;
    private Long subjectId;
    private String subjectName;
    private String productVersion;
    private String shelfDesc;
    private String shelfStatus;
    private Date shelfTime;
    private Date offTime;
    private Long shelfUserId;
    private String shelfUserName;
    private Long lastApplyId;
    private Date createTime;
}
