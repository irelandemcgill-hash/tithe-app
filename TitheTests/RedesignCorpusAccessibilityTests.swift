import XCTest
@testable import Tithe
import SwiftUI
import UIKit

// MARK: - RedesignCorpusAccessibilityTests
//
// The a11y-corpus pin (glyph + a11y round, 2026-09-07).
//
// The polish round's RR-2 established that the prototype corpus carries a real
// accessibility specification — 54 `aria-*` occurrences and 10 `role`s across
// the 25 `.dc.html` files, 51 `aria-label`s with 25 distinct values — and that
// the build had never been checked against it. It has now been, row by row.
// These pins hold the rows that were MISSES and are now fixed:
//
//   `Tithe Tabs.dc.html:784/788/792/796/800`  the five tab items had NO
//       accessibility semantics at all — no grouping, no name, no selected
//       state — on every tab-shell node.
//   `Tithe Manifesto.dc.html:48`  the back control announced "Back"; the source
//       names it "Previous".
//   `Tithe Manifesto.dc.html:67` + `:69`/`:131`  the progress row was labelled
//       with the current beat and lost the container's own name, "Progress".
//   `Tithe Prototype.dc.html:91`, `Tithe Habits.dc.html:36`,
//   `Tithe Commit Flow.dc.html:210`, `Tithe Sign In.dc.html:43`  every brand
//       mark was `.accessibilityHidden(true)` where the source declares it a
//       NAMED content image (`role="img" aria-label="Tithe"`).
//   `Tithe Tabs.dc.html:393`  the week grid's event blocks were unlabelled
//       shapes.
//   `Tithe Tabs.dc.html:692`  the Community feed photograph carried its alt
//       text but not the `role="img"` half.
//
// These tests host the REAL views in a `UIHostingController` inside a window —
// the shape `HoldControlAccessibilityTests` (H-1) and `TabShellAccessibilityTests`
// established — and read the LIVE `UIAccessibility` surface. Nothing here
// asserts against the Swift source, so a modifier that does not reach UIKit
// fails.
final class RedesignCorpusAccessibilityTests: XCTestCase {

    // MARK: - Harness (H-1's, verbatim in shape)

    private var window: UIWindow?

    /// SwiftUI builds no accessibility tree until an assistive technology is
    /// attached. Same switch, same `dlsym` resolution, same assertion in
    /// `setUp` so a future OS that drops the symbol turns these RED rather than
    /// vacuously green — see `HoldControlAccessibilityTests` for the full note.
    private static let automationEnabled: Bool = {
        guard let handle = dlopen("/usr/lib/libAccessibility.dylib", RTLD_NOW),
              let symbol = dlsym(handle, "_AXSSetAutomationEnabled") else { return false }
        typealias SetAutomationEnabled = @convention(c) (Bool) -> Void
        unsafeBitCast(symbol, to: SetAutomationEnabled.self)(true)
        return true
    }()

    override func setUpWithError() throws {
        try super.setUpWithError()
        XCTAssertTrue(Self.automationEnabled,
                      "could not attach the accessibility automation switch — these pins would pass vacuously")
    }

    override func tearDown() {
        window?.isHidden = true
        window = nil
        super.tearDown()
    }

    private func host<V: View>(_ root: V) {
        let controller = UIHostingController(rootView: root.frame(width: 402, height: 874))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
        window.rootViewController = controller
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        RunLoop.current.run(until: Date().addingTimeInterval(0.15))
        self.window = window
    }

    private func elements() -> [NSObject] {
        guard let window else { return [] }
        var found: [NSObject] = []
        var seen = Set<ObjectIdentifier>()

        func walk(_ node: NSObject) {
            guard seen.insert(ObjectIdentifier(node)).inserted else { return }
            if node.isAccessibilityElement { found.append(node) }
            if let children = node.accessibilityElements as? [NSObject] {
                for child in children { walk(child) }
            }
            let count = node.accessibilityElementCount()
            if count != NSNotFound && count > 0 {
                for index in 0..<count {
                    if let child = node.accessibilityElement(at: index) as? NSObject { walk(child) }
                }
            }
            if let view = node as? UIView {
                for sub in view.subviews { walk(sub) }
            }
        }

        walk(window)
        return found
    }

    private func labels() -> [String] {
        elements().compactMap(\.accessibilityLabel)
    }

