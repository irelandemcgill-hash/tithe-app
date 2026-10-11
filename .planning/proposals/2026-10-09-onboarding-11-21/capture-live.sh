#!/bin/bash
# Live-flow pictures of onboarding (fidelity program Wave 2, Task 2.1; DEC-045).
#
# Every picture this takes comes from the LIVE onboarding container (Gate 1,
# RedesignOnboardingContainerView), reached with the existing -titheSeedOnboarding seed.
# It never uses the Debug router: -titheScreen is refused.
#
# A seed can do one of three things, and each file name says which:
#   LIVE container, position seed only   only where the launch lands
#   LIVE container, seeded answers       also a choice the member would have made earlier
#   LIVE container, SEEDED CONTENT       a seed supplied or replaced what the screen draws:
#                                        NOT the live flow, never a comparison picture
# The three classes are the ones DebugScreenRouterPinTests pins (positionSeams,
# answerSeams, drawingSeams); the readable list is in the fidelity plan, "Debug seams and
# what a picture taken with each one is". A -tithe flag this script does not know is
# treated as SEEDED CONTENT.
#
# Known limits (each cited in the plan's list):
#   36  the paywall cannot be pictured from the live flow in a Debug build. The live bridge
#       answers "entitled" on a forward arrival in Debug and the flow moves on, so the row
#       below uses -titheSeedPaywall, which swaps the bridge. SEEDED CONTENT.
#   24-26, 30-32  no position-only route: the step seed swaps the bridge. SEEDED CONTENT.
#   28  -titheSeedOnboarding amount also sets the figure to the fixture's. SEEDED CONTENT.
#   22  shows only on a simulator with no signed-in account; signed in, it moves on.
#   38  the reveal is built by the real builder from seeded answers. Seeded answers.
#   What a reinstall does not clear: the simulator's Keychain (a signed-in account, linked
#       accounts). The app and its App Group defaults ARE reset before every picture, so
#       no path, amount or goal from an earlier launch is drawn.
#   Simulator only. A Debug build. Never a substitute for the device walk on TestFlight.
#
# usage: capture-live.sh [--list] [row ...]      no rows: every row; rows by id, e.g. 17 37 38
#   TITHE_DD         DerivedData holding the Debug build
#                    (default ~/Library/Developer/Xcode/DerivedData/tithe-capture)
#   TITHE_SIM        simulator UDID (default the shared iPhone 17)
#   TITHE_OUT        output folder (default ./live beside this script)
#   TITHE_LANE       name written into the gate lock (default capture-live)
#   TITHE_GATE_HELD  set to 1 when the caller already holds ~/.tithe-gate.lock
#   TITHE_WAIT       seconds between launch and screenshot (default 7)
#
# Takes the gate lock (.planning/plans/2026-08-12-design-implementation.md:27). Before every
# picture it reinstalls the app and deletes its App Group defaults. Sets dark appearance and
# content_size large (100%). Writes captures.tsv beside the pictures: file, class, launch
# arguments, commit.
set -u

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
DD="${TITHE_DD:-$HOME/Library/Developer/Xcode/DerivedData/tithe-capture}"
APP="$DD/Build/Products/Debug-iphonesimulator/Tithe.app"
UDID="${TITHE_SIM:-3B1D3859-0777-4F3F-AFF6-BEE14DA67F54}"
OUT="${TITHE_OUT:-$HERE/live}"
LANE="${TITHE_LANE:-capture-live}"
WAIT="${TITHE_WAIT:-7}"
LOCK="$HOME/.tithe-gate.lock"
GROUP=group.com.takeyourtithe.tithe

