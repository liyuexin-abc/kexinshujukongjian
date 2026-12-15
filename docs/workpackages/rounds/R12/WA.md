你是「山西（太原）可信数据空间 · 二期」项目的一名 Worker 工程师，负责工作包 WA（一期融合轮 R12，2026-12-15 起）。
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
- 只在分支 feat/r12-wa-phase1-gateway 上开发：git fetch origin && git checkout feat/r12-wa-phase1-gateway（分支已存在，不要重建）。开工自检：git branch --show-current 必须等于 feat/r12-wa-phase1-gateway，否则停止并回复「提示词与分支不匹配」。
- 开工前 git merge origin/main；之后每天至少 merge 一次。小步提交，信息格式 feat(phase1): …，无 Co-authored-by，文件头信息块齐全（标题 / 功能 / 说明 / 版本 / 创建信息 / 修改记录），UTF-8。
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
4. 推送分支，创建 PR 到 main，标题「WA: <摘要>」，描述含 完成清单 / 自检结果 / 【需架构师】事项 / 截图目录；把 PR 链接给用户。

【工作方式】先打通一条最小链路再铺开；不确定的规则按 docs/13、PRD、原型执行并在回报中记录假设；不要停下来等。回复简洁：做了什么 / 验证结果 / 阻塞项。

【每轮结束回报（必须，用户会原样转给架构师）】
=== WA 回报 ===
完成：…（文件 / 端点 / 页面清单）
验证：mvn / tsc / build / 冒烟 / E2E 结果
PR：链接
【需架构师】：…（公共件改动需求 / 契约冲突 / 一期接口缺口）
假设与风险：…
下一轮计划：…

====================【本包专有段 · WA 一期网关 p1 / API 实现 + 一期种子 + sys_* 读取切 p1】====================
目标：让 trustspace.phase1.gateway=p1 时，二期全部一期数据（资源 / 产品 / 订单 / 主体 / 人员）来自一期库 p1（开发 = 模拟库）或一期 API，且 ts 模块不再从项目库读 sys_user / sys_dept / sys_role。

