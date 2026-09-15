# Proposal: the habits shield hold (Part 2 plan 8, Task 3 — FD-56)

**Status: NOT APPLIED.** Staged as a proposal only. Three separate gates put it here and any
one of them alone would be enough:

1. **The session engine is consequence-execution logic.** `CLAUDE.md`'s Engineering Method:
   "Dwolla / Plaid / StoreKit / settlement / consequence-execution logic is NEVER changed
   autonomously — findings are staged as proposals; the founder converts them with an explicit
   approval." Holding shields up past a session's scheduled end, and deciding whether that hold
   ends in `completeNaturally()` or in `requestEarlyExit()` (which routes to the money gate), is
   exactly that.
2. **Plan 8's own constraint.** The plan forbids any edit to `SessionService.swift`,
   `SessionPhase.swift`, `ShieldEnforcementService.swift`, the two extensions, or
   `RedesignTerminalFlow.swift` on this lane. Tasks 0, 1 and 2 touched none of them; neither
   does this file.
3. **FD-17's migration is not landed.** The hold's trigger condition reads
   `HabitsService.isBound()`, which is hard-false behind `isBindingSchemaLive`
   (`Tithe/Services/HabitsService.swift:125`) until the V4→V5 lockstep migration ships. Until
   then the branch below can never be true in production, so converting it early would add an
   unreachable phase to six exhaustive switches for nothing.

**Branch head:** not cut as a patch branch. The engine hunks are small and each one is pinned to
a named line below; a `git apply`-able patch would not tell a reviewer anything this file plus
the six cited call sites do not. If the founder wants a patch before conversion, say so and one
is cut from `redesign-2026-09` at this plan's HEAD.

**Review:** none run — no code exists to review. Every symbol named below is shipped and
unchanged today, and each is exercised by its own existing suite
(`SessionServiceTests`, `CoreLoopPhaseTests`, `HabitsServiceTests`,
`RedesignHabitsFlowPinTests`) — the suites are named from the test target as it stands at
`0295eaf`; the hold itself has no test because it has no code.

**Correction carried from ecosystem pass 1 (S4), R-19.** An earlier sketch of this proposal
assumed a session-name key and a schema label the hold screen would read. There is neither. The
hold's arms read the habit rows from `RedesignHabitsWrites.activeHabits(in:)` — the same call
Task 1's flow already makes — and the outstanding count from the same rows. Nothing new is
persisted for the hold except the phase's own associated `Date`.

---

## What the shield hold would do

