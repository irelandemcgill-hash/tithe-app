import XCTest
@testable import Tithe

final class PermissionsScreenPinTests: XCTestCase {
    func test_sequenceSkipsHealthOffTheFitnessPath() {
        XCTAssertEqual(PermissionsScreen.next(after: .screenTime, includesHealth: false), .notifications)
        XCTAssertEqual(PermissionsScreen.next(after: .notifications, includesHealth: false), .done)
        XCTAssertEqual(PermissionsScreen.next(after: .notifications, includesHealth: true), .health)
        XCTAssertEqual(PermissionsScreen.next(after: .health, includesHealth: true), .done)
        XCTAssertNil(PermissionsScreen.next(after: .done, includesHealth: true))
        XCTAssertEqual(PermissionsScreen.previous(before: .done, includesHealth: false), .notifications)
        XCTAssertEqual(PermissionsScreen.previous(before: .done, includesHealth: true), .health)
        XCTAssertNil(PermissionsScreen.previous(before: .screenTime, includesHealth: true))
    }

    func test_screenIsPureAndHasNoLiteralChecklist() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let s = try String(contentsOf: root.appendingPathComponent("Tithe/Screens/Redesign/PermissionsScreen.swift"), encoding: .utf8)
        XCTAssertFalse(s.contains("@State private var step"), "the step is an input now")
        XCTAssertFalse(s.contains("static let connected:"), "checklist rows are inputs, never literals")
        XCTAssertTrue(s.contains("fixedSize(horizontal: false, vertical: true)"), "the headline never truncates")
        XCTAssertTrue(s.contains("exclamationmark.circle"), "denied alert present")
        for banned in ["failure", "punishment", "fine", "streak", "discipline", "guilt", "owed", "window", "—", "!"] {
            let code = s.components(separatedBy: "\n").map { $0.components(separatedBy: "//").first ?? "" }.joined(separator: "\n")
            let literals = code.components(separatedBy: "\"").enumerated().filter { $0.offset % 2 == 1 }.map(\.element)
            XCTAssertFalse(literals.contains { $0.localizedCaseInsensitiveContains(banned) }, "banned token in a string literal: \(banned)")
        }
    }
}
