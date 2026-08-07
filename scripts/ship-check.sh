#!/usr/bin/env bash
# One command that answers: is this build shippable on the automated invariants?
# The human half lives in .planning/PRE-SHIP-CHECKLIST.md — this script does not
# and cannot judge those.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# Clear stale logs so a failed tee (e.g. permissions) can't leave a prior
# run's clean-looking output on disk for the grep checks below to read.
rm -f /tmp/tithe-ios-tests.log /tmp/tithe-backend-tests.log /tmp/tithe-release-build.log

# iPhone 17, deliberately. The founder runs the app on iPhone 17 Pro; a running
# app instance holds the Firestore LevelDB lock and crashes a concurrent test run.
SIMULATOR="${TITHE_SIM:-iPhone 17}"
DEST="platform=iOS Simulator,name=$SIMULATOR"

FAILED=0
note() { printf '\n=== %s ===\n' "$1"; }
fail() { printf '  FAIL: %s\n' "$1"; FAILED=1; }

note "iOS tests ($SIMULATOR)"
xcodebuild test -scheme Tithe -destination "$DEST" 2>&1 | tee /tmp/tithe-ios-tests.log | grep -E "Executed [0-9]+ tests, with" | tail -2
ios_status="${PIPESTATUS[0]}"
if [ "$ios_status" -ne 0 ] || ! grep -qE "Executed [0-9]+ tests, with .*and 0 failures" /tmp/tithe-ios-tests.log; then
  fail "iOS tests did not report a clean run"
fi
grep -E "error: " /tmp/tithe-ios-tests.log | head -5  # informational only — does not affect the verdict

note "Backend tests"
(cd backend/functions && npm test --silent) 2>&1 | tee /tmp/tithe-backend-tests.log | tail -5
if ! grep -qE "Tests:.*[0-9]+ passed" /tmp/tithe-backend-tests.log || grep -qE "[0-9]+ failed" /tmp/tithe-backend-tests.log; then
  fail "backend tests did not report a clean run"
fi

note "Release build"
xcodebuild build -scheme Tithe -configuration Release -destination "$DEST" -quiet 2>&1 | tee /tmp/tithe-release-build.log | grep -E "error: " | head -5
build_status="${PIPESTATUS[0]}"
if [ "$build_status" -ne 0 ] || grep -qE "error: " /tmp/tithe-release-build.log; then
  fail "release build has errors"
fi

note "VERDICT"
if [ "$FAILED" -eq 0 ]; then
  echo "PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md."
  exit 0
else
  echo "FAIL — do not ship. See failures above."
  exit 1
fi
