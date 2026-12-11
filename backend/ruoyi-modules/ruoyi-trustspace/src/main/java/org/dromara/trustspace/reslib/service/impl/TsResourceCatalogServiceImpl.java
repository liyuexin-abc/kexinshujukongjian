package org.dromara.trustspace.reslib.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import lombok.RequiredArgsConstructor;
import org.dromara.common.core.exception.ServiceException;
import org.dromara.common.core.utils.MapstructUtils;
import org.dromara.common.core.utils.StringUtils;
import org.dromara.common.mybatis.core.page.PageQuery;
import org.dromara.common.mybatis.core.page.TableDataInfo;
import org.dromara.common.satoken.utils.LoginHelper;
import org.dromara.trustspace.common.constant.TsConstants;
import org.dromara.trustspace.common.enums.ResApplyStatusEnum;
import org.dromara.trustspace.common.enums.ShelfObjTypeEnum;
import org.dromara.trustspace.common.service.AttachmentService;
import org.dromara.trustspace.common.service.BizNoService;
import org.dromara.trustspace.common.service.SensitiveLogService;
import org.dromara.trustspace.common.service.TodoService;
import org.dromara.trustspace.common.util.MaskUtils;
import org.dromara.trustspace.common.util.SpaceContext;
import org.dromara.trustspace.phase1.dto.P1Page;
import org.dromara.trustspace.phase1.dto.P1PageQuery;
import org.dromara.trustspace.phase1.dto.P1ResourceDTO;
import org.dromara.trustspace.phase1.gateway.Phase1ProductGateway;
import org.dromara.trustspace.phase1.gateway.Phase1ResourceGateway;
import org.dromara.trustspace.reslib.domain.TsResApply;
import org.dromara.trustspace.reslib.domain.bo.TsResApplyBo;
import org.dromara.trustspace.reslib.domain.bo.TsResourceQueryBo;
import org.dromara.trustspace.reslib.domain.vo.TsProductCardVo;
import org.dromara.trustspace.reslib.domain.vo.TsResApplyVo;
import org.dromara.trustspace.reslib.domain.vo.TsResourceCardVo;
import org.dromara.trustspace.reslib.domain.vo.TsResourceDetailVo;
import org.dromara.trustspace.reslib.mapper.TsResApplyMapper;
import org.dromara.trustspace.reslib.service.ITsProductCatalogService;
import org.dromara.trustspace.reslib.service.ITsResourceCatalogService;
import org.dromara.trustspace.reslib.service.support.ReslibEnricher;
import org.dromara.trustspace.reslib.service.support.ShelfPresetSupport;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.temporal.ChronoUnit;
import java.util.*;
import java.util.stream.Collectors;

