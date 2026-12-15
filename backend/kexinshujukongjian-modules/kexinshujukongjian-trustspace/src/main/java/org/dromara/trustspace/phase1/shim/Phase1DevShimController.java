package org.dromara.trustspace.phase1.shim;

import org.dromara.common.core.domain.R;
import org.dromara.common.satoken.utils.LoginHelper;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 一期前端框架件在「无一期后端」环境下的占位接口（R12 开发 / CI 专用）
 * <p>
 * 一期 DataTradePlatform / DataTradePortal 的 permission.ts 路由守卫登录后会调一期后端
 * GET /data-trade/user/status（enrollType 认证状态）与 GET /data-trade/companyAuthApply/needSupply（企业信息是否待补充）。
 * 沙盒 / CI 用二期后端代替一期后端提供 登录 / getRouters / 字典 时这两条会 404（一期代码已 try/catch，但 E2E「请求异常 0」门禁无法达成）。
 * 本控制器仅在 trustspace.phase1.dev-shim=true（application-dev.yml）时注册，返回「已认证 / 无需补充」；测试 / 生产由一期后端真实提供，本类不生效。
 * 版本：v1.0  创建：AI研发（架构师）  日期：2026-12-15
 * 修改记录：v1.0 2026-12-15 新建（WC 回报：一期守卫调用二期后端不存在的接口）
 *
 * @author 蚂蚁
 */
@RestController
@RequestMapping("/data-trade")
@ConditionalOnProperty(prefix = "trustspace.phase1", name = "dev-shim", havingValue = "true")
public class Phase1DevShimController {

    /** 一期 enrollType：'0' 已认证（APPROVED） */
    @GetMapping("/user/status")
    public R<Map<String, Object>> userStatus() {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("userId", LoginHelper.getUserId());
        m.put("userName", LoginHelper.getUsername());
        m.put("nickName", LoginHelper.getUsername());
        m.put("userType", "sys_user");
        m.put("email", "");
        m.put("avatar", null);
        m.put("enrollType", "0");
        return R.ok(m);
    }

    @GetMapping("/companyAuthApply/needSupply")
    public R<Map<String, Object>> needSupply() {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("needSupply", false);
        m.put("applyId", null);
        return R.ok(m);
    }
}
