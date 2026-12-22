#!/usr/bin/env bash
set -euo pipefail
installer="$(cd "$(dirname "$0")" && pwd)/install.sh"
export RUNNER_TEMP
RUNNER_TEMP=$(mktemp -d)
trap 'rm -rf -- "$RUNNER_TEMP"' EXIT
cd "$RUNNER_TEMP"
export GITHUB_PATH="$RUNNER_TEMP/paths"
echo '1.4.5+absolute.2' > .bun-version
bash "$installer"
bin=$(cat "$GITHUB_PATH")
[[ $("$bin/bun" --version) == '1.4.5+absolute.2' && "$bin/bunx" -ef "$bin/bun" ]]
# A damaged download must fail before publishing a path to later steps.
curl() { printf 'bad archive' >bun.zip; }
export -f curl
if bash "$installer"; then exit 1; fi
echo '1.4.2' > .bun-version
if bash "$installer"; then exit 1; fi
[[ $(wc -l < "$GITHUB_PATH") == 1 ]]
