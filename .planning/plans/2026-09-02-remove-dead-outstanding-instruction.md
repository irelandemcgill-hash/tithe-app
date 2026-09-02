# Remove dead `CopyBank.Home.outstandingInstruction` (2026-09-02)

Disposition of the Task 11 report's "Concerns" disclosure (out of Task 11's
scope; see `.superpowers/sdd/2026-08-31-tabs-surfaces-plan/task-11-report.md`).

## Fact (verified-in-code, 2026-09-02)

`grep -rn "outstandingInstruction" --include="*.swift" .` returns exactly two
hits: the definition (`Tithe/Utilities/CopyBank.swift:466`) and its own pin
(`TitheTests/HomeCopyTests.swift:48`). No live view or wiring reads it —
`HomeView.swift`'s `.outstanding` hero case renders
`obligationNote(record:lapsed:unlinked:others:)` instead (built earlier in
Slice 5; approved by Tasks 4 and 8's reviews). A constant whose only caller is
its own pin is dead code plus a pin guarding nothing.

## Change

1. `Tithe/Utilities/CopyBank.swift` — delete line 466
   (`static let outstandingInstruction = "Complete the transfer you set."`)
   and its adjoining blank line.
2. `TitheTests/HomeCopyTests.swift` — delete the `outstandingInstruction` row
   (line 48) from `testHomeCopyPinsExactly`'s pins array.

No other files. The mutant this pin would have caught (editing the string) is
now uncatchable by definition — the string no longer exists; compilation of
the pins array is itself the tripwire (a stale row fails to compile).

## Verification

- Scoped: `xcodebuild test -project Tithe.xcodeproj -scheme Tithe
  -only-testing:TitheTests/HomeCopyTests -destination 'platform=iOS
  Simulator,name=iPhone 17' -derivedDataPath
  ~/Library/Developer/Xcode/DerivedData/tithe-tabs-deadcopy` → green.
- Full suite with pinned `-resultBundlePath`, counted via `xcrun
  xcresulttool test-results summary`. Expectation: total unchanged from 1442
  (a pins-array row is not a test method), so `MIN_IOS_TESTS=1442` in
  `scripts/ship-check.sh` stands. Confirm against the actual count, not the
  expectation; adjust the floor only if the count says so, in the same commit.

## Commit

One `chore:` commit staging ONLY this change — the worktree carries unrelated
in-flight Task 13 (Clarity) edits in CopyBank.swift that must not be swept in
(stage via a filtered patch, not `git add` on the whole file).
