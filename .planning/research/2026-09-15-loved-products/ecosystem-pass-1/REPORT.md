# Ecosystem pass 1, app surfaces (2026-09-15)

Founder: "approved. run the first ecosystem pass on the app surfaces now." Ten scanners (one per
surface, `SCANNER-BRIEF.md`), three independent verifiers over every high and medium-high finding
(`VERIFY-A/B/C.md`), this synthesis. Code read at `1bfe186` on `redesign-2026-09`. Nothing applied.

**Verification.** 35 findings verified: 32 confirmed, 3 partial (a scoping sentence in S4 F1;
S8 F3's coupling is real but nothing rewrites the field on reactivation; S10 F2 is latent, the
redesign link flow is DEBUG-only today), 0 refuted. Four line-cite corrections, no verdict changed.

## 1. The grid

Ahead / At / Behind / Missing against the ten qualities (`ecosystem-rubric.md` §1). S8 shows
today → after plan 8 as amended.

| Surface | Q1 cue | Q2 non-contingent | Q3 lapse | Q4 value first | Q5 truth | Q6 timing | Q7 acknowledge | Q8 artefact | Q9 refusal | Q10 the end |
|---|---|---|---|---|---|---|---|---|---|---|
| S1 Onboarding | At | At | Behind | Behind | At | Behind | Behind | Behind | At | At |
| S2 Home | Behind | Ahead | Behind | At | At | Behind | Behind | Behind | Missing | At |
| S3 Session loop | Behind | At | Ahead | Behind | At | Behind | Behind | Behind | Ahead | At |
| S4 OS shield | Behind | Ahead | At | n/a | Behind | Behind | Missing | Missing | Missing | Behind |
| S5 Consequence | Behind | Ahead | At | At | Behind | At | Behind | Behind | Ahead | At |
| S6 Tabs | At | Ahead | Ahead | Behind | Behind | Behind | Behind | Behind | Missing | At |
| S7 Settings | Behind | Ahead | Ahead | At | Behind | Behind | Behind | At | Behind | At |
| S8 Habits | Missing→Behind | Ahead | Ahead→Behind | Behind→At | Behind→At | Ahead | Missing→Behind | Behind | Ahead | Behind→At |
| S9 Outside the screens | Behind | Ahead | Ahead | Behind | At | Behind | Behind | Behind | Behind | Behind |
| S10 Degraded states | Missing | At | Behind | Behind | At | At | Behind | Ahead | At | Behind |

