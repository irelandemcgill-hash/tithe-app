# Cross-surface repeats (controller's half of the test, 2026-09-16)

No single reviewer can see these: each audits one surface. A repeat is only a FAILURE when the
same member meets the same policy or mechanic twice in one journey. A repeat is CORRECT when
each screen must stand alone (an unreadable state must explain itself wherever it appears) or
when it is a control label whose consistency is the point.

- **"Morning routine"** — ScheduleScreen, SettingsScreens, StartingScheduleScreen
- **"Start reclaiming"** — ClarityScreen, HomeIdleScreen, HomeScreen, SessionSetupScreen
- **"Take a 10-minute walk"** — HabitsContentBlocks, HabitsScreens
- **"reclaimed all time"** — ClarityScreen, RedesignClarityMapping
- **"I'll do this later"** — LinkCheckingScreen, LinkChooseScreen, LinkConsentScreen
- **"What gets shielded."** — AppSelectionScreen, RedesignAppSelectionFlow
- **"Apple shows the list. Tithe only ever sees a count."** — AppSelectionScreen, RedesignAppSelectionFlow
- **"All that apply."** — AuditCommitmentsScreen, AuditPlatformsScreen
- **"We can't read your Tithe history right now."** — ClarityScreen, HomeScreen
- **"Nothing is lost. It just can't be shown yet."** — ClarityScreen, HabitsScreens
- **"Marked on your word. Never verified."** — ClarityScreen, HabitsScreens
- **"Take the values quiz"** — ClarityScreen, HabitsScreens
- **"Philanthropy"** — ClarityScreen, OnboardingContentBlocks
- **"Where it goes"** — ClarityScreen, RedesignClarityMapping
- **"What matters"** — ClarityScreen, RedesignClarityMapping
- **"redirected this week"** — ClarityScreen, RedesignClarityMapping
- **"Two hours. Reclaim them."** — CommitFlowSessionScreens, ShieldPhaseScreens
- **"Keep reclaiming"** — CommitFlowSessionScreens, SessionExitScreens
- **"Transfer pending"** — ConsequenceScreens, ObPendingScreen
- **"Reclaimed this month"** — HomeCommitFlowScreens, HomeIdleScreen
- **"On your word"** — ObligationScreens, RedesignObligationMapping
- **"(twelve)(mm) (meridiem)"** — RedesignScheduleMapping, ScheduleScreen
- **"Tithe looks. It never touches."** — LinkCompleteScreen, LinkConsentScreen
- **"Carry it forward"** — ObligationScreens, SessionExitScreens
- **"Chase Checking"** — ObligationScreens, SettingsScreens
- **"Chase Savings"** — ObligationScreens, SettingsScreens
- **"Google Calendar"** — ProfileScreen, ScheduleScreen
- **"Evening wind down"** — SettingsScreens, StartingScheduleScreen

## Controller's read — which of these the test actually catches

**Likely failures** (one member, one sitting, told twice):
- *"Tithe looks. It never touches."* on `linkConsent` and again on `linkComplete`, two screens apart in the same flow. The second is the same promise to someone who has just acted on it.
- *"Apple shows the list. Tithe only ever sees a count."* and *"What gets shielded."* on the app-selection screen and again on the picker presented over it. The member reads the same two lines with the sheet open and closed.
- *"Marked on your word. Never verified."* on habits and on Clarity, with *"Marked on your word. Tithe never checks."* a third time on the hold screen. Already filed as **FD-85(b)**.

**Correct repeats, leave alone:**
- The unreadable pair (*"We can't read your Tithe history right now." / "Nothing is lost. It just can't be shown yet."*) across Home, Clarity and habits. A screen that cannot show its data has to say so itself; the member is not comparing screens.
- Control labels held consistent on purpose: *Start reclaiming*, *Keep reclaiming*, *Carry it forward*, *Take the values quiz*, *I'll do this later*.
- Fixture and member data that happens to repeat: habit names, bank names, schedule row names, path names, clock formats.
