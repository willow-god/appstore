# Cap

Cap 是隐私优先的开源自托管 CAPTCHA 替代方案：浏览器在后台完成工作量证明等挑战，不需要点击图片，也不设置 Cookie 或跟踪访客。服务端 capd 提供独立控制台、多站点密钥、规则、Webhook、兼容 reCAPTCHA 的 `/siteverify` 接口，以及基于 DuckDB 的事件分析。

- 默认端口：`3000`
- 镜像：`tiago2/cap:4.1.5`（`amd64` / `arm64`）
- 上游仓库：<https://github.com/tiagozip/cap>
- 使用文档：<https://trycap.dev/guide/>

## 首次使用

打开 `http://<主机>:3000`，用安装时填写的「管理密钥」登录控制台。管理密钥至少 12 位，建议保持 1Panel 随机生成的值（32 位以上更安全）。

进入控制台后创建站点密钥，把站点密钥（Site Key）和秘密密钥（Secret Key）填到需要接入的表单或后端。验证组件从访客浏览器直接请求 `https://你的域名/<站点密钥>/`，因此生产环境需要通过反向代理提供公开的 HTTPS 地址。

> 管理密钥同时用于加密保存站点秘密密钥；修改管理密钥后，已有站点密钥的秘密密钥会无法解密，需要到对应站点的 Settings 中重置秘密密钥，并更新后端配置。

## Redis 依赖

Cap 必须连接 Redis 或 Valkey 保存站点密钥、设置和会话。安装表单中的「Redis 服务」选择 1Panel 里已经装好的 Redis 应用，「Redis 服务密码」填该实例的密码；密码留空表示不做 AUTH。密码里如果含有 `@`、`:`、`/`、`#` 等字符，需要先做 URL 编码，否则连接串会被截断。

应用会在 Redis 键名前加 `cap:` 前缀，与其它应用共用同一个 Redis 实例也不会冲突。Redis 数据需要持久化（1Panel Redis 应用默认已开启持久化）；升级或重装时请继续选择同一个 Redis 实例，否则站点密钥和设置会丢失。

## 数据持久化

应用目录下的 `./data` 挂载到容器内的 `/usr/src/app/data`，保存 DuckDB 分析事件文件（`events.duckdb`）与可选下载的 IP 库。备份整个 `data/` 目录即可备份分析历史；站点密钥、规则和设置保存在 Redis 中。

Cap 镜像以 UID 1000 运行，应用自带 `scripts/init.sh`，会在容器启动前创建目录并把属主设为 `1000:1000`。如果手动迁移过数据目录，可重新执行一次 `chown -R 1000:1000 ./data`。

## 反向代理与 HTTPS

在 1Panel「网站」里为域名配置 HTTPS 证书，反向代理指向 `http://127.0.0.1:<HTTP 端口>`，并传递 `Host`、`X-Real-IP`、`X-Forwarded-For`、`X-Forwarded-Proto`。

Cap 按客户端 IP 限流，默认忽略转发头。部署在 1Panel OpenResty 等反向代理后，请到控制台 **Instance settings → Visitor location → Your proxy or CDN** 选择对应代理（或按文档配置），否则所有访客会共用同一个代理 IP 的限流桶。使用 Nginx 时，实时事件 WebSocket `/server/live` 需要 `proxy_http_version 1.1` 以及 `Upgrade`、`Connection` 头；没有这些设置时控制台会退回轮询。

## 配置说明

安装表单保留 HTTP 端口、管理密钥和 Redis 连接，其余配置都在控制台的 **Instance settings** 和各站点密钥的 **Settings** 中维护，包括验证难度、instrumentation、限流、规则、Webhook、代理/CDN、数据保留期限等。

容器内固定使用 DuckDB 存储分析事件（`ANALYTICS` 未设置时默认 DuckDB）；如需改用 ClickHouse 或 `ANALYTICS=redis/off`，可在已安装应用的 Compose 中添加环境变量。当前未暴露 `WEBHOOK_ALLOW_PRIVATE`，Webhook 默认不能访问私有网段。

## 镜像说明

应用使用 Docker Hub 镜像 `tiago2/cap:4.1.5`（`amd64` / `arm64`）。上游发布新版本后 Renovate 会更新主镜像标签并创建升级 PR。
