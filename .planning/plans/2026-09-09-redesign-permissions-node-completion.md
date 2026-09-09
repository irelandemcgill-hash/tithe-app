# Redesign Integration — Part 2, Plan 1b: the permissions node, completed

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

This plan opens with the Gap Audit required of every plan from 2026-09-09 (`.planning/plans/_GAP-AUDIT-TEMPLATE.md`). The audit covers the whole flow the plan's screen sits in: the permissions node from its entry (sign-in) through its exit (app selection), every denial and cancel path, and the return path. The plan's tasks then follow, and every gap maps to a task or to a carried item with an owner.

---

# Gap Audit: the permissions flow

**Role and goal.** Principal UX and Systems Architect inspecting the redesign permissions node (`familyControls` in `OnboardingState`, rendered by `Tithe/Screens/Redesign/PermissionsScreen.swift` behind the Debug-only flag) against the complete end-to-end experience: arrive from sign-in, be asked for Screen Time, notifications and (on the Fitness path) Apple Health, see what was granted, set the terms, arrive at app selection. Every "exists" or "missing" claim below cites code or the prototype node.

**Sources.** Redesign screen `Tithe/Screens/Redesign/PermissionsScreen.swift` (529 lines). Container `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift:56-64`. Bridge `Tithe/Screens/Redesign/Integration/RedesignPermissionsBridge.swift:1-40`. Shipped sequence `Tithe/Screens/PermissionsSequenceView.swift` (`PermissionsSequence` rules `:65-131`, `connectedRows` `:193-208`, `deniedLine` `:114-123`, `primaryTapped` `:784-822`, `deniedAlert` `:737-759`, `isRequesting` guard `:793-795`). Copy bank `Tithe/Utilities/CopyBank.swift:940-990` (`Permissions`, `Done.stateOn/stateOff` `:987-988`) and `ScreenTimeFailure` (`:185-212`). Services `FocusAuthorizationService.swift:163,169,277` (`isAuthorized`, `lastFailure`, `requestAuthorization()`), `NotificationService.swift:64,104`, `HealthKitService.swift:137,203`. Prototype `$DROP/Tithe Permissions.dc.html` (denied alert markup `:119-127`, `STEPS` with per-step `denied` text `:141-172`, logic `:201-260`, done rows `:235-239`), spec row `$DROP/_claude_code/screens/02-onboarding.md:203-223`. Register: FD-10 (old permission rulings stand), R12/R13/R18/R21 (Part 2 plan 1 ledger), `must-fix-before-c7.md` items 1 to 6.

## 1 · Gap Audit Checklist

Severity: **blocks** (must land before the flag is shown to a person or before C7), **degrades** (works but misleads or costs the member), **polish**.

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| G1 | Enter the node from sign-in | Container renders `PermissionsScreen(primaryAction:)` at `.familyControls` (`RedesignOnboardingContainerView.swift:56-64`); `OnboardingState` advances sign-in → `.familyControls` (D14) | None | — | — |
| G2 | Step order | Screen walks `screenTime → notifications → health → done` unconditionally (`PermissionsScreen.swift:57-61, 392-396`). Shipped omits Health off the Fitness path (`PermissionsSequence.steps(includesFitness:)` `:78-84`); the bridge already no-ops the Health request off-path (R18, `RedesignPermissionsBridge.swift:36-39`) | The screen still SHOWS and walks a dead Health step for Future and Philanthropy members | blocks | this plan, Task 2/3 |
| G3 | Handoff to app selection | On `.done` the container calls `state.advance()` (`:56-64`); `nextScreen(after: .familyControls)` is `.appSelection` | None | — | — |
| G4 | Confirmation of what was granted (Done checklist) | Redesign rows are literals `On / Shield only / On` (`PermissionsScreen.swift:465-472`, `connectedList` `:318-345`). Shipped derives each row from the live grant facts (`connectedRows` `:193-208`, read at `:645-650`), and an off row never wears a check (I1) | The redesign tells a member who denied Screen Time that it is On. Honest-numbers violation | blocks | this plan, Task 2/3 |
| G5 | Denied state, any step | Prototype draws a denied alert that replaces the footnote (`Tithe Permissions.dc.html:119-127`) with per-step text (`:150, 160, 170`); shipped renders `deniedAlert` (`:737-759`) with settled strings via `deniedLine(for:)` (`:114-123`). Redesign screen has no denied state at all (no `denied` symbol in the file) | The member who denies sees nothing: no explanation, no recovery instruction | blocks | this plan, Task 2/3 |
| G6 | Screen Time denied: recovery | Screen advances on the tap regardless (`primaryAction(step); advance()` `:376`; R13). Shipped stays on the step, records the failure bucket, shows the line, and lets the member re-request (`:797-802`, `screenTimeFailure`). Spec row says "declining it lands on `gateScreenTime`" (`02-onboarding.md:219`); the prototype instead shows the inline denied text and stays (`:150`, `advance` resets `denied`) | Under the flag a member who denies proceeds to app selection, amount, link accounts and paywall before any gate (R21). Two design sources disagree on WHERE recovery happens | blocks | this plan, Task 3 (ruling below) |
| G7 | Notifications or Health denied: recovery | Shipped: denied line, Not now skips (`:805-812, 813-820, 837-839`). Prototype: same shape (`:160, 170`, secondary "Not now") | Redesign has no denied line; Not now already skips (`skip()` `:397`). Gap is G5's | blocks | with G5 |
| G8 | Request in flight | Shipped guards double taps with `isRequesting` (`:793-795`) and awaits the outcome before moving. Redesign fires `Task { await bridge.request(step) }` per tap and advances synchronously (`RedesignOnboardingContainerView.swift:62-64`) | Two taps = two OS requests; no disabled or in-flight state on the pill | degrades | this plan, Task 2/3 |
| G9 | App backgrounded during the OS sheet, then returns | `FocusAuthorizationService.checkAuthorization(isApproved:)` re-reads on scene-active (`:228-245`); Notification and Health services publish `isAuthorized` (`:64`, `:137`) | The redesign never reads those facts after the sheet, so the return path renders nothing new | blocks (same fix as G4/G5) | this plan, Task 3 |
| G10 | Back inside the node | Internal `goBack` between steps; hidden on step 1 (`:183, 398-401`); back from Done returns to the last step | None. Leaving the node backward is impossible by design (shipped D15: "nothing in its UI calls goBack() here", `OnboardingState.swift:810-814`); parity | — | — |
| G11 | Later / Not now | Later hidden on step 1 and Done (`showsLater` `:183`); Not now on steps 2 and 3 (`:445, 454`) | None (R12) | — | — |
| G12 | Visual verification of steps 2, 3, Done and any denied state | Only the `permissions` node (step 1) has a reference; steps 2, 3, Done and denied have none (`screen-index.json` carries one `permissions` entry). LW-1 (headline truncation on step 2) escaped every gate for exactly this reason | Four states of one screen are un-gated | blocks | this plan, Task 1 |
| G13 | Step 2 headline | "The shield arrives when you reach for the feed." truncates on device ("…reach for t…", live walk 2026-09-08). Head is `.frame(maxWidth: 320)` then `.titheLineBox(.headlineBold)` (`:187-196`); the modifier for this role sets `minHeight`, never a line limit (`TitheDesignSystem.swift:2069-2086`). Step 1 (two lines, no secondary) renders whole; step 2 (three lines plus a Not now) does not: the column exceeds 874pt and SwiftUI compresses the one flexible text | Headline cut mid-word | blocks | this plan, Task 4 |
| G14 | Copy sources disagree | The redesign step strings are the prototype's (`Copy` `:433-461`). The register-settled strings (FD-10, "old rulings stand") are different: `CopyBank.Permissions.ScreenTime.headline` "Protect the time you set aside.", `Notifications.headline` "Don't leave it to willpower.", `Done.headline` "That is everything Tithe needs.", `Done.footnote` says "Settings" not "profile" (A6). FD-10 also says the prototype is to be corrected to the register's strings and the reference regenerated; that has not happened | Two sources, one screen; counsel-adjacent strings involved | blocks launch, not this plan | **Founder** (carried) |
| G15 | Done row for Health when Health was never asked | Prototype always draws three rows (`:235-239`); shipped omits the Health row off the Fitness path (`:204-206`) | Design and register disagree; register is a founder ruling (flow board) | degrades | this plan follows the register; divergence recorded |
| G16 | Membership-revoked gate variant | `must-fix-before-c7.md` item 4 | No redesign surface | degrades | Designer (carried) |
| G17 | Real app-selection pick on device | `must-fix-before-c7.md` item 6 | Pending device QA | — | Founder (carried) |
| G18 | Simulator cannot grant Screen Time | Shipped forces `isAuthorized` under `TITHE_SESSION_PHASE` (`FocusAuthorizationService.swift:200-219`); the redesign has no equivalent for this node | Real-route walks stop at step 1 on a simulator once G6 is fixed | degrades (Debug only) | this plan, Task 3 (DEBUG outcome seed) |

