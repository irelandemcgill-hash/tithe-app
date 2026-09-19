# D-B2 / FD-D-B2-a — mutants run, suite measured, captures taken

Verified at HEAD (`83c032b`), lane sim `21BBED78` (tithe-p3-sim), DerivedData `tithe-redesign-p3`.

**Mutant A** (`db2-editor-terms-return`, Task 1 pin `ScheduleIngestTests.testTheScheduleEditorWritesNoPerBlockTerms`):
re-added `@State private var redirectMethod` to `ScheduleEditorView.swift` → FAILED as required:
`ScheduleAdoptionTests.swift:418: XCTAssertFalse failed - the editor states no per-block method:
adoption uses the standing one`. File restored; `git diff --quiet` clean.

**Mutant B** (`db2-upcoming-note-returns`, Task 2 pin `RedesignHomeMappingTests.test_theUpcomingCellQuotesNoPerBlockPrice`):
restored `amount: $0.stake, pathName: ...` at `HomeView.swift`'s redesign upcoming call site →
FAILED as required: `RedesignHomeMappingTests.swift:408: XCTAssertFalse failed - the redesign arm
passes no slot stake into the upcoming cell`. File restored; `git diff --quiet` clean.

**Full suite**, erased lane simulator, one run: **Executed 2578 tests, with 4 tests skipped and 0
failures (0 unexpected), TEST SUCCEEDED** — matches the expected `2565 + 3 + 8 + 2 = 2578`
(D-B2 gate + the four link-failure-line commits on top).

**Captures** (`homeSoon-before.png` / `homeSoon-after.png`, simulator iPhone 17 (21BBED78) ·
Debug · text size 100% · fixture route `homeSoon`, `SIMCTL_CHILD_TITHE_SESSION_PHASE=idle`):
byte-identical (same MD5). `-titheScreen homeSoon` renders the fixed `.startingSoon` hero
fixture (`ScreenFixtures.homeSoonHeroLine`/`homeSoonSubLine`: "You start reclaiming in 20
minutes." / "14 apps will be shielded until 22:00." / "View terms"), which never carried the
withdrawn "$X to Y if it ends early" line — that line lived only in the `.upcomingRelevant`
upcoming-cell state, reachable through the live route beyond a 60-minute threshold, not through
this fixture. The fixture therefore cannot evidence Task 2's change; the evidence for Task 2 is
the pin (`test_theUpcomingCellQuotesNoPerBlockPrice`) and mutant B above.
