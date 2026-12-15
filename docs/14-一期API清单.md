# 14 · 一期 API 清单（apifox 共享文档 da518918 · 2026-12-15 抓取）

- 来源：https://s.apifox.cn/da518918-9ffb-449e-8080-960eb34db849（密码保护）；原始数据 `_materials/phase1/apifox/`（tree.json / apis/*.json / data-schemas.json / api_index.json）
- 共 **862** 个接口：数据交易模块平台 519、数据交易门户模块平台 151、workflow审批流 29、系统管理 147、资源管理 16
- 公共请求头：`Authorization: Bearer <token>`、`clientid`（与二期同为 RuoYi-Vue-Plus 5.6.1 sa-token 约定）
- 二期调用约定（docs/13 D2）：**查询优先一期 API**；一期无查询接口的只读需求 → 二期 `@DS("p1")` 只读查询接口；**写操作一律一期 API**。

## 数据交易模块平台（519）

| 方法 | 路径 | 名称 | 分组 | 查询参数 | 请求体 | 响应 |
|---|---|---|---|---|---|---|
| POST | `/comment` | 新增评论 | 通用订单模块 > 订单管理 > 买方 |  | CommentBo | RLong |
| POST | `/traderOrder/cancel` | 买方取消订单 | 通用订单模块 > 订单管理 > 买方 |  | OrderVoucherAuditBo | RVoid |
| POST | `/traderOrder/sellerAudit` | 卖方订单审核（状态 0）。 | 通用订单模块 > 订单管理 > 卖方 |  | TraderOrderAuditBo | RVoid |
| GET | `/traderOrder/list` | 获取订单列表 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller | createDept, createBy, createTime, updateBy, updateTime, params.key.key, orderId, orderNo … |  | TableDataInfoTraderOrderVo |
| POST | `/traderOrder/export` | 导出TraderOrder管理列表 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller | createDept, createBy, createTime, updateBy, updateTime, params.key.key, orderId, orderNo … |  |  |
| GET | `/traderOrder/{id}` | 订单详情 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller | userType |  | RTraderOrderVo |
| POST | `/traderOrder` | 新增TraderOrder管理 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  | TraderOrderBo | RVoid |
| PUT | `/traderOrder` | 修改TraderOrder管理 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  | TraderOrderBo | RVoid |
| DELETE | `/traderOrder/{TraderOrderIds}` | 删除TraderOrder管理 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  |  | RVoid |
| POST | `/traderOrder/sellerAudit` | 卖方订单审核（状态 0）。 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  | TraderOrderAuditBo | RVoid |
| POST | `/traderOrder/auditInfo` | 订单审核页回显 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderVoucherAuditBo | RTraderOrderAuditVo |
| POST | `/traderOrder/contractAudit` | 平台管理员合同审核 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderVoucherAuditBo | RVoid |
| POST | `/traderOrder/confirmPayment` | 卖方确认支付凭证 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderVoucherAuditBo | RVoid |
| POST | `/traderOrder/financeAudit` | 财务审核支付凭证 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderVoucherAuditBo | RVoid |
| POST | `/traderOrder/adminAudit` | 平台管理员审核 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderVoucherAuditBo | RVoid |
| POST | `/traderOrder/openService` | 确认开通服务 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderVoucherAuditBo | RVoid |
| POST | `/traderOrder/adjustRate` | 调整服务费费率 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderRateAdjustBo | RVoid |
| POST | `/traderOrder/mainApp/start/{orderId}` | 发起订单主流程审批 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  |  | RLong |
| POST | `/traderOrder/mainApp/approve` | 订单主流程-审批通过 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderMainAppHandleBo | RVoid |
| POST | `/traderOrder/mainApp/reject` | 订单主流程-审批驳回 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderMainAppHandleBo | RVoid |
| POST | `/traderOrder/mainApp/completeWait/{orderId}` | 订单主流程-推进等待节点 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  |  | RVoid |
| POST | `/traderOrder/upload` | 文件上传测试 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  | form:file | RString |
| GET | `/traderOrder/list/pendingAudit` | 待审核列表 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, auditNo … |  | TableDataInfoTraderOrderAuditBillVo |
| POST | `/traderOrder/open` | 订单开通 | 通用订单模块 > 订单管理 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderVoucherAuditBo | RVoid |
| POST | `/agreement/upload` | 上传订单合同 | 通用订单模块 > 订单管理 > 订单审核接口 > 1、订单审核接口状态控制版v1 |  | form:file,orderId,orderNo,partyRole |  |
| POST | `/orderFile/upload` | 上传订单文件凭证 | 通用订单模块 > 订单管理 > 订单审核接口 > 1、订单审核接口状态控制版v1 |  | OrderVoucherUploadBo | RListTraderOrderFileVo |
| POST | `/traderOrder/confirmPayment` | 卖方确认支付凭证 | 通用订单模块 > 订单管理 > 订单审核接口 > 1、订单审核接口状态控制版v1 |  | OrderVoucherAuditBo | RVoid |
| GET | `/traderOrder/{id}/{userType}` | 获取订单详细信息 | 通用订单模块 > 订单管理 > 订单审核接口 > 1、订单审核接口状态控制版v1 |  |  | RTraderOrderVo |
| POST | `/traderOrder/financeAudit` | 财务审核支付凭证 | 通用订单模块 > 订单管理 > 订单审核接口 > 1、订单审核接口状态控制版v1 |  | OrderVoucherAuditBo | RVoid |
| POST | `/traderOrder/adminAudit` | 平台管理员审核 | 通用订单模块 > 订单管理 > 订单审核接口 > 1、订单审核接口状态控制版v1 |  | OrderVoucherAuditBo | RVoid |
| POST | `/traderOrder/adjustRate` | 调整服务费费率 | 通用订单模块 > 订单管理 > 订单审核接口 > 1、订单审核接口状态控制版v1 |  | OrderRateAdjustBo | RVoid |
| POST | `/traderOrder/contractAudit` | 平台管理员合同审核 | 通用订单模块 > 订单管理 > 订单审核接口 > 1、订单审核接口状态控制版v1 |  | OrderVoucherAuditBo | RVoid |
| POST | `/traderOrder/mainApp/approve` | 订单主流程-审批通过 | 通用订单模块 > 订单管理 > 订单审核接口 > 2、订单审批流接口审批流全流程版v2 |  | OrderMainAppHandleBo | RVoid |
| POST | `/traderOrder/mainApp/reject` | 订单主流程-审批驳回 | 通用订单模块 > 订单管理 > 订单审核接口 > 2、订单审批流接口审批流全流程版v2 |  | OrderMainAppHandleBo | RVoid |
| POST | `/agreement/mainApp/upload` | 上传订单合同 | 通用订单模块 > 订单管理 > 订单审核接口 > 2、订单审批流接口审批流全流程版v2 |  | form:file,orderId,orderNo,partyRole |  |
| POST | `/orderFile/mainApp/upload` | 上传订单文件凭证（主流程） | 通用订单模块 > 订单管理 > 订单审核接口 > 2、订单审批流接口审批流全流程版v2 | orderId, orderNo, partyRole, fileType, approved, auditRemark | form:file | RTraderOrderFileVo |
| POST | `/orderAudit/contract/approve` | 订单-审批通过 | 通用订单模块 > 订单管理 > 订单审核接口 > 3、订单审核工作流拆分 v3 |  |  |  |
| POST | `/orderAudit/contract/reject` | 订单-审批驳回 | 通用订单模块 > 订单管理 > 订单审核接口 > 3、订单审核工作流拆分 v3 |  |  |  |
| POST | `/traderOrder/auditInfo` | 订单审核页回显 | 通用订单模块 > 订单管理 |  | OrderVoucherAuditBo | RTraderOrderAuditVo |
| GET | `/traderOrder/list` | 获取订单列表 | 通用订单模块 > 订单管理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, orderId, orderNo … |  | TableDataInfoTraderOrderVo |
| GET | `/traderOrder/list/pendingAudit` | 待审核列表 | 通用订单模块 > 订单管理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, auditNo … |  | TableDataInfoTraderOrderAuditBillVo |
| POST | `/traderOrder` | 新增TraderOrder管理 | 通用订单模块 > 订单管理 |  | TraderOrderBo | RVoid |
| PUT | `/traderOrder` | 修改TraderOrder管理 | 通用订单模块 > 订单管理 |  | TraderOrderBo | RVoid |
| GET | `/traderOrder/{id}` | 订单详情 | 通用订单模块 > 订单管理 | userType |  | RTraderOrderVo |
| POST | `/contract/sign` | 签署数字合约（对接京东数字合约服务） | 通用订单模块 > 订单电子合约管理 |  | TraderOrderBo | RDigitalContractSignVo |
| POST | `api/digital-contract/platform/simulate-sign-and-push/{contractNo}` | 联调辅助：模拟签署完成并推送到本平台回调接口 | 通用订单模块 > 订单电子合约管理 |  |  | RVoid |
| DELETE | `api/digital-contract/platform/delete/{contractNo}` | 绑定/解绑合约（未提交审批前），并回调本平台解绑订单关系 | 通用订单模块 > 订单电子合约管理 | orderNo |  | RVoid |
| GET | `/contract/orderNo/{orderNo}` | 根据订单编号查询电子合约列表 | 通用订单模块 > 订单电子合约管理 |  |  | RListTraderOrderContractVo |
| GET | `/contract/contractNo/{contractNo}` | 根据合约标识查询合约信息 | 通用订单模块 > 订单电子合约管理 |  |  | RTraderOrderContractVo |
| GET | `/contract/order/{orderId}` | 根据订单ID查询电子合约列表 | 通用订单模块 > 订单同步 > 订单电子合约Controller |  |  | RListTraderOrderContractVo |
| DELETE | `/contract/{ids}` | 删除订单电子合约 | 通用订单模块 > 订单同步 > 订单电子合约Controller |  |  | RVoid |
| POST | `/contract/callback/signed` | 对方平台回调：合约状态/详情推送 | 通用订单模块 > 订单同步 > 订单电子合约Controller |  | DigitalContractPushBo | RVoid |
| POST | `/contract/callback/unbind` | 对方平台回调：空白合约删除解绑 | 通用订单模块 > 订单同步 > 订单电子合约Controller |  | DigitalContractUnbindBo | RVoid |
| GET | `/contract/list` | 查询订单电子合约列表 | 通用订单模块 > 订单同步 > 订单电子合约Controller | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, orderId … |  | TableDataInfoTraderOrderContractVo |
| POST | `/contract/export` | 导出订单电子合约列表 | 通用订单模块 > 订单同步 > 订单电子合约Controller | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, orderId … |  |  |
| GET | `/contract/{id}` | 获取订单电子合约详细信息 | 通用订单模块 > 订单同步 > 订单电子合约Controller |  |  | RTraderOrderContractVo |
| GET | `/contract/orderNo/{orderNo}` | 根据订单编号查询电子合约列表 | 通用订单模块 > 订单同步 > 订单电子合约Controller |  |  | RListTraderOrderContractVo |
| GET | `/contract/contractNo/{contractNo}` | 根据合约标识查询合约信息 | 通用订单模块 > 订单同步 > 订单电子合约Controller |  |  | RTraderOrderContractVo |
| POST | `/contract` | 新增订单电子合约 | 通用订单模块 > 订单同步 > 订单电子合约Controller |  | TraderOrderContractBoAddGroup | RVoid |
| PUT | `/contract` | 修改订单电子合约 | 通用订单模块 > 订单同步 > 订单电子合约Controller |  | TraderOrderContractBoEditGroup | RVoid |
| GET | `/contract/sign/guide/{orderId}` | 签署数字合约前置查询（供前端按角色跳转） | 通用订单模块 > 订单同步 > 订单电子合约Controller |  |  | RDigitalContractSignGuideVo |
| POST | `/contract/sign` | 签署数字合约（对接京东数字合约服务） | 通用订单模块 > 订单同步 > 订单电子合约Controller |  | TraderOrderBo | RDigitalContractSignVo |
| POST | `/contract/callback/bind` | 订单与数字合约绑定 / 解绑（业务侧与对方平台共用） | 通用订单模块 > 订单同步 > 订单电子合约Controller |  | DigitalContractBindBo | RVoid |
| POST | `/agreement/upload` | 上传订单合同 | 通用订单模块 > 订单同步 > 订单合同Controller | orderId, orderNo, partyRole, fileType, approved, auditRemark | form:file | RTraderOrderFileVo |
| GET | `/agreement/list` | 查询订单合同列表 | 通用订单模块 > 订单同步 > 订单合同Controller | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, orderId … |  | TableDataInfoTraderOrderAgreementVo |
| POST | `/agreement/export` | 导出订单合同列表 | 通用订单模块 > 订单同步 > 订单合同Controller | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, orderId … |  |  |
| GET | `/agreement/{id}` | 获取订单合同详细信息 | 通用订单模块 > 订单同步 > 订单合同Controller |  |  | RTraderOrderAgreementVo |
| GET | `/agreement/order/{orderId}` | 根据订单ID查询合同列表 | 通用订单模块 > 订单同步 > 订单合同Controller |  |  | RListTraderOrderAgreementVo |
| GET | `/agreement/orderNo/{orderNo}` | 根据订单编号查询合同列表 | 通用订单模块 > 订单同步 > 订单合同Controller |  |  | RListTraderOrderAgreementVo |
| POST | `/agreement` | 新增订单合同 | 通用订单模块 > 订单同步 > 订单合同Controller |  | TraderOrderAgreementBoAddGroup | RVoid |
| PUT | `/agreement` | 修改订单合同 | 通用订单模块 > 订单同步 > 订单合同Controller |  | TraderOrderAgreementBoEditGroup | RVoid |
| GET | `/agreement/confirmInfo/{orderId}` | 确认合同信息回显 | 通用订单模块 > 订单同步 > 订单合同Controller |  |  | RTraderOrderAgreementVo |
| DELETE | `/agreement/{ids}` | 删除订单合同 | 通用订单模块 > 订单同步 > 订单合同Controller |  |  | RVoid |
| POST | `/agreement/confirmInfo/submit` | 确认合同信息提交 | 通用订单模块 > 订单同步 > 订单合同Controller |  |  | RVoid |
| POST | `/tradingStrategyGrant` | 3.3 数据交易控制指令获取 | 通用订单模块 > 订单同步 > 第三方连接器对接接口 |  | TradingStrategyGrantRequest | ConnectorApiResponseTradingStrategyGrantDataVo |
| POST | `/deliveryStatusReport` | 数据交付状态上报 | 通用订单模块 > 订单同步 > 第三方连接器对接接口 |  | DeliveryStatusReportRequest | ConnectorApiResponseVoid |
| POST | `/deliveryUsageReport` | 连接器交付使用成功上报 | 通用订单模块 > 订单同步 > 第三方连接器对接接口 |  |  | ConnectorApiResponseInteger |
| POST | `/integrityCheck/report` | 完整性校验结果上报（供外部平台推送） | 通用订单模块 > 订单同步 > 第三方连接器对接接口 |  |  | ConnectorApiResponseVoid |
| POST | `/api/connector/third-party/integrity-check/report` | 模拟第三方接收完整性校验上报（联调占位，正式环境替换为真实第三方 URL） | 通用订单模块 > 订单同步 > 第三方连接器对接接口 |  | IntegrityCheckReportRequest | RVoid |
| POST | `/function/v1/external/contract/policy/info` | 查询策略合约信息（透传，不落库） | 通用订单模块 > 订单同步 > 第三方连接器对接接口 |  | JSONObject | DigitalContractPlatformApiResponseObject |
| POST | `/function/v1/external/contract/policy/integrity-check` | 完整性校验上报（透传并落库响应字段） | 通用订单模块 > 订单同步 > 第三方连接器对接接口 |  | JSONObject | DigitalContractPlatformApiResponseObject |
| POST | `/function/v1/external/contract/policy/syntax-parse` | 语法解析上报 | 通用订单模块 > 订单同步 > 第三方连接器对接接口 |  | JSONObject | DigitalContractPlatformApiResponseObject |
| POST | `/function/v1/external/contract/policy/semantic-parse` | 语义解析上报 | 通用订单模块 > 订单同步 > 第三方连接器对接接口 |  | JSONObject | DigitalContractPlatformApiResponseObject |
| POST | `/function/v1/external/contract/policy/behavior-check` | 行为校验上报 | 通用订单模块 > 订单同步 > 第三方连接器对接接口 |  | JSONObject | DigitalContractPlatformApiResponseObject |
| POST | `/function/v1/external/contract/policy/action-execute` | 操作执行上报 | 通用订单模块 > 订单同步 > 第三方连接器对接接口 |  | JSONObject | DigitalContractPlatformApiResponseObject |
| POST | `/infoReport` | 3.21 运行监测和业务数据上报 | 通用订单模块 > 订单同步 > 第三方连接器对接接口 |  | InfoReportRequest | ConnectorApiResponseVoid |
| GET | `/traderOrder/list` | 获取订单列表 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller | createDept, createBy, createTime, updateBy, updateTime, params.key.key, orderId, orderNo … |  | TableDataInfoTraderOrderVo |
| GET | `/traderOrder/list/pendingAudit` | 待审核列表 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, auditNo … |  | TableDataInfoTraderOrderAuditBillVo |
| POST | `/traderOrder/export` | 导出TraderOrder管理列表 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller | createDept, createBy, createTime, updateBy, updateTime, params.key.key, orderId, orderNo … |  |  |
| GET | `/traderOrder/{id}` | 订单详情 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller | userType |  | RTraderOrderVo |
| POST | `/traderOrder` | 新增TraderOrder管理 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  | TraderOrderBo | RVoid |
| PUT | `/traderOrder` | 修改TraderOrder管理 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  | TraderOrderBo | RVoid |
| DELETE | `/traderOrder/{TraderOrderIds}` | 删除TraderOrder管理 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  |  | RVoid |
| POST | `/traderOrder/sellerAudit` | 卖方订单审核（状态 0）。 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  | TraderOrderAuditBo | RVoid |
| POST | `/traderOrder/auditInfo` | 订单审核页回显 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderVoucherAuditBo | RTraderOrderAuditVo |
| POST | `/traderOrder/contractAudit` | 平台管理员合同审核 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderVoucherAuditBo | RVoid |
| POST | `/traderOrder/confirmPayment` | 卖方确认支付凭证 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderVoucherAuditBo | RVoid |
| POST | `/traderOrder/financeAudit` | 财务审核支付凭证 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderVoucherAuditBo | RVoid |
| POST | `/traderOrder/adminAudit` | 平台管理员审核 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderVoucherAuditBo | RVoid |
| POST | `/traderOrder/open` | 订单开通 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderVoucherAuditBo | RVoid |
| POST | `/traderOrder/openService` | 确认开通服务 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderVoucherAuditBo | RVoid |
| POST | `/traderOrder/adjustRate` | 调整服务费费率 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderRateAdjustBo | RVoid |
| POST | `/traderOrder/mainApp/start/{orderId}` | 发起订单主流程审批 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  |  | RLong |
| POST | `/traderOrder/mainApp/approve` | 订单主流程-审批通过 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderMainAppHandleBo | RVoid |
| POST | `/traderOrder/mainApp/reject` | 订单主流程-审批驳回 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  | OrderMainAppHandleBo | RVoid |
| POST | `/traderOrder/mainApp/completeWait/{orderId}` | 订单主流程-推进等待节点 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  |  | RVoid |
| POST | `/traderOrder/upload` | 文件上传测试 | 通用订单模块 > 订单同步 > 数据交易平台-订单管理 Controller |  | form:file | RString |
| DELETE | `/comment/{commentId}` | 删除评论 | 评价管理 > 买方 |  |  | RVoid |
| GET | `/comment/list` | 查询评论列表 | 评价管理 > 买方 | productName, dataProvider, gradeLevel, startDate, endDate, pageSize, pageNum, orderByColumn … |  | TableDataInfoCommentVo |
| GET | `/comment/{commentId}` | 查询评论详情 | 评价管理 > 买方 |  |  | RCommentDetailVo |
| GET | `/comment/list` | 查询评论列表 | 评价管理 > 卖方 | productName, dataProvider, gradeLevel, startDate, endDate, pageSize, pageNum, orderByColumn … |  | TableDataInfoCommentVo |
| GET | `/comment/{commentId}` | 查询评论详情 | 评价管理 > 卖方 |  |  | RCommentDetailVo |
| PUT | `/comment/{commentId}` | 更新评论状态 | 评价管理 > 平台方 | status |  | RVoid |
| GET | `/comment/list` | 查询评论列表 | 评价管理 > 平台方 | productName, dataProvider, gradeLevel, startDate, endDate, pageSize, pageNum, orderByColumn … |  | TableDataInfoCommentVo |
| GET | `/comment/{commentId}` | 查询评论详情 | 评价管理 > 平台方 |  |  | RCommentDetailVo |
| GET | `/user/checkCreditCode` | 检查统一社会信用代码是否可添加 | 登录 > 数据交易平台 - 用户 | creditCode |  | RBoolean |
| POST | `/user/userAdd` | 用户注册 | 登录 > 数据交易平台 - 用户 |  | DataTradeUserEnrollBo | RVoid |
| GET | `/user/status` | 获取当前登录用户认证状态 | 登录 > 数据交易平台 - 用户 |  |  | RTradeUserStatusVo |
| GET | `/user/authProgress` | 获取当前登录用户主体认证审批进度 | 登录 > 数据交易平台 - 用户 |  |  | RAuthApplyProgressVo |
| GET | `/user/customerManagers` | 获取客户经理列表 | 登录 > 数据交易平台 - 用户 |  |  | RListTradeUserStatusVo |
| POST | `/companyAuthApply` | 提交企业认证申请（保存 + 发起审批流程） | 登录 > 数据交易平台-公司法人主体认证申请 |  | DtCompanyAuthApplyBoAddGroup | RVoid |
| POST | `/personAuthApply` | 提交个人认证申请（保存 + 发起审批流程） | 登录 > 数据交易平台-个人主体认证申请 |  | DtPersonAuthApplyBoAddGroup | RVoid |
| GET | `/data-product/listing-approvals/page` | 分页列表 | 数据产品相关接口 > 数据交易后台产品审批 | approvalNo, productName, prodNo, dataSourceStatus, productType, industryId, industryIds, industryCategoryName … |  | TableDataInfoDataProductListinglVo |
| POST | `/data-product/listing-approvals/page` | 分页列表 | 数据产品相关接口 > 数据交易后台产品审批 | pageSize, pageNum, orderByColumn, isAsc | DataProductListingApprovalBo | TableDataInfoDataProductListinglVo |
| GET | `/data-product/listing-approvals/count` | 状态统计 | 数据产品相关接口 > 数据交易后台产品审批 | approvalNo, productName, prodNo, dataSourceStatus, productType, industryId, industryIds, industryCategoryName … |  | RDataProductListingStatisticsVo |
| POST | `/data-product/listing-approvals/count` | 状态统计 | 数据产品相关接口 > 数据交易后台产品审批 |  | DataProductListingApprovalBo | RDataProductListingStatisticsVo |
| GET | `/data-product/listing-approvals/{prodId}` | 详情 | 数据产品相关接口 > 数据交易后台产品审批 | prodId |  | RDataProductListingApprovalVo |
| POST | `/data-product/listing-approvals/export` | 导出 | 数据产品相关接口 > 数据交易后台产品审批 |  | DataProductListingApprovalBo |  |
| POST | `/data-product/listing-approvals/approve` | 审批通过 | 数据产品相关接口 > 数据交易后台产品审批 |  | DataProductListingAuditBo | RVoid |
| POST | `/data-product/listing-approvals/reject` | 审批驳回 | 数据产品相关接口 > 数据交易后台产品审批 |  | DataProductListingAuditBo | RVoid |
| POST | `/data-product/seller/page` | 分页 | 数据产品相关接口 > 数商产品上下架 | pageSize, pageNum, orderByColumn, isAsc | DataProductListingApprovalBo | TableDataInfoDataProductListinglVo |
| GET | `/data-product/seller/{prodId}` | 详情 | 数据产品相关接口 > 数商产品上下架 | prodId |  | RDataProductListinglVo |
| POST | `/data-product/seller/listing_submit` | 上架 | 数据产品相关接口 > 数商产品上下架 |  | DataProductListingSubmitBo | RVoid |
| POST | `/data-product/seller/dataProductUpdate` | 上架更新 | 数据产品相关接口 > 数商产品上下架 |  | DataProductListingSubmitBo | RVoid |
| POST | `/data-product/seller/withdraw` | 撤回 | 数据产品相关接口 > 数商产品上下架 |  | DataProductListingWithdrawBo | RVoid |
| POST | `/data-product/seller/delist` | 下架 | 数据产品相关接口 > 数商产品上下架 |  | DataProductDelistBo | RVoid |
| POST | `/data-product/listing-approvals/page` | 分页列表 | 数据产品相关接口 > 数据产品上架审核 | pageSize, pageNum, orderByColumn, isAsc | DataProductListingApprovalBo | TableDataInfoDataProductListinglVo |
| POST | `/data-product/listing-approvals/count` | 状态统计 | 数据产品相关接口 > 数据产品上架审核 |  | DataProductListingApprovalBo | RDataProductListingStatisticsVo |
| GET | `/data-product/listing-approvals/{recordId}` | 详情 | 数据产品相关接口 > 数据产品上架审核 | recordId |  | RDataProductListinglVo |
| POST | `/data-product/listing-approvals/export` | 导出 | 数据产品相关接口 > 数据产品上架审核 |  | DataProductListingApprovalBo |  |
| POST | `/data-product/listing-approvals/approve` | 审批通过 | 数据产品相关接口 > 数据产品上架审核 |  | DataProductListingAuditBo | RVoid |
| POST | `/data-product/listing-approvals/reject` | 审批驳回 | 数据产品相关接口 > 数据产品上架审核 |  | DataProductListingAuditBo | RVoid |
| GET | `/dataProductManage/list` | 查询数据产品列表（交易后台管理/数据产品） | 数据产品相关接口 > 数据产品列表与产品管理 | productName, productType, prodNo, deliveryMethod, industry, listStatus, isEndorse, businessStatus … |  | TableDataInfoDataProductListVo |
| GET | `/dataProductManage/userProductList` | 查询使用方产品列表（使用方中心/产品管理） | 数据产品相关接口 > 数据产品列表与产品管理 | productName, productType, prodNo, deliveryMethod, industry, listStatus, isEndorse, businessStatus … |  | TableDataInfoDataProductListVo |
| GET | `/dataProductManage/{prodId}` | 获取数据产品详情（两个列表页共用） | 数据产品相关接口 > 数据产品列表与产品管理 |  |  | RDataProductDetailVo |
| PUT | `/dataProductManage/toggleRecommend` | 推荐/取消推荐数据产品 | 数据产品相关接口 > 数据产品列表与产品管理 | prodId, isRecommend |  | RVoid |
| POST | `/data-product/register/page` | 分页列表 | 数据产品相关接口 > 数据产品登记审核 | pageSize, pageNum, orderByColumn, isAsc | DataProductListingApprovalBo | TableDataInfoDataProductRegisterVo |
| POST | `/data-product/register/count` | 状态统计 | 数据产品相关接口 > 数据产品登记审核 |  | DataProductListingApprovalBo | RDataProductListingStatisticsVo |
| GET | `/data-product/register/{recordId}` | 详情 | 数据产品相关接口 > 数据产品登记审核 | recordId |  | RDataProductRegisterVo |
| POST | `/data-product/register/export` | 导出 | 数据产品相关接口 > 数据产品登记审核 |  | DataProductListingApprovalBo |  |
| POST | `/data-product/register/approve` | 审批通过 | 数据产品相关接口 > 数据产品登记审核 |  | DataProductListingAuditBo | RVoid |
| POST | `/data-product/register/reject` | 审批驳回 | 数据产品相关接口 > 数据产品登记审核 |  | DataProductListingAuditBo | RVoid |
| POST | `/data-product/experience-approvals/page` | 体验产品审核分页列表 | 数据产品相关接口 > 体验产品审核 | pageSize, pageNum, orderByColumn, isAsc | DataProductExperienceApprovalQueryBo | TableDataInfoDataProductExperienceApprovalVo |
| GET | `/data-product/experience-approvals/count` | 体验产品审核状态统计 | 数据产品相关接口 > 体验产品审核 | approvalNo, productName, providerName, industry, productLabel, approvalType, approvalStatus, beginCreateTime … |  | RDataProductApprovalStatisticsVo |
| GET | `/data-product/experience-approvals/detail/{recordId}` | 体验产品审核详情 | 数据产品相关接口 > 体验产品审核 |  |  | RDataProductExperienceApprovalDetailVo |
| POST | `/data-product/experience-approvals/approve` | 体验产品审批通过 | 数据产品相关接口 > 体验产品审核 |  | DataProductExperienceAuditBo | RVoid |
| POST | `/data-product/experience-approvals/reject` | 体验产品审批驳回 | 数据产品相关接口 > 体验产品审核 |  | DataProductExperienceAuditBo | RVoid |
| POST | `/dataProductInfoRegistry` | 数据产品登记 | 数据产品相关接口 > 数据产品登记 |  |  |  |
| POST | `/consult` | 新增咨询 | 咨询管理 |  | RemoteConsultBo | RString |
| DELETE | `/consult/{consultId}` | 删除咨询 | 咨询管理 |  |  | RVoid |
| POST | `/consult/reply` | 回复咨询 | 咨询管理 |  | ConsultReplyBo | RLong |
| GET | `/consult/list` | 查询咨询列表 | 咨询管理 | no, productName, type, status, createUser, startDate, endDate, pageSize … |  | RTableDataInfoConsultVo |
| GET | `/consult/{consultId}` | 获取咨询详情 | 咨询管理 |  |  | RConsultDetailVo |
| PUT | `/consult/close` | 关闭咨询 | 咨询管理 |  | ConsultCloseBo | RVoid |
| GET | `/consult/type/list` | 获取咨询类型列表 | 咨询管理 |  |  | RListRemoteConsultTypeVo |
| GET | `/specialZone/list` | 查询特色专区管理列表 | 专区管理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, zoneId, zoneTitle … |  | TableDataInfoDtSpecialZoneVo |
| POST | `/specialZone/export` | 导出特色专区管理列表 | 专区管理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, zoneId, zoneTitle … |  |  |
| GET | `/specialZone/{zoneId}` | 获取特色专区管理详细信息 | 专区管理 |  |  | RDtSpecialZoneVo |
| POST | `/specialZone` | 新增特色专区管理 | 专区管理 |  | DtSpecialZoneBoAddGroup | RVoid |
| PUT | `/specialZone` | 修改特色专区管理 | 专区管理 |  | DtSpecialZoneBoEditGroup | RVoid |
| PUT | `/specialZone/changePublishStatus` | 修改特色专区发布状态。 | 专区管理 |  | DtSpecialZoneBo | RVoid |
| DELETE | `/specialZone/{zoneIds}` | 删除特色专区管理 | 专区管理 |  |  | RVoid |
| GET | `/industry-category/query` | 按条件查询行业分类列表。 | 专区管理 | id, code, name, level |  | RListRemoteIndustryCategoryVo |
| GET | `/specialZone/product/list` | 查询专区下已关联产品列表（专区详情页第二屏）。 | 专区管理 | id, zoneId, prodId, prodIds, isRecommend, productName, productType, productNo … |  | TableDataInfoDtSpecialZoneProductVo |
| GET | `/specialZone/product/detail/{id}` | 根据关联主键查询关联记录及产品详情（含是否推荐）。 | 专区管理 |  |  | RDtSpecialZoneProductVo |
| GET | `/specialZone/product/candidate/list` | 查询可添加到专区的产品列表（添加产品弹窗第三屏，排除已关联）。 | 专区管理 | id, zoneId, prodId, prodIds, isRecommend, productName, productType, productNo … |  | TableDataInfoDtSpecialZoneProductVo |
| POST | `/specialZone/product/add` | 批量添加产品到专区 | 专区管理 |  | DtSpecialZoneProductBo | RVoid |
| PUT | `/specialZone/product/changeRecommend` | 修改推荐状态（0否 1是） | 专区管理 |  | DtSpecialZoneProductBo | RVoid |
| DELETE | `/specialZone/product/{ids}` | 移除专区产品 | 专区管理 |  |  | RVoid |
| GET | `/specialZone/detail/{zoneId}` | 专区展示详情：基础信息、产品/数商统计、重磅推荐（不分页）。 | 专区管理 |  |  | RDtSpecialZoneDetailVo |
| GET | `/specialZone/detail/{zoneId}/themeProducts` | 专区特色主题产品分页（关联表 is_recommend = 0）。 | 专区管理 | pageSize, pageNum, orderByColumn, isAsc |  | TableDataInfoDtSpecialZoneProductVo |
| GET | `/authAudit/downloadCredential/{identityId}` | 下载用户凭证 | 交易后台管理 > 审核管理 > 身份审核 |  |  |  |
| GET | `/authAudit/detail/{applyId}` | 身份审核详情 | 交易后台管理 > 审核管理 > 身份审核 | subjectCategory |  | RAuthAuditDetailVo |
| GET | `/authAudit/list` | 身份审核列表 | 交易后台管理 > 审核管理 > 身份审核 | keyword, authStatus, tradeApprovalStatus, subjectCategory, industryType, approveType, approveNo, beginSubmitTime … |  | TableDataInfoAuthAuditVo |
| POST | `/authAudit/export` | 导出身份审核列表 | 交易后台管理 > 审核管理 > 身份审核 | keyword, authStatus, tradeApprovalStatus, subjectCategory, industryType, approveType, approveNo, beginSubmitTime … |  |  |
| POST | `/authAudit/approve` | 审批通过 | 交易后台管理 > 审核管理 > 身份审核 |  | AuthAuditHandleBo | RVoid |
| POST | `/authAudit/reject` | 审批驳回 | 交易后台管理 > 审核管理 > 身份审核 |  | AuthAuditHandleBo | RVoid |
| POST | `/authAudit/cancel` | 审批撤销 | 交易后台管理 > 审核管理 > 身份审核 |  | DataTradeWorkflowCancelBo | RVoid |
| GET | `/connConnectorApply/list` | 连接器认证管理列表 | 交易后台管理 > 审核管理 > 连接器认证管理 | connectorId, connectorName, applyCode, applyType, supplierName, approvalStatus, applyTimeQuery, pageSize … |  | TableDataInfoRemoteBasicConnConnectorApplyVo |
| GET | `/connConnectorApply/{applyId}` | 连接器申请详情 | 交易后台管理 > 审核管理 > 连接器认证管理 |  |  | RRemoteBasicConnConnectorApplyVo |
| GET | `/connConnectorApply/downloadCertificate/{applyId}` | 下载申请签发证书 | 交易后台管理 > 审核管理 > 连接器认证管理 |  |  |  |
| POST | `/connConnectorApply/export` | 导出连接器认证管理列表 | 交易后台管理 > 审核管理 > 连接器认证管理 | connectorId, connectorName, applyCode, applyType, supplierName, approvalStatus, applyTimeQuery |  |  |
| GET | `/contractTemplate/count` | 按来源统计数量（全部 + 字典 dt_contract_template_sourcetype 动态 value{字典值}） | 交易后台管理 > 合同模版 |  |  | RMapLong |
| GET | `/contractTemplate/agreementList` | 查询合同清单列表（平台方） | 交易后台管理 > 合同模版 | orderId, agreementNo, agreementName, buyerName, sellerName, signType, status, sellerSignTimeBegin … |  | TableDataInfoContractAgreementListVo |
| GET | `/contractTemplate/agreementStat` | 合同清单统计（合同数量、合同金额合计） | 交易后台管理 > 合同模版 | orderId, agreementNo, agreementName, buyerName, sellerName, signType, status, sellerSignTimeBegin … |  | RContractAgreementStatVo |
| GET | `/contractTemplate/agreementDetail` | 合同详情（平台方范围：全部合同） | 交易后台管理 > 合同模版 | id |  | RContractAgreementDetailVo |
| GET | `/contractTemplate/agreementExport` | 导出买方或卖方合同（平台方范围；partyType：0买方 / 1卖方） | 交易后台管理 > 合同模版 | id, partyType |  |  |
| POST | `/contractTemplate/export` | 导出合同模版列表 | 交易后台管理 > 合同模版 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, templateNo … |  |  |
| GET | `/contractTemplate/list` | 查询合同模版列表 | 交易后台管理 > 合同模版 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, templateNo … |  | TableDataInfoDtContractTemplateVo |
| GET | `/contractTemplate/{id}` | 获取合同模版详细信息 | 交易后台管理 > 合同模版 |  |  | RDtContractTemplateVo |
| POST | `/contractTemplate` | 新增合同模版 | 交易后台管理 > 合同模版 |  | DtContractTemplateBoAddGroup | RVoid |
| PUT | `/contractTemplate` | 修改合同模版 | 交易后台管理 > 合同模版 |  | DtContractTemplateBoEditGroup | RVoid |
| DELETE | `/contractTemplate/{ids}` | 删除合同模版 | 交易后台管理 > 合同模版 |  |  | RVoid |
| PUT | `/contractTemplate/changeStatus/{id}` | 上架或下架合同模版 | 交易后台管理 > 合同模版 | status |  | RVoid |
| POST | `/back/productExperience/page` | 列表 | 交易后台管理 > 体验产品管理 | productName, productType, providerName, experienceStatus, beginUpdateTime, endUpdateTime, pageSize, pageNum … |  | TableDataInfoDataProductExperienceVo |
| POST | `/back/productExperience/offline/{prodId}` | 体验产品下架。 | 交易后台管理 > 体验产品管理 |  |  | RVoid |
| GET | `/back/productExperience/detail/{prodId}` | 查询体验产品详情。 | 交易后台管理 > 体验产品管理 |  |  | RDataProductExperienceVo |
| GET | `/back/productExperience/approvalType/{prodId}` | 体验产品下架校验 | 交易后台管理 > 体验产品管理 |  |  | RVoid |
| POST | `/feedback` | 新增评论 | 交易后台管理 > 体验产品反馈 > FeedbackController |  | CommentBo | RLong |
| DELETE | `/feedback/{commentId}` | 删除评论 | 交易后台管理 > 体验产品反馈 > FeedbackController |  |  | RVoid |
| GET | `/feedback/list` | 查询评论列表 | 交易后台管理 > 体验产品反馈 > FeedbackController | productName, dataProvider, gradeLevel, startDate, endDate, productType, pageSize, pageNum … |  | TableDataInfoCommentVo |
| GET | `/feedback/{commentId}` | 查询评论详情 | 交易后台管理 > 体验产品反馈 > FeedbackController |  |  | RCommentDetailVo |
| GET | `/product_experience/statistics/summary` | 体验订单汇总统计 | 交易后台管理 > 体验产品统计 | beginTime, endTime |  | RExperienceStatisticsSummaryVo |
| GET | `/product_experience/statistics/trend` | 体验订单趋势 | 交易后台管理 > 体验产品统计 | beginTime, endTime |  | RListExperienceStatisticsTrendVo |
| GET | `/product_experience/statistics/productType` | 体验产品类型占比 | 交易后台管理 > 体验产品统计 | beginTime, endTime |  | RListExperienceProductTypeVo |
| GET | `/product_experience/statistics/hotProducts` | 热门体验产品 | 交易后台管理 > 体验产品统计 | beginTime, endTime |  | RListExperienceHotProductVo |
| GET | `/product_experience/statistics/ratingDistribution` | 体验订单评分分布 | 交易后台管理 > 体验产品统计 | beginTime, endTime |  | RListExperienceRatingDistributionVo |
| GET | `/collect/list` | 分页查询收藏列表 | 收藏管理 | productName, productType, deliveryMethod, industryCodes, dataProvider, dataType, startDate, endDate … |  | TableDataInfoCollectVo |
| DELETE | `/collect/{collectIds}` | 删除收藏 | 收藏管理 |  |  | RVoid |
| POST | `/personAuthApply/updateBasicInfo` | 变更个人身份基础信息（需已完成主体认证，审批通过后更新主表） | 用户管理中心 > 我的身份 |  | PersonBasicInfoUpdateBo | RVoid |
| GET | `/user/identity` | 获取当前登录用户主体身份信息 | 用户管理中心 > 我的身份 |  |  | RCurrentUserIdentityVo |
| POST | `/connConnector/submitAndFlowStart` | 新增连接器信息并启动审批流程 | 用户管理中心 > 我的身份 |  | RemoteBasicConnConnectorBoAddGroup | RVoid |
| PUT | `/connConnector/submitUpdate` | 提交连接器编辑申请并启动审批 | 用户管理中心 > 我的身份 |  | RemoteBasicConnConnectorBo | RVoid |
| PUT | `/connConnector/submitCancel/{connectorId}` | 提交连接器注销申请并启动审批 | 用户管理中心 > 我的身份 |  |  | RVoid |
| GET | `/connConnector/{connectorId}/progress` | 获取连接器审批进度（门户步骤条） | 用户管理中心 > 我的身份 | applyId |  | RConnectorProgressVo |
| GET | `/user/downloadTrustedIdentityCredential` | 下载可信身份凭证 | 用户管理中心 > 我的身份 |  |  |  |
| GET | `/connConnector/downloadCertificate/{connectorId}` | 下载连接器已签发的证书文件（certOssId 存 OSS 主键） | 用户管理中心 > 我的身份 |  |  |  |
| PUT | `/user/updatePwd` | 修改当前登录用户密码 | 用户管理中心 > 我的身份 |  | UpdatePasswordBo | RVoid |
| GET | `/contractTemplateByUser/agreementDetail` | 合同详情（使用方范围：仅自己是买方） | 用户管理中心 > 合同管理 | id |  | RContractAgreementDetailVo |
| GET | `/contractTemplateByUser/agreementList` | 查询合同清单列表（使用方） | 用户管理中心 > 合同管理 | agreementNo, agreementName, buyerName, sellerName, signType, status, sellerSignTimeBegin, sellerSignTimeEnd … |  | TableDataInfoContractAgreementListVo |
| GET | `/contractTemplateByUser/agreementExport` | 导出买方或卖方合同（使用方范围；partyType：0买方 / 1卖方） | 用户管理中心 > 合同管理 | id, partyType |  |  |
| GET | `/personCompanyAgent/personAuthBrief` | 按个人 identityId 查询认证姓名、手机号（绑定经办人回填） | 用户管理中心 > 经办人 | personIdentityId |  | RPersonAuthBriefVo |
| GET | `/personCompanyAgent/downloadCredential/{agentId}` | 下载经办人凭证 ZIP（private_key.pem、certificate.pem，对齐用户主体下载） Copy | 用户管理中心 > 经办人 |  |  |  |
| GET | `/personCompanyAgent/list` | 查询当前企业经办人列表（分页） | 用户管理中心 > 经办人 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, agentId, personIdentityId … |  | TableDataInfoDtPersonCompanyAgentVo |
| POST | `/personCompanyAgent/export` | 导出当前企业经办人列表列表 | 用户管理中心 > 经办人 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, agentId, personIdentityId … |  |  |
| GET | `/personCompanyAgent/{agentId}` | 获取经办人详细信息 | 用户管理中心 > 经办人 |  |  | RDtPersonCompanyAgentVo |
| POST | `/personCompanyAgent` | 绑定经办人 | 用户管理中心 > 经办人 |  | DtPersonCompanyAgentBoAddGroup | RVoid |
| PUT | `/personCompanyAgent` | 修改经办人 | 用户管理中心 > 经办人 |  | DtPersonCompanyAgentBoEditGroup | RVoid |
| DELETE | `/personCompanyAgent/{agentIds}` | 删除经办人（注销） | 用户管理中心 > 经办人 |  |  | RVoid |
| GET | `/user/identity` | 获取当前登录用户主体身份信息 | 数商管理中心 > 我的身份 |  |  | RCurrentUserIdentityVo |
| GET | `/connConnector/{connectorId}/progress` | 获取连接器注册审批进度 | 数商管理中心 > 我的身份 |  |  | RConnectorProgressVo |
| POST | `/connConnector/submitAndFlowStart` | 新增连接器信息并启动审批流程 | 数商管理中心 > 我的身份 |  | RemoteBasicConnConnectorBoAddGroup | RVoid |
| PUT | `/connConnector/submitUpdate` | 提交连接器编辑申请并启动审批 | 数商管理中心 > 我的身份 |  | RemoteBasicConnConnectorBo | RVoid |
| PUT | `/connConnector/submitCancel/{connectorId}` | 提交连接器注销申请并启动审批 | 数商管理中心 > 我的身份 |  |  | RVoid |
| POST | `/companyAuthApply/openConsumer` | 单独开通使用方身份（需已完成企业主体认证） | 数商管理中心 > 我的身份 |  | CompanyConsumerOpenBo | RVoid |
| POST | `/companyAuthApply/openProvider` | 单独开通提供方身份（需已完成企业主体认证） | 数商管理中心 > 我的身份 |  | CompanyProviderOpenBo | RVoid |
| POST | `/companyAuthApply/openService` | 单独开通服务商身份（需已完成企业主体认证） | 数商管理中心 > 我的身份 |  | CompanyServiceOpenBo | RVoid |
| POST | `/companyAuthApply/updateBasicInfo` | 提交企业基础信息变更（交易审批 + 支撑审批，流程编码 userorcompanyApproveUpdate） | 数商管理中心 > 我的身份 |  | CompanyBasicInfoUpdateBo | RVoid |
| GET | `/user/downloadTrustedIdentityCredential` | 下载可信身份凭证 | 数商管理中心 > 我的身份 |  |  |  |
| GET | `/connConnector/downloadCertificate/{connectorId}` | 下载连接器已签发的证书文件 | 数商管理中心 > 我的身份 |  |  |  |
| GET | `/contractTemplateByDataProvided/agreementList` | 查询合同清单列表（数商） | 数商管理中心 > 合同模版 | agreementNo, agreementName, buyerName, sellerName, signType, status, sellerSignTimeBegin, sellerSignTimeEnd … |  | TableDataInfoContractAgreementListVo |
| GET | `/contractTemplateByDataProvided/agreementDetail` | 合同详情（数商范围：仅自己是卖方） | 数商管理中心 > 合同模版 | id |  | RContractAgreementDetailVo |
| GET | `/contractTemplateByDataProvided/agreementExport` | 导出买方或卖方合同（数商范围；partyType：0买方 / 1卖方） | 数商管理中心 > 合同模版 | id, partyType |  |  |
| GET | `/contractTemplateByDataProvided/sellerSelectableList` | 当前卖家可选合同模版（管理员已发布 + 本企业已发布） | 数商管理中心 > 合同模版 |  |  | RListDtContractTemplateVo |
| GET | `/contractTemplateByDataProvided/list` | 查询合同模版列表（管理员来源 + 本企业自建） | 数商管理中心 > 合同模版 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, templateNo … |  | TableDataInfoDtContractTemplateVo |
| GET | `/contractTemplateByDataProvided/{id}` | 获取合同模版详细信息 | 数商管理中心 > 合同模版 |  |  | RDtContractTemplateVo |
| POST | `/contractTemplateByDataProvided` | 新增合同模版 | 数商管理中心 > 合同模版 |  | DtContractTemplateBoAddGroup | RVoid |
| PUT | `/contractTemplateByDataProvided` | 修改合同模版 | 数商管理中心 > 合同模版 |  | DtContractTemplateBoEditGroup | RVoid |
| DELETE | `/contractTemplateByDataProvided/{ids}` | 删除合同模版 | 数商管理中心 > 合同模版 |  |  | RVoid |
| PUT | `/contractTemplateByDataProvided/changeStatus/{id}` | 上架或下架合同模版 | 数商管理中心 > 合同模版 | status |  | RVoid |
| GET | `/personCompanyAgent/personAuthBrief` | 按个人 identityId 查询认证姓名、手机号（绑定经办人回填） | 数商管理中心 > 经办人 | personIdentityId |  | RPersonAuthBriefVo |
| GET | `/personCompanyAgent/downloadCredential/{agentId}` | 下载经办人凭证 ZIP（private_key.pem、certificate.pem，对齐用户主体下载） Copy Copy | 数商管理中心 > 经办人 |  |  |  |
| GET | `/personCompanyAgent/list` | 查询当前企业经办人列表（分页） | 数商管理中心 > 经办人 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, agentId, personIdentityId … |  | TableDataInfoDtPersonCompanyAgentVo |
| POST | `/personCompanyAgent/export` | 导出当前企业经办人列表列表 | 数商管理中心 > 经办人 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, agentId, personIdentityId … |  |  |
| GET | `/personCompanyAgent/{agentId}` | 获取经办人详细信息 | 数商管理中心 > 经办人 |  |  | RDtPersonCompanyAgentVo |
| POST | `/personCompanyAgent` | 绑定经办人 | 数商管理中心 > 经办人 |  | DtPersonCompanyAgentBoAddGroup | RVoid |
| PUT | `/personCompanyAgent` | 修改经办人 | 数商管理中心 > 经办人 |  | DtPersonCompanyAgentBoEditGroup | RVoid |
| DELETE | `/personCompanyAgent/{agentIds}` | 删除经办人（注销） | 数商管理中心 > 经办人 |  |  | RVoid |
| POST | `/product_experience/page` | 体验产品管理分页列表 | 数商管理中心 > 体验产品管理 | productName, productType, providerName, experienceStatus, beginUpdateTime, endUpdateTime, pageSize, pageNum … |  | TableDataInfoDataProductExperienceVo |
| GET | `/product_experience/detail/{prodId}` | 体验产品详情 | 数商管理中心 > 体验产品管理 |  |  | RDataProductExperienceVo |
| POST | `/product_experience/online` | 提交体验产品上架申请 | 数商管理中心 > 体验产品管理 |  | DataProductExperienceConfigBo | RVoid |
| POST | `/product_experience/update` | 提交体验产品更新申请 | 数商管理中心 > 体验产品管理 |  | DataProductExperienceConfigBo | RVoid |
| POST | `/product_experience/offline/{prodId}` | 提交体验产品下架申请 | 数商管理中心 > 体验产品管理 |  |  | RVoid |
| GET | `/feedback/list` | 查询评论列表 | 数商管理中心 > 体验产品反馈 | productName, dataProvider, gradeLevel, startDate, endDate, productType, pageSize, pageNum … |  | TableDataInfoCommentVo |
| GET | `/feedback/{commentId}` | 查询评论详情  | 数商管理中心 > 体验产品反馈 |  |  | RCommentDetailVo |
| GET | `/companyAuthApply/needSupply` | 查询当前企业主体是否需要补充旧系统迁移缺失的必填信息（营业期限、法人实名认证方式、实名等级）。 | 数商管理中心 > 公司法人主体认证申请 |  |  | RBoolean |
| POST | `/companyAuthApply/supplyAuthInfo` | 迁移企业认证信息补充：入参对齐企业主体注册接口（主体信息+推荐人+身份材料）， | 数商管理中心 > 公司法人主体认证申请 |  | DtCompanyAuthApplyBo | RVoid |
| GET | `/public/propertyCertificate/queryByNo/{certificateNo}` | 数据产权证书扫码查询 | 数商管理中心 > 产权证书扫码查询 |  |  | RPropertyCertificateQueryVo |
| POST | `/companyMigration/execute` | 执行企业认证迁移：处理中转表中待处理数据。 | 数商管理中心 > 企业认证迁移触发接口（4A 模式，迁移期临时接口，完成后下线）。 |  | MapObject | RMapObject |
| GET | `/companyMigration/authFiles/{identityId}` | 查询迁移企业旧附件列表（迁移期临时接口，完成后下线）。 | 数商管理中心 > 企业认证迁移触发接口（4A 模式，迁移期临时接口，完成后下线）。 |  |  | RListMapObject |
| POST | `/companyMigration/uploadAuthFile` | 上传迁移企业旧附件（迁移期临时接口，完成后下线）。 | 数商管理中心 > 企业认证迁移触发接口（4A 模式，迁移期临时接口，完成后下线）。 |  | form:identityId,fileType,oldS3Key,oldFileName,file | RMapObject |
| POST | `/data-product/listing-approvals/page` | 分页列表 | 数商管理中心 > 数据产品上架审核 | pageSize, pageNum, orderByColumn, isAsc | DataProductListingApprovalQueryBo | TableDataInfoDataProductListingApprovalVo |
| POST | `/data-product/listing-approvals/count` | 状态统计 | 数商管理中心 > 数据产品上架审核 |  | DataProductListingApprovalQueryBo | RDataProductApprovalStatisticsVo |
| GET | `/data-product/listing-approvals/{recordId}` | 详情 | 数商管理中心 > 数据产品上架审核 | recordId |  | RDataProductListingApprovalDetailVo |
| POST | `/data-product/listing-approvals/export` | 导出 | 数商管理中心 > 数据产品上架审核 |  | DataProductListingApprovalQueryBo |  |
| POST | `/data-product/listing-approvals/approve` | 审批通过 | 数商管理中心 > 数据产品上架审核 |  | DataProductListingAuditBo | RVoid |
| POST | `/data-product/listing-approvals/reject` | 审批驳回 | 数商管理中心 > 数据产品上架审核 |  | DataProductListingAuditBo | RVoid |
| POST | `/data-product/listing-approvals/batch-audit` | 批量审批 | 数商管理中心 > 数据产品上架审核 |  | DataProductListingBatchAuditBo | RVoid |
| POST | `/data-product/register/page` | 分页 | 数商管理中心 > 数据产品登记审核 | pageSize, pageNum, orderByColumn, isAsc | DataProductRegisterApprovalQueryBo | TableDataInfoDataProductRegisterApprovalVo |
| POST | `/data-product/register/count` | 统计 | 数商管理中心 > 数据产品登记审核 |  | DataProductRegisterApprovalQueryBo | RDataProductApprovalStatisticsVo |
| GET | `/data-product/register/{recordId}` | 详情 | 数商管理中心 > 数据产品登记审核 | recordId |  | RDataProductRegisterApprovalDetailVo |
| POST | `/data-product/register/export` | 导出 | 数商管理中心 > 数据产品登记审核 |  | DataProductRegisterApprovalQueryBo |  |
| POST | `/data-product/register/approve` | 审批通过 | 数商管理中心 > 数据产品登记审核 |  | DataProductRegisterAuditBo | RVoid |
| POST | `/data-product/register/reject` | 审批驳回 | 数商管理中心 > 数据产品登记审核 |  | DataProductRegisterAuditBo | RVoid |
| POST | `/data-product/register/batch-audit` | 批量审批 | 数商管理中心 > 数据产品登记审核 |  | DataProductRegisterBatchAuditBo | RVoid |
| POST | `/data-product/seller/listing_submit` | 上架 | 数商管理中心 > 数商产品上下架 |  | DataProductListingSubmitBo | RVoid |
| GET | `/news/list` | 查询新闻列表 | 新闻中心 | createDept, createBy, createBeginTime, createEndTime, updateTime, params.key.key, infoId, category … |  | TableDataInfoNewsInfoVo |
| GET | `/news/2077593780547084290` | 获取新闻详细信息 | 新闻中心 |  |  | RNewsInfoVo |
| POST | `/news` | 新增新闻 | 新闻中心 |  | NewsInfoBoAddGroup | RVoid |
| PUT | `/news` | 修改新闻 | 新闻中心 |  | NewsInfoBoEditGroup | RVoid |
| DELETE | `/news/{infoIds}` | 删除新闻 | 新闻中心 |  |  | RVoid |
| PUT | `/news/changePublishStatus/2077300388492259329/1` | 新闻上下架管理 | 新闻中心 |  |  | RVoid |
| PUT | `/news/viewCount/add/2075879679845068802` | 增加新闻浏览量（单条新闻访问自增） | 新闻中心 |  |  | RVoid |
| GET | `/bill/list` | 账单列表 | 账单管理模块 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, orderId … |  | TableDataInfoBillListVo |
| GET | `/bill/summary` | 账期明细汇总 | 账单管理模块 | orderId, billPeriod |  | RBillSummaryVo |
| GET | `/bill/detail/list` | 账期用量明细列表 | 账单管理模块 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, orderId … |  | TableDataInfoBillUsageDetailVo |
| GET | `/bill/payInfo/{billId}` | 买方支付弹窗回显 | 账单管理模块 |  |  | RBillPayInfoVo |
| GET | `/bill/sellerPayInfo/{billId}` | 卖方服务费上传弹窗回显 | 账单管理模块 |  |  | RBillSellerPayInfoVo |
| GET | `/bill/sellerConfirmInfo/{billId}` | 卖方确认支付凭证弹窗回显 | 账单管理模块 |  |  | RBillSellerConfirmInfoVo |
| GET | `/bill/subjectInfo` | 交易主体信息（提供方/使用方弹框共用） | 账单管理模块 | buyerId, sellerCompanyNo |  | RBillSubjectInfoVo |
| POST | `/bill/voucher/buyer` | 买方上传账单凭证 | 账单管理模块 |  | BillBuyerVoucherUploadBo | RUserBillVo |
| POST | `/bill/voucher/seller` | 卖方上传账单凭证 | 账单管理模块 |  | BillSellerVoucherUploadBo | RUserBillVo |
| GET | `/billAudit/list` | 审批单列表 | 账单支付凭证审批 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, auditNo … |  | TableDataInfoUserBillAuditVo |
| GET | `/billAudit/list/pending` | 账单凭证审批待办 | 账单支付凭证审批 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, auditNo … |  | TableDataInfoUserBillAuditVo |
| GET | `/billAudit/{id}` | 审批单详情（基础） | 账单支付凭证审批 |  |  | RUserBillAuditVo |
| GET | `/billAudit/detail/{id}` | 审批聚合详情 | 账单支付凭证审批 |  |  | RUserBillAuditDetailVo |
| GET | `/billAudit/workflow/{billId}` | 账单操作流水 | 账单支付凭证审批 |  |  | RListUserBillWorkflowVo |
| POST | `/billAudit/approve` | 账单凭证审批通过 | 账单支付凭证审批 |  | BillVoucherAuditHandleBo | RVoid |
| POST | `/billAudit/reject` | 账单凭证审批驳回 | 账单支付凭证审批 |  | BillVoucherAuditHandleBo | RVoid |
| POST | `/billAudit/cancel` | 账单凭证审批撤销 | 账单支付凭证审批 |  | DataTradeWorkflowCancelBo | RVoid |
| GET | `/datatrade/billServiceFee/bill/{billId}/compare` | 账单服务费调整对比 | 账单服务费配置（提交调整对比） |  |  | RBillServiceFeeCompareVo |
| POST | `/datatrade/billServiceFee/adjust` | 提交账单服务费调整 | 账单服务费配置（提交调整对比） |  | BillServiceFeeAdjustBo | RVoid |
| GET | `/datatrade/billServiceFee/order/{orderId}/billsWithoutVoucher` | 按订单查询未传有效凭证的账单 | 账单服务费配置（提交调整对比） |  |  | RListBillServiceFeeBillOptionVo |
| GET | `/trade/demand/flow/reviewList` | 平台管理后台审核列表 | 需求管理 | demandNo, industryCatId, demandTitle, productType, demandStatus, startTime, endTime, demandRequesterName … |  | TableDataInfoDemandListVO |
| GET | `/trade/demand/flow/buyerList` | 买方需求列表 | 需求管理 | demandNo, industryCatId, demandTitle, productType, demandStatus, startTime, endTime, demandRequesterName … |  | TableDataInfoDemandListVO |
| GET | `/trade/demand/flow/merchantList` | 卖方响应过的需求列表 | 需求管理 | demandNo, industryCatId, demandTitle, productType, demandStatus, startTime, endTime, demandRequesterName … |  | TableDataInfoDemandListVO |
| GET | `/trade/demand/flow/platformAdminList` | 平台管理后台需求列表 | 需求管理 | demandNo, industryCatId, demandTitle, productType, demandStatus, startTime, endTime, demandRequesterName … |  | TableDataInfoDemandListVO |
| POST | `/trade/demand/flow/saveAndUpdate` | 买方发布/修改需求 | 需求管理 |  | DemandSaveDTO | RLong |
| GET | `/trade/demand/flow/detail/{demandId}` | 需求详情 | 需求管理 |  |  | RDemandDetailVO |
| GET | `/trade/demand/flow/merchantDetail/{demandId}` | 卖方单独需求详情 | 需求管理 |  |  | RDemandDetailVO |
| POST | `/trade/demand/flow/upDemand/{demandId}` | 上架需求（提交审核） | 需求管理 |  |  | RVoid |
| POST | `/trade/demand/flow/downDemand/{demandId}` | 下架需求（提交审核） | 需求管理 |  |  | RVoid |
| POST | `/trade/demand/flow/adminDownDemand/{demandId}` | 管理方下架需求（不走流程审核） | 需求管理 |  |  | RVoid |
| POST | `/trade/demand/flow/auditDemand/{demandId}` | 管理方审核普通需求 | 需求管理 |  | AuditDemandBodyDTO | RVoid |
| POST | `/trade/demand/flow/auditUp/{demandId}` | 管理方审核上架需求 | 需求管理 |  | AuditDemandBodyDTO | RVoid |
| POST | `/trade/demand/flow/auditDown/{demandId}` | 管理方审核下架需求 | 需求管理 |  | AuditDemandBodyDTO | RVoid |
| POST | `/trade/demand/flow/withdrawDemand/{demandId}` | 撤回需求 | 需求管理 |  |  | RVoid |
| GET | `/trade/demand/flow/listOrderableResponses` | 可订购响应列表 | 需求管理 | demandId |  | RListDemandOrderableResponseVO |
| GET | `/trade/demand/flow/prepareOrderDemand` | 订购页初始化（产品只读信息 + 买方连接器下拉） | 需求管理 | demandId, responseId, productId |  | RDemandOrderPrepareVO |
| POST | `/trade/demand/flow/orderDemand` | 订购（按响应维度，每条只能订一次） | 需求管理 |  | DemandOrderDTO | RLong |
| POST | `/trade/demand/flow/buyerConfirmResponse` | 需求方单条确认/驳回数商响应方案 | 需求管理 |  | BuyerConfirmResponseDTO | RVoid |
| DELETE | `/trade/demand/flow/{id}` | 删除需求 | 需求管理 |  |  | RVoid |
| POST | `/trade/demand/flow/upload` | 上传需求附件 | 需求管理 |  | form:file | RDemandFileInfoDTO |
| POST | `/trade/demand/response/submit` | 供应商主动承接评估 | 需求响应 |  | ResponseSubmitDTO | RLong |
| POST | `/trade/demand/response/submitPlan` | 提交方案 / 驳回后重新提交方案 | 需求响应 |  | ResponsePlanSubmitDTO | RVoid |
| POST | `/trade/demand/response/adminMatchSupplier` | 管理员批量匹配数商：为每个选中数商生成响应单并启动匹配流程 | 需求响应 |  | AdminMatchSupplierDTO | RListLong |
| GET | `/trade/demand/response/listAvailableSupplier` | 匹配数商列表（过滤已匹配；支持主体名称模糊、主体类型筛选） | 需求响应 | demandId, orgName, personOrCompany, pageSize, pageNum, orderByColumn, isAsc |  | TableDataInfoMatchSupplierListVO |
| POST | `/trade/demand/response/auditMatchSupplier/{demandId}` | 数商审核管理员匹配（通过/驳回） | 需求响应 |  | AuditDemandBodyDTO | RVoid |
| POST | `/trade/demand/response/auditResponsePlan` | 管理方 - 单条审核数商方案 | 需求响应 |  | AuditResponsePlanDTO | RVoid |
| POST | `/trade/demand/response/withdrawPlan/{responseId}` | 卖方撤回已提交方案（仅「已承接-待评估方案」且管理员未审批时可操作， | 需求响应 |  |  | RVoid |
| GET | `/trade/demand/response/myProducts` | 当前登录数商可选数据产品 | 需求响应 |  |  | RListSupplierProductOptionVO |
| POST | `http://172.16.21.2:20083/prod-api/basic-support/user/verify` | 数据交易控制指令获取 | 第三方连接器对接接口 |  | TradingStrategyGrantRequest | ConnectorApiResponseTradingStrategyGrantDataVo |
| POST | `/deliveryUsageReport` | 连接器交付使用成功上报 | 第三方连接器对接接口 |  |  | ConnectorApiResponseInteger |
| GET | `/merchantOperation/tenantList` | 租户运营列表 | 数商运营 租户运营管理 | orgName, subjectType, authStatus, bizStatus, beginSubmitTime, endSubmitTime, pageSize, pageNum … |  | TableDataInfoMerchantOperationVO |
| PUT | `/merchantOperation/edit` | 编辑用户 | 数商运营 租户运营管理 |  | MerchantUserEditDTO | RVoid |
| GET | `/merchantOperation/detail` | 租户详情 | 数商运营 租户运营管理 | tenantId |  | RMerchantOperationDetailVO |
| GET | `/merchantOperation/userList` | 租户运营列表用户详情列表 | 数商运营 租户运营管理 | identityId, userName, roleType, status, pageSize, pageNum, orderByColumn, isAsc |  | TableDataInfoTradeUserManageVo |
| PUT | `/merchantOperation/changeStatus` | 禁用用户 | 数商运营 租户运营管理 | userId |  | RBoolean |
| GET | `/merchantOperation/downloadTrusted` | 下载可信身份凭证 | 数商运营 租户运营管理 | userId |  |  |
| PUT | `/merchantOperation/editTenant` | 编辑租户 | 数商运营 租户运营管理 |  | MerchantTenantEditBO | RVoid |
| GET | `/merchantOperation/merchantList` | 查询数商列表 | 数商运营 | orgName, socialCreditCode, subjectType, authStatus, bizStatus, isRecommend, startDate, endDate … |  | TableDataInfoMerchantBizVO |
| POST | `/merchantOperation/export` | 导出数商列表 | 数商运营 | orgName, socialCreditCode, subjectType, authStatus, bizStatus, isRecommend, startDate, endDate … |  |  |
| PUT | `/merchantOperation/editBiz` | 编辑数商 | 数商运营 |  | MerchantBizEditBO | RVoid |
| GET | `/merchantOperation/bizDetail` | 数商详情 | 数商运营 | merchantId |  | RMerchantBizDetailVO |
| GET | `/orderFile/list/{orderId}` | 查询订单当前版本文件凭证列表 | 订单文件凭证 Controller |  |  | TableDataInfoTraderOrderFileVo |
| GET | `/orderFile/history/{orderId}` | 查询订单文件历史版本 | 订单文件凭证 Controller | fileType, docType |  | RListTraderOrderFileVo |
| GET | `/orderFile/page` | 分页查询订单当前版本文件凭证 | 订单文件凭证 Controller | orderId, fileType, docType, pageSize, pageNum, orderByColumn, isAsc |  | TableDataInfoTraderOrderFileVo |
| POST | `/orderFile/export/{orderId}` | 导出当前版本文件凭证列表 | 订单文件凭证 Controller |  |  |  |
| DELETE | `/orderFile/{fileId}` | 删除文件凭证 | 订单文件凭证 Controller |  |  | RVoid |
| GET | `/orderFile/accessUrl/{ossId}` | 按 ossId 刷新文件访问地址 | 订单文件凭证 Controller |  |  | RString |
| GET | `/connConnector/list` | 查询连接器信息列表 | 连接器信息（数据交易平台） | connectorId, connectorName, connectorJoinType, ownerIdentityName, ownerIdentityId, connectorType, connectorMac, accessAddr … |  | TableDataInfoRemoteBasicConnConnectorVo |
| POST | `/connConnector/export` | 导出连接器信息列表 | 连接器信息（数据交易平台） | connectorId, connectorName, connectorJoinType, ownerIdentityName, ownerIdentityId, connectorType, connectorMac, accessAddr … |  |  |
| GET | `/connConnector/certifiedSubjectOptions` | 已认证接入主体下拉（个人 finish / 企业 consumer 或 provider 已认证） | 连接器信息（数据交易平台） |  |  | RListRemoteCertifiedSubjectOptionVo |
| GET | `/connConnector/identityId/{identityId}` | 根据连接器身份标识获取连接器详情 | 连接器信息（数据交易平台） |  |  | RRemoteBasicConnConnectorBo |
| GET | `/connConnector/{connectorId}` | 获取连接器信息详细信息 | 连接器信息（数据交易平台） |  |  | RRemoteBasicConnConnectorVo |
| POST | `/connConnector/issueCertificate/{connectorId}` | 根据连接器 CSR 签发 SM2 证书（审批通过后也可手动补签） | 连接器信息（数据交易平台） |  |  | RRemoteConnectorCertificateVo |
| POST | `/connConnector/uploadCsr` | 上传连接器 CSR 文件到 OSS，校验通过后直接返回 RemoteFile；可选传入 connectorId 将 ossId 回写 csrOssId 字段。 | 连接器信息（数据交易平台） | connectorId | form:file | RRemoteFile |
| POST | `/connConnector/saas/generateTenant` | SAAS 连接器：生成租户并回填表单（调数据路由 4.1，CSR 自动上传 OSS） | 连接器信息（数据交易平台） |  |  | RRemoteSaasConnectorTenantVo |
| PUT | `/connConnector` | 修改连接器信息 | 连接器信息（数据交易平台） |  | RemoteBasicConnConnectorBoEditGroup | RVoid |
| PUT | `/connConnector/changeStatus` | 修改连接器状态（仅启用/禁用；注销请走 submitCancel 审批） | 连接器信息（数据交易平台） |  | RemoteBasicConnConnectorBo | RVoid |
| DELETE | `/connConnector/{connectorIds}` | 删除连接器信息 | 连接器信息（数据交易平台） |  |  | RVoid |
| GET | `/connConnector/available` | 当前登录用户可用连接器（启用且双方审批完成） | 连接器信息（数据交易平台） |  |  | RListBasicConnConnectorVo |
| GET | `/abnormal/alarmStat/overview` | 预警概览 | 异常预警统计 | timeType, startTime, endTime, riskLevel, alarmType |  | RAlarmOverviewVO |
| GET | `/abnormal/alarmStat/trend` | 预警趋势图（近7日） | 异常预警统计 | timeType, startTime, endTime, riskLevel, alarmType |  | RListAlarmTrendVO |
| GET | `/abnormal/alarmStat/pageList` | 预警明细分页列表 | 异常预警统计 | timeType, startTime, endTime, riskLevel, alarmType, pageSize, pageNum, orderByColumn … |  | TableDataInfoAlarmItemVO |
| GET | `/abnormal/alarmStat/detail` | 预警详情 | 异常预警统计 | alarmId |  | RAlarmItemVO |
| GET | `/order/delivery/analysis` | 交付统计分析大盘（概览+趋势+分布+明细） | 交付指标统计 | startTime, endTime, deliveryStatus, orderStatus, timeType |  | RDeliveryStatisticsVo |
| GET | `/order/delivery/orderList` | 交付订单分页列表（单独分页查询，用于明细分页场景） | 交付指标统计 | startTime, endTime, deliveryStatus, orderStatus, timeType, pageSize, pageNum, orderByColumn … |  | TableDataInfoDeliveryOrderPageVO |
| GET | `/bill/statistics/analysis` | 统计分析大盘+图表+排行榜 | 交易数据分析 | timeType, beginTime, endTime, deliveryMethod |  | RDataStatisticsVo |
| GET | `/app/public/data-product/recommend/list` | 已推荐数据产品列表（按推荐时间倒序） | H5 > H5 - 首页 > 公开大厅聚合接口（全部免登录） | keyword, identityId, industryCodes, dataTypes, sourceCategories, productTypes, startDate, endDate … |  | TableDataInfoAppDataProductVo |
| GET | `/app/public/merchant/top` | 热门数商 Top3（按交易量 orderCount 降序，无入参） | H5 > H5 - 首页 > 公开大厅聚合接口（全部免登录） | keyword, industryCodes, types, providerTypes, startDate, endDate, listing, pageSize … |  | TableDataInfoAppMerchantVo |
| GET | `/app/public/data-product/list` | 查询数据产品列表（已上架 listStatus=2） | H5 > H5 - 首页 > 公开大厅聚合接口（全部免登录） | keyword, identityId, industryCodes, dataTypes, sourceCategories, productTypes, startDate, endDate … |  | TableDataInfoAppDataProductVo |
| GET | `/app/public/data-product/top` | 热门数据产品 TopN（按销量降序） | H5 > H5 - 首页 > 公开大厅聚合接口（全部免登录） | keyword, identityId, industryCodes, dataTypes, sourceCategories, productTypes, startDate, endDate … |  | TableDataInfoAppDataProductVo |
| GET | `/app/public/data-resource/list` | 查询数据资源列表（已上架 status=1） | H5 > H5 - 首页 > 公开大厅聚合接口（全部免登录） | keyword, industryCodes, resourceFormats, dataSources, personalInformation, startDate, endDate, listing … |  | TableDataInfoAppDataResourceVo |
| GET | `/app/public/news/list` | 查询新闻列表 | H5 > H5 - 首页 > 公开大厅聚合接口（全部免登录） | createDept, createBy, createTime, updateBy, updateTime, params.key.key, infoId, category … |  | TableDataInfoNewsInfoVo |
| GET | `/app/public/specialZone/list` | 特色专区列表（默认仅已发布 publishStatus=1） | H5 > H5 - 首页 > 公开大厅聚合接口（全部免登录） | createDept, createBy, createTime, updateBy, updateTime, params.key.key, zoneId, zoneTitle … |  | TableDataInfoDtSpecialZoneVo |
| GET | `/app/common/dict/data/type/{dictType}` | 按字典类型查询字典数据（只读，不提供增删改） | H5 > H5 - 公共能力（字典、行业分类等，全部免登录） |  |  | RListRemoteDictDataVo |
| GET | `/app/common/industry-category/list` | 国标产业分类树 | H5 > H5 - 公共能力（字典、行业分类等，全部免登录） |  |  | TableDataInfoRemoteIndustryCategoryTree |
| GET | `/app/common/dict/data/types` | 批量查询多个字典类型的数据 | H5 > H5 - 公共能力（字典、行业分类等，全部免登录） | dictTypes |  | RMapListRemoteDictDataVo |
| POST | `/app/common/upload` | 统一文件上传（需登录） | H5 > H5 - 公共能力（字典、行业分类等，全部免登录） |  | form:file | RRemoteFile |
| GET | `/app/common/oss/urls` | 根据多个 OSS ID 获取可访问的 HTTP 地址。 | H5 > H5 - 公共能力（字典、行业分类等，全部免登录） | ossIds |  | RString |
| POST | `/app/collect` | 新增收藏（批量） | H5 > H5 - 收藏管理（需登录） |  | CollectBo | RVoid |
| DELETE | `/app/collect` | 删除收藏（按 itemIds 删除 / all=true 清空该 dataType 下全部收藏） | H5 > H5 - 收藏管理（需登录） |  | CollectBo | RVoid |
| GET | `/app/collect/list` | 分页查询收藏列表 | H5 > H5 - 收藏管理（需登录） | itemIds, all, productName, productType, deliveryMethod, industryCodes, dataProvider, dataType … |  | TableDataInfoCollectVo |
| GET | `/app/merchant/list` | 查询数商列表（已完成认证 status=finish） | H5 > H5 - 数商（需登录） | keyword, industryCodes, types, providerTypes, startDate, endDate, pageSize, pageNum … |  | TableDataInfoAppMerchantVo |
| GET | `/app/merchant/{merchantId}` | 获取商家详情 | H5 > H5 - 数商（需登录） |  |  | RAppMerchantDetailVo |
| GET | `/app/news/{infoId}` | 获取新闻详情 | H5 > H5 - 新闻（需登录） |  |  | RNewsInfoVo |
| PUT | `/app/news/viewCount/add/{infoId}` | 新闻浏览量自增 | H5 > H5 - 新闻（需登录） |  |  | RVoid |
| GET | `/app/specialZone/detail/{zoneId}` | 专区详情（仅已发布） | H5 > H5 - 特色专区详情（需登录） |  |  | RDtSpecialZoneDetailVo |
| GET | `/app/specialZone/detail/{zoneId}/themeProducts` | 专区主题产品分页（仅已发布专区） | H5 > H5 - 特色专区详情（需登录） | pageSize, pageNum, orderByColumn, isAsc |  | TableDataInfoDtSpecialZoneProductVo |
| GET | `/app/demand/list` | 需求列表查询（仅已上架 isShelf=1 + 匹配中 demandStatus=7） | H5 > H5 - 需求（需登录） | demandNo, industryCatId, demandTitle, productType, demandType, demandStatus, auditStatusList, budgetMin … |  | TableDataInfoDemandHallListVO |
| GET | `/app/demand/detail/{demandId}` | 需求详情（查看时浏览量 viewCount +1） | H5 > H5 - 需求（需登录） |  |  | RDemandDetailVO |
| POST | `/app/demand/save` | 发布需求 | H5 > H5 - 需求（需登录） |  | DemandSaveDTO | RLong |
| POST | `/app/demand/response/submit` | 供应商提交响应报价（承接需求） | H5 > H5 - 需求（需登录） |  | ResponseSubmitDTO | RLong |
| POST | `/app/user-center/comment` | 订单评价 | H5 > H5 - 用户中心 |  | CommentBo | RLong |
| GET | `/app/user-center/comment/list` | 查询评论列表 | H5 > H5 - 用户中心 | productName, dataProvider, gradeLevel, startDate, endDate, productType, grade, pageSize … |  | TableDataInfoCommentVo |
| GET | `/app/user-center/comment/{commentId}` | 查询评论详情 | H5 > H5 - 用户中心 |  |  | RCommentDetailVo |
| PUT | `/app/user-center/comment/{commentId}` | 更新评论状态 | H5 > H5 - 用户中心 | status |  | RVoid |
| GET | `/app/user-center/badge/unread-count` | 当前登录用户在买方、卖方和管理方身份下的各业务未读数量 | H5 > H5 - 用户中心 |  |  |  |
| PUT | `/app/user-center/badge/read` | 当前登录用户指定身份、指定业务类型下的全部红点标记为已读 | H5 > H5 - 用户中心 |  |  |  |
| GET | `/app/user-center/order/list` | 获取订单列表 | H5 > H5 - 用户中心 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, orderId, orderNo … |  | TableDataInfoTraderOrderVo |
| GET | `/app/user-center/list` | 查询使用方产品列表（使用方中心/产品管理） | H5 > H5 - 用户中心 | productName, productType, prodNo, deliveryMethod, industry, listStatus, isEndorse, businessStatus … |  | TableDataInfoProductManageListVo |
| POST | `/app/user-center/order/cancel` | 买方取消订单 | H5 > H5 - 用户中心 |  | OrderVoucherAuditBo | RVoid |
| POST | `/app/user-center/product/dataProductUpdate` | 上架更新 | H5 > H5 - 用户中心 |  | DataProductBaseBo | RVoid |
| POST | `/app/user-center/product/withdraw` | 撤回上架 | H5 > H5 - 用户中心 |  | DataProductBaseBo | RVoid |
| POST | `/app/user-center/order/upload` | 上传订单文件凭证 | H5 > H5 - 用户中心 |  | OrderVoucherUploadBo | RListTraderOrderFileVo |
| GET | `/app/user-center/product/{prodId}` | 获取数据产品详情（两个列表页共用） | H5 > H5 - 用户中心 |  |  | RProductManageDetailVo |
| PUT | `/app/user-center/message/read` | 标记消息为已读（传msgIds则标记指定消息，不传则全部标记已读） | H5 > H5 - 用户中心 |  |  | RVoid |
| GET | `/app/user-center/demand/list` | 买方需求列表 | H5 > H5 - 用户中心 | demandNo, industryCatId, demandTitle, productType, demandType, demandStatus, auditStatusList, budgetMin … |  | TableDataInfoDemandListVO |
| POST | `/app/user-center/demand` | 买方发布/修改需求 | H5 > H5 - 用户中心 |  | DemandSaveDTO | RLong |
| GET | `/app/user-center/demand/merchantList` | 卖方响应过的需求列表 | H5 > H5 - 用户中心 | demandNo, industryCatId, demandTitle, productType, demandType, demandStatus, auditStatusList, budgetMin … |  | TableDataInfoDemandListVO |
| GET | `/downloadTrustedIdentityCredential` | 下载可信身份凭证 | H5 > H5 - 用户中心 |  |  |  |
| GET | `/app/user-center/demand/{demandId}` | 需求详情 | H5 > H5 - 用户中心 |  |  | RDemandDetailVO |
| GET | `/app/user-center/demand/platformAdminList` | 平台管理后台需求列表 | H5 > H5 - 用户中心 | demandNo, industryCatId, demandTitle, productType, demandType, demandStatus, auditStatusList, budgetMin … |  | TableDataInfoDemandListVO |
| POST | `/app/user-center/consult` | 新增咨询 | H5 > H5 - 用户中心 |  | RemoteConsultBo | RString |
| DELETE | `/app/user-center/consult/{consultId}` | 删除咨询 | H5 > H5 - 用户中心 |  |  | RVoid |
| POST | `/app/user-center/consult/reply` | 回复咨询 | H5 > H5 - 用户中心 |  | ConsultReplyBo | RLong |
| GET | `/app/user-center/consult/list` | 查询咨询列表 | H5 > H5 - 用户中心 | no, productName, type, status, createUser, startDate, endDate, pageSize … |  | RTableDataInfoConsultVo |
| GET | `/app/user-center/consult/{consultId}` | 获取咨询详情 | H5 > H5 - 用户中心 |  |  | RConsultDetailVo |
| PUT | `/app/user-center/consult/close` | 关闭咨询 | H5 > H5 - 用户中心 |  | ConsultCloseBo | RVoid |
| GET | `/app/user-center/collect/list` | 分页查询收藏列表 | H5 > H5 - 用户中心 | itemIds, all, productName, productType, deliveryMethod, industryCodes, dataProvider, dataType … |  | TableDataInfoCollectVo |
| DELETE | `/app/user-center/collect/{collectIds}` | 删除收藏 | H5 > H5 - 用户中心 |  |  | RVoid |
| GET | `/app/user-center/identity` | 获取当前登录用户主体身份信息 | H5 > H5 - 用户中心 |  |  | RCurrentUserIdentityVo |
| GET | `/app/user-center/message/unread-count` | 获取当前登录用户的未读消息总数（前端铃铛红点） | H5 > H5 - 用户中心 |  |  | RLong |
| GET | `/app/user-center/message/unread-count-by-type` | 获取当前登录用户各类型的未读消息数量（用于前端 Tab 红点） | H5 > H5 - 用户中心 |  |  | RMapLong |
| GET | `/app/user-center/message/list` | 获取当前登录用户的消息列表（分页，按类型筛选） | H5 > H5 - 用户中心 | pageNum, pageSize, msgType |  | TableDataInfoRemoteSysMessageUser |
| PUT | `/app/user-center/message/read-all` | 全部标记已读（可按类型筛选） | H5 > H5 - 用户中心 | msgType |  | RVoid |
| POST | `/app/user-center/order/open` | 订单开通 | H5 > H5 - 用户中心 |  | OrderVoucherAuditBo | RVoid |
| POST | `/app/user-center/product/delist` | 下架 | H5 > H5 - 用户中心 |  | DataProductBaseBo | RVoid |
| POST | `/app/user-center/order/sellerAudit` | 卖方订单审核（状态 0）。 | H5 > H5 - 用户中心 |  | TraderOrderAuditBo | RVoid |
| POST | `/app/user-center/demand/buyerConfirmResponse` | 需求方单条确认/驳回数商响应方案 | H5 > H5 - 用户中心 |  | BuyerConfirmResponseDTO | RVoid |
| GET | `/app/user-center/consult/type/list` | 获取咨询类型列表 | H5 > H5 - 用户中心 |  |  | RListRemoteConsultTypeVo |
| POST | `/app/user-center/product/listingSubmit` | 上架 | H5 > H5 - 用户中心 |  | DataProductBaseBo | RVoid |
| GET | `/app/user-center/connectors` | 获取用户可访问的连接器 | H5 > H5 - 用户中心 |  |  | TableDataInfoConnectorVo |
| POST | `/app/trade-hall/order` | 订购产品 | H5 > H5 - 交易大厅 |  | TraderOrderBo | RVoid |
| POST | `/app/trade-hall/consult` | 新增咨询 | H5 > H5 - 交易大厅 |  | RemoteConsultBo | RString |
| GET | `/app/trade-hall/product/{productId}` | 查询数据产品详情 | H5 > H5 - 交易大厅 |  |  | RAppDataProductDetailVo |
| GET | `/app/trade-hall/resource/{resourceId}` | 查询数据资源详情 | H5 > H5 - 交易大厅 |  |  | RAppDataResourceDetailVo |
| GET | `/app/trade-hall/comment/list` | 分页查询指定数据产品评论列表 | H5 > H5 - 交易大厅 | productId, pageSize, pageNum, orderByColumn, isAsc |  | TableDataInfoCommentVo |
| POST | `/identityVerify` | 身份认证挑战 | IdentityController |  |  | ApiResultMapObject |
| POST | `/identityVerifyNonce` | 应答接口 | IdentityController |  |  | ApiResultMapObject |
| GET | `/depositOrder/{evOrderId}` | 查询交付存证列表-详情 | 存证订单 |  |  | REvDepositOrderVo |
| GET | `/depositOrder/hash/{evOrderId}` | 哈希对比核验-交付存证列表-详情 | 存证订单 |  |  | RBoolean |
| GET | `/depositOrder/queryList` | 查询交付存证列表 | 存证订单 | evOrderId, orderId, productName, sellerCompanyName, buyerName, industryCatCode, industryCatName, contractNo … |  | TableDataInfoEvDepositOrderListVo |
| POST | `/depositOrder/add` | 新增存证订单 | 存证订单 |  | EvDepositOrderBoAddGroup | RVoid |
| GET | `/depositOrder/evDepositOrderJob` | 测试定时任务，查询订单存证订单-更新存证块高 | 存证订单 |  |  | RVoid |
| GET | `/depositOrder/queryEvDepositOrders` | 查询需要同步的存证订单信息 | 存证订单 | startTime, endTime |  | RDataSyncBatchResponseEvDepositOrder |
| GET | `/depositOrder/reChain/{evOrderId}` | 联合哈希-重新上链存证-存证订单 | 存证订单 |  |  | RBoolean |
| GET | `/depositOrderLog/queryEvDepositOrderLogs` | 测试定时任务-查询需要同步的存证订单日志信息 | 存证订单日志 |  |  | REvDepositOrderLogSyncListVo |
| POST | `/depositOrderLog/export` | 下载存证包 | 存证订单日志 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, evOrderLogId, evOrderId … |  |  |
| GET | `/depositOrderLog/queryEvDepositOrderLogList` | 条件查询存证订单日志列表 | 存证订单日志 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, evOrderLogId, evOrderId … |  | TableDataInfoEvDepositOrderLogVo |
| GET | `/depositOrderLog/queryEvDepositOrderLog/{recordId}` | 根据京东唯一标识查询存证订单日志 | 存证订单日志 |  |  | EvDepositOrderLogJDVo |
| GET | `/statistics/product` | 产品分析统计 | 统计分析 | timeRange, startDate, endDate |  | RProductStatisticsVo |
| GET | `/statistics/trade` | 交易分析统计 | 统计分析 | timeRange, startDate, endDate |  | RTradeStatisticsVo |
| GET | `/statistics/merchant` | 数商分析统计 | 统计分析 | timeRange, startDate, endDate |  | RMerchantStatisticsVo |
| POST | `/open/dataResourceRegistry` | 5.1 数据资源登记。 | 安恒接入数据交易平台的数据资源登记类国标接口。 |  | DataResourceRegistryDto | BasicSupportStandardResponseStandardProcessResponse |
| GET | `/data-resource/register/{id}` | 获取数据资源详细信息 | 数据资源 |  |  | RDataResourceRegisterApproveVo |
| GET | `/data-resource/register/detail/{id}` | 获取数据资源详细信息 | 数据资源 |  |  | RDataResourceRegisterApproveVo |
| GET | `/oauth/authorize` | 授权端点：用户在本系统登录后，生成 code 并重定向回受控方。 | 三方授权登录（资源方） | client_code, redirect_uri, connector_code, state, ticket |  |  |
| POST | `/oauth/outbound` | 本平台已登录用户跳转三方平台（出站 SSO）。 | 三方授权登录（资源方） |  | OAuthOutboundRequest | ROAuthOutboundVo |
| POST | `/oauth/authenticate` | 统一身份认证：账号 + 密码通过后签发 code。 | 三方授权登录（资源方） |  | OAuthAuthenticateRequest | ROAuthAuthenticateVo |
| POST | `/oauth/ticket` | 兑换授权码（仅发起方服务端调用）：用于 A→B 免登录。 | 三方授权登录（资源方） |  | OAuthTicketRequest | ROAuthTicketVo |
| POST | `/oauth/loginByCode` | 本平台前端：授权回调 code 换取 Sa-Token（与密码登录同结构）。 | 三方授权登录（资源方） |  | OAuthLoginByCodeRequest | RLoginVo |
| POST | `/oauth/token` | 令牌端点：受控方使用 code 换取 access_token | 三方授权登录（资源方） |  | OAuthTokenRequest | ROAuthTokenVo |
| POST | `/oauth/refresh` | 刷新令牌：使用 refresh_token 换取新的 access_token 与 refresh_token | 三方授权登录（资源方） |  | OAuthRefreshTokenRequest | ROAuthTokenVo |
| POST | `/oauth/userInfo` | 用户信息端点：受控方使用 access_token 获取用户信息 | 三方授权登录（资源方） | access_token |  | ROAuthUserInfoVo |
| POST | `/basicSupport/sync/{tableCode}` | 单表同步。 | 基础支撑活跃度数据同步手动触发入口。 | startDate, endDate |  | RString |
| GET | `/dataProductManage/queryProductDetail/{prodId}` | 查询数据产品标准详情（与门户大厅详情逻辑一致，本地组装不经 Dubbo） | 数据产品管理Controller |  |  | RRemoteDataProductDetail |
| GET | `/dataTradeWebsite/banners` | 查询数据交易门户 Banner | 网站信息管理 | bannerType, status |  |  |
| POST | `/dataTradeWebsite/banners/save` | 新增或编辑 Banner | 网站信息管理 |  |  |  |
| POST | `/dataTradeWebsite/banners/changeStatus` | 启用或停用 Banner | 网站信息管理 |  |  |  |
| PUT | `/dataTradeWebsite/banners/{bannerId}` | 删除 Banner | 网站信息管理 |  |  |  |
| GET | `/dataTradeWebsite/portal-info` | 查询门户底部信息 | 网站信息管理 |  |  |  |
| POST | `/dataTradeWebsite/portal-info` | 保存门户底部信息 | 网站信息管理 |  |  |  |
| GET | `/dataTradeWebsite/service-fee` | 查询服务费与收款账户配置 | 网站信息管理 |  |  |  |
| POST | `/dataTradeWebsite/service-fee` | 保存服务费与收款账户配置 | 网站信息管理 |  |  |  |
| GET | `/dataTradeWebsite/agreements` | 查询协议文件 | 网站信息管理 | status, configFileType |  |  |
| POST | `/dataTradeWebsite/agreements/save` | 新增或编辑协议文件 | 网站信息管理 |  |  |  |
| POST | `/dataTradeWebsite/agreements/changeStatus` | 启用或停用协议文件 | 网站信息管理 |  |  |  |
| GET | `/dataTradeWebsite/templates` | 查询业务模板文件 | 网站信息管理 | status, configFileType |  |  |
| POST | `/dataTradeWebsite/templates/save` | 新增或编辑业务模板文件 | 网站信息管理 |  |  |  |
| POST | `/dataTradeWebsite/templates/changeStatus` | 启用或停用业务模板文件 | 网站信息管理 |  |  |  |
| POST | `/app/demand/response/submitPlan` | 提交方案 / 驳回后重新提交方案 | 小程序 - 需求响应 |  | ResponsePlanSubmitDTO | RVoid |
| GET | `/system/area/list` | 根据父级ID查询子级列表 | 省市区编码 | parentCode |  |  |
| GET | `/system/area/tree` | 一次性获取完整的省市区树形结构 | 省市区编码 |  |  |  |
| GET | `/system/area/code` | 通过code编码获取城市信息 | 省市区编码 | code |  |  |
| GET | `/system/area/fullName` | 根据区域编码获取完整省市区名称。 | 省市区编码 | code |  |  |
| POST | `/user/verify` | 身份证姓名与号码二要素核验 | 阿里身份及企业认证 |  |  |  |
| POST | `/user/verifyCompany` | 企业名称、企业证件号、法人姓名和法人身份证号四要素核验 | 阿里身份及企业认证 |  |  |  |
| GET | `/app/merchant/{merchantId}/products` | 获取商家上架产品 | H5 - 数商（需登录） | productName, industryCodes, dataTypes, productTypes |  | RListAppProductVo |
| POST | `/data-product/experience-approvals/batch-audit` | 体验产品批量审批 | 批量审核 > 体验产品审核 |  | DataProductExperienceBatchAuditBo | RVoid |
| POST | `/data-product/listing-approvals/batch-audit` | 批量审批 | 批量审核 > 数据产品上架审核 |  | DataProductListingBatchAuditBo | RVoid |
| POST | `/data-product/register/batch-audit` | 批量审批 | 批量审核 > 数据产品登记审核 |  | DataProductRegisterBatchAuditBo | RVoid |
| POST | `/data-resource/register/batch-audit` | 批量办理数据资源登记申请。 | 批量审核 > 数据资源 |  | DataResourceRegisterBatchAuditBo | RVoid |
| POST | `/trade/demand/flow/batchAudit` | 管理方批量审核需求发布、上架、下架或响应方案（审核类型按业务项传递） | 批量审核 > 需求管理 |  | BatchDemandAuditDTO | RVoid |
| POST | `/task/batchAudit` | 批量审批任务。 | 批量审核 > 任务管理 控制层 |  | BatchTaskAuditBo | RVoid |
| POST | `/authAudit/batch-audit` | 批量身份审核 | 批量审核 > 交易后台管理- 身份审核 |  | AuthAuditBatchHandleBo | RVoid |
| POST | `/orderAudit/contract/batch-audit` | 订单独立审批批量办理 | 批量审核 > 订单独立审批单 |  | OrderIndependentBatchAuditHandleBo | RVoid |
| POST | `/billAudit/batch-audit` | 账单审批批量办理 | 批量审核 > 账单支付凭证审批 |  | BillVoucherBatchAuditHandleBo | RVoid |

