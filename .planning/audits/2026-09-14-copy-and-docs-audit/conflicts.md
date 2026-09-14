# Conflicts — every place two authorities disagree

Audit of 2026-09-14, repo `~/Tithe`, branch `redesign-2026-09`, HEAD `6d39ab9`, working tree clean. Read-only.
`$DROP` = `scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app` (gitignored; no git history for its files, so edits are dated by the `*.bak` snapshots beside them).

Labels: **[code]** verified-in-code · **[markup]** verified in the prototype `.dc.html` or a `$DROP` doc · **[doc]** asserted by a planning document · **[unchecked]** not verified this session.

Classes: **A** design copy vs shipped copy, resolved when the C7 flag is removed and the shipped screens delete · **B** planning doc vs code, resolved by correcting the doc visibly or archiving it · **C** the design authority disagreeing with itself or with a founder ruling, resolved only by the founder.

Seeded items (§5 of the audit prompt) were re-checked at HEAD; four of them no longer hold as stated (CONF-9, CONF-11, CONF-16, CONF-21) and are recorded with what changed.

| Class | Count | Conflicts |
|---|---|---|
| A | 8 | 1, 2, 3, 4, 5, 8, 10, 28 |
| B | 20 | 11, 12, 13, 14, 15, 16, 17, 20, 21, 25, 29, 30, 31, 32, 33, 34, 35, 36, 39, 40 |
| C | 12 | 6, 7, 9, 18, 19, 22, 23, 24, 26, 27, 37, 38 |
| Closed on re-check (inside the counts above) | 6 | 9 (ruled), 10 (none found), 14 (STATUS right), 20 (reference regenerated), 21 (markup carries the line), 24 (ruled exception) |

Forty entries, CONF-1 to CONF-40, in the order found (seeds first, then new). CONF-20 moved from C to B when the reference PNG was viewed. CONF-30 is a pointer to document-inventory.md's citation list rather than a single conflict. Class-C entries and every `proposed` string feed decisions-for-founder.md (D-1 to D-20).

---

## Class A — design copy vs shipped copy (resolved by C7)

### CONF-1 — Quiz 1 gate: "Choose any." with a one-chip gate vs the shipped 2-to-4 rule
- Redesign **[code]** `Tithe/Screens/Redesign/HabitsScreens.swift:990` `"Choose any. Your habits are drawn from these."`; gate `:174-180` (`selection == .none`); footnote `:1001` `"Choose at least one to continue."`. **[markup]** `$DROP/Tithe Habits.dc.html:63`, byte-identical.
- Shipped **[code]** `Tithe/Screens/Quiz/QuizViewModel.swift:24-26` `selectedCategories.count >= 2 && selectedCategories.count <= 4`.
- Code today: the shipped gate is live; the redesign screen is fixture-only (`RedesignHabitsScreen(` is constructed only in its own file and `Tithe/Debug/`). `Tithe/Services/HabitRecommendationEngine.swift:23-28` draws only from the chosen categories and returns `[]` when none has habits, so a one-category pick yields a one-category proposal.
- Still holds. Class **A** for the copy, with a **C** rider: the gate is a product rule the founder has not ruled. **FD-54 is not in `.planning/FOUNDER-OPEN-DECISIONS.md`**; it exists only in `.planning/plans/2026-09-14-redesign-worthy-habits.md:103, :139, :463, :696, :936`.
- Resolution: register FD-54; on C7 the copy wins and `canProceedFromWhatMatters` retires with the shipped quiz. Founder decision D-1.

### CONF-2 — Quiz copy, screens 1 to 3
- Shipped **[code]** `Tithe/Screens/Quiz/QuizScreen1_WhatMatters.swift:19` `"What matters to you?"`, `:28` `"Choose 2 to 4."`; `QuizScreen2_StressSources.swift:19` `"Where does your attention go?"`, `:28` `"Select all that apply."`; `QuizScreen3_Pace.swift:19` `"What pace feels right?"`, `:28` `"You can always change this."`.
- Redesign **[code]** `HabitsScreens.swift:989-996` `"What matters to you."` / `"Choose any. Your habits are drawn from these."` / `"What weighs on you."` / `"Name it plainly. It shapes what's proposed."` / `"Your pace."` / `"How much practice you want to hold."` **[markup]** `$DROP/Tithe Habits.dc.html:61, 63, 73, 75, 85, 87`.
- Still holds. Class **A**. Resolution: none before C7; the six shipped strings delete with `Tithe/Screens/Quiz/`.

