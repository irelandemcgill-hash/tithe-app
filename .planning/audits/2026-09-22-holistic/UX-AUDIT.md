# Tithe iOS: holistic product / UX / UI audit (2026-09-22)

> **Controller's check, 2026-09-22.** Agent report, saved unchanged. The four new P0s re-opened in code: **H-01 CONFIRMED**, both settle choices on "Choose how to settle it." are `{ _ in dismiss() }` / `{ dismiss() }` (`RedesignDebtSettleFlow.swift:27-28`): the day-7 alert card opens a decision that writes nothing. **H-02 CONFIRMED and the most member-visible finding of the day:** `LinkCompleteScreen.Copy.headline = "Chase Checking, ending 4289."` (`LinkCompleteScreen.swift:79`) is a literal, the view takes no account parameter (`:24-30`), and the live route constructs it with none (`RedesignLinkFlow.swift:112-116`), so every member who links a bank is shown a fixture bank name; the real name is in `LinkedAccountStore` (masked display data) and the fix is one parameter, but the headline is a `final` register string and its replacement is a P-item for the founder. **H-03**: "Not now" is a no-op by founder ruling R15 (`TitheApp.swift:814,850`), so this is a recorded cost, not a defect; the "Open Settings goes to the app's own page" half is *asserted-by-others*. **H-05** (notification ask copy) *asserted-by-others*, a copy-register question. The carried P0s are the staged branches and FD-139/140/130(b), already known.


**Brief:** `.planning/audits/2026-09-22-holistic/PROMPT-UX.md`, followed section for section (A to J).
**Tree judged:** `/Users/irelandmcgill/Tithe-lane`, branch `redesign-2026-09`, `REDESIGN_ENABLED` on in Release. The five staged branches named in `STATUS.md` (2026-09-21 stamps) are NOT in this tree; where one would change a finding it is named inline as "staged: ...".
**Method:** read-only. No build, no test, no simulator, no network. Every "exists / missing / does X" claim carries a label:

- **verified-in-code** (V): I read the cited `file:line` in this tree.
- **from-capture** (C): seen in a PNG under `.planning/` (path cited).
- **asserted-by-others** (A): a sub-agent's read this session, `file:line` quoted, not re-opened by me; or a prior audit's finding, cited.
- **not-yet-checked** (N): stated as a risk, not a fact.

Prior passes are cited, not re-found: `.planning/audits/2026-09-20-ux-heuristic-audit/README.md` (U-1..U-14, D-items), `.planning/audits/2026-09-21-launch-bar/ux-evaluation.md` (gaps 1..10), `.planning/audits/2026-09-21-launch-bar/accessibility-audit.md` (C-1, C-2, H-1, H-2, M-1), and `FOUNDER-OPEN-DECISIONS.md` rows FD-126..FD-142. Where I build on one of theirs I say "carried" and add what is new.

Founder rulings are not relitigated. Their cost is named once each, in §A.10, then left alone: text size capped at default; dissolve-only transitions; no spinners except the ruled working state; no streaks or gamification; no urgency; path order Future / Fitness / Philanthropy; the onboarding paywall has no skip.

No member-facing wording is proposed anywhere in this file. Where a string is the problem, the string and the reason are named; wording is the founder's numbered process.

---

## A. Executive assessment

Ten structural observations, most consequential first.

**A.1 The product is one system on paper and three systems on the phone.** The redesign owns onboarding, Home, the exit chain and three tabs. The daily loop's most-used screen (the terms screen, `Tithe/Screens/SessionSetupView.swift`) is built on a second token family (`TitheDark.*` / `TitheType.*`, V `:365,540,637,704-715`) with a sanctioned drop shadow on its knob (V `:711`) and a 12-hour clock (V `:795`), while the commit review it leads to draws a 24-hour clock (V `RedesignSessionLoopMapping.swift:79-86`) and an uppercase headline (C `pictures/commitReview.png`). Every repeat Fitness exit, the earn-back lock, the fifth tab, the lapsed-member paywall, the signed-out screen, the 3-strike modal, Settings' cause picker and Home's "View schedule" push all land on the pre-redesign app (`TitheColors.immersive*`, `AppColor.mist`, `TitheSpacing`; V `FitnessExitDecisionView.swift:304-310`, `Screen6_Redirect.swift:168`, A `TitheApp.swift:614-638,713-720,839-841`). A member cannot use Tithe for a week without crossing all three.

**A.2 Consequential decisions are made on screens that do not carry the instruction.** On Future, the member taps "Move it and step away" (V `SessionExitScreens.swift:185`), which moves nothing; the next screen says "Transfer pending / Tithe is watching for it." (V `ConsequenceScreens.swift:300-301`) before anything exists to watch; what to actually do (from which account, into which, how much, by when) appears two screens later on the fulfil screen (V `ObligationScreens.swift:494-497`, `RedesignObligationMapping.swift:96-103`), and the deadline never appears at all until it has passed (carried, U-12; staged: FD-138 U-12). The member's next session is blocked meanwhile (V `ObligationPolicy.swift:92-100`).

**A.3 Two consequential screens in Release do nothing.** (i) The day-7 carried-gap card on Home pushes "Choose how to settle it." with "Carry it forward" / "Give instead"; both choices and Continue only dismiss (V `HomeView.swift:1040-1041`, `RedesignDebtSettleFlow.swift:27-28`, `ObligationScreens.swift:262-287`). (ii) The Screen Time gate's "Not now" is a documented no-op on a cover that cannot be dismissed (V `TitheApp.swift:818-826,850`). Both are decision screens whose decisions are not taken.

**A.4 The link-complete screen shows another person's bank.** The live route renders the fixture headline "Chase Checking, ending 4289." for every member who links an account: the screen has no parameter for the account name and the flow passes none (V `LinkCompleteScreen.swift:53,79`, `RedesignLinkFlow.swift:112-116`).

**A.5 The vocabulary for a money obligation has four words for two states.** Right after the exit: "Transfer pending" (unclaimed). Home and the ledger: "Outstanding" / "Complete transfer" (unclaimed). After the member claims: "Transfer pending" again, "On its way to X.", "Attested", "Pending" (V `ConsequenceScreens.swift:300`, `HomeScreen.swift:1077`, `RedesignObligationMapping.swift:65-66`, `ObPendingScreen.swift:147`, `RedesignHomeMapping.swift:364`). The exit fork's own label is "Take My Tithe" (V `ShieldPhaseScreens.swift:181`) on a screen that is not mounted in Release (V: only `DebugScreenRouter.swift:659` and a preview construct it).

**A.6 Every Fitness early exit in this tree lands on the old screen and misstates the count.** `confirmEarlyExit` increments the weekly break count (V `SessionService.swift:530`) before the decision phase is set (V `:542`); the redesign chain then reads `count > 0` as a repeat (V `RedesignExitChain.swift:75`), so the redesign's two-card settle screen has never drawn for anyone and the shipped `FitnessExitDecisionView` says "Second early exit this week." on a first break (V `FitnessExitDecisionView.swift:340,87-90`). Carried from FD-139(b) / FD-140(b), both staged, mutually exclusive, unlanded. The cost in this tree is a false statement at the one moment the product claims to be truthful.

**A.7 Onboarding disclosures state things the app does not do.** The notification ask says "The shield arrives when you reach for the feed. That is all Tithe will ever send you." and "No reminders. No encouragement. No streaks." (V `PermissionsScreen.swift:852-856`); the shield is an OS overlay that needs no notification, and the app schedules schedule reminders, a weekly summary titled "Your Week in Focus", four trial upsells and four post-trial notices (V `NotificationService.swift:286-307,349-357`; A `:427-430,592-595`). The bank consent says "A 30 day look back" (V `LinkConsentScreen.swift:373-374`); the witness window is 7 days plus one day of grace (V `backend/functions/witnessRule.js:29,48`). The Settings dialog for removing accounts says Tithe is authorized "to debit your account" and that "Any tithe you already owe still stands" (V `SettingsView.swift:758`); no debit rail exists (A: Dwolla deleted, `backend/functions/index.js:443`) and "owed" is banned vocabulary (`design-law.md §1`).

**A.8 Home has one purpose and keeps it; the loop around Home does not.** The Home resolver is clean and honest (V `RedesignHomeState.swift:83-100`; empty label draws no figure, `HomeScreen.swift:518`). But "Start reclaiming" opens a three-step setup that re-asks the path every day (carried, gap 8), the terms screen can only start "Now" (V `SessionSetupView.swift:810-811`, no date or start-time row), scheduling lives under Settings on a pre-redesign editor while the Schedule tab is read-only (carried, gap 5; V `RedesignScheduleTab.swift:16-18,40-42`), and the active session hides Home entirely (carried, gap 1; staged: "stay focused returns home").

**A.9 Gate 1 of the exit chain manufactures a projection.** "A month of this / A year of this" are the session duration times 4 and 52 (V `RedesignSessionLoopMapping.swift:187-189`) under "This is what keeping it up looks like." (V `CommitFlowSessionScreens.swift:608-610`). Design law §3 forbids invented expected totals; this is loss-aversion framing at the moment of leaving, and it is the first thing a member sees when they ask to leave.

**A.10 The founder's rulings, cost named once.** Text capped at the default size: iOS Larger Text does nothing in Tithe, so members who need it get none of it (V `TitheApp.swift:1321`). Dissolve-only: no push/pop affordance, so back and dismiss must be drawn on every screen and are inconsistent across the three systems (§D). No spinners: every bank and StoreKit wait relies on the ruled working state, which exists on four controls (staged U-10; V `RedesignFulfillFlow.swift:79-82` for one). No streaks: the "Days practised" figure and "Kept every session this week." fixture line (V `CommunityScreen.swift:303`) sit close to the line. No urgency: the 7-day deadline is therefore unshown until it passes (carried, U-12), which trades urgency for a trap. Path order: fine. Paywall without skip: a reviewer or member with an unpurchasable product cannot enter (carried, FD-131(c)).

---

## B. Product model

### B.1 Objects and their hierarchy (as read from the code)

| Object | Where it lives | Member-facing name(s) | Notes |
|---|---|---|---|
| Member | `AuthService` (Apple sign-in only, V `RedesignOnboardingContainerView.swift:114-120`) | "Member" (design law) | One Apple Account per device; sign-out purges nothing (FD-130(a), deferred). |
| Path | `OnboardingState.selectedMethod` (`.future` / `.wellbeing` / `.cause`, V `:72,66`) | Future / Fitness / Philanthropy; "path" is code-only | Standing, changeable per session from the terms pill and the paths step (V `SessionSetupView.swift:564-608`, `RedesignSetupFlow.swift:59-70`). |
| Destination | linked destination account / chosen charity / fitness goal unit and target | account name, cause name, "steps" etc. | Can be absent while the path is set (V `RedesignSessionLoopMapping.swift:139-142` falls back to a type label or "your chosen cause"). |
| Tithe (the value) | `OnboardingState.titheAmount` ($10 to $200) or the fitness target | "Your Tithe", "$25", "8,000 steps" | Re-dragged on every terms screen and persisted as the new standing value (V `SessionSetupView.swift:902-916`). |
| Apps | `AppGroup.Keys.blockedAppsData` (Family Controls selection) | "Shielded", "N apps" | Tithe sees a count only (V `AppSelectionScreen.swift:183`). |
| Session (reclaiming) | `SessionPhase` (11 cases, V `SessionPhase.swift`) | "reclaiming", "session" (both used) | Starts now only; adopted from a schedule block or calendar; one at a time (A `SessionService.swift:249-268`). |
| Schedule block | `SchemaV4.FocusSchedule` (day, time, apps) | "Schedule", "My Schedules", "Rules" | Runs on standing terms; adopts once per day; no Tithe or path per block (TITHE.md 2026-09-19 correction). |
| Obligation record | `ConsequenceRecord` + `ObligationPolicy.state` | "Your Tithe is due", "Outstanding", "Transfer pending", "Lapsed", "Verified", "On your word" | Money paths only. Gates the next session while outstanding or lapsed (V `ObligationPolicy.swift:92-100`). |
| Carried gap | `FitnessDebt` | "Carried", "Carried N days" | Fitness only. Settles from Health, alerts day 7, lapses day 14 (A `FitnessDebt.swift:296,302`; `SessionService.swift:1803-1844`). Does not shield anything (TITHE.md 2026-09-21 correction). |
| Habits | `HabitsService` | "Worthy Habits", "Marked on your word. Never verified." | Attestation only; shield binding is switched off in the service (A `HabitsService.swift:125`). |
| Audit | `AuditService` | "The Audit", "Algorithm Audit" | Taken in onboarding; retaken from Clarity or Settings. |
| Community | bundled editorial + presence count | "Members, this week." | Read-only feed (carried, gap 10). |

