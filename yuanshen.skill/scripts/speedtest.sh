#!/usr/bin/env bash

set -euo pipefail

URLS=(
  "https://mirrors.tuna.tsinghua.edu.cn/"
  "https://mirrors.ustc.edu.cn/"
  "https://mirrors.aliyun.com/"
  "https://mirrors.cloud.tencent.com/"
  "https://repo.huaweicloud.com/"
  "https://registry.npmmirror.com/"
  "https://rsproxy.cn/"
  "https://goproxy.cn/"
  "https://hf-mirror.com/"
)

if ! command -v curl >/dev/null 2>&1; then
  printf 'curl is required for speedtest\n' >&2
  exit 1
fi

printf '%-46s %10s %s\n' 'url' 'seconds' 'status'
for url in "${URLS[@]}"; do
  result="$(curl -o /dev/null -sS -L --connect-timeout 3 --max-time 8 -w '%{time_total} %{http_code}' "$url" 2>/dev/null || true)"
  if [ -z "$result" ]; then
    printf '%-46s %10s %s\n' "$url" '-' 'failed'
  else
    printf '%-46s %10s %s\n' "$url" ${result}
  fi
done

