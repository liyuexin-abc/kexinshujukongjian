package org.dromara.trustspace.phase1.impl.db;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.dromara.common.core.utils.StringUtils;
import org.dromara.trustspace.phase1.dto.P1UserDTO;
import org.dromara.trustspace.phase1.gateway.Phase1UserGateway;
import org.dromara.trustspace.phase1.impl.api.P1ApiUserReader;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

/**
 * 一期用户适配 · 一期库只读实现（R12：sys_user / sys_dept 已迁至一期库 p1）
 * <p>
 * 版本：v2.1.0  创建：AI研发（架构师）  日期：2026-12-15
 * 修改记录：2026-12-15 WA 接入 API 优先读取器（api.enabled 时先走一期接口，失败回退 p1 SQL）
 *
 * @author 蚂蚁
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class P1DbUserGatewayImpl implements Phase1UserGateway {

    private final @Qualifier("p1JdbcTemplate") JdbcTemplate p1;
    private final P1ApiUserReader apiReader;

    private static final String BASE = "select u.user_id, u.user_name, u.nick_name, u.phonenumber, u.dept_id, d.dept_name "
        + "from sys_user u left join sys_dept d on d.dept_id = u.dept_id where u.del_flag = '0' and u.status = '0' ";

    @Override
    public List<P1UserDTO> search(String keyword, Long deptId) {
        if (apiReader.enabled()) {
            try {
                return apiReader.search(keyword, deptId);
            } catch (Exception e) {
                log.warn("[phase1] 用户检索走一期接口失败，回退一期库：{}", e.getMessage());
            }
        }
        StringBuilder sql = new StringBuilder(BASE);
        List<Object> args = new ArrayList<>();
        if (StringUtils.isNotBlank(keyword)) {
            sql.append("and (u.nick_name like ? or u.user_name like ? or u.phonenumber like ?) ");
            String kw = "%" + keyword + "%";
            args.add(kw);
            args.add(kw);
            args.add(kw);
        }
        if (deptId != null) {
            sql.append("and u.dept_id = ? ");
            args.add(deptId);
        }
        sql.append("order by u.user_id limit 50");
        return p1.query(sql.toString(), (rs, i) -> map(rs.getLong(1), rs.getString(2), rs.getString(3), rs.getString(4),
            rs.getObject(5) == null ? null : rs.getLong(5), rs.getString(6)), args.toArray());
    }

    @Override
    public P1UserDTO getById(Long userId) {
        if (apiReader.enabled()) {
            try {
                P1UserDTO d = apiReader.getById(userId);
                if (d != null) {
                    return d;
                }
            } catch (Exception e) {
                log.warn("[phase1] 用户详情走一期接口失败，回退一期库：{}", e.getMessage());
            }
        }
        List<P1UserDTO> list = p1.query(BASE + "and u.user_id = ?", (rs, i) -> map(rs.getLong(1), rs.getString(2), rs.getString(3),
            rs.getString(4), rs.getObject(5) == null ? null : rs.getLong(5), rs.getString(6)), userId);
        return list.isEmpty() ? null : list.get(0);
    }

    /** docs/14 #18：按主体（sys_user.identity_id）取人员；一期无专用接口 → API /user/list?identityId= 优先，回退 p1 SQL */
    @Override
    public List<P1UserDTO> listBySubject(String identityId) {
        if (StringUtils.isBlank(identityId)) {
            return List.of();
        }
        if (apiReader.enabled()) {
            try {
                return apiReader.listBySubject(identityId);
            } catch (Exception e) {
                log.warn("[phase1] 按主体取人员走一期接口失败，回退一期库：{}", e.getMessage());
            }
        }
        return p1.query(BASE + "and u.identity_id = ? order by u.user_id limit 200", (rs, i) -> map(rs.getLong(1), rs.getString(2), rs.getString(3),
            rs.getString(4), rs.getObject(5) == null ? null : rs.getLong(5), rs.getString(6)), identityId);
    }

    @Override
    public boolean exists(Long userId) {
        return getById(userId) != null;
    }

    private static P1UserDTO map(Long id, String userName, String nick, String phone, Long deptId, String deptName) {
        P1UserDTO d = new P1UserDTO();
        d.setUserId(id);
        d.setUserName(userName);
        d.setNickName(nick);
        d.setPhone(phone);
        d.setDeptId(deptId);
        d.setDeptName(deptName);
        return d;
    }
}
