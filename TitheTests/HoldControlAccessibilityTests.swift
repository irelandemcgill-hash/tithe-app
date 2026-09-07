import XCTest
@testable import Tithe
import SwiftUI
import UIKit

// MARK: - HoldControlAccessibilityTests
//
// The H-1 pin (whole-branch review, 2026-09-07).
//
// `TitheHoldButton`, `TitheSlideToCommit` and `TitheKnobConfirm` each carried
// exactly one interaction — a `DragGesture` — plus an `.isButton` trait.
// VoiceOver does not synthesise a drag for an activation, so a VoiceOver
// member could not end a session early ("Hold to step away"), could not commit
// ("Slide to commit"), could not confirm a shield ("Slide to confirm") and
// could not delete their account ("Hold to delete"). The trait promised an
// activation none of the three implemented.
//
// These tests host the REAL controls in a `UIHostingController` inside a
// window — the same shape `TabShellAccessibilityTests` uses for the tab bar —
// and drive the LIVE `UIAccessibility` surface: they call
// `accessibilityActivate()` and invoke the named custom action, and assert the
// completion closure fired. Nothing here asserts against the Swift source; a
// modifier that does not actually reach UIKit fails.
//
// Named mutants (each verified to fail, then restored byte-identical — see
// `.planning/redesign/fix-round-report.md` §H-1):
// - remove `.accessibilityAction { confirmFromAssistiveAction() }` from
//   `TitheHoldButton` → `testHoldButtonIsOperableByAssistiveActivation` dies.
// - remove `.accessibilityAction { commitFromAssistiveAction() }` from
//   `TitheSlideToCommit` → `testSlideToCommitIsOperableByAssistiveActivation` dies.
// - `HoldState.confirmWithoutHold()` → `return false` →
//   `testHoldStateAssistiveConfirmFiresExactlyOnceAndLeavesTheMachineIdle` dies.
// - remove `.accessibilityAction(named:)` from either control → the two
//   "CarriesANamed…Action" tests die.
// - an em dash in `TitheConfirmAccessibility.holdHint` →
//   `testAssistiveVocabularyCarriesNoBannedWordOrBannedPunctuation` dies.
//
// ONE MUTANT SURVIVED AND IS RECORDED RATHER THAN COUNTED: removing
// `.accessibilityAddTraits(.isButton)` from `TitheHoldButton` leaves
// `testHoldButtonAnnouncesButtonTraitAndHint` GREEN. Measured, not assumed —
// batch C ran it and the test passed. The reason is that SwiftUI's
// `.accessibilityAction` confers the button trait itself, so after the H-1 fix
// the explicit modifier is belt-and-braces and its removal is a no-op. The
// assertion still holds a real invariant (the element announces as a button,
// which is what a member hears) — it is simply held by the ACTION, whose own
// mutant is the first one in this list. The explicit modifier is kept so the
// intent does not depend on an implicit SwiftUI behaviour. Same class as Phase
// 10's `borderWidth > 0` guard.
final class HoldControlAccessibilityTests: XCTestCase {

    // MARK: - Harness

    private var window: UIWindow?

    /// SwiftUI builds NO accessibility tree at all until an assistive
    /// technology is attached: a freshly hosted `TitheHoldButton` reports
    /// `accessibilityElements == []` on its `_UIHostingView`, measured
    /// directly before this switch was added. `_AXSSetAutomationEnabled` is
    /// the switch the OS's own automation uses; it is resolved by `dlsym` (no
    /// link-time dependency), lives in the TEST target only, and never reaches
    /// the app. `setUp` asserts it resolved, so a future OS that drops the
    /// symbol turns these pins RED rather than vacuously green.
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

    /// Hosts `root` in a key window and lays it out, so SwiftUI has actually
    /// produced its UIKit accessibility representation before we walk it.
    private func host<V: View>(_ root: V) {
        let controller = UIHostingController(rootView: root.frame(width: 402, height: 874))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
        window.rootViewController = controller
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        self.window = window
    }

