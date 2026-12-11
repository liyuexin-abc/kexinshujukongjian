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
import org.dromara.trustspace.reslib.domain.bo.TsProductQueryBo;
import org.dromara.trustspace.reslib.domain.vo.TsProductCardVo;
import org.dromara.trustspace.reslib.domain.vo.TsProductDetailVo;
import org.dromara.trustspace.reslib.service.ITsProductCatalogService;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 运营资源库 · 数据产品目录（P10 目录 / P11 详情）
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Validated
@RequiredArgsConstructor
@RestController
@RequestMapping("/trustspace/reslib/product")
public class TsProductCatalogController extends BaseController {

    private final ITsProductCatalogService service;

    /** 产品目录（卡片分页；heatTag / presetOnly 基于当前空间绑定） */
    @SaCheckPermission("ts:product:query")
    @GetMapping("/list")
    public TableDataInfo<TsProductCardVo> list(TsProductQueryBo bo, PageQuery pageQuery) {
        return service.page(bo, pageQuery);
    }

    /** 产品详情（埋访问点） */
    @SaCheckPermission("ts:product:detail")
    @GetMapping("/{productId}")
    public R<TsProductDetailVo> detail(@PathVariable @NotNull Long productId) {
        return R.ok(service.detail(productId));
    }

    /** 按 ID 批量取卡片（逗号分隔，≤50） */
    @SaCheckPermission("ts:product:query")
    @GetMapping("/cards")
    public R<List<TsProductCardVo>> cards(@RequestParam List<Long> ids) {
        return R.ok(service.cardsByIds(ids.size() > 50 ? ids.subList(0, 50) : ids));
    }

    /** 预置产品到本空间 → 生成上架申请待审 */
    @SaCheckPermission("ts:product:preset")
    @Log(title = "预置产品到空间", businessType = BusinessType.INSERT)
    @RepeatSubmit
    @PostMapping("/{productId}/preset")
    public R<Long> preset(@PathVariable @NotNull Long productId, @RequestParam(required = false) String shelfDesc) {
        return R.ok("已发起上架申请", service.preset(productId, shelfDesc));
    }

    /** 设置热度标签（HOT/ACTIVE/NEW，空=清除） */
    @SaCheckPermission("ts:product:preset")
    @Log(title = "产品热度标签", businessType = BusinessType.UPDATE)
    @PutMapping("/{productId}/heatTag")
    public R<Void> heatTag(@PathVariable @NotNull Long productId, @RequestParam(required = false) String heatTag) {
        service.setHeatTag(productId, heatTag);
        return R.ok();
    }
}
