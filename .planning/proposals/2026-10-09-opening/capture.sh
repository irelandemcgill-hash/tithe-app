#!/bin/bash
# Opening plan T4 pictures. Screenshots only: xcrun simctl, nothing tapped.
# Simulators, Debug build, dark, content_size large (100%), status bar 9:41, board photos (D1).
set -u
APP="$HOME/Library/Developer/Xcode/DerivedData/tithe-opening/Build/Products/Debug-iphonesimulator/Tithe.app"
OUT="$(cd "$(dirname "$0")" && pwd)/captures"
BID=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$APP/Info.plist")
I17=3B1D3859-0777-4F3F-AFF6-BEE14DA67F54; SE=1C27CF0D-9EDC-41FC-9BEF-9F1E630AF277
pause() { python3 -c "import time; time.sleep($1)"; }
prep() { xcrun simctl boot "$1" 2>/dev/null; xcrun simctl bootstatus "$1" -b >/dev/null
  xcrun simctl ui "$1" appearance dark; xcrun simctl ui "$1" content_size large
  xcrun simctl status_bar "$1" override --time 9:41 --batteryState charged --batteryLevel 100; }
shot() { local u="$1" name="$2"; shift 2
  xcrun simctl terminate "$u" "$BID" 2>/dev/null; xcrun simctl uninstall "$u" "$BID" 2>/dev/null
  xcrun simctl install "$u" "$APP"; xcrun simctl launch "$u" "$BID" "$@" >/dev/null; pause 8
  xcrun simctl io "$u" screenshot "$OUT/$name.png" >/dev/null 2>&1 && echo "captured $name"; }
prep $I17
for n in 1 2 3 4 5; do shot $I17 "iPhone 17 - 0$n Beat $n - sim, Debug, 100%, board photo" -titheScreen manifesto -titheSeedOpeningBeat $n; done
shot $I17 "iPhone 17 - 09 How it works (after Set the terms) - sim, Debug, 100%, board photo" -titheScreen howItWorks
xcrun simctl status_bar $I17 clear
prep $SE
for n in 1 2 3 4 5; do shot $SE "iPhone SE - 0$n Beat $n - sim, Debug, 100%, board photo" -titheScreen manifesto -titheSeedOpeningBeat $n; done
shot $SE "iPhone SE - 09 How it works - sim, Debug, 100%" -titheScreen howItWorks
xcrun simctl status_bar $SE clear
