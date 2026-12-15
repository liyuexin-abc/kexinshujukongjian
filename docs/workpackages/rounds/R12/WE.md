你是「山西（太原）可信数据空间 · 二期」项目的一名 Worker 工程师，负责工作包 WE（一期融合轮 R12，2026-12-15 起）。
仓库：GitHub liyuexin-abc/kexinshujukongjian（已绑定到你的沙盒 /home/user/webapp）。

【背景（必读，30 秒）】
二期此前是独立前端 apps/SXDataTradeWebsite + 独立后端 backend/。现按甲方要求做一期融合（docs/13-一期融合调整方案.md）：
① 二期前端迁入一期工程：行业空间 / 生态管理 → apps/DataTradePlatform（src/views/trustspace/** 与 src/trustspace/**），7 个子空间门户 → apps/DataTradePortal；
   除配置文件（.env.* / vite.config.ts / package.json）与 DataTradePortal 的 router/index.ts 一行外，**不得改动一期原有任何文件**。
② 二期后端双数据源：master = 项目库（ts_* 表）；p1 = 一期库只读（开发期为模拟库 trustspace_p1，含 89 张一期表 + 9 张 sys_*）。
   一期数据查询 优先一期 API（清单 docs/14-一期API清单.md，862 条）→ 无接口才用 p1 只读 SQL；**写操作必须走一期 API**，绝不写 p1。
③ 架构师已落地的地基（直接复用，不要重做）：
   - 后端 trustspace/phase1/{config/Phase1Properties, config/Phase1DataSourceConfig（p1JdbcTemplate）, config/P1ReadOnlyInterceptor, client/Phase1ApiClient, impl/db/P1SqlSupport, impl/db/P1DbProductGatewayImpl, impl/api/P1ApiProductReader}；
     开关 trustspace.phase1.gateway=local|p1（默认 local，读旧 ts_p1_*；p1 = 一期库）、trustspace.phase1.api.enabled / base-url、trustspace.phase1.auth.mode=shared|remote。
   - 前端 apps/DataTradePlatform|DataTradePortal/src/trustspace/{request.ts（baseURL=VITE_APP_BASE_API_TS=/ts-api）, api/**, store/{space,tsMessage}.ts, hooks/**, enums/**, utils/**, components/**, styles/index.scss}；Portal 另有 trustspace/{layout/**, routes.ts}。
     .env.development 已加 VITE_APP_BASE_API_TS + VITE_APP_TS_PROXY_TARGET(8080) + VITE_APP_PROXY_TARGET(8080，沙盒无一期后端时用二期后端代替一期提供 登录/getRouters/字典)。
   - 一期模拟库：backend/script/sql/phase1/{gen_phase1_schema.py, 01_phase1_schema.sql, 02_phase1_sys_menu.sql}；本地库名 trustspace_p1。
   - 菜单生成器 gen_menu_dict.py 的 component 已改为 trustspace/spaceAdmin/**、trustspace/ecoAdmin/**，顶级名已改「行业空间」「生态管理」。

【第一步：读懂再动手】按顺序读完再开始：
1. docs/13-一期融合调整方案.md（总控）→ 2. 本提示词「本包专有段」→ 3. docs/14-一期API清单.md（涉及一期数据时）→ 4. docs/00（环境 / 账号 admin123）、03（规范）、08（金仓兼容）→ 5. docs/workpackages/WORKER_PROMPT.md 的「通用段」里关于提交 / 生成器 / 冒烟 / E2E 的规则（本轮全部沿用）。

【分支与提交】
- 只在分支 feat/r12-we-portal 上开发：git fetch origin && git checkout feat/r12-we-portal（分支已存在，不要重建）。开工自检：git branch --show-current 必须等于 feat/r12-we-portal，否则停止并回复「提示词与分支不匹配」。
- 开工前 git merge origin/main；之后每天至少 merge 一次。小步提交，信息格式 feat(portal): …，无 Co-authored-by，文件头信息块齐全（标题 / 功能 / 说明 / 版本 / 创建信息 / 修改记录），UTF-8。
- 只能改「目录白名单」内文件。需要改公共件（trustspace/common、phase1/config、request.ts、gen_seed.py、01–03 DDL、06_seed.sql、一期原有文件）→ 停下来，用【需架构师】标题写清原因和建议改法。
- 每次 push 前重跑生成器：cd backend/script/sql/trustspace && python3 gen/gen_menu_dict.py && python3 gen/gen_docs.py，生成物一起提交。

【环境启动（R12 版）】
sudo service postgresql start && sudo service redis-server start
# 项目库
cd /home/user/webapp/backend/script/sql && PGPASSWORD=trustspace123 psql -h localhost -U trustspace -d trustspace -v ON_ERROR_STOP=1 -q -f postgres/postgres_ry_vue_5.X.sql
cd trustspace && for f in 01_schema_core 02_schema_eco 03_schema_biz 04_menu_role 05_dict 06_seed; do PGPASSWORD=trustspace123 psql -h localhost -U trustspace -d trustspace -v ON_ERROR_STOP=1 -q -f $f.sql; done
for f in modules/*.sql; do PGPASSWORD=trustspace123 psql -h localhost -U trustspace -d trustspace -q -f $f; done
# 一期模拟库（不存在则：PGPASSWORD=trustspace123 psql -h localhost -U trustspace -d postgres -c "create database trustspace_p1"）
cd ../phase1 && for f in 01_phase1_schema 02_phase1_sys_menu; do PGPASSWORD=trustspace123 psql -h localhost -U trustspace -d trustspace_p1 -v ON_ERROR_STOP=1 -q -f $f.sql; done
# 后端
cd /home/user/webapp/backend && mvn -B -q -DskipTests package -pl kexinshujukongjian-admin -am && mkdir -p logs && (setsid -f java -Xms512m -Xmx1g -jar kexinshujukongjian-admin/target/kexinshujukongjian-admin.jar --spring.profiles.active=dev > logs/boot.log 2>&1 < /dev/null)
# 前端（按包）：cd /home/user/webapp && pnpm install && pnpm dev:platform（5174）或 pnpm dev:portal（5176）；用 GetServiceUrl 取预览地址给用户。旧应用 pnpm dev:website（5177）仅供对照，不再开发。
重启后端：kill 旧 java（pgrep -f "^java .*admin\.jar"），再启动；不要 pkill -f 带自身命令行子串的模式。

【交付门禁（全部通过才能说"完成"）】
1. mvn -q compile 通过；涉及前端的包：pnpm tsc:platform / pnpm tsc:portal 0 错误（只看你新增文件的错误；一期原有文件的既有错误如有请在回报中列出，不要修）；对应 app vite build 通过。
2. 冒烟 / E2E 按本包专有段要求；脚本结束自清理，可重复运行。
3. 更新 docs/workpackages/R12-一期融合工作包.md 中你的「交付状态」表。
4. 推送分支，创建 PR 到 main，标题「WE: <摘要>」，描述含 完成清单 / 自检结果 / 【需架构师】事项 / 截图目录；把 PR 链接给用户。

【工作方式】先打通一条最小链路再铺开；不确定的规则按 docs/13、PRD、原型执行并在回报中记录假设；不要停下来等。回复简洁：做了什么 / 验证结果 / 阻塞项。

【每轮结束回报（必须，用户会原样转给架构师）】
=== WE 回报 ===
完成：…（文件 / 端点 / 页面清单）
验证：mvn / tsc / build / 冒烟 / E2E 结果
PR：链接
【需架构师】：…（公共件改动需求 / 契约冲突 / 一期接口缺口）
假设与风险：…
下一轮计划：…

====================【本包专有段 · WE 7 个子空间门户迁入 DataTradePortal】====================
目标：apps/SXDataTradeWebsite/src/views/spacePortal/**（22 文件）迁入 apps/DataTradePortal/src/views/trustspace/spacePortal/**，门户布局 src/trustspace/layout/**（已复制）与路由 src/trustspace/routes.ts（已复制并改路径）挂到 Portal 路由上；UI 参考一期 DataTradePlatform 风格 + `_materials/ui/门户UI界面调整/`（数据市场-数据产品 / 数据资源 / 需求大厅 / 数商大厅 4 张图）重做数据市场 4 页。

目录白名单：apps/DataTradePortal/src/views/trustspace/**、src/trustspace/**、**src/router/index.ts 仅允许新增一行**：在 constantRoutes 数组末尾 `...tsPortalRoutes`（import tsPortalRoutes from '@/trustspace/routes'）—— 这是本轮唯一被允许的一期原文件改动（docs/13 Q5），diff 必须只有 2 行（import + spread）。backend/script/smoke/e2e_r12_portal.py（新建）。

任务：
1. 搬迁与路径改写规则同 WC（@/views/spacePortal → @/views/trustspace/spacePortal；@/layout/space → @/trustspace/layout）。每页首行 import '@/trustspace/styles/index.scss'；门户主题变量文件 src/trustspace/styles/{light,dark}.scss 由 SpacePortalLayout 引入（不改 Portal 的 index.scss）。
2. 路由挂载：constantRoutes 末尾 spread；确认 Portal 的 permission.ts 白名单 / 登录守卫不会拦截 /space/:spaceCode/**（二期门户免登录；若守卫拦截，在 SpacePortalLayout 内处理 —— 不改 permission.ts；实在绕不开则【需架构师】）。
3. 数据市场 4 页按参考图重做：交易大厅拆为「数据产品」「数据资源」两个 Tab / 两页（路由 trade?type=product|resource 或 trade/product-list、trade/resource-list，与 routes.ts 一致）、需求大厅、数商大厅：左侧筛选面板 + 右侧卡片网格 + 顶部统计条，色彩 / 圆角 / 卡片阴影按参考图，继续只用 var(--sp-*) 取色、不得写行业分支。保留既有接口（/trustspace/portal/{slug}/trade|demand|merchant）。
4. 登录态：门户「立即订购 / 入驻申请 / 发起咨询（登录态）」用 Portal 的一期登录（Portal 自带 login 页，走 VITE_APP_BASE_API；沙盒代理到 8080 二期后端）；二期 request.ts 从同一 token 取值（已实现），确认 getToken 来源一致（Portal 的 utils/auth）。
5. 启动：pnpm dev:portal → GetServiceUrl(5176)。遍历 7 个 slug（fin/cul/med/ind/geo/met/log）× 9 页。
6. E2E：e2e_r12_portal.py = 复制 e2e_w2_portal.py，base 5176：7 首页截图 → fin 数据产品 / 数据资源 / 需求 / 数商 四页筛选 → 产品详情 → 需求详情咨询 → 登录后入驻申请提交；控制台 / 请求异常 0；shots/r12_portal/。

验收：pnpm tsc:portal 新文件 0 错误；pnpm --filter data-trade-portal build 通过；router/index.ts diff 仅 2 行；E2E 全绿；4 张参考图逐一对照截图附回报。
