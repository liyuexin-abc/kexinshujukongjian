package org.dromara.trustspace.space.service.impl;

import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import lombok.RequiredArgsConstructor;
import org.dromara.common.core.exception.ServiceException;
import org.dromara.common.core.service.OssService;
import org.dromara.common.core.utils.StringUtils;
import org.dromara.common.satoken.utils.LoginHelper;
import org.dromara.trustspace.common.enums.SpaceStatusEnum;
import org.dromara.trustspace.space.domain.TsSpace;
import org.dromara.trustspace.space.domain.TsSpacePortalBanner;
import org.dromara.trustspace.space.domain.TsSpacePortalConfig;
import org.dromara.trustspace.space.domain.TsSpacePortalRecommend;
import org.dromara.trustspace.space.domain.TsSpacePortalRecommendObj;
import org.dromara.trustspace.space.domain.bo.TsPortalConfigBo;
import org.dromara.trustspace.space.domain.vo.TsPortalConfigVo;
import org.dromara.trustspace.space.domain.vo.TsSpaceTemplateVo;
import org.dromara.trustspace.space.mapper.TsSpacePortalBannerMapper;
import org.dromara.trustspace.space.mapper.TsSpacePortalConfigMapper;
import org.dromara.trustspace.space.mapper.TsSpacePortalRecommendMapper;
import org.dromara.trustspace.space.mapper.TsSpacePortalRecommendObjMapper;
import org.dromara.trustspace.phase1.dto.P1ProductDTO;
import org.dromara.trustspace.phase1.gateway.Phase1ProductGateway;
import org.dromara.trustspace.space.service.ITsPortalConfigService;
import org.dromara.trustspace.space.service.ITsSpaceService;
import org.dromara.trustspace.space.service.ITsSpaceTemplateService;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import com.baomidou.dynamic.datasource.annotation.DSTransactional;

import java.util.*;
import java.util.stream.Collectors;

/**
 * 门户配置实现：配置 + Banner（≤5，全量替换，顺序即 sort_no）+ 推荐伙伴（≤6，全量替换）
 * <p>
 * 伙伴名称 / Logo 只读取 ts_partner（W3 实体未落地前经 JdbcTemplate 只读，不写）。
 * 修改记录：2026-12-14 架构师 E-10 推荐产品 / 推荐方案（ts_space_portal_recommend_obj，各 ≤6，在架 / 已发布校验）
 * 版本：v2.0.0-m1  创建：AI研发（W1）  日期：2026-12-11
 *
 * @author 蚂蚁
 */
@Service
@RequiredArgsConstructor
public class TsPortalConfigServiceImpl implements ITsPortalConfigService {

    private static final int MAX_BANNER = 5;
    private static final int MAX_RECOMMEND = 6;

    private final TsSpacePortalConfigMapper configMapper;
    private final TsSpacePortalBannerMapper bannerMapper;
    private final TsSpacePortalRecommendMapper recommendMapper;
    private final TsSpacePortalRecommendObjMapper recommendObjMapper;
    private final Phase1ProductGateway productGateway;
    private final ITsSpaceService spaceService;
    private final ITsSpaceTemplateService templateService;
    private final OssService ossService;
    private final JdbcTemplate jdbcTemplate;

