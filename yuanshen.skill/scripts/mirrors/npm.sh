#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "${SCRIPT_DIR}/../lib/common.sh"

apply=0
registry="https://registry.npmmirror.com/"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) apply=1 ;;
    --registry) registry="${2:-}"; shift ;;
    -h|--help)
      printf 'usage: npm.sh [--apply] [--registry URL]\n'
      exit 0
      ;;
    *) ys_die "unknown argument: $1" ;;
  esac
  shift
done

printf 'node package manager mirror plan\n'
printf '  registry: %s\n' "$registry"
for tool in npm yarn pnpm; do
  ys_have "$tool" && printf '  configure: %s\n' "$tool"
done

if [ "$apply" -ne 1 ]; then
  printf '\ndry-run only; rerun with --apply to modify files\n'
  exit 0
fi

ys_backup_path "${HOME}/.npmrc"

if ys_have npm; then
  npm config set registry "$registry"
fi
if ys_have yarn; then
  yarn config set registry "$registry" || true
fi
if ys_have pnpm; then
  pnpm config set registry "$registry"
fi

