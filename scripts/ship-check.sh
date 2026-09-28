#!/usr/bin/env bash
# One command that answers: is this build shippable on the automated invariants?
# The human half lives in .planning/PRE-SHIP-CHECKLIST.md — this script does not
# and cannot judge those.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# Clear stale logs so a failed tee (e.g. permissions) can't leave a prior
# run's clean-looking output on disk for the grep checks below to read.
# Per-run log paths: concurrent gates once clobbered each other via fixed
# /tmp names (2026-08-12 incident). The gate lock serializes runs; unique
# paths make even a lock violation non-destructive.
LOG_IOS="/tmp/tithe-$$-ios-tests.log"
LOG_BACKEND="/tmp/tithe-$$-backend-tests.log"
LOG_RELEASE="/tmp/tithe-$$-release-build.log"
rm -f "$LOG_IOS" "$LOG_BACKEND" "$LOG_RELEASE"

# iPhone 17, deliberately. The founder runs the app on iPhone 17 Pro; a running
# app instance holds the Firestore LevelDB lock and crashes a concurrent test run.
SIMULATOR="${TITHE_SIM:-iPhone 17}"
DEST="platform=iOS Simulator,name=$SIMULATOR"

# A dedicated DerivedData, deliberately NOT Xcode's default for this checkout.
# 2026-08-09: the default instance served phantom "There is no XCFramework found"
# errors on incremental Release builds — files verifiably on disk, XCBBuildService
# state poisoned by a day of concurrent worktree builds and mid-build kills, and
# the poison survived full DerivedData deletion because daemon/global state is
# keyed to the path. A cold-then-incremental probe in an isolated path was green
# both times. Isolating the gate from the GUI's instance costs one cold build the
# first time and removes the shared-state failure class permanently. CI is
# unaffected (fresh runner either way). Override with TITHE_DD if needed.
DERIVED_DATA="${TITHE_DD:-$HOME/Library/Developer/Xcode/DerivedData/tithe-shipcheck}"
# COMPILATION_CACHE_ENABLE_CACHING=NO: -derivedDataPath does NOT isolate the
# shared compilation cache — a concurrent worktree's uncommitted sources poisoned
# a gate with symbols that exist nowhere in the gated tree (2026-08-13 incident:
# 554/5 false FAIL citing a sibling lane's file). Hermetic verdicts require it.
XCB=(-derivedDataPath "$DERIVED_DATA" COMPILATION_CACHE_ENABLE_CACHING=NO)

# Test-count floors.
#
# A suite that runs nothing reports "Executed 0 tests, with 0 failures" — a line
# that looks clean and proves nothing. That state is reachable by accident: a
# scheme's TestAction entry flipped to skipped="YES", a stray -only-testing left
# in a command, a future .xctestplan that omits a target, a jest config whose
# testMatch stops matching. This lane exists *because* a green suite once proved
# nothing, so the gate refuses a suite that quietly shrank.
#
# These are FLOORS, not exact counts. Adding tests never requires editing this
# script; removing them fails loudly and forces a deliberate decision. Lower a
# floor only in the same commit that deletes the tests, and say why.
#
# Known limit: xctest's "Executed N tests" counts XCTSkip-ped tests in N, so the
# iOS floor catches tests that were never *scheduled* — not a test that skips
# itself at runtime. That case shows up in the "with K tests skipped" clause the
# summary line prints alongside the count.
# TEST-COUNT FLOOR HISTORY: scripts/ship-check-history.md
#
# Every floor bump since 2026-08-09 — the entry that raised each number, the
# tests it counted, and the measured xcresulttool total — used to live here as
# ~1545 lines of append-only comment above and below these two assignments. It
# was moved out on 2026-09-07 (Part 1 whole-branch review, MEDIUM-5): at 1682
# lines this file was one of the two real conflicts in the C4 merge, and the
# conflict region was prose, not script. The history is append-only and read by
# humans, so it belongs in a document; the script keeps the numbers it executes.
#
# The floors are unchanged by that move, and so is every step, threshold and
# check below. Bump a floor the same way as before — measure with
# `xcrun xcresulttool get test-results summary`, change the number here, and
# append the entry to ship-check-history.md in that same commit. Lower one only
# in the commit that deletes the tests, and say why, there.
#
# CORRECTED 2026-09-16 (fix plan A, whole-plan fix wave, ruling W-4). This said
# the bump goes in "its own `chore(gate):` commit", and the history had already
# stopped doing that: the last several entries carry the bump in the plan's
# CLOSE-OUT DOCS commit instead. That is the STANDING EXCEPTION, not a drift —
# a plan measures its own suite at the end, and splitting the number away from
# the report that justifies it is how a floor and its evidence lose each other.
# So: a floor bump rides EITHER its own `chore(gate):` commit or the close-out
# docs commit of the plan that measured it, and either way the
# ship-check-history.md entry lands in the SAME commit as the number. Nothing
# else changed; a bump still needs a measurement, never an estimate.
MIN_IOS_TESTS=2786
MIN_BACKEND_TESTS=153

FAILED=0
note() { printf '\n=== %s ===\n' "$1"; }
fail() { printf '  FAIL: %s\n' "$1"; FAILED=1; }