    @Override
    public TsPortalConfigVo get(Long spaceId) {
        TsSpace space = requireSpace(spaceId);
        spaceService.checkAccess(spaceId);
        TsSpacePortalConfig cfg = configMapper.selectOne(Wrappers.<TsSpacePortalConfig>lambdaQuery().eq(TsSpacePortalConfig::getSpaceId, spaceId));
        TsPortalConfigVo vo = new TsPortalConfigVo();
        vo.setSpaceId(spaceId);
        vo.setSpaceName(space.getSpaceName());
        vo.setSpaceCode(space.getSpaceCode());
        vo.setIndustryCode(space.getIndustryCode());
        vo.setSpaceStatus(space.getStatus());
        vo.setPortalUrl(space.getPortalUrl());
        vo.setEditable(SpaceStatusEnum.EFFECTIVE.getCode().equals(space.getStatus()));
        if (cfg != null) {
            vo.setConfigId(cfg.getConfigId());
            vo.setPortalTitle(cfg.getPortalTitle());
            vo.setLogoOssId(cfg.getLogoOssId());
            vo.setThemeColor(cfg.getThemeColor());
            vo.setSlogan(cfg.getSlogan());
            vo.setIntro(cfg.getIntro());
            vo.setColumnsJson(cfg.getColumnsJson());
            vo.setPublishTime(cfg.getPublishTime());
            vo.setUpdateTime(cfg.getUpdateTime());
        } else {
            // 未初始化：按模板默认值回显（不落库）
            TsSpaceTemplateVo tpl = templateService.getByCode(StringUtils.isNotBlank(space.getTemplateCode()) ? space.getTemplateCode() : space.getIndustryCode());
            vo.setPortalTitle(space.getSpaceName());
            vo.setThemeColor(space.getThemeColor());
            vo.setIntro(space.getIntro());
            vo.setColumnsJson(tpl == null ? null : tpl.getDefaultColumns());
        }
        vo.setLogoUrl(ossUrl(vo.getLogoOssId()));
        // Banner
        List<TsSpacePortalBanner> banners = bannerMapper.selectList(Wrappers.<TsSpacePortalBanner>lambdaQuery()
            .eq(TsSpacePortalBanner::getSpaceId, spaceId).orderByAsc(TsSpacePortalBanner::getSortNo).orderByAsc(TsSpacePortalBanner::getBannerId));
        List<TsPortalConfigVo.BannerVo> bannerVos = new ArrayList<>();
        for (TsSpacePortalBanner b : banners) {
            TsPortalConfigVo.BannerVo bv = new TsPortalConfigVo.BannerVo();
            bv.setBannerId(b.getBannerId());
            bv.setOssId(b.getOssId());
            bv.setUrl(ossUrl(b.getOssId()));
            bv.setTitle(b.getTitle());
            bv.setLinkUrl(b.getLinkUrl());
            bv.setSortNo(b.getSortNo());
            bannerVos.add(bv);
        }
        vo.setBanners(bannerVos);
        // 推荐伙伴
        List<TsSpacePortalRecommend> recs = recommendMapper.selectList(Wrappers.<TsSpacePortalRecommend>lambdaQuery()
            .eq(TsSpacePortalRecommend::getSpaceId, spaceId).orderByAsc(TsSpacePortalRecommend::getSortNo));
        vo.setRecommends(toRecommendVos(recs));
        // E-10：推荐产品 / 推荐方案
        vo.setRecommendProducts(listRecommendObjs(spaceId, "PRODUCT"));
        vo.setRecommendSolutions(listRecommendObjs(spaceId, "SOLUTION"));
        return vo;
    }

