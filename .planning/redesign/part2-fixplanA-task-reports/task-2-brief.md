### Task 2: Home tells the truth and acknowledges (A3 to A9)

**Files:** Modify `HomeScreen.swift:380-390, 697-745`, `HomeIdleScreen.swift`, `RedesignHomeContent.swift`,
`RedesignHomeMapping.swift`, `RedesignHomeFlow.swift`, `HomeView.swift:895-960, 1096-1104, 1312-1333`
(+ the `try?` sites, + a `lastStartRefusal` observer), `ObligationScreens.swift:492-543`;
`RedesignHomeFlowPinTests.swift`, `RedesignHomeMappingTests.swift`, `RedesignFixPlanAPinTests.swift`.

- [ ] **Step 1: Failing tests.**

```swift
// RedesignHomeMappingTests
func testCarriedStandingMapsProgressAndDaysRemaining() {
    let c = RedesignHomeMapping.content(sources: .init(/* existing fields */, carriedProgress: (delivered: 1100, target: 1500, unit: "steps"), carriedDaysRemaining: 2))
    XCTAssertEqual(c.carriedProgressLabel, "1,100 of 1,500 steps")   // CopyBank.Home.carriedProgressFormat
    XCTAssertEqual(c.carriedProgressFraction, 1100.0/1500.0, accuracy: 0.001)
    XCTAssertEqual(c.carriedDaysRemainingLabel, /* CopyBank.Home.carriedWindowFormat with 2 */)
}
func testUpcomingCellMapsTheShippedLines() {
    let start = /* Thu 20:00 */, end = /* 22:00 */
    let c = RedesignHomeMapping.content(sources: .init(/*…*/, upcoming: .init(start: start, end: end)))
    XCTAssertEqual(c.upcomingTitle, HomeView.upcomingTimeLine(start: start, end: end))
}
// RedesignFixPlanAPinTests (source pins, codeOnly)
func test_theNoticeRendersOnTheRedesignSurface()      // `redesignSurface(` body contains `obligationNotice`
func test_theCarriedStandingIsNoLongerEmpty()          // HomeScreen `standingCard` `.carried` arm contains `carriedProgressLabel`, not `EmptyView()`
func test_upcomingRelevantHasItsOwnBlock()            // `.upcomingRelevant` no longer in the `idleBlock` fallthrough list
func test_theDayTenCardIsInertOnRelease()             // the Button at HomeView:1099 sits inside `#if REDESIGN_ENABLED` with a bare `#else` rendering `HomeStandingCard(standing: alertCard)`
func test_aRefusedStartIsSurfaced()                   // HomeView contains `.onChange(of: sessionService.lastStartRefusal)` assigning `CopyBank.Obligation.refusalNotice`
func test_homeViewSwallowsNoFetch()                   // no `try? modelContext.fetch` in HomeView
func test_theLedgerScrolls()                          // LedgerScreen body contains `ScrollView` and the `CopyBank.Ledger.empty` branch
```

  Update `RedesignHomeFlowPinTests.test_homeViewFlagSitesEachCarryAReleaseBranch` to the new count
  (18 + the sites this task adds; state the arithmetic in the comment). Mutants: revert each pin's
  target (e.g. put `EmptyView()` back; drop `#else`).
- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: Implement.** Content: `carriedProgressLabel`, `carriedProgressFraction`,
  `carriedDaysRemainingLabel`, `upcomingTitle`, `upcomingNote` on `RedesignHomeContent` with
  fixture defaults (`""`/`0`); `Sources` gains the inputs; the mapping formats with the CopyBank
  formats (the shipped `HomeView.standingCards` shows the reads). `HomeScreen.standingCard`'s
  `.carried` arm draws the outlined card per `05-home.md:44-46` from those labels;
  `HomeIdleScreen` gains the same section under its record. `.upcomingRelevant` gets an
  `upcomingBlock` (the cell per `:56-58`; the note string read from the prototype's markup, else
  title-only and a P-item reported). `RedesignHomeFlow` receives `notice: String?` and the
  screens draw it as the caption; `HomeView.redesignSurface(state:now:)` passes `obligationNotice`
  and adds `.onChange(of: sessionService.lastStartRefusal) { _, r in if r != nil { obligationNotice = CopyBank.Obligation.refusalNotice } }`
  on both routes (the shipped route's `obligationNotice` renderer already exists). The Day-7
  Button wrapped: `#if REDESIGN_ENABLED Button{…} #else HomeStandingCard(standing: alertCard) #endif`.
  The `try?` fetches → do/catch routing to the existing unreadable path. `LedgerScreen`: rows inside
  `ScrollView(.vertical).scrollIndicators(.hidden)`; when `rows.isEmpty`, the headline plus
  `CopyBank.Ledger.empty` as the sub. Haptics: `tap()` on the quiet links and the alert card,
  `action()` on the pills (via the primitive), and the 380ms rise on the state block through
  `TitheAnimation.motion(_:reduceMotion:)`.
- [ ] **Step 4: Run, expect PASS** + the constraint-5 set + fixture byte-identity for
  `homeIdle`, `homeSoon`, `obOutstanding`, `obDayTen`, `ledger` (`cmp`). Seeded captures:
  `-titheSeedHomeCarried` (or the existing debt seed at day 2) and an upcoming seed
  (`-titheSeedHomeUpcoming 120`) on the live route; look at both and describe them.
- [ ] **Step 5: Mutants**, reverted.
- [ ] **Step 6: Commit** `fix(redesign): Home renders the money-failure notices, the carried standing, the upcoming cell and a refused start; the Day-7 card is inert on Release; the ledger scrolls (fix plan A Task 2)`.

