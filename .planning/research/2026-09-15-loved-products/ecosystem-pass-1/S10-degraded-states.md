# S10, the degraded states everywhere — loved-products scorecard (pass 1, 2026-09-15)

Scored from code on `redesign-2026-09` at `8c50865`. Read-only; nothing changed, nothing built.
Every claim below is **verified** (file:line cited) unless the line says *inferred*.

## Surface as read

The redesign carries **four** degraded vocabularies and one blocking gate. (1) Gate 0:
`TitheApp.swift:481-483` routes `storeOutcome == .ephemeral` to `StoreUnavailableView`, ahead of
onboarding, auth and the paywall — a money app refusing to run against a store that cannot record
a consequence (`StoreUnavailableView.swift:3-29`). (2) Home carries three degraded states inside
its own resolver — `shieldFailure`, `unreadable`, `empty` (`RedesignHomeState.swift:84-99`), drawn
as three distinct blocks with three distinct copies (`HomeScreen.swift:390-417, 652-687`;
`:823-827`). (3) The tabs share one primitive, `TitheDegradedBlock`
(`TabSurfaceBlocks.swift:171-311`), parameterised so the *unreadable* pair reads visually
differently from the *permission/empty* pair — a different anchor, a 30pt vs 32pt headline, an
outline vs filled pill (`:151-169`). Schedule instantiates permission + unreadable
(`ScheduleScreen.swift:87-101`); Clarity instantiates empty + unreadable
(`ClarityScreen.swift:146-160`). (4) Habits draws its own empty and unreadable columns, explicitly
separated (`HabitsScreens.swift:59-64, 728-731, 763-777`) — router-only, not yet wired.

Copy register, all verified: "We can't read your Tithe history right now." / "Try again"
(`HomeScreen.swift:826-827`); "Start with what your attention is worth." / "Your first session
starts the count." (`:823-824`); "Screen Time\naccess is off." / "Tithe can't shield anything
without it." (`:801-803`); "We can't read your habits right now." / "Nothing is lost. It just
can't be shown yet." (`HabitsScreens.swift:1143-1145`); "Tithe can't store anything on this
phone." / "Local storage would not open, so a session and its outcome could not be recorded."
(`CopyBank.swift:1769-1771`); "Some history didn't open." / "Your account is safe."
(`:1764-1765`). Not one of these blames the member, none uses an error code, none is red.

## Scorecard

| Q | Score | Evidence (file:line) | One-line reason |
|---|---|---|---|
| Q1 The cue | **Missing** | `HomeScreen.swift:826`; `ClarityScreen.swift:153-159`; `CopyBank.swift:1764-1765` | No degraded surface anywhere states a *when* — not how old the last good read was, not when a retry is worth making, not which launch the recovery notice is about. |
| Q2 Nothing contingent | **At** | `TabSurfaceBlocks.swift:181-186`; `StoreUnavailableView.swift:16-22` | Nothing is withheld as leverage; Gate 0's total block is a capability statement with a reasoned, published justification, not a status the member can lose. |
| Q3 The lapse is not a wound | **Behind** | law: `HabitsScreens.swift:728-731`, `RedesignClarityResolver` `RedesignClarityMapping.swift:83-88`; breaks: `HabitsService.swift:47,64`, `HomeView.swift:1365,1403`, `ShieldConfigurationProvider.swift:80-82` | The law and the precedence are right (unreadable outranks empty everywhere it is resolved), but three live reads still collapse *unreadable* into *empty* or into a zero — the exact plan-7 defect, fixed in one container and left standing in the others. |
| Q4 Value before the ask | **Behind** | `ScheduleScreen.swift:89-93`; `RedesignScheduleResolver` `RedesignScheduleMapping.swift:83-90` | The Schedule permission takeover replaces the whole tab before the member has seen anything the tab is for; FD-9 ruled the takeover as drawn, so this is recorded, not re-proposed. |
| Q5 Friction tells the truth | **At** | true: `HomeScreen.swift:826`, `CopyBank.swift:1771-1773`; false: `ShieldConfigurationProvider.swift:80-82` | Every in-app degraded takeover states a true fact about the member's own store and offers the one honest action; the OS shield is the exception — it renders "0 / 0 steps" when the App Group cannot be read. |
| Q6 Timing handed to the member | **At** | `RedesignClarityTab.swift:105-107`; `RedesignScheduleTab.swift:80-82` | No degraded surface polls, auto-retries or nags: every re-read is member-invoked. Marked down from Ahead only because Schedule's "Try again" is wired to `{}` — a control that cannot act. |
| Q7 Quiet, immediate acknowledgement | **Behind** | `HomeView.swift:925` (inside the `#else`); `RedesignLinkFlowModel.swift:101,117`; `RedesignCommunityTab.swift:64`; `ConsequenceStore.swift:53-56` | Under the flag a **failed save, a failed settle, a failed bank link and a failed feed fetch are all acknowledged by a log line and nothing on screen** — three of the four have a working shipped acknowledgement the redesign does not reach. |
| Q8 An artefact | **Ahead** | `ConsequenceStore.swift:40,47-49,102-104`; `:83-90`; `CopyBank.swift:1764-1765` | The one thing the member would truly mind losing — the obligation ledger — is physically protected: a store that cannot decode refuses every write rather than re-encoding an empty array over the blob, and the recovery notice names what survived ("Your account is safe"). |
| Q9 A published refusal | **At** | `StoreUnavailableView.swift:16-29`; `CopyBank.swift:1771-1772` | "Tithe will not start one until that is fixed" and "there is no honest action to offer" are a real, flat refusal stated to the member at the moment it binds — but it lives on one screen, not as a published rule. |
| Q10 The end is the memory | **Behind** | `StoreUnavailableView.swift:37,57,65,73-97`; `TabSurfaceBlocks.swift:160-166, 221-247` | The two most terminal degraded screens are the two least calm *as drawn*: Gate 0 is built entirely on the FROZEN `AppDesignSystem` (light-gray ground, uppercased display type) so the app's most alarming moment is its only screen in a different visual language, and the tabs' unreadable takeover is deliberately positioned so its retry pill is clipped by the tab bar. |

