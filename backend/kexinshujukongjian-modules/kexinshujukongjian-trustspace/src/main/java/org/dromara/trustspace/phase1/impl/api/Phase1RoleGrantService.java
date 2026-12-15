package org.dromara.trustspace.phase1.impl.api;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.dromara.system.service.ISysRoleService;
import org.dromara.trustspace.phase1.client.Phase1ApiClient;
import org.dromara.trustspace.phase1.outbox.Phase1OutboxService;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 一期用户授权角色（R12）：sys_user_role 在一期库只读，追加角色一律经一期 PUT /user/authRole?userId=&roleIds=；API 未启用时进 outbox。
 * <p>
 * 调用方：伙伴入驻通过（授卖方 / 服务商）、空间申请通过（授空间管理员）、空间成员新增。
 * 版本：v2.1.0  创建：AI研发（架构师）  日期：2026-12-15
 *
 * @author 蚂蚁
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class Phase1RoleGrantService {

    private final ISysRoleService sysRoleService;
    private final Phase1ApiClient api;
    private final Phase1OutboxService outbox;

    /** 幂等：已含该角色则不发请求；返回是否发生了授权动作 */
    public boolean grant(Long userId, Long roleId) {
        List<Long> roleIds = new ArrayList<>(sysRoleService.selectRoleListByUserId(userId));
        if (roleIds.contains(roleId)) {
            return false;
        }
        roleIds.add(roleId);
        Map<String, Object> q = new LinkedHashMap<>();
        q.put("userId", userId);
        q.put("roleIds", roleIds.stream().map(String::valueOf).collect(Collectors.joining(",")));
        if (api.enabled()) {
            api.put("/user/authRole", q, null);
        } else {
            outbox.enqueue("USER_AUTH_ROLE", "PUT", "/user/authRole?userId=" + userId + "&roleIds=" + q.get("roleIds"), null, null);
        }
        return true;
    }
}
