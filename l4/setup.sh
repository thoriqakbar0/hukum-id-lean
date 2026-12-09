#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"

if [[ "$(uname -s)-$(uname -m)" != Linux-x86_64 ]]; then
  echo 'This toolchain pin targets Linux x86_64.' >&2
  exit 1
fi

# Official Legalese VSIX, build 114, upstream c0e72917f4db1bcbec533cdad3e029bf72c63977.
asset=l4-vscode-linux-x64-1.6.114.vsix
archive_sha=9d689010affc5e27b950940b07666ac97d33826b5d0c92086f46c7442f82e2ab
binary_sha=3e3ef0d03e118cb341645d2fcff65bb06f62dc7288591c5e9351c8318332e987
mkdir -p .toolchain
if [[ ! -x .toolchain/l4 ]] || ! sha256sum --check --status <<<"$binary_sha  .toolchain/l4"; then
  scratch="$(mktemp -d .toolchain/setup.XXXXXX)"
  trap 'rm -rf -- "$scratch"' EXIT
  curl -fLsS --retry 2 \
    "https://github.com/legalese/l4-ide/releases/download/l4-ide-build-114/$asset" \
    -o "$scratch/$asset"
  sha256sum --check <<<"$archive_sha  $scratch/$asset"
  unzip -p "$scratch/$asset" extension/bin/linux-x64/l4 > "$scratch/l4"
  sha256sum --check <<<"$binary_sha  $scratch/l4"
  chmod +x "$scratch/l4"
  mv -f -- "$scratch/l4" .toolchain/l4
fi
.toolchain/l4 --version
