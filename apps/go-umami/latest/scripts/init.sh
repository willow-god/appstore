#!/bin/bash
# ============================================================
# Umami Go 安装初始化
# ------------------------------------------------------------
# 1Panel 安装应用时会先执行 scripts/init.sh，再执行 docker compose up。
# go-umami 镜像以 uid/gid 10001 运行，./data 若由 Docker 自动创建
# 会是 root 属主，写入事件环形 WAL 时会报权限错误。
# 这里在容器启动前预创建数据目录并移交属主。
# ============================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DATA_DIR="$APP_DIR/data"

mkdir -p "$DATA_DIR"
chown -R 10001:10001 "$DATA_DIR"

echo "✅ 已准备数据目录: $DATA_DIR (uid/gid 10001)"
