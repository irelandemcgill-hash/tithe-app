import XCTest

// MARK: - HabitsIsolationTests
//
// Spec §3, binding: the `WorthyHabit`/`HabitRecord` field carrying custom-habit
// text (`name`, when `isCustom == true`) is authored on habCustom (Task 8) and
// must never leave that authoring surface — not to Community, not to telemetry,
// not to any support-export path. Curated-library habits carry no author text
// at all (their display string lives in `HabitCategory`/the curated library, not
// on the member's own row), so the risk is specifically the free-text field a
// member types for a custom habit.
//
// WHAT IT CHECKS. Two surfaces:
//   1. Whole-file: `CommunityService.swift`, `CommunityFeedService.swift`, and
//      `ConsequenceTelemetry.swift` must never reference the `.name` member at
//      all — verified 2026-08-31: zero matches in any of the three today, which
//      is why this pin can land now, before Task 8 writes the field it guards.
//      No "v1 support-export path" exists yet (verified 2026-08-31); add its
//      path to `wholeFileScanTargets` the day one ships.
//   2. Function-scoped: `HabitsService.swift`'s own Firestore sync method
//      (`syncBindingPreferenceIfSignedIn`, Task 2) is the one place in the
//      Habits lane that already talks to Firestore, and the isolation
//      guarantee has to hold at THAT boundary too, not just the UI boundary —
//      a future sync method that starts writing `habit.name` unconditionally
//      must fail here even though it lives inside the Habits-owned file, which
//      is otherwise exempt (its `record(from:)` mapping legitimately reads
//      `habit.name` to populate `HabitRecord.name` for on-device use — that is
//      the authoring surface itself, not a leak).
//
// LIMITATION, STATED HONESTLY. This is a substring/regex scan of raw source,
// not a parser — it does not distinguish code from comments the way
// `MiddleDotBanTests`' lexer does. That is deliberately conservative here: a
// comment that spells out the pattern being guarded against would also trip
// it, which is an acceptable false positive for a pin whose job is "stay at
// zero," not an exhaustive style sweep.
final class HabitsIsolationTests: XCTestCase {

    /// Files scanned in their entirety for any `.name` member access — none of
    /// these currently reference Habits vocabulary at all.
    private static let wholeFileScanTargets = [
        "Tithe/Services/CommunityService.swift",
        "Tithe/Services/CommunityFeedService.swift",
        "Tithe/Services/ConsequenceTelemetry.swift",
    ]

    /// The one Habits-owned file with its own Firestore sync surface, scanned
    /// only within the named function's body (see file header, point 2).
    private static let functionScopedScanTarget = (
        path: "Tithe/Services/HabitsService.swift",
        functionName: "syncBindingPreferenceIfSignedIn"
    )

    func test_customHabitFieldNeverLeavesAuthorSurface() throws {
        let root = try Self.repositoryRoot()

        for relativePath in Self.wholeFileScanTargets {
            let source = try String(contentsOf: root.appendingPathComponent(relativePath), encoding: .utf8)
            XCTAssertFalse(
                Self.readsNameField(in: source),
                "\(relativePath) references `.name` — §3 forbids any custom-habit text from reaching Community/telemetry surfaces"
            )
        }

        let (path, functionName) = Self.functionScopedScanTarget
        let source = try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
        let body = try XCTUnwrap(
            Self.functionBody(named: functionName, in: source),
            "\(functionName) not found in \(path) — the isolation pin has nothing to scan"
        )
        XCTAssertFalse(
            Self.readsNameField(in: body) || body.contains("\"name\""),
            "\(path)'s \(functionName)() references the habit name field or a \"name\" Firestore key — §3 forbids syncing custom-habit text"
        )
    }

    /// The guard's own mutation evidence: synthetic snippets carrying the
    /// pattern this pin exists to catch, and one that must NOT trip it.
    func test_theScanDetectsTheFieldItGuards() {
        XCTAssertTrue(Self.readsNameField(in: "let title = habit.name"))
        XCTAssertTrue(Self.readsNameField(in: "communityPost.habitName = record.name"))
        XCTAssertFalse(Self.readsNameField(in: "let title = habit.displayName"))
        XCTAssertFalse(Self.readsNameField(in: "let uid = user.firebaseUID"))
    }

    func test_functionBodyExtraction_isolatesJustThatFunction() {
        let source = """
        struct S {
            func before() { let x = habit.name }
            func syncBindingPreferenceIfSignedIn(bound: Bool) {
                guard let uid = Auth.auth().currentUser?.uid else { return }
                Task { try? await ref.setData(["habitsBound": bound]) }
            }
            func after() { let y = habit.name }
        }
        """
        let body = Self.functionBody(named: "syncBindingPreferenceIfSignedIn", in: source)
        XCTAssertNotNil(body)
        XCTAssertFalse(body!.contains("habit.name"), "extraction must not bleed into neighboring functions")
        XCTAssertTrue(body!.contains("habitsBound"))
    }

    // MARK: - The scan

    private static func readsNameField(in source: String) -> Bool {
        source.range(of: #"\.name\b"#, options: .regularExpression) != nil
    }

    /// Brace-matched extraction of one function's body, starting at its `{`
    /// (inclusive) through the matching `}` (inclusive). Not string/comment
    /// aware — safe for the one function this pin targets today, which
    /// contains no literal braces inside a string.
    private static func functionBody(named functionName: String, in source: String) -> String? {
        guard let signatureRange = source.range(of: "func \(functionName)") else { return nil }
        guard let openBrace = source[signatureRange.upperBound...].firstIndex(of: "{") else { return nil }

        var depth = 0
        var index = openBrace
        while index < source.endIndex {
            if source[index] == "{" { depth += 1 }
            if source[index] == "}" {
                depth -= 1
                if depth == 0 {
                    return String(source[openBrace...index])
                }
            }
            index = source.index(after: index)
        }
        return nil
    }

    // MARK: - Locating the tree

    private enum SweepError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from):
                return "could not locate Tithe.xcodeproj walking up from \(from) — the isolation sweep cannot verify a tree it cannot find"
            }
        }
    }

    private static func repositoryRoot(from filePath: String = #filePath) throws -> URL {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return directory
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SweepError.rootNotFound(filePath)
    }
}
