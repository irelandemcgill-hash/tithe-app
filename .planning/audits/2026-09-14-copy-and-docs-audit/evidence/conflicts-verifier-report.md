# Conflicts, verified against HEAD

Repo `/Users/irelandmcgill/Tithe`, branch `redesign-2026-09`, HEAD `6d39ab9`, working tree clean. Read-only; nothing edited.
`$DROP` = `scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app` (gitignored at `.gitignore:45`; every path under it is untracked, so no commit history is available for those files).

Labels: **[code]** verified-in-code · **[markup]** verified-in-markup (prototype `.dc.html` or `.md` under `$DROP`) · **[doc]** the claim as a document makes it (asserted-by-others) · **[unchecked]** not-yet-checked.

Classes: **A** design copy vs shipped copy, resolved when the C7 flag is removed · **B** planning doc vs code, resolved by correcting or archiving the doc · **C** the design authority disagreeing with itself or with a founder ruling, founder-only.

---

## Class A (seeded)

### CONF-1 (A1) — Quiz 1 gate: "Choose any." (one chip) vs shipped 2 to 4
1. Sources.
   - Redesign **[code]** `Tithe/Screens/Redesign/HabitsScreens.swift:990` `static let valuesSub = "Choose any. Your habits are drawn from these."`; gate `:174-180` `case .quizValues(let selection): return selection == .none`; footnote `:1001` `static let gatedFootnote = "Choose at least one to continue."`. Prototype **[markup]** `$DROP/Tithe Habits.dc.html:63` `Choose any. Your habits are drawn from these.`
   - Shipped **[code]** `Tithe/Screens/Quiz/QuizViewModel.swift:24-26` `var canProceedFromWhatMatters: Bool { selectedCategories.count >= 2 && selectedCategories.count <= 4 }`.
2. Code today: the shipped quiz gates at 2 to 4; the redesign screen gates at ≥1 and is fixture-only. `RedesignHabitsScreen(` is constructed nowhere outside `HabitsScreens.swift` and `Tithe/Debug/` (grep). `Tithe/Services/HabitRecommendationEngine.swift:23-27` filters to `categories` passed in and returns `[]` when none has habits (`:28`), so one category yields habits from one category only, up to `pace.habitCount` (`:21`, `HabitCategory.swift:160-165` = 4/5/6).
3. **Still holds.**
4. Class **A** (copy) with a **C** rider: the gate is a product rule, not copy; the lane follows the copy (plan 8 ruling H3) but the founder has not ruled.
5. FD-54 status: **not in** `.planning/FOUNDER-OPEN-DECISIONS.md` (grep `FD-54|FD-55|FD-56` returns no row there); it exists only in `.planning/plans/2026-09-14-redesign-worthy-habits.md` (`:103`, `:139`, `:463`, `:696`, `:936`) and `.planning/STATUS.md:53` (FD-56 only). Resolution: register FD-54 in the founder register; on C7 the copy wins and `canProceedFromWhatMatters` retires with the shipped quiz.

### CONF-2 (A2) — Quiz copy, screens 1 to 3
1. Sources.
   - Shipped **[code]** `Tithe/Screens/Quiz/QuizScreen1_WhatMatters.swift:19` `Text("What matters to you?")`, `:28` `Text("Choose 2 to 4.")`; `QuizScreen2_StressSources.swift:19` `Text("Where does your attention go?")`, `:28` `Text("Select all that apply.")`; `QuizScreen3_Pace.swift:19` `Text("What pace feels right?")`, `:28` `Text("You can always change this.")`. Files in `Tithe/Screens/Quiz/`: `QuizScreen1_WhatMatters.swift`, `QuizScreen2_StressSources.swift`, `QuizScreen3_Pace.swift`, `QuizScreen4_Results.swift`, `QuizViewModel.swift`, `ValuesQuizContainerView.swift`.
   - Redesign **[code]** `HabitsScreens.swift:989-996`: `"What matters to you."` / `"Choose any. Your habits are drawn from these."` / `"What weighs on you."` / `"Name it plainly. It shapes what's proposed."` / `"Your pace."` / `"How much practice you want to hold."` **[markup]** byte-identical at `$DROP/Tithe Habits.dc.html:61,63,73,75,85,87`.
2. Code today: both sets ship; the shipped one is live, the redesign one is fixture-only (CONF-1 §2). Shipped screen 1 uses a question mark where the redesign uses a full stop.
3. **Still holds.**
4. Class **A**.
5. Resolution: none needed before C7; the shipped `Tithe/Screens/Quiz/` strings retire with the flag.

### CONF-3 (A3) — Stress-source labels and the category / pace tables
1. Sources.
   - Shipped **[code]** `Tithe/Models/HabitCategory.swift:124-130` `"Work."`, `"Relationships."`, `"Health."`, `"Money."`, `"Time."`, `"Sleep."`, `"Purpose."` (trailing periods).
   - Redesign **[code]** `Tithe/Components/Redesign/HabitsContentBlocks.swift:37-39` `"Work", "Relationships", "Health", "Money", "Time", "Sleep", "Purpose",` (no periods).
