# S4, the OS shield — loved-products scorecard (pass 1, 2026-09-15)

Read-only pass at `redesign-2026-09` / `8c50865`. Nothing built, nothing run: every claim below is
either **verified** (cited `file:line`) or **inferred** (labelled). No build or simulator diff was
taken, per the brief's read-only instruction.

## Surface as read

The OS shield is what iOS draws over a shielded app while Tithe's shields are up. It is a fixed
five-slot panel — `backgroundColor` / `icon` / `title` / `subtitle` / one primary button — built in
`ShieldConfigExtension/ShieldConfigurationProvider.swift:104-113`, with `secondaryButtonLabel: nil`
(`:112`). Ground `#1A1211`, ink `#F5F1EA`, Skye `#A8C8E6` button (`:54-58`), the `TitheLogo` raster
as icon (`:107`), system fonts only (`:21-22`).

It has exactly **two states**, chosen at `:99` by `isFitness` (`:69-72`, reading the stale-prone
`tithe.session.titheMMethod`):

- standard — title `"In session"` (`Tithe/ShieldCopy.swift:36`), subtitle
  `"Shielded until it is back on."` (`:40`)
- fitness — subtitle `"4,000 / 7,000 steps. Shielded until it is back on."`
  (`ShieldCopy.swift:50-55`, figures from `ShieldConfigurationProvider.swift:79-94`)

Both carry one button, `"Stay focused"` (`ShieldCopy.swift:74`), handled at
`ShieldActionExtension/ShieldActionExtension.swift:59-71`, where **both** the primary and the
(non-existent) secondary case return `.close`. Every render also writes one attempt tick to the app
group (`ShieldConfigurationProvider.swift:126-151`), consumed by Clarity's trigger card
(`Tithe/Services/PatternsEngine.swift:215-263`) — the count is never shown, by design (`:224-228`).
Strings are pinned by `TitheTests/CoreLoopCopyTests.swift:643-677`.

The in-app references (`Tithe/Screens/Redesign/ShieldPhaseScreens.swift`, and the `sessionActive`
draw `ShieldScreen` in `CommitFlowSessionScreens.swift:330-430`) show what this surface is *meant*
to be: session name, path line, a live dial, `"left to reclaim"`, and a second door
(`"Unlock options"`, `CommitFlowSessionScreens.swift:405-412`). The OS shield has none of it.

## Scorecard

| Q | Score | Evidence (file:line) | One-line reason |
|---|---|---|---|
| Q1 The cue | **Behind** | `Tithe/ShieldCopy.swift:40`; `Tithe/AppGroup.swift:180` | "until it is back on" is a *what* with the *when* deliberately withheld, while `tithe.session.scheduledEnd` already holds it. Covered by **PC-3**. |
| Q2 Nothing contingent | **Ahead** | `ShieldConfigurationProvider.swift:104-113`; `ShieldActionExtension.swift:59-71` | The shield withholds nothing earned, offers no status, no streak, no repair to buy; it only states a term the member set. |
| Q3 The lapse is not a wound | **At** | `ShieldCopy.swift:50-55`; `Tithe/Screens/Redesign/ShieldPhaseScreens.swift:290` | Fitness reads as delivered-of-target, never a zero or a red; but the figure it prints is frozen (F1), so it can understate what the member actually delivered. |
| Q4 Value before the ask | **n/a** | `ShieldConfigurationProvider.swift:104-113` | The surface asks for nothing — no identity, money, permission or attention. There is no ask to sequence. |
| Q5 Friction tells the truth | **Behind** | `ShieldCopy.swift:36,40`; `ShieldConfigurationProvider.swift:14-20,79-94`; `DeviceActivityMonitorExtension.swift:77-87` | Three separate ways the panel is not true at the friction moment: no time (F3), a frozen "live" figure (F1), and "In session" asserted when no session exists (F2). PC-3 fixes one of the three. |
| Q6 Timing handed to the member | **Behind** | `ShieldCopy.swift:40`; `Tithe/Services/SessionService.swift:1704-1711` | The one moment where the member most wants to anticipate the end, the product refuses to name it, though it persisted the answer on start. Covered by **PC-3**. |
| Q7 Quiet, immediate acknowledgement | **Missing** | `ShieldActionExtension.swift:60-63`; cf. `Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift:31` | The member's act of stopping is acknowledged by nothing — no haptic, no mark, no change of state. The in-app twin fires `TitheHaptics.tap()`; the extension fires nothing (whether it *can* is unverified). |
| Q8 An artefact | **Missing** | `ShieldConfigurationProvider.swift:126-151`; `PatternsEngine.swift:232-263` | Nothing here the member could mind losing. The surface *manufactures* the only candidate (the attempt record) and correctly never shows it — so the gap is real but the fix does not belong here. |
| Q9 A published refusal | **Missing** | `ShieldConfigurationProvider.swift:104-113` | Four text slots, none of them a refusal. Defensible on a panel this small; covered strategically by **PC-8**, which places the no-list in Settings and the listing, not here. |
| Q10 The end is the memory | **Behind** | `ShieldCopy.swift:74`; `ShieldActionExtension.swift:59-71`; `ShieldConfigurationProvider.swift:112` | The most-repeated last screen in the product is fixed copy that names nothing about this member, ends in a button whose effect is undeclared and documented wrongly (F4), and offers no honest route onward (F5). |