    private func element(labelled label: String,
                         file: StaticString = #filePath,
                         line: UInt = #line) throws -> NSObject {
        let all = elements()
        let matches = all.filter { $0.accessibilityLabel == label }
        XCTAssertEqual(matches.count, 1,
                       "expected exactly one element labelled \"\(label)\", found \(matches.count) "
                       + "(present: \(all.map { $0.accessibilityLabel ?? "<nil>" }))",
                       file: file, line: line)
        return try XCTUnwrap(matches.first, file: file, line: line)
    }

    // MARK: - 1 · The tab bar (`Tithe Tabs.dc.html:784-802`)

    /// The largest miss in the corpus check: the bar exposed nothing. Each of
    /// the five items must now be ONE element carrying the source's own
    /// `aria-label`.
    ///
    /// `.schedule`'s name WAS "Calendar" (`:788` is
    /// `<button aria-label="Calendar">` around `<span>Schedule</span>`) — the
    /// accessible name and the visible name are different strings in the ground
    /// truth, and the redesign's rule is that the ground truth wins. Reported as
    /// a WCAG 2.5.3 divergence to reconcile in the prototype source; asserted
    /// here as what the source says.
    func testTheTabBarNamesEveryItemWithTheSourcesOwnAriaLabel() throws {
        host(TitheTabBar(active: .home, style: .standard))

        for tab in TitheTabBar.Tab.allCases {
            _ = try element(labelled: tab.accessibilityLabel)
        }
        // 2026-09-29: the prototype's `aria-label="Calendar"` around a visible "Schedule" (`:788`) was a
        // WCAG 2.5.3 (Label in Name) failure; the accessible name is now the visible name.
        XCTAssertEqual(TitheTabBar.Tab.schedule.accessibilityLabel, "Schedule",
                       "the accessible name must contain the visible label (WCAG 2.5.3)")
        XCTAssertEqual(TitheTabBar.Tab.schedule.label, "Schedule",
                       "the VISIBLE label is unchanged by the accessibility fix — this round is pixel-neutral")
    }

    /// Grouping, asserted separately from naming: the item is one element, so
    /// the glyph and the visible label are not read as loose siblings beside
    /// it. If `children: .ignore` were dropped, "Schedule" would appear as its
    /// own element next to the item.
    func testEachTabBarItemIsOneGroupedElementNotALooseGlyphAndLabel() {
        host(TitheTabBar(active: .home, style: .standard))

        let all = labels()
        XCTAssertEqual(all.filter { $0 == "Schedule" }.count, 1,
                       "the item is named once; a loose label beside it would make two (labels present: \(all))")
    }

    /// The source expresses the active tab as a colour (`{{ tabHome }}` vs the
    /// faded rest). A colour is not an accessible state, so the active item
    /// carries `.selected` — and only the active one does.
    func testOnlyTheActiveTabCarriesTheSelectedTrait() throws {
        host(TitheTabBar(active: .clarity, style: .standard))

        let active = try element(labelled: TitheTabBar.Tab.clarity.accessibilityLabel)
        XCTAssertTrue(active.accessibilityTraits.contains(.selected),
                      "the active tab does not announce as selected")
        for tab in TitheTabBar.Tab.allCases where tab != .clarity {
            let other = try element(labelled: tab.accessibilityLabel)
            XCTAssertFalse(other.accessibilityTraits.contains(.selected),
                           "\(tab.accessibilityLabel) announces as selected while \(TitheTabBar.Tab.clarity.accessibilityLabel) is active")
        }
    }

    // MARK: - 2 · The brand mark (`role="img" aria-label="Tithe"`)

    /// The corpus's own string, written out here rather than read from
    /// `TitheMarkAccessibility.label`: an expectation computed from the constant
    /// under test agrees with itself when the constant is wrong. (Measured — a
    /// mutant that renamed the constant left all three hosted tests GREEN until
    /// this literal replaced them.)
    private static let markLabelInTheSource = "Tithe"

