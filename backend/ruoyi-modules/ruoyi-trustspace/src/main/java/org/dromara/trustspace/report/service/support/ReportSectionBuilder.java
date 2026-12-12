package org.dromara.trustspace.report.service.support;

import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.dromara.common.json.utils.JsonUtils;
import org.dromara.trustspace.common.enums.IndustryEnum;
import org.dromara.trustspace.phase1.dto.P1OrderStatDTO;
import org.dromara.trustspace.phase1.gateway.Phase1OrderGateway;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Timestamp;
import java.text.DecimalFormat;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.*;

/**
 * 报告章节构建器：按章节编码只读聚合 ts_stat_daily / ts_stat_dim_daily / W4 需求 / W3 伙伴 / W1 在架；一期订单经 Phase1OrderGateway
 * <p>
 * 说明：W6（stat 包）合入后可切换为其 Service；SQL 遵守 08-金仓兼容清单（无 FILTER / 无 ::cast / 无 ILIKE）。
 * 版本：v2.0.0-m1  创建：AI研发(W7)  日期：2026-12-12
 *
 * @author AI研发
 */
@Component
@RequiredArgsConstructor
public class ReportSectionBuilder {

    private static final DecimalFormat AMT = new DecimalFormat("#,##0");

    private final JdbcTemplate jdbc;
    private final Phase1OrderGateway orderGateway;

    /** 章节构建上下文 */
    @Data
    public static class Ctx {
        private Long spaceId;
        private String scopeName;
        private LocalDate start;
        private LocalDate end;
        private LocalDate prevStart;
        private LocalDate prevEnd;
        /** 跨章节共享指标（供「运营建议」使用） */
        private Map<String, Object> shared = new LinkedHashMap<>();

        public static Ctx of(Long spaceId, String scopeName, LocalDate start, LocalDate end) {
            Ctx c = new Ctx();
            c.spaceId = spaceId;
            c.scopeName = scopeName;
            c.start = start;
            c.end = end;
            long days = ChronoUnit.DAYS.between(start, end) + 1;
            c.prevEnd = start.minusDays(1);
            c.prevStart = c.prevEnd.minusDays(days - 1);
            return c;
        }
    }

    /** 构建结果 */
    public record Built(String code, String title, String html, String chartJson, String metricsJson) {
    }

    public Built build(String code, Ctx ctx) {
        return switch (code) {
            case "summary" -> summary(ctx);
            case "trade" -> trade(ctx);
            case "demand" -> demand(ctx);
            case "partner" -> partner(ctx);
            case "product" -> product(ctx);
            case "region" -> region(ctx);
            case "suggest" -> suggest(ctx);
            default -> throw new IllegalArgumentException("未知章节：" + code);
        };
    }

    // ------------------------------------------------------------------ 章节

