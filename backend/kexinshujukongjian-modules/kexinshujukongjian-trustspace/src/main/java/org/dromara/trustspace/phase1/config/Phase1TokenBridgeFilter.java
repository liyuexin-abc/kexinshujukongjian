package org.dromara.trustspace.phase1.config;

import cn.dev33.satoken.stp.StpUtil;
import cn.dev33.satoken.stp.parameter.SaLoginParameter;
import com.fasterxml.jackson.databind.JsonNode;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.dromara.common.core.domain.model.LoginUser;
import org.dromara.common.core.utils.StringUtils;
import org.dromara.common.satoken.utils.LoginHelper;
import org.dromara.trustspace.phase1.client.Phase1ApiClient;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.HashSet;
import java.util.Set;

/**
 * 一期登录态桥接（R12，docs/13 D1 方案 B：trustspace.phase1.auth.mode=remote）
 * <p>
 * 二期收到携带一期 token 但本地无会话的请求时，调一期 GET /user/getInfo 校验，成功则以同一 token 值在本地建立会话（角色 / 权限随一期返回）。
 * shared 模式（默认，共用 Redis）下本过滤器不做任何事。
 * 版本：v2.1.0  创建：AI研发（架构师）  日期：2026-12-15
 *
 * @author 蚂蚁
 */
@Slf4j
@Component
@Order(-50)
@RequiredArgsConstructor
public class Phase1TokenBridgeFilter extends OncePerRequestFilter {

    private final Phase1Properties props;
    private final Phase1ApiClient api;

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        return !"remote".equalsIgnoreCase(props.getAuth().getMode()) || !api.enabled();
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain) throws ServletException, IOException {
        try {
            String raw = request.getHeader("Authorization");
            if (StringUtils.isNotBlank(raw) && !StpUtil.isLogin()) {
                String token = raw.startsWith("Bearer ") ? raw.substring(7) : raw;
                bridge(token);
            }
        } catch (Exception e) {
            log.debug("[phase1] token 桥接跳过：{}", e.getMessage());
        }
        chain.doFilter(request, response);
    }

    private void bridge(String token) {
        JsonNode info = api.data(api.get("/user/getInfo", null));
        if (info == null || info.path("user").isMissingNode()) {
            return;
        }
        JsonNode u = info.path("user");
        LoginUser lu = new LoginUser();
        lu.setUserId(u.path("userId").asLong());
        lu.setDeptId(u.path("deptId").isNull() ? null : u.path("deptId").asLong());
        lu.setDeptName(u.path("deptName").asText(null));
        lu.setUsername(u.path("userName").asText());
        lu.setNickname(u.path("nickName").asText());
        lu.setUserType("sys_user");
        lu.setClientKey("pc");
        lu.setDeviceType("pc");
        Set<String> roles = new HashSet<>();
        info.path("roles").forEach(r -> roles.add(r.asText()));
        Set<String> perms = new HashSet<>();
        info.path("permissions").forEach(p -> perms.add(p.asText()));
        lu.setRolePermission(roles);
        lu.setMenuPermission(perms);
        SaLoginParameter param = new SaLoginParameter().setToken(token).setDeviceType("pc");
        LoginHelper.login(lu, param);
        log.info("[phase1] 已桥接一期登录态 user={}", lu.getUsername());
    }
}