### CONF-3 — Stress-source labels carry trailing periods on the shipped side
- Shipped **[code]** `Tithe/Models/HabitCategory.swift:124-130` `"Work."` … `"Purpose."`. Redesign **[code]** `Tithe/Components/Redesign/HabitsContentBlocks.swift:37-39` `"Work"` … `"Purpose"`.
- Not in conflict: `HabitCategory.displayName` (`:16-22`) equals `HabitsFixture.categories` (`HabitsContentBlocks.swift:26-34`) byte for byte and in order; `PacePreference.displayLabel/.subtitle` (`:146-156`) equal `HabitsFixture.paces` (`:55-57`) including the 4/5/6 counts (`:162-164`).
- Still holds for the seven stress labels only. Class **A**. Resolution: plan 8's index mapping renders the fixture strings; `displayLabel` retires with shipped quiz screen 2.

### CONF-4 — Habit marking: shipped one-way vs design toggle
- Shipped **[code]** `Tithe/Screens/Habits/DashboardHabitCard.swift:104` `.disabled(isDone)`; `Tithe/Screens/Habits/HabitsView.swift:245` `if !completed {` guards the only write.
- Design **[markup]** `$DROP/WORTHY_HABITS.md:157` "Tapping a row toggles today's mark in place."
- Still holds; no unmark path exists anywhere yet. Class **A** (behaviour follows the design at C7; plan 8 T1 adds the toggle write, ruling H5).

### CONF-5 — Schedule source label: live "Calendar" vs node "Google Calendar"
- **[code]** `Tithe/Screens/Redesign/Integration/RedesignScheduleMapping.swift:175` `source: calendarSyncEnabled ? "Calendar" : ""` vs `Tithe/Screens/Redesign/ScheduleScreen.swift:394` `static let source = "Google Calendar"`.
- Registered as **P-13** at `.planning/FOUNDER-OPEN-DECISIONS.md:57` (rider on FD-46) and `.planning/redesign/part2-plan7-report.md:177, :244`.
- Still holds. Class **A** on the surface, but the live string is new copy not in the prototype, so it is founder-gated: treat as **C** until P-13 is ruled. Founder decision D-2.

### CONF-8 — Session setup rails "$10" to "$500" vs the $200 cap, and the money note
- **[code]** `Tithe/Screens/Redesign/SessionSetupScreen.swift:328-329` `"$10"` / `"$500"` (from `SetTermsADark.dc.html` `DOLLARS`); policy `Tithe/Services/OnboardingStore.swift:25-27` `TitheAmountPolicy.floor = 10`, `cap = 200` (founder ruling F2a, 2026-08-13).
- The file's own notes `:31-48` record two spec-vs-markup divergences: `06-session-loop.md §sessionSetup` describes duration pills, a bare time range and a per-path money note ("Held on your card and moved to Chase Savings only if you end early.") that `SetTermsADark.dc.html` does not draw; the markup's own line is "End early and $25 redirects to your Future." (`:563-566`).
- Code today: `SessionSetupScreen` is constructed only from `Tithe/Debug/DebugScreenRouter.swift:596, :599`; the live terms builder is the shipped `SessionSetupView` (FD-34, must-fix 12). No member sees "$500". "Held on your card" renders nowhere.
- Still holds as a design-vs-money-ruling conflict on a fixture. Class **A** for the fixture; **C** for the rail (a money rule). Resolution: rule the rails read `TitheAmountPolicy` when the node is wired; stamp the `06-session-loop.md §sessionSetup` prose superseded by the markup. Founder decision D-3.

### CONF-9 — Paywall footnote (seed A9): no longer a conflict
- Prototype footnote "Nothing is charged for fourteen days. Cancel any time before then." was retired by **[markup]** `$DROP/_claude_code/07-DECISIONS.md:63-70` §7; **[code]** `Tithe/Screens/Redesign/PaywallScreen.swift:103` renders `"Fourteen days free. Then \(price) \(period), renewing until you cancel. Cancel any time in Settings."` with `period` `"a year"` / `"a month"` (`:102`).
- Resolved by the founder's ruling; the code follows it. Class **C**, closed. Recorded so the seed is closed; nothing to do.

### CONF-10 — Dollars on a Fitness surface (seed A10): none found
- Swept `FitGoalScreen.swift`, `FitTargetScreen.swift`, `SessionExitScreens.swift` (`FitnessExitScreen`), `ConsequenceScreens.swift` for `$` inside string literals: **none** **[code]**. `FitTargetScreen.swift:70` draws `RedesignAmountPolicy.grouped(Int(value))` with `unit.captionLabel`; the live route reads `FitnessGoalPolicy` bands (`Integration/RedesignFitnessFlow.swift:52-56, :78, :100`).
- No conflict. Do-NOT #12 holds in the redesign code.

