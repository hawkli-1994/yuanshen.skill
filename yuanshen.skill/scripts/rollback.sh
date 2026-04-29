#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
usage:
  rollback.sh --list
  rollback.sh --restore ~/.yuanshen-backup/<timestamp>
EOF
}

if [ "${1:-}" = "--list" ]; then
  find "${HOME}/.yuanshen-backup" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort
  exit 0
fi

if [ "${1:-}" != "--restore" ] || [ -z "${2:-}" ]; then
  usage
  exit 1
fi

backup_dir="$2"
[ -d "$backup_dir" ] || { printf 'backup dir not found: %s\n' "$backup_dir" >&2; exit 1; }

if [ "$(id -u)" -eq 0 ]; then
  SUDO=
elif command -v sudo >/dev/null 2>&1; then
  SUDO=sudo
else
  printf 'need root privileges; rerun as root or install sudo\n' >&2
  exit 1
fi

for top in etc usr var; do
  if [ -e "${backup_dir}/${top}" ]; then
    $SUDO cp -a "${backup_dir}/${top}/." "/${top}/"
  fi
done

if [ -e "${backup_dir}${HOME}" ]; then
  cp -a "${backup_dir}${HOME}/." "${HOME}/"
fi

printf 'restored from %s\n' "$backup_dir"

