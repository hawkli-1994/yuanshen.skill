#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "${SCRIPT_DIR}/../lib/common.sh"

apply=0
dest="${HOME}/.condarc"
base="https://mirrors.tuna.tsinghua.edu.cn/anaconda"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) apply=1 ;;
    --base-url) base="${2:-}"; shift ;;
    -h|--help)
      printf 'usage: conda.sh [--apply] [--base-url URL]\n'
      exit 0
      ;;
    *) ys_die "unknown argument: $1" ;;
  esac
  shift
done

printf 'conda mirror plan\n'
printf '  file: %s\n' "$dest"
printf '  base: %s\n' "$base"

if [ "$apply" -ne 1 ]; then
  printf '\ndry-run only; rerun with --apply to modify files\n'
  exit 0
fi

ys_backup_path "$dest"
cat >"$dest" <<EOF
channels:
  - defaults
show_channel_urls: true
default_channels:
  - ${base}/pkgs/main
  - ${base}/pkgs/r
  - ${base}/pkgs/msys2
custom_channels:
  conda-forge: ${base}/cloud
  pytorch: ${base}/cloud
  nvidia: ${base}/cloud
EOF

