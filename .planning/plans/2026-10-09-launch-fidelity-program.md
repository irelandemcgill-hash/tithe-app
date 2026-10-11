# Launch fidelity program: one paywall, the board on every live screen — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. In every subagent brief: no background pollers or wait loops, no desktop automation, no banned git (no push, reset, stash, clean, rebase, `checkout --`), never read `.env` or `GoogleService-Info.plist`. Treat every agent report as asserted-by-others until checked in code.

**Status: PROPOSED, 2026-10-09.** Her words, verbatim: "You need to strategize an excellent plan to resolve all of these issues and any potential gaps that exist in the software." Nothing in this plan is built until she approves it. Wave 1 is money path (SubscriptionService, TitheApp's gates): it is written here as a staged proposal and converts only on words of hers I can quote. Every new member-facing string enters as a numbered P-item she approves (copy register). Pictures before any screen lands.

**Spec:** `design_handoff_tithe_launch/` (README → Playbook → Design Rules → Findings; boards `Onboarding Workbench.dc.html`, `Community Settings Workbench.dc.html`, `System Surfaces Workbench.dc.html`, `Home Workbench.dc.html`, `Schedule Clarity Workbench.dc.html`; `Rulings 2026-09-28.md`), and `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` (addenda to 70).

---

## Part 0: What she saw, and why (verified in code)

Build 33, TestFlight, her iPhone, a fresh onboarding run, 2026-10-09:

| What she saw | Why (code) | Status |
|---|---|---|
| "A FEW QUESTIONS." on a light blue ground, radio rows, grey "BUILD IT" | The live intake is the pre-redesign `StartingScheduleFlowView(onSuede: true)` (`RedesignStartingScheduleFlow.swift:41`; its ground `StartingScheduleFlowView.swift:60-61`). Board 37 is dark with chip pills and a glass "Build it". | verified-in-code |
| "Your time is your own again." over the woman-with-lamb photo, Tithe monogram, solid skye "Enter Tithe" | `CelebrationScreen` uses `celebrationGround-default` (`CelebrationScreen.swift:48`) inside the older statement shell, the skye monogram and the skye `.primary` pill. Board 39: heels-and-watch photo, sub "You start reclaiming tomorrow at 7:00 AM.", glass pill, no monogram. | verified-in-code |
| A second paywall ("Not everyone stays. You should."), after paying on the first, and no way past it | The onboarding paywall advances on StoreKit `.success` (`SubscriptionService.purchase()` returns `.subscribed` at `:286` whatever `refreshSubscriptionStatus()` found at `:271`; the flow advances on it, `RedesignPaywallFlowModel.swift:149-150`). Gate 3 asks another question, `isSubscribed` (`TitheApp.swift:654`), written only from `Transaction.currentEntitlements` (`SubscriptionService.swift:331-369`). If that list lagged the purchase, `isSubscribed` stayed false, and nothing reads it again before a relaunch: no refresh on foreground (`TitheApp.swift:1278-1330` never calls the service), `PaywallView.task` only calls `setup()` when products are empty (`PaywallView.swift:107-110`), the updates listener refreshes only when an update arrives (`:430-433`). Gate 3 renders the pre-handoff `PaywallView` (`TitheApp.swift:673`), which by design has no exit. | code path verified-in-code; the StoreKit lag on her device is not-yet-checked (no logging exists to show it) |

**Correction to my own work (2026-10-09, visible).** Earlier today I captured "today's 11–21" through the DEBUG router (`-titheScreen`). The router renders the same views as the live container for 10–36, 38, 39, but it has no node for the live intake (37), and router captures prove nothing about what the live flow wires. I also described the onboarding as landed when only 01–09 match her board on the live path. From this plan on, every comparison picture comes from the live container (Task 2.1), never from the router.

## Part 1: Gap Audit (founder standing rule, 2026-09-09)

Scope: every surface a member can reach in a Release build, from first launch through onboarding, the gates, the five tabs, the session loop and Settings. Sources: three read-only reviews run 2026-10-09 (onboarding fidelity 10–39; paywall trace; Release reachability sweep), each claim spot-checked in code by the controller where marked.

### 1. Checklist

**A. Entitlement and the paywalls (money path, Wave 1)**

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| A1 | Purchase → advance | `purchase()` returns `.subscribed` without checking the refresh (`SubscriptionService.swift:271,286`) | A verified purchase must make `isSubscribed` true, or the flow must not advance | blocks launch | W1 P1 (her words) |
| A2 | Gate 3 re-check | no refresh on foreground (`TitheApp.swift:1278-1330`); `PaywallView.task` skips refresh when products loaded (`PaywallView.swift:107-110`) | Gate 3 must re-read entitlements when it appears and on every foreground | blocks launch | W1 P2 (her words) |
| A3 | Gate 3 design | pre-handoff `PaywallView` (`TitheApp.swift:673`; copy `PaywallView.swift:151,157`; price drawn twice per card, her screenshot) | Her board's paywall (`PaywallScreen`) at Gate 3; a lapsed-member headline needs her words | blocks launch | W1 P3 + P-batch |
| A4 | Gate 3 "View my history" | `LedgerView` sheet (`PaywallView.swift:88-93`) gets only `subscriptionService` (`TitheApp.swift:674`); `LedgerView` needs settlement, donation and auth services | Probable crash on tap (inferred, not run) | blocks launch | W1 (retired with A3) |
| A5 | Trial-end upsell | `UpsellModalView` full-screen on Home when `isInTrial && trialDaysRemaining <= 3` (`HomeView.swift:1154, 2227-2232`) | Old design; with TestFlight's short trial it may be a third paywall on first Home visit (not-yet-checked) | degrades | W5 + P-batch |
| A6 | Diagnosis | no logging in `SubscriptionService` | Non-PII log of refresh results and purchase outcomes | degrades | W1 P4 |
| A7 | Updates listener | `for await _ in Transaction.updates` never inspects or finishes the transaction (`SubscriptionService.swift:430-433`) | Finish delivered transactions; clear the P1 grace on revocation | polish | W1 P1 |

**B. Onboarding 10–39 (Wave 3 chrome, Wave 4 screens).** Every one of the 30 screens renders an older grammar: the statement/ground shells, `TitheOnboardingSpineChrome`'s skye monogram and skye progress fill (`OnboardingContentBlocks.swift:98,149`, checked), solid skye `.primary` pills. Board grammar (01–09, landed): flat or photo ground, chevron, cream hairline progress, glass act pill, no monogram.

| # | Board | Live view (container arm) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| B1 | 10 What do you value | `ForkScreen` (`RedesignOnboardingContainerView.swift:72-78`) | Flat ground, top-anchored, 3-line cards; headline "Where should your Tithe go?" vs "What do you value?" (`ForkScreen.swift:170`, checked); Future shown disabled with a reason, not hidden | blocks launch | W4b + P-batch |
| B2 | 11–13 Nothing is lost | `PathConcreteScreen` (`:79-81`) | One lamb photo for all paths; board: one photo per path and new headlines/subs ("Put it toward what comes next." etc.) | blocks launch | W4b + P-batch |
| B3 | 14–16 Your Tithe | `TheDealScreen` (`:82-84`) | Board: flat, top-anchored; "$25" literal → "From $10 to $200, in a moment"; "Tithe confirms / It never touches your money" | blocks launch | W4b + P-batch |
| B4 | 17 Audit intro | `AuditIntroScreen` | Top-anchored; "Four questions" → "Three questions…" | blocks launch | W4c + P-batch |
| B5 | 18–20 Audit questions | `AuditPlatformsScreen`, `AuditRatingsScreen`, `AuditCommitmentsScreen` | Filled rows, glass when selected, check only when selected; chrome | degrades | W4c |
| B6 | 21 Noted | `AuditNotedScreen` | Board flat and top-anchored; code bedroom photo | degrades | W4c |
| B7 | 22 The threshold | `SignInScreen` (`:122-133`) | Tennis photo (code: lamb); glass "Create an account", quiet "Sign in" | blocks launch | W4d |
| B8 | 23–26 Permissions | `PermissionsScreen` | 24's copy (board calls the code's lines untrue); 25 headline (code uses banned "unlock", `PermissionsScreen.swift:958`); 26 checklist rows and three strings; device mock monogram; pills | blocks launch | W4d + P-batch |
| B9 | 27 What gets shielded | `AppSelectionScreen` | Bold cream numerals, no tinted cards; set-state footnote | degrades | W4d |
| B10 | 28 Set your Tithe | `AmountFutureScreen` / `AmountCauseScreen` | Left-aligned head, no steppers; caption "each time you end early" | degrades | W4e + P-batch |
| B11 | 29–32 Link | `LinkChooseScreen`, `LinkCheckingScreen`, `LinkConsentScreen`, `LinkCompleteScreen` | Chrome, icons, 5 inert bank rows removed; 31's strings touch counsel-locked `CopyBank.WitnessConsent` | blocks launch (31 via counsel) | W4e + counsel |
| B12 | 33–35 Fitness, cause | `FitGoalScreen`, `FitTargetScreen`, `CharityPickerScreen` | Row style, centered head, steppers; "if you end early" | degrades | W4e + P-batch |
| B13 | 36 Paywall | `PaywallScreen` (`:302-310`) | "Terms" / "Privacy" in Restore's row; computed per-month note (code literal "$6.67", `ConvergenceContentBlocks.swift:44`) | degrades | W4a + P-batch |
| B14 | 37 A few questions | shipped `StartingScheduleFlowView` (`RedesignStartingScheduleFlow.swift:41`) | Dark, chip pills, glass "Build it"; strings exist but are PLACEHOLDER-marked and not in the register; FD-93 open | blocks launch | W4a + register the strings |
| B15 | 38 Your schedule | `StartingScheduleScreen` | Untiled rows, bold time; FD-95 open on its buttons | degrades | W4a |
| B16 | 39 Enter | `CelebrationScreen` (`:263-277`) | Heels-and-watch photo, glass pill, sub with "7:00 AM" format | blocks launch | W4a + P-batch |
| B17 | Photos | board photos exist in `design_handoff_tithe_launch/boards/assets/photos/` (`user-t3-10-v2.webp` … `user-t3-14.webp`, `tennis-court.png`, others; checked) | Map each board screen to its file via the board's `user-map.json`; originals wanted before App Review, as for the opening | degrades | W4 (D3) |
| B18 | Reachability | `LaunchAvailability.philanthropy = false` (`OnboardingState.swift:101`, checked); Future hidden until remote `savingsEnabled` (`RedesignPathMapping.swift:39-41`) | Board draws three live paths. The live value of `savingsEnabled` is not-yet-checked. Philanthropy screens (13, 16, 35) are built but not reachable at launch | decision | D6 |

