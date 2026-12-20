#!/bin/bash
# 把 apps/<app>/<old_version>/ 重命名为 Compose 镜像 tag 对应的版本目录。
# 由 renovate-app-version.yml 调用：bash renovate-app-version.sh <app> <old_version> <new_version>
set -euo pipefail

app_name=$1
old_version=$2
new_version=$3

# Trim the "v" prefix if present
trimmed_version=${new_version/#"v"}

if [[ "$old_version" == "$trimmed_version" ]]; then
  echo "版本目录未变化: apps/$app_name/$old_version"
  exit 0
fi

old_dir="apps/$app_name/$old_version"
new_dir="apps/$app_name/$trimmed_version"

if [[ ! -d "$old_dir" ]]; then
  if [[ -d "$new_dir" ]]; then
    echo "目标目录已存在，跳过重复重命名: $new_dir"
    exit 0
  fi
  echo "旧版本目录不存在: $old_dir" >&2
  exit 1
fi

if [[ -e "$new_dir" ]]; then
  echo "目标目录已存在，无法重命名: $old_dir -> $new_dir" >&2
  exit 1
fi

echo "Renaming $old_dir to $new_dir"
mv "$old_dir" "$new_dir"
