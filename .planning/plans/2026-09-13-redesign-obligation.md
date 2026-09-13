# Redesign Integration, Part 2, Plan 6: Obligation (four nodes)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

This plan opens with the Gap Audit required of every plan from 2026-09-09
(`.planning/plans/_GAP-AUDIT-TEMPLATE.md`). The audit covers the obligation flow end to end: a
money Tithe comes due at the money gate, Home carries it (outstanding, pending, settled, lapsed),
the member fulfils it (claim, or attest where the witness cannot look), the ledger records every
Tithe, and a carried Fitness debt reaches its Day-7 settle deck. Every gap maps to a task or to a
carried item with an owner. Obligation is not one of the integration design's two founder hard
stops (C5 names Home and Session loop), so this plan ends in a report with a short founder note,
not a packet; nothing merges past the Session-loop packet regardless.

Written 2026-09-13 after the live walks (`.planning/redesign/part2-live-walks-2026-09-13.md`) at
`eea4537`, suite 2181, ship check green, with the Session-loop packet open (L2, L3, L7, L9,
FD-34 to FD-38) and must-fix 17 (the L9 refresh race) owned by plan 5's fix wave, not here.

---

# Gap Audit: Obligation

**Role and goal.** Principal UX and Systems Architect inspecting the redesign's Obligation section
(prototype nodes `obLapsed`, `obDebtSettle`, `fulfill`, `ledger`; spec
`$DROP/_claude_code/screens/07-obligation.md`; `Flow - Obligation.dc.html`) against the shipped
obligation lifecycle, end to end: the record the money gate writes, Home's four obligation states
(plan 4), the member's claim and the witness, attestation where the witness cannot operate, the
lapse at seven days and the session gate it raises, the ledger, and the Fitness debt's Day-7
settle deck. Every "exists" or "missing" claim cites code or the prototype.

