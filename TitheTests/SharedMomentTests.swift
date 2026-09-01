import XCTest
@testable import Tithe

// MARK: - SharedMomentTests
//
// Community peer feed (J.2 override / spec §6, K.8/K.9). This is the client
// half of the task's ONLY real security-review surface — the server half
// (backend/firestore.rules' `keys().hasOnly([...])` guard) is exercised
// against a real Firestore emulator in
// backend/firestore-rules-tests/sharedMoments.rules.test.js. Together the two
// suites pin the SAME four-field public enumeration from both ends: a
// regression on either side is a live security regression, not a passing
// test.
final class SharedMomentTests: XCTestCase {

    // MARK: - Fixtures

    private func moment(
        id: String = "m1",
        authorUID: String = "author-uid",
        firstName: String = "Alex",
        durationMinutes: Int = 25,
        pathLabel: String = "Future",
        sharedAt: Date = Date(timeIntervalSince1970: 1_756_598_400),
        sourceSessionID: String = "session-123",
        reportCount: Int = 0,
        isHidden: Bool = false
    ) -> SharedMoment {
        SharedMoment(
            id: id, authorUID: authorUID, firstName: firstName,
            durationMinutes: durationMinutes, pathLabel: pathLabel,
            sharedAt: sharedAt, sourceSessionID: sourceSessionID,
            reportCount: reportCount, isHidden: isHidden
        )
    }

    // MARK: - Encode/decode round-trip

    func testEncodeDecodeRoundTrip() throws {
        let original = moment()
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .millisecondsSince1970
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(SharedMoment.self, from: data)

        XCTAssertEqual(decoded, original)
    }

