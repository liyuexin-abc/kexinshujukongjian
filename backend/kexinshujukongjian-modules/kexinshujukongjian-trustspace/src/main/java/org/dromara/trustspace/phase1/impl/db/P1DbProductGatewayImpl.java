package org.dromara.trustspace.phase1.impl.db;

import com.fasterxml.jackson.databind.JsonNode;
import lombok.extern.slf4j.Slf4j;
import org.dromara.common.core.utils.StringUtils;
import org.dromara.trustspace.phase1.client.Phase1ApiClient;
import org.dromara.trustspace.phase1.dto.P1Page;
import org.dromara.trustspace.phase1.dto.P1PageQuery;
import org.dromara.trustspace.phase1.dto.P1ProductDTO;
import org.dromara.trustspace.phase1.gateway.Phase1ProductGateway;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * 一期产品适配 · 一期库只读实现（R12，替代 ts_p1_product 镜像）
 * <p>
 * 数据源：p1.data_product ⋈ dt_company_auth_apply（identity_id → 主体）⋈ trader_order 聚合（成交量 / 金额）。
 * 在架口径：list_status = '2'（已审核上架）且 del_flag = '0'。API 优先：enabled 时列表走 GET /dataProductManage/list，失败回退 p1 库。
 * 版本：v2.1.0  创建：AI研发（架构师）  日期：2026-12-15
 * 修改记录：2026-12-15 WA 显式构造修复 p1 注入；补 @ConditionalOnProperty(gateway=p1)
 *
 * @author 蚂蚁
 */
@Slf4j
@Service
@ConditionalOnProperty(prefix = "trustspace.phase1", name = "gateway", havingValue = "p1")
public class P1DbProductGatewayImpl implements Phase1ProductGateway {

    private final JdbcTemplate p1;
    private final Phase1ApiClient api;

    /** 显式构造：lombok 不复制字段 @Qualifier 到构造参数，须在参数上声明 p1JdbcTemplate（R12 WA） */
    public P1DbProductGatewayImpl(@Qualifier("p1JdbcTemplate") JdbcTemplate p1, Phase1ApiClient api) {
        this.p1 = p1;
        this.api = api;
    }


    private static final String SELECT = "select p.prod_id, p.prod_no, p.product_name, p.product_type, p.industry, "
        + P1Sql.indCase("p.industry") + " industry_code, c.apply_id subject_id, coalesce(c.org_name, p.provider_name) subject_name, "
        + P1Sql.deliveryCase("p.delivery_method") + " delivery_mode, p.pricing_way, p.pricing_amount, p.pricing_unit, p.data_subject, p.description, "
        + "p.text_introduction, p.product_region, p.list_status, p.update_time, p.change_description, "
        + "(select count(1) from trader_order o where o.product_id = p.prod_id and o.del_flag = '0' and o.order_status >= 0) trade_count, "
        + "(select coalesce(sum(o.total_amount), 0) from trader_order o where o.product_id = p.prod_id and o.del_flag = '0' and o.order_status >= 9) trade_amount "
        + "from data_product p left join dt_company_auth_apply c on c.identity_id = p.identity_id and c.del_flag = '0' ";
    private static final String ON = " where p.del_flag = '0' and p.list_status = '2' ";

    static final RowMapper<P1ProductDTO> ROW = (rs, i) -> {
        P1ProductDTO d = new P1ProductDTO();
        d.setProductId(rs.getLong("prod_id"));
        d.setProductCode(rs.getString("prod_no"));
        d.setProductName(rs.getString("product_name"));
        d.setProductType(rs.getString("product_type"));
        d.setIndustryCode(rs.getString("industry_code"));
        d.setSubjectId(P1Sql.getLong(rs, "subject_id"));
        d.setSubjectName(rs.getString("subject_name"));
        d.setDeliveryMode(rs.getString("delivery_mode"));
        d.setPriceType(rs.getString("pricing_way"));
        d.setPrice(rs.getBigDecimal("pricing_amount"));
        d.setPriceUnit(rs.getString("pricing_unit"));
        d.setSpecDesc(rs.getString("data_subject"));
        d.setProductDesc(StringUtils.defaultIfBlank(rs.getString("description"), rs.getString("text_introduction")));
        d.setDataScope(rs.getString("product_region"));
        d.setVersion(rs.getString("change_description"));
        d.setTradeCount(rs.getLong("trade_count"));
        d.setTradeAmount(P1Sql.getDec(rs, "trade_amount"));
        d.setShelfStatus("2".equals(rs.getString("list_status")) ? "ON" : "OFF");
        d.setUpdateTime(P1Sql.getDate(rs, "update_time"));
        return d;
    };

