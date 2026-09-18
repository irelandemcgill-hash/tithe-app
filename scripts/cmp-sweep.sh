#!/bin/bash
# usage: scripts/cmp-sweep.sh <baseDir> <headDir>   exit 0 iff every stable node is byte-identical
set -u
B=${1:?base}; H=${2:?head}; HERE="$(cd "$(dirname "$0")" && pwd)"
fail=0; same=0; unstable=0
for f in "$B"/*.png; do
  n=$(basename "$f" .png)
  if grep -qx "$n" "$HERE/capture-sweep.unstable" 2>/dev/null; then echo "UNSTABLE  $n (judge by diff bands)"; unstable=$((unstable+1)); continue; fi
  if cmp -s "$f" "$H/$n.png"; then echo "IDENTICAL $n"; same=$((same+1)); else echo "DIFFERS   $n"; fail=$((fail+1)); fi
done
echo "identical $same · differs $fail · unstable $unstable"
[ $fail -eq 0 ]