## Findings

- **F1 · high · `ShieldConfigurationProvider.swift:36-38, 79-94` · Q5, Q3 · NEW.** The file header
  calls the fitness figures "the one piece of genuinely live, per-member data this surface can show"
  (`:36-38`). It is not live. `tithe.fitness.currentProgress` is seeded once at session start
  (`SessionService.swift:1786-1810`) and thereafter written only by the earn-back polling loop
  (`FitnessConsequenceService.swift:110,184`), which starts only when a fitness consequence fires
  (`TitheApp.swift:164-170`). **What the member experiences:** a wellbeing member who walks for
  three hours is shown the same step count every time they reach for a shielded app; a
  `specificWorkout` member is shown `0 / 1 workouts` for the whole session — a fact the code itself
  concedes at `SessionService.swift:1801-1803`. The one number that could reward them for the walk
  is a number that pretends they never took it. **If fixed:** the shield becomes the durable,
  informing friction the rubric's Q5 is drawn from, instead of a ritual. **Cost: medium** — the
  extension has no HealthKit entitlement, so the fix is either app-side refresh across the whole
  wellbeing session (battery, behaviour) or dropping/stamping the figure (copy). Founder call.

- **F2 · high · `ShieldConfigurationProvider.swift:99-113`, `:69-72` · Q5 · NEW.** The title
  `"In session"` (`ShieldCopy.swift:36`) is asserted unconditionally; the extension never reads
  `tithe.session.isActive` (`AppGroup.swift:202`). A schedule window applies shields with no session
  running — `DeviceActivityMonitorExtension.swift:39-53, 77-87` applies the store and sets
  `blockingConfirmed` and `shield.ownerActivity`, but never `sessionIsActive`. Compounding it,
  `tithe.session.titheMMethod` is written on start (`SessionService.swift:380, 457`) and is **not**
  in `clearActiveSession`'s list (`SessionService.swift:1812-1826`), so a stale `"Your Wellbeing"`
  can route that render down the fitness branch and print the *previous* session's step figures.
  **What the member experiences:** told they are in a session they never started, optionally with
  yesterday's numbers attached. **If fixed:** the surface can be believed, which is the precondition
  for PC-3 being worth shipping. **Cost: low** — one guard and one `removeObject`.

- **F3 · medium · `ShieldCopy.swift:40`; `AppGroup.swift:180` · Q1, Q5, Q6 · covered by PC-3
  (FD-59).** "Shielded until it is back on." names no time, though `tithe.session.scheduledEnd` is
  written on every start (`SessionService.swift:1705`) and the extension reads the app group four
  lines away. The member cannot decide how to spend the next ten minutes because they are not told
  whether there are ten. Keys audit is in §Answer to the PC-3 question below. **Cost: low.**

- **F4 · medium · `ShieldActionExtension.swift:6-12` vs `:59-71` · engineering method (doc-vs-code)
  · NEW.** The file's doc comment describes a shipping behaviour that does not exist: a secondary
  button labelled "Take My Tithe" that "writes `earlyExitRequested = true` to App Group, clears all
  shields via the named store" as Gate 1 of a two-gate flow. The code has no such branch —
  `.secondaryButtonPressed` returns `.close` (`:65-66`), and the provider never offers a secondary
  label (`ShieldConfigurationProvider.swift:112`). `:61-62` further calls `.close` "dismiss shield
  overlay, keep blocking active", which is not what that case is named for. This is exactly the
  class of source the method rule exists to stop (a comment read as behaviour). **If fixed:** the
  next reader of this extension does not ship against a flow that was never wired. **Cost:
  trivial** (correct the comments; dated, visible).

