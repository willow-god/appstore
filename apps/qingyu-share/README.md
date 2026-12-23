# 清羽分享（Qingyu Share）

清羽分享是 [FileCodeBox](https://github.com/qingyu-org/Share) 的自维护分支：无需注册，上传文件或文本后获得提取码，对方输入即可像取快递一样取件。

- 默认端口：`12345`
- 管理后台：`/console/`
- 镜像：`ghcr.io/qingyu-org/share:2.16.0`（`amd64` / `arm64`）
- 上游文档：<https://fcb-docs.aiuo.net/>

## 首次初始化

镜像没有内置默认账号或密码，首次启动后打开 `http://<主机>:12345/setup`，设置管理员账号（默认 `admin`）、密码（至少 8 位）和站点名称。完成后进入 `/console/` 管理后台。

普通用户可以在后台「用户管理」中创建，或开启注册后自行注册。忘记管理员密码时，可参考上游 README 的 `reset-admin-password` 命令重置，无需清空数据。

## 数据持久化

应用目录下的 `./data` 挂载到容器内的 `/app/data`，包含：

- `filecodebox.db`：账号、分享记录、系统配置等 SQLite 数据
- 上传的文件与文本
- 可选的 `ip2region.xdb` / `ip2region_v6.xdb` 地区库

备份整个 `data/` 目录即可备份全部数据；升级只替换镜像，不会清空该目录。

如果宿主机或 NAS 上已有共享目录，可以在已安装应用的 `docker-compose.yml` 中把它只读挂载到 `/app/data/local`，然后在后台「本地分享」里生成提取码，无需再上传。

## 配置说明

安装表单只保留 HTTP 端口。其余运行参数在后台维护：

- 存储后端（本地、S3、OneDrive、WebDAV、OpenDAL）、上传大小与频率、过期方式 → 管理后台
- 注册、登录、每日配额、站点公开地址与可信代理 →「认证与站点」
- 提取码错误限制、限流与 MCP → 后台对应页面

容器内已固定 `APP_ENV=production`、`WORKERS=1`（SQLite 与进程内限流计数需要单 worker）、`LOG_LEVEL=warning`。`FORWARDED_ALLOW_IPS` 默认信任本机与私网代理段，适配 1Panel OpenResty 反向代理；如果代理在其它网段，可在已安装应用的 Compose 里调整，或在后台的 `trusted_proxies` 配置。

## 反向代理与 HTTPS

在 1Panel「网站」里为域名配置 HTTPS 证书，反向代理指向 `http://127.0.0.1:<HTTP 端口>`。反向代理需要传递 `Host`、`X-Real-IP`、`X-Forwarded-For` 和 `X-Forwarded-Proto`，并在后台「认证与站点 → 站点公开地址」填对外访问地址，否则 OAuth 回调地址可能不正确。

## 镜像说明

应用使用 GHCR 镜像，已登记在仓库根目录 `.env` 的 `GHCR_IO_LIST` 中，同步时会按镜像配置做加速替换；Renovate 会跟随上游新版本创建升级 PR。
