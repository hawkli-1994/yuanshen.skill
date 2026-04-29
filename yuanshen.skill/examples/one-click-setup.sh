#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
apply=0

case "${1:---plan}" in
  --plan) apply=0 ;;
  --apply) apply=1 ;;
  -h|--help)
    printf 'usage: one-click-setup.sh [--plan|--apply]\n'
    exit 0
    ;;
  *) printf 'unknown argument: %s\n' "$1" >&2; exit 1 ;;
esac

apply_arg=""
[ "$apply" -eq 1 ] && apply_arg="--apply"

bash "${SCRIPT_DIR}/scripts/detect.sh"

if command -v apt-get >/dev/null 2>&1; then
  bash "${SCRIPT_DIR}/scripts/mirrors/apt.sh" ${apply_arg}
fi
if command -v python3 >/dev/null 2>&1 || command -v python >/dev/null 2>&1; then
  bash "${SCRIPT_DIR}/scripts/mirrors/pip.sh" ${apply_arg}
fi
if command -v npm >/dev/null 2>&1 || command -v yarn >/dev/null 2>&1 || command -v pnpm >/dev/null 2>&1; then
  bash "${SCRIPT_DIR}/scripts/mirrors/npm.sh" ${apply_arg}
fi
if command -v cargo >/dev/null 2>&1; then
  bash "${SCRIPT_DIR}/scripts/mirrors/cargo.sh" ${apply_arg}
fi
if command -v go >/dev/null 2>&1; then
  bash "${SCRIPT_DIR}/scripts/mirrors/go.sh" ${apply_arg}
fi
if command -v docker >/dev/null 2>&1; then
  bash "${SCRIPT_DIR}/scripts/mirrors/docker.sh" ${apply_arg}
fi
if command -v containerd >/dev/null 2>&1 || command -v ctr >/dev/null 2>&1; then
  bash "${SCRIPT_DIR}/scripts/mirrors/containerd.sh" ${apply_arg}
fi

bash "${SCRIPT_DIR}/scripts/mirrors/hf.sh" ${apply_arg}

if [ "$apply" -eq 0 ]; then
  printf '\nplan complete; rerun with --apply to modify configs\n'
fi
