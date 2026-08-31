import XCTest
import SwiftUI
@testable import Tithe

// MARK: - StatementScreenTests
//
// Onboarding Redesign, Task 3 (plan §4 item 1 / spec §4 item 1): the shared
// `StatementScreen` scaffold that Tasks 4-5 and every later statement screen
// (problem/tagline/howItWorks/pathConcrete/theDeal/auditNoted/celebration)
// composes through, instead of seven bespoke layouts. `StatementScreen`
// itself is REVIEW-ONLY past its stored properties and its pure `Step`
// model — SwiftUI geometry (`GeometryReader`, `ScrollView`) is not
// meaningfully assertable in XCTest (`EditorialImageView`'s own header makes
// the same call) — so the AX5 branch and the injected-metrics wiring are
// source-scanned, same posture as `CoreLoopCopyTests`' `ExitGateBody`/
// `SessionCompleteBody` pins. What IS driven directly: the `StatementMetrics`
// defaults (pure struct) and the `StatementScreen` init itself (a value type
// with closures for storage — constructible without a renderer, so its
// stored `slot`/`metrics` properties are real assertions, not source scans).

final class StatementScreenTests: XCTestCase {

    // MARK: - StatementMetrics defaults (anchor-fraction pins)
    //
    // Spec §8 refusal: "safe-area FRACTIONS, never pixel constants." The
    // shared default is `Thirds.lower` — the SAME top-edge anchor
    // `SessionCompleteView` already uses for this exact scrim family
    // (`.bottomUpFade`, shared by all eight new statement slots per
    // `ImagerySlotContract.Scrim.bottomUpFade`'s doc comment) — restated
    // here as the scaffold's own default rather than re-derived, so the two
    // can't silently drift apart.

    func testStatementMetricsDefaultAnchorFractionEqualsThirdsLower() {
        XCTAssertEqual(StatementMetrics.default.anchorFraction, Thirds.lower)
    }

    /// The mutant this guards: a future edit hardcoding the reference
    /// frame's raw pixel value (583) instead of the fraction (583/874) —
    /// exactly the §8 refusal. A fraction is always in 0...1; a stray pixel
    /// constant is not.
    func testStatementMetricsDefaultAnchorFractionIsAFractionNotAPixelConstant() {
        XCTAssertGreaterThan(StatementMetrics.default.anchorFraction, 0)
        XCTAssertLessThan(StatementMetrics.default.anchorFraction, 1)
    }

    /// The shared content/CTA gap — `SessionCompleteBody`'s own AX-branch
    /// gap (32pt), restated as the scaffold's default rather than a private
    /// literal so every statement screen inherits the same value unless it
    /// explicitly overrides it.
    func testStatementMetricsDefaultContentGapMatchesTheSharedStatementValue() {
        XCTAssertEqual(StatementMetrics.default.contentGap, 32)
    }

    // MARK: - StatementScreen construction (injectable metrics)
    //
    // `StatementScreen` is a plain SwiftUI `View` value type — closures and
    // stored properties, no renderer needed to construct it or read its
    // stored state back out.

    func testStatementScreenExposesTheSlotItWasGiven() {
        let screen = StatementScreen(slot: .theDealBackdrop) {
            EmptyView()
        } cta: {
            EmptyView()
        }
        XCTAssertEqual(screen.slot, .theDealBackdrop)
    }

    func testStatementScreenDefaultsToTheSharedMetricsWhenNoneInjected() {
        let screen = StatementScreen(slot: .problemBackdrop) {
            EmptyView()
        } cta: {
            EmptyView()
        }
        XCTAssertEqual(screen.metrics, StatementMetrics.default)
    }

    /// "Node metrics injectable per screen (contentGap, anchor fraction)" —
    /// the brief's own requirement, driven directly: a screen whose node
    /// diverges from the shared statement grammar can override both knobs
    /// without forking the scaffold.
    func testStatementScreenAcceptsInjectedMetricsOverridingTheDefaults() {
        let custom = StatementMetrics(anchorFraction: 0.30, contentGap: 18)
        let screen = StatementScreen(slot: .celebrationBackdrop, metrics: custom) {
            EmptyView()
        } cta: {
            EmptyView()
        }
        XCTAssertEqual(screen.metrics.anchorFraction, 0.30)
        XCTAssertEqual(screen.metrics.contentGap, 18)
        XCTAssertNotEqual(screen.metrics, StatementMetrics.default)
    }

