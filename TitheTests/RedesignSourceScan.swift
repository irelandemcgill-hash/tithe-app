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

    // MARK: - Rule 6 support: `.frame(width:/height:)` sweep (restored 2026-09-20, task 7;
    // widened 2026-09-20, fix round 1 after review)
    //
    // A single control's effective sizing verdict, with a verdict on whether it actually
    // governs that interactive control's hit-testing bounds.
    struct FrameMatch {
        let symbol: String
        let width: Double?
        let height: Double?
        let isInteractive: Bool
    }

    /// `frames(in:)`'s full answer: the offending/clean matches it found, PLUS every symbolic
    /// `width:`/`height:` reference it could not resolve to a number — printed by the caller,
    /// never a failure, so the rule's remaining blind spot is visible instead of silent.
    struct FrameScanResult {
        let matches: [FrameMatch]
        let unresolvedSymbols: [String]
    }

    /// The interactive tokens this sweep recognizes: `Button(`/`Button {` (both call shapes
    /// this tree uses, including the two-closure `Button { action } label: { … }` form), the
    /// redesign's own tappable primitives, `NavigationLink(`, and the `.onTapGesture` modifier.
    private static let interactiveTokens = [
        "Button(", "Button {", "TitheQuietTextButton(", "TithePillButton(",
        "TitheHoldButton(", "TitheQuietLink(", "NavigationLink(", ".onTapGesture",
    ]

    /// One `.modifier(...)` / `.modifier { … }` link in a top-level chain, in source order.
    private struct ChainCall {
        let start: Int
        let name: String
        let args: String?
    }

    /// `Tithe/Design/TitheDesignSystem.swift`, comment-stripped, read once: where a
    /// `TitheLayout.<name>` reference resolves. Cheap (one file, one read) per the review's own
    /// "if cheap" — a `Metrics.<name>` reference never needs it, resolving instead against the
    /// swept file's own text.
    private static let designSystemCode: String = (try? codeOnly(sourceFile("Tithe/Design/TitheDesignSystem.swift"))) ?? ""

    /// Finds every interactive control in `code` that has a `.frame(width:/height:)` call
    /// (literal OR resolved from a `static let` constant) chained onto it — directly, or via
    /// the label closure of a two-closure `Button { } label: { }` — and reports the EFFECTIVE
    /// size that call pins, after crediting one recognized enlargement idiom.
    ///
    /// WHAT IT NOW SEES, widened 2026-09-20 after the review found it blind to most of the
    /// real tree:
    /// - The `Button { action } label: { content }` two-closure form. The first draft's
    ///   bracket balance stopped at the action closure's own `}`, then looked for a `.`
    ///   continuation and found `label` instead — silently returning nothing for six real call
    ///   sites (`HomeScreen.swift:607,617,843,889`, `BranchContentBlocks.swift:261`,
    ///   `AuditContentBlocks.swift:309`). Now: a frame chained onto the WHOLE
    ///   `Button {} label: {}` (after both closures close) wins if present; otherwise a frame
    ///   chained onto the label closure's own SOLE ROOT expression is used instead (the button
    ///   hugs an unconstrained label's size, so that root's own frame is what actually governs
    ///   it) — but a frame on some OTHER, non-root child of the label (a sibling inside an
    ///   `HStack`, a decorative icon) still does not count, for the same reason a decorative
    ///   child never did in the single-closure form.
    /// - A `width:`/`height:` value that is a SYMBOLIC reference (`Metrics.pillHeight`,
    ///   `Self.Metrics.pillHeight`, `TitheLayout.someToken`) is resolved by finding
    ///   `static let <name>: CGFloat = <number>` (or `Double`) for that trailing member name —
    ///   in the SAME file for anything, or in `TitheDesignSystem.swift` specifically for a
    ///   `TitheLayout.` reference. Almost every frame in this tree is symbolic, so this is the
    ///   rule's main widening. An unresolvable symbol (computed, a ternary, declared with a
    ///   type this scan doesn't match, or simply not found) is NOT a failure: it is collected
    ///   in `FrameScanResult.unresolvedSymbols`, invisible to the pass/fail verdict but visible
    ///   in the report.
    /// - ONE enlargement idiom now reads as compensation beyond a later literal
    ///   `.frame(>=44,>=44)`: `.padding(.vertical, N).contentShape(Rectangle()).padding(.vertical,
    ///   -N)` (or `.horizontal`) appearing later in the SAME chain as the winning frame, with
    ///   matching magnitude — because a `contentShape` snapshotted OUTSIDE positive padding
    ///   really does enlarge the hit region by `2N` on that axis in SwiftUI, while one inside
    ///   the padding (or with no padding either side) does not, and this scanner now tells
    ///   those apart instead of refusing to look at padding at all. `.contentShape` on its own,
    ///   or padding without the matching negative twin, still credits nothing.
    ///
    /// WHAT IT STILL DOES NOT SEE:
    /// - It does NOT look inside a construct's or label's body for anything other than the
    ///   label's own SOLE ROOT expression — a `.frame` on a decorative child nested among
    ///   siblings (an icon glyph, an `.overlay` hairline underline) still does not count. This
    ///   was the scanner's first bug (task 7's original commit) and stays fixed.
    /// - It does NOT see any OTHER computed size (a ternary, a value from a different constant
    ///   shape) — only `static let <name>: TypeAnnotation = <number literal>` resolves.
    /// - It does NOT credit `.contentShape` alone, or any padding shape other than the exact
    ///   matched-magnitude vertical/horizontal pair, as enlarging anything.
    /// - A control with NO frame chained onto it or its label's root at all (relying on
    ///   content size, or on padding with no matching negative twin) produces NO match —
    ///   invisible, not a pass. This rule can only catch a control that PINS a number; it
    ///   cannot prove a number-free control is 44pt either way.
    /// - Bracket balancing counts `(`/`)`/`{`/`}` together without checking they are the RIGHT
    ///   kind of bracket, so a string literal containing a stray `(` or `{` could throw off a
    ///   span. None do in the swept tree today (checked at red, both rounds).
    static func frames(in code: String) -> FrameScanResult {
        let chars = Array(code)
        let n = chars.count
        var unresolvedSymbols: [String] = []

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

        func hasLiteral(_ text: String, at index: Int) -> Bool {
            let needle = Array(text)
            guard index + needle.count <= n else { return false }
            return Array(chars[index..<index + needle.count]) == needle
        }

        /// Resolves a `key: value` inside a `.frame`/`.padding` argument list to a number,
        /// either directly (a literal) or by chasing a `static let` constant. Unresolved
        /// symbolic references are recorded, never thrown.
        func resolvedNumber(named key: String, in argsText: String) -> Double? {
            if let literal = Self.literalNumber(named: key, in: argsText) { return literal }
            guard let symbol = Self.symbolReference(named: key, in: argsText) else { return nil }
            let member = symbol.split(separator: ".").last.map(String.init) ?? symbol
            let searchIn = symbol.contains("TitheLayout.") ? Self.designSystemCode : code
            if let value = Self.constantValue(named: member, in: searchIn) { return value }
            unresolvedSymbols.append(symbol)
            return nil
        }

        /// Walks a top-level `.modifier(...)` / `.modifier { … }` chain starting at `from`,
        /// returning every link in order. Never descends into a modifier's own closure body
        /// (that body is skipped over, whole, by `balancedEnd`) — only links directly in THIS
        /// chain are ever collected.
        func walkChain(from start: Int) -> [ChainCall] {
            var j = start
            var calls: [ChainCall] = []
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
                calls.append(ChainCall(start: dotPos, name: name, args: argsText))
                j = m
            }
            return calls
        }

        /// The chain's winning frame (the LAST `.frame` link that carries a resolvable
        /// width/height — a later `.frame` re-wraps an earlier one, exactly as SwiftUI lays a
        /// chain out), with the one recognized padding-enlargement idiom credited if it
        /// appears later in the SAME chain. `nil` means no frame at all was found — invisible,
        /// not a pass.
        func winnerFrame(in calls: [ChainCall]) -> (width: Double?, height: Double?)? {
            var frameEntries: [(idx: Int, width: Double?, height: Double?)] = []
            for (idx, call) in calls.enumerated() where call.name == "frame" {
                guard let args = call.args else { continue }
                let width = resolvedNumber(named: "width", in: args)
                let height = resolvedNumber(named: "height", in: args)
                if width != nil || height != nil { frameEntries.append((idx, width, height)) }
            }
            guard let winner = frameEntries.max(by: { $0.idx < $1.idx }) else { return nil }
            var width = winner.width
            var height = winner.height
            // F8 (whole-plan review, 2026-09-20): the enlargement idiom now credits ONE OR MORE
            // consecutive `contentShape` calls between the padding pair, not exactly one — a
            // second, `.accessibility`-kinded `contentShape` sitting beside the interaction one
            // (the real fix `AuditContentBlocks.ratingPill` needed) is still the same idiom, at
            // the same layer, and must still be credited.
            var i = winner.idx + 1
            while i < calls.count {
                if calls[i].name == "padding", let a1 = calls[i].args,
                   let (axis1, n1) = Self.paddingAxisAndValue(a1), n1 > 0 {
                    var j = i + 1
                    while j < calls.count, calls[j].name == "contentShape" { j += 1 }
                    if j > i + 1, j < calls.count, calls[j].name == "padding", let a2 = calls[j].args,
                       let (axis2, n2) = Self.paddingAxisAndValue(a2), axis1 == axis2,
                       abs(n1 + n2) < 0.0001 {
                        if axis1 == "vertical", let h = height { height = h + 2 * n1 }
                        if axis1 == "horizontal", let w = width { width = w + 2 * n1 }
                        break
                    }
                }
                i += 1
            }
            return (width, height)
        }

        /// Consumes ONE call expression (`Image(systemName: "x")`, `Rectangle()`,
        /// `TitheColors.espressoDeep`, with an optional trailing closure) starting at `from`,
        /// returning the index just past it — the point from which its own chained modifiers
        /// (if any) begin.
        func consumeRootExpression(from start: Int) -> Int {
            var p = start
            while p < n, isIdentChar(chars[p]) || chars[p] == "." { p += 1 }
            if p < n, chars[p] == "(" { p = balancedEnd(openAt: p) }
            var t = p
            while t < n, chars[t].isWhitespace { t += 1 }
            if t < n, chars[t] == "{" { p = balancedEnd(openAt: t) }
            return p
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

                var outerChainStart: Int
                var labelRootStart: Int?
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
                    outerChainStart = lineEnd(at: rootLineStart)
                } else {
                    let openAt = i + needle.count - 1 // "(" or "{" is the token's last char
                    var bodyEnd = balancedEnd(openAt: openAt)
                    if chars[openAt] == "(" {
                        // A paren-argument call (`Button(action: {}) { … }`) can carry a
                        // TRAILING closure after its own `)` — that closure is still the
                        // control's own body, not the start of the chain.
                        var k = bodyEnd
                        while k < n, chars[k].isWhitespace { k += 1 }
                        if k < n, chars[k] == "{" { bodyEnd = balancedEnd(openAt: k) }
                    } else {
                        // A bare `Button { action }` can continue as `label: { content }` — the
                        // two-closure form. Its own root's chain is a fallback candidate; the
                        // whole-construct outer chain (computed below) still wins if present.
                        var k = bodyEnd
                        while k < n, chars[k].isWhitespace { k += 1 }
                        if k < n, hasLiteral("label", at: k) {
                            var m = k + 5
                            while m < n, chars[m].isWhitespace { m += 1 }
                            if m < n, chars[m] == ":" {
                                m += 1
                                while m < n, chars[m].isWhitespace { m += 1 }
                                if m < n, chars[m] == "{" {
                                    var p = m + 1
                                    while p < n, chars[p].isWhitespace { p += 1 }
                                    labelRootStart = p
                                    bodyEnd = balancedEnd(openAt: m)
                                }
                            }
                        }
                    }
                    outerChainStart = bodyEnd
                }

                var result = winnerFrame(in: walkChain(from: outerChainStart))
                if result == nil, let labelRootStart {
                    let afterLabelRoot = consumeRootExpression(from: labelRootStart)
                    result = winnerFrame(in: walkChain(from: afterLabelRoot))
                }
                if let result {
                    matches.append(FrameMatch(symbol: "\(label)@\(lineNumber(at: i))",
                                              width: result.width, height: result.height, isInteractive: true))
                }
                i += needle.count
            }
        }
        return FrameScanResult(matches: matches, unresolvedSymbols: unresolvedSymbols)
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

    /// A `key: Some.Dotted.Symbol` reference — the RHS must start with a letter/underscore, so
    /// a numeric literal (or `-30`, or `.infinity`) never matches this.
    private static func symbolReference(named key: String, in argsText: String) -> String? {
        guard let pattern = try? NSRegularExpression(
            pattern: "\\b\(key)\\s*:\\s*([A-Za-z_][A-Za-z0-9_.]*)") else { return nil }
        let range = NSRange(argsText.startIndex..., in: argsText)
        guard let match = pattern.firstMatch(in: argsText, range: range),
              let valueRange = Range(match.range(at: 1), in: argsText) else { return nil }
        return String(argsText[valueRange])
    }

    /// `static let <name>: CGFloat = <number>` (or `Double`) anywhere in `code`.
    private static func constantValue(named name: String, in code: String) -> Double? {
        guard let pattern = try? NSRegularExpression(
            pattern: "static\\s+let\\s+\(NSRegularExpression.escapedPattern(for: name))\\s*:\\s*(?:CGFloat|Double)\\s*=\\s*(-?[0-9]+(?:\\.[0-9]+)?)"
        ) else { return nil }
        let range = NSRange(code.startIndex..., in: code)
        guard let match = pattern.firstMatch(in: code, range: range),
              let valueRange = Range(match.range(at: 1), in: code) else { return nil }
        return Double(code[valueRange])
    }

    /// `.vertical, 2` / `.horizontal, -2` inside a `.padding(...)` call's argument text.
    private static func paddingAxisAndValue(_ argsText: String) -> (axis: String, value: Double)? {
        guard let pattern = try? NSRegularExpression(
            pattern: "\\.(vertical|horizontal)\\s*,\\s*(-?[0-9]+(?:\\.[0-9]+)?)") else { return nil }
        let range = NSRange(argsText.startIndex..., in: argsText)
        guard let match = pattern.firstMatch(in: argsText, range: range),
              let axisRange = Range(match.range(at: 1), in: argsText),
              let valueRange = Range(match.range(at: 2), in: argsText),
              let value = Double(argsText[valueRange]) else { return nil }
        return (String(argsText[axisRange]), value)
    }
}