## Findings

- **F1 · high · `Tithe/Screens/Home/HomeView.swift:925`** (with `:1312-1333`) · Q7, Q3 · The
  `obligationNotice` render block sits inside the `#else` arm of the `REDESIGN_ENABLED` fork; the
  `#if` arm (`redesignSurface`, `:188-218` → `redesignLiveSurface`, `:220-`) never reads it.
  `applyObligationResult` still *writes* it on `.withdrawn` (`:1322`), `.needsRelink` (`:1324`) and
  `.failed` (`:1326`). **Member experience:** taps "I've made the transfer", the sheet dismisses
  (`RedesignFulfillFlow.swift:92-98`), and a withdrawn transfer, a broken link, or a failed check
  produces *nothing at all* — the obligation is simply still there, unexplained. **If fixed:** the
  one money moment where silence reads as the app losing the member's money instead says what
  happened. **Cost:** low (one notice site on the redesign surface). **Covered by:** new. Adjacent
  to PC-14's copy pass but a different defect.
- **F2 · high · `Tithe/Screens/Redesign/Integration/RedesignLinkFlowModel.swift:101, 117`** · Q7 ·
  `LinkOutcome` has three cases — `.linked`, `.exited`, `.failed`
  (`LinkAccountsBridge.swift:25-29`) — and both call sites handle only `if case .linked`. `.failed`
  is therefore indistinguishable from the member cancelling Plaid. The **shipped** screen it
  replaces surfaces a member-facing line via `BankConnectionService.memberLine(for:purpose:)`
  (`Screen9B_LinkAccounts.swift:213-220, 301-308, 420`) including the two specific ones at `:556`
  and `:598`. **Member experience:** the Plaid sheet vanishes, the pill re-enables, nothing is
  said, and the member taps it again into the same failure. **If fixed:** a member whose brokerage
  cash account cannot be debited learns *why* instead of retrying forever. **Cost:** low-medium
  (the strings already exist; the redesign step needs a place to put one — P-item if a new string
  is wanted). **Covered by:** new.
- **F3 · high · `Tithe/Services/HabitsService.swift:47, 64`** (and `:42`, `:59` `guard let
  modelContext else { return [] }`) · Q3 · `activeHabits()` and `isCompletedToday()` both use
  `(try? modelContext.fetch(…)) ?? []`. That count is what
  `RedesignClarityMapping.habitsState(activeCount:isBound:)` reads
  (`RedesignClarityMapping.swift:157-160`), and `activeCount == 0` returns `.unset` — which strips
  the rows, strips the count, strips the footnote, and offers "Take the values quiz"
  (`ClarityScreen.swift:238-244`, `:648-649`). **Member experience:** a thrown or unconfigured read
  tells a member with five habits and forty days of practice that they have never set any up, and
  invites them to start over. This is *precisely* the defect the plan-7 fix round removed from
  Clarity's session fetch (`RedesignClarityTab.swift:108-121`, tripwired at
  `RedesignTabsFlowPinTests.swift:261-270`) — the same swallow, one layer down, untripwired.
  **If fixed:** the Worthy Habits surface plan 8 is about to build on cannot erase a member's
  practice on a bad read. **Cost:** low (a do/catch and a readable flag; the unreadable *screen*
  already exists at `HabitsScreens.swift:763-777`). **Covered by:** new — and it is a
  **prerequisite for PC-6** (tenure as the hero is worthless if a bad read shows tenure zero).
