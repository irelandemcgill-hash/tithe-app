#!/bin/bash
# usage: scripts/cmp-sweep.sh <baseDir> <headDir>   exit 0 iff every stable node is byte-identical
set -u
B=${1:?base}; H=${2:?head}; HERE="$(cd "$(dirname "$0")" && pwd)"
# Both sides must be COMPLETE sweeps of the same node set: a node missing from both would
# otherwise never be compared and the gate would pass (Task 0 review, 2026-09-18).
for d in "$B" "$H"; do [ -s "$d/.sweep-ok" ] || { echo "$d is not a complete sweep (no .sweep-ok; capture-sweep.sh writes it only when every node captured)"; exit 2; }; done
[ "$(cat "$B/.sweep-ok")" = "$(cat "$H/.sweep-ok")" ] || { echo "node counts differ: base $(cat "$B/.sweep-ok"), head $(cat "$H/.sweep-ok") — re-capture the base"; exit 2; }
if ! diff <(cd "$B" && ls *.png) <(cd "$H" && ls *.png) >/dev/null; then echo "the two sweeps hold different node sets:"; diff <(cd "$B" && ls *.png) <(cd "$H" && ls *.png); exit 2; fi
[ "$(ls "$B"/*.png | wc -l | tr -d ' ')" = "$(cat "$B/.sweep-ok")" ] || { echo "base holds a different number of PNGs than its marker says"; exit 2; }
fail=0; same=0; unstable=0
for f in "$B"/*.png; do
  n=$(basename "$f" .png)
  if grep -qx "$n" "$HERE/capture-sweep.unstable" 2>/dev/null; then echo "UNSTABLE  $n (judge by diff bands)"; unstable=$((unstable+1)); continue; fi
  if cmp -s "$f" "$H/$n.png"; then echo "IDENTICAL $n"; same=$((same+1)); else echo "DIFFERS   $n"; fail=$((fail+1)); fi
done
echo "identical $same · differs $fail · unstable $unstable"
[ $fail -eq 0 ]
