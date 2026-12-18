#!/usr/bin/env bash
# Requires an existing Linux client and local, authorized tests.7z fixtures.
set -euo pipefail
cd "$(dirname "$0")/../.."
client=${1:?pass the path to the Linux otclient executable}
archive_tool=${2:-7z}
work=$(mktemp -d)
echo "Isolated test directory: $work"
cp -r init.lua data layouts mods modules "$work/"
cp "$client" "$work/otclient"
"$archive_tool" x tests.7z records/860.record 'data/things/860/*' -aoa -o"$work" >/dev/null
test -s "$work/records/860.record"
test -s "$work/data/things/860/Tibia.spr"
for target in desktop mobile; do
  cp "ci/tests/$target.lua" "$work/test.lua"
  (
    cd "$work"
    mkdir "$target"
    flags=()
    if [[ $target == mobile ]]; then flags=(-mobile); fi
    export HOME="$work/$target" LIBGL_ALWAYS_SOFTWARE=1
    timeout 60 xvfb-run -a ./otclient "${flags[@]}" --test > "$target.log" 2>&1 || {
      code=$?
      tail -30 "$target.log"
      exit "$code"
    }
    grep -F '[TEST] Starting test:' "$target.log"
    grep -F '[TEST] Finished tests.' "$target.log"
  )
done
