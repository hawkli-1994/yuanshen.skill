#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "${SCRIPT_DIR}/../lib/common.sh"

apply=0
mirror="https://docker.mirrors.ustc.edu.cn/"
dest="/etc/docker/daemon.json"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) apply=1 ;;
    --mirror) mirror="${2:-}"; shift ;;
    -h|--help)
      printf 'usage: docker.sh [--apply] [--mirror URL]\n'
      exit 0
      ;;
    *) ys_die "unknown argument: $1" ;;
  esac
  shift
done

printf 'docker mirror plan\n'
printf '  file: %s\n' "$dest"
printf '  registry mirror: %s\n' "$mirror"
printf '  restart: docker service if systemctl is available\n'

if [ "$apply" -ne 1 ]; then
  printf '\ndry-run only; rerun with --apply to modify files\n'
  exit 0
fi

ys_backup_path "$dest"
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

if ys_have python3; then
  python3 - "$dest" "$mirror" >"$tmp" <<'PY'
import json
import sys
from pathlib import Path

path = Path(sys.argv[1])
mirror = sys.argv[2]
data = {}
if path.exists() and path.read_text().strip():
    data = json.loads(path.read_text())
mirrors = data.setdefault("registry-mirrors", [])
if mirror not in mirrors:
    mirrors.insert(0, mirror)
print(json.dumps(data, indent=2, ensure_ascii=False))
PY
else
  [ ! -e "$dest" ] || ys_die "python3 is required to safely merge existing daemon.json"
  printf '{\n  "registry-mirrors": ["%s"]\n}\n' "$mirror" >"$tmp"
fi

ys_install_file "$tmp" "$dest"

if ys_have systemctl; then
  ys_as_root systemctl restart docker || ys_log "docker restart failed; inspect journalctl -u docker"
fi

if ys_have docker; then
  docker info 2>/dev/null | sed -n '/Registry Mirrors/,+8p' || true
fi

