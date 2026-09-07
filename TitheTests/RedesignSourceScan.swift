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
}
