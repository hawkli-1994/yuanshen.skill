#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "${SCRIPT_DIR}/../lib/common.sh"

apply=0
global=0
endpoint="https://hf-mirror.com"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) apply=1 ;;
    --global) global=1 ;;
    --endpoint) endpoint="${2:-}"; shift ;;
    -h|--help)
      printf 'usage: hf.sh [--apply] [--global] [--endpoint URL]\n'
      exit 0
      ;;
    *) ys_die "unknown argument: $1" ;;
  esac
  shift
done

if [ "$global" -eq 1 ]; then
  dest="/etc/profile.d/yuanshen-huggingface.sh"
else
  dest="${HOME}/.config/yuanshen/huggingface.env"
fi

printf 'huggingface mirror plan\n'
printf '  file: %s\n' "$dest"
printf '  HF_ENDPOINT=%s\n' "$endpoint"

if [ "$apply" -ne 1 ]; then
  printf '\ndry-run only; rerun with --apply to write env file\n'
  exit 0
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
cat >"$tmp" <<EOF
export HF_ENDPOINT="${endpoint}"
EOF

if [ "$global" -eq 1 ]; then
  ys_backup_path "$dest"
  ys_install_file "$tmp" "$dest"
else
  mkdir -p "$(dirname "$dest")"
  ys_backup_path "$dest"
  install -m 0644 "$tmp" "$dest"
fi

printf 'load it with: source %s\n' "$dest"

