# Release-day fix wave — notes

**Branch `fix/release-day-wave`, worktree-isolated, base `b739ad6` on `redesign-2026-09`.**
Four commits, landable selectively, in the order below. Written 2026-09-19.

Scope is the whole-plan review's rulings W-1 … W-4
(`.superpowers/sdd/2026-09-19-redesign-flag-release/progress.md`). F4, F5 and F7 were recorded
to the founder as FD-126 by that review and carry no code here.

---

## Suite, builds, gates

| | |
|---|---|
| **iOS suite, measured** | **2581 tests, 4 skipped, 0 failures** (one full run, lane simulator) |
| Arithmetic | floor **2568** + 3 (commit 1) + 8 (commit 2) + 2 (commit 3) = **2581**. Measured = arithmetic. |
| **Debug build, simulator** | BUILD SUCCEEDED |
| **Release build, simulator** | BUILD SUCCEEDED |
| `MoneyPathDigestPinTests` | PASSES. No digest-pinned file changed: `git diff b739ad6..HEAD` touches none of the ten. |
| Flag-site count | **32**, split **8 / 21 / 3** (`TitheApp.swift` 8 — the ninth `grep` hit at `:794` is prose inside a comment, not a directive — `HomeView.swift` 21, `SessionSetupView.swift` 3). Unchanged from `b739ad6`; none of those three files is touched by this branch. |
| Backend | **unchanged** (`git diff b739ad6..HEAD -- backend/` is empty). Its jest suite was NOT run: `jest` is not on `PATH` in a non-interactive shell on this machine (a known lane condition). The F9 mutant edited `index.js` and it was restored byte-for-byte. |
| Design linter, token pins, a11y corpus, middle-dot ban | all pass |
| Simulator / DerivedData | iPhone 17 Pro `E8ABAB3C-B453-4E75-99E2-B8084043B39E`, `~/Library/Developer/Xcode/DerivedData/tithe-proposals`. The forbidden sim `21BBED78…`, DerivedData `tithe-redesign-p3` and `scripts/ship-check.sh` were not used. |

Nothing was pushed; no shared ref was reset; nothing was stashed or cleaned.

---

## Commit 1 — W-1: three pins and one doc line

`test: the production witness closure, the Settings outcome gate and the obligations cap are pinned (whole-plan review W-1)`

**No production file changed.** Tests and one document line only.

### F3 — the default `onWitnessCheck` closure
Every case in `SettlementWitnessTests` injects the seam, so all of them pass with the
default closure (`Tithe/Services/SettlementService.swift:119-126`) deleted outright. That
closure is the only place the shipping app builds `others:` from the store, and it is what
makes FD-123(c) true in production.

- **Pin:** `TitheTests/SettlementWitnessTests.swift`,
  `testTheDefaultWitnessClosureCarriesTheOtherObligationsFromTheStore`. The body is sliced by
  brace matching (a local `braceBody(after:in:)`, the helper `ScheduleAdoptionTests` already
  carries), never a fixed-length prefix, so it cannot pass vacuously.
- **Red → green:** green on the untouched file; the red is the mutant below.
- **Mutant:** `others:` argument removed from the closure. **Killed by three named
  assertions** — "must pass `others:`", "must be built from the STORE", "must come from the
  pure filter". `MoneyPathDigestPinTests` fired on the same edit as expected; the kill that
  counts is this pin's. File restored by editor, `git diff` clean before the commit.

### F8 — the Settings re-link outcome gate
`testSettingsRelinkRunsTheSameWitnessSequenceAsOnboarding` proved only that the handoff call
was TYPED into `SettingsView`; it passed unchanged if the awaited outcome was discarded.

- **Pin:** `TitheTests/LinkFailureCopyTests.swift`,
  `testSettingsRelinkLetsTheAwaitedOutcomeGateTheStateChange`. For each purpose: the revert
  and the mapper line live inside `switch outcome`'s `.failed, .exited` arm, that switch
  precedes the state write, and the `.linked` arm does not revert.
