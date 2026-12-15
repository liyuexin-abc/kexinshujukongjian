package org.dromara.trustspace.phase1.impl.db;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.dromara.common.core.utils.StringUtils;
import org.dromara.trustspace.phase1.dto.P1Page;
import org.dromara.trustspace.phase1.dto.P1PageQuery;
import org.dromara.trustspace.phase1.dto.P1SubjectDTO;
import org.dromara.trustspace.phase1.gateway.Phase1SubjectGateway;
import org.dromara.trustspace.phase1.impl.api.P1ApiSubjectReader;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * 一期主体适配 · 一期库只读实现（R12，替代 ts_p1_subject 镜像）
 * <p>
 * 主体 = p1.dt_company_auth_apply（企业法人认证申请，apply_id 作为 subjectId；identity_id 为跨表身份标识）。
 * 主体类型按已认证身份推导：provider_certified → DATA_TRADER（数据商）、service_certified → DATA_SERVICE（服务商）、仅 consumer → THIRD_PARTY。
 * currentUserSubjectId：先查本库 ts_partner.account_user_id 绑定；否则按 p1.sys_user.identity_id → dt_company_auth_apply。
 * 版本：v2.1.0  创建：AI研发（架构师）  日期：2026-12-15
 * 修改记录：2026-12-15 WA 接入 API 优先读取器（api.enabled 时先走一期接口，失败回退 p1 SQL）
 *
 * @author 蚂蚁
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class P1DbSubjectGatewayImpl implements Phase1SubjectGateway {

    private final @Qualifier("p1JdbcTemplate") JdbcTemplate p1;
    private final JdbcTemplate master;
    private final P1ApiSubjectReader apiReader;

    private static final String SELECT = "select c.apply_id, c.org_name, c.credit_code, c.org_type, c.industry_type, c.registered_address, c.legal_rep_name, "
        + "c.legal_rep_phone, c.establish_date, c.company_text, c.logo, c.provider_certified, c.service_certified, c.consumer_certified, c.auth_status "
        + "from dt_company_auth_apply c where c.del_flag = '0' ";

    private static final RowMapper<P1SubjectDTO> ROW = (rs, i) -> {
        P1SubjectDTO d = new P1SubjectDTO();
        d.setSubjectId(rs.getLong("apply_id"));
        d.setSubjectName(rs.getString("org_name"));
        d.setCreditCode(rs.getString("credit_code"));
        boolean prov = "1".equals(rs.getString("provider_certified"));
        boolean serv = "1".equals(rs.getString("service_certified"));
        d.setSubjectType(serv && !prov ? "DATA_SERVICE" : prov ? "DATA_TRADER" : "THIRD_PARTY");
        d.setIndustryName(rs.getString("industry_type"));
        String addr = rs.getString("registered_address");
        if (StringUtils.isNotBlank(addr)) {
            int p = addr.indexOf('省');
            int c = addr.indexOf('市');
            d.setRegionProvince(p > 0 ? addr.substring(0, p + 1) : null);
            d.setRegionCity(c > 0 ? addr.substring(p > 0 ? p + 1 : 0, c + 1) : null);
        }
        d.setLegalPerson(rs.getString("legal_rep_name"));
        d.setContactName(rs.getString("legal_rep_name"));
        d.setContactPhone(rs.getString("legal_rep_phone"));
        java.sql.Timestamp est = rs.getTimestamp("establish_date");
        d.setRegisterDate(est == null ? null : new java.util.Date(est.getTime()));
        d.setIntro(rs.getString("company_text"));
        d.setLogoOssId(P1Sql.getLong(rs, "logo"));
        return d;
    };

    @Override
    public P1Page<P1SubjectDTO> page(P1PageQuery q) {
        if (apiReader.enabled()) {
            try {
                P1Page<P1SubjectDTO> p = apiReader.page(q);
                List<Long> ids = p.getRows().stream().map(P1SubjectDTO::getSubjectId).filter(java.util.Objects::nonNull).collect(Collectors.toList());
                Map<Long, P1SubjectDTO> m = mapByIds(ids);
                return P1Page.of(p.getRows().stream().map(s -> m.getOrDefault(s.getSubjectId(), s)).collect(Collectors.toList()), p.getTotal());
            } catch (Exception e) {
                log.warn("[phase1] 主体列表走一期接口失败，回退一期库：{}", e.getMessage());
            }
        }
        StringBuilder sql = new StringBuilder(SELECT);
        List<Object> args = new ArrayList<>();
        if (StringUtils.isNotBlank(q.getKeyword())) {
            sql.append("and (c.org_name like ? or c.credit_code like ?) ");
            args.add(P1Sql.like(q.getKeyword()));
            args.add(P1Sql.like(q.getKeyword()));
        }
        if (q.getIds() != null && !q.getIds().isEmpty()) {
            sql.append("and c.apply_id in (").append(P1DbProductGatewayImpl.marks(q.getIds().size())).append(") ");
            args.addAll(q.getIds());
        }
        if (q.getTypes() != null && !q.getTypes().isEmpty()) {
            List<String> conds = new ArrayList<>();
            if (q.getTypes().contains("DATA_TRADER")) {
                conds.add("c.provider_certified = '1'");
            }
            if (q.getTypes().contains("DATA_SERVICE")) {
                conds.add("c.service_certified = '1'");
            }
            if (q.getTypes().contains("THIRD_PARTY")) {
                conds.add("(coalesce(c.provider_certified,'0') <> '1' and coalesce(c.service_certified,'0') <> '1')");
            }
            if (!conds.isEmpty()) {
                sql.append("and (").append(String.join(" or ", conds)).append(") ");
            }
        }
        Long total = p1.queryForObject("select count(1) from (" + sql + ") t", Long.class, args.toArray());
        sql.append("order by c.update_time desc nulls last limit ? offset ?");
        args.add(q.getPageSize());
        args.add((long) (q.getPageNum() - 1) * q.getPageSize());
        return P1Page.of(p1.query(sql.toString(), ROW, args.toArray()), total == null ? 0 : total);
    }

    @Override
    public P1SubjectDTO getById(Long subjectId) {
        if (apiReader.enabled()) {
            try {
                List<String> ident = p1.queryForList("select identity_id from dt_company_auth_apply where apply_id = ?", String.class, subjectId);
                P1SubjectDTO d = ident.isEmpty() ? null : apiReader.getByIdentity(ident.get(0));
                if (d != null) {
                    d.setSubjectId(subjectId);
                    List<P1SubjectDTO> db = p1.query(SELECT + "and c.apply_id = ?", ROW, subjectId);
                    return db.isEmpty() ? d : db.get(0);
                }
            } catch (Exception e) {
                log.warn("[phase1] 主体详情走一期接口失败，回退一期库：{}", e.getMessage());
            }
        }
        List<P1SubjectDTO> l = p1.query(SELECT + "and c.apply_id = ?", ROW, subjectId);
        return l.isEmpty() ? null : l.get(0);
    }

    @Override
    public P1SubjectDTO getByCreditCode(String creditCode) {
        List<P1SubjectDTO> l = p1.query(SELECT + "and c.credit_code = ? order by c.update_time desc limit 1", ROW, creditCode);
        return l.isEmpty() ? null : l.get(0);
    }

    @Override
    public Map<Long, P1SubjectDTO> mapByIds(List<Long> ids) {
        if (ids == null || ids.isEmpty()) {
            return Collections.emptyMap();
        }
        return p1.query(SELECT + "and c.apply_id in (" + P1DbProductGatewayImpl.marks(ids.size()) + ")", ROW, ids.toArray())
            .stream().collect(Collectors.toMap(P1SubjectDTO::getSubjectId, Function.identity(), (a, b) -> a));
    }

    @Override
    public Long currentUserSubjectId(Long userId) {
        if (userId == null) {
            return null;
        }
        List<Long> bound = master.queryForList(
            "select subject_id from ts_partner where account_user_id = ? and del_flag = '0' and subject_id is not null limit 1", Long.class, userId);
        if (!bound.isEmpty()) {
            return bound.get(0);
        }
        List<Long> ids = p1.queryForList("select c.apply_id from sys_user u join dt_company_auth_apply c on c.identity_id = u.identity_id and c.del_flag = '0' "
            + "where u.user_id = ? order by c.update_time desc limit 1", Long.class, userId);
        return ids.isEmpty() ? null : ids.get(0);
    }
}