    /// `Tithe Prototype.dc.html:91` — the shared shell's mark, rendered by BOTH
    /// the onboarding spine chrome (23 nodes) and the session chrome. It was
    /// hidden; the source names it.
    func testBothSharedShellChromesAnnounceTheMarkAsTheSourcesNamedImage() throws {
        for chrome in ["spine", "session"] {
            if chrome == "spine" {
                host(TitheOnboardingSpineChrome(index: 0))
            } else {
                host(TitheSessionChrome())
            }
            let mark = try element(labelled: Self.markLabelInTheSource)
            XCTAssertTrue(mark.accessibilityTraits.contains(.image),
                          "the \(chrome) chrome's mark does not announce as an image — "
                          + "`Tithe Prototype.dc.html:91` is `role=\"img\"`")
        }
    }

    /// `Tithe Habits.dc.html:36`, same shape, a different shell.
    func testTheHabitsChromeAnnouncesTheMarkAsTheSourcesNamedImage() throws {
        host(TitheHabitsChrome())
        let mark = try element(labelled: Self.markLabelInTheSource)
        XCTAssertTrue(mark.accessibilityTraits.contains(.image))
    }

    /// `Tithe Sign In.dc.html:43`. This one was doubly wrong: `TitheWordmark`
    /// carried the label, and the call site's own `.accessibilityHidden(true)`
    /// suppressed it, so the threshold's wordmark was silent.
    func testTheSignInWordmarkIsNotHiddenFromAssistiveTechnology() throws {
        host(SignInScreen())
        let mark = try element(labelled: Self.markLabelInTheSource)
        XCTAssertTrue(mark.accessibilityTraits.contains(.image))
    }

    /// The label is the corpus's own string and there is exactly one of it, so
    /// no site can spell it differently.
    func testTheMarkLabelIsTheCorpusOwnString() {
        XCTAssertEqual(TitheMarkAccessibility.label, "Tithe")
    }

    // MARK: - 3 · The manifesto (`Tithe Manifesto.dc.html:48`, `:67`, `:131`)

    /// The one back control in the corpus that is NOT `aria-label="Back"`. Hosted at beat 1 —
    /// FD-124 minor amends this from beat 0, since the control is now hidden (not just
    /// mislabelled) on the first beat; see the pair of tests below for that behaviour.
    func testTheManifestoBackControlAnnouncesPreviousNotBack() throws {
        host(ManifestoScreen(initialBeat: 1))

        _ = try element(labelled: ManifestoScreen.A11y.previousLabel)
        XCTAssertFalse(labels().contains("Back"),
                       "the manifesto's back control announces \"Back\"; `Tithe Manifesto.dc.html:48` says "
                       + "`aria-label=\"Previous\"`")
        XCTAssertEqual(ManifestoScreen.A11y.previousLabel, "Previous")
    }

    /// Her board (register §T addenda 30, 67, 68) draws no chevron on beat 1, so nothing is there to
    /// announce. (Was FD-124 minor's hidden-at-zero-ink control; the opening no longer draws one.)
    /// *** NAMED MUTANT (opening-back-on-first) — `showsBack` true at beat 0: dies here. ***
    func testTheManifestoBackControlIsNotAnnouncedOnTheFirstBeatWhereItIsNotDrawn() {
        host(ManifestoScreen())
        XCTAssertFalse(labels().contains(ManifestoScreen.A11y.previousLabel),
                       "VoiceOver announces a button that is not on screen (labels present: \(labels()))")
    }

    /// The seam itself, so a future default change cannot make the pin above pass vacuously.
    /// *** NAMED MUTANT (manifesto-beat-seam) — make `initialBeat` ignored: dies here. ***
    func testTheManifestoBackControlIsAnnouncedOnceTheBeatHasOne() throws {
        host(ManifestoScreen(initialBeat: 1))
        _ = try element(labelled: ManifestoScreen.A11y.previousLabel)
    }

    /// The progress row: the container's own name is the LABEL, the current beat is the VALUE.
    /// D2 (addendum 68): the dots are indicators, not tappable, so the row is NOT a tab bar (the
    /// prototype's `role="tablist"` pin retired 2026-10-09).
    func testTheManifestoProgressRowCarriesTheSourcesLabelAndTheCurrentBeatAsItsValue() throws {
        host(ManifestoScreen())

        let row = try element(labelled: ManifestoScreen.A11y.progressLabel)
        XCTAssertEqual(ManifestoScreen.A11y.progressLabel, "Progress",
                       "`Tithe Manifesto.dc.html:67` is `aria-label=\"Progress\"`")
        // The literal, NOT `A11y.beatLabel(0, of:)` — computing the expectation
        // from the function under test would let an off-by-one in that function
        // agree with itself. (Measured: it did, until this line was a literal.)
        XCTAssertEqual(row.accessibilityValue, "1 of \(ManifestoScreen.beatCount)",
                       "the row's value must be the current dot's own `aria-label` (`:131`)")
        XCTAssertFalse(row.accessibilityTraits.contains(.tabBar),
                       "D2: indicators, not tabs; a tab bar promises a tap that does nothing")
    }