**The structural facts.** (1) The lifecycle is one pure policy over one store: `ObligationPolicy.
state(of:now:)` (`Tithe/Services/ObligationPolicy.swift:67-77`: outstanding → pendingWitness →
verified | lapsed; attested; notAnObligation), `ObligationSurface.resolve` (`Tithe/Services/
ObligationSurface.swift:17-49`: the single most urgent surface, lapsed and outstanding both rank
first), records in `ConsequenceStore` (`Tithe/Services/ConsequenceStore.swift:66-80`,
`loadAllWithStatus` for the unreadable fact). (2) The money path has exactly two member entry
points: `SettlementService.settle(record:userId:)` (`Tithe/Services/SettlementService.swift:133-
151`; the claim plus ONE billed witness check) and `attestWithLiveCapability(record:userId:)`
(`:259-270`; refused when the witness can operate, `ObligationPolicy.canAttest` `:92-97`).
Home's shipped hero calls the first (`Tithe/Screens/Home/HomeView.swift:1153-1170`) and the
second (`:1176`); the shipped ledger's `FulfillSheet` calls the first (`Tithe/Screens/LedgerView.
swift:756-790`). (3) The shipped surfaces are: Home's outstanding hero with the lapsed line as
its note (`HomeView.swift:854-868`, `obligationNote` `:1136-1150`, `CopyBank.Obligation.
lapsedLine` `Tithe/Utilities/CopyBank.swift:1869`, the same sentence the node's headline states);
`LedgerView` grouped by day newest-first (`:298-316`) with status words per row (`:407-421`,
`:443-540`) and a `fulfill` control on outstanding money rows (`:520-540`) opening `FulfillSheet`
(`:631-830`, amount, destination, one CTA, inline failure lines, the awaiting-witness latch); the
Day-7 alert card whose tap sets `isPresentingDebtSettle` and presents nothing (`HomeView.swift:
140-142, :261, :978`; walked, W5). There is no shipped `DebtSettleView` on this branch (recon
`integration-recon.md:177`: it existed only on `tabs-surfaces`). (4) The redesign side is four
router-only screens in one file (`Tithe/Screens/Redesign/ObligationScreens.swift`), every CTA a
closure defaulting to `{}`, banned from naming any service or money symbol
(`TitheTests/ObligationScreensPinTests.swift:92`), so every mapping lives in `Tithe/Screens/
Redesign/Integration/`, as in plans 1 to 5. (5) The prototype routes INTO these nodes from one
place only: the Day-7 card's `goDebtSettle` (`Tithe Prototype.dc.html:822`). `obLapsed` and
`fulfill` have no inbound route in the prototype (`Tithe Tabs.dc.html:1352` sets "transfer
pending" directly on "Complete transfer"; `viewDetails` is `() => {}` at `:1351`). Their
placement is therefore this plan's ruling, argued from the shipped app: `fulfill` is the
redesign of the shipped `FulfillSheet` (the section's own heading calls it "Fulfill sheet") and
`obLapsed` is the redesign of the lapsed line's surface.

**Sources.** Shipped: `ObligationPolicy.swift:42-97`, `ObligationSurface.swift`, `SettlementService.
swift:28-62` (`SettleResult`), `:133-151`, `:259-292`, `WitnessRule.swift:10-16` (`windowDays`),
`ConsequenceRecord.swift:153-200`, `ConsequenceStore.swift:46-80, 191`, `LedgerView.swift` as
cited, `HomeView.swift:140-142` (the dead presentation), `:236-262` (`redesignActions`:
`completeTransfer`, `pendingDone`, `settledDone`, `carriedAlertTap`), `:742-743` (the two
`LedgerView()` destinations; the other two `LedgerView()` sites are `Tithe/Screens/SettingsView.
swift:731` and `Tithe/Screens/Paywall/PaywallView.swift:90`, other sections' seams), `:569-585`
(`alertStanding`, `daysCarried`), `:1118-1134` (`obligationSurface`, `obligationCard`), `:1153-
1204` (`obligationPrimaryAction`, the attest call, `applyObligationResult`), `:1218-1226`
(`refresh` reads the store), `LinkedAccountStore.swift:40, :80` (`loadDestination`, `load`),
`LinkedAccount.swift:5-9, :41` (`institutionName`, `accountName`, `accountMask`, `displayName`),
`OnboardingStore.swift:223-226` (`loadTitheAmount`), `:364-366` (`loadDestinationName`),
`OnboardingState.swift:9-18` (`DestinationType.label`), `FitnessDebt.swift:31-127, :296-323`
(`remainingDeficit`, `startDate`, `alertThresholdDays` 7, `ceilingDays` 14), `FitnessExitDecisionView.
swift:601-745` (`FitnessDebtManager.loadStoredDebt`, `closeDebt(outcome:)`), `LedgerNarrative.swift:
1163-1185` (`formatDollars`, `movementPhrase`), `CopyBank.swift:498-502` (`carriedDaysLabel`),
`:1858-1880` (`Obligation` strings). Redesign: `ObligationScreens.swift:41-44` (`ObLapsedScreen`
closures), `:154-158` (`ObDebtSettleScreen(carryValue:giveValue:continueAction:backAction:)`),
`:187` (`TitheSwipeDeck(cards:)`), `:278-293` (`FulfillScreen(linkState:amount:transferAction:
attestAction:backAction:)`), `:387-404` (`Copy.rows(for:amount:)` with literal "Chase Checking"
/ "Chase Savings"), `:445-448` (`LedgerScreen(rows:doneAction:backAction:)`), `:518-544`
(`RedesignLedgerRow`, `fixture`); `SessionLoopContentBlocks.swift:167-181` (`TitheSwipeDeck.
onSettle`, plan 5); `SessionExitScreens.swift:271-276` (`FitnessExitScreen.Choice`, the
precedent); `SessionLoopControls.swift:96-99` (`TitheSessionChrome(showBack:backAction:)`);
`ObPendingScreen.swift:26-33, :92-93`; `HomeScreen.swift:217-218`; `HomeCommitFlowScreens.swift:
119`; `Integration/RedesignHomeFlow.swift:19-29` (`RedesignHomeActions`), `:32-53`
(`RedesignHomeVariants`), `:68-115` (the state switch); `Integration/RedesignHomeMapping.swift:
15-44, :116-137`; `Debug/HomeSeed.swift`, `Debug/SessionSeed.swift` (the seed precedents);
`OnboardingState.swift:360-400` (`TITHE_OBLIGATION_STATE` seeds outstanding | lapsed | pending |
verified | attested | charity | unlinked); `ObligationPolicy.swift:48-58` (`TITHE_WITNESS_LAUNCH_
EPOCH`); the walk report W2 to W5.

## 1 · Gap Audit Checklist

Severity: **blocks** (launch), **degrades**, **polish**. Owner: T0..T3 (this plan's tasks), FD
(founder decision, registered in Task 3), MF (`must-fix-before-c7.md`), D (designer draw), P5
(plan 5's fix wave).

| # | flow step | what exists (cite) | gap | severity | owner |
|---|---|---|---|---|---|
| G1 | The money gate writes the record | `ConsequenceService.triggerSavings` appends `.owed` (`:191-206`); Home resolves it (`HomeView.swift:1218-1226`, `ObligationSurface.resolve`) | the flagged Home refreshes before the append (walk W1) | blocks | P5 (must-fix 17), not this plan |
| G2 | Home `obOutstanding` → "Complete transfer" | plan 4 wires `completeTransfer` to the shipped `obligationPrimaryAction` (`:247-254`): unlinked → the shipped ledger; linked → `settle` at once, one billed check, then the card re-resolves | the design's `fulfill` node (figure, headline by link state, rows, footnote, claim, attest) has no route; the shipped direct call skips the screen the design draws for this moment | degrades | T2 (ruling O2) |
| G3 | `fulfill`, linked rows | `Copy.rows(for: .linked)` are literals "Chase Checking" / "Chase Savings" (`:400-402`); the shipped sheet names only the destination ("to savings", `:806-815`) | the From/Into values need the linked source and destination accounts (`LinkedAccountStore.load()` / `loadDestination()`, `LinkedAccount.displayName`) | degrades | T1 (parameter), T2 |
| G4 | `fulfill`, not linked | the node's sub says "Link the account you put it into." and draws no link control; the shipped Home labels the CTA "Link account" and routes to the ledger (`:1153-1158`, S5-8) | no link affordance on the node; the CTA claims regardless (which the shipped `FulfillSheet` also does, `:756`) | degrades | FD-39 (link control, a draw) |
| G5 | `fulfill`, "Confirm on my word" | `attestWithLiveCapability` refuses when the witness can operate (`SettlementService.swift:259-270`, `canAttest`); the shipped Home shows the attest affordance only after a check returned a non-available capability (`HomeView.swift:912`) | the node draws the secondary link always; a tap where the witness can look is `attestationRefused`, a caller bug by the enum's own doc (`:57-59`) | blocks (a dead or refused control on the money surface) | T1 (`attestVisible`), ruling O4 |
| G6 | `fulfill`, results | `SettleResult` has nine cases (`:40-60`); the shipped sheet renders `needsRelink` / generic failure inline and latches on `pendingWitness` (`:657-668, :756-790`); the shipped Home shows a notice line (`applyObligationResult` `:1182-1204`) | the node draws no failure, no working state, no latched state; the redesign Home draws no notice line (plan 4's content has no notice field) | degrades | T2 (ruling O5: pop, Home re-resolves), FD-40 (failure and notice draws) |
| G7 | `obLapsed`'s placement | `ObligationSurface.lapsed` (`:34-39`); shipped Home keeps the outstanding hero with `lapsedLine` as its note (`:858-863`, `:1138`); plan 4 maps `.lapsed` to `actionOutstanding` (`HomeStateResolver.swift:56`, `RedesignHomeMapping.state` `:22`), so under the flag a lapsed member sees `obOutstanding` and the lapsed fact is gone | the node's headline IS the lapsed line and its sub states the gate ("Reclaiming cannot start again"); nothing renders it | blocks (the seven-day fact and the gate's reason vanish under the flag) | T2 (ruling O3) |
| G8 | `obLapsed`'s controls | `transferAction`, `detailsAction`, `backAction` (`:42-44`); prototype: primary → `obPending`, secondary → `ledger` (`:1465-1470`), no `back` key (`:1461`); the screen draws `TitheSessionChrome(backAction:)` with `showBack` defaulting true (`SessionLoopControls.swift:97`) | on Home nothing is behind the node; a back chevron would be a dead control | degrades | T1 (`showsBack`), T2 checks `reference/obLapsed.png` for the chevron before ruling the fixture default |
| G9 | The session gate while lapsed | `canStartSession` refuses with `lastStartRefusal = .obligationOutstanding` (`SessionService.swift:249-266`); no view on this branch reads `lastStartRefusal` or `CopyBank.Obligation.refusalNotice` (grep, 2026-09-13) | a refused start is silent on the shipped Home too; under the flag `obLapsed` states the reason before the tap, which is the design's answer | polish | recorded (a shipped gap, owner Eng mainline) |
| G10 | `ledger`'s entry points | `HomeView.swift:742-743` (two destinations: from the receipt, from the line/pending Done/unlinked CTA), `SettingsView.swift:731`, `PaywallView.swift:90` | Home's two sites are this plan's; Settings' and the paywall's are other sections' seams and keep the shipped view until those plans | — | T2 (Home), recorded (Settings, Paywall) |
| G11 | `ledger` rows | `LedgerScreen(rows:)` over `RedesignLedgerRow(label:status:note:isPending:)` with five literal rows (`:533-544`); shipped rows carry method label, amount, outcome word, time, lifecycle caption (`:443-540`) | a mapping from `ConsequenceRecord` to label / status word / note is needed; the node's five words cover pending, verified, settled, on your word, lapsed and NOT outstanding (a money record inside its window and unclaimed), completed cause donations, fitness carried / completed, or expired | degrades | T1 (P-6, P-7, P-8) |
| G12 | `ledger` grouping and order | shipped groups by day newest-first with day headers (`:298-316`); the node is one flat list | flatten in the shipped order (newest first) | — | T1 |
| G13 | `ledger` per-row action | shipped outstanding money rows carry `fulfill` (`:520-540`); the node's rows are `TitheFactCell`s with no action (`:463-472`) | a second outstanding record (`othersCount > 0`, `ObligationSurface.swift:34-36`) has no reach to `fulfill` under the flag; Home carries only the oldest | degrades | FD-41 (row action, a draw) |
| G14 | `ledger` empty and unreadable | shipped `displayState` unreadable / empty / records (`:113-126`); the node draws no empty or unreadable state | empty: the node with zero rows (headline and Done; an empty module disappears); unreadable: the condition must be stated, never merged with empty (Do NOT #9) | degrades | T2 (ruling O6: unreadable keeps the shipped `LedgerView`), FD-42 |
| G15 | `ledger` "Done" and back | `doneAction`, `backAction` (`:447-448`); prototype Done → Home | pop | — | T2 |
| G16 | `obDebtSettle`'s entry | the Day-7 card tap sets `isPresentingDebtSettle` and nothing presents it (`:140-142`, walk W5) | the destination | blocks (a dead control on the shipped Home too) | T2 (ruling O7) |
| G17 | `obDebtSettle` values | `carryValue`, `giveValue` (`:155-156`); eyebrow literal "Carried 10 days" (`:219`); shipped card: `alertStanding(debt:).remainingText` = `movementPhrase(goalType, remainingDeficit)` and `carriedDaysLabel(daysCarried)` (`:569-585`); the give value is the member's set Tithe (FD-6, `loadTitheAmount`) | the eyebrow needs the real days (walk W4: the Home card shows "carried 10 days" for an 8-day debt, `HomeScreen.swift:661`); the alert fires at day 7 under FD-22 | degrades | T1 (P-5), T2 closes must-fix 20 |
| G18 | `obDebtSettle` "Continue" | `TitheSwipeDeck` keeps the settled index private and reports it through `onSettle` (plan 5); the screen ignores it (`:187`) | the parent cannot know which card Continue applies to; the same G14 shape plan 5 closed for `fitnessExit` | blocks (a silent no-op) | T1 (`Choice`) |
| G19 | `obDebtSettle` "Carry it forward" | "Stays open. No deadline changes."; the shipped debt stays stored until day 14 (`FitnessDebt.ceilingDays`, FD-22) | Continue on carry changes nothing and returns to Home | — | T2 |
| G20 | `obDebtSettle` "Give instead" | FD-6: the value is design-answered, the money-path ROUTING is founder-gated; the shipped app has no give-from-debt path on this branch (`chooseFitnessCharity` is the exit-time path, `SessionService.swift:898`); settling a debt is `FitnessDebtManager.closeDebt(outcome: .settled)` (`:725-740`) | the routing (open the donation flow, close the debt on completion) is consequence execution and is staged as a proposal, never wired here; on the lane Continue with the give card pops and does nothing, and the report says so | blocks (until FD-6) | T3 (proposal), FD-6 |
| G21 | In-shell nodes under the shipped tab bar | walk W2: `obPending`'s Done under the bar, the bar light; `ObPendingScreen.swift:92` `.ignoresSafeArea()` on the whole layout, `HomeScreen.swift:217`, `HomeCommitFlowScreens.swift:119` likewise; the fixture route hides the bar (`HomeView.swift:186`), the live route keeps it (H2) | `obLapsed` is an in-shell node with a bottom-anchored CTA block and inherits the defect; the fix precedes it | blocks | T0 (must-fix 18) |
| G22 | DEBUG seeding for captures | `TITHE_OBLIGATION_STATE` seeds one record per state (`OnboardingState.swift:370-400`); `TITHE_WITNESS_LAUNCH_EPOCH` moves the launch date (`ObligationPolicy.swift:52-56`); `-titheSeedHomeDebtDays` seeds a debt (`HomeSeed.swift:34-36`) | the ledger needs the five fixture records (dated Aug 2 to Aug 18, before the real launch date, so the epoch override is required), `fulfill` needs a seeded linked pair, `obDebtSettle` needs auto-presentation | — | T2 (`ObligationSeed`, DEBUG-only) |
| G23 | Kill and relaunch mid-flow | every state is derived from the store on `refresh` (`:1218-1226`); the pushes are `navigationDestination`s that do not survive relaunch | none: a relaunch lands on Home, which re-resolves | — | — |

**Copy PROPOSED for the founder (not settled; captured values are the fixture strings):**
P-5 the `obDebtSettle` eyebrow and the Day-7 card line for days other than 10 ("Carried 8 days",
"carried 8 days"; "1 day" singular, the shipped `carriedDaysLabel` grammar); P-6 the ledger
status word for an outstanding money record inside its window: "Outstanding" (the shipped
`ConsequenceOutcome.ledgerLabel` for `.owed`, `LedgerView.swift:924`, design law 2026-08-28);
P-7 the ledger words for Fitness rows: "Settled" when closed as settled, "Carried" while open or
lapsed at the ceiling, "Completed" when delivered (the shipped `outcomeLabel`, `:407-413`), and
"Settled" for a completed cause donation; P-8 the ledger note: "Opened N hours ago" for a record
opened under 24 hours ago (`RelativeDateTimeFormatter`, `.named`), else the day as "MMM d".

## 2 · Interaction models

### 2.1 The seams (rulings O1 to O3, O7)

Every Obligation node is either an in-shell Home surface (`obLapsed`, the same seam as
`ObPendingScreen`, ruling H1) or a push off Home (`fulfill`, `ledger`, `obDebtSettle`), through
the `navigationDestination`s Home already owns, never a new cover (the four-cover ceiling,
`TitheApp.swift:646`). Under `REDESIGN_ENABLED` the two `LedgerView()` destinations render
`RedesignLedgerFlow`; a new `showFulfill` destination renders `RedesignFulfillFlow`; the dead
`isPresentingDebtSettle` state gains its destination, `RedesignDebtSettleFlow`. Every flag site
carries a bare `#else` (`RedesignFlagPinTests`); the Release build keeps the shipped views and
the dead control exactly as today.