    func testEncodedPayloadCarriesExactlyTheCodingKeys() throws {
        let encoder = JSONEncoder()
        let data = try encoder.encode(moment())
        let object = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])

        let expectedKeys: Set<String> = [
            "id", "authorUID", "firstName", "durationMinutes", "pathLabel",
            "sharedAt", "sourceSessionID", "reportCount", "isHidden",
        ]
        XCTAssertEqual(Set(object.keys), expectedKeys)
    }

    // MARK: - Public-metadata enumeration guard (K.8, binding)
    //
    // Mirror reflects the ACTUAL stored properties at runtime — not the
    // CodingKeys list, which someone could edit without touching the struct,
    // and not a hand-maintained count, which drifts. A fifth stored property
    // (e.g. `var amountText: String`) added to SharedMoment without updating
    // `writableFieldEnumeration` makes this test fail, which is the point:
    // the enumeration is a security boundary, not documentation.

    func testStructCarriesExactlyTheDocumentedFields() {
        let mirror = Mirror(reflecting: moment())
        let fieldNames = Set(mirror.children.compactMap(\.label))

        let expectedFields: Set<String> = [
            "id", "authorUID", "firstName", "durationMinutes", "pathLabel",
            "sharedAt", "sourceSessionID", "reportCount", "isHidden",
        ]
        XCTAssertEqual(mirror.children.count, expectedFields.count,
                        "SharedMoment gained or lost a stored property — update writableFieldEnumeration AND backend/firestore.rules' keys().hasOnly([...]) together, never one alone")
        XCTAssertEqual(fieldNames, expectedFields)
    }

    /// `id` is the Firestore DOCUMENT id, never a field written inside the
    /// document body — so the writable-field enumeration is the full field
    /// set minus `id`. This is the client-side mirror of the rules'
    /// `keys().hasOnly([...])` list; SharedMomentTests and
    /// sharedMoments.rules.test.js's `validMomentData()` fixture must name
    /// the identical eight keys.
    func testWritableFieldEnumerationExcludesOnlyTheDocumentID() {
        let mirror = Mirror(reflecting: moment())
        let allFields = Set(mirror.children.compactMap(\.label))
        let expectedWritable = allFields.subtracting(["id"])

        XCTAssertEqual(SharedMoment.writableFieldEnumeration, expectedWritable)
        XCTAssertEqual(SharedMoment.writableFieldEnumeration.count, 8)
        XCTAssertFalse(SharedMoment.writableFieldEnumeration.contains("id"))
    }

    /// A raw dictionary shaped like a server document that carries a FIFTH,
    /// undocumented field (simulating a compromised or buggy write that
    /// slipped past the rules) still decodes via `Decodable`'s default
    /// unknown-key tolerance — Swift's JSONDecoder does not fail on extra
    /// keys by construction. That is exactly why the enumeration cannot rely
    /// on decode failure as its guard: `writableFieldEnumeration` (checked
    /// above) and the rules' `keys().hasOnly([...])` (checked in the
    /// emulator suite) are the two places that actually reject a fifth
    /// field — this test documents and pins that decode alone would NOT
    /// catch it, so nobody mistakes a future decode-based refactor for a
    /// security boundary.
    func testDecodeToleratesButDoesNotWidenAnUndocumentedFifthField() throws {
        let json = """
        {
          "id": "m1", "authorUID": "author-uid", "firstName": "Alex",
          "durationMinutes": 25, "pathLabel": "Future",
          "sharedAt": 1756598400000, "sourceSessionID": "session-123",
          "reportCount": 0, "isHidden": false,
          "amountText": "$25 to savings"
        }
        """
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
        let decoded = try decoder.decode(SharedMoment.self, from: Data(json.utf8))

        // The decoded model itself has no slot for amountText — Mirror over
        // the RESULT still reports exactly the documented fields, proving
        // the extra input key was dropped, not smuggled through.
        let fieldNames = Set(Mirror(reflecting: decoded).children.compactMap(\.label))
        XCTAssertFalse(fieldNames.contains("amountText"))
        XCTAssertEqual(fieldNames.count, 9)
    }

    // MARK: - allowedPathLabels mirrors the rules' allowlist

    func testAllowedPathLabelsMatchesTheThreeRedirectPaths() {
        XCTAssertEqual(SharedMoment.allowedPathLabels, ["Future", "Fitness", "Philanthropy"])
    }

    // MARK: - Isolation source-scan pin (K.8: the share write path touches
    // ONLY the enumerated fields — no amount/charity/habit symbol anywhere
    // in the encoder, not even a forgotten debug field)
    //
    // Reads the actual CommunityFeedService.swift source from the checkout
    // (same `#filePath`-relative technique as MiddleDotBanTests) and isolates
    // the `share(session:pathLabel:firstName:)` function body, then asserts
    // on the dictionary literal it writes to Firestore. This is a MECHANICAL
    // pin, not a design note: a mutant that adds `"amountText": ...` (or any
    // symbol containing "amount", "charity", "habit", "goal", or "cause") to
    // that dictionary literal makes this test fail.

    private enum SourceScanError: Error, CustomStringConvertible {
        case rootNotFound(String)
        case functionNotFound
        var description: String {
            switch self {
            case .rootNotFound(let from):
                return "could not locate Tithe.xcodeproj walking up from \(from)"
            case .functionNotFound:
                return "could not isolate CommunityFeedService.share(...) — the function signature this scan looks for may have changed; update the scan, do not delete it"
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
        throw SourceScanError.rootNotFound(filePath)
    }

    /// Isolates the source text of `share(session:pathLabel:firstName:)` —
    /// from its `func share(` signature to the first line at the SAME
    /// indentation depth that closes it (`    }`), so the scan below never
    /// drifts onto an unrelated method just because the file grew.
    private static func shareFunctionBody() throws -> String {
        let root = try repositoryRoot()
        let url = root.appendingPathComponent("Tithe/Services/CommunityFeedService.swift")
        let source = try String(contentsOf: url, encoding: .utf8)
        let lines = source.components(separatedBy: "\n")

        guard let startIndex = lines.firstIndex(where: { $0.contains("func share(session:") }) else {
            throw SourceScanError.functionNotFound
        }
        guard let endOffset = lines[startIndex...].dropFirst().firstIndex(where: { $0 == "    }" }) else {
            throw SourceScanError.functionNotFound
        }
        return lines[startIndex...endOffset].joined(separator: "\n")
    }

    func testShareWritePathReferencesOnlyTheEnumeratedFields() throws {
        let body = try Self.shareFunctionBody()

        // Matches both a dictionary-literal key (`"key": value`) and a
        // bracket-subscript assignment (`payload["key"] = value`) — the
        // Task 2 review flagged the literal-only pattern as evadable by a
        // deliberately obfuscated regression that builds the write
        // dictionary via subscript assignment instead of a literal. Both
        // forms land in capture group 1 so the rest of the assertion is
        // unchanged (2026-08-31 hardening follow-up).
        let quotedKeyPattern = try NSRegularExpression(
            pattern: "\"([a-zA-Z]+)\"\\s*:|\\[\\s*\"([a-zA-Z]+)\"\\s*\\]\\s*="
        )
        let matches = quotedKeyPattern.matches(in: body, range: NSRange(body.startIndex..., in: body))
        let writtenKeys = Set(matches.compactMap { match -> String? in
            for groupIndex in 1...2 {
                if let range = Range(match.range(at: groupIndex), in: body) {
                    return String(body[range])
                }
            }
            return nil
        })

        XCTAssertEqual(writtenKeys, SharedMoment.writableFieldEnumeration,
                        "share(...) must write EXACTLY the enumerated fields — nothing added, nothing dropped")
    }

    func testShareWritePathNeverMentionsForbiddenSymbols() throws {
        let body = try Self.shareFunctionBody()
        let lowered = body.lowercased()

        let forbidden = ["amount", "charity", "habit", "goal", "cause", "custom"]
        for word in forbidden {
            XCTAssertFalse(lowered.contains(word),
                            "share(...) mentions '\(word)' — spec §6 forbids amount/charity/habit/custom-text from ever reaching the share encoder")
        }
    }
}