    /// The opening (plan 2026-10-09; review rows 2, 12): the hosted headline is a header, and focus is
    /// keyed by beat so only the incoming headline can take it during the dissolve.
    /// *** NAMED MUTANTS `opening-header-dropped` (the `.isHeader` trait removed) and
    /// `opening-focus-unkeyed` (a shared Bool binding): each dies. ***
    func testTheOpeningHeadlineIsTheHeaderAndTakesFocus() throws {
        host(ManifestoScreen(initialBeat: 2))
        let headline = try element(labelled: ManifestoScreen.Copy.beats[2].headline)
        XCTAssertTrue(headline.accessibilityTraits.contains(.header), "the beat's headline is its header")
        let src = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/ManifestoScreen.swift"))
        XCTAssertTrue(src.contains("accessibilityFocused($focusedBeat, equals: beatIndex)"))
        XCTAssertTrue(src.contains("@AccessibilityFocusState private var focusedBeat: Int?"))
    }

    /// Review row 8: Voice Control also answers to "Back" on the chevron, whose label stays "Previous".
    func testTheOpeningChevronAnswersToBackForVoiceControl() throws {
        host(ManifestoScreen(initialBeat: 1))
        let chevron = try element(labelled: ManifestoScreen.A11y.previousLabel)
        XCTAssertEqual(chevron.accessibilityLabel, "Previous")
        XCTAssertTrue((chevron.accessibilityUserInputLabels ?? []).contains("Back"))
    }

    /// `:131` is `'Beat ' + (n + 1) + ' of ' + BEATS.length` — one-based, and
    /// the count is the beat array's own length.
    func testTheBeatLabelIsTheSourcesOwnOneBasedFormat() {
        // Her ruling (addendum 69): "2 of 5", the native page phrasing. *** NAMED MUTANT
        // `opening-beat-word` ("Beat " restored): dies. ***
        XCTAssertEqual(ManifestoScreen.A11y.beatLabel(0, of: 5), "1 of 5")
        XCTAssertEqual(ManifestoScreen.A11y.beatLabel(4, of: 5), "5 of 5")
        XCTAssertGreaterThan(ManifestoScreen.beatCount, 1,
                             "the beat count must come from the copy table, not a literal")
    }

    // MARK: - 4 · The week grid and the Community feed

    /// `Tithe Tabs.dc.html:393` — every event block is a named control. They
    /// were unlabelled shapes, so the densest screen in the app read as nothing.
    func testTheWeekGridNamesEveryEventWithItsOwnTitle() {
        host(RedesignScheduleScreen(state: .normal))

        let all = Set(labels())
        // Re-pointed 2026-09-14 (final review, Important 4) at the rule the BODY routes through:
        // `weekEvents(state:content:)` over the screen's own default content.
        let titles = Set(RedesignScheduleScreen.weekEvents(state: .normal, content: .fixture).map(\.title))
        XCTAssertFalse(titles.isEmpty, "the fixture produced no events; the assertion below would be vacuous")
        for title in titles {
            XCTAssertTrue(all.contains(title),
                          "the week grid exposes no element named \"\(title)\" — "
                          + "`Tithe Tabs.dc.html:393` is `aria-label=\"{{ e.title }}\"`")
        }
    }

    /// `Tithe Tabs.dc.html:692` — `role="img" aria-label="{{ f.alt }}"`. The
    /// alt text was already there; the image trait was not.
    func testTheCommunityFeedPhotographsAnnounceAsNamedImages() throws {
        host(RedesignCommunityScreen(state: .normal))

        let alts = RedesignCommunityScreen.Fixture.items.map(\.alt)
        XCTAssertEqual(alts.count, 3, "the fixture changed; the per-alt assertions below follow it")
        for alt in alts {
            let photo = try element(labelled: alt)
            XCTAssertTrue(photo.accessibilityTraits.contains(.image),
                          "the feed photograph named \"\(alt)\" does not announce as an image — "
                          + "`Tithe Tabs.dc.html:692` is `role=\"img\" aria-label=\"{{ f.alt }}\"`")
        }
    }