### CONF-28 — Shipped em dash and "owed" in a live VoiceOver hint on the Fitness exit
- **[code]** `Tithe/Views/FitnessExitDecisionView.swift:529` `.accessibilityHint("Ends the session. Nothing is owed — your apps unlock now.")`: two banned tokens in one shipped string. Also `Tithe/Utilities/CopyBank.swift:1157` `scheduleTabDeniedBody` carries an em dash.
- The fitness-exit variants have no redesign draw yet (FD-36, must-fix 14), so this shipped view may survive C7 under the flag. Class **A** if it retires; otherwise a one-line copy fix, which is a founder decision. Founder decision D-13.

---

## Class B — planning doc vs code (resolved by correcting or archiving the doc)

### CONF-11 — `integration-recon.md` on `HabitsService` and the Screen case count (seed B1): both claims stale
- **[doc]** `.planning/redesign/integration-recon.md:197` "`HabitsService` does not exist on mainline"; `:284` "13 cases".
- **[code]** `Tithe/Services/HabitsService.swift` exists; wired at `Tithe/TitheApp.swift:278-280` (`let habitsSvc = HabitsService()` / `.configure(modelContext:)` / `_habitsService = StateObject(...)`). `HabitsScreens.swift:38-64` `enum Screen` has **12** cases.
- Resolution: dated correction on `:197` and `:284`, or stamp the recon "point-in-time survey, 2026-09-07, superseded by the integration design" and archive. See document-inventory.md for the full citation check of that file.

### CONF-12 — `DESIGN-TOKENS-CHEATSHEET.md` names Figtree and Inter (seed B2)
- **[doc]** `.planning/audit-intake/DESIGN-TOKENS-CHEATSHEET.md:47, :52-55`. **[code]** `Tithe/Design/TitheDesignSystem.swift:589-596` `NeueHaasDisplay-Bold` / `NeueHaasDisplay-Mediu` / `NeueHaasDisplay-Roman` / `FuturaCyrillicBook`; the file's header `:531-535` says the Figtree + Inter system "NO LONGER EXISTS in code".
- Still holds. Resolution: archive the cheatsheet (CLAUDE.md already marks it STALE) or stamp it superseded at the top with the pointer to `02-TOKENS.md`.

### CONF-13 — `FOUNDER-OPEN-DECISIONS.md` filing (seed B3)
- **[doc]** `:28` "## Resolved (dated)"; `:30-35` the dated filing correction; FD-34 to FD-53 sit at `:45-64` under that heading while open. The Open table `:7-26` holds FD-1 to FD-13, FD-9, FD-24, FD-25; a second block at `:72-84` re-lists FD-1 to FD-5, FD-7 to FD-9, FD-19 to FD-21 as resolved, so FD-1 to FD-9 appear in both tables.
- FD-54, FD-55, FD-56: **absent** from the register; named in plan 8 and `STATUS.md:53` (FD-56 only).
- Still holds. Resolution: the tidy pass the note promises (open rows above the heading, FD-1 to FD-9 de-duplicated), plus FD-54 to FD-56 registered now rather than "when plan 8 executes", since STATUS already cites FD-56.

### CONF-14 — must-fix-before-c7 open count (seed B4): STATUS is right
- **[doc]** `.planning/STATUS.md:40` "12 open items (count corrected 2026-09-14)". Counted in `.planning/redesign/must-fix-before-c7.md`: open 4, 6, 7, 8, 9, 12, 13, 14, 15, 16, 21, 22 (**12**); closed 1, 2, 3, 5, 10, 11, 17, 18, 19, 20, 23 (11); total 23.
- No conflict. Recorded so the seed is closed.

### CONF-15 — The session-loop plan's "awaited trigger" claim (seed B5): correction holds, its line numbers do not
- The three original sentences are at `.planning/plans/2026-09-12-redesign-session-loop.md:103, :191, :244` (not `:93, :181, :234` as seeded; the file gained a preface). The visible correction is the preface `:16-21` ("the trigger runs in an unawaited `Task` (`SessionService.swift:610-618`) and `phase = .earlyExit` follows at `:643`").
- **[code]** `Tithe/Services/SessionService.swift:613-621` is the unawaited `Task { await capturedConsequenceService.trigger(...) }`; `phase = .earlyExit` is at `:635`. The correction is true in substance; its citations are off by three to eight lines at HEAD.
- Resolution: re-stamp the preface's citations to `:613-621` / `:635` with the HEAD hash; optionally strike the three sentences inline.

