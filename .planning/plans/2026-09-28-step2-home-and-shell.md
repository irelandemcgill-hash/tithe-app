# Step 2: Home resolver and tab shell Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. One atlas ID at a time; open `design_handoff_tithe_launch/screenshots/home/<id>.png` and the board frame before coding it; copy text verbatim from the board; tokens from `README.md` → Design tokens as named in `Tithe/Design/TitheDesignSystem.swift`. In every subagent brief: no background pollers or wait loops, no desktop automation, no banned git (`push`, `reset`, `stash`, `clean`, `rebase`, `checkout --`), never read `.env`. Treat every agent report as asserted-by-others until checked in code.

**Goal:** the Home tab and the five-tab shell match the handoff's Home board (14 states, resolver order fixed, date-only header, per-state photography, "Where it redirects" module, the tab bar with every label shown) on the new tokens, with the appearance switch deleted (ruling 6) and U1 folded into H1, as step 2 of the approved programme (plan `2026-09-27-design-handoff-launch-plan.md`, Part 3; addenda 28, 29, 32).

**Architecture:** the redesign Home already exists behind `REDESIGN_ENABLED` as a pure resolver (`RedesignHomeState.swift`) mirroring the shipped one (`HomeStateResolver.swift`), a content struct (`RedesignHomeContent.swift`), a mapping (`RedesignHomeMapping.swift`), a dispatcher (`RedesignHomeFlow.swift`) and five screen files; the live tab bar is a native `TabView` themed by `TitheTabsTheme.swift`. This plan re-orders one resolver rule, retunes the live tab theme, deletes the appearance switch, replaces the header, adds a photo-slot map and a framed-photo component, re-skins each state to the board one atlas ID at a time, and adds the redirects module on read-only seams. Money-path logic is untouched; two Findings items that would touch it ride as proposals.

**Tech Stack:** SwiftUI, XCTest, Xcode asset catalogs (photos converted from the handoff's WebP to PNG by a script in this plan), `simctl` captures.

**Spec:** `design_handoff_tithe_launch/README.md` (Home: 14 states, resolver order; tokens; photography), `Playbook.md` (chrome §, photography §, tab bar), `Findings.md` → "Behaviour items (Tree 6)", `screenshots/home/*.png`, `boards/Home Workbench.dc.html`, `boards/assets/photos/user-map.json` (slots h2, h2b, h3, h4, h5, h6, h7, h8, h9, h10, h11c, h11f, h12).


---

## REVISION 2026-09-29, against her rulings (register §T addendum 36). This section wins over everything below it.

Source: her file `Step 2 Home Rulings for Build.html`, filed at `.planning/DECISIONS-2026-09-29-step2-rulings.html`; its ten v2 screens at `.planning/proposals/2026-09-29-step2-visuals/rulings-v2/`. Her words: "Where this doc and the approval doc disagree, this doc wins." The file names a text version, `Rulings 2026-09-29 Step 2.md`; it is not on disk (searched 08:06), so the HTML is the record.

**Decided (quoted from her file):** D1 "the handoff's bar replaces R10a and R10b"; D2 "Apple symbols at light weight, with the eye for Clarity"; D3 as recommended; D4 two forms ("moved to %@" + "On your word" when attested, "reached %@" + "Settled" when matched); D5 "P-76 stays, reworded to 'Your first reclaimed time starts the count.'"; P-99 replaces P-49; every string in her table is added.

**Still open, three items the rulings leave unsaid (recommendations in brackets; "approve step 2" takes them as recommended unless she says otherwise):**
- **D6, which name is "the account name on record".** Two names are on record: the linked Plaid destination account (`LinkedAccountStore().loadDestination()?.accountName`, e.g. "Chase Savings") and the member's own name for the destination (`OnboardingStore().loadDestinationName()`, sanitised by `DestinationNaming.sanitize`, `OnboardingStore.swift:517`). [Linked account first, then the member's own name, then "your financial future".]
- **D7, B4 when no account is linked.** Today the not-linked sheet reads "Link the account you put it into." / "Tithe cannot see it arrive until the account is linked." with rows Amount and Into "Not linked" (`ObligationScreens.swift:519-548`). Her sheet has rows Amount and From, and her fallback reads "Move it into your financial future." [Headline "Move it into your financial future."; the not-linked sub stays, since it states why no check can run; rows Amount only, since there is no From to show and an empty row is never drawn.]
- **D8, the lines in her B4 sheet drawing.** The v2 sheet draws a hairline under the headline and between the rows. The Design Rules and the tokens say no hairlines (`TitheDark` hairline 0 since `112ef764`). [Follow the rule: rows separated by air, no lines.]

**Reading, stated so she can correct it:** Philanthropy's sheet keeps today's gift words (`RedesignObligationMapping.fulfillCopy`, gift arm) because it is not a transfer; its destination strings on Home use the cause name. "Confirm on my word" keeps today's rule unchanged (`RedesignObligationMapping.attestVisible`), which also shows it on a Philanthropy record past its window (FD-130(b)); her file says "on Future", and "only where B4 already shows it today" is read as the operative clause. The staged branch `home-gift-card` (P-64a "to Philanthropy", P-65a, P-66a) is superseded by the destination rule and is not to be landed.

**Scope note, not step 2:** "Never hard-code 'Future' or 'your savings'" also reaches strings outside Home, each in the step that owns its surface: `RedesignSessionLoopMapping.swift:36` "Into your savings, moved by you." and the shield's "Redirecting to Future" (step 3); `PathConcreteScreen.swift:59` (onboarding, step 4; drawn before any account exists); `LedgerView.swift:820` (step 6); `CopyBank.swift:472` `stakeCaption` (shipped Home, retired with the redesign's H3). Enumerated with `grep -rn "to Future\|reached Future\|your savings\|Future if ended" Tithe`.

### What changes in the tasks below