Tally (S8 after plan 8): **16 Ahead, 29 At, 48 Behind, 6 Missing.** The two columns Behind on
nearly every surface: **Q7 acknowledgement** (zero `TitheHaptics` call sites across the redesign's
onboarding, Home, tabs, Settings and habits files, against the shipped route's dozens) and **Q8 the
artefact** (real substance everywhere, drawn as a figure nowhere). The strongest column is **Q2**:
nothing anywhere is contingent, which the research says is the thing worth refusing.

## 2. The verified high findings, ranked by effect against cost

Effect is what the member experiences; cost is engineering plus the decision needed. "Covered"
names an already-approved change. Citations are the scorecards'; verdicts the verifiers'.

| # | Finding | Surface | Effect | Cost | Route |
|---|---|---|---|---|---|
| 1 | A member who declines Screen Time is trapped in onboarding: no "Not now", no Settings, no back (`RedesignPermissionsFlowModel.swift:68`, `PermissionsScreen.swift:123, 751`); the shipped route has the hatch and its final string exists (`CopyBank.swift:930`) | S1 | High, blocks | Low | **eng**, fix plan A |
| 2 | Money-failure notices (withdrawn, needs re-link, failed check) are written to state and rendered only inside the `#else` arm (`HomeView.swift:925` in `:897-954`); the fulfil flow dismisses before the result returns; under the flag the member is never told their money did not move | S5, S10 | High, money integrity | Low | **eng**, fix plan A (no money-path file) |
| 3 | The notification promise is broken four ways: all four categories default on (`NotificationService.swift:94-99`), the permission grant arms the weekly summary at once (`:110-112`), eight conversion pushes default on under one key (`:217-303`), and the session-complete chime ignores every toggle (`:165-179`) | S7, S9 | High, integrity | Low | covered by **FD-58** (execute as two clauses) + **FD-71** (the eight pushes) + eng (the chime) |
| 4 | A Philanthropy early exit that lands owed (four reachable paths) falls to the old cover with a 3.5 s auto-dismiss (`RedesignExitChain.swift:99-104`, `ConsequenceConfirmationView.swift:17-19`): the hardest exit's last screen vanishes mid-read | S3 | High, peak-end | Low for the timer; a draw for the terminal | **eng** + **FD-73** (amends FD-38) |
| 5 | Home is silent for the whole 48-hour earn-back and the first seven days of a carried Fitness obligation (`HomeScreen.swift:736-737` renders `EmptyView`), then a Day-7 card appears; the shipped route and `05-home.md:44-47` draw a progress card | S2 | High, Q3 | Low (values and copy exist) | **eng**, fix plan A |
| 6 | A lapse swaps the whole Home tab for the lapsed surface (`RedesignHomeFlow.swift:87-97`): no photograph, no reclaimed figure, no record, breaking `05-home.md:83`'s rule that what was gained is never hidden behind what is owed | S2 | High, Q3/Q10 | Medium (a draw) | **FD-68** |
| 7 | The OS shield asserts "In session" during schedule windows with no session (never reads `tithe.session.isActive`), can route to the fitness variant on a stale method key, and its one live figure is frozen at session start (`ShieldConfigurationProvider.swift:36-38, 69-72, 79-113`) | S4 | High, Q5 | Low to medium | **FD-69** bundled with FD-59; eng for the gate and the key clear |
| 8 | PC-3 as approved is partly unbuildable: `tithe.session.scheduledEnd` exists (`AppGroup.swift:180`), the session name has no key and no schema field (`SchemaV5.FocusSchedule` carries no label) | S4 | Correction | Trivial | **FD-59 amended**: strike the schedule label; add `tithe.session.name` in `persistActiveSession` |
| 9 | Subscription, Privacy Policy, Terms of Service and Version have no counterpart in the six redesign Settings nodes; the Profile's five rows route nowhere (`ProfileScreen.swift:400-408`, `SettingsScreens.swift:39`) | S7 | High, App Review | Medium | **FD-70**, plan 9 |
| 10 | A scheduled session more than an hour out is invisible on Home (`.upcomingRelevant` falls through to idle, `HomeScreen.swift:385-386`) | S2 | High, Q1 | Low | **eng**, fix plan A |
| 11 | Community's one number is the one untrue thing on it: a "this week" count drawn under "reclaiming right now" (`CommunityScreen.swift:261`, `CommunityFeedService.swift:137-144`); a real Monday-to-Sunday editorial cadence exists in code and is stated nowhere; pieces reach the feed with no title (`RedesignCommunityMapping.swift:58-64`) | S6 | High, Q5/Q6 | Low | **P-23**, **P-24**, **FD-72** (with FD-51) |
| 12 | Three approved habits changes need correction: the cue's field is written by the library initialiser (`SchemaV3.swift:69`, pinned `SchemaV3Tests.swift:151`); the tenure hero can decrement by the member's own unmark and lands at zero on day one; FD-54's over-selection truncates in `Set` order, so the returned subset differs between launches (`HabitRecommendationEngine.swift:56`, `QuizViewModel.swift:40`) | S8 | High | Low each | **FD-57/62/63 amended** (§4), plan 8 |
| 13 | `HabitsService` collapses unreadable into empty one layer below the container plan 7 fixed (`HabitsService.swift:47, 64`): a bad read tells a member with five habits they have none | S10 | High, Do-NOT #9 | Low | **eng**, plan 8 Task 1 |
| 14 | The Day-7 carried card is a live button on the shipped Release route with a flag-gated destination (`HomeView.swift:1099`, `:859-865`): a dead tap today; the obligation gate refuses a session start in silence (`SessionService.swift:261-265`, `CopyBank.Obligation.refusalNotice` has no call site) | S5 | High on Release | Trivial | **eng**, fix plan A |
| 15 | Every selection in the redesign's 23 onboarding screens is silent (zero `TitheHaptics`, against eight on the shipped fork alone); Home, the tabs, Settings and the session loop's non-leaving acts likewise; the redesign drops the founder-ruled Ceremony Parity cue on terminals | S1, S2, S3, S6, S7, S8 | High, Q7 (the widest gap) | Trivial per site | **eng**, fix plan A: one pass over every redesign act |
| 16 | The dead "Absence Notifications" toggle (`SettingsView.swift:1083`; its key is read nowhere): the app tells a careful member it watches for absence when it does not | S7, S9 | Medium, honesty | Trivial | **eng**, plan 9 (founder nod to delete a shipped string) |
| 17 | The redesign's debt-settle deck records no choice (`RedesignDebtSettleFlow.swift:27`); at C7 "Choose how to settle it." ships as a decision that does nothing | S5 | Ships that way until FD-6 | none now | **FD-6** reminder |
| 18 | The Live Activity ends `.immediate`; the watch gives no reason when a remote start is refused; the Ledger widget shows "0.0" before a first session | S9 | Medium, Q10/Q8 | Low | **FD-75**, **P-27**; eng |
| 19 | Community has no unreachable state (a failed load renders as normal); Schedule's permission takeover outranks empty; the two `HomeView` fetches and Schedule's readability are swallowed | S6, S10 | Medium | Low to medium | **FD-77**, eng |
| 20 | The red hairlines on the terms builder are a DEBUG rule-of-thirds grid on eight session views, never Release (`TitheDesignSystem.swift:2134`) | S3 | Closes walk finding W7 | Trivial | **eng**: move `showThirds()` behind its own flag |

Findings not listed here are in the scorecards with their own proposals; none changes the ranking.

## 3. Corrections to this lane's own documents (dated, applied today)

- **`gap-analysis.md` §2 Q4 and §3 B:** the gate order was mis-stated. Sign-in follows the audit and
  precedes permissions and app selection (`OnboardingState.swift:722-732`); the "sign-in deferred to
  after app selection" comment at `TitheApp.swift:490` is stale (a second stale comment at
  `OnboardingState.swift:113-114`). PC-4's ordering clause is restated against the true order; its
  substance (a first session before the sheet) stands.
