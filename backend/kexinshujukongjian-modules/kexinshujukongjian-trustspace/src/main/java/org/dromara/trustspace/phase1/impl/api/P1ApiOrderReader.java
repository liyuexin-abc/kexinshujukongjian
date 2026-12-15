package org.dromara.trustspace.phase1.impl.api;

import com.fasterxml.jackson.databind.JsonNode;
import lombok.RequiredArgsConstructor;
import org.dromara.common.core.utils.StringUtils;
import org.dromara.trustspace.phase1.client.Phase1ApiClient;
import org.dromara.trustspace.phase1.dto.P1OrderDTO;
import org.dromara.trustspace.phase1.dto.P1Page;
import org.dromara.trustspace.phase1.dto.P1PageQuery;
import org.springframework.stereotype.Component;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 一期订单 · HTTP 读取（R12 WA；docs/14 #26）：GET /traderOrder/list（TableDataInfo TraderOrderVo）/ GET /traderOrder/{id}（R TraderOrderVo）
 * <p>
 * 状态映射与 P1Sql.orderStatusCase 同口径：orderStatus&lt;0 CLOSED / ≤3 CREATED / ≤7 PAID / 8 DELIVERING / ≥9 FINISHED。
 * 字段按 trader_order 列名驼峰化（apifox 原始 schema 未入库，待核对）；sellerSubject / buyerSubject（apply_id）接口不返回，留 null。
 * 版本：v2.1.0  创建：AI研发（WA）  日期：2026-12-15
 * 修改记录：2026-12-15 WA 初版
 *
 * @author 蚂蚁
 */
@Component
@RequiredArgsConstructor
public class P1ApiOrderReader {

    private final Phase1ApiClient client;

    public boolean enabled() {
        return client.enabled();
    }

    public P1Page<P1OrderDTO> page(P1PageQuery q) {
        Map<String, Object> query = new LinkedHashMap<>();
        query.put("pageNum", q.getPageNum());
        query.put("pageSize", q.getPageSize());
        query.put("orderNo", q.getKeyword());
        query.put("sellerCompanyNo", null);
        if (q.getIds() != null && q.getIds().size() == 1) {
            query.put("productId", q.getIds().get(0));
        }
        JsonNode resp = client.get("/traderOrder/list", query);
        List<P1OrderDTO> rows = new ArrayList<>();
        JsonNode arr = resp.path("rows");
        if (arr.isArray()) {
            arr.forEach(n -> rows.add(map(n)));
        }
        return P1Page.of(rows, resp.path("total").asLong(rows.size()));
    }

    public P1OrderDTO getById(Long id) {
        JsonNode d = client.data(client.get("/traderOrder/" + id, null));
        return d == null || d.isNull() ? null : map(d);
    }

    /** 一期无按订单号详情接口：list?orderNo= 精确取第一条 */
    public P1OrderDTO getByNo(String orderNo) {
        Map<String, Object> query = new LinkedHashMap<>();
        query.put("orderNo", orderNo);
        query.put("pageNum", 1);
        query.put("pageSize", 1);
        JsonNode arr = client.get("/traderOrder/list", query).path("rows");
        return arr.isArray() && arr.size() > 0 ? map(arr.get(0)) : null;
    }

    static P1OrderDTO map(JsonNode n) {
        P1OrderDTO d = new P1OrderDTO();
        d.setOrderId(n.path("orderId").asLong());
        d.setOrderNo(n.path("orderNo").asText(null));
        d.setProductId(n.hasNonNull("productId") ? n.get("productId").asLong() : null);
        d.setProductName(n.path("productName").asText(null));
        d.setBuyerUserId(n.hasNonNull("buyerId") ? n.get("buyerId").asLong() : null);
        d.setBuyerName(n.path("buyerName").asText(null));
        if (n.hasNonNull("totalAmount")) {
            d.setAmount(n.get("totalAmount").decimalValue());
        }
        int st = n.path("orderStatus").asInt(0);
        d.setOrderStatus(st < 0 ? "CLOSED" : st <= 3 ? "CREATED" : st <= 7 ? "PAID" : st == 8 ? "DELIVERING" : "FINISHED");
        d.setIndustryCode(n.path("industryCatCode").asText(null));
        d.setOrderTime(date(n.path("createTime").asText(null)));
        d.setPayTime(date(n.path("upTime").asText(null)));
        d.setFinishTime(date(n.path("deliveryTime").asText(null)));
        return d;
    }

    static Date date(String s) {
        if (StringUtils.isBlank(s)) {
            return null;
        }
        try {
            return new SimpleDateFormat(s.length() > 10 ? "yyyy-MM-dd HH:mm:ss" : "yyyy-MM-dd").parse(s);
        } catch (ParseException e) {
            return null;
        }
    }
}