| Task | Change |
|---|---|
| New Task 4b | **The destination resolver.** One pure function supplies every destination string. Code below. |
| Task 5 | The P-batch is her table (below), not the provisional one. P-76 reworded. |
| Task 8 | **H2 and H2b rebuilt as v2** (her screens `H2 Home.jpg`, `H2b Home.jpg`): full-bleed photo; the hero is "1h 30m / reclaimed" when a session ended within the last 120 s, otherwise the month's record; one transfer card (amount, P-97, note or P-114 + P-99, "Complete transfer"); record card with P-108 below; "Start reclaiming" absent while a transfer is open. The old H2b headline and "View details" go. |
| New Task 8b | **B4 as a sheet** (her screens `H2 sheet.jpg`, `H2b sheet.jpg`): opened only by the card's pill; large detent; `TitheDark.tile` #2E1F13; top radius 28, as G2e. Headline "Move it into %@." (resolver); rows Amount and From; footnote and "I've made the transfer" unchanged; "Confirm on my word" by today's rule; check results unchanged (settled → H7, pending → H6), a failed check draws P-98 inside the sheet once. E5's prompt after ending early is untouched. |
| Task 9 | H3 per `H3 Active.jpg`: full-bleed; P-100 above "1h 27m / left to reclaim"; cells "14 apps / shielded" (red edge) and "$40 / to %@ if ended early" (P-101). **Also the S5 shield dial reads a duration** (code below). |
| Task 10 | H6 per `H6 On its way.jpg` (P-104 via resolver, P-105). **H7 two forms** (code below); the board draws the matched form. |
| Task 11 | **H8 gets a debug route** (`homeUpcoming`) so it can be captured, and the record card's P-108 line. H10 draws P-76 reworded. |
| Task 12 | H11 module per `H11 Idle.jpg`: P-109/P-110 with the destination (P-112) under each money figure; P-111 with "read from Apple Health" (P-113, the path name removed). **H11 Carried gets a capture route**: the router's `homeIdle` node reads `-titheSeedHomeDebtDays` so the carried card draws without sign-in. |
| All | **P-108 on every record card whenever both months have data.** **The red edge marks the shield only** (H3 shielded cell, H8 and H11 Upcoming cards, Schedule); never money, state or a warning. |

### Her strings (FINAL on her file; IDs P-114 and P-115 assigned here for the two she asked to number)

| ID | Text | Where |
|---|---|---|
| P-76 | Your first reclaimed time starts the count. | H10 (reworded from 28 Sept) |
| P-96 | Tithe needs Screen Time access to shield your time. Nothing is shielded until it is back on. | H1 |
| P-97 | to %@ | H2, H2b card |
| P-98 | Couldn't check just now. | B4 sheet, failed check, once |
| P-99 | It stays open until you move it or confirm on your word. Reclaiming starts again once it does. | H2b card (replaces P-49) |
| **P-114** | The 7 days passed. | H2b card, first line, Medium |
| P-100 | Protected until %@. | H3 |
| P-101 | to %@ if ended early | H3 stake cell |
| P-102 | You start reclaiming in %@. | H4 |
| P-103 | %@ will be shielded until %@. | H4 |
| P-104 | On its way to %@. | H6 |
| P-105 | On your word for now. Tithe checks for it each time you open the app, for seven days. Only a matched transfer reads as verified. | H6 |
| P-106 | reached %@ | H7 matched |
| **P-115** (her P-106b) | moved to %@ | H7 attested |
| P-107 | On your word | H7 attested, small line |
| P-108 | %@ in %@ | record card |
| P-109 / P-110 / P-111 | Verified / Pending / Delivered | H11 module |
| P-112 | %@ | H11 module, destination under each money figure |
| P-113 | read from Apple Health | H11 module, under steps |
| B4 | Move it into %@. | B4 sheet headline, the existing string filled by the resolver |

Retired by her table: the provisional P-112 "your savings" and P-113 "Fitness, read from Apple Health".

### Task 4b: the destination resolver (new; before Task 5)

**Files:** Modify `Tithe/Services/OnboardingStore.swift` (append to `enum DestinationNaming`, `:509-535`; not a gated file). Test: `TitheTests/DestinationNamingTests.swift` if it exists, else `HomeCopyPinTests.swift` (existing file; no project lines).

```swift
    /// Step 2 rulings, 2026-09-29 (addendum 36): "Every destination string uses the account name
    /// on record … Philanthropy uses the cause name. When no account name is on record, use
    /// 'your financial future'. Never hard-code 'Future' or 'your savings'." Order per D6.
    static let noAccountFallback = "your financial future"

    static func destination(method: TitheMethod?, causeName: String?,
                            linkedAccountName: String?, memberName: String?) -> String {
        if method == .cause { return sanitize(causeName) ?? noAccountFallback }
        return sanitize(linkedAccountName) ?? sanitize(memberName) ?? noAccountFallback
    }
```

- [ ] Failing tests first: linked "Chase Savings" wins over member "the house"; member name when unlinked; fallback when both nil or blank; a cause record returns the cause name even when an account is linked; a 40-character account name is capped at 24 (existing `maxLength`). Mutants: swap the two `??` operands (the first test dies); return the fallback for `.cause` (the fourth dies).
- [ ] Call sites read the inputs once per render in `HomeView` (read-only: `LinkedAccountStore().loadDestination()?.accountName`, `OnboardingStore().loadDestinationName()`, `onboardingState.selectedCharity?.name`, the record's `method`) and pass the one string into `RedesignHomeContent.destination`. `LinkedAccountStore` is gated; it is only read, through its existing `loadDestination()` (`LinkedAccountStore.swift:40`).

### Task 8b: B4 as a sheet

`HomeView.swift:1047-1050` today pushes `RedesignFulfillFlow` with `.navigationDestination(isPresented: $isPresentingFulfill)`. It becomes, inside the same `#if REDESIGN_ENABLED` (flag-site count unchanged at 32):

```swift
            .sheet(isPresented: $isPresentingFulfill) {
                if let fulfillRecord {
                    RedesignFulfillFlow(record: fulfillRecord, onResult: applyObligationResult)
                        .presentationDetents([.large])
                        .presentationBackground(TitheDark.tile)
                        .presentationCornerRadius(28)
                }
            }
```

`isPresentingFulfill` is set by the card's "Complete transfer" (`HomeView.swift:382-385`) and, in DEBUG only, by the capture seed `-titheSeedObligation fulfillLinked|fulfillNotLinked` (`HomeView.swift:1705-1708`, inside `#if DEBUG`); a source-scan pin asserts those two are the only writers. `FulfillScreen` loses its back chrome when presented as a sheet (the sheet's grabber dismisses) and takes the v2 layout: headline via `DestinationNaming.destination`, rows `Amount` then `From`, per D7/D8. The check, `settle`, `attestWithLiveCapability` and `applyObligationResult` are not changed. P-98 draws inside the sheet from the existing failed-check branch (`RedesignHomeFlow.swift:87-110` notice), once, then retires as today.

Gap Audit addition for the sheet (async: the check):

```mermaid
sequenceDiagram
    participant C as H2 or H2b card
    participant S as B4 sheet (RedesignFulfillFlow)
    participant V as SettlementService (gated, unchanged)
    participant H as Home
    C->>S: tap Complete transfer
    S->>V: I've made the transfer
    V-->>S: settled, pending, or check failed
    S-->>H: settled, dismiss, Home resolves H7
    S-->>H: pending, dismiss, Home resolves H6
    S-->>S: check failed, P-98 in the sheet, sheet stays
```