- **F4 · medium-high · `Tithe/Screens/Redesign/Integration/RedesignCommunityTab.swift:63-64`** ·
  Q7, Q3 · `RedesignCommunityResolver.resolve(isLoaded: feedService.state == .loaded, …)` reduces
  a four-case service state (`CommunityFeedService.swift:29-34`) to two. `.failed` falls through to
  `.normal` (`RedesignCommunityMapping.swift:40-46`) with the bundled seed showing and **no
  notice**. The shipped view does the opposite deliberately: a full error + retry when nothing
  loaded (`CommunityFeedView.swift:91-95`) and a quiet unreachable notice + retry when the bundled
  pieces are standing in (`:106-110`, whose own comment reads "never silent"). The redesign
  `RedesignCommunityScreen` has no third state to route to (`CommunityScreen.swift:33`, only
  `normal` / `quiet`). **Member experience:** stale bundled editorial presented as today's feed,
  with no way to know it is stale and no way to retry. **If fixed:** the tab stops quietly lying
  about its own freshness. **Cost:** medium (a state the prototype does not draw — needs a design
  draw and a string, so FD + P). **Covered by:** new.
- **F5 · medium · `ShieldConfigExtension/ShieldConfigurationProvider.swift:80-82`** · Q5, Q3 · Both
  fitness figures read `sharedDefaults?.double(forKey:) ?? 0`, so an unwritten, stale or
  unreachable App Group renders `"0 / 0 steps. Shielded until it is back on."`
  (`ShieldCopy.swift:50-55`). **Member experience:** at the single highest-friction moment in the
  product, a member who has delivered 7,000 steps is shown a zero — the one thing Do-NOT #8
  forbids, on the surface with the least room to recover from it. **If fixed:** the shield either
  states a true figure or omits the clause, never invents a zero. **Cost:** low (omit the clause
  when either key is absent; `standardSubtitle` is the existing fallback, so **no new copy**).
  **Covered by:** touches the same subtitle **PC-3** rewrites — flag it *into* PC-3's plan rather
  than as a second change, but the zero-fill is a separate defect from PC-3's missing facts.