    /// Every accessibility element reachable from the hosted window, following
    /// both `accessibilityElements` arrays and the view tree, because SwiftUI
    /// uses each in different places.
    private func accessibilityElements() -> [NSObject] {
        guard let window else { return [] }
        var found: [NSObject] = []
        var seen = Set<ObjectIdentifier>()

        func walk(_ node: NSObject) {
            guard seen.insert(ObjectIdentifier(node)).inserted else { return }
            if node.isAccessibilityElement { found.append(node) }
            if let children = node.accessibilityElements as? [NSObject] {
                for child in children { walk(child) }
            }
            // SwiftUI's hosting views answer the UIAccessibilityContainer
            // METHODS while leaving the `accessibilityElements` array nil, so
            // the array alone finds nothing. Ask by index too.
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

    /// The single element whose accessibility label is `label`. Fails the test
    /// (rather than returning nil silently) if the control did not surface —
    /// a control that produced no element at all is exactly the H-1 defect.
    private func element(labelled label: String,
                         file: StaticString = #filePath,
                         line: UInt = #line) throws -> NSObject {
        let all = accessibilityElements()
        let matches = all.filter { $0.accessibilityLabel == label }
        XCTAssertEqual(matches.count, 1,
                       "expected exactly one accessibility element labelled \"\(label)\", found \(matches.count) "
                       + "(elements present: \(all.map { $0.accessibilityLabel ?? "<nil>" }))",
                       file: file, line: line)
        return try XCTUnwrap(matches.first, file: file, line: line)
    }

    private func customAction(named name: String, on element: NSObject) -> UIAccessibilityCustomAction? {
        (element.accessibilityCustomActions ?? []).first { $0.name == name }
    }

    // MARK: - 1 · TitheHoldButton

    /// The H-1 pin proper: a VoiceOver activation reaches `onComplete`.
    func testHoldButtonIsOperableByAssistiveActivation() throws {
        let box = FiredBox()
        host(TitheHoldButton("Hold to step away") { box.fired += 1 })

        let control = try element(labelled: "Hold to step away")
        XCTAssertTrue(control.accessibilityActivate(),
                      "TitheHoldButton refused an assistive activation — a VoiceOver member cannot step away")
        RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        XCTAssertEqual(box.fired, 1,
                       "TitheHoldButton's assistive activation did not fire onComplete (H-1: the control is inert under VoiceOver)")
    }

    /// The named rotor action is a second, independent route to the same
    /// confirmation — it must exist and it must work.
    func testHoldButtonCarriesANamedConfirmActionThatFires() throws {
        let box = FiredBox()
        host(TitheHoldButton("Hold to delete") { box.fired += 1 })

        let control = try element(labelled: "Hold to delete")
        let action = try XCTUnwrap(customAction(named: TitheConfirmAccessibility.confirmActionName, on: control),
                                   "TitheHoldButton exposes no \"\(TitheConfirmAccessibility.confirmActionName)\" custom action")
        XCTAssertTrue(action.actionHandler?(action) ?? false)
        RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        XCTAssertEqual(box.fired, 1)
    }

    /// The trait is now truthful — the control both claims and implements an
    /// activation — and it carries the hint that tells a member how.
    func testHoldButtonAnnouncesButtonTraitAndHint() throws {
        host(TitheHoldButton("Hold to step away") {})
        let control = try element(labelled: "Hold to step away")

        XCTAssertTrue(control.accessibilityTraits.contains(.button),
                      "the hold control lost its .button trait")
        XCTAssertEqual(control.accessibilityHint, TitheConfirmAccessibility.holdHint)
    }

    // MARK: - 2 · TitheSlideToCommit

    func testSlideToCommitIsOperableByAssistiveActivation() throws {
        let box = FiredBox()
        host(TitheSlideToCommit(onCompleted: { box.fired += 1 }).frame(width: 334))

        let control = try element(labelled: TitheSlideToCommit.Copy.idle)
        XCTAssertTrue(control.accessibilityActivate(),
                      "TitheSlideToCommit refused an assistive activation — commitReview is unreachable under VoiceOver")
        RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        XCTAssertEqual(box.fired, 1)
    }

    func testSlideToCommitCarriesANamedCommitActionAndItsOwnHint() throws {
        let box = FiredBox()
        host(TitheSlideToCommit(onCompleted: { box.fired += 1 }).frame(width: 334))

        let control = try element(labelled: TitheSlideToCommit.Copy.idle)
        XCTAssertEqual(control.accessibilityHint, TitheConfirmAccessibility.slideHint)
        let action = try XCTUnwrap(customAction(named: TitheConfirmAccessibility.commitActionName, on: control))
        XCTAssertTrue(action.actionHandler?(action) ?? false)
        RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        XCTAssertEqual(box.fired, 1)
    }

    // MARK: - 3 · TitheKnobConfirm

    func testKnobConfirmIsOperableByAssistiveActivation() throws {
        let box = FiredBox()
        host(TitheKnobConfirm(label: "Slide to confirm", onCompleted: { box.fired += 1 }))

        let control = try element(labelled: "Slide to confirm")
        XCTAssertTrue(control.accessibilityActivate(),
                      "TitheKnobConfirm refused an assistive activation — shieldConfirm is unreachable under VoiceOver")
        RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        XCTAssertEqual(box.fired, 1)
    }

    // MARK: - 4 · The value the controls expose (progress)

    /// A pure pin on the value function, so the "0 percent on every focus"
    /// noise cannot creep back in and the ramp stays honest at the ends.
    func testProgressValueIsAbsentAtRestAndReportsPercentOnceEngaged() {
        XCTAssertNil(TitheConfirmAccessibility.progressValue(for: 0))
        XCTAssertNil(TitheConfirmAccessibility.progressValue(for: -1))
        XCTAssertEqual(TitheConfirmAccessibility.progressValue(for: 0.5), "50 percent")
        XCTAssertEqual(TitheConfirmAccessibility.progressValue(for: 0.72), "72 percent")
        XCTAssertEqual(TitheConfirmAccessibility.progressValue(for: 1), "100 percent")
        XCTAssertEqual(TitheConfirmAccessibility.progressValue(for: 4), "100 percent",
                       "an over-travelled drag must clamp, not announce 400 percent")
    }

    /// The assistive vocabulary obeys the voice law it was written against.
    func testAssistiveVocabularyCarriesNoBannedWordOrBannedPunctuation() {
        let strings = [
            TitheConfirmAccessibility.holdHint,
            TitheConfirmAccessibility.slideHint,
            TitheConfirmAccessibility.confirmActionName,
            TitheConfirmAccessibility.commitActionName,
        ]
        let banned = ["failure", "punish", "fine", "streak", "discipline", "guilt", "owed", "window"]
        for string in strings {
            XCTAssertFalse(string.isEmpty)
            XCTAssertFalse(string.contains("—"), "em dash in assistive copy: \(string)")
            XCTAssertFalse(string.contains("!"), "exclamation point in assistive copy: \(string)")
            for word in banned {
                XCTAssertFalse(string.lowercased().contains(word),
                               "banned word \"\(word)\" in assistive copy: \(string)")
            }
        }
    }

    // MARK: - 5 · The state machine behind the assistive path

    /// The assistive confirm reuses `HoldState`'s one-shot contract rather
    /// than minting a second completion path.
    func testHoldStateAssistiveConfirmFiresExactlyOnceAndLeavesTheMachineIdle() {
        var state = TitheHoldButton.HoldState()
        XCTAssertTrue(state.confirmWithoutHold(),
                      "an assistive confirm on an idle control must fire")
        XCTAssertFalse(state.isHolding,
                       "an assistive confirm must not strand the machine holding — the touch path would then be dead")
        XCTAssertTrue(state.confirmWithoutHold(),
                      "a SECOND assistive activation is a second deliberate act and must fire again")

        // And it does not disturb the timed hold's own single-fire contract.
        state.begin()
        XCTAssertTrue(state.complete())
        XCTAssertFalse(state.complete())
    }

    // MARK: - Helper

    /// Reference box so the escaping completion closure can record fires
    /// without capturing a `var` across the hosting boundary.
    private final class FiredBox {
        var fired = 0
    }
}