```mermaid
stateDiagram-v2
    [*] --> Closed
    Closed --> Open: member taps the card pill
    Open --> Checking: I've made the transfer
    Checking --> Closed: settled or pending
    Checking --> Refused: check failed
    Refused --> Checking: I've made the transfer again
    Open --> Closed: swipe down
    Refused --> Closed: swipe down
```

State matrix: open (headline, rows, footnote, pill enabled; "Confirm on my word" by `attestVisible`), checking (pill working, label "Checking for your transfer", no new string), refused (P-98 notice above the pill, pill enabled), closed. The sheet never opens on its own in Release; the same pin covers it.

### Task 9 addition: the S5 shield dial reads a duration

`RedesignShieldFlow.swift:30`: `clock: RedesignSessionLoopMapping.clockLabel(remainingSeconds: remaining)` becomes `clock: RedesignSessionLoopMapping.durationLabel(seconds: remaining)` (`TitheType.fmtDur`, "1h 27m", "42m" under an hour, `RedesignSessionLoopMapping.swift:191`). `clockLabel` (`:164-167`) is then unused and deleted with its pin. Test: `ShieldScreen` pin for 5,220 s → "1h 27m" and 2,520 s → "42m"; mutant: restore `clockLabel`, the pin dies. Picture at the S5 route before landing.

### Task 10 addition: H7's two forms

```swift
    /// D4 (addendum 36). Matched: "reached %@" + "Settled". Attested without a match:
    /// "moved to %@" + "On your word". `attested` comes from `ObligationSurface.settledRecede`
    /// (`ObligationSurface.swift:11,43`), read-only.
    static func settledLines(attested: Bool, destination: String) -> (main: String, small: String) {
        attested
            ? (String(format: Copy.movedToFormat, destination), Copy.onYourWord)      // P-115, P-107
            : (String(format: Copy.reachedFormat, destination), Copy.settled)         // P-106, "Settled"
    }
```

Pins for both forms; mutant: invert `attested`, both pins die.

---

## Decisions the founder makes before the tasks that name them (by letter)

- **D1, the tab bar versus rulings R10a and R10b (2026-08-12).** R10a gave the active tab a raised tile; R10b made idle tabs icon-only (`Tithe/Design/TitheTabsTheme.swift:183-209`, `:476-496`; `TitheTabShell.swift:37-60`). The Playbook says every label shown, selected in full cream, others 55%, no tile (`Playbook.md:46`; `README.md:80`; every Home screenshot). Not among the ten collisions of Part 0. Recommendation: the handoff wins; R10a and R10b are superseded for launch. Needed before Task 1.
- **D2, the tab icons.** The handoff draws Lucide line icons at 24px, 1.5px stroke (house, calendar, eye, users, sliders). The app draws SF Symbols `house`, `calendar`, `waveform`, `person.2`, `slider.horizontal.3` (`TitheTabsTheme.swift:460-464`). Lucide's SVGs are not in the package. Options: (a) SF Symbols at `.light` weight with `eye` for Clarity, closest at zero asset cost; (b) five custom symbol sets built from Lucide's SVGs (ISC licence), exact, half a day. Recommendation for 10-01: (a), with (b) as a first-update item. Needed before Task 1.
- **D3, H1 and G5 fire on the same condition** (Findings Tree 6; `TitheApp.swift:824-854` full-screen gate keyed on `isMembershipRevoked || !isAuthorized`; `HomeScreen.swift:476-505` H1). Part 2 gave this to her. Recommendation, matching the README's U1/U2 rule: after onboarding, a revoked Screen Time draws H1 on Home with the tab bar (U1); the gate G5 fires only when access was never granted, or when the app was in the background at the moment of revocation and comes back to a shielded session (U2's fallback). Needed before Task 9.
- **D4, H7 attested versus verified.** The ledger says "On your word" for an attested settlement; H7 draws "Settled" for both (Findings). `ObligationSurface.settledRecede(_, attested:)` already carries the bool (`Tithe/Services/ObligationSurface.swift:11`). Recommendation: eyebrow "On your word" when attested, "Settled" when verified; one new string, listed in the P-batch. Needed before Task 12.
- **D5, H10's sub line.** Her P-76 (addendum 29 §5, FINAL) replaces "Your first session starts the count." with "Your first reclaimed hour starts the count."; the board's H10 draws "The count starts the first time you reclaim." Two rulings on one line; the later one is hers by name. Recommendation: P-76 stands, the board line is not minted. Needed before Task 13.
- **The P-batch below** ("P-96 to P-113 final", or edits by number). Needed before Task 5.
- **Photographs.** The package's member photographs are board resolution: `user-h11f.webp` is 536×804, `user-h2.webp` 461×692, `user-h6.webp` 692×519, `user-h9.webp` 389×692 (measured 2026-09-28). A full-bleed hero on the 402-point screen at 3x needs about 1206×1290; a framed 150-point photo needs about 1080×450. The plan ships what the package holds, upscaled by the asset catalog, and she supplies the originals when she has them (they are her own photographs; the README calls them final for launch). Needed before Task 7 lands, not before it starts.

---

## Gap Audit (founder standing rule, 2026-09-09)

### 1. Gap Audit Checklist

