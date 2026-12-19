#!/bin/bash
# ============================================================
# qingyu-certdns（清羽证书）安装初始化
# ------------------------------------------------------------
# 1Panel 安装应用时会先执行 scripts/init.sh，再执行 docker compose up。
# 镜像以 uid/gid 10001 的非 root 用户运行，而 ./data 绑定目录若由 Docker
# 自动创建会是 root 属主，PocketBase 写 pb_data 时会报权限错误。
# 这里在容器启动前预创建 data 目录并把属主交给 uid/gid 10001。
# ============================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DATA_DIR="$APP_DIR/data"

mkdir -p "$DATA_DIR"
chown -R 10001:10001 "$DATA_DIR"

echo "✅ 已准备数据目录: $DATA_DIR (uid/gid 10001)"
