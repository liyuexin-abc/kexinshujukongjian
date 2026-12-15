package org.dromara.trustspace.phase1.client;

import cn.dev33.satoken.stp.StpUtil;
import cn.hutool.core.util.URLUtil;
import com.fasterxml.jackson.databind.JsonNode;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.dromara.common.core.exception.ServiceException;
import org.dromara.common.core.utils.StringUtils;
import org.dromara.common.json.utils.JsonUtils;
import org.dromara.trustspace.phase1.config.Phase1Properties;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 一期后端 HTTP 客户端（R12）：透传当前登录 token 与 clientid，统一解包 RuoYi {code,msg,data} / {code,rows,total}
 * <p>
 * 版本：v2.1.0  创建：AI研发（架构师）  日期：2026-12-15
 *
 * @author 蚂蚁
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class Phase1ApiClient {

    private final Phase1Properties props;
    private volatile HttpClient client;

    public boolean enabled() {
        return props.getApi().isEnabled() && StringUtils.isNotBlank(props.getApi().getBaseUrl());
    }

    /** GET，query 为空值自动忽略；返回整包 JSON（code 非 200 抛 ServiceException） */
    public JsonNode get(String path, Map<String, Object> query) {
        return send("GET", path, query, null);
    }

    public JsonNode post(String path, Object body) {
        return send("POST", path, null, body);
    }

    public JsonNode put(String path, Map<String, Object> query, Object body) {
        return send("PUT", path, query, body);
    }

    /** 取 data 节点（可能为 null） */
    public JsonNode data(JsonNode resp) {
        return resp == null ? null : resp.get("data");
    }

    private JsonNode send(String method, String path, Map<String, Object> query, Object body) {
        if (!enabled()) {
            throw new ServiceException("一期接口未启用（trustspace.phase1.api.enabled=false）");
        }
        String url = props.getApi().getBaseUrl() + path + buildQuery(query);
        HttpRequest.Builder b = HttpRequest.newBuilder(URI.create(url))
            .timeout(Duration.ofMillis(props.getApi().getReadTimeoutMs()))
            .header("Accept", "application/json")
            .header("clientid", props.getApi().getClientId());
        String token = currentToken();
        if (token != null) {
            b.header("Authorization", token.startsWith("Bearer ") ? token : "Bearer " + token);
        }
        String json = body == null ? "" : JsonUtils.toJsonString(body);
        if (body != null) {
            b.header("Content-Type", "application/json");
        }
        b.method(method, body == null ? HttpRequest.BodyPublishers.noBody() : HttpRequest.BodyPublishers.ofString(json));
        try {
            HttpResponse<String> resp = client().send(b.build(), HttpResponse.BodyHandlers.ofString());
            if (resp.statusCode() >= 400) {
                throw new ServiceException("一期接口 HTTP " + resp.statusCode() + "：" + method + " " + path);
            }
            JsonNode node = JsonUtils.parseObject(resp.body(), JsonNode.class);
            if (node == null) {
                throw new ServiceException("一期接口无响应体：" + path);
            }
            int code = node.path("code").asInt(200);
            if (code != 200) {
                throw new ServiceException("一期接口返回 " + code + "：" + node.path("msg").asText(path));
            }
            return node;
        } catch (IOException | InterruptedException e) {
            if (e instanceof InterruptedException) {
                Thread.currentThread().interrupt();
            }
            log.warn("[phase1] 调用一期接口失败 {} {}: {}", method, path, e.getMessage());
            throw new ServiceException("一期接口不可用：" + path);
        }
    }

    private HttpClient client() {
        if (client == null) {
            synchronized (this) {
                if (client == null) {
                    client = HttpClient.newBuilder().connectTimeout(Duration.ofMillis(props.getApi().getConnectTimeoutMs())).build();
                }
            }
        }
        return client;
    }

    private static String currentToken() {
        try {
            return StpUtil.getTokenValue();
        } catch (Exception e) {
            return null;
        }
    }

    private static String buildQuery(Map<String, Object> query) {
        if (query == null || query.isEmpty()) {
            return "";
        }
        Map<String, Object> q = new LinkedHashMap<>();
        query.forEach((k, v) -> {
            if (v != null && !(v instanceof String s && s.isBlank())) {
                q.put(k, v);
            }
        });
        if (q.isEmpty()) {
            return "";
        }
        StringBuilder sb = new StringBuilder("?");
        q.forEach((k, v) -> sb.append(URLUtil.encodeQuery(k)).append('=').append(URLUtil.encodeQuery(String.valueOf(v))).append('&'));
        sb.setLength(sb.length() - 1);
        return sb.toString();
    }
}