- **Mutants, both killed:** (a) failure arm stops reverting → *"the source re-link never
  reverts the optimistic account write"*; (b) revert hoisted above the switch →
  *"the source revert runs BEFORE the outcome is examined"*. `SettingsView.swift` restored.

### F9 — the obligations cap twin
`WitnessRuleTests` does not read the JS, so the cap was asserted against a hand-typed 25 on
the Swift side only.

- **Pin:** `TitheTests/WitnessCheckServiceTests.swift`,
  `testTheObligationsCapIsTheSameNumberInBothLanguages` — reads
  `MAX_OBLIGATIONS_PER_CALL` out of `backend/functions/index.js:206` and compares it with
  `WitnessCheckService.maxObligationsPerCall` (`:120`). Same "founder-tunable in both
  languages or neither" discipline `WitnessRuleTests` states for `windowDays`/`graceDays`.
- **Mutant:** JS cap 25 → 10. **Killed** — *"the obligations cap is founder-tunable in BOTH
  languages or neither"*. `index.js` restored byte-for-byte.

### FD-125(b) citation
`.planning/FOUNDER-OPEN-DECISIONS.md` read `:33,54,62,91`, of which `:33`, `:54` and `:91`
are doc-comment prose. Corrected visibly and dated to the gate
(`Tithe/Components/Redesign/TitheAccessibilitySizeFallback.swift:61-63`, `Gate.usesFallback`)
and the branch it drives (`:68`).

**Files:** `TitheTests/SettlementWitnessTests.swift`, `TitheTests/LinkFailureCopyTests.swift`,
`TitheTests/WitnessCheckServiceTests.swift`, `.planning/FOUNDER-OPEN-DECISIONS.md`.

---

## Commit 2 — W-2 / F2: the redesign link steps say why a link failed

`fix(link): the redesign link steps state why a link failed, in the shipped words (whole-plan review W-2)`

**The defect.** `LinkAccountsLiveBridge` computed `BankConnectionService.memberLine(...)` on
its token-fetch arm and handed it to `TitheLog` alone; `RedesignLinkFlowModel` acted on
`.linked` and discarded everything else; neither link screen took an error. A member whose
token fetch or public-token exchange failed tapped Continue, the pill came back, and nothing
said anything — while both SHIPPED surfaces on the same rail show a line
(`Screen9B_LinkAccounts.swift:222`, `:310`, `:577`, `:621`; `SettingsView.swift:908`, `:944`).

**The shape.** `LinkAccountsBridge` gains `var failureLine: String? { get }`; the live bridge
publishes it (cleared at the start of every attempt) and maps an exchange failure with a
local `linkFailureLine(purpose:)` identical in behaviour to the two shipped copies
(`Screen9B_LinkAccounts.swift:651-656`, `SettingsView.swift:964-969`). `LinkAccountsHandoff`
is **untouched** — it is shared with both shipped screens, so the mapping stays at the caller,
exactly as those two do it. The model carries the line to the step; the two screens draw it.

### Strings drawn, and where they already ship
No new string. All three are `CopyBank.LinkFailure`, reached only through
`BankConnectionService.memberLine(for:purpose:)` (`:39-54`):

| String | Constant | Already shipping at |
|---|---|---|
| "The connection to your checking account didn't go through. Try again in a moment." | `CopyBank.LinkFailure.tokenFetchSource` (`:1921`) | `Screen9B_LinkAccounts.swift:222`, `SettingsView.swift:908` |
| "The connection to your destination account didn't go through. Try again in a moment." | `CopyBank.LinkFailure.tokenFetchDestination` (`:1924`) | `Screen9B_LinkAccounts.swift:310`, `SettingsView.swift:944` |
| "The connection couldn't be completed. Try again, or choose a different bank." | `CopyBank.LinkFailure.exchangeFailed` (`:1930`) | `Screen9B_LinkAccounts.swift:577`, `:621` |

No register row is added: these are not new member-facing strings, and they reach the
redesign surface through the same mapper, not by being retyped.

