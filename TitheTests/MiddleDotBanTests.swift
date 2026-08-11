import XCTest

// MARK: - MiddleDotBanTests
//
// UI spec §8.2 / §21, hard rule: *"Do not use the middle-dot separator symbol
// anywhere in Tithe UI."*
//
// WHY THIS IS A SOURCE SWEEP AND NOT A COPY PIN. The rule is product-wide, but
// every guard we had for it was per-string: an assertion inside the reclaimed
// surface's brand-rules loop covering four strings on one screen. The 2026-08-11
// alignment pass swept the rule by grepping for the GLYPH and reported the app
// clean — and `PresetsManagementView` was writing the same character as the
// ESCAPE `\u{00B7}`, so it rendered "45 min · 3 apps" on every saved-preset row,
// live behind Settings → Presets, through a sweep that claimed to be exhaustive.
// A rule that spans every surface needs a guard that spans every surface, and it
// has to read the source the way the compiler does rather than the way a grep
// does.
//
// WHAT IT CHECKS. Every `.swift` file under the app target's source roots is
// lexed into three zones — code, comment, string literal — and both spellings of
// the character are rejected anywhere outside a comment. Comments and docs keep
// theirs deliberately: they record what a string USED to say, and rewriting
// history to satisfy a lint is how a comment stops being true.
//
// LIMITATION, STATED HONESTLY. This reads the working tree, located from
// `#filePath`, so it verifies the checkout rather than the built binary. Both
// Xcode and the ship-check gate run against a checkout, so it fires everywhere
// it is meant to. If the bundle is ever run somewhere the sources are absent it
// FAILS rather than skipping — a guard that quietly finds nothing to check is
// the "green suite that proves nothing" failure this repo already legislates
// against in `scripts/ship-check.sh`.
final class MiddleDotBanTests: XCTestCase {

    /// U+00B7 MIDDLE DOT. Written as the escape on purpose: this file is itself
    /// under no sweep, but naming the character by codepoint keeps the constant
    /// legible next to the escape-form detection below.
    private static let middleDot: Character = "\u{00B7}"
    private static let middleDotScalar = 0xB7

    /// Source roots that compile into shipping targets. `TitheTests` is excluded
    /// deliberately — the pins in this suite quote the banned character in order
    /// to assert its absence.
    private static let sourceRoots = [
        "Tithe",
        "TitheWidgets",
        "TitheWatch",
        "DeviceActivityMonitorExtension",
        "ShieldActionExtension",
        "ShieldConfigExtension",
    ]

    // MARK: - The guard

    func testNoMiddleDotReachesAnyShippingUIString() throws {
        let root = try Self.repositoryRoot()
        let files = try Self.swiftFiles(under: root)

        XCTAssertGreaterThan(files.count, 100,
                             "the sweep found \(files.count) Swift files under \(root.path) — that is not this app, and a guard that scans nothing passes for the wrong reason")

        var violations: [String] = []
        for file in files {
            let source = try String(contentsOf: file, encoding: .utf8)
            let relative = file.path.replacingOccurrences(of: root.path + "/", with: "")
            violations += Self.middleDotViolations(in: source, path: relative)
        }

        XCTAssertEqual(violations, [],
                       "UI spec §8.2 hard rule: no middle-dot anywhere in Tithe UI. Found:\n" + violations.joined(separator: "\n"))
    }