```mermaid
sequenceDiagram
    participant M as Member
    participant H as HomeView (shipped orchestrator)
    participant F as Redesign flows (Integration/)
    participant S as SettlementService (unchanged)
    participant C as ConsequenceStore (unchanged)
    M->>H: Complete transfer (obOutstanding) or I've made the transfer (obLapsed)
    H->>F: push RedesignFulfillFlow(record, linkState, attestVisible)
    M->>F: I've made the transfer
    F->>S: settle(record:userId:)  [the identical call at HomeView.swift:1166]
    S->>C: claim, witness check, update
    S-->>F: SettleResult
    F->>H: pop; applyObligationResult(result) [the shipped handler, :1182]
    H->>C: refresh() → obPending | obVerified | obOutstanding (+ notice, FD-40)
    M->>F: Confirm on my word (only when attestVisible)
    F->>S: attestWithLiveCapability(record:userId:)  [the identical call at :1176]
    S-->>F: .attested | .attestationRefused
    F->>H: pop; applyObligationResult(result)
    M->>H: View details (obLapsed) | Done (obPending)
    H->>F: push RedesignLedgerFlow (rows from ConsequenceStore.loadAllWithStatus)
    M->>F: Done
    F->>H: pop
    M->>H: Day-7 card tap
    H->>F: push RedesignDebtSettleFlow(debt)
    M->>F: Continue (carry) → pop, nothing written
    M->>F: Continue (give) → pop, nothing written (FD-6 proposal)
```

### 2.2 The lifecycle, unchanged, with the redesign surface per state

```mermaid
stateDiagram-v2
    state "ObligationState (ObligationPolicy, untouched)" as O {
        outstanding --> pendingWitness: settle (claim)
        pendingWitness --> verified: witness match
        pendingWitness --> lapsed: window closes (7 days)
        pendingWitness --> outstanding: withdrawn (revert)
        outstanding --> attested: attest (witness cannot operate)
        pendingWitness --> attested: attest (witness cannot operate)
        lapsed --> pendingWitness: settle (re-claim, a fresh billed check)
    }
    note right of O
      surface under the flag:
      outstanding → Home obOutstanding (plan 4) → fulfill (push)
      lapsed → Home obLapsed (in-shell, O3) → fulfill (push) | ledger (push)
      pendingWitness → Home obPending (plan 4) → ledger (push)
      verified / attested (< 1 day) → Home obVerified (plan 4)
      every record → ledger row (status word P-6/P-7)
    end note
    state "FitnessDebt (FitnessDebtManager, untouched)" as D {
        carried --> alert: day 7 (FD-22)
        alert --> carried: Continue (carry) — nothing changes
        alert --> settled: Give instead — PROPOSAL, not wired
        alert --> lapsedDebt: day 14 ceiling (shipped sweep)
    }
```

### 2.3 What is asynchronous

Only the two shipped calls (`settle`, `attestWithLiveCapability`), awaited inside the flow the way
`obligationPrimaryAction` awaits them (`:1163-1169`); the flow shows the CTA disabled at 0.5
opacity while working, exactly the shipped hero's `obligationWorking` treatment (`:866-868`),
then pops and hands the result to the shipped `applyObligationResult`. No new timer, no new
store, no new network call.

## 3 · Component and state specification

Only parameters are added to the Phase-7 screens (plan 4 and 5 precedent: non-visual, defaulted
so the fixture route is byte-identical). No new screen is drawn; every missing draw is a founder
decision (§1).

| screen | added parameter | default (fixture route) | live source (Integration/) |
|---|---|---|---|
| `ObLapsedScreen` | `showsBack: Bool` → `TitheSessionChrome(showBack:backAction:)` | `true` | `false` on Home (nothing is behind the node) |
| `ObDebtSettleScreen` | `eyebrow: String`; `continueAction: (Choice) -> Void` where `enum Choice: Int { case carryForward = 0, giveInstead = 1 }`; deck `onSettle` feeds a private `@State selected` | `Copy.eyebrow`; `{ _ in }` | `RedesignObligationMapping.carriedEyebrow(days:)` (P-5); card 0 → pop, card 1 → pop (FD-6) |
| `FulfillScreen` | `rows: [TitheMoveRows.Row]?` (nil → `Copy.rows(for:amount:)`); `attestVisible: Bool` | `nil`; `true` | `RedesignObligationMapping.fulfillRows(linkState:amount:source:destination:)`; `attestVisible` = the shipped rule (`lastWitnessCapability` non-available) |
| `LedgerScreen` | none (`rows:` exists) | fixture | `RedesignObligationMapping.ledgerRows(records:now:destinationName:charityName:)` |
| `RedesignHomeScreen` standing card | `carriedWindowLabel` via `RedesignHomeContent` | "carried 10 days" | `CopyBank.Home.carriedDaysLabel(daysCarried)` |
| `RedesignHomeVariants` | `outstandingIsLapsed: Bool` | `false` | `ObligationSurface.lapsed` |
| `ObPendingScreen`, `RedesignHomeScreen`, `HomeSoonScreen`, `HomeIdleScreen` | `respectsBottomInset: Bool` (the `.ignoresSafeArea()` keeps the top and sides only when true) | `false` | `!showsTabBar` from the flow (Task 0) |

