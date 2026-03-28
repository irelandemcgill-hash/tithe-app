---
phase: 05
slug: shield-ui-branding
status: complete
nyquist_compliant: true
created: 2026-03-24
---

# Phase 05: Shield UI Branding — Validation Strategy

## Test Framework

| Property | Value |
|----------|-------|
| Framework | XCTest (existing iOS 17+) |
| Config | Tithe.xcodeproj scheme "TitheTests" |
| Quick run | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16e' -only-testing:TitheTests/ShieldBrandingTests 2>&1 \| tail -20` |
| Full suite | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16e' 2>&1 \| tail -30` |

## Requirements → Test Map

| Req ID | Behavior | Test Type | Test Name |
|--------|----------|-----------|-----------|
| FOCUS-02 | Court Green color matches #1B3A2D | unit | testCourtGreenColorValue |
| FOCUS-03 | Quote written to App Group on session start | unit | testQuoteWrittenOnSessionStart |
| FOCUS-03 | Quote is from CopyBank pool | unit | testQuoteIsFromCopyBank |
| FOCUS-06 | Fallback quote when App Group empty | unit | testActiveQuoteFallback |
| FOCUS-02 | Branded shield renders on device | manual | Physical device smoke test |
| FOCUS-06 | Shield appears for all token types | manual | Physical device category test |

## Sampling Rate

- **Per task commit:** ShieldBrandingTests only
- **Per wave merge:** Full suite
- **Phase gate:** Full suite green + physical device smoke test

## Wave 0 Gaps

All 4 unit tests are created in Plan 05-01 Task 1. No pre-existing tests to validate.

---

## Validation Audit 2026-03-28
| Metric | Count |
|--------|-------|
| Automated tests | 4 (ShieldBrandingTests: Court Green color, quote written, quote from CopyBank, fallback quote) |
| Manual-only items | 2 (branded shield renders on device, shield appears for all token types) |
| Gaps remaining | 0 automatable gaps |
| Status | COMPLIANT |