- **`gap-analysis.md` §3 A:** `habitDescription` is not unused; it is written from the library
  entry's description by `WorthyHabit(from:)`. All 22 entries pass nil today, so the field is empty,
  not free. FD-57 stores the cue either in a field of its own or under a pin that the library never
  carries a description; plan 8 chooses the pin (no schema change) and adds the tripwire.
- **`gap-analysis.md` §2 Q9:** understated. Onboarding carries six published refusals and Worthy
  Habits four; "Behind" holds for Home, the tabs, the shield and Settings, not app-wide.
- **PC-3 / FD-59:** the schedule label clause is struck (no key, no field); minutes-left needs no
  new plumbing.
- **PC-2 / FD-58:** two clauses, not three; the audit check-in is already gated
  (`AuditService.swift:476-478`).
- **PC-11 / FD-65:** the prototype already carries "Reclaiming since March 2026" on the Profile
  (`ProfileScreen.swift:388`), so the tenure line is a wording choice (P-item), not a draw.

## 4. Amendments to plan 8 (applied to the plan's amendment note today)

- FD-54 (c): sort the chosen categories deterministically before the engine, in the mapping, so the
  same answers return the same proposal on every launch; pin it.
- FD-57: the cue is a property of the habit (reachable from the proposal, the library add,
  `habCustom` and the habits row), stored in `habitDescription` under a pin that every library
  entry carries `description: nil` and that reactivation never rewrites the field.
- FD-62: the tenure hero counts days practised across the practice (distinct completion days over
  all active habits, a read-only tally; an unmark of today does not decrement a past day) and is
  absent, never "0", until it is at least 1 (P-15, Do-NOT #8); day one (FD-61) therefore lands on
  the count line, not on a zero hero.
- FD-63: the rest day lands in plan 8, not the next plan; it is FD-62's release valve.
- Accessibility on the rows: label, value and the selected trait on `HabitsHabitRow` and the
  Clarity card row, and the 200ms colour transition on the mark circle; a VoiceOver member gets
  the same acknowledgement.
- `HabitsService` do/catch (finding 13) as a Task 1 prerequisite of PC-6.

## 5. Routing

- **Fix plan A, "acknowledgement and truth"** — **WRITTEN AND LANDED 2026-09-15** (eng only, no
  founder decision, no copy): `.planning/plans/2026-09-15-redesign-fix-plan-a.md`, report
  `.planning/redesign/part2-fixplanA-report.md`, ten commits `14ce45d`..`eb3cd08`. Routed here and
  now closed: findings **1** (the trapped Screen Time step, row A1), **2** (the money-failure
  notices, A3), **5** (the silent carried obligation, A4), **10** (the invisible upcoming session,
  A5), **14** (the dead Release tap and the silent refusal, A6 and A7), **15** (every silent act
  plus the dropped Ceremony Parity cue, A2, A9 and A11), **20** (the shipped terms builder's debug
  grid, A12); the shield's `isActive` gate **and** the method-key problem — *note, this row said
  "method-key clear" and the key is NOT cleared: Global Constraint 2 forbids the session-engine
  edit, so the extension tolerates the stale key instead of the engine clearing it* (A14); the
  zero-fitness fallback (A14); the swallowed fetches and the Ledger scroll container (A8). Also
  closed on the way: "Unlock options" during the earn-back lock (A13) and
  `ShieldActionExtension`'s false comments (A15). **NOT closed, still routed elsewhere:** the
  `.failed` link case — it is bridge-gated and stays a staged proposal. Highest effect per cost in
  the pass, and it held: suite 2331 → 2393, ship check PASS, zero money-path files touched.
- **Plan 8** (Worthy Habits): §4 above, plus the S8 a11y items.
- **Plan 9** (Settings): FD-58 (two clauses), P-19/P-20/P-22, FD-70, the dead toggle, the
  session-complete chime gate, the Profile row-to-node map, the Community cadence line's home.
- **The shield plan** (PC-3/FD-59 as amended, FD-69, P-17, P-25).
- **Founder decisions, new:** FD-68 to FD-77 and P-23 to P-27 (registered today as PROPOSED).
- **Money-path proposals:** finding 2 touches no money-path file; PC-4's proposal is still to
  write; the `.failed` link case is staged as a proposal because the flow is bridge-gated.

## 6. Not verified

No app was run; every claim is from the code. The three PARTIAL verdicts are recorded in the
verifier files. Medium and low findings were not independently verified. The pass covers the
app; the seven outside surfaces (listing, website, editorial, social, brand book, email and legal,
the physical world) await their owners with the rubric attached.
