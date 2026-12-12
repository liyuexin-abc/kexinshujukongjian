package org.dromara.trustspace.clue.domain.bo;

import lombok.Data;

import java.io.Serial;
import java.io.Serializable;
import java.util.Date;
import java.util.List;

/**
 * 线索列表查询条件
 * <p>
 * 版本：v2.0.0-m0  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Data
public class TsClueQueryBo implements Serializable {
    @Serial
    private static final long serialVersionUID = 1L;

    /** 线索名称 / 客户名称 / 编号 / 联系人 */
    private String keyword;
    private List<String> industryCodes;
    private List<String> statusList;
    private List<String> sourceList;
    private List<String> levelList;
    private Long ownerUserId;
    private Date createTimeFrom;
    private Date createTimeTo;
    /** 快捷筛选：MINE 我的 / DEPT 本部门 / OVERDUE 超期（7 天未跟进） */
    private String quick;
}
