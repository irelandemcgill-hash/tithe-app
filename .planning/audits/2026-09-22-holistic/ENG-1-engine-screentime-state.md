# ENG-1 — Session engine, Screen Time, HealthKit, state machines

> **Controller's check, 2026-09-22.** Agent report, saved unchanged. Re-opened in code: ENG1-01's mechanism CONFIRMED (`SessionService.beginSetup()` sets `phase = .setup` with no guard, `:240-242`, and `canStartSession` then admits `.setup`, `:249-253`; the lock phase `.fitnessConsequenceActive` is refused only if it is still the phase when `startSession` runs); that Home actually OFFERS "Start reclaiming" during the lock is plausible from `isRunningFocusSession` being false for that phase (`SessionPhase.swift:98-104`) but not walked. ENG1-02 CONFIRMED at the guard level: `CalendarService.triggerIfAllowed` (`:459-`) guards start time, duration and apps only, and `canStartSession` admits `.earlyExit` (`:251`); no `leftEarly` / consumed check found; not run. ENG1-05: no `reapplyShields` call exists in `FocusAuthorizationService.swift` or on re-authorization in `TitheApp.swift` (grep), CONFIRMED; whether iOS clears the store on revocation is device-only. ENG1-06 stays Needs Verification. All fixes here are in gated files (`SessionService`, `CalendarService` is not gated but the rail is money-adjacent): proposals only.


Slice of the 2026-09-22 holistic engineering review (`PROMPT-ENG.md`): codebase map, REVIEW 1
(correctness), REVIEW 4 (domain model and state machines), REVIEW 6 (Screen Time / Family Controls /
DeviceActivity / ManagedSettings and the three extensions), REVIEW 7 (HealthKit), section E, and the
UX↔engineering consistency rows for session, schedule, shield and Fitness states.

As of: `redesign-2026-09` at `3eb8323e`. Read-only; nothing built, run, or tested. Every claim below
is *verified-in-code* with a `file:line` unless labelled *Needs Verification* (platform behaviour the
code assumes but that cannot be settled by reading) or *asserted-by-others* (a register row).

Money-path files (`SessionService`, `SessionPhase`, `ShieldEnforcementService`, `ConsequenceService`,
`ConsequenceStore`, `ObligationPolicy`, `LaunchConfigService`, `Schema*`, and the rest of the gated
list) were read freely; **every recommended change to one of them is a proposal for the founder,
not an instruction**, and is marked `[GATED]`.

Already recorded, cited rather than re-found: FD-119 (blocks become sessions), FD-120(i) (engine
backlog: relaunch during the earn-back lock resumes `.active`; a session ending inside a block
unshields the rest; extension applies before it writes the owner), FD-130(a) (sign-out purges
nothing), FD-139(b) (first-break classification), FD-140(a) (Fitness settle screen does not survive
a kill; patch at `1f68430` is NOT on this branch), the 2026-09-21 accessibility and performance
audits under `.planning/audits/2026-09-21-launch-bar/`.

---

## A. Executive assessment (this slice)

1. **The session engine is a real state machine and most transitions are guarded; three writers of
   `phase` are not, and one of them is reachable from the shipped UI during the Fitness earn-back
   lock.** `SessionService.beginSetup()` (`SessionService.swift:240-242`) and `returnToIdle()`
   (`:1540-1554`) assign `phase` with no precondition. Home resolves the earn-back lock as *idle*
   (`HomeView.makeInputs` reads `isRunningFocusSession`, `HomeView.swift:464`; the lock is
   `.fitnessConsequenceActive`, which that property answers `false` for, `SessionPhase.swift:98-107`),
   and the lock's own cover can be hidden (`ActiveSessionView.swift:270-281`). "Start reclaiming" then
   calls `beginSetup()`, the lock's phase is destroyed, the still-running polling loop later clears
   whatever shields are up, and a fresh consequenced session can be started on top of it. **P1
   (ENG1-01).**

2. **Two auto-start rails disagree about the one rule FD-119 made law.** Schedule adoption refuses to
   re-shield a member who paid to leave inside the block (`ScheduleAdoption.leftEarly`,
   `ScheduleAdoption.swift:31-34`). The calendar rail has no such check: `CalendarService.ingest` →
   `startCandidate` → `triggerIfAllowed` (`CalendarService.swift:401-494`) starts a session for any
   event whose window contains now, and `canStartSession` admits `.earlyExit`, `.completed` and
   `.idle` (`SessionService.swift:251-253`). A member who pays to leave a calendar-started session is
   re-shielded on the next foreground or 15-minute background pass for the rest of the meeting, unless
   an `.owed` obligation happens to gate it. **P1 (ENG1-02).**

3. **The Fitness earn-back lock exists only in process memory.** Its phase, its polling loop
   (`FitnessConsequenceService.startGoalPolling`, `FitnessConsequenceService.swift:110-143`) and its
   terminal handlers are in-memory; the App Group still holds the ORIGINAL session's `scheduledEnd`
   (deliberately, `SessionService.swift:1383-1386`) with `sessionIsActive == false`. Every cross-process
   reader — the monitor extension's schedule and calendar arbitration
   (`DeviceActivityMonitorExtension.swift:50,68-74`), the OS shield's copy (`ShieldCopy.swift:157`),
   and `reconcile()` after a kill (FD-120(i)) — therefore reads the lock as "no session". The
   in-process consequences are catalogued in ENG1-01/03/04; the cross-process ones are P2 today
   because they need a schedule or calendar event to overlap the lock.

4. **Family Controls re-grant does not restore shields.** `FocusAuthorizationService.requestAuthorization()`
   (`FocusAuthorizationService.swift:297-325`) flips `isAuthorized` and clears the revoked flag; no
   call site (`grep reapplyShields()` — five, all in the exit chain) re-applies the store after a
   re-grant while `phase.shieldsUp`. If iOS clears an app's ManagedSettings on revocation (expected,
   *Needs Verification*), the session that survives a revoke→re-grant runs with its clock and stake
   and no apps blocked, and the app reports "In session". **P1 conditional (ENG1-05).**

5. **The HealthKit read-access probe rests on an error semantic Apple does not promise.**
   `probeReadAccess()` (`HealthKitService.swift:334-365`) treats "query returned no error" as
   "reads verified" (`healthReadsAreVerified`, `:196-198`). Apple's documented behaviour for a
   read-denied type is that queries *look like there is no data*, and `HKStatisticsQuery` is
   documented to return `errorNoData` when nothing matches. Both directions are wrong for the member
   if the assumption fails: a denier is "verified" (P0-4 reopened) or a member with zero steps since
   midnight is "denied" and told Tithe cannot read Health. **P1 / Needs Verification (ENG1-06).**

6. **The OS shield never shows Fitness progress during the one window it matters.** The A-7 fix
   gated the progress line on `sessionIsActive` (`ShieldCopy.swift:157`), which is `false` by design
   for the earn-back lock. The figures `FitnessConsequenceService` writes every 30 s
   (`:184,190`) are read by the extension and discarded; the lock's shield reads "In session /
   Shielded until it is back on." over a session the member broke. **P2 (ENG1-07).**

7. **Natural completion is notified only in-process.** `fireSessionComplete()` is called from
   `completeNaturally` and `autoComplete` (`SessionService.swift:1620,1744`); nothing is scheduled for
   `scheduledEnd` at start. A member whose session ends while Tithe is suspended or killed gets the
   "Session complete" banner at the next launch, however late. **P2 (ENG1-08).**

8. **What is good, and should be protected:** one start chokepoint with a priority lock and an
   obligation gate; deferred-commit records on both exit paths; `ShieldOrphanPolicy.mayLift` as the
   single teardown rule; every classification property on `SessionPhase` exhaustive; the App-Group
   pair as the single source for the Fitness decision; an unusually honest comment culture. The
   findings above are seams between good components, not rot inside them.

---

## B. Architecture map (as it exists)

**Entry point.** `TitheApp` (`Tithe/TitheApp.swift`), `@main`. `init()` (`:79-415`) configures
Firebase, opens SwiftData through `ModelContainerLoader` (`:107`), constructs every service by hand
and cross-wires them (closures into `ScheduleService` `:234-265`, `CalendarService.configure`
`:213`, `sessionSvc.healthKitService` `:343`, `WatchSessionBridge.onStartRequest` `:309-331`),
registers the `BGAppRefreshTask` handler (`:358-414`). There is no dependency container; `init()`
is the container.

