# Redesign Integration, Part 2, Plan 2: the Branches section (nine nodes)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

This plan opens with the Gap Audit required of every plan from 2026-09-09 (`.planning/plans/_GAP-AUDIT-TEMPLATE.md`). The audit covers the whole flow the section's screens sit in: from app selection, through the three branches (Future, Fitness, Philanthropy), to the paywall, including every skip, cancel and back path. Every gap maps to a task or to a carried item with an owner.

Recon for this plan (read-only, 2026-09-10): `scratchpad/branches-recon.md` (session scratch; the load-bearing citations are repeated here).

---

# Gap Audit: the three branches

**Role and goal.** Principal UX and Systems Architect inspecting the redesign's Branches section (prototype nodes `amountFuture`, `linkChoose`, `linkChecking`, `linkConsent`, `linkComplete`, `fitGoal`, `fitTarget`, `amountCause`, `charityPicker`; spec `$DROP/_claude_code/screens/03-branches.md`) against the shipped onboarding state machine, end to end: a member leaves `appSelection`, sets an amount or a fitness goal, links an account or picks a cause, and arrives at `paywall`, with every "I'll do this later", every Plaid exit, and every back tap accounted for. Every "exists" or "missing" claim cites code or the prototype.

**The structural fact.** The nine nodes are not nine routing states. `OnboardingScreen` (`Tithe/OnboardingState.swift:76-121`) carries them as four cases: `.amount` (one shipped screen for both `amountFuture` and `amountCause`, `Screen9_Amount.swift:44-46`), `.linkAccounts` (`Screen9B_LinkAccounts` with a private four-step `LinkStep`, `Screen9B_LinkAccounts.swift:18-23`), `.fitnessConfig` (`Screen11_FitnessConfig`; on mainline a two-step `fitGoal`/`fitTarget` screen since the founder's FD-23 conversion, `ac4388f`), and `.charityPicker` (`Screen9C_CharityPicker`, `Screen6_Redirect.swift:154-224`). Sequence per path (`OnboardingState.swift:706-765`): Future `.appSelection → .amount → .linkAccounts → .paywall`; Fitness `.appSelection → .fitnessConfig → .paywall`; Philanthropy `.appSelection → .amount → .charityPicker → .paywall`. The plan follows the shape plans 1a and 1b set: a pure redesign screen per node (all nine already exist under `Tithe/Screens/Redesign/`), a flow model per multi-step case, a container case behind the flag, a DEBUG seed per state, and seeded-route captures byte-identical to fixture-route captures.

**Sources.** Container `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift:83-92` (today `.amount`, `.linkAccounts`, `.fitnessConfig`, `.charityPicker` all render the shipped screens). Redesign screens `AmountFutureScreen.swift:18-183` (both amount screens over a shared `AmountPickerScreen`), `LinkChooseScreen.swift:17-95`, `LinkCheckingScreen.swift:18-89`, `LinkConsentScreen.swift:52-373`, `LinkCompleteScreen.swift:23-98`, `FitGoalScreen.swift:16-79`, `FitTargetScreen.swift:19-104`, `CharityPickerScreen.swift:29-92`. Blocks and policies `Tithe/Components/Redesign/BranchContentBlocks.swift` (`TitheAmountBlock` `:27-`, `RedesignAmountPolicy` `:163-188`, `RedesignLinkDestination` `:286-299`, `RedesignFitnessUnit` `:302-322`, `RedesignCause` `:326-345`). Shipped: `Screen9_Amount.swift:133-142`, `OnboardingStore.swift:26-40` (`TitheAmountPolicy`), `:164-181` (amount), `:255-266` (destination type), mainline `OnboardingStore.swift:50-108` (`FitnessGoalPolicy.range/step/defaultTarget`) and `:325-333` (`saveSingleUnitFitnessGoal`), mainline `Screen11_FitnessConfig.swift:32-100`, `Screen9B_LinkAccounts.swift` (Plaid presentation `:95-114`, `.linkChecking` `:203-211`, consent step `:252-296`, complete step `:32, 372, 478-484`, skip `:492-495`, success handler `:523-604`), `PlaidLinkView.swift:10-16`, `Screen6_Redirect.swift:141-224` (charity picker writes), `Charity.swift:13-19` (`Charity.curated`), `DonationService.swift:81`, `ConsequenceService.swift:125-156, 278, 294`. Seeds `Tithe/Debug/OnboardingSeed.swift`; fixtures `Tithe/Debug/ScreenFixtures.swift:37-90`; router `Tithe/Debug/DebugScreenRouter.swift:36-38, 102, 273-288, 491-511`. Register: FD-2 (resolved: one account), FD-12 (linkConsent CTA, open), FD-13 (charityPicker CTA, open), FD-23 (single-unit model, converted on mainline), plan 1 report items (`part2-plan1-report.md:263-279`), ship-check amount-clamp guard (`scripts/ship-check.sh:138-144`).

## 1 · Gap Audit Checklist

Severity: **blocks** (must land before the flag is shown to a person or before C7), **degrades**, **polish**.

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| G1 | Mainline carries the fitness model the Fitness nodes need | Mainline `ac4388f` (two-step `Screen11_FitnessConfig`, `FitnessGoalPolicy.range(for:)`, `saveSingleUnitFitnessGoal`, `CopyBank.FitnessConfig`) and `14a9256` (debt lifecycle) are not on `redesign-2026-09` (16 commits ahead; lane 171 ahead) | Wiring Fitness against the lane's old compound model would ship the prototype's illustrative 500 to 5,000 dial on the consequence path; mainline's own comment says the ruled band is 8,000 to 30,000 (`OnboardingStore.swift:72-77` on mainline) | blocks | this plan, Task 1 (merge) |
| G2 | Enter a branch from app selection | `nextScreen(after: .appSelection)` routes by `selectedMethod` (`OnboardingState.swift:706-765`); `RedesignPathMapping` bridges `TitheMethod` to the redesign path (`Integration/RedesignPathMapping.swift:6-21`) | None | — | — |
| G3 | Amount, both paths | Redesign `AmountFutureScreen`/`AmountCauseScreen` exist with the spec copy ("Set your Tithe.", `$10` to `$200` step `$5`), fixture `redesignAmountInitialValue` (`ScreenFixtures.swift:37-47`); container renders shipped `Screen9_Amount` (`:83`), whose headline is "What's it worth?" | Not wired. The redesign clamp `RedesignAmountPolicy.clamped` (`BranchContentBlocks.swift:163-167`) is a second clamp beside `TitheAmountPolicy.clamp` (`OnboardingStore.swift:26-40`), the one `ConsequenceService.trigger` reads (`:125-156`) | blocks | this plan, Task 2 |
| G4 | Amount write path | Shipped writes `state.titheAmount = amount; state.advance()` (`Screen9_Amount.swift:133-134`); the store clamps on save and load (`OnboardingStore.swift:164-181`) | The redesign flow must write through the same property and never a raw `min(max(` literal; ship-check's guard covers only `ScheduleEditorView.swift` (`ship-check.sh:138-144`) | degrades | this plan, Task 2 (guard widened to `Tithe/Screens/Redesign/`) |
| G5 | Link flow, four nodes | Redesign screens exist for all four; container renders shipped `Screen9B_LinkAccounts` whole (`:85`). The shipped screen presents `PlaidLinkView` (`:95-114`) and its success handler calls `exchangePublicToken`, `createDwollaFundingSource`, `verifyAccountOwnership` per purpose (`:523-604`), all private to the view | The three Plaid-bound nodes cannot be wired live without either duplicating Dwolla/Plaid call logic in a second place or moving it out of a Dwolla-touching file. Both are money-path edits | blocks (the flag shows old chrome for four screens) | this plan: Task 5 (flow, seeded), Task 6 (live bridge as a PROPOSAL, founder converts) |
| G6 | "I'll do this later" on linkChoose / linkChecking | Shipped `skipButton` calls `state.advance()` (`:492-495`); spec says paywall with `linked = false` (`03-branches.md:44, 56`); shipped hides skip while a destination link verifies (`:470-474`) | Redesign screens have `secondaryAction`; nothing wires it | blocks | Task 5 |
| G7 | Plaid exit (member cancels the bank sheet) | Shipped `onExit` dismisses the sheet and stays on the step (`:111-113`); no error line | Redesign flow needs the same: stay, pill re-enabled, no new copy | blocks | Task 5 (state matrix §3) |
| G8 | Link token loading | Shipped shows `ProgressView` while `bankService.linkState == .loading` (`:193, 279, 411`) and presents the sheet on ready (`:206-211, 294-299`) | Redesign pill has no in-flight state for this flow | degrades | Task 5 (pill disabled while requesting, same as plan 1b) |
| G9 | linkComplete commitment | Shipped `.complete` step requires a toggle (`hasCommitted`, `:32, 372, 478`) and records consent through `bankService.recordConsent(type: "commitment", …)` before advancing (`:483-484`). Prototype draws a static "Agreed" row (`03-branches.md:86-94`; `LinkCompleteScreen.swift:23-98`) | Two designs for the same moment; the shipped one is counsel-adjacent (a recorded consent) | blocks | ruling B4 below; Task 5 |
| G10 | linkConsent CTA string | Redesign renders the frame's "Link financial account"; shipped `CopyBank.WitnessConsent.cta` is "Link savings or brokerage account" (`CopyBank.swift:1823`), counsel-locked | FD-12, open | blocks launch, not this plan | **Founder** (carried) |
| G11 | Return to link flow after an earlier link | Shipped restores the step from `state.linkedAccount` / `linkedDestinationAccount` (`:88-93`) | Redesign flow must start at the same step for the same facts | degrades | Task 5 |
| G12 | Fitness goal and target | Redesign `FitGoalScreen`, `FitTargetScreen` exist; `FitTargetScreen` hardcodes 500 / 5,000 / 250 (`:99-102`); `RedesignFitnessUnit` raw values differ from `FitnessGoalType` (`.calories` vs `.activeCalories`, …); container renders shipped `Screen11_FitnessConfig` (`:87`) | Not wired; no unit mapping; dial band must come from `FitnessGoalPolicy` (G1) | blocks | Task 3 |
| G13 | Fitness write path | Mainline writes `OnboardingStore().saveSingleUnitFitnessGoal(type:target:)` then advances (`Screen11_FitnessConfig.swift:268` on mainline) | Redesign flow must write through the same call | blocks | Task 3 |
| G14 | Fitness reference versus policy | Reference `fitTarget.png` shows 1,500 of 500 to 5,000; the live dial reads 8,000 to 30,000 for steps | The seeded route cannot be byte-identical to the fixture route at policy values | degrades (Debug capture only) | ruling B3; Task 3 (DEBUG dial override) |
| G15 | Charity picker | Redesign `CharityPickerScreen` exists with `RedesignCause` (five spec names); CTA inert until a pick (`:73`); container renders shipped `Screen9C_CharityPicker` (`:92`), which writes `state.selectedCharity` AND `donationService.selectCharity` (`Screen6_Redirect.swift:213-215`) | Not wired; `Charity.curated` (`Charity.swift:13-19`) shares two of five names with the spec; three spec causes have no every.org slug | blocks | Task 4 (ruling B5) and **Founder** (FD-24, carried) |
| G16 | Charity CTA reference contradiction | Build follows the written inert rule; reference showed a live CTA; later fix-round recorded 0 differing pixels for the node | FD-13 remains open in the register though the pixels agree | polish | **Founder** (carried) |
| G17 | Back from the first branch screen | Spec: returns to `appSelection` (`03-branches.md` acceptance). Shipped screens call `state.goBack()` (`Screen9B_LinkAccounts.swift:53`) | Redesign flows must call `state.goBack()` from their first step and step back internally otherwise | blocks | Tasks 2 to 5 |
| G18 | Fork back path | `ForkScreen` has no back (plan 1 R1) | Outside this section | polish | Designer / Founder (C6, carried) |
| G19 | Seeds | `-titheSeedOnboarding amount|linkAccounts|fitnessConfig|charityPicker` and `-titheSeedMethod` exist (`OnboardingSeed.swift:16-26`); nothing lands a specific link or fitness sub-step | Sub-step seeds missing | degrades (Debug) | Tasks 3, 5 |
| G20 | Visual residuals on record | `amountFuture` 3.93%, `amountCause` 3.96%, `fitTarget` 3.56%, `linkChoose` 2.84%, `linkConsent` 4.27% over the 2.5% text gate; `linkChecking` 1.71%, `linkComplete` 1.57%, `fitGoal` 2.02%, `charityPicker` 0.00% pass (`registration-round-report.md`, `attribution-register.md`) | Attributed residuals from the screen-build phase, unchanged by wiring | degrades | recorded; not this plan's scope to re-tune (FD-16 precedent) |

**Rulings this plan makes (recorded here; the founder can reverse them):**

- **B1 (G3, one amount screen, two headlines).** The container's `.amount` case renders `RedesignAmountFlow`, which picks `AmountFutureScreen` or `AmountCauseScreen` by `RedesignPathMapping` from `state.selectedMethod`, seeds the value from `state.titheAmount`, and on Continue writes `state.titheAmount` then `state.advance()`. `RedesignAmountPolicy.clamped` becomes a call-through to `TitheAmountPolicy.clamp`, and the redesign screens' bounds are read from `TitheAmountPolicy.floor/cap`, so one clamp exists. Cost if wrong: one call-through to revert.
- **B2 (G5, the link flow and the money path).** The four link nodes are wired as `RedesignLinkFlow` over a `LinkAccountsBridge` protocol (link-token request, Plaid presentation, success handling, skip, consent record). This plan ships the DEBUG seeded bridge and the flow model with tests, so every link node renders and captures through the real container on a seeded launch. The LIVE bridge, which must move `Screen9B_LinkAccounts`'s private success handler into a shared conformer and flip the container from the shipped screen to the redesign flow, is money-path (Dwolla funding source, Plaid token exchange) and is staged as a proposal with a patch cut on a throwaway branch (Task 6); the founder converts it, as with FD-22 and FD-23. Until conversion the flagged build shows the shipped link screens. Cost if wrong: the container flip is one line either way.
- **B3 (G12, G14, the fitness dial).** The live dial reads `FitnessGoalPolicy.range/step/defaultTarget` for the mapped unit (founder-ruled bands), never the prototype's illustrative numbers; the fill fraction on the live route is `(value − floor) / (cap − floor)` so the dial reads empty at the floor. The fixture router keeps the prototype's 500 / 5,000 / 250 / 1,500 with the prototype's `value / max` fill so the reference gate keeps measuring layout. A DEBUG launch argument `-titheSeedFitnessDial <min>,<max>,<step>,<value>` overrides the live dial so the seeded route can be captured byte-identical to the fixture route; the report shows a live-route capture at policy values beside it and labels the difference. Cost if wrong: one override to delete.
- **B4 (G9, linkComplete).** The redesign `linkComplete` step keeps the prototype's static "Agreed" row as its VISUAL, and Continue records the same consent the shipped toggle records (`bankService.recordConsent(type: "commitment", text:)` with the shipped `commitmentText`) before advancing, through the bridge. The consent is therefore recorded on Continue rather than on a toggle; the member's affirmative act is the Continue tap under a row that reads "Agreed". This is counsel-adjacent and is listed for the founder (FD-25 candidate) with the recommendation to keep it; if the founder wants the toggle, the screen gains one row control and the model gains a `hasCommitted` gate. Cost if wrong: one toggle.
- **B5 (G15, the charity catalogue).** The picker renders whatever catalogue the flow is given: the live route renders `Charity.curated` (the shipped, money-moving list; names are data, not new copy) in the prototype's layout; the fixture route renders the spec's five names through `RedesignCause` so the reference gate holds; a DEBUG argument `-titheSeedCharityCatalogue spec` renders the spec names on the seeded route for byte-identity. On Continue the flow performs the shipped screen's two writes (`state.selectedCharity`, `donationService.selectCharity`) then advances. Which five causes ship, and the every.org slugs for any new ones, is the founder's (FD-24, carried). Cost if wrong: a catalogue swap.
- **B6 (G17, G6).** Back on a first branch screen calls `state.goBack()`; later steps step back internally. "I'll do this later" calls the bridge's `skip()`, which advances with `linked = false` exactly as the shipped `skipButton` does; the flow hides the later action while a destination link is verifying (shipped `:470-474`).

## 2 · Interaction models

### 2.1 Link flow (Future path): seeded now, live after the Task 6 conversion

Design decisions: the redesign screens are the only chrome the member sees; Plaid's own sheet is presented over them by the bridge, exactly as the shipped screen presents it; the pill is disabled from the tap until the bridge returns (token load, sheet, exchange); a Plaid exit returns the member to the same step with the pill enabled and no new copy; the later action advances to the paywall with nothing linked; Continue on `linkComplete` records the commitment consent and advances.

```mermaid
sequenceDiagram
    participant M as Member
    participant V as RedesignLinkFlow (view)
    participant F as RedesignLinkFlowModel
    participant B as LinkAccountsBridge
    participant P as PlaidLinkView (sheet)
    participant S as OnboardingState / OnboardingStore
    M->>V: Continue on linkChoose (Savings)
    V->>F: chooseDestination(.savings)
    F->>S: saveDestinationType(.savings)
    F-->>V: step = checking
    M->>V: Continue on linkChecking
    V->>F: linkSource()
    F->>F: isRequesting = true (pill disabled)
    F->>B: requestLink(purpose: source)
    B->>P: present sheet (token ready)
    alt success
        P-->>B: onSuccess(tokens, account)
        B->>B: exchange, funding source, verify (live conformer only)
        B-->>F: .linked(account)
        F->>S: linkedAccount = account
        F-->>V: step = consent, isRequesting = false
    else exit
        P-->>B: onExit
        B-->>F: .exited
        F-->>V: step unchanged, isRequesting = false
    end
    M->>V: Link financial account (linkConsent)
    V->>F: linkDestination()
    F->>B: requestLink(purpose: destination)
    B-->>F: .linked(destination)
    F-->>V: step = complete
    M->>V: Continue on linkComplete
    V->>F: complete()
    F->>B: recordCommitment()
    B-->>F: done
    F->>S: advance()
    Note over M,S: I'll do this later on choose or checking calls F.skip(), which calls B.skip() and S.advance() with nothing linked
```

```mermaid
stateDiagram-v2
    state "UI: RedesignLinkFlow" as UI {
        [*] --> choose
        choose --> checking : Continue (destination saved)
        choose --> [*] : Later (advance, linked = false)
        checking --> checkingRequesting : Continue (pill disabled)
        checkingRequesting --> checking : Plaid exit
        checkingRequesting --> consent : linked source
        checking --> [*] : Later
        consent --> consentRequesting : Link financial account
        consentRequesting --> consent : Plaid exit
        consentRequesting --> complete : linked destination
        consent --> [*] : Later (hidden while verifying)
        complete --> [*] : Continue (commitment recorded, advance)
        checking --> choose : Back
        consent --> checking : Back
        complete --> consent : Back
        choose --> appSelection : Back (state.goBack)
    }
    state "System: BankConnectionService" as SYS {
        idle --> loading : fetchLinkToken
        loading --> ready : token
        ready --> exchanging : onSuccess
        exchanging --> verified : funding source + ownership
        exchanging --> idle : error (stays on step)
        ready --> idle : onExit
    }
```

### 2.2 Fitness flow

Design decision: two internal steps under one `OnboardingScreen` case, as mainline's `Screen11_FitnessConfig` already does; the dial band is policy, the mapping is explicit, the write is the single-unit save.

```mermaid
stateDiagram-v2
    [*] --> fitGoal
    fitGoal --> fitTarget : Continue (unit chosen, dial = saved benchmark for the unit, else defaultTarget(unit))
    fitTarget --> fitGoal : Back
    fitGoal --> appSelection : Back (state.goBack)
    fitTarget --> paywall : Continue (saveSingleUnitFitnessGoal, advance)
```

### 2.3 Amount and charity

Single screens; no async work. Amount: value in `[floor, cap]` step 5, Continue writes `titheAmount` and advances, Back goes to `appSelection`. Charity: nothing preselected, pill inert until a pick, Continue performs the two shipped writes and advances, Back goes to `amount`.

## 3 · Component and state specification

**State matrix, link flow pill and later action.**

| State | Primary pill | Later action | Back |
|---|---|---|---|
| idle | enabled, `TitheColors.flowCream` fill per `TithePillButton` | visible on choose and checking | visible |
| requesting | disabled (`TitheOpacity.disabled`), same label | hidden | allowed; a stale outcome is discarded (Task 5 pin) |
| exited (after Plaid cancel) | enabled | visible | visible |
| verifying destination | disabled | hidden (shipped `:470-474`) | allowed; a stale outcome is discarded (Task 5 pin) |

**State matrix, fitness dial.** idle at the saved benchmark for the unit when one exists, else `defaultTarget(unit)` (mirror of `Screen11_FitnessConfig.hydrateFromStore`); at floor: minus stepper disabled; at cap: plus stepper disabled; fill `(value − floor)/(cap − floor)`; caption is the unit's label; no currency glyph anywhere (`03-branches.md:100`).

**State matrix, charity picker.** no selection: pill inert; selection: pill enabled; Continue disabled while the two writes run (synchronous today).

**Component hierarchy and tokens.** No new components. Every screen composes existing blocks: `TitheAmountBlock`, `TitheWeightedChoiceBlock`, hairline choices, `TithePillButton`, `TitheQuietAction`, the shared shell (gutter 24, `TitheSpacing`), typography roles through `.titheLineBox(.headlineBold)` and `TitheTypography`, colours through `TitheColors` only. The link flow's in-flight state reuses `TithePillButton(enabled:)` with `TitheOpacity.disabled`, the same treatment plan 1b used for the permissions pill.

**Interaction rules.** Dissolve only between internal steps (house animation rule, `Screen11_FitnessConfig.swift:58-60` on mainline). Back from a first step leaves the section. Later actions never appear on `fitGoal`, `fitTarget`, `amount`, `charityPicker`, `linkComplete`. Copy stays FINAL: every string on these screens already exists in the redesign screens' `Copy` enums, in `CopyBank.WitnessConsent`, or as catalogue data. No new member-facing strings anywhere in this plan.

**Carried, not settled (owner):** FD-12 linkConsent CTA (Founder) · FD-13 register hygiene (Founder) · FD-24 which five causes ship and their slugs (Founder, new) · FD-25 the linkComplete commitment act, Continue versus toggle (Founder, new, ruling B4 provisional) · C6 fork back path (Designer/Founder) · the live link bridge conversion (Founder, Task 6 proposal) · visual residuals G20 (recorded).

---

**Goal:** Wire the nine Branches nodes into the shipped onboarding state machine behind `REDESIGN_ENABLED`: amount (both paths), the fitness goal and target on the founder-ruled bands, the charity picker with the shipped writes, and the four link screens over a bridge, with the live Plaid bridge staged as a proposal; every node captured through the real container from a seed and byte-identical to its fixture capture.

**Architecture:** Mainline merged into the lane first. Then, per case: a thin `Redesign<Section>Flow` view the container renders, a `@MainActor ObservableObject` model where there is more than one step or an async request, a mapping enum where the redesign screens' enums differ from the shipped types, writes through the shipped store and state exactly as the shipped screens do, DEBUG seeds read by the flow (the plan 1b pattern), and pins with named mutants.

**Tech Stack:** SwiftUI / Swift 5 (iOS 17+), the shipped `OnboardingState`/`OnboardingStore`/`BankConnectionService`/`DonationService`, XCTest, `xcodebuild` + `xcrun xcresulttool`, the drop's Playwright tools.

**Spec:** The Gap Audit above (rulings B1 to B6); `$DROP/_claude_code/screens/03-branches.md`; `2026-09-07-integration-design.md` C4 and C5; founder rulings FD-2, FD-23, R3 (method order); shipped behaviour in `Screen9_Amount`, `Screen9B_LinkAccounts`, mainline `Screen11_FitnessConfig`, `Screen9C_CharityPicker`.

## Global Constraints

- Money-path HARD GATE (never modified): `Tithe/Services/SessionService.swift`, `Tithe/Services/ConsequenceService.swift`, `Tithe/Models/ConsequenceRecord.swift`, `Tithe/Views/FitnessExitDecisionView.swift`, `Tithe/Views/ConsequenceConfirmationView.swift`, anything Dwolla/Plaid/StoreKit/settlement: `Screen9B_LinkAccounts.swift`, `PlaidLinkView.swift`, `BankConnectionService.swift`, `DonationService.swift`, `WitnessConsentPrompt.swift`. `CopyBank.WitnessConsent` and the pledge untouchable. Task 6 edits Dwolla-touching files ONLY on the throwaway branch `proposal/link-accounts-live-bridge` and stages a patch; never on `redesign-2026-09`. Task 1's merge brings mainline's already-converted money-path commits across unchanged; the merge resolves conflicts in favour of mainline for every hard-gate file.
- Also untouched on the lane: `OnboardingState.swift` (no new `OnboardingScreen` case; ResequenceRoutingTests' spine arrays stay), `TitheDesignSystem.swift`, `CopyBank.swift` except as merged from mainline.
- No new `#if REDESIGN_ENABLED` site; Release behaviour byte-identical.
- Copy is FINAL. No new user-facing strings. Strings the section may render: the redesign screens' existing `Copy` literals, `CopyBank.WitnessConsent`, `CopyBank.FitnessConfig` (merged), catalogue names from `Charity.curated`. No banned words (failure, punishment, fine, streak, discipline, guilt, owed), "window", em dashes, exclamation points, emoji in anything new.
- No `ScreenFixtures` outside `Tithe/Debug/`; `OnboardingSeed` only under `#if DEBUG`; DEBUG overrides (`-titheSeedFitnessDial`, `-titheSeedCharityCatalogue`, `-titheSeedLink`) only under `#if DEBUG` (pinned by `ReleaseFixtureBoundaryPinTests`).
- Amount writes only through `state.titheAmount` (store clamps); never a `min(max(` literal in `Tithe/Screens/Redesign/`; ship-check's guard widened to that directory.
- Visual gate: for each of the nine nodes the seeded-route shot is byte-identical (`cmp`) to the fixture-route shot; compare.mjs percentages recorded per node and compared with the registration-round values (no node may get worse; the residuals in G20 are recorded, not re-tuned). Landmark-measure headline block and CTA gap on every node.
- Builds and tests FOREGROUND with timeouts; counts only from `xcrun xcresulttool get test-results summary --path <bundle>`; unique `-resultBundlePath` per run; never `CODE_SIGNING_ALLOWED=NO`; every pin has a named mutant, run, seen to fail, restored `shasum`-verified, with its own result bundle; floor `MIN_IOS_TESTS` (`scripts/ship-check.sh:74`, currently 1931) equals the measured total exactly after Task 1 and again at the end, one `chore(gate):` commit each, history lines in `scripts/ship-check-history.md`.
- Lane: worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09`; DerivedData `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a`; simulator `tithe-p2a-sim` `A4A9C095-2498-4583-8DB7-53A7713106F0`; bundle id `com.takeyourtithe.tithe`; `DROP=/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`; status-bar override per `$DROP/_claude_code/05-VISUAL-VERIFICATION.md` §2.
- Capture recipe: `xcrun simctl spawn "$UDID" defaults write group.com.takeyourtithe.tithe tithe.onboarding.isComplete -bool false; xcrun simctl launch --terminate-running-process "$UDID" com.takeyourtithe.tithe --args <ARGS>; sleep 4; xcrun simctl io "$UDID" screenshot --type=png "$DROP/build/shots/<node>.png"`.
- No designer-file edits in this plan. `$DROP` is read-only.
- ANY restricted git op (`reset --hard`, `checkout -- <tracked file you did not edit>`, `stash`, `clean`, `push`) = STOP and report BLOCKED. `git merge` in Task 1 is authorised (this plan). Every commit ends with `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.

---

## File structure

| file | responsibility |
|---|---|
| (merge) | mainline `ui-ux-audit-polish` into `redesign-2026-09` |
| `Tithe/Screens/Redesign/Integration/RedesignAmountFlow.swift` | picks the amount screen by path, seeds and writes `titheAmount` |
| `Tithe/Components/Redesign/BranchContentBlocks.swift` (`RedesignAmountPolicy`) | `clamped` calls `TitheAmountPolicy.clamp`; bounds from `TitheAmountPolicy` |
| `Tithe/Screens/Redesign/Integration/RedesignFitnessMapping.swift` | `RedesignFitnessUnit` ↔ `FitnessGoalType` |
| `Tithe/Screens/Redesign/Integration/RedesignFitnessFlowModel.swift`, `RedesignFitnessFlow.swift` | fitGoal → fitTarget, policy dial, single-unit save, DEBUG seed |
| `Tithe/Screens/Redesign/FitTargetScreen.swift` | dial bounds, step and fill mode become init parameters (fixture defaults unchanged) |
| `Tithe/Screens/Redesign/Integration/RedesignCharityFlow.swift` | catalogue provider, the two shipped writes, inert CTA |
| `Tithe/Screens/Redesign/CharityPickerScreen.swift` | renders `[CharityPickerRow]` (id, name) instead of the `RedesignCause` enum; fixture route maps `RedesignCause` to rows |
| `Tithe/Screens/Redesign/Integration/LinkAccountsBridge.swift` | protocol + `LinkOutcome`; DEBUG seeded conformer |
| `Tithe/Screens/Redesign/Integration/RedesignLinkFlowModel.swift`, `RedesignLinkFlow.swift` | four steps, requesting flag, skip, back, restore-from-facts |
| `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` | `.amount`, `.fitnessConfig`, `.charityPicker` render the flows; `.linkAccounts` renders the redesign flow ONLY on a DEBUG `-titheSeedLink` launch until Task 6 is converted |
| `Tithe/Debug/OnboardingSeed.swift`, `ScreenFixtures.swift`, `DebugScreenRouter.swift` | `-titheSeedFitness <fitGoal|fitTarget> [-titheSeedFitnessUnit u] [-titheSeedFitnessDial min,max,step,value]`, `-titheSeedCharityCatalogue spec`, `-titheSeedLink <choose|checking|consent|complete> [-titheSeedLinkOutcome linked|exited]` |
| `scripts/ship-check.sh` | floor; amount-clamp guard widened |
| `.planning/proposals/2026-09-10-link-accounts-live-bridge.{md,patch}` | Task 6 |
| Tests: `RedesignAmountFlowTests`, `RedesignFitnessMappingTests`, `RedesignFitnessFlowModelTests`, `RedesignCharityFlowTests`, `RedesignLinkFlowModelTests`, `LinkAccountsSeededBridgeTests`, `OnboardingSeedTests` (+), `ReleaseFixtureBoundaryPinTests` (+ tokens), `DebugScreenRouterPinTests` (count unchanged, 104) | pins |
| `.planning/redesign/part2-plan2-report.md` | nine-node table, walks, carried items, rulings |

---

### Task 1: Merge mainline into the lane (C4)

**Files:** the merge; `scripts/ship-check.sh:74`; `scripts/ship-check-history.md`.

- [ ] **Step 1: Merge.** From the lane: `git merge --no-ff ui-ux-audit-polish -m "merge(mainline): FD-22 debt lifecycle and FD-23 single-unit fitness model into the redesign lane (C4)"` (add the trailer). Expected conflicts (`integration-design.md` C4): `scripts/ship-check.sh` (take the lane's floor line; the measured total is set in Step 3), `scripts/ship-check-history.md` (keep both blocks, mainline's entries above the lane's), `Tithe.xcodeproj/project.pbxproj` (keep both sides' registrations), `Tithe/Utilities/CopyBank.swift` (keep both; `FitnessConfig` from mainline), `.planning/STATUS.md`, `FOUNDER-OPEN-DECISIONS.md`, `.continue-here.md` (take mainline). Every hard-gate file resolves to mainline's version. No `git checkout --`; resolve with `git show <ref>:<path>` and edits.
- [ ] **Step 2: Build and full suite (foreground).** Fix compile breaks only where the two lanes touched the same symbol (report each). Full suite; record total.
- [ ] **Step 3: Floor.** `MIN_IOS_TESTS` to the measured total; history line (lane `tithe-redesign-p2a`, "merge mainline C4"). Commit `chore(gate): bump iOS test floor 1931 -> <N> (mainline merge C4)`.
- [ ] **Step 4: Visual recheck.** Recapture all 104 nodes through the fixture router (the existing capture script under `$DROP/_claude_code/` or `scripts/`, foreground) and run `node compare.mjs` for all; the pass set and each percentage must equal the plan 1b closeout table (`part2-plan1b-report.md` §2 for the five permission nodes; `registration-round-report.md` and later fix-round tables for the rest). Record the before/after table in the task report. Any change is a finding, not a fix.
- [ ] **Step 5: Ship check.** `TITHE_SIM=tithe-p2a-sim bash scripts/ship-check.sh` exit 0.

**Produces:** `FitnessGoalPolicy.range/step/defaultTarget`, `OnboardingStore.saveSingleUnitFitnessGoal`, `CopyBank.FitnessConfig`, mainline `Screen11_FitnessConfig` on the lane.

---

### Task 2: Amount, both paths

**Files:** Create `Integration/RedesignAmountFlow.swift`; modify `BranchContentBlocks.swift` (`RedesignAmountPolicy`), `AmountFutureScreen.swift` (bounds from policy), container `.amount`, `scripts/ship-check.sh:138-144` (guard scope); tests `TitheTests/RedesignAmountFlowTests.swift`.

**Interfaces.** Produces `struct RedesignAmountFlow: View { init(onComplete: @escaping () -> Void, onBack: @escaping () -> Void) }` reading `@EnvironmentObject var state: OnboardingState`? No: per ruling Q2 (plan 1b), the flow takes what it needs through `init`: `init(path: RedesignOnboardingPath, initialValue: Double, onContinue: @escaping (Double) -> Void, onBack: @escaping () -> Void)`; the container passes `RedesignPathMapping.path(for: state.selectedMethod)`, `state.titheAmount`, `{ value in state.titheAmount = value; state.advance() }`, `{ state.goBack() }`. Pure function `static func screen(for path:) -> AmountScreenKind { .future | .cause }` (`.fitness` never reaches `.amount`; map it to `.future` and pin that the container never asks).

- [ ] **Step 1: Failing tests.** `test_pathPicksScreen` (future → future, philanthropy → cause), `test_clampedCallsThroughToTitheAmountPolicy` (`RedesignAmountPolicy.clamped(5, min:10, max:200) == TitheAmountPolicy.clamp(5)` and the same at 250), `test_boundsEqualPolicy` (`AmountFutureScreen` bounds == `TitheAmountPolicy.floor/cap`), `test_continueWritesThroughTheCallback` (recorder receives the clamped value).
- [ ] **Step 2: Implement.** `RedesignAmountPolicy.clamped` → `TitheAmountPolicy.clamp(value)` when `min == TitheAmountPolicy.floor && max == cap`, else the existing arithmetic (fitTarget still uses it with its own bounds); expose `RedesignAmountPolicy.titheBounds` from the policy; `AmountPickerScreen` reads those. Container `.amount` renders the flow.
- [ ] **Step 3: Guard.** Widen the ship-check grep to `Tithe/Screens/Redesign/` (same regex); run the guard locally and show it passes.
- [ ] **Step 4: Captures.** Fixture route (`-titheDebugScreen amountFuture` / `amountCause`) and seeded route (`-titheSeedOnboarding amount -titheSeedMethod future` / `cause`): `cmp` byte-identical; compare.mjs recorded (expect 3.93% / 3.96%, unchanged).
- [ ] **Step 5: Mutants.** (a) swap the path mapping (future → cause) kills `test_pathPicksScreen`; (b) restore the local arithmetic in `clamped` for the tithe bounds with a different cap kills `test_clampedCallsThrough…`. Commit `feat(redesign): amount node wired for Future and Philanthropy; one clamp (plan 2 Task 2)`.

---

### Task 3: Fitness goal and target

**Files:** Create `Integration/RedesignFitnessMapping.swift`, `RedesignFitnessFlowModel.swift`, `RedesignFitnessFlow.swift`; modify `FitTargetScreen.swift` (init gains `bounds: ClosedRange<Double>`, `step: Double`, `fillMode: .prototype | .policy`, defaults = today's values so the router and reference are unchanged), container `.fitnessConfig`, `OnboardingSeed.swift`, `ScreenFixtures.swift` (fixture states for the two nodes are already there; keep); tests `RedesignFitnessMappingTests.swift`, `RedesignFitnessFlowModelTests.swift`, `OnboardingSeedTests.swift` (+).

**Interfaces.** `enum RedesignFitnessMapping { static func goalType(for unit: RedesignFitnessUnit) -> FitnessGoalType; static func unit(for type: FitnessGoalType) -> RedesignFitnessUnit }` (steps↔steps, calories↔activeCalories, minutes↔exerciseMinutes, workouts↔specificWorkout). `struct FitnessFlowState { step: fitGoal|fitTarget; unit: RedesignFitnessUnit; target: Double; bounds; stepSize }`. `final class RedesignFitnessFlowModel: ObservableObject { init(initialUnit:, initialTarget:?, dialOverride: DialOverride?, save: @escaping (FitnessGoalType, Int) -> Void, onComplete:, onBack:) ; func chooseUnit(_:) ; func continueFromGoal() ; func setTarget(_:) ; func continueFromTarget() ; func back() }`. On `continueFromGoal`, `target = FitnessGoalPolicy.defaultTarget(for: mapped)` unless a saved benchmark exists for that unit (read through `OnboardingStore` the way mainline's `hydrateFromStore()` does, `Screen11_FitnessConfig.swift:78-91`). `continueFromTarget` calls `save(mapped, Int(target))` then `onComplete()`. Container: `RedesignFitnessFlow(onComplete: { state.advance() }, onBack: { state.goBack() }, store: OnboardingStore())` with `save = store.saveSingleUnitFitnessGoal(type:target:)`.

- [ ] **Step 1: Failing tests.** Mapping round-trip for all four; `test_targetDefaultsToPolicyFloor` (steps → 8,000; workouts → 1); `test_dialBoundsArePolicy` (steps 8,000...30,000 step 500; calories 100...1,500 step 50); `test_continueSavesSingleUnit` (recorder gets `.exerciseMinutes, 45`); `test_backFromTargetReturnsToGoalWithoutSaving`; `test_backFromGoalLeavesTheSection`; `test_dialOverrideOnlyInDebug` (the override type exists only under `#if DEBUG`; source-scan pin).
- [ ] **Step 2: Implement** per the interfaces. `FitTargetScreen` fill: `.prototype` keeps `fillMin: 0`; `.policy` passes `fillMin: bounds.lowerBound`. Never render a currency glyph (pin: source-scan of the two fitness screens for "$").
- [ ] **Step 3: Seeds.** `-titheSeedOnboarding fitnessConfig -titheSeedMethod wellbeing -titheSeedFitness fitTarget -titheSeedFitnessUnit steps -titheSeedFitnessDial 500,5000,250,1500` reproduces the fixture; parser pinned in `OnboardingSeedTests`.
- [ ] **Step 4: Captures.** `fitGoal` (seeded vs fixture, `cmp`), `fitTarget` (seeded with the dial override vs fixture, `cmp`), plus `fitTarget-live.png` at policy values (steps, 8,000) recorded in the report as the live dial. compare.mjs: expect 2.02% / 3.56%.
- [ ] **Step 5: Live walk (controller or implementer).** Real route on the simulator: choose Minutes, see 30 to 180 step 5, Continue, confirm `OnboardingStore` holds `.exerciseMinutes` and the target, and `activeMinutesEnabled == false`; screenshot each step.
- [ ] **Step 6: Mutants.** (a) swap two mapping cases kills the round-trip; (b) hardcode `defaultTarget` to 1,500 kills `test_targetDefaultsToPolicyFloor`; (c) save through `saveStepsBenchmark` regardless of unit kills `test_continueSavesSingleUnit`. Commit `feat(redesign): fitness goal and target wired on the founder-ruled bands (plan 2 Task 3)`.

---

### Task 4: Charity picker

**Files:** Create `Integration/RedesignCharityFlow.swift`; modify `CharityPickerScreen.swift` (rows model), `BranchContentBlocks.swift` (`RedesignCause` gains `var row: CharityPickerRow`), container `.charityPicker`, `OnboardingSeed.swift` (`-titheSeedCharityCatalogue spec`), `DebugScreenRouter.swift` (fixture route passes the spec rows); tests `RedesignCharityFlowTests.swift`.

**Interfaces.** `struct CharityPickerRow: Identifiable, Equatable { id: String; name: String }`. `CharityPickerScreen(rows: [CharityPickerRow], initialSelection: String?, primaryAction: (String) -> Void, backAction:)`; pill enabled iff a selection exists (existing rule). `RedesignCharityFlow(catalogue: [Charity], initialSelection: Charity?, onPick: @escaping (Charity) -> Void, onBack:)`; container passes `Charity.curated`, `state.selectedCharity`, `{ charity in state.selectedCharity = charity; donationService.selectCharity(charity); state.advance() }` (the two shipped writes in the shipped order, `Screen6_Redirect.swift:213-215`), `{ state.goBack() }`. Pure `static func rows(for catalogue: [Charity]) -> [CharityPickerRow]` (id = `everyOrgSlug`, name = `name`, catalogue order preserved).

- [ ] **Step 1: Failing tests.** `test_rowsPreserveCatalogueOrderAndSlugIds`; `test_noPreselectionAndPillInert` (view state); `test_pickPerformsBothWritesThenAdvances` (recorder order: state, service, advance); `test_specCatalogueOnlyInDebug` (source-scan).
- [ ] **Step 2: Implement.** Fixture route renders `RedesignCause.allCases.map(\.row)` (spec names) so the reference is unchanged; live route renders `Charity.curated`.
- [ ] **Step 3: Captures.** Fixture vs seeded (`-titheSeedOnboarding charityPicker -titheSeedMethod cause -titheSeedCharityCatalogue spec`): `cmp` byte-identical; plus `charityPicker-live.png` with the shipped catalogue names, recorded as the live list pending FD-24. compare.mjs: expect 0.00%.
- [ ] **Step 4: Mutants.** (a) drop the `donationService.selectCharity` write kills `test_pickPerformsBothWrites…`; (b) preselect the first row kills `test_noPreselection…`. Commit `feat(redesign): charity picker wired with the shipped catalogue and the two shipped writes (plan 2 Task 4)`.

---

### Task 5: Link flow over a bridge (seeded; live bridge in Task 6)

**Files:** Create `Integration/LinkAccountsBridge.swift`, `RedesignLinkFlowModel.swift`, `RedesignLinkFlow.swift`; modify container `.linkAccounts` (DEBUG: render the flow when `-titheSeedLink` is present, else the shipped screen), `OnboardingSeed.swift`, `LinkConsentScreen.swift` only if an `account:` is needed from state (it already takes one); tests `RedesignLinkFlowModelTests.swift`, `LinkAccountsSeededBridgeTests.swift`, `OnboardingSeedTests.swift` (+), `ReleaseFixtureBoundaryPinTests` (+ `-titheSeedLink` token).

**Interfaces.**
```swift
enum LinkPurpose { case source, destination }
enum LinkOutcome: Equatable { case linked(LinkedAccount), exited, failed }
protocol LinkAccountsBridge {
    func requestLink(purpose: LinkPurpose) async -> LinkOutcome   // presents Plaid in the live conformer
    func recordCommitment() async                                   // bankService.recordConsent(type: "commitment", …) live
    var isVerifyingDestination: Bool { get }                        // hides Later (shipped :470-474)
}
enum LinkStep: Equatable { case choose, checking, consent, complete }
struct LinkFlowState { step; destination: RedesignLinkDestination?; sourceAccount: LinkedAccount?; destinationAccount: LinkedAccount?; isRequesting: Bool }
@MainActor final class RedesignLinkFlowModel: ObservableObject {
    init(bridge: LinkAccountsBridge, initial: LinkFlowState, saveDestination: @escaping (DestinationType) -> Void,
         setLinked: @escaping (LinkPurpose, LinkedAccount) -> Void, onComplete: @escaping () -> Void, onBack: @escaping () -> Void)
    func chooseDestination(_ d: RedesignLinkDestination)   // saves DestinationType, step = checking
    func linkSource() async; func linkDestination() async  // requesting guard; stale-step guard after the await (plan 1b Q12 pattern)
    func skip()                                             // onComplete() with nothing linked; ignored while isRequesting or isVerifyingDestination
    func complete() async                                   // recordCommitment then onComplete
    func back()                                             // internal or onBack from choose
    static func initialStep(sourceLinked: Bool, destinationLinked: Bool) -> LinkStep   // shipped :88-93 rule
}
```
Seeded conformer (DEBUG): outcomes from `-titheSeedLinkOutcome linked|exited` with a fixture `LinkedAccount` (`ScreenFixtures`), `recordCommitment` a no-op, `isVerifyingDestination` false.

- [ ] **Step 1: Failing tests.** Happy path through all four steps with `linked` outcomes (recorder: saveDestination(.savings), setLinked(source), setLinked(destination), recordCommitment, onComplete); `test_exitStaysOnStepAndReenablesThePill`; `test_skipFromChooseAndCheckingCompletesWithNothingLinked`; `test_skipIgnoredWhileRequesting`; `test_staleOutcomeAfterBackIsDiscarded` (gated bridge, back mid-request); `test_initialStepFromFacts` (none → choose; source only → consent; both → complete); `test_backFromChooseLeavesTheSection`; `test_bridgeProtocolHasNoLiveConformerOnTheLane` (source-scan: no type on the lane calls `createDwollaFundingSource` outside `Screen9B_LinkAccounts.swift`).
- [ ] **Step 2: Implement** per the interfaces. `RedesignLinkFlow` renders `LinkChooseScreen`, `LinkCheckingScreen`, `LinkConsentScreen(account: state.sourceAccount)`, `LinkCompleteScreen` by step; pill `enabled: !isRequesting`; Later hidden while requesting or verifying.
- [ ] **Step 3: Container.** `.linkAccounts`: `#if DEBUG if let seed = OnboardingSeed.link(arguments:) { RedesignLinkFlow(seeded) } else #endif { Screen9B_LinkAccounts() }` with a bare `#else` shape that keeps Release identical (no new `REDESIGN_ENABLED` site; this is inside the existing one).
- [ ] **Step 4: Captures.** Four nodes, seeded (`-titheSeedOnboarding linkAccounts -titheSeedMethod future -titheSeedLink <step>`) vs fixture: `cmp` byte-identical; compare.mjs recorded (expect 2.84 / 1.71 / 4.27 / 1.57).
- [ ] **Step 5: Mutants.** (a) remove the stale-step guard kills `test_staleOutcome…`; (b) let `skip()` run while requesting kills `test_skipIgnored…`; (c) swap the `initialStep` rule kills `test_initialStepFromFacts`. Commit `feat(redesign): link flow model and seeded bridge; four link nodes capture through the container (plan 2 Task 5)`.

---

### Task 6: Live link bridge, staged as a proposal (money path; founder converts)

**Files (throwaway branch `proposal/link-accounts-live-bridge` cut from the lane's Task 5 head, in a separate worktree `.claude/worktrees/proposal-link`):** `Tithe/Screens/Screen9B_LinkAccounts.swift` (move the private success handler and token request into a shared conformer; the view keeps calling it), new `Tithe/Screens/Redesign/Integration/LinkAccountsLiveBridge.swift` (conforms to `LinkAccountsBridge` over `BankConnectionService` and `PlaidLinkView`, presenting the sheet from a `UIViewControllerRepresentable` host the flow owns), container flip (`.linkAccounts` → `RedesignLinkFlow(live)` under the flag), tests. On the lane: `.planning/proposals/2026-09-10-link-accounts-live-bridge.md` + `.patch` + reports.

- [ ] **Step 1: Write the proposal document** (what moves, why it is money-path, exact call sequence per purpose copied from `:523-604`, the container flip, tests, apply command).
- [ ] **Step 2: Cut the patch** on the throwaway branch: implement, run the focused classes and the full suite there, named mutants (shasum-verified), then `git diff <lane-head>..HEAD > .planning/proposals/2026-09-10-link-accounts-live-bridge.patch`; `git apply --check` against the lane passes.
- [ ] **Step 3: Commit the proposal files on the lane** (`docs(proposals): live link bridge for the redesign link flow, staged for founder conversion`). The lane's code is unchanged by this task.

---

### Task 7: Suite, floor, report, register

**Files:** `scripts/ship-check.sh:74`, `scripts/ship-check-history.md`, create `.planning/redesign/part2-plan2-report.md`, modify `.planning/FOUNDER-OPEN-DECISIONS.md` (FD-24 catalogue, FD-25 commitment act, both Open), `.planning/redesign/must-fix-before-c7.md` (add: link flow live bridge pending conversion), `.planning/STATUS.md` do-next.

- [ ] **Step 1:** full suite (foreground), floor to the exact total, history line, `chore(gate):` commit; ship check exit 0.
- [ ] **Step 2:** report: outcome; nine-node table (node · route · seeded args · cmp · compare.mjs % · registration-round % · pass/fail); live-route captures for fitTarget and charityPicker beside their fixture captures with the difference labelled; live walks; Gap Audit disposition G1 to G20; rulings B1 to B6 and every controller ruling verbatim; commits; carried items with owners. Prose rules as above. Commit `docs(redesign): Part 2 plan 2 report (Branches); register FD-24, FD-25; status`.

---

## Self-review

**Gap coverage.** G1 → T1. G3, G4 → T2. G12, G13, G14, G19 (fitness) → T3. G15 → T4 (+FD-24 carried). G5, G6, G7, G8, G9, G11, G19 (link) → T5 and T6. G17 → T2 to T5. G10, G16, G18, G20 carried with owners. G2 needs nothing.

**Placeholder scan.** Every task names its files, interfaces, tests, mutants and commit. The Task 6 patch is written on its own branch with the same discipline; its exact code is copied from the shipped handler, not invented.

**Type consistency.** `RedesignOnboardingPath` (existing), `RedesignPathMapping` (existing), `RedesignFitnessMapping`, `RedesignFitnessFlowModel`, `RedesignLinkFlowModel`, `LinkAccountsBridge`, `LinkOutcome`, `LinkStep`, `CharityPickerRow`, `RedesignAmountFlow` are named identically across tasks and the file table.

**Founder items surfaced with this plan.** FD-24 (which five causes ship, slugs), FD-25 (linkComplete commitment act), the Task 6 conversion, FD-12 and FD-13 still open, C6.
