package org.dromara.trustspace.phase1.impl.api;

import com.fasterxml.jackson.databind.JsonNode;
import lombok.RequiredArgsConstructor;
import org.dromara.trustspace.phase1.client.Phase1ApiClient;
import org.dromara.trustspace.phase1.dto.P1UserDTO;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 一期用户 · HTTP 读取（R12 WA；docs/14 #18）：GET /user/list（TableDataInfo SysUserVo，按 userName / phonenumber / deptId / identityId）/ GET /user/{userId}
 * <p>
 * 版本：v2.1.0  创建：AI研发（WA）  日期：2026-12-15
 * 修改记录：2026-12-15 WA 初版
 *
 * @author 蚂蚁
 */
@Component
@RequiredArgsConstructor
public class P1ApiUserReader {

    private final Phase1ApiClient client;

    public boolean enabled() {
        return client.enabled();
    }

    public List<P1UserDTO> search(String keyword, Long deptId) {
        Map<String, Object> query = new LinkedHashMap<>();
        query.put("pageNum", 1);
        query.put("pageSize", 50);
        query.put("status", "0");
        query.put("deptId", deptId);
        query.put("nickName", keyword);
        return list(query);
    }

    public List<P1UserDTO> listBySubject(String identityId) {
        Map<String, Object> query = new LinkedHashMap<>();
        query.put("pageNum", 1);
        query.put("pageSize", 200);
        query.put("status", "0");
        query.put("identityId", identityId);
        return list(query);
    }

    public P1UserDTO getById(Long userId) {
        JsonNode d = client.data(client.get("/user/" + userId, null));
        if (d == null || d.isNull()) {
            return null;
        }
        return map(d.has("user") ? d.get("user") : d);
    }

    private List<P1UserDTO> list(Map<String, Object> query) {
        List<P1UserDTO> out = new ArrayList<>();
        JsonNode arr = client.get("/user/list", query).path("rows");
        if (arr.isArray()) {
            arr.forEach(n -> out.add(map(n)));
        }
        return out;
    }

    static P1UserDTO map(JsonNode n) {
        P1UserDTO d = new P1UserDTO();
        d.setUserId(n.path("userId").asLong());
        d.setUserName(n.path("userName").asText(null));
        d.setNickName(n.path("nickName").asText(null));
        d.setPhone(n.path("phonenumber").asText(null));
        d.setDeptId(n.hasNonNull("deptId") ? n.get("deptId").asLong() : null);
        d.setDeptName(n.path("deptName").asText(n.path("dept").path("deptName").asText(null)));
        return d;
    }
}