    @Override
    public P1Page<P1ProductDTO> page(P1PageQuery q) {
        if (api.enabled()) {
            try {
                return pageByApi(q);
            } catch (Exception e) {
                log.warn("[phase1] 产品列表走一期接口失败，回退一期库：{}", e.getMessage());
            }
        }
        StringBuilder sql = new StringBuilder(SELECT).append(ON);
        List<Object> args = new ArrayList<>();
        if (StringUtils.isNotBlank(q.getKeyword())) {
            sql.append("and (p.product_name like ? or p.prod_no like ?) ");
            args.add(P1Sql.like(q.getKeyword()));
            args.add(P1Sql.like(q.getKeyword()));
        }
        if (StringUtils.isNotBlank(q.getIndustryCode())) {
            sql.append("and ").append(P1Sql.indCase("p.industry")).append(" = ? ");
            args.add(q.getIndustryCode());
        }
        if (q.getDeliveryModes() != null && !q.getDeliveryModes().isEmpty()) {
            sql.append("and ").append(P1Sql.deliveryCase("p.delivery_method")).append(" in (").append(marks(q.getDeliveryModes().size())).append(") ");
            args.addAll(q.getDeliveryModes());
        }
        if (q.getSubjectId() != null) {
            sql.append("and c.apply_id = ? ");
            args.add(q.getSubjectId());
        }
        if (q.getIds() != null && !q.getIds().isEmpty()) {
            sql.append("and p.prod_id in (").append(marks(q.getIds().size())).append(") ");
            args.addAll(q.getIds());
        }
        if (q.getPriceMin() != null) {
            sql.append("and p.pricing_amount >= ? ");
            args.add(q.getPriceMin());
        }
        if (q.getPriceMax() != null) {
            sql.append("and p.pricing_amount <= ? ");
            args.add(q.getPriceMax());
        }
        if (q.getUpdateFrom() != null) {
            sql.append("and p.update_time >= ? ");
            args.add(q.getUpdateFrom());
        }
        if (q.getUpdateTo() != null) {
            sql.append("and p.update_time <= ? ");
            args.add(q.getUpdateTo());
        }
        long total = count(sql.toString(), args);
        String order = switch (StringUtils.defaultString(q.getOrderBy())) {
            case "price" -> "p.pricing_amount";
            case "update_time" -> "p.update_time";
            case "trade_amount" -> "trade_amount";
            case "trade_count" -> "trade_count";
            default -> "";
        };
        sql.append(order.isEmpty() ? "order by trade_count desc, p.update_time desc nulls last" : "order by " + order + (Boolean.TRUE.equals(q.getAsc()) ? " asc" : " desc") + " nulls last");
        sql.append(" limit ? offset ?");
        args.add(q.getPageSize());
        args.add((long) (q.getPageNum() - 1) * q.getPageSize());
        return P1Page.of(p1.query(sql.toString(), ROW, args.toArray()), total);
    }

    private P1Page<P1ProductDTO> pageByApi(P1PageQuery q) {
        Map<String, Object> query = new LinkedHashMap<>();
        query.put("pageNum", q.getPageNum());
        query.put("pageSize", q.getPageSize());
        query.put("productName", q.getKeyword());
        query.put("listStatus", "2");
        JsonNode resp = api.get("/dataProductManage/list", query);
        List<Long> ids = new ArrayList<>();
        for (JsonNode r : resp.path("rows")) {
            ids.add(r.path("prodId").asLong());
        }
        // 列表字段经一期库补齐（成交聚合 / 主体 / 行业归一化），保持出参不变
        Map<Long, P1ProductDTO> map = mapByIds(ids);
        List<P1ProductDTO> rows = ids.stream().map(map::get).filter(Objects::nonNull).collect(Collectors.toList());
        return P1Page.of(rows, resp.path("total").asLong(rows.size()));
    }

    @Override
    public P1ProductDTO getById(Long productId) {
        List<P1ProductDTO> l = p1.query(SELECT + " where p.prod_id = ?", ROW, productId);
        return l.isEmpty() ? null : l.get(0);
    }

    @Override
    public Map<Long, P1ProductDTO> mapByIds(List<Long> ids) {
        if (ids == null || ids.isEmpty()) {
            return Collections.emptyMap();
        }
        return p1.query(SELECT + " where p.prod_id in (" + marks(ids.size()) + ")", ROW, ids.toArray())
            .stream().collect(Collectors.toMap(P1ProductDTO::getProductId, Function.identity(), (a, b) -> a));
    }

    @Override
    public List<P1ProductDTO> listBySubject(Long subjectId) {
        return p1.query(SELECT + ON + "and c.apply_id = ? order by trade_amount desc", ROW, subjectId);
    }

    private long count(String sql, List<Object> args) {
        Long n = p1.queryForObject("select count(1) from (" + sql + ") t", Long.class, args.toArray());
        return n == null ? 0 : n;
    }

    static String marks(int n) {
        return String.join(",", Collections.nCopies(n, "?"));
    }
}
