#!/bin/bash
# ============================================================
# Uptime Polaris 安装初始化
# ------------------------------------------------------------
# 1Panel 安装应用时会先执行 scripts/init.sh，再执行 docker compose up。
# 镜像基于 distroless，以非特权用户 uid/gid 65532 运行，数据目录要能
# 由它写入（SQLite、主题、AI 凭据密钥）。./data 若由 Docker 自动创建
# 会是 root 属主，应用无法写入；这里在容器启动前创建并移交属主。
# ============================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DATA_DIR="$APP_DIR/data"

mkdir -p "$DATA_DIR"
chmod 700 "$DATA_DIR"
chown -R 65532:65532 "$DATA_DIR"

echo "✅ 已准备数据目录: $DATA_DIR (uid/gid 65532, 权限 0700)"
