# Philanthropy "Coming soon" at launch (staged, `staged/philanthropy-soon`)

Plan: `.planning/plans/2026-10-01-philanthropy-coming-soon.md` (register T addendum 55, approved in addendum 57). Staged and unmerged; nothing lands before her word on the pictures and P-183. Code is in a worktree, `/Users/irelandmcgill/Tithe-staged-phil`. Pictures: `final/sheets/philanthropy-coming-soon-pictures.pdf` (BEFORE and AFTER side by side, one page per surface, P-183 marked PROPOSED), with `final/app/`, `final/manifest.tsv` and `final/capture.sh`.

## What it does

One launch constant, `LaunchAvailability.philanthropy = false` (`Tithe/OnboardingState.swift`). Philanthropy stays drawn, as "Coming soon" (P-183), and cannot be chosen. A device that already holds the stored cause method keeps it (never rewritten), is never offered it, and starts no hour on it until the member picks a live path. Nine surfaces change:

1. Onboarding fork (10, "What do you value"): Philanthropy cell dimmed, "Coming soon", not a button; a resumed stored cause marks nothing and Continue is dead.
2. S2 "Where it redirects": the Philanthropy panel is dimmed, "Coming soon", never current.
3. Settings method switcher: Philanthropy dimmed, "Coming soon", not tappable, never preselected; Save waits for a live pick and closing writes nothing.
4. Suggested-redirect card: never proposes Philanthropy (`RedirectRecommendationEngine`).
5. S1 to S2 routing: a stored cause goes through S2 first (`RedesignSetupFlow`), the savings precedent.
6. S3 commit body backstop (`SetupFlowView.commitAndStartSession`): refuses a stored coming-soon path; S3 then shows the existing P-124c line, not a stale reason (final fix round, `RedesignSessionLoopMapping.commitRefusal`).
7. Scheduled block start (`TitheApp.swift`): refused for a stored cause.
8. Calendar-triggered start (`CalendarService.triggerIfAllowed`): refused, left staged for the next rescan.
9. Watch Begin (`WatchSessionBridge.canStartRemotely`): dims for a stored cause.

Gated files: none edited. Flag sites (`#if REDESIGN_ENABLED`): 32.

Ship check: PASS at `5494a6bf` (2026-10-02): iOS 3026 executed / 4 skipped / 0 failed; backend 153/153; Release build. Floor 3004 → 3026 with its history entry. Flag sites 32; no gated file; `MoneyPathDigestPinTests` unchanged.

## For her word

- **P-183 "Coming soon" (PROPOSED).** The second line of the Philanthropy option on the fork, S2 and the Settings switcher; also read by VoiceOver as part of the option's label. The words are hers in addendum 55; no register row holds them yet.
- **D-1 to D-8** (plan section 2; each carries its recommendation, all taken as written in the build):
  - D-1: look of a disabled option (same cell, second line replaced, name dimmed, not a button).
  - D-2: onboarding's Philanthropy-only screens (13, 16, 35, 28's arm) are skipped by construction; `nextScreen` is not edited.
  - D-3: S2 draws all three panels with Philanthropy as Coming soon; the Settings switcher never preselects it.
  - D-4: existing `.cause` records and the Cause row are unchanged (an owed gift still gates the next hour).
  - D-5: hours that begin without the app in front on a stored cause are refused (schedule, calendar, watch).
  - D-6: S1 keeps stating the stored path; "Start reclaiming" goes to S2 first.
  - D-7: an hour already running on `.cause` when the update installs is carried, not built.
  - D-8: the constant lives in `Tithe/OnboardingState.swift`, beside `TitheMethod`.