**Boot chain / root.** `gatedRootContent` (`:586-1014`): Gate 0 store `.ephemeral` →
`StoreUnavailableView`; Gate 1 onboarding incomplete → `RedesignOnboardingContainerView` (flag) /
`OnboardingContainerView`; Gate 2 no auth user → `SignInView`; Gate 3 resolved entitlements and not
subscribed and `phase == .idle` → `PaywallView`; Gate 4 → `TitheTabShell` (five tabs). Splash overlay
with a 3.4 s auth watchdog (`:1357-1380`). `REDESIGN_ENABLED` is a compile-time flag defined in both
Debug and Release (TITHE.md correction 2026-09-19); every `#if REDESIGN_ENABLED` swaps CONTENT inside
the same covers and gates.

**App-level covers (order matters, five slots, the fifth hosted on a background node):**
re-authorization (`:824-860`, presents on `isMembershipRevoked || !isAuthorized`); the unified exit
chain on `phase.isExitChainGate` (`:886-896`); the Fitness exit decision on
`phase == .fitnessExitDecision` (`:898-921`); the donation SafariView on `donationState == .donating`
(`:942-964`); the consequence confirmation on `consequencePhase == .confirmed` (`:966-1007`).
Home adds its own four: setup, active (`phase.isActive && !sessionCoverHidden`,
`HomeView.swift:1826-1833`), terminal, upsell (`:999-1002`).

**Domain services (all `ObservableObject`, mostly `@MainActor`):**

| Service | Owns | Persists to |
|---|---|---|
| `SessionService` (`Services/SessionService.swift`, 1985 lines) | `phase: SessionPhase`, 1 s timer, deferred exit records, Fitness decision refresh | App Group session keys (`AppGroup.swift:176-219`), `SessionStore` history blob |
| `ShieldEnforcementService` (`:135`) | `ManagedSettingsStore(named: .titheSession)` writes, one DeviceActivity name `tithe.focus.session` | owner key removal only |
| `ScheduleService` (`:331`) | weekly `DeviceActivitySchedule` per `FocusSchedule`, per-schedule App Group keys, adoption (`ingest`) | `tithe.schedule.{uuid}.*` |
| `CalendarService` (`:561`) | EventKit scan, registered event-time starts (`tithe.calendar.session.*`), BG rescan chain | `calendarPendingEvent` |
| `ForeignShieldService` (`:142`) | the orphan sweep | `shieldLastForeignClear` breadcrumb |
| `FitnessConsequenceService` (`:393`) | the earn-back polling loop, `fitnessState` | fitness progress pair, `ConsequenceRecord` on terminal, carry-forward debt on expiry |
| `HealthKitService` (`:725`) | authorization probe, today totals, range totals | `healthReadsVerified` |
| `FocusAuthorizationService` (`:334`) | `isAuthorized`, strikes, revoked flag | `strikeCount`, `membershipRevoked` |
| `NotificationService` (`:649`) | all `UNUserNotificationCenter` requests | `upsellNotificationsScheduled` |
| `ConsequenceService`, `SettlementService`, `DonationService`, `SubscriptionService`, `BankConnectionService`, `AuthService`, `CommunityService` | money / entitlement / identity | (other slices) |

**Cross-process state.** The App Group suite `group.com.takeyourtithe.tithe` (`AppGroup.swift:12`)
is the only channel between the app and the three extensions. The keys that carry enforcement truth:
`tithe.session.isActive`, `tithe.session.blockedAppsData`, `tithe.shield.ownerActivity`,
`tithe.session.scheduledEnd/startedAt/activeTargetSeconds/activeSource`, the fitness pair, and the
per-schedule interval keys. `AppGroup.swift` is compiled into the app, the monitor extension and the
shield-config extension (`project.pbxproj:2462,2783,2794`); `ShieldActionExtension` hand-mirrors the
suite name (`ShieldActionExtension.swift:38`).

**Extensions.**
- `DeviceActivityMonitorExtension` (`:120`): `intervalDidStart` applies the per-schedule or
  last-session selection and writes the owner key; schedule starts defer to `sessionIsActive`
  (`:50`), calendar starts defer via `ShieldIntervalArbitration.calendarStartDefers` (`:68-74`).
  `intervalDidEnd` clears only when it owns the shield (`intervalEndClears`,
  `ManagedSettingsStore+Tithe.swift:52-55`; a MISSING owner clears).
- `ShieldConfigExtension` (`:245`): composes title/subtitle from `ShieldCopy` over `sessionIsActive`,
  the owner, the method key and the fitness pair; records attempt counts per token (`:199-224`).
- `ShieldActionExtension` (`:95`): every action is `.close`. No early exit begins on the shield.

**Persistence.** SwiftData `SchemaV4` (`FocusSession` mirror, `FocusSchedule`, audits, habits) via
`ModelContainerLoader`; the App Group `SessionStore` blob is the CANONICAL session history and the
SwiftData row a mirror written on terminal phases only (`TitheApp.swift:1302-1329`). Migrations run
in `.onAppear` (`:1122-1128`). (REVIEW 5 is another slice.)

**Networking / backend.** Firebase Auth, Firestore, Cloud Functions callables, Plaid via the backend,
Every.org via deep link; `LaunchConfigService` kill switches. (REVIEWS 8–11 are other slices.)

**Testing.** 175 files under `TitheTests/`; the engine is well pinned (`SessionServiceTests` 60 cases,
`CoreLoopPhaseTests` 28, `ShieldWayOutTests` 31, `ScheduleAdoptionTests`, `CalendarServiceTests`,
`FitnessConsequenceTests`, `ShieldCopyTests`). Extension targets have no test host; their pure
predicates are compiled into the app and pinned from there (`ShieldIntervalArbitration`, `ShieldCopy`).

**Unclear responsibilities (flagged, not fixed):**
- `FitnessDebtManager` — the App Group debt store — lives inside a VIEW file
  (`Views/FitnessExitDecisionView.swift:601-746`) and is read by the engine, Home and the exit chain.
- The session's TERMS (method, amount) are not a value the session carries. `confirmEarlyExit` reads
  `selectedMethod` live (`SessionService.swift:495-496`); `confirmTitheAndExit` reads
  `loadTitheAmount()` live (`:610`). The method switcher is gated on the `sessionIsActive` flag
  (`Screen6_Redirect.swift:262-264,286`), which is `false` through the Fitness decision and lock.
- Two clocks for one session: the engine's `Timer` (`:1558-1565`) and `TimelineView`s in the redesign
  screens reading `activeSessionStartedAt`. Coherent today; a second source of truth for elapsed time.
- `SessionPhase.shieldsUp` has no production caller (FD-120(i)); `ShieldOrphanPolicy.phaseHoldsShields`
  restates it and a test pins them equal.

---

## C. Critical findings

Severity per the brief: P0 security / data loss / financial integrity / serious enforcement failure /
critical-path crash / fundamentally broken workflow; P1 major correctness or reliability, likely
user-facing; P2 meaningful edge case, architecture, maintainability; P3 cleanup. Not inflated: the
earn-back findings are Fitness-only (no money moves on that path) and are held at P1.

### ENG1-01 — Home offers "Start reclaiming" during the Fitness earn-back lock; `beginSetup()` destroys the lock's phase

- **SEVERITY:** P1
- **AREA:** Session state machine / Home / Fitness enforcement
- **FILE(S):** `Tithe/Services/SessionService.swift` `[GATED]`, `Tithe/Screens/Home/HomeView.swift`,
  `Tithe/Screens/Home/HomeStateResolver.swift`, `Tithe/Screens/ActiveSessionView.swift`,
  `Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift`, `Tithe/Services/FitnessConsequenceService.swift`,
  `Tithe/Services/ForeignShieldService.swift`
