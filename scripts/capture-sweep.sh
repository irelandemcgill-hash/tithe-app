#!/bin/bash
# Capture every DebugScreenRouter fixture node (-titheScreen <node>) into <outdir>.
# usage: scripts/capture-sweep.sh <outdir>
set -u
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
UDID=21BBED78-8619-4DEC-863D-BC0822AC0764
BUNDLE=com.takeyourtithe.tithe
APP="$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p3/Build/Products/Debug-iphonesimulator/Tithe.app"
OUT=${1:?outdir}; mkdir -p "$OUT"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
NODES=$(python3 - "$ROOT/Tithe/Debug/DebugScreenRouter.swift" <<'PY'
import re,sys
src=open(sys.argv[1]).read()
m=re.search(r'enum ScreenNode: String, CaseIterable \{(.*?)\n\s*(?:var|static|func|init|//\s*MARK|\})', src, re.S)
names=re.findall(r'\b([a-z][A-Za-z0-9]*)\b', ' '.join(l for l in m.group(1).splitlines() if not l.strip().startswith('//')))
names=[n for n in names if n!='case']
assert len(names)==len(set(names)), "duplicate node"
print('\n'.join(names))
PY
)
COUNT=$(echo "$NODES" | wc -l | tr -d ' ')
# Task 0 (2026-09-18) found the enum at 104 cases, not the 100 this check originally
# expected: commit c22c647 (2026-09-09, "plan 1b") added permissionsNotifications /
# permissionsHealth / permissionsDone / permissionsDenied on top of the prior 100,
# and DebugScreenRouter.swift's own header comment ("100 entries... Generated
# 2026-09-02") was never updated to match. Verified independently against the
# resolve() switch (104 cases, no gaps, no duplicates) before changing this number —
# see task-0-report.md. Update this number only if the enum really changes again.
[ "$COUNT" -eq 104 ] || { echo "expected 104 ScreenNode cases, parsed $COUNT — update this number only if the enum really changed"; exit 2; }
xcrun simctl boot $UDID 2>/dev/null
xcrun simctl status_bar $UDID override --time 9:41 --cellularBars 4 --batteryState charged --batteryLevel 100
xcrun simctl terminate $UDID $BUNDLE 2>/dev/null; xcrun simctl uninstall $UDID $BUNDLE 2>/dev/null
xcrun simctl install $UDID "$APP" || { echo "install failed: $APP"; exit 3; }
# A sweep is only a gate if every node really rendered: a failed launch would otherwise
# screenshot whatever was on screen, identically in two sweeps (Task 0 review, 2026-09-18).
rm -f "$OUT/.sweep-ok"; failed=0
for n in $NODES; do
  if ! SIMCTL_CHILD_TITHE_SESSION_PHASE=idle xcrun simctl launch --terminate-running-process $UDID $BUNDLE --args -titheScreen "$n" >/dev/null; then
    echo "FAILED $n (launch)"; rm -f "$OUT/$n.png"; failed=$((failed+1)); continue
  fi
  sleep 5
  if xcrun simctl io $UDID screenshot --type=png "$OUT/$n.png" >/dev/null 2>&1; then echo "captured $n"; else echo "FAILED $n (screenshot)"; failed=$((failed+1)); fi
done
[ $failed -eq 0 ] || { echo "$failed node(s) FAILED — this sweep is not a gate"; exit 1; }
echo "$COUNT" > "$OUT/.sweep-ok"   # cmp-sweep.sh refuses a directory without this marker
