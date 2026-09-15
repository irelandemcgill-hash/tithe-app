# S3 · The session loop — loved-products scorecard (pass 1, 2026-09-15)

Scored from the code at `redesign-2026-09` `8c50865`. The redesign under `REDESIGN_ENABLED` is
the surface scored; the shipped route is named where a member meets it before C7. Every claim is
labelled **verified** (cited `file:line`) or **inferred**. Nothing here is applied.

## Surface as read

Ten screens across three routes. **Setup** is the shipped terms builder hosted by the redesign
(`RedesignSetupFlow.swift:39` mounts `SessionSetupView`, FD-34 / plan 5 L3) — path pill, a stake
slider, "Time to reclaim" (Date `Today`, Starts `Now`, Ends, Length), a live calendar suggestion,
"Shielded", "Recurring", the consequence line "End early and $X redirects to your {path}."
(`CopyBank.swift:1994-1996`), CTA "Start reclaiming". Then **commitPaths** (Future → Fitness →
Philanthropy, `CommitFlowSessionScreens.swift:87`) and **commitReview** ("Two hours. Reclaim
them." / four terms cells / "Nothing moves unless you end early." / slide-to-commit, `:284-286`).
**Active** is `ShieldScreen` (session name, "Redirecting to {path}", a 296pt dial over
"1:12 / left to reclaim", "Stay focused" + "Unlock options", `:330-431`), re-rendered by the
minute from the persisted clock (`RedesignShieldFlow.swift:23-33`). The **exit chain** is
`commitUnlock` → `exitPending` → `exitConfirm`, and the amount appears only on the third
(`SessionExitScreens.swift:13-21`, pinned in `SessionLoopPinTests`). Terminals: `sessionComplete`
("2h 30m reclaimed." / "Finished on its own. Nothing is due."), `fitnessExit`'s two-card deck,
`conseqActive`/`conseqExpired`/`conseqCompleted`, and `conseqConfirm` behind cover 5. `shieldConfirm`
and `shieldEnded` exist but are reachable only from `DebugScreenRouter.swift:612-614` — **verified**,
no live route.

## Scorecard

| Q | Score | Evidence (file:line) | One-line reason |
|---|---|---|---|
| Q1 The cue | **Behind** | `SessionSetupPeripherals.swift:47-52`; `SessionSetupView.swift:520-521`; `SessionSetupPeripherals.swift:159-171` | Date is the literal "Today", Starts the literal "Now", Repeats permanently "Does not repeat"; the one calendar affordance takes the block's length and not its time (F3) |
| Q2 Nothing contingent | **At** | `SessionExitScreens.swift:131-181`; `SessionService.swift:762-765`; `SessionPhase.swift:98-107` | The priced exit is always open from `.active` and costs the member's own stated price — except during the fitness earn-back lock, where the control is still drawn and does nothing (F4) |
| Q3 The lapse is not a wound | **Ahead** | `ConsequenceScreens.swift:123-133`; `SessionExitScreens.swift:319-342`; `RedesignSessionLoopMapping.swift:196-209` | "N was not delivered. It stays on the record." — a past-tense fact, under the eyebrow "Carried", carried in native units, no zero and no repair to buy |
| Q4 Value before the ask | **Behind** | `TitheApp.swift:512`; `SessionSetupView.swift:629-639` | Gate 3's hard paywall keys on `phase == .idle`, so it stands in front of the setup door for every unentitled member; Screen Time is re-asked at "Start reclaiming". Covered by **PC-4 / FD-60** |
| Q5 Friction tells the truth | **At** | `CopyBank.swift:1994-2005`; `CommitFlowSessionScreens.swift:285`, `:374-388`; `RedesignSessionLoopMapping.swift:147-152` | The cost is disclosed at setup and again at review, and the shield shows the live clock — but the first exit gate persuades with `× 4` and `× 52` projections rather than the member's own record (F5) |
| Q6 Timing handed to the member | **Behind** | `SessionSetupView.swift:520-521`; `SessionSetupPeripherals.swift:159-171`, `:47-52` | Every session in this loop starts now and repeats never; nothing in the loop can be anticipated. (The Schedule tab is another surface's score.) |
| Q7 Quiet acknowledgement | **Behind** | `SessionLoopControls.swift:243`, `:365`; `TithePillButton.swift:10`; `SetupFlowView.swift:116-124`; `RedesignExitChain.swift:30`, `:45`; vs `SessionCompleteView.swift:375-392` | The commit slide, every "Keep going"/"Keep reclaiming"/"Continue"/"Done" and every terminal arrival are silent; the only haptics in the loop mark the exit (F2) |
| Q8 An artefact | **Behind** | `CommitFlowSessionScreens.swift:487-500`; `SessionExitScreens.swift:234-239` | Nothing in the loop accrues into a record: the unlock tiles are a hypothesis, `sessionComplete` states a figure and is dismissed. Covered by **PC-11 / FD-65** |
| Q9 A published refusal | **Ahead** | `CommitFlowSessionScreens.swift:285`; `SessionExitScreens.swift:237`; `CopyBank.swift:1755` over `SessionService.swift:845-856` | "Nothing moves unless you end early." sits at the commit gesture, and the shield-restore refusal is enacted in code, not only written: a session Tithe failed to protect dispatches no consequence |
| Q10 The end is the memory | **At** | `SessionExitScreens.swift:200-239`; `RedesignExitChain.swift:99-104`; `ConsequenceConfirmationView.swift:17-19`, `:81-92` | The natural end and the carried terminals are calm and lead with the reclaimed figure — but the hardest early end (a Philanthropy exit whose donation did not complete) falls to the pre-redesign card and is taken away after 3.5s (F1) |

## Findings

- **F1 · high · `RedesignExitChain.swift:99-104`, `ConsequenceConfirmationView.swift:17-19, 81-92` ·
  Q10 (and Q3).** `consequenceNodeApplies` draws the redesign `conseqConfirm` for exactly
  `(.future, .owed)` and `(.cause, .completed)`. A Philanthropy early exit that ends `.owed` —
  no charity selected (`ConsequenceService.swift:289`), the donation failing (`:322`), the
  deep-link timing out (`:389`), or the member backing out of Every.org (`:562`), four reachable
  paths, **verified** — falls to the shipped `ConsequenceConfirmationView`. *What the member
  experiences:* the last screen of their session is a 64pt SF `clock.fill`
  (`ConsequenceConfirmationView.swift:31-34`), lowercase "not completed." / "the donation did not
  complete. it's in your ledger." (`:126`, `:155`), a sound (`:71`), and a **3.5-second
  auto-dismiss** (`:17-19`, `:89-92`) that returns the engine to idle before they have finished
  reading. The peak-end of the hardest exit is the one screen the member is not allowed to sit
  with. *If fixed:* the remembered session ends calm on every path, not four-fifths of them.
  *Cost:* low for the auto-dismiss alone (drop the timer on the flagged route, keep "Continue");
  medium for a redesign draw. **New.** FD-38 ruled that uncovered variants keep the shipped view;
  it did not rule that the shipped view may take itself away.

- **F2 · high · `SessionLoopControls.swift:243`, `:365`; `TithePillButton.swift:10`;
  `SetupFlowView.swift:116-124`; `RedesignExitChain.swift:30`, `:45`, `:84-89` · Q7.** **Verified:**
  `TitheHoldButton` is the only session-loop control that plays anything (`TitheHoldButton.swift:209`,
  `:241`). `TithePillButton`, `TitheSlideToCommit` and `TitheKnobConfirm` carry no haptic, and
  `SessionService` fires none at all. So under the flag the slide that starts the session is silent,
  and so are "Keep reclaiming", "Keep going", "Go back", "Continue" and every "Done" — while the
  two acts that *leave* are marked (`TitheHaptics.gateCross()` `RedesignExitChain.swift:32`,
  `moneyConfirm()` `:58`). The redesign terminals also drop the shipped route's founder-ruled
  Ceremony Parity cue — "the single uniform acknowledgment haptic+tone every terminal gets"
  (`SessionCompleteView.swift:324-392`) — which no redesign terminal reproduces. *What the member
  experiences:* the product feels the moment they quit and feels nothing when they commit, hold, or
  finish. *If fixed:* Fogg's mechanism is restored on the acts the brand actually wants to
  acknowledge, and a founder ruling stops being lost at C7. *Cost:* trivial. **New** — PC-9 covers
  the habits mark only.

- **F3 · medium · `SessionSetupPeripherals.swift:47-52` · Q1, Q5.** "Use this time" computes
  `start = max(Date(), event.startDate)` and writes **only** `durationMinutes`; the session still
  begins immediately (`SessionSetupView.swift:650`). **Verified.** *What the member experiences:*
  the card says "Deep Work is on your calendar, 9:00 AM to 11:30 AM."; accepting it at 08:00 starts
  a 150-minute session now, ending at 10:30. The card then hides itself (`:56`) before the live Ends
  row (`SessionSetupView.swift:502-507`) can contradict it. *If fixed:* the loop's only
  implementation-intention affordance — the single largest evidenced lever in the rubric — honours
  the intention it quotes. *Cost:* low if the fix is a schedule hand-off; the CTA copy is final and
  needs no change. **New.**

- **F4 · medium · `SessionService.swift:762-765` + `ActiveSessionView.swift:242-252` · Q2, Q5.**
  `requestUnlockOptions()` guards on `phase.isRunningFocusSession`, which is `false` for
  `.fitnessConsequenceActive` (`SessionPhase.swift:98-107`, **verified**), and returns silently.
  That phase is reachable under the flag: `RedesignExitChain.showsFitnessNode` returns false on a
  repeat fitness break (`RedesignExitChain.swift:69-79`), the cover keeps
  `FitnessExitDecisionView`, whose earn-back choice calls `chooseFitnessEarnBack()`
  (`FitnessExitDecisionView.swift:540`), and `RedesignShieldFlow.keepsShippedView` then draws
  `ActiveSessionView` (`RedesignShieldFlow.swift:39-45`). *What the member experiences:* a shielded
  screen whose "Unlock options" button — hinted "Review your options for ending the session early"
  (`ActiveSessionView.swift:252`) — does nothing at all, with no explanation. *If fixed:* the
  escape is either open or honestly named as closed; a drawn control never lies. *Cost:* low
  (eng: hide or state it). **New.**

- **F5 · medium · `RedesignSessionLoopMapping.swift:147-152`, drawn at
  `CommitFlowSessionScreens.swift:487-500, 558-560` · Q5, Q8.** The exit chain's first gate leads
  with "Reclaimed so far" (true — read from the persisted `startedAt`,
  `RedesignExitChain.swift:119-122`) and then persuades with two tiles computed as
  `duration × 4` and `duration × 52`, plus a line built from the same year figure. **Verified.**
  *What the member experiences:* at the moment of maximum pressure, the two largest numbers on the
  screen describe a hypothetical member, not them. The copy is honest about being conditional
  ("This is what keeping it up looks like."), so this is not a false claim — it is a missed one:
  the app already holds the member's real reclaimed tally, and the category's durable lever (one
  sec's counter) is the *actual* count. *If fixed:* the friction moment states a fact about this
  member and doubles as the artefact Q8 is missing. *Cost:* medium — the tile labels "A month of
  this" / "A year of this" are final copy, so a change is a founder draw, not an eng call. **New.**

- **F6 · medium · `TitheDesignSystem.swift:2122-2152`, applied at `SessionSetupView.swift:236`,
  `ActiveSessionView.swift:121`, `SessionCompleteView.swift:74`, `CommitReviewView.swift:52`,
  `CommitUnlockView.swift:71`, `CommitPathsView.swift:69`, `EarlyExitDecisionView.swift:49`,
  `ExitConfirmView.swift:43` · answers walk finding W7.** **Verified cause, previously
  not-yet-checked:** the two red hairlines on the flagged terms builder are `ThirdsOverlay`, a
  rule-of-thirds design grid stroked `Color.red.opacity(0.7)` (`:2134`) and applied unconditionally
  by `.showThirds()`. It is `#if DEBUG`-fenced, and the flag ships in the same configuration —
  `SWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG REDESIGN_ENABLED"` (`Tithe.xcodeproj/project.pbxproj:3136`)
  — so **every** `REDESIGN_ENABLED` build draws them, and never a Release build. *What the member
  experiences:* nothing in the App Store; but every founder walk, every screenshot gate and every
  visual-verification capture of these eight screens carries the app's one banned colour across the
  frame (two full-width 1pt rules ≈ 0.23% of a 402×874 capture — under the < 1.0% diff threshold,
  so it passes the gate while polluting the picture the founder judges). *If fixed:* the flagged
  build stops shipping a debug grid into the design review. *Cost:* trivial (gate `showThirds()`
  behind its own flag, or remove the eight call sites now that the screens are built). **New** —
  W7 recorded the symptom; this is its cause.

- **F7 · low · `SessionSetupPeripherals.swift:159-171` + `CopyBank.swift:1979-1985` · Q1, and
  house law "Do NOT #8".** The "Recurring" section is an inert display row that always reads
  "Repeats / Does not repeat" — **verified**, no `Button`, no state. The CopyBank comment concedes
  it: "No recurring-session feature exists yet this slice". *What the member experiences:* a
  standing module whose only content is a permanent "no", in the exact place the cue would live.
  House law says an empty module disappears and the screen gets shorter. *If fixed:* one fewer
  dead row, and the slot is free for F3's schedule hand-off. *Cost:* trivial. **New.**

### Answered, no change proposed

**"Your Tithe is due" (`SessionExitScreens.swift:178`) against the "owed" ban.** Not a breach.
The banned list names "owed"; `due` is the prototype's own member-facing label
(`Tithe Prototype.dc.html:1374`, where `owed` appears only as a variable name — the copy audit's
own document inventory records this, `document-inventory.md:680`), the string is registered
`final / pass` (`copy-register.md:817`), and "due" is the loop's established word in both
directions: `SessionCompleteScreen.Copy.sub` is "Finished on its own. Nothing is due."
(`SessionExitScreens.swift:237`). The residual — an amount at hero weight under a "due" label
reading as an invoice — is exactly **PC-14**, and is not re-proposed here.

## Proposed changes (new findings only)

| # | Change | From | Decision it needs |
|---|---|---|---|
| S3-1 | Drop the 3.5s auto-dismiss on the consequence card when it is the session's terminal under the flag; keep "Continue" as the only exit. Then rule whether `(.cause, .owed)` earns a redesign draw. | F1 | **eng** for the timer; **FD** (amend FD-38) for the draw |
| S3-2 | A haptic on every session-loop control that is not already carrying one, and the shipped Ceremony Parity cue (`.acknowledgment`) reproduced on every redesign terminal. | F2 | **eng** (it restores an existing founder ruling; no copy) |
| S3-3 | "Use this time" hands the block to the schedule (or states plainly that it takes the length only). | F3 | **plan** (setup/schedule seam); copy is final, so any new line is a **P** |
| S3-4 | "Unlock options" during `.fitnessConsequenceActive`: hidden, or drawn disabled with a true reason. | F4 | **eng** for hiding; **P** if it gets a line |
| S3-5 | `commitUnlock`'s two tiles read the member's own reclaimed record instead of `× 4` / `× 52`. | F5 | **FD** (the tile labels are final copy) |
| S3-6 | `showThirds()` moved behind its own build flag, or the eight call sites removed. | F6 | **eng** |
| S3-7 | The "Recurring" section disappears until a recurring session exists. | F7 | **eng** (no copy change — the strings simply stop rendering) |

## Not verified

- **Not run.** Read-only per the brief: no build, no simulator, no diff capture. F6's 0.23% pixel
  arithmetic is computed from the overlay's geometry (two 1pt full-width rules in a 402×874 frame),
  not measured against a capture.
- **F1's four `.owed` paths are verified in `ConsequenceService`, but their real-world frequency is
  not.** Whether a live Every.org flow commonly times out is *not-yet-checked*.
- **The OS shield** (`ShieldConfigExtension`) is S4's surface and was not read; the in-app
  `ShieldScreen` scored here is not what a member sees when they open a blocked app.
- **`shieldConfirm` / `shieldEnded`** carry the prototype's priced-escape knob ("Take my Tithe")
  and its terminal, and are reachable only from `DebugScreenRouter.swift:612-614`. Whether they are
  *meant* to be wired (to the shield action extension) or are deliberately fixture-only is not
  settled by the code and was not ruled here.
- **Q5, the countdown.** CLAUDE.md's animation rule says the countdown "ticks per second from
  persisted `startedAt`". The code persists and restores `startedAt` correctly
  (`SessionService.swift:1706`, `:715-716`) but re-renders **by the minute** on both routes
  (`RedesignShieldFlow.swift:23`, `ActiveSessionView.swift:213`) and drops seconds from the label
  by design (`RedesignSessionLoopMapping.swift:128-132`). This reads as a deliberate, documented
  choice rather than a defect — a per-second clock on a shield is the anxiogenic option — but the
  doc and the code disagree and one of them should be corrected. Raised, not scored.
- **The `.cause` exit leaves the app.** After `confirmTitheAndExit` on a Philanthropy path the
  member is handed to Every.org in a browser. Whether the "end" a member remembers is therefore a
  web page rather than any Tithe screen was not traced (it crosses into S5).