    @Override
    @DSTransactional(rollbackFor = Exception.class)
    public void save(Long spaceId, TsPortalConfigBo bo) {
        TsSpace space = requireEditable(spaceId);
        if (bo.getBanners() != null && bo.getBanners().size() > MAX_BANNER) {
            throw new ServiceException("Banner 最多 " + MAX_BANNER + " 张");
        }
        if (bo.getRecommendPartnerIds() != null && bo.getRecommendPartnerIds().stream().distinct().count() > MAX_RECOMMEND) {
            throw new ServiceException("推荐伙伴最多 " + MAX_RECOMMEND + " 个");
        }
        if (bo.getRecommendProductIds() != null && bo.getRecommendProductIds().stream().distinct().count() > MAX_RECOMMEND) {
            throw new ServiceException("推荐产品最多 " + MAX_RECOMMEND + " 个");
        }
        if (bo.getRecommendSolutionIds() != null && bo.getRecommendSolutionIds().stream().distinct().count() > MAX_RECOMMEND) {
            throw new ServiceException("推荐方案最多 " + MAX_RECOMMEND + " 个");
        }
        TsSpacePortalConfig cfg = configMapper.selectOne(Wrappers.<TsSpacePortalConfig>lambdaQuery().eq(TsSpacePortalConfig::getSpaceId, spaceId));
        boolean isNew = cfg == null;
        if (isNew) {
            cfg = new TsSpacePortalConfig();
            cfg.setSpaceId(spaceId);
        }
        cfg.setPortalTitle(bo.getPortalTitle().trim());
        cfg.setLogoOssId(bo.getLogoOssId());
        cfg.setThemeColor(StringUtils.isNotBlank(bo.getThemeColor()) ? bo.getThemeColor().toUpperCase() : space.getThemeColor());
        cfg.setSlogan(StringUtils.trimToNull(bo.getSlogan()));
        cfg.setIntro(StringUtils.trimToNull(bo.getIntro()));
        cfg.setColumnsJson(StringUtils.trimToNull(bo.getColumnsJson()));
        if (isNew) {
            cfg.setPublishTime(new Date());
            configMapper.insert(cfg);
        } else {
            configMapper.updateById(cfg);
        }
        // 主题色同步到空间（门户派生 CSS 变量取 space.themeColor）
        if (StringUtils.isNotBlank(cfg.getThemeColor()) && !cfg.getThemeColor().equalsIgnoreCase(space.getThemeColor())) {
            TsSpace upd = new TsSpace();
            upd.setSpaceId(spaceId);
            upd.setThemeColor(cfg.getThemeColor());
            jdbcTemplate.update("update ts_space set theme_color = ?, update_by = ?, update_time = now() where space_id = ?",
                cfg.getThemeColor(), LoginHelper.getUserId(), spaceId);
        }
        // Banner 全量替换
        if (bo.getBanners() != null) {
            bannerMapper.delete(Wrappers.<TsSpacePortalBanner>lambdaQuery().eq(TsSpacePortalBanner::getSpaceId, spaceId));
            int i = 0;
            for (TsPortalConfigBo.BannerItem it : bo.getBanners()) {
                if (it == null || it.getOssId() == null) {
                    throw new ServiceException("第 " + (i + 1) + " 张 Banner 缺少图片");
                }
                TsSpacePortalBanner b = new TsSpacePortalBanner();
                b.setSpaceId(spaceId);
                b.setOssId(it.getOssId());
                b.setTitle(StringUtils.trimToNull(it.getTitle()));
                b.setLinkUrl(StringUtils.trimToNull(it.getLinkUrl()));
                b.setSortNo(++i);
                b.setCreateBy(LoginHelper.getUserId());
                b.setCreateTime(new Date());
                bannerMapper.insert(b);
            }
        }
        // 推荐伙伴全量替换
        if (bo.getRecommendPartnerIds() != null) {
            List<Long> ids = bo.getRecommendPartnerIds().stream().filter(Objects::nonNull).distinct().collect(Collectors.toList());
            if (!ids.isEmpty()) {
                String in = ids.stream().map(String::valueOf).collect(Collectors.joining(","));
                Integer cnt = jdbcTemplate.queryForObject(
                    "select count(1) from ts_partner where del_flag = '0' and space_id = ? and partner_id in (" + in + ")", Integer.class, spaceId);
                if (cnt == null || cnt != ids.size()) {
                    throw new ServiceException("推荐伙伴须为本空间内的有效伙伴");
                }
            }
            recommendMapper.delete(Wrappers.<TsSpacePortalRecommend>lambdaQuery().eq(TsSpacePortalRecommend::getSpaceId, spaceId));
            int i = 0;
            for (Long pid : ids) {
                TsSpacePortalRecommend r = new TsSpacePortalRecommend();
                r.setSpaceId(spaceId);
                r.setPartnerId(pid);
                r.setSortNo(++i);
                r.setCreateBy(LoginHelper.getUserId());
                r.setCreateTime(new Date());
                recommendMapper.insert(r);
            }
        }
        // E-10：推荐产品（须本空间在架）/ 推荐方案（须已发布），各自全量替换
        if (bo.getRecommendProductIds() != null) {
            replaceRecommendObjs(spaceId, "PRODUCT", bo.getRecommendProductIds(),
                "select count(1) from ts_shelf_item where space_id = ? and obj_type = 'PRODUCT' and shelf_status = 'ON' and obj_id in (%s)", "推荐产品须为本空间在架的数据产品");
        }
        if (bo.getRecommendSolutionIds() != null) {
            replaceRecommendObjs(spaceId, "SOLUTION", bo.getRecommendSolutionIds(),
                "select count(1) from ts_solution where del_flag = '0' and publish_status = 'PUBLISHED' and solution_id in (%s) and ? = ?", "推荐方案须为已发布的场景方案");
        }
    }