## 数据交易门户模块平台（151）

| 方法 | 路径 | 名称 | 分组 | 查询参数 | 请求体 | 响应 |
|---|---|---|---|---|---|---|
| POST | `/consult` | 新增咨询 | 交易大厅 > 售前咨询 |  | RemoteConsultBo | RString |
| GET | `/data-product/list` | 查询数据产品列表 | 交易大厅 > 数据产品 | keyword, industryCodes, dataTypes, sourceCategories, productTypes, startDate, endDate, pageSize … |  | TableDataInfoDataProductVo |
| GET | `/data-product/{productId}` | 查询数据产品详情 | 交易大厅 > 数据产品 |  |  | RDataProductDetailVo |
| GET | `/data-product/options` | 获取大厅可选项 | 交易大厅 > 数据产品 |  |  | RListHallOptionVo |
| POST | `/collect` | 新增收藏 | 交易大厅 > 产品收藏 |  | CollectBo | RVoid |
| GET | `/collect/list` | 分页查询收藏列表 | 交易大厅 > 产品收藏 | productName, productType, deliveryMethod, industryCodes, dataProvider, dataType, startDate, endDate … |  | TableDataInfoCollectVo |
| DELETE | `/collect` | 删除收藏 | 交易大厅 > 产品收藏 |  | CollectBo | RVoid |
| POST | `/trade-cart/order` | 立即订购 | 交易大厅 > 购物车 |  | TradeCartOrderBo | RString |
| POST | `/trade-cart` | 添加购物车项 | 交易大厅 > 购物车 |  | TradeCartItemBo | RLong |
| DELETE | `/trade-cart/{itemIds}` | 删除购物车项 | 交易大厅 > 购物车 |  |  | RVoid |
| DELETE | `/trade-cart/clear` | 清空购物车 | 交易大厅 > 购物车 |  |  | RVoid |
| GET | `/trade-cart/list` | 查询购物车项 | 交易大厅 > 购物车 |  |  | TableDataInfoTradeCartVo |
| GET | `/trade-cart/price` | 计算价格 | 交易大厅 > 购物车 | productId, quantity |  | RBigDecimal |
| GET | `/user/connectors` | 获取用户可访问的连接器 | 交易大厅 > 购物车 |  |  | TableDataInfoConnectorVo |
| GET | `/comment/list` | 分页查询指定数据产品评论列表 | 交易大厅 > 产品评论 | productId, pageSize, pageNum, orderByColumn, isAsc |  | TableDataInfoCommentVo |
| GET | `/data-resource/list` | 查询数据资源列表 | 交易大厅 > 数据资源 | keyword, industryCodes, resourceFormats, dataSources, personalInformation, startDate, endDate, pageSize … |  | TableDataInfoDataResourceVo |
| GET | `/data-resource/{resourceId}` | 查询数据资源详情 | 交易大厅 > 数据资源 |  |  | RDataResourceDetailVo |
| GET | `/trade/demand/list` | 需求列表查询 | 需求大厅 | industryCatId, demandType, demandStatus, budgetMin, budgetMax, deadlineStart, deadlineEnd, title … |  | TableDataInfoTradeDemandListVO |
| POST | `/trade/demand/save` | 发布需求 | 需求大厅 |  | TradeDemandSaveDTO | RLong |
| GET | `/trade/demand/detail/{demandId}` | 获取需求详情 | 需求大厅 |  |  | TradeDemandDetailVO |
| POST | `/trade/demand/response/submit` | 供应商提交响应报价 | 需求大厅 |  | DemandResponseSubmitDTO |  |
| POST | `/trade/demand/upload` | 上传需求附件 | 需求大厅 |  | form:file | RTradeDemandFileDTO |
| GET | `/specialZone/detail/zoneProducts` | 专区产品展示已推荐的is_recommend = 1。 | 特色专区门户展示（免登录） |  |  | TableDataInfoRemoteSpecialZoneProductVo |
| GET | `/specialZone/list` | 查询特色专区列表（默认仅已发布） | 特色专区门户展示（免登录） | zoneId, zoneTitle, zoneDesc, backgroundUrl, sortOrder, publishStatus, publishTime, createByName … |  | TableDataInfoRemoteSpecialZoneVo |
| GET | `/specialZone/detail/{zoneId}` | 专区展示详情：基础信息、产品/数商统计、重磅推荐（不分页）。 | 特色专区门户展示（免登录） |  |  | RRemoteSpecialZoneDetailVo |
| GET | `/specialZone/detail/{zoneId}/themeProducts` | 专区特色主题产品分页（关联表 is_recommend = 0）。 | 特色专区门户展示（免登录） | pageSize, pageNum, orderByColumn, isAsc |  | TableDataInfoRemoteSpecialZoneProductVo |
| GET | `/comment/{commentId}` | 查询评论详情 | 评价管理 |  |  | RCommentDetailVo |
| GET | `/statistics/product` | 产品分析统计 | 统计分析 | timeRange, startDate, endDate |  | RProductStatisticsVo |
| GET | `/statistics/trade` | 交易分析统计 | 统计分析 | timeRange, startDate, endDate |  | RTradeStatisticsVo |
| GET | `/statistics/merchant` | 数商分析统计 | 统计分析 | timeRange, startDate, endDate |  | RMerchantStatisticsVo |
| GET | `/statistics/product/export` | 导出产品分析报表 | 统计分析 | timeRange, startDate, endDate |  |  |
| GET | `/statistics/merchant/export` | 导出数商分析报表 | 统计分析 | timeRange, startDate, endDate |  |  |
| GET | `/statistics/trade/export` | 导出交易分析报表 | 统计分析 | timeRange, startDate, endDate |  |  |
| GET | `/user/keywords` | 获取用户搜索关键词 | 用户管理 | count, types |  | RListSearchKeywordVo |
| DELETE | `/user/keywords` | 删除用户搜索关键词 | 用户管理 |  | DeleteKeywordBo | RVoid |
| GET | `/merchant/list` | 查询商家列表 | 数商大厅 | keyword, industryCodes, types, providerTypes, startDate, endDate, pageSize, pageNum … |  | TableDataInfoMerchantVo |
| GET | `/merchant/{merchantId}` | 获取商家详情 | 数商大厅 |  |  | RMerchantDetailVo |
| GET | `/news/list` | 查询新闻列表 | 新闻中心 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, infoId, category … |  | TableDataInfoNewsInfoVo |
| GET | `/news/{infoId}` | 获取新闻详细信息 | 新闻中心 |  |  | RNewsInfoVo |
| PUT | `/news/viewCount/add/{infoId}` | 增加新闻浏览量（单条新闻访问自增） | 新闻中心 |  |  | RVoid |
| GET | `/consult/list` | 查询咨询列表 | 咨询管理 | no, productName, type, status, createUser, startDate, endDate, pageSize … |  | RTableDataInfoConsultVo |
| DELETE | `/consult/{consultId}` | 删除咨询 | 咨询管理 |  |  | RVoid |
| POST | `/consult/reply` | 回复咨询 | 咨询管理 |  | ConsultReplyBo | RLong |
| GET | `/consult/{consultId}` | 获取咨询详情 | 咨询管理 |  |  | RConsultDetailVo |
| PUT | `/consult/close` | 关闭咨询 | 咨询管理 |  | ConsultCloseBo | RVoid |
| GET | `/consult/type/list` | 获取咨询类型列表 | 咨询管理 |  |  | RListRemoteConsultTypeVo |
| GET | `/publicity-hall/certificate/{certificateNo}` | 数据资产证书查询 | 公示大厅 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, objectionId, publicityId … |  | DataResourceCertificateDetailVo |
| GET | `/publicity-hall/registrations` | 数据资产登记查询 | 公示大厅 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, objectionId, publicityId … |  | TableDataInfoDataAssetRegistrationVo |
| GET | `/publicity-hall/resources` | 数据资源公示分页 | 公示大厅 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, objectionId, publicityId … |  | TableDataInfoDataResourcePublicityVo |
| GET | `/publicity-hall/products` | 数据产品公示分页 | 公示大厅 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, publicityId, publicityNo … |  | TableDataInfoDataProductPublicityVo |
| GET | `/publicity-hall/resources/{publicityId}` | 数据资源公示详情 | 公示大厅 | publicityId |  | RDataResourcePublicityVo |
| GET | `/publicity-hall/products/{publicityId}` | 数据产品公示详情 | 公示大厅 | publicityId |  | RDataProductPublicityVo |
| POST | `/publicity-hall/publicities/{publicityId}/objections` | 提交公示异议 | 公示大厅 | publicityId | DataResourcePublicityObjectionBo | RVoid |
| GET | `/trade/demand/flow/reviewList` | 平台管理后台审核列表 | 需求管理 | demandNo, industryCatId, demandTitle, productType, demandStatus, startTime, endTime, demandRequesterName … |  | TableDataInfoDemandListVO |
| GET | `/trade/demand/flow/buyerList` | 买方需求列表 | 需求管理 | demandNo, industryCatId, demandTitle, productType, demandStatus, startTime, endTime, demandRequesterName … |  | TableDataInfoDemandListVO |
| GET | `/trade/demand/flow/merchantList` | 卖方响应过的需求列表 | 需求管理 | demandNo, industryCatId, demandTitle, productType, demandStatus, startTime, endTime, demandRequesterName … |  | TableDataInfoDemandListVO |
| GET | `/trade/demand/flow/platformAdminList` | 平台管理后台需求列表 | 需求管理 | demandNo, industryCatId, demandTitle, productType, demandStatus, startTime, endTime, demandRequesterName … |  | TableDataInfoDemandListVO |
| POST | `/trade/demand/flow/saveAndUpdate` | 买方发布/修改需求 | 需求管理 |  | DemandSaveDTO | RLong |
| GET | `/trade/demand/flow/detail/{demandId}` | 需求详情 | 需求管理 |  |  | RDemandDetailVO |
| GET | `/trade/demand/flow/merchantDetail/{demandId}` | 卖方单独需求详情 | 需求管理 |  |  | RDemandDetailVO |
| POST | `/trade/demand/flow/upDemand/{demandId}` | 上架需求（提交审核） | 需求管理 |  |  | RVoid |
| POST | `/trade/demand/flow/downDemand/{demandId}` | 下架需求（提交审核） | 需求管理 |  |  | RVoid |
| POST | `/trade/demand/flow/adminDownDemand/{demandId}` | 管理方下架需求（不走流程审核） | 需求管理 |  |  | RVoid |
| POST | `/trade/demand/flow/auditDemand/{demandId}` | 管理方审核普通需求 | 需求管理 |  | AuditDemandBodyDTO | RVoid |
| POST | `/trade/demand/flow/auditUp/{demandId}` | 管理方审核上架需求 | 需求管理 |  | AuditDemandBodyDTO | RVoid |
| POST | `/trade/demand/flow/auditDown/{demandId}` | 管理方审核下架需求 | 需求管理 |  | AuditDemandBodyDTO | RVoid |
| POST | `/trade/demand/flow/withdrawDemand/{demandId}` | 撤回需求 | 需求管理 |  |  | RVoid |
| GET | `/trade/demand/flow/listOrderableResponses` | 可订购响应列表 | 需求管理 | demandId |  | RListDemandOrderableResponseVO |
| GET | `/trade/demand/flow/prepareOrderDemand` | 订购页初始化（产品只读信息 + 买方连接器下拉） | 需求管理 | demandId, responseId, productId |  | RDemandOrderPrepareVO |
| POST | `/trade/demand/flow/orderDemand` | 订购（按响应维度，每条只能订一次） | 需求管理 |  | DemandOrderDTO | RLong |
| POST | `/trade/demand/flow/buyerConfirmResponse` | 需求方单条确认/驳回数商响应方案 | 需求管理 |  | BuyerConfirmResponseDTO | RVoid |
| DELETE | `/trade/demand/flow/{id}` | 删除需求 | 需求管理 |  |  | RVoid |
| POST | `/trade/demand/flow/upload` | 上传需求附件 | 需求管理 |  | form:file | RDemandFileInfoDTO |
| GET | `/app/user-center/order/list` | 获取订单列表 | 用户中心 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, orderId, orderNo … |  | TableDataInfoTraderOrderVo |
| POST | `/app/user-center/upload` | 上传订单文件凭证 | 用户中心 |  | OrderVoucherUploadBo | RListTraderOrderFileVo |
| GET | `/app/user-center/product/{prodId}` | 获取数据产品详情（两个列表页共用） | 用户中心 |  |  | RProductManageDetailVo |
| GET | `/app/user-center/list` | 查询使用方产品列表（使用方中心/产品管理） | 用户中心 | productName, productType, prodNo, deliveryMethod, industry, listStatus, isEndorse, businessStatus … |  | TableDataInfoProductManageListVo |
| POST | `/app/user-center` | 订单评价 | 用户中心 |  | CommentBo | RLong |
| GET | `/app/user-center/demand/list` | 买方需求列表 | 用户中心 | demandNo, industryCatId, demandTitle, productType, demandType, demandStatus, auditStatusList, budgetMin … |  | TableDataInfoDemandListVO |
| GET | `/app/user-center/{prodId}` | 获取数据产品详情（两个列表页共用） | 用户中心 |  |  | RProductManageDetailVo |
| GET | `/app/user-center/buyerList` | 买方需求列表 | 用户中心 | demandNo, industryCatId, demandTitle, productType, demandType, demandStatus, auditStatusList, budgetMin … |  | TableDataInfoDemandListVO |
| GET | `/app/user-center/demand/{demandId}` | 需求详情 | 用户中心 |  |  | RDemandDetailVO |
| POST | `/app/user-center/saveAndUpdate` | 买方发布/修改需求 | 用户中心 |  | DemandSaveDTO | RLong |
| GET | `/app/user-center/detail/{demandId}` | 需求详情 | 用户中心 |  |  | RDemandDetailVO |
| DELETE | `/app/user-center/consult/{consultId}` | 删除咨询 | 用户中心 |  |  | RVoid |
| POST | `/app/user-center` | 新增咨询 | 用户中心 |  | RemoteConsultBo | RString |
| DELETE | `/app/user-center/{consultId}` | 删除咨询 | 用户中心 |  |  | RVoid |
| POST | `/app/user-center/reply` | 回复咨询 | 用户中心 |  | ConsultReplyBo | RLong |
| GET | `/app/user-center/consult/list` | 查询咨询列表 | 用户中心 | no, productName, type, status, createUser, startDate, endDate, pageSize … |  | RTableDataInfoConsultVo |
| GET | `/app/user-center/consult/{consultId}` | 获取咨询详情 | 用户中心 |  |  | RConsultDetailVo |
| GET | `/app/user-center/list` | 查询咨询列表 | 用户中心 | no, productName, type, status, createUser, startDate, endDate, pageSize … |  | RTableDataInfoConsultVo |
| GET | `/app/user-center/{consultId}` | 获取咨询详情 | 用户中心 |  |  | RConsultDetailVo |
| PUT | `/app/user-center/close` | 关闭咨询 | 用户中心 |  | ConsultCloseBo | RVoid |
| GET | `/app/user-center/comment/{commentId}` | 查询评论详情 | 用户中心 |  |  | RCommentDetailVo |
| GET | `/app/user-center/list` | 查询评论列表 | 用户中心 | productName, dataProvider, gradeLevel, startDate, endDate, pageSize, pageNum, orderByColumn … |  | TableDataInfoCommentVo |
| GET | `/app/user-center/comment/list` | 查询评论列表 | 用户中心 | productName, dataProvider, gradeLevel, startDate, endDate, productType, grade, pageSize … |  | TableDataInfoCommentVo |
| GET | `/app/user-center/{commentId}` | 查询评论详情 | 用户中心 |  |  | RCommentDetailVo |
| DELETE | `/app/user-center/collect/{collectIds}` | 删除收藏 | 用户中心 |  |  | RVoid |
| GET | `/app/user-center/list` | 分页查询收藏列表 | 用户中心 | itemIds, all, productName, productType, deliveryMethod, industryCodes, dataProvider, dataType … |  | TableDataInfoCollectVo |
| GET | `/app/user-center/collect/list` | 分页查询收藏列表 | 用户中心 | itemIds, all, productName, productType, deliveryMethod, industryCodes, dataProvider, dataType … |  | TableDataInfoCollectVo |
| DELETE | `/app/user-center/{collectIds}` | 删除收藏 | 用户中心 |  |  | RVoid |
| POST | `/app/user-center/order/upload` | 上传订单文件凭证 | 用户中心 |  | OrderVoucherUploadBo | RListTraderOrderFileVo |
| POST | `/app/user-center/comment` | 订单评价 | 用户中心 |  | CommentBo | RLong |
| GET | `/app/user-center/products/{prodId}` | 获取数据产品详情（两个列表页共用） | 用户中心 |  |  | RProductManageDetailVo |
| GET | `/app/user-center/demand/buyerList` | 买方需求列表 | 用户中心 | demandNo, industryCatId, demandTitle, productType, demandType, demandStatus, auditStatusList, budgetMin … |  | TableDataInfoDemandListVO |
| POST | `/app/user-center/demand/saveAndUpdate` | 买方发布/修改需求 | 用户中心 |  | DemandSaveDTO | RLong |
| GET | `/app/user-center/demand/detail/{demandId}` | 需求详情 | 用户中心 |  |  | RDemandDetailVO |
| POST | `/app/user-center/consult` | 新增咨询 | 用户中心 |  | RemoteConsultBo | RString |
| DELETE | `/app/user-center/consults/{consultId}` | 删除咨询 | 用户中心 |  |  | RVoid |
| POST | `/app/user-center/consult/reply` | 回复咨询 | 用户中心 |  | ConsultReplyBo | RLong |
| GET | `/app/user-center/consults/{consultId}` | 获取咨询详情 | 用户中心 |  |  | RConsultDetailVo |
| PUT | `/app/user-center/consult/close` | 关闭咨询 | 用户中心 |  | ConsultCloseBo | RVoid |
| GET | `/app/user-center/comments/{commentId}` | 查询评论详情 | 用户中心 |  |  | RCommentDetailVo |
| DELETE | `/app/user-center/collects/{collectIds}` | 删除收藏 | 用户中心 |  |  | RVoid |
| POST | `/app/user-center/demand` | 买方发布/修改需求 | 用户中心 |  | DemandSaveDTO | RLong |
| POST | `/app/user-center/order/cancel` | 买方取消订单 | H5 - 用户中心 |  | OrderVoucherAuditBo | RVoid |
| GET | `/app/user-center/demand/merchantList` | 卖方响应过的需求列表 | H5 - 用户中心 | demandNo, industryCatId, demandTitle, productType, demandType, demandStatus, auditStatusList, budgetMin … |  | TableDataInfoDemandListVO |
| PUT | `/app/user-center/sse/read` | 标记消息为已读（传msgIds则标记指定消息，不传则全部标记已读） | H5 - 用户中心 |  |  | RVoid |
| GET | `/app/user-center/demand/platformAdminList` | 平台管理后台需求列表 | H5 - 用户中心 | demandNo, industryCatId, demandTitle, productType, demandType, demandStatus, auditStatusList, budgetMin … |  | TableDataInfoDemandListVO |
| GET | `/app/user-center/identity` | 获取当前登录用户主体身份信息 | H5 - 用户中心 |  |  | RCurrentUserIdentityVo |
| POST | `/app/user-center/product/delist` | 下架 | H5 - 用户中心 |  | DataProductBaseBo | RVoid |
| GET | `/app/user-center/sse/unread-count` | 获取当前登录用户的未读消息总数（前端铃铛红点） | H5 - 用户中心 |  |  | RLong |
| POST | `/app/user-center/product/withdraw` | 撤回上架 | H5 - 用户中心 |  | DataProductBaseBo | RVoid |
| GET | `/app/user-center/sse/unread-count-by-type` | 获取当前登录用户各类型的未读消息数量（用于前端 Tab 红点） | H5 - 用户中心 |  |  | RMapLong |
| GET | `/app/user-center/sse/list` | 获取当前登录用户的消息列表（分页，按类型筛选） | H5 - 用户中心 | pageNum, pageSize, msgType |  | TableDataInfoRemoteSysMessageUser |
| GET | `/app/user-center/message/unread-count` | 获取当前登录用户的未读消息总数（前端铃铛红点） | H5 - 用户中心 |  |  | RLong |
| GET | `/app/user-center/message/unread-count-by-type` | 获取当前登录用户各类型的未读消息数量（用于前端 Tab 红点） | H5 - 用户中心 |  |  | RMapLong |
| PUT | `/app/user-center/sse/read-all` | 全部标记已读（可按类型筛选） | H5 - 用户中心 | msgType |  | RVoid |
| GET | `/app/user-center/message/list` | 获取当前登录用户的消息列表（分页，按类型筛选） | H5 - 用户中心 | pageNum, pageSize, msgType |  | TableDataInfoRemoteSysMessageUser |
| POST | `/app/user-center/product/dataProductUpdate` | 上架更新 | H5 - 用户中心 |  | DataProductBaseBo | RVoid |
| PUT | `/app/user-center/message/read-all` | 全部标记已读（可按类型筛选） | H5 - 用户中心 | msgType |  | RVoid |
| POST | `/app/user-center/product/listingSubmit` | 上架 | H5 - 用户中心 |  | DataProductBaseBo | RVoid |
| GET | `/app/user-center/merchantList` | 卖方响应过的需求列表 | H5 - 用户中心 | demandNo, industryCatId, demandTitle, productType, demandType, demandStatus, auditStatusList, budgetMin … |  | TableDataInfoDemandListVO |
| GET | `/app/user-center/platformAdminList` | 平台管理后台需求列表 | H5 - 用户中心 | demandNo, industryCatId, demandTitle, productType, demandType, demandStatus, auditStatusList, budgetMin … |  | TableDataInfoDemandListVO |
| GET | `/app/user-center/connectors` | 获取用户可访问的连接器 | H5 - 用户中心 |  |  | TableDataInfoConnectorVo |
| PUT | `/app/user-center/message/read` | 标记消息为已读（传msgIds则标记指定消息，不传则全部标记已读） | H5 - 用户中心 |  |  | RVoid |
| GET | `/app/user-center/consult/type/list` | 获取咨询类型列表 | H5 - 用户中心 |  |  | RListRemoteConsultTypeVo |
| POST | `/app/user-center/order/sellerAudit` | 卖方订单审核（状态 0）。 | H5 - 用户中心 |  | TraderOrderAuditBo | RVoid |
| POST | `/app/user-center/order/open` | 订单开通 | H5 - 用户中心 |  | OrderVoucherAuditBo | RVoid |
| POST | `/app/user-center/demand/buyerConfirmResponse` | 需求方单条确认/驳回数商响应方案 | H5 - 用户中心 |  | BuyerConfirmResponseDTO | RVoid |
| POST | `/app/trade-hall/order` | 订购产品 | H5 - 交易大厅 |  | TraderOrderBo | RVoid |
| POST | `/app/trade-hall/consult` | 新增咨询 | H5 - 交易大厅 |  | RemoteConsultBo | RString |
| GET | `/app/trade-hall/product/{productId}` | 查询数据产品详情 | H5 - 交易大厅 |  |  | RAppDataProductDetailVo |
| GET | `/app/trade-hall/resource/{resourceId}` | 查询数据资源详情 | H5 - 交易大厅 |  |  | RAppDataResourceDetailVo |
| POST | `/app/trade-hall/withdraw` | 撤回 | H5 - 交易大厅 |  | DataProductBaseBo | RVoid |
| POST | `/app/trade-hall/product/withdraw` | 撤回上架 | H5 - 交易大厅 |  | DataProductBaseBo | RVoid |
| GET | `/app/trade-hall/comment/list` | 分页查询指定数据产品评论列表 | H5 - 交易大厅 | productId, pageSize, pageNum, orderByColumn, isAsc |  | TableDataInfoCommentVo |
| POST | `/feedback` | 新增评论 | FeedbackController |  | CommentBo | RLong |
| DELETE | `/feedback/{commentId}` | 删除评论 | FeedbackController |  |  | RVoid |
| GET | `/feedback/list` | 查询评论列表 | FeedbackController | productName, dataProvider, gradeLevel, startDate, endDate, productType, pageSize, pageNum … |  | TableDataInfoCommentVo |
| GET | `/feedback/{commentId}` | 查询评论详情 | FeedbackController |  |  | RCommentDetailVo |

