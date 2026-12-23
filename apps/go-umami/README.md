# Umami Go

Umami Go 是 [Umami](https://github.com/umami-software/umami) v3.5.1 的 Go 全量复刻实现，面向自托管网站分析：后端采用 Go + PostgreSQL 18（可选 TimescaleDB 扩展），前端管理控制台与轻量采集脚本内嵌在单个二进制中，无需 Bun/Node 运行时。

- 默认端口：`8080`
- 健康检查：`GET /v1/health/drain`
- 镜像：`ghcr.io/pearssauce/go-umami:latest`（`amd64` / `arm64`）
- 上游仓库：<https://github.com/PearsSauce/go-umami>
- 说明文档：<https://github.com/PearsSauce/go-umami#readme>

## 依赖选择

安装表单里直接选择 1Panel 中已有的服务，本应用不会额外启动数据库或 Redis 容器：

| 字段 | 说明 |
| --- | --- |
| 数据库服务 | 选择已安装的 PostgreSQL，**需要 PostgreSQL 18**（1Panel 应用商店有 18.7-alpine 版本） |
| 数据库名 / 用户 / 密码 | 默认都是 `umami`，1Panel 会自动附加随机后缀并在所选 PostgreSQL 中创建数据库和用户 |
| Redis 服务 / 密码 | 选择已安装的 Redis 应用，用于共享缓存与分布式限流；密码留空表示不做 AUTH |
| 管理员用户名 / 密码 | 空库首次启动时创建管理员，之后修改参数不会覆盖已有账号 |
| 采集盐值 | 隐私会话哈希的高熵盐值，生产模式强校验 |
| 字段加密密钥 | 加密 TOTP 密钥与外部 SSO 凭据，至少 16 位，生产模式强校验 |

关于 TimescaleDB：**go-umami 镜像本身不包含数据库，也不内置 TimescaleDB**；数据库连接地址（`DATABASE_URL`）由表单选择的服务自动拼出。TimescaleDB 是 PostgreSQL 18 的可选扩展：不装 TimescaleDB 也可以正常使用（属于上游定义的降级运行模式，事件表使用普通表，不做超表压缩），只是没有 TimescaleDB 的超表压缩与保留策略能力。如需要这些能力，可在所选 PostgreSQL 18 实例中启用 `timescaledb` 扩展（需要管理员预加载并 `CREATE EXTENSION`），然后按上游文档执行 `umami-server db timescale --apply` 转换存量表；本应用默认按普通 PostgreSQL 18 运行。

Redis 键名默认使用 `umami` 前缀，可与其它应用共用同一个 Redis 实例。密码里如果含有 `@`、`:`、`/`、`#` 等字符，需要先做 URL 编码。Redis 不是持久化数据源，不可用时 go-umami 会自动回落到本地内存模式，但建议保留 1Panel Redis 服务用于限流与缓存。

## 首次登录

打开 `http://<主机>:8080/`，使用安装时填写的「管理员用户名」和「管理员密码」登录。管理员只在数据库首次初始化为空时创建，创建完成后修改安装参数不会覆盖已有账号。

安装时生成的「采集盐值」与「字段加密密钥」**安装后不要随意更换**，否则已有会话、TOTP 密钥或外部 SSO 凭据可能无法解密。

## 数据持久化

应用目录下的 `./data` 挂载到容器内的 `/data`，保存事件环形 WAL（`lane1.wal`）及可选的本地 spool 数据。`scripts/init.sh` 会在容器启动前创建该目录并把属主设为 `10001:10001`；手动迁移数据目录后可重新执行一次 `chown -R 10001:10001 ./data`。

站点、用户、事件与报表数据都保存在所选的 PostgreSQL 数据库中，请按数据库应用的备份方式单独备份数据库。Redis 只做缓存和限流，不需要备份。

## 反向代理与 HTTPS

在 1Panel「网站」里为域名配置 HTTPS 证书，反向代理指向 `http://127.0.0.1:<HTTP 端口>`，并传递 `Host`、`X-Real-IP`、`X-Forwarded-For`、`X-Forwarded-Proto`。服务默认信任本机与 RFC1918 / Docker 网段的代理转发头，适合直接挂在 1Panel 反向代理后使用。

采集脚本需要从被统计站点跨域访问 `https://你的域名/api/send`；默认允许跨站采集。若把控制台放在独立域名，可在已安装应用的 Compose 中追加 `CORS_ALLOWED_ORIGINS` 等可选环境变量（完整列表见上游 `.env.optional.example`）。IP 地理归属地默认会请求上游的外部 IP 解析接口，可通过 `IP_LOCATION_URL=off` 关闭。

## 配置与升级说明

安装表单保留端口、数据库/Redis 连接、管理员凭据与两个必需密钥。其余配置（站点标题、注册开关、限流、保留期限等）在控制台 **Settings** 中维护，多数修改热更新，无需重启。

> **版本说明**：上游目前没有发布版本号 tag，只推送 `latest` / `main` / sha 镜像标签，因此本应用目录使用 `latest`，不会产生自动升级 PR。需要更新时请手动拉取最新镜像并重建容器：`docker compose pull go-umami && docker compose up -d`。

## 镜像说明

应用使用 GHCR 镜像 `ghcr.io/pearssauce/go-umami:latest`（`amd64` / `arm64`），已登记在仓库根目录 `.env` 的 `GHCR_IO_LIST` 中，同步时会按镜像配置做加速替换。
