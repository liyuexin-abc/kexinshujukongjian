# 07 K8S 无状态 Service 清单说明

> 山西（太原）可信数据空间 · 二期 ｜ 代码可行性验证交付物 7/7 ｜ 版本 v1.0 ｜ 2026-12-13 ｜ 依据 main @ `eb7bfcd`
> YAML 文件在本目录 `k8s/`，按文件名顺序 `kubectl apply -f` 即可。

## 一、文件清单

| 文件 | 资源 | 说明 |
| --- | --- | --- |
| `k8s/00-namespace-config.yaml` | Namespace `trustspace`、ConfigMap `trustspace-backend-config`、Secret `trustspace-backend-secret`（占位）、ExternalName Service `trustspace-postgres` / `trustspace-redis` | 配置与外部有状态依赖接入 |
| `k8s/10-backend.yaml` | Deployment `trustspace-backend`（2 副本）、Service ClusterIP :8080、HPA（2–6，CPU 70% / 内存 80%）、PDB（minAvailable 1） | **后端无状态服务** |
| `k8s/20-frontend.yaml` | ConfigMap `trustspace-frontend-nginx`、Deployment `trustspace-frontend`（2 副本，nginx 托管 dist）、Service ClusterIP :80、PDB | **前端无状态服务** |
| `k8s/30-ingress.yaml` | Ingress（nginx-ingress，TLS，单入口 → 前端 Service） | 对外入口 |
| `k8s/Dockerfile.frontend` | 前端多阶段镜像（node:20-alpine 构建 → nginx:1.27-alpine） | 后端镜像用仓库自带 `backend/ruoyi-admin/Dockerfile` |

## 二、无状态性说明（为什么可以水平扩展）

| 状态 | 落点 | 后端 Pod 本地 |
| --- | --- | --- |
| 登录会话 / Token / 权限缓存 | Redis（Sa-Token） | 无 |
| 验证码 | Redis `global:captcha_codes:*` | 无 |
| 字典 / 配置缓存 | Redis | 无 |
| 附件、Logo、Banner、交付物 | S3 对象存储（`sys_oss_config`） | 无 |
| 报告文件 | `TS_REPORT_STORE=oss` → 对象存储（**生产必须 oss**，`local` 会写 Pod 磁盘） | 无 |
| 导出临时文件 | `/ruoyi/server/temp`（emptyDir，请求内生成即下载） | 临时 |
| 日志 | stdout + `/ruoyi/server/logs`（emptyDir，建议采集 stdout） | 临时 |
| 分布式锁 / 幂等 / 限流 | Redisson（Redis） | 无 |
| 定时任务 | SnailJob 调度中心分派（或 `@Scheduled` + Lock4j 保证单实例执行） | 无 |
| 业务数据 | PostgreSQL / KingbaseES | 无 |

前端为纯静态 SPA，天然无状态。Service `sessionAffinity: None`，不做粘滞。

## 三、部署步骤

```bash
# 0. 镜像
cd backend && mvn -B -DskipTests -pl ruoyi-admin -am package && docker build -t registry.example.com/trustspace/backend:2.0.0 ruoyi-admin/ && cd ..
docker build -f docs/12-可行性验证/k8s/Dockerfile.frontend -t registry.example.com/trustspace/frontend:2.0.0 .
docker push registry.example.com/trustspace/backend:2.0.0 && docker push registry.example.com/trustspace/frontend:2.0.0

# 1. 配置：改 00 中的 ExternalName（数据库 / Redis 地址）、Secret 密码、镜像地址、Ingress host
kubectl apply -f docs/12-可行性验证/k8s/00-namespace-config.yaml
kubectl -n trustspace create secret generic trustspace-backend-secret \
  --from-literal=TS_DB_PASSWORD='***' --from-literal=TS_REDIS_PASSWORD='***' --dry-run=client -o yaml | kubectl apply -f -

# 2. 数据库初始化（一次性，在任意能连库的 Job / 跳板机执行；生产不跑 06_seed）
#    见交付物 05 §四 或 docs/07 §三

# 3. 应用
kubectl apply -f docs/12-可行性验证/k8s/10-backend.yaml
kubectl apply -f docs/12-可行性验证/k8s/20-frontend.yaml
kubectl apply -f docs/12-可行性验证/k8s/30-ingress.yaml

# 4. 验证
kubectl -n trustspace rollout status deploy/trustspace-backend
kubectl -n trustspace rollout status deploy/trustspace-frontend
kubectl -n trustspace get pod,svc,hpa,ingress
curl -sk https://space.example.com/healthz                      # ok
curl -sk https://space.example.com/prod-api/auth/code | head -c 60   # {"code":200,...}
```

## 四、关键参数

| 项 | 值 | 依据 |
| --- | --- | --- |
| 后端资源 | requests 500m / 1.5Gi，limits 2 / 2.5Gi；`-Xmx2g` | 沙箱实测 jar 145 MB、启动 21 s、空载 RSS ~1.1 GB |
| 探针 | startup `/actuator/health`（15 s 起，最长 2 min）；readiness `/health/readiness`；liveness `/health/liveness` | `application.yml` 已把 `/actuator/health/**` 加入 `security.excludes`（本次变更），Ingress / Nginx 层对外 403 |
| 滚动更新 | maxSurge 1 / maxUnavailable 0 + preStop sleep 10 + 优雅期 60 s | 零中断发布 |
| HPA | 2–6 副本，CPU 70% / 内存 80%，缩容稳定窗 300 s | 需 metrics-server |
| 反亲和 | preferred，按节点分散 | 两副本不同节点 |
| 前端资源 | 50m / 64Mi – 500m / 256Mi | nginx 静态 |
| 入口 | Ingress → 前端 Nginx → `/prod-api/` → 后端 Service | 同源、无 CORS；SSE 关 buffering；匿名门户接口限流 20 r/s |
| 上传大小 | 50 MB（Ingress annotation + nginx `client_max_body_size`） | 附件 ≤ 20 MB / 单文件 |

## 五、与现有部署方式的对应
| 现有（docs/07） | K8S 对应 |
| --- | --- |
| systemd `java -jar ... --spring.profiles.active=prod` + `EnvironmentFile` | Deployment + ConfigMap/Secret `envFrom` |
| Nginx `root /var/www/trustspace` + `/prod-api/` 反代 | 前端 Pod 内 Nginx（ConfigMap）+ Ingress |
| `docker-compose.dev.yml` 的 PG / Redis / MinIO | 外部托管或 StatefulSet（不在本清单；通过 ExternalName 接入） |
| `TS_*` 环境变量 | 同名键放 ConfigMap / Secret |

## 六、可选增强（未包含，按需追加）
- `ServiceMonitor`（Prometheus Operator）抓取 `/actuator/prometheus`；
- `NetworkPolicy` 限制后端仅接受前端 / Ingress 命名空间流量；
- SnailJob Server 独立 Deployment（若启用调度中心），否则后端用 `@Scheduled` + Lock4j；
- 后端镜像非 root：Dockerfile 加 `USER 1000` 并 `chown /ruoyi`；
- 金仓驱动：构建时把 `kingbase8` jar 加入 `ruoyi-admin` 依赖，`application-prod.yml` 换 driver/url。