Today a bound member's session ends the way an unbound member's does: `tick(scheduledEnd:)`
reaches zero and calls `completeNaturally()`, which clears shields immediately
(`SessionService.swift:1532-1539`). `WORTHY_HABITS.md §6` describes a different ending for a
member who has bound their habits to the shield: when the clock reaches zero with habits still
unmarked for today, **the shield does not lift yet**. The member sees their habit rows, marks
what they have actually done, and lifts the shield themselves. The hold is **bounded** — FD-5 is
ruled at **10 minutes** ("Habits hold BOUNDED at 10 minutes, lifts on its own, no obligation at
ceiling", `.planning/FOUNDER-OPEN-DECISIONS.md:119`) — and at the ceiling the shield lifts on its
own with no consequence of any kind. A hold that ends is not a failure and costs nothing.

Three screens already exist for it, drawn and captured on this lane, fixture-only:

| node | screen arm | what it draws |
|---|---|---|
| `habHold` | `RedesignHabitsScreen(screen: .hold(marked: .some))` | the rows, the count, a GATED "Lift the shield", and a live "End now instead" |
| `habHoldClear` | `RedesignHabitsScreen(screen: .hold(marked: .all))` | the same screen with every row marked and the CTA live |
| `habLifted` | `RedesignHabitsScreen(screen: .lifted)` | the hero figure, "The shield lifts.", Done |

`RedesignHabitsScreen.Copy.holdCta` = "Lift the shield"
(`Tithe/Screens/Redesign/HabitsScreens.swift:1544`), `Copy.endNow` = "End now instead" (`:1545`),
`Copy.liftedHeadline` = "The shield lifts." (`:1550`). The gate is
`RedesignHabitsScreen.holdCtaIsGated(_:)` (`:889-891`), already pinned. Every string is founder
-reviewed and reproduced verbatim; this proposal changes none of them.

What is missing is only the **arming**: nothing in the app can ever put the member on those three
screens, because `SessionPhase` has no case for "the clock is done and the shield is held".

## The exact shipped calls it would make

### 1. The phase — `SessionPhase.bindingHold(until: Date)`

`Tithe/Models/SessionPhase.swift:9-56` is the enum. A new case would sit after
`.fitnessConsequenceExpired`:

```swift
/// The clock reached zero on a session whose member has BOUND their habits to
/// the shield (`HabitsService.isBound()`), with at least one habit unmarked for
/// today. Shields stay up; nothing has been charged and nothing will be. `until`
/// is the ceiling — FD-5, ruled at 10 minutes — at which the app's own tick calls
/// `completeNaturally()` whether or not the member marked anything. NOT terminal
/// and NOT a consequence.
case bindingHold(until: Date)
```

**Six exhaustive switches, not three, must be answered.** The brief named three; the code has
six, every one written with no `default:` precisely so that a new case fails to compile rather
than silently defaulting. This is the proposal's single largest correction to its own brief, and
it is a feature of the design, not an obstacle:

| property | line | proposed value | why |
|---|---|---|---|
| `isActive` | `:73` | **true** | shields are up; the member's apps are blocked. Same classification `.earlyExitUnlock` takes. |
| `isRunningFocusSession` | `:98` | **false** | the session clock has expired. Anything asking "should I resume/complete the timer?" must say no — this is the property added for audit P0-3 and getting it wrong is what orphaned the earn-back handoff once. Notably this also makes `requestEarlyExit()` refuse (`:747`), which is why the hold needs its own exit call — see §4. |
| `shieldsUp` | `:140` | **true** | the OS-facing truth. |
| `carriesLiveActivity` | `:174` | **founder decision, recommended false** | a product/exposure call, not a shields call. `.fitnessConsequenceActive` is `false` today on the stated reasoning that "the consequence window is an in-app moment". The hold is the same shape. Surfacing a held shield on the Lock Screen is a real product change; recommended `false`, named here rather than assumed. |
| `isTerminal` | `:190` | **false** | nothing has ended. `.completed` follows the hold. |
| `isExitChainGate` | `:216` | **false** | the hold is not a money gate; it presents through Home's terminal cover, not `TitheApp`'s unified exit cover. |

`CoreLoopPhaseTests` pins these as full tables and would gain a row per property.

### 2. The trigger — one branch in `tick(scheduledEnd:)`

`SessionService.swift:1509-1515` today, in full:

```swift
private func tick(scheduledEnd: Date) {
    let remaining = max(0, Int(scheduledEnd.timeIntervalSinceNow))
    remainingSeconds = remaining
    if remaining <= 0 {
        completeNaturally()
    }
}
```

Proposed (sketch, not applied):

```swift
private func tick(scheduledEnd: Date) {
    let remaining = max(0, Int(scheduledEnd.timeIntervalSinceNow))
    remainingSeconds = remaining
    guard remaining <= 0 else { return }
    if case .bindingHold(let until) = phase {
        if Date() >= until { completeNaturally() }     // FD-5's ceiling, app-side
        return
    }
    if let binding = habitsBinding, binding.isBound, binding.unmarkedTodayCount > 0 {
        phase = .bindingHold(until: scheduledEnd.addingTimeInterval(Self.bindingHoldSeconds))
        return                                          // shields NOT cleared
    }
    completeNaturally()
}
```

with `static let bindingHoldSeconds: TimeInterval = 600` (FD-5's ten minutes, one named constant
so the number has one home and a test can read it).

**The timer must keep running through the hold.** `completeNaturally()` calls `stopTimer()`
(`:1537`); the hold path does not, so the same per-second `Timer.publish` that ticked the session
down is what reaches the ceiling. `startTimer(scheduledEnd:)` (`:1492-1500`) captures
`scheduledEnd` in the sink, so the ceiling comparison has to come off the phase's own `until`,
not off a recomputed `scheduledEnd` — that is why the branch reads `if case .bindingHold(let
until) = phase` rather than adding to the `remaining <= 0` arithmetic.

### 3. The injected reading — `HabitsBindingReading`

`SessionService` must not import `HabitsService`. `HabitsService` is a SwiftData-backed
`ObservableObject` that holds a `ModelContext`; the session engine holds none and reaching for
one would put a fetch — and, while `isBindingSchemaLive` is false, a *fatal* fetch against a
SchemaV4 container (`HabitsService.swift:104-124`) — inside the timer tick. A one-method protocol
instead:

```swift
/// The two facts the session engine needs about the member's habits, and nothing else.
/// Injected so the engine never imports HabitsService, never holds a ModelContext, and
/// never fetches inside a timer tick.
protocol HabitsBindingReading: AnyObject {
    var isBound: Bool { get }
    var unmarkedTodayCount: Int { get }
}
```

`HabitsService` conforms with no new logic — both members already exist as methods,
`isBound()` at `Services/HabitsService.swift:133-138` and `unmarkedTodayCount()` at `:80`. The
conformance is two computed properties forwarding to them. `SessionService` gains
`weak var habitsBinding: HabitsBindingReading?`, set once in `TitheApp` where `habitsSvc` is
already configured. A nil binding (tests, previews, any composition that does not wire it) reads
as "not bound" and the hold never arms — the same fail-safe shape `communityService` already has
on this class.

**Snapshot, not a live read.** Both facts should be read ONCE at the moment the clock hits zero
and stored on the phase's own arming, rather than re-read every tick: the count changes as the
member marks rows on the hold screen, and re-reading it per second would be a SwiftData fetch per
second for the duration of the hold. The `unmarkedTodayCount > 0` test is only ever asked once,
at arming; after that the hold screen reads its own rows (§5) and the lift is a member tap, not a
poll.

### 4. The ceiling, twice — the app's tick AND the extension's own interval

This is the part that is easy to get wrong, and it is why FD-5's number has to be brought into
`ShieldEnforcementService` as well as into the tick.

The app's timer does not run when the app is not running. If the member backgrounds the app (or
the device sleeps, or the app is killed) during a hold, `tick` stops firing and nothing app-side
reaches the ceiling — the shields would stay up indefinitely. The shipped belt-and-suspenders for
exactly this is `DeviceActivityCenter`: `startMonitoring(durationMinutes:)`
(`ShieldEnforcementService.swift:74-82`) registers a one-shot schedule via `makeSchedule`
(`:123-136`), and the extension's own `intervalDidEnd` clears the shields from outside the app.