### CONF-16 — Navigation: TITHE.md vs shipped vs redesign vs design-law
- **[doc]** `TITHE.md:76` "5 tabs: Dashboard · Schedule · Clarity · Community · Profile" citing `TitheApp.swift:374`; `:79` "the live root is Gate 4 … `TitheApp.swift:374-433`"; `:8` "Last verified 2026-07-31, commit 78916a8".
- **[code]** `Tithe/TitheApp.swift:374` is now inside `handleDeepLink`'s doc comment (`:368-380`); `TabView(` does not appear in `TitheApp.swift` (`:544` says "The TabView itself lives in `TitheTabShell`"). The shipped tab bar is `Tithe/Design/TitheTabShell.swift:22-26` reading `CopyBank.Redesign.Navigation.*` = `Tithe/Utilities/CopyBank.swift:1284-1288` `"Home"`, `"Schedule"`, `"Clarity"`, `"Community"`, `"Settings"` (the identifiers still say `dashboardTab` / `profileTab`).
- Redesign **[code]** `Tithe/Components/Redesign/TitheTabBar.swift:126-130` same five labels. Design law **[markup]** `$DROP/design-law.md:39-40` same five.
- Shipped, redesign and law agree; **TITHE.md is the bug**. Resolution: dated correction to `TITHE.md:76-79` citing `TitheTabShell.swift:22-26` and `CopyBank.swift:1284-1288`; re-verify stamp.

### CONF-17 — TITHE.md citations at HEAD
- `ConsequenceService.swift:71` `donationTimeoutInterval = 300` **resolves** **[code]**. `FitnessDebt.carryForwardDays = 2` **resolves** (`Tithe/Models/FitnessDebt.swift:48`).
- Strike copy: TITHE.md `:98` cites `Screen7_FamilyControlsPriming.swift:39`; the string is at **`:48`** **[code]** (quote exact).
- "Exit N of 3" at `EarlyExitDecisionView.swift:54` (TITHE.md `:106-107`, "known defect, task #111"): **does not resolve** **[code]**; `:54` renders `CopyBank.ExitPending.headline` = `"What will you spend it on?"` (`CopyBank.swift:2162`) and no `"of 3"` literal exists in `Tithe/` outside the habits step counter.
- Resolution: dated corrections in TITHE.md: `:98` → `:48`; strike the `:106-107` parenthetical (defect no longer present). TITHE.md also has no sentence about the redesign lane or the flag (see document-inventory.md).

### CONF-21 — "The shield lifts in 10 minutes either way." and the prototype markup (seed C4): the seed no longer holds
- **[code]** `HabitsScreens.swift:1115-1121`: the comment says the string "is NOT in `Tithe Habits.dc.html`"; `:1121` carries it.
- **[markup]** `$DROP/Tithe Habits.dc.html:212` carries the line; `Tithe Habits.dc.html.pre-fd5.bak` has 0 hits. The prototype source was edited after FD-5; **the code comment is stale, the string is final**. The reference PNG shows the line too (CONF-20).
- Class **B** (a code comment is a document claim). Resolution: amend the `:1115-1120` comment ("in the markup and the reference since the FD-5 edit"); the register row is `final` at `Tithe Habits.dc.html:212`.

### CONF-25 — `TitheDesignSystem.swift` still narrates the Figtree/Inter tiers
- **[code]** `Tithe/Design/TitheDesignSystem.swift:561-567` (`DISPLAY TIER = Figtree`, `TEXT + DATA TIER = Inter`) and `:613` (`Display — Figtree SemiBold`) sit under a header (`:531-535`) that says the system no longer exists; the tokens themselves use `Face.bold` etc. (`:614-616`).
- Class **B** (stale in-file documentation). Resolution: delete or date the leftover comments in a docs-only commit.

### CONF-29 — Two register/plan citations have drifted
- `FOUNDER-OPEN-DECISIONS.md:64` (FD-53) cites `RedesignClarityTab.swift:129-131`; the pass-through is now `:151-152` **[code]**. The session-loop plan's correction cites `SessionService.swift:610-618` / `:643`; now `:613-621` / `:635` (CONF-15).
- Class **B**. Resolution: re-stamp both with the as-of hash.

### CONF-30 — Reserved for document-inventory drift (appended from document-inventory.md)
See document-inventory.md "Citations that no longer resolve"; each row there is a class B item and is not repeated here.

### CONF-31 — `TITHE.md` is silent on the redesign and the flag
- **[doc]** `TITHE.md` (last verified 2026-07-31) has no mention of `redesign-2026-09`, the build-config flag, the C7 removal, or the 100 prototype nodes; **[doc]** `STATUS.md:32` calls the redesign "the launch-defining gate".
- The canonical product definition therefore describes only the shipped surfaces. Class **B**. Resolution: a dated section in TITHE.md naming the flag, its default (Release OFF), and that member-facing copy under the flag is the prototype's (register: copy-register.md).

