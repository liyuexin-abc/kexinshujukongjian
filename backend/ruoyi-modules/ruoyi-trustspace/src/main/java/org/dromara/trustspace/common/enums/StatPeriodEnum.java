package org.dromara.trustspace.common.enums;

import lombok.AllArgsConstructor;
import lombok.Getter;

/**
 * 统计周期（今日 / 近 7 天 / 近 30 天 / 近 90 天 / 本年 / 自定义）
 * <p>
 * 版本：v2.0.0-m0  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Getter
@AllArgsConstructor
public enum StatPeriodEnum {
    TODAY("TODAY", 1),
    D7("7D", 7),
    D30("30D", 30),
    D90("90D", 90),
    YEAR("YEAR", -1),
    CUSTOM("CUSTOM", 0);

    private final String code;
    /** 天数：-1 本年、0 自定义 */
    private final int days;

    public static StatPeriodEnum of(String code) {
        for (StatPeriodEnum e : values()) {
            if (e.code.equalsIgnoreCase(code)) {
                return e;
            }
        }
        return D7;
    }
}