So a **bound** session registers its schedule ten minutes long:

```swift
// SessionService.startSession, :391 today:
shieldService.startMonitoring(durationMinutes: durationMinutes)

// proposed:
let registered = (habitsBinding?.isBound == true)
    ? durationMinutes + Int(Self.bindingHoldSeconds / 60)
    : durationMinutes
shieldService.startMonitoring(durationMinutes: registered)
```

`makeSchedule` itself does not change — it already takes minutes and builds a one-shot schedule
from full date components; the bound session simply hands it a bigger number. The two ceilings
then agree by construction: the extension's `intervalDidEnd` fires at `start + duration + 10min`,
and the app's tick calls `completeNaturally()` at the same instant off `until`. Whichever runs
first, the shields come down at FD-5's ten minutes and no obligation is created.

**Two consequences of this that a converting session must handle, named rather than waved past:**

- **An unbound session's shields would otherwise come down ten minutes late.** The extension's
  interval is the OUTER bound; `completeNaturally()` calls `shieldService.clearShields()`
  (`:1534`), which calls `stopMonitoring()` and releases `shieldOwnerActivity` (`:51-65`). For an
  unbound session nothing changes at all — it registers `durationMinutes` exactly as today. For a
  bound session that lifts EARLY (the member marks everything at minute two of the hold),
  `completeNaturally()`'s `clearShields()` stops the still-pending eight-minute interval, which
  is the behaviour that already protects every early exit today.
- **`reapplyShields` and the resume path** (`:877`, `:1441`) both call
  `startMonitoring(durationMinutes: remainingMinutes)`. A converting session must decide whether
  a bound session's resume re-registers with the hold's ten minutes added. It probably should,
  for the same background reason; it is called out here because getting it wrong is silent.

### 5. The arms — `RedesignTerminalFlow`

`Tithe/Screens/Redesign/Integration/RedesignTerminalFlow.swift:21-45` switches on
`sessionService.phase` with no `default:`; `.bindingHold` would need an arm, and `.completed`
would need to know it came from one:

```swift
case .bindingHold:
    RedesignHabitsFlow(
        entry: .hold,                                  // Task 1's flow, live rows
        endNowAction: { sessionService.endBindingHold(liftingShield: false) }
    )
```

The rows come from `RedesignHabitsWrites.activeHabits(in: context)` — the flow already fetches
exactly this (`RedesignHabitsFlow.swift`, Task 1) — and `marked` is derived from them the same
way the habits view derives its count: `.all` when nothing is unmarked, `.some` otherwise. The
hold screen's own marks go through `RedesignHabitsWrites.toggleTodayMark(habitID:in:)`,
unchanged, so marking on the hold screen and marking on the habits view are the same write.

Two actions:

- **"Lift the shield"** (`Copy.holdCta`) is gated by the shipped `holdCtaIsGated(_:)` until
  every row is marked; live, it calls the engine's natural completion. It must NOT call
  `requestEarlyExit()` — the member did the thing; nothing is owed.
- **"End now instead"** (`Copy.endNow`) is always live and runs the ORDINARY early exit, which
  is what the screen's own comment already says it does (`HabitsScreens.swift:885-887`: "always
  available, and it runs the ORDINARY early exit. Ending this way is not a failure and costs
  nothing beyond the terms the member already set.").

Both need an engine entry point, because **`requestEarlyExit()` will refuse from this phase**:
it guards on `phase.isRunningFocusSession` (`:747`), which the table in §1 sets `false` for
`.bindingHold`. That guard is correct and must not be loosened — it is the audit P0-3 companion
fix that stopped "Take My Tithe" being live during the fitness earn-back lock. So:

```swift
/// The two ways a binding hold ends by the member's own hand. Legal ONLY from
/// `.bindingHold` — the same shape as `requestEarlyExit`'s own guard, and for
/// the same reason.
func endBindingHold(liftingShield: Bool) {
    guard case .bindingHold = phase else { return }
    if liftingShield {
        completeNaturally()
    } else {
        phase = .earlyExitPending          // the ordinary chain, from here on unchanged
    }
}
```

Setting `.earlyExitPending` directly rather than routing through `requestEarlyExit()` is the
narrower change: it reuses the whole shipped exit chain from Gate 2 onward without weakening the
guard that protects the fitness lock. **Whether an "End now instead" from a hold should charge
the member's Tithe at all is a founder question, not an engineering one** — the screen's comment
says it "costs nothing beyond the terms the member already set", which reads as "the ordinary
early exit, with the ordinary consequence", but a member who reclaimed their entire session and
merely declined to mark a habit is in a different position from one who quit at minute three.
This is the proposal's one genuinely open product question and it is flagged, not decided.

**The lifted screen.** After `completeNaturally()` the phase is `.completed`, which
`RedesignTerminalFlow` already arms as `SessionCompleteScreen` (`:22-26`). A hold that lifted
should instead show `habLifted`:

```swift
case .completed:
    if sessionService.lastSessionEndedFromBindingHold {
        RedesignHabitsScreen(
            screen: .lifted,
            liftedFigure: RedesignSessionLoopMapping.durationLabel(
                seconds: sessionService.lastSessionDurationSeconds),
            primaryAction: { sessionService.returnToIdle() }
        )
    } else {
        SessionCompleteScreen(…)           // unchanged
    }
```

`RedesignSessionLoopMapping.durationLabel(seconds:)` is the shipped call `SessionCompleteScreen`
already uses at `:23`, and `lastSessionDurationSeconds` is set BEFORE the phase transition
(`SessionService.swift:1539`, with that comment on the line), so the figure is correct by the
time the arm reads it. `RedesignHabitsScreen.Copy.liftedFigure` is the fixture literal "2h 30m"
(`:1548`) and would become a parameter with that literal as its default, exactly as every other
Habits figure did in Task 0 — so the fixture route stays byte-identical.

`lastSessionEndedFromBindingHold` is one new `@Published Bool` on `SessionService`, set in
`completeNaturally()` from whether the phase being left was `.bindingHold`, cleared in
`startSession`. It is a presentation flag, not session state, and deliberately does not persist
across a kill — a relaunch into `.completed` shows the ordinary complete screen, which is the
safe direction.

## The apply sites

Six hunks, all named above, none of them large:

| # | file | site | change |
|---|---|---|---|
| 1 | `Tithe/Models/SessionPhase.swift` | `:9-56` + six switches at `:73`, `:98`, `:140`, `:174`, `:190`, `:216` | one case, six classifications |
| 2 | `Tithe/Services/SessionService.swift` | `tick(scheduledEnd:)` `:1509-1515` | the hold branch and the ceiling check |
| 3 | `Tithe/Services/SessionService.swift` | `startSession` `:391` | register the bound schedule ten minutes longer |
| 4 | `Tithe/Services/SessionService.swift` | new members | `habitsBinding`, `bindingHoldSeconds`, `endBindingHold(liftingShield:)`, `lastSessionEndedFromBindingHold` |
| 5 | `Tithe/Services/HabitsService.swift` | conformance | `: HabitsBindingReading`, two forwarding properties, no new logic |
| 6 | `Tithe/Screens/Redesign/Integration/RedesignTerminalFlow.swift` | `:21-45` | the `.bindingHold` arm and the `.completed` fork |