### CONF-32 — Node count: STATUS says 100, the machine-readable index says 104
- **[doc]** `.planning/STATUS.md:21, :32` "100 nodes"; `.planning/redesign/coverage-matrix.md` (99 rows, "75 within the FD-11 gate") and `DESIGN-COVERAGE-MATRIX-2026-08-31.md` say 99; `.planning/redesign/progress.md:554` "81/99".
- **[markup]** `$DROP/_claude_code/screen-index.json` lists **104** node ids; `06-SCREEN-INDEX.md` header "all 104 screens"; `Tithe Prototype.dc.html:456-579` `FLOW` map 104; `Flow - All Flows.dc.html` mounts 104 frames; `_claude_code/reference/` holds 104 node PNGs. History: 99 (`.pre-fd19.bak`) → 100 (`.pre-plan1b.bak`, FD-19 added `appSelectionSet`) → 104 (plan 1b added four permissions state nodes).
- Every prose count in the drop (`README.md` 98/99, `00-START-HERE.md` 99, `screens/README.md` 99, `00-SHELL.md` 99, `03-PRIMITIVES.md` 99, `02-onboarding.md` 16 of 21) is stale too.
- Class **B**. Resolution: STATUS's "N of 100 wired" and "81 of 99 inside the pixel gate" restated against 104 with the two provenance notes, in one dated sentence; the drop's prose counts corrected visibly; `coverage-matrix.md` re-run (`compare.mjs --all`) so the matrix and the ledger agree.

### CONF-33 — The pixel-diff thresholds: CLAUDE.md and 05-VISUAL-VERIFICATION say 1.0 / 2.0, FD-11 ruled 2.5 / 4.5
- **[doc]** `CLAUDE.md` "Visual verification is a hard gate" (< 1.0%; < 2.0% with photography) and `$DROP/_claude_code/05-VISUAL-VERIFICATION.md:17-18` (same numbers) vs the founder ruling **[doc]** `.planning/FOUNDER-OPEN-DECISIONS.md:21` FD-11 "Diff thresholds CALIBRATED: photo/statement ≤4.5%, text/utility ≤2.5%, band-by-band attribution mandatory for anything over 1.0%", which every phase report from Phase 3 scores against (e.g. `phase9b-report.md:37-39` "gate 4.5").
- `05-VISUAL-VERIFICATION.md:11` also says the frame is 804×1748; every reference PNG measures 804×1750 (`sips`), and `07-DECISIONS.md §8-§9` say "regenerated at 804×1750".
- Class **B** (a ruling exists; two documents pre-date it). Resolution: dated correction in both files stating the operative bands (1.0/2.0 the target, 2.5/4.5 the FD-11 accepted residual with attribution) and the 1750 frame.

### CONF-34 — STATUS's branch line and HANDOFF.json are stale on this Mac
- **[doc]** `.planning/STATUS.md:9` "`ui-ux-audit-polish` (mainline, pushed, synced @ `b37ffa7`) … all three pre-migration branches carried across"; "plan 3 pushed, plan 4 not yet". **[code: git]** `origin/ui-ux-audit-polish` tip is `f25e7df` (2026-09-11); no local `ui-ux-audit-polish` branch exists (local: `main`, `redesign-2026-09`, `proposal/paywall-live-bridge`, `claude/gracious-cohen-b70806`); `origin/redesign-2026-09` is `e6a6370` with HEAD three commits ahead.
- **[doc]** `.planning/HANDOFF.json` is stamped 2026-07-22 (build 19, launch Aug 10, suite 511, branch `ui-ux-audit-polish`); CLAUDE.md dispatches `tithe-session-bridge` to diff git state against it, so the session-start check is vacuous. Its two line anchors (`CopyBank.swift:215-258`, `LedgerNarrative.swift:474-527`) have drifted (`enum MonthlyStandard` at `:313`; `LedgerNarrative.Copy` at `:400`).
- **[doc]** `.planning/.continue-here.md:1-8` YAML frontmatter still reads `branch: ui-ux-audit-polish`, `last_updated: 2026-08-30`, under a 2026-09-14 body stamp.
- Class **B**. Resolution: dated branch line in STATUS; HANDOFF.json regenerated at the next pause with the as-of hash (old copy to `archive/`); the handoff frontmatter rewritten.