# id|name|launch arguments
ROWS='01|manifesto, first beat|-titheSeedOnboarding manifesto
09|howItWorks|-titheSeedOnboarding howItWorks
10|fork|-titheSeedOnboarding redirect
11|pathConcrete Future|-titheSeedOnboarding pathConcrete -titheSeedMethod future
12|pathConcrete Fitness|-titheSeedOnboarding pathConcrete -titheSeedMethod wellbeing
13|pathConcrete Philanthropy|-titheSeedOnboarding pathConcrete -titheSeedMethod cause
14|theDeal Future|-titheSeedOnboarding theDeal -titheSeedMethod future
15|theDeal Fitness|-titheSeedOnboarding theDeal -titheSeedMethod wellbeing
16|theDeal Philanthropy|-titheSeedOnboarding theDeal -titheSeedMethod cause
17|auditIntro|-titheSeedOnboarding algorithmAudit
18|auditPlatforms|-titheSeedOnboarding algorithmAudit -titheSeedAuditStep platforms
19|auditRatings|-titheSeedOnboarding algorithmAudit -titheSeedAuditStep ratings -titheSeedAuditPlatforms Instagram,TikTok
20|auditCommitments|-titheSeedOnboarding algorithmAudit -titheSeedAuditStep commitments -titheSeedAuditPlatforms Instagram,TikTok
21|auditNoted|-titheSeedOnboarding algorithmAudit -titheSeedAuditStep noted -titheSeedAuditPlatforms Instagram,TikTok
22|signIn|-titheSeedOnboarding signIn
23|permissions Screen Time|-titheSeedOnboarding familyControls -titheSeedMethod wellbeing
24|permissions Notifications|-titheSeedOnboarding familyControls -titheSeedMethod wellbeing -titheSeedPermissions notifications -titheSeedPermissionsGrants 1,0,0
25|permissions Health|-titheSeedOnboarding familyControls -titheSeedMethod wellbeing -titheSeedPermissions health -titheSeedPermissionsGrants 1,1,0
26|permissions Done|-titheSeedOnboarding familyControls -titheSeedMethod wellbeing -titheSeedPermissions done -titheSeedPermissionsGrants 1,1,1
27|appSelection|-titheSeedOnboarding appSelection
28|amount Future|-titheSeedOnboarding amount -titheSeedMethod future
28|amount Philanthropy|-titheSeedOnboarding amount -titheSeedMethod cause
29|linkChoose|-titheSeedOnboarding linkAccounts -titheSeedMethod future
30|linkChecking|-titheSeedOnboarding linkAccounts -titheSeedMethod future -titheSeedLink checking
31|linkConsent|-titheSeedOnboarding linkAccounts -titheSeedMethod future -titheSeedLink consent
32|linkComplete|-titheSeedOnboarding linkAccounts -titheSeedMethod future -titheSeedLink complete
33|fitGoal|-titheSeedOnboarding fitnessConfig -titheSeedMethod wellbeing
34|fitTarget|-titheSeedOnboarding fitnessConfig -titheSeedMethod wellbeing -titheSeedFitness fitTarget -titheSeedFitnessUnit steps
35|charityPicker|-titheSeedOnboarding charityPicker -titheSeedMethod cause
36|paywall|-titheSeedOnboarding paywall -titheSeedPaywall ready
37|startingSchedule intake|-titheSeedOnboarding startingSchedule
38|startingSchedule reveal|-titheSeedOnboarding startingSchedule -titheSeedSchedule reveal -titheSeedScheduleAnswers morning,coupleBlocks,weekdays
39|celebration|-titheSeedOnboarding celebration'

# Prints the class of a launch: live, answers or seeded. Returns 3 for the router.
classify() {
  local class=live previous="" a
  for a in "$@"; do
    case "$a" in
      -titheScreen)
        echo "refused: -titheScreen is the Debug router, never the live flow (DEC-045)" >&2; return 3 ;;
      -titheSeedOnboarding|-titheSeedAuditStep|-titheSeedSchedule|-titheSeedFitness|-titheSeedEmailSheet|-titheTab|-titheSeedMethodSwitcher|-titheSeedHomeCoverHidden)
        ;;
      -titheSeedMethod|-titheSeedAuditPlatforms|-titheSeedScheduleAnswers|-titheSeedFitnessUnit)
        [ "$class" = live ] && class=answers ;;
      -tithe*)
        class=seeded ;;
      amount)
        # OnboardingSeed.swift:38: the position seed also writes the fixture figure here.
        [ "$previous" = "-titheSeedOnboarding" ] && class=seeded ;;
    esac
    previous="$a"
  done
  echo "$class"
}

label_for() {
  case "$1" in
    live)    echo "LIVE container, position seed only" ;;
    answers) echo "LIVE container, seeded answers" ;;
    *)       echo "LIVE container, SEEDED CONTENT" ;;
  esac
}

wanted() {  # wanted <id> <selected ids...>: true when no ids were given, or this one was
  local id="$1"; shift
  [ $# -eq 0 ] && return 0
  local s; for s in "$@"; do [ "$s" = "$id" ] && return 0; done
  return 1
}

LIST_ONLY=0
if [ "${1:-}" = "--list" ]; then LIST_ONLY=1; shift; fi

if [ "$LIST_ONLY" -eq 1 ]; then
  printf '%s\n' "$ROWS" | while IFS='|' read -r id name args; do
    wanted "$id" "$@" || continue
    # shellcheck disable=SC2086
    class="$(classify $args)" || exit 3
    printf '%-3s %-28s %-36s %s\n' "$id" "$name" "$(label_for "$class")" "$args"
  done
  exit 0
fi

[ -d "$APP" ] || { echo "no Debug build at $APP. Build first, with -derivedDataPath $DD"; exit 2; }
BID="$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$APP/Info.plist")" || exit 2
BINARY="$APP/Tithe.debug.dylib"; [ -f "$BINARY" ] || BINARY="$APP/Tithe"
STALE="$(find "$ROOT/Tithe" -name '*.swift' -newer "$BINARY" | head -3)"
if [ -n "$STALE" ] && [ "${TITHE_ALLOW_STALE:-0}" != 1 ]; then
  echo "the build at $APP is older than these sources, so its pictures would not be this tree's:"
  echo "$STALE"; echo "rebuild, or set TITHE_ALLOW_STALE=1 to take them anyway"; exit 2