目录白名单：
- backend/.../trustspace/phase1/impl/db/**、impl/api/**、dto/**（可加字段，不删不改已有字段）
- backend/.../trustspace/{insight,project,message,partner,space,task,capability}/** 中「读取 sys_user/sys_dept/sys_role/sys_user_role」的那几处（见下）
- backend/script/sql/phase1/gen_phase1_seed.py（新建）→ 生成 03_phase1_seed.sql
- backend/script/smoke/smoke_phase1_gateway.py（新建）
不得改：phase1/config/**、phase1/client/**、gateway/** 接口签名、impl/local/**（保留到架构师删除）、system 模块、01–06 SQL、gen_seed.py。

任务：
1. 参照已完成的 impl/db/P1DbProductGatewayImpl + impl/api/P1ApiProductReader，补齐：
   - P1DbResourceGatewayImpl（data_resource；上架 = register_status '02' / status '1' 且 del_flag '0'；字段 listFields 来自 item_list_str（JSON 或逗号串，解析失败返回空）；categoryTree 来自 industry_category 两级）+ P1ApiResourceReader（GET /data-resource/list、GET /data-resource/{resourceId}，见 docs/14 #6）
   - P1DbOrderGatewayImpl（trader_order；状态映射与有效订单条件用 P1SqlSupport.ORDER_STATUS_EXPR / orderStatusCond / ORDER_ALIVE；spaceId → 行业 via P1SqlSupport.industryOfSpace，匹配 o.industry_cat_code；dailyStat/sumStat/productTradeAmount 按此口径；createOrder：api.enabled → POST /traderOrder（docs/14「新增TraderOrder管理」），否则抛 ServiceException("下单须经一期接口，当前未启用")）+ P1ApiOrderReader（GET /traderOrder/list、GET /traderOrder/{id}）
   - P1DbSubjectGatewayImpl（主体 = dt_company_auth_apply（org_name/credit_code/legal_rep_name/registered_address/logo/create_time）∪ dt_person_auth_apply（real_name）；subjectId = apply_id；currentUserSubjectId：先查 ts_partner.account_user_id（原逻辑），为空再按 sys_user.identity_id → dt_company_auth_apply.identity_id）+ P1ApiSubjectReader（GET /connConnector/certifiedSubjectOptions、GET /bill/subjectInfo）
   - P1DbUserGatewayImpl（p1 sys_user ⋈ sys_dept，同 LocalUserGatewayImpl 语义）+ 新增方法 listBySubject(identityId)（docs/14 #18，sys_user.identity_id）—— 接口签名新增需【需架构师】？不需要：Phase1UserGateway 允许新增默认方法 default List<P1UserDTO> listBySubject(String identityId){return List.of();}，在 local 实现保持默认。
   均加 @ConditionalOnProperty(prefix="trustspace.phase1", name="gateway", havingValue="p1")。
2. ts 模块直读 sys_* 的 5 处改为注入 @Qualifier("p1JdbcTemplate") JdbcTemplate 或经 Phase1UserGateway：
   TsPerfService（414/427 行 sys_dept/sys_user）、TsProjectStatService（265 行子查询 sys_dept → 改为先查 p1 部门名 Map 再回填）、TsProjectServiceImpl（859 行 sys_user⋈sys_user_role⋈sys_role → p1）、TsMessageServiceImpl（SysUserMapper/SysRoleMapper/SysUserRoleMapper 查询 → p1 JdbcTemplate SQL）、LocalUserGatewayImpl 不动。
   注意：跨库不能 join —— 凡原来「ts_* join sys_*」的 SQL 必须拆成两步（先取 ID 集合再 in 查询，≤ 1000 个分批）。
3. 一期种子：新建 backend/script/sql/phase1/gen_phase1_seed.py，把 gen_seed.py gen_p1() 的业务内容（7 行业 × 主体 5 / 资源 6 / 产品 6 + 240 单 + 买方主体）改写为一期真实表 insert：
   dt_company_auth_apply（apply_id=原 subject_id, identity_id='ID'+subject_id, org_name, credit_code, auth_status '1', consumer_certified/provider_certified '1', del_flag '0'）、
   data_resource（resource_id, resource_no=原 code, resource_name, industry=行业码, identity_id, resource_owner=主体名, item_list_str=字段 JSON, register_status '02'/'03', status '1', del_flag '0'）、
   data_product（prod_id, prod_no, product_name, product_type 映射 API→'02' DATASET→'01' REPORT→'04' MODEL→'03', industry/industry_id=行业码, identity_id, provider_name, delivery_method API→'03' 文件→'01' 隐私计算→'02', pricing_way, pricing_amount, list_status '2'/'0', del_flag '0'）、
   trader_order（order_id, order_no, product_id, product_name, buyer_id=买方 apply_id, buyer_name, seller_company_no=卖方 identity_id, total_amount, order_status 映射 FINISHED→9+delivery_status '1' / DELIVERING→9+'2' / PAID→5 / CREATED→0 / CLOSED→-2, industry_cat_code=行业码, create_time=order_time, del_flag '0'）、
   sys_dept / sys_user / sys_role / sys_user_role / sys_dict_type / sys_dict_data（把 06_seed.sql 与 05_dict.sql 中的 sys_* 原样搬入，sys_user 补 enroll_type '0'、person_or_company '1'、identity_id 对应主体；sys_role 与 04_menu_role.sql 中的 7 个 ts_* 角色一致）。
   ID 必须与原 ts_p1_* 一致（二期 ts_shelf_item.obj_id / ts_prd_space_rel 等引用这些 ID）。输出 03_phase1_seed.sql（delete-then-insert，PG / 金仓兼容），并写进 docs/13 §6。
4. 冒烟 smoke_phase1_gateway.py：以 TS_P1_GATEWAY=p1 启动后端，比对 local 与 p1 两种模式下
   GET /trustspace/shelf/candidate/products|resources（数量 / 首行 ID）、GET /trustspace/portal/fin/home（recommendProducts 非空）、GET /trustspace/workbench/space（订单统计非 0）、GET /trustspace/perf/board?dim=OWNER（deptName 非空）—— 允许数值差异但不得 500；负向：对 p1 执行任一写 Mapper 必须得到「一期库只读」提示（可用 /system/user 新增用户验证，架构师切 Mapper 前先跳过此项）。
5. 既有 11 个 smoke 在 gateway=p1 下跑一遍，记录差异到回报。

验收：mvn 0；gateway=p1 启动无异常；smoke_phase1_gateway 全绿；docs/14 §附 #6 #7 #8 #18 #26 标「已实现」。