    private Built summary(Ctx c) {
        P1OrderStatDTO cur = orderGateway.sumStat(c.spaceId, c.start, c.end);
        P1OrderStatDTO prev = orderGateway.sumStat(c.spaceId, c.prevStart, c.prevEnd);
        long demands = count("select count(1) from ts_demand where del_flag = '0' and create_time >= ? and create_time < ?" + sp(c, " and space_id = ?"), args(c, ts(c.start), ts(c.end.plusDays(1))));
        long demandsP = count("select count(1) from ts_demand where del_flag = '0' and create_time >= ? and create_time < ?" + sp(c, " and space_id = ?"), args(c, ts(c.prevStart), ts(c.prevEnd.plusDays(1))));
        long partners = count("select count(1) from ts_partner where del_flag = '0' and coop_status = 'ACTIVE'" + sp(c, " and space_id = ?"), args(c));
        long newPartners = count("select count(1) from ts_partner where del_flag = '0' and create_time >= ? and create_time < ?" + sp(c, " and space_id = ?"), args(c, ts(c.start), ts(c.end.plusDays(1))));
        long products = count("select count(1) from ts_shelf_item where obj_type = 'PRODUCT' and shelf_status = 'ON'" + sp(c, " and space_id = ?"), args(c));
        long resources = count("select count(1) from ts_shelf_item where obj_type = 'RESOURCE' and shelf_status = 'ON'" + sp(c, " and space_id = ?"), args(c));
        long visits = count("select coalesce(sum(visit_count),0) from ts_stat_daily where stat_date >= ? and stat_date <= ?" + sp(c, " and space_id = ?"), args(c, c.start, c.end));

        Map<String, Object> m = new LinkedHashMap<>();
        m.put("orderCount", cur.getOrderCount());
        m.put("orderAmount", cur.getOrderAmount());
        m.put("orderCountPrev", prev.getOrderCount());
        m.put("orderAmountPrev", prev.getOrderAmount());
        m.put("orderAmountRatio", ratio(cur.getOrderAmount(), prev.getOrderAmount()));
        m.put("newDemands", demands);
        m.put("newDemandsPrev", demandsP);
        m.put("activePartners", partners);
        m.put("newPartners", newPartners);
        m.put("shelfProducts", products);
        m.put("shelfResources", resources);
        m.put("visitCount", visits);
        c.shared.putAll(m);

        StringBuilder h = new StringBuilder();
        h.append("<h3>经营概览</h3>");
        h.append("<p>").append(c.scopeName).append("在 ").append(c.start).append(" 至 ").append(c.end).append(" 期间，累计成交 <b>")
            .append(cur.getOrderCount()).append("</b> 单、交易额 <b>").append(AMT.format(cur.getOrderAmount())).append("</b> 元，")
            .append(trendText(cur.getOrderAmount(), prev.getOrderAmount(), "交易额")).append("；新增需求 <b>").append(demands).append("</b> 条，")
            .append(trendText(BigDecimal.valueOf(demands), BigDecimal.valueOf(demandsP), "需求量")).append("；活跃伙伴 <b>").append(partners)
            .append("</b> 家（期内新增 ").append(newPartners).append(" 家）；在架产品 ").append(products).append(" 个、在架资源 ").append(resources)
            .append(" 个；门户访问量 ").append(visits).append(" 次。</p>");
        h.append(table(List.of("指标", "本期", "上期", "环比"), List.of(
            List.of("订单数", String.valueOf(cur.getOrderCount()), String.valueOf(prev.getOrderCount()), pct(ratio(BigDecimal.valueOf(cur.getOrderCount()), BigDecimal.valueOf(prev.getOrderCount())))),
            List.of("交易额（元）", AMT.format(cur.getOrderAmount()), AMT.format(prev.getOrderAmount()), pct(ratio(cur.getOrderAmount(), prev.getOrderAmount()))),
            List.of("新增需求", String.valueOf(demands), String.valueOf(demandsP), pct(ratio(BigDecimal.valueOf(demands), BigDecimal.valueOf(demandsP))))
        )));
        return new Built("summary", "经营概览", h.toString(), null, JsonUtils.toJsonString(m));
    }

    private Built trade(Ctx c) {
        List<P1OrderStatDTO> daily = orderGateway.dailyStat(c.spaceId, c.start, c.end);
        Map<String, BigDecimal> amt = new LinkedHashMap<>();
        Map<String, Long> cnt = new LinkedHashMap<>();
        boolean byMonth = ChronoUnit.DAYS.between(c.start, c.end) > 62;
        boolean byWeek = !byMonth && ChronoUnit.DAYS.between(c.start, c.end) > 14;
        Map<LocalDate, P1OrderStatDTO> idx = new HashMap<>();
        daily.forEach(d -> idx.put(d.getStatDate(), d));
        for (LocalDate d = c.start; !d.isAfter(c.end); d = d.plusDays(1)) {
            String key = byMonth ? d.toString().substring(0, 7) : byWeek ? "W" + ((ChronoUnit.DAYS.between(c.start, d) / 7) + 1) : d.toString().substring(5);
            P1OrderStatDTO s = idx.get(d);
            amt.merge(key, s == null ? BigDecimal.ZERO : s.getOrderAmount(), BigDecimal::add);
            cnt.merge(key, s == null ? 0L : s.getOrderCount(), Long::sum);
        }
        BigDecimal total = amt.values().stream().reduce(BigDecimal.ZERO, BigDecimal::add);
        long totalCnt = cnt.values().stream().mapToLong(Long::longValue).sum();
        String peak = amt.entrySet().stream().max(Map.Entry.comparingByValue()).map(Map.Entry::getKey).orElse("-");
        Map<String, Object> chart = new LinkedHashMap<>();
        chart.put("type", "line");
        chart.put("x", new ArrayList<>(amt.keySet()));
        chart.put("series", List.of(Map.of("name", "交易额", "data", new ArrayList<>(amt.values())), Map.of("name", "订单数", "data", new ArrayList<>(cnt.values()))));
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("orderAmount", total);
        m.put("orderCount", totalCnt);
        m.put("peak", peak);
        m.put("avgAmount", totalCnt == 0 ? BigDecimal.ZERO : total.divide(BigDecimal.valueOf(totalCnt), 2, RoundingMode.HALF_UP));
        String h = "<h3>交易分析</h3><p>本期一期交易订单 <b>" + totalCnt + "</b> 单、交易额 <b>" + AMT.format(total) + "</b> 元，客单价 "
            + AMT.format(m.get("avgAmount")) + " 元；交易峰值出现在 <b>" + peak + "</b>。</p>"
            + table(List.of("周期", "交易额（元）", "订单数"), amt.keySet().stream().map(k -> List.of(k, AMT.format(amt.get(k)), String.valueOf(cnt.get(k)))).toList());
        return new Built("trade", "交易分析", h, JsonUtils.toJsonString(chart), JsonUtils.toJsonString(m));
    }