## workflow审批流（29）

| 方法 | 路径 | 名称 | 分组 | 查询参数 | 请求体 | 响应 |
|---|---|---|---|---|---|---|
| POST | `/task/startWorkFlow` | 启动任务 | 任务管理 |  | StartProcessBoAddGroup | RRemoteStartProcessReturn |
| POST | `/task/completeTask` | 办理任务 | 任务管理 |  | CompleteTaskBoAddGroup | RVoid |
| GET | `/task/pageByTaskWait` | 查询当前用户的待办任务 | 任务管理 | nodeName, flowName, flowCode, category, instanceId, flowStatus, permissionList, createByIds … |  | TableDataInfoFlowTaskVo |
| GET | `/task/pageByTaskFinish` | 查询当前用户的已办任务 | 任务管理 | nodeName, flowName, flowCode, category, instanceId, flowStatus, permissionList, createByIds … |  | TableDataInfoFlowHisTaskVo |
| GET | `/task/pageByAllTaskWait` | 查询待办任务 | 任务管理 | nodeName, flowName, flowCode, category, instanceId, flowStatus, permissionList, createByIds … |  | TableDataInfoFlowTaskVo |
| GET | `/task/pageByAllTaskFinish` | 查询已办任务 | 任务管理 | nodeName, flowName, flowCode, category, instanceId, flowStatus, permissionList, createByIds … |  | TableDataInfoFlowHisTaskVo |
| GET | `/task/pageByTaskCopy` | 查询当前用户的抄送 | 任务管理 | nodeName, flowName, flowCode, category, instanceId, flowStatus, permissionList, createByIds … |  | TableDataInfoFlowTaskVo |
| GET | `/task/getTask/{taskId}` | 根据taskId查询代表任务 | 任务管理 |  |  | RFlowTaskVo |
| POST | `/task/getNextNodeList` | 获取下一节点信息 | 任务管理 |  | FlowNextNodeBo | RListFlowNode |
| POST | `/task/terminationTask` | 终止任务 | 任务管理 |  | FlowTerminationBo | RBoolean |
| POST | `/task/taskOperation/{taskOperation}` | 任务操作 | 任务管理 |  | TaskOperationBo | RVoid |
| PUT | `/task/updateAssignee/{userId}` | 修改任务办理人 | 任务管理 |  |  | RVoid |
| POST | `/task/backProcess` | 驳回审批 | 任务管理 |  | BackProcessBoAddGroup | RVoid |
| GET | `/task/getBackTaskNode/{taskId}/{nowNodeCode}` | 获取可驳回的前置节点 | 任务管理 |  |  | RListNode |
| GET | `/task/currentTaskAllUser/{taskId}` | 获取当前任务的所有办理人 | 任务管理 |  |  | RListRemoteUserVo |
| POST | `/task/urgeTask` | 催办任务 | 任务管理 |  | FlowUrgeTaskBo | RVoid |
| GET | `/instance/pageByRunning` | 查询正在运行的流程实例列表 | 流程实例管理 | flowName, flowCode, startUserId, businessId, category, nodeName, createByIds, pageSize … |  | TableDataInfoFlowInstanceVo |
| GET | `/instance/pageByFinish` | 查询已结束的流程实例列表 | 流程实例管理 | flowName, flowCode, startUserId, businessId, category, nodeName, createByIds, pageSize … |  | TableDataInfoFlowInstanceVo |
| GET | `/instance/getInfo/{businessId}` | 根据业务id查询流程实例详细信息 | 流程实例管理 |  |  | RFlowInstanceVo |
| DELETE | `/instance/deleteByBusinessIds/{businessIds}` | 按照业务id删除流程实例 | 流程实例管理 |  |  | RVoid |
| DELETE | `/instance/deleteByInstanceIds/{instanceIds}` | 按照实例id删除流程实例 | 流程实例管理 |  |  | RVoid |
| DELETE | `/instance/deleteHisByInstanceIds/{instanceIds}` | 按照实例id删除已完成得流程实例 | 流程实例管理 |  |  | RVoid |
| PUT | `/instance/cancelProcessApply` | 撤销流程 | 流程实例管理 |  | FlowCancelBo | RVoid |
| PUT | `/instance/active/{id}` | 激活/挂起流程实例 | 流程实例管理 | active |  | RBoolean |
| GET | `/instance/pageByCurrent` | 获取当前登陆人发起的流程实例 | 流程实例管理 | flowName, flowCode, startUserId, businessId, category, nodeName, createByIds, pageSize … |  | TableDataInfoFlowInstanceVo |
| GET | `/instance/flowHisTaskList/{businessId}` | 获取流程图，流程记录 | 流程实例管理 |  |  | RMapObject |
| GET | `/instance/instanceVariable/{instanceId}` | 获取流程变量 | 流程实例管理 |  |  | RMapObject |
| PUT | `/instance/updateVariable` | 修改流程变量 | 流程实例管理 |  | FlowVariableBo | RVoid |
| POST | `/instance/invalid` | 作废流程 | 流程实例管理 |  | FlowInvalidBo | RBoolean |

