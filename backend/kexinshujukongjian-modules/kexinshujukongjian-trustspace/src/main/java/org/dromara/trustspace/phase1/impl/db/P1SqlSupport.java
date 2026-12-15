package org.dromara.trustspace.phase1.impl.db;

import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import org.dromara.common.core.utils.StringUtils;
import org.dromara.trustspace.space.domain.TsSpace;
import org.dromara.trustspace.space.mapper.TsSpaceMapper;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.stream.Collectors;

/**
 * 一期库只读查询公共件（R12）：p1 JdbcTemplate、空间 ↔ 一期行业编码换算、分页 / in 子句拼装
 * <p>
 * 一期业务表无 space_id：空间维度 = ts_space.industry_code ↔ 一期 industry_cat_code / industry_id（docs/14 #21，映射规则待甲方确认前两边同码）。
 * 版本：v2.1.0  创建：AI研发（架构师）  日期：2026-12-15
 *
 * @author 蚂蚁
 */
@Component
public class P1SqlSupport {

    private final TsSpaceMapper spaceMapper;
    private final JdbcTemplate p1;

    public P1SqlSupport(TsSpaceMapper spaceMapper, @Qualifier("p1JdbcTemplate") JdbcTemplate p1) {
        this.spaceMapper = spaceMapper;
        this.p1 = p1;
    }

    public JdbcTemplate jdbc() {
        return p1;
    }

    /** 空间 → 一期行业编码；spaceId 为空返回 null */
    public String industryOfSpace(Long spaceId) {
        if (spaceId == null) {
            return null;
        }
        TsSpace s = spaceMapper.selectById(spaceId);
        return s == null ? null : s.getIndustryCode();
    }

    /** 全部已建空间的行业编码（用于“全部空间”口径：只统计归属某个空间行业的一期数据） */
    public List<String> allSpaceIndustries() {
        return spaceMapper.selectList(Wrappers.<TsSpace>lambdaQuery().select(TsSpace::getIndustryCode))
            .stream().map(TsSpace::getIndustryCode).filter(StringUtils::isNotBlank).distinct().collect(Collectors.toList());
    }

    /** 行业编码 → 空间 ID（反向，供订单 / 产品回填 spaceId） */
    public Long spaceOfIndustry(String industryCode) {
        if (StringUtils.isBlank(industryCode)) {
            return null;
        }
        TsSpace s = spaceMapper.selectOne(Wrappers.<TsSpace>lambdaQuery().eq(TsSpace::getIndustryCode, industryCode).last("limit 1"));
        return s == null ? null : s.getSpaceId();
    }

    public static String inPlaceholders(int n) {
        return String.join(",", java.util.Collections.nCopies(n, "?"));
    }

    public static int offset(Integer pageNum, Integer pageSize) {
        int pn = pageNum == null || pageNum < 1 ? 1 : pageNum;
        int ps = size(pageSize);
        return (pn - 1) * ps;
    }

    public static int size(Integer pageSize) {
        int ps = pageSize == null || pageSize < 1 ? 12 : pageSize;
        return Math.min(ps, 100);
    }

    /** 一期 trader_order.order_status（int）→ 二期订单状态码（ts_order_status） */
    public static final String ORDER_STATUS_EXPR = "case when o.order_status < 0 then 'CLOSED' "
        + "when o.order_status = 9 then (case when o.delivery_status = '2' then 'DELIVERING' else 'FINISHED' end) "
        + "when o.order_status >= 4 then 'PAID' else 'CREATED' end";

    /** 二期订单状态码 → 一期条件片段（含 o. 前缀） */
    public static String orderStatusCond(String tsStatus) {
        if (StringUtils.isBlank(tsStatus)) {
            return "";
        }
        return switch (tsStatus) {
            case "CLOSED" -> " and o.order_status < 0";
            case "FINISHED" -> " and o.order_status = 9 and coalesce(o.delivery_status,'') <> '2'";
            case "DELIVERING" -> " and o.order_status = 9 and o.delivery_status = '2'";
            case "PAID" -> " and o.order_status between 4 and 8";
            case "CREATED" -> " and o.order_status between 0 and 3";
            default -> " and 1 = 0";
        };
    }

    /** 有效订单（未驳回 / 终止） */
    public static final String ORDER_ALIVE = " o.del_flag = '0' and o.order_status >= 0 ";
}
