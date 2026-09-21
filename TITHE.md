# Tithe — what this app is

**This file is canonical.** Where it disagrees with anything in `.planning/`, a task
title, an agent charter, or a prior session's notes, this file wins. Everything else is
history or working material.

Every claim below cites the file that implements it. Nothing here was taken from another
document. Last verified against source: **2026-07-31**, commit `78916a8`.

---

## The mechanism

A member picks a set of apps, a block of time, and a dollar rate. During the block those
apps are shielded at the OS level (Apple Family Controls). If they break the block early,
the rate is **not forfeited to Tithe or to a stranger** — it moves to a destination the
member chose in advance: their own savings, a charity they picked, or it is earned back
through physical movement.

**Tithe never takes custody of that money and takes no cut of it. Revenue is the
subscription, only.**

The second half of that paragraph is the load-bearing design decision. It is what makes
Tithe different from every other commitment-device app, and it is the thing to lead with.

---

## The three destinations

`TitheMethod` — [OnboardingState.swift:38](Tithe/OnboardingState.swift#L38)

| Method | Member-facing | Consequence | Launch status |
|---|---|---|---|
| `.future` | "Your Future" | Moves to the member's **own** savings account | **Dark at launch** — rail blocked, see below *(CORRECTED 2026-09-19, see below)* |
| `.cause` | "A Worthy Cause" | Donation to a charity they chose, via Every.org | **Live** |
| `.wellbeing` | "Your Wellbeing" | **No money moves.** The unmet fitness goal carries forward | **Live** |

**Savings is dark** because the ACH rail is blocked, not because the feature is unbuilt —
Dwolla was acquired by NMI in May 2026 and onboarding was disrupted (task #92). The
replacement is member-executed self-transfer with Plaid verification: the member moves
their own money and Tithe verifies it happened. That UI does not exist yet, so any copy
describing how savings settles is currently unwritten by design.

> **CORRECTED 2026-09-19 (Release-flag plan Task 4 close-out).** The two paragraphs above are
> **false against code as of today** and are kept, not deleted, so the correction is visible.
> Since the register §T addenda of 2026-09-18/19, all three of the following independently make
> Future a live, built, member-executed money path, not a "does not exist yet" UI:
> 1. **The redesign — which offers Future as one of three equal paths — is now what Release
>    ships.** `REDESIGN_ENABLED` is defined at the project level in BOTH the Debug and Release
>    configurations (`Tithe.xcodeproj/project.pbxproj:3238,3294`), landed `e5e2b66` (register §T
>    addendum 2/3). `ForkScreen.swift`'s `pathCells` (`:109-121`) iterates
>    `RedesignOnboardingPath.allCases` and offers Future, Fitness, Philanthropy in that order,
>    unconditionally — there is no `savingsEnabled` read anywhere in `ForkScreen.swift` or
>    `RedesignSetupFlow.swift` (verified by `grep -rn "savingsEnabled" Tithe/`, which returns only
>    `LaunchConfigService.swift` and `Screen6_Redirect.swift:35,280`).
> 2. **The self-transfer UI this section said "does not exist yet" is built and wired live.**
>    `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift`'s `.linkAccounts`
>    and `.paywall` cases render their live bridges (`liveLinkAccountsFlow`, `livePaywall`)
>    unconditionally outside `#if DEBUG` (`:141-162`, `:177-191`) — the link v3 (`8957178`) and
>    paywall v2 (`63e8232`) proposals were converted same-day, founder verbatim "D-R1 a, convert
>    link v3, paywall v2, settings re-link" (register §T addendum 2). A member who exits early on
>    Future sees `RedesignFulfillFlow`'s "I've made the transfer" claim
>    (`RedesignFulfillFlow.swift:94-111`) and an `.owed` `ConsequenceRecord`
>    (`ConsequenceService.swift:191-207`), then `WitnessCheckService` (`Tithe/Services/WitnessCheckService.swift`)
>    checks it against the member's own linked-account transactions.
> 3. **The witness rule this money path depends on has changed since it was last verified.**
>    `backend/functions/witnessRule.js` now matches by CALENDAR DAY with one day of grace before
>    the exit (`GRACE_DAYS = 1`, `:48`; `WINDOW_DAYS = 7`, `:29`; the calendar-day comparison at
>    `:88-89`) — converted from the founder's verbatim "FD-123 a yes, b yes, c yes" (register §T
>    addendum 5), commit `b82c614`. Once the 7-day window has passed, `ObligationPolicy.canAttest`
>    (`Tithe/Services/ObligationPolicy.swift:104`) lets the member confirm on their word instead of
>    being permanently stuck (`47f6f83`, FD-123(b)).
>
> **Also new in Release as of this flip:** the app-wide Dynamic Type ceiling is the system default
> size, not an enlarged one. `TitheApp.swift:1321` reads `.dynamicTypeSize(...DynamicTypeSize.large)`
> — founder ruling 2026-09-19, verbatim "i want to cap text at 100%. this is way too large"
> (`TitheApp.swift:1314-1316`), superseding the 2026-07-19 `.accessibility1` (~135%) ceiling after
> the redesign's path screen headline was found overprinting the status bar at that size
> (FD-124(b)). A member who relies on iOS's larger text sizes gets default-size text in Tithe;
> VoiceOver, contrast and motion accommodations are unaffected.
>
> **What is still true, stated plainly:** `savingsEnabled` still gates the SHIPPED (pre-redesign)
> chooser only (`Screen6_Redirect.swift:35,280`) — it has no effect on the redesign choosers, which
> is a still-open item (see `FOUNDER-OPEN-DECISIONS.md`'s new "Carried from the Release-flag plan"
> row). Plaid is still sandbox in the backend deploy that is live today; the witness-rule fixes
> above are in source but **NOT DEPLOYED** (§T addendum 5/8) — until the founder's deploy, a
> same-day transfer is still expected to answer no match on the deployed server, though the app
> itself works against either server. And the App Store build has never been walked past sign-in
> (`.planning/redesign/release-flag-walk/`), so none of this has been seen end to end on hardware.

**Charity resolves during the session**, not over days. The deep link opens
`every.org/{slug}` ([DonationService.swift:81](Tithe/Services/DonationService.swift#L81)) and
`ConsequenceService` records the obligation as `.owed` if the member does not finish inside
five minutes (`donationTimeoutInterval = 300`,
[ConsequenceService.swift:71](Tithe/Services/ConsequenceService.swift#L71)).

**Wellbeing never reaches the money exit screen.** It routes through
`FitnessExitDecisionView`, where the remaining goal is spread over the next
**two days** and the member's apps stay shielded each day until they meet the elevated
target. No dollars are involved on this path.

> **CORRECTED 2026-09-21 (found while checking the App Store description, P-63).** The clause
> above, "the member's apps stay shielded each day until they meet the elevated target", is
> **false against code** and is kept so the correction is visible. Carrying the gap forward does
> not shield anything. `SessionService.chooseFitnessDebt()`
> ([SessionService.swift:1265](Tithe/Services/SessionService.swift#L1265)) saves a `FitnessDebt`
> record (`:1339`) and ends at `phase = .earlyExit` (`:1362`), with the shields already lifted by
> the exit gate (`:1368`, "shields that `confirmEarlyExit` lifted"). No file that applies a shield
> reads `FitnessDebt`, and neither shield extension references it
> (`grep -rln FitnessDebt Tithe DeviceActivityMonitorExtension ShieldConfigExtension ShieldActionExtension`).
> What the carried record does: it closes as settled once Health shows the remaining gap delivered
> since the most recent break (`settleDeliveredFitnessDebtIfNeeded`, `:1820-1844`, R10); it raises
> the Home alert at day 7 (`FitnessDebt.alertThresholdDays`,
> [FitnessDebt.swift:296](Tithe/Models/FitnessDebt.swift#L296)); and it closes as lapsed at day 14
> (`ceilingDays`, `:302`). The apps stay shielded ONLY on the other choice, "Move to unlock now"
> (the earn-back lock), and only until that goal is met. *Not checked:* whether an open carried
> record changes the goal of the member's NEXT Fitness session.

The day count is `FitnessDebt.carryForwardDays = 2`
([FitnessDebt.swift](Tithe/Models/FitnessDebt.swift)) — **founder ruling 2026-07-31**,
changed from three. It sets both the length of the window and the height of the daily bar,
since the elevated goal is `originalGoal + deficit / carryForwardDays`. At a 6,000-step
deficit on a 10,000-step goal that is 13,000/day for two days, where three days had been
12,000/day. Fewer days is a harder day but less total work.

Every day-count and divisor in the app derives from that one constant, and
`testCarryForwardDaysIsTwo_founderRuling` fails if it is edited — the number is a founder
decision, not an implementation detail.

---

## The numbers, as implemented

| Thing | Value | Source |
|---|---|---|
| Tithe amount range | **$10 – $200** (corrected 2026-09-07: this row read "$10 – $100" against `OnboardingStore.swift:10`; the code sets `TitheAmountPolicy.floor = 10`, `cap = 200` per founder ruling F2a, 2026-08-13) | [OnboardingStore.swift:26-27](Tithe/Services/OnboardingStore.swift#L26) |
| Free trial | **14 days** | [SubscriptionService.swift:65](Tithe/Services/SubscriptionService.swift#L65) |
| Products | monthly + annual | [SubscriptionService.swift:60](Tithe/Services/SubscriptionService.swift#L60) |
| Fitness goals | steps 8,000–30,000 · active minutes 30–180 | [OnboardingStore.swift:16](Tithe/Services/OnboardingStore.swift#L16) |
| Navigation | 5 tabs: Dashboard · Schedule · Clarity · Community · Profile | [TitheApp.swift:374](Tithe/TitheApp.swift#L374) |

> The live root is Gate 4 of the boot chain at
> [TitheApp.swift:374-433](Tithe/TitheApp.swift#L374). A second, complete 5-tab `TabView`
> used to sit in `Tithe/RedesignRootTabView.swift` and read like the source of truth despite
> never being constructed — **deleted 2026-07-31** (commit `0b07311` holds the last version).
> There is now exactly one tab bar in the codebase.

---

## What Tithe does *not* do

These get misremembered repeatedly. All four are verified false in the shipped code.

1. **It does not terminate subscriptions.** The "3 strikes" mechanic counts one thing only:
   turning Screen Time permission *off while a session is running*
   ([FocusAuthorizationService.swift:121](Tithe/Services/FocusAuthorizationService.swift#L121)).
   Three in a single session revokes app access until the member re-grants the permission.
   Fully recoverable, strikes reset every session, no StoreKit call is made, nothing is
   cancelled or refunded.

   **This IS disclosed in-app**, accurately, at
   [Screen7_FamilyControlsPriming.swift:39](Tithe/Screens/Screen7_FamilyControlsPriming.swift#L39):
   *"Revoking this permission during an active session counts as a strike. After three
   strikes, your Tithe membership is revoked."* Do not conclude otherwise from a CopyBank
   search — that string is a literal in the view, not a CopyBank entry, and searching
   CopyBank + terms + privacy returns nothing. Two open gaps, neither of which is a
   missing disclosure: the sheet does not mention that revocation is recoverable, and the
   counsel pack calls it "subscription termination" (task #110).

   *(Separately, the label on [EarlyExitDecisionView.swift:54](Tithe/Views/EarlyExitDecisionView.swift#L54)
   says "Exit N of 3", which misdescribes what is counted — known defect, task #111.)*
2. **It does not take a cut.** Not of the tithe, not of the donation. Subscription only.
3. **It does not hold member funds.** The savings path is me-to-me; Tithe is never a party.
4. **There is no streak counter**, in any form — settled decision, task #95.

---

## Weekly scheduled blocks (added 2026-09-18, verified against `HEAD` at commit `10dd7dc` plus this
session's close-out; the rest of this file is still dated 2026-07-31 above)

A member can set a recurring weekly time block (`ScheduleEditorView`, `SchemaV4.FocusSchedule`,
[SchemaV4.swift:170-192](Tithe/Models/SchemaV4.swift#L170)) instead of, or alongside, starting a
session by hand. The block itself is enforced by an app extension, not by the main app:
`DeviceActivityMonitorExtension.intervalDidStart`
([DeviceActivityMonitorExtension.swift:34-88](DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.swift#L34))
applies the block's Family Controls shield directly to the chosen apps and writes the shield's
**ownership key**, `tithe.shield.ownerActivity`
([AppGroup.swift:234](Tithe/AppGroup.swift#L234)), to the schedule's own activity name
([DeviceActivityMonitorExtension.swift:86](DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.swift#L86)) — an
extension cannot launch its own app, so at this instant nothing in the main app has run at all.

**An in-progress block becomes a real session (FD-119, ruled 2026-09-18).** When Tithe is opened,
foregrounded, or background-refreshed while an enabled block is running and has not already been
adopted today, `ScheduleService.ingest`
([ScheduleService.swift:258](Tithe/Services/ScheduleService.swift#L258)) starts one through the
engine's one public chokepoint — `SessionService.startSession(durationMinutes:activitySelection:source: .scheduled)`,
wired as an injected closure in `TitheApp.init()`
([TitheApp.swift:254-259](Tithe/TitheApp.swift#L254)) — for the minutes remaining to the block's
end. Adoption passes no method and no amount, so the session runs on the member's own **standing
terms**, exactly as a hand-started session does; nothing about what an early exit costs is decided
by the schedule. This runs, in order, on cold launch
([TitheApp.swift:1067,1081](Tithe/TitheApp.swift#L1067)), on scene-active foreground
([TitheApp.swift:1223,1229](Tithe/TitheApp.swift#L1223)), and in the 15-minute `BGAppRefreshTask`
handler ([TitheApp.swift:382,391](Tithe/TitheApp.swift#L382)) — always after `SessionService.reconcile()`
has run and before the orphan sweep below. Once adoption succeeds, the session's own activity name
becomes the shield's owner
([ScheduleService.swift:286](Tithe/Services/ScheduleService.swift#L286)): the block's own
`intervalDidEnd` then clears nothing, and only the session's own end clears the shield.

**Dated correction, 2026-09-19 (D-B2, founder verbatim "D-B2 yes"; commit `f93db7a`).** The editor
([ScheduleEditorView.swift:25-28](Tithe/Screens/Schedules/ScheduleEditorView.swift#L25)) sets a
block's **day, time and apps only**. It formerly carried a Method picker and an Amount field per
block, but nothing ever read them — adoption above already reads no method and no amount from the
block — so those controls stated a per-block price the system never charged; they are deleted, and
a block runs on the member's standing terms exactly as stated in the paragraph above.

**Adopted at most once per local calendar day, and never with under 15 minutes left.**
`ScheduleAdoption.candidate` ([ScheduleAdoption.swift](Tithe/Models/ScheduleAdoption.swift))
excludes a block already marked consumed for today's `dayStamp`; a member who ends a session early
is never re-shielded by the same block later the same day. It also excludes a block with fewer
than `ScheduleAdoption.minimumAdoptableMinutes` (15) whole minutes left to its end
([ScheduleAdoption.swift:15-22](Tithe/Models/ScheduleAdoption.swift#L15), ruling B-14, fix wave
2026-09-18): DeviceActivity refuses to monitor an interval shorter than that
(`CalendarService.minimumIntervalSeconds`,
[CalendarService.swift:326](Tithe/Services/CalendarService.swift#L326)), and an adopted session
registers a raw now…now+N interval with the platform
(`ShieldEnforcementService.startMonitoring`) — a shorter remainder would hand shield ownership to
a session whose interval the OS never creates, and the block's own `intervalDidEnd` would then
clear nothing. A member who opens Tithe with under 15 minutes left to a block sees a bare shield
that the block's own extension-owned interval lifts on its own at the block's end, with no session
record — the same shape F-26 was about, but time-bounded by the OS rather than open-ended.

**The paid-to-leave rule has two sources, and now both can fail loudly.** Because the App Group and
the SwiftData mirror of session history can disagree during the Fitness earn-back lock,
`EarlyExitLookup.mostRecent`
([TitheApp.swift:1438](Tithe/TitheApp.swift#L1438)) returns the LATER of the SwiftData mirror's most
recent early exit and the canonical App Group `SessionStore`'s own early-exit history.
> **Corrected 2026-09-18, fix wave commit `d3395b7` (ruling B-16 / parked w1).** This paragraph
> previously read: "if either read throws, adoption treats the block as unknown and adopts nothing
> rather than guess" — true of the mirror, but not of the canonical side: `SessionStore.load()`
> swallows a decode failure and returns `[]` behind a private flag this file may not read, so an
> unreadable canonical record was indistinguishable from an empty one and read as "never paid to
> leave" (the exact gap the whole-plan review's parked item w1 named). As of this fix wave: the
> SwiftData mirror fetch still throws on a read failure
> ([TitheApp.swift:1458](Tithe/TitheApp.swift#L1458), a propagating `try`, pinned). The canonical
> read now ALSO throws — `EarlyExitLookup.canonicalReadIsSuspect`
> ([TitheApp.swift:1417-1425](Tithe/TitheApp.swift#L1417)) flags the one externally visible shape a
> decode failure leaves: the App Group's raw `tithe.session.history` blob is present and non-empty,
> but decoded to zero sessions. Either throw makes adoption treat the block as unknown and adopt
> nothing (all three call sites already sat in do/catch for this; now pinned that none of them
> spells the read `try?`, which would compile and silently turn this rule back off). What remains
> undetected: a blob that decodes PARTIALLY — some sessions read back, some silently dropped —
> leaves no signature `canonicalReadIsSuspect` can see. Recorded as a known gap, not this wave's to
> close.

**The orphan sweep and the one `mayLift` rule.** A shield that nothing currently owns — a schedule
whose interval has ended, a stale calendar owner, or no owner at all — is cleared by
`ForeignShieldService.sweep`, on cold launch
([TitheApp.swift:1092](Tithe/TitheApp.swift#L1092)) and on scene-active foreground
([TitheApp.swift:1240](Tithe/TitheApp.swift#L1240)), always after adoption and after
`reconcile()`.
> **Added 2026-09-18, fix wave (Task 5 review item 3).** The background-refresh `BGAppRefreshTask`
> handler ([TitheApp.swift:360-399](Tithe/TitheApp.swift#L360)) does NOT sweep at all — only cold
> launch and scene-active foreground call `sweep`, confirmed by `grep -n "sweep(" Tithe/TitheApp.swift`
> returning exactly those two lines. A shield an in-progress background-refresh pass finds orphaned
> is left up until the member's next launch or foreground, not cleared within that pass.

Every clear anywhere in the app, whether the sweep's or a schedule's own removal, answers to
exactly one pure rule, `ShieldOrphanPolicy.mayLift(sessionIsActiveFlag:phaseHoldsShields:)`
([ShieldOrphanPolicy.swift:67-69](Tithe/Models/ShieldOrphanPolicy.swift#L67)): a shield may be
lifted only when the engine's own `tithe.session.isActive` flag is false AND no live `SessionPhase`
holds shields (the Fitness earn-back lock holds them with the flag false, so the phase check is not
redundant). `ScheduleService.unregister` calls this same rule before it will lift a shield a
disabled or deleted schedule owns
([ScheduleService.swift:203-211](Tithe/Services/ScheduleService.swift#L203)) — a live session's
shield is never touched by either path.

**The OS shield's copy rule.** `ShieldConfigurationProvider.makeShieldConfiguration`
([ShieldConfigurationProvider.swift:157-181](ShieldConfigExtension/ShieldConfigurationProvider.swift#L157))
builds the title and subtitle from `ShieldCopy.title(isActive:ownerIsForeign:)` and
`ShieldCopy.subtitle(...)`, both keyed off `ShieldCopy.showsForeignCopy(isActive:ownerIsForeign:)`
([ShieldCopy.swift:65-79](Tithe/ShieldCopy.swift#L65)). The no-session copy ("Reclaiming" / "Until
\<time\>. Open Tithe to end early.") shows ONLY when `tithe.session.isActive` is false AND the
shield's owner key has the schedule or calendar prefix (`ShieldCopy.ownerIsForeign`, an absent
owner is deliberately false — R-SH12). An absent owner, or a session-owned shield with the flag
false (the earn-back lock's exact shape), keeps today's "In session" copy unchanged — the shield
never states more than the App Group can support.

> **Corrected 2026-09-19 (P-48, FD-121(a)):** the no-session subtitle no longer names Tithe as a
> way out. `ShieldCopy.foreignSubtitle(endsAt:)` ([ShieldCopy.swift:92-94](Tithe/ShieldCopy.swift#L92))
> now returns `"Until \<time\>."` when the owning block's end is known, and `nil` (no subtitle at
> all; the title "Reclaiming" stands alone) when it is not. The sentence above ("Open Tithe to end
> early.") was accurate when this section was written but stopped being true once FD-119 made a
> scheduled block a session: opening Tithe during one now ADOPTS it on the member's standing
> terms, so ending early costs the member their Tithe, and under `ScheduleAdoption.minimumAdoptableMinutes`
> (15) it ends nothing at all. `ShieldCopy.subtitle(...)` ([ShieldCopy.swift:174-188](Tithe/ShieldCopy.swift#L174))
> is now `String?`; the provider passes it through `ShieldConfiguration.Label?` via `.map`
> ([ShieldConfigurationProvider.swift:182](ShieldConfigExtension/ShieldConfigurationProvider.swift#L182)).

**The calendar auto-start is the older sibling of this path.** `CalendarService.ingest` →
`triggerIfAllowed`
([CalendarService.swift:459](Tithe/Services/CalendarService.swift#L459)) already starts a session
through the same `SessionService.startSession(... source: .calendar)` chokepoint when a synced
calendar event begins; `SessionSource`
([ScheduleService.swift:8-12](Tithe/Services/ScheduleService.swift#L8)) is the one enum both paths
share, and scheduled-block adoption was built to the calendar path's own shape.

**Not yet true on hardware.** Every claim above is verified in code and walked on the lane
simulator with a seeded block (`.superpowers/sdd/2026-09-18-scheduled-blocks-are-sessions/task-4-logs/shots/`).
No build carrying this code has run on a physical phone: build 29, the last one on the founder's
device, was deleted the day the shield-with-no-way-out defect this section fixes was found (F-26,
`.planning/QA-FINDINGS-BUILD29.md`). Hardware verification is Leg A2 in
`.planning/QA-RUNSHEET-BUILD29.md`, pending a fresh install.

---

## Precedence

1. **This file** — what the app does.
2. **The code** — if this file and the code disagree, the code is the fact and this file is
   the bug. Fix this file.
3. `.planning/YC-PRODUCT-FOUNDATION.md` — the long-form version of this doc, also
   code-derived, with mechanics screen by screen.
4. `.planning/TITHE-NORTH-STAR-VISION.md` — the 2–3 year ceiling. **Ambition, not spec.**
   Never cite it for what the app currently does.
5. Everything else in `.planning/` — working material and history.
6. `.planning/archive/` — superseded. Do not cite at all.

## The sourcing rule

> **Any claim about what the app does must cite a `file:line` under `Tithe/` or
> `backend/`. Never a task title, a planning doc, or a previous session's summary.**

This rule exists because of specific, repeated failures: a code comment quoted as shipped
copy; a "3-strike subscription termination" asserted from a task title and then forwarded
to counsel as fact; an OAuth redirect host stated from memory and corrected by the founder.
Each was a sourcing error, not a memory error. Cite the file.