**State matrix.** `RedesignFulfillFlow`: `idle` (both CTAs live) → `working` (CTA at 0.5, disabled,
`accessibilityLabel` "Checking for your transfer", the shipped sheet's own string `:768`) →
`popped` (result handed to Home). `RedesignLedgerFlow`: `rows` | `empty` (zero rows, the node with
headline and Done) | `unreadable` (the shipped `LedgerView`, ruling O6). `RedesignDebtSettleFlow`:
`selected ∈ {carryForward, giveInstead}` from the deck; Continue pops in both. `RedesignHomeFlow`
`.actionOutstanding`: `outstandingIsLapsed` false → the standard block (plan 4); true →
`ObLapsedScreen(showsBack: false, transferAction: actions.completeTransfer, detailsAction:
actions.pendingDone)`.

**Tokens.** None new; the screens are built. Ledger values format through `LedgerNarrative.
formatDollars` and `movementPhrase`; the pending tint stays `TitheColors.skye` through
`isPending` (the one-place rule, `ObligationScreens.swift:526-529`).

**Interaction rules.** Pushes fade (the stack's default under the redesign's transition rule is
the navigation push; `TitheAnimation` governs in-screen changes only). Back on every pushed node
pops. `fulfill`'s working state is the shipped 0.5-opacity disable, no spinner drawn (the node has
none). The deck's tap-or-drag selection is the deck's own (200 ms ease, `TitheSwipeDeck`). No
haptic beyond `TitheHaptics.action()` on the claim, the shipped hero's own (`:1154`).

---

## Global Constraints

1. **Money-path hard gate.** `SettlementService`, `ConsequenceService`, `ConsequenceStore`,
   `ObligationPolicy`, `ObligationSurface`, `DonationService`, `FitnessDebtManager` and
   `LinkedAccountStore` are read and called through their existing entry points; not one line of
   them changes. The redesign `fulfill` CTAs are pass-throughs of the two calls the shipped Home
   makes (`settle` at `HomeView.swift:1166`, `attestWithLiveCapability` at `:1176`). The give
   routing (FD-6) is a staged proposal in `.planning/proposals/`, never applied on the lane. A
   named pin scans the lane's diff for those files.
2. **No Release behaviour change.** Everything sits behind `REDESIGN_ENABLED` (Debug only) with a
   bare `#else`; `ObligationSeed` is `#if DEBUG`. The Release build keeps the shipped ledger, the
   shipped sheet and the dead Day-7 control exactly as at `eea4537`.
3. **Copy is FINAL.** Fixture strings render as drawn; P-5 to P-8 are PROPOSED and go to the
   founder in the report; no other member-facing string is added. The shipped notice lines are
   not re-drawn (FD-40).
4. **Shipped views stay compiled and pinned.** `LedgerView`, `FulfillSheet`, Home's heroes are
   untouched; `applyObligationResult` becomes internal (not private) with its body unchanged so
   the flow can hand it a result.
5. **Captures.** Fixture route (`-titheScreen <node>`) vs seeded route through the real push or
   the real shell byte-identical for `fulfill` (both link states), `ledger`, `obDebtSettle`;
   `obLapsed` in-shell under FD-33's glyph-edge gate; compare.mjs recorded against the drop
   references for the four nodes; live captures of `obPending` and `obDayTen` after Task 0 with
   the Done pill and the card's last row above the shipped bar.
6. **Tests.** Named mutants per pin; floor bumped from 2181 via xcresulttool; ship check with
   defaults only after `xcrun simctl erase` of the default iPhone 17 and `simctl shutdown all`
   (plan 5 ledger S8).
7. **Restricted git.** No push, reset, checkout of paths, stash or clean without the founder's
   word. Commits end with `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.

## Rulings (controller, founder can reverse)

- **O1 — The ledger seam.** Home's two `LedgerView()` destinations (`:742-743`) render
  `RedesignLedgerFlow` under the flag. Settings' and the paywall's `LedgerView()` sites belong to
  their sections and keep the shipped view (recorded).
- **O2 — `fulfill` is the claim surface.** Under the flag Home's `completeTransfer` (both the
  outstanding block and `obLapsed`'s CTA) pushes `RedesignFulfillFlow` for the surfaced record
  instead of calling `settle` directly; the flow's CTA makes that identical call. The link state
  is `settlementService.hasLinkedDestination` (`:252`). The not-linked node still claims (the
  shipped `FulfillSheet` does, `:756`); the missing link control is FD-39.
- **O3 — `obLapsed` is Home's lapsed surface.** `RedesignHomeFlow` renders `ObLapsedScreen`
  in-shell when the outstanding surface is lapsed (`RedesignHomeVariants.outstandingIsLapsed`),
  the same seam as `ObPendingScreen` for `.pending`; state and precedence untouched
  (`RedesignHomeStateTests`). Back hidden. "I've made the transfer" → O2's push; "View details" →
  the ledger push (`pendingDone`).
- **O4 — Attest only where the witness cannot look.** `attestVisible` follows the shipped rule
  (`HomeView.swift:912`: a check has returned a non-available capability). Hidden otherwise.
  Alternative for the founder: always drawn, refusal shown (needs a draw, FD-40).
- **O5 — Results pop to Home.** Every `SettleResult` pops and goes through the shipped
  `applyObligationResult`; Home re-resolves (pending, settled, still outstanding). Failure and
  withdrawal notices exist in the shipped copy bank and have no redesign draw (FD-40); until
  drawn, the flagged Home shows the re-resolved state and logs the notice.
- **O6 — Unreadable ledger keeps the shipped view.** `loadAllWithStatus().isUnreadable` → the
  shipped `LedgerView` (truth over chrome); empty → the node with zero rows. FD-42 asks for the
  two draws.
- **O7 — `obDebtSettle` is the Day-7 card's destination.** `navigationDestination(isPresented:
  $isPresentingDebtSettle)` under the flag; Release stays as today (nothing presented). Carry →
  pop, nothing written; give → pop, nothing written, the FD-6 proposal beside the report.
- **O8 — Seeds feed inputs, never strings.** `-titheSeedObligation <fulfillLinked | fulfillNotLinked
  | ledger | obDebtSettle | obLapsed>`: records through `ConsequenceStore` (the same decode path),
  a linked pair through `LinkedAccountStore.save` ("Chase" / "Checking" / "Savings" so
  `displayName` reproduces the fixture), the launch epoch through `TITHE_WITNESS_LAUNCH_EPOCH`
  for the August rows, the debt through `-titheSeedHomeDebtDays 10`, and auto-presentation of
  the pushed node on Home's appear.

## File structure

| file | change |
|---|---|
| `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift` | NEW. Pure functions: `ledgerRows(records:now:destinationName:charityName:)`, `ledgerLabel(record:destinationName:charityName:)`, `ledgerStatus(record:now:)`, `ledgerNote(record:now:)`, `fulfillRows(linkState:amount:source:destination:)`, `fulfillLinkState(hasDestination:)`, `attestVisible(capability:)`, `carriedEyebrow(days:)`, `carriedWindowLabel(days:)`, `debtValues(debt:titheAmount:)` |
| `Integration/RedesignFulfillFlow.swift` | NEW. The push: `FulfillScreen` over a record; `working` state; the two shipped calls; pops with the result |
| `Integration/RedesignLedgerFlow.swift` | NEW. The push: rows from the store; unreadable → shipped `LedgerView` |
| `Integration/RedesignDebtSettleFlow.swift` | NEW. The push: `ObDebtSettleScreen` over the stored debt |
| `Integration/RedesignHomeFlow.swift` | `RedesignHomeVariants.outstandingIsLapsed`; the `.actionOutstanding` arm; `respectsBottomInset` passed as `!showsTabBar` |
| `Tithe/Screens/Home/HomeView.swift` | flag sites: the two ledger destinations, the fulfill destination (`showFulfill`, `fulfillRecord`), the debt-settle destination, `completeTransfer` (push instead of call), the lapsed variant, the carried label; `applyObligationResult` internal; each with a bare `#else` |
| `Tithe/Screens/Redesign/ObligationScreens.swift` | `ObLapsedScreen.showsBack`; `ObDebtSettleScreen.eyebrow`, `.Choice`, `continueAction: (Choice) -> Void`, deck `onSettle`; `FulfillScreen.rows`, `.attestVisible` |
| `Tithe/Screens/Redesign/ObPendingScreen.swift`, `HomeScreen.swift`, `HomeCommitFlowScreens.swift`, `HomeIdleScreen.swift` | `respectsBottomInset` (Task 0); `RedesignHomeContent.carriedWindowLabel` |
| `Tithe/Debug/ObligationSeed.swift` | NEW, `#if DEBUG`: `-titheSeedObligation` parsing, the five ledger records, the linked pair, auto-presentation |
| `Tithe/OnboardingState.swift` | `#if DEBUG`: `-titheSeedObligation` implies onboarding complete (as `TITHE_OBLIGATION_STATE` does, `:371`) |
| `TitheTests/RedesignObligationMappingTests.swift` | NEW: every mapping function against the fixture strings and the edge rows |
| `TitheTests/RedesignObligationFlowPinTests.swift` | NEW: pass-through pins, diff-scope pin, exhaustive switches, seeds resolve, the in-shell inset pin |
| `TitheTests/RedesignHomeFlowPinTests.swift`, `ObligationScreensPinTests.swift`, `NodePairIdentityPinTests.swift` | the flag-site count (9 → the new count), the added parameters' defaults |
| `.planning/proposals/2026-09-13-fitness-debt-give-instead.md` | NEW: the FD-6 routing, staged |
| `scripts/ship-check.sh` | `MIN_IOS_TESTS` bump (Task 3) |
| `.planning/redesign/part2-plan6-report.md`, `part2-plan6-task-reports/` | reports |
| `.planning/FOUNDER-OPEN-DECISIONS.md`, `redesign/must-fix-before-c7.md`, `STATUS.md` | FD-39 to FD-42, must-fix 18 and 20 closed, status |