- **CODE-SYMBOL:** `SessionService.beginSetup()` (`:240-242`, no guard); `SessionService.returnToIdle()`
  (`:1540-1554`, no guard); `HomeView.makeInputs` (`:464`, `sessionActive: phase.isRunningFocusSession`);
  `HomeStateResolver.resolve` (`:50-70`, no earn-back state); `HomeView.activeCoverBinding`
  (`:1826-1833`, `phase.isActive`); `ActiveSessionView` hide chevron (`:270-281`);
  `RedesignShieldFlow.keepsShippedView` (`:60-66`); `HomeView.beginSetupFlow` (`:1599-1603`);
  `FitnessConsequenceService.stopPolling` (zero production callers); `TitheApp` `.onChange(fitnessState)`
  (`:1276-1285`) → `enterFitnessConsequenceCompleted/Expired` guards (`SessionService.swift:1526,1534`).
- **ISSUE:** In `.fitnessConsequenceActive` Home presents the shipped `ActiveSessionView`
  (`RedesignShieldFlow.swift:22-23`), whose hide chevron dismisses the cover
  (`sessionCoverHidden = true`, allowed because `.fitnessConsequenceActive.isActive == true`). Home's
  resolver then sees `sessionActive == false` and renders the idle/upcoming/empty hero, every one of
  which calls `beginSetupFlow` (`HomeView.swift:1236-1245`). `beginSetup()` sets `phase = .setup`
  unconditionally. From `.setup`, `canStartSession` admits a start (`:251`).
- **USER IMPACT:** A member in the earn-back lock who hides the cover sees an idle Home with "Start
  reclaiming" and no way back to the lock (the "View terms" return only exists on the active hero,
  `HomeView.swift:1186`, which is not rendered). If they tap it and (a) close setup →
  `returnToIdle()` → `.idle` while shields are up and the loop runs; the next foreground's sweep reads
  flag `false`, phase `.idle`, owner `tithe.focus.session` and LIFTS the lock's shields
  (`ShieldOrphanPolicy.verdict` `:82`, via `ForeignShieldService.sweep` `:131-141`), and `reconcile()`
  resurrects the broken session as `.active` from the un-cleared `scheduledEnd` (`:704-734`). If they
  (b) commit a new session: the lock's polling loop, which nothing stops, reaches its terminal on the
  OLD `scheduledEnd` or on goal-met and `clearAllSettings()` (`FitnessConsequenceService.swift:210,238`)
  — the NEW session then runs with its clock and stake and no apps blocked. In both branches the
  first break's terminal (`.fitnessConsequenceCompleted/Expired`) can never be entered, so the
  "Cleared." / "Carried." screen is never shown; the `ConsequenceRecord` and any carry-forward debt
  ARE still written by the loop (`:213,243-246`), so the ledger is right and the screen is wrong.
- **ENGINEERING IMPACT:** Two unguarded writers of `phase` make every guard elsewhere conditional on
  the UI never reaching them. `HomeState` has no representation for a lock that is `isActive` but not
  `isRunningFocusSession`, so the resolver cannot express the state the engine is in.
- **WHY IT HAPPENS:** Audit P0-3 correctly moved the resolver and the cover to different predicates
  (`isRunningFocusSession` for the clock, `isActive` for the cover). The two views of the same phase
  now disagree exactly in the earn-back lock, and the hide affordance that build 24 added for `.active`
  was inherited by the lock without a state for Home to fall into.
- **RECOMMENDED FIX:**
  1. `[GATED]` `beginSetup()`: `guard phase == .idle else { return }` (or the same admit set as
     `canStartSession`). `returnToIdle()`: `guard phase.isTerminal || phase == .setup else { return }`
     (the three `acknowledge`/`done` callers only ever run from a terminal or a consequence cover).
  2. Home (not gated): add a `HomeInputs.lockActive` fed by `phase == .fitnessConsequenceActive`,
     resolved ABOVE `.active` to a hero whose only action re-presents the cover (the lock is a
     consequence in progress, not an idle account). Alternatively pass `showsHide: false` to
     `ActiveSessionView` for the lock, which is smaller but leaves the resolver wrong.
- **REGRESSION RISK:** Low for (1): the DEBUG seed path assigns `phase` directly and is unaffected;
  `SessionSetupView.closeSetup` and the three `acknowledge`/`done` callers all run from `.setup` or a
  terminal. Medium for (2): `HomeViewTests` pin the state table row by row and will need a row.
- **TESTS REQUIRED:** `beginSetup()` from every non-idle phase is a no-op (table over all twelve
  cases); `returnToIdle()` from `.active` / `.fitnessConsequenceActive` is a no-op; resolver row
  `lockActive → .lock` and that `.lock` outranks `.idle/.upcoming/.empty`; a HomeView test that with
  `phase = .fitnessConsequenceActive` and the cover hidden, no hero exposes `beginSetupFlow`.
  Mutant: drop the guard in `beginSetup()` — the table test dies.

### ENG1-02 — The calendar rail re-shields a member who has just paid to leave

- **SEVERITY:** P1
- **AREA:** Correctness / auto-start / scheduled commitments
- **FILE(S):** `Tithe/Services/CalendarService.swift`, `Tithe/Services/SessionService.swift` `[GATED]`,
  `Tithe/TitheApp.swift`
- **CODE-SYMBOL:** `CalendarService.startCandidate` (`:317-319`), `CalendarService.ingest` (`:401-444`),
  `CalendarService.triggerIfAllowed` (`:459-494`), `SessionService.canStartSession` (`:249-268`,
  admits `.earlyExit`, `.completed`, `.idle`), `ScheduleAdoption.leftEarly` (`:31-34`, the rule the
  schedule rail has and this one lacks), call sites `TitheApp.swift:411,1109,1254`.
- **ISSUE:** `ingest` selects the first event whose window contains `now` and starts a session for
  `now → event.endDate` on every cold launch, foreground and 15-minute background pass. It consults
  no early-exit record and no consumed mark. After a member ends a calendar-started session early
  (money moves or a witness claim is opened), the event is still in progress, the phase is `.earlyExit`
  (then `.idle` under the flag, `RedesignTerminalFlow.autoReturnsToIdle`), and the next pass starts a
  new session on the member's standing terms. The obligation gate blocks this ONLY while a record is
  `.outstanding`/`.lapsed` (`ObligationPolicy.state`, `:79-88`): a cause exit whose donation completed
  (`.completed`) and a Future exit the member has claimed (`.pendingWitness`) both pass it.
- **USER IMPACT:** "Re-shielding somebody who has just paid to leave is the one thing this whole
  feature must never do" (`TitheApp.swift:1393-1395`, written for the schedule rail). Here it can
  happen fifteen minutes after the receipt, with a second consequence armed for the same meeting.
  Also affects a member whose manual session simply completed inside a meeting: the next pass starts
  a calendar session for the remainder, unasked (this half may be intended; the paid-to-leave half
  cannot be).
- **ENGINEERING IMPACT:** Two rails, one rule, implemented once. FD-119's `leftEarly` and the
  once-per-day consumed mark are schedule-only; the calendar rail has neither and no per-event
  "spent" key.
- **WHY IT HAPPENS:** D19 made the calendar rail start "at the event time … the in-app session catches
  up to the shield the way it always has" (`CalendarService.swift:384-400`). That was written before
  FD-119 defined what a paid exit inside an auto-start window means.
- **RECOMMENDED FIX:** Not gated: in `CalendarService.ingest`, before `triggerIfAllowed`, skip a
  candidate when `lastEarlyExit` (the same `EarlyExitLookup.mostRecent` the schedule rail is handed)
  falls inside `[candidate.startDate, now]` on the same local day, and write a per-event spent key
  (`tithe.calendar.session.{eventId}.consumedOn`) on a successful start, cleared by the reconciliation
  sweep that cancels registered starts. `CalendarService.rescanIfEnabled` would need the early-exit
  date threaded in from the three `TitheApp` call sites the same way `ingest(schedules:lastEarlyExit:)`
  already is. No `SessionService` change.
- **REGRESSION RISK:** Low-medium. A synced meeting the member ended early stays unshielded for its
  remainder — the same shape FD-119 chose for blocks. The event-time extension start
  (`registerStart`) is unaffected and still raises the shield with no session; the sweep rule for a
  calendar owner (`calendarEventInProgress: true` always, `ForeignShieldService.swift:126-129`) keeps it
  up until its padded interval ends, which is the pre-existing D19 limit.
