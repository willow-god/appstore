#!/bin/bash
# ============================================================
# Umami Go 安装初始化
# ------------------------------------------------------------
# 1Panel 安装应用时会先执行 scripts/init.sh，再执行 docker compose up。
# go-umami 镜像以 uid/gid 10001 运行，TimescaleDB 镜像以 uid/gid 1000
# 的 postgres 用户运行；./data 下的绑定目录若由 Docker 自动创建会是
# root 属主，容器会因无法写入而启动失败。这里提前创建并移交属主。
# ============================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DATA_DIR="$APP_DIR/data"

mkdir -p "$DATA_DIR/umami" "$DATA_DIR/timescaledb"
chown -R 10001:10001 "$DATA_DIR/umami"
chown -R 1000:1000 "$DATA_DIR/timescaledb"

echo "✅ 已准备数据目录: $DATA_DIR/umami (10001:10001)、$DATA_DIR/timescaledb (1000:1000)"
