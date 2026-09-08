import XCTest

/// The redesign container must switch over EVERY `OnboardingScreen` case (exhaustive switch, no
/// `default:`), and every case not yet wired must render the SAME shipped view the shipped
/// container renders (fallback parity), so nothing disappears behind the flag.
final class RedesignOnboardingContainerPinTests: XCTestCase {
    private var repoRoot: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }
    private func source(_ rel: String) throws -> String { try String(contentsOf: repoRoot.appendingPathComponent(rel), encoding: .utf8) }

    func test_switchIsExhaustiveWithNoDefault() throws {
        let s = try source("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift")
        XCTAssertTrue(s.contains("switch state.currentScreen {"))
        XCTAssertFalse(s.contains("default:"), "exhaustive switch required — a new OnboardingScreen case must be routed deliberately")
        let enumSrc = try source("Tithe/OnboardingState.swift")
        // Only OnboardingScreen's cases (the enum starts at `enum OnboardingScreen` and ends at its first `}` line)
        let start = enumSrc.range(of: "enum OnboardingScreen")!.lowerBound
        let body = enumSrc[start...]
        let bodyEnd = body.range(of: "\n}")!.lowerBound
        let enumBody = String(body[..<bodyEnd])
        let screenCases = enumBody.components(separatedBy: "\n").compactMap { line -> String? in
            let t = line.trimmingCharacters(in: .whitespaces)
            guard t.hasPrefix("case ") else { return nil }
            let name = String(t.dropFirst(5).prefix { $0.isLetter || $0.isNumber })
            guard !name.isEmpty else { return nil }
            return name
        }
        XCTAssertGreaterThan(screenCases.count, 20, "sweep guard")
        for c in screenCases { XCTAssertTrue(s.contains("case .\(c):"), "container is missing `case .\(c):`") }
    }

    func test_unwiredCasesFallBackToTheShippedViews() throws {
        let s = try source("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift")
        // Plan 1 wires 16 nodes; these stay on the shipped views until their plans land:
        for shipped in ["Screen9_Amount()", "Screen13_Paywall()", "StartingScheduleFlowView(", "Screen14_Celebration()", "Screen9C_CharityPicker()", "Screen8_AppSelection()"] {
            XCTAssertTrue(s.contains(shipped), "fallback missing: \(shipped)")
        }
    }
}