- **TESTS REQUIRED:** `CalendarServiceTests`: an early exit inside the candidate's window today starts
  nothing and spends the event; last week's exit through the same recurring event does not; an exit
  before the event began does not; a successful start is not repeated on the next `ingest` for the
  same event. Mutant: remove the `leftEarly`-equivalent — the first test dies.

### ENG1-03 — Relaunch during the earn-back lock (FD-120(i)) — recorded; the consequences it drops are not

- **SEVERITY:** P1 (already in the founder-gated backlog as FD-120(i); listed here for the state
  matrix, not re-found)
- **AREA:** Termination / relaunch / Fitness enforcement
- **FILE(S):** `Tithe/Services/SessionService.swift` `[GATED]`, `Tithe/Services/FitnessConsequenceService.swift`
- **CODE-SYMBOL:** `reconcile()` (`:702` admits `.idle`; `:704` `loadScheduledEnd()`; `:733` resumes
  `.active`; `:738` `autoComplete`), `chooseFitnessEarnBack` leaving the session keys in place
  (`:1383-1386`), `completeNaturally` (`:1597-1637`).
- **ISSUE / USER IMPACT (the part the register row does not spell out):** after a kill mid-lock the
  process has no memory of the loop, so: (a) `scheduledEnd` still ahead → the member returns to a live
  countdown for the session they broke, with "Take My Tithe" enabled again; the eventual
  `completeNaturally` records a `.completed` `FocusSession` beside the `.earlyExit` already recorded at
  choose-time (`:1378-1381`), and NO `.expired`/`.completed` `ConsequenceRecord` and NO carry-forward
  debt are ever written — the consequence evaporates, and the receipt says "Complete.". (b)
  `scheduledEnd` already past → `autoComplete` plays the completion sound and shows "Complete." for a
  broken session, same evaporation. Shields: in (a) whatever the OS store holds stays up until the
  timer clears it; in (b) cleared.
- **RECOMMENDED FIX:** `[GATED]` persist the lock as its own App Group record at
  `chooseFitnessEarnBack` (`goal`, `scheduledEnd`, `startedAt`); `reconcile()` restores
  `.fitnessConsequenceActive` and re-dispatches `startGoalPolling` from it instead of resuming
  `.active`; clear it at both terminals. FD-140(a)'s "flag follows the phase" patch for the settle
  screen is the same shape one phase earlier; the two should be converted together so `reconcile()`
  has one restore table, not two special cases.
- **TESTS REQUIRED:** `reconcile()` from `.idle` with the lock record present restores
  `.fitnessConsequenceActive` and starts polling; with the record present and `scheduledEnd` past,
  writes `.expired` + debt and enters `.fitnessConsequenceExpired`, never `.completed`.

### ENG1-04 — During the earn-back lock the extensions read "no session": a block or calendar start takes the store, and its end tears the lock down

- **SEVERITY:** P2 (needs a schedule block or synced event to begin inside the lock)
- **AREA:** Screen Time / extension arbitration
- **FILE(S):** `DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.swift`,
  `Tithe/Models/ManagedSettingsStore+Tithe.swift`, `Tithe/Services/FitnessConsequenceService.swift`
- **CODE-SYMBOL:** `intervalDidStart` schedule arm (`:50`, `guard !isActive`), calendar arm
  (`:68-74` → `ShieldIntervalArbitration.calendarStartDefers` `:41-45`, which deliberately does NOT
  defer to a `tithe.focus.session` owner), `store.shield.applications = …` (`:82`, replaces, not
  merges), owner write (`:86`), `intervalDidEnd` (`:100-111`); `FitnessConsequenceService.handleExpired`
  / `handleGoalMet` (`:238,210`).
- **ISSUE:** `chooseFitnessEarnBack` re-applies shields and starts a fresh `tithe.focus.session`
  interval with `sessionIsActive == false` (`SessionService.swift:525` then `:1496,1506`). A weekly
  block or registered event start that fires inside the lock sees no active session, OVERWRITES the
  lock's selection with its own, and takes ownership. Then either (i) the block/event ends before the
  lock → its `intervalDidEnd` owns the store → the lock's apps are unshielded while the polling loop
  still runs (goal-met/expiry later "clear" an empty store and record the outcome as if enforced), or
  (ii) the lock ends first → `handleExpired`/`handleGoalMet` `clearAllSettings()` → the block's shield is
  gone for the rest of its interval with no session and no record.
- **USER IMPACT:** (i) apps open mid-consequence with no signal; (ii) a scheduled block silently loses
  its protection. Both self-correct only at the next app open (adoption/sweep), which the member has no
  reason to do.
- **ENGINEERING IMPACT:** `calendarStartDefers` explicitly reasons that a `tithe.focus.session` owner
  with the flag false is "debris" (`ManagedSettingsStore+Tithe.swift:32-35`). The earn-back lock has
  exactly that shape on purpose (`ScheduleService.swift:50-53`), so the extension cannot tell the lock
  from debris.
- **WHY IT HAPPENS:** One Bool (`sessionIsActive`) carries "a session's clock is running" AND "shields
  are legitimately up"; the lock needs the second without the first, and only the app-side phase can
  say so.
- **RECOMMENDED FIX:** `[GATED]` write a second App Group Bool, `tithe.shield.heldByConsequence`
  (set in `chooseFitnessEarnBack`, cleared at both lock terminals and in `clearShields()`), and make
  both extension arms defer on `isActive || heldByConsequence`; the sweep and `ShieldCopy` can read it
  too (see ENG1-07). No change to `mayLift`.
- **REGRESSION RISK:** Low: an additive key; absent reads `false` and preserves today's behaviour.
- **TESTS REQUIRED:** `ShieldIntervalArbitration` tables gain a `heldByConsequence` column; a
  `SessionServiceTests` case pins the key's lifecycle across `chooseFitnessEarnBack → completed/expired`
  and across `clearShields()`.

### ENG1-05 — Re-granting Screen Time mid-session restores nothing

- **SEVERITY:** P1 if iOS clears the app's ManagedSettings on revocation (expected); P2 otherwise.
  **Needs Verification** on device.
- **AREA:** Screen Time / permission changes / UI vs actual state
- **FILE(S):** `Tithe/Services/FocusAuthorizationService.swift`, `Tithe/TitheApp.swift`,
  `Tithe/Screens/Home/HomeView.swift`, `Tithe/Views/ReAuthorizationModalView.swift`
- **CODE-SYMBOL:** `requestAuthorization()` (`:297-325`), `checkAuthorization(isApproved:)`
  (`:229-267`, polled on scene-active only, `TitheApp.swift:1215`), re-auth cover (`:824-860`;
  `GateScreenTimeScreen` opens Settings, `ReAuthorizationModalView` re-requests), Home's
  `restoreAccess` (`:360,1152`). `grep -rn "reapplyShields()" Tithe` — five call sites, all in the
  exit chain; none on the authorization path.
- **ISSUE:** After revoke→re-grant during `.active` (or any `shieldsUp` phase) the cover drops and
  `phase` is untouched, so the app says "In session" and keeps the clock and stake, but nothing writes
  the selection back into the store or re-registers monitoring. The strike is counted per FOREGROUND
  while unauthorized (`:263-266`), not per revocation: one revoke and three foregrounds is a revoked
  membership (TITHE.md §"What Tithe does not do" reads "Three in a single session"; the counting unit
  should be stated).
- **USER IMPACT:** A consequenced session with no protection; the member cannot tell from the app.
- **RECOMMENDED FIX:** Not gated: in `TitheApp`, `.onChange(of: focusAuthService.isAuthorized)` —
  on `false → true` while `sessionService.phase.shieldsUp` (the one property with no caller, which is
  the right question here), call a new `SessionService.restoreShieldsAfterReauthorization()`
  `[GATED]` that runs `shieldService.reapplyShields()` + `startMonitoring(remaining)` and logs. Also
  observe `AuthorizationCenter.shared.$authorizationStatus` instead of polling so a revocation while
  foregrounded is seen. TITHE.md: correct "three strikes" to "three foregrounds while revoked during a
  session".
