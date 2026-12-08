#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 1 || -z $1 || $1 == -* ]]; then
    echo "Usage: bash tests/board.sh SSH_DESTINATION" >&2
    exit 2
fi

root=$(cd -- "$(dirname -- "$0")/.." && pwd)
app="$root/build/luckfox-ultra-w/app"
if [[ ! -s $app ]]; then
    echo "Build the luckfox-ultra-w preset first: $app is missing or empty" >&2
    exit 1
fi

output=$(mktemp)
trap 'rm -f -- "$output"' EXIT

# A single SSH session streams the binary unchanged and returns its exit status.
ssh -T -o StrictHostKeyChecking=yes -- "$1" '
    set -e
    printf "Device tree: " >&2
    tr -d "\000" </proc/device-tree/model >&2
    printf " | Kernel: " >&2
    uname -mr >&2
    dir=$(mktemp -d /tmp/luckfox-app.XXXXXX)
    trap '\''rm -rf "$dir"'\'' EXIT
    cat >"$dir/app"
    chmod 700 "$dir/app"
    "$dir/app"
' <"$app" >"$output"

if ! cmp -s "$root/tests/hello.stdout" "$output"; then
    echo "Unexpected board stdout:" >&2
    cat "$output" >&2
    exit 1
fi
cat "$output"
echo "Board test passed (stdout matched, exit 0)."