    private Built demand(Ctx c) {
        List<Map<String, Object>> byType = jdbc.queryForList("select demand_type as k, count(1) as v from ts_demand where del_flag = '0' and create_time >= ? and create_time < ?"
            + sp(c, " and space_id = ?") + " group by demand_type order by v desc", args(c, ts(c.start), ts(c.end.plusDays(1))));
        List<Map<String, Object>> byInd = jdbc.queryForList("select industry_code as k, count(1) as v, coalesce(sum(expected_value),0) as amt from ts_demand where del_flag = '0' and create_time >= ? and create_time < ?"
            + sp(c, " and space_id = ?") + " group by industry_code order by v desc", args(c, ts(c.start), ts(c.end.plusDays(1))));
        long unclaimed = count("select count(1) from ts_demand where del_flag = '0' and demand_status = 'UNCLAIMED'" + sp(c, " and space_id = ?"), args(c));
        long total = byType.stream().mapToLong(r -> ((Number) r.get("v")).longValue()).sum();
        Map<String, String> typeLabel = Map.of("PURCHASE", "数据采购", "PROCESS", "数据加工", "CONSULT", "方案咨询", "INTEGRATE", "系统集成", "OTHER", "其他");
        String hotInd = byInd.isEmpty() ? "-" : IndustryEnum.labelOf((String) byInd.get(0).get("k"));
        c.shared.put("hotIndustry", hotInd);
        c.shared.put("unclaimedDemands", unclaimed);
        Map<String, Object> chart = new LinkedHashMap<>();
        chart.put("type", "pie");
        chart.put("data", byType.stream().map(r -> Map.of("name", typeLabel.getOrDefault((String) r.get("k"), (String) r.get("k")), "value", r.get("v"))).toList());
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("newDemands", total);
        m.put("unclaimed", unclaimed);
        m.put("hotIndustry", hotInd);
        String h = "<h3>需求分析</h3><p>本期新增需求 <b>" + total + "</b> 条，热门领域为 <b>" + hotInd + "</b>；当前待认领需求 " + unclaimed + " 条。</p>"
            + table(List.of("行业", "需求数", "预期价值合计（元）"), byInd.stream().map(r -> List.of(IndustryEnum.labelOf((String) r.get("k")), String.valueOf(r.get("v")), AMT.format(r.get("amt")))).toList());
        return new Built("demand", "需求分析", h, JsonUtils.toJsonString(chart), JsonUtils.toJsonString(m));
    }

