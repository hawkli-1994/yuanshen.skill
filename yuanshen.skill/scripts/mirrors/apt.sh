#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "${SCRIPT_DIR}/../lib/common.sh"

apply=0
mirror="auto"
run_update=1

while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) apply=1 ;;
    --mirror) mirror="${2:-}"; shift ;;
    --no-update) run_update=0 ;;
    -h|--help)
      printf 'usage: apt.sh [--apply] [--mirror tuna|ustc|aliyun|tencent|huawei|auto] [--no-update]\n'
      exit 0
      ;;
    *) ys_die "unknown argument: $1" ;;
  esac
  shift
done

id="$(ys_os_field ID)"
codename="$(ys_os_field VERSION_CODENAME)"
[ -n "$id" ] || ys_die "cannot read /etc/os-release"

if [ "$mirror" = "auto" ]; then
  case "$(ys_cloud_provider 0.35)" in
    aliyun) mirror="aliyun" ;;
    tencent) mirror="tencent" ;;
    huawei*) mirror="huawei" ;;
    *) mirror="tuna" ;;
  esac
fi

case "$id:$mirror" in
  ubuntu:tuna) base="https://mirrors.tuna.tsinghua.edu.cn/ubuntu/" ;;
  ubuntu:ustc) base="https://mirrors.ustc.edu.cn/ubuntu/" ;;
  ubuntu:aliyun) base="https://mirrors.aliyun.com/ubuntu/" ;;
  ubuntu:tencent) base="https://mirrors.cloud.tencent.com/ubuntu/" ;;
  ubuntu:huawei) base="https://repo.huaweicloud.com/ubuntu/" ;;
  debian:tuna) base="https://mirrors.tuna.tsinghua.edu.cn/debian/" ;;
  debian:ustc) base="https://mirrors.ustc.edu.cn/debian/" ;;
  debian:aliyun) base="https://mirrors.aliyun.com/debian/" ;;
  debian:tencent) base="https://mirrors.cloud.tencent.com/debian/" ;;
  debian:huawei) base="https://repo.huaweicloud.com/debian/" ;;
  *) ys_die "unsupported os/mirror combination: $id/$mirror" ;;
esac

mapfile -t files < <(find /etc/apt -maxdepth 2 \( -name '*.list' -o -name '*.sources' \) -type f 2>/dev/null | sort)

printf 'apt mirror plan\n'
printf '  os: %s %s\n' "$id" "$codename"
printf '  mirror: %s\n' "$base"
printf '  files:\n'
if [ "${#files[@]}" -eq 0 ]; then
  printf '    create /etc/apt/sources.list.d/yuanshen.sources\n'
else
  printf '    %s\n' "${files[@]}"
fi

if [ "$apply" -ne 1 ]; then
  printf '\ndry-run only; rerun with --apply to modify files\n'
  exit 0
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

rewrite_sources_file() {
  local src="$1"
  awk -v base="$base" '
    /^[[:space:]]*#/ { print; next }
    /^URIs:[[:space:]]*/ { print "URIs: " base; next }
    /^(deb|deb-src)[[:space:]]/ {
      for (i = 1; i <= NF; i++) {
        if ($i ~ /^https?:\/\//) { $i = base; break }
      }
      print
      next
    }
    { print }
  ' "$src" >"$tmp"
  ys_backup_path "$src"
  ys_install_file "$tmp" "$src"
}

create_sources_file() {
  local dest="/etc/apt/sources.list.d/yuanshen.sources"
  if [ "$id" = "ubuntu" ]; then
    cat >"$tmp" <<EOF
Types: deb
URIs: ${base}
Suites: ${codename} ${codename}-updates ${codename}-backports ${codename}-security
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
EOF
  else
    cat >"$tmp" <<EOF
Types: deb
URIs: ${base}
Suites: ${codename} ${codename}-updates ${codename}-backports
Components: main contrib non-free non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
EOF
  fi
  ys_install_file "$tmp" "$dest"
}

if [ "${#files[@]}" -eq 0 ]; then
  create_sources_file
else
  for file in "${files[@]}"; do
    rewrite_sources_file "$file"
  done
fi

if [ "$run_update" -eq 1 ]; then
  ys_as_root apt-get update
fi

ys_log "apt mirror applied"