**C. Pre-redesign surfaces reachable after onboarding (Wave 5).** Release sets `REDESIGN_ENABLED` and not `DEBUG` (`project.pbxproj:3298,3354`).

| # | Surface | Presenting site | Trigger | Redesign that exists | Severity |
|---|---|---|---|---|---|
| C1 | "Save as Preset" sheet | `HomeView.swift:1155`, set at `:2249-2253` (checked) | every completed session, after Done | none drawn as a sheet; board check needed | blocks launch (daily path) |
| C2 | Profile tab = `SettingsView` | `TitheApp.swift:753-755` (checked) | one tap from the tab bar | `RedesignProfileScreen`, `SettingsRecordScreen(.setLinked/.setPresets/.setHistory/.setData)`, `SettingsDeleteScreen` (router-only) | blocks launch |
| C3 | Settings sub-surfaces | `SettingsView.swift:188, 209-212, 332-335, 1099, 1112-1145, 1186-1189, 1266, 1272` | schedules, starting schedule, calendar denied, method, cause, fitness goal, monthly standard, habits, quiz, audit history/retake, presets, history | `RedesignStartingScheduleFlow`, `RedesignCharityFlow`, `RedesignHabitsFlow`, `RedesignAuditFlow`, record screens; others need board check | blocks launch (via C2) |
| C4 | Clarity "Retake" | `RedesignClarityTab.swift:65-72` (checked) | audit card, always drawn | `RedesignAuditFlow` | degrades |
| C5 | `AuditCheckInView` | `TitheApp.swift:1064-1068` | automatic on foreground under behaviour conditions | none named; board check | degrades |
| C6 | Gate 2 `SignInView` | `TitheApp.swift:650-653` | after Sign Out | `SignInScreen` | degrades |
| C7 | `Screen9C_CharityPicker` in B4/E5 | `RedesignFulfillFlow.swift:178-181`, `RedesignConsequenceClaimFlow.swift:62-65` | philanthropy obligation with no cause saved | `RedesignCharityFlow` | polish (philanthropy off at launch); consequence flows: proposal only |
| C8 | Rare | `ReAuthorizationModalView` (`TitheApp.swift:877`, ruled R22 no variant), `ConsequenceConfirmationView` fallback (`:1039-1053`), `DonationOpenFailedView` (`:999`), `StoreUnavailableView` (`:623-630`) | edge states | some ruled, some none | polish |
| C9 | Launch splash | `SplashView` (`TitheApp.swift:1446-1451`) | every cold launch | none; may be intended | decision (D7) |
| C10 | `.intent` arm | legacy `Screen5_Intent` (`RedesignOnboardingContainerView.swift:69`) | unreachable (comment says orphaned) | — | cleanup |

**D. Systemic gaps (why this happened, Wave 2)**

| # | Gap | Evidence | Fix | Owner |
|---|---|---|---|---|
| D1 | No test fails when a pre-redesign view is reachable in Release | C1–C10 all compile and pass the floor | Release-reachability tripwire with a shrinking allowlist (Task 2.2) | W2 |
| D2 | Pictures come from the router, not the live flow | Part 0 correction | Live-flow seed `-titheSeedOnboardingStep <screen>` that renders through `RedesignOnboardingContainerView` (Task 2.1) | W2 |
| D3 | Router lacks the 37 intake node | `DebugScreenRouter.swift:600` renders only the reveal | add `startingScheduleIntake` (Task 2.1) | W2 |
| D4 | `advance()` has no guard on which screen called it | `OnboardingState.swift:613-626`; only the link flow guards stale outcomes (`RedesignLinkFlowModel.swift:157-161`) | `advance(from:)` audit; not-yet-checked whether any screen can fire late | W2 (audit) |
| D5 | The design board says "done" while the device says otherwise | build 32/33 walks | Every wave ends with a device walk on TestFlight, labelled pictures, before the next wave starts | every wave |

### 2. Interaction model (the async gap: purchase → entitlement → gate)