    // MARK: - 5 · The tab screens' navigation triggers

    /// Final review (2026-09-14, Important 3). The two elements on the Other-tabs screens that
    /// NAVIGATE — Clarity's "Retake" (presents the shipped `AuditRetakeView`) and a Community
    /// feed cell (pushes the shipped `CommunityPieceReaderView`) — were bare `.onTapGesture`s.
    /// They announced as static text and a named image: no button trait, no VoiceOver
    /// activation, no Full Keyboard Access focus, and, for "Retake", a 33.75pt hit target.
    ///
    /// Read off the LIVE UIKit surface, so a modifier that does not reach UIKit fails.
    ///
    /// *** NAMED MUTANT — reverting either to `.onTapGesture` dies here. ***
    func testTheTabScreensNavigationTriggersAnnounceAsButtons() throws {
        host(RedesignClarityScreen(state: .normal))
        let retake = try element(labelled: RedesignClarityScreen.Copy.auditRetake)
        XCTAssertTrue(retake.accessibilityTraits.contains(.button),
                      "\"\(RedesignClarityScreen.Copy.auditRetake)\" presents the shipped audit retake "
                      + "but does not announce as a button")

        host(RedesignCommunityScreen(state: .normal))
        let buttons = elements().filter { $0.accessibilityTraits.contains(.button) }
        let buttonLabels = buttons.compactMap(\.accessibilityLabel)
        for item in RedesignCommunityScreen.Fixture.items {
            XCTAssertTrue(buttonLabels.contains { $0.contains(item.line) || $0.contains(item.alt) },
                          "the feed cell for \"\(item.line)\" pushes the shipped reader but no element "
                          + "carrying its text announces as a button (buttons present: \(buttonLabels))")
        }
    }

