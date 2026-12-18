# 清羽镜像（Qingyu Registry）

清羽镜像是 [HubProxy](https://github.com/qingyu-org/Registry) 的增强版分支：保留原版 Docker 镜像加速（Registry API v2，支持 Docker Hub、ghcr.io、gcr.io、quay.io、registry.k8s.io、registry.gitlab.com）、离线镜像打包与镜像搜索，并补齐多用户管理后台、访问令牌、配额与权限控制、拉取统计与安全限流。

- 默认端口：`5000`
- 管理后台：`/admin`
- 健康检查：`GET /ready`
- 镜像：`ghcr.io/qingyu-org/registry:1.6.0`（`amd64` / `arm64`）
- 上游文档：<https://github.com/qingyu-org/Registry/tree/main/docs>
- 在线示例：<https://registry.liiiu.cn/>

## 首次登录

默认管理员账号为 `admin`，初始密码以上游项目 README 公布的默认密码为准；**首次登录会强制修改密码**，修改前业务 API 会被限制。

登录后每名用户拥有全局唯一的 8 位访问令牌（重置后旧令牌立即失效），可设置拉取路径：

```bash
docker pull <域名>/<令牌>/nginx:latest
```

也可以把 `https://<域名>/<令牌>` 加入 Docker 的 `registry-mirrors`。令牌路径仅用于 Docker 客户端，浏览器访问会返回 404。

## 1.6.0 主要能力

- **多用户与令牌**：管理员／普通用户双控制台、注册与邮箱验证码开关、用户 IP 白名单、令牌有效期、8 位令牌
- **配额与权限**：按用户设置每日／每月拉取次数与流量上限、并发传输上限、请求速率与带宽上限、账号有效期与停用、上游 Registry 权限、`allow` / `deny` 镜像范围规则、管理员 IP 边界与配额豁免
- **拉取统计**：Manifest 只跟踪不计次，任意一层 Blob 成功计 1 次完整拉取；提供数据大屏、拉取记录、镜像统计与 IP 分析
- **站点与认证**：站点名称、标语、HTML 公告、ICP／公安备案号、通用 OAuth 2.0 登录／注册／绑定、SMTP 配置与测试发信
- **安全加固**：密码与会话令牌仅存哈希、登录 IP／用户名双维度节流、默认密码未修改前限制业务 API、安全响应头、全局限流、IP 黑白名单与仓库访问控制

## 数据持久化

应用目录下的 `./data` 挂载到容器内的 `/app/data`，核心数据是 `/app/data/hubproxy.db`（SQLite），保存用户、访问令牌、会话、拉取统计、动态设置和限流策略。备份整个 `data/` 目录即可。

默认的 `config.toml` 已内置在镜像中（监听端口、上游 Registry、缓存等基础配置）。站点信息、功能开关、安全限流、配额与权限、用户管理等都在管理后台维护，多数修改热更新并写入 SQLite，无需重启容器。

如确实需要修改基础 `config.toml`，可在已安装应用的 Compose 中额外挂载一个实际存在的文件到 `/app/config.toml`（只读），否则默认使用镜像内置配置。

## 反向代理与 HTTPS

在 1Panel「网站」里为域名配置 HTTPS 证书，反向代理指向 `http://127.0.0.1:<HTTP 端口>`，并传递 `Host`、`X-Real-IP`、`X-Forwarded-For`、`X-Forwarded-Proto`。程序只信任本机与私网代理段的转发头，适配 1Panel OpenResty 反向代理。

> 请勿在浏览器中打开 `/<令牌>` 路径，该路径只用于 Docker 客户端，网页访问会返回 404。

## 镜像说明

应用使用 `ghcr.io/qingyu-org/registry:1.6.0`（`amd64` / `arm64`），已登记在仓库根目录 `.env` 的 `GHCR_IO_LIST` 中，同步时会按镜像配置做加速替换；Renovate 会跟随上游新版本创建升级 PR。
