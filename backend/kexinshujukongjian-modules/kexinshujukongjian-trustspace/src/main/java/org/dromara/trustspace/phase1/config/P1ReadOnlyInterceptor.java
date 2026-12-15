package org.dromara.trustspace.phase1.config;

import com.baomidou.dynamic.datasource.toolkit.DynamicDataSourceContextHolder;
import org.apache.ibatis.executor.Executor;
import org.apache.ibatis.mapping.MappedStatement;
import org.apache.ibatis.plugin.Interceptor;
import org.apache.ibatis.plugin.Intercepts;
import org.apache.ibatis.plugin.Invocation;
import org.apache.ibatis.plugin.Signature;
import org.dromara.common.core.exception.ServiceException;
import org.springframework.stereotype.Component;

/**
 * 一期库只读守卫（R12）：MyBatis 层拦截 p1 数据源上的 insert / update / delete，给出明确业务提示而非 JDBC read-only 异常。
 * <p>
 * 典型场景：二期系统管理页误操作用户 / 角色 / 字典（这些表已迁至一期库，须经一期系统维护）。
 * 版本：v2.1.0  创建：AI研发（架构师）  日期：2026-12-15
 *
 * @author 蚂蚁
 */
@Component
@Intercepts(@Signature(type = Executor.class, method = "update", args = {MappedStatement.class, Object.class}))
public class P1ReadOnlyInterceptor implements Interceptor {

    @Override
    public Object intercept(Invocation invocation) throws Throwable {
        if (Phase1DataSourceConfig.DS_P1.equals(DynamicDataSourceContextHolder.peek())) {
            MappedStatement ms = (MappedStatement) invocation.getArgs()[0];
            throw new ServiceException("一期库只读：用户 / 部门 / 角色 / 菜单 / 字典等基础数据请在一期系统维护（" + ms.getId() + "）");
        }
        return invocation.proceed();
    }
}
