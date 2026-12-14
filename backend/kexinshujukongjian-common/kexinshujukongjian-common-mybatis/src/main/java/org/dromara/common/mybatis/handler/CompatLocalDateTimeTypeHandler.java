package org.dromara.common.mybatis.handler;

import org.apache.ibatis.type.JdbcType;
import org.apache.ibatis.type.LocalDateTimeTypeHandler;
import org.apache.ibatis.type.MappedJdbcTypes;
import org.apache.ibatis.type.MappedTypes;

import java.sql.CallableStatement;
import java.sql.Timestamp;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;

/**
 * 标题：      CompatLocalDateTimeTypeHandler
 * 功能：      LocalDateTime 结果映射的数据库方言容错处理器（PostgreSQL / KingbaseES 通用）
 * 说明：      MyBatis 默认 LocalDateTimeTypeHandler 走 rs.getObject(col, LocalDateTime.class)；KingbaseES（及部分 PG 兼容库）对
 *             cast / 运算得到的 timestamp 列返回非标准类型 OID（如 unknown:7944），pgjdbc 抛
 *             「Cannot convert the column of type <unknown> to requested type java.time.LocalDateTime」。
 *             本处理器先按默认方式取值，失败时回退 rs.getTimestamp(col).toLocalDateTime()（驱动按文本解析，任何方言都支持）。
 *             由 MybatisPlusConfig 通过 ConfigurationCustomizer 全局注册，覆盖 LocalDateTime 的默认处理器；写入侧行为不变。
 * 当前版本：   1.0
 * 创建信息：   AI研发（架构师） 2026-12-14
 * 修改记录：   2026-12-14 新建（与 CompatLocalDateTypeHandler 配套，同一方言问题的 timestamp 侧预防）
 *
 * @author 蚂蚁
 */
@MappedTypes(LocalDateTime.class)
@MappedJdbcTypes(value = {JdbcType.TIMESTAMP, JdbcType.OTHER, JdbcType.VARCHAR}, includeNullJdbcType = true)
public class CompatLocalDateTimeTypeHandler extends LocalDateTimeTypeHandler {

    @Override
    public LocalDateTime getNullableResult(ResultSet rs, String columnName) throws SQLException {
        try {
            return super.getNullableResult(rs, columnName);
        } catch (SQLException e) {
            Timestamp d = rs.getTimestamp(columnName);
            return d == null ? null : d.toLocalDateTime();
        }
    }

    @Override
    public LocalDateTime getNullableResult(ResultSet rs, int columnIndex) throws SQLException {
        try {
            return super.getNullableResult(rs, columnIndex);
        } catch (SQLException e) {
            Timestamp d = rs.getTimestamp(columnIndex);
            return d == null ? null : d.toLocalDateTime();
        }
    }

    @Override
    public LocalDateTime getNullableResult(CallableStatement cs, int columnIndex) throws SQLException {
        try {
            return super.getNullableResult(cs, columnIndex);
        } catch (SQLException e) {
            Timestamp d = cs.getTimestamp(columnIndex);
            return d == null ? null : d.toLocalDateTime();
        }
    }
}