### CONF-35 — TITHE.md's Wellbeing paragraph and "the self-transfer UI does not exist yet"
- **[doc]** `TITHE.md:50-59` "the elevated goal is `originalGoal + deficit / carryForwardDays` … 13,000/day for two days"; `:38-42` "That UI does not exist yet, so any copy describing how savings settles is currently unwritten by design"; `:40` "Dwolla was acquired by NMI in May 2026".
- **[code]** `Tithe/Models/FitnessDebt.swift:15-19` (surcharge removed 2026-08-03) and `:88` `remainingGap(...) / Double(carryForwardDays)` (the example at `:11-12`: 10K goal, 7K done → 1,500/day); the FD-22 lifecycle is in code (`earnBackWindow = 48 * 3600` `:178`, `alertThresholdDays = 7` `:296`, `ceilingDays = 14` `:302`) and TITHE.md describes none of it. The witness self-transfer surfaces exist (`Tithe/Services/SettlementService.swift:295`, the `FulfillSheet` in `Tithe/Screens/LedgerView.swift`, `Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift`; deploy stamped `backend/functions/DEPLOYED.md:108`). The NMI sentence has no code source; the code's own record is "Dwolla integration deleted 2026-08-06, `7c93a00`" (`OnboardingStore.swift:12-13`).
- Class **B**. Resolution: the dated correction block proposed in document-inventory.md for TITHE.md (seven re-pointed citations, the Wellbeing paragraph rewritten to gap ÷ 2 with the 7/14 lifecycle, the savings paragraph replaced, the NMI sentence labelled unsourced, a Redesign section added, the stamp bumped).

### CONF-36 — Three older documents still claim to be the design source of truth
- **[doc]** `.planning/TITHE-UI-SPEC-2026-08-11.md:3-6` "This is the design source of truth … THIS DOCUMENT WINS"; `.planning/SPEC-DELTA-REGISTER-2026-08-11.md:3` repeats it; `CONTEXT.md:3` "the source of truth for brand identity, voice, and design intent"; `.planning/TITHE-UI-STANDARDS.md:3` "Not a reference — a gate". `CLAUDE.md` names `$DROP/design-law.md` the binding law (2026-09-02, register §M). None of the four carries a supersession line.
- Class **B** (the rulings inside the register stand; only the authority claim is stale). Resolution: one dated line at the top of each pointing at `design-law.md` + register §M; `TITHE-UI-STANDARDS.md` and `UI-2.1-*` archived.

### CONF-37 — `feedback.md` is called binding law by two documents and working notes by itself
- **[markup]** `$DROP/README.md:13` "`design-law.md` and `feedback.md` in this bundle are the product's binding design law"; `$DROP/WORTHY_HABITS.md:4` same; `$DROP/feedback.md:3` "this file holds how he works and what he has already rejected" (designer working notes to 31 Aug). The only sanction for "No streaks." (CONF-27) lives in `feedback.md:204`.
- Class **C** (which of the drop's documents is law is the founder's to say). Founder decision D-14.

### CONF-39 — Three proposal files say "NOT applied"; git says converted
- **[doc]** `.planning/proposals/2026-09-day10-session-service.md` ("proposal only — NOT applied to any branch"), `2026-09-fitness-single-unit.md` ("NOT APPLIED"), `2026-09-10-fitness-debt-lifecycle-amendment.md` ("NOT applied to any ship branch"). **[code: git]** `14a9256` "convert the Day-10 proposal with the 2 / 7 / 14 lifecycle … (founder rulings FD-22, R10, R11)"; `ac4388f` "fitness rail single-unit model (OB-2) … converted by founder ruling FD-23"; both on this lane since `db476ac`. **[code]** `Tithe/Models/FitnessDebt.swift:48, :296, :302`; `Tithe/Services/OnboardingStore.swift:61, :301`.
- The three unapplied proposals (link bridge, paywall bridge, give-instead) are genuinely absent from the tree.
- Class **B**. Resolution: a dated status line on each of the three ("CONVERTED … the code is the truth"); the converted `.patch` files to `archive/` with their commit hashes.

### CONF-40 — The redesign progress ledger stops at plan 4
- **[doc]** `.planning/redesign/progress.md` last entry 2026-09-12 ("WIRED, founder hard stop open"); plans 5, 6, 7 and the fix plan 17/19 (2026-09-13/14) have reports but no ledger entries; `:193` "99 of 99 nodes on the router" against 104 router ids **[code]** `TitheTests/DebugScreenRouterPinTests.swift:105-106`.
- Class **B**. Resolution: append the four entries from their reports; note the 104-id router.

### CONF-38 — Builds 25 and 26: "founder-walked" vs "nothing on hardware since build 14"
- **[doc]** `.planning/STATUS.md:29` "Nothing has run on hardware since build 14 (2026-07-12)" vs `.planning/QA-FINDINGS-BUILD25.md:1` "(2026-08-03, founder-walked)" and `QA-FINDINGS-BUILD26.md:1` "(2026-08-06, founder-walked, in progress)".
- Not code-settleable. Class **C** (a founder fact). Founder decision D-15.

---

## Class C — the design authority against itself or a founder ruling (founder-only)

