#!/bin/bash
# ============================================================
# Cap 安装初始化
# ------------------------------------------------------------
# 1Panel 安装应用时会先执行 scripts/init.sh，再执行 docker compose up。
# Cap 镜像以 UID 1000 的 bun 用户运行，./data/cap 若由 Docker 自动创建
# 会是 root 属主，DuckDB 写事件文件或下载 IP 库时会报权限错误。
# 这里在容器启动前预创建数据目录并移交属主。
# ============================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
CAP_DATA_DIR="$APP_DIR/data/cap"
VALKEY_DATA_DIR="$APP_DIR/data/valkey"

mkdir -p "$CAP_DATA_DIR" "$VALKEY_DATA_DIR"
chown -R 1000:1000 "$CAP_DATA_DIR"

echo "✅ 已准备数据目录: $CAP_DATA_DIR (uid/gid 1000)、$VALKEY_DATA_DIR"
