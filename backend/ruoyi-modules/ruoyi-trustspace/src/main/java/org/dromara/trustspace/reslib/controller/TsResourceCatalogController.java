package org.dromara.trustspace.reslib.controller;

import cn.dev33.satoken.annotation.SaCheckPermission;
import jakarta.validation.constraints.NotNull;
import lombok.RequiredArgsConstructor;
import org.dromara.common.core.domain.R;
import org.dromara.common.idempotent.annotation.RepeatSubmit;
import org.dromara.common.log.annotation.Log;
import org.dromara.common.log.enums.BusinessType;
import org.dromara.common.mybatis.core.page.PageQuery;
import org.dromara.common.mybatis.core.page.TableDataInfo;
import org.dromara.common.web.core.BaseController;
import org.dromara.trustspace.reslib.domain.bo.TsResApplyBo;
import org.dromara.trustspace.reslib.domain.bo.TsResourceQueryBo;
import org.dromara.trustspace.reslib.domain.vo.TsResApplyVo;
import org.dromara.trustspace.reslib.domain.vo.TsResourceCardVo;
import org.dromara.trustspace.reslib.domain.vo.TsResourceDetailVo;
import org.dromara.trustspace.reslib.service.ITsResourceCatalogService;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * 运营资源库 · 数据资源目录（P08 目录 / P09 详情与便捷申请）
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Validated
@RequiredArgsConstructor
@RestController
@RequestMapping("/trustspace/reslib/resource")
public class TsResourceCatalogController extends BaseController {

    private final ITsResourceCatalogService service;

    /** 资源目录（卡片分页，默认 12 条，上限 100） */
    @SaCheckPermission("ts:resource:query")
    @GetMapping("/list")
    public TableDataInfo<TsResourceCardVo> list(TsResourceQueryBo bo, PageQuery pageQuery) {
        return service.page(bo, pageQuery);
    }

    /** 资源分类树（左侧） */
    @SaCheckPermission("ts:resource:query")
    @GetMapping("/categoryTree")
    public R<List<Map<String, Object>>> categoryTree() {
        return R.ok(service.categoryTree());
    }

    /** 资源详情：基本信息 / 字段清单 / 关联产品 / 申请记录（埋访问点） */
    @SaCheckPermission("ts:resource:detail")
    @GetMapping("/{resourceId}")
    public R<TsResourceDetailVo> detail(@PathVariable @NotNull Long resourceId) {
        return R.ok(service.detail(resourceId));
    }

    /** 便捷申请，返回申请单号 ZY+日期+序号 */
    @SaCheckPermission("ts:resource:apply")
    @Log(title = "资源便捷申请", businessType = BusinessType.INSERT)
    @RepeatSubmit
    @PostMapping("/apply")
    public R<String> apply(@Validated @RequestBody TsResApplyBo bo) {
        return R.ok("申请已提交", service.apply(bo));
    }

    /** 申请记录（管理员全部 / 其他仅本人） */
    @SaCheckPermission("ts:resource:apply")
    @GetMapping("/apply/list")
    public TableDataInfo<TsResApplyVo> applyList(@RequestParam(required = false) Long resourceId,
                                                 @RequestParam(required = false) String applyStatus, PageQuery pageQuery) {
        return service.applyPage(resourceId, applyStatus, pageQuery);
    }

    /** 预置资源到本空间（X-Space-Id）→ 生成上架申请待审 */
    @SaCheckPermission("ts:resource:preset")
    @Log(title = "预置资源到空间", businessType = BusinessType.INSERT)
    @RepeatSubmit
    @PostMapping("/{resourceId}/preset")
    public R<Long> preset(@PathVariable @NotNull Long resourceId, @RequestParam(required = false) String shelfDesc) {
        return R.ok("已发起上架申请", service.preset(resourceId, shelfDesc));
    }
}
