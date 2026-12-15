package org.dromara.trustspace.phase1.impl.db;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.dromara.common.core.exception.ServiceException;
import org.dromara.common.core.utils.StringUtils;
import org.dromara.trustspace.phase1.client.Phase1ApiClient;
import org.dromara.trustspace.phase1.dto.P1OrderDTO;
import org.dromara.trustspace.phase1.dto.P1OrderStatDTO;
import org.dromara.trustspace.phase1.dto.P1Page;
import org.dromara.trustspace.phase1.dto.P1PageQuery;
import org.dromara.trustspace.phase1.gateway.Phase1OrderGateway;
import org.dromara.trustspace.phase1.outbox.Phase1OutboxService;
import org.dromara.trustspace.space.domain.TsSpace;
import org.dromara.trustspace.space.mapper.TsSpaceMapper;
import org.dromara.trustspace.phase1.impl.api.P1ApiOrderReader;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.sql.Date;
import java.time.LocalDate;
import java.util.*;

/**
 * 一期订单适配 · 一期库只读实现（R12，替代 ts_p1_order 镜像）
 * <p>
 * 数据源：p1.trader_order。空间维度：一期订单无 space_id，按 industry_cat_name 归一化到二期 7 行业 → ts_space.industry_code（本库）。
 * 状态映射：order_status int → CREATED / PAID / DELIVERING / FINISHED / CLOSED（P1Sql）。
 * 下单：只走一期 API POST /data-trade-portal/trade-cart/order；未启用 API 时落 ts_p1_outbox 待回放（写操作绝不落一期库）。
 * 版本：v2.1.0  创建：AI研发（架构师）  日期：2026-12-15
 * 修改记录：2026-12-15 WA 接入 API 优先读取器（api.enabled 时先走一期接口，失败回退 p1 SQL）
 *
 * @author 蚂蚁
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class P1DbOrderGatewayImpl implements Phase1OrderGateway {

    private final @Qualifier("p1JdbcTemplate") JdbcTemplate p1;
    private final Phase1ApiClient api;
    private final P1ApiOrderReader apiReader;
    private final Phase1OutboxService outbox;
    private final TsSpaceMapper spaceMapper;

    private static final String SELECT = "select o.order_id, o.order_no, o.product_id, o.product_name, o.buyer_id, o.buyer_name, "
        + "c.apply_id seller_subject, b.apply_id buyer_subject, o.total_amount, " + P1Sql.orderStatusCase("o.order_status") + " order_status, "
        + P1Sql.indCase("coalesce(o.industry_cat_name, o.industry_cat_code)") + " industry_code, o.create_time order_time, o.up_time pay_time, o.delivery_time finish_time "
        + "from trader_order o left join dt_company_auth_apply c on c.identity_id = o.seller_company_no and c.del_flag = '0' "
        + "left join dt_company_auth_apply b on b.user_id = o.buyer_id and b.del_flag = '0' where o.del_flag = '0' ";

    private static final RowMapper<P1OrderDTO> ROW = (rs, i) -> {
        P1OrderDTO d = new P1OrderDTO();
        d.setOrderId(rs.getLong("order_id"));
        d.setOrderNo(rs.getString("order_no"));
        d.setProductId(P1Sql.getLong(rs, "product_id"));
        d.setProductName(rs.getString("product_name"));
        d.setBuyerUserId(P1Sql.getLong(rs, "buyer_id"));
        d.setBuyerName(rs.getString("buyer_name"));
        d.setSellerSubject(P1Sql.getLong(rs, "seller_subject"));
        d.setBuyerSubject(P1Sql.getLong(rs, "buyer_subject"));
        d.setAmount(P1Sql.getDec(rs, "total_amount"));
        d.setOrderStatus(rs.getString("order_status"));
        d.setIndustryCode(rs.getString("industry_code"));
        d.setOrderTime(P1Sql.getDate(rs, "order_time"));
        d.setPayTime(P1Sql.getDate(rs, "pay_time"));
        d.setFinishTime(P1Sql.getDate(rs, "finish_time"));
        return d;
    };

    /** 空间 → 行业条件（一期订单无空间列，按行业归一化；spaceId 为空 = 全部） */
    private String spaceCond(Long spaceId, List<Object> args) {
        if (spaceId == null) {
            return "";
        }
        TsSpace sp = spaceMapper.selectById(spaceId);
        if (sp == null || StringUtils.isBlank(sp.getIndustryCode())) {
            return " and 1 = 0";
        }
        args.add(sp.getIndustryCode());
        return " and " + P1Sql.indCase("coalesce(o.industry_cat_name, o.industry_cat_code)") + " = ?";
    }

    @Override
    public P1Page<P1OrderDTO> page(P1PageQuery q) {
        // API 优先：一期 /traderOrder/list 无空间 / 主体 / 时间区间筛选 → 仅在无这些条件时走接口，否则直接 p1 SQL
        if (apiReader.enabled() && q.getSpaceId() == null && q.getSubjectId() == null && q.getOrderFrom() == null && q.getOrderTo() == null
            && StringUtils.isBlank(q.getOrderStatus()) && (q.getIds() == null || q.getIds().size() <= 1)) {
            try {
                P1Page<P1OrderDTO> p = apiReader.page(q);
                List<Long> ids = p.getRows().stream().map(P1OrderDTO::getOrderId).collect(java.util.stream.Collectors.toList());
                if (!ids.isEmpty()) {
                    Map<Long, P1OrderDTO> m = new HashMap<>();
                    p1.query(SELECT + " and o.order_id in (" + P1DbProductGatewayImpl.marks(ids.size()) + ")", ROW, ids.toArray()).forEach(o -> m.put(o.getOrderId(), o));
                    return P1Page.of(ids.stream().map(id -> m.getOrDefault(id, p.getRows().stream().filter(o -> id.equals(o.getOrderId())).findFirst().orElse(null)))
                        .filter(Objects::nonNull).collect(java.util.stream.Collectors.toList()), p.getTotal());
                }
                return p;
            } catch (Exception e) {
                log.warn("[phase1] 订单列表走一期接口失败，回退一期库：{}", e.getMessage());
            }
        }
        StringBuilder sql = new StringBuilder(SELECT);
        List<Object> args = new ArrayList<>();
        sql.append(spaceCond(q.getSpaceId(), args));
        if (StringUtils.isNotBlank(q.getKeyword())) {
            sql.append(" and (o.order_no like ? or o.product_name like ? or o.buyer_name like ?)");
            String kw = P1Sql.like(q.getKeyword());
            args.add(kw);
            args.add(kw);
            args.add(kw);
        }
        sql.append(P1Sql.orderStatusCond(q.getOrderStatus(), "o.order_status"));
        if (q.getSubjectId() != null) {
            sql.append(" and c.apply_id = ?");
            args.add(q.getSubjectId());
        }
        if (q.getIds() != null && !q.getIds().isEmpty()) {
            sql.append(" and o.order_id in (").append(P1DbProductGatewayImpl.marks(q.getIds().size())).append(")");
            args.addAll(q.getIds());
        }
        if (q.getOrderFrom() != null) {
            sql.append(" and o.create_time >= ?");
            args.add(q.getOrderFrom());
        }
        if (q.getOrderTo() != null) {
            sql.append(" and o.create_time <= ?");
            args.add(q.getOrderTo());
        }
        Long total = p1.queryForObject("select count(1) from (" + sql + ") t", Long.class, args.toArray());
        sql.append(" order by o.create_time desc nulls last limit ? offset ?");
        args.add(q.getPageSize());
        args.add((long) (q.getPageNum() - 1) * q.getPageSize());
        return P1Page.of(p1.query(sql.toString(), ROW, args.toArray()), total == null ? 0 : total);
    }

    @Override
    public P1OrderDTO getById(Long orderId) {
        if (apiReader.enabled()) {
            try {
                P1OrderDTO d = apiReader.getById(orderId);
                if (d != null) {
                    List<P1OrderDTO> db = p1.query(SELECT + " and o.order_id = ?", ROW, orderId);
                    return db.isEmpty() ? d : db.get(0);
                }
            } catch (Exception e) {
                log.warn("[phase1] 订单详情走一期接口失败，回退一期库：{}", e.getMessage());
            }
        }
        List<P1OrderDTO> l = p1.query(SELECT + " and o.order_id = ?", ROW, orderId);
        return l.isEmpty() ? null : l.get(0);
    }

    @Override
    public P1OrderDTO getByNo(String orderNo) {
        if (apiReader.enabled()) {
            try {
                P1OrderDTO d = apiReader.getByNo(orderNo);
                if (d != null) {
                    List<P1OrderDTO> db = p1.query(SELECT + " and o.order_no = ?", ROW, orderNo);
                    return db.isEmpty() ? d : db.get(0);
                }
            } catch (Exception e) {
                log.warn("[phase1] 订单号查询走一期接口失败，回退一期库：{}", e.getMessage());
            }
        }
        List<P1OrderDTO> l = p1.query(SELECT + " and o.order_no = ?", ROW, orderNo);
        return l.isEmpty() ? null : l.get(0);
    }

    @Override
    public List<P1OrderStatDTO> dailyStat(Long spaceId, LocalDate from, LocalDate to) {
        List<Object> args = new ArrayList<>();
        String cond = spaceCond(spaceId, args);
        args.add(Date.valueOf(from));
        args.add(Date.valueOf(to.plusDays(1)));
        return p1.query("select cast(o.create_time as date) d, count(1) n, coalesce(sum(case when o.order_status >= 9 then o.total_amount else 0 end), 0) amt "
                + "from trader_order o where o.del_flag = '0' and o.order_status >= 0" + cond + " and o.create_time >= ? and o.create_time < ? "
                + "group by cast(o.create_time as date) order by 1",
            (rs, i) -> stat(rs.getDate("d").toLocalDate(), rs.getLong("n"), rs.getBigDecimal("amt")), args.toArray());
    }

    @Override
    public P1OrderStatDTO sumStat(Long spaceId, LocalDate from, LocalDate to) {
        List<Object> args = new ArrayList<>();
        String cond = spaceCond(spaceId, args);
        args.add(Date.valueOf(from));
        args.add(Date.valueOf(to.plusDays(1)));
        List<P1OrderStatDTO> l = p1.query("select count(1) n, coalesce(sum(case when o.order_status >= 9 then o.total_amount else 0 end), 0) amt "
                + "from trader_order o where o.del_flag = '0' and o.order_status >= 0" + cond + " and o.create_time >= ? and o.create_time < ?",
            (rs, i) -> stat(from, rs.getLong("n"), rs.getBigDecimal("amt")), args.toArray());
        return l.isEmpty() ? stat(from, 0L, BigDecimal.ZERO) : l.get(0);
    }

    @Override
    public BigDecimal productTradeAmount(Long productId) {
        BigDecimal v = p1.queryForObject("select coalesce(sum(total_amount), 0) from trader_order where del_flag = '0' and order_status >= 9 and product_id = ?",
            BigDecimal.class, productId);
        return v == null ? BigDecimal.ZERO : v;
    }

    @Override
    public P1OrderDTO createOrder(P1OrderDTO order) {
        // 写操作：只走一期 API（门户下单 POST /data-trade-portal/trade-cart/order，由一期按产品 / 买方创建订单并走其审核流）
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("productId", order.getProductId());
        body.put("quantity", 1);
        body.put("usage", StringUtils.defaultIfBlank(order.getBuyerName(), "二期子空间门户下单"));
        body.put("remark", "二期空间 " + order.getSpaceId());
        if (api.enabled()) {
            var resp = api.post("/data-trade-portal/trade-cart/order", body);
            var data = api.data(resp);
            if (data != null && !data.isNull()) {
                Long id = data.isNumber() ? data.asLong() : data.path("orderId").asLong(0);
                P1OrderDTO created = id > 0 ? getById(id) : null;
                if (created != null) {
                    created.setSpaceId(order.getSpaceId());
                    return created;
                }
            }
            throw new ServiceException("一期下单接口未返回订单");
        }
        // API 未启用：进 outbox 待回放，向上返回一个待同步占位单（订单号由一期生成，此处以 outbox id 标识）
        Long outboxId = outbox.enqueue("ORDER_CREATE", "POST", "/data-trade-portal/trade-cart/order", body, order.getSpaceId());
        order.setOrderId(outboxId);
        order.setOrderNo("P1-PENDING-" + outboxId);
        order.setOrderStatus("CREATED");
        order.setOrderTime(new java.util.Date());
        return order;
    }

    private static P1OrderStatDTO stat(LocalDate d, Long n, BigDecimal amt) {
        P1OrderStatDTO s = new P1OrderStatDTO();
        s.setStatDate(d);
        s.setOrderCount(n == null ? 0L : n);
        s.setOrderAmount(amt == null ? BigDecimal.ZERO : amt);
        return s;
    }
}