### CONF-6 — Clarity scope and lens chips are node literals on a live surface (seed A6, FD-53)
- **[code]** `Tithe/Screens/Redesign/ClarityScreen.swift:615-619` `scopes = ["August", "All time"]`, `activeScope = "All time"`, `lenses = ["Time", "Sessions"]`, `activeLens = "Time"`; passed through live at `Integration/RedesignClarityTab.swift:151-152` (FD-53 cites `:129-131`, drifted).
- A September member on the flag reads an "AUGUST" chip beside an all-time figure and an inert "Sessions" lens. Still holds. Founder decision D-4 (FD-53).

### CONF-7 — Link consent CTA: the frame vs the counsel-locked string (FD-12)
- **[code]** `Tithe/Screens/Redesign/LinkConsentScreen.swift:348` `"Link financial account"` (frame-verbatim; `:27-28` flags it "report PROMINENTLY, counsel history") vs `Tithe/Utilities/CopyBank.swift:1824` `WitnessConsent.cta = "Link savings or brokerage account"` ("Founder-authored 2026-08-16, transcribed EXACTLY", `:1800-1808`). The other four consent lines match byte for byte (`LinkConsentScreen.swift:341-346` = `CopyBank.swift:1812-1821`).
- The redesign screen is on the flag route (`Integration/RedesignLinkFlow.swift:50`), so the frame's CTA is what a flagged build shows. FD-27 hides the Investments destination at V1, which makes "brokerage" in the counsel string arguably the less accurate of the two.
- Still holds. Founder decision D-5 (with counsel).

### CONF-18 — Primary pill height 56 vs 58 (seed C1)
- **[markup]** `$DROP/WORTHY_HABITS.md:140` "primary 56px tall, secondary/quiet 48px" vs `$DROP/_claude_code/screens/09-worthy-habits.md:23-26` "every primary pill is 58pt … Quiet secondaries stay 44pt". Both documents stand.
- **[code]** the habits CTA is 58: `HabitsContentBlocks.swift:801` → `TithePillButton.swift:163` `TitheLayout.ctaHeight` → `TitheDesignSystem.swift:2602` `= 58`.
- Still holds as a self-disagreement in the authority. Founder decision D-6 (confirm 58; stamp `WORTHY_HABITS.md:140` superseded).

### CONF-19 — Proposal headline count (seed C2, P-14)
- **[markup]** `$DROP/WORTHY_HABITS.md:183` "Headline count follows the chosen pace (four / five / six)." vs `$DROP/Tithe Habits.dc.html:105` `Five habits, proposed.` (one literal). **[code]** `HabitsScreens.swift:1005`.
- P-14 proposes "Four habits, proposed." / "Six habits, proposed." (`.planning/plans/2026-09-14-redesign-worthy-habits.md:248, :416`).
- Still holds. Founder decision D-7.

### CONF-20 — `reference/habHold.png` predates FD-5 (seed C3): no longer holds
- **[doc]** `.planning/redesign/phase9b-report.md:37` "the reference is stale. 1.42% without FD-5's line"; `:81-82` 3.68% with / 1.42% without; repeated by **[doc]** `.planning/plans/2026-09-14-redesign-worthy-habits.md:116` (G17: "`reference/habHold.png` is stale (`phase9b-report.md:37`, `:81-82`)").
- **[markup]** `$DROP/_claude_code/reference/habHold.png`, viewed this session: it draws "habits left to mark" and, beneath it, "The shield lifts in 10 minutes either way." The reference was regenerated after the FD-5 source edit (the `.pre-plan1b` snapshot of Sep 9 is byte-identical to it and also post-dates the edit, so a `cmp` against that snapshot proves nothing about FD-5). The phase 9b measurement was true on Sep 7 and is history now.
- Class **B** now (two documents describe a reference that has since been regenerated). Resolution: dated note on `phase9b-report.md:37` and on plan 8 G17 ("regenerated; the diff should be re-run before plan 8 Task 0"); remove the reference-regen carry from plan 8 if the re-run passes. No founder decision needed; D-8 is withdrawn.

### CONF-22 — Em dashes in the shipped Community editorial bodies (seed C5)
- **[code]** `Tithe/Resources/community-seed.json` (loaded by `Tithe/Services/CommunityFeedService.swift:183-185`; "byte-identical to `backend/scripts/community-seed.json`, both from `.planning/COMMUNITY-V1-CONTENT-DRAFT.md`, never edit either JSON directly", `:178-182`). Six em dashes, one each in the bodies of `commitment-device` (`:5`), `nobody-sends-monday` (`:12`), `already-spoken-for` (`:19`), `phone-face-down` (`:26`), `didnt-miss-anything` (`:33`), `no-phones-on-the-table` (`:47`).
- Redesign rendering **[code]**: `Integration/RedesignCommunityTab.swift:87-89` maps `body: CommunityEditorial.excerpt(from:)`; the excerpt rule (`Tithe/Screens/Community/CommunityFeedView.swift:254-272`) appends the second sentence when the first is under 60 characters, so the feed card line carries the dash for three of the six pieces; opening a card pushes the shipped `CommunityPieceReaderView` (`RedesignCommunityTab.swift:24-27`), which renders the full body (`CommunityPieceReaderView.swift:79`), so all six reach a member.
- Other shipped em dashes in member-facing strings: `CopyBank.swift:1157`, `FitnessExitDecisionView.swift:529` (CONF-28), `Tithe/Services/AuditQuestionBank.swift:442, :472` (rendered by `AuditQuestionView.swift:51`).
- Still holds. Founder decision D-9: are editorial bodies UI copy?

