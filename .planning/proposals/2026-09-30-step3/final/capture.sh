#!/bin/bash
# Step 3 final captures (session loop). Debug build at HEAD 582d3fe2 (retake; first set 37857c73), dark, text size 100%
# (content_size large), status bar 9:41 / charged / 100.
# Usage: capture.sh <DerivedData dir> <out dir> <set: iphone17|se|ios18|ios17> [only-name-regex]
# Each shot: terminate, uninstall, reset the App Group prefs (they survive uninstall), optional
# pre-seed of one App Group key, install, launch with args (env via SIMCTL_CHILD_*), sleep, screenshot.
# The sleep is 7 s; a shot that renders slowly sets WAIT=<seconds> for its own line (S1 Fitness: 16).
# sel.hex (the lastsel pre-seed) must sit beside this script.
set -u
DD="$1"; OUT="$2"; SET="$3"; ONLY="${4:-.}"
mkdir -p "$OUT"
HERE="$(cd "$(dirname "$0")" && pwd)"
APP="$DD/Build/Products/Debug-iphonesimulator/Tithe.app"
BID=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$APP/Info.plist")
SELHEX=$(cat "$HERE/sel.hex")   # JSONEncoder().encode(FamilyActivitySelection()), 207 bytes

case "$SET" in
  iphone17) U=3B1D3859-0777-4F3F-AFF6-BEE14DA67F54; PFX="" ;;
  se)       U=1C27CF0D-9EDC-41FC-9BEF-9F1E630AF277; PFX="" ;;
  ios18)    U=D4183148-4DFF-4AD5-B3F9-64E237885AA0; PFX="iOS18 " ;;
  ios17)    U=0208294E-762F-4B0B-A617-68D51DC2AA66; PFX="iOS17 " ;;
esac

xcrun simctl ui $U appearance dark
xcrun simctl ui $U content_size large
xcrun simctl status_bar $U override --time "9:41" --batteryState charged --batteryLevel 100

# launch_only <args...>: a launch with no screenshot (the Keychain clear).
launch_only() {
  xcrun simctl terminate $U $BID 2>/dev/null
  xcrun simctl uninstall $U $BID 2>/dev/null
  xcrun simctl install $U "$APP"
  xcrun simctl launch $U $BID "$@" >/dev/null
  python3 -c "import time; time.sleep(5)"
  xcrun simctl terminate $U $BID 2>/dev/null
}

# shot <name> <preseed: none|lastsel|restorefail|keep> <args...>
# Uninstall removes the App Group container and install makes a fresh one, so a pre-seed is
# written AFTER install, into the container the app will read. "keep" relaunches without
# reinstalling, so the stores the previous launch wrote stay.
shot() {
  local name="$1"; local pre="$2"; shift 2
  echo "$name" | grep -Eq "$ONLY" || return 0
  xcrun simctl terminate $U $BID 2>/dev/null
  if [ "$pre" != "keep" ]; then
    xcrun simctl uninstall $U $BID 2>/dev/null
    xcrun simctl install $U "$APP"
  fi
  local gd="$(xcrun simctl get_app_container $U $BID group.com.takeyourtithe.tithe)/Library/Preferences/group.com.takeyourtithe.tithe"
  case "$pre" in
    lastsel)     xcrun simctl spawn $U defaults write "$gd" tithe.setup.lastAppSelection -data "$SELHEX" ;;
    restorefail) xcrun simctl spawn $U defaults write "$gd" tithe.session.shieldRestoreFailed -bool true ;;
  esac
  xcrun simctl launch $U $BID "$@" >/dev/null
  python3 -c "import time; time.sleep(${WAIT:-7})"
  xcrun simctl io $U screenshot "$OUT/$PFX$name.png" >/dev/null 2>&1 && echo "ok $PFX$name" || echo "FAIL $PFX$name"
}

# No linked account on any S or E shot: clear both Keychain roles first (the seed's own clear).
[ "${SKIP_CLEAR:-0}" = 1 ] || launch_only -titheSeedObligation clearAccounts

