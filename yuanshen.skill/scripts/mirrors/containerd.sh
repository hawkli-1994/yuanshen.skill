#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "${SCRIPT_DIR}/../lib/common.sh"

apply=0
mirror="https://docker.mirrors.ustc.edu.cn"
config="/etc/containerd/config.toml"
hosts="/etc/containerd/certs.d/docker.io/hosts.toml"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) apply=1 ;;
    --mirror) mirror="${2:-}"; shift ;;
    -h|--help)
      printf 'usage: containerd.sh [--apply] [--mirror URL]\n'
      exit 0
      ;;
    *) ys_die "unknown argument: $1" ;;
  esac
  shift
done

printf 'containerd mirror plan\n'
printf '  hosts.toml: %s\n' "$hosts"
printf '  mirror: %s\n' "$mirror"
printf '  config_path: /etc/containerd/certs.d\n'
printf '  restart: containerd service if systemctl is available\n'

if [ "$apply" -ne 1 ]; then
  printf '\ndry-run only; rerun with --apply to modify files\n'
  exit 0
fi

ys_backup_path "$hosts"
ys_backup_path "$config"

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
cat >"$tmp" <<EOF
server = "https://registry-1.docker.io"

[host."${mirror}"]
  capabilities = ["pull", "resolve"]
EOF
ys_install_file "$tmp" "$hosts"

if [ -f "$config" ] && ! grep -q 'config_path *= *"/etc/containerd/certs.d"' "$config"; then
  ys_log "config.toml exists but config_path was not patched automatically"
  ys_log "ensure CRI registry config_path points to /etc/containerd/certs.d"
fi

if ys_have systemctl; then
  ys_as_root systemctl restart containerd || ys_log "containerd restart failed; inspect journalctl -u containerd"
fi