- **REGRESSION RISK:** Low; `reapplyShields` is idempotent and already the resume path.
- **TESTS REQUIRED:** with a spy `ShieldEnforcementProtocol`, `isAuthorized` false→true in `.active`
  re-applies once and re-starts monitoring for `ceil(remaining)`; in `.idle` does nothing.
  Device-only (Leg I): revoke in Settings mid-session, confirm store contents, re-grant, confirm
  restore.

### ENG1-06 — The HealthKit read-access probe assumes an error HealthKit is documented not to give

- **SEVERITY:** P1 / **Needs Verification** (both failure directions are user-facing; which one
  occurs depends on platform behaviour the code assumes)
- **AREA:** HealthKit authorization / verification
- **FILE(S):** `Tithe/Services/HealthKitService.swift`, `Tithe/Services/SessionService.swift` `[GATED]`
- **CODE-SYMBOL:** `probeReadAccess()` (`:334-365`), `healthReadsAreVerified(probeError:)`
  (`:196-198`, `error == nil`), `applyReadVerification` (`:215-221`, writes the key and the "Tithe
  can't read your health data" message), readers `chooseFitnessEarnBack` (`:1445-1457`),
  `refreshFitnessProgressForDecision` (`:1207-1229`), `settleDeliveredFitnessDebtIfNeeded` (`:1822`).
- **ISSUE:** The probe runs one `HKStatisticsQuery(.cumulativeSum)` over today's steps and calls reads
  verified iff the callback's `error` is nil. Apple's documented position is that an app cannot learn
  whether read access was denied: a denied type behaves as if it holds no data. Separately,
  `HKStatisticsQuery` reports `HKError.errorNoData` when no sample matches the predicate. If both hold
  on device: (a) a member who tapped "Don't Allow" gets `error == nil` → VERIFIED → the earn-back lock
  arms behind a goal that reads 0 forever → carry-forward debt they could not avoid — audit P0-4 exactly,
  through the fix; (b) a member with no step samples since midnight (every member at 00:01; anyone
  whose phone sat still) gets `errorNoData` → UNVERIFIED → "Move to unlock now" clears out as a plain
  early exit, the decision-time refresh declines to write, and Settings-area copy tells them Tithe
  cannot read Health. The code's comment (`:328-329`) asserts the opposite of (b).
- **USER IMPACT:** Either a lockout behind an unobservable goal or a fitness path that dies at
  midnight with a false disclosure.
- **WHY IT HAPPENS:** A verdict was built on an error channel because `requestAuthorization` gives
  none; the channel's semantics were not checked against the API contract.
- **RECOMMENDED FIX:** Verify first (device, both cases). Then, not gated in `HealthKitService`:
  classify `errorNoData` as VERIFIED (reads work; there is nothing to sum), keep
  `errorAuthorizationDenied/NotDetermined` as unverified, and treat a clean nil-error/nil-statistics
  result as UNKNOWN rather than verified — surface UNKNOWN as "we could not confirm" and let the
  member re-prompt; do not arm a lock on it. `[GATED]` `chooseFitnessEarnBack`'s three-state read
  already refuses on `false`; it should also refuse on UNKNOWN, which today reads as verified through
  `hasVerifiedReadAccess`.
- **REGRESSION RISK:** Medium: this gates the whole Fitness path; every branch needs the device walk
  in Leg I with a denied member, a zero-step member and a granted member.
- **TESTS REQUIRED:** `healthReadsAreVerified` becomes a three-valued classifier with a table over
  `nil`, `errorNoData`, `errorAuthorizationDenied`, `errorAuthorizationNotDetermined`, other; the
  earn-back refusal pins UNKNOWN. Device: the three walks above, logged.

### ENG1-07 — The OS shield shows no Fitness progress in the earn-back lock and calls it "In session"

- **SEVERITY:** P2
- **AREA:** UX↔engineering / shield copy
- **FILE(S):** `Tithe/ShieldCopy.swift`, `ShieldConfigExtension/ShieldConfigurationProvider.swift`,
  `Tithe/Services/FitnessConsequenceService.swift`
- **CODE-SYMBOL:** `ShieldCopy.subtitle(isActive:isFitness:…)` (`:149-163`, `guard isActive`),
  `ShieldCopy.title` (`:78-80`), provider `makeShieldConfiguration` (`:156-187`, comment at `:175-176`
  claims the lock "renders exactly as before"), writers `FitnessConsequenceService.performPollTick`
  (`:184,190`), pinned by `ShieldCopyTests.test_subtitleIsStandardWhenNoSessionIsActive` (`:76-78`).
- **ISSUE:** A-7 (2026-09-15) gated the progress line on `sessionIsActive` to stop a stale method key
  drawing figures after a finished session. The lock is the ONLY time the polling loop writes the
  pair, and it runs with the flag `false`, so the line it exists to feed is never drawn there; the
  shield reads "In session / Shielded until it is back on." over a session the member broke and chose
  to earn back. Before A-7 the lock showed "X / Y steps"; the test pins the regression as intended.
- **USER IMPACT:** The one screen the member hits repeatedly while walking never says how far they
  are, and mis-states their state.
- **RECOMMENDED FIX:** Pair with ENG1-04's `heldByConsequence` key: `ShieldCopy` takes it, and the
  fitness variant renders when `isActive || heldByConsequence`, with a distinct title for the lock
  (a P-number for the copy register; no string exists today).
- **TESTS REQUIRED:** `ShieldCopyTests` row: `isActive false, heldByConsequence true, isFitness true,
  figures present` → progress line; `isActive false, heldByConsequence false` → standard.

### ENG1-08 — Session completion is notified only if the process is alive

- **SEVERITY:** P2
- **AREA:** Notifications / background execution
- **FILE(S):** `Tithe/Services/NotificationService.swift`, `Tithe/Services/SessionService.swift` `[GATED]`
- **CODE-SYMBOL:** `fireSessionComplete()` (`:212-226`, 1 s trigger, random UUID identifier); callers
  `completeNaturally` (`:1620`), `autoComplete` (`:1744`). No request is created at `startSession`.
- **ISSUE:** The OS lifts the shield at `intervalDidEnd` with the app suspended/killed; the member
  learns the session ended when apps open. The banner arrives at the NEXT launch, minutes to days
  late, with "Session complete. Your attention stayed where you placed it."
- **RECOMMENDED FIX:** `[GATED]` at `startSession` schedule one request for `scheduledEnd` under a
  stable identifier (`tithe.session.summary.active`); cancel it in `confirmTitheAndExit`,
  `chooseFitness*`, `reapplyShields`' failure branch and `clearActiveSession`; drop the
  fire-at-completion for the in-process case (or keep it and cancel the scheduled one first).
- **TESTS REQUIRED:** with the recording `NotificationCentering` fake: start schedules exactly one
  request at `scheduledEnd`; early exit removes it; natural completion does not double-post.

### ENG1-09 — Every foreground re-registers every weekly schedule mid-interval

- **SEVERITY:** P2 / **Needs Verification** (P1 if the platform drops the current interval's end)
- **AREA:** DeviceActivity schedule creation / removal
- **FILE(S):** `Tithe/Services/ScheduleService.swift`, `Tithe/TitheApp.swift`
- **CODE-SYMBOL:** `reRegisterAll` (`:94-102`) → `register` → `center.startMonitoring` (`:113`) on
  cold launch (`TitheApp.swift:1085`) and every scene-active (`:1241`); the R-SH11 b comment
  (`:138-145`) states that replacing a running activity means "that interval's `intervalDidEnd` will
  never arrive".
- **ISSUE:** If the comment's premise is true in general (not only across a zone change), every
  foreground during an un-adopted block (under 15 minutes left, adoption refused for an outstanding
  obligation, or the lifecycle lock) strands that block's shield until the next launch AFTER the block
  ends — F-26's shape, bounded by the block. If the premise is false, the comment is wrong and the DST
  clear it justifies is unnecessary.
- **RECOMMENDED FIX:** Verify on device (register a 20-minute block, foreground at +5, observe
  `intervalDidEnd`). If dropped: register only when the schedule's components differ from the
  persisted `weekday/startMinutes/endMinutes` keys or the activity is absent from
  `center.activities`. If not dropped: correct the R-SH11 b comment.
- **TESTS REQUIRED:** `ScheduleServiceTests` with the fake center: unchanged schedule → no
  `startMonitoring` call on the second `reRegisterAll`; changed time → one call.

### ENG1-10 — Weekly block times are absolute `Date`s read through the current calendar

- **SEVERITY:** P3 / **Needs Verification** (travel only)
- **AREA:** Timezone
- **FILE(S):** `Tithe/Models/SchemaV4.swift` (`FocusSchedule.startTime/endTime: Date`, `:170-192`),
  `Tithe/Screens/Schedules/ScheduleEditorView.swift:13-14,151-152`,
  `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift:216-218`,
  `Tithe/Services/ScheduleService.swift:146-153,305-310`
- **ISSUE:** Times are built with `Calendar.current.date(from: DateComponents(hour:minute:))` — a
  year-1 instant in the creating zone — and read back with `Calendar.current.component`. Within one
  zone this is stable (no DST in year 1). After a zone change the hour AND minute shift by the two
  zones' LMT offsets, which are not whole hours (a 09:00 New York block would read about 06:03 in Los
  Angeles). The re-registration on foreground then registers the shifted block.
- **RECOMMENDED FIX:** Store `startMinutes/endMinutes: Int` on the model (SwiftData lightweight add,
  not a destructive migration; backfill from the Dates once in the creating zone), or document that
  blocks are pinned to the creating zone. Founder call on which.
- **TESTS REQUIRED:** a pure test building the Date in one `TimeZone` and reading it in another.

---

## D. Severity legend

As in the brief; applied above without inflation. ENG1-01/02 are P1 because they need a member
action (hide the cover; end a calendar session early) and no money moves on the earn-back path.
ENG1-05/06 are conditional on platform behaviour and are marked so.

---

## E. State-machine audit

### E.1 `SessionPhase` — the engine, as implemented (`SessionPhase.swift`, `SessionService.swift`)

```mermaid
stateDiagram-v2
    [*] --> idle
    idle --> setup : beginSetup() [NO GUARD]
    setup --> idle : returnToIdle() [NO GUARD]
    idle --> active : startSession() [onboarding ∧ canStartSession ∧ selection ∧ encode]
    setup --> active : startSession()
    completed --> active : startSession() (admitted)
    earlyExit --> active : startSession() (admitted)
    fitnessConsequenceCompleted --> active : startSession() (admitted)
    fitnessConsequenceExpired --> active : startSession() (admitted)
    idle --> active : reconcile() [scheduledEnd > now]
    idle --> completed : reconcile() → autoComplete [scheduledEnd ≤ now ∧ target > 0]
    active --> completed : tick ≤ 0 → completeNaturally()
    active --> earlyExitUnlock : requestUnlockOptions()
    active --> earlyExitPending : requestEarlyExit() / checkEarlyExitFlag() (inert)
    earlyExitUnlock --> active : keepReclaiming()
    earlyExitUnlock --> earlyExitPending : endNow()
    earlyExitUnlock --> completed : tick (timer still running)
    earlyExitPending --> completed : tick (timer still running)
    earlyExitPending --> active : reapplyShields() [restore ok ∧ end > now]
    earlyExitPending --> completed : reapplyShields() [end ≤ now]
    earlyExitPending --> earlyExit : reapplyShields() [restore failed ×2, NO consequence]
    earlyExitPending --> earlyExitConfirm : confirmEarlyExit() [method ≠ wellbeing]
    earlyExitPending --> fitnessExitDecision : confirmEarlyExit() [wellbeing; shields DOWN; breakCount++]
    earlyExitConfirm --> earlyExit : confirmTitheAndExit() [end > now; record; trigger]
    earlyExitConfirm --> completed : confirmTitheAndExit() [end ≤ now]
    earlyExitConfirm --> active : reapplyShields()
    fitnessExitDecision --> earlyExit : chooseFitnessCharity() / chooseFitnessDebt() / clear-outs
    fitnessExitDecision --> active : reapplyShields() [breakCount--]
    fitnessExitDecision --> fitnessConsequenceActive : chooseFitnessEarnBack() [goal ∧ health ∧ not discharged]
    fitnessConsequenceActive --> fitnessConsequenceCompleted : enterFitnessConsequenceCompleted()
    fitnessConsequenceActive --> fitnessConsequenceExpired : enterFitnessConsequenceExpired()
    completed --> idle : returnToIdle()
    earlyExit --> idle : returnToIdle()
    fitnessConsequenceCompleted --> idle : returnToIdle()
    fitnessConsequenceExpired --> idle : returnToIdle()
    note right of fitnessConsequenceActive
      In-memory only. App Group: scheduledEnd (original), isActive=false,
      blockedAppsData present. Kill → reconcile resumes as `active` (FD-120(i)).
      returnToIdle()/beginSetup() reachable from Home (ENG1-01).
    end note
```

**Classification table (all exhaustive, pinned in `CoreLoopPhaseTests` / `ShieldWayOutTests`):**

| phase | isActive | isRunningFocusSession | shieldsUp | carriesLiveActivity | isTerminal | isExitChainGate | App Group `isActive` flag |
|---|---|---|---|---|---|---|---|
| idle / setup | F | F | F | F | F | F | absent |
| active | T | T | T | T | F | F | true |
| earlyExitUnlock | T | F | T | T | F | T | true |
| earlyExitPending | F | F | T | T | F | T | true |
| earlyExitConfirm | F | F | T | T | F | T | true |
| earlyExit | F | F | F | F | T | F | removed |
| fitnessExitDecision | F | F | F (cleared) | F | F | F | false |
| completed | F | F | F | F | T | F | false |
| fitnessConsequenceActive | T | F | T | F | F | F | **false** (by design) |
| fitnessConsequenceCompleted / Expired | F | F | F | F | T | F | removed |

**Illegal, ambiguous or under-specified states found:**

| # | State / transition | Where | Verdict |
|---|---|---|---|
| S1 | `beginSetup()` from any phase | `:240-242` | Unguarded writer. Reachable from the lock (ENG1-01). |
| S2 | `returnToIdle()` from any phase | `:1540-1554` | Unguarded writer; `ConsequenceConfirmationView.acknowledge` (`:192-201`) documents it "would eject whatever session the user starts next". Reachable only through ENG1-01 today. |
| S3 | `.fitnessConsequenceActive` with process gone | FD-120(i) | Ambiguous with `.active`+crash: same persisted shape, different truth (ENG1-03). |
| S4 | `.fitnessExitDecision` with process gone | FD-140(a) | Resumes `.active` with shields DOWN and flag false; patch `1f68430` not on this branch. |
| S5 | `.earlyExitPending`/`.earlyExitConfirm` past `scheduledEnd` while the OS interval ends | `:577-582`, `:932-956` | Handled: both buttons complete instead of charge. Flag is set false by the extension under the member; `reapplyShields` corrects it. Sound. |
| S6 | `.earlyExitUnlock` past `scheduledEnd` | `:774-783` | Handled: the running timer completes. Sound. |
| S7 | Strike reset on any `!oldPhase.isActive → newPhase.isActive` | `TitheApp.swift:1294-1296` | `.earlyExitPending → .active` (Keep going) resets strikes mid-session. P3; the doc says "every session". |
| S8 | `canStartSession` admits `.earlyExit`/`.completed` before `returnToIdle` | `:251` | Deliberate; it is what lets the calendar rail restart under a receipt (ENG1-02). |
| S9 | Terms read live at exit (`selectedMethod`, `loadTitheAmount()`) | `:495,610` | Not a defect today (switcher gated on the flag) but the session does not carry its own terms; recommend a `SessionTerms` value persisted at start `[GATED]`, read by every exit branch. |
| S10 | `lastStartRefusal` never clears on a non-start | `:90,257,263` | Hunt #21 recorded; Home re-checks. |

### E.2 `FitnessConsequenceService.FitnessState` (`FitnessConsequenceService.swift:23-39`)

```mermaid
stateDiagram-v2
    [*] --> idle
    idle --> tracking : startGoalPolling() [ConsequenceService.onTriggerFitness]
    tracking --> tracking : 30 s tick, refreshAll(), write pair
    tracking --> expired : tick ∧ now ≥ scheduledEnd → clearAllSettings, debt, record(.expired)
    tracking --> completed : tick ∧ every goal met → clearAllSettings, record(.completed)
    completed --> idle : stopPolling() [ZERO production callers]
    expired --> idle : stopPolling() [ZERO production callers]
```

- `fitnessState` is never returned to `.idle` in production (`stopPolling()` has no caller); a second
  `startGoalPolling` overwrites it (`:111-116`). Checked and NOT a defect: the second lock passes
  through `.tracking(goal, end)` (a value change from `.expired`/`.completed`) before its own terminal,
  so `TitheApp`'s `.onChange(of: fitnessState)` fires for it. P3: `stopPolling()` is dead code or
  should be wired from `returnToIdle()`; either is fine.
- No immediate tick on start (`:134-143`); the first evaluation is 30 s out. The §4.3 discharge guard
  in `chooseFitnessEarnBack` (`:1474-1484`) covers the already-met case.
- The loop dies with the process (ENG1-03) and ignores the session engine entirely (ENG1-01).

### E.3 `FitnessDebt` lifecycle (`FitnessDebt.swift`, `FitnessDebtManager` in `FitnessExitDecisionView.swift:601-746`)

```mermaid
stateDiagram-v2
    [*] --> open : saveDebt() from chooseFitnessDebt() / handleExpired()
    open --> open : second break → merge (larger carriedDailyGap wins, startDate kept, latestBreakDate moves)
    open --> settled : settleDeliveredFitnessDebtIfNeeded() [delivered since latestBreakDate ≥ gap] / "Give instead"
    open --> lapsed : expireStaleFitnessDebtIfNeeded() [now ≥ startDate + 14 d]
    settled --> [*] : history entry, key removed
    lapsed --> [*] : history entry, key removed
```

- Sound and well pinned (13 `SessionServiceTests` cases). Known and recorded: compound debt can lose
  its secondary on merge (`:676-679`). Checked for TITHE.md's open question: an open debt does NOT
  change the next session's goal — `CompoundFitnessGoal.fromOnboarding` reads no debt
  (`ConsequenceRecord.swift:70-107`). TITHE.md can close that "Not checked".
- `weeklyBreakCount` week boundary is `Calendar.current` `.weekOfYear` (locale first weekday), while
  `AppGroup.swift:341` documents "the Monday". P3 doc fix.

### E.4 Shield ownership — the cross-process machine (`tithe.shield.ownerActivity`, `tithe.session.isActive`, store contents)

```mermaid
stateDiagram-v2
    [*] --> clear
    clear --> sessionOwned : startSession → applyShields + isActive=true (owner nil until intervalDidStart writes "tithe.focus.session")
    clear --> scheduleOwned : schedule intervalDidStart [!isActive] → apply, owner=tithe.schedule.{uuid}
    clear --> calendarOwned : calendar intervalDidStart [!isActive ∧ owner not schedule] → apply, owner=tithe.calendar.session.*
    scheduleOwned --> sessionOwned : ScheduleService.ingest adopts → startSession, owner=tithe.focus.session
    calendarOwned --> sessionOwned : CalendarService.triggerIfAllowed → startSession (owner NOT rewritten; next intervalDidStart may)
    sessionOwned --> clear : clearShields() (app) / session intervalDidEnd [owner matches or nil]
    scheduleOwned --> clear : schedule intervalDidEnd [owner matches] / unregister [mayLift ∧ owner matches] / sweep [mayLift ∧ outside interval]
    calendarOwned --> clear : calendar intervalDidEnd [owner matches] / sweep never (calendarEventInProgress always true)
    sessionOwned --> earnBackLock : confirmEarlyExit(wellbeing) clears → chooseFitnessEarnBack re-applies, isActive=false
    earnBackLock --> scheduleOwned : schedule intervalDidStart [!isActive] OVERWRITES (ENG1-04)
    earnBackLock --> calendarOwned : calendar intervalDidStart OVERWRITES (ENG1-04)
    earnBackLock --> clear : handleGoalMet / handleExpired / session intervalDidEnd / sweep with phase idle-or-setup (ENG1-01)
```

- Owner absent + `intervalEndClears` → clears unconditionally (`ManagedSettingsStore+Tithe.swift:53`).
  With a calendar start that did not take ownership (deferred) and a session that ended, benign. With
  the session's own `intervalDidStart` never delivered (Pattern-3 start at "now" — *Needs
  Verification*) the owner stays nil for the whole session; the sweep keeps on flag/phase, the copy
  reads "In session", the end clears. Coherent either way.