## 系统管理（147）

| 方法 | 路径 | 名称 | 分组 | 查询参数 | 请求体 | 响应 |
|---|---|---|---|---|---|---|
| GET | `/online/list` | 获取在线用户监控列表 | 在线用户监控 | ipaddr, userName |  | TableDataInfoSysUserOnline |
| DELETE | `/online/{tokenId}` | 强退用户 | 在线用户监控 |  |  | RVoid |
| GET | `/online` | 获取当前用户登录在线设备 | 在线用户监控 |  |  | TableDataInfoSysUserOnline |
| DELETE | `/online/myself/{tokenId}` | 强退当前在线设备 | 在线用户监控 |  |  | RVoid |
| GET | `/logininfor/list` | 获取系统访问记录列表 | 系统访问记录 | infoId, tenantId, userName, clientKey, deviceType, ipaddr, loginLocation, browser … |  | TableDataInfoSysLogininforVo |
| POST | `/logininfor/export` | 导出系统访问记录列表 | 系统访问记录 | infoId, tenantId, userName, clientKey, deviceType, ipaddr, loginLocation, browser … |  |  |
| DELETE | `/logininfor/{infoIds}` | 批量删除登录日志 | 系统访问记录 |  |  | RVoid |
| DELETE | `/logininfor/clean` | 清理系统访问记录 | 系统访问记录 |  |  | RVoid |
| GET | `/logininfor/unlock/{userName}` | unlock | 系统访问记录 |  |  | RVoid |
| GET | `/operlog/list` | 获取操作日志记录列表 | 操作日志记录 | operId, tenantId, title, businessType, businessTypes, method, requestMethod, operatorType … |  | TableDataInfoSysOperLogVo |
| POST | `/operlog/export` | 导出操作日志记录列表 | 操作日志记录 | operId, tenantId, title, businessType, businessTypes, method, requestMethod, operatorType … |  |  |
| DELETE | `/operlog/{operIds}` | 批量删除操作日志记录 | 操作日志记录 |  |  | RVoid |
| DELETE | `/operlog/clean` | 清理操作日志记录 | 操作日志记录 |  |  | RVoid |
| GET | `/oauthAccessLog/list` | list | 三方授权调用日志 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, accessId, tenantId … |  | TableDataInfoSysOAuthAccessLogVo |
| POST | `/oauthAccessLog/export` | export | 三方授权调用日志 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, accessId, tenantId … |  |  |
| DELETE | `/oauthAccessLog/{accessIds}` | remove | 三方授权调用日志 |  |  | RVoid |
| DELETE | `/oauthAccessLog/clean` | clean | 三方授权调用日志 |  |  | RVoid |
| GET | `/cache` | 获取缓存监控列表 | 缓存监控 |  |  | RCacheListInfoVo |
| GET | `/client/list` | 查询客户端管理列表 | 客户端管理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, clientId … |  | TableDataInfoSysClientVo |
| POST | `/client/export` | 导出客户端管理列表 | 客户端管理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, clientId … |  |  |
| GET | `/client/{id}` | 获取客户端管理详细信息 | 客户端管理 |  |  | RSysClientVo |
| POST | `/client` | 新增客户端管理 | 客户端管理 |  | SysClientBoAddGroup | RVoid |
| PUT | `/client` | 修改客户端管理 | 客户端管理 |  | SysClientBoEditGroup | RVoid |
| PUT | `/client/changeStatus` | 状态修改 | 客户端管理 |  | SysClientBo | RVoid |
| DELETE | `/client/{ids}` | 删除客户端管理 | 客户端管理 |  |  | RVoid |
| GET | `/oauthClient/list` | list | 三方授权客户端管理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, clientCode … |  | TableDataInfoSysOAuthClientVo |
| POST | `/oauthClient/export` | export | 三方授权客户端管理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, clientCode … |  |  |
| GET | `/oauthClient/{id}` | getInfo | 三方授权客户端管理 |  |  | RSysOAuthClientVo |
| POST | `/oauthClient` | add | 三方授权客户端管理 |  | SysOAuthClientBoAddGroup | RVoid |
| PUT | `/oauthClient` | edit | 三方授权客户端管理 |  | SysOAuthClientBoEditGroup | RVoid |
| DELETE | `/oauthClient/{ids}` | remove | 三方授权客户端管理 |  |  | RVoid |
| GET | `/social/list` | 查询社会化关系列表 | 社会化关系 |  |  | RListSysSocialVo |
| GET | `/menu/getRouters` | 获取路由信息 | 菜单信息 |  |  | RListRouterVo |
| GET | `/menu/list` | 获取菜单列表 | 菜单信息 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, menuId, parentId … |  | RListSysMenuVo |
| GET | `/menu/{menuId}` | 根据菜单编号获取详细信息 | 菜单信息 |  |  | RSysMenuVo |
| GET | `/menu/treeselect` | 获取菜单下拉树列表 | 菜单信息 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, menuId, parentId … |  | RListTreeLong |
| GET | `/menu/roleMenuTreeselect/{roleId}` | 加载对应角色菜单列表树 | 菜单信息 |  |  | RMenuTreeSelectVo |
| GET | `/menu/tenantPackageMenuTreeselect/{packageId}` | 加载对应租户套餐菜单列表树 | 菜单信息 |  |  | RMenuTreeSelectVo |
| POST | `/menu` | 新增菜单 | 菜单信息 |  | SysMenuBo | RVoid |
| PUT | `/menu` | 修改菜单 | 菜单信息 |  | SysMenuBo | RVoid |
| DELETE | `/menu/{menuId}` | 删除菜单 | 菜单信息 |  |  | RVoid |
| DELETE | `/menu/cascade/{menuIds}` | 批量级联删除菜单 | 菜单信息 |  |  | RVoid |
| POST | `/user/sync-dept` | 同步全量部门信息-京东 | 用户信息 |  |  |  |
| GET | `/user/list-users` | 获取全量用户列表 | 用户信息 |  |  |  |
| GET | `/user/list` | 获取用户列表 | 用户信息 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, userId, deptId … |  | TableDataInfoSysUserVo |
| POST | `/user/export` | 导出用户列表 | 用户信息 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, userId, deptId … |  |  |
| POST | `/user/importData` | 导入数据 | 用户信息 | updateSupport | form:file | RVoid |
| POST | `/user/importTemplate` | 获取导入模板 | 用户信息 |  |  |  |
| GET | `/user/getInfo` | 获取用户信息 | 用户信息 |  |  | RUserInfoVo |
| GET | `/user/{userId}` | 根据用户编号获取详细信息 | 用户信息 |  |  | RSysUserInfoVo |
| GET | `/user/` | 根据用户编号获取详细信息 | 用户信息 |  |  | RSysUserInfoVo |
| POST | `/user` | 新增用户 | 用户信息 |  | SysUserBo | RVoid |
| PUT | `/user` | 修改用户 | 用户信息 |  | SysUserBo | RVoid |
| DELETE | `/user/{userIds}` | 删除用户 | 用户信息 |  |  | RVoid |
| GET | `/user/optionselect` | 根据用户ID串批量获取用户基础信息 | 用户信息 | userIds, deptId |  | RListSysUserVo |
| PUT | `/user/resetPwd` | 重置密码 | 用户信息 |  | SysUserBo | RVoid |
| PUT | `/user/changeStatus` | 状态修改 | 用户信息 |  | SysUserBo | RVoid |
| GET | `/user/authRole/{userId}` | 根据用户编号获取授权角色 | 用户信息 |  |  | RSysUserInfoVo |
| PUT | `/user/authRole` | 用户授权角色 | 用户信息 | userId, roleIds |  | RVoid |
| GET | `/user/deptTree` | 获取部门树列表 | 用户信息 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, deptId, parentId … |  | RListTreeLong |
| GET | `/user/list/dept/{deptId}` | 获取部门下的所有用户信息 | 用户信息 |  |  | RListSysUserVo |
| GET | `/user/list-depts` | 获取全量部门列表 | 部门信息 |  |  |  |
| GET | `/dept/list` | 获取部门列表 | 部门信息 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, deptId, parentId … |  | RListSysDeptVo |
| GET | `/dept/list/exclude/{deptId}` | 查询部门列表（排除节点） | 部门信息 |  |  | RListSysDeptVo |
| GET | `/dept/{deptId}` | 根据部门编号获取详细信息 | 部门信息 |  |  | RSysDeptVo |
| POST | `/dept` | 新增部门 | 部门信息 |  | SysDeptBo | RVoid |
| PUT | `/dept` | 修改部门 | 部门信息 |  | SysDeptBo | RVoid |
| DELETE | `/dept/{deptId}` | 删除部门 | 部门信息 |  |  | RVoid |
| GET | `/dept/optionselect` | 获取部门选择框列表 | 部门信息 | deptIds |  | RListSysDeptVo |
| GET | `/notice/list` | 获取通知公告列表 | 公告 信息操作处理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, noticeId, noticeTitle … |  | TableDataInfoSysNoticeVo |
| GET | `/notice/{noticeId}` | 根据通知公告编号获取详细信息 | 公告 信息操作处理 |  |  | RSysNoticeVo |
| POST | `/notice` | 新增通知公告 | 公告 信息操作处理 |  | SysNoticeBo | RVoid |
| PUT | `/notice` | 修改通知公告 | 公告 信息操作处理 |  | SysNoticeBo | RVoid |
| DELETE | `/notice/{noticeIds}` | 删除通知公告 | 公告 信息操作处理 |  |  | RVoid |
| GET | `/user/profile` | 个人信息 | 个人信息 业务处理 |  |  | RProfileVo |
| PUT | `/user/profile` | 修改用户信息 | 个人信息 业务处理 |  | SysUserProfileBo | RVoid |
| PUT | `/user/profile/updatePwd` | 重置密码 | 个人信息 业务处理 |  | SysUserPasswordBo | RVoid |
| POST | `/user/profile/avatar` | 头像上传 | 个人信息 业务处理 |  | form:avatarfile | RAvatarVo |
| GET | `/tenant/package/list` | 查询租户套餐列表 | 租户套餐管理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, packageId, packageName … |  | TableDataInfoSysTenantPackageVo |
| GET | `/tenant/package/selectList` | 查询租户套餐下拉选列表 | 租户套餐管理 |  |  | RListSysTenantPackageVo |
| POST | `/tenant/package/export` | 导出租户套餐列表 | 租户套餐管理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, packageId, packageName … |  |  |
| GET | `/tenant/package/{packageId}` | 获取租户套餐详细信息 | 租户套餐管理 |  |  | RSysTenantPackageVo |
| POST | `/tenant/package` | 新增租户套餐 | 租户套餐管理 |  | SysTenantPackageBoAddGroup | RVoid |
| PUT | `/tenant/package` | 修改租户套餐 | 租户套餐管理 |  | SysTenantPackageBoEditGroup | RVoid |
| PUT | `/tenant/package/changeStatus` | 状态修改 | 租户套餐管理 |  | SysTenantPackageBo | RVoid |
| DELETE | `/tenant/package/{packageIds}` | 删除租户套餐 | 租户套餐管理 |  |  | RVoid |
| GET | `/post/list` | 获取岗位列表 | 岗位信息操作处理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, postId, deptId … |  | TableDataInfoSysPostVo |
| POST | `/post/export` | 导出岗位列表 | 岗位信息操作处理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, postId, deptId … |  |  |
| GET | `/post/{postId}` | 根据岗位编号获取详细信息 | 岗位信息操作处理 |  |  | RSysPostVo |
| POST | `/post` | 新增岗位 | 岗位信息操作处理 |  | SysPostBo | RVoid |
| PUT | `/post` | 修改岗位 | 岗位信息操作处理 |  | SysPostBo | RVoid |
| DELETE | `/post/{postIds}` | 删除岗位 | 岗位信息操作处理 |  |  | RVoid |
| GET | `/post/optionselect` | 获取岗位选择框列表 | 岗位信息操作处理 | postIds, deptId |  | RListSysPostVo |
| GET | `/post/deptTree` | 获取部门树列表 | 岗位信息操作处理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, deptId, parentId … |  | RListTreeLong |
| GET | `/dict/data/type/batch` | 批量查询字典数据详细 | 数据字典信息 |  |  | RSysDictDataVo |
| GET | `/dict/type/list` | 查询字典类型列表 | 数据字典信息 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, dictId, dictName … |  | TableDataInfoSysDictTypeVo |
| POST | `/dict/type/export` | 导出字典类型列表 | 数据字典信息 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, dictId, dictName … |  |  |
| GET | `/dict/type/{dictId}` | 查询字典类型详细 | 数据字典信息 |  |  | RSysDictTypeVo |
| POST | `/dict/type` | 新增字典类型 | 数据字典信息 |  | SysDictTypeBo | RVoid |
| PUT | `/dict/type` | 修改字典类型 | 数据字典信息 |  | SysDictTypeBo | RVoid |
| DELETE | `/dict/type/{dictIds}` | 删除字典类型 | 数据字典信息 |  |  | RVoid |
| DELETE | `/dict/type/refreshCache` | 刷新字典缓存 | 数据字典信息 |  |  | RVoid |
| GET | `/dict/type/optionselect` | 获取字典选择框列表 | 数据字典信息 |  |  | RListSysDictTypeVo |
| GET | `/dict/data/list` | 查询字典数据列表 | 数据字典信息 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, dictCode, dictSort … |  | TableDataInfoSysDictDataVo |
| POST | `/dict/data/export` | 导出字典数据列表 | 数据字典信息 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, dictCode, dictSort … |  |  |
| GET | `/dict/data/{dictCode}` | 查询字典数据详细 | 数据字典信息 |  |  | RSysDictDataVo |
| GET | `/dict/data/type/news_category` | 根据字典类型查询字典数据信息 | 数据字典信息 |  |  | RListSysDictDataVo |
| POST | `/dict/data` | 新增字典数据 | 数据字典信息 |  | SysDictDataBo | RVoid |
| PUT | `/dict/data` | 修改保存字典数据 | 数据字典信息 |  | SysDictDataBo | RVoid |
| DELETE | `/dict/data/{dictCodes}` | 删除字典数据 | 数据字典信息 |  |  | RVoid |
| GET | `/config/list` | 获取参数配置列表 | 参数配置 信息操作处理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, configId, configName … |  | TableDataInfoSysConfigVo |
| POST | `/config/export` | 导出参数配置列表 | 参数配置 信息操作处理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, configId, configName … |  |  |
| GET | `/config/{configId}` | 根据参数编号获取详细信息 | 参数配置 信息操作处理 |  |  | RSysConfigVo |
| GET | `/config/configKey/{configKey}` | 根据参数键名查询参数值 | 参数配置 信息操作处理 |  |  | RString |
| POST | `/config` | 新增参数配置 | 参数配置 信息操作处理 |  | SysConfigBo | RVoid |
| PUT | `/config` | 修改参数配置 | 参数配置 信息操作处理 |  | SysConfigBo | RVoid |
| PUT | `/config/updateByKey` | 根据参数键名修改参数配置 | 参数配置 信息操作处理 |  | SysConfigBo | RVoid |
| DELETE | `/config/{configIds}` | 删除参数配置 | 参数配置 信息操作处理 |  |  | RVoid |
| DELETE | `/config/refreshCache` | 刷新参数缓存 | 参数配置 信息操作处理 |  |  | RVoid |
| GET | `/role/list` | 获取角色信息列表 | 角色信息 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, roleId, roleName … |  | TableDataInfoSysRoleVo |
| POST | `/role/export` | 导出角色信息列表 | 角色信息 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, roleId, roleName … |  |  |
| GET | `/role/{roleId}` | 根据角色编号获取详细信息 | 角色信息 |  |  | RSysRoleVo |
| POST | `/role` | 新增角色 | 角色信息 |  | SysRoleBo | RVoid |
| PUT | `/role` | 修改保存角色 | 角色信息 |  | SysRoleBo | RVoid |
| PUT | `/role/dataScope` | 修改保存数据权限 | 角色信息 |  | SysRoleBo | RVoid |
| PUT | `/role/changeStatus` | 状态修改 | 角色信息 |  | SysRoleBo | RVoid |
| DELETE | `/role/{roleIds}` | 删除角色 | 角色信息 |  |  | RVoid |
| GET | `/role/optionselect` | 获取角色选择框列表 | 角色信息 | roleIds |  | RListSysRoleVo |
| GET | `/role/authUser/allocatedList` | 查询已分配用户角色列表 | 角色信息 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, userId, deptId … |  | TableDataInfoSysUserVo |
| GET | `/role/authUser/unallocatedList` | 查询未分配用户角色列表 | 角色信息 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, userId, deptId … |  | TableDataInfoSysUserVo |
| PUT | `/role/authUser/cancel` | 取消授权用户 | 角色信息 |  | SysUserRole | RVoid |
| PUT | `/role/authUser/cancelAll` | 批量取消授权用户 | 角色信息 | roleId, userIds |  | RVoid |
| PUT | `/role/authUser/selectAll` | 批量选择用户授权 | 角色信息 | roleId, userIds |  | RVoid |
| GET | `/role/deptTree/{roleId}` | 获取对应角色部门树列表 | 角色信息 |  |  | RDeptTreeSelectVo |
| GET | `/tenant/list` | 查询租户列表 | 租户管理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, tenantId … |  | TableDataInfoSysTenantVo |
| POST | `/tenant/export` | 导出租户列表 | 租户管理 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, id, tenantId … |  |  |
| GET | `/tenant/{id}` | 获取租户详细信息 | 租户管理 |  |  | RSysTenantVo |
| POST | `/tenant` | 新增租户 | 租户管理 |  | SysTenantBoAddGroup | RVoid |
| PUT | `/tenant` | 修改租户 | 租户管理 |  | SysTenantBoEditGroup | RVoid |
| PUT | `/tenant/changeStatus` | 状态修改 | 租户管理 |  | SysTenantBo | RVoid |
| DELETE | `/tenant/{ids}` | 删除租户 | 租户管理 |  |  | RVoid |
| GET | `/tenant/dynamic/{tenantId}` | 动态切换租户 | 租户管理 |  |  | RVoid |
| GET | `/tenant/dynamic/clear` | 清除动态租户 | 租户管理 |  |  | RVoid |
| GET | `/tenant/syncTenantPackage` | 同步租户套餐 | 租户管理 | tenantId, packageId |  | RVoid |
| GET | `/tenant/syncTenantDict` | 同步租户字典 | 租户管理 |  |  | RVoid |
| GET | `/tenant/syncTenantConfig` | 同步租户参数配置 | 租户管理 |  |  | RVoid |
| GET | `http://8.153.15.72:19202/system/ssoPlatform/list` | 回调信息列表 | 三方回调映射管理 | pageNum, pageSize, platform |  |  |

