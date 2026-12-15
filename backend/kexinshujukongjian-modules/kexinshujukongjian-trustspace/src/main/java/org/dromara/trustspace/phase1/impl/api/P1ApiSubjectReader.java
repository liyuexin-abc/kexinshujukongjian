package org.dromara.trustspace.phase1.impl.api;

import com.fasterxml.jackson.databind.JsonNode;
import lombok.RequiredArgsConstructor;
import org.dromara.common.core.utils.StringUtils;
import org.dromara.trustspace.phase1.client.Phase1ApiClient;
import org.dromara.trustspace.phase1.dto.P1Page;
import org.dromara.trustspace.phase1.dto.P1PageQuery;
import org.dromara.trustspace.phase1.dto.P1SubjectDTO;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 一期主体 · HTTP 读取（R12 WA；docs/14 #3）：GET /connConnector/certifiedSubjectOptions（R List RemoteCertifiedSubjectOptionVo，已认证主体下拉，不分页）
 * / GET /bill/subjectInfo?sellerCompanyNo=（R BillSubjectInfoVo，主体信息）
 * <p>
 * 下拉接口不分页：内存按关键字过滤 + 切页；主体 ID 取 applyId（缺失时取 id / identityId 数字部分）。详情需 identityId，而二期 subjectId=apply_id →
 * getById 经 p1 查 identity_id 后再调 API（由 P1DbSubjectGatewayImpl 传入）。
 * 版本：v2.1.0  创建：AI研发（WA）  日期：2026-12-15
 * 修改记录：2026-12-15 WA 初版
 *
 * @author 蚂蚁
 */
@Component
@RequiredArgsConstructor
public class P1ApiSubjectReader {

    private final Phase1ApiClient client;

    public boolean enabled() {
        return client.enabled();
    }

    public P1Page<P1SubjectDTO> page(P1PageQuery q) {
        JsonNode d = client.data(client.get("/connConnector/certifiedSubjectOptions", null));
        List<P1SubjectDTO> all = new ArrayList<>();
        if (d != null && d.isArray()) {
            d.forEach(n -> all.add(map(n)));
        }
        List<P1SubjectDTO> f = all.stream()
            .filter(s -> StringUtils.isBlank(q.getKeyword()) || StringUtils.contains(s.getSubjectName(), q.getKeyword()) || StringUtils.contains(s.getCreditCode(), q.getKeyword()))
            .filter(s -> q.getIds() == null || q.getIds().isEmpty() || q.getIds().contains(s.getSubjectId()))
            .filter(s -> q.getTypes() == null || q.getTypes().isEmpty() || q.getTypes().contains(s.getSubjectType()))
            .collect(Collectors.toList());
        int from = Math.min((q.getPageNum() - 1) * q.getPageSize(), f.size());
        return P1Page.of(f.subList(from, Math.min(from + q.getPageSize(), f.size())), f.size());
    }

    public P1SubjectDTO getByIdentity(String identityId) {
        Map<String, Object> query = new LinkedHashMap<>();
        query.put("sellerCompanyNo", identityId);
        JsonNode d = client.data(client.get("/bill/subjectInfo", query));
        return d == null || d.isNull() ? null : map(d);
    }

    static P1SubjectDTO map(JsonNode n) {
        P1SubjectDTO d = new P1SubjectDTO();
        JsonNode id = n.has("applyId") ? n.get("applyId") : n.get("id");
        if (id != null && id.canConvertToLong()) {
            d.setSubjectId(id.asLong());
        } else {
            String ident = n.path("identityId").asText("");
            d.setSubjectId(ident.matches("ID\\d+") ? Long.parseLong(ident.substring(2)) : null);
        }
        d.setSubjectName(StringUtils.defaultIfBlank(n.path("orgName").asText(null), StringUtils.defaultIfBlank(n.path("subjectName").asText(null), n.path("label").asText(null))));
        d.setCreditCode(n.path("creditCode").asText(null));
        boolean prov = "1".equals(n.path("providerCertified").asText(""));
        boolean serv = "1".equals(n.path("serviceCertified").asText(""));
        d.setSubjectType(serv && !prov ? "DATA_SERVICE" : prov ? "DATA_TRADER" : "THIRD_PARTY");
        d.setIndustryName(n.path("industryType").asText(null));
        d.setLegalPerson(n.path("legalRepName").asText(null));
        d.setContactName(n.path("legalRepName").asText(null));
        d.setContactPhone(n.path("legalRepPhone").asText(null));
        d.setIntro(n.path("companyText").asText(null));
        return d;
    }
}