if [ "$SET" = "iphone17" ]; then
  export SIMCTL_CHILD_TITHE_SESSION_PHASE=setup
  shot "S1 Future"         none    -titheSeedSession sessionSetup -titheSeedSessionShieldedCount 14
  # S1 Fitness renders blank at 7-8 s (slow first render, no crash); 16 s draws it.
  WAIT=16 shot "S1 Fitness" none -titheSeedSession sessionSetupFitness -titheSeedSessionShieldedCount 14
  shot "S1 last selection" lastsel -titheSeedSession sessionSetup
  shot "S1h Health"        none    -titheSeedSession commitReviewFitness -titheSeedHealthGate -titheSeedSessionShieldedCount 14
  shot "S2"                none    -titheSeedSession commitPaths
  shot "S2 savings off"    none    -titheSeedSession commitPaths -launchConfig.savingsEnabled NO
  shot "S3 Future"         none    -titheSeedSession commitReview -titheSeedSessionShieldedCount 14
  shot "S3 Fitness"        none    -titheSeedSession commitReviewFitness -titheSeedSessionShieldedCount 14
  shot "S3 refused"        none    -titheSeedSession commitReview -titheSeedStartRefusal obligationOutstanding -titheSeedSessionShieldedCount 14
  export SIMCTL_CHILD_TITHE_SESSION_PHASE=active
  shot "S5 Future"         none    -titheSeedSession sessionActiveBoard -titheSeedSessionShieldedCount 14
  shot "S5 Fitness"        none    -titheSeedSession sessionActiveFitness -titheSeedSessionShieldedCount 14
  shot "S5 12h 30m"        none    -titheSeedSession sessionActiveLong -titheSeedSessionShieldedCount 14
  shot "U3 S5 offline"     none    -titheSeedSession sessionActiveBoard -titheSeedSessionShieldedCount 14 -titheSeedReachability offline
  shot "S6"                none    -titheSeedSession sessionComplete
  # E1: the exit chain's own cover. Home's active cover is stepped aside (the seed for a
  # dismissed S5), because .earlyExitUnlock also presents S5 and the two covers collide at launch.
  shot "E1"                none    -titheSeedSession commitUnlock -titheSeedHomeCoverHidden
  shot "E2"                none    -titheSeedSession exitPending
  shot "E3 Future"         none    -titheSeedSession exitConfirm
  shot "E6"                none    -titheSeedSession fitnessExit
  shot "E8"                none    -titheSeedSession conseqActive
  # E7 live: the env seam alone (no seed), over the stores the E8 launch just wrote (Fitness,
  # steps 1,500 goal, 1,100 current). No reset before it.
  export SIMCTL_CHILD_TITHE_SESSION_PHASE=fitnessConsequenceActive
  shot "E7"                keep
  export SIMCTL_CHILD_TITHE_SESSION_PHASE=earlyExit
  shot "E9"                restorefail -titheSeedSession conseqActive
  # E9 Health (fix round A, T2): the Health-unverified arm over the same seed.
  shot "E9 Health"         none    -titheSeedSession conseqActive -titheSeedTerminal healthUnverified
  shot "E8b"               none    -titheSeedSession conseqCompleted
  shot "E8c"               none    -titheSeedSession conseqExpired
  export SIMCTL_CHILD_TITHE_SESSION_PHASE=idle
  shot "E4 Philanthropy"   none    -titheSeedSession conseqConfirm
  unset SIMCTL_CHILD_TITHE_SESSION_PHASE
  # Fixture routes (no live route at HEAD).
  shot "E3 Philanthropy"   none    -titheScreen exitConfirm -titheSeedExitPath philanthropy
  shot "E4 Future"         none    -titheScreen conseqConfirm
  shot "U7 E4 offline"     none    -titheScreen conseqConfirm -titheSeedReachability offline
  shot "E5"                none    -titheScreen conseqConfirm -titheSeedConsequence gift
  shot "E6 compound"       none    -titheScreen fitnessExit -titheSeedFitnessExit compoundBothShort
  shot "E6 discharged"     none    -titheScreen fitnessExit -titheSeedFitnessExit discharged
  shot "E7 compound"       none    -titheScreen conseqActive -titheSeedEarnBack compound
  shot "E8 compound"       none    -titheScreen conseqActive -titheSeedFitnessExit compoundBothShort
  shot "E8b no figure"     none    -titheScreen conseqCompleted -titheSeedTerminal nofigure
  shot "B4 Philanthropy"   none    -titheScreen fulfill -titheCauseVariant
  shot "B7 empty"          none    -titheScreen ledger -titheSeedLedgerEmpty
  shot "B7 unreadable"     none    -titheScreen ledger -titheSeedLedgerUnreadable
  # Live obligation seeds (records and the linked pair through the app's own stores).
  shot "B4 linked"         none    -titheSeedObligation fulfillLinked
  shot "B4 not linked"     none    -titheSeedObligation fulfillNotLinked
  shot "B4 Checking"       none    -titheSeedObligation fulfillLinked -titheSeedSheetChecking
  shot "B7"                none    -titheSeedObligation ledger
elif [ "$SET" = "se" ]; then
  export SIMCTL_CHILD_TITHE_SESSION_PHASE=active
  shot "S5 iPhone SE"      none    -titheSeedSession sessionActiveBoard -titheSeedSessionShieldedCount 14
  # T11: the cover obeys the 100% cap, so AX5 should match the 100% picture. Back to large after.
  if echo "S5 iPhone SE AX5" | grep -Eq "$ONLY"; then
    xcrun simctl ui $U content_size accessibility-extra-extra-extra-large
    shot "S5 iPhone SE AX5" none  -titheSeedSession sessionActiveBoard -titheSeedSessionShieldedCount 14
    xcrun simctl ui $U content_size large
  fi
  unset SIMCTL_CHILD_TITHE_SESSION_PHASE
else
  export SIMCTL_CHILD_TITHE_SESSION_PHASE=active
  shot "S5"                none    -titheSeedSession sessionActiveBoard -titheSeedSessionShieldedCount 14
  shot "E1"                none    -titheSeedSession commitUnlock -titheSeedHomeCoverHidden
  shot "E7"                none    -titheSeedSession conseqActive   # primes the stores for E7; overwritten below
  export SIMCTL_CHILD_TITHE_SESSION_PHASE=fitnessConsequenceActive
  shot "E7"                keep
  export SIMCTL_CHILD_TITHE_SESSION_PHASE=idle
  shot "E4"                none    -titheSeedSession conseqConfirm
  unset SIMCTL_CHILD_TITHE_SESSION_PHASE
  shot "B4 (linked)"       none    -titheSeedObligation fulfillLinked
fi

# Leave no linked pair and no status bar override behind.
unset SIMCTL_CHILD_TITHE_SESSION_PHASE
[ "${SKIP_CLEAR:-0}" = 1 ] || launch_only -titheSeedObligation clearAccounts
xcrun simctl status_bar $U clear