- **F5 · medium · `ShieldConfigurationProvider.swift:110-112`; `ShieldActionExtension.swift:60-63` ·
  Q10, Q7 · NEW.** One button, one undeclared effect, no return route. The member who reached for
  the app and stopped gets no acknowledgement (Q7) and no door: the in-app twin offers
  `"Unlock options"` (`CommitFlowSessionScreens.swift:405-412`) and the redesign carries a whole
  honest exit chain (`ShieldPhaseScreens.swift:171-175`), none of it reachable from here. The
  member who genuinely needs out must leave the shield, find Tithe, and open it. Withholding the
  exit here may be deliberate (the Task 12 brief froze action semantics,
  `ShieldConfigurationProvider.swift:27-35`) — but if so it is an unstated design position, not a
  documented refusal. **Cost: low** to state it; **high** to change it (a founder decision about
  whether the OS shield may reach the money path at all).

- **F6 · medium · `RedesignShieldFlow.swift:26`; `RedesignSessionLoopMapping.swift:114-122`;
  `Tithe/Models/SchemaV5.swift:183-205` · PC-3 feasibility, not a defect · NEW.** PC-3 names "the
  session name (Morning, or the schedule block's label, plan 5 L6)". **The schedule block's label
  does not exist.** `SchemaV5.FocusSchedule` has `dayOfWeek / startTime / endTime /
  appSelectionData / redirectMethod / redirectAmount / isEnabled` and no label or name field
  (`SchemaV5.swift:184-192`), and the one live call site passes `scheduleLabel: nil`
  (`RedesignShieldFlow.swift:26`). So the session name today is *only* the four-way clock branch
  Morning / Afternoon / Evening / Night (`RedesignSessionLoopMapping.swift:114-122`), whose words
  are still **proposed copy P-2** (`:46-51`). PC-3's P-17 line and P-2 should therefore be ruled
  together, and the "schedule block's label" clause in PC-3 should be struck or filed as a schema
  change. **Cost: trivial** to correct the proposal.

- **F7 · low · `ShieldConfigurationProvider.swift:165-171`; `PatternsEngine.swift:232-263` · Q5,
  Q8 · NEW.** Two asymmetries in the record this surface writes. (a) `recordAttempt` is called on
  the two `Application` overrides (`:155-163`) but **not** on either `WebDomain` override
  (`:165-171`), so reaching for a shielded site through a browser is invisible to Clarity's trigger
  ranking. (b) Nothing ever decays, windows, or resets `tithe.shield.attemptCounts`
  (`AppGroup.swift:82`); the dictionary is lifetime-cumulative and pruned only by size
  (`:136-139`). The ranking is honest about the member's whole history and therefore *cannot* be
  honest about their current month — the first app to accumulate a lead keeps it. **Cost: low.**

- **F8 · low · `ShieldConfigurationProvider.swift:70, 80-89, 132-148` · maintainability · NEW.**
  The extension re-types every app-group key as a raw literal — including the load-bearing
  double-M typo `"tithe.session.titheMMethod"` at `:70`, whose only protection today is a comment
  in a different target (`AppGroup.swift:277-281`) — although `AppGroup.swift` is documented as
  compiled into this exact target (`AppGroup.swift:6`). Any PC-3 work multiplies these literals.
  **Cost: trivial.**

## Answer to the dispatch question: what PC-3 (FD-59) needs, key by key

| What PC-3 needs | Key | Exists today? | Where |
|---|---|---|---|
| minutes left to reclaim | `tithe.session.scheduledEnd` | **Yes** | declared `AppGroup.swift:178-180`, written every start `SessionService.swift:1705`, cleared `:1813`. The extension reads nothing from it today. `ceil((end − now)/60)` is the whole computation — **no new plumbing**. |
| the session name | *(none)* | **No** — and the underlying datum does not exist either | see F6. Two routes: **(a)** no key at all — the extension reproduces the clock branch of `RedesignSessionLoopMapping.swift:114-122`, with the four words moved into `ShieldCopy.swift` (already a dual-target file, `:19-28`); **(b)** one new key, e.g. `tithe.session.name`, written in `persistActiveSession` (`SessionService.swift:1704-1711`) and cleared in `clearActiveSession` (`:1812`). **(b) recommended** — it costs one line, keeps the name's authorship in the app, and survives a future schedule label without touching the extension. |
| permission to say "In session" at all | `tithe.session.isActive` | **Yes** | `AppGroup.swift:200-202`. **Required**, not optional: without it PC-3 makes the shield state a name and a countdown for a session that does not exist (F2). |
| (secondary, if the fitness line stays) | `tithe.fitness.currentProgress` | Yes, but frozen | `AppGroup.swift:238-240`; see F1. PC-3 adding a true minutes figure beside a false step figure makes the contrast worse, not better — F1 should be ruled before or with FD-59. |

Attempt count: correctly absent from all of the above, and this scorecard proposes no route to
showing it.

## Proposed changes (new findings only)

- **N-1 (F2) · eng, small plan.** Gate the shield's "In session" title on `tithe.session.isActive`,
  and add `AppGroup.Keys.titheMethod` to `clearActiveSession`'s removal list
  (`SessionService.swift:1812-1826`). A schedule-window render then needs a state of its own —
  which is a **copy decision (P-item)**, since no final string covers "shielded, but not by a
  session you started". Not money-path.
- **N-2 (F1) · FD + P.** Decide what the shield does about a figure it cannot refresh: refresh it
  app-side for the whole wellbeing session, drop it, or stamp it ("as of" — new string, founder).
  Should be ruled alongside FD-59 so the two subtitles are decided as one.
- **N-3 (F4) · eng, trivial.** Correct `ShieldActionExtension.swift:6-12` and `:61-62` to describe
  what the code does, dated, per the method's visible-correction rule.
- **N-4 (F5) · FD.** Rule explicitly whether the OS shield may ever carry a second action, and
  whether "Stay focused" states its effect. Today's silence is a frozen-scope artefact
  (`ShieldConfigurationProvider.swift:27-35`), not a ruling.
- **N-5 (F6) · plan amendment.** Strike "or the schedule block's label" from PC-3, or file the
  `FocusSchedule` label as a separate schema change. Rule P-2 and P-17 together.
- **N-6 (F7) · eng, low.** Call `recordAttempt` on the two `WebDomain` overrides, and give the
  attempt counts a window so Clarity's ranking describes the present. Affects a Clarity string's
  truthfulness, so worth confirming with the S-Clarity scanner before acting.
- **N-7 (F8) · eng, trivial.** Import `AppGroup.Keys` in the extension instead of re-typing the
  literals; do it before PC-3 adds more.

## Not verified

- **What `.close` actually does to the member.** `ShieldActionResponse.close` is documented by Apple
  as closing the shielded application, which contradicts the code comment at
  `ShieldActionExtension.swift:61-62`. I did not run it (read-only brief), so the member-visible
  terminal of "Stay focused" — app closes to the Home Screen, versus overlay dismisses in place — is
  **inferred, not verified**. It needs one device/simulator observation and should be settled before
  N-3 rewrites the comment.
- **Whether any acknowledgement is possible from a shield action extension** (haptic or otherwise).
  No `UIFeedbackGenerator` call exists in either extension target; whether one would fire in that
  process is unknown. Q7's score assumes only that nothing fires today.
- **Whether the shield actually renders during a schedule window on device.** F2's mechanism is
  fully traced in code (`DeviceActivityMonitorExtension.swift:39-53, 77-87` applies shields without
  setting `sessionIsActive`), but the render was not observed.
- **Whether `TitheLogo` resolves in the extension bundle at runtime**
  (`ShieldConfigurationProvider.swift:107` — `UIImage(named:)` returning nil is silent; the asset
  exists at `ShieldConfigExtension/Assets.xcassets/TitheLogo.imageset`).
- **No visual verification.** No build, no simulator screenshot, no 402×874 diff — the brief is
  read-only, and `ShieldConfiguration` has no reference PNG in `_claude_code/reference/` because it
  is an OS-rendered panel, not a Tithe screen.
- **Dynamic Type / VoiceOver behaviour** of `ShieldConfiguration.Label` is entirely the system's;
  nothing in this repo controls or tests it.
