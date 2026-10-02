#!/bin/bash
# Final picture set for staged/philanthropy-soon (plan T10). Screenshots only: xcrun simctl, nothing tapped.
# Device: iPhone 17 simulator 84F742DF (iOS 26.2). Settings: dark, content_size large (100%), status bar 9:41.
# BEFORE = Debug build of the lane worktree /Users/irelandmcgill/Tithe-lane (code equals the plan's base),
#          DerivedData tithe-lane-gate. AFTER = this branch's head, DerivedData tithe-phil.
# Each shot terminates, uninstalls and reinstalls the app, deletes the App Group domain, then launches with
# the seed for its route (environment variables ride SIMCTL_CHILD_ ; arguments go on the launch line).
# Savings is dark with no cached launch config (LaunchConfigService defaults to false), so the savings-live
# shots pass -launchConfig.savingsEnabled YES and the savings-off shots pass NO.
# NOBEFORE: three shots have no route in the pre-change code, so BEFORE is not captured (no engine seed added):
#   Settings switcher, Settings switcher holding cause: `-titheSeedMethodSwitcher` is a T9 addition (the lane
#     build just draws Home);
#   S2 holding cause: `-titheSeedMethod` after `-titheSeedSession` is a T9 addition (the lane's SessionSeed
#     overwrites the stored method with the node's own, so S2 draws as for Future).
# Usage: capture.sh before|after|both      ONLY="<shot name>" limits to one shot.
set -u
U=84F742DF-733A-4D40-ABFF-718C89FB3DE4
DDROOT=/Users/irelandmcgill/Library/Developer/Xcode/DerivedData
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/app"
mkdir -p "$OUT"
GROUP=group.com.takeyourtithe.tithe
SAVON="-launchConfig.savingsEnabled YES"
SAVOFF="-launchConfig.savingsEnabled NO"
NOBEFORE="S2 holding cause|Settings switcher|Settings switcher holding cause"

# name | route | TITHE_SESSION_PHASE | TITHE_START_METHOD | launch arguments
JOBS="10 fork|fixture seed: -titheSeedOnboarding redirect, savings on|||-titheSeedOnboarding redirect $SAVON
10 fork Fitness chosen|fixture seed: -titheSeedOnboarding redirect -titheSeedMethod wellbeing, savings on|||-titheSeedOnboarding redirect -titheSeedMethod wellbeing $SAVON
10 fork holding cause|fixture seed: -titheSeedOnboarding redirect -titheSeedMethod cause, savings on|||-titheSeedOnboarding redirect -titheSeedMethod cause $SAVON
10 fork savings off|fixture seed: -titheSeedOnboarding redirect, savings off|||-titheSeedOnboarding redirect $SAVOFF
S2|fixture seed: -titheSeedSession commitPaths, savings on|setup||-titheSeedSession commitPaths $SAVON
S2 holding cause|fixture seed: -titheSeedSession commitPaths -titheSeedMethod cause, savings on|setup||-titheSeedSession commitPaths -titheSeedMethod cause $SAVON
S2 savings off|fixture seed: -titheSeedSession commitPaths, savings off|setup||-titheSeedSession commitPaths $SAVOFF
Settings switcher|fixture seed: TITHE_START_METHOD=future, -titheSeedMethodSwitcher, savings on|idle|future|-titheSeedMethodSwitcher $SAVON
Settings switcher holding cause|fixture seed: TITHE_START_METHOD=cause, -titheSeedMethodSwitcher, savings on|idle|cause|-titheSeedMethodSwitcher $SAVON"

sleep_s() { python3 -c "import time; time.sleep($1)"; }

shot() {   # $1 label (before|after), $2 name, $3 phase, $4 start method, $5 args
  local label="$1" name="$2" phase="$3" method="$4" gd; local -a args; read -r -a args <<< "$5"
  xcrun simctl terminate "$U" "$BID" 2>/dev/null
  xcrun simctl uninstall "$U" "$BID" 2>/dev/null
  xcrun simctl install "$U" "$APP"
  xcrun simctl launch "$U" "$BID" >/dev/null; sleep_s 3; xcrun simctl terminate "$U" "$BID" 2>/dev/null
  gd="$(xcrun simctl get_app_container "$U" "$BID" "$GROUP")/Library/Preferences/$GROUP"
  xcrun simctl spawn "$U" defaults delete "$gd" 2>/dev/null
  (
    [ -n "$phase" ] && export SIMCTL_CHILD_TITHE_SESSION_PHASE="$phase"
    [ -n "$method" ] && export SIMCTL_CHILD_TITHE_START_METHOD="$method"
    xcrun simctl launch "$U" "$BID" ${args[@]+"${args[@]}"} >/dev/null
  )
  sleep_s "${WAIT:-8}"
  xcrun simctl io "$U" screenshot "$OUT/$name ($label).png" >/dev/null 2>&1 && echo "ok   $name ($label)" || echo "FAIL $name ($label)"
}

run_set() {   # $1 label, $2 DerivedData dir name
  APP="$DDROOT/$2/Build/Products/Debug-iphonesimulator/Tithe.app"
  BID=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$APP/Info.plist")
  while IFS='|' read -r name route phase method args; do
    [ -n "${ONLY:-}" ] && [ "$ONLY" != "$name" ] && continue
    [ "$1" = before ] && case "|$NOBEFORE|" in *"|$name|"*) continue;; esac
    shot "$1" "$name" "$phase" "$method" "$args"
  done <<< "$JOBS"
}

xcrun simctl boot "$U" 2>/dev/null
appearance0=$(xcrun simctl ui "$U" appearance); size0=$(xcrun simctl ui "$U" content_size)
xcrun simctl ui "$U" appearance dark
xcrun simctl ui "$U" content_size large
xcrun simctl status_bar "$U" override --time "9:41" --batteryState charged --batteryLevel 100
case "${1:-both}" in
  before) run_set before tithe-lane-gate ;;
  after)  run_set after tithe-phil ;;
  both)   run_set before tithe-lane-gate; run_set after tithe-phil ;;
esac
xcrun simctl terminate "$U" "$BID" 2>/dev/null
xcrun simctl status_bar "$U" clear
xcrun simctl ui "$U" appearance "$appearance0"
xcrun simctl ui "$U" content_size "$size0"
