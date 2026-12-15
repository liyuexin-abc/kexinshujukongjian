package org.dromara.trustspace.phase1.outbox;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.dromara.common.core.utils.StringUtils;
import org.dromara.common.json.utils.JsonUtils;
import org.dromara.common.satoken.utils.LoginHelper;
import org.dromara.trustspace.phase1.client.Phase1ApiClient;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.util.Date;
import java.util.List;
import java.util.Map;

/**
 * 一期写操作暂存箱 ts_p1_outbox（R12）：一期 API 未启用 / 暂不可达时暂存写请求，启用后定时回放。
 * <p>
 * 规则：二期对一期数据的任何写入（下单 / 授权角色 / 发站内信…）只允许经一期 API；本表只记录待回放请求，不直接写一期库。
 * 版本：v2.1.0  创建：AI研发（架构师）  日期：2026-12-15
 *
 * @author 蚂蚁
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class Phase1OutboxService {

    private final JdbcTemplate master;
    private final Phase1ApiClient api;

    /** 入箱，返回 outbox_id */
    public Long enqueue(String bizType, String method, String path, Object body, Long spaceId) {
        Long id = System.currentTimeMillis() * 1000 + (long) (Math.random() * 999);
        Long uid = null;
        try {
            uid = LoginHelper.getUserId();
        } catch (Exception ignore) {
        }
        master.update("insert into ts_p1_outbox (outbox_id, biz_type, http_method, api_path, body_json, space_id, status, retry_count, create_by, create_time) "
                + "values (?, ?, ?, ?, ?, ?, 'PENDING', 0, ?, ?)",
            id, bizType, method, path, body == null ? null : JsonUtils.toJsonString(body), spaceId, uid, new Date());
        log.info("[phase1-outbox] 暂存写请求 {} {} {} → #{}", bizType, method, path, id);
        return id;
    }

    /** 每 5 分钟回放一次（仅 API 启用时） */
    @Scheduled(fixedDelayString = "300000", initialDelayString = "60000")
    public void replay() {
        if (!api.enabled()) {
            return;
        }
        List<Map<String, Object>> rows = master.queryForList(
            "select outbox_id, http_method, api_path, body_json from ts_p1_outbox where status = 'PENDING' and retry_count < 10 order by create_time limit 50");
        for (Map<String, Object> r : rows) {
            Long id = ((Number) r.get("outbox_id")).longValue();
            try {
                String method = (String) r.get("http_method");
                String path = (String) r.get("api_path");
                Object body = StringUtils.isBlank((String) r.get("body_json")) ? null : JsonUtils.parseMap((String) r.get("body_json"));
                var resp = "PUT".equalsIgnoreCase(method) ? api.put(path, null, body) : api.post(path, body);
                master.update("update ts_p1_outbox set status = 'DONE', result_json = ?, done_time = ? where outbox_id = ?",
                    StringUtils.substring(resp.toString(), 0, 2000), new Date(), id);
            } catch (Exception e) {
                master.update("update ts_p1_outbox set retry_count = retry_count + 1, last_error = ?, status = case when retry_count + 1 >= 10 then 'FAILED' else 'PENDING' end where outbox_id = ?",
                    StringUtils.substring(e.getMessage(), 0, 500), id);
            }
        }
    }
}
