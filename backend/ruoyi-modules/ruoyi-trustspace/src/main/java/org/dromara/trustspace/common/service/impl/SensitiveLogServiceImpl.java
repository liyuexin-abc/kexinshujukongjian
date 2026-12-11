package org.dromara.trustspace.common.service.impl;

import lombok.RequiredArgsConstructor;
import org.dromara.common.core.utils.ServletUtils;
import org.dromara.common.core.utils.ip.AddressUtils;
import org.dromara.common.satoken.utils.LoginHelper;
import org.dromara.trustspace.common.domain.TsSensitiveViewLog;
import org.dromara.trustspace.common.domain.TsVisitLog;
import org.dromara.trustspace.common.mapper.TsSensitiveViewLogMapper;
import org.dromara.trustspace.common.mapper.TsVisitLogMapper;
import org.dromara.trustspace.common.service.SensitiveLogService;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

import java.util.Date;

/**
 * 敏感留痕 / 访问埋点 实现（埋点异步写入）
 * <p>
 * 版本：v2.0.0-m0  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Service
@RequiredArgsConstructor
public class SensitiveLogServiceImpl implements SensitiveLogService {

    private final TsSensitiveViewLogMapper viewLogMapper;
    private final TsVisitLogMapper visitLogMapper;

    @Override
    public void record(String action, String objType, Long objId, String fieldName, Long spaceId, String remark) {
        TsSensitiveViewLog log = new TsSensitiveViewLog();
        log.setAction(action);
        log.setObjType(objType);
        log.setObjId(objId);
        log.setFieldName(fieldName);
        log.setSpaceId(spaceId);
        log.setUserId(LoginHelper.getUserId());
        log.setUserName(LoginHelper.getLoginUser().getNickname());
        log.setViewIp(safeIp());
        log.setViewTime(new Date());
        log.setRemark(remark);
        viewLogMapper.insert(log);
    }

    @Override
    @Async
    public void visit(String objType, Long objId, Long spaceId) {
        TsVisitLog log = new TsVisitLog();
        log.setObjType(objType);
        log.setObjId(objId);
        log.setSpaceId(spaceId);
        log.setUserId(LoginHelper.isLogin() ? LoginHelper.getUserId() : null);
        log.setVisitIp(safeIp());
        log.setVisitTime(new Date());
        visitLogMapper.insert(log);
    }

    private String safeIp() {
        try {
            return ServletUtils.getClientIP();
        } catch (Exception e) {
            return null;
        }
    }
}