fi
COMMIT="$(git -C "$ROOT" rev-parse --short HEAD)"
[ -z "$(git -C "$ROOT" status --porcelain -- Tithe)" ] || COMMIT="$COMMIT+uncommitted"
DEVICE="$(xcrun simctl list devices | sed -nE "s/^ *(.*) \($UDID\).*/\1/p" | head -1)"
[ -n "$DEVICE" ] || { echo "no simulator with UDID $UDID"; exit 2; }

release_lock() {
  [ "${TITHE_GATE_HELD:-0}" = 1 ] && return
  [ -n "${TOUCHER:-}" ] && kill "$TOUCHER" 2>/dev/null
  # Only ever remove a lock this run owns.
  grep -q "lane=$LANE pid=$$ " "$LOCK/owner" 2>/dev/null && rm -rf "$LOCK"
}
if [ "${TITHE_GATE_HELD:-0}" != 1 ]; then
  waited=0
  until mkdir "$LOCK" 2>/dev/null; do
    [ $((waited % 60)) -eq 0 ] && echo "waiting for the gate lock, held by: $(cat "$LOCK/owner" 2>/dev/null || echo unknown)"
    sleep 15; waited=$((waited + 15))
  done
  echo "lane=$LANE pid=$$ acquired=$(date '+%Y-%m-%d %H:%M:%S')" > "$LOCK/owner"
  trap release_lock EXIT
  ( while sleep 300; do touch "$LOCK" 2>/dev/null || exit 0; done ) &
  TOUCHER=$!
fi

mkdir -p "$OUT"
INDEX="$OUT/captures.tsv"
[ -f "$INDEX" ] || printf 'file\tclass\tlaunch arguments\tcommit\ttaken\n' > "$INDEX"

xcrun simctl boot "$UDID" 2>/dev/null
xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl ui "$UDID" appearance dark
xcrun simctl ui "$UDID" content_size large
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100

failed=0
while IFS='|' read -r id name args; do
  wanted "$id" "$@" || continue
  # shellcheck disable=SC2086
  class="$(classify $args)" || { failed=$((failed + 1)); continue; }
  file="$id $name - $DEVICE sim, Debug, 100%, $(label_for "$class") ($COMMIT).png"
  # No state from the launch before it: a reinstall, then the App Group defaults, which a
  # reinstall leaves behind (the stored path, amount and goal live there).
  xcrun simctl terminate "$UDID" "$BID" 2>/dev/null
  xcrun simctl uninstall "$UDID" "$BID" 2>/dev/null
  if ! xcrun simctl install "$UDID" "$APP"; then echo "FAILED $id $name (install)"; failed=$((failed + 1)); continue; fi
  group_defaults="$(xcrun simctl get_app_container "$UDID" "$BID" "$GROUP" 2>/dev/null)/Library/Preferences/$GROUP"
  xcrun simctl spawn "$UDID" defaults delete "$group_defaults" 2>/dev/null
  # A failed launch must not leave a picture of whatever was on screen before it.
  # shellcheck disable=SC2086
  if ! xcrun simctl launch "$UDID" "$BID" $args >/dev/null; then
    echo "FAILED $id $name (launch)"; rm -f "$OUT/$file"; failed=$((failed + 1)); continue
  fi
  sleep "$WAIT"
  if xcrun simctl io "$UDID" screenshot --type=png "$OUT/$file" >/dev/null 2>&1; then
    printf '%s\t%s\t%s\t%s\t%s\n' "$file" "$class" "$args" "$COMMIT" "$(date '+%Y-%m-%d %H:%M')" >> "$INDEX"
    echo "captured $file"
  else
    echo "FAILED $id $name (screenshot)"; failed=$((failed + 1))
  fi
done <<EOF
$ROWS
EOF

xcrun simctl terminate "$UDID" "$BID" 2>/dev/null
xcrun simctl status_bar "$UDID" clear
[ "$failed" -eq 0 ] || { echo "$failed picture(s) FAILED"; exit 1; }
echo "pictures and captures.tsv are in $OUT"
