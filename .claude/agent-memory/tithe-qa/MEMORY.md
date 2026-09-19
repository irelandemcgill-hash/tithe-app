# tithe-qa — persistent memory

Curated lessons that supplement the hand-written sections in `.claude/agents/tithe-qa.md`. Newest first. Keep entries short; prune what the agent file has absorbed.

## Index

- [Driving a Release build](reference_release_build_driving.md) — AX tap-by-label, address the sim window BY NAME, read the container plist not `defaults`, log pitfalls
- [Text-size cap](reference_text_size_cap.md) — 135% cap = simctl `accessibility-medium`; md5 three-way proves the cap holds

## Environment

- **2026-09-19: lane sim is `tithe-p3-sim` 21BBED78 (iOS 26.5), DerivedData `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3`, `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.** The 4206FD84 sim in the agent file is from the old machine. The 506-test baseline below is also old: the redesign plan cites a `scripts/ship-check.sh` floor of 2506 (their number, not measured by this agent).

- **2026-07-21: `/tmp` derived data does not survive overnight.** macOS purged `/tmp/tithe-dd` between evening and morning runs, leaving SPM checkouts (plaid-link-ios-spm, firebase-ios-sdk) half-deleted. Symptom: `xcodebuild` exit code 74, "package manifest ... cannot be accessed", zero test output. Fix: `rm -rf /tmp/tithe-dd` and rerun (full re-resolve, adds several minutes). For runs that must span a day boundary, prefer a derived data path outside `/tmp`.
- **2026-07-20: test-suite baseline is 506 tests, 0 failures, 4 skipped** (measured on iPhone 17 Pro sim 4206FD84, iOS 26.2). The agent file's stated baseline of 345 is stale — the suite grew. Skip set is still 4.

## Harness

- **2026-07-21: capture xcodebuild exit codes with `bash -c` and an explicit `echo "EXIT=$?"`.** `${PIPESTATUS[0]}` silently expands empty under the default zsh shell, which can make a failed run look like a quiet success. An empty grep result from the log is a finding about the run, never evidence of passing.