/**
 * 数据资源目录实现：一期资源走 Gateway，二期只做访问量 / 在架 / 申请叠加
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Service
@RequiredArgsConstructor
public class TsResourceCatalogServiceImpl implements ITsResourceCatalogService {

    private static final Map<String, String> ORDER_WHITELIST = Map.of(
        "visitCount", "visit_count", "updateTime", "update_time", "resourceName", "resource_name");
    private static final Set<String> ALL_SCOPE_ROLES = Set.of("superadmin", "ts_admin", "ts_operator");
    private static final String ATTACH_FIELD = "materials";

    private final Phase1ResourceGateway resourceGateway;
    private final Phase1ProductGateway productGateway;
    private final ReslibEnricher enricher;
    private final ShelfPresetSupport presetSupport;
    private final TsResApplyMapper resApplyMapper;
    private final BizNoService bizNoService;
    private final AttachmentService attachmentService;
    private final TodoService todoService;
    private final SensitiveLogService sensitiveLogService;
    private final ITsProductCatalogService productCatalogService;

    @Override
    public TableDataInfo<TsResourceCardVo> page(TsResourceQueryBo bo, PageQuery pageQuery) {
        Long spaceId = SpaceContext.current();
        P1PageQuery q = new P1PageQuery();
        q.setPageNum(pageQuery.getPageNum() == null ? 1 : pageQuery.getPageNum());
        q.setPageSize(Math.min(pageQuery.getPageSize() == null ? 12 : pageQuery.getPageSize(), TsConstants.MAX_PAGE_SIZE));
        if (bo != null) {
            q.setKeyword(StringUtils.substring(StringUtils.trimToNull(bo.getKeyword()), 0, 50));
            q.setTypes(bo.getTypes());
            q.setCategoryL1(bo.getCategoryL1());
            q.setCategoryL2(bo.getCategoryL2());
            q.setSourceDept(bo.getSourceDept());
            q.setSecurityLevels(bo.getSecurityLevels());
            q.setDataScale(bo.getDataScale());
            q.setUpdateFrom(bo.getUpdateFrom());
            q.setUpdateTo(bo.getUpdateTo());
            if (bo.getUpdateFrom() != null && bo.getUpdateTo() != null
                && ChronoUnit.DAYS.between(bo.getUpdateFrom().toInstant(), bo.getUpdateTo().toInstant()) > TsConstants.MAX_PERIOD_DAYS) {
                throw new ServiceException("更新时间跨度不得超过 365 天");
            }
            String ob = bo.getOrderBy() == null ? null : ORDER_WHITELIST.get(bo.getOrderBy());
            // visit_count 为二期口径，一期 Gateway 不识别；此时按 update_time 取后在内存按访问量排序
            q.setOrderBy("visit_count".equals(ob) ? "update_time" : ob);
            q.setAsc(bo.getAsc());
            if (Boolean.TRUE.equals(bo.getOnShelfOnly())) {
                Set<Long> ids = enricher.onShelfIds(spaceId, ShelfObjTypeEnum.RESOURCE);
                if (ids.isEmpty()) {
                    return TableDataInfo.build(Collections.emptyList());
                }
                q.setIds(new ArrayList<>(ids));
            }
        }
        P1Page<P1ResourceDTO> p = resourceGateway.page(q);
        List<TsResourceCardVo> rows = toCards(p.getRows(), spaceId);
        if (bo != null && "visitCount".equals(bo.getOrderBy())) {
            Comparator<TsResourceCardVo> c = Comparator.comparing(v -> Optional.ofNullable(v.getVisitCount()).orElse(0L));
            rows.sort(Boolean.TRUE.equals(bo.getAsc()) ? c : c.reversed());
        }
        return new TableDataInfo<>(rows, p.getTotal());
    }

    @Override
    public List<Map<String, Object>> categoryTree() {
        return resourceGateway.categoryTree();
    }

    @Override
    public TsResourceDetailVo detail(Long resourceId) {
        P1ResourceDTO dto = resourceGateway.getById(resourceId);
        if (dto == null) {
            throw new ServiceException("资源不存在或已下架");
        }
        Long spaceId = SpaceContext.current();
        TsResourceDetailVo vo = new TsResourceDetailVo();
        copyCard(dto, vo);
        vo.setVisitCount(enricher.visitCountMap(ShelfObjTypeEnum.RESOURCE, List.of(resourceId)).getOrDefault(resourceId, 0L));
        vo.setSpaceShelfStatus(enricher.shelfStatusMap(spaceId, ShelfObjTypeEnum.RESOURCE, List.of(resourceId)).get(resourceId));
        vo.setProviderName(dto.getProviderName());
        vo.setProviderContactMasked(MaskUtils.phone(dto.getProviderContact()));
        vo.setSampleJson(dto.getSampleJson());
        vo.setFields(resourceGateway.listFields(resourceId));
        if (dto.getSubjectId() != null) {
            List<Long> pids = productGateway.listBySubject(dto.getSubjectId()).stream()
                .map(p -> p.getProductId()).limit(6).collect(Collectors.toList());
            List<TsProductCardVo> related = productCatalogService.cardsByIds(pids);
            vo.setRelatedProducts(related);
        } else {
            vo.setRelatedProducts(Collections.emptyList());
        }
        vo.setApplyRecords(applyPage(resourceId, null, limitQuery(10)).getRows());
        sensitiveLogService.visit(ShelfObjTypeEnum.RESOURCE.getCode(), resourceId, spaceId);
        return vo;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public String apply(TsResApplyBo bo) {
        P1ResourceDTO dto = resourceGateway.getById(bo.getResourceId());
        if (dto == null) {
            throw new ServiceException("资源不存在或已下架");
        }
        if (bo.getPeriodTo().isBefore(bo.getPeriodFrom())) {
            throw new ServiceException("申请结束日期不得早于开始日期");
        }
        if (ChronoUnit.MONTHS.between(bo.getPeriodFrom(), bo.getPeriodTo()) >= 12
            && !bo.getPeriodTo().equals(bo.getPeriodFrom().plusMonths(12))) {
            throw new ServiceException("申请期限最长 12 个月");
        }
        TsResApply entity = MapstructUtils.convert(bo, TsResApply.class);
        entity.setSpaceId(SpaceContext.of(bo.getSpaceId()));
        entity.setApplyNo(bizNoService.nextDaily(TsConstants.SeqKey.RES_APPLY));
        entity.setResourceName(dto.getResourceName());
        entity.setNeedConsult(Boolean.TRUE.equals(bo.getNeedConsult()) ? TsConstants.YES : TsConstants.NO);
        entity.setApplyStatus(ResApplyStatusEnum.PENDING.getCode());
        entity.setApplyTime(new Date());
        resApplyMapper.insert(entity);
        attachmentService.replace(TsConstants.AttachBiz.RES_APPLY, entity.getApplyId(), ATTACH_FIELD, bo.getAttachmentIds());
        todoService.createForRole(TsConstants.EndType.SPACE, entity.getSpaceId(), "RES_APPLY",
            "资源「" + dto.getResourceName() + "」便捷申请待处理", TsConstants.AttachBiz.RES_APPLY, entity.getApplyId(),
            entity.getApplyNo(), "/space-admin/reslib/resource?applyId=" + entity.getApplyId(), "ts:resource:apply",
            "ts_operator", LoginHelper.getUserId());
        return entity.getApplyNo();
    }

    @Override
    public TableDataInfo<TsResApplyVo> applyPage(Long resourceId, String applyStatus, PageQuery pageQuery) {
        LambdaQueryWrapper<TsResApply> lqw = Wrappers.<TsResApply>lambdaQuery()
            .eq(resourceId != null, TsResApply::getResourceId, resourceId)
            .eq(StringUtils.isNotBlank(applyStatus), TsResApply::getApplyStatus, applyStatus)
            .orderByDesc(TsResApply::getApplyTime);
        if (!isAllScope()) {
            lqw.eq(TsResApply::getCreateBy, LoginHelper.getUserId());
        }
        Page<TsResApplyVo> page = resApplyMapper.selectVoPage(pageQuery.build(), lqw);
        page.getRecords().forEach(v -> v.setContactPhone(MaskUtils.phone(v.getContactPhone())));
        return TableDataInfo.build(page);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public Long preset(Long resourceId, String shelfDesc) {
        P1ResourceDTO dto = resourceGateway.getById(resourceId);
        if (dto == null) {
            throw new ServiceException("资源不存在或已下架");
        }
        return presetSupport.preset(SpaceContext.require(), ShelfObjTypeEnum.RESOURCE, dto.getResourceId(), dto.getResourceCode(),
            dto.getResourceName(), dto.getCategoryL1() + (dto.getCategoryL2() == null ? "" : "/" + dto.getCategoryL2()),
            dto.getSourceDept(), dto.getSubjectId(), dto.getSubjectName(), null, shelfDesc);
    }

    // ------------------------------------------------------------------ private

    private List<TsResourceCardVo> toCards(List<P1ResourceDTO> dtos, Long spaceId) {
        if (dtos == null || dtos.isEmpty()) {
            return new ArrayList<>();
        }
        List<Long> ids = dtos.stream().map(P1ResourceDTO::getResourceId).collect(Collectors.toList());
        Map<Long, Long> visits = enricher.visitCountMap(ShelfObjTypeEnum.RESOURCE, ids);
        Map<Long, String> shelf = enricher.shelfStatusMap(spaceId, ShelfObjTypeEnum.RESOURCE, ids);
        List<TsResourceCardVo> out = new ArrayList<>(dtos.size());
        for (P1ResourceDTO d : dtos) {
            TsResourceCardVo v = new TsResourceCardVo();
            copyCard(d, v);
            v.setVisitCount(visits.getOrDefault(d.getResourceId(), 0L));
            v.setSpaceShelfStatus(shelf.get(d.getResourceId()));
            out.add(v);
        }
        return out;
    }

    private void copyCard(P1ResourceDTO d, TsResourceCardVo v) {
        v.setResourceId(d.getResourceId());
        v.setResourceCode(d.getResourceCode());
        v.setResourceName(d.getResourceName());
        v.setResourceType(d.getResourceType());
        v.setCategoryL1(d.getCategoryL1());
        v.setCategoryL2(d.getCategoryL2());
        v.setIndustryCode(d.getIndustryCode());
        v.setSourceDept(d.getSourceDept());
        v.setSubjectId(d.getSubjectId());
        v.setSubjectName(d.getSubjectName());
        v.setBusinessDesc(d.getBusinessDesc());
        v.setUpdateFreq(d.getUpdateFreq());
        v.setDataScale(d.getDataScale());
        v.setDataScaleDesc(d.getDataScaleDesc());
        v.setSecurityLevel(d.getSecurityLevel());
        v.setUpdateTime(d.getUpdateTime());
    }

    private boolean isAllScope() {
        return LoginHelper.getLoginUser().getRoles().stream().anyMatch(r -> ALL_SCOPE_ROLES.contains(r.getRoleKey()));
    }

    private PageQuery limitQuery(int size) {
        return new PageQuery(size, 1);
    }
}
