# 清羽评论（Qingyu Comments）

清羽评论是 [Artalk](https://github.com/ArtalkJS/Artalk) 的自维护分支，提供自托管评论服务。公开的评论组件 API 与上游兼容，并额外加入关键词拦截、AI 评论审核、多智能体评论助手、安全防护、自助账户和重写的 React 管理控制台。

- 默认端口：`23366`
- 镜像：`ghcr.io/qingyu-org/comments:v2.12.1`（`amd64` / `arm64`）
- 上游仓库：<https://github.com/qingyu-org/Comments>
- 部署文档：<https://artalk.js.org/zh/guide/deploy.html>

## 首次使用

容器启动后会在 `data/` 下生成 `artalk.yml`。创建管理员账户：

```bash
docker exec -it <容器名> artalk admin
```

按提示填写管理员用户名、邮箱和密码，然后访问 `http://<主机>:23366`，在评论区登录后打开控制台。站点名称、站点地址和界面语言也可以在管理后台继续修改。

## 数据持久化

应用目录下的 `./data` 挂载到容器内的 `/data`，包含：

- `artalk.yml`：服务端配置（首次启动自动生成）
- `artalk.db`：SQLite 评论数据库
- 上传的图片、缓存与日志

备份整个 `data/` 目录即可。管理后台「迁移」页导出的 `.artrans` 不包含页面 PV/UV、访问日志、安全事件和封禁名单，需要这些数据请直接备份数据库文件。清羽评论写过的数据库可能包含上游 Artalk 不认识的表和字段，降级回上游前请先导出并备份 `data/`。

## 安装字段

| 字段 | 说明 |
| --- | --- |
| HTTP 端口 | 宿主机端口，默认 `23366` |
| 站点名称 | 默认站点名，可在后台修改 |
| 站点地址 | 对外访问地址（如 `https://comments.example.com`），用于通知与分享链接；安装后可修改 |
| 界面语言 | 服务端与评论组件语言，支持简体中文、繁体中文、English、日本語、한국어 |

## 配置说明

安装表单只保留端口、站点信息和语言。容器内固定 `TZ=Asia/Shanghai` 与 `ATK_SERVER_TIMEZONE=Asia/Shanghai`，修改时区需在已安装应用的 Compose 中调整并重启容器。

`ATK_SERVER_HTTP_TRUSTED_PROXIES` 已设置为信任本机与私网代理段，适配 1Panel OpenResty 反向代理；如果反向代理在其它网段，请在已安装应用的 Compose 中修改这个值。

数据库、SMTP、OAuth2、验证码、AI 审核、评论助手、限流与安全策略等都在管理后台中配置，无需改环境变量。

## 反向代理与 HTTPS

在 1Panel「网站」里为域名配置 HTTPS 证书，反向代理指向 `http://127.0.0.1:<HTTP 端口>`，并传递 `Host`、`X-Real-IP`、`X-Forwarded-For`、`X-Forwarded-Proto`。反向代理下建议把「站点地址」设为实际的 HTTPS 域名，并保持反向代理网段在 `ATK_SERVER_HTTP_TRUSTED_PROXIES` 范围内。

## 镜像说明

应用使用 GHCR 镜像，已登记在仓库根目录 `.env` 的 `GHCR_IO_LIST` 中，同步时会按镜像配置做加速替换；Renovate 会跟随上游新版本创建升级 PR。
