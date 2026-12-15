package org.dromara.trustspace.phase1.impl.db;

import org.dromara.common.core.utils.StringUtils;

import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.Date;

/**
 * 一期库查询公共片段（R12）：行业归一化、状态映射、取值工具
 * <p>
 * 一期行业为国标分类文本 / 编码，二期空间行业为 7 码（FIN / CUL / MED / IND / GEO / MET / LOG）；按名称关键字归一化（docs/14 #21 口径）。
 * 版本：v2.1.0  创建：AI研发（架构师）  日期：2026-12-15
 *
 * @author 蚂蚁
 */
final class P1Sql {

    private P1Sql() {
    }

    /** 行业文本 → 二期 7 码（SQL CASE，入参为列表达式） */
    static String indCase(String col) {
        return "case when " + col + " like '%金融%' then 'FIN'"
            + " when " + col + " like '%文旅%' or " + col + " like '%文化%' or " + col + " like '%旅游%' then 'CUL'"
            + " when " + col + " like '%医疗%' or " + col + " like '%健康%' or " + col + " like '%卫生%' then 'MED'"
            + " when " + col + " like '%工业%' or " + col + " like '%能源%' or " + col + " like '%制造%' or " + col + " like '%电力%' then 'IND'"
            + " when " + col + " like '%地理%' or " + col + " like '%时空%' or " + col + " like '%测绘%' then 'GEO'"
            + " when " + col + " like '%气象%' then 'MET'"
            + " when " + col + " like '%物流%' or " + col + " like '%运输%' or " + col + " like '%交通%' then 'LOG'"
            + " when " + col + " in ('FIN','CUL','MED','IND','GEO','MET','LOG') then " + col
            + " else null end";
    }

    /** 一期订单状态 int → 二期 ts_order_status（CREATED / PAID / DELIVERING / FINISHED / CLOSED） */
    static String orderStatusCase(String col) {
        return "case when " + col + " < 0 then 'CLOSED' when " + col + " <= 3 then 'CREATED' when " + col + " <= 7 then 'PAID'"
            + " when " + col + " = 8 then 'DELIVERING' else 'FINISHED' end";
    }

    /** 二期状态码 → 一期 order_status 条件片段 */
    static String orderStatusCond(String status, String col) {
        if (StringUtils.isBlank(status)) {
            return "";
        }
        return switch (status) {
            case "CLOSED" -> " and " + col + " < 0";
            case "CREATED" -> " and " + col + " between 0 and 3";
            case "PAID" -> " and " + col + " between 4 and 7";
            case "DELIVERING" -> " and " + col + " = 8";
            case "FINISHED" -> " and " + col + " >= 9";
            default -> "";
        };
    }

    /** 一期交付方式 01 文件 / 02 数据流 / 03 API → 二期 ts_delivery_mode（FILE / DATASET / API） */
    static String deliveryCase(String col) {
        return "case " + col + " when '01' then 'FILE' when '02' then 'DATASET' when '03' then 'API' else " + col + " end";
    }

    static Long getLong(ResultSet rs, String c) throws SQLException {
        Object o = rs.getObject(c);
        if (o == null) {
            return null;
        }
        if (o instanceof Number n) {
            return n.longValue();
        }
        try {
            return Long.parseLong(o.toString().trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    static BigDecimal getDec(ResultSet rs, String c) throws SQLException {
        BigDecimal v = rs.getBigDecimal(c);
        return v == null ? BigDecimal.ZERO : v;
    }

    static Date getDate(ResultSet rs, String c) throws SQLException {
        Timestamp t = rs.getTimestamp(c);
        return t == null ? null : new Date(t.getTime());
    }

    static String like(String kw) {
        return "%" + StringUtils.substring(kw.trim(), 0, 50) + "%";
    }
}