    /** E-10：按类型全量替换推荐对象；checkSql 第一个 ? 绑定 spaceId（方案不限空间，SQL 用 ? = ? 占位保持参数形状一致） */
    private void replaceRecommendObjs(Long spaceId, String objType, List<Long> rawIds, String checkSql, String errMsg) {
        List<Long> ids = rawIds.stream().filter(Objects::nonNull).distinct().collect(Collectors.toList());
        if (!ids.isEmpty()) {
            String in = ids.stream().map(String::valueOf).collect(Collectors.joining(","));
            Integer cnt = "SOLUTION".equals(objType)
                ? jdbcTemplate.queryForObject(String.format(checkSql, in), Integer.class, 1, 1)
                : jdbcTemplate.queryForObject(String.format(checkSql, in), Integer.class, spaceId);
            if (cnt == null || cnt != ids.size()) {
                throw new ServiceException(errMsg);
            }
        }
        recommendObjMapper.delete(Wrappers.<TsSpacePortalRecommendObj>lambdaQuery()
            .eq(TsSpacePortalRecommendObj::getSpaceId, spaceId).eq(TsSpacePortalRecommendObj::getObjType, objType));
        int i = 0;
        for (Long id : ids) {
            TsSpacePortalRecommendObj r = new TsSpacePortalRecommendObj();
            r.setSpaceId(spaceId);
            r.setObjType(objType);
            r.setObjId(id);
            r.setSortNo(++i);
            r.setCreateBy(LoginHelper.getUserId());
            r.setCreateTime(new Date());
            recommendObjMapper.insert(r);
        }
    }

    /** E-10：推荐对象列表（带名称 / 有效性），供配置页与门户复用 */
    @Override
    public List<TsPortalConfigVo.RecommendObjVo> listRecommendObjs(Long spaceId, String objType) {
        List<TsSpacePortalRecommendObj> recs = recommendObjMapper.selectList(Wrappers.<TsSpacePortalRecommendObj>lambdaQuery()
            .eq(TsSpacePortalRecommendObj::getSpaceId, spaceId).eq(TsSpacePortalRecommendObj::getObjType, objType)
            .orderByAsc(TsSpacePortalRecommendObj::getSortNo));
        if (recs.isEmpty()) {
            return Collections.emptyList();
        }
        List<Long> ids = recs.stream().map(TsSpacePortalRecommendObj::getObjId).collect(Collectors.toList());
        Map<Long, String[]> info = new HashMap<>();
        Set<Long> valid = new HashSet<>();
        String in = ids.stream().map(String::valueOf).collect(Collectors.joining(","));
        if ("PRODUCT".equals(objType)) {
            Map<Long, P1ProductDTO> pm = productGateway.mapByIds(ids);
            pm.forEach((k, v) -> info.put(k, new String[]{v.getProductName(), v.getSubjectName()}));
            for (Map<String, Object> row : jdbcTemplate.queryForList(
                "select obj_id from ts_shelf_item where space_id = ? and obj_type = 'PRODUCT' and shelf_status = 'ON' and obj_id in (" + in + ")", spaceId)) {
                valid.add(((Number) row.get("obj_id")).longValue());
            }
        } else {
            for (Map<String, Object> row : jdbcTemplate.queryForList(
                "select s.solution_id, s.solution_name, s.publish_status, sp.space_name from ts_solution s left join ts_space sp on sp.space_id = s.space_id where s.del_flag = '0' and s.solution_id in (" + in + ")")) {
                long id = ((Number) row.get("solution_id")).longValue();
                info.put(id, new String[]{(String) row.get("solution_name"), (String) row.get("space_name")});
                if ("PUBLISHED".equals(row.get("publish_status"))) {
                    valid.add(id);
                }
            }
        }
        List<TsPortalConfigVo.RecommendObjVo> out = new ArrayList<>();
        for (TsSpacePortalRecommendObj r : recs) {
            TsPortalConfigVo.RecommendObjVo v = new TsPortalConfigVo.RecommendObjVo();
            v.setObjType(objType);
            v.setObjId(r.getObjId());
            v.setSortNo(r.getSortNo());
            String[] n = info.get(r.getObjId());
            v.setObjName(n == null ? (("PRODUCT".equals(objType) ? "产品 #" : "方案 #") + r.getObjId()) : n[0]);
            v.setSubName(n == null ? null : n[1]);
            v.setValid(valid.contains(r.getObjId()));
            out.add(v);
        }
        return out;
    }

