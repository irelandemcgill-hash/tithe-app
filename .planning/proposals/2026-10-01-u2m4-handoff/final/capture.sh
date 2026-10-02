#!/bin/bash
# Final picture set for staged/u2m4-handoff. Screenshots only: xcrun simctl, nothing tapped.
# Settings on every device: dark, content_size large (100%), status bar 9:41 charged 100%.
# Each shot terminates, uninstalls and reinstalls the app, deletes the App Group domain, then
# launches with the given arguments:
#   live cover      TITHE_SESSION_PHASE=active, -titheSeedSession sessionActiveBoard, -titheSeedShieldPaused
#   fixture route   -titheScreen <node> through DebugScreenRouter (fixture data, the live mapping)
# The device's appearance, text size and status bar are put back at the end.
# Usage: capture.sh [UDID ...]   (default: iPhone 17 and iPhone SE); ONLY="<name>" takes one picture.
set -u
DD=/Users/irelandmcgill/Library/Developer/Xcode/DerivedData/tithe-u2m4h
APP="$DD/Build/Products/Debug-iphonesimulator/Tithe.app"
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/app"
mkdir -p "$OUT"
BID=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$APP/Info.plist")
GROUP=group.com.takeyourtithe.tithe

I17=3B1D3859-0777-4F3F-AFF6-BEE14DA67F54
SE=1C27CF0D-9EDC-41FC-9BEF-9F1E630AF277

U2ARGS="-titheSeedSession sessionActiveBoard -titheSeedShieldPaused"
# name | udid | ios | route | phase | launch arguments
JOBS="U2 14 apps|$I17|26.2|live cover|active|$U2ARGS -titheSeedSessionShieldedCount 14
U2 one app|$I17|26.2|live cover|active|$U2ARGS -titheSeedSessionShieldedCount 1
U2 no count|$I17|26.2|live cover|active|$U2ARGS
E7 reading|$I17|26.2|fixture route||-titheScreen conseqActive -titheSeedEarnBack reading
E7 counting|$I17|26.2|fixture route||-titheScreen conseqActive -titheSeedEarnBack single
E7 no goal|$I17|26.2|fixture route||-titheScreen conseqActive -titheSeedEarnBack none
E7 timeout with a goal on record|$I17|26.2|fixture route||-titheScreen conseqActive -titheSeedEarnBack timeout
E8c single goal|$I17|26.2|fixture route||-titheScreen conseqExpired
E8c compound|$I17|26.2|fixture route||-titheScreen conseqExpired -titheSeedFitnessExit compoundBothShort
SE U2 14 apps|$SE|26.2|live cover|active|$U2ARGS -titheSeedSessionShieldedCount 14
SE U2 one app|$SE|26.2|live cover|active|$U2ARGS -titheSeedSessionShieldedCount 1
SE U2 no count|$SE|26.2|live cover|active|$U2ARGS
SE E7 reading|$SE|26.2|fixture route||-titheScreen conseqActive -titheSeedEarnBack reading
SE E7 counting|$SE|26.2|fixture route||-titheScreen conseqActive -titheSeedEarnBack single
SE E7 no goal|$SE|26.2|fixture route||-titheScreen conseqActive -titheSeedEarnBack none
SE E7 timeout with a goal on record|$SE|26.2|fixture route||-titheScreen conseqActive -titheSeedEarnBack timeout
SE E8c single goal|$SE|26.2|fixture route||-titheScreen conseqExpired
SE E8c compound|$SE|26.2|fixture route||-titheScreen conseqExpired -titheSeedFitnessExit compoundBothShort"

DEVICES=("$@"); [ ${#DEVICES[@]} -eq 0 ] && DEVICES=("$I17" "$SE")

sleep_s() { python3 -c "import time; time.sleep($1)"; }
gdomain() { echo "$(xcrun simctl get_app_container "$1" "$BID" "$GROUP")/Library/Preferences/$GROUP"; }

shot() {   # $1 name, $2 udid, $3 phase, $4 args
  local name="$1" u="$2" phase="$3" gd; local -a args; read -r -a args <<< "$4"
  xcrun simctl terminate "$u" "$BID" 2>/dev/null
  xcrun simctl uninstall "$u" "$BID" 2>/dev/null
  xcrun simctl install "$u" "$APP"
  gd="$(gdomain "$u")"
  xcrun simctl spawn "$u" defaults delete "$gd" 2>/dev/null
  if [ -n "$phase" ]; then
    SIMCTL_CHILD_TITHE_SESSION_PHASE="$phase" xcrun simctl launch "$u" "$BID" ${args[@]+"${args[@]}"} >/dev/null
  else
    xcrun simctl launch "$u" "$BID" ${args[@]+"${args[@]}"} >/dev/null
  fi
  sleep_s "${WAIT:-9}"
  xcrun simctl io "$u" screenshot "$OUT/$name.png" >/dev/null 2>&1 && echo "ok   $name" || echo "FAIL $name"
}

for u in "${DEVICES[@]}"; do
  xcrun simctl boot "$u" 2>/dev/null
  appearance0=$(xcrun simctl ui "$u" appearance); size0=$(xcrun simctl ui "$u" content_size)
  xcrun simctl ui "$u" appearance dark
  xcrun simctl ui "$u" content_size large
  xcrun simctl status_bar "$u" override --time "9:41" --batteryState charged --batteryLevel 100
  # No linked account in the Keychain (it survives an uninstall).
  xcrun simctl terminate "$u" "$BID" 2>/dev/null; xcrun simctl uninstall "$u" "$BID" 2>/dev/null
  xcrun simctl install "$u" "$APP"
  xcrun simctl launch "$u" "$BID" -titheSeedObligation clearAccounts >/dev/null; sleep_s 5
  while IFS='|' read -r name udid ios route phase args; do
    [ "$udid" = "$u" ] || continue
    [ -n "${ONLY:-}" ] && [ "$ONLY" != "$name" ] && continue
    shot "$name" "$u" "$phase" "$args"
  done <<< "$JOBS"
  xcrun simctl terminate "$u" "$BID" 2>/dev/null
  xcrun simctl status_bar "$u" clear
  xcrun simctl ui "$u" appearance "$appearance0"
  xcrun simctl ui "$u" content_size "$size0"
done

{ printf 'name\tdevice\tios\troute\n'
  while IFS='|' read -r name udid ios route phase args; do
    case "$udid" in $I17) d="iPhone 17";; $SE) d="iPhone SE";; esac
    printf '%s\t%s (%s)\t%s\t%s\n' "$name" "$d" "$udid" "$ios" "$route"
  done <<< "$JOBS"; } > "$HERE/manifest.tsv"
