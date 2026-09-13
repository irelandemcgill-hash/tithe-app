# Part 2 live walks, 2026-09-13 (plans 3, 4 and 5 on the simulator)

The developer directory was switched before this session (`xcode-select -p` →
`/Applications/Xcode.app/Contents/Developer`), so the walks deferred by plan 3 §3, plan 4 §3 and
plan 5 §3 ran today. Lane `redesign-2026-09` at `eea4537`, Debug build into
`tithe-redesign-p3`, simulator `tithe-p3-sim` (iPhone 16 Pro, iOS 26.5), fresh install before
every seeded launch, the iOS Simulator tool driving taps. Screenshots of the four defect states
are in session scratch `scratchpad/walks-2026-09-13/` (gitignored); the others were viewed
live and are described here. Every claim below is labelled per `ENGINEERING-METHOD.md`.

The real member path stops at the shipped Sign in with Apple gate after the celebration (not
driven; credentials are the member's). Every Home and session walk therefore ran through the
existing DEBUG seams (`TITHE_SESSION_PHASE`, `TITHE_OBLIGATION_STATE`, `-titheSeedHome*`),
which is what plans 4 and 5 captured through as well.

## 1. What walked clean (verified by walk)

| walk | route | result |
|---|---|---|
| Starting schedule, accept (plan 3 §3) | `-titheSeedOnboarding startingSchedule -titheSeedMethod future`, the shipped intake (Mornings, one short block, weekdays), BUILD IT, the reveal ("Mornings, MON–FRI, 8:00–8:30 AM" from the real builder), "Looks right" | Celebration read "You start reclaiming tomorrow at 8." The store holds five `ZFOCUSSCHEDULE` rows (days 2–6, 30 minutes, redirect "Your Future", $10) and the app group holds five `tithe.schedule.<id>.redirectMethod/redirectAmount` pairs, which is `ScheduleService.register`'s write (`Tithe/Services/ScheduleService.swift:72-105`). The SwiftData insert and the register call on a running app, plan 3's *not-yet-checked* item, are now verified. |
| Starting schedule, start from nothing | `-titheSeedSchedule reveal -titheSeedScheduleRows spec`, "Start from nothing" | Celebration with no hour line; zero `ZFOCUSSCHEDULE` rows, zero schedule keys. |
| Home idle → session loop → money gate (plans 4 and 5) | `TITHE_SESSION_PHASE=idle`, "Start reclaiming" → the shipped terms builder (L3) → "Start reclaiming" → `commitPaths` live (the member's Future/Fitness/Philanthropy lines) → Future → `commitReview` live ("45M. RECLAIM THEM.", 11:16 to 12:01, $10, Future) → slide → `sessionActive` live ("MORNING", "Redirecting to Future", 0:44) → "Unlock options" → `commitUnlock` live (0m, 3h / 39h) → "End now" → `exitPending` live (44m) → hold 900 ms → `exitConfirm` live ($10, "Into your savings, moved by you.") → "Move it and step away" → cover 5 live ("$10 to Future.", P-4) → Done | Every CTA reached the state the plan 5 table says it reaches. The ledger holds the owed Future record the gate wrote (`method Your Future, 10, owed`). What Home showed after Done is finding W1. |
| `obOutstanding` → "Complete transfer" (unlinked) | the same install, relaunched | Home showed `obOutstanding` ("$10 / to Future / Complete the transfer you set."); the CTA took the shipped unlinked route (`obligationPrimaryAction`, `HomeView.swift:1153-1158`) to the shipped Tithe History ("$10 unsettled", the row with its `fulfill` control). This is the seam the Obligation plan replaces. |
| `homeSoon` → "View terms" | `-titheSeedHomeUpcoming 20` | "You start reclaiming in 20 minutes. / 14 apps will be shielded until 1:40 PM." → the shipped Schedule (empty, the seed is not a stored schedule), ruling H7. |
| `obVerified` → Done | `TITHE_OBLIGATION_STATE=verified` | "$10 reached Future / Settled" → Done → `dismissRecede` → Home at rest (empty state on a fresh install). |

Not walked: `fulfill` (the witness check needs a signed-in member; a call with none proves
nothing), the Fitness exit and its terminals, "Keep reclaiming" / "Go back" returns, the natural
end (`sessionComplete`). These remain *verified by capture and pin* only (plan 5 §2, §5).

## 2. Findings

**W1. After the money gate, Home under the flag shows idle over an owed record (blocks; plan 5).**
*Verified by walk and by code.* Observed: cover 5's Done landed on `homeIdle` with "Start
reclaiming" while the app-group ledger already held the owed record; a relaunch showed
`obOutstanding`. Cause: `confirmTitheAndExit` fires the consequence trigger inside an
unawaited `Task` (`Tithe/Services/SessionService.swift:610-618`) and sets `phase = .earlyExit`
synchronously after it (`:643`); the record is appended only after `await onTriggerSavings`
inside the task (`Tithe/Services/ConsequenceService.swift:191-206`). Ruling L9 then runs in
`handlePhaseChange` (`Tithe/Screens/Home/HomeView.swift:1494-1505`): `returnToIdle()` and the
terminal `refresh()` both execute before the append. Cover 5's Done calls `acknowledge`
(`Tithe/Views/ConsequenceConfirmationView.swift:176-184`), which finds the phase already idle, so
no phase change and no refresh follow; Home keeps the stale `obligationRecords` until the next
foreground. The shipped path is masked: the receipt's own Done is a later `returnToIdle` that
refreshes after the append. **Plan 5's plan text says the trigger is "awaited before
`.earlyExit`" (`.planning/plans/2026-09-12-redesign-session-loop.md:93, :181, :234`); that
claim was wrong and is corrected there today.** The FD-37 alternatives in the packet are
unchanged in substance, but the receipt option masks this race and the auto-return exposes it.
Fix (plan 5 fix wave, must-fix 17): refresh Home when `consequencePhase` becomes `.confirmed`
(the append precedes that assignment, `ConsequenceService.swift:204-206`) or move the L9
auto-return to that moment; pin it with a test that ends a money session under the flag and
asserts the surface resolves to outstanding.

**W2. In-shell nodes lose their bottom control under the shipped tab bar on the live route
(blocks; plan 4).** *Verified by walk.* `obPending` on the live route draws no visible Done: the
pill sits under the shipped bar (its skye fill shows through the bar's blur), and the bar
renders LIGHT over the dark node. Plan 4's own `obPending-live.png` (`$DROP/build/shots/`,
2026-09-12 13:05) already shows both and was filed without being examined. `obDayTen`'s alert
card is cut at the bar as well (its "Keep it open, or settle it another way" row is hidden). The
Done pill is the pending state's only route to the ledger (ruling H7). Cause: *not-yet-checked*
(the fixture route hides the shipped bar, `HomeView.swift:186`; the live route keeps it, ruling
H2, and the nodes lay out for the full 874pt frame). Must-fix 18; the Obligation plan's
`obLapsed`, which is also an in-shell node with a bottom-anchored CTA block, depends on the fix
and carries it as its Task 0.

**W3. The record sliver draws its label over an empty figure (degrades; plan 4).** *Verified by
walk and by code.* On `obOutstanding`, `obVerified` and `homeSoon` with no reclaimed history the
card reads only "reclaimed this month" / "RECLAIMED THIS MONTH" with a blank figure.
`RedesignHomeScreen.showsRecord` is state-based (`Tithe/Screens/Redesign/HomeScreen.swift:
230-232`) and `reclaimedRecordCard` draws `content.reclaimedThisMonthLabel` unguarded
(`:702-710`); `HomeIdleScreen` (`:166-175`) and `HomeSoonScreen` take `reclaimedValueLabel`
unguarded. Plan 4's H4 says an empty string is an absent module; the screens do not honour it.
CLAUDE.md Do NOT #8. Must-fix 19.

**W4. The Day-7 card's window line is the node's literal (degrades; plan 4).** *Verified by
walk.* An eight-day debt (`-titheSeedHomeDebtDays 8`) reads "carried 10 days"
(`HomeScreen.swift:661`, `Copy.carriedTenDays`); the shipped card says the real count
(`CopyBank.Home.carriedDaysLabel`, `HomeView.swift:569-576`). Under FD-22 the alert starts at
day 7, so the literal is wrong on most days it shows. Closed by the Obligation plan (Task 2
computes the days for `obDebtSettle` and passes the same label to the card); must-fix 20.

**W5. The Day-7 card tap is a dead control on both routes.** *Verified by walk and by code.* The
tap sets `isPresentingDebtSettle` (`HomeView.swift:261, :978`) and nothing presents it
(`:140-142`, "No destination is attached yet"). The Obligation plan's `obDebtSettle` is that
destination.

**W6. `commitReview` reads "SHIELDED 0 apps" with no selection (polish; plan 5).** *Observed on
the seeded launch.* Home's mapping omits the apps line for zero (`RedesignHomeMapping.swift:
122-126`); the review cell prints the zero. Whether a member can reach review with no selection
through the shipped picker is *not-yet-checked*. Recorded beside P-1.

**W7. Red hairlines on the shipped terms builder under the flag.** *Observed.* Two thin red
rules separate the stake, time and shielded sections of `SessionSetupView` on the flagged
build. Cause *not-yet-checked*; it is the shipped view (FD-34) and may be a debug tint. Recorded
for the FD-34 ruling.

## 3. What this changes

- Plan 5's packet gains a dated item (10) and its report §3 is replaced by a pointer here.
- `must-fix-before-c7.md` gains items 17 to 20.
- The Obligation plan (`.planning/plans/2026-09-13-redesign-obligation.md`) carries W2 as Task 0
  and closes W4 and W5.
- STATUS and `.continue-here.md` stamped.

## 4. Outcome, later the same day

Fix plan `plans/2026-09-13-redesign-fixes-17-19.md` landed (`3824374` must-fix 17, `d6118cb` must-fix
19, `d4cf56f` gate, `65167b4` final-review fixes): suite 2185, floor 2185, ship check PASS. W1 was
re-walked on the fixed build (`walks-2026-09-13/obOutstanding-after-done-fixed17.png`: Home shows
`obOutstanding` the moment cover 5's Done is tapped). W3's fix was captured live
(`walks-2026-09-13/obVerified-live-fixed.png`, no empty card) and raised one design question,
**FD-43**: with no record the Commit Flow sheet is a full-height panel with only its handle
(`walks-2026-09-13/homeSoon-live-norecord.png`). W2's evidence is filed as
`walks-2026-09-13/obPending-live-w2.png`; the fix is plan 6 Task 0. The final review also recorded
the wellbeing path's analogous refresh race as must-fix 21.