    /// The guard's own mutation evidence, permanently. `middleDotViolations` is
    /// the whole test — if it stopped detecting either spelling, the sweep above
    /// would go green across a codebase full of middle dots, exactly as the grep
    /// did. Both spellings are exercised, in a string and in a comment, so the
    /// comment exemption cannot widen into "reports nothing".
    func testTheSweepDetectsBothSpellingsAndSparesComments() {
        let glyph = Self.middleDotViolations(
            in: "let a = \"x \u{00B7} y\"\n", path: "F.swift"
        )
        XCTAssertEqual(glyph.count, 1, "the literal glyph in a string literal must be caught")

        let escape = Self.middleDotViolations(
            in: #"let a = "x \u{00B7} y""# + "\n", path: "F.swift"
        )
        XCTAssertEqual(escape.count, 1, "the escape spelling is what got past the grep")

        let shortEscape = Self.middleDotViolations(
            in: #"let a = "x \u{b7} y""# + "\n", path: "F.swift"
        )
        XCTAssertEqual(shortEscape.count, 1, "leading zeros are optional and the hex is case-insensitive")

        let lineComment = Self.middleDotViolations(
            in: "// statTile light \u{00B7} dark\n", path: "F.swift"
        )
        XCTAssertEqual(lineComment, [], "comments keep theirs — they record what a string used to say")

        let blockComment = Self.middleDotViolations(
            in: "/* a \u{00B7} b /* nested \u{00B7} */ c \u{00B7} */\n", path: "F.swift"
        )
        XCTAssertEqual(blockComment, [], "Swift block comments nest, and all three dots here are inside one")

        // A `//` inside a string opens no comment, so the dot after it is live.
        let falseComment = Self.middleDotViolations(
            in: "let a = \"http:// x \u{00B7} y\"\n", path: "F.swift"
        )
        XCTAssertEqual(falseComment.count, 1,
                       "a lexer that treats '//' inside a string as a comment would excuse a live string")

        // Interpolation returns to code and back without losing the string.
        let interpolated = Self.middleDotViolations(
            in: "let a = \"\\(n) min \u{00B7} \\(m) apps\"\n", path: "F.swift"
        )
        XCTAssertEqual(interpolated.count, 1,
                       "the survivor's exact shape: a dot between two interpolations")

        XCTAssertEqual(Self.middleDotViolations(in: "let a = \"clean\"\n", path: "F.swift"), [],
                       "and it does not fire on copy that is fine")
    }

    // MARK: - Locating the tree

