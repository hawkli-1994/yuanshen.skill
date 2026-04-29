#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
. "${SCRIPT_DIR}/lib/common.sh"

printf '== Yuanshen detect ==\n'
printf 'os.id=%s\n' "$(ys_os_field ID)"
printf 'os.version_id=%s\n' "$(ys_os_field VERSION_ID)"
printf 'os.codename=%s\n' "$(ys_os_field VERSION_CODENAME)"
printf 'arch=%s\n' "$(uname -m)"
printf 'kernel=%s\n' "$(uname -sr)"
printf 'cloud=%s\n' "$(ys_cloud_provider 0.35)"

printf '\n== tools ==\n'
for tool in apt-get pip pip3 python python3 npm yarn pnpm cargo rustup go docker containerd ctr conda mamba apk git curl wget; do
  if ys_have "$tool"; then
    printf '%-10s %s\n' "$tool" "$(command -v "$tool")"
  fi
done

printf '\n== config files ==\n'
for path in \
  /etc/apt/sources.list \
  /etc/apt/sources.list.d/ubuntu.sources \
  "${HOME}/.config/pip/pip.conf" \
  "${HOME}/.pip/pip.conf" \
  "${HOME}/.npmrc" \
  "${HOME}/.cargo/config.toml" \
  /etc/docker/daemon.json \
  /etc/containerd/config.toml \
  /etc/apk/repositories; do
  if [ -e "$path" ]; then
    printf 'exists %s\n' "$path"
  fi
done

printf '\n== suggested next steps ==\n'
printf '1. Review installed tools above.\n'
printf '2. Run scripts/speedtest.sh if mirror choice is unclear.\n'
printf '3. Apply only needed mirror scripts with --apply.\n'

