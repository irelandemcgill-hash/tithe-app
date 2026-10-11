# Delta register — TITHE-UI-SPEC-2026-08-11 vs build 28

The founder-authored UI spec (2026-08-11) is the design source of truth. This
register records what it SETTLES (previously queued rulings), what it CHANGES
about shipped build 28, and what it CREATES as new work — so nothing lands by
surprise and nothing is silently skipped.

## A. Rulings it settles

| # | Question (was queued) | Ruling |
|---|---|---|
| A1 | Ceremony parity veto | RATIFIED — one quiet cue for every terminal (§2.2). The `dc10f15` change stands; `.celebration` escape hatch can eventually be removed. |
| A2 | Delta chip register | Third form, supersedes shipped copy: "+8h 12m from July" / "Same as July" / "3h 08m less than July" — month NAME, signed, no red downward (§8.11). |
| A3 | Break-count line placement | Below the primary decision area; context not judgment (§11.1). Discharged screen: "There is no false decision screen" — no option cards, minimal. Copy becomes "Third early exit this week." (early exit, not break). |
| A4 | Does interrupted/partial time count as reclaimed? (task #40) | YES — reclaimed = actual elapsed time apps were successfully shielded inside a valid session, including partial sessions (1h 13m of a 2h window counts) (§8.12). ONE definition across Home / Clarity / history / notifications / recaps / companions. Implementation must define the force-quit/shield-revoked edge within "successfully shielded." |
| A5 | Monthly standard | Stays deleted unless a real member-defined standard exists in code; blessed as a future feature with §8.13's layout (subordinate to reclaimed). |
| A6 | Tab labels | Home (was "Dashboard") and Settings (was "Profile"). Schedule/Clarity/Community unchanged. |
| A7 | "RECLAIMED, ALL TIME" kicker wording | Superseded — the unified line gives way to WHERE IT REDIRECTS destination cards (§8.14–8.15). |
| A8 | Email/password auth (design-batch conflict) | Proposed, not shipped — designs may show it labeled as proposed (§5 Gate 2). |
| A9 | Method order scope (#35) | Re-ratified: every surface, always (§2.1). |

## B. Build-28 surfaces the spec makes non-compliant

| # | Shipped in 28 | Spec rule | Disposition |
|---|---|---|---|
| B1 | Hero all-time line uses " · " separators | Hard rule: no middle-dot anywhere (§8.2) | Quick-alignment lane; hero line is also superseded by B3 |
| B2 | 07b: "Without access, there's nothing to hold." | "hold" retired; direction: "Tithe needs Screen Time access to protect your window." (§6) | Quick-alignment lane (the byte-identical preservation rule for this copy is superseded by this ruling) |
| B3 | Hero: single unified reclaimed line | WHERE IT REDIRECTS destination cards, only used paths, verified/pending split (§8.14–8.15) | Home rebuild lane (with designer visuals) |
| B4 | Delta chip: "1h 30m more than last month" | A2 form | Quick-alignment lane |
| B5 | Terminal: "Complete." + "N minutes of focus earned back." (and "N of M minutes" default) | "2h reclaimed" direction (§12) | Quick-alignment lane |
| B6 | Home permanent modules: greeting/presence, method card, stats, weekly recap, audit card, habit card, ledger summary | Contextual only; scope guardrail (§8.16–8.17, §22) | Home rebuild lane |
| B7 | Reclaimed metric counts .completed/.earlyExit via one store while other surfaces read another (task #40) | §8.12 single definition incl. partial elapsed | #40 implementation, feeds Home rebuild |
| B8 | Tab labels Dashboard/Profile | A6 | Quick-alignment lane |
| B9 | "Third break this week." | "Third early exit this week." (§11.1) | Quick-alignment lane |
| B10 | "Continue without blocking" on 07b | Only if a meaningful non-shielded mode truly exists (§6) — product question REOPENED | Founder decision needed before touching |

## C. New work the spec creates

| # | Work | Home |
|---|---|---|
| C1 | Home rebuild: component system (Hero/Metric/Terms/Standing/Destination/Insight/Repair/Status), state precedence, Acts I–III with editorial imagery | Design-implementation program, after designer's visual pass on §23 |
| C2 | Insight engine — one Clarity-derived insight (e.g., before-noon reclaimed split), renders only with real data | New lane; data model work |
| C3 | Transfer states: attested vs verified vs pending (TRANSFER PENDING eyebrow) | Self-transfer engine UI (§8.9–8.10, §11.2) |
| C4 | WHERE IT REDIRECTS per-path verified/pending split | With C1 + self-transfer engine |
| C5 | "Your Data" Settings section (now fully spec'd incl. Calendar row, bank scope language) | Task #37, upgraded by §17 |
| C6 | Shield surface as a designed product surface | Design batch |
| C7 | Splash (800ms-delayed indicator) + auth screens | Design batch intake (screens 01+) |

## D. First-run flow comps intake (2026-08-12, "Tithe Flow" board)

Source of truth on disk: `scratchpad/tithe-flow-design/` (session scratchpad) —
`Tithe Splash.dc.html`, `Tithe Sign In.dc.html`, `Tithe Manifesto.dc.html`,
`Tithe Permissions.dc.html`, + brand/type CSS, grain.svg, typography tokens.
The board sequences Splash → Threshold → Manifesto → Permissions → Tabs (05 is
the in-flight program). Board captions saying "Calendar" (tab) and "Begin"
(Home CTA) LOSE to A6 and R5 respectively.

| # | Finding | Disposition |
|---|---|---|
| D1 | Splash: comp defines `subheadingLine1/2` copy props ("The world profits from your attention." / "It is time you did too.") but the markup renders only mark + wordmark — the board caption claims "the locked logo subheading" | FOUNDER: is the subheading in or out? |
| D2 | Splash: 800ms-delayed load indicator (fast launch shows nothing) | Matches C7; implement as specced |
| D3 | Manifesto beat-5 closer default has a typo: "You already know what its worth, now reclaim it." (its → it's; comma splice) | FOUNDER copy call before shipping |
| D4 | Manifesto beat order Future → Fitness → Philanthropy ("Your future. Your fitness. A cause you believe in.") | ✓ complies with §2.1/R3 |
| D5 | Manifesto final CTA "Set the terms" | Allowed — R5 is scoped to the idle-Home action only |
| D6 | Permissions: comp carries TWO philosophies for the Notifications step. Props defaults: "Don't leave it to willpower." / "Allow notifications so Tithe can remind you when a session is coming up, keep you on track…". Code STEPS fallbacks: "The shield arrives when you reach for the feed." / "That is all Tithe will ever send you." / footnote "No reminders. No encouragement. No streaks." These CONTRADICT (reminders promised vs forsworn) and the second matches spec §2.2's register | FOUNDER ruling required |
| D7 | Permissions adds a Notifications ask the current onboarding does not have; product wiring exists (session reminders? shield-only?) must match whichever copy wins D6 | Blocked on D6 |
| D8 | Permissions Health footnote: "Tithe reads step count and active minutes. Nothing else." — FALSE as written: the app also reads calories and workouts (fitnessPrimaryType benchmarks). "Nothing else" is a legal-adjacent overclaim | FOUNDER + copy must be made code-true (counsel pattern: claims cut to code-true) |
| D9 | Sign In: email+password panel with "Create account" — A8 ruled email/password auth is PROPOSED, not shipped | Implementation ships threshold + Apple path; email panel held behind A8 until auth ships |
| D10 | Sign In trial-terms line: "Fourteen days, then $9.99 a month or $79.99 a year. All are invited. Not all will stay." | FOUNDER: money copy — must match the live StoreKit config before shipping |
| D11 | R8 sweep needed: paper ink `#2B1F14` family (Splash/Permissions THEME), Permissions espresso ground `#2B1F14` → `#1E1515`; near-espresso unenumerated values (deviceBg `#181110`, scrims `rgba(20,14,14,·)`/`rgba(20,14,12,·)`, sign-in gradient `rgba(24,18,18,·)`) → R8-spirit recolor, alphas preserved (imagery-lane precedent) — each flagged as judgment at the site | Mechanical, per lane |
| D12 | Imagery: Sign In full-bleed (woman-lamb-ledge) + Manifesto 5 beats (poolside-towel, convertible-cream, journaling-blue-sofa, whiskey-cash, lamb-velvet) — all become R9 slots; scrim/geometry in the slot component | Slots registered per lane, R9 |
| D13 | Fonts: comps require Neue Haas Bold/Medium/Roman + Futura Cyrillic Book — the app already bundles equivalents (TitheTypography faces) | No new fonts |

### D-rulings (founder, 2026-08-12)

- **D1 RULED: subheading OUT of the splash** (recommendation accepted: seen every
  cold launch, unreadable on fast ones, dulls with repetition; the line already
  headlines the sign-in about panel). One documented mount point remains at the
  lockup for reversal.
- **D3 RULED:** the manifesto closer becomes "You already know what it's worth.
  Now reclaim it."
- **D6 RULED: REMINDERS.** The notifications step ships the props-default
  register ("Don't leave it to willpower." / "Allow notifications so Tithe can
  remind you when a session is coming up, keep you on track, and let you know
  when your time has paid off."). This supersedes the STEPS-fallback "no
  reminders, no streaks" register FOR THIS SURFACE. Product wiring must make
  the three promises code-true (upcoming-session reminder, on-track, value
  delivered) — any unbacked promise is reported before the copy ships, never
  shipped as aspiration.
- **D8 RULED:** Health footnote becomes "Tithe reads steps, active minutes,
  calories, and workouts — only what verifies your goal. Nothing else."
  (code-true set; keep in sync with entitlements).
- **D10 RULED: pricing CONFIRMED as written** ("Fourteen days, then $9.99 a
  month or $79.99 a year."). Founder's reply was the single word "correct",
  interpreted as confirmation — if the intent was "correct the numbers," this
  ruling reverses on receipt of the real figures.
- **R10c** (same round): iOS 26 system pill accepted as satisfying R10a.

### D-rulings, second round (founder, 2026-08-13)

- **D14 RULED: onboarding RE-SEQUENCES to the board's order** — Splash →
  Threshold (sign-in) → Manifesto → Permissions → setup. A dedicated lane after
  the current flow wave merges; the Manifesto un-orphans onto the new edge.
- **D15 RE-RULED (2026-08-13): on-track notification DROPPED for now.**
  Consequence under D6's never-ship-aspiration clause: the phrase "keep you on
  track" is CUT from the notifications-step copy. The sentence becomes: "Allow
  notifications so Tithe can remind you when a session is coming up and let
  you know when your time has paid off." — both remaining promises are backed
  in code (10-minute heads-up per D16, session-complete notice). Revisit the
  feature only if the founder reopens it.
- **D16 RULED: 10-minute heads-up for BOTH scheduled and calendar sessions.**
  Changes the existing 5-minute scheduled reminder to 10; wires the dormant
  calendar alert at 10. Lane dispatched.
- **D17 RULED: manifesto closer renders at the beat copy's font size** (28pt,
  sentence case retained). At that size it classifies as WCAG large text, where
  the measured 3.4:1 worst case passes AA-large; the 0.56 board wash stands.
- **D18 RULED: DROP the kickers** (2026-08-13, from the kicker visual). The
  permissions steps render no eyebrow labels — the headline stands alone,
  matching what the comps actually draw. Scope: the four permissions-step
  kickers (comp-defined but never comp-drawn). Comp-DRAWN small-caps labels
  elsewhere (e.g. the sign-in panel kicker) are untouched; R6's eyebrow
  convention for genuinely drawn micro-labels stands.
- **D10 RECONFIRMED: pricing correct as written.**

## E. Shield surface intake (2026-08-13, "Tithe Shield" comp — C6 delivered)

Comp on disk: `scratchpad/tithe-flow-design/Tithe Shield.dc.html`. It is the
IN-APP session surface (per the founder: "in-app shield screen"), NOT the
DeviceActivity ShieldConfiguration — no platform-constraint conflict. Three
states: active shield (wordmark, uppercase session name, "Redirecting to
Future" method line, 296pt 64-tick ring with mm:ss countdown + "time left",
"Stay Focused" skye CTA, "Unlock Options" text action), the unlock bottom
sheet ("End this window early?" / "These are the terms you set. Unlocking now
redirects them." / stake + time-left cards / "Stay in the window" /
"End early and redirect"), and the ended state ("This window ended early." +
stake "to Future" + "Shields are down. The transfer shows on Home once it is
pending." + "Back to shield"). Backdrop enum espresso (radial
#342624→#1A1211→#0E0908) / photo (journaling-blue-sofa + 5-stop scrim).

| # | Finding | Disposition |
|---|---|---|
| E1 | Maps to the EXISTING active-session cover + early-exit flow — which Slice B3 just relocated into `HomeView`. The lane MUST wait for Slice B's merge or it edits a surface mid-relocation | Sequencing: after B merge |
| E2 | "to Future" lines are method-examples: render the member's ACTUAL method (R3 vocabulary), all three paths | Lane requirement |
| E3 | The unlock sheet is the MONEY-method exit shape; fitness has the audited two-card decision (R1) and charity its settlement flow (P0-2). The comp RESTYLES the exit entry; consequence logic and method-specific flows are UNTOUCHED (founder-gated) — the sheet's "End early and redirect" routes into the existing exit machinery | Lane constraint, hard |
| E4 | Ended copy "The transfer shows on Home once it is pending." promises the transfer-pending Home state — honestly UNREACHABLE until the self-transfer engine lands (TransferEngineGate). Shipping it verbatim promises what the app cannot show | FOUNDER or code-true rewrite (candidate: the unsettled-line vocabulary Home actually renders) |
| E5 | New near-espresso families: ground #100B0A, radial #342624/#1A1211/#0E0908, sheet #241A16, scrims rgba(20,14,12,·)/rgba(16,11,10,·), overlay rgba(10,7,6,0.55) | R8-spirit per lane, judgments at site |
| E6 | Photo backdrop variant → R9 slot (`shieldBackdrop`) if it ships; espresso is the comp default | Lane registers slot, espresso default ships |
| E7 | "Stay Focused" CTA: an imperative, but names the member's own choice — judged not §2.2 cheering; flag for the founder's copy read regardless | Copy queue |

- **D19 RULED (2026-08-13): calendar sessions start AT THE EVENT TIME**, not at
  detection. The 10-minute heads-up (D16) fires before the event; the shield
  engages when the event begins. This resolves the reminders review's I4
  structurally — the heads-up becomes real on the happy path. Consequence
  timing changes with it (a session no longer begins up to 15 minutes early),
  ruled by the founder directly. Implementation: its own scoped lane on the
  session-reminders terrain AFTER that lane's closeout merges; the start
  mechanism should ride the same machinery schedule-based sessions use to
  start at a wall-clock time, not a new invention. E4 (shield ended-copy
  transfer line): founder deferred — remains open.

- **D19 lane inherits** (reminders re-review minors, 2026-08-13): m1 restore the
  rescan-no-op-when-sync-off pin (guard is correct, pin was deleted with the
  bug-blessing test); m2 sweep `first`'s own alert unconditionally (zero-length
  event edge); m3 forward-reference D19 at the FOUNDER-PENDING marker and the
  NotificationService timing caveat.

## F. Terms Layouts intake (2026-08-13, "Tithe Terms Layouts" board → SetTermsA / SetTermsADark)

The board is a wrapper; the screen is `SetTermsA.dc.html` (light) and
`SetTermsADark.dc.html` (espresso). This is the **Session Setup** surface — the
comp's answer to "Set the terms", and the most functionally dense screen in the
program. Two steps in one component:

**Path step** — full-bleed photo cards, one per method, order Future → Fitness →
Philanthropy (✓ R3/§2.1), each showing name + destination ("Chase savings 4021",
"Apple Health", "Red Cross") with the current one dotted in skye.
**Terms step** — PINNED header (path selector chevron, destination, a 62pt
amount, unit line, note, a drag slider with range labels, and for fitness a
four-chip unit picker: Steps/Calories/Minutes/Workouts) over a SCROLLING body:
"The window" (Starts / Ends / Length rows), a calendar-suggestion card ("Deep
Work is on your calendar, 9:00 AM to 11:30 AM." + "Use this window"), a
"Shield during calendar events" toggle with its calendar named, "Shielded"
(app icons + count), "Recurring" (repeat toggle + seven day chips), and a
pinned bottom CTA pair "Begin the session" / "Save for later".

| # | Finding | Disposition |
|---|---|---|
| F1 | This CONSOLIDATES surfaces the app currently splits: session setup, the amount entry (Screen9-era), method choice, app selection entry, and schedule creation (repeat + days). Implementing it is a re-architecture of Session Setup, not a restyle | Needs its own plan/slices; do NOT dispatch as one lane |
| F2 | The dollar slider uses an EXPONENTIAL curve (min 10, max 500, exp 2.2) with variable step (5/10/25 by band). The app today takes a typed amount. Slider-only removes exact entry — and money entry is founder-gated | FOUNDER: slider, typed, or both? |
| F3 | Fitness units: Steps/Calories/Minutes/Workouts with bases 15000/500/45/3. The app's benchmarks exist (stepsBenchmark, caloriesBenchmark, activeMinutesBenchmark, workoutsBenchmark) — verify the comp's ranges/steps against what the code accepts, and that switching units doesn't silently re-baseline a member's configured goal | Lane must reconcile; report mismatches |
| F4 | "Redirected only if the window ends early." — ✓ code-true for money paths. Fitness note "Carried until the steps are delivered." ✓ R2 vocabulary | Compliant |
| F5 | "Shield during calendar events" + named calendar: the app has calendarSyncEnabled; naming the calendar ("Work calendar") requires reading the selected calendar's title — verify that exists | Lane check |
| F6 | The calendar suggestion card reads a real upcoming event and offers its window. Under D19 the app already ingests upcoming events; this surfaces one as a suggestion — new but backed | Buildable |
| F7 | "Save for later" — a saved-but-unstarted session. The app has presets (save-preset sheet). If "Save for later" ≠ preset, it is a NEW concept (a draft session) with no engine behind it | FOUNDER: preset, or new draft concept? |
| F8 | Repeat + day chips inside setup = creating a recurring schedule from the session screen. The app has a separate schedule editor; this merges the two entry points | Founder/product: merge or keep separate? |
| F9 | Destinations shown as concrete account names ("Chase savings 4021", "Red Cross") — the app must render the member's REAL linked destination or omit; never a placeholder name | Lane requirement (§2.3) |
| F10 | Light AND espresso variants both supplied (SetTermsADark) — this screen ships adaptive, unlike the espresso-only flow screens | Both modes required |

### F-rulings (founder, 2026-08-13)

- **F2 RULED: the SLIDER is the amount control.** The comp's exponential curve
  ($10–$500, exp 2.2, step 5/10/25 by band) replaces typed entry for money
  paths. Implementation must keep the resulting figure exact and legible at the
  62pt display, and the stored amount is what the slider yields — no hidden
  rounding at write time that the screen didn't show.
- **F7 RULED: "Save for later" IS the existing preset feature, renamed.**
  Naming delegated to implementation ("as best fit"); the pick, one-line
  reversible: member-facing CTA stays the comp's **"Save for later"**, and the
  collection those saves land in is renamed from "Presets" to **"Saved terms"**
  (matches the screen's own name, "Set the terms", and the comp's "window"
  vocabulary for the time span). Every member-facing "preset" string follows;
  the internal type names may stay `Preset*` (documented as the same thing).
- **F8 RULED: repeat + day chips are a SECONDARY path to creating a recurring
  saved window** — the schedule editor remains the primary surface and is NOT
  replaced. The chips must create through the SAME `ScheduleService` path the
  editor uses (no parallel engine), and a member who already has schedules is
  the expected case.

### Founder rulings, 2026-08-13 (second batch)

- **F2a RULED: the amount cap rises to $200.** `TitheAmountPolicy.cap` 100 → 200
  AND the backend's `MAX_TRANSFER_AMOUNT` must move with it — a client that can
  set a stake the server refuses is the failure this ruling exists to avoid.
  Both in one lane, with a test pinning that the client cap never exceeds the
  server's. The Terms slider's track then runs $10–$200 (F2's curve unchanged).
  > **SUPERSEDED IN PART, 2026-08-13 — read the falsification below before
  > acting on this entry.** The second clause is false: there is no
  > `MAX_TRANSFER_AMOUNT` and no server ceiling to move. The symbol was deleted
  > with Dwolla in `7c93a00` (founder ruling 2026-08-06); I supplied it from
  > stale documents and it framed this ruling on a premise that did not hold.
  > The ruling itself stands and shipped — cap 200, client-only. See the F2a
  > falsification entry and the re-ruling further down this section, and task
  > #54 for the one server surface that reads an amount at all.
- **G1 RULED: commission a replacement for the trial-ending notice** (Slice B
  review Important 1 — the retired TrialBannerCardView notified on each of the
  final days and carried the only in-Home path to plans; the surviving one-shot
  modal does neither). Build a §22-compliant contextual module: renders only in
  the final days of trial, states the fact without exhortation (§2.2), carries
  one path to plans, and disappears when the trial ends or the member
  subscribes. Copy to the founder before it ships.
- **G2 RULED: persist the algorithm audit and build a save mechanism** (task
  #51). The audit's closing sentence ("Your audit is saved. You can revisit it,
  or run it again, whenever your patterns shift.") becomes true: the member's
  platforms, ratings and commitments persist, restore on re-entry, and are
  retrievable later. Deletion inventory: task #42 — the audit is member data.
- **E4 / impact lines / Home date row:** visuals delivered (three-rulings
  artifact, 2026-08-13); awaiting the founder's picks.
- **Imagery:** final photography deferred by the founder ("images to come
  later"); the interim blue-suede placeholder ships meanwhile (task #46 open).

### F2a — PREMISE FALSIFIED, ruling paused (2026-08-13)

The F2a ruling ("client and server move together") was recorded on a premise I
supplied and that is **false**: there is no `MAX_TRANSFER_AMOUNT`, no
server-side amount ceiling of any kind, and no transfer path to put one on.
The Dwolla integration was deleted in `7c93a00` — the founder's own ruling of
2026-08-06 — a week before F2a was ruled. Verified: zero hits in
`backend/functions/index.js` and `backend/firestore.rules`; the only server
read of an amount is `onConsequenceRecord`'s stats increment (`index.js:703`),
bounded below (`> 0`) and not above; `SavingsConsequenceService.liveTransfer()`
is a documented stub; the charity path settles on Every.org's own checkout, so
Tithe's server never sees that amount either.

**Where the false premise came from:** seven documents still describe the
`$100` server cap as live, one of them (`.claude/agents/tithe-payments-eng.md`)
handing future agents confident line-number anchors into deleted code. The
Dwolla removal swept the code and left every document that described it.

The invariant F2a exists to protect has no enforcement point today because
nothing server-side ever accepts a stake. The ceiling belongs with the
replacement rail (self-transfer, D1 / Decisions #23–#27) — `firestore.rules:48`
already reserves `titheAmount`/`titheMethod` as server-authoritative for it.

**Founder fork, pending:** (a) raise the client cap to $200 now and make the
$200 ceiling a landing requirement of the self-transfer rail plan; (b) hold the
cap at 100 until that rail exists; (c) raise, and separately bound the stats
aggregator (a real but DIFFERENT gap — a forged client `amount` inflating
community totals).

Two items needing doing under any option, both found by the lane that refused
to proceed: the doc drift above, and a SECOND hardcoded cap at
`ScheduleEditorView.swift:199` (`min(max(newValue, 1), 100)`) that does not
route through `TitheAmountPolicy` and carries floor 1 instead of 10 — it would
have kept truncating at $100 after the policy moved.

### F2a RE-RULED + E4 RULED (founder, 2026-08-13)

- **F2a → option (a): raise the client cap to $200 now; the $200 server
  ceiling becomes a landing requirement of the self-transfer rail plan (D1).**
  Recorded honestly: this ships an unenforced cap, because there is nothing
  server-side to enforce it against until that rail exists. The rail's plan
  MUST carry the ceiling as an acceptance criterion, not a nice-to-have.

  **Short plan (per CLAUDE.md's plan-first calibration — a constant change):**
  1. `Tithe/Services/OnboardingStore.swift:11` — `cap: Double = 100` → `200`;
     correct the doc comments at `:6-8` and `:143-144` that claim server
     mirroring (they are the drift that produced the false premise).
  2. `Tithe/Screens/Screen9_Amount.swift:117` — member-facing copy
     `"From $10 to $100."` → `"From $10 to $200."` (old→new verbatim in the
     lane report); stale comments at `:86-88`, `:103` corrected.
  3. `Tithe/Screens/Schedules/ScheduleEditorView.swift:199` — the second,
     independent clamp `min(max(newValue, 1), 100)` routes through
     `TitheAmountPolicy.floor...cap` (task #53 folded in here, since leaving it
     is a silent $100 truncation the moment the policy moves).
  4. Pin: `TitheAmountPolicy.cap == 200`, and a test asserting the schedule
     editor's clamp admits 200 and refuses 9. Mutants: cap back to 100 → the
     pin dies; the editor's literal restored → the clamp test dies.
  5. Floor rises by the new tests; gate under the house protocol.
  Explicitly NOT in this lane: any server change (there is nothing to change),
  and the F2 slider (that is the Terms plan's Task 2).

- **E4 RULED: delete the line entirely.** The shield's ended state drops
  "Shields are down. The transfer shows on Home once it is pending." — the
  founder judged it redundant: the figure and its destination directly above
  already carry the fact. The Shield lane's ended state is now unblocked and
  ships with headline + figure + "to <method>" + "Back to shield", nothing
  else.

  **E4 RE-RULED 2026-08-13 — READING (ii). The ended-state SCREEN goes, not
  just the line.** Founder, verbatim: *"Reading B — remove the whole ended-state
  screen. After ending a session early, the member lands on Home instead. Home
  already shows the stake, its destination, and the unsettled line — so a
  dedicated screen that repeats all that a second later is genuinely
  redundant."*

  Consequences for the Shield lane, which is now unblocked:
  - The comp's third state (headline "This window ended early." + stake +
    "to <method>" + "Shields are down…" + "Back to shield") is **not built**.
    The lane ships two states: the active shield and the unlock sheet.
  - After "End early and redirect", the exit routes through the existing
    consequence machinery and the member lands on **Home**. The lane must
    verify Home already renders the stake, its destination, and the unsettled
    line at that moment — if any of the three is missing or delayed, say so
    before deleting the screen, because the ruling's premise is that Home
    already carries them.
  - E3 is unchanged and still hard: consequence logic and the method-specific
    exits (fitness's audited two-card decision, charity's settlement flow) are
    founder-gated and untouched. This ruling removes a confirmation surface, it
    does not change what ending early *does*.
  - Nothing to delete in shipped code — verified 2026-08-13, zero matches for
    the ended-state copy in `Tithe/`. This is a "do not build" ruling.

  ---

  **AMBIGUITY FLAGGED (resolved above; kept for the record) — the Shield lane must not resolve this on its own.**
  The founder's words were: *"The shield's ended state (E4) - remove it
  entirely. its redundant and unnecessary."* Two readings survive that
  sentence. **(i)** Remove the LINE — the reading recorded above, taken
  because the E4 row is itself about that one sentence. **(ii)** Remove the
  ENDED STATE SCREEN — also coherent, and arguably the more literal reading
  of "the shield's ended state … remove it entirely": after an early exit the
  member could land straight on Home, which already renders the stake, its
  destination, and the unsettled line. A dedicated confirmation screen that
  repeats what Home shows a second later is exactly the kind of redundancy the
  founder has been cutting.
  Nothing is blocked by the ambiguity today: **E4's copy exists only in the
  comp, not in shipped code** (verified 2026-08-13 — zero matches for "shows
  on Home once it is pending" in `Tithe/`), and the Shield lane is not
  dispatched. But reading (ii) changes the lane's shape, not just its copy, so
  the lane must carry the founder's answer, not this interpretation. Asked.

## H. The transfer rail — RULED 2026-08-13: Tithe witnesses, it never moves

The largest open question in the program is closed. Founder ruling, verbatim:

> The user moves their own money (a transfer between their own checking and their
> own savings, made through their own bank) and Tithe verifies the transfer
> afterward, read-only, through Plaid data the user consented to share. Tithe
> never initiates a transfer, never transmits funds, never holds funds, and never
> instructs a financial institution. The app's role is reduced to witnessing that
> a transfer the user chose to make actually occurred.

**Mechanism:** Plaid **Transactions** plus the **Transactions Refresh** add-on
(`/transactions/sync`, `/transactions/refresh`, `SYNC_UPDATES_AVAILABLE`).

### What this settles

- Dwolla is not coming back, and no processor replaces it. Tithe is never a party
  to the movement of funds.
- The consequence is **real** — the member's own money genuinely moves — without
  Tithe touching it.
- Every claim in the product must now be written to this shape: Tithe *witnessed*
  a transfer; it did not make one.

### Verified state of the integration as of this ruling

| Fact | Detail |
|---|---|
| Link token requests | `products: ["auth"]`, `required_if_supported_products: ["identity"]` (`index.js:131-132`). **Transactions is not requested.** Adding it changes the Link token and therefore requires a **new Link flow and fresh consent**, including for already-linked members. |
| Accounts linked | **One** — the destination. `LinkedAccount` holds `institutionName`, `accountName`, `accountMask`, `accountType` ("checking"/"savings"). The source account is not linked and need not be. |
| Webhooks handled | `ITEM` and `AUTH` only; `index.js` explicitly ignores every other `webhook_type`. **`SYNC_UPDATES_AVAILABLE` would be dropped today.** |
| Transfer callables | None. Verified — nothing in `index.js` executes a payment. |

### Design position taken into brainstorming (not yet ruled)

**Witness the destination side only, with minimal history.** A transfer into
savings is observable as a *credit arriving in the account already linked*. The
checking side is not needed, so it should not be requested. Combined with the
smallest workable `transactions.days_requested`, this keeps the data Tithe sees
close to the question it is asking.

This matters beyond tidiness: Transactions returns up to 24 months of a member's
complete financial life — every merchant, category and location. Ingesting that
to confirm one $25 credit would contradict the posture this product has held
everywhere else, and it lands directly on three open items: the privacy
nutrition label (undeclared), task #42 (deletion leaves member data standing),
and the counsel escalations.

### Open, and blocking the design

**What happens when the witness cannot confirm?** Transactions post over 1–3 days;
a member may bank somewhere Plaid cannot reach; an Item can disconnect; a match
can be ambiguous. Whether an unconfirmed obligation stays open, settles on the
member's word with the witness as corroboration, or settles only on the witness,
decides what Tithe *is*. Founder question outstanding.

## 2026-08-31 — Slice sequencing (founder ruling, multiple-choice)
Order after audit-deltas: **Onboarding redesign → Worthy Habits** (funnel/submission risk
retired first; terms-binding spec + shield-hold-ceiling research matures meanwhile).
Worthy Habits design authority: scratchpad/design-drop-2026-08-31/.../WORTHY_HABITS.md;
terms-binding requires full recon+spec (session engine) before any build.

## 2026-08-31 — Onboarding-redesign spec rulings (founder, multiple-choice)
- OB-1 startingSchedule: HYBRID — personalized intake quiz survives underneath; the REVEAL
  renders in the node's visual grammar (fact rows, "Looks right" / "Start from nothing");
  celebration's "tomorrow at 7" derives from the real earliest block. Reveal copy needs
  founder/CMO/designer three-way reconciliation at spec time.
- OB-2 Fitness rail: PROTOTYPE SINGLE-UNIT model adopted ("How do you want it measured?"
  steps/calories/minutes/workouts → "How much?"). Supersedes the shipped compound
  steps+active-minutes model; FitnessConsequenceService goal handling needs its own recon
  in the spec (engine change, not restyle).
- OB-3 Fork: cells OVER photograph (woman-lamb-ledge; new forkBackdrop slot, shared with
  celebration) — scrim/legibility discipline per the commit-screens precedent.
- OB-4 Paywall: shipped documented rulings STAND (CTA "begin the practice", no discount
  framing, compliance fine print); one line goes back to the designer so the next bundle
  reflects them. celebration's "Take your Tithe." line is replaced (brand-reserved phrase).
Recon inventory: scratchpad/onboarding-redesign-recon.md (S6/M8/L8, 8 new imagery slots,
2 new photographs needed before the Sept 12 finals gate).

## 2026-08-31 — TESTFLIGHT EMBARGO (founder ruling, standing)
> **2026-09-23: lifted for ONE build by §T addendum 22 ("lift the embargo for one build"), moved the same day from build 29 to build 30 by §T addendum 23. Still standing for every other build.**
Quotable: "I don't want to push anything out to TestFlight until we have a fully cohesive,
comprehensive, in-app experience with every single screen reflecting the updated design.
[Copy, fine print] can be iterated on after this — our main goal right now is front-facing,
front-end design consistency."
Effect: NO new TestFlight builds until the full-app design-coverage matrix (all prototype
nodes) reads design-built. Branch merges continue as internal plumbing. Priority order for
all slices: visual/structural fidelity FIRST; copy iteration trails and never blocks a
visual gate. Tabs & Surfaces slice scope = EVERYTHING (incl. Community/Schedule, founder
Q2 2026-08-31); Habits + Tabs run in PARALLEL worktrees with a hard file-ownership border
(Habits owns Clarity+Settings; Tabs owns Ledger/fitness/Home/Community/Schedule).
ug 30 audit deltas — landed, routed, and deferred (2026-08-31, `audit-deltas` plan)

Source: the v2 design-drop audit (`scratchpad/design-drop-2026-08-30/design_handoff_tithe_app
/feedback.md`, two Aug 30 sections) + founder rulings R-V2-1..4, quotable grant: *"approved on
all four rulings and the sequencing, proceed"* (2026-08-30 — recorded in the core-loop ledger,
preserved at `scratchpad/core-loop-gate-evidence/progress.md`). Landed via
`.planning/plans/2026-08-31-audit-deltas.md`, branch `audit-deltas`.

### I.1 — R-V2-1..4, ruled

| # | Ruling | Disposition |
|---|---|---|
| R-V2-1 | Manifesto cold-open CTA "Begin" → "Continue" (fill-only morph, label constant across all 5 beats) | **SHIPPED** — `CopyBank.Manifesto.ctaFinal` (`Tithe/Utilities/CopyBank.swift:73`), commit `209300b` |
| R-V2-2 | Ledger status wording "Reached" → "Verified" | **DEFERRED** — lands nothing now; see I.2 |
| R-V2-3 | "Habits removed entirely" | **FLAGGED-NOT-ADOPTED**, amended 2026-08-31 — see I.1a |
| R-V2-4 | `CopyBank.ScreenTimeFailure.cancelledHeadline` clarified | **CLARIFIED, no code change** — this string (`Tithe/Utilities/CopyBank.swift:185`, "Tithe needs Screen Time access to protect your time.") is the Home re-authorization repair surface, NOT the onboarding permissions register. It stays. The onboarding permissions-register change (separate copy, a different screen) routes with the onboarding-redesign slice — see I.3. |

**I.1a — R-V2-3 AMENDED (founder override, 2026-08-31), quotable:** *"strike task 4 entirely, i
do want the habits feature included."* This supersedes the audit's acceptance under R-V2-3. The
Aug 30 audit's "Habits removed entirely" item is now **FLAGGED-NOT-ADOPTED** — Habits stays.
Nothing in `HabitsView` (or its supporting models/sheets) was touched; the struck removal
enumeration that would have executed it is preserved in git history at `57abe16` should it ever
be revisited. See `.planning/HABITS-FEATURE-HANDOFF.md` for the feature's definition, ethos
rationale, and roadmap — including the note that the v2 prototype's Clarity node still omits any
Habits treatment, a gap for the next design iteration, not a build gap.

**Two further Aug 30 audit locks landed the same round, not individually R-V2-numbered in the
source materials:**

| Surface | Lock | Commit |
|---|---|---|
| Ledger status colors | "status colors neutralized — Pending in baby blue, everything else cream (no green-success/amber)" | `1a4e557` — `OutcomeTone.color` (`Tithe/Screens/LedgerView.swift`) |
| Fitness exit escape label | "Continue session" → "Keep reclaiming" (matches commitUnlock's keep-CTA register) | `cdf3f81` — `CopyBank.FitnessExit.goBackLabel` (`Tithe/Views/FitnessExitDecisionView.swift`) |

Minor deferred out of the Ledger tone lane's scope: `achStatusColor`
(`LedgerView.swift:885-886`, ACH transfer strings — a different code path) still maps
success/destructive green/red. Founder decides at a future audit pass whether "neutralized" is
screen-wide.

### I.2 — R-V2-2 deferred: the "Reached → Verified" wording, and its counsel notice

**Lands nothing now.** The v2 prototype's own Home settled hero still reads "reached Future"
(`"Tithe Tabs.dc.html":179`) — "Verified" belongs to the prototype's Ledger row shape, which is
NOT built. Shipped Ledger rows say settled/Completed/Carried/Outstanding — no "Reached", no
"Claimed." Verified-in-code 2026-08-31: zero matches for "Reached" or "Claimed" as a Ledger
status string in `Tithe/Screens/LedgerView.swift`.

**Requirement recorded, to be inherited by whichever lane rebuilds the Ledger/Tabs surface:**
1. The wording change itself ("Reached" → "Verified", or whatever the rebuilt row shape's own
   verbatim ends up being — the source node had not shipped a final string as of this audit).
2. **A one-line counsel notice must accompany it.** The source materials do not specify the
   notice's exact text — recorded here as a REQUIREMENT, not invented copy, per the sourcing
   rule (no claim about what the app says is asserted without a code citation, and no future
   claim ships without counsel review first). The Ledger/Tabs rebuild lane must draft that line
   and clear it with counsel before "Verified" ships, the same posture Section H's transfer-rail
   ruling already established for every witness-shaped claim in the product ("Tithe *witnessed*
   a transfer; it did not make one").

Only the audit's COLOR neutralization (I.1's second table) applies to the shipped Ledger today.

### I.3 — Routed onboarding strings (verbatim), locked requirements for the onboarding-redesign slice

Shipped copy on these onboarding screens matches NEITHER the audit's before nor after text —
they are that slice's copy targets, not this plan's. Recorded here so the onboarding-redesign
plan inherits them as locked requirements rather than rediscovering them:

| Screen | String |
|---|---|
| How it works | "Step away early and your Tithe moves." |
| Algorithm audit | "All that apply." |
| Algorithm audit — noted/reflection | "You want your mornings back. Nothing is set yet. You set your own Tithe." |
| Permissions register | "Tithe shields through Screen Time" |
| Permissions register | "It closes only the apps you choose, for the time you set" |
| Permissions register — done-sub | "Set the terms. Start reclaiming." |
| The fork — fitness cell | "Your Tithe is repaid in movement." |
| Celebration / starting-schedule | "You start reclaiming tomorrow at 7." |

### I.4 — No-op items (verified-in-code 2026-08-31, nothing to build)

**Already done, no work required** (prior R8/B2 rulings already shipped it):
- Permissions CTA red → blue.
- The denied-state "cannot hold" removal.

**Never existed in shipped code, no work required** — the three items:
1. "Session defaults" row.
2. "Keep it accruing" card.
3. `endRemainLine`.

## 2026-08-31 — Imagery finals: founder-provided (ruling)
Quotable: "I will provide the assets. No need to create new ones." The tithe-imagery
candidate-batch track for the two new onboarding scenes (fork/celebration; audit-noted)
is STOOD DOWN — no generation, no top-up needed. Founder delivers final photography;
prototype placeholders ship as dev defaults until swap-in (imagery gate ~Sept 12).
Drop point: /Users/irelandmcgill/Tithe/imagery-finals/ (slot-named files preferred).

## J — Tabs & Surfaces rulings (founder, 2026-08-31, multiple-choice answers)

Recorded in full in `.planning/TABS-SURFACES-RECON-2026-08-31.md`. Register-grade entries:

| ID | Ruling |
|---|---|
| J.1 | fitnessExit adopts the comp's 2-card deck (Carry it forward / Keep reclaiming); charity relocates to obDebtSettle. Engine re-route staged as a proposal (money-path adjacent). |
| J.2 | **Community: founder overrides the round-3 CMO curated-model ruling** — the comp's peer-shared-moments feed comes into v1 scope. The CMO curated ruling is SUPERSEDED. |
| J.3 | schedPerm: banner ruling retired; comp's full-screen permission takeover ships with the week-view rebuild. |
| J.4 | setData: derivative screen built in-house now; "Export everything" is an honest support-mail request for v1; real JSON export post-submission. |

## K — Founder review of the two slice specs (2026-08-31, twelve-flag table)

Specs revised in place the same day; this section is the ruling record.

| ID | Ruling |
|---|---|
| K.1 | Clarity RESCOPED: an active self-knowledge/planning system (patterns → goals → change decisions → action plan → future Tithes), not an analytics dashboard. v1 builds the analytics foundation but architecture/navigation preserve the full loop as named seams. Tabs spec approval was BLOCKED on this; correction made. |
| K.2 | "the deal" language: on-screen copy already reads "Your Tithe." (T1 pin, verified). INTERNAL names (CopyBank.TheDeal, Screen6C_TheDeal.swift, doc comments) get renamed before the screenshot gate — new onboarding task. Node id in the designer's registry stays theirs. |
| K.3 | "window" is banned vocabulary globally — J.4 wording corrected to "within the stated timeframe"; never introduce new instances. |
| K.4 | Export honesty: v1 row is NOT "Export everything"; screen enumerates inclusions/exclusions; custom habit text EXCLUDED from v1 support-fulfilled requests (non-author eyes), MAY be included in post-submission author-direct JSON export. Both specs reconciled. |
| K.5 | Ratings screen (resolves T7's MEDIUM): adopt the prototype's single-pick UI in onboarding, but DO NOT retire the richer 4-statement model — it moves to a future Clarity diagnostic deep-dive. New onboarding task; migration-safe. |
| K.6 | R-H1: 30-minute hold ceiling REJECTED. Spec now carries a 10-minute maximum (founder lean: 5-10 max, or post-shield); final number confirmed at Habits plan review. Device tests + post-shield fallback unchanged. |
| K.7 | Philanthropy confirmed FIRST-CLASS at setup (fork derives from TitheMethod.allCases, philanthropy always selectable — Screen6_Redirect.swift:410-412). J.1 touches only the fitness path's mid-session exit. |
| K.8 | Community: "sidesteps moderation entirely" corrected to "eliminates free-text moderation in v1"; spec now defines report/hide handling, unshare, account-deletion cascade, and the exact public-metadata enumeration (first name, duration, path label, timestamp — nothing else). |
| K.9 | Community Firestore boundary stated precisely: private records owner-only; shared moments in a separate authenticated-member-readable collection, author-only writes, schema-validated; rules diff verbatim in the plan. |
| K.10 | Gate invariant corrected: VISUAL-SYSTEM fidelity (tokens/hierarchy/spacing/components + representative-device screenshots + accessibility), not literal CSS transcription. Native behavior (Dynamic Type, safe areas) outranks literal CSS. |
| K.11 | "terms" naming guard: architectural names stay neutral (sessionBinding); user-facing "terms" strings pinned as one-string swaps pending the product-noun decision. |
| K.12 | Ledger "Lapsed" flagged as judgment outlier: build with "Unresolved" as the user-facing working candidate, loose-pinned for a one-string gate decision; Lapsed/debt-settle stay internal. |

**K-approval (2026-08-31), quotable:** *"approved. please continue progressing forward"* — the
founder approves BOTH revised slice specs (tabs-surfaces + worthy-habits, as corrected under §K)
after the twelve-flag review. Plan-review items still owed to the founder before the relevant
implementer dispatches: the J.1 charity re-route routing diff (Tabs), and the R-H1 ceiling number
confirmation (Habits, default 10 minutes).

## L — "Tithe All Flows.html" corrections drop (founder, 2026-09-01)

Founder, quotable: *"There are some discrepancies in the onboarding screens that you presented
above and what they should be. please review and analyze the attached html of the screen designs
and ensure only those designs are used."* RULING RECORDED: for the 42 nodes it contains,
`Tithe All Flows.html` (staged in the design-drop dir; unpacked per-node to
`scratchpad/all-flows-unpacked/`) SUPERSEDES the 2026-08-31 prototype as design authority.
Nodes NOT in the drop keep the prior authority. The onboarding founder gate is ON HOLD pending
the delta analysis; all lane dispatches paused until per-node deltas are ruled.

### L.1 — Delta results + allocation rulings (2026-09-01)

Reports: scratchpad/all-flows-delta-{onboarding,sessionloop,obligation-settings}.md.
Headline: all 25 ONBOARDING nodes byte-identical old→new (the founder's discrepancies are BUILD
GAPS, not design changes); obligation/settings 8/9 unchanged (fulfill has real deltas);
session-loop has genuine node changes (sessionComplete photo dropped; CTA typography now uniform
17px/700) plus confirmed build gaps (conseq* trio has no dedicated screens; fitnessExit deck as
built diverges; exitPending missed the sentence-case wave).

Allocation rulings (controller):
- ONBOARDING lane pre-regate corrections wave (plan tasks 15-17, drafted from the delta reports):
  paywall rebuild to the node's two-card grammar (OB-4's exception is SUPERSEDED by the founder's
  "ensure only those designs are used" directive — interpretation flagged for founder veto);
  amount headline → "Set your Tithe." (the drop re-confirms the node with no exception; the
  2026-07-31 override is read as superseded — flagged for veto); fitTarget carried-forward sub;
  linkChecking sub; exitPending sentence-case; sessionComplete photo-layer removal; the CTA
  token correction (17px/700) as a shared-token change owned by THIS lane (merges first; TABS
  inherits by merge order — border Ruling).
- TABS lane: fitnessExit T6 fix round to the new node (headline, exact "Carry it forward", big-
  figure card composition, static Continue CTA); conseq* trio dedicated screens added to the
  conseqConfirm task's scope; fulfill task text corrected before dispatch.
- HABITS lane: UNAFFECTED by the drop (zero hab* nodes) — execution resumes.
- Matrix: conseqActive/conseqCompleted/conseqExpired reclassified DB → OLD-CHROME (the DB-via-
  host-files footnote was never spot-checked; now disproven with file:line evidence).

FOUNDER DECISIONS OPEN (from the deltas): (1) ledger "Lapsed" (your drop) vs "Unresolved" (your
K.12 direction); (2) linkComplete's two-account structure vs the node's one-account mock
(functional divergence, justified); (3) fitnessExit escape hatch ("Continue session") — the node
does not draw it; keep (safety) or drop (strict fidelity); (4) veto window on the two
interpretation calls above (paywall, amount headline).

### L.2 — Corrections to §L.1 (dated 2026-09-01, evidence-driven)

1. **§L.1's "sessionComplete photo dropped" claim was WRONG.** The delta agent's grep missed a
   single-line ~106KB base64-embedded JPEG in node-sessionComplete.html:4 (image-slot
   id="onb-sessionComplete", valid JPEG header). The new node DOES carry a photo; the shipped
   EditorialImageView mount stays. Plan Task 18(a) reverses the removal instruction.
2. **CTA token nuance:** TitheType.ctaLabel15 serves two roles (primary pills ×7, quiet
   secondary text buttons ×3). The correction is a NEW ctaLabel17 retargeting primary pills
   only; blind redefinition would have bolded the secondary buttons. TABS-owned sites
   (CommitUnlockView:246, ActiveSessionView:246) do NOT inherit automatically — explicit TABS
   retarget queued in that lane's ledger.
3. Corrections wave is plan Tasks 16-18 (not 15-17): a Task 15 (suedeDeal token rename) landed
   from the founder-started external session before §L.1 was written.

## M — The complete redesign handoff (2026-09-02, "Tithe mobile app design (6).zip")

**Authority supersession:** `scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/` is
THE design authority. Ground truth = `Tithe Prototype.dc.html` + the twelve `Flow - *.dc.html`
sheets (07-DECISIONS §1); the standalone `*.html` exports (incl. the Sept-1 "Tithe All Flows")
are frozen viewers — divergences get REPORTED for reconciliation in prototype source, never
self-resolved in Swift. The `_claude_code/` kit's methodology is ADOPTED WHOLESALE: reference
PNGs, DEBUG screen router, pixelmatch loop (<1.0%; <2.0% photo), per-screen checklist, phased
build with hard founder stops after Phases 0, 5, 6 (07-DECISIONS §4).

**Root cause on record:** CL-2 ("Helvetica Neue single-family") transcribed the prototype
CSS's FALLBACK font. The design is Neue Haas Grotesk Display Pro (faces present + registered in
repo all along; TitheDesignSystem.swift:565-570). Every TitheType-based rebuild rendered the
wrong typeface. CL-2 is DEAD; TitheType is retired with the frozen layers in Phase 0.

**07-DECISIONS rulings recorded:** §2 branch disposition (visual restart; engine/schema/pins/
tests ported; three visual branches = reference, kept alive, never rebased); §3 CLAUDE-APPEND
repo-wide in one dated commit; §5 FD-5 RESOLVED (10-minute bounded hold, final copy incl. "The
shield lifts in 10 minutes either way."); §6 FD-8 RESOLVED ("A member", casing rules); §7 FD-7
paywall footnote RESOLVED (compliance text in Tithe register: "Fourteen days free. Then $79.99
a year, renewing until you cancel. Cancel any time in Settings." — monthly substitutes).

**Controller interpretation (founder veto open):** 07-DECISIONS §2/§3 say "fresh branch off
current main". Literal `main` is 436 commits behind `ui-ux-audit-polish` (the integration
branch holding every founder-gated merge: session engine, core-loop, purge, telemetry).
Branching literal main would discard gated engine work §2 says to port intact. RULING: the
redesign branch `redesign-2026-09` branches from ui-ux-audit-polish (the mainline tip). Cost if
wrong: a re-branch, no work lost. Veto reverses it.


## N · Redesign Phase 5 (Home) approved — 2026-09-03

Founder: "phase 5 looks good, proceed", after the Phase 5 hard-stop packet (11 Home composites), fix rounds 4-6 (TabBar blur; wraps + glyphs; obPending geometry + tab-bar 10pt safe-area fix + glyph box 23 + quiet-link padding), and FD-15 ("Reference Screens (standalone)" ruled an artifact; prototype authoritative). Phase 6 (Session loop; money gate) released; hard stop after per 07-DECISIONS §4. Open: line-box design-system decision (CoreText ≈1.0em vs prototype line-heights 0.92–1.45) — proposal owed.

## O · Redesign Phase 6 (Session loop) approved — 2026-09-03

Founder: "looks great keep progressing" on the Phase 6 packet (17 composites; 8/17 pass, 9 attributed; exit chain verified: no amount before exitConfirm; slide-to-commit; 900ms hold). Divergences awaiting spec reconciliation: shield CTA 338pt in Session Loop markup vs spec's 272; sessionActive routes to the shield panel; sessionSetup prose vs markup; 3h fixture. Controller rulings under the go-ahead: corner mask in compare.mjs; line-height treatment in TitheTypography (prototype line boxes) with program-wide re-diff. Photo-tier list unchanged (FD-11 territory). Phases 7-10 proceed on green diffs.

## P · appSelection two-state (founder rulings FD-19, FD-20, FD-21) — 2026-09-08

Context: Part 2 plan 1 left `appSelection` on the shipped `Screen8_AppSelection` because iOS
selects apps only through `FamilyActivityPicker` (`Screen8_AppSelection.swift:35`), whose
tokens are opaque; the redesign's fixed eight-app list (`AppSelectionScreen.swift:121-122`)
cannot pre-fill it. Founder chose option B (two-state screen), approved the new strings on the
canvas, and ruled `includeEntireCategory: true` (FD-19/20/21 in FOUNDER-OPEN-DECISIONS.md).

Consequences recorded here, not decided silently:
- The prototype source gains a second node for the post-pick state (`appSelectionSet`) and its
  `case 'appSelection'` becomes the pre-pick statement; both references are regenerated. This is
  a founder-authorised prototype edit under FD-19 (precedent FD-14), reported to the designer,
  and the screen universe grows from 99 to 100 ids. The progress spine stays sixteen steps: the
  new node maps to the `appSelection` spine index.
- `includeEntireCategory` is a `let` fixed at `FamilyActivitySelection.init`. The redesign seam
  constructs fresh selections with `true` and re-wraps a persisted selection whose flag is
  `false` (tokens copied, flag `true`) before presenting the picker. Persistence key and codec
  unchanged (`AppGroup.Keys.blockedAppsData`, JSON). `ShieldEnforcementService.applyShields`
  is untouched: it already shields `categoryTokens`.
- FOLLOW-UP (not in this plan): `AuditDetailView.swift:220`, `SessionSetupView.swift:63`,
  `SetupFlowView.swift:111`, `ScheduleEditorView.swift:74` still construct
  `FamilyActivitySelection()` (flag false). Their redesign plans adopt the same rule; until then a
  member who edits the selection from one of those screens keeps whatever flag the persisted
  selection carries. `SessionService.swift:54` is money-path and is not touched.

### §P follow-ups from the plan 1a execution (2026-09-08)

- FOUNDER DECISION: a member who empties the picker after a saved selection leaves the old record
  persisted (the redesign flow, like `Screen8_AppSelection`, writes only when something is
  shielded); session start would shield the old set. Should "cleared in the picker" clear the
  record? Parity kept until ruled (controller ruling P7).
- Recorded: the redesign flow carries the shipped simulator-only escape hatch (`#if
  targetEnvironment(simulator)`, mirrors `Screen8_AppSelection.swift:36-48`) so real-route walks
  can pass the node on a simulator; no device effect (ruling P6).
- Recorded: the set state keys off `BlockedApps.hasSomethingToShield` (apps or categories), a
  deliberate divergence from `Screen8_AppSelection.swift:49-53`, which also counts web domains
  that the app never shields (ruling P4).
- House rule: back up `_claude_code/reference/` before any reference regeneration. The plan 1a
  regeneration changed 98 existing PNG hashes; accepted as gate-equivalent on the 16-node
  post-registration recheck (Δ 0.00 each, 81/99 pass set unchanged), but the pre-edit bytes are
  unrecoverable (ruling P2, amended).

## Q · Gap Audit standard for every plan (founder standing rule) — 2026-09-09

Founder: "when writing the plan and all future plans, bake in" the Principal UX and Systems
Architect audit (role and goal, three steps: Gap Audit Checklist; interaction sequence diagram and
state machine for async or multi-step gaps; state matrix, component hierarchy with tokens, and
interaction rules per missing screen or state). Recorded verbatim in
`.planning/plans/_GAP-AUDIT-TEMPLATE.md`; bound in `CLAUDE.md` (Plan-first) and
`ENGINEERING-METHOD.md`. Applies from the must-fix-before-C7 screen-fix plan onward. Each plan's
audit is delivered to the founder with the plan, rendered, before execution.

## R · Home around a session (FD-111), founder ruling — 2026-09-18

Ruled from the sixteen-board canvas https://claude.ai/artifact/Cm74xiD5CiF59sxz9Do2Jt. Verbatim:

1. **Threshold.** "I would make 15 minutes before a scheduled block the point at which Home enters an "imminent" state. Before 15 minutes, nothing materially changes. The NEXT row can still say `1:00 in 1h`, but it stays visually secondary and the main CTA remains Start reclaiming." At T-15: "The time becomes accent blue. The display switches to a countdown: `1:00 in 13m`. The persistent CTA changes from `Start reclaiming` → `Start early`." Why: "having both Start early in the row and Start reclaiming at the bottom creates two apparently different doors into almost the same behavior."
2. **Absorb.** "tapping the CTA should simply mean: Start this block now. Internally, Tithe absorbs the scheduled block into the session. The scheduled end time remains unchanged." `1:00–2:00 PM` started at `12:48 PM` becomes `12:48–2:00 PM`. "There should be no confirmation sheet asking whether they want to merge the sessions. No collision warning. No two-session handoff at 1:00." "ABSORBED feels like an implementation concept rather than member-facing language." Edge: "if a member starts an unrelated manual reclaim session before the 15-minute threshold and chooses a duration that overlaps a scheduled block, resolve that during setup. Don't silently absorb two different sets of terms. The automatic absorption rule should apply specifically to the imminent scheduled block being started early."
3. **Rows.** "I would absolutely keep completed reclaim rows visible for the rest of that calendar day." "At local midnight, clear the individual completion rows and begin the new day cleanly. The monthly total persists." "after three completed blocks, stop adding vertical rows indefinitely. Collapse them into something like: `TODAY` `2h 35m reclaimed across 4 blocks`".
4. **Empty.** "I would not use the headline state for an established member." "The headline should appear only in a true zero-state": "DECIDE WHERE YOUR ATTENTION GOES. And what it's worth." then "Start reclaiming". "I would not add another explanatory sentence underneath it."
5. **Ink.** "two neutral tiers + one state accent." "Tithe blue is not a third hierarchy tier. It is a state signal." "set the secondary token based on actual contrast rather than simply lowering opacity until it "looks subtle.""
6. **Rule.** "I'd cut it from Home." "I'd reserve timeline rules for a screen where chronology itself matters — Schedule or History — rather than Home."

Principle: "Home should answer three questions in order — what have I reclaimed, what is happening next, and what can I do now? Every element that doesn't make one of those answers clearer should have to justify being there."

Scope of the grant: the behaviour and the strings above. It is not a grant to edit `SessionService.swift` or the schedule engine; the absorb change is staged as a proposal in the plan and converted separately. Whether two ink tiers becomes app-wide law is not ruled; this applies to Home.

## S · Token document rulings — 2026-09-18

Founder, on the rewritten `02-TOKENS.md` (installed the same day, `.planning/design/02-TOKENS.md`): "proceed with a token-migration plan", then, verbatim, "bone = #F1F1EB, drop ivory, ground #1E1515, bodyLarge 20pt". These close four of the token document's §10 open decisions and FD-116 (a), (b) in part. They are value changes on live surfaces: every redesign reference capture moves, and each re-baselines on the founder's picture judgement (the FD-87 precedent). Where a changed token is also read by a shipped, non-redesign screen, the change reaches Release builds; the plan names each such token and treats it as its own decision rather than a side effect.

## T · Launch fork, founder ruling — 2026-09-18

Context: the founder set the date the same day, verbatim: "We must get Tithe app store ready within the next 10 days." (target **2026-09-28**). The critical-path audit (`.planning/audits/2026-09-18-launch-critical-path.md`) laid out fork A (ship the pre-redesign Release UI), fork B (every screen redesigned) and B-reduced.

**Ruling, verbatim:** "B-reduced, freeze new asks, pause token plan after A1"

What that means, as the audit defined B-reduced (the audit's words, not the founder's):
- `REDESIGN_ENABLED` goes on in Release. These shipped screens stay as they are for launch: `SettingsView` (plan 9 is cut), the session terms builder, the fitness-exit variants, the revoked-member gate, and the shipped link and paywall screens wherever the live bridges are not converted.
- Deferred past launch: the FD-104 / FD-110 / FD-111 redesigns (FD-111 reduced to one start control on `homeSoon`), FD-89 to FD-99, the seven fixture-only habits nodes, the FD-36 draws.
- **Freeze:** no new design asks until submission. A new ask that arrives is recorded in `FOUNDER-OPEN-DECISIONS.md` under a "post-launch" heading and not planned.
- The token-migration plan pauses after Task A1 (A2 onward, and every Phase C picture gate, resume after submission).
- This supersedes, for launch, the 2026-08-31 embargo's "every screen carries the redesign" as far as the named fallbacks go.

Still hard gates, unchanged by this ruling: money-path changes are proposals until the founder converts each one; deploys are the founder's; member-facing copy goes through the register.

**§T addendum, 2026-09-18. Ruling, verbatim:** "fix Settings, add BankConnectionService to the digest pin". (1) Settings' two bank re-link paths are fixed by routing them through the witness-model success rule (a staged proposal, third in the conversion order), not hidden. This chooses the approach; it is not the conversion of any patch. (2) `BankConnectionService.swift` joins the money-path digest pin as the tenth file, landed the same day; the link conversion re-pins it.

**§T addendum 2, 2026-09-19. Ruling and conversion grant, verbatim:** "D-R1 a, convert link v3, paywall v2, settings re-link". (1) D-R1 (a): Future ships at launch; the founder sets `config/launch.savingsEnabled = true` (a founder deploy step, not done by an agent) and the redesign's two path choosers need no code change. (2) The three staged money-path proposals are converted in that order: `proposals/2026-09-19-link-accounts-live-bridge-v3.patch`, `…-paywall-live-bridge-v2.patch`, `…-settings-relink-witness.patch`, with the `BankConnectionService.swift` digest re-pinned in the link conversion commit.

**§T addendum 3, 2026-09-19. Ruling, verbatim:** "P-48 yes, run Task 2 when the gates pass". (1) P-48 is FINAL: the OS shield's no-live-session line becomes "Until 2:00 PM." and, with no end time to name, no second line at all (the title "Reclaiming" stands alone); it supersedes P-45's second sentence and closes FD-121(a). Plan: `plans/2026-09-19-shield-line-p48.md`. (2) The Release-flag plan's Task 2 (the flip) runs once the conversion gates pass.

**§T addendum 4, 2026-09-19. Rulings, verbatim:** "D-B2 yes, drop Identity". (1) D-B2: the schedule editor's Method picker and amount field are removed and nothing is shown in their place (adopted sessions run on the member's standing terms, FD-119 / D-B1; the two controls were never read). (2) Plaid Identity is dropped rather than enabled: a backend proposal removes the `identity` product from the link-token request and the Identity Match call; this chooses the approach, the founder still converts and deploys the proposal (FD-122(b)).

**§T addendum 5, 2026-09-19. Rulings, verbatim:** "FD-123 a yes, b yes, c yes". (a) The witness rule matches by calendar day with ONE day of grace before the exit (`GRACE_DAYS = 1`), in both languages; this converts `proposals/2026-09-19-witness-same-day.patch`. Accepted cost, as put to the founder: a same-amount credit dated the day before the exit can match. (b) Once the 7-day window has passed, the member may confirm on their word (the existing attest path): approach ruled; the change touches digest-pinned files and is drafted as a proposal for the founder's conversion, with the lapsed screen's line as a copy decision. (c) One witness call checks ALL of the member's outstanding obligations before the sync cursor advances: approach ruled; drafted as a proposal. Backend deploys remain the founder's step.

**§T addendum 6, 2026-09-19. Ruling, verbatim:** "i want to cap text at 100%. this is way too large" (on seeing the path screen at the 135% ceiling, FD-124(b)). The app-wide Dynamic Type ceiling moves from `.accessibility1` (founder ruling 2026-07-19) to `.large`, the system default; smaller settings still scale down. This closes FD-124(b) without a layout change. Cost, as told to the founder: a member who relies on iOS's larger text sizes gets default-size text in Tithe; VoiceOver, contrast and motion accommodations are untouched. Short plan (one constant): `Tithe/TitheApp.swift` ceiling line; pin `AccessibilitySizeFallbackPinTests.testTheAppWideTextCeilingIsTheDefaultSize` (red first: found "accessibility1"); mutant `type-ceiling-135`. The large-text fallbacks (`TitheAccessibilitySizeFallback`, the `isAccessibilitySize` branches) become unreachable and are left in place until after submission.

**§T addendum 7, 2026-09-19. Ruling, verbatim:** "FD-124 a yes". The sign-in panel's email field, password field, "Or use your email" divider and the CTA with an empty action are removed; the panel draws its kicker, the Apple control and Back. No new string. Plan: `plans/2026-09-19-signin-apple-only.md`.

**§T addendum 8, 2026-09-19. Conversion grant and rulings, verbatim:** "convert c and b, P-b-1, accept, yes to both defaults". (1) Converts `proposals/2026-09-19-witness-all-obligations.patch` (c) then `proposals/2026-09-19-attest-after-window.patch` (b), with `SettlementService.swift` and `ObligationPolicy.swift` re-pinned in the conversion commits. (2) P-b-1 is FINAL (filed as P-49): the lapsed screen reads "It stays open until you move it or confirm on your word. Reclaiming cannot start again until it does." (3) "accept": a member can wait out the seven-day window and confirm on their word; no cap on attestations. (4) Both defaults stand: a second obligation matched in the same call settles on its own next check, not in the same tap; a contested transfer goes to the earliest-incurred obligation. Backend deploy remains the founder's step.

**§T addendum 9, 2026-09-19. Task 4 close-out — the flip landed, and the plan's four remaining decisions (D-R1 to D-R4).** The flag flip itself landed at `e5e2b66` (`Tithe.xcodeproj/project.pbxproj` gains `REDESIGN_ENABLED` in the project-level Release configuration block, `:3294`; `RedesignFlagPinTests` rewritten to assert both configurations and refuse a target-level override, fix round `c781e39`), granted by §T addendum 3's "run Task 2 when the gates pass" and the conversion gates passing (2548/0, backend 104/104, ship check PASS). Status of the plan's own four decisions:
- **D-R1 (Future under the kill switch): RULED and CONVERTED**, per addendum 2 above — Future ships; `savingsEnabled = true` is the founder's deploy step. **Correction, this close-out:** the plan's own recommendation text for D-R1(a) claimed "the two choosers become correct by the value they were always meant to read" — false in code, since neither redesign chooser (`ForkScreen.swift`, `RedesignSetupFlow.swift`) has ever read `savingsEnabled` at all (verified by `grep -rn "savingsEnabled" Tithe/`, which returns only `LaunchConfigService.swift` and `Screen6_Redirect.swift:35,280`, the SHIPPED chooser). Dated correction in `.planning/plans/2026-09-19-redesign-flag-release.md` itself. The kill-switch filter reaching the redesign choosers remains open — see `FOUNDER-OPEN-DECISIONS.md`'s new "Carried from the Release-flag plan" row.
- **D-R2 (conversion order vs the flip): FOLLOWED.** The three money-path proposals converted before the flip (link v3 `8957178`, paywall v2 `63e8232`, Settings re-link `dd37e17`, all on `2b45527`), the flip landed after (`e5e2b66`, base `d4ed3f8`) — as recommended, so the 09-24 hardware walk (Leg I) walks the converted link, not `return false`.
- **D-R3 (photography): UNCHANGED, as recommended.** The 35 `*-default.imageset` prototype stand-ins ship in this Release build; the App Store screenshots remain a separate gate, not to be shot on stand-ins.
- **D-R4 (F-8, starting-schedule row label): NOT ACTED ON, still open.** No P-number was requested and no layout change made; `RedesignScheduleRowMapping.swift:28` still labels every group with the member's declared timing. Carried forward, unchanged by this close-out.

Same-day, after the flip: FD-123 (a)/(b)/(c) converted (addendum 5, 8), P-48 (addendum 3) and P-49 (addendum 8) landed, the text ceiling (addendum 6) and the sign-in fix (addendum 7) landed — none of these five are part of this plan's own four tasks, but all landed on this branch the same day and are gated together at the measured floor of 2568 (`scripts/ship-check-history.md`, 2026-09-19 entry). None of the backend-side fixes (`b82c614`, `ef24b7c`, `47f6f83`) are deployed; the backend a member's app talks to today still runs the pre-fix `witnessRule.js`.

**§T addendum 10, 2026-09-19. Approval, ruling and conversion grant, verbatim:** "approved D-B2, FD-D-B2-a yes, convert drop Identity". (1) The plan `plans/2026-09-19-schedule-terms-d-b2.md` is approved for execution. (2) FD-D-B2-a: the redesigned Home upcoming cell's per-block line ("%@ to %@ if it ends early", register row 319) is withdrawn for scheduled blocks and nothing is drawn in its place. (3) Converts `proposals/2026-09-19-drop-plaid-identity.patch` (backend only); deploy remains the founder's step.

**§T addendum 11, 2026-09-19. Rulings, verbatim:** "kill-switch filter yes,  WitnessRule digest pin yes". (1) The savings kill switch (`config/launch.savingsEnabled`) is to be honoured by every redesign surface where a member can choose a path, for launch: approach ruled; it is money-path gating, so it is drafted as a staged proposal for the founder's conversion. (2) `Tithe/Services/WitnessRule.swift` joins the money-path digest pin as the eleventh file.

**§T addendum 12, 2026-09-19. Conversion grant and ruling, verbatim:** "convert kill switch, FD-29 yes". (1) Converts `proposals/2026-09-19-kill-switch-redesign.patch`: `config/launch.savingsEnabled` withdraws Future from every redesign surface where a path can be chosen, and from the recommendation card. (2) FD-29: the redesigned paywall draws a "Restore purchases" control under the primary CTA (shipped label, shipped precedent); register row P-50 becomes FINAL.

**§T addendum 13, 2026-09-19. Instruction, verbatim:** "all, in that order" — in answer to the controller's list of remaining engineering: (1) the FD-124 leftovers (the audit intro's "Four questions" vs three asked; onboarding restarting on a relaunch before sign-in; the Release app's silent pre-sign-in log; the Future card's "invests" wording, which stays the founder's copy ruling), (2) FD-103 / FD-108 (the greyed "Start reclaiming" with no reason; Health never requested when Fitness is picked at session setup), (3) FD-53 / P-23 (the "AUGUST" chip; "right now" over a weekly figure). Each gets a plan first; any screen or string change is shown to the founder before it lands. This is a work order, not a copy approval: strings still go through P-numbers.

**§T addendum 14, 2026-09-20. Rulings, verbatim:** "FD-103 a, P-57 yes, paywall option A, P-55 yes". (1) **FD-103 option (a)**: "Start reclaiming" stays enabled and a tap with no apps chosen opens the app picker; no new string. This is the landing grant for `staged/fitness-start-and-health` (FD-134(a)), which also carries FD-108 (Health is asked before a Fitness session starts; a decline starts nothing). Still open and NOT granted: the scheduled-block / Watch / calendar routes (plan Decision 3; `SessionService.swift` stays read-only). (2) **P-57 FINAL**: "Your account was not deleted." is the alert title for a failed account deletion, with the existing final "Try again"; landing grant for `staged/deletion-failure-is-shown` (FD-132, FD-134(b)). (3) **Paywall Option A** (FD-130(c)): "Terms of Service" and "Privacy Policy", the two shipped labels, on one row under the disclosure line, opening the existing `TermsOfServiceView` / `PrivacyPolicyView` sheets. Option B is withdrawn. (4) **P-55 FINAL**: for a member not eligible for the trial the disclosure reads "(price) (period), renewing until you cancel. Cancel any time in Settings." **Not ruled by this message, still open:** the headline "Fourteen days, then you decide." and the CTA "Start the trial" for a member with no trial (both `final`, untouched); P-51; onboarding resume (leftovers plan Decision 2); FD-130(a),(b); FD-128; FD-129; FD-133's two backend conversions.

**§T addendum 15, 2026-09-20. Rulings and conversion grant, verbatim:** "notice first, P-58a P-59a, convert one-product paywall". (1) **Notice first** (FD-135(a)): when the App Store can't be reached the paywall draws headline, notice, "Try again", then the Terms/Privacy row. (2) **P-58a and P-59a FINAL** (FD-135(b)): for a member whose products have loaded and who is NOT eligible for the trial, the headline is "Choose your plan." and the CTA is "Subscribe". An eligible member, and every member while the store is unreachable (eligibility unknown), sees the final "Fourteen days, then you decide." / "Start the trial" unchanged. P-58b / P-59b are withdrawn and their debug-only switch is deleted. (3) **Converts `staged/paywall-one-product`** (FD-136, FD-129(a)): a plan card is drawn, and can be chosen, only for a plan whose product loaded. Landing order: one-product first, then the headline-and-order branch rebased onto it.

**§T addendum 16, 2026-09-20. Conversion grants, verbatim:** "convert witness cooldown, convert totals cap, convert invite keys". (1) Converts `proposals/2026-09-20-witness-refresh-cooldown.patch` (FD-127(4), FD-133(a)): the server skips Plaid's billed `transactionsRefresh` when the same member's last refresh was under 60 seconds ago, and still runs its read-only sync and match. (2) Converts `proposals/2026-09-20-community-totals-cap-after-cooldown.patch` (FD-127(7), FD-133(b)): the aggregate trigger ignores and logs a client `amount` outside the app's own 10 to 200 dollar range or not a finite number. (3) Converts `proposals/2026-09-20-invite-keys-server-managed.patch` (FD-129(b)): `inviteCount` and `inviteLimit` join both `users/{uid}` blocklists. Backend source only: **deploying functions and rules remains the founder's step**, and the rules tests remain unrun until she runs `npm run test:rules`.

**§T addendum 17, 2026-09-20. Rulings, verbatim:** "resume onboarding yes, FD-130a defer". (1) **Onboarding resumes at the path screen when a path is stored** (FD-124(e); leftovers plan Decision 2; FD-134(c)): landing grant for `staged/onboarding-resumes-at-path` (`fa2a529`, `746c111`). No screen index is persisted; a member with no stored path still opens at the manifesto. (2) **FD-130(a) is DEFERRED past submission**: the member-change purge (`staged/signout-purges-local-data`, parked at `c8261b3`) does not land for launch; it gets its own plan, with a full inventory of member-scoped live objects, in the first update. Known cost, accepted: a second person signing in on the same phone inherits the first person's local ledger, as in every build so far.

**§T addendum 18, 2026-09-20. Conversion grant, verbatim:** "convert fitness break count". Converts `proposals/2026-09-20-fitness-break-count.patch` (FD-139(a)): on the Fitness path the weekly break is still counted at the exit gate, and is given back when the member reverses with "Keep reclaiming" from the settle decision. `Tithe/Services/SessionService.swift` (session engine, changed on this grant) and its tests only; no digest-pinned file moves. Independent payments review: SAFE TO CONVERT. **Not granted by this message:** FD-139(b) (the first-break classification, which would remove "Move to unlock now" from a first break), its words-only alternative (FD-140(b)), and "settle survives a kill" (FD-140(a), still in its fix round).

**§T addendum 19, 2026-09-21. Go and grant, verbatim:** "go VoiceOver wave and announce the exit gate". (1) **Go for the VoiceOver fix wave** (plan `.planning/plans/2026-09-21-voiceover-fix-wave.md`, Tasks 1 to 5, built unlanded on `staged/voiceover-fix-wave`, `256114fd`..`fa26a439`): the settle deck becomes one adjustable element (G1), the dial ticks and the carried track are hidden from VoiceOver (G2, G3), a fact row is one stop (G4), the Settings switches take their row's drawn label (G5), onboarding announces each screen change (G6). No new string, spoken or drawn; no gated file; the twelve fixture screens that draw the changed components are byte-identical before and after (controller's `cmp`, this Mac's simulator, Debug, text size `large`, fixture data). (2) **Grant for plan Task 6** (G7): the same announcement on the exit-chain cover in `Tithe/TitheApp.swift`, keyed on `sessionService.phase`, read only; it speaks nothing of its own and decides nothing. **Not granted by this message:** G8 (the other step-driven flows, second wave) and G9 (the hold controls' VoiceOver dwell, a standing founder decision). Also said the same day, verbatim: "clear old caches that we no longer need": ten pre-2026-09-18 Xcode DerivedData folders on the original Mac were moved to the Trash (not erased), `tithe-lane-origmac` kept.

**§T addendum 20, 2026-09-21. Instructions, verbatim:** "for the arrow decision, please utilize our UX UI skills and plugins to determine the best user experience output. please capitalize "my" in "Take My Tithe". please look into the audit after signup piece". (1) **Copy ruling: the exit fork's confirm label is "Take My Tithe"** (was "Take my Tithe", `final`, register row 720; `ShieldConfirmScreen.Copy.confirmLabel`). The founder's own wording; it diverges from the prototype (`Tithe Shield.dc.html:121`) and from the sentence case of its sibling controls ("Stay in session", "Keep reclaiming"), both recorded, neither relitigated. (2) The arrow decision is to be settled by a UX evaluation, not granted here: nothing about the knob lands on this message. (3) The audit-after-sign-up item is to be investigated, not granted.

**§T addendum 21, 2026-09-22. Blanket grant, verbatim:** "proceed with all recommended decisions" (in answer to the controller's list of grant phrases the same day). **Converted under it, each the controller's or a reviewer's RECOMMENDED option, none touching a money-path gated file:** (1) VoiceOver second wave (`staged/voiceover-second-wave` `6f013b0b`); (2) Home's obligation cards for a gift with **P-64a "to Philanthropy", P-65a "Reclaiming starts again once you give it.", P-66a "reached Philanthropy" now FINAL** (`staged/home-gift-card` `13ea387a`; pictures sent 2026-09-21); (3) link complete draws the member's own account with **P-68 "<Institution> <Type>, ending <mask>." now FINAL** (`staged/audit-client-fixes` `87fee8dc`; pictures sent); (4) the confirm knob: the slider's arrow AND the tap that teaches the drag (`49838d35`, `07f7988f`; the knob evaluation recommended D; the motion has not been seen by the founder, recorded); (5) FD-142a option 1, the privacy manifest declares crash data linked (`staged/fd142a-crash-data-linked`); (6) proposal A2, a bank link is recorded only after the exchange succeeds (`LinkAccountsLiveBridge.swift` only, not a gated file); (7) UX audit group 2, U-1, U-4, U-8, U-9 (`staged/ux-audit-group-2`), and group 3's U-12 with **P-60a/b/c FINAL**, U-10 with **P-61 "Working" FINAL** (VoiceOver value), and FD-130(b) option 1 (`staged/ux-audit-group-3`); U-13 is LEFT (the controller recommended it only with a label the founder has not chosen). (8) Listing choices recorded as the founder's: P-63 version A, P-67a "First release.", Support URL S-1 (`https://takeyourtithe.com/support`, page to be routed to the website agent). **NOT converted under this grant, by the standing rule that money-path logic and deploys hard-stop even under a blanket grant, each still needing its own words:** "convert settle survives a kill" (`SessionService`), proposal A3 (`SessionService.beginSetup` guard), ENG-3 C-1..C-4 (backend witness/deletion/revoke; one founder deploy), FD-139(b)/FD-140(b) (mutually exclusive, no recommendation chosen), FD-6 (no option chosen), and "stay focused returns home" (the controller's caveat: Home's "End early" would enter the exit chain at the second gate; held for an explicit word).

**§T addendum 22, 2026-09-23. Instruction, verbatim:** "lift the embargo for one build". (1) The 2026-08-31 TestFlight embargo (this file, "TESTFLIGHT EMBARGO") is lifted for ONE build only: version 2.0 build 29, archive `~/Library/Developer/Xcode/Archives/2026-09-23/Tithe-2.0-29-a1ad4212.xcarchive`, cut from lane `a1ad4212` (code `5794fe13`, ship check PASS). (2) The embargo stands for every other build; a later build needs its own words. (3) The upload is the founder's own step (Organizer, Distribute App, App Store Connect, Upload); no agent uploads. (4) Nothing else is converted by this sentence: the held money-path items stay held. **CORRECTED the same day by addendum 23: the one build is now 2.0 (30), not 29.**

**§T addendum 23, 2026-09-23. Instruction, verbatim:** "land the new icon and move the lift to build 30". (1) The app icon becomes the founder's supplied mark (Baby Blue `#A8C8E6` on `#2A1D1D`, her file as given; the brand Deep Charcoal `#1E1515` was offered and not chosen), for the iPhone app and the Watch app. The before/after mockup at five sizes was shown before these words. (2) Build number 29 → 30 on every target. (3) The one-build TestFlight lift of addendum 22 moves from build 29 to build 30; build 29 (`a1ad4212`) is NOT to be uploaded. The embargo stands for every other build. (4) The upload remains the founder's step.

**§T addendum 24, 2026-09-23 (walking build 30 on TestFlight). Instructions, verbatim:** "I agree. Hold the splash screen for at least 1 second with subtle movement." (in answer to the controller's finding that the splash has no minimum on-screen time and leaves within 0.3 s on a fast launch). **Ruling: the splash holds at least 1.0 s after mount, with subtle movement.** The movement itself is not chosen yet: the controller proposes one, shows it, and she picks. Engineering fact to plan around: `SplashIndicatorRule.revealDelay` is 0.8 s, so a 1.0 s hold must move the indicator clock or every launch shows the bar for 0.2 s. Not landed. Same message, notes recorded as hers, not rulings: "fix the typography and spacing on the onboarding screens"; "there's something wrong with the onboarding. Why are there two different sets?"; "do an audit on the onboarding copy"; and "There's still no option to select other apps in the audit other than Instagram, TikTok, X, YouTube, and Reddit. That's not right." (the redesign list is pinned to five by `screens/02-onboarding.md`, `AuditContentBlocks.swift:466-469`; the question bank already carries "Other apps"; FD-89 from 2026-09-17 asked for it and is still open). **Same walk, later, verbatim:** "Make a note that after the paywall, it should immediately go to the home screen. The secondary scheduling quiz should not be there. There also appear to be two paywalls, which is not correct." Recorded as her note, not converted. Code as it stands: the onboarding route runs paywall → startingSchedule → celebration → complete (`OnboardingState.swift:660`, `:101`); past onboarding the root shows the PRE-REDESIGN `PaywallView` whenever entitlements have resolved with no subscription (`TitheApp.swift:618-638`, Gate 3), so a member who leaves the onboarding paywall without buying meets a second, older paywall. Converting either needs her words and a plan. **Same walk, later, verbatim:** "There is an error in philanthropy when the user selects this through the homepage dashboard. It just says \"Your chosen cause,\" and there's no way to change it within that or to even redirect to settings. We either need to have that be clickable so it redirects the user to settings, or they can manually change it right there on the screen." Recorded as her note. Code: "your chosen cause" is the FALLBACK drawn when no cause is stored (`RedesignSessionLoopMapping.swift:55,142`, `charityName ?? Copy.causeDestinationFallback`); the paths step of Home's setup has no tap on the destination line and no route to the picker; the only picker past onboarding is the pre-redesign one under Settings (`SettingsView.swift:1046`). The 09-22 UX audit row G1 already recommends "the paths step routes to the missing setup before Review". Not converted. **Same walk, later, verbatim:** "I want to keep the community tab on for now, but I want the contents to be hidden. Whenever a user clicks on the community tab, it should just say something along the lines of \"Community coming soon\" and then also have a CTA area for them to invite a friend to join them." Recorded as her direction; the words themselves are not chosen. Proposal with two options and P-69..P-72 at `.planning/proposals/2026-09-23-community-coming-soon.md`; this would supersede Decision #17 (the editorial feed on the tab) for launch. Not converted.

**§T addendum 25, 2026-09-23. Instruction, verbatim:** "Community with P-69 to P-72" (after the copy was revised against her verbal identity document). **Copy rulings, FINAL: P-69 "An hour is easier to keep with company." (headline); P-70 "This space opens in a later update." (state line); P-71 "Bring someone." (CTA); P-72 "Decide where your attention goes, and what it's worth. I'm on Tithe. takeyourtithe.com" (share sheet text).** For launch the Community tab keeps its place in the bar and draws these four lines instead of the editorial feed, which does not load; the CTA opens the iOS share sheet with P-72. Supersedes Decision #17 (the feed on the tab) for launch; the feed code stays, unmounted. Proposal `.planning/proposals/2026-09-23-community-coming-soon.md`. Landing still follows the standing rule: pictures first, then her word.

**§T addendum 26, 2026-09-25. Instruction, verbatim (with five phone screenshots of the manifesto beats: "For those who know what their attention is worth.", "The apps on your phone were not built for you.", "Your attention was never free.", "Tithe changes that.", "Your future. Your fitness. A cause you believe in."):** "remove these screens they are redundant in the onboarding flow". **Ruling: the five-beat manifesto leaves the onboarding flow; the cold open becomes the thesis ("Your attention has a price.").** Supersedes D15 (2026-08-29, manifesto as cold open) for launch. The `.manifesto` enum case and `ManifestoScreen` stay in code, unreached (rawValues frozen; physical removal is a cleanup). The thesis stops drawing its back arrow, which today already does nothing (`previousScreen(.thesis)` is nil). No string added; five strings leave the member's path. Landing follows the standing rule: pictures first, then her word.

**§T addendum 27, 2026-09-27. Instructions, verbatim:** (1) the design handoff prompt (`design_handoff_tithe_launch/START HERE.md`, pasted by the founder as `/goal`): "The folder `design_handoff_tithe_launch/` is the binding design spec for Tithe at launch ... append the contents of `CLAUDE.md.handoff` to the repo's root `CLAUDE.md` ... produce a plan ... Do not write UI code until I approve the plan." Done at `dcfcc117` (folder copied to the lane root from `~/Tithe/Tithe/`, handoff rules appended verbatim). (2) "the new hex codes are accurate, update tokens accordingly". **Ruling: the design tokens move to the handoff palette (README → Design tokens): ground `#22160C`, surface `#2E1F13`, ink cream `#F5F1EA`, glass blue fill `rgba(168,200,230,0.20)` / stroke `rgba(168,200,230,0.70)` 1.5px, quiet tone `rgba(245,241,234,0.08)`, red `#D32929`, rouge `#E8706A`, brand blue `#A8C8E6`.** A token change, staged with pictures before landing (standing rule); pins that hold the old values move with it. Not UI screen code.

**§T addendum 28, 2026-09-28. Instruction, verbatim:** "approved. land all" (in reply to the revised design handoff plan, `.planning/plans/2026-09-27-design-handoff-launch-plan.md` at `a224f580`, and to the three staged branches named in the same message: "land tokens," "land community," "land manifesto removal"). **Rulings: (1) the design handoff plan is approved as the programme of record; its Part 0 collisions remain open until she rules each by number, and no tree starts before its collisions are ruled. (2) Landed onto the lane by merge, in this order: `staged/remove-manifesto` (`d4b9fb55`, addendum 26) at `bd47a488`; `staged/community-placeholder` (`4cb11c24`, addendum 25) at `33165f3d`; `staged/handoff-tokens` (`4b5bc7c3`, addendum 27) at `5ba21680`.** Read narrowly: "all" covers the three branches named in the message it answers. The other staged branches (`audit-client-fixes` with the A2/A3 money-path patches and P-68; `home-gift-card` with P-64a/65a/66a; `ux-rulings-2026-09-21` with R1/R2/R2b; `u10-rebase` with P-61) carry copy P-items or gated files and wait for her words by name. Gate result recorded in STATUS.

**§T addendum 29, 2026-09-28. Instruction: the founder's rulings file `Rulings 2026-09-28.md` (copied verbatim to `.planning/DECISIONS-2026-09-28-handoff-rulings.md`), answering Part 0 of the design handoff plan. Her file says "Enter as register §T addendum 28"; addendum 28 was already taken by "approved. land all" earlier the same morning, so the rulings are entered here as 29 and the file's own reference is corrected by this note, not silently.** The file, verbatim:

> # Founder rulings, 28 Sept 2026
>
> Answers to Part 0 of `.planning/plans/2026-09-27-design-handoff-launch-plan.md`. Enter as register §T addendum 28. Where a ruling reverses an earlier addendum or note, the reversal is stated.
>
> ## 1. Copy governance
> Batch per tree. Each tree plan lists its board strings as one P-batch (P-73 onward); the founder approves the batch with the plan. Strings that already exist in the register and match the board stay under their current number.
>
> ## 2. Community tab (M0)
> Hybrid. Playbook layout (full photo, blue icon on the photo, one glass pill, quiet Copy link, four type-only feature cards) with the addendum 25 copy: "An hour is easier to keep with company." / "This space opens in a later update." / "Bring someone." / staged share text. No 14-day offer at launch; M0b (After invites) deferred with it. The token service stays parked.
>
> ## 3. Manifesto (01–05)
> 01–05 stay. They are the onboarding opening beats. The 09-25 ruling (addendum 26) concerned a separate manifesto surface, not these screens. Do not land `staged/remove-manifesto` (d4b9fb55).
>
> ## 4. After the paywall (37, 38, 39)
> Keep all three as drawn: 37 A few questions, 38 Your schedule, 39 Enter. This reverses the 09-24 note ("paywall straight to Home").
>
> ## 5. "session" and "unlock" strings
> Rewrite all eight as P-items. Proposed replacements (approve or edit):
> - "Your first session starts the record." → "Your first reclaimed hour starts the record."
> - "You can end a session early at any time…" → "You can end early at any time…"
> - "During a session" → "While reclaiming"
> - "Your first session starts the count." → "Your first reclaimed hour starts the count."
> - "Stay in session" → "Keep reclaiming"
> - Feed line: agent to supply the string; rewrite on the same pattern.
> - Two "unlock" strings: agent to supply; "unlock" → "end early" or "open" by context.
>
> ## 6. Dark-only
> Remove the appearance switch (`SettingsView.swift:1213-1291`, `appearance_mode`). Delete the setting; do not leave it inert.
>
> ## 7. Email sign-in (22, G2)
> Keep it. Both 22 and G2 ship with "Sign in with Apple" (glass pill) and "Sign in with email" (quiet pill) as drawn. Email auth (magic link or password) is a backend item that must land before submission; Backend owner to confirm feasibility against the 10-01 date, otherwise the date moves.
>
> ## 8. Two paywalls
> Confirmed. 36 in onboarding for new members; G3 for lapsed members, drawn on the new tokens, yearly default. Same prices ($9.99 monthly, $79.99 yearly).
>
> ## 9. Universal states
> U1, U2 launch (not in question). U3 (offline during shield) and U7 (offline transfer queue) launch. U4, U5, U6 first update. U5 is superseded by M0 at launch regardless.
>
> ## 10. Date
> Submission target 2026-10-01. Steps 1–3 of Part 3 (tokens, Home, session loop, build 31) are the minimum for that date; trees 4–8 ride in the first update if they miss it.

**Controller's record of what each ruling does (verified in code where cited):**
1. Copy governance: the batch model stands. The eight strings of ruling 5 are P-73 to P-80 below; tree batches start at P-83 (two further strings found, P-81 and P-82).
2. Community M0: the landed placeholder (`33165f3d`, addendum 25 copy) keeps its copy and takes the Playbook layout in the Community tree plan (step 6). No 14-day offer, no M0b, token service parked.
3. Manifesto: **read from the pictures, after she asked to "clarify the manifesto element visually first" (the controller's two earlier drafts of this note, written before looking, were wrong and are replaced by this one, same hour).** The app's opening today (`ManifestoScreen.swift`; captures `.planning/redesign/release-flag-walk/01..05-manifesto-beat*.png`, simulator, 2026-09-21) is a five-beat photo screen with a five-dot pager, "Continue" on beats 1 to 4 and the filled "Set the terms" on beat 5, a wordmark and a Skip. The handoff's 01 to 05 (`screenshots/onboarding/01 Beat 1.png` to `05 Beat 5.png`) are the SAME surface redrawn: new copy ("Your attention has a price. / For once, you get to set it.", "The world profits from your attention every day. / The longer you stay, the more valuable it becomes.", "Tithe puts the power back in your pocket. / Your attention is one of the most valuable assets you own. Put more of it toward what makes your life richer.", "Where your attention goes, its value follows. / What you give it to gets more of you.", "Now, you decide. / What your time is for, and where the value goes if you step away."), new photographs, a back chevron from beat 2, no wordmark, no Skip, the glass pill on beat 5. Addendum 26 (2026-09-25) removed this same screen on five phone screenshots of the OLD copy ("For those who know what their attention is worth." …). So ruling 3 keeps the five-beat opening and, with the handoff, replaces its copy and photographs: **in effect it reverses addendum 26**, whichever surface her file had in mind; the register records that plainly and the side-by-side sheet was sent to her. `staged/remove-manifesto` had been landed at `bd47a488` under addendum 28; **un-landed at `cf0e65d7`** on her "Do not land"; floor 2786 → 2785; the branch stays staged and will not be landed. The plan's Part 1 had no rows for 01 to 05 (a mapping omission, corrected the same hour): five rows, PARTIAL (the screen exists; copy, photographs and chrome change). The new strings enter as the onboarding tree's P-batch.
4. After the paywall: reverses the 09-24 note; 37, 38, 39 stay. Board row closed.
5. Strings: her five replacements are her words and enter FINAL; the three she asked the agent to supply, and two more the sweep found, enter PROPOSED. P-73 "Your first reclaimed hour starts the record." (Clarity empty headline, replaces "Your first session starts the record.", FINAL). P-74 "You can end early at any time. The terms you set still apply." (replaces the habits bind footnote, which was already CUT 2026-09-16 under FD-85; applies only if that line returns; FINAL). P-75 "While reclaiming" (habits bind facts, replaces "During a session", FINAL). P-76 "Your first reclaimed hour starts the count." (Home empty sub line, replaces "Your first session starts the count.", FINAL). P-77 "Keep reclaiming" for the shield confirm quiet CTA (replaces "Stay in session"; the string already exists FINAL on `CommitUnlockScreen` and `FitnessExitScreen`, so no new string enters; FINAL). P-78 PROPOSED "Kept every hour this week. Not one of them was easy." (Community feed fixture line, replaces "Kept every session this week. Not one of them was easy."; the feed is unmounted at launch). P-79 PROPOSED "End early" (shield secondary CTA, replaces "Unlock options"; it opens the screen whose choices are "Keep reclaiming" / "End now"). P-80 PROPOSED "Earn it back through movement." (permissions Fitness step headline, replaces "Earn the unlock through movement."; the handoff names this flow "Earn back", E7). Found by the sweep beyond the eight: P-81 PROPOSED "On. Five habits, every time you reclaim." (habits bind state, replaces "On. Five habits, every session."); P-82 PROPOSED "11 of 14 evenings shield it." (Clarity insight FIXTURE, debug only, replaces "11 of 14 evening sessions shield it."). Code strings change only in the tree plans that own them; the register rows carry the P number now.
6. Dark-only: the appearance switch is deleted, not left inert. Settings code (`SettingsView.swift:1213-1291`, `appearance_mode`); planned in the step 2 tree plan (Home resolver and tab shell) so no light theme can render on the Review path, rather than waiting for step 6.
7. Email sign-in: ships on 22 and G2. Backend owner's feasibility read is in STATUS (2026-09-28); the code has Sign in with Apple only (`AuthService.swift`; no email-link or password path exists).
8. Two paywalls: confirmed; G3 on the new tokens, yearly default, $9.99 / $79.99.
9. Universal states: U1, U2, U3, U7 launch; U4, U5, U6 first update. U7 (offline transfer queue) touches the obligation and settlement path and enters as a money-path proposal, not autonomous code.
10. Date: submission 2026-10-01; steps 1 to 3 minimum; trees 4 to 8 ride in the first update if they miss it. Controller's finding on reachability is in STATUS.

**§T addendum 30, 2026-09-28, midday. Instruction, verbatim:** "01 to 05 replace today's five beats" (after the side-by-side sheet `manifesto-handoff-vs-app.png`: the handoff's 01 to 05 over the app's five-beat opening as walked on 2026-09-19). **Ruling: the five-beat opening stays as the cold open; its copy and photographs become the handoff's 01 to 05 (five headlines, five sub lines, five photographs from `boards/assets/photos/` per `user-map.json`), the wordmark and Skip leave, a back chevron appears from beat 2, beat 5 keeps the glass pill "Set the terms". Today's five beats' copy ("For those who know what their attention is worth." …) leaves with them.** This settles ruling 3 of addendum 29 and, in effect, addendum 26: the old copy goes, as she asked on 09-25; the screen does not. Built in the onboarding tree plan (step 4); its ten strings enter that tree's P-batch. `staged/remove-manifesto` is not landed and is closed.

**§T addendum 31, 2026-09-28, midday. Instruction, verbatim:** "email can be implemented post-launch" (after the feasibility finding in STATUS: Sign in with Apple only in `AuthService.swift`, no email path, two to three engineering days plus her console work). **Ruling: amends ruling 7 of addendum 29. Email sign-in leaves launch scope and rides in the first update. At launch, 22 (the threshold) and G2 (sign in again) draw Sign in with Apple as the glass pill only; the quiet "Sign in with email" pill is not drawn until the email path exists.** The 10-01 date no longer waits on email; the reachability finding on steps 2 and 3 in STATUS still stands and is hers.

**§T addendum 32, 2026-09-28, afternoon. Instruction, verbatim:** "P-78 to P-81 final. P-82: 'Shielded 11 of 14 evenings.' Email sign-in stays at launch per Rulings 2026-09-28 §7; reopen addendum 31. 1 Oct holds for steps 1 to 3 with email auth on the backend track." (after the sheet `p-items-in-place.png`). **Rulings: (1) P-78 "Kept every hour this week. Not one of them was easy.", P-79 "End early", P-80 "Earn it back through movement.", P-81 "On. Five habits, every time you reclaim." are FINAL as proposed; P-82 is FINAL in her own words, "Shielded 11 of 14 evenings." (the agent's proposal "11 of 14 evenings shield it." is withdrawn). (2) Addendum 31 is REVERSED: email sign-in is back in launch scope per ruling 7 of addendum 29; 22 and G2 draw both pills as drawn; email auth is a backend-track item that lands before submission, planned and gated on its own beside the tree plans. (3) The submission date 2026-10-01 holds for steps 1 to 3.** The controller's reachability finding (STATUS, 2026-09-28 midday) is recorded once and not repeated; the date is hers. What the backend track needs from her, verified against the code and the Firebase model: the Email link sign-in method enabled in the Firebase console (hers; the agent never opens keys or credentials), a link domain on `app.takeyourtithe.com`, and a demo account for App Review; the client code, an email-entry screen (not among the 139; drawn by the agent and shown before it lands), tests and the gate are engineering.

**§T addendum 33, 2026-09-28, evening. Instruction: the founder's file `Tithe Handoff Docs.html` (Downloads; "Documents only … Current as of 28 Sept 2026"), which restates the package's documents and amends ruling 7.** Ruling 7 as it now reads, verbatim: "Keep it. Both 22 and G2 ship with "Sign in with Apple" (glass pill) and "Sign in with email" (quiet pill) as drawn. Password, not magic link. The sheet behind them is drawn as G2e on the System Surfaces board (Turn 2) with four states; captures in `screenshots/system/G2e *.png`. Rules for the sheet: large detent only; error line is a notice in cream 100% Medium, never rouge; P-88 reads "Reset your password."; P-91 reads "That isn't an email address." Email auth must land before submission; the 10-01 date depends on it." The README in the same file counts 140 screens and lists "G2e Email sheet (create, sign in, refused, reset sent; added 28 Sept, opened from 22 and G2)" under System surfaces (27 screens). **Rulings: (1) password, not magic link; the agent's question is closed. (2) The sheet is the board's G2e, not the agent's drawing: large detent only; the error line is a notice in cream at 100%, Medium weight, never rouge. (3) P-88 is FINAL as "Reset your password." (the agent's "Forgot your password?" is withdrawn); P-91 is FINAL as "That isn't an email address." (the agent's "That doesn't look like an email address." is withdrawn).** Verified on disk the same hour: the package at `~/Tithe/Tithe/design_handoff_tithe_launch/` is unchanged since 06:11 and holds no `G2e` capture; it matches the lane copy by checksum. So the sheet's remaining strings (P-83 to P-87, P-89, P-90, P-92 to P-95) stay PROPOSED until they are read against the G2e board; the board is the copy of record when it arrives.

**§T addendum 34, 2026-09-28, evening. Instruction, verbatim:** "approve the email plan" (the plan `.planning/plans/2026-09-28-email-sign-in.md` at `6e28f5ff`, read against the G2e board the same hour; the package itself copied into the lane by her at `46240555`). **Ruling: the email sign-in plan is approved for execution** on `staged/email-sign-in` in worktree `~/Tithe-staged-email`. Read narrowly: the approval is of the plan. The strings the board draws are the board's and enter FINAL with it (P-84 "Create with email", P-85 "Sign in with email", P-86 "Email", P-87 "Password", P-89 "A reset link is on its way to your email.", P-90 "That email and password don't match. Try again, or reset your password.", P-95 "Continue" already FINAL); P-88 and P-91 are hers (addendum 33). **Four strings the board does not draw stay PROPOSED and are built as proposed, to be shown in the pictures before anything lands: P-83 "Continue with email", P-92 "An account already exists for that email. Sign in instead.", P-93 "Choose a password with at least 8 characters.", P-94 "Too many attempts. Wait a little, then try again."** Landing still follows the standing rule: pictures first, then her word.


**§T addendum 35, 2026-09-29, morning. Instruction, verbatim:** "1. approved 2. land email sign in 3. show me all visuals that need my approval before confirming" (answering the agent's numbered list: 1, her word on the four strings the board does not draw; 2, "land email sign-in"; 3, step 2's D1 to D5, P-96 to P-113 and "approve step 2"). Earlier the same morning, asked for the console steps and given them, she answered "complete"; read as: the Email/Password provider is on in the Firebase console (asserted by her, not checked by the agent). **Rulings: (1) P-83 "Continue with email", P-92 "An account already exists for that email. Sign in instead.", P-93 "Choose a password with at least 8 characters.", P-94 "Too many attempts. Wait a little, then try again." are FINAL as built; P-83 to P-94 entered in the copy register. (2) `staged/email-sign-in` @ `6d664d5f` is landed on the lane by merge.** (3) is not a ruling on step 2: D1 to D5, P-96 to P-113 and the step 2 plan stay open until she has seen the pictures and said so. Read narrowly: nothing is deployed, nothing is pushed, no build is cut.

**§T addendum 36, 2026-09-29, morning. Instruction: the founder's file `Step 2 Home Rulings for Build.html` ("These are Ireland's rulings on step2-visuals-for-approval.pdf … Where this doc and the approval doc disagree, this doc wins."), filed at `.planning/DECISIONS-2026-09-29-step2-rulings.html`; its ten v2 screens at `.planning/proposals/2026-09-29-step2-visuals/rulings-v2/`.** Rulings, verbatim where quoted: D1 "the handoff's bar replaces R10a and R10b"; D2 "Apple symbols at light weight, with the eye for Clarity. Lucide icons follow in the first update."; D3 as recommended; D4 two forms, "moved to %@" with "On your word" when attested, "reached %@" with "Settled" when matched; D5 "P-76 stays, reworded to 'Your first reclaimed time starts the count.'"; P-99 "Final. Replaces P-49 (19 Sept)." H2 and H2b "rebuild as v2. Home stays Home, the transfer is a card, and B4 opens as a sheet when the member taps it." Cross-screen rules: every destination string uses "the account name on record", Philanthropy the cause name, fallback "your financial future", "Never hard-code 'Future' or 'your savings'"; durations "1h 27m", never "1:27", including the S5 shield dial; the red edge marks the shield only; P-108 on every record card when both months have data. **Strings FINAL on her file:** P-76 (reworded), P-96 to P-113 as her table words them (P-112 "%@", P-113 "read from Apple Health"), the B4 headline "Move it into %@." filled by the destination; the two she asked to number are assigned here: **P-114 "The 7 days passed."** (H2b card) and **P-115 "moved to %@"** (her P-106b). The provisional P-112 "your savings" and P-113 "Fitness, read from Apple Health" are retired. Read narrowly: this file rules the decisions and the strings; **it is not read as "approve step 2"**, since the H2/H2b v2 and B4-as-sheet change the plan, which is revised the same hour (`2026-09-28-step2-home-and-shell.md`, "REVISION 2026-09-29"). Three items her file leaves unsaid are put to her as D6 (which name is on record), D7 (B4 when nothing is linked) and D8 (the hairlines drawn in her B4 sheet against the no-hairline rule), each with a recommendation. Consequence recorded: `staged/home-gift-card` (P-64a "to Philanthropy") is superseded by the destination rule. Her file names `Rulings 2026-09-29 Step 2.md` as the ruling text; it is not on disk; the HTML is the record.

**§T addendum 37, 2026-09-29, morning. Instruction, verbatim:** "Approve step 2 and I accept your recommendations for d6,7,8". **Ruling: the step 2 plan (`.planning/plans/2026-09-28-step2-home-and-shell.md`, with its REVISION 2026-09-29) is approved for execution** on `staged/step2-home-shell` in worktree `~/Tithe-staged-home`. D6: linked account name first, then the member's own name, then "your financial future". D7: B4 with nothing linked reads "Move it into your financial future.", keeps today's not-linked sub, draws the Amount row only. D8: the B4 sheet draws no lines; rows separated by air. Read narrowly: approval is to build and stage; landing follows the standing rule, pictures first, then her word.

**§T addendum 38, 2026-09-29, evening. Instruction, verbatim:** "lad step 2" (answering the agent's list whose first item was "land step 2"; read as that grant). **Ruling: `staged/step2-home-shell` @ `4b3020ea` is landed on the lane by merge `59a62eec`.** The step 2 strings enter the copy register FINAL (P-76 reworded, P-96 to P-115, the B4 headline). **P-116 "Upcoming" lands inside the step because it was in the pictures she landed, and stays PROPOSED in the register: her word on the string itself is still owed.** Read narrowly: the other open items from the pictures (the D3 latch reading, the days-left line sheet-only, P-65a, exit-time gifts reading Pending, pill labels at 17 Medium, the iOS 17/18 runtime or waiver) are not answered by "lad step 2" except as built; each stays listed for her. Nothing pushed, nothing deployed, no build cut.

**§T addendum 39, 2026-09-29, evening. Instruction, verbatim:** "2. 'upcoming' approved". **Ruling: P-116 "Upcoming" (H8 and H11 Upcoming card) is FINAL.** The copy register row moves from proposed to final; the code comment and its pin's message say so.

**§T addendum 40, 2026-09-29, evening. Instruction, verbatim:** "4. "6 days left to move it."  appears on  the transfer sheet, AND on the H2 card." **Ruling: the P-60 days-left line draws on the H2 transfer card as well as in the B4 sheet**, reversing the agent's step 2 ruling that took it off the card. Plan (short, per the plan-first rule): on `staged/h2-days-left` from the lane head, `RedesignHomeScreen.transferCard` draws `content.outstandingWindowLabel` on H2 (not H2b, where the seven days have passed) where it drew before fix round 1 of Task 8 removed it (`47f149ef`); `HomeView` passes the label again; the pin that asserts the card does NOT draw it (`HomeScreensPinTests`) is inverted, with a mutant (remove the line → pin dies); the sheet keeps its line unchanged. Pictures of H2 before landing. Also received the same hour, verbatim: "The full-screen gate: should it hold until Screen Time access is restored (as built)" — the agent's question repeated without an answer; **not read as a ruling**; the D3 latch stays as built and the question stays open for her plain yes or no.

**§T addendum 41, 2026-09-29, evening. Instructions, verbatim:** "iOS 17 and 18: yes" and, on open items 5 and 6, "For open items 5 and 6, I need a bit more information. But ultimately, I trust your judgment, so you can work with the agents to decide what the best path forward is for both of these." **Rulings under that delegation, after a read-only consult with the product designer (verified by the controller in code and the register):** (5) **P-65a "Reclaiming starts again once you give it." stays.** Correction, the agent's own error: the picture notes and addendum 38 called P-65a "never approved"; it has been FINAL since addendum 21 (2026-09-22, "proceed with all recommended decisions"; copy register row "P-65a; founder 2026-09-22"). It is true in code (an owed gift gates the next session until the donation-complete round trip settles it) and parallels her Future line. (6) **An exit-time gift reads under Verified, under the cause name, in the month it was given**, replacing the agent's Pending ruling: the record is written only when Every.org's completion redirect returns (`ConsequenceService.handleDonationComplete`), the same proof that already makes a settled owed gift read Verified (`ObligationPolicy`, "for charity, by its own round trip"); the exit confirm screen and the ledger already call it settled; Pending would never clear. P-105 governs a claimed Future transfer, not a gift. Built on `staged/h2-days-left` with the addendum 40 change, one pin, pictures before landing. iOS 17/18: the agent frees its own build caches and downloads the iOS 18.6 simulator runtime from Apple first (arm64), then iOS 17 if space allows, to run the tab shell there.

**§T addendum 42, 2026-09-30. Instruction, verbatim:** "land" (answering the agent's list whose first item was "land" for the two staged changes). **Ruling: `staged/h2-days-left` @ `1424afa8` is landed on the lane by merge**: the P-60 days-left line on the H2 card as well as in the B4 sheet (addendum 40), and a gift given at the moment of ending early reading Verified under its cause (addendum 41). Floor 2875 → 2876 in its own commit. Read narrowly: the gate question (D3 latch) and the iOS 17 download stay open.

**§T addendum 43, 2026-09-30. Instruction, verbatim:** "For the full screen gate, are you referring to screen time access enablement? If so, it should stay up until restored". The agent confirms: yes, the gate in question is the full-screen Screen Time access gate (G5), raised under D3 when access was revoked while the app was in the background during a shielded hour. **Ruling: the gate stays up until Screen Time access is restored**, as built (`FocusAuthorizationService` latch, lowered only when access is granted again). No code change; the step 2 ledger's open item is closed.

**§T addendum 44, 2026-09-30. Instruction: the founder's file `Step 3 Plan Review.html` ("Step 3 plan review: flags before approval"; 26 items and the date), whose own rule reads, verbatim: "Every item gives a recommendation. Unless the founder rules otherwise by number, apply the recommendation."** Applied to `.planning/plans/2026-09-30-step3-session-loop.md` as a "REVISION 2026-09-30" section that wins over the rest: conditional outcomes for E7, E6, B8 and B4 not linked on the money-path conversions (items 1, 2, 4, 5); swipe only (7); durations by `fmtDur` (8); nothing-carried routing (11); the red rule as the Playbook words it (13); the calendar card off S1, P-117 withdrawn (21); B4 variants on the step 2 sheet (22); S2 and the fork verified already aligned (23); the E7 photo (26); P-135 reworded; P-154 to P-161 added (and P-162 if chosen). **Not applied, hers to rule:** item 3 (M6), 6 (U7 no queue), 12 ("Your Tithe" or "Your tithe"), 24 (E4 Philanthropy "Settled."), 25 ("Lapsed"), the conversions M1, M2, M4, M5, M8, and the date. Read narrowly: the file is a review, not "approve step 3".

**§T addendum 45, 2026-09-30. Instructions, verbatim, answering the step 3 plan's open rulings by number:** "1. end the hour with nothing charged. 2. no queue, one line on the screen after ending early, and "I've made the transfer" hidden while offline. 3. "Your Tithe" 4. "Given, on your word." 5. "Lapsed" on ledger rows: keep it 6. M1, Fitness decision screen: convert. [...] M4, restoring earn back after a force-quit: convert. [...] M2, earn back's exit link: convert. [...] M8, the linked-account check: convert. [...] M5, "Give instead": defer. [...] B8 stays out of launch, and "Carry it forward" is already the default. M6 (what "End now" does on U2) ends the hour with nothing charged. M3 (keeping the Live Activity) and M7 wait for the first update. 7. The new submission date. Oct 3" (her full reasons are kept in the session transcript; the bracketed cuts are her reasons, not conditions). **Rulings:** (1, M6) U2 "End now" ends the hour with nothing charged. (2, U7) no queue; one line on E4 after ending early; "I've made the transfer" hidden while offline; ruling 9's "offline transfer queue" is superseded by this. (3) "Your Tithe" (capital T) in P-122, P-153 and every string that uses it. (4) E4 Philanthropy reads "Given, on your word." (P-162, FINAL). (5) "Lapsed" stays on ledger rows. (6) **Money-path conversions: M1 (the board's E6 replaces `FitnessExitDecisionView`), M2 (earn back's "Carry it forward instead" path), M4 (restore earn back after a kill), M6 (U2 End now, nothing charged), M8 (`hasLinkedDestination` reads the destination account) are CONVERTED on her words; M5 deferred (B8 out of launch); M3, M7 first update; M9 stays open.** (7) **Submission date 2026-10-03**, replacing ruling 10's 2026-10-01. Read narrowly: these answer the plan's questions; "approve step 3" and her word on the P-batch (P-118 to P-161) are not yet given.

**§T addendum 46, 2026-09-30. Instruction, verbatim:** "approve step 3". **Ruling: the step 3 plan (`.planning/plans/2026-09-30-step3-session-loop.md` with its REVISION section, and the rulings of addendum 45) is approved for execution.** Read narrowly: the P-batch P-118 to P-161 is not yet FINAL; those strings are built as PROPOSED and nothing lands before her word on them and on the pictures. The money-path conversions M1, M2, M4, M6, M8 are built from the payments engineer's exact changes once written, each with its tests and mutants. For the 3 October date the work runs on two branches in two worktrees with disjoint files: `staged/step3-setup` (S1 to S6, U2, U3) and `staged/step3-exits` (E1 to E9, B4, B7, U7, the exit-chain destination, M1, M2, M4, M8), merged together before landing; each keeps one writer.

**§T addendum 47, 2026-09-30. Instruction, verbatim:** "approve new strings". **Ruling: the step 3 P-batch is FINAL as the revised plan words it: P-118 to P-161 (P-117 withdrawn; P-135 as "%@ a day for the next %@ days."), with P-122 and P-153 in "Your Tithe" form (addendum 45), and P-162 "Given, on your word."** Exception, read narrowly: P-124 (the S3 refusal notice) has no words yet (the plan drafts one line per refusal reason at execution); those lines come back to her by number before landing. The copy register rows are written when the strings land in code.

**§T addendum 48, 2026-09-30, evening. Instruction: her review of the step 3 pictures (`step3-pictures.pdf` at `792e5b4e`), verbatim:** "* S5 on iPhone SE: "End early" and the stake's destination fall below the fold. The board says ending is always available, so this is more than a device check. * Unverified Health reading: it still shows "Settled. Nothing is carried." It should go to E9. * S3 refusal line: "Your Tithe is due." brings back "due", and it's set well below the 16px body size. * B4 small text: the secondary lines on all four sheets are about 13px, under the 16px floor. * Light mode: every capture is dark, so B4, B7, E4 and E5 still need light-mode pictures. Found in the pictures: * E1: the hero reads 38m, but the month and year tiles project the full 2h length. The board projects the hero figure. * E2 and S3: E2 shows "3h still yours" where it should show the time left, and S3's times don't match S1's "Now". These may be fixture data, but need confirming. * S2: the Philanthropy card reads "your cause" while E3, E4 and B4 name American Red Cross in the same fixture. * E7 compound: two progress bars share one label. * E6: "750 a day" drops the word "steps". * B4 Philanthropy: the headline says "within 7 days" while the other sheets use the days-left line. * E4 Future: the copy differs from the board; the agent should confirm which one is the approved string." **Rulings read from it:**
- (1) S5 keeps "End early" and the stake's destination visible on every phone. It is not a device check. This reverses the agent's reading.
- (2) An early exit whose Health reading could not be verified routes to E9, not E8b. This reverses the agent's ruling in the README, item 7.
- (3) P-124 (a) is withdrawn: the refusal line must not say "due". The line needs new words; they come back to her by number.
- (4) Secondary lines are no smaller than 16px (the code's "brand body minimum", `TitheDesignSystem.swift:702`). This covers the S3 refusal line and the B4 sheets. Its reach over the other step 3 notice lines is to be confirmed with her.
- (5) E6's per-day figure carries its unit ("750 steps a day …"). This reverses the agent's bare-figure choice for a single steps goal.
- The rest are findings to be traced in code before any change. **Light mode:** the handoff and her ruling 6 (addendum 29) make launch dark-only (`Findings.md:15`, `Playbook.md:19`), so no light-mode pictures can exist. The agent answers this rather than acting on it. Step 3 is not landed. The fixes get a short plan first.

**§T addendum 49, 2026-09-30, evening. Instruction, verbatim:** "approve the token revocation plan". **Ruling: `.planning/plans/2026-09-30-apple-token-revocation.md` (lane `3a24f3a7`) is approved for execution** on `staged/apple-revoke` in worktree `~/Tithe-staged-revoke`, from the lane head. Read the way addendum 46 was read: the plan's recommendations stand, so cancelling Apple's sheet is silent and "Delete anyway" is offered when Apple cannot confirm. P-167 to P-170 are built PROPOSED; they are not FINAL until her word. Her console steps (Services ID, key, the Firebase Apple provider) are hers. No deploy is needed. Nothing lands before her word.

**§T addendum 50, 2026-10-01. Instruction, verbatim:** "land step 3". **Ruling: `staged/step3-setup` @ `0caa6b79` is landed on the lane by merge `8f9b985d`.** It carries the session loop and the picture fixes of addendum 48, including T11 (every sheet and cover obeys her 100% text cap). Read narrowly, in the way addendum 38 was read:
- The strings P-118 to P-162 enter the copy register as FINAL (addendum 47); P-117 is withdrawn.
- Strings still PROPOSED are landed in code with their PROPOSED doc comments and stay out of the register as FINAL until her word: P-124a, P-124b, P-124c, P-163 and P-164.
- Rulings R1 to R3 stand unless she reverses them.

**Still open and NOT covered by this landing:**
- U2 "End now", (a) the record outcome and (b) the strike. U2 is not built.
- M4, met-after-end. M4 must land before build 31.
- F6, the digest tripwires.
- The B4 gift "within 7 days" line (FD-129(c)).
- The S2 card names at 16.
- E1 "0m" in the first minute.
- The derived copy forms (README item 6) and the rulings to confirm (README item 7, as revised).

Nothing is pushed: she pushes.

**§T addendum 51, 2026-10-01. Instruction, verbatim:** "for open items 2-5, please decide the best approach". The agent reads "items 2-5" as items 2 to 5 of its list "Decisions waiting on you" (2026-09-30, night): 2 U2, 3 M4, 4 the new wordings, 5 the B4 gift line. It says this reading to her. If she meant the four-item list sent after "land step 3", the decisions on M4 are the same. That list's items 3 (the revocation console steps, which are hers) and 4 (ENG-3) are not decided here, because a money-path conversion needs her quotable words and a delegation does not convert one (CLAUDE.md, multi-session governance). **Decisions under her delegation (as addendum 41), each with its reason:**
- **U2 (a), the record outcome:** `.interrupted`. Her ruling 1 (addendum 45) says the hour ends with nothing charged; time not shielded is not counted as reclaimed. Reason: the record must not overstate time that was not protected.
- **U2 (b), the strike:** "End now" adds no strike and changes nothing about the Screen Time strike recorded today at the foreground check (`FocusAuthorizationService`, unchanged). Reason: the strike records the revocation, which happened either way. Ending the hour is not a second offence, and this keeps the change to the money rules smallest.
- **M4, met after the end time:** a goal met after iOS ended the app counts as met, even when the end time has also passed. Reason: fail toward the member; the payments engineer recommended it (money-path spec, M4).
- **The wordings:** FINAL as drafted.
  - P-124a "Move your last Tithe first. Reclaiming starts again once it's moved."
  - P-124b "You are already reclaiming. This can start once that time ends."
  - P-124c "This could not start. Nothing is shielded and nothing moves."
  - P-163 "Apple Health couldn't be read."
  - P-164 "Tithe could not confirm your movement, so your apps are open again. Nothing is carried."
  - P-167 "Apple did not confirm."
  - P-168 "Your account can still be deleted. Afterwards, remove Tithe from Sign in with Apple in your Apple Account settings."
  - P-169 "Delete anyway"
  - P-170 "Apple will ask you to confirm it is you."
- **The B4 gift line:** the sheet's Philanthropy headline drops the deadline the code never enforces (FD-129(c) open; `ObligationPolicy` never lapses a gift). It reads P-165 "Give $%@ to %@." (FINAL under this delegation). There is no days-left line for a gift. Home's `giveInstruction` (`HomeView.swift:~1433`) states the same unenforced deadline and is a follow-up proposal, not changed here.

**Execution:** a written plan with a Gap Audit before any code (U2 + M6, M4, P-165), built on a fresh worktree from the lane head. The gated edits follow the payments engineer's money-path spec for the converted M4 and M6 (addendum 45). Each task gets a review and a payments-engineer read before landing. Nothing lands before her word.

**§T addendum 52, 2026-10-01. Instruction, verbatim:** "convert ENG-3". This answers the launch board item "Four backend fixes, ENG-3", whose grant phrase reads "convert ENG-3 C-1, C-2, C-3, C-4". **Ruling: ENG-3 C-1 to C-4 are CONVERTED** as `.planning/audits/2026-09-22-holistic/ENG-3-money-storekit-backend-security.md` proposes them.
- C-1, the server half: the witness selects the newest Item with `purpose === "destination"` and no longer falls back to the source. The client half already landed as M8.
- C-2: `witnessCheck` consumes `removedIds`, so a removed pending match is withdrawn.
- C-3: "Remove linked accounts" calls `itemRemove` per Item, deletes the Item docs and clears the relink fields.
- C-4: `witness` is added to `deleteAccount`'s list, with an enumeration test.

**Re-verified in the lane's code at `82cf7ff1`, before any edit:**
- C-1: `index.js:257` calls `newestPlaidItem(itemsSnap)` unfiltered. The relink webhook does the same at `:587`; the plan rules on it.
- C-2: `removedIds` is built at `transactionsSync.js:80,104,112` and nothing in `index.js` reads it.
- C-3: `revokeBankAuthorization` has no `itemRemove` and no `plaidItems` access.
- C-4: the deletion list ends at `"presence"` (`:1327`) and has no `witness`, while `:332` writes `witness`.

**Read narrowly:**
- C-3's dialog copy hold (`SettingsView.swift`, the "debit authorization" sentence) is NOT converted. It stays with her and counsel.
- C-5 to C-14 are not converted.
- The production checks the report names are hers to run, read-only, with the Admin SDK: the absence of legacy Items without `purpose`, and the orphaned `witness` sweep.
- The functions deploy is hers. The agent stages and tests the change and never deploys. `DEPLOYED.md` is stamped after her deploy.

**Execution:** a written plan first, on a fresh worktree from the lane head (`staged/eng3`). Jest tests and a mutant per fix. A payments-engineer review before her word to land.

**§T addendum 53, 2026-10-01. Decisions under her delegation of M4 (addendum 51, "please decide the best approach"), from the payments engineer's review of M4 on `staged/u2-m4` (`04479c26..18767d70`). The controller checked both P1s in code.**
- **P1-A, built.** The poller's terminals (`FitnessConsequenceService.handleGoalMet` / `handleExpired`) append the record but clear neither the restore marker nor the session keys. A process that dies between the terminal and the phase move therefore restores again on the next launch and records the window a second time. Decision: the restore reads the window's own goal from the App Group goal keys. Only session start and `startGoalPolling` write them; only the terminals clear them. Their absence means "a terminal already ran": clear out and record nothing. This also stops a restore from judging a goal the member changed later (an App Store update or a settings change).
- **P1-B, built.** `HealthKitService` turns every query error into 0 (`:403`, `:427`, `:452`). A background restore while the phone is locked could therefore carry a member who met the goal, against her ruling that met-after-end counts as met. Decision: the resume decision waits until Health can be read (protected data available and the app not in the background), then runs. The shield and the restored phase stay in place meanwhile, so nothing is adopted or lost.
- **Reason for both:** each makes the converted M4 do what her rulings say, and each fails toward the member.
- **NOT decided here (proposals for her):**
  - C-7: the live 30-second poller still checks expiry before the goal, so "met after the end counts" protects only a member whose app was killed and reopened, not one whose app was only suspended. Changing that alters the unchanged `performPollTick`.
  - The P3 items: a midnight read, and later ticks reading 0 while locked.

**§T addendum 54, 2026-10-01. Recording decisions taken under her M4 delegation (addendum 51) that addendum 53 did not list, plus one more from the whole-branch review of `staged/u2-m4` (`02181ae6..fcbe2388`).** Each fails toward the member and stays inside the converted M4 (restore earn back after iOS ends the app). Each was or will be read by the payments engineer before landing.
- **C-4 (built, `1c5e9db5`).** On restore, the Health total the resume decision reads is floored at the M2 baseline (`fitnessEarnBackBaselineCurrent` and its secondary key). An unreadable total never carries more than the gap seen before the kill.
- **M4F-2 (built).** The "Health readable now" check is a pure function (`FitnessConsequenceService.healthReadable(protectedDataAvailable:state:)`), table-tested.
- **M4F-4 (built, `chooseFitnessEarnBack`).** The window's goal is persisted before the restore marker is set, which closes the gap where a crash could leave a marker with no goal on record.
- **I-1 (decided now, to be built with a pin and a payments read).** Starting a new hour clears a stale earn-back marker (`startSession`, beside the existing `consequenceTriggeredSessionId` clear). Without it, a window iOS already ended plus a watch start before any `reconcile()` lets a later ordinary hour be restored as earn back, and potentially carried, after a kill.

**Still hers, not decided here:**
- C-2: a paused hour that runs out.
- C-3: strike accrual during a paused hour.
- C-7: the live poller checks expiry first.
- The `OccurrenceEvaluator` proposal.
- P-171 and P-172.
- The E7 placement of the FINAL unreadable sub.
- Access re-granted during earn back does not re-shield (older than this branch).

**§T addendum 54, CORRECTED 2026-10-01 (controller, from the payments engineer's read of `e442d0a7`).** Item I-1 says a new hour "replaces a window iOS already ended". It also drops an earn-back window that is still open, when the member starts a new hour from the watch before the app has reconciled after iOS ended it. That window is dropped with no debt and no final record. It still fails toward the member. The other start paths all run after `reconcile()`, so only the watch path reaches it. Carried, not built: the debug-only `startSessionWithoutShields` does not clear the marker (tests only; L-1).

**§T addendum 55, 2026-10-01. Instruction, verbatim:** "plan Philanthropy coming soon. 4. im the only one on testflight so its fine 5. whichever you recommend". She answers the agent's list.
- (4) Existing Philanthropy members: she is the only TestFlight member, so no migration or grandfathering is needed.
- (5) Delegated, and the agent's decision is an in-app launch constant, not a server switch. Reasons: no edit to the gated `LaunchConfigService`; no dependence on the network; it cannot be flipped by accident; and turning Philanthropy on later warrants its own App Review look (Guideline 3.2.1(vi), nonprofit donations), so pairing it with an app update costs nothing.

**Ruling:** a plan is written, with the Gap Audit, for showing Philanthropy as "Coming soon" and not selectable everywhere a member chooses where the Tithe goes, at launch. The downstream gift surfaces (E4 and E5 Philanthropy, B4 gift, the cause picker, the Every.org hand-off) stay in code, unreached. New words and the design change come to her by number before any code. Nothing is built before her word on the plan.

**§T addendum 56, 2026-10-01. Instruction, verbatim:** "land u2 and m4 after you've reviewed the attached doc". The attachment is her handoff "Handoff 2026-10-01: U2, M4 and the gift sheet", whose source board is `boards/U2 M4 Workbench.dc.html`, reviewed against `u2-m4-pictures.pdf`.

**Ruling: `staged/u2-m4` @ `f53d3c60` is landed on the lane by merge `08e08fb9`**, after the agent reviewed the doc. Read narrowly: the branch lands as built and as pictured. The handoff's screen edits are NEW screen changes. They are taken as the next change, with a plan first and pictures before landing (her standing rule). The landing does not build them.

**The handoff's strings are her own words.** They take P-numbers P-173 to P-181, held until the plan confirms each one is buildable:
- P-173: "paused"
- P-174: "If you end now, nothing moves."
- P-175: "Screen Time access was turned off, so %@ is open." (it replaces the proposed P-171)
- P-176: "Reading your steps."
- P-177: "Your apps are open."
- P-178: "to give"
- P-179: "I already gave it"
- P-180: "Open Screen Time settings"
- P-181: "Open Health settings"

The Philanthropy plan's new strings therefore start at P-182.

**The agent's review of the doc** (verified-in-code unless marked):
1. **The board file is not on disk.** `boards/U2 M4 Workbench.dc.html` is in neither `~/Tithe-lane/design_handoff_tithe_launch/boards/` nor `~/Tithe/`. The plan works from the doc's text until she adds the board.
2. **"One sentence per line in body copy (now in CLAUDE.md)" is not in `CLAUDE.md`,** at the lane or at `~/Tithe`. The agent asks before adding it, since `CLAUDE.md` is hers.
3. **"Open Screen Time settings" via `App-Prefs:root=SCREEN_TIME`** is a non-public URL scheme. App Review rejects apps that use it (Guideline 2.5.1, non-public API; asserted from App Review practice, not re-fetched). The app uses only `UIApplication.openSettingsURLString` today, which opens Tithe's own page in Settings, not Screen Time. There is no public link to the Screen Time page. A decision for her.
4. **"so Instagram is open." with the app name interpolated:** Family Controls never gives the app an app's name as text. The name can only be drawn by the system's `Label(applicationToken)` view (asserted from Apple's FamilyControls docs, not re-fetched). It can be shown, but as a view inside the sentence, not as a string. That is feasible with a layout cost; the plan will prototype it.
5. **E7 "Open Health settings", only when the read failed for permission:** HealthKit does not reveal whether read access was denied (by design; asserted from Apple's HealthKit docs). The app cannot tell a permission failure from a transient one. A decision for her: always show the action on the no-goal frame, or never.
6. **E7 "Apps stay shielded until 5:30 PM." (time only) is not in the doc's P-list.** It is a new form of P-137. Its number is held for her word.
7. **E8c "Your apps are open." is true.** On expiry the fitness service clears the shields itself (`FitnessConsequenceService.handleExpired`, "Safety-critical: clear shields ourselves").
8. **B4 "I already gave it" records attested at once.** `ObligationPolicy.attest` (gated) allows attestation for a gift only after its window (`canAttest || windowHasPassed`). `RedesignObligationMapping.attestVisible` keeps same-day gift attestation closed on purpose ("Hunt #1"). Same-day self-settle on Philanthropy is a money-path change for her to convert. Also, if Philanthropy is "coming soon" at launch (addendum 55), B4 Philanthropy is unreachable at launch.
9. **"Light-mode captures still owed for all five screens":** launch is dark-only by her ruling 6 (addendum 29; `Findings.md:15`). This was answered the same way in addendum 48.
10. **E7 with no goal readable has no "Carry it forward instead":** the member's only way out until the end time is to wait. That is her design; it is noted, not changed.

**Open rulings, unchanged:** C-2, C-3, C-7, OccurrenceEvaluator.

**§T addendum 57, 2026-10-01. Instruction, verbatim:** "approve the handoff plan, approve the Philanthropy plan". **Rulings:** both plans are approved for execution, read as addendum 46 was, so their recommendations stand unless she names a number.
- `.planning/plans/2026-10-01-u2m4-handoff.md` (`8ebdd856`) runs on `staged/u2m4-handoff`.
- `.planning/plans/2026-10-01-philanthropy-coming-soon.md` (`fbc3c939`) runs on `staged/philanthropy-soon`. That branch was brought up to the lane by merge, because it was cut before U2/M4 landed.

Strings, read narrowly:
- **FINAL as her own words:** P-173, P-174, P-176, P-177, P-178 and P-179, from her handoff.
- **Held:** P-175 (pending the spike's go/no-go on her phone), P-180 (R-H1, the private Screen Time URL) and P-181 (R-H3, until her phone shows Health on Tithe's Settings page).
- **PROPOSED, built PROPOSED and not FINAL until her word:** P-182 and P-183.

Nothing lands before her word on the pictures.

**§T addendum 57, CLARIFIED 2026-10-02 (controller, from the final review of `staged/u2m4-handoff`).** Of the two strings addendum 57 marks PROPOSED:
- **P-182** is E7's time-only line, "Apps stay shielded until %@.", from the U2/M4 handoff plan.
- **P-183** is "Coming soon", from the Philanthropy plan.

That numbering matches the code on both branches.

**§T addendum 58, 2026-10-02. Instruction, verbatim:** "land the handoff, land Philanthropy". **Rulings:**
- `staged/u2m4-handoff` @ `61dcb2b0` is landed on the lane by merge `c7f4b31b`.
- `staged/philanthropy-soon` @ `faf7cdd4` is landed by merge `c8f66ba3`. The only conflicts were the test floor and its history file; both history entries were kept.
- **Lane ship check PASS at `c8f66ba3`:** iOS 3046 executed, 4 skipped, 0 failed; backend 153/153; Release build; flag sites 32. The floor moves to 3046, with a combined history entry.

The copy register gains P-173, P-174, P-176 and P-177 as FINAL (her handoff words, made FINAL by addendum 57).

Read narrowly, as addendum 38 was:
- P-182 ("Apps stay shielded until %@.") and P-183 ("Coming soon") land in code still marked PROPOSED. They stay out of the register until her word.
- P-175, P-180 and P-181 stay held behind their switches.
- T6 (the gift sheet) stays deferred until Philanthropy turns on.

The controller's rulings that she can reverse are listed in each branch's README.

**Still hers:**
- New words for "Reading your steps." when the goal is not steps.
- The watch's disabled line for a coming-soon path.
- P-182 and P-183.
- The phone checks (VoiceOver, the R-H2 spike's G1 to G4, the scene-phase sequence, Health on Tithe's Settings page).
- ENG-3 ("land ENG-3", then her counts and the deploy).
- The token revocation console steps and "land".

Nothing is pushed.

**§T addendum 59, 2026-10-02. Instruction, verbatim:** "land ENG-3". **Ruling: `staged/eng3` @ `e4eaca92` is landed on the lane by merge `57cc2791`** (ENG-3 C-1 to C-4, converted in addendum 52, with the C-2 false-withdrawal fix and the payments engineer's sign-off).
- **Lane ship check PASS at `57cc2791`:** iOS 3046 / 4 / 0; backend 173/173; Release build.
- **Deploy-note step 0 holds** (checked by the agent): `git diff 0ae5263d..HEAD -- backend/` shows only the ENG-3 commits, plus the two expected extras (the `firebase.json` emulator line from `7a6f2459`, and the `DEPLOYED.md` stamps).
- **Not deployed.** The functions deploy is hers: steps 1 and 2 of `backend/functions/PENDING-DEPLOY-ENG3.md` (the read-only purpose census and the orphaned-`witness` count with an Auth cross-check), then `firebase deploy --only functions --project tithe-app-192e5` from `~/Tithe-lane/backend`.
- The agent stamps `DEPLOYED.md` after she reports the result.
- Still owed, not in this landing: C-5; the Remove-dialog copy hold; the four ENG-3 proposals (the itemRemove-failure tombstone, clearing the `plaidPendingDisconnect*` fields, `purpose` validation at link, the scanner widening).

**§T addendum 60, 2026-10-03. Instruction, verbatim:** "approve the C-5 plan" (given as `/superpowers:executing-plans approve the C-5 plan`). **Ruling: C-5 is converted as written in `.planning/plans/2026-10-03-c5-witness-results.md` (`f99bfb75`), with D1 and D2 as recommended**, since she named no other answer:
- **D1 yes:** an answer about a different obligation applies matches as well as withdrawals, through `ObligationPolicy.applyOther`.
- **D2 yes:** `Tithe/Services/WitnessCheckService.swift` joins `MoneyPathDigestPinTests` as the twelfth file.
- Gated files changed on these words: `ObligationPolicy.swift`, `SettlementService.swift` (digests move in the same commits).
- Built on `staged/c5` in `~/Tithe-staged-c5`, cut from the lane at `f99bfb75`. App-only; no backend change; no deploy. Lands only on "land C-5".
- **Carried, not converted:** S-1 (server: a pending-held match with no posted form and no removal falls through to `firstMatch` and can take a newer obligation's same-amount credit, `backend/functions/index.js:426-431`). Needs her words, a backend plan and her deploy.
- **Built and staged, 2026-10-03:** `staged/c5` @ `cf42a935` (worktree `~/Tithe-staged-c5`). Ship check PASS at `c41fbb49`: iOS 3064 / 4 / 0; backend 173/173; Release build; flag sites 32; floor 3046 → 3064 (+18). Every named mutant applied, seen to fail, reverted (ledger `~/Tithe-staged-c5/.superpowers/sdd/c5/progress.md`). Payments review: ready with nits, no P0 or P1. Swift review: no blockers. Review round `c41fbb49`: the lapse hazard pinned, `isHeld` reads `witnessWasPending`, a bad `results` entry logs its own site.
- **For her words, not built:** S-1, now raised by both reviews (the billed claim for a newer obligation lets an older pending-held one take its credit until posting; total owed right; heals at posting in the traced paths), with the payments engineer's draft: the server answers `noMatch` and keeps the stored match (no client change; a deploy). P2-2 (rare: two checks in flight answering out of order can recreate a false "kept"; draft serializes witness calls in `checkWitness`). P2-3 (pre-existing: the primary `apply` has no freshness guard). Nits: an amount guard in `applyOther`; one `loadAll()` per answer set.
- The plan's S-1 row is corrected visibly (`d7b490db`). Lands only on "land C-5".

**§T addendum 61, 2026-10-03. Instruction, verbatim:** "land C-5, plan S-1". **Ruling: `staged/c5` @ `cf42a935` is landed on the lane by merge `a321f930`** (C-5, converted in addendum 60).
- **Lane ship check PASS at `a321f930`:** iOS 3064 / 4 / 0; backend 173/173; Release build; flag sites 32; floor 3064.
- App-only; no deploy. Worktree `~/Tithe-staged-c5` is fully landed and can be removed on her word.
- "plan S-1" is a request for a plan, not a conversion: `.planning/plans/2026-10-03-s1-pending-held-keeps-match.md` (+ PDF). Converts on "approve the S-1 plan" (D1 `noMatch` recommended). Backend only; her deploy after landing.

**§T addendum 62, 2026-10-03. Instruction, verbatim:** "approve the S-1 plan". **Ruling: S-1 is converted as written in `.planning/plans/2026-10-03-s1-pending-held-keeps-match.md` (`c5a52598`), with D1 as recommended** (she named no other answer): a witness match held on a still-pending row, neither posted nor removed in this drain, answers `noMatch` and keeps its doc; never a fresh `firstMatch`.
- Money path (`backend/functions/index.js`, the witness callable). Backend only; no app change.
- Built on `staged/s1` in `~/Tithe-staged-s1`, cut from the lane at this commit. Lands only on "land S-1"; the deploy is hers after landing.
- **Built and staged, 2026-10-03:** `staged/s1` @ `b28576f0` (worktree `~/Tithe-staged-s1`). Ship check PASS at `35969e12`: iOS 3064 / 4 / 0; backend 177/177 (+4); Release. Mutants M-S1a, M-S1b, M-C2a, M-P1a died. JS review: no blockers (its deploy-note finding fixed in `b28576f0`: land first, then deploy). **Payments review: not ready, P1 on G5**, confirmed in code by the agent: if Plaid delivers an unlinked posted row in one update and the pending removal in a later one, S-1 answers `noMatch` and then withdraws an obligation the member paid (before S-1 this resolved correctly). Plaid's docs say the pair "should happen within the same overall update" (not guaranteed); one check reads a whole update (`transactionsSync.js:84-109`). The plan's G5 row was wrong ("delay only") and is corrected visibly (`35b12b84`). **Her decision:** R1, land with the limit documented and pinned; or R2, let a pending-held match fall through only to an unlinked POSTED row, after every other obligation in the call has picked (more money-path change, new reviews).

**§T addendum 63, 2026-10-06. Instruction, verbatim:** "R1, land S-1". **Ruling: R1.** S-1 lands as built; the G5 split-update limit (a Plaid update split across two checks withdraws a paid obligation) is accepted, documented in the guard's comment and the plan, and pinned by `S-1 known limit (R1)` in `witnessCheck.test.js` (`198b4a91`) so any change to it is deliberate. R2 stays the fix if the split is ever seen. **`staged/s1` @ `16184d3e` is landed on the lane by merge** (hash below). Jest 178/178.
- **Landed by merge `fc7dc7ec`; lane ship check NOT yet run.** **Agent error, recorded 2026-10-06:** the S-1 review-round commit `b28576f0` staged `backend/` with `git add` and swept in the worktree's untracked `node_modules` symlink (the rule: never commit them). Merging S-1 onto the lane then replaced the lane's ignored package folder `backend/functions/node_modules` with that self-referencing link, deleting the installed backend packages; every staged worktree's link to it is broken too. No source lost, nothing pushed or deployed. Forward fix `2d2ff74b`: the link is untracked, and `.gitignore` now matches the link form (`backend/functions/node_modules` without the slash). `~/Tithe/backend/functions/node_modules` is not a usable copy (434 of 459 locked packages missing). **Reinstall needs her permission (a download):** `npm ci` in `~/Tithe-lane/backend/functions`. The lane ship check and her S-1 deploy both wait on it. `staged/apple-revoke`'s older `.gitignore` does not ignore its link: stage files by name at its merge.
- **2026-10-06, later:** she ran `npm ci` in `~/Tithe-lane/backend/functions` herself (515 packages; the Node 22 engine warning and `npm audit`'s 24 findings are pre-existing, not acted on). Packages restored; the worktrees' links resolve again. **Lane ship check PASS at `3ee65414`:** iOS 3064 / 4 / 0; backend 178/178; Release build; flag sites 32. S-1 is landed. Next: her deploy per `backend/functions/PENDING-DEPLOY-S1.md`. Worktrees `~/Tithe-staged-s1` and `~/Tithe-staged-c5` are fully landed and can be removed on her word.

**§T addendum 64, 2026-10-07. Instruction, verbatim:** "proceed with steps 1-3" (answering the agent's "say 'land revocation' … When you say it, I'll: 1. merge … 2. settle the test count … 3. run the full ship check"). **Ruling: `staged/apple-revoke` @ `7454750b` is landed on the lane by merge `8044be9d`.** Her console steps were reported done by her on 2026-10-07 (asserted, not seen). The different-Apple-ID case keeps "Delete anyway" (P-167 to P-169), as the agent stated and she did not change.
- Conflicts resolved keeping both sides (TabSeed, the history, the floor). Files staged by name; the branch never committed a `node_modules` link (checked with `git ls-tree`).
- **Lane ship check PASS at `8044be9d`:** iOS 3091 / 4 / 0; backend 178/178; Release build; flag sites 32; floor 3064 → 3091, measured.
- Proof is hers: the TestFlight walk on build 31 (plan Task 5: after deletion, Tithe is gone from iOS Settings → Sign in with Apple), plus the App Review note line. Worktree `~/Tithe-staged-revoke` is fully landed and can be removed on her word.
- **Correction, 2026-10-07 (the agent's own inconsistency):** the launch board's revocation row (from 2026-10-01) listed the different-Apple-ID choice as "dead end (recommended) or Delete anyway". On 2026-10-07 the agent recommended keeping "Delete anyway" without saying that this reversed the board's earlier recommendation. The landed code does "Delete anyway" (`AuthService.swift:363-371` → `AppleTokenRevocation.swift:67`, pinned in `SettingsPinTests.swift:654-668`). The agent's reason for the reversal: the same "Delete anyway" is already offered for every other Apple failure (for example no Apple Account on the device), so a dead end only for a different Apple ID adds no protection against someone already holding the signed-in phone, while it can strand a member. Told to her the same day; a change to a dead end stays open on her word.

**§T addendum 65, 2026-10-08. Instruction, verbatim:** "i approve the above copy updates P-182 final, P-183 final, P-184 as written, P-185 as written". **Ruling: four strings FINAL.**
- **P-182** "Apps stay shielded until %@." (E7's time-only line, the no-goal frame with no goal on record). In code since the U2/M4 handoff landing; its PROPOSED comments become FINAL.
- **P-183** "Coming soon" (Philanthropy's label on every chooser). In code since the Philanthropy landing; PROPOSED comments become FINAL.
- **P-184** "Reading your movement." (new): E7's reading line when the goal on record is not steps alone (active calories, exercise minutes, a specific workout, or a compound with any of these). "Reading your steps." (P-176) stays for a steps-only goal.
- **P-185** "Philanthropy opens soon. Choose another path on the phone." (new): the watch's line under a dimmed Begin when the apps ARE set up and the stored path is coming soon. "Your apps aren't set up yet. That happens on the phone." stays when the apps are not set up.
- P-184 and P-185 change what screens say, so they follow the standing rules: a short plan with the Gap Audit (`.planning/plans/2026-10-08-p184-p185-copy.md`), her word on it, pictures before landing.

**§T addendum 66, 2026-10-09. Instruction, verbatim:** "approve the copy plan land the copy and bump to 31 (i think its actually 32, but regardless, please bump)". **Rulings:**
- **The copy plan** (`.planning/plans/2026-10-08-p184-p185-copy.md`) was built on `staged/copy-p184` and **landed by merge `39f9e2dc`**. Pictures were sent to her before the merge (`.planning/proposals/2026-10-08-copy/`). Found while taking them and fixed in the branch: the watch cut its dimmed-Begin caption to one line, so the existing "Your apps aren't set up yet. That happens on the phone." never showed whole; it now wraps (no words changed). Reviews: Swift no blockers; accessibility approves. Branch ship check PASS 3096; review round +1 test.
- **Build 32**, not 31 (`eb5ab52c`). The repo and the Xcode archives on this Mac show 30 as the last build (`Tithe-2.0-30`, 2026-09-23); 31 is skipped, because App Store Connect accepts a gap but refuses a repeat, so 32 is right whether or not a 31 was uploaded elsewhere. `MARKETING_VERSION` stays 2.0.
- **Lane ship check PASS at `eb5ab52c`:** iOS 3097 / 4 / 0; backend 178/178; Release build; flags 32; floor 3091 → 3097.
- **Carried for her:** the watch idle screen can clip at large watch text sizes (letting it scroll changes the layout); the dimmed Begin at 40% opacity (her 55% rule). Worktree `~/Tithe-staged-copy` is fully landed.

**§T addendum 67, 2026-10-09. Instruction, verbatim:** "yes proceed with option 1" (answering, after the flow sheet `.planning/proposals/2026-10-09-opening/opening options 1 and 2 (board screenshots).png`: Option 1, "New 01–05, cut 06–08"; Option 2, "Cut 01–05, keep 06–08"; Option 3, "Keep both"). **Ruling: the opening is her new 01–05, then 09 How it works. 06 Thesis, 07 Problem and 08 Tagline leave the flow** (her board's own recommendation: "Recommend cutting O2, O3 and O4: the manifesto now carries them"). The enum cases and screens stay in code, unreached (rawValues frozen), as with `.intent`. Back from 09 returns to the opening at beat 5. Her earlier question ("i thought we planned and agreed to remove the original first 4 screens") is answered by this ruling: the record held her 09-25 removal of the OLD beats (addendum 26), reversed by her 09-28 rulings (addenda 29, 30), and the board's unruled recommendation to cut 06–08, now ruled. Planned in `.planning/plans/2026-10-09-the-opening-01-05.md` (Task 2b added). Build waits on "approve the opening plan" with D1 and D2.

**§T addendum 68, 2026-10-09. Instruction, verbatim:** "approve the opening plan, board photos for now, dots as indicators. then conduct a holistic code review" (given as `/code-review …`). **Rulings:** the opening plan (`.planning/plans/2026-10-09-the-opening-01-05.md` at `9884034d`) is approved; **D1: the board's photos for now** (`user-t3-0{1-5}.webp`, 804×536 / 536×804; the originals replace them later as a file swap); **D2: the dots are indicators, not tappable.** **P-186 to P-195 are FINAL** (her handoff words, approved with the plan). Built on `staged/opening`; a holistic code review of the branch follows the build; lands on "land the opening".

**§T addendum 69, 2026-10-09. Instruction, verbatim:** "A1, voiceover: 2 of 5, keep the inactive dots as recommended" (answering the holistic review `.planning/proposals/2026-10-09-opening/REVIEW.md` on `staged/opening`: decision A, 09 joins this build; A1 = rule her board's 09 words and ship the board's 09 whole; C, the VoiceOver value and the dots). **Rulings:**
- **09 How it works is rebuilt to her board in this build** (photo `t3-09-v2`, the opening's scrims and chevron, the cream progress bar, Bold 44 headline, the SET / PROTECT / REDIRECT grid, the glass "Continue"; no monogram).
- **Her board's 09 words are FINAL:** P-196 "How Tithe works." · P-197 "SET" · P-198 "Choose what to protect and what stepping away is worth." · P-199 "PROTECT" · P-200 "Tithe protects that time from the apps you chose." · P-201 "REDIRECT" · P-202 "Step away early, and your Tithe moves toward what you value." ("Continue" exists.) Today's 09 words ("How it works." and the three numbered sentences) are retired.
- **The opening's VoiceOver value reads "2 of 5"** (was "Beat 2 of 5"); the label stays "Progress".
- **The inactive dots stay at 0.34** (her board).
- The review's in-scope fixes (rows 1 to 15) proceed under the approved plan.

**§T addendum 70, 2026-10-09. Instruction, verbatim:** "land the opening". **Ruling: `staged/opening` @ `16774d92` is landed on the lane by merge** (the opening 01–05, 06–08 cut, 09 rebuilt; addenda 67–69; holistic review resolved). Then build 33 (`CURRENT_PROJECT_VERSION = 33`), as the agent's handover stated as the next step; one lane ship check covers both.
- **Lane ship check PASS at `8318bd3c` (merge `96409e75` + build 33):** iOS 3099 / 4 / 0; backend 178/178; Release build; flag sites 32; floor 3099. Worktree `~/Tithe-staged-opening` is fully landed and can be removed on her word. Build 33 is ready for her archive and upload from `~/Tithe-lane`.

**§T addendum 71, 2026-10-11. Instruction, verbatim:** "land staged/capture-and-tripwire". **Ruling: `staged/capture-and-tripwire` @ `8f4206f9` is landed on the lane by merge** (fidelity program Wave 2, built the same day on her words "I approved the fidelity program on 2026-10-11 (DEC-071). Build Wave 2 on this branch. Do not land, do not push."). What landed: the router's node for the live intake (37); a tripwire that fails when any of 33 old surfaces gains, or silently loses, a place a Release build draws it; all 80 debug seams classified by what a picture taken with each one is; `capture-live.sh`. The plan's proposed `-titheSeedOnboardingStep` was not built: it is the existing `-titheSeedOnboarding`. No gated file, no member-facing string, no project file.
- **Lane ship check PASS at `82620de1` (the merge):** iOS 3109 / 4 / 0; backend 178/178; Release build; flag sites 32; floor 3109. **It landed BEFORE `staged/entitlement`** (Session A, TOS-004, money path, still staged at `5b95327c`), the reverse of the order the task note expected. That moves three things to Session A's landing: re-measure the floor (its branch says 3118 on the old base); keep both entries in `ship-check-history.md`; and, if P3 is in it, lower the tripwire's `PaywallView` entry from 1 to 0, which the test will ask for by name. Open from Wave 2, hers: the one-minute device check (double-tap the pill on 09) that settles the `advance()` audit's undetermined class.