## 资源管理（16）

| 方法 | 路径 | 名称 | 分组 | 查询参数 | 请求体 | 响应 |
|---|---|---|---|---|---|---|
| POST | `/oss/upload` | 上传OSS对象存储 | 文件上传 控制层 |  | form:file | RSysOssUploadVo |
| GET | `/oss/list` | 查询OSS对象存储列表 | 文件上传 控制层 | createDept, createBy, createTime, updateBy, updateTime, params.key.key, ossId, fileName … |  | TableDataInfoSysOssVo |
| GET | `/oss/listByIds/{ossIds}` | 查询OSS对象基于id串 | 文件上传 控制层 |  |  | RListSysOssVo |
| GET | `/oss/download/{ossId}` | 下载OSS对象存储 | 文件上传 控制层 |  |  |  |
| DELETE | `/oss/{ossIds}` | 删除OSS对象存储 | 文件上传 控制层 |  |  | RVoid |
| GET | `/oss/preview/{ossId}` | 预览 OSS 文件（inline，适合富文本图片/视频；支持 Range） | 文件上传 控制层 |  |  |  |
| POST | `/oss/upload/local` | 上传文件到服务器本地目录 | 文件上传 控制层 |  | form:file | RSysOssUploadVo |
| GET | `/oss/preview/local/**` | 预览本地文件（路径与 uploadLocal 返回的 url 一致，如 2026/07/03/xxx.jpg） | 文件上传 控制层 |  |  |  |
| POST | `/message/send` | 发送消息 | 站内信 | userIds, templateCode, params, bizType, bizId |  |  |
| GET | `/message/unread-count` | 获取当前登录用户的未读消息总数（前端铃铛红点） | 站内信 |  |  |  |
| GET | `/message/unread-count-by-type` | 获取当前登录用户各类型的未读消息数量（用于前端 Tab 红点） | 站内信 |  |  |  |
| GET | `/message/list` | 获取当前登录用户的消息列表（分页，按类型筛选） | 站内信 | pageNum, pageSize, msgType, title, status, recipientIdentity |  |  |
| PUT | `/message/read` | 标记消息为已读（传msgIds则标记指定消息，不传则全部标记已读） | 站内信 |  |  |  |
| PUT | `/message/read-all` | 全部标记已读（可按类型筛选） | 站内信 | msgType |  |  |
| DELETE | `/message/delete` | 删除消息（传msgIds则删除指定消息，不传则全部删除） | 站内信 |  |  |  |
| GET | `/message/detail/{id}` | 获取消息详情 | 站内信 |  |  |  |