    /// Plan 7's fix-wave re-review parked this for plan 8 Task 0 (ruling R-6).
    ///
    /// The feed cell's activation is TWO modifiers that only work together: the
    /// `.isButton` trait is what VoiceOver announces, and the `.accessibilityAction` is what
    /// actually fires. The live pin above reads the TRAIT off the UIKit tree, so deleting
    /// the action would leave a cell that announces as a button, takes Full Keyboard Access
    /// focus, and does nothing when activated — a trait that lies, and every live assertion
    /// still green.
    ///
    /// Held as a source scan, because "the action is on the SAME element as the trait" is a
    /// fact about where two modifiers sit, which a rendered tree cannot report. Scoped to
    /// `feedCell`'s CALLER (`CommunityScreen.swift`'s `feed`), so an action added somewhere
    /// else in the file does not satisfy it.
    ///
    /// *** NAMED MUTANT — delete the `.accessibilityAction { openItem(item.id) }` line and
    /// this dies; the live button pin above stays green, which is the whole point. ***
    func testTheCommunityFeedCellsActivationSitsOnTheSameElementAsItsButtonTrait() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()      // TitheTests
            .deletingLastPathComponent()      // repo root
        let source = WorthyHabitsPinTests.strippingComments(
            try String(contentsOf: root.appendingPathComponent("Tithe/Screens/Redesign/CommunityScreen.swift"),
                       encoding: .utf8))
        let body = try XCTUnwrap(
            RedesignHabitsMappingTests.memberBody(named: "feed", in: source),
            "`var feed` not found in CommunityScreen.swift — the pin has nothing to scan")
        XCTAssertTrue(body.contains("feedCell(item)"),
                      "the scan no longer covers the feed cell's call site")
        XCTAssertTrue(body.contains(".accessibilityAddTraits(.isButton)"),
                      "the feed cell lost its button trait")
        XCTAssertTrue(body.contains(".accessibilityAction {"),
                      "the feed cell carries `.accessibilityAddTraits(.isButton)` with no "
                      + "`.accessibilityAction` beside it — the trait would announce an activation "
                      + "that does nothing")
        // Same element, not merely the same function: the two modifiers are consecutive on
        // the cell, with nothing between them that could close the element.
        let traitIndex = try XCTUnwrap(body.range(of: ".accessibilityAddTraits(.isButton)")).upperBound
        let between = body[traitIndex...].prefix(while: { $0 != "{" })
        XCTAssertTrue(between.trimmingCharacters(in: .whitespacesAndNewlines) == ".accessibilityAction",
                      "the `.accessibilityAction` no longer follows the trait on the same element "
                      + "(found: \(between))")
    }

    // MARK: - 8 · `homeReclaimed`'s sub line in the accessibility tree
    //
    // Copy test, fix round 1 (FD-85, ruling R-C16, 2026-09-16).
    //
    // D-1 found that `HomeReclaimedScreen.subLine` carried the prototype's fixture literal
    // ("Finished at 21:22.") as its parameter DEFAULT, so every member who finished a session
    // was told a time that was not theirs. Task 3 fixed it and then CORRECTED ITSELF: comparing
    // the captures showed the line was OCCLUDED by the record sheet, so no sighted member ever
    // read it (`homeReclaimed` BASE and HEAD are byte-identical at zero differing pixels).
    //
    // The reviewer then asked the question the capture cannot answer. The sheet occludes by
    // Z-ORDER alone — no `accessibilityHidden(true)`, no `accessibilityViewIsModal(true)`, no
    // clip — and z-order is not a reason for an element to be absent from the accessibility
    // tree. So the burden was on showing the fabricated time was SILENT, and nobody had looked.
    //
    // These two tests look, at the live `UIAccessibility` surface rather than at the source,
    // using the file's own hosting harness. Both print the whole tree so a reader gets the
    // evidence rather than a verdict. Kept as tripwires, not run once and deleted: the first is
    // what notices if a fabricated default ever comes back, and it would have noticed sooner
    // than the capture did — the capture could not see it at all.
    //
    // NOTE ON METHOD: the simulator's own accessibility inspector was not reachable from this
    // session (the harness's `inspect` action answered "not available right now"), so the tree
    // is read through `UIAccessibility` directly — the same API the inspector reads, with the
    // automation switch attached in `setUp` so SwiftUI actually builds the tree.

    /// The `homeReclaimed` fixture node, built exactly as `DebugScreenRouter` builds it
    /// (`DebugScreenRouter.swift`, `case .homeReclaimed`) — which passes **no `subLine`
    /// argument at all**, so the PARAMETER DEFAULT is what renders and `HomeCommitFlowLayout`
    /// draws `Text("")`.
    ///
    /// The argument is deliberately absent rather than passed as `""`. It was passed as `""` in
    /// the first draft of this file and the mutant `f1-reclaimed-a11y-default` SURVIVED: putting
    /// the fixture literal back as the default changed nothing, because an explicit `""` at the
    /// call site never reads the default. A pin on a default has to stop naming it.
    private func hostReclaimedNodeWithNoStamp() {
        host(HomeReclaimedScreen(
            dateLabel: ScreenFixtures.dateLabel,
            heroLine: ScreenFixtures.homeReclaimedHeroLine,
            reclaimedValueLabel: ScreenFixtures.homeReclaimedMonthLabel,
            comparisonLabel: ScreenFixtures.recordComparisonLabel
        ))
    }

    /// The same node with a stamp handed in, the way `RedesignHomeFlow` hands one in on the live
    /// route (`RedesignHomeFlow.swift`, `subLine: variants.reclaimedSubLine ?? ""`).
    private func hostReclaimedNode(subLine: String) {
        host(HomeReclaimedScreen(
            dateLabel: ScreenFixtures.dateLabel,
            heroLine: ScreenFixtures.homeReclaimedHeroLine,
            subLine: subLine,
            reclaimedValueLabel: ScreenFixtures.homeReclaimedMonthLabel,
            comparisonLabel: ScreenFixtures.recordComparisonLabel
        ))
    }

    /// Every announced element, one per line, with what VoiceOver would read.
    private func announceTree(_ title: String) -> [String] {
        let rows = elements().map { node -> String in
            let label = node.accessibilityLabel ?? "<nil>"
            let value = node.accessibilityValue.map { " value=\"\($0)\"" } ?? ""
            let traits = node.accessibilityTraits == .none ? "" : " traits=\(node.accessibilityTraits.rawValue)"
            let frame = node.accessibilityFrame
            return String(format: "   [%@] label=\"%@\"%@%@ frame=(%.0f,%.0f,%.0f,%.0f)",
                          String(describing: type(of: node)), label, value, traits,
                          frame.origin.x, frame.origin.y, frame.size.width, frame.size.height)
        }
        print("R-C16 TREE — \(title) — \(rows.count) announced element(s)")
        rows.forEach { print($0) }
        return rows
    }

    /// (a) No stamp: does the now-empty sub line leave a stray announced element?
    ///
    /// *** NAMED MUTANT: `f1-reclaimed-a11y-default` (the fixture literal back as
    /// `HomeReclaimedScreen.subLine`'s default). It dies on the first assertion here — the
    /// fabricated time announces, which is precisely what no capture could show. ***
    func testTheReclaimedScreenAnnouncesNothingWhereTheFabricatedTimeUsedToBe() {
        hostReclaimedNodeWithNoStamp()
        let rows = announceTree("homeReclaimed, no stamp (the fixture node)")
        let spoken = elements().compactMap(\.accessibilityLabel)

        XCTAssertFalse(spoken.contains(where: { $0.contains("Finished at") }),
                       "the reclaimed screen announces a finish time with no stamp behind it "
                       + "(R-C16 / D-1) — occlusion by z-order hides a line from the eye, never "
                       + "from VoiceOver. Tree:\n\(rows.joined(separator: "\n"))")
        // CORRECTED 2026-09-16 (R-C21, Task 5). This read `spoken.contains(where:
        // { $0.trimmingCharacters(...).isEmpty })`, and `spoken` is built by
        // `compactMap(\.accessibilityLabel)` — which DROPS every nil label. An element
        // announced with no name at all is exactly the case the message names, and it was
        // the one case the assertion could never see. It now walks `elements()` itself and
        // treats nil and blank alike: `isEmpty != false` is true for nil and for "".
        XCTAssertFalse(elements().contains(where: {
            $0.accessibilityLabel?.trimmingCharacters(in: .whitespaces).isEmpty != false
        }),
                       "an element with no name is announced — the empty sub line left a stray "
                       + "stop in the rotor. Tree:\n\(rows.joined(separator: "\n"))")
        // The screen is not silent, it is silent ABOUT THE TIME: the hero line still announces.
        XCTAssertTrue(spoken.contains(ScreenFixtures.homeReclaimedHeroLine),
                      "the hero line stopped announcing — this pin would then be passing because "
                      + "the tree is empty, not because the fabricated time is gone. "
                      + "Tree:\n\(rows.joined(separator: "\n"))")
    }

    /// (b) A real stamp: does the member's own time announce, and announce once?
    ///
    /// The string is not a literal — it is `RedesignHomeMapping.reclaimedSubLine(endedAt:)`'s
    /// own output for a fixed UTC instant, the same function `HomeView` feeds the live screen
    /// from the recorded session's `endedAt`. So this exercises the real composition, not a
    /// stand-in for it.
    ///
    /// *** NAMED MUTANT: `f1-reclaimed-a11y-hidden` (`.accessibilityHidden(true)` on the layout's
    /// sub line). It dies on the first assertion here: the line draws and says nothing. ***
    func testTheReclaimedScreenAnnouncesTheRecordsRealTimeWhenThereIsAStamp() {
        let utc = TimeZone(identifier: "UTC")!
        var calendar = Calendar(identifier: .gregorian); calendar.timeZone = utc
        var components = DateComponents()
        components.year = 2026; components.month = 9; components.day = 16
        components.hour = 21; components.minute = 22
        let endedAt = calendar.date(from: components)!
        let stamp = RedesignHomeMapping.reclaimedSubLine(endedAt: endedAt,
                                                         locale: Locale(identifier: "en_GB"),
                                                         calendar: calendar)
        XCTAssertEqual(stamp, "Finished at 21:22.", "the mapping moved; (b) is testing a stale string")

        hostReclaimedNode(subLine: stamp ?? "")
        let rows = announceTree("homeReclaimed, stamped 2026-09-16 21:22 UTC (en_GB)")
        let spoken = elements().compactMap(\.accessibilityLabel)

        XCTAssertEqual(spoken.filter { $0 == "Finished at 21:22." }.count, 1,
                       "the record's real finish time does not announce exactly once "
                       + "(R-C16). Tree:\n\(rows.joined(separator: "\n"))")
    }
}
