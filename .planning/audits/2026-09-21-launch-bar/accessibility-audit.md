# Accessibility audit — shipping redesign screens (2026-09-21)

Scope: `Tithe/Screens/Redesign/`, `Tithe/Screens/Redesign/Integration/`,
`Tithe/Components/Redesign/`, plus `Tithe/Screens/SettingsView.swift` and the
`Screen9C_CharityPicker` struct (which lives inside `Tithe/Screens/Screen6_Redirect.swift:154-234`,
not a standalone file — noted so the citation below is findable).
`REDESIGN_ENABLED` is compiled into both Debug and Release
(`Tithe.xcodeproj/project.pbxproj:3258,3314`), so everything in scope is what a member sees.

Every finding below is **verified-in-code** (file:line, read directly) unless marked
**not-yet-checked** for the specific on-device VoiceOver/Switch Control behavior, which
this pass could not drive (no simulator use — another job holds it, per the brief).

Already known, not re-reported: the 44pt tap-target sweep (2026-09-20), the grain
texture hidden from VoiceOver, the disabled-button contrast fix U-9 (staged, FD-137).
The founder ruling capping Dynamic Type at `.large` (`TitheApp.swift`,
`.dynamicTypeSize(...DynamicTypeSize.large)`) is not relitigated; its cost is visible
in how much of `TitheTabBar`'s own `labelFixedSizeCeiling`/`labelMinimumScaleFactor`
machinery (`Tithe/Components/Redesign/TitheTabBar.swift:391-429`) exists solely to survive
one step past `.large` — noted once, moving on.

---

## Critical

### C-1. No accessibility focus management on any redesign screen transition — the entire onboarding chain and the money-decision exit chain go silent for VoiceOver

**Verified-in-code:** zero occurrences of `AccessibilityFocusState`, `accessibilityFocused`, or
`UIAccessibility.post` anywhere under `Tithe/Screens/Redesign/` or `Tithe/Components/Redesign/`
(grepped both directories, full scope, zero hits). Every multi-screen flow in scope swaps its
displayed screen with a plain `switch` inside a `Group`/`@ViewBuilder`, with no
transition-completion hook to move VoiceOver's cursor or announce the new screen:

- `RedesignOnboardingContainerView.swift:54` — `switch state.currentScreen` over all ~26 onboarding
  nodes (Manifesto → Celebration). Reached from `TitheApp.swift:599`, which — unlike the shipped
  `OnboardingContainerView()` right above it at `TitheApp.swift:601`, which carries
  `.animation(TitheAnimation.motion(TitheAnimation.slow, reduceMotion:), value: state.currentScreen)`
  (`OnboardingContainerView.swift:170`) — carries **no** transition modifier at all. The redesign
  onboarding path is the one place in the app that changed this without any handoff mechanism for
  either sighted motion or VoiceOver focus.
- `TitheApp.swift:522-557` (`exitChainCover`) — the **money-decision exit chain** itself:
  `commitUnlock` → `earlyExitPending` → `earlyExitConfirm` swap in place inside ONE
  `fullScreenCover`, switching on `sessionService.phase` with the identical no-focus-management
  pattern. A VoiceOver member who taps "Keep going" on gate 1 gets no announcement that gate 2 (or
  gate 3, the actual money-move confirmation) is now on screen.
- The same pattern recurs in every step-driven flow: `RedesignShieldFlow.swift:52,61`,
  `RedesignSetupFlow.swift:54`, `RedesignPermissionsFlowModel.swift:50`,
  `RedesignPaywallFlowModel.swift:111,137`, `RedesignLinkFlowModel.swift:179,206`,
  `RedesignHabitsFlow.swift:194,288,346,379`, `RedesignFitnessFlow.swift:40`,
  `RedesignPermissionsBridge.swift:24`, `RedesignAuditFlow.swift:28`,
  `RedesignAuditFlowModel.swift:106`, `RedesignLinkFlow.swift:74`.

**What a member experiences:** on every "Continue" (dissolve or not — see above, the onboarding
path currently has no transition at all) and on every exit-chain gate change, VoiceOver says
nothing about what appeared. Focus either stays on a control that no longer exists in the new
screen's identity or lands wherever iOS's fallback heuristic picks, not necessarily the new
screen's headline. On the exit chain specifically, a member can advance from a reversible gate to
the irreversible money-move confirmation without VoiceOver ever announcing the change.

**Not-yet-checked:** the exact on-device symptom (does focus strand, jump to top, or land on stale
geometry) needs a real VoiceOver run; the code-level fact — no focus-management primitive exists
anywhere in ~19 screen-swap sites — is not in question.

