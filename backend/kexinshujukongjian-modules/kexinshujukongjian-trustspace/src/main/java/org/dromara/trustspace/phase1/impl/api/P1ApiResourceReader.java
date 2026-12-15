package org.dromara.trustspace.phase1.impl.api;

import com.fasterxml.jackson.databind.JsonNode;
import lombok.RequiredArgsConstructor;
import org.dromara.trustspace.phase1.client.Phase1ApiClient;
import org.dromara.trustspace.phase1.dto.P1Page;
import org.dromara.trustspace.phase1.dto.P1PageQuery;
import org.dromara.trustspace.phase1.dto.P1ResourceDTO;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * 一期资源 · HTTP 读取（R12 WA；docs/14 #6）：GET /data-resource/list（TableDataInfo DataResourceVo）/ GET /data-resource/{resourceId}（R DataResourceDetailVo）
 * <p>
 * 字段映射按一期表 data_resource 列名驼峰化（apifox 原始 schema 未入库，待核对）；对不上的字段留 null。
 * 版本：v2.1.0  创建：AI研发（WA）  日期：2026-12-15
 * 修改记录：2026-12-15 WA 初版
 *
 * @author 蚂蚁
 */
@Component
@RequiredArgsConstructor
public class P1ApiResourceReader {

    private final Phase1ApiClient client;

    public boolean enabled() {
        return client.enabled();
    }

    public P1Page<P1ResourceDTO> page(P1PageQuery q) {
        Map<String, Object> query = new LinkedHashMap<>();
        query.put("pageNum", q.getPageNum());
        query.put("pageSize", q.getPageSize());
        query.put("keyword", q.getKeyword());
        query.put("industryCodes", q.getIndustryCode());
        query.put("status", "1");
        JsonNode resp = client.get("/data-resource/list", query);
        List<P1ResourceDTO> rows = new ArrayList<>();
        JsonNode arr = resp.path("rows");
        if (arr.isArray()) {
            arr.forEach(n -> rows.add(map(n)));
        }
        return P1Page.of(rows, resp.path("total").asLong(rows.size()));
    }

    public P1ResourceDTO getById(Long id) {
        JsonNode d = client.data(client.get("/data-resource/" + id, null));
        return d == null || d.isNull() ? null : map(d);
    }

    static P1ResourceDTO map(JsonNode n) {
        P1ResourceDTO d = new P1ResourceDTO();
        d.setResourceId(n.path("resourceId").asLong());
        d.setResourceCode(n.path("resourceNo").asText(null));
        d.setResourceName(n.path("resourceName").asText(null));
        d.setResourceType(resourceType(n.path("resourceFormat").asText(null)));
        d.setIndustryCode(n.path("industry").asText(null));
        d.setSourceDept(n.path("resourceOwner").asText(null));
        d.setSubjectName(n.path("resourceOwner").asText(null));
        d.setBusinessDesc(n.path("resourceAbstract").asText(null));
        d.setProviderName(n.path("contacter").asText(null));
        d.setProviderContact(n.path("contactInformation").asText(null));
        d.setSecurityLevel("1".equals(n.path("personalInformation").asText("")) ? "SENSITIVE" : "INTERNAL");
        d.setShelfStatus("1".equals(n.path("status").asText("")) ? "ON" : "OFF");
        d.setCategoryL2(n.path("catName").asText(null));
        return d;
    }

    /** 与 P1DbResourceGatewayImpl.resourceType 同口径 */
    static String resourceType(String fmt) {
        if (fmt == null) {
            return "DATASET";
        }
        String f = fmt.toLowerCase(Locale.ROOT);
        if (f.contains("api") || f.contains("接口")) {
            return "API";
        }
        if (f.contains("xls") || f.contains("csv") || f.contains("pdf") || f.contains("doc") || f.contains("文件") || f.contains("txt")) {
            return "FILE";
        }
        return "DATASET";
    }
}