    @Override
    @DSTransactional(rollbackFor = Exception.class)
    public void publish(Long spaceId) {
        requireEditable(spaceId);
        TsSpacePortalConfig cfg = configMapper.selectOne(Wrappers.<TsSpacePortalConfig>lambdaQuery().eq(TsSpacePortalConfig::getSpaceId, spaceId));
        if (cfg == null) {
            throw new ServiceException("请先保存门户配置");
        }
        cfg.setPublishTime(new Date());
        configMapper.updateById(cfg);
        jdbcTemplate.update("update ts_space set progress_portal = '1' where space_id = ?", spaceId);
    }

    // ------------------------------------------------------------------ private

    private TsSpace requireSpace(Long spaceId) {
        if (spaceId == null) {
            throw new ServiceException("请先选择空间");
        }
        TsSpace space = spaceService.getEntity(spaceId);
        if (space == null) {
            throw new ServiceException("子空间不存在");
        }
        return space;
    }

    private TsSpace requireEditable(Long spaceId) {
        TsSpace space = requireSpace(spaceId);
        spaceService.checkAccess(spaceId);
        if (!SpaceStatusEnum.EFFECTIVE.getCode().equals(space.getStatus())) {
            throw new ServiceException("空间已停用，门户配置只读");
        }
        return space;
    }

    private String ossUrl(Long ossId) {
        if (ossId == null) {
            return null;
        }
        try {
            String url = ossService.selectUrlByIds(String.valueOf(ossId));
            return StringUtils.isBlank(url) ? null : url;
        } catch (Exception e) {
            return null;
        }
    }

    private List<TsPortalConfigVo.RecommendVo> toRecommendVos(List<TsSpacePortalRecommend> recs) {
        if (recs.isEmpty()) {
            return Collections.emptyList();
        }
        String in = recs.stream().map(r -> String.valueOf(r.getPartnerId())).collect(Collectors.joining(","));
        Map<Long, Map<String, Object>> partners = new HashMap<>();
        for (Map<String, Object> row : jdbcTemplate.queryForList(
            "select partner_id, partner_name, display_name, logo_oss_id, partner_level from ts_partner where partner_id in (" + in + ")")) {
            partners.put(((Number) row.get("partner_id")).longValue(), row);
        }
        List<TsPortalConfigVo.RecommendVo> out = new ArrayList<>();
        for (TsSpacePortalRecommend r : recs) {
            TsPortalConfigVo.RecommendVo rv = new TsPortalConfigVo.RecommendVo();
            rv.setPartnerId(r.getPartnerId());
            rv.setSortNo(r.getSortNo());
            Map<String, Object> p = partners.get(r.getPartnerId());
            if (p != null) {
                rv.setPartnerName((String) p.get("partner_name"));
                rv.setDisplayName((String) p.get("display_name"));
                rv.setLogoOssId(p.get("logo_oss_id") == null ? null : ((Number) p.get("logo_oss_id")).longValue());
                rv.setPartnerLevel((String) p.get("partner_level"));
            }
            out.add(rv);
        }
        return out;
    }
}