- **O-1 to O-8** (plan section 6):
  - O-1 (hers): P-183 and D-1's look.
  - O-2 (hers): D-2 to D-8.
  - O-3 (hers): manifesto beat 5, "A cause you believe in.", promises the path at the cold open; keep it or change it in the onboarding tree.
  - O-4 (hers, counsel if she wants): whether the App Review notes should say Philanthropy is coming soon.
  - O-5 (hers): the Settings switcher's old VoiceOver hint "Not yet available" is unregistered. The build no longer applies it to any card (an unavailable card is a disabled control and carries an empty hint), so this is now mostly closed; confirm.
  - **O-6 (corrected).** The plan's O-6 asked only whether a refused scheduled or calendar start needs a member-visible notice. Corrected: on a scheduled block the DeviceActivity extension still raises the shield, with no hour behind it, until the interval ends. The app-side guard refuses the hour, but `DeviceActivityMonitorExtension` `intervalDidStart` applies the shield without reading the method (checked in source, `DeviceActivityMonitorExtension/`, not on a device). So the member can be shielded with no hour, nothing counted and nothing charged, until the block's interval ends. Not fixed here (the extension and the schedule path were outside this plan's edit surface). A decision for her and the payments engineer: accept for launch (she is the only TestFlight member), or carry a fix. No words are proposed.
  - O-7 (controller): merge order with `staged/u2-m4`, which also edits `TitheApp.swift` (disjoint regions).
  - O-8 (hers): with savings dark and Philanthropy coming soon, Fitness is the only live path; confirm savings is on for submission.
- **The watch's disabled line is untrue for a coming-soon path.** When Begin is dimmed the watch says "Your apps aren't set up yet. That happens on the phone." (`TitheWatch/TitheWatchApp.swift:143`, `:261`). For a stored cause the apps are set up, so the line is wrong. It needs new words (not written here, none invented).
- **The Future card while savings is dark** (Settings switcher): dimmed 0.45 to 0.6 (`TitheOpacity.heavy`, nothing below 55%), no "Not yet available" hint, no arrow. Its subtitle "Opens when savings activates." is unchanged and still unregistered.
- **VoiceOver now differs from plan section 0.4.** Two behaviours, both not actionable. On the onboarding fork (10) and S2 the Philanthropy option is not a button: it is one plain-text element read as "Philanthropy, Coming soon", with no dimmed trait. In the Settings switcher it is a disabled card read as "Philanthropy. Coming soon.", dimmed, with no "Double tap to choose" hint. Corrected 2026-10-02 from the final re-review. Acceptable by design; stated so it is not a surprise.
- **Files changed: 19 under `Tithe/` against the base (the plan said sixteen).** Eighteen at the T9 head `4edadd3d`, plus `RedesignSessionLoopMapping.swift` in the final fix round. Two the plan did not name: `Tithe/Components/AppControls.swift` (disabled controls draw no pressed state) and `Tithe/Screens/SetupFlowView.swift` (the S3 backstop). The 19: `AppControls`, `OnboardingContentBlocks`, `SessionLoopContentBlocks`, `SessionSeed` and `TabSeed` (DEBUG seeds), `OnboardingState`, `CommitFlowSessionScreens`, `ForkScreen`, `RedesignPathMapping`, `RedesignSessionLoopMapping`, `RedesignSetupFlow`, `Screen6_Redirect`, `SettingsView`, `SetupFlowView`, `CalendarService`, `RedirectRecommendationEngine`, `WatchSessionBridge`, `TitheApp`, `CopyBank`.
- **The turn-on cost.** Turning Philanthropy on is one line (`static let philanthropy = true`) plus re-baselining nine launch-state pins, measured by flipping the constant and running the whole suite: in `CalendarServiceTests`, `testACalendarTriggerOnAComingSoonPathStartsNothing` and `testTheCommitBodyRefusesAStoredComingSoonPathAndStartsNothing`; in `KillSwitchPathFilterTests`, `testPhilanthropyIsComingSoonAtLaunch`, `testPhilanthropyIsDrawnButNotSelectable`, `testTheOptionStateTable`, `testTheForkCannotCommitPhilanthropy`, `testAStoredCauseIsNeitherPreselectedNorStartable` and `testOneConstantAndTheWholeAppReadsIt`; in `SessionLoopPinTests`, `test_storedCauseRoutesThroughS2WhilePhilanthropyIsComingSoon`. The names are also in the doc comment on `LaunchAvailability`. It also needs an app update.
- **Legal routing for legacy `.cause` gifts to Every.org, Guideline 3.2.1(vi).** The Every.org gift code stays in the binary and is reachable for a member who already holds a cause gift (an owed gift gates the next hour; D-4). Whether the review notes should say Philanthropy is coming soon, and how legacy cause gifts to Every.org read under 3.2.1(vi), goes to her and counsel. Not decided here. The App Store listing and takeyourtithe.com may still describe Philanthropy as available (plan C-6; route to `tithe-website`).

## Pictures: what the sheet shows, and what it does not

Nine surfaces, BEFORE (lane build at the plan's base, `Tithe-lane` HEAD `42395e43`, no code difference from the merge base) and AFTER (branch head `54d4846b`), simulator `84F742DF` (iPhone 17, iOS 26.2), dark, text size 100%, status bar 9:41. Savings-on shots pass `-launchConfig.savingsEnabled YES` (the cached default is off).

- The fork "holding cause" pair is the clearest: BEFORE marks Philanthropy with Continue live; AFTER marks nothing and Continue is dead.
- The two Settings pictures are retaken unscrolled and now differ: with Future preselected, CHOSEN shows and Save is enabled; with a stored cause, nothing is selected and Save is disabled. `TITHE_START_METHOD` reaches `OnboardingState` through its DEBUG override. The Philanthropy card sits behind the Save pill at this size (shipped layout; the sheet scrolls); it is fully hidden in the Future shot and shows through the dimmed pill in the cause shot.
- **Not captured (3 BEFOREs).** `Settings switcher` and `Settings switcher holding cause`: `-titheSeedMethodSwitcher` is a T9 addition; the base build draws Home. `S2 holding cause`: `-titheSeedMethod` after `-titheSeedSession` is a T9 addition; in the base build the node's own method overwrites it, so S2 draws as for Future (that picture would mislead, so it was dropped). No engine seed was added to get them.

## Not verified, owed on a phone

- VoiceOver on a device: the labels, traits and (absent) hints on the three choosers. Checked in source only.
- The watch: Begin dimming, and the stale-context window (the context is pushed with the next session transition, so Begin may stay lit until then; the phone-side guard refuses).
- A real device that holds a stored cause (never preselected, never started on, value never rewritten), including an App Group state, not a seeded one.
- The scheduled-block shield with no hour behind it (O-6), on a device.
- The S3 backstop on the simulator: unreachable by routing; held by unit tests and the `stale-refusal` and `backstop-removed` mutants only.
