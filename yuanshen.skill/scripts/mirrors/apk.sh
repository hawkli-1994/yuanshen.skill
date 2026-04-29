#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "${SCRIPT_DIR}/../lib/common.sh"

apply=0
mirror="https://mirrors.tuna.tsinghua.edu.cn/alpine"
dest="/etc/apk/repositories"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) apply=1 ;;
    --mirror) mirror="${2:-}"; shift ;;
    -h|--help)
      printf 'usage: apk.sh [--apply] [--mirror URL]\n'
      exit 0
      ;;
    *) ys_die "unknown argument: $1" ;;
  esac
  shift
done

[ -r /etc/alpine-release ] || ys_die "not an Alpine system"
version="$(cut -d. -f1,2 /etc/alpine-release)"

printf 'apk mirror plan\n'
printf '  file: %s\n' "$dest"
printf '  mirror: %s\n' "$mirror"
printf '  version: v%s\n' "$version"

if [ "$apply" -ne 1 ]; then
  printf '\ndry-run only; rerun with --apply to modify files\n'
  exit 0
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
cat >"$tmp" <<EOF
${mirror}/v${version}/main
${mirror}/v${version}/community
EOF
ys_backup_path "$dest"
ys_install_file "$tmp" "$dest"
ys_as_root apk update