Flow audited: cold start with onboarding complete → the tab shell → Home in each of its 14 states → every exit from Home (Start reclaiming, Complete transfer, Restore access, View terms, End early, Done, Try again, the carried card) → and the return to Home.

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| 1 | Tab bar | `TitheTabShell.swift:30-103`, `TitheTabsTheme.swift:167-209,460-496`: SF Symbols, active tile (R10a), idle icon-only (R10b), idle 68% | Every label shown, 55% idle, no tile, Futura 11 tracked caps, 92pt bar (Playbook 46, README 80) | blocks launch (Review walks every tab) | E after D1, D2 |
| 2 | Appearance switch | `TitheApp.swift:46,431-437,1331`; `SettingsView.swift:63,1213-1320`; Home already forces dark (`HomeScreen.swift:243`, `HomeIdleScreen.swift:93`, `HomeCommitFlowScreens.swift:177`, `ObPendingScreen.swift:129`) | Delete it (ruling 6); root becomes `.preferredColorScheme(.dark)` | blocks launch (ruled) | E |
| 3 | Resolver rank | `HomeStateResolver.swift:50-70`, `RedesignHomeState.swift:83-100`: unreadable after upcoming and settled | H9 must outrank both (Findings; README precedence puts unreadable under "shield failure > outstanding member action > active > starting soon > newly reclaimed > transfer status > relevant upcoming > default" only as the default's unreadable reading; Findings H9 is explicit) | blocks launch | E |
| 4 | Header | `HomeScreen.swift:418-443` draws date and a 38pt monogram; `HomeIdleScreen` its own | Date only, tracked caps, no mark (Playbook 47; every screenshot) | degrades | E |
| 5 | Photography | two imagesets for twelve states (`HomeScreen.swift:1181` `homeStandardGround-default`; `HomeIdleScreen.swift:335` `homeIdleGround-default`); every standard state full-bleed except H1 (`HomeScreen.swift:252`); `ObPendingScreen` has no photo | 13 slots per `user-map.json`; framed 150pt radius 22 on decision states (H2, H2b, H6, H7, H9), none on H1, full-bleed on H11/H4/H5/H8/H10, confirmed per ID against its PNG at execution | degrades | E, F for originals |
| 6 | H2 destination | `HomeScreen.swift:1086` `toFuture = "to Future"`; gift branch `:1129-1134` | "to your savings" for Future; the cause name for Philanthropy (the record's charity name, read-only from `ConsequenceRecord`) | blocks launch (copy) | E |
| 7 | H2 notice module | `CopyBank.swift:1870,1873` two notices exist; no "Couldn't check just now." | one module, one line, shown once then retired; new string | degrades | E |
| 8 | H2b amount card | `ObLapsedScreen` receives no amount or destination (`ObligationScreens.swift:41-172`; `RedesignHomeFlow.swift:126-141`) | the card the board draws ("$40 / to your savings"), fed from the same `content.outstandingAmountLabel` H2 uses | degrades | E |
| 9 | H2b sub line | `ObligationScreens.swift:161` P-49 "…Reclaiming cannot start again until it does." (FINAL 09-19) | board softens to "…starts again once it does." | copy collision, listed in the P-batch for her word | F |
| 10 | H3 under the cover | `HomeView.swift:1016` shield cover; `-titheSeedHomeCoverHidden` (`HomeSeed.swift:75-77`) | Drawn so the two agree; copy per board ("Protected until 5:30 PM.", "to your savings if ended early"); End early routes through the unlock cover the shield uses | degrades | E (routing), M for anything in `SessionService` |
| 11 | H4 View terms | `HomeView.swift:389` → `ScheduleMonthView()` at `:1061-1064` | opens the Schedule tab | degrades | E |
| 12 | H5 widget | `HomeView.swift:341` `reclaimedWidget(pendingAmount: nil)`; `RedesignHomeMapping.swift:381` "moved to Future — pending" | dropped (board note) | polish | E |
| 13 | H6 copy and Done | `ObPendingScreen.swift:148` note names two business days; `HomeView.swift:393` Done pushes the ledger | note per board (the witness rule as coded: once per foreground, seven days); Done dismisses | blocks launch (copy states a false fact) | E |
| 14 | H7 attested | `ObligationSurface.swift:11` carries `attested`; `HomeScreen.swift:744-767` ignores it | D4 | degrades | F then E |
| 15 | H8 debug route | no router node; `-titheSeedHomeUpcoming <minutes>` only (`HomeSeed.swift:32-36`) | a router node so the capture is repeatable | polish | E |
| 16 | H10 sub | `HomeScreen.swift:1118` "Your first session starts the count." | P-76 (D5) | blocks launch (banned word) | F ruled, E lands |
| 17 | H11 redirects module and insight | `RedesignHomeContent.swift` has no fields; `HomeIdleScreen.swift` draws neither | new module: verified and pending sums from the obligation records (read-only), delivered steps from `HealthKitService`, one insight from `RedesignClarityMapping.insights` | degrades (module absent when no data, by rule) | E, read-only seams; proposal if any gated file must change |
| 18 | H12 → B8 | `RedesignDebtSettleFlow.swift:27` both choices dismiss (FD-6 held) | not this plan; the card draws, B8 stays as ruled | carried | F (FD-6) |
| 19 | H1/G5 | `TitheApp.swift:824-854` | D3 | blocks launch (U1) | F then E |
| 20 | U2 | `ShieldScreen` reads no authorisation state | step 3 | carried | step 3 |
| 21 | Copy pins | `HomeCopyPinTests.swift` pins today's strings byte for byte | every moved string moves its pin in the same task | none | E |

### 2. Interaction model (the async gap: the redirects module's data)

Design decision: the module draws only paths with a record; absent when none; figures at the Playbook's opacity rungs (verified 100%, pending 70%, delivered 100%); no zero-value cell. Data is read, never written.

```mermaid
sequenceDiagram
    participant H as HomeView (live)
    participant O as ObligationSurface / ConsequenceStore (read-only)
    participant K as HealthKitService
    participant M as RedesignHomeMapping
    participant S as HomeIdleScreen
    H->>O: settled records this month (verified, attested), pending records
    O-->>H: [ConsequenceRecord]
    H->>K: delivered units this month for the Fitness path (steps)
    K-->>H: Int? (nil when Health is unavailable or revoked)
    H->>M: redirects(verifiedSum, pendingSum, deliveredSteps, destinationNames)
    M-->>S: RedirectCells ([] when nothing has a record)
    S-->>S: module absent when cells are empty
```

```mermaid
stateDiagram-v2
    [*] --> NoRecord: no settled, pending or delivered figure this month
    NoRecord --> Drawn: any figure above zero
    Drawn --> NoRecord: month rolls with nothing new
    state Drawn {
        Verified: 100% cream, digit-grouped
        Pending: 70% cream
        Delivered: 100% cream, native units
    }
    Drawn --> Unreadable: the record store throws
    Unreadable --> [*]: H9 takes the screen (outranks idle)
```

### 3. Component and state specification: `HomeRedirectsModule` (new)

State matrix: absent (no cells) · one cell · two cells · three cells; each cell has label (14pt caption 60%), figure (30pt bold, cell figure), line (17/15 row value). Hierarchy: section eyebrow "Where it redirects" (Futura 12 tracked, 85%) → `LazyVGrid` two columns, 12pt gap, cells radius 18 padding 18 on `TitheDark.tile` (solid surface: Tithe reports, no stroke) → the Fitness cell spans both columns when present. Interaction: none (Tithe reports); no chevron (derived values, Playbook navigation rule).

Carried, not settled: #18 (FD-6), #20 (U2, step 3), the G5 gate's wording (step 7), the account name in place of "your savings" (Playbook copy rule names "Chase Savings"; the board draws "your savings"; the board is the copy of record for this tree).

---

## Global Constraints (verbatim where quoted)

- Copy FINAL through the register; the P-batch is PROPOSED until her word. Existing FINAL strings that match the board keep their numbers (ruling 1). "Never rewrite copy to fit a layout."
- Tokens: ground `TitheDark.ground` `#22160C`, surface `TitheDark.tile` `#2E1F13`, ink `TitheDark.ink` `#F5F1EA`, glass `TitheDark.glassFill/glassStroke` 1.5, quiet `TitheDark.quietTone`, red accent `TitheDark.red` `#D32929` (3px edge mark only: the Upcoming cell), rouge text `TitheDark.rougeText`. Opacity rungs 100 / 85 / 75 / 70 / 55; nothing below 55. "One display number per screen." "No hairlines, drop shadows, or middle-dot separators." Dark-only.
- Money path: no edits to any gated file. Reads of `ConsequenceRecord`, `ObligationSurface` values and `LinkedAccountStore` names are reads. Anything else is a proposal in `.planning/proposals/`.
- `REDESIGN_ENABLED` sites stay 32 (this plan edits inside existing branches and adds none). No `#if` in `PaywallScreen.swift`.
- Pictures before landing: every state captured after its task, labelled `simulator iPhone 17 · Debug · REDESIGN_ENABLED on · text size 100% · fixture (-titheScreen <node>)`, sheeted per task and sent; the tab bar captured on all five tabs.
- Floor: 2785 + tests added, history entry in the same `chore(gate)` commit.
- Git: no push, reset, stash, clean, rebase, `checkout --`; commits carry `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`; branch `staged/step2-home-shell` in worktree `~/Tithe-staged-home` from the lane head; the email plan runs in its own worktree in parallel (no shared files except `TitheApp.swift`, which the email plan touches only inside `init()` and this plan only at `:46,431-437,1331`; merge order: email first, then this).

## P-batch (the Home board's strings not yet in the register; PROPOSED, provisional numbers)

Rule 1 applied at execution: before minting, each string is grepped in `copy-register.csv`; a match that is already FINAL keeps its number and the provisional number is retired, visibly, in the batch table.

| P | String (verbatim from the board) | Where | Replaces |
|---|---|---|---|
| P-96 | Tithe needs Screen Time access to shield your time. Nothing is shielded until it is back on. | H1 body | nothing (line added from G5) |
| P-97 | to your savings | H2, H2b card; H6, H7 via formats | "to Future" |
| P-98 | Couldn't check just now. | H2 notice module | nothing |
| P-99 | It stays open until you move it or confirm on your word. Reclaiming starts again once it does. | H2b sub | P-49 (collision #9; her word) |
| P-100 | Protected until %@. | H3 line | "remaining" caption era |
| P-101 | to your savings if ended early | H3 stake cell | "Future if ended early" |
| P-102 | You start reclaiming in %@. | H4 hero | `soonHeroFormat` (same words; the unit joins the number) |
| P-103 | %@ will be shielded until %@. | H4 sub | `soonSubFormat` (same words) |
| P-104 | On its way to your savings. | H6 headline | `pendingHeadlineFormat` with the literal |
| P-105 | On your word for now. Tithe checks for it each time you open the app, for seven days. Only a matched transfer reads as verified. | H6 body | `ObPendingScreen.Copy.note` (false fact) |
| P-106 | reached your savings | H7 line | "reached Future" |
| P-107 | On your word | H7 eyebrow when attested (D4) | nothing |
| P-108 | %@ in %@ | record card comparison ("38h 02m in August") | `reclaimedComparisonLabel` shape, verify |
| P-109 | Verified | redirects cell label | exists as `ObPendingScreen.Copy.verified`; keep number if FINAL |
| P-110 | Pending | redirects cell label | verify |
| P-111 | Delivered | redirects cell label | nothing |
| P-112 | your savings | redirects cell line | P-97's noun phrase |
| P-113 | Fitness, read from Apple Health | redirects Fitness cell line | nothing |

Existing FINAL strings reused verbatim from the board: "Nothing is shielded", "Screen Time access is off.", "Restore access", "reclaimed", "Reclaiming starts again once you move it." (`refusalNotice` clause), "Complete transfer", "The 7 days passed. The transfer hasn't moved.", "I've made the transfer", "View details", "left to reclaim", "shielded", "View terms", "End early", "Transfer pending", "Attested", "Verified", "Not yet", "Done", "Settled", "Your time is still yours.", "Start reclaiming", "Upcoming", "We can't read your Tithe history right now.", "Nothing is lost. It just can't be shown yet.", "Try again", "Start with what your attention is worth.", "Decide where your attention goes.", "And what it's worth.", "reclaimed this month", "Where it redirects", "steps delivered", "Carried", "%d days remaining", "Keep it open, or settle it another way", the five tab labels. The date eyebrow and the H8 upcoming range are derived.

---

### Task 1: The tab shell (after D1, D2)

**Files:**
- Modify: `Tithe/Design/TitheTabsTheme.swift:167-209` (idle role to 55%, tile roles removed), `:460-496` (symbols per D2; `title(_:isSelected:)` returns the title always), `makeTabBarAppearance()` (idle title colour = ink 55%, selected = ink; font Futura 11 tracked 0.12em), bar height 92
- Modify: `Tithe/Design/TitheTabShell.swift:37-60` (titles no longer conditional; `TabBarItemAccessibilityWriter` stays)
- Test: `TitheTests/TitheTabsThemeTests.swift` (the R10a/R10b pins move to the handoff values with a dated comment citing D1), `TitheTests/OtherTabsPinTests.swift:399` (hairline 0.15 → 0), `TitheTests/TabShellAccessibilityTests.swift` (unchanged; names still written)

- [ ] **Step 1: Move the pins first.** In `TitheTabsThemeTests.swift`, the rows that pin `tabIdle` espresso at 0.68, `tabActiveTileFill`, `tabActive` `#A8C8E6`, and `title(_:isSelected:false) == ""`, become: `tabIdle` espresso `#F5F1EA @0.55`; no `tabActiveTileFill`/`tabActive` roles (delete the rows and the symbols); `title("Home", isSelected: false) == "Home"`; `TabBar.height == 92`; `TabBar.labelFont` Futura 11 with tracking `0.12 * 11`. Comment: `// handoff tab bar (Playbook 46, README 80); supersedes R10a/R10b for launch by the founder's D1 ruling, 2026-09-2x`.
- [ ] **Step 2: Run `TitheTabsThemeTests`; expect the moved rows to fail.**
- [ ] **Step 3: Implement.** In `TitheTabsTheme.swift`:

```swift
    /// THEME `tabIdle`, handoff value: inactive tab icon AND label at 55% cream
    /// (Playbook: "Captions and inactive tab labels: 55%. Nothing below 55%").
    /// espresso 55% → composite on #22160C = #9A9187, 6.0:1 ✓ AA. R10b (idle
    /// icon-only) is superseded by the founder's D1 ruling (plan
    /// 2026-09-28-step2-home-and-shell).
    static let tabIdle = role(
        paper: Color(hex: "1E1515").opacity(0.55),
        espresso: Color(hex: "F5F1EA").opacity(0.55)
    )
    /// Selected tab: full cream, no tile (R10a superseded, D1).
    static let tabSelected = role(paper: Color(hex: "1E1515"), espresso: Color(hex: "F5F1EA"))
```
delete `tabActive` and `tabActiveTileFill` and every read of them (`grep -rn 'tabActive' Tithe TitheTests`), and in `enum TabBar`:

```swift
        static let homeSymbol = "house"
        static let scheduleSymbol = "calendar"
        static let claritySymbol = "eye"                 // D2(a): nearest SF Symbol to Lucide's eye
        static let communitySymbol = "person.2"
        static let settingsSymbol = "slider.horizontal.3"
        static let symbolWeight: UIImage.SymbolWeight = .light   // Lucide's 1.5px stroke, nearest
        static let height: CGFloat = 92                  // README: tab bar 92px tall, 12px top padding
        /// Handoff: every label shown (D1). The conditional title of R10b is gone.
        static func title(_ title: String, isSelected: Bool) -> String { title }
```
and in `makeTabBarAppearance()`: `normal.titleTextAttributes` = Futura 11 (`UIFont(name: "FuturaPT-Medium", size: 11)` or the bundled Futura face already used for eyebrows; confirm the PostScript name with `grep -n 'Futura' Tithe/Design/TitheDesignSystem.swift`), kern `0.12 * 11`, colour `tabIdle.espresso`; `selected.titleTextAttributes` same font, colour `tabSelected.espresso`; `normal.iconColor = tabIdle.espresso`, `selected.iconColor = tabSelected.espresso`; image configuration `UIImage.SymbolConfiguration(pointSize: 24, weight: symbolWeight)`; tile background removed.

- [ ] **Step 4: `TitheTabShell.swift:37-60`**: leave the `.tabItem` code; `title(_:isSelected:)` now returns the label for every tab. Apply the symbol configuration in the shell's `Image(systemName:)` via `.font(.system(size: 24, weight: .light))` on each.
- [ ] **Step 5: Run the theme, accessibility and tabs-flow tests; capture the shell on all five tabs (`-titheSeedSession sessionSetup -titheTab <node>` for each) at text size 100%; sheet as `01-tab-shell.png`.**
- [ ] **Step 6: Commit** `feat(shell): the handoff tab bar: every label shown, 55% idle, no tile (D1, D2)`.

---

### Task 2: Delete the appearance switch (ruling 6)

**Files:**
- Modify: `Tithe/TitheApp.swift:44-46` (delete the `@AppStorage`), `:431-437` (delete `colorSchemeOverride`), `:1331` (`.preferredColorScheme(.dark)`)
- Modify: `Tithe/Screens/SettingsView.swift:63` (delete), `:1213-1320` (delete `appearanceSection`, `appearancePill`, the swatch helper), and the call site of `appearanceSection` in the settings body (`grep -n appearanceSection`)
- Test: `TitheTests/RedesignFlagPinTests.swift` (add `test_theAppIsDarkOnlyAndHasNoAppearanceSwitch`)

- [ ] **Step 1: Write the failing pin**

```swift
    /// Ruling 6 (register §T addendum 29, 2026-09-28): "Remove the appearance switch. Delete the
    /// setting; do not leave it inert." Launch is dark-only (Playbook 19).
    func test_theAppIsDarkOnlyAndHasNoAppearanceSwitch() throws {
        let app = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/TitheApp.swift"))
        let settings = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/SettingsView.swift"))
        XCTAssertFalse(app.contains("appearance_mode") || settings.contains("appearance_mode"))
        XCTAssertFalse(app.contains("colorSchemeOverride"))
        XCTAssertFalse(settings.contains("appearanceSection") || settings.contains("appearancePill"))
        XCTAssertTrue(app.contains(".preferredColorScheme(.dark)"), "the root pins dark; no light theme exists")
    }
```
- [ ] **Step 2: Run; expect failure. Step 3: Delete as listed; the root modifier becomes `.preferredColorScheme(.dark)`. The SwiftData `appearanceMode` fields in `SchemaV1/V4/V5` are NOT touched (Schema*.swift is gated; the field is dead storage and stays; noted in STATUS).**
- [ ] **Step 4: Run the pin and `SettingsView`'s existing pins; capture Settings above and below the removed group; commit** `feat(settings): the appearance switch is deleted; the app is dark-only (ruling 6)`.

---

### Task 3: Resolver rank, H9 outranks upcoming and settled

**Files:**
- Modify: `Tithe/Screens/Home/HomeStateResolver.swift:50-70`, `Tithe/Screens/Redesign/RedesignHomeState.swift:83-100`
- Test: `TitheTests/RedesignHomeStateTests.swift:185-192` (rename and invert), `TitheTests/HomeStateResolverTests.swift` (same row, if it exists; `grep -rn 'ledgerUnreadable' TitheTests`)

- [ ] **Step 1: Rewrite the pin**

```swift
    /// Findings Tree 6 (handoff, 2026-09-27): "H9 unreadable ranks below upcoming and settled;
    /// should outrank both." An unreadable store can never go unstated behind a card that
    /// was itself read from that store.
    func testUnreadableOutranksUpcomingAndSettled() {
        var i = RedesignHomeInputs()
        i.upcomingSession = true
        i.obligation = .settled
        i.ledgerUnreadable = true
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .unreadable)
        i.obligation = .pending
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .transferPending,
                       "pending is a member action in flight and still outranks unreadable")
    }
```
- [ ] **Step 2: Run; expect failure. Step 3: Move the line** in both resolvers: `if i.ledgerUnreadable { return .unreadable }` moves to sit immediately after the `.transferPending` check (6a) and before `.transferSettled` (6b) and `.upcoming` (7), with the comment `// Findings H9: unreadable outranks settled and upcoming; pending stays above it`.
- [ ] **Step 4: Run both resolver suites and `RedesignHomeFlowPinTests`; expect pass. Named mutant: put the line back below `upcoming` → the new pin dies. Commit** `fix(home): an unreadable record outranks settled and upcoming (Findings H9)`.

---

### Task 4: The header, date only

**Files:**
- Modify: `Tithe/Screens/Redesign/HomeScreen.swift:418-443` (drop the monogram; the date in Futura 12 tracked 0.16em uppercase at 85%), `:50-51` (`monogram` removed from the init and every fixture in `ScreenFixtures`), `HomeIdleScreen.swift` header (same date treatment), `RedesignHomeMapping.swift:370` (`monogramFallback` removed)
- Test: `HomeCopyPinTests.swift` rows that pin the monogram; `HomeScreensPinTests.swift`

- [ ] **Step 1: Pin**: `HomeScreen.swift` contains no `monogram`; the date label uses `TitheType.eyebrow` (Futura 12, 0.16em) and `.textCase(.uppercase)`.
- [ ] **Step 2: Implement; the date string is formatted `EEEE d MMMM` from `Date()` in `HomeView` (live) and from `ScreenFixtures.homeStandardDateLabel` (fixture) as today. Step 3: run pins; capture H11 idle and H1; commit** `feat(home): the header is the date alone (Playbook chrome)`.

---

### Task 5: The P-batch into code, pins moved (after her word on P-96 to P-113)

**Files:**
- Modify: `HomeScreen.swift:1058-1136` (`Copy`), `ObligationScreens.swift:155-161`, `ObPendingScreen.swift:147-152`, `RedesignHomeMapping.swift:370-392`, `HomeIdleScreen.swift:324-328`
- Test: `HomeCopyPinTests.swift` (every moved string's row), `RedesignHomeMappingTests.swift`

- [ ] **Step 1: Move each pin to the board string with the P number in its comment.** - [ ] **Step 2: Change the constants**, for example `HomeScreen.swift`:

```swift
        /// P-97 (board H2, H6, H7): the destination for a Future record, replacing "to Future".
        static let toYourSavings = "to your savings"
        /// P-96 (board H1): the body line added from G5 so the state explains itself.
        static let failureBody = "Tithe needs Screen Time access to shield your time. Nothing is shielded until it is back on."
        /// P-101 (board H3).
        static let stakeIfEndedLabel = "to your savings if ended early"
        /// P-106 (board H7).
        static let reachedYourSavings = "reached your savings"
        /// P-76 (founder, addendum 29 §5; D5): replaces "Your first session starts the count."
        static let emptySub = "Your first reclaimed hour starts the count."
        /// P-98 (board H2): the notice module's shared line, shown once then retired.
        static let couldNotCheck = "Couldn\u{2019}t check just now."
```
`destinationLine(isGift:)` becomes `destinationLine(isGift:causeName:)` → `isGift ? "to \(causeName)" : toYourSavings`, with `causeName` read from the record (`ConsequenceRecord.charityName` or the field `ObligationSurface` exposes; confirm by `grep -n 'charity' Tithe/Services/ObligationSurface.swift Tithe/Models/ConsequenceRecord.swift`, read only). `ObPendingScreen.Copy.note` → P-105. `ObLapsedScreen.Copy.sub` → P-99 only if she rules for the board line over P-49 (collision #9); otherwise P-49 stays and P-99 is retired. `RedesignHomeMapping.Copy.pendingHeadlineFormat` stays a format; its argument becomes `toYourSavings`'s noun phrase "your savings" or the cause name.
- [ ] **Step 3: Run `HomeCopyPinTests`, `RedesignHomeMappingTests`; a banned-word scan over `Tithe/Screens/Redesign/Home*.swift` and `Ob*.swift` for `session`, `window`, `owed`, `unlock`, `streak`, `discipline` (add it as a test if absent: `test_noBannedWordSurvivesOnHome`). Commit** `feat(home): the board's strings, P-96 to P-113 as ruled`.

---

### Task 6: Photo slots and the framed photo

**Files:**
- Create: `scripts/import-handoff-photos.py` (WebP → PNG at 1x into 13 imagesets; the catalog scales), imagesets `Tithe/Assets.xcassets/homePhoto-h2.imageset` … `homePhoto-h12.imageset` (13), each with `Contents.json` and a `SOURCE.md` naming `boards/assets/photos/user-<slot>.webp` and its measured size
- Create: `Tithe/Components/Redesign/TitheFramedPhoto.swift`
- Modify: `HomeScreen.swift:1181` `Metrics.photoAssetName` → `Metrics.photoAsset(for: state)`; `:252` `showsPhoto` → `photoTreatment(for: state)`; `ObPendingScreen.swift` gains the framed photo and the standard tab bar overlay
- Test: `TitheTests/HomePhotoSlotPinTests.swift` (new; four project lines by hand)

- [ ] **Step 1: Pin**: every `RedesignHomeState` maps to a slot name that exists in the catalog (walk `Bundle.main` with `UIImage(named:)`), H1 maps to none; treatment per state: `.none` for `.shieldFailure`; `.framed` for `.actionOutstanding` (H2 and H2b), `.transferPending` (H6), `.transferSettled` (H7), `.unreadable` (H9); `.fullBleed` for `.sessionActive`, `.startingSoon`, `.justReclaimed`, `.upcomingRelevant`, `.empty`, `.idle` (confirm each against its PNG before coding; correct the table in place, dated, if a PNG disagrees).
- [ ] **Step 2: The script**

```python
#!/usr/bin/env python3
"""Import the handoff's member photographs into the asset catalog (plan 2026-09-28-step2)."""
import json, pathlib, sys
from PIL import Image
ROOT = pathlib.Path(__file__).resolve().parents[1]
SRC = ROOT / "design_handoff_tithe_launch/boards/assets/photos"
MAP = json.loads((SRC / "user-map.json").read_text())
SLOTS = ["h2","h2b","h3","h4","h5","h6","h7","h8","h9","h10","h11c","h11f","h12"]
for slot in SLOTS:
    src = SRC / pathlib.Path(MAP[slot]["p"]).name
    im = Image.open(src).convert("RGB")
    out = ROOT / f"Tithe/Assets.xcassets/homePhoto-{slot}.imageset"; out.mkdir(exist_ok=True)
    im.save(out / f"homePhoto-{slot}.png", optimize=True)
    (out / "Contents.json").write_text(json.dumps({"images":[{"filename":f"homePhoto-{slot}.png","idiom":"universal","scale":"1x"},{"idiom":"universal","scale":"2x"},{"idiom":"universal","scale":"3x"}],"info":{"author":"xcode","version":1}}, indent=2))
    (out / "SOURCE.md").write_text(f"{src.relative_to(ROOT)} {im.size[0]}x{im.size[1]} (board resolution; originals awaited from the founder)\n")
    print(slot, im.size)
```
- [ ] **Step 3: `TitheFramedPhoto`**

```swift
import SwiftUI

/// The handoff's framed photo for decision states (README: "Framed photo (decision states):
/// 150px tall, radius 22px, object-fit: cover"; Playbook: "Never full-bleed behind a question
/// about money").
struct TitheFramedPhoto: View {
    let assetName: String
    var body: some View {
        Color.clear
            .frame(height: 150)
            .overlay(Image(assetName).resizable().scaledToFill())
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .accessibilityHidden(true)
    }
}
```
- [ ] **Step 4: `HomeScreen.swift`**: `enum PhotoTreatment { case none, framed, fullBleed }`; `static func photoTreatment(for state: RedesignHomeState) -> PhotoTreatment`; `static func photoAsset(for state: RedesignHomeState, standing: ...) -> String?` (H11 idle → `homePhoto-h11f`, carried → `homePhoto-h11c`); the body draws the full-bleed layer only for `.fullBleed`, and each framed state's block begins with `TitheFramedPhoto(assetName:)` under the date. `ObPendingScreen` gains the same framed photo and the `TitheTabBar` overlay `.standard` (the board draws the bar on H6).
- [ ] **Step 5: Run the pins; capture the 13 states; sheet; commit** `feat(home): per-state photography from the handoff; framed photo on decision states`.

---

### Task 7: H1 (with D3), one atlas ID

- [ ] Open `screenshots/home/H1 Screen Time off.png`. `shieldFailureBlock` (`HomeScreen.swift:476-505`): eyebrow `failureEyebrow`, headline `failureHeadline` (the `\n` stays: same words), body `failureBody` (P-96) at 75%, CTA `failureCTA` as a glass pill; no photo; the tab bar drawn. With D3 as recommended: in `TitheApp.swift:824-854` the gate condition becomes `!focusAuthService.hasEverBeenAuthorized || (focusAuthService.isMembershipRevoked && sessionService.phase.isRunningFocusSession && wasBackgroundedAtRevocation)`; the property names are confirmed against `FocusAuthorizationService` at execution (read-only; `ShieldEnforcementService` is gated and not touched); otherwise per her ruling. Pin: `DebugScreenRouterPinTests` `homeFailure` renders the four elements. Capture; commit.

### Task 8: H2 and H2b, one atlas ID each

- [ ] H2: framed photo, hero "1h 30m / reclaimed" (drops out when no session ended within 120 s: `content.outstandingReclaimedLabel` empty → the card rises), card `$40 / to your savings / Reclaiming starts again once you move it.` on the surface, the notice module (P-98 or the two existing notices) as its own solid module shown once (`-titheSeedHomeNotice`), CTA glass "Complete transfer". H2b: `ObLapsedScreen` gains an amount card fed from `content.outstandingAmountLabel` and the destination line; sub per collision #9's ruling. Pins in `HomeCopyPinTests` / `RedesignObligationFlowPinTests`. Capture both (`obOutstanding`, `obLapsed`); commit.

### Task 9: H3, H4, H5

- [ ] H3 (`homeActive`, captured with `-titheSeedHomeCoverHidden`): line P-100 with the end time, figure `1:27` display + "left to reclaim" (replaces `remainingLabel`), cells "14 apps / shielded" and "$40 / to your savings if ended early" (P-101), links "View terms", "End early"; `endEarly` in `HomeView.swift:390` presents the unlock cover the shield uses (`sessionCoverHidden = false` then the shield's own unlock route) instead of calling `sessionService.requestEarlyExit()` directly; if that route needs a `SessionService` change it becomes a proposal and H3 keeps today's call with a note. H4 (`homeSoon`): P-102/P-103 formats, "View terms" → the Schedule tab (`HomeView.swift:389` sets the shell's selected tab to 1 via the existing binding instead of `showSchedule = true`), record card. H5 (`homeReclaimed`): the widget removed (`RedesignHomeMapping.swift:381`, `HomeView.swift:341`), record card with comparison. Pins; captures; commit.

### Task 10: H6 and H7 (after D4)

- [ ] H6 (`obPending`): framed photo, eyebrow, display `$40`, headline P-104, body P-105, cells Attested/Verified, CTA "Done" that dismisses (`HomeView.swift:393` → `dismissPending()` which clears the surface's just-shown flag; the ledger stays reachable from Clarity). H7 (`obVerified`): eyebrow "Settled" or P-107 per `attested`, figure at 85%, line P-106, outline "Done", record card. Pins; captures; commit.

### Task 11: H8, H9, H10

- [ ] H8: add router node `homeUpcoming` (`DebugScreenRouter.swift` `home*` cases; `DebugScreenRouterPinTests` count) so the capture is repeatable; the Upcoming cell with the 3px red edge mark (`TitheDark.red`, inset 14pt) and chevron; record card without comparison. H9: framed photo, headline, sub (the Clarity L3 string, reused), quiet "Try again". H10: headline, glass "Start reclaiming", sub P-76 (D5); no modules. Pins; captures; commit.

### Task 12: H11 idle, H11 carried, H12, and the redirects module

- [ ] `HomeIdleScreen`: date header (Task 4), full-bleed `homePhoto-h11f`/`h11c` with the README scrim, headline and sub, glass CTA, record card on the surface with the comparison line only when both months have data, then `HomeRedirectsModule` (new file `Tithe/Components/Redesign/HomeRedirectsModule.swift`, §3 above) fed by new `RedesignHomeContent` fields `redirectCells: [RedirectCell]` mapped in `RedesignHomeMapping.redirects(...)` from read-only sums (verified and pending this month from the obligation records `HomeView` already reads for the surface; delivered steps from `HealthKitService`'s month total; names from the record), then the one insight line (`RedesignClarityMapping.insights(patternLine:)` first line, absent when nil), then the Upcoming cell when `content.hasUpcoming`. H11 carried: the standing card under the CTA (existing `HomeCarriedStandingCard`, on the surface, blue track). H12: the alert card with the eyebrow "Carried 10 days" format and the row with chevron; B8 unchanged (FD-6). Pins (`HomeCopyPinTests`, a new `HomeRedirectsModulePinTests`); captures (`homeIdle`, `-titheSeedHomeDebtDays 3`, `obDayTen`); commit.

### Task 13: Pictures, gate, floor, stamps

- [ ] Sheet every state and the five tabs (labelled) into `.planning/proposals/2026-09-28-step2-home-and-shell/captures/`; send. `scripts/ship-check.sh` under the gate lock with lane-private DerivedData; floor 2785 + added tests with the history entry; flag sites 32; no `#if` in `PaywallScreen.swift`. STATUS and `.continue-here` stamps. Nothing lands before her word on the pictures: "land step 2".

---

## Self-review

Spec coverage: README Home (14 states) → Tasks 7 to 12; resolver precedence → Task 3; Playbook chrome (date only, tab bar) → Tasks 1, 4; photography rules → Task 6; Findings Tree 6: H1/G5 (Task 7, D3), H3/H5 covers (drawn, Task 9), H3 End early (Task 9, proposal if gated), H4 View terms (Task 9), H5 widget (Task 9), H6 copy and Done (Task 10), H7 attested (Task 10, D4), H9 rank (Task 3), H11 module (Task 12), H12/B8 (carried, FD-6), destination literal (Task 5). Ruling 6 → Task 2. U1 → Task 7. Placeholder scan: none; tasks 8 to 12 name their strings, constants, pins and routes; the code for the shared mechanisms (theme, resolver, photo slots, framed photo, module spec) is in Tasks 1, 3, 6 and §3. Type consistency: `PhotoTreatment` and `photoAsset(for:standing:)` in Task 6 are what Tasks 7 to 12 call; `RedirectCell` is defined with the module in Task 12 and read by `RedesignHomeContent.redirectCells`.