**Smallest fix:** one reusable modifier (`.onChange(of: <the switch driver>) { UIAccessibility.post(notification: .screenChanged, argument: nil) }`,
or an `@AccessibilityFocusState` bound to each screen's headline) applied at each container root.
Every site above only **reads** `state.currentScreen` / `sessionService.phase` / `model.step`; none
needs to write to them, so this is a view-layer-only change everywhere including
`TitheApp.swift:522-557`. `TitheApp.swift` itself is not in the money-path gated family
(`SessionService`, `SessionPhase`, `FitnessExitDecisionView`, `SubscriptionService`,
`ConsequenceService`, `ObligationSurface`, `ObligationPolicy`), but it does read `sessionService.phase`
directly — flag for founder sign-off before touching that file even though the diff is additive/view-only.

---

### C-2. `TitheSwipeDeck` — the fitness-debt and obligation "settle" decision carousel — is completely inaccessible and silently defaults to "Carry it forward"

**Verified-in-code:** `TitheSwipeDeck` (`Tithe/Components/Redesign/SessionLoopContentBlocks.swift:167-320`)
carries **zero** accessibility modifiers. Its only interaction is a raw `DragGesture`
(`SessionLoopContentBlocks.swift:200-211`) that updates `index`/calls `onSettle`; nothing adds
`.accessibilityElement`, `.accessibilityAction`, or `.accessibilityValue`. Each stacked card
remains a live, unclipped member of the accessibility tree (SwiftUI's `.clipped()` only clips the
render, not the accessibility hierarchy), so every `Text`/`Image` in every card — including the
ones currently scaled down and mostly transparent behind the front card — stays independently
VoiceOver-focusable.

Two real call sites, both decisions with financial/consequence weight:

- `ObligationScreens.swift:199-257` (`ObDebtSettleScreen`, headline "Choose how to settle it.") —
  the deck call at `:245` offers **"Carry it forward"** vs **"Give instead"** (settle the debt now,
  to a cause). `selected` defaults to `0` and is set only by `onSettle`, which only the drag gesture
  calls.
- `SessionExitScreens.swift:274-317` (`FitnessExitScreen`, headline "How do you want to settle
  it?") — the deck call at `:304` offers **"Carry it forward"** vs **"Keep reclaiming"**, routed
  through `RedesignExitChain.fitnessExit` (`RedesignExitChain.swift:84-89`) to
  `sessionService.chooseFitnessDebt()` / `sessionService.reapplyShields()`.

**What a member experiences:** a VoiceOver member reaches either screen, cannot perform the drag
gesture VoiceOver has no way to synthesize, hears a jumble of both cards' text with no indication
of which is "selected," and has no accessibility action to change the choice. Tapping "Continue"
silently commits to card index 0 — "Carry it forward" — every time, regardless of what the member
actually wants, with no way to reach "Give instead" or "Keep reclaiming" at all. This is a genuine
trap on a real consequence decision, not a cosmetic gap.

**Fix:** add `.accessibilityElement(children: .ignore)` + `.accessibilityAdjustableAction`
(increment/decrement moves `index` the same way a settled drag does today, calling the existing
`onSettle`) plus `.accessibilityValue` naming the currently-selected card, at the `TitheSwipeDeck`
primitive itself (`SessionLoopContentBlocks.swift`). This does not touch `SessionService`,
`ObligationPolicy`, or any other money-path file — both call sites already route the *result* of
`selected`/`settledIndex` through their existing `continueAction(Choice(cardIndex:))` closures
unchanged; only the primitive gains an accessible way to set that same integer. No new string
needed (reuses each card's existing `name`).

---

## High

### H-1. Six Settings toggles have no accessible name

**Verified-in-code:** `SettingsView.swift:198` —
`Toggle("", isOn: $calendarSyncEnabled).tint(...).labelsHidden()` — and the shared
`notifToggleRow` helper (`SettingsView.swift:1190-1202`, itself
`Toggle("", isOn: isOn).labelsHidden()`), called five times: `:1129` (Reminders), `:1141`
(Absence Notifications), `:1146` (Summaries), `:1154` (Subscription), `:1173` (Session Sounds).
In every case the adjacent `Text(label)` sits in the same `HStack` but is a **separate**
accessibility element — SwiftUI does not auto-combine `HStack` siblings — so `.labelsHidden()`
strips the toggle's only source of an accessible name (the empty `""` title) and leaves nothing to
replace it.

**What a member experiences:** VoiceOver announces each of these six controls as "Switch button.
On." (or "Off.") with no indication of which setting it is — a member has to already know the row
order to operate Settings by ear.

**Fix:** one line per site — `.accessibilityLabel(label)` on each `Toggle` (reusing the string
already passed to the adjacent `Text`), or wrap each row's `HStack` in
`.accessibilityElement(children: .combine)`. No new string, no money-path file.

---

### H-2. Decorative tick/progress-track shape stacks are unlabeled, individually-focusable VoiceOver stops — the same defect class this codebase already found and fixed once, but not here

**Verified-in-code, by direct analogy to a fix already shipped in this same codebase:**
`GrainLayer` (`Tithe/Components/Redesign/TitheGroundScreen.swift:189-229`) tiles a decorative image
in a loop and carries `.accessibilityHidden(true)` with the comment "Decoration only: without this
VoiceOver stops on every grain tile (FD-86)" (`:226-227`) — i.e., this exact codebase has already
discovered that a loop of bare shape/image views becomes individually VoiceOver-focusable by
default and required an explicit fix. That fix was never applied to two other shape-loop
visualizations in the same component family:

- `TitheShieldDial` (`Tithe/Components/Redesign/SessionLoopControls.swift:177-227`) draws **60**
  bare `Rectangle()` fills in a `ForEach` (`:183-193`) with no `.accessibilityHidden(true)`
  anywhere on the `ZStack` or the type. Used on the live active-session screen
  (`CommitFlowSessionScreens.swift:413`, the shield/countdown surface every member sees every
  session).
- `TitheCarriedBlock`'s progress track (`Tithe/Components/Redesign/SessionLoopContentBlocks.swift:47-56`)
  draws 2 bare `Rectangle()` fills (track + fill) inside a `GeometryReader`/`ZStack`, same pattern,
  same missing modifier. Used on every consequence-carried screen (`ConsequenceScreens.swift`,
  `ConsequenceCarriedScreen`).

**What a member experiences:** swiping through the active-session screen, a VoiceOver member
passes through up to 60 silent, unlabeled stops between the session name and the countdown figure
before reaching the CTA — the exact symptom FD-86 already named and fixed for `GrainLayer`, just
not carried to its siblings.

**Not-yet-checked:** whether iOS actually surfaces plain `Rectangle().fill()` views as individual
accessibility elements is version/heuristic-dependent; this codebase's own FD-86 finding is direct
evidence that at minimum one closely related shape-loop pattern does, on the OS versions this team
tested against.

**Fix:** `.accessibilityHidden(true)` on the tick `ZStack` (`TitheShieldDial`) and the track
`ZStack`/`GeometryReader` (`TitheCarriedBlock`) — one line each, same fix already proven for
`GrainLayer`. The adjacent `Text` (clock figure, "left to reclaim"; delivered/target/window lines)
already carries the same information verbally, so nothing is lost.

---

## Medium

### M-1. `TitheFactCell` label/value pairs are never grouped — every money-decision fact row reads as two disconnected VoiceOver stops

**Verified-in-code:** `TitheFactCell`'s row (`Tithe/Components/Redesign/TitheFactCell.swift:128-133`)
lays a label block and a value block side by side in an `HStack` with no
`.accessibilityElement(children: .combine)` (and no such grouping anywhere else in the file). This
primitive backs the "Amount / $25", "Into / Future" style rows on `TitheDecisionScreen` (every
exit-chain confirm/consequence screen that uses it) and elsewhere.

**What a member experiences:** instead of hearing "Amount, $25" once, VoiceOver reads "Amount" and
"$25" as two separate swipes — not a trap, but real friction added to exactly the screens where a
member is confirming a dollar figure.

**Fix:** `.accessibilityElement(children: .combine)` on the row `HStack`
(`TitheFactCell.swift:128`) — one line at the primitive, no money-path file touched (only reads
the already-passed `label`/`value` strings).

---

## Noted, not ranked (already self-flagged in code; included for completeness)

- **`TitheHoldButton`'s 900ms dwell is not honored for VoiceOver.** The assistive activation path
  (`confirmFromAssistiveAction`, `TitheHoldButton.swift:201-211`) fires immediately on a double-tap
  instead of requiring the 900ms hold a sighted/touch member must complete for the same
  "Hold to step away" / "Hold to delete" controls. The file's own header comment
  (`TitheHoldButton.swift:172-191`) already documents this as a named, open founder decision ("a
  FOUNDER DECISION, not a resolved point"), not something to silently change. Restated here only so
  the audit's own severity count is not read as having missed it.
- **`TitheTabBar`'s accessible name for Schedule is "Calendar," not "Schedule"** (WCAG 2.5.3 Label
  in Name) — `TitheTabBar.swift:145-153`, itself already labeled "REPORTED" in the file's own
  comment, citing the prototype source's own mismatched `aria-label`. Confirmed **not reachable in
  Release**: every call site passes `showsTabBar: false` in the shipped tab shell
  (`RedesignHomeFlow.swift:77-79`; `HomeView.swift:229,232,236`), so this custom bar only renders
  behind `#if DEBUG` fixture/seed routes (`HomeView.swift:209-227`). The real, member-facing tab bar
  is `TitheTabShell` (`Tithe/Design/TitheTabShell.swift`), which already has its own
  dedicated `UITabBarItem` VoiceOver-name writer and passing test coverage
  (`TabShellAccessibilityTests`). No action needed for launch; left here because it is a real WCAG
  finding even if DEBUG-only.

---

## Summary

- Critical: 2
- High: 2
- Medium: 1
- Noted only (already self-flagged in code, not ranked): 2
