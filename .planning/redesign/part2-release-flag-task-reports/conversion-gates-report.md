# Conversion gates report — three money-path conversions (link v3, paywall v2, Settings re-link)

Founder grant (verbatim): "D-R1 a, convert link v3, paywall v2, settings re-link". Controller
applied three staged proposals unmodified on top of `2b45527`: `8957178` (link v3), `63e8232`
(paywall v2), `dd37e17` (Settings re-link). This report is the gate run that follows.

## HEAD

Starting HEAD (before this gate run): `dd37e179a1fd6f029810c2114f99cdf74164774e`.

**Note:** while the full suite was running (between the focused run and the full run), another
commit landed directly on `redesign-2026-09`: `1ef94b12d13552ea30251f55c10297f6d956cbda`
("plan: the shield line stops promising an exit (P-48, FD-121(a)); founder ruling recorded
(register §T addendum 3)"), timestamped 10:13:01, touching only `.planning/SPEC-DELTA-REGISTER-
2026-08-11.md` and a new `.planning/plans/2026-09-19-shield-line-p48.md` — no Swift, test, or
pbxproj file. It carries no Swift/test-file overlap with this gate's scope, so it does not affect
any measured count or verdict below, but it is a second writer landing on this branch mid-run
(one-writer-per-branch governance) and is flagged here rather than silently absorbed.

Final HEAD after this gate run (floor commit): `d4ed3f8d54fabe40cd24087bb3f977c76b41ce75`.

## Step 2 — focused classes (erased-state not required; ran on the already-booted lane sim
`21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData `tithe-redesign-p3`)

All 12 named classes executed, all passed, 0 failures:

| class | executed |
|---|---|
| `MoneyPathDigestPinTests` | 1 |
| `BankConnectionServiceTests` | 7 |
| `LinkAccountsLiveBridgeTests` | 9 |
| `LinkAccountsPolicyTests` | 5 |
| `LinkFailureMapperTests` | 6 |
| `SignInErrorCopyTests` | 3 |
| `RedesignLinkFlowModelTests` | 14 |
| `RedesignOnboardingContainerPinTests` | 2 |
| `PaywallLiveBridgeTests` | 5 |
| `ReleaseFixtureBoundaryPinTests` | 11 |
| `RedesignTabsFlowPinTests` | 15 |
| `RedesignTokenPinTests` | 33 |
| **Total (Selected tests)** | **111** |

`ReleaseFixtureBoundaryPinTests` (the class named most likely to object, since the converted
patches add files and touch `Tithe/Debug/ScreenFixtures.swift`) passed clean: 11/11, 0 failures —
no DEBUG-only seed token found outside a swept fence.

Log: `.superpowers/sdd/2026-09-19-redesign-flag-release/conversion-logs/focused.log`.

## Step 3 — full suite, once, on an erased lane sim

Erased `21BBED78-8619-4DEC-863D-BC0822AC0764`, booted, ran the whole `Tithe` scheme.

**Executed 2548 tests, with 4 tests skipped and 0 failures (0 unexpected). TEST SUCCEEDED.**

Measured total (2548) matches the expected arithmetic exactly — no diff needed:

```
2511 (measured baseline at 8c1d30a, already includes token-migration A1's +5 over the prior
      floor of 2506)
+ 6  (flag plan Task 1: 189c6db +4, f4a5642 +2)                         = 2517
+ 25 (link v3, 8957178)                                                  = 2542
+ 5  (paywall v2, 63e8232)                                                = 2547
+ 1  (Settings re-link, dd37e17)                                          = 2548
```

Per-commit breakdown, confirmed by diffing `func test` counts across `2b45527..8957178`,
`8957178..63e8232`, `63e8232..dd37e17`:
- link v3 (+25): `BankConnectionServiceTests` +1, `LinkAccountsLiveBridgeTests.swift` +17 across
  its two classes (`LinkAccountsHandoffTests` +8, `LinkAccountsLiveBridgeTests` +9),
  `LinkAccountsPolicyTests` +5, `RedesignLinkFlowModelTests` +2 net (the Dwolla-funding-source
  sweep renamed/widened to the witness model — `test_bridgeProtocolHasNoLiveConformerOnTheLane`
  → `test_noOnboardingSurfaceCallsCreateDwollaFundingSource`, not a deletion), `LinkFailureCopyTests`
  +0, `MoneyPathDigestPinTests` +0 (re-pin only).
- paywall v2 (+5): `PaywallLiveBridgeTests` +5, `RedesignOnboardingContainerPinTests` net 0
  (rewritten in place).
- Settings re-link (+1): `LinkFailureCopyTests` +1, `RedesignLinkFlowModelTests` net 0.

No test was deleted by any of the three commits.

Log: `.superpowers/sdd/2026-09-19-redesign-flag-release/conversion-logs/full.log`.

No warning newly appears that mentions any file touched by the three conversions
(`LinkAccountsHandoff.swift`, `LinkAccountsLiveBridge.swift`, `LinkAccountsPolicy.swift`,
`LinkCommitmentText.swift`, `RedesignLinkFlow.swift`, `RedesignOnboardingContainerView.swift`,
`LinkChooseScreen.swift`, `Screen9B_LinkAccounts.swift`, `BankConnectionService.swift`,
`PaywallLiveBridge.swift`, `ScreenFixtures.swift`, `SettingsView.swift`) — checked by grepping
`warning:` in `full.log` against that file list; zero hits. The only build warning in the log is
the pre-existing, unrelated Firebase dSYM/`DEBUG_INFORMATION_FORMAT` warning.

## Step 4 — floor moved

`scripts/ship-check.sh`: `MIN_IOS_TESTS` `2506` → `2548`.
`scripts/ship-check-history.md`: entry appended in the same commit, carrying the arithmetic by
contributor (token-migration A1 +5 `34ca24f`; flag plan Task 1 +6, `189c6db` +4 / `f4a5642` +2;
link v3 +25 `8957178`; paywall v2 +5 `63e8232`; Settings re-link +1 `dd37e17`).

Commit: `d4ed3f8d54fabe40cd24087bb3f977c76b41ce75` —
`chore(gate): floor 2506 → 2548 (token A1, Release-boundary guard, three money-path conversions; measured)`.

## Step 5 — ship check

Shut down all sims; erased `iPhone 17` (`EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`); ran
`bash scripts/ship-check.sh` with defaults (simulator "iPhone 17", DerivedData `tithe-shipcheck`).

**VERDICT: `PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.`**

Four sections:
1. **iOS tests (iPhone 17):** `Executed 2548 tests, with 4 tests skipped and 0 failures (0 unexpected)` — PASS. (A benign `CoreData: error: Failed to stat path '.../default.store'` / sandbox message appears once at app-under-test teardown on the freshly-erased sim — pre-existing first-launch noise, not a test failure, does not affect the verdict.)
2. **Backend tests:** `Test Suites: 9 passed, 9 total`, `Tests: 104 passed, 104 total` — PASS (meets `MIN_BACKEND_TESTS=104`).
3. **Release build:** no `error: ` lines, exit 0 — PASS. This is the Release-configuration build where the bank service runs `.live`.
4. **Amount clamp literals:** no inline `min(max(` literal found outside the policy helpers — PASS.

Log: `.superpowers/sdd/2026-09-19-redesign-flag-release/conversion-logs/ship-check.log`.

## Step 6 — final state

`git status --short` empty after the floor commit.

## Nothing failed

Every gate in this run passed. Nothing to report as a failure.
