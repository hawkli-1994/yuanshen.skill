#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "${SCRIPT_DIR}/../lib/common.sh"

apply=0
index_url="https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) apply=1 ;;
    --index-url) index_url="${2:-}"; shift ;;
    -h|--help)
      printf 'usage: pip.sh [--apply] [--index-url URL]\n'
      exit 0
      ;;
    *) ys_die "unknown argument: $1" ;;
  esac
  shift
done

host="$(printf '%s\n' "$index_url" | sed -E 's#^https?://([^/]+)/?.*#\1#')"
dest="${HOME}/.config/pip/pip.conf"

printf 'pip mirror plan\n'
printf '  file: %s\n' "$dest"
printf '  index-url: %s\n' "$index_url"

if [ "$apply" -ne 1 ]; then
  printf '\ndry-run only; rerun with --apply to modify files\n'
  exit 0
fi

mkdir -p "$(dirname "$dest")"
ys_backup_path "$dest"
cat >"$dest" <<EOF
[global]
index-url = ${index_url}
trusted-host = ${host}
timeout = 60
EOF

if ys_have python3; then
  python3 -m pip config list || true
elif ys_have python; then
  python -m pip config list || true
fi

