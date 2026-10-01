#!/bin/bash
# Final picture set for staged/u2-m4 (HEAD 465bb5ed). Screenshots only: xcrun simctl, nothing tapped.
# Settings on every device: dark, content_size large (100%), status bar 9:41 charged 100%.
# Each shot terminates, uninstalls and reinstalls the app, deletes the App Group domain, then
# writes the seed for its route and launches with the given arguments:
#   live cover             TITHE_SESSION_PHASE=active, -titheSeedSession sessionActiveBoard, -titheSeedShieldPaused
#   restore via reconcile  the T8 earnback / earnbackpast App Group seed plus the goal keys on record,
#                          launched with TITHE_SESSION_PHASE=idle so .onAppear's real reconcile() restores
#   fixture route          -titheScreen <node> through DebugScreenRouter
# The device's appearance, text size and status bar are put back at the end.
# Usage: capture.sh [UDID ...]   (default: all four devices)
set -u
DD=/Users/irelandmcgill/Library/Developer/Xcode/DerivedData/tithe-u2m4
APP="$DD/Build/Products/Debug-iphonesimulator/Tithe.app"
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/app"
mkdir -p "$OUT"
BID=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$APP/Info.plist")
GROUP=group.com.takeyourtithe.tithe

I17=3B1D3859-0777-4F3F-AFF6-BEE14DA67F54
SE=1C27CF0D-9EDC-41FC-9BEF-9F1E630AF277
I18=D4183148-4DFF-4AD5-B3F9-64E237885AA0
I175=0208294E-762F-4B0B-A617-68D51DC2AA66

U2ARGS="-titheSeedSession sessionActiveBoard -titheSeedShieldPaused"
# name | udid | ios | route | seed | phase | launch arguments
JOBS="U2|$I17|26.2|live cover|none|active|$U2ARGS -titheSeedSessionShieldedCount 14
U2 one app|$I17|26.2|live cover|none|active|$U2ARGS -titheSeedSessionShieldedCount 1
U2 no count|$I17|26.2|live cover|none|active|$U2ARGS
B4 Philanthropy|$I17|26.2|fixture route|none||-titheScreen fulfill -titheCauseVariant
E7 no goal readable|$I17|26.2|fixture route|none||-titheScreen conseqActive -titheSeedEarnBack none
E7 restored|$I17|26.2|restore via reconcile|earnback|idle|
E8 restored past end|$I17|26.2|restore via reconcile|earnbackpast|idle|
SE U2|$SE|26.2|live cover|none|active|$U2ARGS -titheSeedSessionShieldedCount 14
iOS18 U2|$I18|18.6|live cover|none|active|$U2ARGS -titheSeedSessionShieldedCount 14
iOS17 U2|$I175|17.5|live cover|none|active|$U2ARGS -titheSeedSessionShieldedCount 14"

DEVICES=("$@"); [ ${#DEVICES[@]} -eq 0 ] && DEVICES=("$I17" "$SE" "$I18" "$I175")

sleep_s() { python3 -c "import time; time.sleep($1)"; }
gdomain() { echo "$(xcrun simctl get_app_container "$1" "$BID" "$GROUP")/Library/Preferences/$GROUP"; }
dw() { xcrun simctl spawn "$1" defaults write "$2" "${@:3}"; }

seed_restore() {   # $1 udid, $2 earnback|earnbackpast
  local u="$1" gd now end; gd="$(gdomain "$u")"; now=$(date +%s)
  if [ "$2" = earnback ]; then end=$((now + 1800)); else end=$((now - 60)); fi
  dw "$u" "$gd" tithe.fitness.earnBackActive -bool true
  dw "$u" "$gd" tithe.session.scheduledEnd -float $end
  dw "$u" "$gd" tithe.session.startedAt -float $((end - 3600))
  dw "$u" "$gd" tithe.session.activeTargetSeconds -int 3600
  dw "$u" "$gd" tithe.onboarding.selectedMethod "Your Wellbeing"
  dw "$u" "$gd" tithe.onboarding.isComplete -bool true
  # The window's goal on record (earnBackGoalOnRecord): without it the restore clears out (T3b P1-A).
  dw "$u" "$gd" tithe.fitness.targetGoal -float 8000
  dw "$u" "$gd" tithe.fitness.goalType steps
  dw "$u" "$gd" tithe.fitness.currentProgress -float 0
}

shot() {   # $1 name, $2 udid, $3 seed, $4 phase, $5 args
  local name="$1" u="$2" seed="$3" phase="$4" gd; local -a args; read -r -a args <<< "$5"
  xcrun simctl terminate "$u" "$BID" 2>/dev/null
  xcrun simctl uninstall "$u" "$BID" 2>/dev/null
  xcrun simctl install "$u" "$APP"
  gd="$(gdomain "$u")"
  xcrun simctl spawn "$u" defaults delete "$gd" 2>/dev/null
  [ "$seed" != none ] && seed_restore "$u" "$seed"
  if [ -n "$phase" ]; then
    SIMCTL_CHILD_TITHE_SESSION_PHASE="$phase" xcrun simctl launch "$u" "$BID" ${args[@]+"${args[@]}"} >/dev/null
  else
    xcrun simctl launch "$u" "$BID" ${args[@]+"${args[@]}"} >/dev/null
  fi
  sleep_s "${WAIT:-9}"
  xcrun simctl io "$u" screenshot "$OUT/$name.png" >/dev/null 2>&1 && echo "ok   $name" || echo "FAIL $name"
  [ "$seed" != none ] && echo "     marker after launch: $(xcrun simctl spawn "$u" defaults read "$gd" tithe.fitness.earnBackActive 2>&1 | tail -1)"
}

for u in "${DEVICES[@]}"; do
  xcrun simctl boot "$u" 2>/dev/null
  appearance0=$(xcrun simctl ui "$u" appearance); size0=$(xcrun simctl ui "$u" content_size)
  xcrun simctl ui "$u" appearance dark
  xcrun simctl ui "$u" content_size large
  xcrun simctl status_bar "$u" override --time "9:41" --batteryState charged --batteryLevel 100
  # No linked account in the Keychain (it survives an uninstall), as the M4 capture scripts do.
  xcrun simctl terminate "$u" "$BID" 2>/dev/null; xcrun simctl uninstall "$u" "$BID" 2>/dev/null
  xcrun simctl install "$u" "$APP"
  xcrun simctl launch "$u" "$BID" -titheSeedObligation clearAccounts >/dev/null; sleep_s 5
  while IFS='|' read -r name udid ios route seed phase args; do
    [ "$udid" = "$u" ] || continue
    [ -n "${ONLY:-}" ] && [ "$ONLY" != "$name" ] && continue
    shot "$name" "$u" "$seed" "$phase" "$args"
  done <<< "$JOBS"
  xcrun simctl terminate "$u" "$BID" 2>/dev/null
  xcrun simctl status_bar "$u" clear
  xcrun simctl ui "$u" appearance "$appearance0"
  xcrun simctl ui "$u" content_size "$size0"
done

{ printf 'name\tdevice\tios\troute\n'
  while IFS='|' read -r name udid ios route seed phase args; do
    case "$udid" in $I17) d="iPhone 17";; $SE) d="iPhone SE";; $I18) d="iPhone 16 Pro";; $I175) d="iPhone 15 Pro";; esac
    printf '%s\t%s (%s)\t%s\t%s\n' "$name" "$d" "$udid" "$ios" "$route"
  done <<< "$JOBS"; } > "$HERE/manifest.tsv"
