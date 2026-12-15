package org.dromara.trustspace.phase1.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

/**
 * 一期接入配置 trustspace.phase1.*（R12 双数据源 / 一期 API / 登录态复用）
 * <p>
 * 版本：v2.1.0  创建：AI研发（架构师）  日期：2026-12-15
 *
 * @author 蚂蚁
 */
@Data
@Component
@ConfigurationProperties(prefix = "trustspace.phase1")
public class Phase1Properties {

    private Api api = new Api();
    private Auth auth = new Auth();

    @Data
    public static class Api {
        /** 是否启用一期 HTTP 接口（查询优先走 API、失败回退 p1 只读库；写操作只走 API，未启用时进 outbox） */
        private boolean enabled = false;
        /** 一期后端地址（含 context-path，不含末尾 /） */
        private String baseUrl = "http://localhost:8081";
        /** 一期 clientid（与前端 .env VITE_APP_CLIENT_ID 一致） */
        private String clientId = "e5cd7e4891bf95d1d19206ce24a7b32e";
        private int connectTimeoutMs = 3000;
        private int readTimeoutMs = 8000;
    }

    @Data
    public static class Auth {
        /** shared：共用 Redis + sa-token 配置；remote：未知 token 时调一期 /user/getInfo 校验并建立本地同 token 会话 */
        private String mode = "shared";
        /** 开发 / 测试环境允许二期自身登录（读 p1 sys_user 校验口令，会话写入共享 Redis）；生产应为 false，统一经一期登录 */
        private boolean localLogin = true;
    }
}