**Rulings this plan makes (recorded here; the founder can reverse them):**
- **PR-1 (G6, where recovery happens).** Denial stays on the step with the inline denied alert and the primary pill re-requests, following the prototype (ground truth per 07-DECISIONS §1) and the shipped behaviour; the spec row's "lands on `gateScreenTime`" is read as the app-level catch (cover 1, Task 5 of plan 1), not as an in-node navigation. Cost if wrong: one extra tap for a member who wants Settings (the denied line names Settings).
- **PR-2 (G5, which denied strings).** The denied lines are the settled ones through `PermissionsSequence.deniedLine(for:)` (Screen Time bucketed via `CopyBank.ScreenTimeFailure`; Notifications and Health via `CopyBank.Permissions`), not the prototype's three lines, per FD-10 ("old rulings stand"). The prototype's lines are listed in G14 for the founder. Cost if wrong: three strings to swap.
- **PR-3 (G4, Done row states).** Granted rows keep the prototype's labels (`On`, `Shield only`, `On`); a not-granted row reads `CopyBank.Permissions.Done.stateOff` ("Off") with no check, as the shipped I1 rule requires; the Health row is omitted off the Fitness path (G15). Cost if wrong: one string and one row.
- **PR-4 (G12, references for the other states).** The designer's component gains two props (`startStep`, `startDenied`) so four more nodes render from the same source (`permissionsNotifications`, `permissionsHealth`, `permissionsDone`, `permissionsDenied`); `reference/` is backed up before regeneration (house rule from plan 1a). This is a designer-file edit and **needs the founder's yes with this plan**, as FD-19 did. Cost if wrong: four backups to restore.

## 2 · Interaction models for the async gaps (G5, G6, G7, G8, G9, G18)

**Design decision.** The screen stops owning the outcome. Today it advances on the tap; the OS sheet then appears over the next step, and a denial is invisible. The fix makes one request the unit of interaction: tap → pill enters `requesting` (disabled, same label, 0.55 opacity) → the bridge awaits the service → the service's own fact (`isAuthorized`, and for Screen Time `lastFailure`) decides → `granted` advances with the existing 420ms step transition; `denied` replaces the footnote with the alert (same fade), keeps the step, re-enables the pill for a re-request; Not now (steps 2, 3) skips as before. The Done checklist is derived from the same three facts at the moment Done is entered, never from literals. Off the Fitness path the sequence has no Health step at all. On a simulator, where Screen Time can never be granted, a DEBUG launch argument seeds outcomes so real-route walks and captures are possible; nothing seeds on device.

```mermaid
sequenceDiagram
    autonumber
    actor Member
    participant Screen as PermissionsScreen (pure view)
    participant Model as RedesignPermissionsFlowModel
    participant Bridge as RedesignPermissionsBridge
    participant Svc as Focus / Notification / HealthKit service
    participant OS as iOS permission sheet
    participant State as OnboardingState

    Member->>Screen: tap primary ("Connect Screen Time")
    Screen->>Model: tapPrimary()
    Model->>Model: guard not isRequesting, then isRequesting = true (pill disabled)
    Model->>Bridge: await request(.screenTime)
    Bridge->>Svc: await requestAuthorization()
    Svc->>OS: present sheet
    OS-->>Svc: allow / deny / cancel
    Svc-->>Svc: isAuthorized = fact, lastFailure = bucket (Screen Time)
    Bridge-->>Model: outcome (granted | denied(line))
    alt granted
        Model->>Model: isRequesting = false, step = next(step, includesHealth)
        Model-->>Screen: render next step (420ms fade + rise)
    else denied
        Model->>Model: isRequesting = false, deniedLine = line
        Model-->>Screen: footnote becomes the denied alert (same fade), pill re-enabled
        Member->>Screen: tap primary again (re-request) or Not now (steps 2, 3)
    end
    Member->>Screen: on Done, tap "Set The Terms"
    Screen->>Model: tapPrimary()
    Model->>State: advance(), which lands on .appSelection
```

```mermaid
stateDiagram-v2
    direction LR
    [*] --> screenTime

    state screenTime {
        [*] --> st_idle
        st_idle --> st_requesting : tap primary
        st_requesting --> st_idle : granted (Focus.isAuthorized == true)
        st_requesting --> st_denied : Focus.isAuthorized == false, lastFailure = bucket
        st_denied --> st_requesting : tap primary (re-request)
        note right of st_denied
            alert replaces the footnote,
            no Not now on this step
        end note
    }
    screenTime --> notifications : granted

    state notifications {
        [*] --> n_idle
        n_idle --> n_requesting : tap primary
        n_requesting --> n_idle : Notification.isAuthorized == true
        n_requesting --> n_denied : Notification.isAuthorized == false
        n_denied --> n_requesting : tap primary
    }
    notifications --> health : granted or Not now, includesHealth
    notifications --> done : granted or Not now, !includesHealth

    state health {
        [*] --> h_idle
        h_idle --> h_requesting : tap primary
        h_requesting --> h_idle : HealthKit.isAuthorized == true
        h_requesting --> h_denied : HealthKit.isAuthorized == false
        h_denied --> h_requesting : tap primary
    }
    health --> done : granted or Not now

    state done {
        [*] --> rows_derived
        note right of rows_derived
            rows = connectedRows(includesFitness,
            Focus.isAuthorized, Notification.isAuthorized,
            HealthKit.isAuthorized)
        end note
    }
    done --> [*] : Set The Terms, OnboardingState.advance()

    notifications --> screenTime : back
    health --> notifications : back
    done --> health : back (includesHealth)
    done --> notifications : back (!includesHealth)
```

System-state lanes in the machine: `FocusAuthorizationService.isAuthorized` and `lastFailure` (`:163, 169`) change only inside `requestAuthorization()` (`:277-320`) and `checkAuthorization(isApproved:)` on scene-active (`:228`); `NotificationService.isAuthorized` (`:64`) changes at `:108, 115`; `HealthKitService.isAuthorized` (`:137`) at `:196, 241`. The model reads them after each awaited request and again when Done is entered, so a grant made in Settings while the app was backgrounded is reflected on return.

## 3 · Component and state specification

**3.1 State matrix (PermissionsScreen, pure view, one input struct)**