- **F6 · medium · `Tithe/Screens/Home/HomeView.swift:1365, 1403`; `RedesignScheduleTab.swift:33`
  (`@Query`)** · Q3 · Three more reads that cannot tell a failure from an absence:
  `(try? modelContext.fetch(FocusSchedule)) ?? []` makes a thrown store read look like "you have no
  schedules" (feeding `upcoming`, hence Home's `upcomingRelevant` state); `(try?
  modelContext.fetch(FocusSession)) ?? []` does the same for `redesignSessionStamps`, the
  outstanding state's reclaimed figure; and `@Query` returns an empty array on failure with no
  error channel (*inferred* — SwiftData's `@Query` exposes no throw), so a thrown schedule read
  reaches `RedesignScheduleResolver.resolve(hasEnabledSchedules: false)`
  (`RedesignScheduleMapping.swift:83-90`) as `.empty`. Note the second-order effect: Schedule's
  `.unreadable` arm is wired **only** to `isStoreUnreadable`, which Gate 0 guarantees is always
  false on the live route — the container says so itself (`RedesignScheduleTab.swift:26-30`) — so
  the tab has a fully drawn unreadable takeover that **no member can ever reach**, while the one
  failure it could actually suffer routes to empty. **If fixed:** the drawn state becomes the
  reachable state. **Cost:** medium (the three fetch sites are low; giving Schedule a real
  readability fact is a small plan). **Covered by:** new.
- **F7 · medium · `Tithe/Components/Redesign/TabSurfaceBlocks.swift:160-166` and `:221-247`;
  `RedesignScheduleTab.swift:80-82`** · Q10, Q6 · The unreadable takeover is pinned 583pt down a
  726pt content region and rendered with `.offset` specifically so it overflows — "the pill's lower
  edge past the region's own clip, cut by the tab bar" (`:243-247`), reproduced from the markup and
  ruled as-drawn under FD-9 / J.3 (`:164-169`). Separately, Schedule's retry is `retryAction: {}`.
  **Member experience:** on the calmest screen the product owns, the only offered action is
  visually amputated, and on Schedule it would do nothing if tapped. **If fixed:** the last screen
  in a failure path ends with a whole, working control. **Cost:** low to change, but it reverses a
  standing founder ruling, so it is an FD, not an eng call. **Covered by:** new (FD-9 is ruled;
  this asks whether the ruling was made about a *reachable* state).
- **F8 · medium · `Tithe/Views/StoreUnavailableView.swift:37, 57, 65, 73-97`** · Q10 · The app's
  one terminal blocking screen is built entirely on `AppColor` / `AppText` / `AppFont` — the
  `AppDesignSystem` layer CLAUDE.md freezes and forbids in new code — so it renders on
  `AppColor.lightGray` with an **uppercased** display title (`:62-65`) while every other surface
  the member has ever seen is espresso ground with Neue Haas sentence-case headlines. The copy is
  right; the frame is from a different product. **Member experience:** the most alarming moment in
  the app is also the only moment that does not look like the app, which reads as a crash screen
  rather than a decision Tithe made on purpose. **If fixed:** the refusal lands as composure.
  **Cost:** low-medium (it composes `TitheGroundScreen` + `TitheStatementScreen` + one
  `TithePillButton`-free column; copy unchanged). **Covered by:** new; naturally belongs to the C7
  sweep.

## Proposed changes (NEW findings only)

- **S10-1 (F1) — the redesign surface renders the obligation notice.** Move the notice block out of
  the `#else` arm so `redesignLiveSurface` draws it on the same three results. Copy unchanged
  (`CopyBank.Obligation.withdrawnNotice` / `.linkInstruction` / `.checkFailedNotice` already
  exist). **Decision: eng** (it makes the flagged route match the shipped route's own contract);
  small plan, with a pin in `RedesignHomeFlowPinTests` naming the mutant.
- **S10-2 (F3) — `HabitsService` tells unreadable from empty.** Replace the two `try?` sites with
  do/catch, surface a `isReadable` fact alongside the count, and route it to the habits card's
  state instead of letting `count == 0` mean both. **Decision: eng**, folded into **plan 8 Task 1**
  (it is a prerequisite for PC-6). Tripwire modelled on
  `RedesignTabsFlowPinTests.test_clarityTabResolvesAThrownFetchAsUnreadableNeverEmpty`.
- **S10-3 (F2) — the link flow acknowledges `.failed`.** Handle the third `LinkOutcome` case at
  both call sites. The shipped member lines already exist; if the redesign step wants its own
  sentence rather than reusing `BankConnectionService.memberLine`, that string is **a P-item**.
  **Decision: eng for the branch, P for any new string.** Money-path adjacent — staged as a
  proposal, not applied.
- **S10-4 (F5) — the shield never renders a zero.** When either fitness key is absent from the App
  Group, fall through to `ShieldCopy.standardSubtitle` rather than composing `"0 / 0"`. No new
  copy. **Decision: eng**, to be executed inside **PC-3's plan** so the subtitle is opened once.
- **S10-5 (F4) — Community gets an unreachable state.** A third state on
  `RedesignCommunityScreen` carrying a quiet notice and a retry, mapped from
  `CommunityFeedService.state == .failed`, matching what the shipped view already does.
  **Decision: FD** (the prototype draws no such node) **plus P** (one string).
- **S10-6 (F6) — the three swallowed fetches, and Schedule's real readability fact.** The two
  `HomeView` sites become do/catch; Schedule gains a readability fact it can actually observe so
  its drawn `.unreadable` state stops being unreachable, and its "Try again" stops being `{}`.
  **Decision: eng** for the fetches, **plan** for the Schedule seam.
- **S10-7 (F7) — is the clipped retry pill still the ruling?** Put back to the founder whether
  FD-9 / J.3's "as drawn, cut by the tab bar" was ruled about a state that can actually be reached
  now that F6 would make it reachable. **Decision: FD.**
- **S10-8 (F8) — Gate 0 on the redesign layer.** Rebuild `StoreUnavailableView` from
  `TitheGroundScreen` / `TitheStatementScreen` and `TitheColors` / `TitheTypography`, copy
  byte-identical. **Decision: plan** (C7 sweep); reference PNG needed before building, per the
  visual-verification gate.

## Not verified

- I did not build or run anything (brief: read-only), so no reference-PNG diff, no simulator
  observation of any takeover. Every layout claim is read from code and from the code's own
  measured comments.
- `@Query`'s failure posture (F6) is **inferred** from SwiftData's API surface (no throwing
  accessor, no error property), not confirmed by a test or a forced failure.
- I could not settle **what a member sees when `ConsequenceStore.append` refuses**
  (`ConsequenceStore.swift:47-49`) on the *redesign* route: the guard's own comment says callers
  "proceed to set 'confirmed' UI state after this returns", and I traced no surface under
  `REDESIGN_ENABLED` that contradicts it — but I did not enumerate every `append` caller, so I have
  stopped short of calling it a confirmed silent divergence. Worth one dedicated trace.
- `TitheWidgets/`, `TitheWatch/`, `DeviceActivityMonitorExtension/` and `ShieldActionExtension/`
  were **out of my surface** and are not scored here; the widget's and Live Activity's degraded
  states are not covered by any row above.
- Notification-path failures (a scheduled local notification that never fires) were not examined.
