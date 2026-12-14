package org.dromara.common.mybatis.handler;

import org.apache.ibatis.type.JdbcType;
import org.apache.ibatis.type.LocalDateTypeHandler;
import org.apache.ibatis.type.MappedJdbcTypes;
import org.apache.ibatis.type.MappedTypes;

import java.sql.CallableStatement;
import java.sql.Date;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;

/**
 * 标题：      CompatLocalDateTypeHandler
 * 功能：      LocalDate 结果映射的数据库方言容错处理器（PostgreSQL / KingbaseES 通用）
 * 说明：      MyBatis 默认 LocalDateTypeHandler 走 rs.getObject(col, LocalDate.class)；KingbaseES（及部分 PG 兼容库）对
 *             cast(ts as date) / date 运算列返回非标准类型 OID（如 unknown:7944），pgjdbc 抛
 *             「Cannot convert the column of type <unknown> to requested type java.time.LocalDate」。
 *             本处理器先按默认方式取值，失败时回退 rs.getDate(col).toLocalDate()（驱动按文本解析，任何方言都支持）。
 *             由 MybatisPlusConfig 通过 ConfigurationCustomizer 全局注册，覆盖 LocalDate 的默认处理器；写入侧行为不变。
 * 当前版本：   1.0
 * 创建信息：   AI研发（架构师） 2026-12-14
 * 修改记录：   2026-12-14 新建（测试环境 /trustspace/workbench/space 报 stat_date unknown:7944 → LocalDate 转换失败）
 *
 * @author 蚂蚁
 */
@MappedTypes(LocalDate.class)
@MappedJdbcTypes(value = {JdbcType.DATE, JdbcType.OTHER, JdbcType.VARCHAR}, includeNullJdbcType = true)
public class CompatLocalDateTypeHandler extends LocalDateTypeHandler {

    @Override
    public LocalDate getNullableResult(ResultSet rs, String columnName) throws SQLException {
        try {
            return super.getNullableResult(rs, columnName);
        } catch (SQLException e) {
            Date d = rs.getDate(columnName);
            return d == null ? null : d.toLocalDate();
        }
    }

    @Override
    public LocalDate getNullableResult(ResultSet rs, int columnIndex) throws SQLException {
        try {
            return super.getNullableResult(rs, columnIndex);
        } catch (SQLException e) {
            Date d = rs.getDate(columnIndex);
            return d == null ? null : d.toLocalDate();
        }
    }

    @Override
    public LocalDate getNullableResult(CallableStatement cs, int columnIndex) throws SQLException {
        try {
            return super.getNullableResult(cs, columnIndex);
        } catch (SQLException e) {
            Date d = cs.getDate(columnIndex);
            return d == null ? null : d.toLocalDate();
        }
    }
}
