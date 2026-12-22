#!/usr/bin/env bash
set -euo pipefail
version='1.4.5+absolute.2'
digest='1c92d87ef0a1644f0b388d5c50bdc00ff634328ed1623e5b1e7b6af9be421d3d'
if [[ $(uname -sm) != 'Linux x86_64' || ! -f .bun-version || $(cat .bun-version) != "$version" ]]; then
  echo "Expected Linux x64 and a .bun-version pin of $version" >&2
  exit 1
fi
dir=$(mktemp -d "${RUNNER_TEMP:?}/absolute-bun.XXXXXXXX")
cd "$dir"
curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
  --retry 3 --max-time 120 --output bun.zip \
  "https://github.com/absolutejs/patched-bun/releases/download/bun-v1.4.5%2Babsolute.2/bun-linux-x64.zip"
printf '%s  bun.zip\n' "$digest" | sha256sum --check -
unzip -p bun.zip bun-linux-x64/bun > bun
chmod 755 bun
[[ $(./bun --version) == "$version" ]]
ln -s bun bunx
echo "$dir" >> "${GITHUB_PATH:?}"
echo "Installed Bun $version"