    // MARK: - AX5 reachability (source-scan, ExitGateBody/SessionCompleteBody convention)
    //
    // Same posture as `CoreLoopCopyTests.testSessionCompleteBodyBranchesOn
    // AccessibilitySizeIntoAScrollView`: a mutant that dropped the
    // `ScrollView` around the accessibility branch (or the branch itself)
    // would clip the CTA off-screen at AX5 while a weaker "mentions
    // isAccessibilitySize somewhere" pin kept passing.

    func testStatementScreenBranchesOnAccessibilitySizeIntoAScrollView() throws {
        let source = try StatementScreenTestSupport.sourceFile("Tithe/Components/StatementScreen.swift")
        XCTAssertTrue(
            source.contains("dynamicTypeSize.isAccessibilitySize"),
            "StatementScreen must branch on dynamicTypeSize.isAccessibilitySize (AX5 reachability fallback)"
        )
        XCTAssertTrue(
            source.contains("private var accessibilityLayout: some View {") &&
            source.range(of: "private var accessibilityLayout: some View \\{[^}]*ScrollView", options: .regularExpression) != nil,
            "StatementScreen's accessibility branch must wrap content in a ScrollView so the CTA stays reachable at AX5"
        )
    }

    /// The injectability promise has to reach the AX5 branch too — a
    /// scaffold that read `metrics.contentGap` only in the standard layout
    /// (and hardcoded 32 in the accessibility one) would silently break an
    /// override for exactly the members who need the fallback most.
    func testStatementScreenUsesTheInjectedContentGapInTheAccessibilityLayout() throws {
        let source = try StatementScreenTestSupport.sourceFile("Tithe/Components/StatementScreen.swift")
        guard let range = source.range(
            of: "(?s)private var accessibilityLayout: some View \\{.*",
            options: [.regularExpression]
        ) else {
            XCTFail("StatementScreen must declare an accessibilityLayout")
            return
        }
        XCTAssertTrue(
            source[range].contains("metrics.contentGap"),
            "the accessibility layout must read metrics.contentGap, not a hardcoded literal"
        )
    }

    // MARK: - Photo ground + grain reuse (source-scan)
    //
    // "full-bleed EditorialImageView ground... grain reuse" (brief). The
    // grain treatment reused is `ExitGateGrain` — the SAME one
    // `SessionCompleteView` already applies over its own `.bottomUpFade`
    // slot (`sessionCompleteGround`), the one live precedent for this exact
    // scrim family. Reusing it here rather than authoring a second grain
    // pass (Manifesto's own 0.15/overlay treatment belongs to a DIFFERENT
    // scrim family, `.manifestoWash`) keeps the family's grain to one
    // definition.

    func testStatementScreenMountsTheGivenSlotThroughEditorialImageView() throws {
        let source = try StatementScreenTestSupport.sourceFile("Tithe/Components/StatementScreen.swift")
        XCTAssertTrue(
            source.contains("EditorialImageView(slot: slot)"),
            "StatementScreen must render its full-bleed ground through EditorialImageView(slot: slot)"
        )
    }

    func testStatementScreenReusesTheExitGateGrainTreatment() throws {
        let source = try StatementScreenTestSupport.sourceFile("Tithe/Components/StatementScreen.swift")
        XCTAssertTrue(
            source.contains("ExitGateGrain()"),
            "StatementScreen must reuse ExitGateGrain rather than authoring a second grain pass"
        )
    }

    // MARK: - StatementHeadline / StatementSub tracking override (fix round 1, MEDIUM-2)
    //
    // Review finding: the live precedent for this exact `TitheType.statement38`
    // role, `SessionCompleteView.swift:83`, applies
    // `.tracking(TitheType.Tracking.sessionCompleteHeadline38)` — `StatementHeadline`
    // shipped with no way to carry a per-node tracking value at all, forcing
    // Tasks 4-5 to bypass it entirely for any node whose comp value isn't 0.
    // Fix: an optional `tracking:` parameter, defaulting to `nil` (today's
    // untracked rendering, unchanged for any call site that doesn't pass one).
    // Real construction/property tests — both types are plain value types, no
    // renderer needed to read the stored `tracking` back out.

    func testStatementHeadlineTrackingDefaultsToNilWhenNotInjected() {
        let headline = StatementHeadline("Your Tithe.")
        XCTAssertNil(headline.tracking, "no call site should regress to a non-nil default tracking")
    }

