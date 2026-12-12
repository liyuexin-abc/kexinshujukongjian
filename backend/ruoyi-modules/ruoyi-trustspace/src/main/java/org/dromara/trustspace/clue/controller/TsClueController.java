package org.dromara.trustspace.clue.controller;

import cn.dev33.satoken.annotation.SaCheckPermission;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.dromara.common.core.domain.R;
import org.dromara.common.core.validate.AddGroup;
import org.dromara.common.core.validate.EditGroup;
import org.dromara.common.excel.utils.ExcelUtil;
import org.dromara.common.idempotent.annotation.RepeatSubmit;
import org.dromara.common.log.annotation.Log;
import org.dromara.common.log.enums.BusinessType;
import org.dromara.common.mybatis.core.page.PageQuery;
import org.dromara.common.mybatis.core.page.TableDataInfo;
import org.dromara.common.web.core.BaseController;
import org.dromara.trustspace.clue.domain.bo.*;
import org.dromara.trustspace.clue.domain.vo.TsClueVo;
import org.dromara.trustspace.clue.service.ITsClueService;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

/**
 * P10 线索管理
 * <p>
 * 版本：v2.0.0-m0  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
@Validated
@RequiredArgsConstructor
@RestController
@RequestMapping("/trustspace/clue")
public class TsClueController extends BaseController {

    private final ITsClueService clueService;

    @SaCheckPermission("ts:clue:query")
    @GetMapping("/list")
    public TableDataInfo<TsClueVo> list(TsClueQueryBo bo, PageQuery pageQuery) {
        return clueService.page(bo, pageQuery);
    }

    @SaCheckPermission("ts:clue:query")
    @Log(title = "线索导出", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(TsClueQueryBo bo, HttpServletResponse response) {
        ExcelUtil.exportExcel(clueService.listForExport(bo), "线索", TsClueVo.class, response);
    }

    /** 推荐伙伴选项（来源 PARTNER 时选择；只读 ts_partner） */
    @SaCheckPermission("ts:clue:query")
    @GetMapping("/partners/options")
    public R<java.util.List<java.util.Map<String, Object>>> partnerOptions(@RequestParam(required = false) String keyword) {
        return R.ok(clueService.partnerOptions(keyword));
    }

    /** 详情；plain=true 返回完整联系电话（留痕） */
    @SaCheckPermission("ts:clue:detail")
    @GetMapping("/{clueId}")
    public R<TsClueVo> getInfo(@PathVariable Long clueId, @RequestParam(required = false, defaultValue = "false") boolean plain) {
        return R.ok(clueService.getById(clueId, plain));
    }

    @SaCheckPermission("ts:clue:add")
    @Log(title = "线索登记", businessType = BusinessType.INSERT)
    @RepeatSubmit
    @PostMapping("/add")
    public R<Long> add(@Validated(AddGroup.class) @RequestBody TsClueBo bo) {
        return R.ok(clueService.add(bo));
    }

    @SaCheckPermission("ts:clue:edit")
    @Log(title = "线索编辑", businessType = BusinessType.UPDATE)
    @RepeatSubmit
    @PutMapping("/edit")
    public R<Void> edit(@Validated(EditGroup.class) @RequestBody TsClueBo bo) {
        clueService.edit(bo);
        return R.ok();
    }

    @SaCheckPermission("ts:clue:follow")
    @Log(title = "线索跟进", businessType = BusinessType.INSERT)
    @RepeatSubmit
    @PostMapping("/follow")
    public R<Long> follow(@Validated @RequestBody TsClueFollowBo bo) {
        return R.ok(clueService.follow(bo));
    }

    /** 转商机：返回商机 ID */
    @SaCheckPermission("ts:clue:toOpportunity")
    @Log(title = "线索转商机", businessType = BusinessType.UPDATE)
    @RepeatSubmit
    @PostMapping("/toOpportunity")
    public R<Long> toOpportunity(@Validated @RequestBody TsClueConvertBo bo) {
        return R.ok(clueService.toOpportunity(bo));
    }

    @SaCheckPermission("ts:clue:invalid")
    @Log(title = "线索失效", businessType = BusinessType.UPDATE)
    @RepeatSubmit
    @PostMapping("/invalid")
    public R<Void> invalid(@Validated @RequestBody TsClueInvalidBo bo) {
        clueService.invalid(bo);
        return R.ok();
    }

    @SaCheckPermission("ts:clue:reassign")
    @Log(title = "线索改派", businessType = BusinessType.UPDATE)
    @PutMapping("/{clueId}/reassign")
    public R<Void> reassign(@PathVariable Long clueId, @RequestParam Long ownerUserId) {
        clueService.reassign(clueId, ownerUserId);
        return R.ok();
    }
}
