# 清羽镜像（Qingyu Registry）

清羽镜像是 [HubProxy](https://github.com/qingyu-org/Registry) 的增强版分支：保留原版 Docker 镜像加速（Registry API v2）、多上游 Registry 支持、离线镜像打包与镜像搜索，并补齐多用户管理后台、访问令牌、每日拉取配额、拉取统计与安全限流。

- 默认端口：`5000`
- 管理后台：`/admin`
- 健康检查：`GET /ready`
- 镜像：`ghcr.io/liushen-fork/hubproxy:1.5.1`（`amd64` / `arm64`）
- 上游文档：<https://github.com/qingyu-org/Registry/tree/main/docs>

## 首次登录

默认管理员账号为 `admin`，初始密码以上游项目 README 公布的默认密码为准；首次登录会强制要求修改密码。修改前业务 API 会被限制。

登录后进入「我的」页面可获取每位用户的 8 位访问令牌。Docker 拉取路径示例：

```bash
docker pull <域名>/<令牌>/nginx:latest
```

也可以把 `https://<域名>/<令牌>` 加入 Docker 的 `registry-mirrors`。

## 数据持久化

应用目录下的 `./data` 挂载到容器内的 `/app/data`，核心数据是 `/app/data/hubproxy.db`（SQLite），保存用户、访问令牌、会话、拉取统计、动态设置和限流策略。备份整个 `data/` 目录即可。

默认的 `config.toml` 已内置在镜像中（端口、上游 Registry、缓存等基础配置）。站点信息、功能开关、注册策略、OAuth2、SMTP、黑白名单与限流等都在管理后台维护，多数修改热更新并写入 SQLite，无需重启容器。

如确实需要修改基础 `config.toml`，可在已安装应用的 Compose 中额外挂载一个实际存在的文件到 `/app/config.toml`（只读），否则默认使用镜像内置配置。

## 反向代理与 HTTPS

在 1Panel「网站」里为域名配置 HTTPS 证书，反向代理指向 `http://127.0.0.1:<HTTP 端口>`，并传递 `Host`、`X-Real-IP`、`X-Forwarded-For`、`X-Forwarded-Proto`。程序只信任本机与私网代理段的转发头，适配 1Panel OpenResty 反向代理。

> 请勿在浏览器中打开 `/<令牌>` 路径，该路径只用于 Docker 客户端，网页访问会返回 404。

## 镜像说明

当前 1.5.1 实际可公开拉取的镜像是 `ghcr.io/liushen-fork/hubproxy:1.5.1`（上游仓库迁移到 `qingyu-org/Registry` 前发布的最后版本）；仓库 `publish.yml` 下一次发布时会把镜像推到 `ghcr.io/qingyu-org/registry:<版本>`，届时需要更新 Compose 中的镜像地址。应用已登记在仓库根目录 `.env` 的 `GHCR_IO_LIST` 中，同步时会走镜像加速替换。
