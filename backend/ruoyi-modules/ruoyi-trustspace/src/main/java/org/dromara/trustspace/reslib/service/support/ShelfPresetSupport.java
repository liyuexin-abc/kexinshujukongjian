package org.dromara.trustspace.reslib.service.support;

import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import lombok.RequiredArgsConstructor;
import org.dromara.common.core.exception.ServiceException;
import org.dromara.common.core.utils.StringUtils;
import org.dromara.common.satoken.utils.LoginHelper;
import org.dromara.trustspace.common.constant.TsConstants;
import org.dromara.trustspace.common.enums.ApproveActionEnum;
import org.dromara.trustspace.common.enums.ShelfObjTypeEnum;
import org.dromara.trustspace.common.enums.SpaceStatusEnum;
import org.dromara.trustspace.common.service.ApproveLogService;
import org.dromara.trustspace.common.service.BizNoService;
import org.dromara.trustspace.common.service.TodoService;
import org.dromara.trustspace.shelf.domain.TsShelfApply;
import org.dromara.trustspace.shelf.domain.TsShelfItem;
import org.dromara.trustspace.shelf.mapper.TsShelfApplyMapper;
import org.dromara.trustspace.shelf.mapper.TsShelfItemMapper;
import org.dromara.trustspace.space.domain.TsSpace;
import org.dromara.trustspace.space.service.ITsSpaceService;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;

/**
 * 「预置到本空间」= 发起一条上架申请（PENDING）+ 在架记录置 AUDITING，后续由 W1 上架审批通过后转 ON。
 * 与 W1 共用 ts_shelf_apply / ts_shelf_item 语义，W1 的审批 Service 必须兼容本处写入的记录。
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Component
@RequiredArgsConstructor
public class ShelfPresetSupport {

    private final TsShelfApplyMapper shelfApplyMapper;
    private final TsShelfItemMapper shelfItemMapper;
    private final ITsSpaceService spaceService;
    private final BizNoService bizNoService;
    private final ApproveLogService approveLogService;
    private final TodoService todoService;

    @Transactional(rollbackFor = Exception.class)
    public Long preset(Long spaceId, ShelfObjTypeEnum type, Long objId, String objCode, String objName, String category,
                       String sourceDept, Long subjectId, String subjectName, String version, String shelfDesc) {
        TsSpace space = spaceService.getEntity(spaceId);
        if (space == null || !SpaceStatusEnum.EFFECTIVE.getCode().equals(space.getStatus())) {
            throw new ServiceException("仅已生效的空间可预置对象");
        }
        spaceService.checkAccess(spaceId);
        TsShelfItem existing = shelfItemMapper.selectOne(Wrappers.<TsShelfItem>lambdaQuery()
            .eq(TsShelfItem::getSpaceId, spaceId).eq(TsShelfItem::getObjType, type.getCode()).eq(TsShelfItem::getObjId, objId));
        if (existing != null && ("ON".equals(existing.getShelfStatus()) || "AUDITING".equals(existing.getShelfStatus()))) {
            throw new ServiceException("该" + type.getLabel() + "已在本空间上架或审批中");
        }
        boolean pendingDup = shelfApplyMapper.exists(Wrappers.<TsShelfApply>lambdaQuery()
            .eq(TsShelfApply::getSpaceId, spaceId).eq(TsShelfApply::getObjType, type.getCode()).eq(TsShelfApply::getObjId, objId)
            .eq(TsShelfApply::getAuditStatus, "PENDING"));
        if (pendingDup) {
            throw new ServiceException("已存在待审核的上架申请");
        }
        String prefix = type == ShelfObjTypeEnum.PRODUCT ? TsConstants.SeqKey.SHELF_PRODUCT : TsConstants.SeqKey.SHELF_RESOURCE;
        TsShelfApply apply = new TsShelfApply();
        apply.setApplyNo(bizNoService.nextDaily(prefix));
        apply.setSpaceId(spaceId);
        apply.setObjType(type.getCode());
        apply.setObjId(objId);
        apply.setObjCode(objCode);
        apply.setObjName(objName);
        apply.setObjCategory(StringUtils.substring(category, 0, 100));
        apply.setSourceDept(sourceDept);
        apply.setSubjectId(subjectId);
        apply.setSubjectName(subjectName);
        apply.setProductVersion(version);
        apply.setApplyType("ON");
        apply.setShelfDesc(StringUtils.isBlank(shelfDesc) ? "运营资源库预置" : StringUtils.substring(shelfDesc, 0, 300));
        apply.setApplicantId(LoginHelper.getUserId());
        apply.setApplicantName(LoginHelper.getLoginUser().getNickname());
        apply.setAuditStatus("PENDING");
        apply.setApplyTime(new Date());
        shelfApplyMapper.insert(apply);

        if (existing == null) {
            existing = new TsShelfItem();
            existing.setSpaceId(spaceId);
            existing.setObjType(type.getCode());
            existing.setObjId(objId);
        }
        existing.setObjCode(objCode);
        existing.setObjName(objName);
        existing.setSubjectId(subjectId);
        existing.setSubjectName(subjectName);
        existing.setProductVersion(version);
        existing.setShelfDesc(apply.getShelfDesc());
        existing.setShelfStatus("AUDITING");
        existing.setLastApplyId(apply.getApplyId());
        if (existing.getItemId() == null) {
            shelfItemMapper.insert(existing);
        } else {
            shelfItemMapper.updateById(existing);
        }
        approveLogService.record(TsConstants.ApproveBiz.SHELF_APPLY, apply.getApplyId(), "预置上架", ApproveActionEnum.SUBMIT,
            null, "PENDING", "来自运营资源库预置");
        todoService.createForRole(TsConstants.EndType.SPACE, spaceId, "SHELF_APPLY",
            type.getLabel() + "「" + objName + "」上架申请待审核", TsConstants.ApproveBiz.SHELF_APPLY, apply.getApplyId(),
            apply.getApplyNo(), "/space-admin/shelf/audit?applyId=" + apply.getApplyId(), "ts:shelfAudit:approve",
            "ts_admin", LoginHelper.getUserId());
        return apply.getApplyId();
    }
}