### CONF-23 — design-law's own examples use the retired word "window" (seed C6)
- **[markup]** `$DROP/design-law.md:7` retires "window" from all member-facing copy; `:31` gives the default idle sub-line as "Set a window for what you want to keep."; `:43` gives the Screen Time line as "Tithe needs Screen Time access to protect your window."
- Neither string is in the prototype or the code. **[code]** `HomeIdleScreen.swift:224-227` `"Decide\nwhere your\nattention goes."` / `"And what it\u{2019}s worth."` / `"Start reclaiming"` (**[markup]** `Tithe Commit Flow.dc.html:524`); `GateScreenTimeScreen.swift:113-114` `"Screen Time access was turned off."` / `"Tithe needs Screen Time access to shield your time. Nothing is shielded until it is back on."`. "window" appears in no redesign string literal (register law column; the only hits are identifier names at `RedesignSessionLoopMapping.swift:40-43`).
- Still holds as the law contradicting itself. Founder decision D-10 (stamp `:31` and `:43` superseded by the prototype strings).

### CONF-24 — FD-32's ruled em dash (seed C7): closed
- **[doc]** `FOUNDER-OPEN-DECISIONS.md:43` (FD-32) "the frame's em dash" stands. **[code]** `Integration/RedesignHomeMapping.swift:235` `"moved to Future \u{2014} pending"` (escaped, so a plain `—` grep misses it); the only member-facing em dash in the redesign code. **[markup]** `Tithe Commit Flow.dc.html:531` `'moved to ' + path + ' — pending'`.
- Ruled exception (founder, 2026-09-13). Resolution: add the exception to the design-law em-dash rule so audits stop re-raising it. Register law column reads "em dash (ruled exception FD-32)".

### CONF-26 — Redesign schedule tab: accessible name "Calendar" vs visible "Schedule"
- **[code]** `Tithe/Components/Redesign/TitheTabBar.swift:127` `"Schedule"` vs `:148` `"Calendar"` (accessibility), reproducing **[markup]** `$DROP/Tithe Tabs.dc.html:788` `<button aria-label="Calendar">` around `<span>Schedule</span>`; the file's own note `:135-145` calls it a WCAG 2.5.3 (Label in Name) failure "to reconcile in the prototype source, not in Swift". STATUS.md `:60` lists it under designer items.
- The prototype disagrees with itself. Founder or designer decision D-11 (rule the `aria-label` to "Schedule" in the source and mirror it).

### CONF-27 — "No streaks." in the permissions step body
- **[code]** `Tithe/Screens/Redesign/PermissionsScreen.swift:781` `"No reminders. No encouragement. No streaks."` = **[markup]** `$DROP/Tithe Permissions.dc.html:159` `tnote: '…'`. The banned list (CLAUDE.md, `design-law.md:9`) names "streaks"; the founder-final copy uses it in negation. The same pattern: `"Nothing is lost."` (`PathConcreteScreen.swift:53`) and `"Nothing is lost. It just can't be shown yet."` (`ClarityScreen.swift:633`, `HabitsScreens.swift:1144`) use "lost", the winning/losing family, to negate.
- Founder decision D-12: is a negated mention of a banned word allowed? (If yes, the audit's banned-word rule gains a negation exemption; if no, four prototype-final strings need a rewrite, which is a copy decision.)

---

## How the seeds fared

| Seed | Result |
|---|---|
| A1, A2, A3 (stress labels), A4, A5, A6 | still hold |
| A7 (link consent CTA), A8 (rails), added by this audit | hold |
| A9 (paywall footnote) | already ruled; closed |
| A10 (dollars on Fitness) | none found; closed |
| B1 | both claims stale, confirmed |
| B2 | holds |
| B3 | holds; FD-54 to FD-56 unregistered |
| B4 | STATUS correct (12) |
| B5 | correction true; its citations drifted; the seed's line numbers are off by ten |
| C1, C2, C3, C5, C6 | hold |
| C4 | **no longer holds**: the markup carries the FD-5 line; the code comment is stale |
| C7 | ruled exception, closed |