### A cancel says nothing
Only `.failed` earns a line. A member who closed Plaid Link chose to, and the shipped
screen's own `onExit` calls `handleExit()` and dismisses, showing nothing
(`Screen9B_LinkAccounts.swift:113-116`); its `.failed, .exited` arm sits inside
`handleLinkSuccess`, which a cancel never reaches. (Note for the founder: `SettingsView`'s
re-link arms DO show a line on `.exited` — a shipped divergence between two surfaces, left
alone here and not fixed under a freeze.)

### Drawing
The house notice-caption recipe, **inlined per screen** exactly as
`RedesignHomeScreen.noticeLine` and `HomeIdleScreen.noticeLine` are — no new primitive, no
new token, during a design freeze:

- `LinkCheckingScreen`: `TitheTypography.subtitleSmall` / `TitheColors.creamInk.opacity(TitheOpacity.faint)`, leading, in `bottomCTAs` above the pill.
- `LinkConsentScreen`: `TitheTypography.bodySmall` / `TitheDark.ink62`, centred to match that screen's centred head, in `bottomBlock` above the pill.
- Both carry `.titheLineBox`, `.fixedSize` (so a two-line mapper string wraps instead of clipping), `.accessibilityLabel`, and `TitheAccessibility.announce(_:)` on appear — the seam `SignInView.swift:74-79` already uses to announce an inline error line.
- **No rouge.** Deliberately NOT the permissions denial's alert: failure has no colour here (`CLAUDE.md` Do-NOT 7).
- `failureLine` defaults to `nil` on both screens, so every fixture and reference capture is unchanged.