    private enum SweepError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from):
                return "could not locate Tithe.xcodeproj walking up from \(from) — the middle-dot sweep cannot verify a tree it cannot find, and passing without checking is worse than failing"
            }
        }
    }

    /// Walks up from this file until it finds the directory holding
    /// `Tithe.xcodeproj`. Deliberately not "two levels up from `#filePath`": that
    /// breaks silently the moment this file moves into a subdirectory, and a
    /// silent break here is a guard that stops guarding.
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

    private static func swiftFiles(under root: URL) throws -> [URL] {
        var found: [URL] = []
        for name in sourceRoots {
            let directory = root.appendingPathComponent(name)
            guard let walker = FileManager.default.enumerator(
                at: directory, includingPropertiesForKeys: nil
            ) else { continue }
            for case let url as URL in walker where url.pathExtension == "swift" {
                found.append(url)
            }
        }
        return found.sorted { $0.path < $1.path }
    }

    // MARK: - The lexer
    //
    // Three zones, because the rule has exactly one exemption and it is comments.
    // Handles what Swift actually allows in the sources this repo has: nested
    // block comments, escapes, multi-line literals, raw literals with any number
    // of `#`, and interpolation — which re-enters CODE inside a string and must
    // come back out at the matching paren, or every quote after the first
    // interpolation is mis-paired and the zones downstream are fiction.

    private enum Zone { case code, comment, string }

    private enum Frame {
        case string(hashes: Int, multiline: Bool)
        case interpolation(parens: Int)
    }

    static func middleDotViolations(in source: String, path: String) -> [String] {
        let characters = Array(source)
        let zones = classify(characters)

        var violations: [String] = []
        var index = 0
        while index < characters.count {
            guard zones[index] != .comment else { index += 1; continue }

            if characters[index] == middleDot {
                violations.append("\(path):\(line(of: index, in: characters)) — middle dot")
                index += 1
                continue
            }

            if let end = escapedMiddleDotEnd(at: index, in: characters) {
                violations.append("\(path):\(line(of: index, in: characters)) — middle dot, written as an escape")
                index = end
                continue
            }

            index += 1
        }
        return violations
    }

    /// Matches `\u{B7}` in any spelling the compiler accepts — any number of
    /// leading zeros, either case of hex — and returns the index just past it.
    private static func escapedMiddleDotEnd(at start: Int, in characters: [Character]) -> Int? {
        guard start + 3 < characters.count,
              characters[start] == "\\",
              characters[start + 1] == "u",
              characters[start + 2] == "{"
        else { return nil }

        var digits = ""
        var index = start + 3
        while index < characters.count, characters[index] != "}" {
            digits.append(characters[index])
            index += 1
        }
        guard index < characters.count,
              !digits.isEmpty,
              let value = Int(digits, radix: 16),
              value == middleDotScalar
        else { return nil }

        return index + 1
    }

    private static func line(of index: Int, in characters: [Character]) -> Int {
        var count = 1
        for position in 0..<index where characters[position] == "\n" { count += 1 }
        return count
    }

    private static func classify(_ characters: [Character]) -> [Zone] {
        var zones = [Zone](repeating: .code, count: characters.count)
        var stack: [Frame] = []
        var blockDepth = 0
        var index = 0

        func matches(_ text: String, at start: Int) -> Bool {
            let pattern = Array(text)
            guard start + pattern.count <= characters.count else { return false }
            for offset in 0..<pattern.count where characters[start + offset] != pattern[offset] {
                return false
            }
            return true
        }

        func hashRun(at start: Int) -> Int {
            var count = 0
            while start + count < characters.count, characters[start + count] == "#" { count += 1 }
            return count
        }

        func paint(_ range: Range<Int>, _ zone: Zone) {
            for position in range where position < zones.count { zones[position] = zone }
        }

        while index < characters.count {
            if blockDepth > 0 {
                if matches("/*", at: index) {
                    blockDepth += 1
                    paint(index..<(index + 2), .comment)
                    index += 2
                    continue
                }
                if matches("*/", at: index) {
                    blockDepth -= 1
                    paint(index..<(index + 2), .comment)
                    index += 2
                    continue
                }
                zones[index] = .comment
                index += 1
                continue
            }

            if case .string(let hashes, let multiline)? = stack.last {
                zones[index] = .string

                let closer = multiline ? "\"\"\"" : "\""
                if matches(closer, at: index), hashRun(at: index + closer.count) >= hashes {
                    let width = closer.count + hashes
                    paint(index..<(index + width), .string)
                    index += width
                    stack.removeLast()
                    continue
                }

                if characters[index] == "\\", hashRun(at: index + 1) == hashes {
                    let afterHashes = index + 1 + hashes
                    if afterHashes < characters.count, characters[afterHashes] == "(" {
                        paint(index..<(afterHashes + 1), .string)
                        index = afterHashes + 1
                        stack.append(.interpolation(parens: 1))
                        continue
                    }
                    let end = min(afterHashes, characters.count - 1)
                    paint(index..<(end + 1), .string)
                    index = end + 1
                    continue
                }

                index += 1
                continue
            }

            // Code: top level, or inside an interpolation.
            if matches("//", at: index) {
                while index < characters.count, characters[index] != "\n" {
                    zones[index] = .comment
                    index += 1
                }
                continue
            }
            if matches("/*", at: index) {
                blockDepth = 1
                paint(index..<(index + 2), .comment)
                index += 2
                continue
            }

            let hashes = hashRun(at: index)
            let quote = index + hashes
            if quote < characters.count, characters[quote] == "\"" {
                let multiline = matches("\"\"\"", at: quote)
                let width = hashes + (multiline ? 3 : 1)
                paint(index..<(index + width), .string)
                index += width
                stack.append(.string(hashes: hashes, multiline: multiline))
                continue
            }

            if case .interpolation(let depth)? = stack.last {
                if characters[index] == "(" {
                    stack[stack.count - 1] = .interpolation(parens: depth + 1)
                } else if characters[index] == ")" {
                    if depth == 1 {
                        stack.removeLast()
                        zones[index] = .string
                        index += 1
                        continue
                    }
                    stack[stack.count - 1] = .interpolation(parens: depth - 1)
                }
            }

            index += 1
        }

        return zones
    }
}
