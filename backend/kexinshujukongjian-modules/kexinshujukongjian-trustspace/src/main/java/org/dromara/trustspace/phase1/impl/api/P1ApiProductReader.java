package org.dromara.trustspace.phase1.impl.api;

import com.fasterxml.jackson.databind.JsonNode;
import lombok.RequiredArgsConstructor;
import org.dromara.trustspace.phase1.client.Phase1ApiClient;
import org.dromara.trustspace.phase1.dto.P1Page;
import org.dromara.trustspace.phase1.dto.P1PageQuery;
import org.dromara.trustspace.phase1.dto.P1ProductDTO;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 一期产品 · HTTP 读取（R12；docs/14 #7）：GET /dataProductManage/list（TableDataInfo DataProductListVo）/ GET /dataProductManage/{prodId}
 * <p>
 * 版本：v2.1.0  创建：AI研发（架构师）  日期：2026-12-15
 *
 * @author 蚂蚁
 */
@Component
@RequiredArgsConstructor
public class P1ApiProductReader {

    private final Phase1ApiClient client;

    public boolean enabled() {
        return client.enabled();
    }

    public P1Page<P1ProductDTO> page(P1PageQuery q) {
        Map<String, Object> query = new LinkedHashMap<>();
        query.put("pageNum", q.getPageNum());
        query.put("pageSize", q.getPageSize());
        query.put("productName", q.getKeyword());
        query.put("industry", q.getIndustryCode());
        query.put("listStatus", "2");
        JsonNode resp = client.get("/dataProductManage/list", query);
        List<P1ProductDTO> rows = new ArrayList<>();
        JsonNode arr = resp.path("rows");
        if (arr.isArray()) {
            arr.forEach(n -> rows.add(map(n)));
        }
        return P1Page.of(rows, resp.path("total").asLong(rows.size()));
    }

    public P1ProductDTO getById(Long id) {
        JsonNode d = client.data(client.get("/dataProductManage/" + id, null));
        return d == null || d.isNull() ? null : map(d);
    }

    static P1ProductDTO map(JsonNode n) {
        P1ProductDTO d = new P1ProductDTO();
        d.setProductId(n.path("prodId").asLong());
        d.setProductCode(n.path("prodNo").asText(null));
        d.setProductName(n.path("productName").asText(null));
        d.setProductType(n.path("productTypeCode").asText(n.path("productType").asText(null)));
        d.setIndustryCode(n.path("industry").asText(null));
        d.setSubjectName(n.path("providerName").asText(null));
        d.setDeliveryMode(n.path("deliveryMethod").asText(null));
        d.setPriceType(n.path("pricingWay").asText(null));
        d.setPriceUnit(n.path("pricingUnit").asText(null));
        if (n.hasNonNull("pricingAmount")) {
            d.setPrice(n.get("pricingAmount").decimalValue());
        }
        d.setSpecDesc(n.path("dataSubject").asText(null));
        d.setProductDesc(n.path("description").asText(null));
        d.setShelfStatus("2".equals(n.path("listStatusCode").asText(n.path("listStatus").asText(""))) ? "ON" : "OFF");
        return d;
    }
}
