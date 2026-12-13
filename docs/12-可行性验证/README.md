# 12 代码可行性验证 · 交付物索引

> 项目：山西（太原）可信数据空间 · 二期 ｜ 基线：`main @ eb7bfcd`（2026-12-13）｜ 编制：AI研发（架构师）

| # | 交付物 | 文件 | 形态 / 生成方式 |
| --- | --- | --- | --- |
| 1 | 项目技术栈说明 | `01-项目技术栈说明.md` | 手工编制，版本号取自 `package.json` / `pom.xml` 锁定值 |
| 2 | 代码拓扑说明文档 | `02-代码拓扑说明文档.md` | 手工编制 + `find/grep` 实测统计（726 Java / 35 Controller / 242 端点 / 71 页面） |
| 3 | 数据库结构文档 | `03-数据库结构文档.md` | **脚本生成**：`PGPASSWORD=… python3 scripts/gen_db_schema_doc.py`（90 表 / 1343 列 / 191 索引，含列注释与索引） |
| 4 | 数据库全量备份文件 | `04-数据库全量备份/trustspace_full_2026-12-13.sql`（纯 SQL，1.7 MB）<br>`trustspace_full_2026-12-13.dump`（pg_dump 自定义格式，556 KB）<br>`trustspace_schema_2026-12-13.sql`（仅结构）<br>`SHA256SUMS` | `pg_dump --no-owner --no-privileges`，PostgreSQL 16.16；含 06 测试种子 + modules 增量，与「本地部署说明 §四」执行结果等价 |
| 5 | 代码本地部署说明 | `05-代码本地部署说明.md` | 手工编制，步骤已在沙箱按序实测（含恢复备份、冒烟 / E2E 验证命令） |
| 6 | 一二期项目合并说明 | `06-一二期项目合并说明.md` | 手工编制：前端目录级合回一期 Monorepo；后端旁路 + `phase1` 适配层 |
| 7 | K8S 无状态 Service | `07-K8S无状态Service.md` + `deploy/k8s/{00-namespace-config,10-backend,20-frontend,30-ingress}.yaml` + `deploy/docker/frontend/{Dockerfile,nginx.conf}` | 13 个 K8S 对象（Namespace / ConfigMap / Secret / 2×Deployment / 2×Service / 2×HPA / 2×PDB / Ingress / NetworkPolicy），已做 YAML 结构校验 |

## 恢复备份（任选其一）

```bash
# A. 纯 SQL（需先有空库 trustspace）
PGPASSWORD=trustspace123 psql -h localhost -U trustspace -d trustspace -v ON_ERROR_STOP=1 -f docs/12-可行性验证/04-数据库全量备份/trustspace_full_2026-12-13.sql
# B. 自定义格式（可并行、可选表）
PGPASSWORD=trustspace123 pg_restore -h localhost -U trustspace -d trustspace --no-owner --no-privileges -j 4 docs/12-可行性验证/04-数据库全量备份/trustspace_full_2026-12-13.dump
# 校验
sha256sum -c docs/12-可行性验证/04-数据库全量备份/SHA256SUMS
```

## 重新生成

- 数据库结构文档：`PGPASSWORD=trustspace123 python3 scripts/gen_db_schema_doc.py`
- 全量备份：`pg_dump -h localhost -U trustspace -d trustspace --no-owner --no-privileges -f docs/12-可行性验证/04-数据库全量备份/trustspace_full_$(date +%F).sql`

> 注：备份包含 `06_seed.sql` 的测试账号（密码 `admin123`）与示例数据，**仅用于开发 / 验证环境，不得导入生产**。