    func testStatementHeadlineAcceptsAnInjectedTrackingOverride() {
        let headline = StatementHeadline("Your Tithe.", tracking: -0.036 * 38)
        XCTAssertEqual(headline.tracking, -0.036 * 38)
    }

    func testStatementSubTrackingDefaultsToNilWhenNotInjected() {
        let sub = StatementSub("Nothing is lost.")
        XCTAssertNil(sub.tracking, "no call site should regress to a non-nil default tracking")
    }

    func testStatementSubAcceptsAnInjectedTrackingOverride() {
        let sub = StatementSub("Nothing is lost.", tracking: 0.5)
        XCTAssertEqual(sub.tracking, 0.5)
    }

    // MARK: - StatementStep / StatementStepsList (steps-list ordering)
    //
    // Pure-model half: the array order a caller hands in is never resorted
    // by the model itself. Paired with the source-scan below, which closes
    // the gap XCTest can't otherwise reach (whether the VIEW actually
    // iterates in that same given order).

    func testStatementStepPreservesArrayOrderRegardlessOfNumberSequence() {
        let steps = [
            StatementStep(number: 3, text: "third"),
            StatementStep(number: 1, text: "first"),
        ]
        XCTAssertEqual(steps.map(\.number), [3, 1], "the array's own order must survive untouched")
        XCTAssertEqual(steps[0].text, "third")
        XCTAssertEqual(steps[1].text, "first")
    }

    func testStatementStepIdentifiableIdEqualsNumber() {
        let step = StatementStep(number: 2, text: "second")
        XCTAssertEqual(step.id, 2)
    }

    /// The mutant this guards: `StatementStepsList` resorting its input by
    /// `number` before rendering (`ForEach(steps.sorted(...))`) — which
    /// would silently reorder a caller that deliberately hands steps out of
    /// numeric order (the fork's Future→Fitness→Philanthropy precedent,
    /// `ManifestoFlow.beats[4]`, shows this is a real shape callers use).
    func testStatementStepsListRendersInGivenArrayOrderNotResorted() throws {
        let source = try StatementScreenTestSupport.sourceFile("Tithe/Components/StatementScreen.swift")
        XCTAssertTrue(
            source.contains("ForEach(steps) { step in"),
            "StatementStepsList must iterate `steps` directly, in the array's own order"
        )
        XCTAssertFalse(
            source.contains(".sorted("),
            "StatementStepsList must not resort its input — the caller's array order is authoritative"
        )
    }

    // MARK: - StatementChrome / StatementContinueCTA (Task 6, review follow-up)
    //
    // Controller review of Task 5 flagged the back-chevron/CTA/reveal
    // boilerplate duplicated across five `StatementScreen` consumers —
    // extracted into `StatementChrome.swift`. Both types here are plain
    // SwiftUI `View` value types (closures and stored properties, no
    // renderer needed), same posture as `StatementScreen` itself above:
    // real construction/property pins, not source scans, for anything a
    // renderer isn't required to read back out.

    func testStatementChromeOnBackDefaultsToNilWhenNotInjected() {
        let chrome = StatementChrome { EmptyView() }
        XCTAssertNil(chrome.onBack, "the one entry screen with no back control (Screen1_Thesis) must not regress to a non-nil default")
    }

    func testStatementChromeAcceptsAnInjectedOnBackClosure() {
        let chrome = StatementChrome(onBack: {}) { EmptyView() }
        XCTAssertNotNil(chrome.onBack)
    }

    func testStatementContinueCTAIsEnabledDefaultsToTrue() {
        let cta = StatementContinueCTA(title: "Continue", action: {})
        XCTAssertTrue(cta.isEnabled, "every existing call site (Screen1/2/4/5B/6B) relied on an always-enabled CTA — the fork (OB-3) is the first to pass isEnabled: false")
    }

    func testStatementContinueCTAAcceptsInjectedIsEnabledOverride() {
        let cta = StatementContinueCTA(title: "Continue", isEnabled: false, action: {})
        XCTAssertFalse(cta.isEnabled)
    }
}

// MARK: - Shared test-file plumbing
//
// Duplicated (not shared with `CoreLoopCopySupport`/`OnboardingRedesignCopySupport`)
// per this project's own stated convention (no test-utilities target) — see
// either of those enums' doc comments.

enum StatementScreenTestSupport {

    private enum SweepError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from):
                return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SweepError.rootNotFound(filePath)
    }
}