### Task 0: In-shell nodes clear the shipped tab bar (must-fix 18, walk W2)

**Files:** Modify `Tithe/Screens/Redesign/ObPendingScreen.swift:92-93`, `HomeScreen.swift:214-218`,
`HomeCommitFlowScreens.swift:119`, `HomeIdleScreen.swift` (its outer `.ignoresSafeArea()`),
`Integration/RedesignHomeFlow.swift:68-115`. Test: `TitheTests/RedesignObligationFlowPinTests.swift`.

**Interfaces.** Produces `var respectsBottomInset: Bool = false` on each of the four screens;
`RedesignHomeFlow` passes `respectsBottomInset: !showsTabBar` at every construction site.

- [ ] **Step 1: Write the failing pin** (source scan, the house pattern `RedesignSourceScan.sourceFile`):

```swift
func test_everyInShellNodeConditionsItsSafeAreaOnTheShippedBar() throws {
    for path in ["Tithe/Screens/Redesign/ObPendingScreen.swift", "Tithe/Screens/Redesign/HomeScreen.swift",
                 "Tithe/Screens/Redesign/HomeCommitFlowScreens.swift", "Tithe/Screens/Redesign/HomeIdleScreen.swift"] {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
        XCTAssertTrue(code.contains("var respectsBottomInset: Bool = false"), "\(path) declares the inset flag")
        XCTAssertTrue(code.contains("respectsBottomInset ? [.top, .horizontal] : .all"), "\(path) conditions its outer ignoresSafeArea")
    }
    let flow = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift"))
    XCTAssertEqual(flow.components(separatedBy: "respectsBottomInset: !showsTabBar").count - 1, 5,
                   "the flow passes the inset at its five construction sites (standard, idle, soon, reclaimed, pending)")
}
```

- [ ] **Step 2: Run it, expect FAIL** (`xcodebuild test -only-testing:TitheTests/RedesignObligationFlowPinTests` on `tithe-p3-sim`; the assertion on the flag declaration fails first).
- [ ] **Step 3: Implement.** In each screen, replace the outer `.ignoresSafeArea()` with
  `.ignoresSafeArea(edges: respectsBottomInset ? [.top, .horizontal] : .all)` and add the
  property with its `false` default beside the other `var` parameters (the ground's own
  `.ignoresSafeArea()` on the colour stays). In `RedesignHomeFlow`, pass `respectsBottomInset:
  !showsTabBar` at the five sites. Add `.toolbarColorScheme(.dark, for: .tabBar)` on the flow's
  root so the shipped bar reads dark over every node (the light bar over `obPending`, W2); if the
  capture in Step 5 still shows a light bar, record the cause and carry it.
- [ ] **Step 4: Run the pin, expect PASS.** Then the fixture identity: `-titheScreen obPending`
  before and after, `cmp` byte-identical (the default is `false`).
- [ ] **Step 5: Live captures.** Fresh install; `TITHE_OBLIGATION_STATE=pending` and
  `-titheSeedHomeDebtDays 8` with `TITHE_SESSION_PHASE=idle`; screenshot each; the Done pill and
  the card's last row are above the bar, the bar is dark. File beside plan 4's under
  `$DROP/build/shots/obPending-live-t0.png`, `obDayTen-live-t0.png`.
- [ ] **Step 6: Mutant.** Remove the condition in `ObPendingScreen` (back to `.ignoresSafeArea()`);
  the pin must fail on that file's line; restore by inverse edit.
- [ ] **Step 7: Commit** `fix(redesign): in-shell nodes respect the shipped tab bar's inset on the live route (must-fix 18)`.

### Task 1: Mapping, parameters, mapping tests

**Files:** Create `Integration/RedesignObligationMapping.swift`, `TitheTests/RedesignObligationMappingTests.swift`.
Modify `ObligationScreens.swift:41-44, :154-158, :187, :219, :278-293, :387-404`; `HomeScreen.swift`
(`RedesignHomeContent.carriedWindowLabel`, `:661`); `Integration/RedesignHomeFlow.swift:32-53`;
`TitheTests/ObligationScreensPinTests.swift`, `NodePairIdentityPinTests.swift` (defaults).

**Interfaces.** Produces:

```swift
enum RedesignObligationMapping {
    struct LedgerInputs { let records: [ConsequenceRecord]; let now: Date; let destinationName: String?; let charityName: String? }
    static func ledgerRows(_ i: LedgerInputs) -> [RedesignLedgerRow]           // shipped order: newest first
    static func ledgerLabel(record: ConsequenceRecord, destinationName: String?, charityName: String?) -> String
    static func ledgerStatus(record: ConsequenceRecord, now: Date) -> (word: String, isPending: Bool)
    static func ledgerNote(record: ConsequenceRecord, now: Date, locale: Locale = .current) -> String
    static func fulfillLinkState(hasDestination: Bool) -> FulfillScreen.LinkState
    static func fulfillRows(linkState: FulfillScreen.LinkState, amount: String, source: String?, destination: String?) -> [TitheMoveRows.Row]
    static func attestVisible(capability: WitnessCapability?) -> Bool                 // the shipped rule at HomeView.swift:912
    static func carriedEyebrow(days: Int) -> String                                    // "Carried 10 days" (P-5)
    static func carriedWindowLabel(days: Int) -> String                                // CopyBank.Home.carriedDaysLabel
    static func debtValues(debt: FitnessDebt, titheAmount: Double) -> (carry: String, give: String)
}
```

