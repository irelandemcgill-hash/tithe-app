# S2 · Home in every state — loved-products scorecard (pass 1, 2026-09-15)

Read-only pass on `redesign-2026-09` at `8c50865`. Scored as the REDESIGN renders it
(`#if REDESIGN_ENABLED`); the shipped route is cited where it differs and the difference reaches a
member before C7. Every claim is labelled **verified** (cited `file:line`) or **inferred**.

## Surface as read

Eleven states resolve through one pure function (`RedesignHomeState.swift:83-100`, a mirror of the
shipped `HomeStateResolver`), and `RedesignHomeFlow.swift:82-150` routes each to one of five
screens: `RedesignHomeScreen` (the standard photo-over-scrolling-column variant, seven states),
`HomeIdleScreen` (the Commit-Flow two-act variant for plain `idle`), `HomeSoonScreen` /
`HomeReclaimedScreen` (`HomeCommitFlowScreens.swift`), `ObPendingScreen`, and — for a lapsed
obligation — `ObLapsedScreen`, which replaces the whole surface.

Copy Home carries (verified, `HomeScreen.swift:782-832`): "Nothing is shielded" / "Screen Time
access is off." / "Restore access"; "reclaimed" / "to Future" / "Complete the transfer you set." /
"Complete transfer"; "remaining" / "shielded" / "Future if ended early" / "View terms" / "End
early"; "habits to mark before the shield lifts"; "Your time is still yours." / "Start
reclaiming"; "reached Future" / "Settled" / "Done"; "Start with what your attention is worth." /
"Your first session starts the count."; "We can't read your Tithe history right now." / "Try
again"; "Keep it open, or settle it another way"; "reclaimed this month". Plus `HomeIdleScreen
.swift:224-228`: "Decide / where your / attention goes." / "And what it's worth." / "Start
reclaiming" / "Reclaimed this month".

One photograph (`homeIdleGround-default`, `homeStandardGround-default`, verified in
`Tithe/Assets.xcassets/`), one scrim, grain, a date + Tithe mark + monogram header, a
bottom-aligned 472pt state block, and a record sheet or record card carrying exactly one figure
and one comparison line.

## Scorecard

| Q | Score | Evidence (file:line) | One-line reason |
|---|---|---|---|
| Q1 · The cue | **Behind** | `HomeScreen.swift:385-386`; cf. `HomeView.swift:1180-1187`, `05-home.md:56-58` | `.upcomingRelevant` falls through to `idleBlock`: a scheduled session more than 60 minutes out (`HomeView.swift:347`) is invisible; the shipped route still draws `HomeUpcomingCard` with day, hours, apps and stake. |
| Q2 · Nothing contingent | **Ahead** | `HomeScreen.swift:539-568`; `RedesignHomeContent.swift:76-84`; `RedesignHomeMapping.swift:116-138` | No streak, badge, score or status anywhere; the bound-habits cell is a bare count with no colour; an empty value is an absent module, never a zero. |
| Q3 · The lapse is not a wound | **Behind** | `HomeScreen.swift:736-737`; `RedesignHomeFlow.swift:87-97`; `ObligationScreens.swift:122-124` | Carried renders `EmptyView()` for the whole 7-day pre-alert window; lapsed replaces Home entirely with a statement screen that removes the photograph, the reclaimed figure and the record and says reclaiming cannot start again. |
| Q4 · Value before the ask | **At** | `HomeScreen.swift:823-824`; covered by PC-4 (FD-60) | Home itself asks for nothing and its empty state states a fact rather than a demand; the real Q4 exposure is the onboarding order, already routed. |
| Q5 · Friction tells the truth | **At** | `HomeScreen.swift:480-495`, `SessionService.swift:744-753`; `HomeIdleScreen.swift:165-168` | The active card states minutes remaining, apps shielded and the Future figure (all true), and "End early" opens the unlock gate rather than executing — but the record sheet's drag handle is drawn with no gesture attached, the one affordance on Home that lies. |
| Q6 · Timing handed to the member | **Behind** | `HomeScreen.swift:385-386`; `HomeIdleScreen.swift:163-208` (no cadence, no tenure, no "since") | Home names no recurring moment the member can anticipate outside the 60-minute imminence window, and the record carries only "this month". |
| Q7 · Quiet, immediate acknowledgement | **Behind** | `grep TitheHaptics` over the five Home files: zero hits, vs `RedesignShieldFlow`/`RedesignExitChain`/`RedesignSetupFlow`/`RedesignFulfillFlow`/`RedesignOnboardingContainerView`; `TithePillButton.swift:135-136,148`; `05-home.md:30` | No haptic on any Home act; the pill's press-settle is the only feedback and the quiet links, the alert card and the record card have no press state at all; the spec's "380ms rise" on the state block is not implemented (no `withAnimation`/`.transition` in any Home file). |
| Q8 · An artefact | **Behind** | `HomeIdleScreen.swift:163-208`, `HomeScreen.swift:746-778`; `05-home.md:37-56`; `HomeView.swift:316` | The record is one figure plus one comparison line; the five further blocks the spec puts in the same sheet (monthly standard, carried standing, WHERE IT REDIRECTS, upcoming, one insight) are unbuilt; nothing on Home is tappable into the ledger for a member in good standing. PC-11 (FD-65) covers the draw; the missing link does not. |
| Q9 · A published refusal | **Missing** | no "never" string in `HomeScreen.swift:782-832` or `HomeIdleScreen.swift:212-229` | Home says nothing about what Tithe never does. Covered by PC-8 (P-20, Settings + listing) — flagged here only because Home is the surface a member opens most. |
| Q10 · The end is the memory | **At** | `RedesignTerminalFlow.swift:22-26`; `HomeScreen.swift:431-438`; `05-home.md:83` | After a completed session Done returns to idle and the last thing is the calm two-line hero over a reclaimed figure that has moved; after a money early exit Home states the reclaimed time first, above the transfer card, exactly as the spec requires. The exception is a lapse (F2) and a latent hard-coded time (F6). |

## Findings

- **F1 · high · `HomeScreen.swift:736-737` + `RedesignHomeFlow.swift:98-113` · Q3, Q6.** The
  `.carried` Fitness standing renders `EmptyView()`, and plain `idle` routes to `HomeIdleScreen`,
  which has no standing section at all — so for the **first seven days** of a carried obligation
  (`FitnessDebt.alertThresholdDays = 7`, `FitnessDebt.swift:296`) Home shows nothing about it.
  Those seven days contain the entire earn-back window (`carryForwardDays = 2`,
  `FitnessDebt.swift:48`; `earnBackWindow = 48h`, `:178`). *Verified.* **Member experience:** a
  member who owes 1,500 steps a day for two days opens Home and reads "Decide where your attention
  goes." — the app is silent about the only thing they need to do, then a cream alert card appears
  on day 7. The shipped route draws a per-metric progress card with delivered-against-owed for
  exactly this window (`HomeView.swift:575-627`), and `05-home.md:44-47` specifies it in the
  redesign sheet too, so this is a redesign regression against both the code and the spec.
  **Effect if fixed:** the carry becomes a stated, deliverable fact instead of a silence followed
  by an alert — the strongest single Q3 move on this surface. **Cost:** medium (one card, the
  values already computed by `HomeView.standingCards`; no new copy, the spec names it). **New.**

- **F2 · high · `RedesignHomeFlow.swift:87-97`, `ObligationScreens.swift:56-124` · Q3, Q10.** A
  lapsed obligation swaps the entire Home tab for `ObLapsedScreen` — a dark statement screen with
  no photograph, no reclaimed figure, no record card, and `showsBack: false`. *Verified.*
  **Member experience:** the member's whole record disappears on the day they lapse, and Home
  becomes a lock reading "Reclaiming cannot start again until it does." `05-home.md:83` states the
  governing rule for the sibling state — "The reclaimed time is still stated first. What was
  gained is never hidden behind what is owed" — and the lapsed node breaks it. The copy itself is
  final and founder-reviewed and is not the problem; the **placement** is: a screen designed as a
  push destination is being used as a tab root. **Effect if fixed:** the lapse stops reading as
  erasure. **Cost:** low-medium (render the lapsed card inside the standard Home shell, as
  `.actionOutstanding` already does, rather than replacing the surface) — but it is a **founder
  draw**, because the node stands as drawn under FD-33. **New.**

- **F3 · high · `HomeScreen.swift:385-386` · Q1, Q6.** `.upcomingRelevant` has no block of its own
  and falls through to `idleBlock`, so a member with a scheduled session more than 60 minutes away
  sees "Your time is still yours." and one CTA. *Verified.* The shipped route draws
  `HomeUpcomingCard` (`HomeView.swift:1180-1187`) with the day, the hours, the app count and the
  stake; `05-home.md:56-58` specifies the same cell in the redesign sheet. **Member experience:**
  Home never answers "when", which is precisely the quality the gap analysis names as the largest
  evidenced lever (`gap-analysis.md` Q1). **Effect if fixed:** Home carries the cue the member
  already set, and `.upcomingRelevant` stops being a rank with no rendering. **Cost:** low (the
  cell is specified, the data is already on `HomeUpcomingSession`). Adjacent to PC-1 (FD-57), which
  asks for the cue on a *habit*; this is the cue on a *session* and is **new**.

- **F4 · medium-high · `HomeIdleScreen.swift:163-208`, `HomeScreen.swift:746-778`,
  `HomeView.swift:316` · Q8.** The record on Home is one figure and one comparison line, and
  nothing in it is tappable. Under the flag, `showLedgerFromLine` is set only by
  `actions.pendingDone` (i.e. from an obligation), so **a member in good standing has no route
  from Home into their ledger**; the only remaining route is the Profile tab's "Tithe History" row
  (`SettingsView.swift:730-732`), which opens the *shipped* `LedgerView`, not `RedesignLedgerFlow`
  (`HomeView.swift:833-847`). *Verified.* Five blocks `05-home.md:37-58` places in the same sheet
  — monthly standard, carried standing, WHERE IT REDIRECTS, upcoming, one insight — are unbuilt;
  `RedesignHomeMapping.Sources` (`:68-113`) does not even carry the monthly standard, though
  `HomeMetricModel` (`HomeView.swift:90-95`) already computes it. **Member experience:** the thing
  Tithe would have them mind losing is a number they cannot open. **Effect if fixed:** the artefact
  becomes reachable, which is the precondition for PC-11 (FD-65) to mean anything. **Cost:** low
  for the link, medium for the blocks. The *draw* is covered by PC-11; the **missing link and the
  two-ledger split are new**.

- **F5 · medium · five Home files, zero `TitheHaptics` calls; `05-home.md:30` · Q7.** Nothing on
  Home acknowledges an act in a register that is not speech: no haptic on the pill, the quiet
  links, the alert card or the record; and the spec's 380ms rise on the state block is absent (no
  `withAnimation`, `.animation` or `.transition` in any of the five files). *Verified by grep.*
  Five sibling redesign flows do call `TitheHaptics`, so this is a Home-specific omission, not a
  house rule. **Member experience:** "Start reclaiming", "Complete transfer", "Done" and "Try
  again" all land with a 90ms brightness dip and nothing else; the arrival beat is a hard cut.
  **Effect if fixed:** Fogg's mechanism is satisfied without a word of celebration — the thing the
  brand law explicitly permits. **Cost:** trivial for the haptic, low for the rise. Sibling of
  PC-9 (which puts `TitheHaptics.tap()` on a habit mark); this is the **same fix on Home's own
  controls and is new**.

- **F6 · medium · `HomeCommitFlowScreens.swift:62` + `RedesignHomeFlow.swift:126-135` · Q10.**
  `HomeReclaimedScreen.subLine` defaults to the literal `"Finished at 21:22."`, and the live flow
  constructs the screen without passing `subLine` — so the state would state a fabricated finish
  time to every member. *Verified.* It is **latent today**: `justReclaimed` is
  `phase == .completed` (`HomeView.swift:405`), and `RedesignTerminalFlow` covers that phase and
  returns to idle on Done (`:22-26`, whose own comment says "`homeReclaimed` stays behind FD-33").
  **Member experience:** none today; a wrong time on the calmest screen the moment the cover is
  lifted or the state is reached another way. **Effect if fixed:** a tripwire removed before it
  fires. **Cost:** trivial (thread the real finish time through, or make the parameter required).
  **New.**

- **F7 · low-medium · `HomeIdleScreen.swift:165-168`, `HomeCommitFlowScreens.swift:218-221` · Q5.**
  The record sheet draws a 38×4 drag handle and attaches no gesture; `05-home.md:32-35` specifies
  the sheet animating between `top: 583` and `top: 396` over 420ms. *Verified (no `gesture` /
  `Gesture` in either file).* **Member experience:** the one grabbable-looking thing on Home does
  not move — an affordance that states something untrue about the surface. **Effect if fixed:**
  either the raised position becomes the way into the fuller record (pairs with F4), or the handle
  goes. **Cost:** low to remove, medium to implement. **New.**

- **F8 · low · `HomeView.swift:833-847` vs `SettingsView.swift:730-732` · Q8.** Under the flag the
  same member reaches two different ledgers depending on the door: `RedesignLedgerFlow` from an
  obligation, the shipped `LedgerView` from Profile. *Verified.* **Member experience:** the record
  looks like two different records. **Effect if fixed:** one artefact, one drawing. **Cost:** low
  (point the Profile row at `RedesignLedgerFlow` under the flag). Pre-C7 hygiene; **new**, and
  properly S6's to own.

## Proposed changes

- **PC-S2-a (F1) — the carried standing card on Home.** Render the `.carried` case of
  `standingCard` (`HomeScreen.swift:736`) as the outlined progress card `05-home.md:44-46`
  specifies, and give `HomeIdleScreen` the same section so plain `idle` + carried shows it. Values
  come from `HomeView.standingCards` (already computed for the shipped route); copy already exists
  in `CopyBank.Home.carriedProgressFormat` / `carriedWindowFormat`. **Decision: eng + plan**
  (a plan amendment; no new copy, no money path).
- **PC-S2-b (F2) — the lapsed state inside the Home shell.** Draw the lapsed obligation as a card
  in the standard Home shell (as `.actionOutstanding` is drawn), keeping the photograph and the
  reclaimed figure above it, with `ObLapsedScreen` retained as the push destination it was designed
  as. The strings do not change. **Decision: FD** (the node stands as drawn under FD-33; this asks
  the founder to move it, not rewrite it).
- **PC-S2-c (F3) — the upcoming cell.** Build the `05-home.md:56-58` upcoming cell and give
  `.upcomingRelevant` its own block instead of `idleBlock`. Data is already on
  `HomeUpcomingSession`; the shipped card's strings (`HomeView.upcomingWhenLine` /
  `upcomingTimeLine`) are the precedent. **Decision: eng + plan**, with a **P-item** only if the
  cell's wording must differ from the shipped card's.
- **PC-S2-d (F4) — Home links to the record.** Make the reclaimed record card and the record sheet
  tappable into `RedesignLedgerFlow`, and point the Profile "Tithe History" row at the same flow
  (F8). No new copy. **Decision: eng + plan.** The *content* of the record is PC-11 (FD-65).
- **PC-S2-e (F5) — acknowledgement on Home.** `TitheHaptics.tap()` on the quiet links and the
  carried alert card and `TitheHaptics.action()` on the four pills, and the spec's 380ms rise on
  the state block through `TitheAnimation.motion(_:reduceMotion:)`. **Decision: eng** (it makes the
  code match `05-home.md:30` and the house animation rules).
- **PC-S2-f (F6) — no fabricated finish time.** Make `HomeReclaimedScreen.subLine` a required
  parameter and thread the real value, or delete the state's fixture default. **Decision: eng**;
  if the live string differs from "Finished at HH:MM.", it is a **P-item**.
- **PC-S2-g (F7) — the drag handle tells the truth.** Either implement the raised sheet position
  (pairs with PC-S2-d) or remove the handle. **Decision: FD** (a design draw).

## Not verified

- No build, no simulator, no screenshot diff was run (the brief is read-only), so every layout
  claim is read from source, not seen. The three states I would most want a picture of are
  `.upcomingRelevant` (F3), `idle` + `.carried` (F1) and `obLapsed` in-shell (F2).
- Whether `05-home.md`'s unbuilt sheet blocks were deliberately deferred by a plan ruling or simply
  not reached: I found no ruling naming them, but I did not read every plan report. The pre-C7 list
  (`redesign/must-fix-before-c7.md`, 12 open items per `STATUS.md:42`) may already carry some of
  this; I did not open it.
- Whether `justReclaimed` is reachable at all on a real device (F6) — e.g. after an app kill during
  `.completed`. I traced the cover binding and `returnToIdle`, but did not test phase restoration.
- Accessibility: none of the five Home files carries an `accessibilityLabel` or
  `accessibilityElement`. That is the a11y lane's finding, not the rubric's, and I did not check
  whether the primitives supply them.
