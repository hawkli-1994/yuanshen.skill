#!/usr/bin/env bash

set -euo pipefail

apply=0
goproxy="https://goproxy.cn,direct"
gosumdb="sum.golang.google.cn"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) apply=1 ;;
    --goproxy) goproxy="${2:-}"; shift ;;
    --gosumdb) gosumdb="${2:-}"; shift ;;
    -h|--help)
      printf 'usage: go.sh [--apply] [--goproxy VALUE] [--gosumdb VALUE]\n'
      exit 0
      ;;
    *) printf 'unknown argument: %s\n' "$1" >&2; exit 1 ;;
  esac
  shift
done

printf 'go mirror plan\n'
printf '  GOPROXY=%s\n' "$goproxy"
printf '  GOSUMDB=%s\n' "$gosumdb"

if [ "$apply" -ne 1 ]; then
  printf '\ndry-run only; rerun with --apply to modify go env\n'
  exit 0
fi

command -v go >/dev/null 2>&1 || { printf 'go not installed\n' >&2; exit 1; }
go env -w GOPROXY="$goproxy"
go env -w GOSUMDB="$gosumdb"
go env GOPROXY GOSUMDB