## 附：《业务交互需求-李树森-20261214-B.xlsx》26 条 ↔ 一期 API / 库表 映射

| # | 位置 | 交互需求 | 方式 | 一期 API（或 p1 只读查询） | 关联一期表 | 备注 |
|---|---|---|---|---|---|---|
| 1 | 门户-入驻申请 | 拉取用户角色 | API | GET /user/identity（当前用户主体身份）+ GET /role/optionselect | sys_user / sys_role / dt_business_identity | 一期 getInfo 已带 roles；入驻类型 = identity.personOrCompany |
| 2 | 门户-入驻申请 | 拉取来源渠道键值 | API | GET /app/common/dict/data/type/{dictType} | sys_dict_data | 字典类型由甲方给定（待对表 sys_dict_type） |
| 3 | 门户-入驻申请 | 拉取主体数据 | API | GET /user/identity ＋ GET /connConnector/certifiedSubjectOptions ＋ GET /bill/subjectInfo | dt_company_auth_apply / dt_person_auth_apply / dt_business_identity | **部分实现（R12 WA）**：`P1ApiSubjectReader`（certifiedSubjectOptions → page 内存过滤；bill/subjectInfo?sellerCompanyNo=identityId → getById）接入 `P1DbSubjectGatewayImpl`，回退 p1 SQL；/user/identity 由前端直调 |
| 4 | 门户-入驻申请 | 拉取主体关联文件记录 | API+p1 | GET /companyMigration/authFiles/{identityId}（迁移期）→ 正式：p1 只读 `dt_company_auth_apply` 附件字段 + GET /oss/listByIds/{ossIds} | dt_company_auth_apply / sys_oss | 一期无通用“主体附件列表”接口 → 二期提供 p1 只读查询 |
| 5 | 门户-入驻申请 | 拉取文件 | API | GET /app/common/oss/urls?ossIds= ／ GET /oss/listByIds/{ossIds} | sys_oss | 按 ossId 取可访问 URL |
| 6 | 上架管理-发起上架 | 拉取数据资源 | API | GET /data-resource/list（keyword/industryCodes…）＋ GET /data-resource/{resourceId} | data_resource | **已实现（R12 WA）**：`P1ApiResourceReader` API 优先 → 失败回退 `P1DbResourceGatewayImpl` p1 SQL（开发期 api.enabled=false 走 SQL） |
| 7 | 上架管理-发起上架 | 拉取数据产品 | API | GET /dataProductManage/list ＋ GET /dataProductManage/{prodId} | data_product | **已实现（R12 架构师）**：`P1ApiProductReader` API 优先 → 回退 `P1DbProductGatewayImpl` p1 SQL；一期种子 03_phase1_seed（WA） |
| 8 | 上架管理-发起上架 | 拉取数据需求 | API | GET /trade/demand/flow/platformAdminList ＋ GET /trade/demand/flow/detail/{demandId} | trade_demand | **未实现**：二期需求上架候选目前取自二期 ts_demand（WA 白名单无 demand 网关；是否新增 Phase1DemandGateway 待架构师定） |
| 9 | 入驻与资质审核 | 发布站内信 | API(写) | 一期站内信发送接口（sys_message_user）— apifox 仅见 /app/user-center/message/* 读接口；发送需确认一期是否暴露（候选：/notice 新增 或 内部 RemoteMessageService） | sys_message_user / sys_message_template | **待甲方确认发送端点**；在此之前二期 ts_message 保留 |
| 10 | 伙伴档案-账号权限 | 使能菜单项 | SQL | sys_role_menu 交付脚本（经 gen_menu_dict.py 生成，一期库执行） | sys_menu / sys_role_menu | 不经 API；运行时 GET /menu/getRouters 生效 |
| 11 | 伙伴档案-能力档案 | 拉取能力类型键值 | API | GET /app/common/dict/data/type/{dictType} | sys_dict_data | 二期 ts_capability_type → 迁为一期字典（SQL 交付） |
| 12 | 伙伴档案-基本信息 | 拉取主体类型键值 | API | GET /app/common/dict/data/type/{dictType} | sys_dict_data | 一期已有 person/company 主体类型字典 |
| 13 | 伙伴档案-列表 | 拉取价值标签键值 | API | GET /app/common/dict/data/type/{dictType} | sys_dict_data | 二期 ts_value_tag → 一期字典（SQL 交付） |
| 14 | 伙伴档案-列表 | 拉取资质状态键值 | API | GET /app/common/dict/data/type/{dictType} | sys_dict_data | ts_qualification_status → 一期字典 |
| 15 | 生态能力 | 拉取能力归属键值 | API | GET /app/common/dict/data/type/{dictType} | sys_dict_data | ts_capability_owner → 一期字典 |
| 17 | 任务协同 | 拉取任务类型键值 | API | GET /app/common/dict/data/type/{dictType} | sys_dict_data | ts_task_type → 一期字典 |
| 18 | 任务协同-负责人 | 按主体拉取人员 | API+p1 | GET /user/list?identityId=（主体口径）／GET /user/list?deptId=（部门口径）；回退 p1 `sys_user.identity_id = ?` | sys_user | **已实现（R12 WA）**：`Phase1UserGateway.listBySubject(identityId)` 默认方法 + `P1DbUserGatewayImpl`（`P1ApiUserReader` API 优先 → p1 SQL）；search/getById 同样 API 优先 |
| 19 | 任务协同-分派通知 | 通知负责人 | API(写) | 同 #9（站内信发送端点待确认） | sys_message_user | — |
| 20 | 任务协同-类型列 | 拉取类型键值 | API | GET /app/common/dict/data/types?dictTypes=（批量） | sys_dict_data | 列表页一次取多字典 |
| 21 | 需求库 | 拉取所属行业键值 | API | GET /industry-category/query ／ GET /app/common/industry-category/list（国标树） | industry_category | 二期 ts_industry（7 行业）与一期国标行业的映射待定：空间行业 code 保留，展示用一期名称 |
| 22 | 需求库 | 拉取需求类型键值 | API | GET /app/common/dict/data/type/{dictType} | sys_dict_data | 一期 trade_demand.product_type 字典 |
| 23 | 需求库 | 拉取跟进方式键值 | API | GET /app/common/dict/data/type/{dictType} | sys_dict_data | ts_follow_type → 一期字典 |
| 24 | 需求库 | 拉取状态流转键值 | API | GET /app/common/dict/data/type/{dictType} | sys_dict_data | ts_demand_status → 一期字典 |
| 25 | 线索管理 | 拉取来源渠道键值 | API | GET /app/common/dict/data/type/{dictType} | sys_dict_data | 同 #2 |
| 26 | 商机管理-关联订单 | 拉取订单 | API | GET /traderOrder/list ＋ GET /traderOrder/{id} | trader_order | **已实现（R12 WA）**：`P1ApiOrderReader` 接入 page / getById / getByNo（list?orderNo= 精确）；带空间 / 主体 / 时间 / 状态筛选的查询直接 p1 SQL（一期接口无对应参数）；统计类（dailyStat / sumStat）恒走 SQL |

方式说明：API = 直接调用一期接口；API+p1 = 一期无对应查询接口，二期按一期表生成只读查询；API(写) = 写操作必须走一期接口；SQL = 经 gen 脚本生成一期库交付 SQL。

**待确认**：#9/#19 站内信发送端点；#21 二期 7 行业与一期国标行业分类的映射规则；各字典 dictType 实际编码（需一期 `sys_dict_type` 数据）。