and the screen parameters of §3 (`ObLapsedScreen.showsBack`, `ObDebtSettleScreen.eyebrow` /
`.Choice` / `continueAction: (Choice) -> Void`, `FulfillScreen.rows` / `.attestVisible`).

- [ ] **Step 1: Write the failing tests**, one per fixture row and edge:

```swift
final class RedesignObligationMappingTests: XCTestCase {
    private let aug = { (d: Int) in Calendar(identifier: .gregorian).date(from: DateComponents(timeZone: .init(identifier: "America/New_York"), year: 2026, month: 8, day: d, hour: 12))! }
    private func record(_ t: Date, method: TitheMethod = .future, amount: Double = 25, goal: FitnessGoalType? = nil,
                        outcome: ConsequenceOutcome = .owed, settled: Date? = nil, claimed: Date? = nil, attested: Date? = nil) -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: t, method: method, amountOrGoal: amount, goalType: goal, outcome: outcome,
                          settledAt: settled, claimedAt: claimed, attestedAt: attested)
    }
    func test_ledgerRowsReproduceTheFiveFixtureRowsInTheShippedOrder() {
        let now = aug(20).addingTimeInterval(2 * 3_600)
        let recs = [record(aug(2), claimed: aug(2)),                                   // lapsed
                    record(aug(9), method: .cause, amount: 10, settled: aug(9), attested: aug(9)),
                    record(aug(14), method: .wellbeing, amount: 1_500, goal: .steps, settled: aug(14)),
                    record(aug(18), settled: aug(18), claimed: aug(18)),
                    record(aug(20), claimed: aug(20))]                                  // pending, opened 2 h ago
        let rows = RedesignObligationMapping.ledgerRows(.init(records: recs, now: now, destinationName: nil, charityName: "American Red Cross"))
        XCTAssertEqual(rows, RedesignLedgerRow.fixture)
    }
    func test_anUnclaimedMoneyRecordInsideItsWindowReadsOutstandingUntinted() {   // P-6
        let s = RedesignObligationMapping.ledgerStatus(record: record(aug(20)), now: aug(21))
        XCTAssertEqual(s.word, "Outstanding"); XCTAssertFalse(s.isPending)
    }
    func test_fitnessRowsUseTheShippedWordsAndNativeUnits() {                       // P-7
        let open = record(aug(14), method: .wellbeing, amount: 1_500, goal: .steps)
        XCTAssertEqual(RedesignObligationMapping.ledgerStatus(record: open, now: aug(15)).word, "Carried")
        XCTAssertEqual(RedesignObligationMapping.ledgerLabel(record: open, destinationName: nil, charityName: nil), "1,500 steps")
    }
    func test_theNoteIsRelativeUnderADayAndADateOtherwise() {                        // P-8
        XCTAssertEqual(RedesignObligationMapping.ledgerNote(record: record(aug(20)), now: aug(20).addingTimeInterval(2 * 3_600), locale: Locale(identifier: "en_US")), "Opened 2 hours ago")
        XCTAssertEqual(RedesignObligationMapping.ledgerNote(record: record(aug(18)), now: aug(20), locale: Locale(identifier: "en_US")), "Aug 18")
    }
    func test_fulfillRowsFollowTheLinkStateAndTheAccountNames() {
        XCTAssertEqual(RedesignObligationMapping.fulfillRows(linkState: .linked, amount: "$25", source: "Chase Checking", destination: "Chase Savings"),
                       [.init("From", "Chase Checking"), .init("Into", "Chase Savings")])
        XCTAssertEqual(RedesignObligationMapping.fulfillRows(linkState: .notLinked, amount: "$25", source: nil, destination: nil),
                       [.init("Amount", "$25"), .init("Into", "Not linked")])
    }
    func test_attestIsVisibleOnlyWhereTheWitnessCannotOperate() {
        XCTAssertFalse(RedesignObligationMapping.attestVisible(capability: nil))
        XCTAssertFalse(RedesignObligationMapping.attestVisible(capability: .available))
        XCTAssertTrue(RedesignObligationMapping.attestVisible(capability: .noDestination))
    }
    func test_carriedLabelsGeneraliseTheFixtureTen() {                                // P-5
        XCTAssertEqual(RedesignObligationMapping.carriedEyebrow(days: 10), "Carried 10 days")
        XCTAssertEqual(RedesignObligationMapping.carriedEyebrow(days: 8), "Carried 8 days")
        XCTAssertEqual(RedesignObligationMapping.carriedWindowLabel(days: 10), "carried 10 days")
        XCTAssertEqual(RedesignObligationMapping.carriedWindowLabel(days: 1), "carried 1 day")
    }
    func test_debtValuesAreNativeUnitsAndTheSetTithe() {
        let debt = FitnessDebt(goalType: .steps, originalGoal: 1_500, completedProgress: 0, startDate: aug(4), weeklyBreakCount: 1, latestBreakDate: aug(4))
        let v = RedesignObligationMapping.debtValues(debt: debt, titheAmount: 25)
        XCTAssertEqual(v.carry, "1,500 steps"); XCTAssertEqual(v.give, "$25")
    }
    func test_theChoiceMirrorsTheDeckOrder() {
        XCTAssertEqual(ObDebtSettleScreen.Choice(cardIndex: 0), .carryForward)
        XCTAssertEqual(ObDebtSettleScreen.Choice(cardIndex: 1), .giveInstead)
        XCTAssertEqual(ObDebtSettleScreen.Choice(cardIndex: 7), .carryForward)
    }
}
```

- [ ] **Step 2: Run, expect FAIL** ("cannot find 'RedesignObligationMapping'").
- [ ] **Step 3: Implement the mapping** (pure; `ledgerStatus` switches on `ObligationPolicy.state`
  for money records: `.outstanding` → ("Outstanding", false), `.pendingWitness` → ("Pending",
  true), `.verified` → ("Verified", false), `.attested` → ("On your word", false), `.lapsed` →
  ("Lapsed", false), `.notAnObligation` → `record.settledAt != nil || record.outcome == .completed`
  ? "Settled" : "Closed"; fitness: `settledAt != nil` → "Settled", `outcome == .completed` →
  "Completed", else "Carried"; `ledgerLabel`: money → `LedgerNarrative.formatDollars(amount) + " to
  " + (method == .future ? (destinationName ?? "savings") : (charityName ?? "charity"))`, fitness →
  `LedgerNarrative.movementPhrase(goalType:amount:)`; `ledgerNote`: under 24 h → "Opened " +
  `RelativeDateTimeFormatter` (`unitsStyle = .full`, the given locale) of `triggeredAt`, else
  `triggeredAt.formatted(Date.FormatStyle().month(.abbreviated).day().locale(locale))`; order =
  `LedgerView.groupByDate(records).flatMap(\.1)`), and the screen parameters: `ObLapsedScreen`
  `var showsBack: Bool = true` → `TitheSessionChrome(showBack: showsBack, backAction: backAction)`;
  `ObDebtSettleScreen` `var eyebrow: String = Copy.eyebrow`, `enum Choice: Int, CaseIterable { case
  carryForward = 0, giveInstead = 1; init(cardIndex: Int) { self = Choice(rawValue: cardIndex) ??
  .carryForward } }`, `var continueAction: (Choice) -> Void = { _ in }`, `@State private var
  selected = 0`, deck `onSettle: { selected = $0 }`, pill `action: { continueAction(Choice(cardIndex:
  selected)) }`; `FulfillScreen` `var rows: [TitheMoveRows.Row]? = nil` (`TitheMoveRows(rows ??
  Copy.rows(for: linkState, amount: amount))`), `var attestVisible: Bool = true` (the quiet link
  inside `if attestVisible`); `RedesignHomeContent.carriedWindowLabel` with the fixture default
  "carried 10 days" at every fixture construction, `HomeScreen.swift:661` reads it.
- [ ] **Step 4: Run, expect PASS**; then `ObligationScreensPinTests` and `NodePairIdentityPinTests`
  still pass (defaults unchanged; `testGiveInsteadAppearsOnlyOnObDebtSettle` still reads two cards).