note "iOS tests ($SIMULATOR)"
xcodebuild test -scheme Tithe -destination "$DEST" "${XCB[@]}" 2>&1 | tee "$LOG_IOS" | grep -E "Executed [0-9]+ tests, with" | tail -2
ios_status="${PIPESTATUS[0]}"

# Anchor to the ONE summary that describes the whole run.
#
# The log carries ~55 "Executed N tests, with ..." lines — one per test class plus
# two run-level summaries. A bare `grep -q "...0 failures"` therefore matches as
# long as *any single class* passed, which is true in almost every failing run.
# xctest emits the run-level summary on the line immediately after the
# "Test Suite 'All tests' passed|failed at ..." result line; that is the only one
# worth reading.
ios_summary="$(grep -A1 -E "^Test Suite 'All tests' (passed|failed) at " "$LOG_IOS" \
  | grep -oE "Executed [0-9]+ tests, with .*" | tail -1)"
ios_count="$(printf '%s\n' "$ios_summary" | sed -nE 's/^Executed ([0-9]+) tests.*/\1/p')"

if [ "$ios_status" -ne 0 ]; then
  fail "iOS test run exited $ios_status"
fi
if [ -z "$ios_summary" ]; then
  fail "iOS tests produced no 'All tests' summary — the run did not finish"
else
  printf '%s\n' "$ios_summary" | grep -qE "and 0 failures" \
    || fail "iOS tests reported failures — $ios_summary"
  [ "${ios_count:-0}" -ge "$MIN_IOS_TESTS" ] \
    || fail "iOS suite executed ${ios_count:-0} tests, below the floor of $MIN_IOS_TESTS — tests were skipped or removed"
fi
grep -E "error: " "$LOG_IOS" | head -5  # informational only — does not affect the verdict

note "Backend tests"
(cd backend/functions && npm test --silent) 2>&1 | tee "$LOG_BACKEND" | tail -5
# Same idiom as stages 1 and 3. Without this, a non-zero exit from anything jest
# does not own — a failing `posttest` hook, a crash after the summary is printed —
# leaves "Tests: 18 passed" on disk and the gate calls it clean.
backend_status="${PIPESTATUS[0]}"
backend_summary="$(grep -E "^Tests: " "$LOG_BACKEND" | tail -1)"
backend_count="$(printf '%s\n' "$backend_summary" | sed -nE 's/.*[^0-9]([0-9]+) total.*/\1/p')"

if [ "$backend_status" -ne 0 ]; then
  fail "backend test run exited $backend_status"
fi
if [ -z "$backend_summary" ]; then
  fail "backend tests produced no summary line — jest did not finish"
else
  printf '%s\n' "$backend_summary" | grep -qE "[0-9]+ failed" \
    && fail "backend tests reported failures — $backend_summary"
  [ "${backend_count:-0}" -ge "$MIN_BACKEND_TESTS" ] \
    || fail "backend suite ran ${backend_count:-0} tests, below the floor of $MIN_BACKEND_TESTS — tests were skipped or removed"
fi

note "Release build"
xcodebuild build -scheme Tithe -configuration Release -destination "$DEST" "${XCB[@]}" -quiet 2>&1 | tee "$LOG_RELEASE" | grep -E "error: " | head -5
build_status="${PIPESTATUS[0]}"
if [ "$build_status" -ne 0 ] || grep -qE "error: " "$LOG_RELEASE"; then
  fail "release build has errors"
fi

# Amount-clamp literal guard (F2a review, Minor 7). A literal written back
# INLINE in a view body would bypass the policy helpers and go uncaught.
#
# `ScheduleEditorView.swift` NO LONGER CARRIES AN AMOUNT (D-B2, ruled
# 2026-09-19: the Method picker and amount field were removed because a
# scheduled block is adopted on the member's standing terms). Its F2a clamps
# and their tests went with them. The path stays in this sweep deliberately,
# now as a RE-INTRODUCTION tripwire: if an amount ever returns to the schedule
# editor with an inline literal, this fails before it ships.
#
# `^[^/]*` skips comment lines, which quote the retired literal deliberately.
#
# Widened (redesign Part 2 plan 2, Task 2, G4): the redesign amount screens
# (`Tithe/Screens/Redesign/*.swift`) and their Integration flows
# (`Tithe/Screens/Redesign/Integration/*.swift`) must write the tithe amount
# only through `state.titheAmount`/`RedesignAmountPolicy.clamped`, never a raw
# `min(max(` literal. `Tithe/Components/Redesign/` is deliberately NOT swept —
# `TitheHoldButton.swift`'s own progress clamp lives there and is not an
# amount.
note "Amount clamp literals"
if grep -nE '^[^/]*min\(max\(' \
  Tithe/Screens/Schedules/ScheduleEditorView.swift \
  Tithe/Screens/Redesign/*.swift \
  Tithe/Screens/Redesign/Integration/*.swift; then
  fail "found an inline min(max(...)) amount literal outside the policy helpers — route through TitheAmountPolicy/RedesignAmountPolicy (F2a, G4)"
fi

note "VERDICT"
if [ "$FAILED" -eq 0 ]; then
  echo "PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md."
  exit 0
else
  echo "FAIL — do not ship. See failures above."
  exit 1
fi
