#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "${SCRIPT_DIR}/../lib/common.sh"

apply=0
dest="${HOME}/.cargo/config.toml"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) apply=1 ;;
    -h|--help)
      printf 'usage: cargo.sh [--apply]\n'
      exit 0
      ;;
    *) ys_die "unknown argument: $1" ;;
  esac
  shift
done

printf 'cargo mirror plan\n'
printf '  file: %s\n' "$dest"
printf '  source: RsProxy sparse index\n'

if [ "$apply" -ne 1 ]; then
  printf '\ndry-run only; rerun with --apply to modify files\n'
  exit 0
fi

mkdir -p "$(dirname "$dest")"
ys_backup_path "$dest"
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

if [ -f "$dest" ]; then
  sed '/# yuanshen begin/,/# yuanshen end/d' "$dest" >"$tmp"
else
  : >"$tmp"
fi

cat >>"$tmp" <<'EOF'

# yuanshen begin
[source.crates-io]
replace-with = 'rsproxy-sparse'

[source.rsproxy]
registry = "https://rsproxy.cn/crates.io-index"

[source.rsproxy-sparse]
registry = "sparse+https://rsproxy.cn/index/"

[registries.rsproxy]
index = "https://rsproxy.cn/crates.io-index"

[registries.rsproxy-sparse]
index = "sparse+https://rsproxy.cn/index/"

[net]
git-fetch-with-cli = true
# yuanshen end
EOF

install -m 0644 "$tmp" "$dest"