    private Built partner(Ctx c) {
        long total = count("select count(1) from ts_partner where del_flag = '0'" + sp(c, " and space_id = ?"), args(c));
        long active = count("select count(1) from ts_partner where del_flag = '0' and coop_status = 'ACTIVE'" + sp(c, " and space_id = ?"), args(c));
        long added = count("select count(1) from ts_partner where del_flag = '0' and create_time >= ? and create_time < ?" + sp(c, " and space_id = ?"), args(c, ts(c.start), ts(c.end.plusDays(1))));
        List<Map<String, Object>> top = jdbc.queryForList("select dim_name as k, sum(order_amount) as amt, sum(order_count) as cnt from ts_stat_dim_daily where dim_type = 'PARTNER' and stat_date >= ? and stat_date <= ?"
            + sp(c, " and space_id = ?") + " group by dim_name order by amt desc", args(c, c.start, c.end));
        if (top.size() > 5) {
            top = top.subList(0, 5);
        }
        Map<String, Object> chart = new LinkedHashMap<>();
        chart.put("type", "bar");
        chart.put("x", top.stream().map(r -> r.get("k")).toList());
        chart.put("series", List.of(Map.of("name", "交易额", "data", top.stream().map(r -> r.get("amt")).toList())));
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("partnerTotal", total);
        m.put("partnerActive", active);
        m.put("partnerAdded", added);
        c.shared.put("partnerAdded", added);
        String h = "<h3>生态伙伴</h3><p>截至期末入驻伙伴 <b>" + total + "</b> 家，其中合作中 " + active + " 家；本期新增入驻 <b>" + added + "</b> 家。"
            + (top.isEmpty() ? "" : "交易贡献最高的伙伴为 <b>" + top.get(0).get("k") + "</b>。") + "</p>"
            + table(List.of("伙伴", "交易额（元）", "订单数"), top.stream().map(r -> List.of(String.valueOf(r.get("k")), AMT.format(r.get("amt")), String.valueOf(r.get("cnt")))).toList());
        return new Built("partner", "生态伙伴", h, JsonUtils.toJsonString(chart), JsonUtils.toJsonString(m));
    }

    private Built product(Ctx c) {
        List<Map<String, Object>> top = jdbc.queryForList("select dim_name as k, sum(order_amount) as amt, sum(order_count) as cnt from ts_stat_dim_daily where dim_type = 'PRODUCT' and stat_date >= ? and stat_date <= ?"
            + sp(c, " and space_id = ?") + " group by dim_name order by amt desc", args(c, c.start, c.end));
        if (top.size() > 10) {
            top = top.subList(0, 10);
        }
        Map<String, Object> chart = new LinkedHashMap<>();
        chart.put("type", "bar");
        chart.put("x", top.stream().map(r -> r.get("k")).toList());
        chart.put("series", List.of(Map.of("name", "交易额", "data", top.stream().map(r -> r.get("amt")).toList())));
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("topCount", top.size());
        m.put("topProduct", top.isEmpty() ? null : top.get(0).get("k"));
        c.shared.put("topProduct", m.get("topProduct"));
        String h = "<h3>产品热度</h3><p>本期交易额 Top" + top.size() + " 产品如下" + (top.isEmpty() ? "（期内无成交）" : "，榜首为 <b>" + top.get(0).get("k") + "</b>") + "。</p>"
            + table(List.of("排名", "产品", "交易额（元）", "订单数"), rank(top));
        return new Built("product", "产品热度", h, JsonUtils.toJsonString(chart), JsonUtils.toJsonString(m));
    }

    private Built region(Ctx c) {
        List<Map<String, Object>> rows = jdbc.queryForList("select dim_name as k, sum(order_count) as cnt, sum(order_amount) as amt from ts_stat_dim_daily where dim_type = 'REGION' and stat_date >= ? and stat_date <= ?"
            + sp(c, " and space_id = ?") + " group by dim_name order by cnt desc", args(c, c.start, c.end));
        Map<String, Object> chart = new LinkedHashMap<>();
        chart.put("type", "pie");
        chart.put("data", rows.stream().map(r -> Map.of("name", String.valueOf(r.get("k")), "value", r.get("cnt"))).toList());
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("regionCount", rows.size());
        m.put("topRegion", rows.isEmpty() ? null : rows.get(0).get("k"));
        String h = "<h3>区域分布</h3><p>本期订单覆盖 <b>" + rows.size() + "</b> 个地市" + (rows.isEmpty() ? "" : "，订单最多的为 <b>" + rows.get(0).get("k") + "</b>") + "。</p>"
            + table(List.of("地市", "订单数", "交易额（元）"), rows.stream().map(r -> List.of(String.valueOf(r.get("k")), String.valueOf(r.get("cnt")), AMT.format(r.get("amt")))).toList());
        return new Built("region", "区域分布", h, JsonUtils.toJsonString(chart), JsonUtils.toJsonString(m));
    }

