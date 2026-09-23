# App icon and build 30 (2026-09-23)

Grant: register §T addendum 23, verbatim "land the new icon and move the lift to build 30".

## Gap Audit (scaled to an asset swap)

| # | Flow step | What exists (cite) | Gap | Owner |
|---|---|---|---|---|
| G1 | Home screen, Spotlight, Settings, notifications | `Tithe/Assets.xcassets/AppIcon.appiconset/AppIcon1024.png`, one universal 1024 (Contents.json); the target reads `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon` | old cream mark | this plan |
| G2 | Watch app | `TitheWatch/Assets.xcassets/AppIcon.appiconset/AppIcon1024.png`, one watchOS 1024 | old cream mark; the round mask cuts at r = 50%, the mark's farthest tip sits at about r = 41% | this plan |
| G3 | Build identity | `CURRENT_PROJECT_VERSION = 29` on 14 build configurations; extensions read `$(CURRENT_PROJECT_VERSION)` | the lift moved to 30 | this plan |

No state, no async step, no new screen: no sequence diagram or state machine applies. No string, no gated file, no `#if` (flag sites stay 32), no test file (no test references either icon or the build number: `grep -rln 'CURRENT_PROJECT_VERSION\|AppIcon' TitheTests scripts` is empty).

## Steps

1. Replace both `AppIcon1024.png` with the founder's file resized 2000 → 1024 (Lanczos), RGB, no alpha (App Store rule). Contents.json unchanged.
2. `CURRENT_PROJECT_VERSION = 29;` → `30;` on all 14 lines by `sed` (no `xcodeproj` gem). `git diff --stat` must show 14 changed lines in the project file and nothing else there.
3. Debug build to the simulator, install, capture the home screen (label: simulator, Debug, text size large, real icon).
4. Ship check behind the gate lock (floor unchanged, 2783).
5. Release archive `Tithe-2.0-30-<hash>.xcarchive`; confirm `CFBundleVersion` 30 in the app and every appex, the compiled icon in `Assets.car`; local App Store export (no upload) to prove signing.
6. Stamp STATUS, `.continue-here.md`, the launch board.

Mutation check for a pure asset swap: none meaningful; verification is the capture and the archive's `CFBundleVersion`.
