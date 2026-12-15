package org.dromara.trustspace.phase1.config;

import com.baomidou.dynamic.datasource.DynamicRoutingDataSource;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;
import org.springframework.jdbc.core.JdbcTemplate;

import javax.sql.DataSource;

/**
 * 一期库只读数据源 p1 的 JdbcTemplate（R12）
 * <p>
 * 说明：一期业务表（data_product / data_resource / trader_order / dt_* / sys_*）全部经本 JdbcTemplate 只读查询；
 * 不为一期表建 MyBatis 实体，避免二期代码误写一期库（写操作一律经一期 API）。
 * 版本：v2.1.0  创建：AI研发（架构师）  日期：2026-12-15
 *
 * @author 蚂蚁
 */
@Slf4j
@Configuration
public class Phase1DataSourceConfig {

    public static final String DS_P1 = "p1";

    /** 默认 JdbcTemplate（动态路由数据源，默认 master）：显式声明并 @Primary，避免 JdbcTemplateAutoConfiguration 因 p1JdbcTemplate 存在而退避 */
    @Bean(name = "jdbcTemplate")
    @Primary
    public JdbcTemplate jdbcTemplate(DataSource dataSource) {
        return new JdbcTemplate(dataSource);
    }

    @Bean(name = "p1JdbcTemplate")
    public JdbcTemplate p1JdbcTemplate(DataSource dataSource) {
        DynamicRoutingDataSource ds = (DynamicRoutingDataSource) dataSource;
        DataSource p1 = ds.getDataSource(DS_P1);
        log.info("[phase1] 一期只读数据源 p1 已就绪");
        return new JdbcTemplate(p1);
    }
}