- [ ] **Step 5: Mutants** (each must fail exactly its test): (a) `ledgerStatus` returns "Verified"
  for `.attested`; (b) `ledgerNote` drops the "Opened " prefix; (c) `attestVisible(.available)`
  returns true; (d) `Choice(cardIndex: 1)` returns `.carryForward`; (e) `carriedWindowLabel(1)`
  pluralises. Restore by inverse edit.
- [ ] **Step 6: Commit** `feat(redesign): Obligation mapping and the four screens' parameters (plan 6 Task 1)`.

### Task 2: The seams, the seeds, the captures

**Files:** Create `Integration/RedesignFulfillFlow.swift`, `RedesignLedgerFlow.swift`,
`RedesignDebtSettleFlow.swift`, `Tithe/Debug/ObligationSeed.swift`,
`TitheTests/RedesignObligationFlowPinTests.swift`. Modify `HomeView.swift:140-142, :236-262,
:742-743, :1182`; `RedesignHomeFlow.swift:68-115`; `OnboardingState.swift:360-372`;
`RedesignHomeFlowPinTests.swift:49-60` (the count).

**Interfaces.** Consumes Task 1's mapping and parameters. Produces:

```swift
struct RedesignFulfillFlow: View {          // @EnvironmentObject settlementService, authService; @Environment(\.dismiss)
    let record: ConsequenceRecord
    let onResult: (SettlementService.SettleResult) -> Void   // HomeView passes applyObligationResult
}
struct RedesignLedgerFlow: View {           // reads ConsequenceStore().loadAllWithStatus() on appear; unreadable → LedgerView()
struct RedesignDebtSettleFlow: View {       // let debt: FitnessDebt; Continue(.carryForward | .giveInstead) → dismiss()
enum ObligationSeed { static func node(arguments:) -> String?; static func apply(...) }   // #if DEBUG
```

- [ ] **Step 1: Write the failing pins:**

```swift
final class RedesignObligationFlowPinTests: XCTestCase {
    func test_theClaimAndTheAttestMakeExactlyTheShippedCalls() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift"))
        XCTAssertEqual(code.components(separatedBy: "settlementService.settle(record:").count - 1, 1)
        XCTAssertEqual(code.components(separatedBy: "settlementService.attestWithLiveCapability(record:").count - 1, 1)
        for banned in ["consequenceStore", "ObligationPolicy.claim", "ObligationPolicy.attest", "DonationService", "Dwolla", "Plaid"] {
            XCTAssertFalse(code.contains(banned), "the flow reaches the rail only through the two shipped entry points (\(banned))")
        }
    }
    func test_theMoneyPathFilesHaveNoHunkOnTheLane() throws {
        // `git diff eea4537 --name-only` over the lane, evaluated by the test through the working tree's
        // file hashes the way plan 5's diff-scope pin does: none of these paths differ from eea4537.
        for path in ["Tithe/Services/SettlementService.swift", "Tithe/Services/ConsequenceService.swift", "Tithe/Services/ConsequenceStore.swift",
                     "Tithe/Services/ObligationPolicy.swift", "Tithe/Services/ObligationSurface.swift", "Tithe/Services/DonationService.swift",
                     "Tithe/Services/LinkedAccountStore.swift", "Tithe/Views/FitnessExitDecisionView.swift"] {
            XCTAssertTrue(try RedesignSourceScan.fileIsUnchangedSince("eea4537", path), path)
        }
    }
    func test_theDebtSettleFlowWritesNothingOnEitherChoice() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignDebtSettleFlow.swift"))
        for banned in ["FitnessDebtManager.closeDebt", "FitnessDebtManager.clearDebt", "chooseFitnessCharity", "DonationService"] {
            XCTAssertFalse(code.contains(banned), "FD-6 is a staged proposal, not a lane change (\(banned))")
        }
    }
    func test_theLapsedVariantSelectsTheLapsedNodeAndNothingElseChanges() {
        XCTAssertTrue(RedesignHomeFlow.showsLapsedNode(state: .actionOutstanding, isLapsed: true))
        XCTAssertFalse(RedesignHomeFlow.showsLapsedNode(state: .actionOutstanding, isLapsed: false))
        XCTAssertFalse(RedesignHomeFlow.showsLapsedNode(state: .transferPending, isLapsed: true))
    }
    func test_theLedgerFlowKeepsTheShippedViewOnlyWhenUnreadable() {
        XCTAssertTrue(RedesignLedgerFlow.showsShippedView(isUnreadable: true, rowCount: 0))
        XCTAssertFalse(RedesignLedgerFlow.showsShippedView(isUnreadable: false, rowCount: 0))
        XCTAssertFalse(RedesignLedgerFlow.showsShippedView(isUnreadable: false, rowCount: 5))
    }
    func test_everySeedNodeResolves() {
        for n in ["fulfillLinked", "fulfillNotLinked", "ledger", "obDebtSettle", "obLapsed"] {
            XCTAssertEqual(ObligationSeed.node(arguments: ["-titheSeedObligation", n]), n)
        }
        XCTAssertNil(ObligationSeed.node(arguments: ["-titheSeedObligation", "nope"]))
    }
    func test_homeViewFlagSitesCount() throws {  // replaces the 9 in RedesignHomeFlowPinTests
        let source = try RedesignSourceScan.sourceFile("Tithe/Screens/Home/HomeView.swift")
        XCTAssertEqual(source.components(separatedBy: "#if REDESIGN_ENABLED").count - 1, 15,
                       "plan 4's three, plan 5's six, plan 6's six: the two ledger destinations, the fulfill destination, the debt-settle destination, completeTransfer, the lapsed variant and carried label site")
    }
}
```

  (`RedesignSourceScan.fileIsUnchangedSince(_:_:)` is added to `TitheTests/RedesignSourceScan.swift`
  as `git diff --quiet <rev> -- <path>` run through `Process`, the same helper shape plan 5's
  diff-scope pin used; if plan 5 already has one, reuse it and delete this line.)

- [ ] **Step 2: Run, expect FAIL** (missing types).
- [ ] **Step 3: The flows.** `RedesignFulfillFlow`: `@State private var working = false`; body
  `FulfillScreen(linkState: RedesignObligationMapping.fulfillLinkState(hasDestination:
  settlementService.hasLinkedDestination), amount: LedgerNarrative.formatDollars(record.amountOrGoal),
  rows: RedesignObligationMapping.fulfillRows(linkState:amount:source: LinkedAccountStore().load()?.
  displayName, destination: LinkedAccountStore().loadDestination()?.displayName), attestVisible:
  RedesignObligationMapping.attestVisible(capability: settlementService.lastWitnessCapability),
  transferAction: { claim() }, attestAction: { attest() }, backAction: { dismiss() })
  .disabled(working).opacity(working ? 0.5 : 1)`; `claim()`: `guard !working; working = true;
  TitheHaptics.action(); Task { @MainActor in let r = await settlementService.settle(record: record,
  userId: authService.currentUser?.uid ?? ""); working = false; dismiss(); onResult(r) }`; `attest()`
  the same over `attestWithLiveCapability`. `RedesignLedgerFlow`: `@State rows`, `@State
  unreadable`; `.onAppear { let s = ConsequenceStore().loadAllWithStatus(); unreadable =
  s.isUnreadable; rows = RedesignObligationMapping.ledgerRows(.init(records: s.records, now: Date(),
  destinationName: OnboardingStore().loadDestinationName() ?? onboardingState.destinationType.label,
  charityName: onboardingState.selectedCharity?.name)) }`; `static func showsShippedView(isUnreadable:
  rowCount:) -> Bool { isUnreadable }`; body: shipped `LedgerView()` when unreadable, else
  `LedgerScreen(rows: rows, doneAction: { dismiss() }, backAction: { dismiss() })`.
  `RedesignDebtSettleFlow`: `ObDebtSettleScreen(carryValue: v.carry, giveValue: v.give, eyebrow:
  RedesignObligationMapping.carriedEyebrow(days: HomeView.daysCarried(debt, now: Date())),
  continueAction: { _ in dismiss() }, backAction: { dismiss() })` with `v = RedesignObligationMapping.
  debtValues(debt: debt, titheAmount: OnboardingStore().loadTitheAmount() ?? TitheAmountPolicy.floor)`.
  `RedesignHomeFlow`: `static func showsLapsedNode(state: RedesignHomeState, isLapsed: Bool) -> Bool {
  state == .actionOutstanding && isLapsed }`; in the switch, `.actionOutstanding` where
  `showsLapsedNode` → `ObLapsedScreen(showsBack: false, transferAction: actions.completeTransfer,
  detailsAction: actions.pendingDone)`.
