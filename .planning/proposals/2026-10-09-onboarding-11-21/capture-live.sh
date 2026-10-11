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
# answerSeams, drawingSeams), and testTheCaptureScriptLabelsFromTheSameClasses holds the
# two lists in classify() below to them. The readable list is in the fidelity plan, "Debug
# seams and what a picture taken with each one is". A -tithe flag this script does not
# name is labelled SEEDED CONTENT. A TITHE_ seam passed through the environment
# (SIMCTL_CHILD_TITHE_...) is refused, because no label here could see it.
#
# Known limits (each cited in the plan's list):
#   36  the paywall cannot be pictured from the live flow in a Debug build. The live bridge
#       answers "entitled" on a forward arrival in Debug and the flow moves on, so the row
#       below uses -titheSeedPaywall, which swaps the bridge. SEEDED CONTENT.
#   24-26, 30-32  no position-only route: the step seed swaps the bridge. SEEDED CONTENT.
#   28  -titheSeedOnboarding amount also sets the figure to the fixture's. SEEDED CONTENT.
#   22  shows only on a simulator with no signed-in account; signed in, it moves on.
#   38  the reveal is built by the real builder from seeded answers. Seeded answers.
#   Simulator only. A Debug build. Never a substitute for the device walk on TestFlight.
#
# What is reset, and what is not:
#   Before the first picture: the linked accounts in the simulator's Keychain. They survive
#       a reinstall, and with one there the live link flow starts at 31 or 32 instead of 29
#       (measured 2026-10-11: the first run of this script drew 31 under 29's name).
#   Before every picture: the app is uninstalled and installed again. Measured 2026-10-11
#       on the iPhone 17 simulator: the uninstall removes the App Group container with it
#       (the stored path, amount and goal, and the local store), and the install gets a
#       new, empty one. The App Group defaults are deleted as well, in case that ever
#       stops being so. A picture whose reset fails is not taken.
#   NOT reset: a signed-in account in the simulator's Keychain (see 22).
#
# The simulator: the shared iPhone 17 by default, under the gate lock, as the October
# capture scripts use it. This uninstalls and reinstalls the app there and leaves the
# simulator dark with content_size large (100%), the settings every Tithe capture uses.
# Point TITHE_SIM at a private simulator to leave the shared one alone.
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
# Takes the gate lock (.planning/plans/2026-08-12-design-implementation.md:27) and never
# removes one it did not make. Refuses a build that was made from another tree or is older
# than this tree's Swift sources. Writes captures.tsv beside the pictures: file, class,
# launch arguments, commit.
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

# Every row asked for must exist: a mistyped id would otherwise end with no pictures and no error.
for want in "$@"; do
  printf '%s\n' "$ROWS" | grep -q "^$want|" || {
    echo "no row \"$want\". Rows: $(printf '%s\n' "$ROWS" | cut -d'|' -f1 | sort -u | tr '\n' ' ')"; exit 2; }
done

if [ "$LIST_ONLY" -eq 1 ]; then
  while IFS='|' read -r id name args; do
    wanted "$id" "$@" || continue
    # shellcheck disable=SC2086
    class="$(classify $args)" || exit 3
    printf '%-3s %-28s %-36s %s\n' "$id" "$name" "$(label_for "$class")" "$args"
  done <<EOF
$ROWS
EOF
  exit 0
fi

# xcrun simctl launch hands every SIMCTL_CHILD_ variable to the app. A TITHE_ seam arriving
# that way would change the picture with nothing in its name to say so.
if env | grep -q '^SIMCTL_CHILD_TITHE_'; then
  echo "refused: these would reach the app unseen by the labels. Unset them and run again:"
  env | grep '^SIMCTL_CHILD_TITHE_' | cut -d= -f1; exit 2
fi

[ -d "$APP" ] || { echo "no Debug build at $APP. Build first, with -derivedDataPath $DD"; exit 2; }
BID="$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$APP/Info.plist")" || exit 2
DEVICE="$(xcrun simctl list devices | sed -nE "s/^ *(.*) \($UDID\).*/\1/p" | head -1)"
[ -n "$DEVICE" ] || { echo "no simulator with UDID $UDID"; exit 2; }

