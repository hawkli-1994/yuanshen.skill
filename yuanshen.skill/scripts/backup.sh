#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
. "${SCRIPT_DIR}/lib/common.sh"

if [ "$#" -lt 1 ]; then
  ys_die "usage: backup.sh <path> [path...]"
fi

for path in "$@"; do
  ys_backup_path "$path"
done

ys_log "backup dir: $(ys_backup_dir)"

