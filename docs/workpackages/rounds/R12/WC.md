你是「山西（太原）可信数据空间 · 二期」项目的一名 Worker 工程师，负责工作包 WC（一期融合轮 R12，2026-12-15 起）。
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
- 只在分支 feat/r12-wc-platform-space 上开发：git fetch origin && git checkout feat/r12-wc-platform-space（分支已存在，不要重建）。开工自检：git branch --show-current 必须等于 feat/r12-wc-platform-space，否则停止并回复「提示词与分支不匹配」。
- 开工前 git merge origin/main；之后每天至少 merge 一次。小步提交，信息格式 feat(platform): …，无 Co-authored-by，文件头信息块齐全（标题 / 功能 / 说明 / 版本 / 创建信息 / 修改记录），UTF-8。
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
4. 推送分支，创建 PR 到 main，标题「WC: <摘要>」，描述含 完成清单 / 自检结果 / 【需架构师】事项 / 截图目录；把 PR 链接给用户。

【工作方式】先打通一条最小链路再铺开；不确定的规则按 docs/13、PRD、原型执行并在回报中记录假设；不要停下来等。回复简洁：做了什么 / 验证结果 / 阻塞项。

【每轮结束回报（必须，用户会原样转给架构师）】
=== WC 回报 ===
完成：…（文件 / 端点 / 页面清单）
验证：mvn / tsc / build / 冒烟 / E2E 结果
PR：链接
【需架构师】：…（公共件改动需求 / 契约冲突 / 一期接口缺口）
假设与风险：…
下一轮计划：…

====================【本包专有段 · WC 行业空间模块迁入 DataTradePlatform】====================
目标：apps/SXDataTradeWebsite/src/views/spaceAdmin/**（35 文件）+ views/trustspace/**（2）全部迁入 apps/DataTradePlatform/src/views/trustspace/spaceAdmin/**，在一期 Platform 工程内经一期登录后、由一期菜单（WB）进入即可使用，UI 沿用一期 Platform 风格（Layout / 侧栏 / 顶栏为一期原件，页面内继续用 ts-* 积木）。

目录白名单：apps/DataTradePlatform/src/views/trustspace/spaceAdmin/**、src/trustspace/**（api/store/hooks/enums/utils/components 可按需修补，但要兼容 WD 同时使用；改 request.ts 需【需架构师】）、backend/script/smoke/e2e_r12_space.py（新建）。不得改 apps/DataTradePlatform 其他任何文件（含 layout / router / store / permission.ts / main.ts / index.scss）。

任务：
1. 搬迁：cp -r views/spaceAdmin → views/trustspace/spaceAdmin；全局路径改写：
   @/api/trustspace → @/trustspace/api；@/utils/request → @/trustspace/request；@/store/modules/space → @/trustspace/store/space；@/store/modules/tsMessage → @/trustspace/store/tsMessage；@/hooks/trustspace → @/trustspace/hooks；@/enums/trustspace → @/trustspace/enums；@/utils/trustspace → @/trustspace/utils；@/components/trustspace → @/trustspace/components；@/views/spaceAdmin → @/views/trustspace/spaceAdmin。
   每个页面 <script setup> 首行加 import '@/trustspace/styles/index.scss'（vite 去重）。
2. 新建 views/trustspace/spaceAdmin/SpaceShell.vue：二级目录壳（WB 菜单 component 指向它）：顶部一条 ts-space-bar（当前空间徽标 SpaceBadge + el-dropdown 切换空间（useSpaceStore.mySpaces / setCurrentSpace）+ 未读消息入口（useTsMessageStore，跳 eco/message）），下方 <router-view>。原二期 Navbar / Sidebar 里的空间切换与消息铃铛功能全部由此壳承接（一期 Navbar 不可改）。
3. 二期依赖一期框架件的差异处理：原 SXDataTradeWebsite 改过的公共件（Breadcrumb/DictTag/FileUpload/TagsView/AppMain/settings 等）在 Platform 内一律用一期原件；页面若依赖二期改动（如 DictTag 新增 prop、FileUpload 返回格式），在 src/trustspace/components/ 下复制一份带 Ts 前缀的组件（TsDictTag / TsFileUpload）并改页面引用，不改一期组件。
4. 字典：页面 useDict 走一期（Platform 自带，调 VITE_APP_BASE_API/system/dict/data/type/*）；沙盒 VITE_APP_PROXY_TARGET 指向二期后端 8080，二期后端项目库仍有 ts_* 字典（05_dict.sql），可直接用。
5. 菜单：等 WB 的 04_phase1_menu_role.sql 合入前，本地先把 04_menu_role.sql（component 已是 trustspace/spaceAdmin/**）导入项目库，用 ts_admin 登录 Platform（5174）即可看到菜单并进入页面。
6. 启动：pnpm dev:platform → GetServiceUrl(5174)。登录 ts_admin/admin123（走 8080 二期后端的 /auth/login，同框架）。逐页点通 P01–P13 全部页面与弹窗。
7. E2E：e2e_r12_space.py = 复制 e2e_w1_shelf.py 结构，base 改 5174，登录后走「空间列表 → 运营中心 → 上架管理（候选弹窗 / 下架弹窗）→ 门户配置 → 经营分析」；控制台 / 请求异常 0；截图目录 backend/script/smoke/shots/r12_space/。
8. 回报附：迁移文件清单、改动的 src/trustspace/** 文件（供 WD 同步）、一期原有文件 vue-tsc 既有错误清单（不修）。

验收：pnpm tsc:platform 对 views/trustspace/** 与 src/trustspace/** 0 错误；pnpm --filter data-trade-platform build 通过；E2E 全绿；SpaceShell 在 5 个二级目录下均正常切换空间。
