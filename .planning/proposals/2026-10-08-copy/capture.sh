#!/bin/bash
# Copy plan T4 pictures. Screenshots only: xcrun simctl, nothing tapped.
# iPhone 17 (iOS 26.2) and Apple Watch Series 11 46mm (watchOS 26.2) simulators, Debug builds,
# dark (the app is dark-only), content_size large (100%), status bar 9:41; fixture data.
set -u
I17=3B1D3859-0777-4F3F-AFF6-BEE14DA67F54
W46=8F8B842E-AC37-4993-82FB-6D4E38E96518
APP="$HOME/Library/Developer/Xcode/DerivedData/tithe-copy/Build/Products/Debug-iphonesimulator/Tithe.app"
WAPP="$HOME/Library/Developer/Xcode/DerivedData/tithe-copy-watch/Build/Products/Debug-watchsimulator/TitheWatch.app"
OUT="$(cd "$(dirname "$0")" && pwd)/captures"
BID=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$APP/Info.plist")
WBID=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$WAPP/Info.plist")
GROUP=group.com.takeyourtithe.tithe
pause() { python3 -c "import time; time.sleep($1)"; }

xcrun simctl boot "$I17" 2>/dev/null; xcrun simctl bootstatus "$I17" -b >/dev/null
xcrun simctl ui "$I17" appearance dark; xcrun simctl ui "$I17" content_size large
xcrun simctl status_bar "$I17" override --time 9:41 --batteryState charged --batteryLevel 100
phone() {  # $1 file name, rest: launch args
  local name="$1"; shift
  xcrun simctl terminate "$I17" "$BID" 2>/dev/null; xcrun simctl uninstall "$I17" "$BID" 2>/dev/null
  xcrun simctl install "$I17" "$APP"
  xcrun simctl launch "$I17" "$BID" "$@" >/dev/null; pause 9
  xcrun simctl io "$I17" screenshot "$OUT/$name.png" >/dev/null && echo "captured $name"
}
phone "E7 reading, steps-only goal (P-176, unchanged) - iPhone 17 sim, Debug, 100%, fixture" -titheScreen conseqActive -titheSeedEarnBack reading
phone "E7 reading, steps and minutes goal (P-184) - iPhone 17 sim, Debug, 100%, fixture" -titheScreen conseqActive -titheSeedEarnBack readingCompound
xcrun simctl status_bar "$I17" clear

xcrun simctl boot "$W46" 2>/dev/null; xcrun simctl bootstatus "$W46" -b >/dev/null
watch() {  # $1 file name, rest: launch args
  local name="$1"; shift
  xcrun simctl terminate "$W46" "$WBID" 2>/dev/null; xcrun simctl uninstall "$W46" "$WBID" 2>/dev/null
  xcrun simctl install "$W46" "$WAPP"
  xcrun simctl launch "$W46" "$WBID" "$@" >/dev/null; pause 8
  xcrun simctl io "$W46" screenshot "$OUT/$name.png" >/dev/null && echo "captured $name"
}
watch "Watch, Begin dimmed, apps not set up (unchanged) - Watch S11 46mm sim, Debug, fixture" -titheSeedBeginBlocked appsNotSetUp
watch "Watch, Begin dimmed, Philanthropy stored (P-185) - Watch S11 46mm sim, Debug, fixture" -titheSeedBeginBlocked pathComingSoon