- FD-120(i) third item (apply before owner write, `:82` then `:86`) stands.
- `blockingConfirmed` is written by the extension and cleared by the engine; no production reader
  gates on it. P3: delete or use.

### E.5 `FocusAuthorizationService` strikes

`isAuthorized` (polled on scene-active) × `strikeCount` (0…3, reset on any gate→active transition,
S7) × `isMembershipRevoked` (set at 3, cleared only by a successful `requestAuthorization()`).
Revocation does not touch the session machine; re-grant does not touch the store (ENG1-05). The
simulator grant key and the DEBUG force-true are compiled out of Release (`:175-183,200-221`).

### E.6 Scheduled block adoption (`ScheduleAdoption`, `ScheduleService.ingest`)

Pure and pinned. The one seam: `ingest` spends a block for ANY early exit inside it today (FD-120(a),
recorded) and the calendar rail has no equivalent (ENG1-02). The <15-minute tail and the
adoption-refused cases leave an extension-owned shield whose end depends on ENG1-09.

### E.7 `ConsequencePhase` (`ConsequenceService.swift:24-30`) — other slice

Noted only for the seam: under the flag a money `.earlyExit` returns the engine to `.idle` at once
(`RedesignTerminalFlow.autoReturnsToIdle`, `HomeView.swift:1958-1961`) while `trigger` runs in an
unawaited `Task` (`SessionService.swift:613-621`); `returnToIdle()` removes
`consequenceTriggeredSessionId` (`:1552`) that `trigger` sets at `ConsequenceService.swift:127-128`.
Handed to the money slice.