### Tests
- **Red:** five model tests failed to compile — *"value of type 'RedesignLinkFlowModel' has no member 'failureLine'"*.
- **Green:** 8 new tests in `RedesignLinkFlowModelTests` (failed source sets the line and stays on the step; failed destination the same; a retry clears before the next outcome; a cancelled source link says nothing; a cancelled destination link says nothing; a successful link clears and advances; both screens draw the model's line; the bridge publishes what it used to only log).
- **Mutant "line never set":** `failureLine = memberLine` deleted from the bridge → *"the token-fetch arm must keep the mapper's line rather than only logging it"*. Killed.
- **Mutant "line shown on cancel":** the model's `else if case .failed` widened to a bare `else`. **The first version of the cancel test SURVIVED this**, because the stub bridge happened to report nil alongside `.exited`. The test was strengthened to hand `.exited` a line anyway — so the rule is pinned on the model, not on a happy nil — and the mutant then died: *"a member who closed Plaid Link chose to; only a .failed outcome earns a line"*.
- Regression: `RedesignLinkFlowPinTests`, `LinkAccountsLiveBridgeTests`, `LinkAccountsSeededBridgeTests`, `OnboardingSeedTests`, `ReleaseFixtureBoundaryPinTests`, `RedesignOnboardingContainerPinTests` — 95 tests, 0 failures.

### Captures
`simulator iPhone 17 Pro (E8ABAB3C) · Debug · text size 100% · seeded route`
(`-titheSeedOnboarding linkAccounts -titheSeedMethod future -titheSeedLink checking|consent
-titheSeedLinkOutcome failed`), in this folder. **Looked at, not assumed:**

- `linkChecking-normal.png` — the node through the real route, unchanged: headline, sub, five institution rows, pill, "I'll do this later". No caption, as intended.
- `linkChecking-failed.png` — after Continue: one leading-aligned line, *"The connection couldn't be completed. Try again, or choose a different bank."*, wrapping to two lines in the empty space above the pill, at the faint cream rung. The pill did not move; the rows did not move; no icon, no rule, no colour. The line hugs the pill at the 8pt CTA gap, which reads as attached to the retry it explains.
- `linkConsent-normal.png` / `linkConsent-failed.png` — same, centred to match that screen's centred head, landing in the large gap the screen already has between the third row and the CTA. The gradient block grew upward into dead space; the CTA and "I'll do this later" are where they were.

### DEBUG only
`-titheSeedLinkOutcome` gains a third value, `failed`, so the error state is capturable
through the real route (`OnboardingSeed.link`, `SeededLinkAccountsBridge.failureLine`). No
production hook. The live route reaches the same state through the real mapper.

**Files:** `LinkAccountsBridge.swift`, `LinkAccountsLiveBridge.swift`, `RedesignLinkFlow.swift`,
`RedesignLinkFlowModel.swift`, `RedesignOnboardingContainerView.swift`, `LinkCheckingScreen.swift`,
`LinkConsentScreen.swift`, `Tithe/Debug/OnboardingSeed.swift`, plus
`RedesignLinkFlowModelTests.swift` and `RedesignLinkFlowPinTests.swift`.

---

## Commit 3 — W-3 / F1: restore purchases on the redesign paywall

`feat(paywall): restore purchases on the redesign paywall (FD-29; Guideline 3.1.1) — awaiting the founder's word to land`

> **FD-29 is the founder's. This commit is built and separable; the controller lands it only
> on the founder's word.**

**Why it is critical.** Since the Release flip the redesign paywall IS the App Store paywall,
and it drew no restore control. `RedesignPaywallFlowModel.restore()` has handled all three
outcomes since plan 3 Task 1 and nothing called it; `SettingsView` has no restore either. A
member who reinstalls had no way back to a subscription they are already paying for. App
Review Guideline 3.1.1 requires the control.

**The control.** ONE `TitheQuietTextButton` under the pill — the redesign's own text-action
primitive, already used for "I'll do this later" on both link screens: 44pt tall,
`bodySmall` at the soft ink rung, no fill, no capsule, nothing hand-rolled. 8pt gap, the same
`LinkCheckingScreen.Metrics.ctaGap` uses for that pairing. The shipped precedent is
`Screen13_Paywall.swift:280`, a `QuietAction` under the CTA.

**Strings.** Label **"Restore purchases"**, verbatim from `Screen13_Paywall.swift:280`.
**Register row P-50 added, status `proposed` — NOT final**, citing that shipped line; the
founder finalises it on this surface. The two neighbouring paywall rows' `file:line` columns
were refreshed, since `Copy` moved. The three restore outcomes need no text of their own:
entitled advances through the same once-only gate a purchase uses, not-entitled shows
nothing, and a failure shows its StoreKit message in the section's existing alert
(`RedesignPaywallFlow.Copy.alertTitle`/`alertDismiss`, already registered) — the shipped
screen's own behaviour at `Screen13_Paywall.swift:284-292`.

**In flight.** `isRestoreEnabled` is `restore()`'s own guard drawn (prepared, nothing in
flight, not advanced). Deliberately NOT `isPrimaryEnabled`, which also goes false when no
product loaded — exactly the state a returning subscriber needs restore in, and the state
the shipped screen keeps its own restore reachable in (`Screen13_Paywall.swift:225-240`). No
spinner is invented; the control goes dead, as the pill does.

**Tests.** The model's three outcomes were already covered
(`RedesignPaywallFlowModelTests` `test_restoreEntitledAdvances` / `NotEntitledStays` /
`FailedShowsMessage` / `BeforePrepareIsIgnored`) — no gap, so nothing was added there.
Two new pins in `ConvergencePinTests`:

- `testThePaywallDrawsExactlyOneRestoreControlAndItIsInEveryBuild` — exactly one call site,
  the flow wires it to exactly one `model.restore()`, and **neither file contains any `#if`**,
  so the control cannot be fenced out of the shipping build.
- `testTheRestoreLabelIsTheShippedOne` — asserts the shipped source line still carries the
  label, then that the redesign draws the same words, so the two cannot drift apart.
- **Red:** both failed before the control existed (no `restoreAction`, no wiring, no label).
- **Mutant "control removed":** killed — *"exactly ONE control invokes it"* (1 → 0).
- **Mutant "control `#if DEBUG`-fenced":** killed — *"Guideline 3.1.1 applies to the shipping
  build: the control must not be behind any compilation condition"*.

