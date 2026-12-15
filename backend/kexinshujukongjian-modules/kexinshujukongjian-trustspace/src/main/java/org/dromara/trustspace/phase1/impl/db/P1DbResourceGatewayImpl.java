package org.dromara.trustspace.phase1.impl.db;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.dromara.common.core.utils.StringUtils;
import org.dromara.trustspace.phase1.client.Phase1ApiClient;
import org.dromara.trustspace.phase1.dto.P1Page;
import org.dromara.trustspace.phase1.dto.P1PageQuery;
import org.dromara.trustspace.phase1.dto.P1ResourceDTO;
import org.dromara.trustspace.phase1.dto.P1ResourceFieldDTO;
import org.dromara.trustspace.phase1.gateway.Phase1ResourceGateway;
import org.dromara.trustspace.phase1.impl.api.P1ApiResourceReader;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * 一期资源适配 · 一期库只读实现（R12，替代 ts_p1_resource / ts_p1_resource_field 镜像）
 * <p>
 * 数据源：p1.data_resource ⋈ dt_company_auth_apply（identity_id → 主体）⋈ industry_category（cat_id → 分类树）。
 * 在架口径：status = '1'（审核通过）且 del_flag = '0'。信息项 item_list_str 为 JSON 数组 / 逗号串，解析为字段列表。
 * 版本：v2.1.0  创建：AI研发（架构师）  日期：2026-12-15
 * 修改记录：2026-12-15 WA 接入 API 优先读取器（api.enabled 时先走一期接口，失败回退 p1 SQL）
 *
 * @author 蚂蚁
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class P1DbResourceGatewayImpl implements Phase1ResourceGateway {

    private final @Qualifier("p1JdbcTemplate") JdbcTemplate p1;
    private final Phase1ApiClient api;
    private final P1ApiResourceReader apiReader;

    private static final String SELECT = "select r.resource_id, r.resource_no, r.resource_name, r.resource_format, r.data_source, r.industry, "
        + P1Sql.indCase("r.industry") + " industry_code, c.apply_id subject_id, coalesce(c.org_name, r.resource_owner) subject_name, r.resource_owner, "
        + "r.contacter, r.contact_information, r.resource_abstract, r.personal_information, r.status, r.update_time, r.item_list_str, "
        + "ic1.name cat_l1, ic2.name cat_l2 "
        + "from data_resource r left join dt_company_auth_apply c on c.identity_id = r.identity_id and c.del_flag = '0' "
        + "left join industry_category ic2 on ic2.id = r.cat_id left join industry_category ic1 on ic1.id = ic2.parent_id ";
    private static final String ON = " where r.del_flag = '0' and r.status = '1' ";

    static final RowMapper<P1ResourceDTO> ROW = (rs, i) -> {
        P1ResourceDTO d = new P1ResourceDTO();
        d.setResourceId(rs.getLong("resource_id"));
        d.setResourceCode(rs.getString("resource_no"));
        d.setResourceName(rs.getString("resource_name"));
        d.setResourceType(resourceType(rs.getString("resource_format")));
        d.setIndustryCode(rs.getString("industry_code"));
        d.setSourceDept(rs.getString("resource_owner"));
        d.setSubjectId(P1Sql.getLong(rs, "subject_id"));
        d.setSubjectName(rs.getString("subject_name"));
        d.setBusinessDesc(rs.getString("resource_abstract"));
        d.setSecurityLevel("1".equals(rs.getString("personal_information")) ? "SENSITIVE" : "INTERNAL");
        d.setProviderName(rs.getString("contacter"));
        d.setProviderContact(rs.getString("contact_information"));
        d.setShelfStatus("1".equals(rs.getString("status")) ? "ON" : "OFF");
        d.setUpdateTime(P1Sql.getDate(rs, "update_time"));
        return d;
    };

    /** 一期 resource_format（xls / csv / api / mysql…）→ 二期 ts_resource_type */
    static String resourceType(String fmt) {
        if (fmt == null) {
            return "DATASET";
        }
        String f = fmt.toLowerCase(Locale.ROOT);
        if (f.contains("api") || f.contains("接口")) {
            return "API";
        }
        if (f.contains("xls") || f.contains("csv") || f.contains("et") || f.contains("pdf") || f.contains("doc") || f.contains("文件") || f.contains("txt")) {
            return "FILE";
        }
        return "DATASET";
    }

    @Override
    public P1Page<P1ResourceDTO> page(P1PageQuery q) {
        if (apiReader.enabled()) {
            try {
                P1Page<P1ResourceDTO> p = apiReader.page(q);
                // 列表经一期库补齐主体 / 分类 / 行业归一化字段，保持出参不变
                List<Long> ids = p.getRows().stream().map(P1ResourceDTO::getResourceId).collect(Collectors.toList());
                Map<Long, P1ResourceDTO> m = mapByIds(ids);
                return P1Page.of(ids.stream().map(id -> m.getOrDefault(id, p.getRows().stream().filter(r -> id.equals(r.getResourceId())).findFirst().orElse(null)))
                    .filter(Objects::nonNull).collect(Collectors.toList()), p.getTotal());
            } catch (Exception e) {
                log.warn("[phase1] 资源列表走一期接口失败，回退一期库：{}", e.getMessage());
            }
        }
        StringBuilder sql = new StringBuilder(SELECT).append(ON);
        List<Object> args = new ArrayList<>();
        if (StringUtils.isNotBlank(q.getKeyword())) {
            sql.append("and (r.resource_name like ? or r.resource_no like ?) ");
            args.add(P1Sql.like(q.getKeyword()));
            args.add(P1Sql.like(q.getKeyword()));
        }
        if (StringUtils.isNotBlank(q.getIndustryCode())) {
            sql.append("and ").append(P1Sql.indCase("r.industry")).append(" = ? ");
            args.add(q.getIndustryCode());
        }
        if (StringUtils.isNotBlank(q.getSourceDept())) {
            sql.append("and r.resource_owner like ? ");
            args.add(P1Sql.like(q.getSourceDept()));
        }
        if (StringUtils.isNotBlank(q.getCategoryL1())) {
            sql.append("and ic1.name = ? ");
            args.add(q.getCategoryL1());
        }
        if (StringUtils.isNotBlank(q.getCategoryL2())) {
            sql.append("and ic2.name = ? ");
            args.add(q.getCategoryL2());
        }
        if (q.getSubjectId() != null) {
            sql.append("and c.apply_id = ? ");
            args.add(q.getSubjectId());
        }
        if (q.getIds() != null && !q.getIds().isEmpty()) {
            sql.append("and r.resource_id in (").append(P1DbProductGatewayImpl.marks(q.getIds().size())).append(") ");
            args.addAll(q.getIds());
        }
        if (q.getSecurityLevels() != null && !q.getSecurityLevels().isEmpty()) {
            boolean sens = q.getSecurityLevels().contains("SENSITIVE") || q.getSecurityLevels().contains("CORE");
            boolean open = q.getSecurityLevels().contains("PUBLIC") || q.getSecurityLevels().contains("INTERNAL");
            if (sens && !open) {
                sql.append("and r.personal_information = 1 ");
            } else if (open && !sens) {
                sql.append("and coalesce(r.personal_information, 0) <> 1 ");
            }
        }
        if (q.getUpdateFrom() != null) {
            sql.append("and r.update_time >= ? ");
            args.add(q.getUpdateFrom());
        }
        if (q.getUpdateTo() != null) {
            sql.append("and r.update_time <= ? ");
            args.add(q.getUpdateTo());
        }
        Long total = p1.queryForObject("select count(1) from (" + sql + ") t", Long.class, args.toArray());
        sql.append("order by r.update_time desc nulls last limit ? offset ?");
        args.add(q.getPageSize());
        args.add((long) (q.getPageNum() - 1) * q.getPageSize());
        List<P1ResourceDTO> rows = p1.query(sql.toString(), ROW, args.toArray());
        // 类型过滤（resource_format 多值，无法稳定下推 SQL → 页内过滤；量小可接受）
        if (q.getTypes() != null && !q.getTypes().isEmpty()) {
            rows = rows.stream().filter(r -> q.getTypes().contains(r.getResourceType())).collect(Collectors.toList());
        }
        return P1Page.of(rows, total == null ? 0 : total);
    }

    @Override
    public P1ResourceDTO getById(Long resourceId) {
        if (apiReader.enabled()) {
            try {
                P1ResourceDTO d = apiReader.getById(resourceId);
                if (d != null) {
                    P1ResourceDTO db = mapByIds(List.of(resourceId)).get(resourceId);
                    return db != null ? db : d;
                }
            } catch (Exception e) {
                log.warn("[phase1] 资源详情走一期接口失败，回退一期库：{}", e.getMessage());
            }
        }
        List<P1ResourceDTO> l = p1.query(SELECT + " where r.resource_id = ?", ROW, resourceId);
        return l.isEmpty() ? null : l.get(0);
    }

    @Override
    public Map<Long, P1ResourceDTO> mapByIds(List<Long> ids) {
        if (ids == null || ids.isEmpty()) {
            return Collections.emptyMap();
        }
        return p1.query(SELECT + " where r.resource_id in (" + P1DbProductGatewayImpl.marks(ids.size()) + ")", ROW, ids.toArray())
            .stream().collect(Collectors.toMap(P1ResourceDTO::getResourceId, Function.identity(), (a, b) -> a));
    }

    @Override
    public List<P1ResourceFieldDTO> listFields(Long resourceId) {
        List<String> raw = p1.queryForList("select item_list_str from data_resource where resource_id = ?", String.class, resourceId);
        if (raw.isEmpty() || StringUtils.isBlank(raw.get(0))) {
            return List.of();
        }
        String s = raw.get(0).trim();
        List<P1ResourceFieldDTO> out = new ArrayList<>();
        int no = 0;
        // 兼容两种存储：JSON 数组 [{"name":..,"type":..,"desc":..}] 或 逗号 / 顿号分隔的信息项名称
        if (s.startsWith("[")) {
            try {
                for (Map<String, Object> m : org.dromara.common.json.utils.JsonUtils.parseArrayMap(s)) {
                    P1ResourceFieldDTO d = new P1ResourceFieldDTO();
                    d.setFieldId((long) ++no);
                    d.setFieldName(String.valueOf(m.getOrDefault("name", m.getOrDefault("fieldName", m.getOrDefault("itemName", "")))));
                    d.setFieldType(String.valueOf(m.getOrDefault("type", m.getOrDefault("fieldType", "string"))));
                    d.setFieldDesc(m.get("desc") == null ? (String) m.get("remark") : String.valueOf(m.get("desc")));
                    d.setSensitive("1".equals(String.valueOf(m.getOrDefault("sensitive", "0"))));
                    d.setSortNo(no);
                    out.add(d);
                }
                return out;
            } catch (Exception ignore) {
                // fallthrough → 按分隔符
            }
        }
        for (String name : s.split("[,，、;；\\n]")) {
            if (StringUtils.isBlank(name)) {
                continue;
            }
            P1ResourceFieldDTO d = new P1ResourceFieldDTO();
            d.setFieldId((long) ++no);
            d.setFieldName(name.trim());
            d.setFieldType("string");
            d.setSensitive(name.contains("身份证") || name.contains("手机") || name.contains("电话") || name.contains("银行卡"));
            d.setSortNo(no);
            out.add(d);
        }
        return out;
    }

    @Override
    public List<Map<String, Object>> categoryTree() {
        List<Map<String, Object>> rows = p1.queryForList("select ic1.name l1, ic2.name l2 from data_resource r "
            + "join industry_category ic2 on ic2.id = r.cat_id left join industry_category ic1 on ic1.id = ic2.parent_id "
            + "where r.del_flag = '0' and r.status = '1' group by ic1.name, ic2.name order by ic1.name, ic2.name");
        Map<String, LinkedHashSet<String>> tree = new LinkedHashMap<>();
        for (Map<String, Object> r : rows) {
            String l1 = (String) r.get("l1");
            String l2 = (String) r.get("l2");
            if (l1 == null) {
                l1 = l2;
                l2 = null;
            }
            if (l1 == null) {
                continue;
            }
            tree.computeIfAbsent(l1, k -> new LinkedHashSet<>());
            if (l2 != null) {
                tree.get(l1).add(l2);
            }
        }
        List<Map<String, Object>> result = new ArrayList<>();
        tree.forEach((l1, l2s) -> {
            Map<String, Object> n = new LinkedHashMap<>();
            n.put("label", l1);
            n.put("value", l1);
            n.put("children", l2s.stream().map(x -> Map.<String, Object>of("label", x, "value", x)).collect(Collectors.toList()));
            result.add(n);
        });
        return result;
    }
}