| Component | idle | requesting | denied | granted → next | done |
|---|---|---|---|---|---|
| Primary pill | label per step, `TitheColors.skye` fill, `inkLightMode` ink, enabled | same label, `.disabled(true)`, opacity `TitheOpacity.soft` (0.66), no spinner (house rule: no loading spinners) | enabled again, same label | fades with the step (420ms) | `flowCreamDark` fill, `espressoDeep` ink, "Set The Terms" |
| Footnote | step footnote, `subtitleSmall`, `creamInk` at `TitheOpacity.faint` | unchanged | replaced by the denied alert | step footnote of the next step | Done footnote |
| Denied alert | hidden | hidden | visible: `RoundedRectangle(cornerRadius: 14, style: .continuous)` filled `TitheColors.rouge.opacity(0.18)`; padding 14 vertical, 17 horizontal; icon `exclamationmark.circle` 19pt in `TitheColors.rouge`, top-aligned; text `TitheTypography.bodySmall` with `.titheLineBox(.bodySmall)` in the shipped `PermissionsTheme.espresso.alertInk` (`#F0B4B4`, the prototype's `alertInk`); `role: alert` → `.accessibilityAddTraits(.isStaticText)` + `.accessibilityElement(children: .combine)` | hidden | hidden |
| Secondary "Not now" | steps 2, 3 only, `bodySmall`, `creamInk` at `faint`, 44pt tall | disabled with the pill | enabled | — | hidden |
| Later (chrome) | steps 2, 3 | unchanged | unchanged | — | hidden |
| Back (chrome) | hidden on step 1; 0.55 opacity elsewhere | unchanged | unchanged | — | visible |
| Device mock | per step | unchanged | unchanged | crossfades | replaced by the checklist |
| Checklist row | — | — | — | — | granted: check glyph `skye`, name `bodyMedium` full ink, state `On` / `Shield only`; not granted: `circle` glyph at `faint`, name at 0.55 opacity, state `Off` (`CopyBank.Permissions.Done.stateOff`); Health row present only when `includesHealth` |
| Headline | wraps to as many lines as the copy needs at max width 320; never truncates (`.fixedSize(horizontal: false, vertical: true)` after its line box) | | | | |

**3.2 Component hierarchy and tokens** (unchanged shell: ground `TitheColors.inkLightMode`, grain 0.16, content top 142, gutter 34, gap 30, bottom 40, `Metrics` `:473-523`)

```
ZStack
├─ ground + GrainLayer
├─ VStack(spacing: 30)                       // content column, top-anchored
│  ├─ head: VStack(spacing: 12)
│  │  ├─ Text(headline)  headlineBold 34, tracking RedesignTracking.headlineBold, statementInk, maxWidth 320, lineBox(.headlineBold), fixedSize(vertical)
│  │  └─ Text(sub)       bodyMedium, creamInk @ soft, maxWidth 202, lineBox(.bodyMedium)
│  ├─ deviceMock (steps 1–3)  |  connectedList (done)   204×330 / rows 58 high, hairline creamInk @ TitheOpacity.hairline
│  └─ bottomBlock: VStack(spacing: 14)
│     ├─ footnote  |  deniedAlert            (mutually exclusive, same slot, same fade)
│     ├─ primary pill 58 tall, Capsule, ctaLabel + RedesignTracking.ctaLabel
│     └─ secondary "Not now" 44 tall (steps 2, 3)
└─ chrome: back (left 16, top 64, 48×48) · Later (right 16, top 64, 48 tall, arrow-right 17)
```

**3.3 Interaction rules**
- Navigation triggers: primary → request → granted advances; Not now / Later → skip (steps 2, 3); back → previous step (hidden on step 1); Done primary → `OnboardingState.advance()` (the container's `onComplete`).
- Animation: every step change and the footnote ↔ alert swap use `TitheAnimation.motion(.easeOut(duration: 0.42), reduceMotion:)` (`Metrics.stepDuration`, the existing M-1 fix); entry rise 10pt; no other motion.
- Double tap: ignored while `requesting` (pill disabled and the model guards).
- Backgrounded during the sheet: the awaited request returns on the service's own thread; the model reads the fact after the await; on Done entry it reads all three again.
- Sequence off the Fitness path: `screenTime → notifications → done`; Health never appears; the checklist has two rows.
- Simulator: a DEBUG launch argument seeds outcomes for captures and walks; on device nothing is seeded and Screen Time cannot be bypassed.
- Copy: no new strings. Denied lines and `Off` come from the settled copy bank through the shipped functions.

**Carried, not settled (owner):** G14 copy contradiction (Founder; counsel-adjacent; FD-10 said the prototype is to be corrected) · G16 revoked-gate variant (Designer) · G17 device pick (Founder) · the spec row's "lands on gateScreenTime" wording versus PR-1 (Designer/Founder, one line in `02-onboarding.md`).

---

# Implementation Plan

**Goal:** Make the redesign permissions node truthful and recoverable: real grant facts drive the sequence, the denied state, and the Done checklist; Health appears only on the Fitness path; the step 2 headline renders whole; and every state of the screen has a reference and a seeded capture.

**Architecture:** Mirror the app-selection pattern from plan 1a. `PermissionsScreen` becomes a pure view over one `PermissionsScreenState` value with three action closures. A new `RedesignPermissionsFlowModel` (`@MainActor ObservableObject` in `Integration/`) owns the step, the in-flight flag, the denied line, and the derived checklist rows, and calls the existing bridge, extended to return outcomes read from the services' own facts. `RedesignPermissionsFlow` is the thin view the container renders. The designer's prototype component gains two props so four more states render as reference nodes; the fixture router renders those states from fixtures; a DEBUG seed reproduces them through the real route.

**Tech Stack:** SwiftUI / Swift 5 (iOS 17+), FamilyControls / UserNotifications / HealthKit through the existing services, XCTest, `xcodebuild` + `xcrun xcresulttool`, the drop's Playwright tools.

**Spec:** The Gap Audit above (rulings PR-1 to PR-4); `must-fix-before-c7.md` items 1, 2, 3, 5; founder rulings FD-10 and R12/R13/R18/R21; prototype `Tithe Permissions.dc.html`; shipped rules in `PermissionsSequence` (`PermissionsSequenceView.swift:65-131, 193-208`).

## Global Constraints

- Money-path HARD GATE (never modified): `Tithe/Services/SessionService.swift`, `Tithe/Services/ConsequenceService.swift`, `Tithe/Models/ConsequenceRecord.swift`, `Tithe/Views/FitnessExitDecisionView.swift`, `Tithe/Views/ConsequenceConfirmationView.swift`, anything Dwolla/Plaid/StoreKit/settlement. Also untouched: the three services (`FocusAuthorizationService.swift`, `NotificationService.swift`, `HealthKitService.swift`), `PermissionsSequenceView.swift`, `CopyBank.swift`, `TitheDesignSystem.swift`.
- No new `#if REDESIGN_ENABLED` site; Release behaviour byte-identical (the node is reachable only behind Gate 1's flag).
- Copy is FINAL. No new user-facing strings. Strings the screen may render: its existing `Copy` literals (`PermissionsScreen.swift:433-472`), plus `CopyBank.Permissions.Done.stateOff` and the lines returned by `PermissionsSequence.deniedLine(for:)`. No banned words (failure, punishment, fine, streak, discipline, guilt, owed), "window", em dashes, exclamation points, emoji in anything new.
- No `ScreenFixtures` outside `Tithe/Debug/`; `OnboardingSeed` only under `#if DEBUG` (both pinned by `ReleaseFixtureBoundaryPinTests`).
- Visual gate: text tier ≤ 2.5% by `node compare.mjs <node>` for `permissions`, `permissionsNotifications`, `permissionsHealth`, `permissionsDone`, `permissionsDenied`; seeded-route shot byte-identical (`cmp`) to the fixture-route shot for each. Landmark-measure the headline block and the footnote/alert-to-pill gap on every node (a displaced line is invisible to the percentage).
- Builds and tests FOREGROUND with timeouts; counts only from `xcrun xcresulttool get test-results summary --path <bundle>`; unique `-resultBundlePath` per run; never `CODE_SIGNING_ALLOWED=NO`; every pin has a named mutant, run, seen to fail, restored `shasum`-verified; floor `MIN_IOS_TESTS` (`scripts/ship-check.sh:74`, currently 1915) equals the measured total exactly, one `chore(gate):` commit, history line in `scripts/ship-check-history.md`.
- Lane: worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09`; DerivedData `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a`; simulator `tithe-p2a-sim` `A4A9C095-2498-4583-8DB7-53A7713106F0`; bundle id `com.takeyourtithe.tithe`; `DROP=/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`; status-bar override per `$DROP/_claude_code/05-VISUAL-VERIFICATION.md` §2.
- Capture recipe: `xcrun simctl spawn "$UDID" defaults write group.com.takeyourtithe.tithe tithe.onboarding.isComplete -bool false; xcrun simctl launch --terminate-running-process "$UDID" com.takeyourtithe.tithe --args <ARGS>; sleep 4; xcrun simctl io "$UDID" screenshot --type=png "$DROP/build/shots/<node>.png"`.
- Designer files under `$DROP` are edited only as Task 1 specifies (PR-4, founder approval with this plan); every edited file gets a `.pre-plan1b.bak` beside it; `_claude_code/reference/` is copied to `_claude_code/reference.pre-plan1b/` before regeneration.
- ANY restricted git op (`reset --hard`, `checkout -- <tracked file you did not edit>`, `stash`, `clean`, `push`) = STOP and report BLOCKED. Every commit ends with `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.

---

## File structure

| file | responsibility |
|---|---|
| `$DROP/Tithe Permissions.dc.html` | gains `startStep` / `startDenied` props; no visual change |
| `$DROP/Flow - Onboarding.dc.html`, `Flow - All Flows.dc.html`, `_claude_code/screen-index.json`, `06-SCREEN-INDEX.md` | four new nodes, 100 → 104 |
| `$DROP/_claude_code/reference/permissions{Notifications,Health,Done,Denied}.png` | new references |
| `Tithe/Screens/Redesign/PermissionsScreen.swift` | pure view over `PermissionsScreenState`; denied alert; headline never truncates |
| `Tithe/Screens/Redesign/Integration/RedesignPermissionsBridge.swift` | requests return `PermissionOutcome` read from the services' facts |
| `Tithe/Screens/Redesign/Integration/RedesignPermissionsFlowModel.swift` | step machine, in-flight guard, denied line, checklist rows (behaviour-tested) |
| `Tithe/Screens/Redesign/Integration/RedesignPermissionsFlow.swift` | thin view; DEBUG seed → initial state; renders the model |
| `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` (`.familyControls`) | renders the flow with `includesHealth: state.selectedMethod == .wellbeing` |
| `Tithe/Debug/DebugScreenRouter.swift`, `ScreenFixtures.swift`, `OnboardingSeed.swift` | fixture states for five nodes; `-titheSeedPermissions <step> [denied] [grants=st,no,he]` |
| `TitheTests/PermissionsScreenPinTests.swift`, `RedesignPermissionsFlowModelTests.swift`, `RedesignPermissionsBridgeTests.swift` (+), `OnboardingSeedTests.swift` (+), `DebugScreenRouterPinTests.swift` (100 → 104) | pins |
| `.planning/redesign/part2-plan1b-report.md` | five-node table, walks, carried items |

---

### Task 1: Four more reference nodes for the permissions states (designer files, PR-4)

**Files:**
- Modify: `$DROP/Tithe Permissions.dc.html` (`data-props` on the `<script data-dc-script …>` at `:140`; `state = { i: 0, denied: false, done: false }` at `:202`)
- Modify: `$DROP/Flow - Onboarding.dc.html`, `$DROP/Flow - All Flows.dc.html` (the `permissions` import and its `data-screen-label`), `$DROP/_claude_code/screen-index.json` (both lists carrying `"node": "permissions"`), `$DROP/_claude_code/06-SCREEN-INDEX.md`
- Regenerate: `$DROP/_claude_code/reference/permissionsNotifications.png`, `permissionsHealth.png`, `permissionsDone.png`, `permissionsDenied.png` (804×1750 each)

**Interfaces:**
- Produces: node ids `permissionsNotifications` (step 2, not denied), `permissionsHealth` (step 3), `permissionsDone` (done, three rows `On / Shield only / On` as the prototype draws), `permissionsDenied` (step 1 with the denied alert showing the prototype's own step-1 denied text). `permissions` (step 1) unchanged, byte-identical reference.

- [ ] **Step 1: Back up**

```bash
cd "$DROP" && cp -R _claude_code/reference _claude_code/reference.pre-plan1b && for f in "Tithe Permissions.dc.html" "Flow - Onboarding.dc.html" "Flow - All Flows.dc.html" _claude_code/screen-index.json _claude_code/06-SCREEN-INDEX.md; do cp "$f" "$f.pre-plan1b.bak"; done && shasum _claude_code/reference/permissions.png
```

- [ ] **Step 2: Two props on the component**

In `Tithe Permissions.dc.html`, add to the `data-props` JSON (keep the existing entries; the attribute is HTML-escaped, so quotes are `&quot;`):
```
&quot;startStep&quot;:{&quot;editor&quot;:&quot;enum&quot;,&quot;options&quot;:[&quot;screentime&quot;,&quot;notifications&quot;,&quot;health&quot;,&quot;done&quot;],&quot;default&quot;:&quot;screentime&quot;},
&quot;startDenied&quot;:{&quot;editor&quot;:&quot;boolean&quot;,&quot;default&quot;:false}
```
and replace `state = { i: 0, denied: false, done: false };` with:
```js
  state = (() => {
    const s = this.props.startStep ?? 'screentime';
    const i = { screentime: 0, notifications: 1, health: 2, done: 2 }[s] ?? 0;
    return { i, denied: !!this.props.startDenied && s !== 'done', done: s === 'done' };
  })();
```
(`this.props` is available at field-initializer time in this runtime exactly as `renderVals` reads it; if the class evaluates `state` before props are bound, move the same expression into a `constructor(props) { super(props); this.state = …; }` and say so in the report.) Rendering paths are otherwise untouched: the denied alert already keys off `state.denied` (`:119`), the done rows off `state.done` (`:229-247`).

- [ ] **Step 3: Four nodes in the flow files and the index**

Read how `Flow - Onboarding.dc.html` imports the permissions node (the `<dc-import name="Tithe Permissions" …>` inside the element carrying `data-screen-label` for `permissions`) and add four sibling imports with `start-step="notifications"`, `start-step="health"`, `start-step="done"`, and `start-step="screentime" start-denied="{{ true }}"` (kebab-case attrs become props), each wrapped in the same 402×874 frame with `data-screen-label` values `permissionsNotifications`, `permissionsHealth`, `permissionsDone`, `permissionsDenied`. Mirror in `Flow - All Flows.dc.html`. Add the four `{ "label": "Permissions, <state>", "node": "<id>" }` entries after `permissions` in both `screen-index.json` lists, and four rows after `permissions` in `06-SCREEN-INDEX.md` (`text tier; state of the permissions node, plan 1b`). `python3 -c "import json;json.load(open('$DROP/_claude_code/screen-index.json'))"` must pass.

- [ ] **Step 4: Regenerate and prove the rest unchanged**

```bash
cd "$DROP/_claude_code/tools" && node capture-references.mjs 2>&1 | tail -3
cd "$DROP/_claude_code" && diff <(cd reference.pre-plan1b && shasum *.png) <(cd reference && shasum *.png)
```
Expected: exactly four new lines (the new nodes) and NO changed lines (the tool proved deterministic within a session in plan 1a; `splash.png` is the known exception, note it if it differs). `sips -g pixelWidth -g pixelHeight reference/permissions*.png` → 804×1750 each. Open the four PNGs: step 2 headline on three lines, whole; step 3; Done with three rows; step 1 with the red-tinted alert replacing the footnote and no Not now.

- [ ] **Step 5: Designer note**

Append to `$DROP/_claude_code/07-DECISIONS.md` a dated entry: "2026-09-09 plan 1b: `Tithe Permissions` gained `startStep`/`startDenied` props; four state nodes added for verification; no visual change to `permissions`." No repo commit in this task (the drop is outside git); the report carries the paths and shasums.

---

### Task 2: `PermissionsScreen` becomes a pure view; denied alert; Health by path; headline never truncates

**Files:**
- Modify: `Tithe/Screens/Redesign/PermissionsScreen.swift` (struct `:52-63`, `body` `:65-117`, `chrome` `:118-182`, `head` `:187-205`, `connectedList` `:318-345`, `bottomBlock` `:346-374`, `primaryButton` `:375-390`, navigation `:392-402`, `Copy.connected` `:465-472`)
- Modify: `Tithe/Debug/ScreenFixtures.swift`, `Tithe/Debug/DebugScreenRouter.swift` (`ScreenNode` + render for five nodes), `TitheTests/DebugScreenRouterPinTests.swift` (100 → 104)
- Create: `TitheTests/PermissionsScreenPinTests.swift`

**Interfaces:**
- Produces:
```swift
enum PermissionsStep: Int, CaseIterable, Equatable { case screenTime, notifications, health, done }

struct PermissionsChecklistRow: Equatable {
    let name: String        // "Screen Time" | "Notifications" | "Apple Health" (existing Copy)
    let state: String       // "On" | "Shield only" | "Off"
    let granted: Bool
}

struct PermissionsScreenState: Equatable {
    var step: PermissionsStep = .screenTime
    var includesHealth: Bool = true
    var isRequesting: Bool = false
    var deniedLine: String? = nil
    var checklist: [PermissionsChecklistRow] = []
}

struct PermissionsScreen: View {
    var state: PermissionsScreenState = .init()
    var primaryAction: () -> Void = {}
    var secondaryAction: () -> Void = {}     // Not now (steps 2, 3) and Later
    var backAction: () -> Void = {}
    static func next(after step: PermissionsStep, includesHealth: Bool) -> PermissionsStep?   // pure
    static func previous(before step: PermissionsStep, includesHealth: Bool) -> PermissionsStep? // pure
}
```
`ScreenFixtures.permissionsChecklistAllGranted: [PermissionsChecklistRow]` (`On`, `Shield only`, `On`), `ScreenFixtures.permissionsDeniedLine` = the prototype's step-1 denied text, used ONLY by the fixture route for the `permissionsDenied` node so the capture matches the reference (Task 3's real route uses the settled line; the two differ and that is G14's item, not this plan's).

- [ ] **Step 1: Failing pins**

`TitheTests/PermissionsScreenPinTests.swift`:
```swift
import XCTest
@testable import Tithe

final class PermissionsScreenPinTests: XCTestCase {
    func test_sequenceSkipsHealthOffTheFitnessPath() {
        XCTAssertEqual(PermissionsScreen.next(after: .screenTime, includesHealth: false), .notifications)
        XCTAssertEqual(PermissionsScreen.next(after: .notifications, includesHealth: false), .done)
        XCTAssertEqual(PermissionsScreen.next(after: .notifications, includesHealth: true), .health)
        XCTAssertEqual(PermissionsScreen.next(after: .health, includesHealth: true), .done)
        XCTAssertNil(PermissionsScreen.next(after: .done, includesHealth: true))
        XCTAssertEqual(PermissionsScreen.previous(before: .done, includesHealth: false), .notifications)
        XCTAssertEqual(PermissionsScreen.previous(before: .done, includesHealth: true), .health)
        XCTAssertNil(PermissionsScreen.previous(before: .screenTime, includesHealth: true))
    }

    func test_screenIsPureAndHasNoLiteralChecklist() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let s = try String(contentsOf: root.appendingPathComponent("Tithe/Screens/Redesign/PermissionsScreen.swift"), encoding: .utf8)
        XCTAssertFalse(s.contains("@State private var step"), "the step is an input now")
        XCTAssertFalse(s.contains("static let connected:"), "checklist rows are inputs, never literals")
        XCTAssertTrue(s.contains("fixedSize(horizontal: false, vertical: true)"), "the headline never truncates")
        XCTAssertTrue(s.contains("exclamationmark.circle"), "denied alert present")
        for banned in ["failure", "punishment", "fine", "streak", "discipline", "guilt", "owed", "window", "—", "!"] {
            let code = s.components(separatedBy: "\n").map { $0.components(separatedBy: "//").first ?? "" }.joined(separator: "\n")
            let literals = code.components(separatedBy: "\"").enumerated().filter { $0.offset % 2 == 1 }.map(\.element)
            XCTAssertFalse(literals.contains { $0.localizedCaseInsensitiveContains(banned) }, "banned token in a string literal: \(banned)")
        }
    }
}
```
Register (TitheTests target). RED (types missing).

- [ ] **Step 2: The screen**

Keep every visual constant in `Metrics` and every string in `Copy` (delete `Copy.connected` and `ConnectedRow`). Replace the struct head, navigation, and the parts named:
```swift
struct PermissionsScreen: View {
    var state: PermissionsScreenState = .init()
    var primaryAction: () -> Void = {}
    var secondaryAction: () -> Void = {}
    var backAction: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static func next(after step: PermissionsStep, includesHealth: Bool) -> PermissionsStep? {
        switch step {
        case .screenTime: return .notifications
        case .notifications: return includesHealth ? .health : .done
        case .health: return .done
        case .done: return nil
        }
    }
    static func previous(before step: PermissionsStep, includesHealth: Bool) -> PermissionsStep? {
        switch step {
        case .screenTime: return nil
        case .notifications: return .screenTime
        case .health: return .notifications
        case .done: return includesHealth ? .health : .notifications
        }
    }

    private var step: PermissionsStep { state.step }
    private var showsLater: Bool { step != .screenTime && step != .done }
    private var showsBack: Bool { step != .screenTime }
```
`body` keeps its structure (`head.id(step)`, `deviceMock` / `connectedList`, `bottomBlock`, `.animation(TitheAnimation.motion(.easeOut(duration: Metrics.stepDuration), reduceMotion: reduceMotion), value: step)`) and adds `.animation(same, value: state.deniedLine)`. Chrome: the back button calls `backAction`, Later calls `secondaryAction` (replacing the internal `goBack`/`advance` references; the internal `advance/skip/goBack` functions are deleted).

`head`: add `.fixedSize(horizontal: false, vertical: true)` immediately after `.titheLineBox(.headlineBold)` on the headline (the line-box doc at `TitheDesignSystem.swift:2058` says `.fixedSize` stops a smaller proposal from reading back as truncation; it must come after the line box).

`connectedList` iterates `state.checklist`:
```swift
    private var connectedList: some View {
        VStack(spacing: 0) {
            ForEach(state.checklist, id: \.name) { row in
                HStack(spacing: 13) {
                    Image(systemName: row.granted ? "checkmark" : "circle")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(row.granted ? TitheColors.skye : TitheColors.creamInk.opacity(TitheOpacity.faint))
                    Text(row.name)
                        .font(TitheTypography.bodyMedium)
                        .foregroundStyle(TitheColors.creamInk)
                        .opacity(row.granted ? 1 : 0.55)
                        .titheLineBox(.bodyMedium)
                    Spacer()
                    Text(row.state)
                        .font(.system(size: 12, weight: .medium))
                        .tracking(12 * 0.16)
                        .textCase(.uppercase)
                        .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                }
                .frame(height: 58)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(TitheColors.creamInk.opacity(TitheOpacity.hairline)).frame(height: 1)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
```
`bottomBlock`: the footnote slot shows `deniedAlert(line)` when `state.deniedLine != nil`, else the footnote:
```swift
    private func deniedAlert(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 11) {
            Image(systemName: "exclamationmark.circle")
                .font(.system(size: 19, weight: .regular))
                .foregroundStyle(TitheColors.rouge)
                .frame(width: 19, height: 19)
                .padding(.top, 1)
            Text(text)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(Metrics.alertInk)
                .titheLineBox(.bodySmall)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 17)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(TitheColors.rouge.opacity(Metrics.alertBgAlpha)))
        .accessibilityElement(children: .combine)
    }
```
with `Metrics.alertInk = Color(red: 240/255, green: 180/255, blue: 180/255) // #F0B4B4, prototype alertInk (THEME.espresso), same value the shipped PermissionsTheme.espresso.alertInk carries` and `Metrics.alertBgAlpha: Double = 0.18 // rgba(211,41,41,0.18)`. (Both are bespoke to this screen in the prototype; the design system has no token for them; cite `Tithe Permissions.dc.html:195`.)

`primaryButton`: `Button(action: primaryAction)`, `.disabled(state.isRequesting)`, `.opacity(state.isRequesting ? TitheOpacity.soft : 1)`; the secondary "Not now" button calls `secondaryAction` and is disabled while requesting.

- [ ] **Step 3: Fixtures and router**

`ScreenFixtures`:
```swift
    /// Plan 1b. The prototype's Done rows (Tithe Permissions.dc.html:235-239) and its own
    /// step-1 denied line (:150). The denied line is a FIXTURE ONLY: the real route renders the
    /// settled line from CopyBank through PermissionsSequence.deniedLine (FD-10, ruling PR-2).
    static let permissionsChecklistAllGranted: [PermissionsChecklistRow] = [
        .init(name: "Screen Time", state: "On", granted: true),
        .init(name: "Notifications", state: "Shield only", granted: true),
        .init(name: "Apple Health", state: "On", granted: true),
    ]
    static let permissionsDeniedLine = "Nothing is shielded without it. Open Settings, then Screen Time, and turn on access for Tithe."
```
Router: `ScreenNode` gains `permissionsNotifications, permissionsHealth, permissionsDone, permissionsDenied` (next to `permissions`, and in the spine-membership list where `permissions` is listed); renders:
```swift
        case .permissions:              PermissionsScreen(state: .init(step: .screenTime))
        case .permissionsNotifications: PermissionsScreen(state: .init(step: .notifications))
        case .permissionsHealth:        PermissionsScreen(state: .init(step: .health))
        case .permissionsDone:          PermissionsScreen(state: .init(step: .done, checklist: ScreenFixtures.permissionsChecklistAllGranted))
        case .permissionsDenied:        PermissionsScreen(state: .init(step: .screenTime, deniedLine: ScreenFixtures.permissionsDeniedLine))
```
`DebugScreenRouterPinTests` 100 → 104 with a dated note. The container's `.familyControls` case will not compile until Task 3; for this task's builds, change it minimally to `RedesignPermissionsFlowPlaceholder`? No: keep the build green by updating the container in THIS task to a temporary pure render `PermissionsScreen(state: .init(includesHealth: state.selectedMethod == .wellbeing), primaryAction: { state.advance() })` with a comment "Task 3 replaces", so the flag build still walks (without requests) between tasks; the fallback-parity pin is unaffected (`familyControls` is in the wired set).

- [ ] **Step 4: GREEN, both builds, five fixture captures**

Focused run of `PermissionsScreenPinTests`, `DebugScreenRouterPinTests`, `ReleaseFixtureBoundaryPinTests`. Debug and Release builds. Install; `shasum` the binary; capture `-titheScreen <node>` for the five nodes; `compare.mjs` each ≤ 2.5%; `permissions` must stay ≤ its previous 2.17%. Landmark-measure the headline block height on `permissionsNotifications` against the reference (three lines, whole) and the alert-to-pill gap on `permissionsDenied`. Iterate `Metrics` only.

- [ ] **Step 5: Mutants, commit**

(a) `next(after: .notifications, includesHealth: false)` returns `.health` → sequence test fails; (b) remove `fixedSize` on the headline → source pin fails and `permissionsNotifications` capture truncates again (record the %); (c) reintroduce a literal `static let connected:` → pin fails. Restore each `shasum`-verified.
```bash
git commit -m "feat(redesign): permissions screen as a pure view — state in, denied alert, Health by path, headline never truncates; five fixture nodes (plan 1b)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

---

### Task 3: `RedesignPermissionsFlowModel` and the outcome-returning bridge

**Files:**
- Modify: `Tithe/Screens/Redesign/Integration/RedesignPermissionsBridge.swift`, `TitheTests/RedesignPermissionsBridgeTests.swift`
- Create: `Tithe/Screens/Redesign/Integration/RedesignPermissionsFlowModel.swift`, `RedesignPermissionsFlow.swift`, `TitheTests/RedesignPermissionsFlowModelTests.swift`
- Modify: `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` (`.familyControls`), `Tithe/Debug/OnboardingSeed.swift`, `TitheTests/OnboardingSeedTests.swift`

**Interfaces:**
- Consumes: `PermissionsScreen(state:primaryAction:secondaryAction:backAction:)`, `PermissionsScreen.next/previous` (Task 2); `PermissionsSequence.deniedLine(for:)` and `.connectedRows(includesFitness:screenTimeGranted:notificationsGranted:healthVerified:)` (`PermissionsSequenceView.swift:114-123, 193-208`; `ConnectedRow` has `name`, `state`, `granted` `:167-179`); `FocusAuthorizationService.isAuthorized/lastFailure`, `NotificationService.shared.isAuthorized`, `HealthKitService.isAuthorized`; `FocusAuthorizationFailure` (`FocusAuthorizationService.swift:24`).
- Produces:
```swift
enum PermissionOutcome: Equatable { case granted; case denied(line: String) }

struct RedesignPermissionsBridge {
    var requestScreenTime: () async -> PermissionOutcome
    var requestNotifications: () async -> PermissionOutcome
    var requestHealth: () async -> PermissionOutcome
    @MainActor func request(_ step: PermissionsStep) async -> PermissionOutcome   // .done → .granted, no call
    static func live(focus: FocusAuthorizationService, notifications: NotificationService, health: HealthKitService, includesHealth: Bool) -> RedesignPermissionsBridge
}

@MainActor final class RedesignPermissionsFlowModel: ObservableObject {
    @Published private(set) var screen: PermissionsScreenState
    init(bridge: RedesignPermissionsBridge, includesHealth: Bool, facts: @escaping () -> (screenTime: Bool, notifications: Bool, health: Bool),
         initialStep: PermissionsStep = .screenTime, initialDeniedLine: String? = nil)
    func tapPrimary() async -> Bool      // true when the flow completed (Done tapped): the view then calls onComplete
    func skip()                          // Not now / Later: next step, denied cleared
    func back()
}
struct RedesignPermissionsFlow: View { var onComplete: () -> Void }   // reads the three services from the environment; builds bridge + model
OnboardingSeed.permissions(arguments:) -> (step: PermissionsStep, denied: Bool, grants: (Bool, Bool, Bool))?
   // -titheSeedPermissions <screenTime|notifications|health|done> [-titheSeedPermissionsDenied] [-titheSeedPermissionsGrants 1,1,0]
```

- [ ] **Step 1: Failing tests**

`TitheTests/RedesignPermissionsBridgeTests.swift` (replace the recording test's shape; keep the includesHealth tests):
```swift
    func test_eachStepReturnsItsServicesOutcomeAndDoneRequestsNothing() async {
        var calls: [String] = []
        let bridge = RedesignPermissionsBridge(requestScreenTime: { calls.append("st"); return .denied(line: "x") },
                                               requestNotifications: { calls.append("no"); return .granted },
                                               requestHealth: { calls.append("he"); return .granted })
        let a = await bridge.request(.screenTime), b = await bridge.request(.notifications), c = await bridge.request(.health), d = await bridge.request(.done)
        XCTAssertEqual(a, .denied(line: "x")); XCTAssertEqual(b, .granted); XCTAssertEqual(c, .granted); XCTAssertEqual(d, .granted)
        XCTAssertEqual(calls, ["st", "no", "he"])
    }
```
`TitheTests/RedesignPermissionsFlowModelTests.swift`:
```swift
import XCTest
@testable import Tithe

@MainActor
final class RedesignPermissionsFlowModelTests: XCTestCase {
    private func model(st: PermissionOutcome = .granted, no: PermissionOutcome = .granted, he: PermissionOutcome = .granted,
                       includesHealth: Bool = true, facts: (Bool, Bool, Bool) = (true, true, true), calls: UnsafeMutablePointer<[String]>? = nil) -> RedesignPermissionsFlowModel {
        let bridge = RedesignPermissionsBridge(requestScreenTime: { calls?.pointee.append("st"); return st },
                                               requestNotifications: { calls?.pointee.append("no"); return no },
                                               requestHealth: { calls?.pointee.append("he"); return he })
        return RedesignPermissionsFlowModel(bridge: bridge, includesHealth: includesHealth, facts: { facts })
    }

    func test_grantedWalksScreenTimeNotificationsHealthDone() async {
        let m = model()
        XCTAssertEqual(m.screen.step, .screenTime)
        _ = await m.tapPrimary(); XCTAssertEqual(m.screen.step, .notifications)
        _ = await m.tapPrimary(); XCTAssertEqual(m.screen.step, .health)
        _ = await m.tapPrimary(); XCTAssertEqual(m.screen.step, .done)
        XCTAssertEqual(m.screen.checklist.map(\.state), ["On", "Shield only", "On"])
        let completed = await m.tapPrimary(); XCTAssertTrue(completed)
    }

    func test_offTheFitnessPathHealthIsNeverAskedAndHasNoRow() async {
        var calls: [String] = []
        let m = withUnsafeMutablePointer(to: &calls) { model(includesHealth: false, facts: (true, true, false), calls: $0) }
        _ = await m.tapPrimary(); _ = await m.tapPrimary()
        XCTAssertEqual(m.screen.step, .done)
        XCTAssertEqual(calls, ["st", "no"])
        XCTAssertEqual(m.screen.checklist.map(\.name), ["Screen Time", "Notifications"])
    }

    func test_screenTimeDenialStaysOnTheStepWithTheLineThenRetries() async {
        var st: PermissionOutcome = .denied(line: "denied line")
        let bridge = RedesignPermissionsBridge(requestScreenTime: { st }, requestNotifications: { .granted }, requestHealth: { .granted })
        let m = RedesignPermissionsFlowModel(bridge: bridge, includesHealth: true, facts: { (false, false, false) })
        _ = await m.tapPrimary()
        XCTAssertEqual(m.screen.step, .screenTime)
        XCTAssertEqual(m.screen.deniedLine, "denied line")
        XCTAssertFalse(m.screen.isRequesting)
        st = .granted
        _ = await m.tapPrimary()
        XCTAssertEqual(m.screen.step, .notifications)
        XCTAssertNil(m.screen.deniedLine, "a grant clears the line")
    }

    func test_notNowSkipsADeniedStepAndDoneRowReadsOff() async {
        let m = model(no: .denied(line: "no line"), includesHealth: false, facts: (true, false, false))
        _ = await m.tapPrimary()               // screen time granted
        _ = await m.tapPrimary()               // notifications denied
        XCTAssertEqual(m.screen.deniedLine, "no line")
        m.skip()
        XCTAssertEqual(m.screen.step, .done)
        XCTAssertEqual(m.screen.checklist.map(\.state), ["On", "Off"])
        XCTAssertEqual(m.screen.checklist.map(\.granted), [true, false])
    }

    func test_secondTapWhileRequestingIsIgnored() async {
        var calls: [String] = []
        let gate = AsyncStream<Void>.makeStream()
        let bridge = RedesignPermissionsBridge(requestScreenTime: { calls.append("st"); for await _ in gate.stream { break }; return .granted },
                                               requestNotifications: { .granted }, requestHealth: { .granted })
        let m = RedesignPermissionsFlowModel(bridge: bridge, includesHealth: true, facts: { (true, true, true) })
        let first = Task { await m.tapPrimary() }
        try? await Task.sleep(nanoseconds: 20_000_000)
        XCTAssertTrue(m.screen.isRequesting)
        _ = await m.tapPrimary()               // ignored
        gate.continuation.yield(()); gate.continuation.finish()
        _ = await first.value
        XCTAssertEqual(calls, ["st"])
        XCTAssertEqual(m.screen.step, .notifications)
    }

    func test_backFollowsTheSequence() async {
        let m = model(includesHealth: false)
        _ = await m.tapPrimary(); _ = await m.tapPrimary()   // done
        m.back(); XCTAssertEqual(m.screen.step, .notifications)
        m.back(); XCTAssertEqual(m.screen.step, .screenTime)
        m.back(); XCTAssertEqual(m.screen.step, .screenTime, "no back from step 1")
    }

    func test_seededInitialStateRendersWithoutRequesting() {
        let m = RedesignPermissionsFlowModel(bridge: .init(requestScreenTime: { .granted }, requestNotifications: { .granted }, requestHealth: { .granted }),
                                             includesHealth: true, facts: { (true, true, true) }, initialStep: .health, initialDeniedLine: "seeded")
        XCTAssertEqual(m.screen.step, .health); XCTAssertEqual(m.screen.deniedLine, "seeded")
    }
}
```
`OnboardingSeedTests`:
```swift
    func test_permissionsSeedParses() {
        let s = OnboardingSeed.permissions(arguments: ["x", "-titheSeedPermissions", "health", "-titheSeedPermissionsDenied", "-titheSeedPermissionsGrants", "1,0,1"])
        XCTAssertEqual(s?.step, .health); XCTAssertEqual(s?.denied, true)
        XCTAssertEqual(s.map { [$0.grants.0, $0.grants.1, $0.grants.2] }, [true, false, true])
        XCTAssertNil(OnboardingSeed.permissions(arguments: ["x"]))
        XCTAssertNil(OnboardingSeed.permissions(arguments: ["x", "-titheSeedPermissions", "sleep"]))
    }
```
RED.

- [ ] **Step 2: Bridge**

```swift
enum PermissionOutcome: Equatable { case granted; case denied(line: String) }

struct RedesignPermissionsBridge {
    var requestScreenTime: () async -> PermissionOutcome
    var requestNotifications: () async -> PermissionOutcome
    var requestHealth: () async -> PermissionOutcome

    @MainActor
    func request(_ step: PermissionsStep) async -> PermissionOutcome {
        switch step {
        case .screenTime: return await requestScreenTime()
        case .notifications: return await requestNotifications()
        case .health: return await requestHealth()
        case .done: return .granted
        }
    }

    /// Production wiring: the same calls PermissionsSequenceView.primaryTapped makes (:797-820),
    /// with the outcome read from each service's own fact afterwards, and the denied line from
    /// PermissionsSequence.deniedLine (FD-10, ruling PR-2). Off the Fitness path Health is never
    /// requested (R18) and reports granted so the sequence moves on.
    static func live(focus: FocusAuthorizationService, notifications: NotificationService, health: HealthKitService, includesHealth: Bool) -> RedesignPermissionsBridge {
        RedesignPermissionsBridge(
            requestScreenTime: { @MainActor in
                await focus.requestAuthorization()
                return focus.isAuthorized ? .granted : .denied(line: PermissionsSequence.deniedLine(for: .screenTime(focus.lastFailure ?? .cancelled)))
            },
            requestNotifications: { @MainActor in
                await notifications.requestAuthorization()
                return notifications.isAuthorized ? .granted : .denied(line: PermissionsSequence.deniedLine(for: .notifications))
            },
            requestHealth: includesHealth ? { @MainActor in
                await health.requestAuthorization()
                return health.isAuthorized ? .granted : .denied(line: PermissionsSequence.deniedLine(for: .health))
            } : { .granted }
        )
    }
}
```
(Read `PermissionsSequence.Denial` at `:99-103` for the exact case shapes; `.screenTime(FocusAuthorizationFailure)`, `.notifications`, `.health`.)

- [ ] **Step 3: Model and flow view**

`RedesignPermissionsFlowModel.swift`:
```swift
@MainActor
final class RedesignPermissionsFlowModel: ObservableObject {
    @Published private(set) var screen: PermissionsScreenState
    private let bridge: RedesignPermissionsBridge
    private let facts: () -> (screenTime: Bool, notifications: Bool, health: Bool)

    init(bridge: RedesignPermissionsBridge, includesHealth: Bool,
         facts: @escaping () -> (screenTime: Bool, notifications: Bool, health: Bool),
         initialStep: PermissionsStep = .screenTime, initialDeniedLine: String? = nil) {
        self.bridge = bridge; self.facts = facts
        screen = .init(step: initialStep, includesHealth: includesHealth, isRequesting: false, deniedLine: initialDeniedLine, checklist: [])
        if initialStep == .done { screen.checklist = Self.rows(includesHealth: includesHealth, facts: facts()) }
    }

    /// Returns true when Done's primary was tapped (the flow is complete).
    func tapPrimary() async -> Bool {
        guard !screen.isRequesting else { return false }
        if screen.step == .done { return true }
        screen.isRequesting = true
        let outcome = await bridge.request(screen.step)
        screen.isRequesting = false
        switch outcome {
        case .granted: screen.deniedLine = nil; move(to: PermissionsScreen.next(after: screen.step, includesHealth: screen.includesHealth))
        case .denied(let line): screen.deniedLine = line
        }
        return false
    }

    func skip() { guard screen.step != .screenTime, screen.step != .done else { return }; screen.deniedLine = nil; move(to: PermissionsScreen.next(after: screen.step, includesHealth: screen.includesHealth)) }
    func back() { screen.deniedLine = nil; if let p = PermissionsScreen.previous(before: screen.step, includesHealth: screen.includesHealth) { screen.step = p } }

    private func move(to next: PermissionsStep?) {
        guard let next else { return }
        screen.step = next
        if next == .done { screen.checklist = Self.rows(includesHealth: screen.includesHealth, facts: facts()) }
    }

    /// Ruling PR-3: granted rows carry the prototype's labels; a not-granted row reads the settled Off.
    static func rows(includesHealth: Bool, facts: (screenTime: Bool, notifications: Bool, health: Bool)) -> [PermissionsChecklistRow] {
        let shipped = PermissionsSequence.connectedRows(includesFitness: includesHealth, screenTimeGranted: facts.screenTime,
                                                       notificationsGranted: facts.notifications, healthVerified: facts.health)
        return shipped.map { row in
            let onLabel = row.name == CopyBank.Permissions.Done.rowNotifications ? "Shield only" : "On"
            return PermissionsChecklistRow(name: row.name, state: row.granted ? onLabel : row.state, granted: row.granted)
        }
    }
}
```
(`"Shield only"` and `"On"` are the prototype's own Done strings, already literals in the screen today; move them to `PermissionsScreen.Copy` as `static let stateOn = "On"`, `static let stateShieldOnly = "Shield only"` and reference them, so no string is duplicated.)

`RedesignPermissionsFlow.swift`:
```swift
struct RedesignPermissionsFlow: View {
    var onComplete: () -> Void
    @EnvironmentObject private var focusAuthService: FocusAuthorizationService
    @EnvironmentObject private var healthKitService: HealthKitService
    @EnvironmentObject private var state: OnboardingState
    @StateObject private var model: RedesignPermissionsFlowModel

    init(onComplete: @escaping () -> Void, focus: FocusAuthorizationService, health: HealthKitService, includesHealth: Bool) {
        self.onComplete = onComplete
        let seed = Self.seed()
        let bridge = seed.map { Self.seededBridge($0) } ?? RedesignPermissionsBridge.live(focus: focus, notifications: NotificationService.shared, health: health, includesHealth: includesHealth)
        let facts: () -> (screenTime: Bool, notifications: Bool, health: Bool) = seed.map { s in { s.grants } } ?? { (focus.isAuthorized, NotificationService.shared.isAuthorized, health.isAuthorized) }
        _model = StateObject(wrappedValue: RedesignPermissionsFlowModel(bridge: bridge, includesHealth: includesHealth, facts: facts,
                                                                       initialStep: seed?.step ?? .screenTime,
                                                                       initialDeniedLine: seed?.denied == true ? ScreenFixtures.permissionsDeniedLine : nil))
    }
    var body: some View {
        PermissionsScreen(state: model.screen,
                          primaryAction: { Task { if await model.tapPrimary() { onComplete() } } },
                          secondaryAction: { model.skip() },
                          backAction: { model.back() })
    }
    // DEBUG seed: -titheSeedPermissions <step> [-titheSeedPermissionsDenied] [-titheSeedPermissionsGrants 1,1,0]
    // Grants seed BOTH the outcomes the bridge returns and the facts the Done rows read, so a
    // simulator (which never grants Screen Time) can walk and capture every state. Nothing on device.
    private static func seed() -> (step: PermissionsStep, denied: Bool, grants: (Bool, Bool, Bool))? {
        #if DEBUG
        return OnboardingSeed.permissions(arguments: ProcessInfo.processInfo.arguments)
        #else
        return nil
        #endif
    }
    private static func seededBridge(_ s: (step: PermissionsStep, denied: Bool, grants: (Bool, Bool, Bool))) -> RedesignPermissionsBridge {
        .init(requestScreenTime: { s.grants.0 ? .granted : .denied(line: ScreenFixtures.permissionsDeniedLine) },
              requestNotifications: { s.grants.1 ? .granted : .denied(line: PermissionsSequence.deniedLine(for: .notifications)) },
              requestHealth: { s.grants.2 ? .granted : .denied(line: PermissionsSequence.deniedLine(for: .health)) })
    }
}
```
`ScreenFixtures.permissionsDeniedLine` is referenced only inside `seed()`'s `#if DEBUG` consumers: wrap `seededBridge` and the `initialDeniedLine` expression in `#if DEBUG` so Release never names `ScreenFixtures` (the boundary pin sweeps it). The seeded bridge on a denied seed returns the prototype line so the seeded `permissionsDenied` shot equals the fixture shot; a real denial on device shows the settled line (PR-2; recorded in the report as the one place fixture and real route differ by design).

Container:
```swift
            case .familyControls:
                RedesignPermissionsFlow(onComplete: { state.advance() }, focus: focusAuthService, health: healthKitService,
                                        includesHealth: state.selectedMethod == .wellbeing)
```
`OnboardingSeed.permissions(arguments:)` in the existing `#if DEBUG` file, in the same style as the other parsers.

- [ ] **Step 4: GREEN, builds, seeded captures, live walk**

Focused runs (four test files); Debug and Release builds. Seeded captures byte-identical to the fixture shots: `permissions` ← `-titheSeedOnboarding familyControls`; `permissionsNotifications` ← `… -titheSeedPermissions notifications`; `permissionsHealth` ← `… -titheSeedPermissions health`; `permissionsDone` ← `… -titheSeedPermissions done -titheSeedPermissionsGrants 1,1,1` with `-titheSeedMethod wellbeing` (three rows); `permissionsDenied` ← `… -titheSeedPermissions screenTime -titheSeedPermissionsDenied`. Also capture (no reference; report only) `permissionsDone` on `-titheSeedMethod future` (two rows) and with `-titheSeedPermissionsGrants 0,0,0` (Off rows, circle glyphs). Live walk, controller-driven on the simulator with the seed `-titheSeedOnboarding familyControls -titheSeedPermissionsGrants 0,1,1`: tap Connect → the pill dims, the OS sheet appears, deny → the alert replaces the footnote and the step stays; tap again with grants `1,1,1` seeded on relaunch → advances; Not now on step 2 → step 3 → Done shows the rows → Set The Terms → app selection.

- [ ] **Step 5: Mutants, commit**

(a) model `move(to:)` skips `rows` on Done → checklist test fails; (b) `tapPrimary` drops the `isRequesting` guard → double-tap test fails; (c) bridge `.done` returns `.denied` → bridge test fails; (d) `skip()` allowed on `.screenTime` → notNow test (add an assertion that `skip()` on step 1 is a no-op) fails; (e) seed parser accepts `"sleep"` → seed test fails. Restore each `shasum`-verified.
```bash
git commit -m "feat(redesign): permissions flow model — outcomes from the services' facts, denied stays, Health by path, Done rows derived, DEBUG state seed (plan 1b)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

---

### Task 4: Suite, floor, report, carried items

**Files:**
- Modify: `scripts/ship-check.sh:74`, `scripts/ship-check-history.md`, `.planning/redesign/must-fix-before-c7.md` (items 1, 2, 3, 5 marked done with commit SHAs; items 4, 6 remain), `.planning/redesign/part2-plan1-founder-questions.md` (item on permissions: link the report)
- Create: `.planning/redesign/part2-plan1b-report.md`

- [ ] **Step 1: Full suite, floor, ship check**

One FOREGROUND full-suite run; `MIN_IOS_TESTS` set to the exact total; history line (lane `tithe-redesign-p2a`); `TITHE_SIM=tithe-p2a-sim bash scripts/ship-check.sh` → exit 0.
```bash
git commit -m "chore(gate): bump iOS test floor 1915 -> <N> (Part 2 plan 1b pins, +<N-1915>)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

- [ ] **Step 2: Report**

`.planning/redesign/part2-plan1b-report.md`: (1) outcome; (2) the five-node table (node · route · seeded args · cmp · compare.mjs % · tier · pass/fail) plus the two extra captures; (3) the live walk with evidence paths; (4) the Gap Audit's G-items each marked resolved (with file:line) or carried (with owner): G14 copy contradiction and the prototype's three denied lines versus the settled ones (founder), G15 divergence (register wins), G16, G17, the `02-onboarding.md` wording; (5) the designer-file edits with backups and the four reference shasums; (6) rulings PR-1 to PR-4 verbatim; (7) commits. Prose without em dashes, exclamation points, emoji outside fenced blocks.
```bash
git commit -m "docs(redesign): Part 2 plan 1b report (permissions node completed); must-fix list updated

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

---

## Self-review

**Gap coverage.** G2, G4, G5, G6, G7, G8, G9, G18 → Tasks 2 and 3. G12, G13 → Tasks 1 and 2. G14, G15, G16, G17 → carried with owners in the audit and the report. G1, G3, G10, G11 need nothing.

**Placeholder scan.** Every code step carries the code. The one conditional instruction (constructor fallback for `state` in the prototype component) names both branches. The denied-line strings are not retyped anywhere: the real route reads them through the shipped function, the fixture route through one fixture constant that is the prototype's own line.

**Type consistency.** `PermissionsStep`, `PermissionsScreenState`, `PermissionsChecklistRow`, `PermissionOutcome`, `RedesignPermissionsBridge.request(_:) -> PermissionOutcome`, `RedesignPermissionsFlowModel.tapPrimary() -> Bool`, `skip()`, `back()`, `OnboardingSeed.permissions(arguments:)` are named identically in Tasks 2, 3 and the tests. `PermissionsScreen.next/previous` are the only sequence rule; the model and the router both use them.

**Founder items surfaced with this plan.** PR-4 (designer-file edit for four reference nodes) needs a yes. G14 (which permission strings are final) is a decision, not a task; the plan builds the mechanism either way and the strings can be swapped in one file.
