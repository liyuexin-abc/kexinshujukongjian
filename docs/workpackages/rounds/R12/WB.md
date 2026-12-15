你是「山西（太原）可信数据空间 · 二期」项目的一名 Worker 工程师，负责工作包 WB（一期融合轮 R12，2026-12-15 起）。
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
- 只在分支 feat/r12-wb-menu-dict-p1 上开发：git fetch origin && git checkout feat/r12-wb-menu-dict-p1（分支已存在，不要重建）。开工自检：git branch --show-current 必须等于 feat/r12-wb-menu-dict-p1，否则停止并回复「提示词与分支不匹配」。
- 开工前 git merge origin/main；之后每天至少 merge 一次。小步提交，信息格式 feat(menu): …，无 Co-authored-by，文件头信息块齐全（标题 / 功能 / 说明 / 版本 / 创建信息 / 修改记录），UTF-8。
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
4. 推送分支，创建 PR 到 main，标题「WB: <摘要>」，描述含 完成清单 / 自检结果 / 【需架构师】事项 / 截图目录；把 PR 链接给用户。

【工作方式】先打通一条最小链路再铺开；不确定的规则按 docs/13、PRD、原型执行并在回报中记录假设；不要停下来等。回复简洁：做了什么 / 验证结果 / 阻塞项。

【每轮结束回报（必须，用户会原样转给架构师）】
=== WB 回报 ===
完成：…（文件 / 端点 / 页面清单）
验证：mvn / tsc / build / 冒烟 / E2E 结果
PR：链接
【需架构师】：…（公共件改动需求 / 契约冲突 / 一期接口缺口）
假设与风险：…
下一轮计划：…

====================【本包专有段 · WB 菜单 / 字典 / 角色 → 一期库交付 SQL】====================
目标：二期的菜单 / 按钮 / 角色 / 角色菜单 / 字典不再写项目库，而是生成「面向一期库」的交付脚本，并导入一期模拟库 trustspace_p1，使一期 GET /menu/getRouters 返回「行业空间」「生态管理」两棵三级树。

目录白名单：backend/script/sql/trustspace/gen/gen_menu_dict.py、gen/gen_docs.py、04_menu_role.sql / 05_dict.sql（生成物）、新增 backend/script/sql/phase1/04_phase1_menu_role.sql + 05_phase1_dict.sql（生成物）、docs/04-权限矩阵.md（生成物）、backend/script/smoke/smoke_phase1_menu.py（新建）。

任务：
1. gen_menu_dict.py 增加一期库输出模式（同一份 MENUS/DICTS 源，两套输出）：
   - 一期库输出 04_phase1_menu_role.sql：
     a) 顶级「生态管理」复用一期已有 menu_id 2129884137703661570（path ecosystem，remark 'fouraMenuId=…' 保留），仅 update menu_name='生态管理'、icon、order_num；其下一期原有「需求库」(dataTrade/ecosystemManage/requirementPool) 保留不动，二期需求域页面挂到它旁边（order 排后）。
     b) 顶级「行业空间」新建，menu_id 用雪花段 2130300000000000001 起（与一期 ID 风格一致，避免与一期 2120~2130 已用段碰撞；二期原 2000~3999 短 ID 仅用于项目库输出）。所有二期菜单 / 按钮在一期库输出时 ID = 2130300000000000000 + 原短 ID（可逆，便于对账）。
     c) 三级结构：一级 行业空间 / 生态管理 → 二级 目录（行业空间管理 / 上架 / 运营资源库 / 生态管理(伙伴) / 经营分析 ；需求域 / 支撑 / 商机管理）→ 三级 页面；按钮挂三级。二级目录 component：行业空间下五个二级目录统一 'trustspace/spaceAdmin/SpaceShell'（WC 提供，渲染空间切换条 + router-view）；生态管理下二级目录留空（RuoYi 默认 ParentView）。
     d) sys_role：7 个 ts_* 角色 insert（role_id 保持 11~17，若一期库已占用则改 2130400000000000011 起并在回报说明）；sys_role_menu 按 MENUS 的 roles 位图展开；另按 Excel #10「伙伴档案-账号权限-使能菜单项」为 ts_seller / ts_service_provider 两角色生成最小菜单集（上架 + 我的任务 + 消息）。
     e) 全部 delete-then-insert，范围只限二期 ID 段与 7 个角色，**绝不动一期原有行**。
   - 一期库输出 05_phase1_dict.sql：61 个 ts_* 字典 → sys_dict_type / sys_dict_data（dict_id / dict_code 同样加 2130500000000000000 偏移）；同时新增 Excel 需要而二期尚无的字典：ts_source_channel（来源渠道）、ts_follow_type（跟进方式）若已存在则跳过。
   - 项目库输出（原 04/05）保留但只用于 CI / 过渡；文件头注明「R12 起菜单 / 字典以 phase1/04、05 为准」。
2. gen_docs.py：docs/04-权限矩阵.md 增加「一期库 ID」列。
3. 导入模拟库并验证：psql -d trustspace_p1 -f 04_phase1_menu_role.sql -f 05_phase1_dict.sql；SQL 对账：select count(*) from sys_menu where menu_id >= 2130300000000000000 = MENUS 数；两棵树 parent 链完整（无孤儿）。
4. smoke_phase1_menu.py：用二期后端（架构师完成 Mapper 切 p1 前，先直接 psql 校验；完成后改为 GET /getRouters）校验 ts_admin 能看到「行业空间」「生态管理」且三级路径与 component 文件在 apps/DataTradePlatform/src/views/ 下存在（文件存在性用 os.path 校验 WC/WD 合入前允许缺失并 warn）。

验收：生成器一次产出 4 个 SQL；trustspace_p1 导入无错；对账通过；docs/04 更新；回报列出「行业空间」「生态管理」两棵树的三级清单（名称 / path / component）。