**Hierarchy:** Member owns Path, Destination, Tithe and Apps (the standing terms). A Session is an instance of the standing terms over a time range. A Session that ends early spawns exactly one Obligation record (money) or one Carried gap (Fitness). Schedule blocks and calendar events are alternative ways to start a Session; they own nothing else.

### B.2 The primary loop

Set terms (once, then adjust) → start reclaiming (now, by schedule, or by calendar) → apps shielded → either finish (time reclaimed, nothing due) or end early (three gates, then the path's consequence) → settle the consequence (move money and claim it; give; deliver movement) → Home accumulates reclaimed time → next session (blocked until a money obligation is settled).

### B.3 The jobs the member hires Tithe for

1. Make a block of time hard to break, without willpower.
2. Make breaking it cost something real, sent somewhere I chose.
3. Show me the time I got back, as proof, without grading me.
4. Do this on a rhythm (a schedule) so I stop deciding daily.

Job 4 is the one the tree serves least (§A.8).

### B.4 Navigation model

Five system tabs (`TitheTabShell`, A `TitheApp.swift:657-720`): Home, Schedule, Clarity, Community, Settings (the tab is labelled "Settings"; the locked IA and the file names say "Profile"; noted in ux-evaluation as a canon flag). Modal covers over the tabs, chained: Screen Time gate → exit chain → Fitness decision → donation hand-off → consequence confirmation (A `TitheApp.swift:806-1007`). Home's own covers: setup, active session, terminal (V `HomeView.swift:1826-1916`). Pushes from Home: fulfil, debt settle, ledger, ScheduleMonthView, ClarityHomeView (V `HomeView.swift:1025-1054`). Dissolve only (ruling), so back/dismiss is drawn per screen.

### B.5 Major member states

Signed-out; onboarding (26 nodes); entitled / trial / lapsed; Screen Time authorized / denied / revoked (3 strikes); Health verified or not; notifications on or off; bank linked (source, destination, both, neither); charity chosen or not; schedule present or not; obligation none / outstanding / claimed-pending / lapsed / verified / attested; carried gap none / open / day-7 alert / lapsed / settled.

### B.6 Session and commitment states

`idle → setup → active → (completed | earlyExitUnlock → earlyExitPending → earlyExitConfirm → earlyExit | fitnessExitDecision → earlyExit | fitnessConsequenceActive → fitnessConsequenceCompleted | fitnessConsequenceExpired)` with `keepReclaiming` / `reapplyShields` reversals from every gate (A `SessionService.swift:762-957`). Shields are up in `active` and all three exit gates and the earn-back lock; down in `fitnessExitDecision` (A `SessionPhase.swift:124-127`).

### B.7 Reversible vs consequential

Reversible: everything up to and including gate 2's "Keep going" (V `RedesignExitChain.swift:45`); the path pill; the amount drag; app selection; schedule enable/disable; habit marks. Consequential and irreversible: gate 3's single tap "Move it and step away" (records the obligation and blocks the next session); the Fitness settle choice (records the carried gap or locks the apps); "Give now" (opens Every.org; a completed gift can be faked or lost, FD-127(3), FD-130(b)); "Confirm on my word"; "Remove linked accounts"; "Delete Account"; "Start from nothing" / "Looks right" at the starting schedule (writes up to 14 blocks, V `RedesignOnboardingContainerView.swift:213-226`, and Back is disabled after it, V `OnboardingState.swift:890-893`).

### B.8 Information the member must carry between screens

The amount and path they set (asked again at each session); the account they linked (the terms screen shows it; the fulfil screen re-derives it and may show "Checking" as a fallback, V `RedesignObligationMapping.swift:114-116`); the 7-day deadline (shown nowhere before it lapses); the earliest scheduled hour ("You start reclaiming tomorrow at N.", V `CelebrationScreen.swift:77`) with no way to see or change that block from the tab named Schedule.

### B.9 What the app expects the member to understand without explanation

That "Tithe" is the amount, not the time (the terms screen's cell is labelled "Tithe", the shield line says "Redirecting to Future"); that "shielded" means the OS overlay; that "reclaiming" means a session; that "Move it" means they move it in their own banking app; that "Transfer pending" right after the exit means "you have not done it yet"; that the carried card's chevron leads to a decision; that a scheduled block will start on the standing terms.

### B.10 Ambiguities (flagged, not resolved)

1. **Standing terms vs per-session terms.** The amount slider on every terms screen writes the standing amount (V `SessionSetupView.swift:914`). A member who drags $60 for one hard session has silently re-priced every scheduled block (they run on standing terms). Nothing on Schedule shows a block's price.
2. **Which "pending".** See §A.5.
3. **Whether a carried gap affects the next Fitness session's target.** It does not (A `SessionService.swift:1851-1875` re-derives from onboarding). The two-day "elevated daily bar" TITHE.md describes is arithmetic inside `FitnessDebt`, not a change to any session.
4. **Whether "Give instead" on a carried gap is a product decision.** The screen exists and is reachable; the code says FD-6 is unruled and writes nothing (V `RedesignDebtSettleFlow.swift:6-12`).
5. **Whether `windowHasPassed` is ruled.** `ObligationPolicy.swift:73-74` still says "PROPOSED ... NOT YET RULED" (V) while TITHE.md's 2026-09-19 correction says FD-123(b) converted at `47f6f83`. The comment is stale, not the behaviour; noted so the next reader does not relitigate it.

---

## C. Critical user journeys

Each journey is walked against this tree. Friction, confusion, dead ends, missing states, redundant steps, trust problems, simplifications.

### C.1 New member: open → positioning → onboarding → permissions → account → first commitment → active → completion → result

Route (V `OnboardingState.swift:736-804`; `RedesignOnboardingContainerView.swift:54-269`): manifesto ×5 → thesis → problem → tagline → howItWorks → fork → pathConcrete → theDeal → audit intro + platforms + ratings + commitments + noted → signIn → permissions (Screen Time, notifications, Health on Fitness, done) → appSelection → amount (money) or fitGoal + fitTarget → link (consent, choose, checking, complete) or charityPicker → paywall → startingSchedule → celebration → Home empty. Then "Start reclaiming" opens setup: terms → paths → review → slide → shield.

- **Friction.** About 30 screens before anything is shielded (carried, gap 3). Five of the first ten photographs repeat (carried, D10). The member sets a path at screen 10, is told "$25" at screens 12 and 15 under "YOU SET THE VALUE" before setting anything (V `TheDealScreen.swift:74`; C `release-flag-walk/15-theDeal.png`), sets the real amount around screen 22, then is asked the path and amount again on the first setup (V `RedesignSetupFlow.swift:59-70`; `SessionSetupView.swift:668,914`).
- **Confusion.** "How it works" step 02 "Step away early and your Tithe moves." and pathConcrete "leaves the feed and lands in your savings" describe an automatic transfer; theDeal says "You move it" (carried, U-11). The amount caption "each time you reclaim" (V `AmountFutureScreen.swift:49`) reads as a per-session charge, the opposite of "Only if you end early" one screen earlier. The permissions Done footnote sends the member to "your profile" (V `PermissionsScreen.swift:874`); the tab is "Settings".
- **Dead ends.** None on the happy path. Screen Time declined: "Not now" appears only after a recorded denial (V `RedesignPermissionsFlowModel.swift:89-95`), onboarding completes, and the member meets the app-level gate (§D.28) with a no-op secondary.
- **Missing states.** No state for "path chosen, destination absent" (a Future member who deferred linking at every step reaches Home with a path that cannot settle; carried, gap 6). No resume position past sign-in (relaunch returns to the path screen at best, V `OnboardingState.swift:725-733`; staged: FD-134(c) onboarding resume).
- **Redundant steps.** The audit before sign-in (five screens; carried, gap 3; ruled "not before Friday"). The forced paths step (carried, gap 8). The celebration screen states a schedule the member cannot see or edit from the Schedule tab.
- **Trust.** §A.7: the notification ask and the bank consent state facts the app contradicts.
- **Simplification.** Collapse positioning to manifesto + fork + deal; put the audit after first value; make the first setup inherit onboarding's terms and skip the paths step when a path exists; make the celebration's "tomorrow at N" a tappable reach into the block it names.

### C.2 Returning member: open → Home → status → start → approaching block → completion → next

- Home resolves correctly and quietly (V `RedesignHomeState.swift:83-100`). Idle reads "Decide where your attention goes." with one pill (V `HomeIdleScreen.swift:324-327`). A block more than an hour out shows the upcoming cell under the idle statement (V `HomeScreen.swift:845-853`); under an hour, HomeSoon (V `RedesignHomeFlow.swift:177-190`).
- **Friction.** "Start reclaiming" → terms (re-drag the amount, re-check apps) → paths (re-pick) → review → slide. Four surfaces for a decision the member made in onboarding. The terms screen offers Date "Today" and Starts "Now" as fixed rows (V `SessionSetupView.swift:810-811`): a member who wants 2 pm to 4 pm cannot say so here; scheduling is in Settings under a pre-redesign editor.
- **Approaching block.** HomeSoon's only control is "View terms", which pushes the pre-redesign `ScheduleMonthView` (V `HomeView.swift:373,1045-1049`). There is no "skip today" or "start now" on the soon state. When the block fires, the extension shields; if the app is opened during it, it adopts the block as a session on standing terms and ending early costs the standing Tithe (TITHE.md FD-119, P-48). Nothing on HomeSoon says that ending the block early will cost the Tithe.
- **Completion.** With the phone down (the intended behaviour) the completion notice fires only in process (carried, gap 7; V `NotificationService.swift:210-226`). Home's justReclaimed state exists (V `RedesignHomeFlow.swift:192-208`); whether the resolver ever sets `justReclaimed` on the live route is not-yet-checked.
- **Next action.** After "Done" on SessionComplete, Home is idle again with the same pill. There is no "same again" or "tomorrow at the same time" (carried, B-17).
- **Three-month absence.** Home idle is self-explanatory. The Schedule tab, if blocks exist, shows them with no way to change them; the member goes to Settings → "My Schedules" (V `SettingsView.swift:159-163`), which is the old app.

### C.3 Early exit: active → attempt blocked content → decision → consequence → confirm → response → Home

- **Attempt.** The OS shield reads "In session" with "Stay focused" (A `ShieldCopy.swift:36,215`; the no-session copy is "Reclaiming" / "Until \<time\>", V `ShieldCopy.swift:92-94` per TITHE.md P-48). It offers no route to Tithe (carried; ruled area). The member opens Tithe by hand and meets the active cover: "Stay focused" (haptic only, V `RedesignShieldFlow.swift:33`) and "Unlock options".
- **Gate 1** (`CommitUnlockScreen`): "This is what keeping it up looks like." with Reclaimed so far, "A month of this", "A year of this" (V `CommitFlowSessionScreens.swift:596-612`; projection §A.9). Keep reclaiming / End now.
- **Gate 2** (`ExitPendingScreen`): remaining time under "still yours", "What will you spend it on?", Keep going pill, Hold to step away 900 ms (V `SessionExitScreens.swift:69-100`). Holding drops the shields and, on Fitness, counts a break (V `SessionService.swift:524-530`).
- **Gate 3** (money paths, `ExitConfirmScreen`): "$25 / YOUR TITHE IS DUE / Into your savings, moved by you." / "Move it and step away" (single tap; the hold guards the reversible step, the tap the irreversible one, carried U-13; staged FD-138) / Go back (C `pictures/exitConfirm.png`).
- **Response.** Cover 5 `ConsequenceConfirmScreen`: "$25 to <account>. / TRANSFER PENDING / Tithe is watching for it. / Done" (V `RedesignExitChain.swift:106-123`, `ConsequenceScreens.swift:299-302`). No instruction, no deadline, no "open your bank". Home then shows the outstanding card: "$25 / to Future / Reclaiming starts again once you move it. / Complete transfer" (V `HomeScreen.swift:528-544`, copy `:1061-1077`; for a gift the same card says "to Future" and "Complete transfer", carried gap 2; C `2026-09-21-home-gift-card-captures/home-gift-BEFORE-lane.png`; staged home-gift-card).
- **Dead ends.** Unclaimed forever: an obligation never claimed never lapses, so the member never sees "The 7 days passed." nor a deadline (V `ObligationPolicy.swift:86-88`; carried, FD-138 note). Gift whose return link never fires (carried, FD-130(b); staged option 1).
- **Trust.** The tap label promises a move the app cannot make; the confirmation asserts watching before there is a claim; the fulfil footnote is the first honest line: "Tithe checks once each time you open it. It cannot move the money for you." (V `ObligationScreens.swift:495`). That sentence belongs at gate 3 or on cover 5.
- **Simplification.** Fold cover 5 and the outstanding card's instruction into one screen that states amount, from, into, deadline, and the one control that claims; make gate 3's control a hold; keep the amount hidden until gate 3 (already excellent).

### C.4 Fitness flow: set consequence → leave early → obligation → partial → complete → expired/carried → settlement

- **Set.** fitGoal (unit) + fitTarget ("This is what is carried if you step away early.", V `FitTargetScreen.swift:114`) in onboarding; the terms screen re-drags the target on a steps/calories/minutes/workouts curve (V `SessionSetupView.swift:314-352,741-768`). Health is asked in onboarding on the Fitness path and again at commit if unverified (V `RedesignSetupFlow.swift:135-136`, `SessionSetupView.swift:1006`).
- **Leave early.** Gates 1 and 2 as money, then: this tree always classifies the break as a repeat (§A.6) and renders the shipped `FitnessExitDecisionView`: "Your session ended early." / progress line / "Move to unlock now" / "Carry the gap forward" / "Continue session" (V `:304,357-368,575`; `CopyBank.swift:2236`). Old tokens (`TitheColors.immersiveText`, V `:306`). "Your session ended early" is false at that moment: shields are down but the session is not ended; "Continue session" resumes it (A `SessionService.swift:868-957`).
- **Earn-back ("Move to unlock now").** Shields re-applied until the goal is met or the ORIGINAL scheduled end (V `SessionService.swift:1386,1446-1461`: `scheduledEnd = loadScheduledEnd()`), then `.fitnessConsequenceActive`. The member sees the shipped `ActiveSessionView` with "Stay focused" and a hide chevron only; "Unlock options" hidden (V `RedesignShieldFlow.swift:22-23,51-57`). No Live Activity by design (A `SessionPhase.swift:160-169`). Whether that screen shows the goal progress is not-yet-checked. Goal met → `ConsequenceCompletedScreen` "<target> delivered. / Settled. Nothing is carried." (V `ConsequenceScreens.swift:208-210`); end reached → `ConsequenceCarriedScreen(.expired)`.
- **Carry.** `chooseFitnessDebt` records the gap and ends at `.earlyExit`; nothing is shielded (TITHE.md 2026-09-21). `ConsequenceCarriedScreen(.open)` with delivered / of target / window line / Done (V `RedesignTerminalFlow.swift:122-136`). Home then shows the carried progress card (V `HomeScreen.swift:959-969`), day 7 the cream alert card "Keep it open, or settle it another way" (V `:904-946`, `:1098`) whose tap opens the dead settle screen (§A.3).
- **Settlement.** Health delivery since the last break settles it (A `SessionService.swift:1820-1844`). Day 14 lapses it (A `:1803-1814`). The member is told none of the three numbers (2-day window on the carried screen, 7-day alert, 14-day lapse) in one place; "Stays open. No deadline changes." on the settle card is false against the day-14 ceiling (V `ObligationScreens.swift:277`; `FitnessDebt.swift:302`).
- **Trust.** theDeal's Fitness cell "You deliver it / On your own word" (V `TheDealScreen.swift:88`) contradicts the Health-verified settle. The permissions Health step says "Earn the unlock through movement." (V `PermissionsScreen.swift:864`); in this tree earn-back is reachable only on the old screen.
- **Simplification.** One Fitness decision screen in the redesign system with the three real options the engine supports (carry, earn back, keep reclaiming), one carried-gap surface that states delivered / remaining / closes-on date, and no "Give instead" until FD-6 is ruled.

### C.5 Financial flow: set → leave early → understand → complete action → verification → success/failed/pending

- **Set.** Amount (onboarding) → link consent → choose (Savings vs Investments, which differ only in words, carried A3) → checking (five bank cards that do nothing, carried) → complete (fixture bank name, §A.4). Deferral at every step ("I'll do this later", V `LinkChooseScreen.swift:112`, `LinkCheckingScreen.swift:120`).
- **Understand.** §C.3: the instruction is two screens after the decision.
- **Complete.** Home card → `FulfillScreen`: linked: "From <source> / Into <destination>", "I've made the transfer", footnote (V `RedesignObligationMapping.swift:96-103`, `ObligationScreens.swift:494-497`); not linked: "Amount / Into: Not linked", headline says to link, no control links (carried, gap 6). Working label "Checking for your transfer" (A `RedesignFulfillFlow.swift:79-82,135`).
- **Verification.** Claim → `pendingWitness` → `ObPendingScreen`: "On its way to <destination>." / TRANSFER PENDING / "Attested from your side now. Your bank confirms within two business days, and only then does it read as verified." / Attested: Today / Verified: Not yet / Done (V `ObPendingScreen.swift:147-152`; `RedesignHomeMapping.swift:364`). "Two business days" is not a number the witness uses (V `witnessRule.js:29,48`: calendar-day match inside a 7-day window). "On its way" asserts motion the app has not seen.
- **Failed.** Reversal → "Your bank reversed the transfer. It stays open until you move it." (V `CopyBank.swift:1870`) as a Home notice line; check failure → "Couldn't check just now." (V `:1871`). Lapsed → `ObLapsedScreen` "The 7 days passed. The transfer hasn't moved. / It stays open until you move it or confirm on your word..." / "I've made the transfer" / View details (C `p49-lapsed-line/obLapsed-after.png`). "Confirm on my word" appears only where the witness cannot operate, or after the window (V `RedesignObligationMapping.swift:179-184`).
- **Success.** `transferSettled` on Home: figure / "reached Future" / "Settled" / Done (V `HomeScreen.swift:733-756`). For a gift "reached Future" is wrong (carried, gap 2).
- **Trust.** Honest at the fulfil footnote and the pending screen's Attested/Verified split (do not touch). Dishonest by omission at gate 3 and cover 5, and by invention at "two business days" and "30 day look back".

### C.6 Philanthropy flow: set → leave early → contribution → success/failure → confirmation

- **Set.** `CharityPickerScreen`, five causes, no search (V `Charity.swift:13`, five entries; C `ux-audit-group-2/charityPicker-after.png`). Onboarding says "the cause you name" and "A cause you believe in" (V `PathConcreteScreen.swift:61`; A `ManifestoScreen.swift:406`); the member can name one of five. From Settings the picker is the light pre-redesign `Screen9C_CharityPicker` (V `Screen6_Redirect.swift:168`, `SettingsView.swift:1046`; carried FD-129(e)).
- **Leave early.** Gate 3 headline "To <cause>, given by you." (V `RedesignSessionLoopMapping.swift:37`). Then the donation hand-off cover opens Every.org in Safari (A `TitheApp.swift:942-964`, `DonationService.swift:81`); five-minute timeout tears it out (carried FD-128(b)); return by `tithe://donation-complete` with no nonce (carried FD-127(3)).
- **Success.** Cover 5 draws only for `(.cause, .completed)` with the completed sub (V `RedesignExitChain.swift:99-104`, `ConsequenceScreens.swift:292-297`). Home settled card says "reached Future" (carried).
- **Failure / abandoned.** Record `.owed`; Home outstanding card with Future's words and "Complete transfer" (carried); fulfil screen: "Give $N to <cause> within 7 days." (V `CopyBank.swift:1865-1867`) though a gift has no deadline in code (carried FD-129(c)); "Give now" reopens Every.org; no attest for Philanthropy in this tree (V `RedesignObligationMapping.swift:180`; staged FD-130(b) option 1).
- **Missing.** A gift that completed but whose return did not fire has no state at all: it is an outstanding transfer in every word the app has.

### C.7 Scheduled or approaching commitment

- **Before.** Blocks are created in onboarding ("Looks right", up to 14, V `RedesignOnboardingContainerView.swift:213-226`) or in Settings. The Schedule tab shows them as a week grid and agenda with "Shielded" pills that are not buttons (A `ScheduleScreen.swift:195-220,251-285,340-367`; carried C1). No block detail, no price, no path.
- **Notification.** A reminder 10 minutes before (A `NotificationService.swift:427-449`), contradicting "No reminders." (V `PermissionsScreen.swift:856`).
- **Home transition.** upcomingRelevant (>1 h, <24 h) then startingSoon (<1 h). Neither offers skip or start-now.
- **Overlap with manual actions.** A block firing during a manual session is refused by the engine's priority lock (A `SessionService.swift:249-268`); what the extension's own shield does to the running session's shield ownership at that instant is not-yet-checked. A member who ends a manual session early inside a block's window spends the block for the day (A `ScheduleService.swift:266-271`), so the apps come back for the rest of the block. Opening Tithe with under 15 minutes left adopts nothing; the shield stands with no session (TITHE.md B-14).
- **Active.** Adoption starts a session on standing terms; the shield cover appears; "End early" costs the standing Tithe. The member was never told, on the Schedule tab or on HomeSoon, that a block carries a price.
- **Completion.** The block's end lifts the shield (extension) or the session ends (adopted). Completion notice in-process only.

### C.8 Permissions

| Case | Screen Time | Notifications | Health | Calendar |
|---|---|---|---|---|
| Granted | onboarding step 1, Done row "On" (V `PermissionsScreen.swift:880`) | "Shield only" (V `:881`) | "On" | Settings toggle + chooser (A `SettingsView.swift:190-308`) |
| Denied at ask | denial line, Not now appears after the denial (V `RedesignPermissionsFlowModel.swift:62-70,89-95`) | Not now (V `PermissionsScreen.swift:855`) | Not now; Fitness session refuses to start without it (V `SessionSetupView.swift:1006`) | Schedule tab shows "Calendar access is off." only when sync was on (V `RedesignScheduleTab.swift:97-102`) |
| Partially granted | n/a | n/a | read probe verifies per type (A `HealthKitService.swift:214-221`) | n/a |
| Revoked later | app-level gate over everything, "Not now" no-op, "Open Settings" to a page with no Screen Time control (V `TitheApp.swift:824-853`; `SessionSetupView.swift:453-454` says iOS has no deep link); 3 strikes in-session → shipped `ReAuthorizationModalView` (V `:839-841`) | Settings reads live on foreground (FD-129(h)) | re-probed at setup and each step (V `RedesignSetupFlow.swift:91`) | takeover on the tab with "Allow access" → Settings.app (V `RedesignScheduleTab.swift:135-150`) |
| System unavailable | simulator only (V `SessionSetupView.swift:1033-1039`) | n/a | HealthKit entitlement present (FD-128) | n/a |
| Skipped in onboarding | not skippable before a denial | skippable; nothing later re-asks (N: no in-app re-ask found) | skippable; re-asked at the first Fitness start | not asked in onboarding |

### C.9 Returning states

| State | What the tree does | Gap |
|---|---|---|
| Nothing today | idle (`HomeIdleScreen`) | fine |
| Later today | upcomingRelevant cell (V `HomeScreen.swift:845-897`) | tap opens the old month view |
| Approaching | HomeSoon | no skip / start now; no price stated |
| Active | cover, locked (carried gap 1) | Home unreachable |
| Just completed | SessionComplete cover, then idle; justReclaimed state exists | N: whether justReclaimed is ever set live |
| Multiple commitments | one session at a time; blocks queue by day | no surface lists "today's blocks" with prices |
| Unresolved consequence | outstanding card (money) / carried card (Fitness) | money: no deadline; Fitness: dead settle screen |
| Pending verification | ObPendingScreen | manufactured timing |
| Offline | sign-in error line (A hunt #6), paywall unreachable (V `PaywallScreen.swift:273-297`), witness "Couldn't check just now.", Community bundled fallback shown as live (carried hunt #10) | fulfil claim offline: N |
| New day | adoption stamp resets (A `ScheduleAdoption.dayStamp`) | fine |
| New week | break count resets weekly (A `FitnessDebtManager`) | "Second early exit this week." on a first break (§A.6) |

---

## D. Screen-by-screen audit

Format per entry: **SCREEN** / PURPOSE / WHAT WORKS / ISSUES / WHY IT MATTERS / RECOMMENDED CHANGE / PRIORITY / DEPENDENCIES. Acceptable screens are marked as such. Priorities here are the ones §J carries; carried items keep their prior IDs.

### D.0 Onboarding spine

**D.1 Manifesto (5 beats)** `ManifestoScreen.swift`. Purpose: the premise. Works: photography, type, Skip to beat 5, Back from beat 2, "Set the terms" as the final CTA (V `:352-354`; C `release-flag-walk/01..05`). Issues: five full-bleed photographs are re-used on the next five screens (carried D10); the undrawn Previous on beat 1 is now hidden (FD-124 closed). Priority: P3 (photography, awaiting real imagery). Acceptable as a screen.

**D.2 Thesis / D.3 Problem / D.4 Tagline / D.5 How it works.** Purpose: premise → mechanism. Works: one idea per screen, progress bar, back chevron (V `TitheOnboardingSpineChrome`). Issues: Problem's body breaks "You / have been / paying it." because of a hard `\n` (V `ProblemScreen.swift:69`; C `27-problem-135pct.png`, moot at the default size but the string still carries the break); How it works 02 "Step away early and your Tithe moves." is false on Fitness and misdescribes Future (carried U-11). Priority: U-11 carried (copy ruling). Otherwise acceptable.

**D.6 Fork ("What do you value?")** `ForkScreen.swift`. Purpose: choose the path. Works: three equal cells in ruled order; Continue disabled until a pick; savings kill-switch filter with no placeholder (V `:135-159`); back now wired (U-2 landed). Issues: sub says "You can change it later." (V `:164`); the change lives on the terms pill and the paths step, which is true, and in Settings' MethodSwitcherSheet, a pre-redesign sheet (V `SettingsView.swift:1043`). Selecting a card moves the headline ~60px (carried D6). Disabled Continue label near-invisible (carried U-9; staged). Priority: P3 (D6). Acceptable.

**D.7 Path concrete ("Nothing is lost.")** `PathConcreteScreen.swift`. Purpose: one sentence of consequence per path. Issues: Future and Philanthropy sentences name "Twenty-five dollars" before any amount exists (V `:59,61`); Future says it "lands in your savings" (carried U-11); Philanthropy says "the cause you name" against a five-item list (V `Charity.swift:13`). Why: the first number a member reads becomes the default in their head; the terms screen then seeds the slider from `titheAmount` (V `SessionSetupView.swift:358`), whose store default is not-yet-checked against 25. Recommended: state the mechanism without a figure, or move this screen after the amount. Priority: P1 (H-08). Dependency: copy ruling.

**D.8 The deal ("Your Tithe.")** `TheDealScreen.swift`. Purpose: the three-line contract. Works: three cells, one hero figure, per-path keys (V `:70-91`). Issues: "$25" under "You set the value" when they have not (V `:74,80`; C `15-theDeal.png`); Fitness "You deliver it / On your own word" contradicts Health-verified settlement (V `:88`; A `SessionService.swift:1820-1844`); ground photograph flagged as not final (C manifest row 15). Priority: P1 (H-08, same fix), P2 (H-24 Fitness cell). Dependency: copy.

**D.9 Audit intro / D.10 platforms / D.11 ratings / D.12 commitments / D.13 noted.** Purpose: a reflective audit. Works: Skip (V `AuditIntroScreen.swift:71`), Later on platforms, Continue live with nothing picked (C rows 16-20), Noted reflects the real answer. Issues: "Four questions" is three (carried D11); the audit sits before sign-in and first value (carried gap 3, ruled not for Friday); the intro's top 60% is empty by design (C row 16). Priority: carried. Acceptable as screens.

**D.14 Sign in** `SignInScreen.swift`. Purpose: Apple sign-in. Works: threshold → panel; Create with Apple / Continue with Apple only (V `:404-408`; the email form of D2 is gone, C `signin-apple-only/*-after.png`); error line and working state wired (V `RedesignOnboardingContainerView.swift:114-120`); Back returns to the deal (V `OnboardingState.swift:832-839`). Issues: the threshold's first state has no back (carried U-4; staged); "about" panel hard-codes "$9.99 a month or $79.99 a year" (V `:410`) which must match App Store Connect (N); the wordmark is sliced by the panel (carried D5). Priority: P2 (H-25 price literal). Acceptable otherwise.

**D.15 Permissions (Screen Time / Notifications / Health / Done)** `PermissionsScreen.swift`, model `RedesignPermissionsFlowModel.swift`. Purpose: explain, then ask. Works: explain-first, one request per tap, denial stays on step with its line, Done derived from services' facts (V model `:35-75,114-123`); "Shield only" row label for notifications (V `:881`) is honest about scope. Issues: (a) the notification step's three sentences are false (§A.7, V `:852-856`); (b) Health step "Earn the unlock through movement." names a mechanic the redesign path does not draw (V `:864`); (c) Done CTA "Set The Terms" is the only Title Case CTA (V `:873` vs `:872`, `ManifestoScreen.swift:354`); (d) Done footnote "in your profile" names a tab that does not exist (V `:874`); (e) Screen Time footnote "All of your information will stay on your iPhone." is broader than the app (session start/end events go to Firestore, FD-142(c)). Why: design law §8, and App Review reads permission copy. Priority: P0 (H-05, item a); P3 (c, d); P2 (b, e). Dependency: copy rulings for a, b, d, e; none for c.

**D.16 App selection ("What gets shielded.")** `AppSelectionScreen.swift`. Purpose: pick apps or categories. Works: two states (choose / set), Apps vs Categories explained (V `:187-190`), "Apple shows the list. Tithe only ever sees a count." (V `:183`). Issues: none new. Acceptable.

**D.17 Amount ("Set your Tithe.")** `AmountFutureScreen.swift`. Purpose: the value. Works: one hero figure, a range, Continue. Issues: caption "each time you reclaim" (V `:49`) reads as a recurring charge; sub "the amount that moves" (carried U-11). Priority: P1 (H-09). Dependency: copy.

**D.18 Link: consent** `LinkConsentScreen.swift`. Purpose: informed consent for read-only bank access. Works: three plain claims, deferral. Issues: "A 30 day look back / We look back 30 days to verify your transfer." vs 7 days + 1 grace (V `:373-374`; `witnessRule.js:29,48,95`); "when you break focus early" uses retired vocabulary (V `:370`); title "Link Your\nFinancial Account" is Title Case among sentence-case headlines (V `:369`). Priority: P1 (H-06, the number). Dependency: copy; confirm the backend constant is the one the founder wants stated.

**D.19 Link: choose ("Where does your Tithe go?")** Works: Continue disabled until a choice. Issues: Savings vs Investments differ only in words (carried A3). Acceptable pending that.

**D.20 Link: checking ("Which account does it leave from?")** Issues: five bank cards do nothing (carried); working state staged (U-10). Acceptable pending those.

**D.21 Link: complete** `LinkCompleteScreen.swift`. Purpose: confirm the linked account and the member's agreement to move money themselves. Works: the agreement row and footnote are the most honest lines in onboarding (V `:83-91`). Issues: **the headline is the fixture bank** for every member (V `:53,79`; `RedesignLinkFlow.swift:112-116` passes nothing). Why: a member who linked Ally reads "Chase Checking, ending 4289." on the screen that records their agreement; that is a trust break and, for a wary member, a reason to stop. Recommended: the screen takes the linked account's institution and mask from the flow's state (`RedesignLinkFlowModel` holds `sourceAccount`, V `RedesignOnboardingContainerView.swift:297-301`), and draws no headline when it has none. Priority: **P0 (H-02)**. Dependency: none (view + flow; no gated file; the mask format is a design choice, see §E).

**D.22 Charity picker ("Which cause?")** `CharityPickerScreen.swift`. Works: dark list, Continue gated (C `charityPicker-after.png`). Issues: five causes only (V `Charity.swift:13`) against "the cause you name"; no search. Priority: P2 (H-26, product question §I.7). Acceptable as a screen.

**D.23 Fit goal / D.24 Fit target.** Works: single-unit model, "How much?" with "This is what is carried if you step away early." (V `FitTargetScreen.swift:114`). Issues: the target is re-dragged on every terms screen anyway (V `SessionSetupView.swift:314-352`), so this screen's value is a seed. Acceptable.

**D.25 Paywall** `PaywallScreen.swift`. Purpose: the one purchase decision. Works: Terms/Privacy row, unreachable-store notice with retry, one-product handling, trial vs no-trial strings, restore (V `:234-297,362-384`; landed FD-135/136). Issues: none new beyond FD-130(c)'s open eye items. Acceptable.

**D.26 Starting schedule ("Your schedule.")** `StartingScheduleScreen.swift`. Purpose: accept a drafted weekly schedule. Works: "Looks right" / "Start from nothing" (V `:96-99`). Issues: writes up to 14 blocks (V `RedesignOnboardingContainerView.swift:213-226`); Back is disabled after it to avoid duplicates (V `OnboardingState.swift:890-893`); the sub promises "Change anything now or later" (V `:97`) and "later" is Settings' old editor. Priority: P1 (H-13, with the Schedule tab). Dependency: FD-45/47.

**D.27 Celebration ("Your time is your own again.")** `CelebrationScreen.swift`. Works: one line, "Enter Tithe", the earliest hour stated when a draft was accepted (V `:76-78`). Issues: the sentence names a block the member cannot then find or edit from the Schedule tab; the success haptic (V container `:247-252`) is the only "celebration" and is within law. Priority: P2 (H-27: make the hour a reach). Acceptable.

### D.1 Post-onboarding gates

**D.28 Screen Time gate** `GateScreenTimeScreen.swift`, mount `TitheApp.swift:824-853`. Purpose: block the app until Screen Time is back. Works: plain headline and sub. Issues: "Not now" does nothing (V `:850`); "Open Settings" opens the app's own iOS Settings page, which has no Screen Time control (V `SessionSetupView.swift:453-454`); the headline "Screen Time access was turned off." (V `:113`) is false for a member who declined at onboarding; Home's `shieldFailure` state with "Restore access" (a real re-request, V `HomeView.swift:360`; `HomeScreen.swift:1058`) sits underneath and is unreachable while this cover is up. Why: a member who declined once is trapped between a button that does nothing and a button that leads nowhere useful. Recommended: retire the app-level cover for the plain-unauthorized case and let Home's `shieldFailure` state carry it (the spec models it as a Home state, per the code's own comment V `:820-823`); keep the cover only for the 3-strike revocation. Priority: **P0 (H-03)**. Dependency: `TitheApp.swift` (not gated, but reads `focusAuthService`); a founder ruling on whether the app may be used unshielded (B10, open).

**D.29 Re-authorization modal (3 strikes)** shipped `ReAuthorizationModalView` (V `TitheApp.swift:839-841`). Issues: pre-redesign screen; no redesign variant (recorded in `must-fix-before-c7.md`). Priority: P2 (H-28). Dependency: Daniel's draw.

**D.30 Signed-out after onboarding** shipped `SignInView` (A `TitheApp.swift:614-617`). Issues: the old app; a member who signs out from Settings returns to it. Priority: P2 (H-29, fifth-tab family).

**D.31 Lapsed-member paywall** shipped `PaywallView` (A `TitheApp.swift:618-638`). Issues: old app; quotes fallback prices (FD-136 note). Priority: P2 (H-29).

**D.32 Store unavailable** `StoreUnavailableView` (A `TitheApp.swift:586-594`). Not-yet-checked visually. Listed for completeness.

### D.2 Home

**D.33 Home: empty** `HomeScreen.swift:772-795`. Purpose: first-run Home. Works: "Start with what your attention is worth." + one pill + the sub below the block (V `:1092-1093`). Issues: sub uses "session" ("Your first session starts the count."). Priority: P3 (vocabulary; copy ruling). Acceptable.

**D.34 Home: idle** `HomeIdleScreen.swift`. Works: the two-act layout, hero line, one pill, reclaimed-this-month card (V `:324-328`). Acceptable. Issue only: the pill opens a three-step flow (H-10).

**D.35 Home: idle + carried card / day-7 alert** `HomeScreen.swift:899-973`. Works: progress card with delivered / target / days remaining; empty modules disappear (V `:960`). Issues: the alert card's tap opens the dead settle screen (§A.3); alert copy "Keep it open, or settle it another way" promises a way that does not exist (V `:1098`). Priority: **P0 (H-01)** via D.61.

**D.36 Home: upcoming (>1 h)** `HomeScreen.swift:845-897`. Works: idle statement plus one cell "<Day> <time> to <time>" with "<$N> to <path> if it ends early" (V `RedesignHomeMapping.swift:368-371`). This is the only place a block's price is stated. Issues: tap pushes the old `ScheduleMonthView` (V `HomeView.swift:373,1045-1049`). Priority: P2 (H-14).

**D.37 Home: starting soon (<1 h)** `HomeSoonScreen`. Works: "You start reclaiming in N minutes." / "N apps will be shielded until X." (V `RedesignHomeMapping.swift:354-355`). Issues: no price line here (the >1 h cell has one); no skip / start now; "View terms" → old month view. Priority: P1 (H-15). Dependency: a ruling on whether a block can be skipped for the day from Home.

**D.38 Home: session active** `HomeScreen.swift:558-647`. Works: headline, remaining figure, tiles (apps shielded, "$N Future if ended early"), View terms / End early at 44pt (U-3 landed) (C `pictures/homeActive.png`). Issues: unreachable in Release behind the locked cover (carried gap 1; staged); "End early" from here enters at gate 2, skipping gate 1 (STATUS caveat on the staged branch: `SessionService.requestEarlyExit()` `:744-753`). Priority: carried P0 (gap 1). The screen itself: excellent.

**D.39 Home: just reclaimed** `HomeReclaimedScreen`. Works: "<duration> came back to you." / "Finished at <time>." (V `RedesignHomeMapping.swift:356,362`). Issues: the widget label "moved to Future \u{2014} pending" carries an em dash (V `:363`), against the no-em-dash rule; whether the state is ever resolved live is N. Priority: P2 (H-30).

**D.40 Home: action outstanding (standard card)** `HomeScreen.swift:507-556`. Works: reclaimed figure above the card only when known (V `:518`); one pill. Issues: "to Future" / "Complete transfer" for a gift (carried gap 2; staged); no deadline (carried U-12; staged); notice line variants (withdrawn, check failed) render once and retire (V `:821-836`). Priority: carried.

**D.41 Home: action outstanding (lapsed)** `ObLapsedScreen` (V `RedesignHomeFlow.swift:126-141`). Works: honest headline and sub (C `obLapsed-after.png`). Issues: "View details" is a quiet link whose destination is the ledger (N: not traced); the screen replaces Home entirely with no tab bar context (C: no bar in capture; N in-shell). Priority: P2 (H-31). Acceptable copy.

**D.42 Home: transfer pending** `ObPendingScreen`. Issues: "On its way to X." and "two business days" (§C.5). Priority: P1 (H-07). Dependency: copy.

**D.43 Home: transfer settled** `HomeScreen.swift:733-756`. Works: figure, "Settled", outline Done, recedes after 24 h (A `ObligationSurface.swift:14`). Issues: "reached Future" for a gift (carried). Acceptable otherwise.

**D.44 Home: shield failure** `HomeScreen.swift:476-505`. Works: eyebrow / headline / "Restore access" with a real re-request. Issues: unreachable (D.28). Priority: with H-03.

**D.45 Home: unreadable** `HomeScreen.swift:797-813`. Works: distinct from empty; outline "Try again". Acceptable.

### D.3 Setup flow (from "Start reclaiming")

**D.46 Terms screen** shipped-restyled `SessionSetupView.swift`. Purpose: set the session's terms. Works: path pill opens the chooser (V `:564-608`); amount and fitness targets on one curve; Length editor sheet; apps row; Screen Time and Health gates explain before asking (V `:435-464,406-421`); every start refusal now answers (FD-103 landed). Issues: (a) a second token family, a drop shadow and `TitheDark.blue` unit pills (V `:365,540,704-715,762`); (b) Date "Today" and Starts "Now" are fixed rows that look like settings (V `:810-811`): no way to schedule from the one place a member sets terms; (c) 12-hour "Ends" here, 24-hour "Time" on the next screen (V `:795` vs `RedesignSessionLoopMapping.swift:83`); (d) the slider writes the standing amount silently (V `:914`), so every scheduled block is re-priced; (e) the `.screenTimeGate` refusal at Review is silent to the member (V `RedesignSetupFlow.swift:137-142`, "parked"); (f) an alert titled "Screen Time Access Required" (V `:436`) is the only system alert in the loop and uses Title Case. Why: this is the daily screen; it is where the product's visual identity is weakest and its mental model (standing vs session terms) is most muddled. Recommended: rebuild on the redesign primitives (there is a node, `SessionSetupScreen.swift`, not mounted); make Starts a real control or remove the row; state on the screen that the amount becomes the standing Tithe, or stop persisting it; one time format app-wide. Priority: P1 (H-11 tokens/format), P1 (H-12 standing-amount write), P2 (H-32 silent Screen Time refusal). Dependency: Daniel's terms node; a ruling on standing vs session amount (§I.2).

**D.47 Paths step** `CommitPathsScreen` (V `RedesignSetupFlow.swift:59-70`). Works: three panels naming each path's real destination (V `:206-224`). Issues: forced on every start (carried gap 8); a path can be picked whose destination is absent ("Redirecting to your chosen cause", V `RedesignSessionLoopMapping.swift:55,142`) and the flow does not route to the picker or the link; selection shown as a 9pt dot (carried U-7). Priority: P1 (H-10 skip when set; H-16 route to the missing setup). Dependency: ruling on the commitment ceremony.

**D.48 Review + slide** `CommitReviewScreen`. Works: four fact cells, one gesture, "Nothing moves unless you end early." (V `CommitFlowSessionScreens.swift:323-324`); the empty-apps case opens the picker (U-6 landed, V `RedesignSetupFlow.swift:143-150`). Issues: uppercase headline (C `commitReview.png`) is the only uppercase headline in the app; 24-hour time; the fine print is illegible over the stand-in photograph (carried); "Slide to commit" / "commit" is not in the vocabulary (V `SessionLoopControls.swift:334-335`). Priority: P2 (H-33 case + format), copy ruling on "commit". Dependency: real photograph.

### D.4 Active session

**D.49 Shield cover** `ShieldScreen` via `RedesignShieldFlow.swift`. Works: session name by hour, "Redirecting to <path>", dial, clock, "left to reclaim". Issues: primary pill "Stay focused" does nothing but a haptic (V `:33`; CLAUDE.md Do-NOT #6 says no prominent CTA on an active screen, and this one is both prominent and inert); no dismiss (carried gap 1; staged); clock "1:12" reads as a time of day (V `RedesignSessionLoopMapping.swift:164-167`); re-rendered per minute (V `:25`) while CLAUDE.md's animation rule says the countdown ticks per second (the rule and the screen disagree; the screen is calmer and I would keep it, but the rule should say so). Priority: carried P0 (gap 1) + P2 (H-34 clock format).

**D.50 OS shield** `ShieldConfigExtension`. Works: "In session" / "Reclaiming" per ownership (V `ShieldCopy.swift:65-94`). Issues: no route back to Tithe (ruled area, FD-121, once). Acceptable.

**D.51 Live Activity** `SessionLiveActivityController` (A). Works: countdown and consequence line; absent during the earn-back lock by design. Not-yet-checked visually. Acceptable.

### D.5 Exit chain

**D.52 Gate 1: commit unlock** `CommitUnlockScreen`. Works: back and "Keep reclaiming" both resume (V `RedesignExitChain.swift:30-35`). Issues: the ×4 / ×52 projection (§A.9). Priority: P1 (H-17). Dependency: design law §3 ruling; no gated file (`RedesignSessionLoopMapping.swift`).

**D.53 Gate 2: exit pending** `ExitPendingScreen`. Works: the amount is not named; the hold guards the step that drops the shields; Keep going is the primary. Issues: "What will you spend it on?" over a figure that is time, on a screen whose next step is money: the question reads as "what will you buy". On Fitness the hold counts a break that "Keep reclaiming" now gives back (FD-139(a) landed). Priority: P3 (copy ruling on the headline). Acceptable.

**D.54 Gate 3: exit confirm** `ExitConfirmScreen`. Works: amount first shown here; "Go back" restores shields. Issues: single tap on the irreversible step (carried U-13; staged, with the controller's caution that the label must state the gesture); "Move it and step away" states an action the app does not perform; no instruction. Priority: P1 (H-04). Dependency: copy; FD-138.

**D.55 Cover 5: consequence confirm** `ConsequenceConfirmScreen`. Works: names the destination account or cause. Issues: "Transfer pending / Tithe is watching for it." before any claim (V `ConsequenceScreens.swift:300-301`); for outcomes other than Future-owed and cause-completed the shipped `ConsequenceConfirmationView` draws (A `TitheApp.swift:995-999`). Priority: P1 (H-04). Dependency: copy.

**D.56 Donation hand-off (Safari)** (A `TitheApp.swift:942-964`). Issues: carried FD-127(3), FD-128(b), FD-130(b). Not re-found.

**D.57 Fitness exit (redesign, two cards)** `FitnessExitScreen`. Status: never drawn in this tree (§A.6). When it draws: "How do you want to settle it?" with "Carry it forward" / "Keep reclaiming" (V `SessionExitScreens.swift:320-347`), deck adjustable for VoiceOver (landed). Issue: "Keep reclaiming" is not a way to "settle it"; the headline asks a question one card does not answer. Priority: P3 (copy). Dependency: FD-139(b).

**D.58 Fitness exit (shipped)** `FitnessExitDecisionView`. Issues: pre-redesign tokens (V `:306-310`); "Your session ended early." while the session can still be continued (V `:304`; A `SessionService.swift:868-957`); "Second early exit this week." on a first break (V `:340`); three options where the redesign draws two; "Continue session" reversal (V `CopyBank.swift:2236`). Priority: **P0 (H-35, carried FD-139/140)**. Dependency: founder's choice between (b) and words-only; then Daniel's draw of the three-option node if earn-back stays.

**D.59 Earn-back lock** shipped `ActiveSessionView(showsSecondary: false)`. Issues: old screen; "Stay focused" no-op; chevron hides the cover (A `ActiveSessionView.swift:272-280`) so Home is reachable here but not in a normal session (inconsistent); no Live Activity; whether goal progress is shown is N. Priority: P1 (H-36). Dependency: Daniel's draw (FD-36).

**D.60 Terminals: SessionComplete / ConsequenceCarried (open, expired) / ConsequenceCompleted** `RedesignTerminalFlow.swift`. Works: "<duration> reclaimed. / Finished on its own. Nothing is due." (V `SessionExitScreens.swift:242-243`); carried block with delivered / of target / window line; one Done; arrival cue haptic + optional sound (V `:76-79`). Issues: the carried open state says "2 days remaining" while the record also has a day-7 alert and a day-14 lapse the member is never told; the expired variant's wording is carry-forward over an earn-back phase (recorded G15). Priority: P2 (H-37 one dates line). Acceptable otherwise.

### D.6 Obligation surfaces

**D.61 Debt settle ("Choose how to settle it.")** `ObDebtSettleScreen` via `RedesignDebtSettleFlow`. Purpose: settle a carried gap. Issues: both choices only dismiss (V `RedesignDebtSettleFlow.swift:27-28`); "Give instead" shows a dollar value for a Fitness obligation (V `RedesignObligationMapping.swift:203-208`; CLAUDE.md Do-NOT #12); "Stays open. No deadline changes." is false against day-14 (V `ObligationScreens.swift:277`; `FitnessDebt.swift:302`); eyebrow "Carried N days" fine. Why: a member on day 7 is invited to decide, decides, and nothing happens; the next open shows the same card. Recommended: until FD-6 is ruled, the alert card should not open a decision screen (route it to the carried record instead), or the screen should carry only the choices the engine supports. Priority: **P0 (H-01)**. Dependency: FD-6 (founder); `HomeView.swift` and the flow file, neither gated.

**D.62 Fulfil (linked / not linked / gift)** `FulfillScreen` + `RedesignFulfillFlow`. Works: honest footnote; From/Into rows; working label; gift arm omits the bank language (hunt #20 landed). Issues: not-linked arm tells the member to link and offers no control (carried gap 6); "Confirm on my word" visibility rule is right (V `RedesignObligationMapping.swift:179-184`) but for Philanthropy the only route is "Give now" (carried FD-130(b)); large empty band (carried FD-129(f)); deadline line staged (U-12). Priority: carried P1 (gap 6).

**D.63 Ledger ("Every Tithe.")** `LedgerScreen` via `RedesignLedgerFlow`. Works: status words per state (V `RedesignObligationMapping.swift:58-73`), "Opened 2 hours ago" then a date. Issues: "Verified" and "Settled" both mean finished (carried C6); LAPSED rows look like SETTLED rows (carried D20); Settings' "Tithe History" opens the shipped `LedgerView` instead (A `SettingsView.swift:771`): two ledgers. Priority: P2 (H-38 one ledger).

### D.7 Tabs

**D.64 Schedule (normal / empty / permission / unreadable)** `ScheduleScreen.swift`, `RedesignScheduleTab.swift`. Works: week grid from the member's own blocks only, no calendar events (V mapping `:92-95`); "Nothing scheduled." with no zero (V `:401`); degraded states distinct. Issues: read-only (carried gap 5); no block detail, no price, no path; permission takeover keyed to calendar sync, fine; unreadable's "Try again" is a no-op in the shell (V `:78-80`) and sits under the tab bar (carried U-1; staged). Priority: carried P1 (gap 5), P1 (H-13 price/path visibility per block).

**D.65 Clarity (record / empty / unreadable)** `ClarityScreen.swift`. Works: one hero figure "reclaimed all time"; "Where it went"; empty and unreadable distinct; habits card with "Marked on your word. Never verified."; audit card with Retake. Issues: "84% of your 50h standard" is a completion percentage on a reflective surface (V `:707-708`; design law §4 "Do not elevate ... completion scores"); the unreadable line "Nothing is lost." is false after a failed retake (carried FD-129(d)); "Retake" opens the shipped `AuditRetakeView` cover (A `RedesignClarityTab.swift:65-71`). Priority: P2 (H-39 standard %; a product question §I.8).

**D.66 Habits flow (list, quiz ×3, proposal, custom, bind, shield hold, lifted, empty, unreadable)** `HabitsScreens.swift`, `RedesignHabitsFlow.swift`. Works: attestation-only, explicit; empty/unreadable distinct. Issues: bind screen reachable with a dead switch (carried U-8; staged); shield-hold copy "The shield holds until you've marked all five." describes a binding the service has off (A `HabitsService.swift:125`; `HabitsScreens.swift:1655`); a second habits UI under Settings (A `SettingsView.swift:1026`). Priority: carried + P2 (H-40 one habits surface).

**D.67 Audit retake (shipped cover)** `AuditRetakeView`. Not-yet-checked visually; old app by file location. P2 (H-29 family).

**D.68 Community (feed / quiet)** `CommunityScreen.swift`. Issues: carried gap 10 (headline "Members, this week." over unattributed editorial; "Share" is a label; bundled fallback shown as live). Reader is the shipped `CommunityPieceReaderView` (A `RedesignCommunityTab.swift:24-29`). Priority: carried P1.

**D.69 Settings (fifth tab)** shipped `SettingsView.swift`. Purpose: everything else. Issues: carried gap 9 (old tokens, 13 sections, Light appearance with no effect on four fixed-dark tabs, "SHIELD GROUND" read only by the old active view, second habits screen). New: (a) "Remove linked accounts" dialog text (§A.7; V `:758`) and its silent failure (V `:821` `guard ok else { return }`); (b) Method row → `MethodSwitcherSheet` "Finish your session first. Your method can't change mid-commitment." (V `Screen6_Redirect.swift:303`) uses "commitment" and "method", neither in the vocabulary; (c) Cause row → light `Screen9C_CharityPicker` (V `:168`; carried FD-129(e)); (d) "Absence Notifications" toggle backs a `notifStreaksEnabled` key (A `:71,1146`) whose scheduler was removed (V `NotificationService.swift:202-207`): a switch for nothing; (e) delete-failure alert landed (P-57). Priority: P1 (H-18 dialog text), P2 (H-41 dead toggle, H-42 silent revoke failure), carried P1 (gap 9).

**D.70 Settings sub-surfaces:** `ScheduleListView` + `ScheduleEditorView` (day, time, apps; delete without confirmation, carried C11); `StartingScheduleFlowView` (the intake, from "Add a starting schedule"); `CalendarChooserView`; `FitnessGoalEditorSheet`; `MonthlyStandardEditorSheet`; `HabitsView`; `ValuesQuizContainerView`; `AuditHistoryView`; `LedgerView`; presets; session history; `UpsellModalView`. All shipped. Priority: P2 (H-29 family, after launch, Daniel's Profile drawings exist in `ProfileScreen.swift` / `SettingsScreens.swift` and are unreachable in Release, V: only `DebugScreenRouter.swift:841-851` constructs them).

**D.71 Schedule month view (from Home)** shipped `ScheduleMonthView` (V `HomeView.swift:1048`). Issues: old app reached from a redesign cell. Priority: P2 (H-14).

---

## E. Design-system audit

System-level rules, not patches. Each rule names the evidence that made it necessary.

**E.1 One token family per surface, one family per app.** Three are live: `TitheColors`/`TitheTypography` (redesign), `TitheDark`/`TitheType` (V `SessionSetupView.swift:365,637,704`; also `MethodSwitcherSheet` per A), `TitheColors.immersive*` + `TitheSpacing` + `AppColor.mist` (V `FitnessExitDecisionView.swift:296,306`; `Screen6_Redirect.swift:168`; `SettingsView.swift`). Rule: no Release-reachable screen draws from `TitheDark`, `AppColor` or `immersive*`; the linter already proves token usage, so add the family to what it proves.

**E.2 One time format.** 12-hour with meridiem on the terms screen (V `SessionSetupView.swift:795`), 24-hour on the review (V `RedesignSessionLoopMapping.swift:83`), "until 11." on Home (C `homeActive.png`), "1:12" remaining on the shield (V `:164-167`). Rule: times of day use the member's locale (`Date.FormatStyle`, never a fixed `en_US_POSIX` pattern); durations use `fmtDur`; a remaining-time figure never looks like a clock.

**E.3 Headline case.** Sentence case everywhere except the review's uppercase (C `commitReview.png`) and two Title Case strings ("Set The Terms", "Link Your Financial Account"). Rule: sentence case for every headline and CTA; tracked caps only in `TitheMicroLabel`.

**E.4 Card treatments on Home.** Four fills/radii within one screen: 0.44 fill, radius 20, border 0.20 (V `HomeScreen.swift:547-553`); 0.38 fill, radius 16 (V `:675-681`, `:700-706`); 0.38 fill, radius 22, border 0.16 (V `:1004-1010`); cream, radius 18 (V `:943`). Each is prototype-faithful; together they read as four components. Rule: two surfaces (glass tile, record card) with named tokens; the butter card is the one exception and stays.

**E.5 Elevation.** "No drop shadows" (CLAUDE.md) vs the terms screen's `Elevation.floatingControl` (V `SessionSetupView.swift:711`) and the OS shield exception. Rule as written; the terms rebuild removes the knob shadow.

**E.6 Controls that do nothing must not look like controls.** "Stay focused" pill (V `RedesignShieldFlow.swift:33`); "Not now" on the gate (V `TitheApp.swift:850`); "Try again" on Schedule unreadable (V `RedesignScheduleTab.swift:78-80`); "Shielded" pills on the week grid (A); "Share" tag (carried C3); the debt-settle deck (V). Rule: a primitive that receives an empty closure renders as text, not as a button (make `TithePillButton` and `TitheQuietLink` refuse a no-op action in Debug).

**E.7 Fixture literals never reach a live route.** `LinkCompleteScreen.Copy.headline` (V `:79`); `SessionSetupScreen.Copy.pathDestination` "Chase savings 4021" and "$500" (V `:323,329`, unmounted today); `CommunityScreen.Copy.presenceCount` "3" (V `:282`, mapped); `ScheduleScreen.Copy.month` "August" (V `:393`, mapped). Rule: every `Copy` literal that a mapping is supposed to replace is a parameter with no default, so a live route that forgets it fails to compile.

**E.8 Gesture controls state their gesture.** The knob (unmounted), the slide (has an arrow and "Slide to commit"), the hold buttons ("Hold to step away", "Hold to delete") — but staged U-13 would make gate 3 a hold under a label that does not say hold (FD-138 caution). Rule: a hold or drag control's label names the gesture; VoiceOver gets the equivalent action.

**E.9 Back and dismiss.** Onboarding: chevron top-left (spine chrome). Setup: an X (V `SessionSetupView.swift:536-544`). Exit chain: back on gate 1 resumes; gate 2 has no back, only Keep going; gate 3 "Go back". Pushes from Home: `.titheRedesignPush()` chrome. Old screens: their own. Rule: one dismiss glyph for modals, one back glyph for pushes, and every cover states which it is.

**E.10 Photography.** Five images over ten screens (carried D10); stand-ins with third-party signage and banknotes (carried D9). Rule already in design law §12; the gate is the founder's eye before screenshots.

**E.11 Empty vs unreadable vs permission.** Done right on every tab and on Home (V). Keep. The one merge is the Community fallback (carried hunt #10).

**E.12 Contrast.** Redesign quiet ink 3.63:1 / 4.49:1 on paper grounds and the disabled pill 1.53:1 are known (carried D16, U-9). The old-screen family's contrast on `immersive*` tokens is not-yet-checked. Rule: 4.5:1 for any line the member must read to act; 3:1 for captions; disabled ink never below 3:1.

---

## F. Copy and terminology audit

Collisions and unclear CTAs. No wording proposed; each row names the string and the reason.

| # | String (file:line) | Problem |
|---|---|---|
| F1 | "Transfer pending" (`ConsequenceScreens.swift:300`) and "Transfer pending" (`ObPendingScreen.swift:147`) | Same words for unclaimed and claimed. |
| F2 | "Outstanding" / "Pending" / "On your word" / "Verified" / "Settled" / "Closed" / "Lapsed" (`RedesignObligationMapping.swift:58-73`) | Seven words for one record's life; "Verified" and "Settled" both mean done (carried C6). |
| F3 | "Move it and step away" (`SessionExitScreens.swift:185`) | The app moves nothing; the label promises the app's act. |
| F4 | "Tithe is watching for it." (`ConsequenceScreens.swift:301`) | Stated before a claim exists; the witness needs a claim. |
| F5 | "On its way to X." (`RedesignHomeMapping.swift:364`) | Asserts motion on an attestation. |
| F6 | "Your bank confirms within two business days" (`ObPendingScreen.swift:148`) | Number not in the system. |
| F7 | "A 30 day look back" / "We look back 30 days" (`LinkConsentScreen.swift:373-374`) | Window is 7 days + 1 grace (`witnessRule.js:29,48`). |
| F8 | "The shield arrives when you reach for the feed. / That is all Tithe will ever send you." / "No reminders. No encouragement. No streaks." (`PermissionsScreen.swift:852-856`) | The shield is not a notification; reminders and summaries exist. |
| F9 | "You can change any of this later in your profile." (`PermissionsScreen.swift:874`) | The tab is "Settings". |
| F10 | "Set The Terms" (`PermissionsScreen.swift:873`) | Title Case; every other CTA is sentence case. |
| F11 | "each time you reclaim" (`AmountFutureScreen.swift:49`) | Reads as a per-session charge. |
| F12 | "$25" / "Twenty-five dollars" (`TheDealScreen.swift:74,80`; `PathConcreteScreen.swift:59,61`) | A value the member has not set, under "You set the value". |
| F13 | "You deliver it / On your own word" (`TheDealScreen.swift:88`) | Delivery is Health-verified. |
| F14 | "the cause you name" (`PathConcreteScreen.swift:61`) | Five causes to choose from. |
| F15 | "Stays open. No deadline changes." (`ObligationScreens.swift:277`) | Day-14 lapse exists. |
| F16 | "Give instead" with a dollar value on a Fitness gap (`RedesignObligationMapping.swift:206`) | Dollars on a Fitness obligation (Do-NOT #12). |
| F17 | "Your session ended early." (`FitnessExitDecisionView.swift:304`) | Not ended; "Continue session" resumes it. "session" is discouraged. |
| F18 | "Second early exit this week." on a first break (`FitnessExitDecisionView.swift:340`) | Off by one (FD-139(b)). |
| F19 | "This revokes your authorization for Tithe to debit your account ... Any tithe you already owe still stands." (`SettingsView.swift:758`) | No debit rail; "owe" banned. |
| F20 | "Finish your session first. Your method can't change mid-commitment." (`Screen6_Redirect.swift:303`) | "method", "commitment", "session": none in the vocabulary. |
| F21 | "moved to Future \u{2014} pending" (`RedesignHomeMapping.swift:363`) | Em dash. |
| F22 | "Slide to commit" / "Release to commit" (`SessionLoopControls.swift:334-335`) | "commit" is not a member word in the law; the review screen's own note says "Nothing moves". |
| F23 | "Stay focused" (`CommitFlowSessionScreens.swift:456`; `ShieldCopy.swift:215`) | "focus" is retired vocabulary in the app's own list; the control is inert. |
| F24 | "Your Week in Focus" (`NotificationService.swift:592`) and "Session complete." (`:181`) | Retired vocabulary in notifications. |
| F25 | "FOCUS SCHEDULES", "SESSION" (`SettingsView.swift:160,1111`) | Carried (gap 9). |
| F26 | "Which account does it leave from?" then "Checking" as a row fallback (`RedesignObligationMapping.swift:115`) | Assumes the source type. |
| F27 | "Take My Tithe" (`ShieldPhaseScreens.swift:181`) | Final by ruling; on an unmounted screen. The founder should know the string ships nowhere today. |
| F28 | "Redirecting to your chosen cause" (`RedesignSessionLoopMapping.swift:55`) | Names a cause that has not been chosen. |
| F29 | "What will you spend it on?" (`SessionExitScreens.swift:98`) | Over a time figure, one screen before a dollar figure: reads as a purchase. |
| F30 | "How do you want to settle it?" with a "Keep reclaiming" card (`SessionExitScreens.swift:320,342`) | One answer does not settle anything. |

**Terminology rules (proposed as rules, not strings):**
1. One word for an unclaimed money obligation, one for a claimed one, one for a verified one; the same three on Home, the ledger, cover 5 and the pending screen.
2. A CTA names what the member's tap does, never what the app cannot do.
3. A number in copy is read from the constant that governs it (`WitnessRule.windowDays` already does this for one line, V `CopyBank.swift:1866`; extend to every window, day count and price).
4. Brand exemption from the three-question test is not an exemption from truth (already the founder's rule); F7, F8, F12, F13, F14 fall under it.
5. Retired words ("window", "focus", "session", "commit", "method", "owe") are grepped in a test over every Release-reachable string, including the shipped screens the redesign still mounts.

---

## G. Missing states and edge cases

Inventory; what the member should see and do. Labels as above.

| # | Case | Today | Should |
|---|---|---|---|
| G1 | Path set, destination absent (Future unlinked / Philanthropy no cause) at session start | Review names a placeholder (V F28); exit proceeds; fulfil offers no link (carried gap 6) | The paths step routes to the missing setup before Review. |
| G2 | Amount dragged on one session re-prices scheduled blocks | Silent (V `SessionSetupView.swift:914`) | State it, or scope the drag to the session (§I.2). |
| G3 | Scheduled block starts during a manual session | Engine refuses adoption (A); extension shields regardless (TITHE.md); ownership outcome N | One owner; Home says which block is running and on what terms. |
| G4 | Member opens Tithe with <15 min left in a block | Shield with no session, nothing to end (TITHE.md B-14) | Home names the block and its end; no "End early" is offered. |
| G5 | Screen Time declined at onboarding | App-level gate with a dead "Not now" (V) | Home `shieldFailure`; the app usable unshielded or not by ruling (B10). |
| G6 | Screen Time revoked mid-session (strikes) | Shipped modal (V) | Redesign variant (Daniel). |
| G7 | Unclaimed money obligation past day 7 | Stays "Outstanding" forever, no lapse, no deadline line (V `ObligationPolicy.swift:86-88`) | Lapse without a claim, or show the window from day 1 (staged U-12 shows it only while unlapsed). |
| G8 | Gift completed, return link never fires | Outstanding forever; "Give now" only (carried FD-130(b)) | Attest after window (staged option 1) until server confirmation exists. |
| G9 | Gift completed, then a second "Give now" | Every.org reopens; a second gift possible | Once completed, the record must not offer the gift again. N whether `.completed` hides the CTA. |
| G10 | Carried gap on day 7 | Alert card → dead decision (V) | A real decision, or no decision. |
| G11 | Carried gap on day 14 | Lapses silently (A `SessionService.swift:1803-1814`); no terminal, no notice | Home line stating it closed, once. |
| G12 | Two consequences open (a Future obligation and a carried gap) | `ObligationSurface` picks one (A `:16-46`); the standing card is a section (V) | Both visible; verified as coexisting: N. |
| G13 | Kill the app on gate 2/3 (money) then let time run out | Records a full completed session (FD-140 note) | The decision survives the kill (staged for Fitness only). |
| G14 | Kill the app on the Fitness settle screen | Resumes as active with no shield (FD-139 note; staged "settle survives a kill") | Same. |
| G15 | Shield restore fails twice on "Keep going" | Session ends with no consequence (A `SessionService.swift:909-924`) | Tell the member the shield could not be restored and why the session ended. N whether any line is shown. |
| G16 | Phone off through the scheduled end | `autoComplete` records at the scheduled end (A `:1695-1765`); completion notice never fires (carried gap 7) | Schedule the notice at start. |
| G17 | Timezone change during a block | Tail of one block lost by ruling (A `ScheduleService.swift:138-145`) | A one-line note in Schedule when the zone changed today: N whether anything says so. |
| G18 | System clock moved forward | `scheduledEnd` is wall-clock (A); a session completes early and records as completed | Compare against uptime or the Live Activity's clock; at minimum do not count a clock-jump completion as reclaimed. |
| G19 | Health revoked after a Fitness carry | Settle-on-delivery cannot read; the gap lapses at 14 days | The carried card says Health is off (unreadable, not zero). N whether it does. |
| G20 | Notifications denied | Nothing re-asks; scheduled reminders silently do not fire | Schedule tab or Settings states reminders are off. |
| G21 | Second Apple Account on the same phone | Inherits the ledger (FD-130(a), deferred) | Purge on member change (parked). |
| G22 | Lapsed subscription mid-session | N: whether Gate 3 waits for `phase == .idle` (A `TitheApp.swift:618`) so the session finishes first | Confirm on the walk. |
| G23 | Offline at "I've made the transfer" | N | The working label must resolve to a "couldn't check" line, not hang. |
| G24 | Empty app selection at a scheduled block | The extension shields nothing (N) | Schedule shows the block as "no apps" rather than "Shielded". |
| G25 | Member has only Fitness | Every money surface is absent (V: stake tile absent, `HomeScreen.swift:580`); the Settings "YOUR TITHE" section still shows account-linking rows (A `SettingsView.swift:581-808`, conditional N) | Fine on Home; confirm Settings hides money rows for Fitness. |
| G26 | Member has only Philanthropy | Fork line "Your Tithe goes to a worthy cause" fine; Settings' cause picker is the old screen (V) | Same picker everywhere. |
| G27 | A fourth path or a second commitment type | `RedesignOnboardingPath.allCases` drives the fork (V `ForkScreen.swift:148`); the exit chain branches on `TitheMethod` in three places (`RedesignExitChain.swift:99-104`, `RedesignTerminalFlow.swift:29,89-92`, `RedesignObligationMapping.swift:132-150`) | Scales to a path with a money-or-not flag; a non-time commitment type (e.g. a daily cap) does not fit `SessionPhase`. |

---

## H. Accessibility audit

Carried and landed (do not re-find): the VoiceOver wave landed 2026-09-21 (announce screen changes; adjustable settle deck; dial ticks and carried track hidden; fact rows combined; Settings switches labelled), per STATUS; the second wave is staged. The hold-button dwell for assistive activation is a founder decision (G9). The Dynamic Type cap: cost named once (§A.10).

**Blocking (would prevent correct use for an assistive-technology member):**

| # | Finding | Evidence |
|---|---|---|
| HA-1 | The Screen Time gate presents a focusable button ("Not now") that does nothing; VoiceOver reads it as a control | V `TitheApp.swift:850`, `GateScreenTimeScreen.swift:116` |
| HA-2 | The debt-settle screen presents a decision that VoiceOver can now operate (adjustable deck) and that still does nothing | V `RedesignDebtSettleFlow.swift:27-28` |
| HA-3 | The fixture headline "Chase Checking, ending 4289." is read aloud as the member's account | V `LinkCompleteScreen.swift:53,79` |
| HA-4 | The shipped screens the redesign mounts (FitnessExitDecisionView, ActiveSessionView earn-back, SettingsView, Screen9C, ScheduleMonthView, SignInView, PaywallView, ReAuthorizationModalView) were outside the 2026-09-21 audit's scope except SettingsView and Screen9C; their VoiceOver order, labels and contrast are not-yet-checked | N |
| HA-5 | "Stay focused" is the primary pill on the active cover and announces as a button with no result; a VoiceOver member has no way to learn it is inert | V `RedesignShieldFlow.swift:33` |

**Enhancement:**

| # | Finding | Evidence |
|---|---|---|
| HA-6 | The stake slider is adjustable (V `SessionSetupView.swift:728-738`) but its value announces a bare figure without the unit on Fitness (`heroBigValueText` is the number only, V `:631`) | V |
| HA-7 | Gate 2's hold button has an assistive activation that fires immediately (G9, ruled); the label "Hold to step away" then misdescribes the assistive act | V `TitheHoldButton.swift:201-211` (carried) |
| HA-8 | Reduce Motion: setup transitions honour it (V `RedesignSetupFlow.swift:186-190`); one transition ignores it (carried D18, landed per README order 1) | V |
| HA-9 | Colour: LAPSED vs SETTLED rows differ by tint only (carried D20); the ledger's one tinted status is `isPending` (V `RedesignObligationMapping.swift:66`) | V |
| HA-10 | Touch targets: 44pt sweep landed; the review's back chevron and three others at 34 to 42pt (carried D14/B-23) | A |
| HA-11 | The shield clock "1:12" is announced as "one twelve", indistinguishable from a time of day | V `RedesignSessionLoopMapping.swift:164-167`; announcement N |

---

## I. Product questions that need decisions

**I.1 Should the app be usable at all without Screen Time?**
Why it matters: today a member who declines is walled by a gate with a dead button (§D.28). Options: (a) usable, unshielded, with Home's `shieldFailure` state and every start refused with the existing prompt; (b) walled, but with a working "Not now" that means "quit"; (c) walled, no Not now, one honest button. Tradeoffs: (a) matches the HIG (never block the whole app for a permission the core loop can explain at the point of need) and design law §8 ("Never imply that access is required for parts of the product that can function without it"; Clarity, Community, Schedule and Settings all function); (b) and (c) keep the "one requirement" stance. Recommended default: (a).

**I.2 Is the Tithe amount a standing value or a per-session value?**
Why: the slider on every terms screen rewrites the standing amount that scheduled blocks then run on (V `SessionSetupView.swift:914`). Options: (a) standing; the terms screen shows it as a fact with a "change" affordance that states the scope; (b) per session; the standing value lives in Settings only; (c) both, stated. Tradeoffs: (a) fewest decisions per day (choice architecture: a strong default the member set once); (b) matches what the screen looks like today but re-prices nothing silently. Recommended: (a), with the paths step removed when a path exists (gap 8) so a start is terms → slide.

**I.3 Where does a member schedule a session?**
Why: the Schedule tab is read-only; the terms screen cannot start later; the editor is in Settings on the old app. Options: (a) Schedule tab gains add/edit with the shipped editor pushed (gap 5's smallest fix); (b) the terms screen gains a Starts control and writes a one-off block; (c) both. Tradeoffs: (a) is the IA the tab's name promises; (b) is where the intent arises. Recommended: (a) now, (b) after launch.

**I.4 What is a block's price, and where is it stated?**
Why: adoption runs on standing terms and ending early costs the Tithe; nothing on Schedule or HomeSoon says so; the >1 h Home cell does. Options: (a) every block row carries "<$N> to <path> if it ends early"; (b) a single rules line on the tab; (c) nothing. Recommended: (a) on the agenda rows and HomeSoon; the string already exists (`upcomingNoteFormat`, V `RedesignHomeMapping.swift:368`).

**I.5 What should gate 3 say and do?**
Why: "Move it and step away" promises the app's act; the instruction is two screens away. Options: (a) gate 3 carries the instruction rows (amount / from / into / by) and a hold whose label names the member's act; cover 5 is retired; (b) keep gate 3 as is and put the instruction on cover 5; (c) as today plus the deadline (staged U-12). Tradeoffs: (a) one fewer screen, the decision and its terms in one place (HIG: confirm destructive actions with the specifics); (b) preserves the drawn node. Recommended: (a).

**I.6 May a first Fitness break offer earn-back?**
Why: FD-139(b) vs FD-140(b), mutually exclusive, both staged. Options: (a) redesign two-card (carry / keep reclaiming) for a first break, three-option shipped screen for repeats; (b) words-only fix, the shipped three-option screen for all breaks until Daniel draws a three-option node. Tradeoffs: (a) introduces a never-seen screen and takes away an option; (b) keeps the old visual system for every Fitness exit. Recommended: (b) for submission, then draw one redesign Fitness decision with all three options and retire the shipped screen.

**I.7 Is "the cause you name" five causes, or any cause?**
Why: onboarding promises naming; the picker offers five (V `Charity.swift:13`); Every.org can take any slug (V `DonationService.swift:81` per TITHE.md). Options: (a) five, and the onboarding lines say "a cause"; (b) search over Every.org; (c) five plus a "suggest one" path. Recommended: (a) for launch (copy), (b) after.

**I.8 Does "84% of your 50h standard" belong on Clarity?**
Why: design law §4 forbids elevating completion scores; the standard is member-set (Settings "Monthly standard"), which is the argument for keeping it. Options: (a) keep, as a member-set target; (b) show the standard as a line, never as a percentage; (c) remove. Recommended: (b).

**I.9 Should a carried gap ever be settled with money ("Give instead")?**
Why: FD-6 unruled; the screen exists and does nothing. Options: (a) rule yes and wire it; (b) rule no and remove the card's destination; (c) leave the dead screen. Recommended: (b) for launch.

**I.10 Should an unclaimed obligation lapse?**
Why: it never does (G7), so the "7 days passed" screen and the staged deadline line never reach the member who ignores the card. Options: (a) lapse at day 7 regardless of claim; (b) never lapse, show the window from day 1; (c) as today. Recommended: (a); it is what the backend's window already means.

**I.11 One ledger, one habits surface, one charity picker, one paywall, one sign-in.**
Why: each exists twice (D.63, D.66, D.22/D.69, D.25/D.31, D.14/D.30). Options: mount the redesign one from Settings now (ledger, charity, habits are un-gated views) and leave paywall/sign-in for after. Recommended: that.

**I.12 What does "Stay focused" do?**
Why: staged "stay focused returns home" gives it a job; the label still says a different one, and "focus" is retired. Options: (a) rename by the numbered process and make it dismiss; (b) remove the pill and keep "Unlock options" plus a dismiss glyph. Recommended: (b) (Do-NOT #6: no prominent CTA on an active screen).

---

## J. Prioritized remediation plan

Classification: **P0** prevents correct use, serious trust risk or a broken flow; **P1** materially harms comprehension or the core UX; **P2** meaningful usability or design-system improvement; **P3** polish. "Carried" items keep their prior IDs and are counted separately. Dependencies respected: copy rulings precede any string change; gated files are proposals only; Daniel's draws precede new nodes.

### J.1 Product-logic fixes

| ID | Pri | Item | Depends on |
|---|---|---|---|
| H-01 | P0 | Day-7 alert card opens a decision that writes nothing (D.61) | FD-6 ruling (§I.9); `HomeView.swift`, `RedesignDebtSettleFlow.swift` (not gated) |
| H-03 | P0 | Screen Time gate: dead "Not now", "Open Settings" to nowhere, Home `shieldFailure` unreachable (D.28) | §I.1 ruling; `TitheApp.swift` (reads `focusAuthService`, not gated) |
| H-35 | P0 (carried FD-139/140) | Every Fitness break reads as a repeat; old screen; "Second" on a first (D.58) | founder's choice (§I.6); `SessionService.swift` + pinned view |
| gap 1 | P0 (carried) | Active cover locks the member out | staged "stay focused returns home"; FD-35 |
| gap 2 | P0 (carried) | Gift card says "to Future" | staged home-gift-card |
| FD-130(b) | P0 (carried) | Gift with no return stays open forever | staged option 1 |
| H-16 | P1 | Path picked with no destination is not routed to its setup (G1) | `RedesignSetupFlow.swift` |
| H-12 | P1 | Terms slider silently rewrites the standing amount (G2) | §I.2 ruling |
| H-10 | P1 (carried gap 8) | Paths step forced on every start | ruling on the ceremony |
| H-19 | P1 | Unclaimed obligation never lapses; deadline never shown (G7) | §I.10; `ObligationPolicy.swift` is gated → proposal |
| H-20 | P1 | Completion notice fires in-process only (carried gap 7) | `SessionService.swift` gated → proposal |
| H-21 | P2 | Money-path kill on a gate then run-out records a completed session (G13) | gated → proposal |
| H-22 | P2 | Clock-jump completion counts as reclaimed (G18) | gated → proposal |
| H-42 | P2 | "Remove linked accounts" failure is silent (D.69) | `SettingsView.swift` |
| H-41 | P2 | "Absence Notifications" toggle backs nothing (D.69) | `SettingsView.swift` |

### J.2 UX architecture fixes

| ID | Pri | Item | Depends on |
|---|---|---|---|
| H-04 | P1 | Gate 3 + cover 5: decision without instruction; label promises the app's act (§C.3, §I.5) | copy ruling; FD-138 (U-13 hold) |
| H-13 | P1 (carried gap 5) | Schedule tab read-only; add/edit under Settings; no price/path per block (§I.3, §I.4) | FD-45/47; shipped editor push |
| H-15 | P1 | HomeSoon: no price, no skip/start-now, "View terms" to the old month view | ruling on skip-for-today |
| H-36 | P1 | Earn-back lock on the shipped screen with a no-op primary and no Live Activity (D.59) | Daniel (FD-36) |
| gap 3 | P1 (carried) | ~30 screens before first value | ruled after launch |
| gap 6 | P1 (carried) | Fulfil not-linked arm offers no link | bridge exists |
| gap 9 | P1 (carried) | Fifth tab is the old app | after launch; H-29 family |
| gap 10 | P1 (carried) | Community describes absent members | FD-51 |
| H-38 | P2 | Two ledgers (D.63) | mount `RedesignLedgerFlow` from Settings |
| H-40 | P2 | Two habits surfaces, two quizzes (D.66) | mount the redesign flow from Settings |
| H-14 | P2 | Home's upcoming cell and "View terms" push the old month view (D.36, D.71) | with H-13 |
| H-29 | P2 | Old-app family on re-entry surfaces: SignInView, PaywallView, ReAuthorizationModalView, AuditRetakeView, Settings sub-sheets (D.29-31, D.67, D.70) | after launch; Daniel's Profile drawings exist |
| H-31 | P2 | ObLapsed replaces Home with no tab context; "View details" destination (D.41) | verify in shell |
| H-27 | P2 | Celebration's "tomorrow at N" is not a reach into the block (D.27) | with H-13 |
| H-26 | P2 | Five causes vs "the cause you name" (§I.7) | ruling |

### J.3 Screen and component fixes

| ID | Pri | Item | Depends on |
|---|---|---|---|
| H-02 | P0 | LinkComplete draws the fixture bank name for every member (D.21) | none; view + flow |
| H-11 | P1 | Terms screen on the old token family, drop shadow, 12h vs 24h (D.46, E.1, E.2, E.5) | Daniel's terms node (`SessionSetupScreen.swift` exists, unmounted) |
| H-32 | P2 | Silent Screen Time refusal at Review (D.46e) | reuse the terms screen's prompt |
| H-33 | P2 | Review headline uppercase; `en_US_POSIX` 24h clock (D.48, E.2, E.3) | none |
| H-34 | P2 | Shield clock "1:12" reads as a time (D.49, HA-11) | none; CLAUDE.md animation rule vs per-minute render, reconcile the rule |
| H-37 | P2 | Carried terminal states 2 days; day-7 and day-14 never stated together (D.60) | copy |
| H-39 | P2 | "84% of your 50h standard" (D.65, §I.8) | ruling |
| H-28 | P2 | No redesign variant for the 3-strike modal (D.29) | Daniel |
| E.4 | P2 | Four card treatments on Home | tokens |
| E.6 | P2 | Inert controls drawn as buttons (Stay focused, Not now, Schedule Try again, week-grid pills, Share) | H-03, gap 1, gap 10 |
| E.7 | P2 | Fixture literals as `Copy` defaults on live screens | compile-time rule |
| U-1, U-4, U-8, U-9, U-10, U-12, U-13 | carried | staged FD-137 / FD-138 | founder's grants |
| D6 | P3 | Fork headline moves on selection | none |
| HA-6 | P3 | Stake slider value lacks unit on Fitness | none |

### J.4 Copy fixes (rulings; no wording proposed here)

| ID | Pri | Item |
|---|---|---|
| H-05 | P0 | Notification ask states things notifications do not do and denies things they do (F8) |
| H-06 | P1 | "30 day look back" vs 7 + 1 (F7) |
| H-07 | P1 | "On its way" / "two business days" (F5, F6) |
| H-18 | P1 | "debit your account" / "owe" in the revoke dialog (F19) |
| H-08 | P1 | "$25" before the amount is set (F12); U-11 carried (F: "moves", "lands") |
| H-09 | P1 | "each time you reclaim" (F11) |
| H-23 | P1 | One word per obligation state (F1, F2; E-rule 1) |
| H-24 | P2 | Fitness deal "On your own word" (F13); "the cause you name" (F14); "No deadline changes." (F15); dollars on a Fitness gap (F16) |
| H-25 | P2 | Hard-coded prices in the sign-in panel (D.14) |
| H-30 | P2 | Em dash in the reclaimed widget label (F21) |
| H-43 | P3 | Title Case "Set The Terms", "Link Your Financial Account" (F10); "in your profile" (F9) |
| H-44 | P3 | Retired vocabulary on shipped and notification surfaces (F17, F20, F22, F23, F24, F25, F27, F29, F30) |
| FD-129(c),(d); D11 | carried | "within 7 days" on a gift; "Nothing is lost."; "Four questions" |

### J.5 Visual-system fixes

| ID | Pri | Item |
|---|---|---|
| E.1 | P1 | One token family on every Release-reachable screen (lint rule) |
| E.2 | P2 | One time format rule |
| E.3 | P2 | Sentence case rule |
| E.8, E.9 | P2 | Gesture labels; back/dismiss glyph rule |
| E.10 | P3 (carried D9, D10) | Photography: stand-ins, repeats |
| E.12 | P2 | Contrast floor; old-family contrast not-yet-checked (HA-4) |

### J.6 Polish

| ID | Pri | Item |
|---|---|---|
| D5 | P3 | Wordmark sliced by the sign-in panel (carried) |
| D8 | P3 | Hard line break in the Problem body |
| FD-129(f) | P3 | Fulfil screen's empty band (carried) |
| D.53 | P3 | Gate 2 headline over a time figure (F29) |

### J.7 Counts

New items in this audit (H-01..H-44 plus E/HA items given a priority): **P0: 4** (H-01, H-02, H-03, H-05), **P1: 16** (H-04, H-06, H-07, H-08, H-09, H-11, H-12, H-13, H-15, H-16, H-18, H-19, H-20, H-23, H-36, E.1), **P2: 27** (H-14, H-21, H-22, H-24, H-25, H-26, H-27, H-28, H-29, H-30, H-31, H-32, H-33, H-34, H-37, H-38, H-39, H-40, H-41, H-42, E.2, E.3, E.4, E.6, E.7, E.8/E.9, E.12), **P3: 8** (H-43, H-44, D6, HA-6, D8, D.53, E.10, D5-class).

Carried from the 09-20 and 09-21 passes and counted with their own IDs: P0 ×4 (gap 1, gap 2, FD-130(b), H-35/FD-139-140), P1 ×6 (gaps 3, 5, 6, 8, 9, 10), plus the staged U-items and FD-129 copy items.

### J.8 Order of work

1. **Before submission, no ruling needed:** H-02 (fixture bank name); H-41; H-42; H-33; H-34; E.7 as a compile-time guard; E.6 for the Schedule "Try again".
2. **Before submission, one ruling each:** H-01 (§I.9, remove the destination); H-03 (§I.1); H-05 (copy); H-06, H-07, H-18 (copy); H-35 (§I.6, words-only for Friday); the staged grants already in the founder's queue.
3. **First update:** H-04 + U-13 + U-12 together (one exit-confirm screen); H-10 + H-12 + H-16 (one setup); H-13 + H-14 + H-15 + H-27 (Schedule owns schedules); H-19 (proposal); H-20 (proposal); H-23 (vocabulary); H-11 (terms node); H-38, H-40 (one surface each).
4. **After:** H-29 family (Profile rebuild), H-36 and H-28 (Daniel), gap 3 (onboarding length), I.7 (causes), E.1 lint over the whole app.

---

*End of audit. Nothing in this file was built or run; every V citation is to this tree at the time of reading; A citations are to this session's read-only sub-agent sweeps and to the prior audits named at the top.*