- [ ] **Step 4: The Home sites** (each `#if REDESIGN_ENABLED` … `#else` … `#endif`): (i) `:742-743`
  both destinations render `RedesignLedgerFlow()` under the flag; (ii) `@State private var
  fulfillRecord: ConsequenceRecord?` and `.navigationDestination(item: $fulfillRecord) { RedesignFulfillFlow(record:
  $0, onResult: applyObligationResult) }`; (iii) `.navigationDestination(isPresented:
  $isPresentingDebtSettle) { if let storedDebt { RedesignDebtSettleFlow(debt: storedDebt) } }`
  (Release: nothing, as today); (iv) `completeTransfer` in `redesignActions` becomes `{ guard let
  (record, _, _) = obligationCard(surface) else { return }; fulfillRecord = record }`; (v)
  `variants.outstandingIsLapsed = { if case .lapsed = surface { return true }; return false }()`;
  (vi) `sources.carriedWindowLabel = storedDebt.map { CopyBank.Home.carriedDaysLabel(Self.daysCarried($0,
  now: now)) }` through `RedesignHomeMapping.content`. `applyObligationResult` loses `private`.
- [ ] **Step 5: Seeds.** `ObligationSeed` (`#if DEBUG`): `fulfillLinked` → `TITHE_OBLIGATION_STATE
  =outstanding` semantics reproduced in-process (append one outstanding $25 record) plus
  `LinkedAccountStore().save(LinkedAccount(institutionName: "Chase", accountName: "Checking",
  accountMask: "4021", accountType: "checking", …), role: .source)` and the savings pair as
  destination, and `fulfillRecord` set on Home's appear; `fulfillNotLinked` → the record only;
  `ledger` → the five fixture records (dates 2026-08-02/09/14/18 and now−2h, the states of Task 1's
  test) with `TITHE_WITNESS_LAUNCH_EPOCH` documented as required in the capture script (1_785_000_000);
  `obDebtSettle` → `-titheSeedHomeDebtDays 10` semantics plus `isPresentingDebtSettle = true` on
  appear; `obLapsed` → the `lapsed` record. `OnboardingState`: `-titheSeedObligation` implies
  onboarding complete.
- [ ] **Step 6: Captures** on `tithe-p3-sim` (fresh install per launch, status bar 9:41, the plan 4
  script shape, saved as `scratchpad/lane-tools/capture-obligation.sh`): for `fulfill` (both link
  states), `ledger`, `obDebtSettle`: fixture route vs seeded route through the real push, `cmp`
  byte-identical (the push has no tab bar); `obLapsed` in-shell: FD-33's gate (byte-identical or
  glyph-edge only; measure with `plan4-pairdiff.mjs`); compare.mjs against the drop references for
  all four; record every number.
- [ ] **Step 7: Run every pin, expect PASS**; update `RedesignHomeFlowPinTests:49-60` to the new
  count with the plan 6 comment (or delete it in favour of `test_homeViewFlagSitesCount`).
- [ ] **Step 8: Mutants**: (a) add a second `settle` call in the flow (the pass-through pin fails);
  (b) a comment-only hunk in `ObligationPolicy.swift` (the diff-scope pin fails; revert by inverse
  edit); (c) `showsLapsedNode` ignores `isLapsed`; (d) `showsShippedView` returns `rowCount == 0`;
  (e) drop one seed name.
- [ ] **Step 9: Commit** `feat(redesign): Obligation behind the flag: fulfill, ledger and debt-settle pushes, the lapsed surface, seeds, captures (plan 6 Task 2)`.

### Task 3: Proposal, suite, floor, ship check, report, registers

**Files:** Create `.planning/proposals/2026-09-13-fitness-debt-give-instead.md`,
`.planning/redesign/part2-plan6-report.md`, `part2-plan6-task-reports/sdd-ledger.md`. Modify
`scripts/ship-check.sh` (`MIN_IOS_TESTS`), `scripts/ship-check-history.md`,
`.planning/FOUNDER-OPEN-DECISIONS.md` (FD-39 to FD-42, FD-6 pointer), `redesign/must-fix-before-c7.md`
(18 and 20 closed with commits), `STATUS.md`, `.continue-here.md`.

- [ ] **Step 1: The FD-6 proposal.** What "Give instead" would do, as a patch description with the
  exact shipped calls: open the donation flow through `SettlementService`'s `onOpenDonationFlow`
  (`:74`, `:346-349`) for the member's set Tithe, and on the app's return `FitnessDebtManager.closeDebt
  (outcome: .settled)` (`:725-740`) only when the donation completed; the record in the ledger; the
  Home state that follows. The flow's `.giveInstead` arm is the one-line apply site. Staged, not applied.
- [ ] **Step 2: Full suite** on `tithe-p3-sim` (erase first, plan 5 S9), `xcrun xcresulttool get
  test-results summary`; total, passed, skipped, failed recorded; `MIN_IOS_TESTS` 2181 → the
  measured total, history line appended.
- [ ] **Step 3: Ship check**: `xcrun simctl shutdown all`, `xcrun simctl erase` of the default
  `iPhone 17`, `bash scripts/ship-check.sh` with defaults. PASS recorded with the log path.
- [ ] **Step 4: Report** (`part2-plan6-report.md`): the four-node table (route, seam, seeded-vs-fixture,
  compare.mjs, recorded), the walk of each push on the simulator (claim → obPending on the seeded
  record; the attest path stated as not walkable without a signed-in member), the Gap Audit
  disposition G1 to G23, rulings O1 to O8, P-5 to P-8, the founder note (FD-6, FD-39 to FD-42;
  no packet). Registers: FD-39 (link control on the not-linked `fulfill`), FD-40 (failure and
  notice draws; attest-always alternative), FD-41 (per-row action for a second outstanding
  record), FD-42 (empty and unreadable ledger draws). Must-fix 18 and 20 closed with commits;
  STATUS's four facts and Do-next stamped; `.continue-here.md` updated.
- [ ] **Step 5: Commit** `docs(redesign): Part 2 plan 6 report (Obligation), FD-6 proposal, FD-39 to FD-42, floor, status`.

## Self-review

- Every G row maps to a task, a ruling with a registered FD, P5, or "recorded". The five
  "blocks" rows: G1 → P5 (must-fix 17, outside this plan by ownership); G5 → Task 1 (`attestVisible`);
  G7 → Task 2 (O3); G16 and G18 → Task 2 and Task 1; G20 → Task 3's proposal and FD-6; G21 → Task 0.
- No money-path file changes; the two shipped entry points are called by name and pinned; the
  give routing is a proposal.
- The Release build is unchanged: every site has a bare `#else`, `ObligationSeed` is `#if DEBUG`,
  the dead Day-7 control stays dead in Release.
- Copy: no member-facing string is settled here; P-5 to P-8 are proposals and the captured
  fixture strings are the prototype's.
- Types: `ObDebtSettleScreen.Choice` (Task 1) is what `RedesignDebtSettleFlow` (Task 2)
  receives; `RedesignObligationMapping.LedgerInputs` is what `RedesignLedgerFlow` builds;
  `applyObligationResult(_:)` keeps its signature (`SettlementService.SettleResult`).

## Carried, not settled

FD-6 (give routing; the proposal), FD-39 (link control on the not-linked `fulfill`), FD-40 (the
claim's failure, withdrawn and relink notices, and the attest-always alternative), FD-41 (a row
action for a second outstanding record), FD-42 (empty and unreadable ledger draws), FD-1 confirmed
in use ("Lapsed" is member-facing), the Settings and paywall `LedgerView()` sites (their
sections), G9 (a refused start is silent on the shipped Home), must-fix 17 (plan 5's fix wave),
must-fix 19 (the record sliver, plan 4's fix wave).
