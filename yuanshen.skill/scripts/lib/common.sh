#!/usr/bin/env bash

set -euo pipefail

ys_log() {
  printf '[yuanshen] %s\n' "$*" >&2
}

ys_die() {
  printf '[yuanshen:error] %s\n' "$*" >&2
  exit 1
}

ys_have() {
  command -v "$1" >/dev/null 2>&1
}

ys_backup_dir() {
  if [ -z "${YUANSHEN_BACKUP_DIR:-}" ]; then
    YUANSHEN_BACKUP_DIR="${HOME}/.yuanshen-backup/$(date +%Y%m%d-%H%M%S)"
    export YUANSHEN_BACKUP_DIR
  fi
  printf '%s\n' "$YUANSHEN_BACKUP_DIR"
}

ys_as_root() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  elif ys_have sudo; then
    sudo "$@"
  else
    ys_die "need root privileges; rerun as root or install sudo"
  fi
}

ys_backup_path() {
  local src="$1"
  [ -e "$src" ] || return 0
  local root dest
  root="$(ys_backup_dir)"
  dest="${root}${src}"
  mkdir -p "$(dirname "$dest")"
  ys_as_root cp -a "$src" "$dest"
  printf '%s -> %s\n' "$src" "$dest" >>"${root}/MANIFEST"
  ys_log "backed up $src to $dest"
}

ys_install_file() {
  local tmp="$1"
  local dest="$2"
  ys_as_root mkdir -p "$(dirname "$dest")"
  ys_as_root install -m 0644 "$tmp" "$dest"
}

ys_cloud_provider() {
  local timeout="${1:-0.4}"
  if ys_have curl; then
    if curl -fsS --connect-timeout "$timeout" --max-time "$timeout" \
      -H Metadata:true \
      'http://100.100.100.200/latest/meta-data/instance-id' >/dev/null 2>&1; then
      printf 'aliyun\n'
      return 0
    fi
    if curl -fsS --connect-timeout "$timeout" --max-time "$timeout" \
      'http://metadata.tencentyun.com/latest/meta-data/instance-id' >/dev/null 2>&1; then
      printf 'tencent\n'
      return 0
    fi
    if curl -fsS --connect-timeout "$timeout" --max-time "$timeout" \
      -H Metadata:true \
      'http://169.254.169.254/openstack/latest/meta_data.json' >/dev/null 2>&1; then
      printf 'huawei-or-openstack\n'
      return 0
    fi
  fi
  printf 'unknown\n'
}

ys_os_field() {
  local key="$1"
  if [ -r /etc/os-release ]; then
    . /etc/os-release
    eval "printf '%s\n' \"\${${key}:-}\""
  fi
}