`ShieldEnforcementService.swift` itself is **unchanged** — hunk 3 passes it a different number
through its existing signature. `HabitsScreens.swift` gains one parameter (`liftedFigure`) with
the fixture literal as its default. `RedesignHabitsWrites` is unchanged.

### The pins the conversion would carry

- `CoreLoopPhaseTests` — six new table rows, one per property in §1's table. Named mutant:
  classifying `.bindingHold` as `isRunningFocusSession == true` would let `requestEarlyExit()`
  fire from a hold and re-open the exact P0-3 hole; the table row kills it.
- A `SessionServiceTests` case driving `simulateTick(scheduledEnd:)` (the shipped test seam,
  `:1525-1527`) past zero with a stub `HabitsBindingReading` reporting `isBound == true,
  unmarkedTodayCount == 2`, asserting the phase is `.bindingHold` and that
  `ManagedSettingsStore` was NOT cleared. Named mutant: dropping `return` after the phase
  assignment falls through to `completeNaturally()` and clears the shields in the same tick.
- A second case ticking past `until`, asserting `.completed`. Named mutant: comparing against
  `scheduledEnd` instead of `until` lifts the shield instantly.
- A pin that `startSession` registers `durationMinutes + 10` when bound and `durationMinutes`
  exactly when not. Named mutant: adding the ten minutes unconditionally extends every unbound
  member's monitoring window by ten minutes.
- A `RedesignHabitsFlowPinTests` pin that the `.bindingHold` arm's "Lift the shield" reaches
  `completeNaturally()` and "End now instead" reaches `endBindingHold(liftingShield: false)`,
  and that neither reaches a consequence mutator directly.

### The `habHold` re-measurement (CONF-20)

`habHold`'s reference carries the FD-5 line, and Task 0's fix round re-attributed its residual
diff to set-width drift rather than to a missing line (ledger, Task 0 re-review). The reference
is current as corrected 2026-09-14. A conversion that changes the hold's live content must
re-measure `habHold` and `habHoldClear` against those references on the LIVE route, not only the
fixture route — the fixture route is byte-identical by construction and would prove nothing.

## What is NOT proposed here

- **No change to `ShieldEnforcementService`**, `ShieldActionExtension`, `ShieldConfigExtension`,
  `ConsequenceService`, `SettlementService`, `ConsequenceStore`, `FitnessDebtManager`, or any
  money file. Every call named above is an existing entry point called by name.
- **No flip of `isBindingSchemaLive`.** That flag flips only in the commit that migrates
  `ModelContainerLoader.swift`'s three `Schema(versionedSchema:)` sites, the Crashlytics
  breadcrumb, and the seventeen other `SchemaV4.UserProfile` production call sites in lockstep
  (FD-17; `HabitsService.swift:104-124` states the whole list). Until that lands, everything in
  this proposal is dead code by construction — which is a reason to convert it WITH the
  migration, not before it.
- **No `habBind` wiring.** Nothing in the shipped app sets `habitsBound = true`;
  `HabitsService.setBound(_:)` exists and is also inert behind the same flag. The hold has no
  member who can reach it until binding can be chosen, which is the same gate.
- **No ruling on the money question in §5** (whether "End now instead" from a hold charges the
  Tithe). Flagged as the proposal's open product question.
- **No ruling on `carriesLiveActivity`.** Recommended `false` with the reasoning; the founder's
  call.
- **No recovery UI for a kill mid-hold.** A relaunch reconciles through the shipped path
  (`SessionService.swift:717-722`), which knows nothing about `.bindingHold` and would resolve to
  whatever the persisted target implies; the extension's interval is what actually protects the
  ceiling in that case. What the member SEES on that relaunch is a design question this proposal
  does not answer.

## To convert

1. **Rule the two open questions**: does "End now instead" from a hold carry the ordinary money
   consequence, and does a hold carry a Live Activity.
2. **Land FD-17's V4→V5 migration** and flip `isBindingSchemaLive` in that same commit. Nothing
   below is reachable until this is done.
3. **Wire `habBind`** so a member can bind at all (plan 8 drew and reached the screen; nothing
   sets the flag).
4. **Implement hunks 1 to 6** with the five pins above, in one commit, on its own branch — the
   engine is a one-writer surface.
5. **Full suite, floor bump, ship check**, then re-measure `habHold` / `habHoldClear` /
   `habLifted` on the LIVE route (CONF-20), same pattern as the paywall and link-accounts
   bridges.

---

*Written 2026-09-15 (plan 8 Task 3, ruling R-19) against `redesign-2026-09` at `0295eaf`. Every
line number above was read from the tree at that commit.*