**Decision.** One source of truth for "may this member in": `isSubscribed`. A purchase that StoreKit verifies sets it at once (grace until the transaction's own expiry, in memory); `currentEntitlements` confirms it on the next refresh; Gate 3 re-reads on appear and on every foreground. The onboarding paywall advances only when `isSubscribed` is true, so the two paywalls can never disagree. Gate 3 draws her board's paywall, with a back control hidden (there is nowhere to go back to).

```mermaid
sequenceDiagram
    autonumber
    actor M as Member
    participant P as Onboarding paywall
    participant S as SubscriptionService
    participant K as StoreKit
    participant G as Gate 3
    M->>P: Start the trial
    P->>S: purchase(product)
    S->>K: product.purchase()
    K-->>S: success, verified transaction
    S->>S: finish, record verified expiry (P1)
    S->>K: currentEntitlements
    K-->>S: list (may lag)
    S->>S: isSubscribed = list has it OR verified expiry in the future
    S-->>P: subscribed
    P->>M: A few questions, Your schedule, Enter
    M->>G: Enter Tithe
    G->>S: refreshSubscriptionStatus (P2, on appear)
    S-->>G: isSubscribed true
    G->>M: Home
    Note over M,G: App returns to foreground: refresh again (P2)
```

```mermaid
stateDiagram-v2
    [*] --> Unresolved
    Unresolved --> NotEntitled: first refresh, no entitlement
    Unresolved --> Entitled: first refresh, entitlement
    NotEntitled --> Purchasing: member taps the act
    Purchasing --> Entitled: verified success (P1 grace)
    Purchasing --> Pending: Ask to Buy or SCA
    Purchasing --> NotEntitled: cancelled or failed
    Pending --> Entitled: updates listener, verified
    Entitled --> Entitled: refresh confirms
    Entitled --> NotEntitled: expiry passed and no entitlement, or revoked
    NotEntitled --> Entitled: restore, or foreground refresh finds it
```

UI lanes: `Unresolved` shows nothing new (Gate 3 is guarded by `hasResolvedEntitlements`); `NotEntitled` past onboarding shows the board paywall at Gate 3; `Purchasing` disables the act (`isPurchasing`); `Pending` shows the shipped pending message; `Entitled` shows Home.

### 3. Component and state specification

**Gate 3 paywall (A3).** Reuses `PaywallScreen` (no `#if` in that file; restore pinned).

| Component | idle | loading products | unreachable | purchasing | pending | failed | entitled |
|---|---|---|---|---|---|---|---|
| Headline | board 36 words, or her lapsed-member words (P-batch) | same | same | same | same | same | screen leaves (gate) |
| Plan cards | enabled | hidden until products | hidden, notice + retry | disabled | disabled | enabled | — |
| Act pill (glass) | enabled | disabled | hidden | disabled, in-flight | disabled | enabled | — |
| Restore | enabled | enabled | enabled | disabled | enabled | enabled | — |
| Back chevron | hidden at Gate 3 (new `showsBack: Bool = true` input, default keeps onboarding) | | | | | | |

Tokens: `TitheDark.ground`, `TitheDark.ink`, the glass pill (`TithePillButton(style: .glass)`), as `PaywallScreen` already uses. Interaction: dissolve to Home when `isSubscribed` flips; no alert on a silent not-entitled restore (shipped rule).

**Onboarding chrome (Wave 3).** One chrome for 10–39, lifted from 09 (`HowItWorksScreen.swift:56-84`): chevron (left 14, top 47, 48×48, glyph 19, stroke 1.6, `TitheDark.ink`), cream hairline progress (left 78, right 28, top 69, 2pt, track `TitheDark.ink` at 0.16, fill `TitheDark.ink`), no monogram. Act pill: `.glass`; secondary: `.quiet`. State matrix per screen is specified in its wave plan, from the board.

---

## Global Constraints

- Money path is a hard gate: `SubscriptionService`, `TitheApp`'s gate logic, the consequence/settlement flows. Wave 1 is a staged proposal; it converts on her quotable words. A delegation does not convert it.
- Copy is FINAL through `copy-register.csv`. A board string not in the register enters as a numbered P-item she approves. Never rewrite copy to fit a layout. Counsel-locked strings (31) wait for counsel.
- Pictures before any screen lands: simulator or device, configuration, text size (100%, `content_size large`), real or fixture data — taken from the LIVE container (Task 2.1), never the router.
- `REDESIGN_ENABLED` flag sites stay 32 unless a wave says otherwise and the count is re-measured with `git grep -hE '^[[:space:]]*#if REDESIGN_ENABLED' <sha> -- Tithe | wc -l`.
- No `#if` in `PaywallScreen.swift`; the restore control stays pinned.
- New tests go in existing test files (or the four project lines by hand); never a project file written by the `xcodeproj` gem. Test filters by CLASS name.
- Ship check passes at every wave's end; the floor `MIN_IOS_TESTS` only rises, measured.
- Handoff rules: dark only; no hairlines (other than the progress hairline her board draws), drop shadows or middle dots; one display number per screen; nothing below 55% text opacity; banned words (window, session except grammatical fallback, owed, unlock, streak, discipline, failure, punishment); no em dashes, no exclamation points; dissolve transitions only.
- Git: one writer per branch; parallel work in worktrees; stage files by name; commits end with the Co-Authored-By trailer. She pushes.

---

## Waves and build cadence

| Wave | What | Converts on | Ships in |
|---|---|---|---|
| 0 | Unblock her today (force-quit and reopen, or Restore); this plan | — | — |
| 1 | Entitlement fix P1, P2, P4; Gate 3 on her board's paywall P3 | her words per proposal | build 34 |
| 2 | Live-flow capture seed, router intake node, Release-reachability tripwire, `advance()` audit | approval of this plan | build 34 |
| 3 | One onboarding chrome and glass pill across 10–39 | approval of this plan + pictures | build 34 |
| 4a | 36–39 to the board (what she just walked) | P-batch for 36/39 strings, D3 photos | build 34 |
| 4b–4e | 10–16, 17–21, 22–27, 28–35 to the board | one P-batch per sub-wave; counsel for 31 | builds 35–36 |
| 5 | Post-onboarding: C1, C2+C3, C4, A5, C5, C6, then C7–C10 | per-surface plan; P-batches; C7 inside consequence flows as proposal | builds 35–37 |
| 6 | Full device walk per path, tripwire allowlist at zero, ship check, App Review package | — | release candidate |

Each wave 3–5 gets its own task-level plan (real code, tests, mutants, Gap Audit preface) written from the board before it is executed. This document carries Wave 1 and Wave 2 at task level now, because Wave 1 is what stranded her and Wave 2 is what stops this class of miss.

---

## Wave 1 (STAGED PROPOSAL, money path): one entitlement truth, one paywall

Staged at `.planning/proposals/2026-10-09-entitlement/` as a diff; nothing lands without her words ("convert P1", "convert P2", "convert P3", "convert P4", or all).

### Task 1.1 (P1): a verified purchase is an entitlement until it expires

**Files:**
- Modify: `Tithe/Services/SubscriptionService.swift` (`purchase()` `.success` arm ~`:255-286`; `refreshSubscriptionStatus()` `:331-369`; `listenForTransactionUpdates()` `:430-433`)
- Test: `TitheTests/SubscriptionServiceTests.swift` (existing; confirm the file and class name with `git grep -n "class .*Subscription.*Tests" TitheTests` before editing)

**Interfaces:**
- Produces: `static func mergedEntitlement(current: Bool, verifiedPurchaseExpiry: Date?, now: Date) -> Bool` on `SubscriptionService`.

- [ ] **Step 1: Write the failing tests**

```swift
func test_mergedEntitlement_verifiedPurchaseCountsUntilItsExpiry() {
    let now = Date(timeIntervalSince1970: 1_000_000)
    XCTAssertTrue(SubscriptionService.mergedEntitlement(current: false, verifiedPurchaseExpiry: now.addingTimeInterval(3600), now: now))
}
func test_mergedEntitlement_expiredPurchaseDoesNotCount() {
    let now = Date(timeIntervalSince1970: 1_000_000)
    XCTAssertFalse(SubscriptionService.mergedEntitlement(current: false, verifiedPurchaseExpiry: now.addingTimeInterval(-1), now: now))
}
func test_mergedEntitlement_noPurchaseNoEntitlement() {
    XCTAssertFalse(SubscriptionService.mergedEntitlement(current: false, verifiedPurchaseExpiry: nil, now: Date()))
}
func test_mergedEntitlement_currentEntitlementAlwaysCounts() {
    XCTAssertTrue(SubscriptionService.mergedEntitlement(current: true, verifiedPurchaseExpiry: nil, now: Date()))
}
func test_purchaseRecordsTheVerifiedExpiryBeforeRefreshing() throws {
    let source = try Self.sourceFile("Tithe/Services/SubscriptionService.swift")
    let record = try XCTUnwrap(source.range(of: "verifiedPurchaseExpiry = transaction.expirationDate"))
    let refresh = try XCTUnwrap(source.range(of: "await refreshSubscriptionStatus()", range: record.upperBound..<source.endIndex))
    XCTAssertLessThan(record.lowerBound, refresh.lowerBound)
}
```

- [ ] **Step 2: Run, expect FAIL** (`mergedEntitlement` undefined). `-only-testing:TitheTests/<SubscriptionServiceTestsClass>`.

- [ ] **Step 3: Implement**

```swift
    /// P1 (2026-10-09). Expiry of the last purchase this process verified. In memory only: a
    /// relaunch falls back to `Transaction.currentEntitlements`. Closes the gap where a verified
    /// purchase advanced onboarding while `currentEntitlements` had not yet listed it, and Gate 3
    /// then paywalled a paying member (founder's build-33 walk).
    private var verifiedPurchaseExpiry: Date?

    static func mergedEntitlement(current: Bool, verifiedPurchaseExpiry: Date?, now: Date) -> Bool {
        if current { return true }
        guard let expiry = verifiedPurchaseExpiry else { return false }
        return expiry > now
    }
```

In `purchase()`, `.success`, directly after `await transaction.finish()`:

```swift
            if transaction.revocationDate == nil,
               transaction.productID == Self.monthlyProductID || transaction.productID == Self.annualProductID {
                verifiedPurchaseExpiry = transaction.expirationDate
            }
```

In `refreshSubscriptionStatus()`, after the `for await` loop and before `let trialStart`:

```swift
        subscribed = Self.mergedEntitlement(current: subscribed,
                                            verifiedPurchaseExpiry: verifiedPurchaseExpiry, now: Date())
        if subscribed, expirationDate == nil { expirationDate = verifiedPurchaseExpiry }
```

`listenForTransactionUpdates()`:

```swift
    private func listenForTransactionUpdates() async {
        for await result in Transaction.updates {
            if case .verified(let transaction) = result {
                if transaction.revocationDate != nil { verifiedPurchaseExpiry = nil }
                await transaction.finish()
            }
            await refreshSubscriptionStatus()
        }
    }
```

- [ ] **Step 4: Run, expect PASS.** Mutants (each must die): drop `> now` (return `true` when an expiry exists); move the record after the refresh; remove the merge line.
- [ ] **Step 5: Commit** (on her words only): `fix(subscription): a verified purchase is an entitlement until it expires (P1)`.

### Task 1.2 (P2): Gate 3 re-reads entitlements on appear and on foreground

**Files:** `Tithe/Screens/Paywall/PaywallView.swift:107-110` (retired by P3 if converted; P2 then lands in the Gate 3 host instead), `Tithe/TitheApp.swift` scenePhase `.active` block (`:1278`). Test: `TitheTests/ConvergencePinTests.swift` (source scan, existing helper `sourceFile`/`codeOnly`).

- [ ] **Step 1: Failing test**

```swift
func test_foregroundRefreshesEntitlements() throws {
    let app = Self.codeOnly(try Self.sourceFile("Tithe/TitheApp.swift"))
    let active = try XCTUnwrap(app.range(of: "if newPhase == .active {"))
    let window = app[active.upperBound...].prefix(1200)
    XCTAssertTrue(window.contains("subscriptionService.refreshSubscriptionStatus()"),
                  "Gate 3 must re-read entitlements every time the app becomes active")
}
```

- [ ] **Step 2: FAIL.** **Step 3:** in the `.active` block, first line: `Task { await subscriptionService.refreshSubscriptionStatus() }`. In `PaywallView.task`: `if subscriptionService.products.isEmpty { await subscriptionService.setup() } else { await subscriptionService.refreshSubscriptionStatus() }`.
- [ ] **Step 4: PASS;** mutant: delete the new line, test dies. **Step 5:** commit on her words.

### Task 1.3 (P3): Gate 3 draws her board's paywall

**Files:** `Tithe/TitheApp.swift:654-674` (one `#if REDESIGN_ENABLED` arm: flag sites 32 → 33, re-measured), `Tithe/Screens/Redesign/PaywallScreen.swift` (new input `var showsBack: Bool = true`, no `#if`), `RedesignPaywallFlow.swift` (pass-through). Test: `ConvergencePinTests`.

- [ ] **Step 1: Failing tests**

```swift
func test_gate3RendersTheBoardPaywallInRelease() throws {
    let app = Self.codeOnly(try Self.sourceFile("Tithe/TitheApp.swift"))
    let gate = try XCTUnwrap(app.range(of: "Gate 3") ?? app.range(of: "!subscriptionService.isSubscribed && sessionService.phase == .idle"))
    let arm = app[gate.lowerBound...].prefix(900)
    XCTAssertTrue(arm.contains("RedesignPaywallFlow("))
    XCTAssertTrue(arm.contains("showsBack: false"))
}
func test_paywallScreenHasNoConditionalCompilation() throws {
    XCTAssertFalse(try Self.sourceFile("Tithe/Screens/Redesign/PaywallScreen.swift").contains("#if"))
}
```

- [ ] **Step 3: Implement**

```swift
            #if REDESIGN_ENABLED
            RedesignPaywallFlow(bridge: PaywallLiveBridge(service: subscriptionService),
                                forwardArrival: true, initialSelection: .annual,
                                showsBack: false, onAdvance: {}, onBack: {})
                .environmentObject(subscriptionService)
            #else
            PaywallView()
                .environmentObject(subscriptionService)
            #endif
```

`onAdvance` is empty on purpose: the gate itself dissolves to Home when `isSubscribed` flips. The lapsed-member headline (board 36 says "Fourteen days, then you decide.", wrong for a member whose trial ended) is a P-item she words; until then the plan ships board 36's words only if she says so.
- [ ] **Step 4:** PASS; flag count 33 measured; mutants: swap back to `PaywallView()`; drop `showsBack: false`. **Step 5:** commit on her words.

### Task 1.4 (P4): non-PII subscription log

**Files:** `SubscriptionService.swift`. Add `private static let log = Logger(subsystem: "com.tithe.app", category: "subscription")` (confirm the bundle prefix from the project) and one line each at the end of `refreshSubscriptionStatus()` (`subscribed`, `inTrial`, entitlement count, whether the P1 grace decided it) and in each `purchase()` outcome. No product receipts, no IDs beyond the two product IDs, no user data. Test: source scan that `Self.log` is called in both functions. Commit on her words.

---

## Wave 2: stop this class of miss

### Task 2.1: live-flow capture seed and the router's intake node

> **Correction, 2026-10-11 (Session B, Step 0; visible).** The seed this task proposes already ships, so it is NOT built. `-titheSeedOnboarding <screen>` has the same parse (`Tithe/Debug/OnboardingSeed.swift:12-14`), is applied at the same place (`Tithe/OnboardingState.swift:394`, DEBUG only), also clears `isOnboardingComplete` so Gate 1 draws the live container (`Tithe/TitheApp.swift:631-635`), and is already pinned (`TitheTests/OnboardingSeedTests.swift:19-21`). `OnboardingScreen` is already `CaseIterable` (`Tithe/OnboardingState.swift:126`). There is a second position seam as well, the `TITHE_START_SCREEN` environment variable (`Tithe/OnboardingState.swift:405-413`). Steps 1 and 3 below are therefore struck where they concern `-titheSeedOnboardingStep`, and `Tithe/OnboardingState.swift` and `Tithe/Debug/OnboardingSeed.swift` are not edited. All verified-in-code.
>
> What this task still adds, and what was built:
> 1. **The router's intake node** (`startingScheduleIntake`, gap D3). It renders `RedesignStartingScheduleFlow`, the type the live container's `.startingSchedule` arm renders (`RedesignOnboardingContainerView.swift:237`), not a second `StartingScheduleFlowView(onSuede: true)` as sketched below: the node then follows the live arm when 37 is rebuilt, and nothing in it can write a schedule.
> 2. **The live-capture script**, `.planning/proposals/2026-10-09-onboarding-11-21/capture-live.sh`, over the existing seed.
> 3. **A classification of every debug seam**, pinned by `DebugScreenRouterPinTests`, so a picture taken with a seed that changes what a screen draws cannot be labelled the live flow. The list is "Debug seams and what a picture taken with each one is" at the end of this plan. This pin is an addition to the plan.
>
> Two gaps the proposed seed would not have closed either, written up at the end of this plan and not fixed: screen 36 cannot be pictured from the live flow in a Debug build, and screens 24 to 26, 30 to 32 and 38 have no position-only route.

**Files:** `Tithe/Debug/OnboardingSeed.swift` (DEBUG only), `Tithe/OnboardingState.swift` (DEBUG-only init hook if needed, read first), `Tithe/Debug/DebugScreenRouter.swift` (`case startingScheduleIntake`), `TitheTests/DebugScreenRouterPinTests.swift`.

- [ ] **Step 1: Failing tests**

```swift
func test_onboardingStepSeedParsesEveryScreen() {
    for screen in OnboardingScreen.allCases {
        XCTAssertEqual(OnboardingSeed.step(arguments: ["-titheSeedOnboardingStep", screen.rawValueName]), screen)
    }
    XCTAssertNil(OnboardingSeed.step(arguments: ["-titheSeedOnboardingStep", "nope"]))
}
func test_routerHasTheLiveIntakeNode() {
    XCTAssertNotNil(DebugScreenRouter.ScreenNode(rawValue: "startingScheduleIntake"))
}
```

(`rawValueName` is the `String(describing:)` of the case; check whether `OnboardingScreen` is `CaseIterable` before writing, and add the conformance in the same task if not.)

- [ ] **Step 3: Implement**

```swift
    /// Live-flow captures (fidelity program, 2026-10-09). Starts the REAL onboarding container at
    /// `screen`, so a picture shows what a member's phone shows, not what the router renders.
    static func step(arguments: [String]) -> OnboardingScreen? {
        guard let i = arguments.firstIndex(of: "-titheSeedOnboardingStep"), i + 1 < arguments.count else { return nil }
        return OnboardingScreen.allCases.first { String(describing: $0) == arguments[i + 1] }
    }
```

Applied once where `OnboardingState` is created in DEBUG: `if let s = OnboardingSeed.step(arguments: ProcessInfo.processInfo.arguments) { onboardingState.currentScreen = s }` (read the real property name and its setter access first). Router: `case .startingScheduleIntake: StartingScheduleFlowView(onSuede: true)` matching the live arm.
- [ ] **Step 4:** PASS; add the live-capture loop to `.planning/proposals/2026-10-09-onboarding-11-21/capture-live.sh` (`-titheSeedOnboardingStep <screen>`, dark, `content_size large`, labelled). **Step 5:** commit `test(onboarding): live-flow capture seed and the intake router node`.

### Task 2.2: Release-reachability tripwire

> **Corrections, 2026-10-11 (Session B; visible).** Built as below with four changes, each checked against the code:
> 1. **The list is wider than the sketch.** The sketch omits surfaces the Gap Audit's own C table names: `ReAuthorizationModalView`, `ConsequenceConfirmationView`, `DonationOpenFailedView`, `StoreUnavailableView` (C8), `SplashView` (C9), `LedgerView` (A4), and the two sheets that have no view type of their own, `savePresetSheet` (C1, `HomeView.swift:2274`) and `calendarDeniedSheet` (C3, `SettingsView.swift:332-335`). All are in the list; the two sheets are counted by their property name.
> 2. **Screens 17 to 21 and 38 are listed too** (`AuditIntroScreen`, `AuditPlatformsScreen`, `AuditRatingsScreen`, `AuditCommitmentsScreen`, `AuditNotedScreen`, `StartingScheduleScreen`), beside 37's `StartingScheduleFlowView`, in their own group. The merged onboarding flow (DEC-129) replaces them; they stay listed until it lands (founder, 2026-10-11).
> 3. **The count must EQUAL the allowlist, not sit at or under it.** With "at or under", a wave that retires a surface and forgets to lower its number leaves slack that a later old reference can use without failing. Equality makes the lowering part of the same commit by force. Consequence for landing: if Wave 1's P3 lands first, `PaywallView` drops by one and this test names the line to lower.
> 4. **The scan's preprocessor is exact for the four conditions the app uses** (`DEBUG`, `!DEBUG`, `REDESIGN_ENABLED`, `targetEnvironment(simulator)`; measured with `git grep -hoE '^\s*#(if|elseif)\s.*' -- 'Tithe/*.swift'`), and keeps BOTH arms of any condition it does not know, so it can over-count but cannot miss a line. A construction is `Name(` or the trailing-closure form `Name {` (`DonationOpenFailedView` is only ever built the second way, `TitheApp.swift:999`).
>
> What the tripwire cannot see: reachability itself. It counts constructions a Release build compiles, so a view built only by another unreachable view still counts. That errs toward a failing test.

**Files:** `TitheTests/ConvergencePinTests.swift` (new test methods and two helpers in the existing class).

- [ ] **Step 1: The scan**

```swift
    /// Keeps what a Release build compiles: `#if REDESIGN_ENABLED` arms (on), not `#else`; drops
    /// `#if DEBUG` arms (off). Unknown conditions keep their `#if` arm and drop `#else`.
    static func releaseOnly(_ source: String) -> String {
        var keep: [Bool] = []
        var out: [Substring] = []
        for line in source.split(separator: "\n", omittingEmptySubsequences: false) {
            let t = line.trimmingCharacters(in: .whitespaces)
            if t.hasPrefix("#if ") {
                let cond = t.dropFirst(4).trimmingCharacters(in: .whitespaces)
                keep.append(!(cond == "DEBUG" || cond == "!REDESIGN_ENABLED"))
                continue
            }
            if t.hasPrefix("#else") || t.hasPrefix("#elseif") { if let last = keep.popLast() { keep.append(!last) }; continue }
            if t.hasPrefix("#endif") { _ = keep.popLast(); continue }
            if keep.allSatisfy({ $0 }) { out.append(line) }
        }
        return out.joined(separator: "\n")
    }

    /// Pre-redesign views. A reference compiled into Release outside the view's own file and
    /// outside `Tithe/Debug/` is a member-reachable legacy surface.
    static let legacyViews = ["PaywallView(", "UpsellModalView(", "SettingsView(", "StartingScheduleFlowView(",
                              "AuditRetakeView(", "AuditCheckInView(", "SignInView(", "Screen9C_CharityPicker(",
                              "Screen5_Intent(", "HabitsView(", "ValuesQuizContainerView(", "PresetsManagementView(",
                              "SessionHistoryView(", "ScheduleListView(", "MethodSwitcherSheet(", "FitnessGoalEditorSheet(",
                              "MonthlyStandardEditorSheet(", "AuditHistoryView(", "TitheOnboardingSpineChrome("]
```

- [ ] **Step 2: Measure the baseline once** with a throwaway run that prints `[symbol: count]` across `git ls-files 'Tithe/*.swift'` minus `Tithe/Debug/` and minus each symbol's own defining file, through `codeOnly` then `releaseOnly`; paste the measured dictionary as `static let legacyAllowlist: [String: Int]` with a dated comment.
- [ ] **Step 3: The tripwire**

```swift
func test_noNewPreRedesignSurfaceIsReachableInRelease() throws {
    let counts = try Self.releaseLegacyCounts()
    for (symbol, count) in counts {
        XCTAssertLessThanOrEqual(count, Self.legacyAllowlist[symbol] ?? 0,
            "\(symbol) gained a Release reference; draw the board's screen instead")
    }
}
```

Each wave that retires a surface lowers its allowlist entry in the same commit; Wave 6 ends with every entry at 0 except surfaces she rules stay (R22 re-authorization).
- [ ] **Step 4:** mutant: add `_ = PaywallView()` in a Release file, test dies. **Step 5:** commit `test(release): tripwire on pre-redesign views reachable in Release`.

### Task 2.3: `advance()` stale-call audit

Read-only: list every `state.advance()` call site in the redesign container and its flows (`git grep -n "advance()" -- Tithe/Screens/Redesign`), and for each async one, whether it can fire after the member has left the screen. Output appended to this plan as a table; any real hazard becomes its own small plan (`advance(from:)` guard). Not money path unless the site is the paywall (then proposal).

---

## Decisions she needs to make (none blocks Wave 2 or Wave 3)

| # | Decision | Recommendation |
|---|---|---|
| D-1 | Convert P1, P2, P4 (entitlement fix and logging) | Yes: they close the trap she hit; P1's grace ends at Apple's own expiry |
| D-2 | Convert P3 and word the lapsed-member headline for Gate 3 | Yes to P3; I'll draft two options from board 36's grammar as P-items |
| D-3 | Photos for 10–39 | Board photos now (as for the opening), originals before App Review |
| D-4 | FD-93 (merge audit and intake) and FD-95 (38's buttons): before or after 37 is rebuilt | Rebuild 37 as drawn now (ruling 4 keeps 37–39); decide FD-93 after launch |
| D-5 | 31 Link consent strings | Route to counsel with the board's text; keep today's counsel-locked strings until then |
| D-6 | Which paths launch: Fitness only, Fitness + Future, all three | Check the live `savingsEnabled` value first; board 10 shows unavailable paths disabled with a reason, not hidden |
| D-7 | Launch splash: intended or legacy | Hers to say; it has no board |
| D-8 | Build cadence | Build 34 = Waves 1–3 + 4a (everything she walked today); then one build per sub-wave |

## Carried, not settled

- The lamb: one review asserted a "lamb once" canon. Checked earlier today: no such rule in her handoff (`Playbook.md`, `Design Rules.md`, `README.md`); her board simply uses no lamb in 10–39. Board photos replace them anyway (D-3).
- TestFlight trial and renewal timing (could fire the Home upsell early): not-yet-checked; A5 retires the old design regardless.
- Thesis, Problem, Tagline, `.intent` and the legacy container arms: dead code; a cleanup pass after Wave 6.
- 10's "Where should your Tithe go?" next to 29's "Where does your Tithe go?": a copywriter call inside the 4b P-batch.

---

## Wave 2 results (Session B, 2026-10-11, branch `staged/capture-and-tripwire`; STAGED, unlanded)

Labels: **checked** = I read the cited lines myself. **reviewer** = a read-only review agent's reading, not re-read by me; treat as asserted-by-others.

### Task 2.3 result: the `advance()` stale-call audit (read-only)

**Verdict.** No late fire was found: no asynchronous completion reaches `advance()` by a path that can outlive its screen. One class is **not determined** and needs a device check (below). Nothing was changed.

What a late or second call does (checked): `advance()` takes no argument and moves from whatever `currentScreen` is when it fires (`Tithe/OnboardingState.swift:613-626`). `nextScreen(after:)` falls to raw value + 1 for any screen it does not name (`:875-878`), so a second call from 39 `celebration` lands on 35 `charityPicker`.

| Site (`RedesignOnboardingContainerView.swift`) | Screen | Trigger | Guard against a late or second fire | Verdict | Read by |
|---|---|---|---|---|---|
| `:60` | 01 to 05 Manifesto | pill on the last beat, synchronous | `dissolveFinished` gate (`ManifestoScreen.swift:164-167`) | safe, guarded | checked |
| `:63`, `:65`, `:67` | Thesis, Problem, Tagline | pill, synchronous | none; no route reaches these screens (`OnboardingState.swift:811-880`) | safe, unreachable | checked (routing), reviewer (pills) |
| `:71` | 09 How it works | pill, synchronous | none | Class A | reviewer |
| `:77` | 10 Fork | pill, synchronous | enabled only with a path chosen (`ForkScreen.swift:135`) | Class A | reviewer |
| `:81`, `:84` | 11 to 16 | pill, synchronous | none | Class A | reviewer |
| `:86` complete | 21 Noted | pill, synchronous | none | Class A | reviewer |
| `:86` skip | 17, 18 | pill, synchronous | absolute: always sets `.signIn` (`OnboardingState.swift:668-673`) | safe, idempotent | checked |
| `:95` | 23 to 26 Permissions | `Task { if await model.tapPrimary() { onComplete() } }` (`RedesignPermissionsFlow.swift:29`) | true only on Done, decided before any await, behind the `hasCompleted` latch (`RedesignPermissionsFlowModel.swift:35-42`); a stale permission outcome is discarded | safe, guarded | checked |
| `:98` | 27 App selection | pill, synchronous; a simulator-only hook on picker dismissal | none on the pill | Class A | reviewer |
| `:124` | 22 Sign in (already signed in) | pill, synchronous | disabled while working (`SignInScreen.swift:381`) | Class A | reviewer |
| `:136` | 22 Sign in | `.onAppear` | `currentUser != nil && !lastNavigationWasBack` (`:135`) | safe, guarded | checked |
| `:147` | 22 Sign in | `.onChange(of: authService.currentUser)`, after the sign-in completes | no step check; the modifier sits on the `.signIn` arm's own view (`:122-153`), which the `switch` removes when the screen changes | safe by structure; see note 2 | checked |
| `:164` | 28 Amount | pill, synchronous | none | Class A | reviewer |
| `:167`, `:199`, `:206` | kyc, healthKitPriming, notifications | `Color.clear.onAppear` | no route reaches these screens in Release; only a DEBUG seed can land on them | safe, unreachable | checked (routing) |
| `:190`, `:333` skip | 29 to 31 Link, "Later" | pill, synchronous | `!isRequesting`, `!isVerifyingDestination` (`RedesignLinkFlowModel.swift:142-145`) | safe, guarded | checked |
| `:190`, `:333` complete | 32 Link complete | `Task { await model.complete() }` (`RedesignLinkFlow.swift:144`) | `!isRequesting` and a stale-step check (`RedesignLinkFlowModel.swift:154-162`) | safe, guarded | checked |
| `:205` | 33, 34 Fitness | pill, synchronous | none | Class A | reviewer |
| `:219`, `:307` | 36 Paywall | **facts only (paywall).** `onAdvance` is called only from `advanceOnce()`, which latches `hasAdvanced` (`RedesignPaywallFlowModel.swift:218-221`). The three awaited paths and `entitlementChanged` each check `!hasLeft` first (`:125`, `:147`, `:173`, `:188`); `hasLeft` is set only by `back()` (`:210-211`). Nothing compares against `currentScreen`. | as stated | facts only | checked |
| `:261` accept, start from nothing | 38 Your schedule | pill, synchronous | `hasCompleted` latch (`RedesignStartingScheduleFlowModel.swift:70-85`) | safe, guarded | checked |
| `:261` "Not now" | 37 A few questions | quiet action, synchronous (`StartingScheduleFlowView.swift:239-242`) | **none: it calls `onComplete()` directly and bypasses the model's latch** (`RedesignStartingScheduleFlow.swift:41`) | Class A | checked |
| `:270` | 39 Enter | `completeOnboarding()`, synchronous | idempotent | safe | reviewer |
| `:290` | 35 Charity | pill, synchronous | none | Class A | reviewer |

**Class A, not determined.** Eleven synchronous sites have no latch, the pill itself has none (`TithePillButton.swift:271-282`, checked), and `advance()` has no guard on which screen called it. If a second tap can still reach the pill of the screen that is dissolving out (0.4 s), the stale closure advances again from the new screen and one screen is skipped. The code's own comment treats two taps before the container moves as possible (`RedesignPermissionsFlowModel.swift:38-39`), which is a claim, not evidence. Whether a view in its removal transition still takes touches was not established by reading, and I did not drive taps.
- The worst case by reading: a double "Continue" on 09 would skip 10, so no path is chosen; the later screens fall back to Future (`RedesignOnboardingContainerView.swift:80`, `:83`) and `amount` routes a member with no path to the charity picker (`OnboardingState.swift:847-857`). A double "Not now" on 37 would skip 39 and land on 35.
- **The check that settles it** (one minute on a phone): on 09 How it works, double-tap the pill as fast as possible. Screen 10's pill is disabled until a path is chosen, so a legitimate second tap cannot move. If the phone lands on 11, the outgoing pill fired and the hazard is real.
- **If it is real**, it becomes its own small plan, not a fix here: `advance(from:)`, where each arm passes its own screen and the call returns without moving when `currentScreen` differs. It touches `OnboardingState.swift` and the container. The two paywall arms are already latched and would be a proposal, not part of that plan.

Notes. (1) No asynchronous surface other than those in the table calls `advance()`: the permission requests, the Plaid link and the purchase each end in a model method that is guarded (reviewer for the search, checked for the three guards). (2) `:147`: Back stays tappable while the sign-in is in flight (reviewer, `SignInScreen.swift:396-409`). If the account arrived inside the 0.4 s dissolve after Back and the outgoing view still ran `.onChange`, `advance()` from 14 to 16 would land on 17. Inferred, not verified; same open question as Class A.

### Debug seams and what a picture taken with each one is

A seam is a `-tithe…` launch argument or a `TITHE_…` environment variable, in any of the app's six targets. There are 80: 79 in the iPhone app and one in the watch app. All are DEBUG only (the 11 environment reads each sit inside `#if DEBUG`, as does the watch's, checked). `DebugScreenRouterPinTests.testEveryDebugSeamIsClassified` fails when one is added without a class. `capture-live.sh` labels each picture from these classes, and `testTheCaptureScriptLabelsFromTheSameClasses` holds the script's two lists to them.

**1. Position: where the launch lands. The picture is the live flow.** (9)

| Seam | What it does | Cite |
|---|---|---|
| `-titheSeedOnboarding <screen>` | starts the live container on that screen. **Exception: `amount` also sets the figure to the fixture's**, so 28 is a seeded picture | `OnboardingSeed.swift:28-47`, `:38` |
| `-titheSeedAuditStep` | the audit's step (17 to 21). Past `platforms` with no seeded platforms it draws with nothing answered | `OnboardingSeed.swift:58-60`; `RedesignAuditFlow.swift:74-81` |
| `-titheSeedSchedule intake\|reveal` | 37 or 38. `reveal` alone is an empty reveal no member reaches | `OnboardingSeed.swift:253-264`; `RedesignStartingScheduleFlow.swift:86-101` |
| `-titheSeedFitness fitGoal\|fitTarget` | 33 or 34; the target is the live policy's default | `OnboardingSeed.swift:142-154`; `RedesignFitnessFlow.swift:102-106` |
| `-titheSeedEmailSheet` | opens the email sheet on 22 | `OnboardingSeed.swift:22-24` |
| `-titheTab <node>` | selects a tab in the live shell, writes nothing | `TabSeed.swift:39-46` |
| `-titheSeedMethodSwitcher` | opens Settings with the method switcher up | `TabSeed.swift:58-62` |
| `-titheSeedHomeCoverHidden` | dismisses the active cover, as a member can | `HomeSeed.swift:72-77`; `HomeView.swift:1026` |
| `TITHE_START_SCREEN` | the older position seam, by raw value | `OnboardingState.swift:413` |

**2. Answers: a choice the member would have made earlier. The picture is the live flow with a named answer.** (5)

| Seam | The answer | Cite |
|---|---|---|
| `-titheSeedMethod future\|wellbeing\|cause` | the path chosen on 10 | `OnboardingSeed.swift:31` |
| `-titheSeedAuditPlatforms` | the platforms picked on 18 | `OnboardingSeed.swift:65-68` |
| `-titheSeedScheduleAnswers` | the three answers on 37. The reveal is built by the real builder, through a construction path only the seed uses | `OnboardingSeed.swift:253-275`; `RedesignStartingScheduleFlow.swift:92-96` |
| `-titheSeedFitnessUnit` | the unit picked on 33 | `OnboardingSeed.swift:151` |
| `TITHE_START_METHOD` | the older path seam | `OnboardingState.swift:407` |

**3. Changes what is drawn. A picture taken with one of these is NOT the live flow.** (66)

| Where | Seams | What is replaced | Cite |
|---|---|---|---|
| Onboarding, live container | `-titheSeedLink`, `-titheSeedLinkOutcome` | the link bridge and the account (30 to 32) | `RedesignOnboardingContainerView.swift:177-195` |
| | `-titheSeedPaywall`, `-titheSeedPaywallOutcome` | the paywall bridge (36) | `RedesignOnboardingContainerView.swift:213-224` |
| | `-titheSeedPermissions`, `-titheSeedPermissionsDenied`, `-titheSeedPermissionsGrants` | the permissions bridge and the facts the Done rows read (24 to 26) | `RedesignPermissionsFlow.swift:55-74` |
| | `-titheSeedAppSelectionSet` | the counts 27 shows | `OnboardingSeed.swift:96-101` |
| | `-titheSeedCharityCatalogue` | the cause list on 35 | `OnboardingSeed.swift:173-175` |
| | `-titheSeedFitnessDial` | the dial's range and value on 34 | `OnboardingSeed.swift:152` |
| | `-titheSeedScheduleRows` | 38's rows, with three fixture rows | `OnboardingSeed.swift:261` |
| | `-titheSeedCelebrationHour` | the hour on 39 | `OnboardingSeed.swift:283-286` |
| Home and the ledger, live shell | `-titheSeedHome`, `-titheSeedHomeAttested`, `-titheSeedHomeDebtDays`, `-titheSeedHomeNoRedirects`, `-titheSeedHomeNotice`, `-titheSeedHomeUpcoming`, `-titheSeedLedgerEmpty` | fixture values, a stored debt, a forced notice | `HomeSeed.swift:20-95` |
| Obligation | `-titheSeedObligation`, `-titheSeedSheetChecking`, `-titheSeedSheetRefused` | written records and accounts; forced sheet states | `ObligationSeed.swift:34-47` |
| Session loop | `-titheSeedSession`, `-titheSeedSessionShieldedCount`, `-titheSeedStartRefusal`, `-titheSeedHealthGate`, `-titheSeedTerminal`, `-titheSeedShieldPaused`, `-titheSeedInlineAppName` | seeded engine and store values, forced gates and refusals | `SessionSeed.swift:31-81` |
| Tabs, habits, settings, schedule | `-titheSeedTab`, `-titheSeedHabits`, `-titheSeedSettingsDelete`, `-titheSeedScheduleBlockNow` | written schedules, sessions, habits; a forced dialog; a written block | `TabSeed.swift:35`; `HabitsSeed.swift:57`; `SettingsSeed.swift:21`; `ScheduleSeed.swift:79` |
| Services | `-titheSeedRevokedScreenTime`, `-titheSeedReachability`, `-titheDebugDeliveredTotal` | a forced Screen Time fact, a forced network state, a forced Health total | `OnboardingSeed.swift:83`; `ReachabilityMonitor.swift:58`; `HealthKitService.swift:591` |
| The watch app | `-titheSeedBeginBlocked` | a forced Begin state on the watch | `TitheWatch/TitheWatchApp.swift:62` |
| The picture or the backend | `-titheShowThirds`, `-titheEmulators` | an overlay grid; the Firebase emulators | `TitheDesignSystem.swift:2451`; `EmailAuthSheet.swift:48` |
| The router | `-titheScreen` and the 17 seams only it reads: `-titheCauseVariant`, `-titheSeedConsequence`, `-titheSeedEarnBack`, `-titheSeedExitPath`, `-titheSeedFitnessExit`, `-titheSeedHomeExitGift`, `-titheSeedHomeScrolledToEnd`, `-titheSeedLedgerUnreadable`, `-titheSeedLinkChecking`, `-titheSeedNoRecentSession`, `-titheSeedOpeningBeat`, `-titheSeedPaywallPurchasing`, `-titheSeedPaywallStore`, `-titheSeedPaywallTrial`, `-titheSeedSignInError`, `-titheSeedSignInWorking`, `-titheWindowLabel` | the whole screen: fixtures, no gates (DEC-045) | `DebugScreenRouter.swift`; `ScreenFixtures.swift` |
| Environment | `TITHE_SESSION_PHASE`, `TITHE_OBLIGATION_STATE`, `TITHE_DEMO_DATA`, `TITHE_DONATION_MODE`, `TITHE_DONATION_PHASE`, `TITHE_WITNESS_LAUNCH_EPOCH` | forced phases and states (and the gate bypasses that go with them), demo data | `OnboardingState.swift:423`, `:445`; `HomeView.swift:1979`; `DonationService.swift:40`, `:60`; `ObligationPolicy.swift:53` |
| | `TITHE_AUDIT_STEP`, `TITHE_MANIFESTO_START_BEAT`, `TITHE_SIGNIN_PANE` | read only by pre-redesign views the live container does not draw | `AuditFlowView.swift:313`; `ManifestoView.swift:305`; `Screen3_SignIn.swift:232` |

### Gaps written up, not fixed

| # | Gap | Evidence | Why it stops here |
|---|---|---|---|
| W1 | **Screen 36 cannot be pictured from the live flow in a Debug build.** A seeded launch is a forward arrival, the live bridge answers "entitled" in Debug, and the flow moves on to 37. The only picture of 36 is with `-titheSeedPaywall`, which swaps the bridge | `PaywallLiveBridge.swift:28-34` (checked) | touching it is the paywall. Options for her: accept device pictures for 36, or a proposal for a seed that skips the Debug bypass |
| W2 | **No position-only route to 24 to 26, 30 to 32 or 38.** Their step seeds swap a bridge (24 to 26, 30 to 32) or need seeded answers (38). `capture-live.sh` labels them so | rows above | a position-only seed for these would add DEBUG branches inside flows under `Tithe/Screens/`, outside this task's files |
| W3 | **A Debug simulator picture can still differ from her phone** at the 8 `#if targetEnvironment(simulator)` sites and wherever a `#if DEBUG` branch is on the path (116 sites in the app). The device walk remains the proof (gap D5) | `git grep -hoE '^\s*#(if\|elseif)\s.*' -- 'Tithe/*.swift'` | by design of this wave |
| W4 | **`scripts/capture-sweep.sh` already refuses to run**: it expects 104 router nodes and the router has had 105 since 2026-09-29 (106 on this branch) | `scripts/capture-sweep.sh:29`; `DebugScreenRouterPinTests.swift` | not in this task's files; a one-line fix |
| W5 | **Two old sheets have no view type**, so the tripwire counts them by property name: "Save as Preset" and the calendar notice | `HomeView.swift:2274`; `SettingsView.swift:332-335` | counted, not fixed (Wave 5 owns C1 and C3) |
| W6 | **The tripwire leaves out the whole file that declares a view**, so a file that declares several listed views hides one of them building another. `Screen6_Redirect.swift` declares four (`MethodSwitcherSheet`, `FitnessGoalEditorSheet`, `MonthlyStandardEditorSheet`, `Screen9C_CharityPicker`); none builds another today | reviewer, by listing every occurrence | scoping the exclusion to a type's own body needs a parser; the limit is stated in the test |
| W7 | **`capture-live.sh` cannot reset a signed-in account** in the simulator's Keychain, so 22 moves on when one is there. It does clear linked accounts first: the first run drew 31 under 29's name because one was left on the shared simulator | measured 2026-10-11; `RedesignLinkFlowModel.swift:190-194` | no seed signs a member out, and adding one is outside this task's files |

### Review (required by TOS-005)

`swift-reviewer`, 2026-10-11, read-only, over `ef5a3ae8..6e82b4a8`: **no critical or high finding.** It ported the preprocessor and the counter to Python, ran them over all 330 non-Debug sources, and reproduced the 33 allowlist numbers exactly (its claim, not re-run by me).

| Finding | Disposition |
|---|---|
| Medium: a `TITHE_` seam exported as `SIMCTL_CHILD_TITHE_…` would reach the app and the picture would still be labelled live | fixed: the script refuses to run |
| Medium: the script's reset claim was wider than what it did, and a failed reset still took the picture | fixed: the claim says exactly what is reset; a failed reset takes no picture |
| Medium: the staleness check could pass for a build made from another tree | fixed: the script reads the build folder's recorded project path, and checks with the lock held |
| Medium: the script uses the shared simulator, against the August rule that capture work uses a private one | kept, and said in the script: the October capture scripts use the shared iPhone 17 the same way, under the lock. `TITHE_SIM` points it elsewhere. The status bar is now cleared on every exit |
| Low: the seam scan missed the watch app's one seam, and a name with a digit | fixed: all six targets are scanned; digits are matched |
| Low: nothing held the script's two lists to the test's sets | fixed: `testTheCaptureScriptLabelsFromTheSameClasses` |
| Low: constructions written `Name.init`, with the opener on the next line, or after a tab were not counted (none exist today) | fixed, with assertions |
| Low: a directive written another way (`#if(DEBUG)`), or a new condition, would be handled silently | fixed: `testTheScanKnowsEveryCompilationConditionTheAppUses` fails on any shape or condition the scan does not know |
| Low: the whole-file exclusion (W6); an unknown row id ended with no pictures and no error; lock edge cases on interrupt | W6 written up; the other two fixed |
| Low: the router node's comment said "nothing here can write"; a second `OnboardingState` re-applies launch seeds | fixed: the comment says what is true |

### Mutants (final code at `447348c5`; each a swap, never an addition; run by class name)

Each batch was applied to a tree byte-identical to the commit, run against `DebugScreenRouterPinTests` and `ConvergencePinTests` (47 tests), and reverted by the inverse swap; the tree was checked byte-identical again after each. Every one of the ten new tests was seen to fail on a mutant aimed at it, and no test failed that a mutant was not aimed at.

| Batch | Mutant (swap) | Test it killed, and the message |
|---|---|---|
| A | a pass-through onboarding arm draws `HabitsView()` instead of `Color.clear` | the tripwire: "HabitsView is built in 3 places a Release build compiles; the allowlist says 2. An old screen gained a way to reach a member" |
| A | the `.intent` arm draws `EmptyView()` instead of `Screen5_Intent()` | the tripwire: "Screen5_Intent is built in 1 places … Lower its number to 1 in this commit" |
| A | the intake node resolves to the reveal | `testTheLiveIntakeHasItsOwnRouterNode` |
| A | the intake node draws `StartingScheduleFlowView` instead of the live arm's type | `testTheIntakeNodeRendersTheFlowTheLiveArmRenders` |
| A | `-titheSeedEmailSheet` renamed in the app | `testEveryDebugSeamIsClassified`, both directions |
| A | two seams trade lists in `capture-live.sh` | `testTheCaptureScriptLabelsFromTheSameClasses` |
| A | `#if DEBUG` becomes `#if os(iOS)` in `OnboardingState.swift` | `testTheScanKnowsEveryCompilationConditionTheAppUses`: "Tithe/OnboardingState.swift: #if os(iOS)" |
| B | a listed view's name no longer exists in the app | `testEveryTripwireSurfaceIsStillDeclaredInTheApp` |
| B | the whole-identifier check before a name never fires | `testOccurrencesCountsWholeNamesAndOnlyWhereAViewIsBuilt` |
| B | `DEBUG` is treated as not known instead of off | both `testReleaseOnly…` tests |
| C | a condition the scan does not know drops its `#else` arm | `testReleaseOnlyFollowsNestingChainsAndKeepsBothArmsOfAConditionItDoesNotKnow` |
| C | `Name.init` is no longer a construction | `testOccurrencesCountsWholeNamesAndOnlyWhereAViewIsBuilt` |

Before any implementation the same tests were run first and failed for the reason each names: the two count pins read 105 against 106, the node did not exist, and the tripwire, run against an empty allowlist, reported the 33 numbers that became the allowlist.
