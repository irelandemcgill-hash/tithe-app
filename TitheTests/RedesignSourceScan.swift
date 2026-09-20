import Foundation

// MARK: - RedesignSourceScan
//
// L-6 (whole-branch review, 2026-09-07), first instalment. `sourceFile(_:from:)`
// is copy-pasted into 13 test files and a comment stripper into 11, in four
// subtly different implementations — one handles block comments,
// `ConvergencePinTests`' does not — so a pin can pass because its LOCAL
// stripper ate a line another one keeps.
//
// This is the one shared implementation. It is used by the tests added in this
// fix round; migrating the existing 13 is a mechanical follow-up that would
// touch every pin file at once and is deliberately NOT bundled with a
// behavioural fix round. The block-comment-aware stripper is the correct one
// of the four and is the one kept here.
enum RedesignSourceScan {

    enum ScanError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from): return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    /// Reads a repo-relative source file, locating the repo by walking up from
    /// the calling test file until `Tithe.xcodeproj` is found. Throws on a
    /// missing root and `String(contentsOf:)` throws on a missing path, so a
    /// typo fails loudly rather than scanning an empty string.
    static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while !FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
            let parent = directory.deletingLastPathComponent()
            guard parent.path != directory.path else { throw ScanError.rootNotFound(filePath) }
            directory = parent
        }
        return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
    }

    /// Strips `//` line comments and `/* … */` block comments, so a scan for a
    /// forbidden token cannot be satisfied — or defeated — by prose.
    static func codeOnly(_ source: String) -> String {
        var result = ""
        var inBlockComment = false
        for line in source.split(separator: "\n", omittingEmptySubsequences: false) {
            if inBlockComment {
                if let range = line.range(of: "*/") {
                    result += line[range.upperBound...] + "\n"
                    inBlockComment = false
                }
                continue
            }
            var working = String(line)
            if let blockStart = working.range(of: "/*") {
                if let blockEnd = working.range(of: "*/", range: blockStart.upperBound..<working.endIndex) {
                    working.removeSubrange(blockStart.lowerBound..<blockEnd.upperBound)
                } else {
                    working = String(working[working.startIndex..<blockStart.lowerBound])
                    inBlockComment = true
                }
            }
            if let commentRange = working.range(of: "//") {
                working = String(working[working.startIndex..<commentRange.lowerBound])
            }
            result += working + "\n"
        }
        return result
    }

    /// Every `.swift` file directly inside a repo-relative directory, sorted, returned as
    /// repo-relative paths (`"dir/name.swift"`) — the same shape `sourceFile(_:)` expects.
    static func swiftFiles(in directory: String, from filePath: String = #filePath) throws -> [String] {
        var root = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while !FileManager.default.fileExists(atPath: root.appendingPathComponent("Tithe.xcodeproj").path) {
            let parent = root.deletingLastPathComponent()
            guard parent.path != root.path else { throw ScanError.rootNotFound(filePath) }
            root = parent
        }
        let url = root.appendingPathComponent(directory)
        return try FileManager.default.contentsOfDirectory(atPath: url.path)
            .filter { $0.hasSuffix(".swift") }
            .sorted()
            .map { "\(directory)/\($0)" }
    }

    // MARK: - Rule 6 support: `.frame(width:/height:)` sweep (restored 2026-09-20, task 7)
    //
    // A single `.frame(...)` literal found in the source, with a verdict on whether IT is the
    // one that actually governs an interactive control's hit-testing bounds.
    struct FrameMatch {
        let symbol: String
        let width: Double?
        let height: Double?
        let isInteractive: Bool
    }

    /// The interactive tokens this sweep recognizes: `Button(`/`Button {` (both call shapes
    /// this tree uses), the redesign's own tappable primitives, `NavigationLink(`, and the
    /// `.onTapGesture` modifier.
    private static let interactiveTokens = [
        "Button(", "Button {", "TitheQuietTextButton(", "TithePillButton(",
        "TitheHoldButton(", "TitheQuietLink(", "NavigationLink(", ".onTapGesture",
    ]

    /// Finds every interactive control in `code` that has a `.frame(width:/height:)` call
    /// chained directly onto it, and reports the one such call that actually sizes it (the
    /// LAST one in the chain — a later `.frame` re-wraps an earlier one, exactly as SwiftUI
    /// lays it out). Every returned match is, by construction, interactive.
    ///
    /// LIMITS, stated because a source scan is not a parser and cannot be allowed to imply one:
    /// - It sees a `.frame(width:height:)` literal CHAINED ONTO a `Button` / `TitheQuietLink` /
    ///   `TitheQuietTextButton` / `TithePillButton` / `TitheHoldButton` / `NavigationLink` /
    ///   `.onTapGesture` — i.e. a modifier applied to the control itself, in the same
    ///   dot-chain. It deliberately does NOT look INSIDE a construct's body: a `.frame` on a
    ///   decorative child (an icon glyph, an `.overlay` hairline underline) is not what governs
    ///   the control's own hit-testing bounds, and conflating the two was this scanner's first,
    ///   real bug — three `.overlay { Rectangle()...frame(height: 1) }` underline decorations
    ///   and one `.frame(width: 16, height: 16)` arrow glyph, all nested inside a button's
    ///   content, read as false "offenders" under the first draft and are excluded by this one
    ///   (measured at red, below).
    /// - It does NOT see a computed size (`Metrics.dotTapTarget`, a ternary) — a frame with no
    ///   numeric literal is skipped entirely, on either side of the ledger: a computed 30pt
    ///   frame is invisible here exactly as a computed 44pt one is.
    /// - It does NOT credit `.contentShape` or padding as compensation on their own — those
    ///   widen the HIT-TEST shape of whatever bounds already exist, which this scan cannot
    ///   measure. Compensation only reads as clean when a LATER literal `.frame(>=44,>=44)` is
    ///   itself chained on — a number, not an unmeasured shape.
    /// - A control with NO frame chained onto it at all (relying on its content's own size, or
    ///   on padding) produces NO match — invisible, not a pass. This rule can only catch a
    ///   control that PINS a number; it cannot prove a number-free control is 44pt either way.
    /// - Bracket balancing counts `(`/`)`/`{`/`}` together without checking they are the RIGHT
    ///   kind of bracket, so a string literal containing a stray `(` or `{` could throw off a
    ///   span. None do in the swept tree today (checked at red).
    static func frames(in code: String) -> [FrameMatch] {
        let chars = Array(code)
        let n = chars.count

        func isIdentChar(_ c: Character) -> Bool { c.isLetter || c.isNumber || c == "_" }

        /// Index just past the bracket matching the one at `openAt` (which must be `(` or `{`).
        func balancedEnd(openAt: Int) -> Int {
            var depth = 1
            var i = openAt + 1
            while i < n, depth > 0 {
                if chars[i] == "(" || chars[i] == "{" { depth += 1 }
                else if chars[i] == ")" || chars[i] == "}" { depth -= 1 }
                i += 1
            }
            return i
        }

        func lineNumber(at index: Int) -> Int {
            chars[0..<index].reduce(0) { $0 + ($1 == "\n" ? 1 : 0) } + 1
        }

        func lineStart(at index: Int) -> Int {
            var i = index
            while i > 0, chars[i - 1] != "\n" { i -= 1 }
            return i
        }

        func lineEnd(at index: Int) -> Int {
            var i = index
            while i < n, chars[i] != "\n" { i += 1 }
            return i
        }

        func trimmedLine(_ s: ArraySlice<Character>) -> String {
            String(s).trimmingCharacters(in: .whitespaces)
        }

        /// Walks a top-level `.modifier(...)` / `.modifier { … }` chain starting at `from`,
        /// collecting every `.frame(...)` link that carries a numeric width or height. Never
        /// descends into a modifier's own closure body (that body is skipped over, whole, by
        /// `balancedEnd`) — only links directly in THIS chain are ever collected.
        func chainFrames(from start: Int) -> [(start: Int, width: Double?, height: Double?)] {
            var j = start
            var found: [(Int, Double?, Double?)] = []
            while true {
                var k = j
                while k < n, chars[k].isWhitespace { k += 1 }
                guard k < n, chars[k] == "." else { break }
                let dotPos = k
                var m = k + 1
                while m < n, isIdentChar(chars[m]) { m += 1 }
                let name = String(chars[(dotPos + 1)..<m])
                var argsText: String?
                if m < n, chars[m] == "(" {
                    let argStart = m + 1
                    let argEnd = balancedEnd(openAt: m)
                    argsText = String(chars[argStart..<(argEnd - 1)])
                    m = argEnd
                }
                var t = m
                while t < n, chars[t].isWhitespace { t += 1 }
                if t < n, chars[t] == "{" { m = balancedEnd(openAt: t) } // trailing closure, skipped whole
                if name == "frame", let argsText {
                    let width = Self.literalNumber(named: "width", in: argsText)
                    let height = Self.literalNumber(named: "height", in: argsText)
                    if width != nil || height != nil { found.append((dotPos, width, height)) }
                }
                j = m
            }
            return found
        }

        var matches: [FrameMatch] = []
        for token in interactiveTokens {
            let needle = Array(token)
            var i = 0
            while i + needle.count <= n {
                guard Array(chars[i..<i + needle.count]) == needle else { i += 1; continue }
                let boundaryOK = i == 0 || !isIdentChar(chars[i - 1])
                guard boundaryOK else { i += needle.count; continue }
                let label = token
                    .replacingOccurrences(of: "(", with: "")
                    .replacingOccurrences(of: "{", with: "")
                    .replacingOccurrences(of: ".", with: "")
                    .trimmingCharacters(in: .whitespaces)

                var chainStart: Int
                if token == ".onTapGesture" {
                    // Walk backward over preceding chained-modifier lines to the root, then one
                    // further line to include the root expression itself (e.g. `Capsule()`,
                    // which does not start with `.`) — then the chain runs forward from the END
                    // of that root line, through every subsequent `.modifier` line including
                    // `.onTapGesture` itself.
                    var rootLineStart = lineStart(at: i)
                    while rootLineStart > 0 {
                        let priorEnd = rootLineStart - 1 // the newline
                        let priorStart = lineStart(at: max(0, priorEnd - 1))
                        let priorLine = trimmedLine(chars[priorStart..<priorEnd])
                        rootLineStart = priorStart
                        if !priorLine.hasPrefix(".") { break }
                    }
                    chainStart = lineEnd(at: rootLineStart)
                } else {
                    let openAt = i + needle.count - 1 // "(" or "{" is the token's last char
                    var bodyEnd = balancedEnd(openAt: openAt)
                    // A paren-argument call (`Button(action: {}) { … }`) can carry a TRAILING
                    // closure after its own `)` — that closure is still the control's own body,
                    // not the start of the chain. `Button {` (opens with `{` directly) has none.
                    if chars[openAt] == "(" {
                        var k = bodyEnd
                        while k < n, chars[k].isWhitespace { k += 1 }
                        if k < n, chars[k] == "{" { bodyEnd = balancedEnd(openAt: k) }
                    }
                    chainStart = bodyEnd
                }

                let chained = chainFrames(from: chainStart)
                if let last = chained.max(by: { $0.start < $1.start }) {
                    matches.append(FrameMatch(symbol: "\(label)@\(lineNumber(at: i))",
                                              width: last.width, height: last.height, isInteractive: true))
                }
                i += needle.count
            }
        }
        return matches
    }

    private static func literalNumber(named key: String, in argsText: String) -> Double? {
        guard let pattern = try? NSRegularExpression(pattern: "\\b\(key)\\s*:\\s*(-?[0-9]+(?:\\.[0-9]+)?)") else {
            return nil
        }
        let range = NSRange(argsText.startIndex..., in: argsText)
        guard let match = pattern.firstMatch(in: argsText, range: range),
              let valueRange = Range(match.range(at: 1), in: argsText) else { return nil }
        return Double(argsText[valueRange])
    }
}
