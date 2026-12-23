# Umami Go

Umami Go 是 [Umami](https://github.com/umami-software/umami) v3.5.1 的 Go 全量复刻实现，面向自托管网站分析：后端采用 Go + PostgreSQL 18 / TimescaleDB，前端管理控制台与轻量采集脚本内嵌在单个二进制中，无需 Bun/Node 运行时。

- 默认端口：`8080`
- 健康检查：`GET /v1/health/drain`
- 镜像：`ghcr.io/pearssauce/go-umami:latest`（`amd64` / `arm64`）
- 上游仓库：<https://github.com/PearsSauce/go-umami>
- 说明文档：<https://github.com/PearsSauce/go-umami#readme>

## 首次登录

打开 `http://<主机>:8080/`，使用安装时填写的「管理员用户名」和「管理员密码」登录。管理员只在数据库首次初始化为空时创建，创建完成后修改安装参数不会覆盖已有账号。

安装时会自动生成以下密钥与口令，**安装后不要随意更换**（更换后可能无法解密已有凭据或影响会话）：

| 字段 | 用途 |
| --- | --- |
| 管理员用户名 / 密码 | 首次启动创建的管理员账号 |
| 数据库密码 | 内置 TimescaleDB 的 `umami` 用户密码，首次初始化数据库时生效 |
| 采集盐值 | 隐私会话哈希的高熵盐值，生产模式强校验 |
| 字段加密密钥 | 加密 TOTP 密钥与外部 SSO 凭据，至少 16 位，生产模式强校验 |

## 数据持久化

应用目录下的 `./data` 分为两部分：

| 路径 | 内容 |
| --- | --- |
| `data/umami/` | 事件环形 WAL（`lane1.wal`）及可选的本地 spool 数据 |
| `data/timescaledb/` | PostgreSQL 18 / TimescaleDB 数据目录（站点、用户、事件与报表数据） |

备份整个 `data/` 目录即可。`scripts/init.sh` 会在容器启动前创建目录并分别把属主设为 `10001:10001`（go-umami）和 `1000:1000`（TimescaleDB 的 postgres 用户）；手动迁移数据目录后可重新执行一次。

内置 Redis 只用于缓存和分布式限流，不持久化，也不映射到宿主机端口。数据库初始化脚本 `scripts/init-timescaledb.sql` 会在首次启动时创建 `timescaledb` 与可选的 `roaringbitmap` 扩展。

## 反向代理与 HTTPS

在 1Panel「网站」里为域名配置 HTTPS 证书，反向代理指向 `http://127.0.0.1:<HTTP 端口>`，并传递 `Host`、`X-Real-IP`、`X-Forwarded-For`、`X-Forwarded-Proto`。服务默认信任本机与 RFC1918 / Docker 网段的代理转发头，适合直接挂在 1Panel 反向代理后使用。

采集脚本需要从被统计站点跨域访问 `https://你的域名/api/send`；默认允许跨站采集。若把控制台放在独立域名，可在已安装应用的 Compose 中追加 `CORS_ALLOWED_ORIGINS` 等可选环境变量（完整列表见上游 `.env.optional.example`）。IP 地理归属地默认会请求上游的外部 IP 解析接口，可通过 `IP_LOCATION_URL=off` 关闭。

## 配置与升级说明

安装表单只保留端口、管理员凭据、数据库密码和两个必需的密钥。其余配置（站点标题、注册开关、限流、保留期限等）在控制台 **Settings** 中维护，多数修改热更新，无需重启。

TimescaleDB 与 Redis 镜像作为内置依赖在 Compose 中标记 `[ignore]`，不参与版本目录更新；TimescaleDB 参数固定为较保守的单机默认值（`shared_buffers=256MB`、`effective_cache_size=1GB`），内存充足时可在已安装应用的 Compose 中调整。

> **版本说明**：上游目前没有发布版本号 tag，只推送 `latest` / `main` / sha 镜像标签，因此本应用目录使用 `latest`，不会产生自动升级 PR。需要更新时请手动拉取最新镜像并重建容器：`docker compose pull go-umami && docker compose up -d`。

## 镜像说明

应用使用 GHCR 镜像 `ghcr.io/pearssauce/go-umami:latest`（`amd64` / `arm64`），已登记在仓库根目录 `.env` 的 `GHCR_IO_LIST` 中，同步时会按镜像配置做加速替换。