    /** 规则模板生成结论与建议（规则可复核，见各 if 分支） */
    private Built suggest(Ctx c) {
        List<String> tips = new ArrayList<>();
        Object ratio = c.shared.get("orderAmountRatio");
        if (ratio instanceof BigDecimal r) {
            if (r.compareTo(BigDecimal.valueOf(-10)) < 0) {
                tips.add("交易额环比下降 " + r.abs() + "%，建议排查头部产品续约与伙伴活跃度，必要时开展促活活动。");
            } else if (r.compareTo(BigDecimal.valueOf(20)) > 0) {
                tips.add("交易额环比增长 " + r + "%，建议总结增长来源并复制到同类行业空间。");
            } else {
                tips.add("交易额环比基本平稳（" + r + "%），建议持续关注新增需求的转化。");
            }
        }
        Object unclaimed = c.shared.get("unclaimedDemands");
        if (unclaimed instanceof Number n && n.longValue() > 0) {
            tips.add("当前有 " + n + " 条需求待认领，建议客户经理一部 / 二部在 3 个工作日内完成认领与首次跟进。");
        }
        if (c.shared.get("hotIndustry") != null) {
            tips.add("需求热门领域为「" + c.shared.get("hotIndustry") + "」，建议优先补充该领域在架产品与解决方案。");
        }
        Object added = c.shared.get("partnerAdded");
        if (added instanceof Number n && n.longValue() == 0) {
            tips.add("本期无新增入驻伙伴，建议结合行业活动加大招募力度。");
        }
        if (c.shared.get("topProduct") != null) {
            tips.add("热销产品「" + c.shared.get("topProduct") + "」可作为门户首页推荐位重点展示。");
        }
        if (tips.isEmpty()) {
            tips.add("本期各项指标平稳，建议保持现有运营节奏并关注需求转化。");
        }
        StringBuilder h = new StringBuilder("<h3>运营建议</h3><ol>");
        tips.forEach(t -> h.append("<li>").append(t).append("</li>"));
        h.append("</ol>");
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("tipCount", tips.size());
        return new Built("suggest", "运营建议", h.toString(), null, JsonUtils.toJsonString(m));
    }

    // ------------------------------------------------------------------ helpers

    private String sp(Ctx c, String clause) {
        return c.spaceId == null ? "" : clause;
    }

    private Object[] args(Ctx c, Object... base) {
        if (c.spaceId == null) {
            return base;
        }
        Object[] out = Arrays.copyOf(base, base.length + 1);
        out[base.length] = c.spaceId;
        return out;
    }

    private static Timestamp ts(LocalDate d) {
        return Timestamp.valueOf(d.atStartOfDay());
    }

    private long count(String sql, Object... args) {
        Long v = jdbc.queryForObject(sql, Long.class, args);
        return v == null ? 0L : v;
    }

    /** 环比 %（上期为 0 → null） */
    public static BigDecimal ratio(BigDecimal cur, BigDecimal prev) {
        if (prev == null || prev.signum() == 0 || cur == null) {
            return null;
        }
        return cur.subtract(prev).multiply(BigDecimal.valueOf(100)).divide(prev, 1, RoundingMode.HALF_UP);
    }

    private static String pct(BigDecimal r) {
        return r == null ? "-" : (r.signum() > 0 ? "+" : "") + r + "%";
    }

    private static String trendText(BigDecimal cur, BigDecimal prev, String name) {
        BigDecimal r = ratio(cur, prev);
        if (r == null) {
            return name + "无上期可比数据";
        }
        if (r.signum() == 0) {
            return name + "环比持平";
        }
        return name + "环比" + (r.signum() > 0 ? "上升 " : "下降 ") + r.abs() + "%";
    }

    private static List<List<String>> rank(List<Map<String, Object>> rows) {
        List<List<String>> out = new ArrayList<>();
        for (int i = 0; i < rows.size(); i++) {
            Map<String, Object> r = rows.get(i);
            out.add(List.of(String.valueOf(i + 1), String.valueOf(r.get("k")), AMT.format(r.get("amt")), String.valueOf(r.get("cnt"))));
        }
        return out;
    }

    private static String table(List<String> heads, List<List<String>> rows) {
        if (rows.isEmpty()) {
            return "<p class=\"empty\">期内暂无数据</p>";
        }
        StringBuilder sb = new StringBuilder("<table class=\"rpt-table\"><thead><tr>");
        heads.forEach(x -> sb.append("<th>").append(esc(x)).append("</th>"));
        sb.append("</tr></thead><tbody>");
        rows.forEach(r -> {
            sb.append("<tr>");
            r.forEach(x -> sb.append("<td>").append(esc(x)).append("</td>"));
            sb.append("</tr>");
        });
        return sb.append("</tbody></table>").toString();
    }

    private static String esc(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }
}
