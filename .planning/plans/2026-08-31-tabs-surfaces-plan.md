# Tabs & Surfaces Redesign — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development.
> Steps use checkbox (`- [ ]`) syntax.

**Goal:** All 32 TABS-SURFACES nodes of the coverage matrix flipped to DESIGN-BUILT —
Home's 11 states, the session-loop remainder (fitnessExit, conseqConfirm), the
Obligation group (obLapsed, obDebtSettle, fulfill, ledger), Schedule (4), Clarity (3),
Community (2, J.2 override), Settings (6) — under the two-goal operating model, with
the Day-10 fitness-debt loop wired end-to-end and the Community peer-feed backend
built to the letter of K.8/K.9.

**Architecture:** `HomeStateResolver`/`ObligationSurface` stay the single sources of
truth; `HomeStandingCard` gains a distinct `.alert` case for the Day-10 escalation,
fed by a new `FitnessDebt.alertThresholdDays` constant instead of the debt's own
2-day earn-back window (which currently deletes the debt outright — this plan changes
that so a carried debt survives to be *settled*, not silently forgotten). Ledger rows
move from the ad hoc Completed/Carried/Outstanding vocabulary onto the comp's
Pending/Verified/Unresolved/Settled/On-your-word set, sourced from the ALREADY-BUILT
`ObligationState` lifecycle machine (`ObligationPolicy.state(of:now:)`) rather than a
new one. Community gets a second Firestore collection (`sharedMoments`) with
author-only writes and any-authenticated-member reads, schema-validated, separate from
the private per-member collection. Settings' new screens (setLinked, setData,
setDelete) are shells over existing inline logic and existing service calls — no new
account-level mechanics except the honest support-mail request (J.4).