2. Code today, the other two tables **agree**: `HabitCategory.displayName` (`HabitCategory.swift:16-22`: `"Health & Movement"`, `"Social & Connection"`, `"Learning & Growth"`, `"Life Admin"`, `"Creative Expression"`, `"Finances"`, `"Spiritual & Reflective"`) is byte-identical and same-ordered to `HabitsFixture.categories` (`HabitsContentBlocks.swift:26-34`). `PacePreference.displayLabel` / `.subtitle` (`HabitCategory.swift:146-148`, `:154-156`: `"Gentle"`/`"A few small things."`, `"Moderate"`/`"A steady rhythm."`, `"Ambitious"`/`"A full practice."`) match `HabitsFixture.paces` (`HabitsContentBlocks.swift:55-57`) including the counts `"4 habits"`/`"5 habits"`/`"6 habits"` against `habitCount` 4/5/6 (`:162-164`).
3. **Still holds** for the stress labels only; the category and pace tables are not in conflict.
4. Class **A**.
5. Resolution: plan 8's index mapping onto `StressSource.allCases` renders the fixture strings; `displayLabel`'s periods retire with the shipped screen 2.

### CONF-4 (A4) — Habit marking: one-way vs toggle
1. Sources.
   - Shipped **[code]** `Tithe/Screens/Habits/DashboardHabitCard.swift:104` `.disabled(isDone)` (and `:108` hint `"Double tap to mark complete"` only when not done); `Tithe/Screens/Habits/HabitsView.swift:245` `if !completed {` guards the only write.
   - Design **[markup]** `$DROP/WORTHY_HABITS.md:157` `Tapping a row toggles today's mark in place. No confirmation, no animation beyond the 200ms color transitions.`