---

## F. Cross-cutting architecture issues

1. **One Bool for two truths.** `tithe.session.isActive` means "clock running" to the engine and
   "shields legitimately up" to the extensions, the shield copy, the method switcher and the strike
   counter. The earn-back lock is the state where they differ, and every finding in ENG1-01/03/04/07
   is that difference seen from a different reader. A second key (`heldByConsequence`) or persisting
   the lock as a record resolves the family; patching readers one at a time will not.
2. **Two auto-start rails, one rule set, implemented once.** Adoption (`ScheduleAdoption`) carries
   `leftEarly`, the consumed mark and the 15-minute floor; the calendar rail carries none. Extract the
   admit rule to a shared pure policy both rails call.
3. **`HomeState` is derived from a subset of `SessionPhase`.** Any phase that is `isActive` but not
   `isRunningFocusSession` is invisible to Home. The resolver should take the phase, or an explicit
   `lockActive` input.
4. **Extension arbitration cannot see the phase, by construction.** Every rule the extensions apply
   must be expressible from App Group keys; the phase-only facts (`mayLift`'s second argument) are
   app-side only, which is why the sweep is the safety net and the extensions are not. Keep it that
   way, but give them the one extra fact they need (F.1).

---

## G. Technical debt

**Before launch:** ENG1-01 (both halves), ENG1-02, ENG1-05 (the re-apply is safe regardless of the
verification), ENG1-06 verification on device (the Fitness path depends on the answer), FD-140(a)
conversion.

**Before scale:** ENG1-03 (lock persisted), ENG1-04 + ENG1-07 (the `heldByConsequence` key),
ENG1-08, ENG1-09 verification, `SessionTerms` value (S9), `FitnessDebtManager` out of the view file.

**Safe to defer:** ENG1-10, S7, `blockingConfirmed`, `weeklyBreakCount` week-start doc, the second
elapsed-time clock, TITHE.md strike-unit wording.

---

## H. Test plan (minimum regression suite for this slice)

Existing pins to keep as the ratchet: `SessionServiceTests`, `CoreLoopPhaseTests`, `ShieldWayOutTests`,
`ScheduleAdoptionTests`, `CalendarServiceTests`, `FitnessConsequenceTests`, `ShieldCopyTests`.

New, in the order the fixes land (each with the named mutant that must die):

1. `SessionServiceTests`: `beginSetup()`/`returnToIdle()` phase table (mutant: drop either guard).
2. `HomeViewTests`: `.lock` resolver row and outranking; no hero exposes `beginSetupFlow` in the lock.
3. `CalendarServiceTests`: paid-exit-inside-event starts nothing and spends the event; not repeated
   for the same event (mutant: remove the check).
4. `FitnessConsequenceTests`: a lock's terminal after a `beginSetup()`/`returnToIdle()` attempt
   still records its `ConsequenceRecord` and debt (guards the ledger side of ENG1-01).
5. `FocusAuthorizationServiceTests` + a `TitheApp` seam test: re-grant in `.active` re-applies once
   and re-starts monitoring for `ceil(remaining)` (mutant: drop the `shieldsUp` condition → re-applies
   from idle, fails).
6. `HealthKitServiceTests`: three-valued verdict table (mutant: map `errorNoData` to unverified).
7. `ShieldCopyTests` / arbitration tables: `heldByConsequence` column.
8. `NotificationServiceTests`: one scheduled completion request per start; removed on early exit.
9. `ScheduleServiceTests`: unchanged schedule → no re-registration.
10. Device-only (Leg I additions): revoke/re-grant mid-session; Health denied / zero-step / granted
    probes; foreground during an un-adopted block and observe `intervalDidEnd`; kill during the lock.

Date/time: a `TimeZone`-injected test for ENG1-10; the DST fall-back case is already pinned in
`ShieldWayOutTests`.

---

## I. Remediation sequence (dependency-ordered, incremental)

1. Device verification pass for ENG1-05 (revocation clears store?), ENG1-06 (probe semantics),
   ENG1-09 (re-registration mid-interval). Three hardware sessions, no code.
2. `[GATED]` guards on `beginSetup()` / `returnToIdle()`; Home `.lock` state. (ENG1-01)
3. Calendar rail: shared admit policy + per-event spent key. (ENG1-02)
4. Re-apply on re-grant; observe `authorizationStatus` publisher. (ENG1-05)
5. Convert FD-140(a); in the same plan persist the lock (ENG1-03) so `reconcile()` restores from one
   table.
6. `[GATED]` `heldByConsequence` key: extensions defer, sweep keeps, shield copy shows progress.
   (ENG1-04, ENG1-07)
7. HealthKit verdict classifier per the verification result. (ENG1-06)
8. Scheduled completion notification. (ENG1-08)
9. Conditional re-registration; block minutes on the model. (ENG1-09, ENG1-10)

---

## UX ↔ engineering consistency — session, schedule, shield, Fitness

| UX state the member sees | Code representation | Reliable? | Notes |
|---|---|---|---|
| "In session" cover, countdown | `phase == .active(scheduledEnd)`; App Group `scheduledEnd`; store contents | Yes | Two clocks (engine timer, `TimelineView`) read one anchor. |
| Unlock options / End now / Keep reclaiming | `.earlyExitUnlock` → `.earlyExitPending` | Yes | Timer keeps running through both; completion wins. |
| "Take My Tithe" confirm | `.earlyExitConfirm`; `deferredEarlyExitSession` | Yes | Completes instead of charging past the end. |
| Receipt / obligation on Home | `.earlyExit` → `.idle` immediately under the flag; `.confirmed` later | **Timing-dependent** | Home refreshes on `.confirmed` (must-fix 17); handed to the money slice. |
| Fitness settle screen | `.fitnessExitDecision`; App Group pair; `fitnessProgressRevision` | In-process yes; **not across a kill** | FD-140(a). Repeat-break classification FD-139(b). |
| Earn-back lock ("Move to unlock now") | `.fitnessConsequenceActive`; `FitnessState.tracking`; flag `false` | **No** | Not persisted (ENG1-03); Home reads idle when hidden (ENG1-01); extensions read no session (ENG1-04); shield copy reads "In session" with no progress (ENG1-07). |
| "Cleared." / "Carried." | `.fitnessConsequenceCompleted/Expired` via `.onChange(fitnessState)` | Yes, in-process | Never reached if the lock's phase was destroyed first (ENG1-01) or the process died (ENG1-03). |
| Home idle / "Start reclaiming" | `HomeState.idle` ← `!isRunningFocusSession` | **No** during the lock | ENG1-01. |
| Scheduled block running, app open | adopted `.active(source: .scheduled)`, owner rewritten | Yes | FD-119. |
| Scheduled block running, app closed | extension-owned store, `deferredScheduleID` | Yes, OS-bounded | End depends on ENG1-09 if the app was foregrounded mid-block without adopting. |
| OS shield "Reclaiming / Until 2:00 PM." | `ShieldCopy.showsForeignCopy(!isActive ∧ foreign owner)` | Yes | Calendar owner has no end to name (recorded). |
| OS shield "In session" | `isActive ∨ owner not foreign` | **Wrong in the lock** | ENG1-07. |
| Screen Time gate cover | `!isAuthorized ∨ revoked` (polled) | Yes for the cover | Re-grant leaves the session unprotected (ENG1-05). |
| Calendar session | `.active(source: .calendar)` | Yes | Restarts after a paid exit (ENG1-02). |
| "Session complete" banner | `fireSessionComplete()` in-process | **No** when suspended | ENG1-08. |

---

## Needs Verification (suspicious, unproven)

1. **iOS clears an app's `ManagedSettingsStore` when Family Controls authorization is revoked.**
   Expected; if false, ENG1-05 is P2 and the re-apply is still harmless.
2. **`HKStatisticsQuery` error semantics** for (a) a read-denied type and (b) zero matching samples.
   ENG1-06 hinges on both. Device walk, three members.
3. **`DeviceActivityCenter.startMonitoring` replacing a REPEATING activity mid-interval** still
   delivers the current interval's `intervalDidEnd` (and whether it re-fires `intervalDidStart`).
   ENG1-09.
4. **`intervalDidStart` delivery for a one-shot interval whose start equals "now"**
   (`ShieldEnforcementService.makeSchedule`). Owner-key and `blockingConfirmed` writes depend on it;
   nothing enforcement-critical does.
5. **Year-1 `Date` round trip across time zones** yields LMT-offset minutes (ENG1-10). Pure test.
6. **`Calendar.current.dateInterval(of: .weekOfYear)`** first weekday per locale vs the "Monday"
   documented for `weeklyBreakCountResetDate`. Cosmetic unless a break lands on a Sunday.

---

## Handed to another slice (one line each)

- Money/backend: `returnToIdle()` at money `.earlyExit` under the flag removes
  `consequenceTriggeredSessionId` while `trigger` runs unawaited (`SessionService.swift:613,1552`,
  `ConsequenceService.swift:127-128`); the obligation gate is what currently stops a new start.
- Concurrency: `HealthKitService` is `ObservableObject` without `@MainActor`; `@Published` writes go
  through `MainActor.run` but `hasFulfilledFitnessGoal` reads them from the polling tick.
- Persistence: the App Group `SessionStore` blob is canonical and the SwiftData `FocusSession` a
  mirror written only on terminal phases (`TitheApp.swift:1302-1329`); partial-decode of the blob is
  undetectable (`EarlyExitLookup` doc, `:1432-1435`).
- Security/privacy: `ShieldConfigurationProvider.recordAttempt` stores localized app display names in
  the App Group (`:217-222`); `HealthKitService.fetchWorkoutsThisWeek` reads a week of workouts with
  activity type and calories to compute today's count (`:463-492`).
- Observability: the shield-restore-failed and foreign-clear breadcrumbs exist; nothing records WHY a
  lock ended or that ENG1-01's sweep lifted it — `TitheLog.session.notice` at `ForeignShieldService.lift`
  is the only trace.
- Performance: `reRegisterAll` calls `startMonitoring` and rewrites six keys per schedule on every
  foreground (`ScheduleService.swift:94-164`).
