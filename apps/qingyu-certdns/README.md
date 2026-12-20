# 清羽证书（CertDNS）

清羽证书（CertDNS）是基于 [Certimate](https://github.com/certimate-go/certimate) 二次开发的自托管 SSL 证书自动化与域名 DNS 管理平台，内嵌 PocketBase（SQLite），单容器部署，无外部数据库依赖。

- 默认端口：`8090`
- 健康检查：`GET /api/health`
- 镜像：`ghcr.io/qingyu-org/certdns:v1.2.0`（`amd64` / `arm64`）
- 上游仓库：<https://github.com/qingyu-org/CertDNS>
- 说明文档：<https://github.com/qingyu-org/CertDNS/blob/main/README_zh.md>

## 功能概览

- **证书自动化**：ACME 证书申请（单域名、多域名、泛域名、IP 证书），DNS-01 与 HTTP-01 验证、多 CA、可视化工作流、定时续签与证书监控
- **160+ 部署目标**：Kubernetes、CDN、WAF、负载均衡、宝塔/1Panel 等面板、SSH、本地文件、S3 等
- **域名解析管理**：按服务商授权纳管 DNS 域名，管理解析记录（筛选、新增、编辑、删除、启用/停用、批量同步、变更日志），支持 Cloudflare、阿里云 DNS、华为云 DNS、腾讯云 DNSPod 等
- **消息通知**：邮件、Discord、Slack、Telegram、钉钉、飞书、企业微信、Webhook 等

## 首次登录

首次启动且数据库为空时，应用会用安装时填写的「管理员邮箱」和「管理员密码」创建超级管理员：

- 登录账号就是**管理员邮箱**（必须是合法邮箱格式，默认 `admin@example.com`）
- 密码至少 10 位；安装表单留空会被 1Panel 随机生成
- 登录后请尽快修改默认凭据

这两个字段**只在数据库首次初始化时生效**；已有数据后修改参数不会覆盖已有管理员账号。之后如需新增或修改管理员，可在应用内设置或通过 PocketBase 管理路径处理。

## 数据持久化

应用目录下的 `./data` 挂载到容器内的 `/app/pb_data`，保存：

- PocketBase SQLite 数据库（`data.db`）：账号、授权凭据、工作流、证书与解析记录快照
- 上传文件、部署记录与运行数据

备份整个 `data/` 目录即可备份全部数据；升级镜像只替换容器，不会清空该目录。

镜像以非 root 用户 uid/gid `10001` 运行；应用自带 `scripts/init.sh`，1Panel 安装时会在 `docker compose up` 之前自动执行它，预创建 `data` 目录并把属主设为 `10001:10001`。如果手动迁移过数据目录，可重新执行一次 `chown -R 10001:10001 ./data`。

## 安装字段

| 字段 | 说明 |
| --- | --- |
| HTTP 端口 | 宿主机端口，默认 `8090` |
| 管理员邮箱 | 初始超级管理员登录邮箱，同时作为登录账号，仅首次初始化生效 |
| 管理员密码 | 初始超级管理员密码，至少 10 位，仅首次初始化生效 |

华为云 DNS 的可选区域可通过环境变量 `QINGYU_HUAWEICLOUD_REGION` 指定（默认 `cn-north-4`），一般无需修改。

## 反向代理与 HTTPS

在 1Panel「网站」里为域名配置 HTTPS 证书，反向代理指向 `http://127.0.0.1:<HTTP 端口>`。如果要在 CertDNS 中申请该域名的证书，可以使用 DNS-01 验证或在首次部署完成前临时使用 HTTP-01。

## 镜像说明

应用使用 GHCR 镜像 `ghcr.io/qingyu-org/certdns:v1.2.0`（`amd64` / `arm64`），已登记在仓库根目录 `.env` 的 `GHCR_IO_LIST` 中，同步时会按镜像配置做加速替换；Renovate 会跟随上游新版本创建升级 PR。