**Capture.** `paywall-with-restore.png`
(`simulator iPhone 17 Pro (E8ABAB3C) · Debug · text size 100% · fixture route -titheScreen paywall`).
**Looked at:** the control sits under the pill in the position "I'll do this later" occupies
elsewhere, at a weight that reads as clearly subordinate. It does **not** crowd the footnote —
the compliance line is tight under the plan cards (`footnoteTight`) with a large empty gap
below it, so the two never meet. Hierarchy is still CTA-first: one filled skye capsule, one
grey word underneath. **Neither purchase nor restore was tapped, on any device.**

**One consequence to weigh before landing:** the pill now shares a bottom-anchored `VStack`
with the control, so it sits about 52pt higher than `reference/paywall.png` has it. That
reference needs regenerating with this commit; it is a designed move, not drift.

**Files:** `PaywallScreen.swift`, `RedesignPaywallFlow.swift`, `RedesignPaywallFlowModel.swift`,
`TitheTests/ConvergencePinTests.swift`, `copy-register.csv`, the capture.

---

## Commit 4 — W-4: OAuth bank return, traced

`docs: OAuth bank return on the redesign link route — traced (whole-plan review W-4)`

Full trace with `file:line` for every step: `oauth-return-investigation.md` (this folder).

**The verdict in three lines:**

1. **BROKEN, and not where the reviewer thought.** `app.takeyourtithe.com` — the host the
   Plaid OAuth redirect, the associated-domains entitlement and the whole return path depend
   on — **does not exist in DNS**: NXDOMAIN at 8.8.8.8 and 1.1.1.1 on 2026-09-19, against the
   zone's own NS1 nameservers, while the apex resolves fine. The universal link can never be
   claimed, so an OAuth bank's redirect opens Safari instead of returning to Tithe.
2. **The reviewer's concern is not borne out.** `abandonPresentation()` has exactly one
   caller, `.onDisappear` on the flow (`RedesignLinkFlow.swift:159`), which neither a sheet
   presentation nor a backgrounding triggers; it cannot clear the continuation during a round
   trip the app survives. `resumeAfterTermination(from:)` is also the correct call — it is the
   only redirect entry point LinkKit 5.6.1's `Handler` protocol declares (read from the
   framework's own `.swiftinterface`).
3. **The one real in-app gap:** if iOS terminates Tithe mid-hop, the return resolves nothing
   (`activeHandler` and the link token are in-memory only), but the flow does **not** hang —
   on relaunch the restore-from-facts rule puts the member back on `checking` with a live
   pill, to start over.

**The smallest fix is not code**: a DNS record plus a hosted `apple-app-site-association` on
`app.takeyourtithe.com`. That routes to the **`tithe-website`** agent per `CLAUDE.md`'s
apex-only constraint, and touches **no file in this repo**. Surviving termination would touch
`BankConnectionService.swift`, which is digest-pinned — so it is outlined as a founder
proposal in §4(c) of the document and **not implemented**.

**This is not a redesign-route defect.** The shipped `Screen9B_LinkAccounts` uses the same
host, entitlement, handler and `continueFromOAuth`, so it is broken identically.

---

## What needs the founder's ruling

1. **FD-29 — the restore control (commit 3).** Built, pinned, captured. Land it or hold it.
   Register row P-50 is `proposed`, not final.
2. **`app.takeyourtithe.com` does not exist.** Before the 2026-09-24 walk, and before
   submission: create the host and serve the AASA, and confirm the Plaid Dashboard's
   registered redirect URI and the deployed `PLAID_REDIRECT_URI`. Neither is readable from
   this repo. Until then no member at Chase, Bank of America or Capital One can link an
   account on **either** route. Routes to `tithe-website`.
3. **Two surfaces disagree about a Plaid cancel.** `SettingsView`'s re-link arms show the
   mapper's line on `.exited`; the shipped onboarding screen and (now) the redesign route
   show nothing. Left alone under the freeze; it is a one-word change either way once ruled.
4. **The `paywall` reference PNG** needs regenerating if commit 3 lands (the pill moves up
   ~52pt to make room for the control).
5. **Surviving an OAuth termination** (§4(c) of the investigation) touches a digest-pinned
   money-path file. Proposal only; gated behind item 2 anyway.