2. Code today: no unmark path exists in shipped code; no redesign write path exists yet (plan 8 T1, ruling H5, not executed).
3. **Still holds.**
4. Class **A** (behaviour follows the design on C7; the model change is plan 8's).
5. Resolution: plan 8 T1 adds the toggle write; the one-way guards retire with the shipped Habits surfaces.

### CONF-5 (A5) — Schedule source label "Calendar" vs node "Google Calendar"
1. Sources **[code]** `Tithe/Screens/Redesign/Integration/RedesignScheduleMapping.swift:175` `source: calendarSyncEnabled ? "Calendar" : "",` vs `Tithe/Screens/Redesign/ScheduleScreen.swift:394` `static let source = "Google Calendar"`.
2. Code today: the live (flag-gated) board renders `"Calendar"` when sync is on and an empty label otherwise; the node literal `"Google Calendar"` renders only on the fixture route. P-13 is registered: `.planning/FOUNDER-OPEN-DECISIONS.md:57` (dated rider on FD-46's row) and `.planning/redesign/part2-plan7-report.md:177, :244, :379`.
3. **Still holds.**
4. Class **A** on the surface, but the live string is NEW copy (not in the prototype), so the founder must approve it: treat as **C** until P-13 is ruled.
5. Resolution: founder rules P-13 ("Calendar" vs naming the provider vs no label).

### CONF-6 (A6) — Clarity scope and lens chips are node literals on a live surface
1. Sources **[code]** `Tithe/Screens/Redesign/ClarityScreen.swift:615-619` `static let scopes = ["August", "All time"]` / `static let activeScope = "All time"` / `static let lenses = ["Time", "Sessions"]` / `static let activeLens = "Time"`; rendered by `scopes` (`:424-432`, uppercased by `TitheMicroLabel`) and `lensCard` (`:435-`). The live tab passes them through at `Tithe/Screens/Redesign/Integration/RedesignClarityTab.swift:151-152` `scope: RedesignClarityScreen.Copy.activeScope, lens: RedesignClarityScreen.Copy.activeLens,` (and `RedesignClarityMapping.swift:66-67`).
2. Code today: a September member on the flag reads an "AUGUST" chip beside an all-time figure; the "Sessions" lens is inert. FD-53 registered at `.planning/FOUNDER-OPEN-DECISIONS.md:64`. Citation drift: FD-53 cites `RedesignClarityTab.swift:129-131`; at HEAD those lines are the week-totals computation, and the pass-through is `:151-152`.
3. **Still holds.**
4. Class **C** (founder-only; the lane keeps ruling T6 until ruled).
5. Resolution: founder rules FD-53; correct the FD-53 line citation to `:151-152`.

### CONF-7 (A7) — Link consent CTA: frame vs counsel-locked string
1. Sources **[code]** `Tithe/Screens/Redesign/LinkConsentScreen.swift:27-28` comment `*** CONSENT-STRING DIVERGENCE (report PROMINENTLY, counsel history — see the boundary note below) ***`; `:348` `static let cta = "Link financial account"` (`:347` `/// Frame-verbatim — see the CONSENT-STRING DIVERGENCE note above.`). Counsel-locked **[code]** `Tithe/Utilities/CopyBank.swift:1824` `static let cta = "Link savings or brokerage account"` under `enum WitnessConsent` (`:1810`; header `:1800-1808` "Founder-authored 2026-08-16, transcribed EXACTLY").
2. Code today: the redesign renders **`"Link financial account"`** (the frame's string). The other four WitnessConsent lines match byte-for-byte: `LinkConsentScreen.swift:341-346` `"Tithe looks. It never touches."` / `"Tithe gets read-only access to the financial account you link."` / `"We look back 30 days to verify your transfer. We cannot move your money, and we do not keep your transaction history."` / `"Once the transfer is matched, we keep that match and discard the rest."` equal `CopyBank.swift:1812-1821`. The redesign screen is wired on the flag route: `Integration/RedesignLinkFlow.swift:50`. Note the redesign CTA does not name brokerage while FD-27 hides the Investments destination (`FOUNDER-OPEN-DECISIONS.md:38`), so the frame's string is arguably the more accurate one at V1.
3. **Still holds.**
4. Class **C** (counsel-locked copy vs the design authority; FD-12).
5. Resolution: founder (with counsel) picks one CTA; whichever wins, `WitnessConsentCopyTests` and the redesign `Copy` must pin the same string.

### CONF-8 (A8) — Session setup: "$10" to "$500" rails vs the $200 cap; the money note
1. Sources **[code]** `Tithe/Screens/Redesign/SessionSetupScreen.swift:328-329` `static let rangeLow = "$10"` / `static let rangeHigh = "$500"` (comment `:327` `/// ':427-428' — '$' + DOLLARS.min / '$' + group(DOLLARS.max).`). Policy **[code]** `Tithe/Services/OnboardingStore.swift:25-27` `enum TitheAmountPolicy { static let floor: Double = 10; static let cap: Double = 200` (doc `:5-7` "cap $200 (founder ruling F2a, re-ruled 2026-08-13)").
   Divergence notes quoted **[code]** `SessionSetupScreen.swift:31-43`: `MAJOR DIVERGENCE, REPORTED, NOT RESOLVED ('07-DECISIONS.md' §1 — the markup wins ...): '06-session-loop.md' §'sessionSetup' describes duration pills (1/2/3 hours), a bare time range "20:00 to 22:00", a draggable Tithe amount with a per-path note, and a path row ... NONE of that is what 'SetTermsADark.dc.html' draws`; `:44-48` `SECOND DIVERGENCE, REPORTED: §'sessionSetup' gives the money note as "Held on your card and moved to Chase Savings only if you end early." That string is 'Tithe Commit Flow.dc.html:534''s own 'titheNote', which this component never renders — SetTermsADark's own consequence line is "End early and $25 redirects to your Future." (':563')`.
2. Code today: `SessionSetupScreen` is constructed only from `Tithe/Debug/DebugScreenRouter.swift:596,599` (fixture); the live session terms builder is the shipped view (must-fix 12, FD-34). No member sees "$500". "Held on your card" is a spec-prose string not rendered anywhere in code (grep).
3. **Still holds** as a design-vs-policy conflict; not live.
4. Class **C** (the design's rail literal contradicts a founder money ruling) — and a money-path rule, so founder-only regardless.
5. Resolution: rule the rails read `TitheAmountPolicy.floor/cap` ("$10" / "$200") when the node is wired; retire the `06-session-loop.md` prose that describes the earlier terms design.

### CONF-9 (A9) — Paywall footnote
1. Sources. Prototype **[doc, quoted in code]** `Tithe/Screens/Redesign/PaywallScreen.swift:19-20` `the prototype's own footnote, "Nothing is charged for fourteen days. Cancel any time before then.", is RETIRED per '07-DECISIONS.md' §7`. Ruling **[markup]** `$DROP/_claude_code/07-DECISIONS.md:63-70` `## 7 · Paywall footnote — keep the compliance text ... > **"Fourteen days free. Then $79.99 a year, renewing until you cancel. Cancel any time in Settings."** with the monthly figure substituted when Monthly is selected.`
2. Code renders **[code]** `PaywallScreen.swift:103` `return "Fourteen days free. Then \(price) \(period), renewing until you cancel. Cancel any time in Settings."` with `period` = `"a year"` / `"a month"` (`:102`); headline `:115` `"Fourteen days, then you decide."`.
3. **No longer a conflict** — resolved by the founder ruling; the code follows the ruling.
4. Class **C**, already ruled (record as closed).
5. Resolution: none; keep the note in the file header.

### CONF-10 (A10) — Dollars on a Fitness surface
1. Swept `Tithe/Screens/Redesign/FitGoalScreen.swift`, `FitTargetScreen.swift`, `SessionExitScreens.swift` (`struct FitnessExitScreen` `:268`), `ConsequenceScreens.swift` for `$` inside string literals: **none found** **[code]**. The whole-tree grep for `"...$N..."` literals near fitness/steps/wellbeing words hit only a comment (`Tithe/Components/Redesign/TitheFactCell.swift:121`, a measurement note about "$10 to American Red").
2. Code today: `FitTargetScreen` draws `RedesignAmountPolicy.grouped(Int(value))` with `unit.captionLabel` (`:70`); the live route reads `FitnessGoalPolicy` bands (`Integration/RedesignFitnessFlow.swift:52-56`, `:78`, `:100`); `Metrics.min/max/step` 500/5000/250 (`:122-124`) are fixture defaults only.
3. **No conflict.**
4. n/a.
5. None.

---

## Class B (seeded)

### CONF-11 (B1) — integration-recon.md on HabitsService and the Screen case count
1. Sources **[doc]** `.planning/redesign/integration-recon.md:197` `Shared inputs: **'HabitsService' does not exist on mainline** ('grep -rn HabitsService Tithe' returns nothing) [V]`; `:284` `| 'RedesignHabitsScreen' ('HabitsScreens.swift:83-100') | 'screen: Screen' (13 cases incl. '.hold(marked:)', '.bind', '.lifted') ... | 'HabitsService' (absent on mainline) ...`.
2. Code today **[code]**: `Tithe/Services/HabitsService.swift` exists (7189 bytes); wired at `Tithe/TitheApp.swift:278-280` `let habitsSvc = HabitsService()` / `habitsSvc.configure(modelContext: container.mainContext)` / `_habitsService = StateObject(wrappedValue: habitsSvc)` — the seeded lines hold. `enum Screen` at `HabitsScreens.swift:38-64` has **12** `case` lines (`quizValues`, `quizWeighs`, `quizPace`, `proposal`, `habits`, `addLibrary`, `custom`, `bind`, `hold`, `lifted`, `empty`, `unreadable`).
3. **No longer holds** (both claims are stale).
4. Class **B**.
5. Resolution: dated correction on `:197` and `:284` (or archive the recon; it is a point-in-time survey).

### CONF-12 (B2) — DESIGN-TOKENS-CHEATSHEET names Figtree and Inter
1. Sources **[doc]** `.planning/audit-intake/DESIGN-TOKENS-CHEATSHEET.md:47` `Two-tier system: **Figtree** (display/headline/title/CTA) + **Inter** (body/label/caption/data).` (also `:52-55`). Code **[code]** `Tithe/Design/TitheDesignSystem.swift:589,591,593,596` `static let bold = "NeueHaasDisplay-Bold"` / `static let medium = "NeueHaasDisplay-Mediu"` / `static let roman = "NeueHaasDisplay-Roman"` / `static let accent = "FuturaCyrillicBook"`; the file's own header `:531-535` says the Figtree + Inter system "NO LONGER EXISTS in code ... ZERO Font.custom("Figtree…")/("Inter…") references". Stale tier comments remain inside the file (`:561-567`, `:613` "Display — Figtree SemiBold").
2. **Still holds** (the cheatsheet is wrong; CLAUDE.md already flags it STALE).
3. Class **B**.
4. Resolution: archive the cheatsheet or stamp it superseded at the top; clean the leftover Figtree/Inter tier comments in `TitheDesignSystem.swift:561-567, :613-616`.

### CONF-13 (B3) — FOUNDER-OPEN-DECISIONS filing
1. **[doc]** `.planning/FOUNDER-OPEN-DECISIONS.md:28` `## Resolved (dated)`; `:30-35` the correction: `> **Filing correction, 2026-09-14 (Part 2 plan 7, Task 3).** This section's table is not all resolved items: **FD-34 to FD-53 are OPEN** and were appended here by successive sessions rather than to the Open table above ...`. Rows FD-34 to FD-53 sit at `:45-64`, under the Resolved heading, as the note says. Open table `:7-26` holds FD-1 to FD-13, FD-9, FD-24, FD-25; a second block at `:72-84` re-lists FD-21, FD-20, FD-19, FD-1 to FD-5, FD-7 to FD-9 as resolved (the FD-1..9 IDs therefore appear in BOTH tables).
2. FD-54, FD-55, FD-56: **absent** from the register (grep). They exist only in plan 8 and STATUS (CONF-1 §5).
3. Confirmed; **still holds** as a filing debt.
4. Class **B**.
5. Resolution: the tidy pass the note promises (move FD-34..53 above the heading; de-duplicate FD-1..9); register FD-54..56 when plan 8 executes.

### CONF-14 (B4) — must-fix-before-c7 open count
1. **[doc]** `.planning/STATUS.md:40` `The pre-C7 list 'redesign/must-fix-before-c7.md' has **12 open items** (*count corrected 2026-09-14 — the line said 10 while items 21 and 22 had been added since*)`.
2. Counted in `.planning/redesign/must-fix-before-c7.md` **[doc]**: **open (12)**: 4, 6, 7, 8, 9, 12, 13, 14, 15, 16, 21, 22. **Closed (11)**: 1, 2, 3, 5 (DONE), 10, 11 (struck, closed 2026-09-13), 17, 18, 19, 20, 23 (DONE). Total 23.
3. **Still holds** (STATUS is correct).
4. Class **B** (no conflict).
5. None.

### CONF-15 (B5) — "awaited trigger" claim in the session-loop plan
1. The seeded line numbers no longer carry the claim: **[doc]** `.planning/plans/2026-09-12-redesign-session-loop.md:93` `'confirmEarlyExit'); 'ExitConfirmView.swift:85' (amount), ':96-106' (headline by path), ':122-125'`; `:181` `M->>F: Unlock options`; `:234` `fitnessConsequenceActive → shipped ActiveSessionView (no draw)`. The claim lives at `:103` `':556-643' ('confirmTitheAndExit' awaits the trigger ':609-617' BEFORE 'phase = .earlyExit'`, `:191` `S->>S: await ConsequenceService.trigger(...) then phase .earlyExit`, and `:244` `(':609-617'), awaited before '.earlyExit' is set;`. The visible correction is a preface at `:16-21`: `> **Correction 2026-09-13 (live walk).** Three places below ... say 'confirmTitheAndExit' awaits the trigger before setting '.earlyExit'. It does not: the trigger runs in an unawaited 'Task' ('Tithe/Services/SessionService.swift:610-618') and 'phase = .earlyExit' follows at ':643'.` (commit `83f3fc2`).
2. Code today **[code]** `Tithe/Services/SessionService.swift:613-621`:
   ```swift
   Task {
       await capturedConsequenceService.trigger(
           method: method,
           titheAmount: titheAmount,
           fitnessGoal: nil,
           sessionScheduledEnd: scheduledEnd,
           userId: capturedUserId
       )
   }
   ```
   followed by the community `Task { @MainActor in ... }` (`:625-632`) and `phase = .earlyExit` at **`:635`** (`confirmTitheAndExit()` opens at `:565`). The correction's own citations (`:610-618`, `:643`) are off by a few lines at HEAD (`:613-621`, `:635`).
3. Correction **holds** in substance; its line numbers **no longer hold**; the three original sentences were left uncorrected in place (the preface is the correction).
4. Class **B**.
5. Resolution: re-stamp the preface's citations to `:613-621` / `:635`; optionally strike-through `:103`, `:191`, `:244` inline.

### CONF-16 (B6) — Navigation: TITHE.md vs shipped vs redesign vs design-law
1. Sources.
   - **[doc]** `TITHE.md:76` `| Navigation | 5 tabs: Dashboard · Schedule · Clarity · Community · Profile | [TitheApp.swift:374]`; `:79` `[TitheApp.swift:374-433] ... A second, complete 5-tab 'TabView'`; `:8` `Last verified against source: **2026-07-31**, commit '78916a8'.`
   - Shipped **[code]** `Tithe/TitheApp.swift:374` is now inside `handleDeepLink`'s doc comment (`:368-380`; `DeepLinkDispatcher(` at `:377`); `TabView(` does not appear in `TitheApp.swift` (grep; `:544` comment says "The TabView itself lives in 'TitheTabShell'"). The shipped tab bar is `Tithe/Design/TitheTabShell.swift:22-26` reading `CopyBank.Redesign.Navigation.*`, which at `Tithe/Utilities/CopyBank.swift:1284-1288` are `"Home"`, `"Schedule"`, `"Clarity"`, `"Community"`, `"Settings"` (identifiers still say `dashboardTab` / `profileTab`).
   - Redesign **[code]** `Tithe/Components/Redesign/TitheTabBar.swift:126-130` `"Home"`, `"Schedule"`, `"Clarity"`, `"Community"`, `"Settings"`; accessibility label for `.schedule` is `"Calendar"` (`:148`, reproducing `Tithe Tabs.dc.html:788`'s `aria-label`, reported as a WCAG 2.5.3 divergence at `:135-145`).
   - Design law **[markup]** `$DROP/design-law.md:39-40` `## Tabs` / `Home · Schedule · Clarity · Community · Settings.`
2. Shipped, redesign and design-law **agree** (Home / Schedule / Clarity / Community / Settings). TITHE.md's labels and both citations are stale.
3. **No longer holds** (TITHE.md is the bug).
4. Class **B**.
5. Resolution: dated correction to `TITHE.md:76-79` citing `TitheTabShell.swift:22-26` + `CopyBank.swift:1284-1288`; re-verify stamp.

### CONF-17 (B7) — TITHE.md citations
Each checked at HEAD:
- `donationTimeoutInterval = 300`, `ConsequenceService.swift:71` — **resolves** **[code]** `Tithe/Services/ConsequenceService.swift:71` `static let donationTimeoutInterval: TimeInterval = 300` (used `:354`, `:430`). TITHE.md `:47-48` holds.
- `FitnessDebt.carryForwardDays = 2` — **resolves** **[code]** `Tithe/Models/FitnessDebt.swift:48` `static let carryForwardDays = 2`; formula `:88` `remainingGap(...) / Double(carryForwardDays)`. TITHE.md `:55` holds (it cites the file, not a line).
- Strike copy at `Screen7_FamilyControlsPriming.swift:39` — **line drifted**: the string is at **`:48`** **[code]** `"Revoking this permission during an active session counts as a strike. After three strikes, your Tithe membership is revoked.",` (`:39` is `primingView.transition(.opacity)`). TITHE.md `:98-100` quote is exact; the line number is stale.
- `EarlyExitDecisionView.swift:54 says "Exit N of 3"` — **does not resolve** **[code]** `Tithe/Views/EarlyExitDecisionView.swift:54` is `Text(CopyBank.ExitPending.headline)` = `"What will you spend it on?"` (`CopyBank.swift:2162`); no `"of 3"` literal exists in that file or anywhere in `Tithe/` outside the Habits step counter (`HabitsScreens.swift:984-986` `"1 of 3"` etc.). The "Exit N of 3" label named as "known defect, task #111" (TITHE.md `:106-107`) is gone from the shipped view.
3. Two of four citations **no longer hold**.
4. Class **B**.
5. Resolution: TITHE.md dated corrections: `:98` → `:48`; strike the `:106-107` parenthetical (defect no longer present) or re-cite where the counter renders if it renders anywhere (not found).

---

## Class C (seeded)

### CONF-18 (C1) — Primary pill height 56 vs 58
1. Sources **[markup]** `$DROP/WORTHY_HABITS.md:140` `buttons pill (999px), primary 56px tall, secondary/quiet 48px.` vs `$DROP/_claude_code/screens/09-worthy-habits.md:23-26` `1. **Button height.** 'WORTHY_HABITS.md' specifies primary 56pt / secondary 48pt. The Sept 2026 CTA normalization governs: **every primary pill is 58pt** ... Quiet secondaries stay 44pt as elsewhere.`
2. Code uses **58** **[code]**: `Tithe/Components/Redesign/HabitsContentBlocks.swift:801` `TithePillButton(label, style: gated ? .gated : .primary, ...)` → `Tithe/Components/Redesign/TithePillButton.swift:163` `static let height: CGFloat = TitheLayout.ctaHeight` (applied `:120`) → `Tithe/Design/TitheDesignSystem.swift:2602` `static let ctaHeight: CGFloat = 58`. (Outlier, not Habits: `Tithe/Screens/ManifestoView.swift:262` `static let ctaHeight: CGFloat = 56`.)
3. **Still holds** as a doc-vs-doc disagreement; the code has picked 58 per the later doc.
4. Class **C** (the design authority disagrees with itself), though the package already resolves it in the later file.
5. Resolution: founder confirms 58; stamp `WORTHY_HABITS.md:140` superseded.

### CONF-19 (C2) — Proposal headline count
1. Sources **[markup]** `$DROP/WORTHY_HABITS.md:183` `Headline count follows the chosen pace (four / five / six).` vs prototype `$DROP/Tithe Habits.dc.html:105` `... >Five habits, proposed.</div>` (a single literal). Code **[code]** `HabitsScreens.swift:1005` `static let proposalHeadline = "Five habits, proposed."`.
2. P-14 **[doc]** `.planning/plans/2026-09-14-redesign-worthy-habits.md:248` `"Four habits, proposed." / "Five habits, proposed." / "Six habits, proposed." | ... **P-14** (the design's own rule, 'WORTHY_HABITS.md:183')`, `:416` `static func proposalHeadline(count: Int) -> String // 4 "Four habits, proposed." 5 "Five…" 6 "Six…" (P-14)`.
3. **Still holds** (code is the fixture literal; the two variants are proposed, not approved).
4. Class **C** (prose vs prototype; new strings need the founder).
5. Resolution: founder approves P-14's two strings.

### CONF-20 (C3) — `reference/habHold.png` predates FD-5
1. Sources **[doc]** `.planning/redesign/phase9b-report.md:37` `| 'habHold' | **3.68** | ✗ over 2.5 | §2.2 — **the reference is stale.** 1.42% without FD-5's line |`; `:81-82` `habHold WITH FD-5's line     3.68%   ✗` / `habHold WITHOUT it           1.42%   ✓`.
2. Files **[markup]** `ls -l`: `$DROP/_claude_code/reference/habHold.png` 122684 bytes, mtime `Sep 9 09:43`; `$DROP/_claude_code/07-DECISIONS.md` 8023 bytes, mtime `Sep 9 09:44`; `reference.pre-plan1b/habHold.png` same size, mtime `Sep 9 09:37`, and `cmp` reports the two PNGs **identical**. The mtimes are copy times (the whole drop was re-copied Sep 9), so they cannot date the capture; the identical bytes across the pre-plan1b snapshot confirm the reference was never regenerated after FD-5. §5 is dated in the doc header only (`07-DECISIONS.md:1` `# Decisions — 2 Sept 2026`).
3. **Still holds.**
4. Class **C** (reference debt under a founder ruling; regen is mechanical but the founder judges pictures).
5. Resolution: regenerate `habHold.png` from the updated markup with `capture-references.mjs` (plan 8 carries it).

### CONF-21 (C4) — "The shield lifts in 10 minutes either way." and the prototype markup
1. Sources **[code]** `HabitsScreens.swift:1115-1121` comment `the one Phase 9b string that is NOT in 'Tithe Habits.dc.html': the markup and 'reference/habHold.png' both predate the ruling` / `static let holdCeilingLine = "The shield lifts in 10 minutes either way."`; ruling **[markup]** `07-DECISIONS.md:47-48` `the bound stated once beneath: **"The shield lifts in 10 minutes either way."**`.
2. Markup today **[markup]**: `$DROP/Tithe Habits.dc.html:212` `... >The shield lifts in 10 minutes either way.</div>` — present (1 hit for `either way`, 1 for `10 minutes`); the pre-ruling copy `Tithe Habits.dc.html.pre-fd5.bak` has **0** hits. The markup was updated after FD-5; the code comment is stale, the PNG is not (CONF-20).
3. **No longer holds** for the markup; still holds for the PNG.
4. Class **B** for the comment (a code comment is a doc claim), **C** for the reference.
5. Resolution: amend the `:1115-1120` comment to "the markup carries it since the FD-5 edit; only the PNG predates it".

### CONF-22 (C5) — Em dashes in shipped Community editorial
1. Seed file **[code]** `Tithe/Resources/community-seed.json` (loaded by `Tithe/Services/CommunityFeedService.swift:183-185`; header `:178-182` says it is byte-identical to `backend/scripts/community-seed.json`, both sourced from `.planning/COMMUNITY-V1-CONTENT-DRAFT.md`, "never edit either JSON directly"). Em dashes are escaped `—`; 6 in each copy. Occurrences (body field, line in the JSON):
   - `:5` slug `commitment-device`: `...setting aside a fixed portion of what you had wasn't sacrifice — it was proof.`
   - `:12` `nobody-sends-monday`: `Nobody hands you a mood, a pace, or a plan for it — the calendar just turns over, indifferent...`
   - `:19` `already-spoken-for`: `...red gets noticed faster than blue — that wasn't an accident, it was a meeting.`
   - `:26` `phone-face-down`: `...a running count of what might be arriving — a reply, a like, a piece of news...`
   - `:33` `didnt-miss-anything`: `...made sure there would never be one — no back cover, no last page, no natural place to stop.`
   - `:47` `no-phones-on-the-table`: `It just becomes true for an hour — nothing feels more interesting than the person across the table.`
2. Redesign rendering **[code]**: `Integration/RedesignCommunityTab.swift:87-89` maps live posts to `body: CommunityEditorial.excerpt(from: $0.body)`; `excerpt` (`Tithe/Screens/Community/CommunityFeedView.swift:254-272`) returns the first sentence, plus the second when the first is under 60 characters (`:246`, `:268-269`). So the feed card line (`CommunityScreen.swift:184` `Text(item.line)`) carries an em dash for `commitment-device` (opener 35 chars → second sentence appended), `nobody-sends-monday` (40 chars) and `no-phones-on-the-table` (49 chars); the other three keep the dash out of the excerpt. Opening a card pushes the SHIPPED reader (`RedesignCommunityTab.swift:24-27` `CommunityPieceReaderView(piece: piece)`), which renders the full `piece.body` (`CommunityPieceReaderView.swift:79`) — all six em dashes reach a member there.
   Other shipped em dashes in member-facing strings **[code]**: `Tithe/Utilities/CopyBank.swift:1157` `scheduleTabDeniedBody = "... can't start until it's allowed again — or turn off Sync with Calendar ..."`; `Tithe/Views/FitnessExitDecisionView.swift:529` `.accessibilityHint("Ends the session. Nothing is owed — your apps unlock now.")` (also uses "owed"); `Tithe/Services/AuditQuestionBank.swift:442, :472` question `context:` strings (rendered at `Tithe/Screens/AuditQuestionView.swift:51`).
3. **Still holds.**
4. Class **C** (the law bans em dashes; the editorial set is CMO-locked; copy edits are the founder's).
5. Resolution: founder either exempts long-form editorial bodies from the em-dash rule or has the CMO set re-punctuated in `COMMUNITY-V1-CONTENT-DRAFT.md` and re-propagated to both JSONs.

### CONF-23 (C6) — design-law's own examples use the retired word "window"
1. Sources **[markup]** `$DROP/design-law.md:7` `**"Window" is retired from all member-facing copy (Aug 2026 migration).**` vs `:31` `Default idle: "Your time is still yours." / "Set a window for what you want to keep." / [Set the terms].` and `:43` `"Without it, nothing holds" is retired → "Tithe needs Screen Time access to protect your window."`
2. Prototype and code render neither string. Home idle **[code]** `Tithe/Screens/Redesign/HomeIdleScreen.swift:224-227` `heroLine = "Decide\nwhere your\nattention goes."` / `subLine = "And what it\u{2019}s worth."` / `startCTA = "Start reclaiming"`; **[markup]** the prototype carries `And what it’s worth.` and 0 hits for `Set a window` in any `.dc.html`. Screen Time gate **[code]** `Tithe/Screens/Redesign/GateScreenTimeScreen.swift:113-114` `"Screen Time access was turned off."` / `"Tithe needs Screen Time access to shield your time. Nothing is shielded until it is back on."`; **[markup]** same `sub:` string in the prototype; 0 hits for `protect your window`. `PermissionsScreen.swift:770` `"Tithe shields through Screen Time."`, `:772` `"Connect Screen Time"`; the denied line comes from `PermissionsSequence.deniedLine(for:)` → `CopyBank.ScreenTimeFailure.line(for:)` (`Tithe/Screens/PermissionsSequenceView.swift:114-117`).
   "window" in Redesign string literals: **none** (sweep). The only hits are identifiers `RedesignSessionLoopMapping.swift:40-43` `windowClosed = "Closed"`, `windowDaysFormat = "%d days remaining"`, `windowDayFormat = "%d day remaining"` (the word is in the name, not the string).
3. **Still holds** as the law contradicting itself; the product does not carry the word.
4. Class **C**.
5. Resolution: founder stamps `design-law.md:31` and `:43` superseded by the prototype strings (they read as pre-migration examples left in the law).

### CONF-24 (C7) — FD-32's ruled em dash
1. Sources **[doc]** `.planning/FOUNDER-OPEN-DECISIONS.md:43` `| FD-32 | ... The 'homeReclaimed' variant stays as drawn (no Done, no Protect more; the frame's em dash). Origin: plan 4 G9, G10. |`. Code **[code]** `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:235` `static let reclaimedWidgetLabel = "moved to Future \u{2014} pending"` (used `:180`), with `:228` `/// literal, listed under FD-32 for the founder (the brand rule bars em dashes in app copy).`
2. Code today: the em dash is escaped (`\u{2014}`), which is why a plain `—` grep misses it. It is the only member-facing em dash in `Tithe/Screens/Redesign` + `Tithe/Components/Redesign` (the other 18 sweep hits are `#Preview` names and one log line).
3. **Still holds** — recorded as a **ruled exception** (founder, 2026-09-13).
4. Class **C**, closed.
5. Resolution: none; add the exception to the design-law em-dash rule so the linter and audits stop re-raising it.

---

## New conflicts found while checking

### CONF-25 — `TitheDesignSystem.swift` still narrates the Figtree/Inter tiers
**[code]** `Tithe/Design/TitheDesignSystem.swift:561-567` (`DISPLAY TIER = Figtree`, `TEXT + DATA TIER = Inter`, `SCRIPT accent = Inter Italic`) and `:613` `// Display — Figtree SemiBold` sit beneath a header (`:531-535`) that says the system no longer exists. The tokens themselves use `Face.bold` etc. (`:614-616`). Class **B** (stale in-file doc). Resolution: delete or date the leftover comments.

### CONF-26 — Redesign schedule tab's accessible name "Calendar" vs visible "Schedule"
**[code]** `Tithe/Components/Redesign/TitheTabBar.swift:127` `case .schedule: return "Schedule"` vs `:148` `case .schedule: return "Calendar"` (accessibility), reproducing `Tithe Tabs.dc.html:788` per the file's own note `:135-145`, which calls it a WCAG 2.5.3 failure "to reconcile in the prototype source, not in Swift". Class **C** (the prototype disagrees with itself; the fix is a source edit the designer/founder owns). Resolution: rule the `aria-label` to "Schedule" in the source and mirror it.

### CONF-27 — "No streaks." in the permissions step body
**[code]** `Tithe/Screens/Redesign/PermissionsScreen.swift:781` `"No reminders. No encouragement. No streaks."` — verbatim from **[markup]** `$DROP/Tithe Permissions.dc.html:159` `tnote: 'No reminders. No encouragement. No streaks.'`. The banned list (CLAUDE.md, design-law) names "streaks"; the string uses it in negation. Class **C** (founder-reviewed copy vs the law's banned list). Resolution: founder confirms the negated use is allowed, or the linter's banned-word rule gains a "negated mention" exemption.

### CONF-28 — Shipped em dash and "owed" in a live accessibility hint
**[code]** `Tithe/Views/FitnessExitDecisionView.swift:529` `.accessibilityHint("Ends the session. Nothing is owed — your apps unlock now.")` — two banned tokens in one shipped, VoiceOver-read string on the Fitness path; also `Tithe/Utilities/CopyBank.swift:1157` `scheduleTabDeniedBody` carries an em dash. Class **A** if the shipped views retire on C7 (the fitness-exit variants have no redesign draw yet — must-fix 14, FD-36 — so this one may survive the flag). Resolution: fold into FD-36's draw; until then a one-line copy fix is a founder decision.

### CONF-29 — FD-53's and B5's line citations have drifted
Already noted inline (CONF-6, CONF-15): `FOUNDER-OPEN-DECISIONS.md:64` cites `RedesignClarityTab.swift:129-131` (now `:151-152`); the session-loop plan's correction cites `SessionService.swift:610-618` / `:643` (now `:613-621` / `:635`). Class **B**. Resolution: re-stamp both with the HEAD hash.

---

## Banned-word sweep (Tithe/Screens/Redesign + Tithe/Components/Redesign, string literals only)

Method: `scratchpad/sweep.pl` — for every `.swift` file, skip `//`-led lines, extract double-quoted literals (trailing `// …` stripped), match each pattern inside the literal only. Cross-checked with plain `grep -rn -E '"[^"]*X[^"]*"'` for `user`, `!`, `owed`, `·`. Multi-line `"""` blocks are scanned line-wise.

| Token | Hits in literals | Member-facing | Notes |
|---|---|---|---|
| failure | 0 | 0 | |
| failing | 0 | 0 | |
| failed | 1 | 0 | `Integration/RedesignClarityTab.swift:118` log string `"RedesignClarityTab: session fetch failed — …"` (debug) |
| win / winning | 0 / 0 | 0 | |
| lose / losing | 0 / 0 | 0 | |
| punish* | 0 | 0 | |
| fine / fines | 0 / 0 | 0 | |
| streak* | 1 | **1** | `PermissionsScreen.swift:781` `"No reminders. No encouragement. No streaks."` (CONF-27) |
| discipline* | 0 | 0 | |
| guilt* | 0 | 0 | |
| owed | 0 | 0 | (shipped, outside the sweep scope: `Views/FitnessExitDecisionView.swift:529`, CONF-28) |
| window | 0 | 0 | identifiers only (`RedesignSessionLoopMapping.swift:40-43`) |
| user (word) | 0 | 0 | |
| em dash — (incl. `\u{2014}`) | 19 | **1** | member-facing: `Integration/RedesignHomeMapping.swift:235` (FD-32 ruled exception, CONF-24). Debug: `RedesignClarityTab.swift:118` log. The other 17 are `#Preview` names: `TheDealScreen.swift:103,107`; `SignInScreen.swift:540`; `ForkScreen.swift:154`; `ObligationScreens.swift:606,609`; `LinkConsentScreen.swift:381`; `PathConcreteScreen.swift:76,80,84`; `CelebrationScreen.swift:91,95`; `AuditPlatformsScreen.swift:129`; `AuditNotedScreen.swift:70,74`; `Components/Redesign/TabSurfaceBlocks.swift:320,330` |
| `!` inside a literal | 1 | 0 | `Components/Redesign/AuditContentBlocks.swift:426` `"\(allButLast) and \(phrases.last!)"` — a force-unwrap inside interpolation, code not copy |
| middle dot · | 0 | 0 | |
| emoji | 0 | 0 | |

Member-facing hit count: streak 1, em dash 1 (ruled), everything else 0.

---

## Method

Commands (all read-only, run from the repo root): `git rev-parse`, `git status`, `sed -n`, `grep -rn --include='*.swift'`, `awk`, `ls -l`, `cmp`, `find`, `git ls-files` / `git check-ignore`, `git log -- <file>`, and the perl sweep above (`scratchpad/sweep.pl` → `scratchpad/sweep-raw.txt`). Nothing under `Tithe/Services/` was opened other than to read.

Sampled: every seeded file:line was opened at HEAD and re-cited where it had drifted; every prototype string quoted was grepped in `$DROP/*.dc.html` (the `.pre-fd5.bak` / `.pre-plan1b` snapshots used to date edits, since the drop is gitignored and carries no history); the Community seed was read in full (8 posts) and the excerpt rule traced from the redesign tab to the shipped reader.

Not verified: no build, test or simulator run (documentation audit; no executable claims were made). File mtimes under `$DROP` are copy times (Sep 9) and were not used to date anything. `backend/scripts/community-seed.json` was only counted for `—` (6, same as the bundle), not diffed byte-for-byte. Whether `"Exit N of 3"` renders anywhere else in the shipped app was checked by a tree-wide grep for `of 3"` only.
