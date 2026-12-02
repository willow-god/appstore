# Uptime Polaris

📈 **Uptime Polaris** 是多合一的**自托管监控与公开状态页**，整合服务拨测、服务器探针、AI 模型监控与公开状态订阅。

自托管版使用 **Go 后端**：前端已编译进单个静态二进制，基于 `distroless` 镜像运行，没有 Node 运行时；默认使用 SQLite，也可以在第一页初始化时改选 PostgreSQL。

## 功能

- **服务与心跳监控**：HTTP、TCP、UDP、ICMP、DNS、TLS、WebSocket 与 Push 被动心跳，可附加 SSL 证书、域名到期与 DNS 检查
- **主机探针**：配套 Rust 探针 `polaris-agent`，采集 CPU、内存、磁盘、负载、网络，支持阈值告警与机器对比
- **AI 模型监控**：OpenAI Chat Completions / Responses、Anthropic Messages 与 Gemini 协议，支持从渠道导入模型
- **公开状态页**：监控页 `/`、机器页 `/servers`、AI 模型页 `/ai`，多主题、维护窗口、按域名绑定
- **多渠道告警**：Telegram、飞书、Slack、Discord、Webhook、Apprise、Server酱，消息支持 9 种语言
- **多架构镜像**：`linux/amd64`、`linux/arm64`

## 部署方式

本应用是**单容器**部署：主程序监听 `0.0.0.0:8080`，宿主机只发布到 `127.0.0.1`，由 1Panel 反向代理对外提供 HTTPS。

> 官方 `compose.yaml` 里的第二个容器 `updater` 只用于后台「立即更新」，它需要挂载 `/var/run/docker.sock`（等于把宿主机容器管理权交给 Web 应用）。本应用**不包含**该容器；升级请直接用 1Panel 的「重建 / 升级」。应用内点「立即更新」会提示没有更新服务，这是预期行为。

安装后按下面步骤完成初始化：

1. **建反向代理网站**：1Panel → 网站 → 反向代理 → 目标地址 `http://127.0.0.1:8080`，开启 HTTPS 证书（WebSocket 与 `X-Forwarded-Proto` 请保持默认传递）。
2. **打开初始化页面**：访问 `https://你的域名/setup`。
3. **填写初始化密钥**：
   - 如果安装时填了「初始化密钥」，直接用它；
   - 留空则从容器日志里取一次性密钥：

     ```bash
     docker logs <容器名> 2>&1 | grep setup_key
     ```

     容器名就是安装时填写的名称。未初始化时重启容器会重新生成密钥。
4. **选择数据库**：默认 SQLite；也可以选 PostgreSQL 并填入 1Panel 里数据库应用的连接串。选择结果会写入数据目录的 `database.json`（`0600`），里面可能有明文连接串，请随数据一起保护。
5. **创建管理员**，然后进入 `/admin` 配置监控、通知和公开页。

### 受信反向代理

反向代理后面要识别真实访客 IP（登录限流依赖它），需要把代理网段写进 `POLARIS_TRUSTED_PROXIES`。宿主机 `127.0.0.1` 的端口转发进入容器后，来源地址是 Docker 网桥地址（通常 `172.17.0.1` / `172.18.0.1`），所以默认值是 `127.0.0.0/8,::1/128,172.16.0.0/12`。

如果服务器的 `1panel-network` 使用 `10.x` 或 `192.168.x` 网段，请把安装表单里的这一项改成实际网段；不在列表里的直连请求会忽略转发头。

## 环境变量

安装表单只暴露端口、受信反向代理和可选的初始化密钥；容器内监听地址与数据目录固定：

| 变量 | 值 / 默认 | 说明 |
| --- | --- | --- |
| `PANEL_APP_PORT_HTTP` | `8080` | 宿主机回环端口，供反向代理使用 |
| `POLARIS_TRUSTED_PROXIES` | `127.0.0.0/8,::1/128,172.16.0.0/12` | 采信 `X-Forwarded-For` 的代理地址或 CIDR |
| `POLARIS_SETUP_KEY` | 空 | 可选的初始化密钥，留空时读取日志里的 `setup_key` |
| `POLARIS_ADDR` | `0.0.0.0:8080` | 容器内监听地址，固定 |
| `POLARIS_DATA_DIR` | `/data` | 数据目录，固定 |
| `POLARIS_TRUST_PROXY` | `true` | 按反向代理的 `X-Forwarded-Proto` 判断 HTTPS，固定 |

其余参数（并发数、PostgreSQL 连接串、外部认证、AI 密钥文件等）见 [Go 后端文档](https://github.com/XingLingQAQ/UptimePolaris/blob/main/backends/go/README.md)，需要时在 1Panel 应用的 `docker-compose.yml` 里追加后重建容器。

## 数据与升级

- `./data` 挂载到容器 `/data`，保存 SQLite 数据库（或 `database.json`）、主题、`ai-credential.key`、上传的图标等；升级或重建容器时请保留，不要执行 `docker compose down -v`。
- 镜像以 uid/gid `65532` 运行，`scripts/init.sh` 会在容器启动前创建并移交 `./data`；手动迁移数据目录后，记得重新执行 `chown -R 65532:65532 ./data`。
- 使用 PostgreSQL 时，数据库本身要单独备份，`/data` 里仍有主题与加密密钥，不能只备份数据库。
- 主机探针的安装与更新需要服务器能访问 GitHub；网络不通时 Agent 安装会失败，不影响监控本身。

## 项目地址

- 在线演示：<https://xinglingqaq.github.io/UptimePolaris/>
- GitHub：<https://github.com/XingLingQAQ/UptimePolaris>
- Go 后端文档：<https://github.com/XingLingQAQ/UptimePolaris/blob/main/backends/go/README.md>
- 主机探针：<https://github.com/XingLingQAQ/Polaris-Agent>
- 镜像：`ghcr.io/xinglingqaq/uptimepolaris:v0.3.1`