**Spec:** `.planning/specs/2026-08-31-tabs-surfaces-redesign-design.md`
(founder-approved 2026-08-31, revised under register §K) — binding, incl. §2 rulings
J.1–J.4 and the §9 hard border with HABITS. Recon:
`.planning/TABS-SURFACES-RECON-2026-08-31.md` (32-node inventory, founder rulings).
Register: `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §J (Tabs rulings), §K (twelve-flag
review), §I.2 (R-V2-2 "Reached→Verified" requirement + counsel-notice obligation).
Coverage tracking: `.planning/DESIGN-COVERAGE-MATRIX-2026-08-31.md` — update at the gate.
Design source: `Tithe Tabs.dc.html` (Home/Schedule/Clarity/Community/Settings-profile
markup + `renderVals()`/`THEME`) and `Tithe Prototype.dc.html`'s `def()` switch
(fitnessExit, conseqConfirm, obDebtSettle, obLapsed, fulfill, ledger, setLinked,
setPresets, setHistory, setData, setDelete node data) — both in
`scratchpad/design-drop-2026-08-31/design_handoff_tithe_app/`.

## Global Constraints

- Operating model (`.planning/SLICE-OPERATING-MODEL-2026-08-31.md`): visual foundation
  first; copy/assets as swap-clean layers; a Screen Interrogation seat runs per screen
  before its review closes (purpose → member flows incl. empty/denied/offline/interrupt →
  wiring trace → WIRING-FLAGs in the ledger); reviewers hunt bugs with fix-in-slice
  mandate; missing screens follow the derivative-in-house / novel-handoff protocol.
- **Gate invariant (K.10):** VISUAL-SYSTEM fidelity — tokens, hierarchy, spacing,
  component grammar match the comp, verified by screenshots at representative devices.
  NOT literal CSS transcription. Dynamic Type, safe areas, device sizes, and native
  interaction behavior outrank any literal CSS value they conflict with.
- **Banned vocabulary:** "window" (K.3) — never introduce a new instance; the setData
  screen already avoids it ("within the stated timeframe"). "Lapsed" and "debt-settle"
  stay INTERNAL only (K.12) — never rendered to a member.
- **Untouchables:** `CopyBank.WitnessConsent` + the commitment pledge — verbatim,
  no edits. Money-path logic (Dwolla/Plaid/StoreKit, settlement, consequence execution)
  changes ONLY through the J.1 proposal's founder approval — staged, never
  auto-executed.
- **TestFlight embargo in force** (register, 2026-08-31) — merges are plumbing;
  nothing distributes.
- **Hard border with HABITS (§9, binding):** this plan touches NOTHING in
  `SettingsView.swift`'s `habitsSection` "Manage habits" row (lines 960-964),
  Clarity's habits content (the `habCardRef` block in the comp, `clarityFocus ==
  'habits'`), the Quiz, or any `hab*` node/screen. Clarity's habits section renders a
  SHELL only in this slice (existing content untouched, no new habits logic added).
  Shared-file needs (SettingsView.swift, AuditHistoryView.swift are touched by both
  lanes) route through the controller as a Ruling before either lane edits the other's
  section of the file.
- **Brand voice:** no em dashes, no exclamation points, no emoji, no bold/semibold
  emphasis (italic only), no motivational cliches, no urgency language, ownership
  language over product language, lowercase quiet convictions for headers, no feature
  bullets. Dissolve-only screen transitions (~400ms ease-in-out); opacity-only text
  fade-ins; no spinners, no confetti, no gamification.
- **Design tokens only:** `TitheColors.*`/`TitheTypography.*` — never `Color(hex:)` or
  `.custom("fontName"` in Screens/Views/Components. No deprecated aliases.
- TDD; named mutants; floors by `xcodebuild test … | xcresulttool` with a PINNED
  `-resultBundlePath` only — never a bare pass/fail read. Re-read `MIN_IOS_TESTS`
  from `scripts/ship-check.sh` at gate time; never assume the onboarding lane's count.
  pbxproj 4-entry for every new file (PBXBuildFile / PBXFileReference /
  PBXSourcesBuildPhase / PBXGroup). Never `git checkout --` / `reset --hard` / `clean`.
- **Commit sequencing:** feat commits before the chore(gate) commit that bumps floors;
  never bundle a floor bump into a feat commit.
- **Worktree:** `.claude/worktrees/tabs-surfaces`, branch `tabs-surfaces`. Do not touch
  files owned by the concurrent HABITS lane (Clarity's habits content, the Quiz,
  hab*.swift) or the ONBOARDING lane (onboarding screens, StatementScreen, ImagerySlot
  additions — this slice's new imagery slot, `bedroomTithe`/equivalent, is additive
  only, never edits an ONBOARDING-owned case).
- Test command: `xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination
  'platform=iOS Simulator,name=iPhone 17' -only-testing:TitheTests/<Class> -quiet`;
  authoritative counts via xcresulttool with `-resultBundlePath` pinned. Gate lock,
  lane-private DerivedData, and shared-simulator discipline per
  `.planning/plans/2026-08-12-design-implementation.md`'s house verification standard —
  every gate task in this plan inherits it by reference.

## What already exists / NOT in scope

DESIGN-BUILT already (core-loop, untouched): sessionSetup, commitPaths, commitReview,
sessionActive, shield, shieldConfirm, shieldEnded, commitUnlock, exitPending,
exitConfirm, sessionComplete, conseqActive/conseqCompleted/conseqExpired (spot-QA copy
only, no rebuild). NOT in scope: onboarding screens (ONBOARDING lane), the Quiz and all
`hab*` nodes and Clarity's habits content (HABITS lane), the witness engine's core
matching logic (`WitnessCheckService`, `SettlementService` — untouched except the
ledger's presentation layer), final photography (dev defaults ship, swap-clean).

---

### Task 1: Shared foundation — the Day-10 fitness-debt engine + `HomeStanding.alert`

Closes the recon's Critical WIRING-FLAG (obDayTen has no `.alert` case) and the
missing engine work every other Obligation task depends on (obDebtSettle, the Home
alert card, the Ledger's carried-row freshness). Real conflict found in recon: the
existing `SessionService.expireStaleFitnessDebtIfNeeded()`
(`Tithe/Services/SessionService.swift:1684-1693`) DELETES a carried fitness debt the
first foreground after its 2-day `endDate` closes — a deliberate 2026 audit-P1 fix for
a debt that "lingered forever" with no way to resolve it. That fix predates
obDebtSettle: there was no settlement UI, so deletion was the only way to end a
lingering debt. Now that obDebtSettle exists, the debt should persist (still shown as
`.carried` on Home) until the member explicitly resolves it — "Carry it forward" (stays
open, no deadline change — comp verbatim) or the J.1-gated "Give instead". Deletion
without resolution would silently discard a debt the comp promises to keep visible for
10+ days.

**Files:**
- Modify: `Tithe/Models/FitnessDebt.swift` — new `alertThresholdDays` + `isPastAlertThreshold(now:)`.
- Modify: `Tithe/Screens/Home/HomeStateResolver.swift` — `FitnessStandingKind` gains `.alert`.
- Modify: `Tithe/Services/SessionService.swift:1684-1693` — `expireStaleFitnessDebtIfNeeded()` stops auto-deleting at `endDate`.
- Modify: `Tithe/Views/FitnessExitDecisionView.swift` (the `FitnessDebtManager` enum, ~line 601) — new `static func clearDebt(defaults:)` for the explicit-settlement callers (Task 2, Task 4's approved diff).
- Modify: `Tithe/Screens/Home/HomeView.swift:204-225` (`makeInputs`) and `:374-396` (`standingCards`) — fitness-standing derivation reads the new threshold instead of `endDate`.
- Modify: `Tithe/Screens/Home/HomeComponents.swift:673-755` — `HomeStanding` enum gains `.alert(remainingText: String, window: String)`; `HomeStandingCard` renders it.
- Test: `TitheTests/HomeStateResolverTests.swift` (extend), new `TitheTests/FitnessDebtDayTenTests.swift`, `TitheTests/HomeViewTests.swift` (extend), `TitheTests/SessionServiceTests.swift` (extend the existing `expireStaleFitnessDebtIfNeeded` coverage).

**Interfaces:**

```swift
// Tithe/Models/FitnessDebt.swift — new extension
extension FitnessDebt {
    /// Founder ruling (Tabs & Surfaces spec §3, L-tier obDayTen): a carried debt
    /// escalates to the Home alert card once it has been carried this many days —
    /// independent of `carryForwardDays` (the 2-day earn-back window), which only
    /// gates the polling loop. Single source of truth; the resolver, HomeView, and
    /// the Ledger's freshness note all derive from here, never a local literal "10".
    static let alertThresholdDays = 10

    /// True once `startDate` is at least `alertThresholdDays` in the past.
    func isPastAlertThreshold(now: Date = Date()) -> Bool {
        guard let alertDate = Calendar.current.date(
            byAdding: .day, value: Self.alertThresholdDays, to: startDate
        ) else { return false }
        return now >= alertDate
    }
}
```

```swift
// Tithe/Screens/Home/HomeStateResolver.swift — FitnessStandingKind
enum FitnessStandingKind: Equatable {
    case none, carried, settled
    /// Day-10 escalation (spec §3 L-tier). The resolver still IGNORES this by
    /// design (§8.21 — standing is a section, not a page state); only HomeView's
    /// rendering layer reads it to choose between HomeStandingCard's carried and
    /// alert presentations.
    case alert
}
```

```swift
// Tithe/Services/SessionService.swift — replaces the body at 1684-1693
func expireStaleFitnessDebtIfNeeded() {
    // No longer deletes on window close (build-24 P1 fix's problem — "no way to
    // resolve it" — no longer holds: obDebtSettle is the resolution path). A debt
    // is cleared ONLY by explicit settlement (FitnessDebtManager.clearDebt, called
    // from the Debt Settle deck's "Carry it forward" no-op path is NOT a clear —
    // it deliberately does nothing — or from the approved J.1 charity diff).
    // This method now only logs the transition for observability; it performs
    // no mutation. Kept as a named call site (not deleted outright) so a future
    // absolute-retention ceiling has somewhere to attach without re-litigating
    // every call site.
    guard let debt = FitnessDebtManager.loadStoredDebt(), Date() >= debt.endDate else { return }
    TitheLog.session.info("fitness debt past its 2-day earn-back window; now carried indefinitely pending settlement")
}
```

```swift
// Tithe/Screens/Home/HomeView.swift — makeInputs, replaces line 221
fitnessStanding: Self.fitnessStanding(for: debt, now: now),
```
```swift
// new static helper, same type
static func fitnessStanding(for debt: FitnessDebt?, now: Date) -> FitnessStandingKind {
    guard let debt else { return .none }
    return debt.isPastAlertThreshold(now: now) ? .alert : .carried
}
```
```swift
// standingCards, replaces the guard at line 380 — stop rendering the detailed
// progress card once escalated; the alert card (below) takes over.
guard let debt, !debt.isPastAlertThreshold(now: now) else { return [] }
```
```swift
// new builder alongside carriedStanding, HomeView.swift
static func alertStanding(debt: FitnessDebt) -> HomeStanding {
    .alert(
        remainingText: LedgerNarrative.movementPhrase(
            goalType: debt.goalType, amount: debt.remainingDeficit
        ),
        window: CopyBank.Home.carriedDaysLabel(Self.daysCarried(debt, now: Date()))
    )
}
static func daysCarried(_ debt: FitnessDebt, now: Date) -> Int {
    max(0, Calendar.current.dateComponents([.day], from: debt.startDate, to: now).day ?? 0)
}
```

```swift
// Tithe/Screens/Home/HomeComponents.swift — HomeStanding enum
enum HomeStanding: Equatable {
    case carried(progressText: String, fraction: Double, window: String)
    case settled(line: String)
    /// Day-10 escalation. Comp: `#FFF6D0` fill, tappable, chevron — distinct from
    /// the calm outline-only `.carried` card. R2 ("Carried is a state, not a
    /// judgment... never an alert badge") is about JUDGMENT color — destructive
    /// red, an overdue-bill register — not about visual weight. `.alert` stays on
    /// the warm/cream ladder (`TitheColors.cream`, the SAME hex as the comp's
    /// alert fill — an existing token, not a new saturated color) and never
    /// reaches `TitheColors.destructive`. Flagged for founder awareness at the
    /// gate walk: this is the first Home standing card with a filled (not
    /// outline) treatment, a deliberate escalation beyond R2's original "calm
    /// only" framing for the specific Day-10 case the comp requires.
    case alert(remainingText: String, window: String)
}
```
HomeStandingCard.body gains a `case let .alert(remainingText, window): alert(remainingText: remainingText, window: window)`
arm; `alert(remainingText:window:)` renders on `TitheColors.cream` fill (not outline),
the comp's exact copy grammar ("{{ carriedRemaining }}" / "carried {{ N }} days" /
"Keep it open, or settle it another way" chevron row). The call site in `HomeView`
body wraps ONLY this card in a `Button`/`.onTapGesture` routing to `obDebtSettle`
(the `.carried` and `.settled` cards stay non-interactive, matching the comp — only
`showCarriedAlert`'s div has an `onClick`).

- [ ] **Step 1: Failing tests.** `FitnessDebtDayTenTests`: a debt with
      `startDate` 9 days ago → `isPastAlertThreshold == false`; 10 days ago →
      `true`; 10 days + 1 hour ago → `true`. `HomeStateResolverTests`: extend the
      existing standing test with a Day-10 row asserting `.alert` state does NOT
      change the page `HomeState` (still `.idle` etc — resolver ignores it by
      design, per the existing `testCarriedStandingIsOrthogonalToTheState`
      pattern). `SessionServiceTests`: a debt past `endDate` survives a call to
      `expireStaleFitnessDebtIfNeeded()` (inverts the old assertion — this is the
      named mutant target). RED.
- [ ] **Step 2: Implement** the four snippets above. GREEN.
- [ ] **Step 3: Mutation-verify.** Mutant A: revert `expireStaleFitnessDebtIfNeeded`
      to delete on `endDate` → the SessionServiceTests survival assertion dies.
      Mutant B: hardcode `alertThresholdDays = 2` → the 9-day-ago test (expects
      `false`) flips to `true` and dies. Mutant C: `standingCards` guard reverted
      to `now < debt.endDate` → a debt at day 5 (past `endDate`, before Day 10)
      stops rendering its carried card, and a new `HomeViewTests` case pinning
      "carried card still shows at day 5" dies. Revert by inverse edit; `git
      status` clean.
- [ ] **Step 4: Screen Interrogation** on the Home alert card: what does a member
      do here? Tap → settle sheet (the Home-side mini-sheet — built by TASK 4, see
      dated correction there; "Keep it accruing" / "Settle another way") → obDebtSettle. No-tap → card persists
      every Home render until resolved. Denied/offline: `debt` reads from
      App Group only (no network dependency) — unaffected by connectivity.
- [ ] **Step 5: Commit** — `feat(home): Day-10 fitness-debt engine + HomeStanding.alert`.

---

### Task 2: Community backend pole — Firestore rules + structured share model (K.8/K.9)

Starts early per the sequencing instruction: this is the slice's longest pole and the
only task with a real security-review surface. Verbatim rules diff, per K.9's binding
requirement.

**Files:**
- Modify: `backend/firestore.rules` (the real, deployed rules file — verified present).
- New: `Tithe/Models/SharedMoment.swift` (the structured-share model).
- New: `Tithe/Services/CommunityFeedService.swift` (reads the `sharedMoments`
  collection; writes are author-scoped).
- Test: `TitheTests/SharedMomentTests.swift` (encode/decode + the public-metadata
  enumeration guard), a rules-emulator test if the project's CI already runs one for
  `backend/` (grep `firebase.json`/`firestore.rules` test tooling at task time before
  assuming one exists — if none exists, the rules diff is verified by manual review
  + the founder gate, and that absence is stated plainly, not silently assumed away).

**The structured-share model — exact public-metadata enumeration (K.8, verbatim):**

```swift
// Tithe/Models/SharedMoment.swift
import Foundation

/// A member's opt-in, per-moment share of a completed session. Structured only —
/// NO free text (K.8: this is what "eliminates free-text moderation in v1" means;
/// it does NOT eliminate trust/safety work — report/hide/unshare/cascade below
/// still apply to structured data, because a first name + a path label is still
/// user-generated social data).
///
/// Public fields are EXACTLY these four. Nothing else is ever written to the
/// shared collection — no amount, no charity name, no habit content, no custom
/// text of any kind (spec §6, binding enumeration).
struct SharedMoment: Codable, Identifiable, Equatable {
    let id: String                  // Firestore doc id
    let authorUID: String           // owner, for the security-rule author check — NEVER rendered
    let firstName: String           // public
    let durationMinutes: Int        // public — session length, not the stake
    let pathLabel: String           // public — "Future" / "Fitness" / "Philanthropy", never the amount/goal/cause name
    let sharedAt: Date              // public — share timestamp
    let sourceSessionID: String     // owner-scoped linkage for unshare/cascade — NEVER rendered
    var reportCount: Int            // moderation-internal — NEVER rendered
    var isHidden: Bool              // moderation-internal — NEVER rendered

    enum CodingKeys: String, CodingKey {
        case id, authorUID, firstName, durationMinutes, pathLabel, sharedAt
        case sourceSessionID, reportCount, isHidden
    }
}
```

**Firestore rules diff (verbatim; the plan states it, not a paraphrase):**

```
// backend/firestore.rules — ADD alongside the existing member-scoped rules.
// Private member records are UNCHANGED — owner-only reads, already the case
// (verify the existing top-level match block at task time; do not restate it
// here in a way that could drift from what is actually deployed).

match /sharedMoments/{momentId} {
  // Any authenticated member can read the feed — that is what makes it a feed.
  allow read: if request.auth != null;

  // Only the author may create their own moment, and only in the structured
  // shape — no extra fields, no free text, no money/charity/habit content.
  allow create: if request.auth != null
    && request.auth.uid == request.resource.data.authorUID
    && request.resource.data.keys().hasOnly([
         'authorUID', 'firstName', 'durationMinutes', 'pathLabel',
         'sharedAt', 'sourceSessionID', 'reportCount', 'isHidden'
       ])
    && request.resource.data.firstName is string
    && request.resource.data.firstName.size() > 0
    && request.resource.data.firstName.size() <= 40
    && request.resource.data.durationMinutes is int
    && request.resource.data.durationMinutes > 0
    && request.resource.data.pathLabel in ['Future', 'Fitness', 'Philanthropy']
    && request.resource.data.sharedAt == request.time
    && request.resource.data.reportCount == 0
    && request.resource.data.isHidden == false;

  // The author may delete their own moment at any time (unshare — effective
  // immediately for all readers, per spec §6). No update rule: a shared moment
  // is immutable once posted except for the moderation fields below, which
  // only server-side (Cloud Functions, admin SDK — bypasses client rules
  // entirely) may touch, so no client `allow update` exists for reportCount /
  // isHidden at all — a client can never soften its own report count.
  allow delete: if request.auth != null && request.auth.uid == resource.data.authorUID;
}
```

- [ ] **Step 1: Report/hide/unshare/cascade handling paths (K.8), stated as
      real code sites, not prose:**
  - **Report** — client writes to a SEPARATE `momentReports/{reportId}` doc
    (reporterUID, momentId, reportedAt; write-only for the reporter, no read
    rule for non-admins) rather than mutating `sharedMoments` directly (matches
    the rules diff above — clients cannot touch `reportCount`). A Cloud
    Function (new: `functions/src/moderateReports.ts` or the project's existing
    Functions layout — verify the real path at task time) increments
    `reportCount` server-side and flips `isHidden = true` locally for the
    reporting client immediately (client-side local hide list, App Group or
    UserDefaults-scoped, keyed by momentId — a report hides it FOR THE
    REPORTER before the server round-trip, per spec: "report → hidden for
    reporter immediately, queued for founder review"), and auto-suppresses
    (`isHidden = true` for everyone) once `reportCount` crosses a threshold
    pinned by test (recommend 3, founder-confirmable at gate — flag it, do not
    silently assume).
  - **Hide** (distinct from report — a personal mute, no moderation queue
    entry) — same local hide-list mechanism, client-only, no Firestore write.
  - **Unshare** — the rules' `allow delete` above; `CommunityFeedService.unshare(momentId:)`
    calls `Firestore.document(...).delete()`.
  - **Account-deletion cascade** — `AuthService.deleteAccount()` (the same call
    site SettingsView's delete flow and the new setDelete screen both use, Task
    18) gains a step: query `sharedMoments` `where authorUID == uid` and batch-delete
    every match BEFORE the account record itself is removed, so no orphaned
    moment survives a deleted author. Real code site: `Tithe/Services/AuthService.swift`
    (grep the exact `deleteAccount()` body at task time — cite the real
    line range before editing; do not guess the method's current shape).
- [ ] **Step 2: `CommunityFeedService`** — `func recentMoments(limit: Int) async throws -> [SharedMoment]`
      (filters `isHidden == false` AND excludes the local hide-list client-side),
      `func share(session:, pathLabel:, firstName:) async throws`,
      `func unshare(momentId:) async throws`, `func report(momentId:) async throws`,
      `func hideLocally(momentId:)`.
- [ ] **Step 3: Tests.** `SharedMomentTests`: encode/decode round-trip; a
      construction attempt with a fifth field (simulated via a raw dictionary
      decode) fails — pins the four-field enumeration as a compile-time AND
      runtime guard. Mutant: add a fifth public field (e.g. `amountText`) →
      the enumeration test's `Mirror`-based field-count assertion dies.
- [ ] **Step 4: Commit** — `feat(community): shared-moment model + Firestore rules (K.8/K.9)`.

---

### Task 3: Community frontend — the comp's peer feed (J.2 override)

Supersedes the round-3 CMO curated-content model (`CommunityFeedView.swift`'s
existing `CommunityPieceCard`/`CommunityQuoteCard`) with the comp's structured feed.
Depends on Task 2.

**Files:**
- Modify: `Tithe/Screens/Community/CommunityFeedView.swift` (470 lines today — the
  curated-content rendering is REPLACED; verify no other screen imports
  `CommunityPieceCard`/`CommunityQuoteCard` before deleting them — grep first).
- New: `Tithe/Screens/Community/ShareMomentSheet.swift` (the comp's "Show where
  yours went." → Share entry point; opt-in, off by default, per-moment).
- Test: `TitheTests/CommunityFeedViewTests.swift` (new — state selection: normal vs
  `commQuiet`).

- [ ] **Step 1:** Comp copy verbatim: headline `communityHeadline` ("Members, this
      week." / quiet: "Quiet, so far." + "What members share lands here."),
      presence card ("{{ presenceCount }} reclaiming right now" — opt-in gated,
      absent not zeroed when the member has never opted into presence, matching
      the house honesty rule §2.3), feed cards (image + line + first-name meta),
      "Show where yours went." share row.
- [ ] **Step 2:** Wire `ShareMomentSheet` from a completed session's own
      completion surface (SessionCompleteView or the Ledger row detail — verify
      the real completion call site at task time) — opt-in checkbox, off by
      default, per spec §6; on confirm calls `CommunityFeedService.share(...)`.
- [ ] **Step 3:** Report/hide affordances on each feed card (swipe action or
      long-press menu — verify existing House pattern for row actions elsewhere,
      e.g. `LedgerRowView`, before inventing a new gesture grammar).
- [ ] **Step 4: Screen Interrogation.** Empty/quiet state: comp's `commQuiet`
      copy, no exhortation. Denied/offline: feed read fails → an honest
      "can't read the feed right now" state (house register, matching Clarity's
      "We can't read your Tithe history right now." grammar) — never a silent
      blank screen. Interrupt: sheet dismiss mid-share leaves no partial write
      (the share call is atomic — single document create).
- [ ] **Step 5: Commit** — `feat(community): peer-shared-moments feed (J.2 override)`.

---

### Task 4: obDebtSettle — the Day-10 destination (NOT-BUILT → build)

Depends on Task 1 (engine) and precedes Task 5 (the J.1 proposal it partially gates).

> **Dated correction (controller, 2026-08-31):** the plan as drafted referenced a
> "Task 2 Home-side mini-sheet" that no task actually built (Task 2 is the Community
> backend — a stale cross-reference caught by Task 1's implementer). The mini
> settle-sheet ("Keep it accruing" / "Settle another way") is hereby OWNED BY THIS
> TASK: build it as a small sheet component inside `HomeView.swift`'s scope (or a
> sibling file with pbxproj 4-entry if it exceeds ~80 lines), presented from the
> Task 1 alert card's tap, with "Settle another way" routing to `DebtSettleView`
> and "Keep it accruing" dismissing with no state change. Pin both routes.

**Files:**
- New: `Tithe/Views/DebtSettleView.swift` (pbxproj 4-entry).
- Modify: `Tithe/Screens/Home/HomeView.swift` — builds the mini settle-sheet (per the
  dated correction above) and routes the Task 1 alert card's tap
  (and the mini settle-sheet's "Settle another way") to `DebtSettleView`.
- Modify: `Tithe/Screens/SettingsView.swift` — the profile's `hasBalance` "Fitness
  balance… Settle" row (recon: profile comp field `fitnessStanding: 'carried'`)
  routes here too.
- Test: `TitheTests/DebtSettleViewTests.swift` (new).

**Interfaces:** two-card deck matching `fitnessExit`'s swipe-card grammar (Task 6
builds the shared component — sequence this task AFTER Task 6 if the shared
`SwipeDeck`/`ExitChainCoverDeck` component does not yet exist; check at execution
time and reorder if needed, since both nodes render in "the exit-chain cover
grammar" per spec §4).

```swift
struct DebtSettleView: View {
    let debt: FitnessDebt
    @EnvironmentObject var sessionService: SessionService

    // Eyebrow: "Carried {{ N }} days" (comp verbatim, N = HomeView.daysCarried)
    // Headline: "Choose how to settle it." (comp verbatim)
    // Card 1 — "Carry it forward" / "{{ target }} {{ unit }}" / "Stays open.
    //   No deadline changes." — REAL: does nothing but dismiss. The debt is
    //   already persisted indefinitely per Task 1; there is no state to change.
    // Card 2 — "Give instead" / "{{ stake }}" / "Settled now, to a cause of
    //   your choosing." — FOUNDER-APPROVAL-GATED (Task 5). Until approved,
    //   routes to `interimGiveInsteadNotice` (below) — NOT a dead end, NOT a
    //   fabricated success: an honest "being finalized" statement with a
    //   working way back to "Carry it forward".
}
```

- [ ] **Step 1: Failing tests** — "Carry it forward" leaves `FitnessDebtManager.loadStoredDebt()`
      unchanged (no mutation) and dismisses to Home; the interim "Give instead"
      route renders the honest notice (not a crash, not a fake confirmation) and
      offers "Carry it forward" from there too (no dead end, per J.1's exact
      instruction). RED → implement → GREEN.
- [ ] **Step 2: Interim notice copy** (real, ships now, replaced wholesale once
      Task 5 is approved and dispatched):
      `"Settling this by giving to a cause is being finalized. Carry it forward
      keeps it open with no deadline change."` — states exactly what is true
      (a feature is incomplete), makes no money-movement promise, and hands the
      member a working alternative in the same breath. CopyBank site:
      `CopyBank.DebtSettle.giveInsteadInterimNotice` (new enum).
- [ ] **Step 3: Screen Interrogation.** What is this screen for? Resolving a
      carried fitness debt once it has escalated. Flows: tap in from Home alert
      card, from Settings' Fitness-balance row, from the mini settle-sheet's
      "Settle another way". Every entry point converges here — no second copy of
      the deck. Denied/offline: reads only App Group state, unaffected.
- [ ] **Step 4: Commit** — `feat(obligation): Debt Settle deck (Day-10 destination); Give-instead interim honest notice`.

---

### Task 5: J.1 PROPOSAL — the charity re-route routing diff (FOUNDER-APPROVAL-GATED)

**This task is a PROPOSAL, not an implementation dispatch.** Per the money-path
hard gate (CLAUDE.md, Engineering Method) and the spec's explicit instruction, the
diff below is drafted, shown to the founder at plan review, and NEVER wired by an
implementer without an explicit, quotable approval recorded in the register. Task 4
already ships with charity reachable via the honest interim notice — no dead end
exists while this sits unapproved.

**Real-code recon backing this diff (verified 2026-08-31):**
- No existing code path converts a `FitnessDebt` (a movement obligation) into a
  money `ConsequenceRecord` — grepped `settleDebt`/`convertDebt`/`debtToCharity`/
  `giveInstead` across `Tithe/`: zero matches outside this plan. This is genuinely
  new engine surface, not a relocation of existing logic — which is exactly why it
  is money-path-adjacent and gated.
- `FitnessExitDecisionView.swift`'s `FitnessExitOption` enum (line ~591-596)
  already carries a dead `.charity` case — never constructed into a rendered card
  (`optionCards` at line 349-372 builds only `.earnBack` and `.carryForward`).
  Recon's claim that shipped fitnessExit is "a 3-option list incl. charity" does
  NOT hold against the running code; charity was already removed from the
  fitness-EXIT decision by an earlier founder ruling (build-23, 2026-08-03, per
  the file's own doc comment at line 14). **J.1's "relocate charity to
  obDebtSettle" is therefore not a removal-and-move on this screen** — it is a
  NEW capability on obDebtSettle that never existed on fitnessExit in the shipped
  app. Task 6 deletes the dead `.charity` enum case as cleanup, not as a
  behavior change.
- No steps-to-dollars (or minutes-to-dollars, calories-to-dollars) conversion
  rate exists anywhere in the codebase (grepped `DonationService.swift`,
  `FitnessDebt.swift`, `RedirectRecommendationEngine.swift`). **This diff cannot
  invent one** — it is flagged below as an open question for the founder, not
  assumed.

**The proposed diff (draft only — do not apply without approval):**

```swift
// Tithe/Services/FitnessConsequenceService.swift or a new
// Tithe/Services/FitnessDebtSettlementService.swift (implementer's call at
// dispatch time — either is a legitimate seam; this diff names the SHAPE, not
// the file).

/// OPEN QUESTION for founder approval, not resolved by this diff: what dollar
/// figure does "Give instead" ask for? Candidates, none chosen here:
///   (a) A fixed per-settlement dollar amount (matches the comp's swipe card,
///       which shows "$25" — but that is the member's ORIGINAL money-path
///       stake amount from onboarding, reused verbatim, not a fitness
///       conversion at all).
///   (b) A steps/calories/minutes-to-dollars rate, founder-set, applied to
///       `debt.remainingDeficit`.
/// The comp's own swipeCards data (`Tithe Prototype.dc.html` def('obDebtSettle'))
/// uses `'$' + s.stake` — the member's ALREADY-CHOSEN dollar stake from
/// onboarding (option (a)). This diff adopts (a) as the LEAST-invented reading
/// (no new conversion math, reuses `OnboardingStore`'s existing stake figure)
/// but flags it for explicit founder confirmation before dispatch — a member
/// who set a $200 stake for an entirely different (money) method should not
/// silently have that number repurposed as their fitness-debt settlement price
/// without being told that is what is happening.
func settleFitnessDebtWithCharity(
    _ debt: FitnessDebt,
    cause: String,
    stake: Double,          // OnboardingStore's existing stake, per option (a) above
    now: Date = Date()
) -> ConsequenceRecord {
    // Mints a NEW .cause ConsequenceRecord — the SAME shape ConsequenceService
    // already produces for a money-path charity consequence (see
    // ConsequenceService's existing .cause construction — cite the real call
    // site at dispatch time, do not duplicate its logic here).
    let record = ConsequenceRecord(
        id: UUID(), triggeredAt: now, method: .cause,
        amountOrGoal: stake, goalType: nil, outcome: .owed
    )
    // The originating FitnessDebt is cleared ONLY after this record is
    // successfully appended (never before — an interrupted flow must not lose
    // the debt without gaining the charity obligation in its place).
    return record
}
```

- [ ] **Step 1: Controller review.** This task produces the diff above and STOPS.
      No commit, no dispatch, no code change to a real file. The controller
      presents this diff plus the open dollar-figure question to the founder
      at plan review, per the spec's binding instruction.
- [ ] **Step 2 (post-approval only, tracked as a follow-on, NOT part of this
      plan's task count):** once approved with the dollar-figure question
      answered, a NEW plan task (outside this document) implements the
      approved shape, replaces Task 4's interim notice, and follows the full
      TDD + mutation + Screen Interrogation discipline this plan uses
      everywhere else.

---

### Task 6: fitnessExit — the comp's 2-card deck (J.1)

**Files:**
- Modify: `Tithe/Views/FitnessExitDecisionView.swift` — the DECISION state's
  `optionCards` (lines 349-372) rebuilt as the comp's swipeable 2-card deck;
  `FitnessExitOption`'s dead `.charity` case removed (cleanup, not a behavior
  change — see Task 5's recon).
- Modify: `Tithe/Utilities/CopyBank.swift:2210-2216` — un-reserve `"Keep
  reclaiming"` for the second card's label (the founder's 2026-08-31 comment at
  this exact site names this task as the one that claims it).
- Test: `TitheTests/FitnessExitDecisionViewTests.swift` (extend).

**Decision-model mapping (stated explicitly, not left implicit — this is the
recon's flagged "DIFFERENT DECISION MODELS" question, resolved here):**
- Card 1, "Carry the gap forward" → unchanged mechanic, `.carryForward`
  (mints a `FitnessDebt` via the existing `chooseFitnessDebt` path — grep the
  exact call site at task time).
- Card 2, relabeled "Keep reclaiming" → the EXISTING `.earnBack` mechanic
  ("Move to unlock now" — shields stay up, the earn-back polling loop starts).
  Chosen over mapping it to a session-resume no-op because: (a) the comp's own
  card line "Still to reclaim. Nothing is carried." describes exactly what
  earn-back promises (nothing carries, because you finish it now), (b) this
  preserves both real, load-bearing engine behaviors (earnBack polling AND
  carryForward debt-minting) rather than deleting one, and (c) the SEPARATE
  escape hatch (`goBackButton`, `CopyBank.FitnessExit.goBackLabel` = "Continue
  session", routes to `reapplyShields()`) stays untouched below the deck,
  satisfying the spec's "ordinary exit chain untouched" instruction literally —
  it is a THIRD, unchanged control, not one of the two cards.
- **This mapping is a plan-time judgment call, not a founder ruling** — flag it
  explicitly at the screen's Screen Interrogation and confirm at the gate walk;
  if the founder intended "Keep reclaiming" to mean plain session-resume (making
  the escape hatch redundant with card 2), that is a small copy/routing swap at
  gate review, not a rearchitecture.
- [ ] **Step 1: Failing tests** — swipe-deck order pin (`.carryForward` first,
      `.earnBack`/"Keep reclaiming" second, matching the comp's `swipeCards`
      order); label pin ("Keep reclaiming" no longer collides with anything,
      since `.charity`'s dead card is gone); escape hatch untouched (existing
      `goBackButton` test, if any, still passes unmodified). RED → implement
      the swipeable deck (reuse `Tithe Prototype.dc.html`'s `hasSwipeCards`
      grammar: horizontal card stack, tap-to-select, dot indicator, single
      primary CTA) → GREEN.
- [ ] **Step 2: Mutation-verify.** Mutant: swap the two cards' order → the order
      pin dies. Mutant: route "Keep reclaiming" to `reapplyShields()` instead of
      `startGoalPolling` → an interrogation-seat regression test (new: asserts
      `FitnessConsequenceService.fitnessState` transitions to `.tracking` after
      selecting card 2) dies.
- [ ] **Step 3: Screen Interrogation.** Denied HealthKit mid-earn-back: existing
      `.earnBack` failure handling is unchanged (not touched by this task) —
      verify it still fires from the new card, don't assume.
- [ ] **Step 4: Commit** — `feat(session-loop): fitnessExit two-card deck (J.1)`.

---

### Task 7: conseqConfirm rebuild — the bedroom-tithe photo statement

> **Dated scope addition (controller, 2026-09-01, register §L.1):** this task also builds the
> THREE dedicated consequence screens the delta analysis proved missing — conseqActive,
> conseqCompleted, conseqExpired (matrix reclassed DB→OC). Their exact copy exists today only
> inside HomeStandingCard (HomeComponents.swift:674-686, 964-966); the new authority nodes
> (scratchpad/all-flows-unpacked/node-conseqActive.html / node-conseqCompleted.html /
> node-conseqExpired.html — these SUPERSEDE the old prototype per §L) draw full-bleed
> back-chevron screens. Build the three as one shared statement-screen composition (they share
> a grammar), routed from the Home standing card tap (interrogate: where does each state's tap
> land today?). conseqExpired's footnote copy ("400 steps was not delivered. It stays on the
> record." shape) exists nowhere in shipped source — CopyBank entries + pins per the node,
> value-templated. HomeStandingCard KEEPS its inline card (the card summarizes; the screen is
> the destination). Note the CTA typography: the new nodes render CTAs 17px/700 — the
> ctaLabel17 token lands in the ONBOARDING lane first (§L.2); if unmerged when this task runs,
> create the identical token here with a dated merge-collision note (identical name+value =
> clean merge).

**Files:**
- Modify: `Tithe/Views/ConsequenceConfirmationView.swift` — the `.completed`
  outcome path rebuilt as a photo-statement screen; the `.owed` (failure) path is
  EXPLICITLY OUT OF SCOPE for the comp's grammar (the comp's `conseqConfirm` node
  has no failure variant) and keeps its existing flat presentation — stated, not
  silently dropped.
- Modify: `Tithe/Models/ImagerySlot.swift` — new `bedroomTithe` case (additive
  only; do not touch any ONBOARDING-owned case in this enum — grep the file's
  ownership boundary at task time, since ONBOARDING is mid-flight on the same
  file per its plan's Task 2).
- Test: `TitheTests/ConsequenceConfirmationViewTests.swift` (new), a targeted
  resolver test closing the recon's WIRING-FLAG Moderate.

**Interfaces:**
```swift
// ConsequenceConfirmationView.swift — .completed path only
// eyebrow: "Transfer pending" (comp verbatim, `hasEyebrow`/`eyebrow` in the
//   photo-statement grammar)
// headline: "$\(stake) to \(cause)." — TEMPLATE, cause from the member's real
//   selected charity/destination, never a fixed mock name (matches the house
//   §8 rule already enforced elsewhere in this file for isCharityMethod)
// sub: "Tithe is watching for it." (comp verbatim)
// cta: "Done" — routes explicitly to obPending's underlying state, not a bare
//   `returnToIdle()` call left to chance.
private func dismissToTransferPending() {
    guard case .confirmed = consequenceService.consequencePhase else { return }
    consequenceService.resetForNewSession()
    sessionService.returnToIdle()
    // The resolver test below is what PROVES this line is sufficient — Home
    // must land on .transferPending purely from ObligationSurface.resolve
    // reading the just-created record, with no manual state push. If it does
    // not, this function needs an explicit route, not a comment claiming it
    // self-corrects.
}
```
- [ ] **Step 1: Failing test — the WIRING-FLAG closure.** New
      `HomeIntegrationTests` (or extend `HomeStateResolverTests` with a
      store-backed variant): construct a `ConsequenceStore` with one freshly
      `.owed` money record (no `claimedAt`), call
      `ObligationSurface.resolve(records:now:)`, assert `.outstanding` (NOT
      `.pending` — a record needs `claimedAt` to become pending witness per
      `ObligationPolicy.state`). This is the actual finding: conseqConfirm's
      "Done" cannot land Home on `.transferPending` by dismissal alone, because
      nothing in the confirmation flow calls `ObligationPolicy.claim(...)`.
      **This is a genuine gap, not a self-correcting one** — record it plainly.
- [ ] **Step 2: Resolve the gap for real** (not by faking the test): either (a)
      the money-path consequence trigger already calls `.claim` elsewhere in
      the flow before conseqConfirm ever renders (verify by tracing
      `ConsequenceService`'s `.owed` → `.confirmed` transition at task time —
      cite the real file:line), in which case the WIRING-FLAG closes by
      confirming that trace and pinning it as a regression test; or (b) it does
      not, in which case `dismissToTransferPending()` above must itself call
      the claim transition, and that is a real (small, non-money-moving)
      engine change this task makes, tested the same way. **Do not assume (a)
      without tracing it — this is exactly the kind of contradiction the
      Engineering Method exists to catch at the seam.**
- [ ] **Step 3: Build the photo-statement screen** (reuse ONBOARDING's
      `StatementScreen` scaffold if it has landed by execution time — check
      `Tithe/Components/StatementScreen.swift`; if not yet merged, build the
      local equivalent inline and leave a TODO citing the scaffold for a later
      consolidation pass, never block on a concurrent lane).
- [ ] **Step 4: Mutation-verify.** Mutant: remove the claim call from Step 2(b)
      → the resolver test from Step 1 fails again (proves the fix is
      load-bearing, not decorative).
- [ ] **Step 5: Commit** — `feat(session-loop): conseqConfirm photo statement + transferPending self-heal fix`.

---

### Task 8: obLapsed — full-screen escalation

**Files:**
- Modify: wherever obLapsed's current "Home subline" presentation lives
  (recon: shipped is a subline, not a screen — grep `CopyBank.Obligation.lapsedLine`'s
  render call sites at task time; likely `LedgerRowView`'s `.lapsed` caption arm,
  line ~499-502, is the ONLY current surface — verify before assuming a
  dedicated view exists).
- New (if the grep above confirms no dedicated screen): `Tithe/Views/LapsedObligationView.swift`.
- Test: extend `TitheTests` copy pins for the byte-identical CopyBank strings
  (already locked per recon — no new copy to author).

- [ ] **Step 1:** Comp verbatim (`Tithe Prototype.dc.html def('obLapsed')`):
      headline "The 7 days passed. The transfer hasn't moved.", sub "It stays
      open until you move it. Reclaiming cannot start again until it does.",
      CTA "I've made the transfer" (routes to the claim transition — reuse
      `ObligationPolicy.claim`, the SAME call Task 7 traces/wires), secondary
      "View details" → Ledger.
- [ ] **Step 2:** Wire the full-screen presentation to fire whenever
      `ObligationSurface.resolve` returns `.lapsed` (already the `.outstandingAction`
      Home state per `HomeStateResolver` — this task's screen IS the
      `.outstandingAction` hero's lapsed-specific full-screen cover, not a new
      resolver arm).
- [ ] **Step 3: Screen Interrogation.** Confirms the existing gate behavior
      (`ObligationPolicy.gatesNextSession`) is untouched — this task changes
      PRESENTATION of an already-gating state, never the gate logic itself.
- [ ] **Step 4: Commit** — `feat(obligation): obLapsed full-screen escalation`.

---

### Task 9: fulfill — sheet vs screen grammar

> **Dated correction (controller, 2026-09-01, register §L delta batch):** Step 2's "Comp copy"
> block below is STALE against the new authority (node-fulfill.html supersedes). The corrected
> node adds: a SECOND standalone 34px headline ("Link the account you put it into."), a reworded
> sub, and an itemized Amount/Into detail-row list. The implementer reads
> scratchpad/all-flows-unpacked/node-fulfill.html as the copy/structure authority and treats the
> stale block as historical; every string byte-verbatim from the node, pinned. The sheet-vs-
> screen grammar question resolves against the NEW node's own presentation.

> **Dated scope note (controller, 2026-09-01, from Task 8's review MEDIUM-2 — for TASK 11, not
> this task):** recorded here only if Task 11's own section is missed — the lapsedCoverBinding /
> activeCoverBinding presentation race is Task 11's to fix.

**Files:**
- Modify: `Tithe/Screens/LedgerView.swift:619-` (`FulfillSheet`, currently a
  `.sheet`-presented summary — verify the exact presentation modifier at the
  call site, line 75).
- Test: extend existing `FulfillSheet`-adjacent tests if any (grep at task time).

- [ ] **Step 1:** Read the comp's `fulfill` node CSS at plan-execution time
      (`Tithe Prototype.dc.html`'s shared template — `fulfill` is in the
      `centeredFlow` array and uses the standard title/CTA grammar, NOT the
      sheet-rise animation class used elsewhere in `Tithe Tabs.dc.html`'s
      `settleSheetOpen`/`termsSheetOpen`) — the comp draws it as a FULL SCREEN,
      not a bottom sheet. Per spec §5's instruction ("whichever the comp draws
      wins"), this task converts the existing `.sheet` presentation to a
      full-screen cover, keeping `FulfillSheet`'s existing wiring (CTA verbs
      already exact per recon) untouched — this is a presentation-container
      change only, verified against the comp's own markup before touching
      anything, not assumed from the node's name.
- [ ] **Step 2:** Comp copy: eyebrow "Outstanding", headline "$\(stake)",
      sub (linked: "Put $\(stake) from \(sourceAccount) into your savings.";
      unlinked: "Link the account you put it into, so Tithe can see it
      arrive."), footnote "Tithe checks once each time you open it. It cannot
      move the money for you.", CTA "I've made the transfer" (claim
      transition), secondary "Confirm on my word" (attestation path — reuses
      `ObligationPolicy.attest`, untouched).
- [ ] **Step 3: Screen Interrogation.** Denied/offline attestation path: `canAttest`
      gates on `WitnessCapability`, unchanged — verify the presentation swap
      does not disturb the capability check's call order.
- [ ] **Step 4: Commit** — `feat(obligation): fulfill full-screen presentation (comp grammar)`.

---

### Task 10: Ledger — vocabulary, `achStatusColor` neutralization, counsel notice (R-V2-2)

The Critical WIRING-FLAG closure for `achStatusColor` (recon: still green/red vs
the Aug-30 `OutcomeTone` neutralization already shipped elsewhere in the same file)
plus the row-word rebuild.

**Files:**
- Modify: `Tithe/Screens/LedgerView.swift:407-438` (`outcomeLabel`/`outcomeTone`
  static functions) — word rebuild.
- Modify: `Tithe/Screens/LedgerView.swift:878-889` (`achStatusColor`) — routed
  through `OutcomeTone` instead of its own green/red switch.
- Modify: `Tithe/Utilities/CopyBank.swift` — new `CopyBank.Ledger` vocabulary
  constants (`pendingLabel`, `verifiedLabel`, `unresolvedLabel`, `settledLabel`,
  `onYourWordLabel`) + `freshnessNote(hoursOpen:)`/`freshnessNote(date:)`.
- New: a one-line counsel-notice draft, delivered to `tithe-legal-compliance` in
  THIS task (per the spec's explicit co-location instruction) — see Step 3.
- Test: `TitheTests/LedgerCopyTests.swift` (extend/new) — vocabulary pins,
  `achStatusColor` neutralization pin.

**The vocabulary mapping (grounded in the ALREADY-BUILT `ObligationState`
lifecycle — `Tithe/Services/ObligationPolicy.swift:7-22` — no new state machine
needed, only new LABELS over the existing states):**

| `ObligationState` (existing) | Old label | New label (comp-derived) |
|---|---|---|
| `.pendingWitness` | (via `outcome.ledgerLabel` "In progress") | **Pending** |
| `.verified` | "Completed"/"settled" | **Verified** (R-V2-2) |
| `.attested` | (no distinct label — attestedCaption is a SECOND line only) | **On your word** |
| `.lapsed` | "Outstanding" (undifferentiated from `.outstanding`) | **Unresolved** (K.12 — loose-pinned working candidate; "Lapsed" stays internal-only) |
| `.outstanding` | "Outstanding" | **Outstanding** (unchanged — the comp's 5-row example does not enumerate this state; no comp evidence to change it, so it is NOT touched by this task) |
| fitness `.completed` (goal delivered) | "Completed" | **Settled** (comp: "1,500 steps" / "Settled" — a real vocabulary delta from the existing R2 collapse, which currently reserves "Carried" for outstanding fitness rows and "Completed" for delivered ones; this task changes ONLY the delivered-fitness word, R2's outstanding-fitness "Carried" collapse is untouched) |
| money `.completed` unsettled-fresh | "Completed" | **Verified**-equivalent — actually collapses into `.verified` once `settledAt` is set; a `.completed` outcome without `settledAt` is not reachable per the existing `isSettled` gate (verify this claim against `ConsequenceService`'s write paths at task time before relying on it) |

```swift
// LedgerView.swift — replaces outcomeLabel (407-414)
static func outcomeLabel(method: TitheMethod, outcome: ConsequenceOutcome, isSettled: Bool) -> String {
    // Fitness keeps its own vocabulary — R2's collapse is UNTOUCHED except the
    // one word this task's comp evidence supports changing.
    if method == .wellbeing {
        if isSettled { return CopyBank.Ledger.settledLabel }        // "Settled"
        switch outcome {
        case .completed:                return CopyBank.Ledger.settledLabel  // delivered — comp evidence
        case .owed, .pending, .expired: return "Carried"                     // R2, untouched
        }
    }
    // Money rows now speak the witness lifecycle directly, not the raw
    // ConsequenceOutcome — `ObligationState` already carries exactly the
    // distinctions the comp's vocabulary needs.
    // (Record's witness state is looked up by the caller, LedgerRowView,
    // which already computes `witnessState` at line 450 — this function
    // widens its signature to take it, replacing the outcome/isSettled pair.)
    return "" // placeholder signature note — see Step 1 below for the real widened signature
}
```
```swift
// The real widened signature (LedgerRowView already has `witnessState` —
// this task threads it into the label function instead of computing a
// second, narrower mapping from raw outcome/isSettled):
static func outcomeLabel(method: TitheMethod, outcome: ConsequenceOutcome, isSettled: Bool, obligationState: ObligationState) -> String {
    if method == .wellbeing {
        return isSettled || outcome == .completed ? CopyBank.Ledger.settledLabel : "Carried"
    }
    switch obligationState {
    case .pendingWitness:    return CopyBank.Ledger.pendingLabel     // "Pending"
    case .verified:          return CopyBank.Ledger.verifiedLabel    // "Verified" — R-V2-2
    case .attested:          return CopyBank.Ledger.onYourWordLabel  // "On your word"
    case .lapsed:            return CopyBank.Ledger.unresolvedLabel  // "Unresolved" — K.12
    case .outstanding:       return outcome.ledgerLabel              // "Outstanding" — unchanged
    case .notAnObligation:   return outcome.ledgerLabel              // "Expired" etc — unchanged
    }
}
```
```swift
// achStatusColor (878-889) — replaces the private String extension's own
// green/red switch with a route through the SAME OutcomeTone the rest of the
// file already uses (Aug-30 neutralization). The transfer-status string maps
// onto the closest OutcomeTone role rather than owning a second color table.
private extension String {
    var achStatusColor: Color {
        switch self.lowercased() {
        case "completed", "processed": return LedgerView.OutcomeTone.settled.color
        case "failed", "cancelled":    return LedgerView.OutcomeTone.owed.color   // neutral, per Aug-30 lock — NOT .destructive
        default:                       return LedgerView.OutcomeTone.pending.color
        }
    }
}
```
**Freshness notes** ("Opened 2 hours ago" / "Aug 18"): `CopyBank.Ledger.freshnessNote`
computes from `record.claimedAt` (hours-ago phrasing while `< 24h old`, else a
date) — a pure function, table-tested at the boundary.

- [ ] **Step 1: Failing tests.** Vocabulary pins for all five words against the
      `ObligationState` table above (table-tested, one row per state — the
      exact house pattern `HomeStateResolverTests` already uses). `achStatusColor`
      pin: "failed" maps to `.owed.color`, NOT `TitheColors.destructive` (this
      is the literal WIRING-FLAG assertion — a mutant reverting to
      `TitheColors.destructive` must die here). Freshness-note boundary test at
      the 24-hour mark. RED.
- [ ] **Step 2: Implement** the three snippets. GREEN.
- [ ] **Step 3: The counsel notice (R-V2-2, binding co-location requirement).**
      Draft, in this task, a one-line notice for `tithe-legal-compliance`
      review, following the Section H witness-language posture ("Tithe
      *witnessed* a transfer; it did not make one"): *"The Ledger's settled-row
      status changes from 'Completed'/'settled' to 'Verified' — confirm this
      does not overstate Tithe's role in a money movement it only witnesses,
      not executes."* This is a DRAFT for review, not a shipped claim — the
      "Verified" string change in Step 1/2 is a code change gated on this
      review clearing, per the register's copy-hold discipline (schema
      migrations / money-path / deploys / copy holds hard-stop even under
      blanket grants). **Deliver this notice to tithe-legal-compliance as part
      of this task's own execution** (the spec's explicit instruction — "in
      the same task"); do not defer it to the gate.
- [ ] **Step 4: Mutation-verify.** Mutant: `.lapsed` case falls through to
      `outcome.ledgerLabel` → the Unresolved pin dies. Mutant: `achStatusColor`
      reverted to `TitheColors.destructive` for "failed" → the Aug-30
      neutralization pin dies (this is the recon's Critical flag, closed).
- [ ] **Step 5: Commit** — `feat(ledger): comp vocabulary (Pending/Verified/Unresolved/Settled/On-your-word) + achStatusColor neutralization + R-V2-2 counsel notice`.

---

### Task 11: Home — remaining S/M-tier chrome parity

> **Dated scope addition 2 (controller, 2026-09-01, from Task 8's review):** the automatic
> lapsedCoverBinding (HomeView.swift:386-391) and the sibling activeCoverBinding can race when a
> .pending record ages into .lapsed while a stale session keeps phase.isActive true (pre-existing
> multi-auto-cover pattern; SwiftUI resolves as a presentation race, no crash). Fix here with a
> deterministic precedence rule between the automatic covers, pinned.

> **Dated scope addition (controller, 2026-09-01, from Task 7's review):** the Home standing
> card's "N days remaining" text never reads "Closed" for a closed window (pre-existing
> arithmetic gap, now member-visible because Task 7's tap routing correctly detects the closed
> window while the card text disagrees). Fix the card's closed-window arithmetic here, pinned.

Covers the 9 states not already touched by Tasks 1/7/8: homeIdle (verify-only,
R5's `primaryCTA` already reads "Take Your Tithe" — `CopyBank.Home.primaryCTA`,
confirmed byte-identical to the comp), homeEmpty, homeReclaimed, obPending,
obVerified, homeUnreadable (S-tier); homeActive (chrome only — the habits chip
SHELL stays a shell, contents remain HABITS-owned), obOutstanding, homeFailure,
homeSoon (M-tier).

**Files:**
- Modify: `Tithe/Screens/Home/HomeComponents.swift` (per-state hero bodies).
- Modify: `Tithe/Screens/Home/HomeView.swift` (state→layout wiring, `heroKind(for:)`
  at line 237-250 — verify-only unless a state's mapping is wrong).
- Test: `TitheTests/HomeCopyTests.swift` (extend).

- [ ] **Step 1: Per-state chrome diff against `Tithe Tabs.dc.html`'s markup**
      (lines 44-263 of that file — the `isHome` block): homeEmpty's exact
      headline "Start with what your attention is worth." + "Your first
      session starts the count." sub-line; homeReclaimed's "{{ recValue }}
      reclaimed" + `recLine` + "Protect more time" secondary; obPending's
      eyebrow "Transfer pending" + "We'll mark this settled once it's
      verified." + "View details"; obVerified's "{{ termsStake }} reached
      Future" + "Settled" recede treatment; homeUnreadable's "We can't read
      your Tithe history right now." + "Try again"; homeFailure's "Nothing is
      shielded" eyebrow + "Screen Time access is off." + "Restore access";
      homeSoon's `{{ nextName }}` + `{{ soonTime }}` + "until it begins" +
      apps/stake tiles + "Start now"; obOutstanding — this IS Task 8's
      `.outstandingAction` hero (the non-lapsed variant — "ended early" state
      per `hsEnded` markup, "Complete the transfer you set." + "Complete
      transfer").
- [ ] **Step 2: `homeSoon`'s live-data wiring** (recon flag: nextName/soonTime
      not-yet-checked) — trace `scheduleService.minutesToImminentSession` and
      the upcoming-session name source at task time; if either reads a mock or
      a stale value, that is a WIRING-FLAG fixed in this task (small) or
      flagged explicitly (structural).
- [ ] **Step 3: `homeFailure`'s bucket-copy reuse** (recon flag: unchecked vs
      comp's exact pair) — diff `CopyBank.ScreenTimeFailure`'s existing
      buckets against the comp's two-line pair; adopt verbatim if they match,
      correct if not.
- [ ] **Step 4: Screen Interrogation, per state** — empty/denied/offline/interrupt
      enumerated for each of the 9, WIRING-FLAGs filed per the operating model.
- [ ] **Step 5: Commit** — `feat(home): remaining state chrome parity (S/M-tier)`.

---

### Task 12: Schedule — week view rebuild + schedPerm full-screen takeover (J.3)

**Files:**
- Modify: `Tithe/Screens/Schedules/ScheduleMonthView.swift` — MONTH → the comp's
  WEEK view with hourly grid; the persistent `calendarPermissionBanner`
  (lines ~436-501, the "reviewer ruling" the recon flags) is RETIRED per J.3 —
  replaced with a full-screen takeover matching `calBlocked`'s markup.
- Modify: `Tithe/Screens/Schedules/ScheduleListView.swift` (verify whether the
  week grid or the list view is the actual rendering surface at task time — the
  file split suggests `ScheduleMonthView` may be a thin wrapper; trace before
  editing).
- Test: `TitheTests/ScheduleStateCopyTests.swift` (new, matching the
  design-implementation plan's Task C precedent).

- [ ] **Step 1:** Comp markup (`Tithe Tabs.dc.html:336-430`): day-strip
      (letter+number pills), hourly grid (6a/10a/2p/6p/10p marks, per-day event
      blocks), agenda list below ("{{ agendaLabel }}" + "{{ agendaCount }}
      shielded"), Rules row ("{{ ruleLine }}" — reuse `CalendarService`'s real
      shielded-events source, never invented). `calBlocked` full-screen: "Calendar
      access is off." + "Tithe needs calendar access to shield your events." +
      "Allow access" (routes to `CalendarService.requestCalendarAccess()`).
      `calUnreadable`: "We can't read your calendar right now." + "Your events
      aren't shown. Nothing is changed." + "Try again".
- [ ] **Step 2: State-selection purity** (design-implementation Task C
      precedent) — a pure function mapping `ScheduleService` state to
      normal/empty/permission-needed/unreadable, table-tested, mutation-verified
      (empty↔unreadable swap must die — the exact confusion the precedent's
      review flagged as prior audit history).
- [ ] **Step 3: `CalendarService` real wiring** — `requestCalendarAccess()`
      (line 149), `hasGoogleSource()`/`enableCalendarSync()` (lines 131-192) are
      the real read/permission paths; this task's rebuild reads them, does not
      add a parallel permission model.
- [ ] **Step 4: Screen Interrogation.** Denied mid-session (permission revoked
      while a schedule is open): `calendarPermissionMissing`'s existing
      `.onAppear`/`.onChange(of: scenePhase)` refresh (lines 106-108) is
      untouched — verify the full-screen swap still refreshes on foreground.
- [ ] **Step 5: Commit** — `feat(schedule): week-view rebuild + schedPerm full-screen takeover (J.3)`.

---

### Task 13: Clarity — v1 analytics foundation + reserved seams (K.1)

**Files:**
- New: `Tithe/Screens/Clarity/ClarityHomeView.swift` (extracted from
  `AuditHistoryView.swift:168-` per the design-implementation plan's own
  file-structure recommendation, adopted here since it was flagged but not
  forced there).
- New: `Tithe/Models/ClarityRecord.swift` (the reserved-seam types — see below).
- Modify: `Tithe/Screens/AuditHistoryView.swift` — the 54-line static-card body
  (line 201's "Patterns surface after a week…" always-renders bug) is REPLACED
  by real session-history computation; the extraction leaves a thin
  `AuditHistoryView` wrapper if other call sites depend on that type name (grep
  before deleting).
- Test: `TitheTests/ClarityHomeViewTests.swift` (new).

**The reserved seams (K.1, documented as reserved, not YAGNI'd away):**
```swift
// Tithe/Models/ClarityRecord.swift
// Named, real protocol/type stubs for the future planning loop (K.1's full
// arc: patterns → goals → change decisions → action plans → future Tithes).
// v1 implements ONLY the metrics/chart/splits/history layer below these
// protocols; nothing here is wired to UI yet — these are ARCHITECTURE seams,
// not features. A future Clarity plan implements against them without
// touching this slice's screen/data-model/routing decisions again.

/// A surfaced pattern in the member's session history — the v1 FOUNDATION
/// (recBars/splits/insights in the comp) already computes candidate patterns;
/// this protocol is the seam a future task hangs "connect to a life goal" on.
protocol PatternObservation {
    var id: UUID { get }
    var headline: String { get }      // e.g. "Your attention is clearest before noon."
    var evidenceLine: String { get }  // e.g. "18h 34m reclaimed before noon this month."
}

/// Reserved — a future "what matters to you" linkage between a
/// PatternObservation and a member-authored goal. NOT implemented in this
/// slice (no UI reads or writes this type yet); its presence documents where
/// the loop's second stage attaches.
protocol GoalLinkage {
    var observationID: UUID { get }
    var goalStatement: String { get }
}

/// Reserved — the "change decision" stage. Same non-implementation status.
protocol ChangeDecision {
    var linkageID: UUID { get }
    var decision: String { get }
    var decidedAt: Date { get }
}

/// Reserved — the "action plan feeding future Tithes" stage. Same status.
protocol ActionPlan {
    var decisionID: UUID { get }
    var planText: String { get }
}
```
- [ ] **Step 1:** Real hero computation — `heroValue`/`heroCaption` from actual
      session history (comp: "126h reclaimed since you started" all-time,
      "42h 18m reclaimed in August" monthly scope toggle), NOT the static
      54-line body. **Blocker to verify first** (per the design-implementation
      plan's own Task D note, still live): trace whether the Home
      hero and the Clarity hero read the SAME underlying store; if a "store
      unification" task is unmerged, compute from the SAME source Home uses
      and note the pending unification rather than inventing a third lifetime
      figure.
- [ ] **Step 2:** Splits (Future/Fitness/Philanthropy bars), record/days view
      toggle, the "Where it went" section, "The Audit" summary card (real
      `AuditResult` data, not the comp's static mock rows), History list (real
      session records, `s.open` → the existing session-detail sheet pattern).
      Honest empty state gated on ACTUAL data volume (comp: "Your first session
      starts the record." — never the always-on placeholder this task removes).
- [ ] **Step 3:** The habits-card SHELL — per the hard border, this task
      renders ONLY the shell (the card frame, the "Worthy Habits" label
      position) with its CONTENTS supplied by whatever HABITS lands in the
      same slot; do not author habit-marking logic, quiz routing, or
      `habitsUnset`/`habitsSet` copy here — that is `hab*`-owned. If HABITS
      has not landed by this task's execution, render the shell with an
      honest "not yet available" placeholder, never a fabricated habit list.
- [ ] **Step 4: Screen Interrogation.** Empty/unreadable per §19 pattern
      (matching Schedule's Task 12 register). Loading skeleton (comp's
      `clarityLoading` wave/pulse animation) — reduced-motion respects
      `@Environment(\.accessibilityReduceMotion)`.
- [ ] **Step 5: Commit** — `feat(clarity): v1 analytics foundation + reserved planning-loop seams (K.1)`.

---

### Task 14: Settings — profile rebuild (card-canvas)

**Files:**
- Modify: `Tithe/Screens/SettingsView.swift` — the profile header + top-level
  layout rebuilt to the comp's minimal card-canvas format (recon: comp is
  minimal vs shipped's 12-section grouped table — a format ruling as much as a
  build; the HARD BORDER means `habitsSection`/lines 960-964 are NOT touched by
  this task's restructuring — verify the section survives the layout change
  with its exact call site intact, do not reflow it into a new group).
- Test: `TitheTests/SettingsProfileCopyTests.swift` (new).

- [ ] **Step 1:** Comp markup (`Tithe Tabs.dc.html:707-778`): avatar +
      `profileName`/`profileMeta` ("Redirecting since {month year}" — real
      account-creation date, verify the source per the design-implementation
      plan's own Task F note), "Your Future" card (`futureLine` — the member's
      own onboarding-intent words; if never persisted, the card is ABSENT, not
      faked), Connected list (Screen Time/Calendar/Health rows), the
      conditional Fitness-balance "Settle" row (Task 4's `DebtSettleView`
      entry point), Settings rows (5 entries — "Redirect destinations" /
      "Defaults" / "Shield rules" / **"Worthy habits" is the border — this row
      routes to the EXISTING `habitsSection`'s "Manage habits" navigation,
      unmodified** / "Notifications"), Your Data section (4 read-only rows +
      "Export or delete your record" → Task 18's setData), Sign out.
- [ ] **Step 2:** Preserve every existing navigation destination
      (`ScheduleListView`, `LedgerView`, `PresetsManagementView`,
      `SessionHistoryView`, `PrivacyPolicyView`, `TermsOfServiceView`,
      `HabitsView`) — this is a layout/format change, not a routing change.
- [ ] **Step 3: Screen Interrogation.** Confirm every `NavigationLink` found in
      the pre-change file (grep the full list before starting) still has a
      home in the new layout — a missing destination is a Critical WIRING-FLAG.
- [ ] **Step 4: Commit** — `feat(settings): profile card-canvas rebuild`.

---

### Task 15: Settings — setLinked screen shell

**Files:**
- New: `Tithe/Views/LinkedAccountsView.swift`.
- Modify: `Tithe/Screens/SettingsView.swift` — the inline `accountRow`
  (line 801) / "Remove linked accounts" (line 701-718) logic moves behind a
  NavigationLink to the new screen; the underlying `BankConnectionService`
  calls are UNCHANGED, only their presentation container changes.

- [ ] **Step 1:** Comp rows: "Chase Checking" / "Source" / "Ending 4289";
      "Chase Savings" / "Destination" / "Ending 7714"; footnote "Unlinking
      removes the account Tithe watches. Open Tithes stay open."; CTA "Relink",
      secondary "Unlink both" (reuses the existing revoke-authorization dialog
      at lines 709-718, untouched).
- [ ] **Step 2: Screen Interrogation.** Re-link flow (existing Plaid
      re-authorization, `accountRow`'s "Change" action) — confirm it still
      fires correctly from the new screen's navigation depth.
- [ ] **Step 3: Commit** — `feat(settings): Linked Accounts screen shell`.

---

### Task 16: Settings — setPresets "New preset" entry (Minor flag closed)

**Files:**
- Modify: `Tithe/Screens/Schedules/PresetsManagementView.swift` (or wherever
  it lives — confirmed to exist per recon; grep exact path at task time).

- [ ] **Step 1:** Comp CTA "New preset" — currently missing (recon: creation
      only via the session-complete sheet). Add the entry point, routing to the
      EXISTING preset-creation flow (do not build a second creation mechanism).
- [ ] **Step 2: Commit** — `feat(settings): setPresets "New preset" entry point`.

---

### Task 17: Settings — setHistory reconcile

**Files:**
- Modify: `Tithe/Screens/Schedules/SessionHistoryView.swift` (confirmed to
  exist, PresetsManagementView's neighbor per recon).

- [ ] **Step 1:** Recon: shipped is arguably richer than the comp (its own
      unreadable state, which the comp's `setHistory` node does not show).
      RECONCILE, don't strip: adopt the comp's chrome (row format: name / "N
      reclaimed" / date+note) while KEEPING the shipped unreadable-state
      handling (a real capability the comp simply didn't need to depict).
- [ ] **Step 2: Commit** — `feat(settings): setHistory chrome reconcile (unreadable state kept)`.

---

### Task 18: Settings — setData (NOT-BUILT → build, J.4)

**Files:**
- New: `Tithe/Screens/Settings/YourDataView.swift`.
- Modify: `Tithe/Screens/SettingsView.swift` — "Export or delete your record"
  row (line 771-774) routes here.
- Test: `TitheTests/YourDataCopyTests.swift` (new) — the banned-vocabulary sweep
  (no "window") and the K.4 inclusion/exclusion enumeration pin.

**J.4 + K.3 + K.4, precisely:**
- [ ] **Step 1:** Comp rows verbatim: "App usage and shield activity" / "On
      device" / "Never leaves your iPhone"; "Reclaimed time and history" /
      "Synced" / "So your record survives a new phone"; "Bank connection" /
      "Read only" / "Balances and transfers in, nothing out"; "Health
      activity" / "On device" / "Steps and workouts, read when a Tithe is
      carried".
- [ ] **Step 2: The export row — NOT titled "Export everything" (K.4,
      binding).** New label + copy states exactly what happens: a request,
      fulfilled by a person, **within the stated timeframe** (banned word
      "window" never appears — K.3). The screen enumerates INCLUSIONS and
      EXCLUSIONS explicitly: custom habit text is EXCLUDED from this v1
      support-fulfilled request (the Habits spec's author-only guarantee
      forbids any non-author eyes, support included — a real cross-lane
      constraint this task respects without touching HABITS' files). State,
      in a code comment at the exact site, that the FUTURE post-submission
      automated JSON export is author-direct and MAY include custom habit
      text (author-only is satisfied by "no human reads it") — that
      distinction lives in the spec/comment, never on the v1 screen itself.
      CTA routes to a `mailto:` support request (or the app's existing support
      contact mechanism — grep for one before inventing a new mail composer).
- [ ] **Step 3: Delete-account entry point** from this screen too (comp:
      secondary "Delete account" → Task 19's `setDelete`).
- [ ] **Step 4: Mutation-verify.** Mutant: relabel the CTA back to "Export
      everything" → the K.4 title pin dies. Mutant: introduce "window" anywhere
      in this screen's copy → the banned-vocabulary source-scan (already global
      per house standard) dies.
- [ ] **Step 5: Commit** — `feat(settings): Your Data screen (J.4 honest support-mail export)`.

---

### Task 19: Settings — setDelete dedicated statement screen

**Files:**
- New: `Tithe/Views/DeleteAccountView.swift`.
- Modify: `Tithe/Screens/SettingsView.swift` — replaces the `confirmationDialog`
  at lines 427-447 with a NavigationLink/full-screen push to the new view; the
  underlying `authService.deleteAccount()` call (line 436) is REUSED verbatim,
  never duplicated.
- Modify (per Task 2's cascade requirement): `Tithe/Services/AuthService.swift`
  — the shared-moments cascade delete lands here, in coordination with Task 2
  (sequence-check: if Task 2 has already landed the cascade, this task only
  wires the new screen to the existing call; if not, this task and Task 2's
  cascade step are the SAME edit and should not be duplicated — check `git log`
  on this file before writing the cascade a second time).

- [ ] **Step 1:** Comp verbatim: headline "Delete your account.", sub "Your
      record, your schedule and your linked accounts are removed. Open Tithes
      are not cancelled by deleting.", footnote "This cannot be undone.", CTA
      "Delete everything" (destructive, `TitheColors.destructive`/`#D32929`
      background per comp), secondary "Keep my account".
- [ ] **Step 2:** The "Open Tithes are not cancelled by deleting" line is a
      REAL behavioral claim — verify it against `authService.deleteAccount()`'s
      actual body at task time (does it leave outstanding `ConsequenceRecord`s
      alone, or does the delete cascade touch them?). If the code contradicts
      the comp's claim, the code wins (CLAUDE.md sourcing rule) and the copy is
      corrected before shipping, flagged in the commit message.
- [ ] **Step 3: Screen Interrogation.** Interrupt mid-delete (existing
      `isDeletingAccount` loading state, lines 409-415) — confirm the new
      screen preserves this guard against a double-tap double-delete.
- [ ] **Step 4: Commit** — `feat(settings): setDelete dedicated statement screen`.

---

### Task 20: Gate

- [ ] Full suite (pinned xcresult), floors re-read + bumped in a `chore(gate)`
      commit (never bundled with a feat commit, per Global Constraints), ship-check PASS.
- [ ] Screenshot walk: every rebuilt screen (all 32 nodes minus J.1's still-gated
      "Give instead" real routing, which stays on its interim notice), standard
      + AX5, `showThirds`; per-screen WIRING-FLAG roll-up from every
      Interrogation seat across Tasks 1-19; `.planning/DESIGN-COVERAGE-MATRIX-2026-08-31.md`
      updated (32 TABS-SURFACES nodes → DESIGN-BUILT, minus the explicit J.1
      carve-out noted as pending founder approval).
- [ ] Deliver the R-V2-2 counsel notice's review OUTCOME (Task 10, Step 3) —
      confirm tithe-legal-compliance cleared "Verified" before the gate closes;
      if not cleared, the Ledger ships with the PRIOR word until it is, and
      that carve-out is stated in the gate report, not silently shipped anyway.
- [ ] Confirm the hard border held: `git diff` against HABITS-owned files
      (`SettingsView.swift`'s habitsSection lines, Clarity's habits content,
      Quiz screens, every `hab*.swift`) shows ZERO changes from this branch.
- [ ] **STOP — founder gate before merge.** J.1's approved diff (if granted
      during this slice's review) is either dispatched as a follow-on task
      AFTER this gate, or explicitly deferred to a later slice — never folded
      into this gate silently.

## Failure modes

| Codepath | Failure | Guard |
|---|---|---|
| Day-10 engine | `expireStaleFitnessDebtIfNeeded` still deletes at day 2 | SessionServiceTests survival assertion + mutant |
| Day-10 engine | Alert threshold hardcoded to wrong value | `FitnessDebtDayTenTests` boundary rows |
| obDebtSettle | "Give instead" silently no-ops or fakes success | interim-notice test asserts real copy, no state mutation |
| J.1 diff | Implementer dispatches without founder approval | plan marks Task 5 PROPOSAL-only; no commit step exists in that task |
| conseqConfirm | Home does not actually land on transferPending | resolver-backed integration test (Task 7 Step 1) |
| Ledger vocabulary | `.lapsed` silently falls back to old label | table-tested per `ObligationState`, mutant on the fallthrough |
| achStatusColor | Reverts to green/red | mutation pin on "failed" → `.owed.color` |
| Community rules | Client can write outside the four public fields | `hasOnly([...])` rule + SharedMomentTests enumeration guard |
| Community cascade | Deleted account leaves orphaned shared moments | AuthService cascade step, sequenced with Task 19 |
| Settings hard border | habitsSection reflowed/edited during profile rebuild | Task 20 gate's explicit `git diff` check |
| Clarity | Reserved seams accidentally wired to fake UI | Task 13 Step 3 explicit "not implemented" status per protocol |
| setData | "window" reintroduced, or CTA relabeled "Export everything" | global banned-vocab scan + K.4 title mutant |

## Parallelization

Sequential within this lane except: Task 2 (Community backend) can start
concurrently with Task 1 (Home/fitness-debt engine) — they touch disjoint files.
Tasks 3 (Community frontend) depends on Task 2. Tasks 4-10 (Obligation group +
fitnessExit) depend on Task 1 and should sequence together since they share the
`FitnessDebt`/`ObligationSurface` surface. Tasks 11-13 (remaining Home chrome,
Schedule, Clarity) are independent of the Obligation cluster and of each other.
Tasks 14-19 (Settings) depend on Task 4 (DebtSettleView, for the profile's Settle
row) and Task 18/19's shared AuthService cascade coordination with Task 2 — flag
at execution time if Task 2 has already landed the cascade before Task 19 starts.
Lane HABITS runs in its own worktree per the founder's parallel ruling; this lane
owns everything this document names and nothing under the §9 hard border.

## Self-review (done at write time)

- **Spec coverage:** §3 (Home 11 states) → Tasks 1, 11. §4 (session-loop
  remainder) → Tasks 6, 7. §5 (Obligation) → Tasks 4, 5, 8, 9, 10. §6 (other
  tabs incl. J.2/J.3/K.8/K.9) → Tasks 2, 3, 12, 13. §6 (Settings) → Tasks
  14-19. §7 (imagery) → Task 7's `bedroomTithe` slot (only new mount this
  slice needs; Home's per-state backdrops are chrome-only per Task 11, no new
  slots). §8 (testing standard) → Global Constraints + every task's TDD/mutant
  steps. §9 (hard border) → Global Constraints + Task 13 Step 3 + Task 14
  Step 1 + Task 20's explicit gate check. §10 (refusals) → Global Constraints
  (untouchables, money-path gate, embargo) + Task 5's proposal-only posture.
  J.1 → Tasks 4, 5, 6. J.2 → Tasks 2, 3. J.3 → Task 12. J.4 → Task 18. K.1 →
  Task 13. K.3/K.4 → Task 18. K.8/K.9 → Task 2. K.10 → Global Constraints.
  K.12 → Task 10. I.2/R-V2-2 → Task 10 Step 3.
- **Placeholder scan:** every task names real files (verified present by
  direct read or grep during this plan's recon — HomeStateResolver.swift,
  HomeView.swift, HomeComponents.swift, FitnessDebt.swift, FitnessExitDecisionView.swift,
  FitnessConsequenceService.swift, SessionService.swift, ObligationSurface.swift,
  ObligationPolicy.swift, ConsequenceRecord.swift, LedgerView.swift,
  ConsequenceConfirmationView.swift, ScheduleMonthView.swift, ScheduleListView.swift,
  AuditHistoryView.swift, CommunityFeedView.swift, SettingsView.swift,
  CopyBank.swift, CalendarService.swift, backend/firestore.rules) and real
  symbols with cited line ranges. Two GENUINE open questions are flagged
  rather than invented past: (a) Task 5's dollar-conversion rate for
  "Give instead" — explicitly deferred to founder approval, not guessed; (b)
  Task 7's transferPending self-heal — the plan requires TRACING the real
  claim-transition call site before assuming it exists, with both outcomes
  (already wired / needs wiring) written out as real steps rather than
  asserting one. Task 6's card-mapping (earnBack ↔ "Keep reclaiming") is
  labeled a plan-time judgment call, not a founder ruling, and flagged for
  gate-walk confirmation.
- **Type consistency:** `FitnessStandingKind`/`HomeStanding`/`ObligationState`/
  `ObligationSurface` used identically across Tasks 1, 4, 10, 11 — no task
  redefines a type another task already introduced. `SharedMoment`'s four
  public fields (Task 2) are the SAME four the Firestore rules diff enumerates
  and the SAME four Task 3's feed cards render — no drift between the model,
  the rules, and the UI.

## Recon findings surfaced for the founder (not spec conflicts requiring a
## ruling before dispatch, but load-bearing corrections to prior documents)

1. **The recon doc's fitnessExit claim is stale.** `.planning/TABS-SURFACES-RECON-2026-08-31.md:17`
   says shipped fitnessExit is "a 3-option list incl. charity." The running
   code (`FitnessExitDecisionView.swift:349-372`) renders only 2 cards
   (`.earnBack`/`.carryForward`); `.charity` is a dead enum case, and the
   file's own doc comment (line 14) states charity was removed from this
   screen by a founder ruling on 2026-08-03 (build-23), predating this
   slice's recon by weeks. J.1's "relocate charity to obDebtSettle" therefore
   adds a NEW capability rather than moving an existing one — verified in
   Task 5's proposal.
2. **`HomeComponents.swift:670-672`'s doc comment ("Carried is a state, not a
   judgment... never an alert badge", ruling R2) is in tension with this
   slice's own spec** (`.alert` case required for obDayTen). Task 1 resolves
   this by keeping the new `.alert` case off the destructive-red register
   (uses `TitheColors.cream`, the exact token the comp itself uses) while
   still being visually distinct via fill-vs-outline — flagged explicitly for
   founder confirmation at the gate walk, not silently overridden.
3. **`SessionService.swift:1684-1693`'s `expireStaleFitnessDebtIfNeeded` is a
   deliberate 2026 audit-P1 fix whose premise (no resolution path existed)
   this plan's Task 1 invalidates by building the resolution path (Task 4).
   Removing the auto-delete is therefore a considered reversal, not a
   regression — stated plainly in Task 1 rather than discovered later as an
   unexplained behavior change.
