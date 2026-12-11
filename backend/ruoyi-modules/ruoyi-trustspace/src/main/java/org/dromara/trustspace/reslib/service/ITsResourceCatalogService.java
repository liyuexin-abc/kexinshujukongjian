package org.dromara.trustspace.reslib.service;

import org.dromara.common.mybatis.core.page.PageQuery;
import org.dromara.common.mybatis.core.page.TableDataInfo;
import org.dromara.trustspace.reslib.domain.bo.TsResApplyBo;
import org.dromara.trustspace.reslib.domain.bo.TsResourceQueryBo;
import org.dromara.trustspace.reslib.domain.vo.TsResApplyVo;
import org.dromara.trustspace.reslib.domain.vo.TsResourceCardVo;
import org.dromara.trustspace.reslib.domain.vo.TsResourceDetailVo;

import java.util.List;
import java.util.Map;

/**
 * 数据资源目录（P08/P09）：一期资源经 Gateway + 二期访问量 / 在架 / 便捷申请
 * <p>
 * 版本：v2.0.0-m1  创建：AI研发  日期：2026-12-11
 *
 * @author AI研发
 */
public interface ITsResourceCatalogService {

    TableDataInfo<TsResourceCardVo> page(TsResourceQueryBo bo, PageQuery pageQuery);

    /** 资源分类树 [{label, children:[{label}]}] */
    List<Map<String, Object>> categoryTree();

    /** 详情（含字段 / 关联产品 / 申请记录），并埋访问点 */
    TsResourceDetailVo detail(Long resourceId);

    /** 便捷申请，返回申请单号 */
    String apply(TsResApplyBo bo);

    /** 申请列表（管理员全部；其他仅本人） */
    TableDataInfo<TsResApplyVo> applyPage(Long resourceId, String applyStatus, PageQuery pageQuery);

    /** 预置资源到本空间：生成在架记录（AUDITING）并写上架申请，交 W1 上架审批流处理 */
    Long preset(Long resourceId, String shelfDesc);
}
