package org.dromara.system.mapper;

import com.baomidou.dynamic.datasource.annotation.DS;
import org.dromara.system.domain.SysDictType;
import org.dromara.common.mybatis.core.mapper.BaseMapperPlus;
import org.dromara.system.domain.vo.SysDictTypeVo;

/**
 * 字典表 数据层
 *
 * R12（2026-12-15）：用户 / 部门 / 角色 / 菜单 / 字典等基础表已迁至一期库，本 Mapper 路由至只读数据源 p1；写操作由 P1ReadOnlyInterceptor 拦截。
 *
 * @author 蚂蚁
 */
@DS("p1")
public interface SysDictTypeMapper extends BaseMapperPlus<SysDictType, SysDictTypeVo> {

}