LOCK_MINE=0
cleanup() {
  xcrun simctl status_bar "$UDID" clear 2>/dev/null
  [ "$LOCK_MINE" = 1 ] || return 0
  if [ -n "${TOUCHER:-}" ]; then pkill -P "$TOUCHER" 2>/dev/null; kill "$TOUCHER" 2>/dev/null; fi
  # Only ever remove a lock this run made: its owner file names this run, or was never written.
  if [ ! -f "$LOCK/owner" ] || grep -q "lane=$LANE pid=$$ " "$LOCK/owner"; then rm -rf "$LOCK"; fi
}
trap cleanup EXIT
trap 'exit 130' INT TERM HUP   # so an interrupted run still leaves through cleanup
if [ "${TITHE_GATE_HELD:-0}" != 1 ]; then
  waited=0
  until mkdir "$LOCK" 2>/dev/null; do
    [ $((waited % 600)) -eq 0 ] && echo "waiting for the gate lock, held by: $(cat "$LOCK/owner" 2>/dev/null || echo unknown)"
    sleep 0.1; waited=$((waited + 1))
  done
  LOCK_MINE=1
  echo "lane=$LANE pid=$$ acquired=$(date '+%Y-%m-%d %H:%M:%S')" > "$LOCK/owner"
  ( while sleep 300; do touch "$LOCK" 2>/dev/null || exit 0; done ) &
  TOUCHER=$!
  disown "$TOUCHER"   # so its end at exit is not reported as a terminated job
fi

# Whose build is this? Checked with the lock held, when no other lane can be building into it.
BINARY="$APP/Tithe.debug.dylib"; [ -f "$BINARY" ] || BINARY="$APP/Tithe"
[ -f "$BINARY" ] || { echo "no app binary in $APP"; exit 2; }
BUILT_FROM="$(/usr/libexec/PlistBuddy -c 'Print WorkspacePath' "$DD/info.plist" 2>/dev/null)"
if [ -n "$BUILT_FROM" ] && [ "$BUILT_FROM" != "$ROOT/Tithe.xcodeproj" ]; then
  echo "the build in $DD was made from $BUILT_FROM, not from this tree ($ROOT)"; exit 2
fi
STALE="$(find "$ROOT/Tithe" -name '*.swift' -newer "$BINARY" | head -3)"
if [ -n "$STALE" ] && [ "${TITHE_ALLOW_STALE:-0}" != 1 ]; then
  echo "the build at $APP is older than these Swift sources, so its pictures would not be this tree's:"
  echo "$STALE"; echo "rebuild, or set TITHE_ALLOW_STALE=1 to take them anyway"; exit 2
fi
COMMIT="$(git -C "$ROOT" rev-parse --short HEAD)"
[ -z "$(git -C "$ROOT" status --porcelain -- Tithe)" ] || COMMIT="$COMMIT+uncommitted"

mkdir -p "$OUT"
INDEX="$OUT/captures.tsv"
[ -f "$INDEX" ] || printf 'file\tclass\tlaunch arguments\tcommit\ttaken\n' > "$INDEX"

xcrun simctl boot "$UDID" 2>/dev/null
xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl ui "$UDID" appearance dark
xcrun simctl ui "$UDID" content_size large
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100

# Linked accounts live in the Keychain and survive a reinstall. The existing clearing-only
# seed wipes them (ObligationSeed.swift, `clearAccounts`: it draws nothing and no picture
# is taken with it); the reinstall before the first picture then discards everything else
# that launch wrote.
xcrun simctl terminate "$UDID" "$BID" 2>/dev/null
xcrun simctl install "$UDID" "$APP" || { echo "install failed: $APP"; exit 2; }
xcrun simctl launch "$UDID" "$BID" -titheSeedObligation clearAccounts >/dev/null || { echo "could not clear the simulator's linked accounts"; exit 2; }
sleep 4
xcrun simctl terminate "$UDID" "$BID" 2>/dev/null

failed=0
# Rows arrive on descriptor 3, so nothing in the loop can read them off standard input.
while IFS='|' read -r id name args <&3; do
  wanted "$id" "$@" || continue
  # shellcheck disable=SC2086
  class="$(classify $args)" || { failed=$((failed + 1)); continue; }
  file="$id $name - $DEVICE sim, Debug, 100%, $(label_for "$class") ($COMMIT).png"
  # No state from the launch before it: the uninstall takes the App Group container with it
  # (measured, see the header); the defaults delete below is the guard if it ever does not.
  xcrun simctl terminate "$UDID" "$BID" 2>/dev/null
  xcrun simctl uninstall "$UDID" "$BID" 2>/dev/null
  if ! xcrun simctl install "$UDID" "$APP"; then echo "FAILED $id $name (install)"; failed=$((failed + 1)); continue; fi
  container="$(xcrun simctl get_app_container "$UDID" "$BID" "$GROUP" 2>/dev/null)"
  if [ -z "$container" ]; then echo "FAILED $id $name (no App Group container to reset)"; failed=$((failed + 1)); continue; fi
  # Fails when there are no defaults yet, which is the state wanted.
  xcrun simctl spawn "$UDID" defaults delete "$container/Library/Preferences/$GROUP" 2>/dev/null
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
done 3<<EOF
$ROWS
EOF

xcrun simctl terminate "$UDID" "$BID" 2>/dev/null
[ "$failed" -eq 0 ] || { echo "$failed picture(s) FAILED"; exit 1; }
echo "pictures and captures.tsv are in $OUT"
