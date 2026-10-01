import XCTest
@testable import Tithe
import SwiftUI
import UIKit
import AuthenticationServices
import FirebaseAuth

// MARK: - SettingsPinTests
//
// Redesign Phase 10 (`_claude_code/screens/10-settings.md`), first dispatch:
// `profile`, `setLinked`, `setPresets`. The remaining three are pinned by
// `SettingsRecordPinTests` in the second dispatch.
//
// Same technique as every phase before it: value pins on pure lookups, and
// comment-stripped source scans where the value lives on a `private enum
// Metrics` or where the thing being held is an ABSENCE.
final class SettingsPinTests: XCTestCase {

    // MARK: - Helpers

    private enum SourceScanError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from): return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while !FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
            let parent = directory.deletingLastPathComponent()
            guard parent.path != directory.path else { throw SourceScanError.rootNotFound(filePath) }
            directory = parent
        }
        return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
    }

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

    /// `codeOnly` with double-quoted STRING LITERALS blanked as well. The
    /// boundary scan needs it: `Tithe Tabs.dc.html:1570`'s own copy is
    /// "Attested by you. Verified through Plaid." — a member-facing sentence
    /// that must be reproduced verbatim (07-DECISIONS §1) and that contains a
    /// money-path vendor's NAME. A boundary pin is about what the code CALLS,
    /// not what it says; stripping the literals is what keeps the two apart.
    static func codeOnlyNoStrings(_ source: String) -> String {
        var result = ""
        for line in codeOnly(source).split(separator: "\n", omittingEmptySubsequences: false) {
            var working = ""
            var inString = false
            var previous: Character? = nil
            for character in line {
                if character == "\"" && previous != "\\" { inString.toggle(); working.append("\""); previous = character; continue }
                working.append(inString ? " " : character)
                previous = character
            }
            result += working + "\n"
        }
        return result
    }

    /// `SettingsScreens.swift` up to the `SettingsDeleteScreen` MARK — the four
    /// RECORD screens and nothing else. Needed because `setDelete` shares the
    /// file and is deliberately the opposite treatment.
    static func recordScreenSection(_ source: String) -> String {
        let code = codeOnly(source)
        guard let split = code.range(of: "struct SettingsDeleteScreen") else { return code }
        return String(code[code.startIndex..<split.lowerBound])
    }

    /// The two files this dispatch adds.
    static let touchedFiles = [
        "Tithe/Screens/Redesign/ProfileScreen.swift",
        "Tithe/Screens/Redesign/SettingsScreens.swift",
    ]

    // MARK: - 1 · Router

    /// `Flow - Settings.dc.html` lays out six frames, and these three are the
    /// first dispatch's.
    ///
    /// ⚠️ 2026-09-07 DATED CORRECTION (second dispatch). This pin also asserted
    /// `setHistory`/`setData`/`setDelete` were still `.notYetRebuilt`, which was
    /// true for exactly one commit. It went red when the second dispatch landed
    /// — the right reason — and keeps the half that never depended on the
    /// round: these three resolve to their own screens, and to nothing else.
    /// The "not yet" half now lives, in its final form, on
    /// `DebugScreenRouterPinTests`'
    /// `testEveryScreenNodeNowResolvesToARealScreenAndNoneToThePlaceholder`,
    /// which asserts that NO node id is a placeholder any more.
    func testTheFirstThreeSettingsNodesResolveToTheirOwnScreens() {
        XCTAssertEqual(DebugScreenRouter.resolve("profile"), .profile)
        XCTAssertEqual(DebugScreenRouter.resolve("setLinked"), .setLinked)
        XCTAssertEqual(DebugScreenRouter.resolve("setPresets"), .setPresets)
        // The tab root and the two record screens are three different things.
        XCTAssertNotEqual(DebugScreenRouter.resolve("profile"), DebugScreenRouter.resolve("setLinked"))
        XCTAssertNotEqual(DebugScreenRouter.resolve("setLinked"), DebugScreenRouter.resolve("setPresets"))
    }

    /// `Tithe Prototype.dc.html:820` — `node === 'profile' ? 'profile' : …`.
    /// The Settings tab is the active one, and it is the ONLY tab root in this
    /// section: the five sub-screens are shell screens with a back button, not
    /// tabs.
    func testProfileIsTheSettingsTabRootAndTheSubScreensAreNot() throws {
        XCTAssertEqual(RedesignProfileScreen.activeTab, .settings)
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/SettingsScreens.swift"))
        XCTAssertFalse(code.contains("TitheTabSurface"), "the sub-screens are shell screens, not tabs")
        XCTAssertTrue(code.contains("TitheSessionChrome"), "each carries the shell's back chrome")
    }

    // MARK: - 2 · profile copy (`Tithe Tabs.dc.html:1558-1578`, verbatim)

    func testProfileHeaderAndFutureCardCopyIsVerbatim() {
        XCTAssertEqual(RedesignProfileScreen.Fixture.name, "Ireland")
        XCTAssertEqual(RedesignProfileScreen.Fixture.meta, "Reclaiming since March 2026")
        XCTAssertEqual(RedesignProfileScreen.Fixture.futureLine,
                       "A quiet place to write, and the hours to fill it.")
        XCTAssertEqual(RedesignProfileScreen.Copy.futureKicker, "Your Future")
        // `:1559` is the fallback that renders; `:1006`'s editor default says
        // "Redirecting since March 2026" and never reaches the DOM. Pinned as a
        // NOT, so a later "correction" toward the props blob fails here.
        XCTAssertNotEqual(RedesignProfileScreen.Fixture.meta, "Redirecting since March 2026")
    }

    func testProfileSectionLabelsAreTheFourTheMarkupDraws() {
        XCTAssertEqual(RedesignProfileScreen.Copy.connectedLabel, "Connected")
        XCTAssertEqual(RedesignProfileScreen.Copy.openLabel, "Open")
        XCTAssertEqual(RedesignProfileScreen.Copy.settingsLabel, "Settings")
        XCTAssertEqual(RedesignProfileScreen.Copy.yourDataLabel, "Your data")
    }

    /// `:1561-1565`. Three rows, in order, and only the two live ones take the
    /// accent hue — "Connect" is an invitation, not a state.
    func testProfileConnectionRowsAreVerbatimAndOnlyTheLiveOnesAreTinted() {
        let rows = RedesignProfileScreen.Fixture.connections
        XCTAssertEqual(rows.map(\.name), ["Screen Time", "Google Calendar", "Apple Health"])
        XCTAssertEqual(rows.map(\.state), ["On", "On", "Connect"])
        XCTAssertEqual(rows.map(\.isConnected), [true, true, false])
    }

    /// `:1572-1578`, in the source's own order. `10-settings.md` §"Also in
    /// Settings" requires the Worthy habits row and its standing readout.
    func testProfileSettingsRowsAreVerbatimAndCarryTheWorthyHabitsStanding() {
        let rows = RedesignProfileScreen.Fixture.settingsRows
        XCTAssertEqual(rows.map(\.name), [
            "Redirect destinations", "Defaults", "Shield rules", "Worthy habits", "Notifications",
        ])
        XCTAssertEqual(rows.map(\.value), [
            "Future, Fitness, Philanthropy",
            "60 min, 6 apps",
            "3 recurring events",
            "5 chosen, in the terms",
            "Shield only",
        ])
        // Paths in Future -> Fitness -> Philanthropy order (CLAUDE.md Do-NOT #11).
        XCTAssertEqual(rows[0].value, "Future, Fitness, Philanthropy")
    }

    /// `:1566-1571`. Below the captured frame and built anyway — pinned so the
    /// set cannot be quietly dropped as "invisible".
    func testProfileDataRowsAreVerbatim() {
        let rows = RedesignProfileScreen.Fixture.dataRows
        XCTAssertEqual(rows.map(\.name), ["Screen Time", "Calendar", "Health", "Transfers"])
        XCTAssertEqual(rows[0].value, "Read on this device. It never leaves it.")
        XCTAssertEqual(rows[1].value, "Event names and times. Read only.")
        XCTAssertEqual(rows[2].value, "Steps, calories, minutes and workouts, read from Apple Health.")
        XCTAssertEqual(rows[3].value, "Attested by you. Verified through Plaid.")
        XCTAssertEqual(RedesignProfileScreen.Copy.exportOrDelete, "Export or delete your record")
        XCTAssertEqual(RedesignProfileScreen.Copy.signOut, "Sign out")
    }

    /// `08-other-tabs.md`'s own acceptance line: "Profile hides the Fitness
    /// balance row when nothing is carried." The row is behind `showsBalance`,
    /// and the standing is in NATIVE UNITS — steps, never a dollar figure
    /// (CLAUDE.md Do-NOT #12, and 05-VISUAL-VERIFICATION §5's own checklist).
    func testProfileBalanceRowIsConditionalAndReadsInNativeUnits() throws {
        XCTAssertEqual(RedesignProfileScreen.Copy.balanceName, "Fitness balance")
        XCTAssertEqual(RedesignProfileScreen.Copy.balanceCarried, "1,500 steps carried")
        XCTAssertEqual(RedesignProfileScreen.Copy.settle, "Settle")
        XCTAssertFalse(RedesignProfileScreen.Copy.balanceCarried.contains("$"))

        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/ProfileScreen.swift"))
        XCTAssertTrue(code.contains("if showsBalance {"),
                      "the Open section must be behind the flag, not always drawn")
    }

    // MARK: - 3 · profile geometry (`Tithe Tabs.dc.html:709-780`)

    func testProfileMetricsMatchTheMarkup() {
        let m = RedesignProfileScreen.Metrics.self
        XCTAssertEqual(m.gutter, 30)                 // `:709` padding 30px
        XCTAssertEqual(m.columnTop, 30)
        XCTAssertEqual(m.headerGap, 16)              // `:710`
        XCTAssertEqual(m.avatarSize, 60)             // `:711`
        XCTAssertEqual(m.nameToMeta, 4)              // `:715`
        XCTAssertEqual(m.sectionGap, 26)             // `:718` / `:723`
        XCTAssertEqual(m.laterSectionGap, 24)        // `:733` / `:745` / `:761`
        XCTAssertEqual(m.labelToRows, 12)
        XCTAssertEqual(m.futureCardGap, 8)           // `:719`
        XCTAssertEqual(m.futureCardPadding, 20)
        XCTAssertEqual(m.futureCardRadius, 20)
        XCTAssertEqual(m.rowGap, 2)                  // `:726` / `:751` / `:765`
        XCTAssertEqual(m.rowInnerGap, 12)
        XCTAssertEqual(m.rowPaddingHorizontal, 16)
        XCTAssertEqual(m.connectionRowHeight, 52)    // `:727`
        XCTAssertEqual(m.settingsRowHeight, 56)      // `:752`
        XCTAssertEqual(m.balanceRowMinHeight, 56)    // `:738`
        XCTAssertEqual(m.balanceRowPaddingVertical, 10)
        XCTAssertEqual(m.dataRowGap, 3)              // `:766`
        XCTAssertEqual(m.dataRowPaddingVertical, 14)
        XCTAssertEqual(m.signOutGap, 22)             // `:776`
    }

    /// The 14pt row radius is a REPORTED 02-TOKENS §4 gap: the metric table
    /// carries 16 / 18 / 22 / 24 and no 14. Pinned as a NOT-16 so a later
    /// "use the token" tidy-up cannot round nine rows by 2pt each.
    func testProfileRowRadiusIsFourteenAndNotTheSixteenTokenTable() {
        XCTAssertEqual(RedesignProfileScreen.Metrics.rowRadius, 14)
        XCTAssertNotEqual(RedesignProfileScreen.Metrics.rowRadius, TitheRadius.card)
    }

    /// The two gaps around the "Your Future" card are the only 26s; every later
    /// section break is 24. Pinned as a DIFFERENCE, because the failure mode is
    /// collapsing them into one constant.
    func testProfileSectionGapsAreTwoDifferentNumbers() {
        XCTAssertNotEqual(RedesignProfileScreen.Metrics.sectionGap,
                          RedesignProfileScreen.Metrics.laterSectionGap)
    }

    /// The chevron's own measured geometry — see `ProfileChevron`'s doc comment
    /// for why the reference, not the declared viewBox, sets the scale.
    func testProfileChevronIsEightByFourteenAtOnePointFive() {
        XCTAssertEqual(ProfileChevron.Metrics.width, 8)
        XCTAssertEqual(ProfileChevron.Metrics.height, 14)
        XCTAssertEqual(ProfileChevron.Metrics.strokeWidth, 1.5)
        XCTAssertEqual(ProfileChevron.Metrics.declaredViewBox, 24)
    }

    /// `futureKicker: 'rgba(245,241,234,0.56)'` (`Tithe Tabs.dc.html:1027`).
    /// 02-TOKENS §2's ink ladder has no 0.56 rung — a REPORTED gap, named once
    /// on `TitheDark` and reached through a `TitheMicroLabel.Tone`, never a
    /// literal at the call site.
    func testTheInsightKickerRungIsFiftySixAndIsItsOwnNamedStep() {
        XCTAssertEqual(TitheDark.insightKickerAlpha, 0.56, accuracy: 0.0001)
        XCTAssertEqual(TitheMicroLabel.Metrics.opacity(for: .surfaceInsightKicker), 0.56, accuracy: 0.0001)
        // Not any of its neighbours on the ladder.
        XCTAssertNotEqual(TitheMicroLabel.Metrics.opacity(for: .surfaceInsightKicker),
                          TitheMicroLabel.Metrics.opacity(for: .surfaceQuiet))
        XCTAssertNotEqual(TitheMicroLabel.Metrics.opacity(for: .surfaceInsightKicker),
                          TitheMicroLabel.Metrics.opacity(for: .faint))
    }

    // MARK: - 4 · setLinked / setPresets (`Tithe Prototype.dc.html:1484-1503`)

    func testSetLinkedCopyIsVerbatim() {
        XCTAssertEqual(SettingsRecordScreen.headline(.setLinked), "Linked accounts.")
        XCTAssertEqual(SettingsRecordScreen.cta(.setLinked), "Relink")
        XCTAssertEqual(SettingsRecordScreen.secondary(.setLinked), "Unlink both")
        XCTAssertEqual(SettingsRecordScreen.footnote(.setLinked),
                       "Unlinking removes the account Tithe watches. Open Tithes stay open.")
        XCTAssertNil(SettingsRecordScreen.sub(.setLinked))

        let rows = SettingsRecordScreen.rows(.setLinked)
        XCTAssertEqual(rows.count, 2)
        XCTAssertEqual(rows[0].label, "Chase Checking")
        XCTAssertEqual(rows[0].value, "Source")
        XCTAssertEqual(rows[0].note, "Ending 4289")
        XCTAssertEqual(rows[1].label, "Chase Savings")
        XCTAssertEqual(rows[1].value, "Destination")
        XCTAssertEqual(rows[1].note, "Ending 7714")
    }

    /// "Unlinking is not destructive to obligations, and the footnote is the
    /// only place that is said" (`10-settings.md`). So the footnote exists on
    /// `setLinked` and on no other node in this dispatch.
    func testOnlySetLinkedCarriesAFootnote() {
        XCTAssertNotNil(SettingsRecordScreen.footnote(.setLinked))
        XCTAssertNil(SettingsRecordScreen.footnote(.setPresets))
    }

    func testSetPresetsCopyIsVerbatimAndHasNoSecondary() {
        XCTAssertEqual(SettingsRecordScreen.headline(.setPresets), "Presets.")
        XCTAssertEqual(SettingsRecordScreen.cta(.setPresets), "New preset")
        // `10-settings.md`: "CTA 'New preset'. No secondary."
        XCTAssertNil(SettingsRecordScreen.secondary(.setPresets))
        XCTAssertNil(SettingsRecordScreen.sub(.setPresets))

        let rows = SettingsRecordScreen.rows(.setPresets)
        XCTAssertEqual(rows.map(\.label), ["Morning routine", "Deep work", "Gym"])
        XCTAssertEqual(rows.map(\.value), ["1h 30m", "3h", "1h"])
        XCTAssertEqual(rows.map(\.note), ["6 apps shielded", "14 apps shielded", "8 apps shielded"])
    }

    /// "Durations read `1h 30m` / `3h` — never `90 min`, never `1.5 hours`"
    /// (`10-settings.md`), and 02-TOKENS §3's own "durations read 2h 30m".
    func testPresetDurationsUseTheHouseFormatAndNeverMinutesOrDecimals() {
        for row in SettingsRecordScreen.rows(.setPresets) {
            XCTAssertFalse(row.value.contains("min"), "\(row.value) must not read in minutes")
            XCTAssertFalse(row.value.contains("."), "\(row.value) must not be a decimal hour")
            XCTAssertFalse(row.value.lowercased().contains("hour"))
            XCTAssertTrue(row.value.contains("h"), "\(row.value) must carry the hour unit")
        }
    }

    // MARK: - 5 · Record grammar (05-VISUAL-VERIFICATION §5, "Structural")

    /// "Record (list) — heading, then surface-tone cells with `gap`, no
    /// hairline-divider rows" (02-TOKENS §6). The four record nodes compose
    /// `TitheFactCell(style: .tile)`, never `.hairline`, and never a
    /// hand-rolled row.
    func testTheRecordScreensUseTileCellsWithAGapAndNoHairlineRows() throws {
        let code = Self.recordScreenSection(try Self.sourceFile("Tithe/Screens/Redesign/SettingsScreens.swift"))
        XCTAssertTrue(code.contains("style: .tile"))
        XCTAssertFalse(code.contains(".hairline"))
        XCTAssertTrue(code.contains("VStack(spacing: Metrics.rowGap)"))
        XCTAssertEqual(SettingsRecordScreen.Metrics.rowGap, 9)    // `:354`
        XCTAssertEqual(SettingsRecordScreen.Metrics.contentGap, 20)
        XCTAssertEqual(SettingsRecordScreen.Metrics.headGap, 11)  // stmt is false
        XCTAssertEqual(SettingsRecordScreen.Metrics.ctaBlockGap, 8)
        XCTAssertEqual(SettingsRecordScreen.Metrics.ctaBlockTopPadding, 20)
    }

    /// Not a statement screen. `Tithe Prototype.dc.html:763-764` derives `stmt`
    /// from the ABSENCE of a block, and these carry `rows` — so the headline is
    /// the 34pt title rung, not the 38pt statement rung, and the sub takes the
    /// 1.45 line rather than 1.50.
    ///
    /// ⚠️ 2026-09-07 DATED CORRECTION (second dispatch). The three NOT-assertions
    /// below were scanning the WHOLE file, and the second dispatch put
    /// `SettingsDeleteScreen` — the one node in the section that IS a statement
    /// screen — into the same file. The assertions were right about the record
    /// screens and wrong about their scope, so the scope is what changed:
    /// `recordScreenSection` cuts the file at the `SettingsDeleteScreen` MARK.
    /// The contrast is now the pin's whole point rather than its blind spot.
    func testTheRecordScreensTakeTheTitleRungNotTheStatementRung() throws {
        let code = Self.recordScreenSection(try Self.sourceFile("Tithe/Screens/Redesign/SettingsScreens.swift"))
        XCTAssertTrue(code.contains("TitheTypography.headlineBold"))
        XCTAssertFalse(code.contains("statementHeadline"))
        XCTAssertTrue(code.contains(".titheLineBox(.subLarge)"))
        XCTAssertFalse(code.contains(".subLargeStatement"))
        XCTAssertTrue(code.contains("TitheSubMeasure.standard"))
        XCTAssertFalse(code.contains("TitheSubMeasure.statement"))
    }

    /// Built from primitives; no hand-rolled button or cell (05 §5,
    /// "Structural"), and no drop shadow anywhere.
    func testBothDispatchFilesComposePrimitivesAndDrawNoShadow() throws {
        for file in Self.touchedFiles {
            let code = Self.codeOnly(try Self.sourceFile(file))
            XCTAssertFalse(code.contains(".shadow("), "\(file) must draw no shadow")
            XCTAssertFalse(code.contains("Color(hex:"), "\(file) must not mint a colour")
        }
        let settings = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/SettingsScreens.swift"))
        XCTAssertTrue(settings.contains("TithePillButton("))
        XCTAssertTrue(settings.contains("TitheFactCell("))
        XCTAssertTrue(settings.contains("TitheQuietTextButton("))
    }

    // MARK: - 6 · Voice law

    /// The banned list (CLAUDE.md, and 05-VISUAL-VERIFICATION §5's own copy
    /// block), plus the retired "window", em dashes, exclamation points and
    /// emoji. Scanned over every member-facing string this dispatch adds.
    func testNoBannedWordNoWindowNoEmDashNoExclamationInTheNewCopy() {
        var strings: [String] = [
            RedesignProfileScreen.Fixture.name,
            RedesignProfileScreen.Fixture.meta,
            RedesignProfileScreen.Fixture.futureLine,
            RedesignProfileScreen.Copy.connectedLabel,
            RedesignProfileScreen.Copy.openLabel,
            RedesignProfileScreen.Copy.settingsLabel,
            RedesignProfileScreen.Copy.yourDataLabel,
            RedesignProfileScreen.Copy.futureKicker,
            RedesignProfileScreen.Copy.balanceName,
            RedesignProfileScreen.Copy.balanceCarried,
            RedesignProfileScreen.Copy.settle,
            RedesignProfileScreen.Copy.signOut,
            RedesignProfileScreen.Copy.exportOrDelete,
        ]
        strings += RedesignProfileScreen.Fixture.connections.flatMap { [$0.name, $0.state] }
        strings += RedesignProfileScreen.Fixture.settingsRows.flatMap { [$0.name, $0.value] }
        strings += RedesignProfileScreen.Fixture.dataRows.flatMap { [$0.name, $0.value] }
        for node in [SettingsRecordScreen.Node.setLinked, .setPresets] {
            strings.append(SettingsRecordScreen.headline(node))
            strings.append(SettingsRecordScreen.cta(node))
            if let sub = SettingsRecordScreen.sub(node) { strings.append(sub) }
            if let footnote = SettingsRecordScreen.footnote(node) { strings.append(footnote) }
            if let secondary = SettingsRecordScreen.secondary(node) { strings.append(secondary) }
            strings += SettingsRecordScreen.rows(node).flatMap { [$0.label, $0.value, $0.note] }
        }

        let banned = ["failure", "punishment", "fine", "streak", "discipline", "guilt", "owed", "window"]
        for string in strings {
            let lowered = string.lowercased()
            for word in banned {
                XCTAssertFalse(lowered.contains(word), "\"\(string)\" contains the banned word \"\(word)\"")
            }
            XCTAssertFalse(string.contains("\u{2014}"), "\"\(string)\" contains an em dash")
            XCTAssertFalse(string.contains("!"), "\"\(string)\" contains an exclamation point")
            XCTAssertFalse(string.unicodeScalars.contains { $0.properties.isEmoji && $0.value > 0x238C },
                           "\"\(string)\" contains an emoji")
            // No middle-dot separators (CLAUDE.md's brand-voice rule).
            XCTAssertFalse(string.contains("\u{00B7}"), "\"\(string)\" uses a middle dot")
        }
    }

    /// Nothing celebrates and nothing scolds. A negative scan over the two
    /// files' own literals, so a future copy edit cannot slip a cheer in.
    func testNothingInThisDispatchCelebratesOrScolds() throws {
        let forbidden = [
            "Great job", "Well done", "Nice work", "Congrat", "You did it",
            "You failed", "Try harder", "Missed", "Behind",
        ]
        for file in Self.touchedFiles {
            let code = Self.codeOnly(try Self.sourceFile(file))
            for phrase in forbidden {
                XCTAssertFalse(code.contains(phrase), "\(file) must not say \"\(phrase)\"")
            }
        }
    }

    // MARK: - 7 · Boundary

    /// Router-only visual, like every phase before it. Neither file may reach a
    /// service, an engine, the money path, or observable app state — and
    /// `setLinked`'s and `setData`'s CTAs are the ones this matters most for.
    func testTheSettingsScreensStayRouterOnlyVisual() throws {
        let forbidden = [
            "Dwolla", "Plaid", "StoreKit", "SessionEngine", "ShieldService", "Firestore",
            "SettlementService", "LinkedAccountStore", "AccountDeletion", "DataExport",
            "@StateObject", "@EnvironmentObject", "URLSession",
        ]
        for file in Self.touchedFiles {
            let code = Self.codeOnlyNoStrings(try Self.sourceFile(file))
            for symbol in forbidden {
                XCTAssertFalse(code.contains(symbol), "\(file) must not reference \(symbol)")
            }
        }
    }

    /// The other half of the same point, stated positively so it cannot be read
    /// as an oversight: the vendor's name DOES appear on this screen, as copy,
    /// and it is the prototype's own sentence.
    func testTheOneVendorNameOnProfileIsCopyAndNotACallSite() throws {
        XCTAssertEqual(RedesignProfileScreen.Fixture.dataRows[3].value,
                       "Attested by you. Verified through Plaid.")
        let stripped = Self.codeOnlyNoStrings(
            try Self.sourceFile("Tithe/Screens/Redesign/ProfileScreen.swift"))
        XCTAssertFalse(stripped.contains("Plaid"),
                       "Plaid may appear in a string and nowhere else")
    }
}

// MARK: - AccountDeletionFailureAlertTests

/// FD-132, staged 2026-09-20 (not yet founder-ruled). `SettingsView`'s
/// `deleteAccount()` catch used to only log — the confirmation sheet closed
/// and the member assumed the account was gone. Pins the pure seam
/// `SettingsView.shouldShowDeletionFailedAlert(afterCatching:)` the catch
/// branch now calls, extracted so the decision is testable without driving
/// SwiftUI (legacy `SettingsView.swift`, not the redesign `ProfileScreen`
/// this file otherwise pins).
final class AccountDeletionFailureAlertTests: XCTestCase {

    private struct StubError: Error {}

    /// THE pin: every deletion failure shows the alert. The three-question
    /// test only requires the member's current state ("not deleted"), never
    /// the error's cause, so there is no error-type branching to test around.
    /// Amended by plan 2026-09-30-apple-token-revocation: the one exception is an
    /// Apple-step failure (a cancelled Apple sheet is silent; an Apple refusal gets
    /// P-167), pinned in `AppleTokenRevocationTests`. A non-Apple error, like this
    /// stub, still shows P-57.
    /// *** NAMED MUTANT (deletion-failure-alert-suppressed) — make
    ///     `shouldShowDeletionFailedAlert` return `false` unconditionally:
    ///     dies here. ***
    func test_deletionFailureAlwaysShowsTheFailureAlert() {
        XCTAssertTrue(SettingsView.shouldShowDeletionFailedAlert(afterCatching: StubError()),
                     "a member on bad Wi-Fi must be told the account was not deleted, not left assuming it was")
    }
}

// MARK: - AppleTokenRevocationTests

/// Guideline 5.1.1(v): an Apple member's tokens are revoked before the account is deleted
/// (plan 2026-09-30-apple-token-revocation). Pins the pure register that decides who carries
/// Apple and what each Apple-step failure means to the member. P-167 to P-170 FINAL
/// 2026-10-01 (addendum 51).
final class AppleTokenRevocationTests: XCTestCase {

    private struct StubError: Error {}

    private func failure(_ step: AppleRevocationFailure.Step, _ underlying: Error) -> AppleRevocationFailure {
        AppleRevocationFailure(step: step, underlying: underlying)
    }

    /// *** NAMED MUTANT (revoke-provider-id) — set `appleProviderID = "apple"`: dies here. ***
    func test_onlyAnAccountCarryingAppleIsRevoked() {
        XCTAssertEqual(AppleRevocationRegister.appleProviderID, AuthProviderID.apple.rawValue,
                       "the register's id is the SDK's own, never a guess")
        XCTAssertTrue(AppleRevocationRegister.carriesApple(providerIDs: ["apple.com"]))
        XCTAssertTrue(AppleRevocationRegister.carriesApple(providerIDs: ["password", "apple.com"]),
                      "an Apple account that later set a password still carries Apple")
        XCTAssertFalse(AppleRevocationRegister.carriesApple(providerIDs: ["password"]),
                       "an email-only member has no Apple token to revoke")
        XCTAssertFalse(AppleRevocationRegister.carriesApple(providerIDs: []))
    }

    func test_anEmptyOrMissingAuthorizationCodeIsNoCode() {
        XCTAssertNil(AppleRevocationRegister.authorizationCodeString(nil))
        XCTAssertNil(AppleRevocationRegister.authorizationCodeString(Data()))
        XCTAssertEqual(AppleRevocationRegister.authorizationCodeString(Data("c0de".utf8)), "c0de")
    }

    /// *** NAMED MUTANT (revoke-cancel-speaks) — return `.offerDeleteWithoutApple` for
    ///     `.canceled`: dies here. ***
    func test_aCancelledAppleSheetIsSilent() {
        XCTAssertEqual(AppleRevocationRegister.response(
            to: failure(.reauthorization, ASAuthorizationError(.canceled))), .silent)
    }

    /// *** NAMED MUTANT (revoke-offline-offers-delete) — drop the `NSURLErrorDomain` branch:
    ///     dies here. ***
    func test_aNetworkFailureIsNotDeletedTryAgain() {
        XCTAssertEqual(AppleRevocationRegister.response(to: failure(.revoke,
            NSError(domain: AuthErrorDomain, code: AuthErrorCode.networkError.rawValue))), .notDeleted)
        XCTAssertEqual(AppleRevocationRegister.response(to: failure(.sameAccountCheck,
            NSError(domain: NSURLErrorDomain, code: NSURLErrorNotConnectedToInternet))), .notDeleted)
    }

    func test_whenAppleCannotConfirmTheMemberMayStillDelete() {
        for f in [failure(.reauthorization, ASAuthorizationError(.unknown)),
                  failure(.incompleteCredential, ASAuthorizationError(.invalidResponse)),
                  failure(.sameAccountCheck, NSError(domain: AuthErrorDomain, code: AuthErrorCode.userMismatch.rawValue)),
                  failure(.revoke, NSError(domain: AuthErrorDomain, code: AuthErrorCode.invalidCredential.rawValue))] {
            XCTAssertEqual(AppleRevocationRegister.response(to: f), .offerDeleteWithoutApple,
                           "\(f.step): deletion is never held hostage to Apple (TN3194)")
        }
    }

    func test_anyOtherDeletionErrorKeepsTodaysAlert() {
        XCTAssertEqual(AppleRevocationRegister.response(to: StubError()), .notDeleted,
                       "the callable's own failures still read P-57 (FD-132)")
    }

    func test_theDeletionCopyIsPinned() {
        XCTAssertEqual(CopyBank.AccountDeletion.appleNotConfirmedTitle, "Apple did not confirm.")
        XCTAssertEqual(CopyBank.AccountDeletion.appleNotConfirmedMessage,
                       "Your account can still be deleted. Afterwards, remove Tithe from Sign in with Apple in your Apple Account settings.")
        XCTAssertEqual(CopyBank.AccountDeletion.deleteWithoutApple, "Delete anyway")
        XCTAssertEqual(CopyBank.AccountDeletion.appleWillConfirm, "Apple will ask you to confirm it is you.")
        for s in [CopyBank.AccountDeletion.appleNotConfirmedTitle, CopyBank.AccountDeletion.appleNotConfirmedMessage,
                  CopyBank.AccountDeletion.deleteWithoutApple, CopyBank.AccountDeletion.appleWillConfirm] {
            XCTAssertFalse(s.contains("\u{2014}") || s.contains("!"), "brand voice: no em dash, no exclamation")
        }
    }

    private func authCode() throws -> String {
        RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/AuthService.swift"))
    }

    /// Revoke needs the live user's ID token; the callable deletes that user
    /// (`backend/functions/index.js:1469-1474`). So the revoke must come first.
    /// *** NAMED MUTANT (revoke-after-delete) — move the revoke call below
    ///     `httpsCallable("deleteAccount")`: dies here. ***
    func test_theAppleTokenIsRevokedBeforeTheAccountIsDeleted() throws {
        let code = try authCode()
        guard let deletion = code.range(of: "func deleteAccount(revokingApple: Bool = true) async throws {"),
              let revoke = code.range(of: "try await revokeAppleTokenForDeletion()", range: deletion.upperBound..<code.endIndex),
              let callable = code.range(of: "httpsCallable(\"deleteAccount\")", range: deletion.upperBound..<code.endIndex) else {
            return XCTFail("deleteAccount must call revokeAppleTokenForDeletion and then the callable")
        }
        XCTAssertLessThan(revoke.lowerBound, callable.lowerBound)
        XCTAssertTrue(code.contains("if revokingApple && signedInWithApple {"),
                      "an email-only member, and Delete anyway, skip Apple")
    }

    /// FirebaseAuth 11.0.0 `Auth.swift:1437`: `revokeToken` never calls back without a current
    /// user, so the await would hang and "Deleting..." would never clear.
    /// *** NAMED MUTANT (revoke-without-user) — delete the `guard let user = Auth.auth().currentUser`
    ///     line: dies here. ***
    /// *** NAMED MUTANT (revoke-any-apple-id) — delete the `user.reauthenticate(with:` call:
    ///     dies here. ***
    func test_revokeRunsOnlyForTheSignedInSameAppleAccount() throws {
        let code = try authCode()
        guard let fn = code.range(of: "func revokeAppleTokenForDeletion() async throws {"),
              let guardUser = code.range(of: "guard let user = Auth.auth().currentUser", range: fn.upperBound..<code.endIndex),
              let reauth = code.range(of: "try await user.reauthenticate(with:", range: fn.upperBound..<code.endIndex),
              let revoke = code.range(of: "try await Auth.auth().revokeToken(withAuthorizationCode: authorizationCode)", range: fn.upperBound..<code.endIndex) else {
            return XCTFail("revokeAppleTokenForDeletion must guard the user, re-authenticate, then revoke")
        }
        XCTAssertLessThan(guardUser.lowerBound, reauth.lowerBound)
        XCTAssertLessThan(reauth.lowerBound, revoke.lowerBound)
        // Added 2026-09-30 (implementation deviation): the user is re-checked at the revoke
        // itself, after Apple's sheet, because the same hang applies if the session ended
        // while the sheet was up.
        // *** NAMED MUTANT (revoke-without-user-at-call) — delete the re-check: dies here. ***
        guard let recheck = code.range(of: "guard Auth.auth().currentUser != nil else",
                                       range: reauth.upperBound..<code.endIndex) else {
            return XCTFail("the user must be re-checked between the same-account check and the revoke")
        }
        XCTAssertLessThan(recheck.lowerBound, revoke.lowerBound)
    }

    /// Fix round 2026-09-30 (security review HIGH 1). FirebaseAuth 11.0.0 `User.swift:369-376`
    /// answers a uid mismatch with BOTH the result and `userMismatchError()`, and the async
    /// wrapper (`:436-438`) resumes with the result first, so the error never throws. The
    /// comparison is therefore the app's own, and this table holds it.
    func test_theReauthorizedAccountMustBeThisAccount() {
        let table: [(result: String, current: String, matches: Bool)] = [
            ("uid-a", "uid-a", true),
            ("uid-b", "uid-a", false),
            ("", "uid-a", false),
            ("uid-a", "", false),
            ("", "", false),
            ("UID-A", "uid-a", false),
        ]
        for row in table {
            XCTAssertEqual(AppleRevocationRegister.reauthMatchesCurrentUser(resultUID: row.result, currentUID: row.current),
                           row.matches, "\(row.result) against \(row.current)")
        }
    }

    /// *** NAMED MUTANT (revoke-ignores-mismatch) — delete the `reauthMatchesCurrentUser` guard:
    ///     dies here. ***
    func test_aDifferentAppleIDIsRefusedBeforeTheRevoke() throws {
        let code = try authCode()
        guard let fn = code.range(of: "func revokeAppleTokenForDeletion() async throws {"),
              let reauth = code.range(of: "reauthResult = try await user.reauthenticate(with:", range: fn.upperBound..<code.endIndex),
              let check = code.range(of: "guard AppleRevocationRegister.reauthMatchesCurrentUser(resultUID: reauthResult.user.uid, currentUID: user.uid) else {",
                                     range: reauth.upperBound..<code.endIndex),
              let mismatch = code.range(of: "throw AppleRevocationFailure(step: .sameAccountCheck,\n                                         underlying: NSError(domain: AuthErrorDomain, code: AuthErrorCode.userMismatch.rawValue))",
                                        range: check.upperBound..<code.endIndex),
              let revoke = code.range(of: "try await Auth.auth().revokeToken(withAuthorizationCode: authorizationCode)", range: fn.upperBound..<code.endIndex) else {
            return XCTFail("the re-authenticated uid must be compared, and a mismatch thrown, before the revoke")
        }
        XCTAssertLessThan(check.lowerBound, mismatch.lowerBound)
        XCTAssertLessThan(mismatch.lowerBound, revoke.lowerBound)
        XCTAssertEqual(AppleRevocationRegister.response(to: AppleRevocationFailure(step: .sameAccountCheck,
            underlying: NSError(domain: AuthErrorDomain, code: AuthErrorCode.userMismatch.rawValue))), .offerDeleteWithoutApple,
                       "a different Apple ID still maps to P-167, as the approved plan says")
    }

    /// Security review MEDIUM 4 (fix round 2026-09-30): Apple receives the SHA-256 of the nonce
    /// and Firebase receives the raw nonce it hashes to check Apple's token. Swapped, the
    /// same-account check would fail for every member, or a replayed token would pass.
    /// *** NAMED MUTANT (revoke-raw-nonce-to-apple) — pass `nonceHash: nonce`: dies here. ***
    func test_appleGetsTheNonceHashAndFirebaseTheRawNonce() throws {
        let code = try authCode()
        guard let fn = code.range(of: "func revokeAppleTokenForDeletion() async throws {"),
              let make = code.range(of: "let nonce = randomNonceString()", range: fn.upperBound..<code.endIndex),
              let apple = code.range(of: "try await reauthorizer.authorize(nonceHash: sha256(nonce))", range: make.upperBound..<code.endIndex),
              let firebase = code.range(of: "OAuthProvider.appleCredential(\n                withIDToken: idToken, rawNonce: nonce, fullName: nil)",
                                        range: apple.upperBound..<code.endIndex) else {
            return XCTFail("one nonce: its hash to Apple, the raw value to Firebase")
        }
        XCTAssertLessThan(apple.lowerBound, firebase.lowerBound)
        XCTAssertFalse(code.contains("authorize(nonceHash: nonce)"), "Apple never receives the raw nonce")
        XCTAssertFalse(code.contains("rawNonce: sha256("), "Firebase hashes the raw nonce itself")
    }

    /// Security review MEDIUM 5 (fix round 2026-09-30): no Apple step can fall through to the
    /// callable. Every refusal throws `AppleRevocationFailure`, so a swallowed error can never
    /// delete the account with the Apple grant still live. Seven throw sites: no user, the sheet,
    /// an incomplete credential, the same-account catch, the uid mismatch, no user at the revoke,
    /// the revoke. Adding a step means moving this count on purpose.
    /// *** NAMED MUTANT (revoke-catch-returns) — turn the revoke catch's throw into `return`:
    ///     dies here. ***
    func test_everyAppleStepFailureThrowsTheRevocationFailure() throws {
        let code = try authCode()
        guard let fn = code.range(of: "func revokeAppleTokenForDeletion() async throws {"),
              let end = code.range(of: "func deleteAccount(revokingApple: Bool = true) async throws {", range: fn.upperBound..<code.endIndex) else {
            return XCTFail("revokeAppleTokenForDeletion must sit directly above deleteAccount")
        }
        let body = String(code[fn.upperBound..<end.lowerBound])
        XCTAssertEqual(body.components(separatedBy: "throw AppleRevocationFailure(step:").count - 1, 7,
                       "every Apple-step failure throws AppleRevocationFailure")
        XCTAssertFalse(body.contains("return"), "no Apple step returns early; the only way out is a throw or the revoke")
        let catches = body.components(separatedBy: "} catch {").dropFirst()
        XCTAssertEqual(catches.count, 3, "the sheet, the same-account check and the revoke each catch")
        for (i, tail) in catches.enumerated() {
            let block = tail.components(separatedBy: "\n        }").first ?? ""
            XCTAssertTrue(block.contains("throw AppleRevocationFailure(step:"), "catch \(i) rethrows as AppleRevocationFailure")
        }
        XCTAssertTrue(body.contains("throw AppleRevocationFailure(step: .incompleteCredential, underlying: ASAuthorizationError(.invalidResponse))"),
                      "an Apple credential without its token or code is refused")
        XCTAssertTrue(body.contains("guard let identityData = credential.identityToken,"))
    }

    /// *** NAMED MUTANT (revoke-logs-the-code) — add `\(authorizationCode, privacy: .public)` to
    ///     a log line: dies here. ***
    /// Fix round 2026-09-30 (security review LOW 6): `\(error`, `\(identityData`, `\(user.email`
    /// and `print(` joined the denylist, and the deletion screen joined the scan. A whole error
    /// can carry an email or a token in its userInfo; the house form is domain and code.
    /// *** NAMED MUTANT (revoke-logs-the-error) — log the revoke catch's whole `\(error)`:
    ///     dies here. ***
    ///
    /// Five log lines predate this plan and interpolate a whole error with no privacy argument.
    /// os.Logger's default for an error or a string is `.auto`, which redacts a dynamic value in
    /// a release log, and none of the five runs on the Apple path. They are allowed by their EXACT
    /// text, so any change to one (a `privacy: .public`, say) puts it back under the denylist.
    /// The two SettingsView lines are the deletion and sign-out catches; the three AuthService
    /// lines are the SwiftData cleanup and the profile writes.
    private static let preExistingRedactedErrorLogs: Set<String> = [
        #"TitheLog.auth.error("Account deletion failed: \(error.localizedDescription)")"#,
        #"TitheLog.auth.error("Sign out failed: \(error.localizedDescription)")"#,
        #"TitheLog.auth.error("AuthService: SwiftData cleanup failed — \(error)")"#,
        #"TitheLog.auth.error("AuthService: SwiftData UserProfile upsert failed — \(error)")"#,
        #"TitheLog.auth.error("AuthService: Firestore profile write failed — \(error)")"#,
    ]

    func test_noAppleSecretOrPersonalValueIsEverLogged() throws {
        let scanned = try authCode() + RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Services/AppleTokenRevocation.swift"))
            + RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/SettingsView.swift"))
        let code = scanned.components(separatedBy: "\n")
            .filter { !Self.preExistingRedactedErrorLogs.contains($0.trimmingCharacters(in: .whitespaces)) }
            .joined(separator: "\n")
        for forbidden in ["\\(authorizationCode", "\\(idToken", "\\(nonce", "\\(credential", "\\(user.uid",
                          "\\(error", "\\(identityData", "\\(user.email", "print("] {
            XCTAssertFalse(code.contains(forbidden), "\(forbidden) must never reach a log line")
        }
        XCTAssertTrue(code.contains("request.nonce = nonceHash"), "Apple receives the hash, never the raw nonce")
    }

    /// The member who cancels Apple's sheet changed their mind: no "not deleted" alert.
    /// *** NAMED MUTANT (deletion-cancel-alerts) — make `shouldShowDeletionFailedAlert` return
    ///     `true` unconditionally again: dies here. ***
    func test_aCancelledAppleSheetDoesNotShowTheNotDeletedAlert() {
        XCTAssertFalse(SettingsView.shouldShowDeletionFailedAlert(afterCatching:
            AppleRevocationFailure(step: .reauthorization, underlying: ASAuthorizationError(.canceled))))
        XCTAssertTrue(SettingsView.shouldShowDeletionFailedAlert(afterCatching:
            AppleRevocationFailure(step: .revoke, underlying: NSError(domain: NSURLErrorDomain, code: NSURLErrorTimedOut))))
    }

    /// Security review MEDIUM 3 (fix round 2026-09-30): the catch's choice of alert is one pure
    /// seam, so each failure class is held by value, not by reading the catch.
    /// *** NAMED MUTANT (deletion-alert-bare-else) — turn the `else if` into a bare `else`:
    ///     dies here (a cancel would show P-167). ***
    func test_eachDeletionFailureChoosesItsOwnAlert() {
        XCTAssertNil(SettingsView.alertAfterDeletionFailure(
            AppleRevocationFailure(step: .reauthorization, underlying: ASAuthorizationError(.canceled))),
                     "a cancelled Apple sheet shows nothing")
        XCTAssertEqual(SettingsView.alertAfterDeletionFailure(
            AppleRevocationFailure(step: .revoke, underlying: NSError(domain: NSURLErrorDomain, code: NSURLErrorTimedOut))),
                       .notDeleted)
        XCTAssertEqual(SettingsView.alertAfterDeletionFailure(
            AppleRevocationFailure(step: .sameAccountCheck, underlying: NSError(domain: AuthErrorDomain, code: AuthErrorCode.networkError.rawValue))),
                       .notDeleted)
        for f in [AppleRevocationFailure(step: .reauthorization, underlying: ASAuthorizationError(.failed)),
                  AppleRevocationFailure(step: .incompleteCredential, underlying: ASAuthorizationError(.invalidResponse)),
                  AppleRevocationFailure(step: .sameAccountCheck, underlying: NSError(domain: AuthErrorDomain, code: AuthErrorCode.userMismatch.rawValue)),
                  AppleRevocationFailure(step: .revoke, underlying: NSError(domain: AuthErrorDomain, code: AuthErrorCode.invalidCredential.rawValue))] {
            XCTAssertEqual(SettingsView.alertAfterDeletionFailure(f), .appleNotConfirmed, "\(f.step)")
        }
        XCTAssertEqual(SettingsView.alertAfterDeletionFailure(StubError()), .notDeleted,
                       "the callable's own failure still reads P-57")
    }

    func test_theDeletionCatchShowsTheAlertTheSeamChose() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/SettingsView.swift"))
        XCTAssertTrue(code.contains("switch Self.alertAfterDeletionFailure(error) {"))
        XCTAssertTrue(code.contains("case .notDeleted: showDeletionFailedAlert = true"))
        XCTAssertTrue(code.contains("case .appleNotConfirmed: showAppleNotConfirmedAlert = true"))
        XCTAssertTrue(code.contains("case nil: break"))
    }

    /// Security review LOW 7 (fix round 2026-09-30): one deletion at a time. The screen marks
    /// itself busy before the Task starts, so a second tap in the same frame is refused, and the
    /// service refuses a second caller before any Apple sheet can open.
    /// *** NAMED MUTANT (deletion-double-tap) — delete the screen's `guard !isDeletingAccount`:
    ///     dies here. ***
    /// *** NAMED MUTANT (deletion-second-sheet) — delete the service's in-flight guard: dies here. ***
    func test_oneDeletionRunsAtATime() throws {
        let settings = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/SettingsView.swift"))
        XCTAssertTrue(settings.contains("""
            private func performAccountDeletion(revokingApple: Bool = true) {
                    guard !isDeletingAccount else { return }
                    isDeletingAccount = true
                    Task {
            """), "the screen is marked busy synchronously, before the Task, behind a guard")
        guard let task = settings.range(of: "guard !isDeletingAccount else { return }\n        isDeletingAccount = true\n        Task {"),
              let taskEnd = settings.range(of: "isDeletingAccount = false", range: task.upperBound..<settings.endIndex) else {
            return XCTFail("the Task clears the busy flag when it ends")
        }
        XCTAssertFalse(settings[task.upperBound..<taskEnd.lowerBound].contains("isDeletingAccount = true"),
                       "the busy flag is not set again inside the Task")

        let auth = try authCode()
        guard let fn = auth.range(of: "func deleteAccount(revokingApple: Bool = true) async throws {"),
              let inFlight = auth.range(of: "guard !isDeletionInFlight else { throw DeletionInFlight() }\n        isDeletionInFlight = true\n        defer { isDeletionInFlight = false }",
                                        range: fn.upperBound..<auth.endIndex),
              let revoke = auth.range(of: "try await revokeAppleTokenForDeletion()", range: fn.upperBound..<auth.endIndex) else {
            return XCTFail("deleteAccount refuses a second caller before Apple is asked")
        }
        XCTAssertLessThan(inFlight.lowerBound, revoke.lowerBound)
        XCTAssertNil(SettingsView.alertAfterDeletionFailure(AuthService.DeletionInFlight()),
                     "a refused second request never says the account was not deleted while the first may succeed")
    }

    /// Security review LOW 10 (fix round 2026-09-30): a second `authorize` on the same instance
    /// is refused before it touches the request, the controller or the first call's
    /// continuation, which would otherwise be overwritten and never resumed. A source scan,
    /// because calling `authorize` in a test would present Apple's real sheet.
    /// *** NAMED MUTANT (reauthorizer-overwrites) — delete the `continuation == nil` guard:
    ///     dies here. ***
    func test_aSecondAuthorizeNeverOverwritesTheFirst() throws {
        let raw = try RedesignSourceScan.sourceFile("Tithe/Services/AppleTokenRevocation.swift")
        let code = RedesignSourceScan.codeOnly(raw)
        guard let fn = code.range(of: "func authorize(nonceHash: String) async throws -> ASAuthorizationAppleIDCredential {"),
              let refuse = code.range(of: "guard continuation == nil else { throw AlreadyAuthorizing() }", range: fn.upperBound..<code.endIndex),
              let request = code.range(of: "ASAuthorizationAppleIDProvider().createRequest()", range: fn.upperBound..<code.endIndex),
              let store = code.range(of: "self.continuation = continuation", range: fn.upperBound..<code.endIndex) else {
            return XCTFail("authorize refuses a second call before building a request")
        }
        XCTAssertLessThan(refuse.lowerBound, request.lowerBound)
        XCTAssertLessThan(refuse.lowerBound, store.lowerBound)
        XCTAssertFalse(raw.contains("holds itself"),
                       "the caller's local keeps the reauthorizer alive; the controller's delegate is weak")
    }

    /// *** NAMED MUTANT (confirm-drops-apple-line) — return the base message for Apple members:
    ///     dies here. ***
    func test_theConfirmationTellsAnAppleMemberAppleWillAsk() {
        let base = "This will permanently delete your account, bank connections, session history, and all associated data. This cannot be undone."
        XCTAssertEqual(SettingsView.deletionConfirmationMessage(signedInWithApple: false), base,
                       "the existing FINAL message is unchanged for an email-only member")
        XCTAssertEqual(SettingsView.deletionConfirmationMessage(signedInWithApple: true),
                       base + " " + CopyBank.AccountDeletion.appleWillConfirm)
    }

    /// *** NAMED MUTANT (delete-anyway-reprompts) — make Delete anyway call
    ///     `performAccountDeletion()` with no argument: dies here. ***
    func test_deleteAnywayDeletesWithoutAskingAppleAgain() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/SettingsView.swift"))
        XCTAssertTrue(code.contains("Button(CopyBank.AccountDeletion.deleteWithoutApple, role: .destructive) {\n                        performAccountDeletion(revokingApple: false)"))
        XCTAssertTrue(code.contains(".alert(\n                    CopyBank.AccountDeletion.appleNotConfirmedTitle,"))
        XCTAssertTrue(code.contains("Text(CopyBank.AccountDeletion.appleNotConfirmedMessage)"))
    }
}

// MARK: - SettingsSeedPinTests

/// Apple token revocation fix round (2026-09-30). `-titheSeedSettingsDelete <node>` opens Settings
/// with the deletion dialog or P-167 already up, so the two states can be captured with no
/// signed-in user and no tap. Everything about it is DEBUG-only; these pins hold that, and hold
/// that the Release deletion path reads exactly what it read before.
final class SettingsSeedPinTests: XCTestCase {

    private func code(_ path: String) throws -> String {
        RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
    }

    func test_theSeedNamesOnlyItsTwoNodes() {
        XCTAssertEqual(SettingsSeed.nodes, ["deleteDialog", "deleteAppleAlert"])
        XCTAssertEqual(SettingsSeed.node(arguments: ["-titheSeedSettingsDelete", "deleteDialog"]), "deleteDialog")
        XCTAssertEqual(SettingsSeed.node(arguments: ["-titheSeedSettingsDelete", "deleteAppleAlert"]), "deleteAppleAlert")
        XCTAssertNil(SettingsSeed.node(arguments: ["-titheSeedSettingsDelete", "nope"]))
        XCTAssertNil(SettingsSeed.node(arguments: ["-titheSeedSettingsDelete"]))
        XCTAssertNil(SettingsSeed.node(arguments: []))
        XCTAssertTrue(SettingsSeed.forcesAppleMember(arguments: ["-titheSeedSettingsDelete", "deleteDialog"]))
        XCTAssertFalse(SettingsSeed.forcesAppleMember(arguments: []))
        XCTAssertEqual(TabSeed.profileTabIndex, 4, "TitheTabShell's fifth position")
    }

    func test_theSeedFileIsEntirelyDebugFenced() throws {
        let lines = try RedesignSourceScan.sourceFile("Tithe/Debug/SettingsSeed.swift")
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && !$0.hasPrefix("//") && !$0.hasPrefix("import ") }
        XCTAssertEqual(lines.first, "#if DEBUG")
        XCTAssertEqual(lines.last, "#endif")
    }

    /// The directive wraps the MODIFIER, never its body, so Release compiles no empty
    /// `.onAppear { }` (the house rule from `RedesignTabsFlowPinTests.test_theSeedHookIsCompiledOnlyInDebug`).
    /// *** NAMED MUTANT (settings-seed-in-release) — delete the `#if DEBUG` / `#endif` around the
    ///     SettingsView hook: dies here. ***
    func test_theSettingsHookIsADebugOnlyModifier() throws {
        let settings = try code("Tithe/Screens/SettingsView.swift")
        guard let body = settings.range(of: "switch SettingsSeed.node(arguments: ProcessInfo.processInfo.arguments) {") else {
            return XCTFail("the Settings hook was not found")
        }
        let before = settings[..<body.lowerBound]
        guard let hook = before.range(of: ".onAppear {", options: .backwards),
              let open = before[..<hook.lowerBound].range(of: "#if DEBUG", options: .backwards) else {
            return XCTFail("the Settings hook is not an onAppear under #if DEBUG")
        }
        XCTAssertFalse(before[open.upperBound..<hook.lowerBound].contains("#endif"),
                       "the #if DEBUG above the hook is already closed; the modifier compiles in Release")
        XCTAssertFalse(settings[hook.upperBound..<body.lowerBound].contains("#if"),
                       "the directive wraps the modifier, not its body")
        let tail = settings[body.upperBound...]
        XCTAssertTrue(tail.contains("case \"deleteDialog\"?: showDeleteConfirmation = true"))
        XCTAssertTrue(tail.contains("case \"deleteAppleAlert\"?: showAppleNotConfirmedAlert = true"))
    }

    /// Release reads `authService.signedInWithApple` for the dialog, exactly as before; the
    /// forced Apple member exists only in DEBUG, and only under the seed.
    func test_theReleaseDialogReadsTheRealAccount() throws {
        let settings = try code("Tithe/Screens/SettingsView.swift")
        XCTAssertTrue(settings.contains("Text(Self.deletionConfirmationMessage(signedInWithApple: showsAppleConfirmationLine))"))
        XCTAssertTrue(settings.contains("""
            private var showsAppleConfirmationLine: Bool {
                    #if DEBUG
                    if SettingsSeed.forcesAppleMember(arguments: ProcessInfo.processInfo.arguments) { return true }
                    #endif
                    return authService.signedInWithApple
                }
            """))
    }

    /// The seed never sends the Calendar status callable: Functions is not emulator-routed, and a
    /// capture must touch no network it does not need.
    func test_aSeededSettingsLaunchSkipsTheCalendarStatusCall() throws {
        let settings = try code("Tithe/Screens/SettingsView.swift")
        guard let task = settings.range(of: ".task {"),
              let skip = settings.range(of: "#if DEBUG\n"
                + "            if SettingsSeed.node(arguments: ProcessInfo.processInfo.arguments) != nil { return }\n"
                + "            #endif\n"
                + "            await googleCalendar.refreshStatus()", range: task.upperBound..<settings.endIndex) else {
            return XCTFail("the Calendar status task skips the call under the seed, DEBUG only")
        }
        XCTAssertTrue(settings[task.upperBound..<skip.lowerBound].allSatisfy(\.isWhitespace),
                      "the skip is the task's first statement")
        XCTAssertEqual(settings.components(separatedBy: "googleCalendar.refreshStatus()").count - 1, 1)
    }

    /// The seed reaches Settings by the same three bypasses `-titheSeedObligation` uses (the
    /// onboarding, sign-in and Screen Time gates) and selects the Profile tab. Every reference to
    /// `SettingsSeed` anywhere in the app sits in a DEBUG-only arm.
    func test_everySettingsSeedReferenceIsDebugOnly() throws {
        let app = try code("Tithe/TitheApp.swift")
        XCTAssertTrue(app.contains("|| SettingsSeed.node(arguments: ProcessInfo.processInfo.arguments) != nil"),
                      "the sign-in and paywall gates are bypassed under the seed")
        XCTAssertTrue(app.contains("if SettingsSeed.node(arguments: ProcessInfo.processInfo.arguments) != nil {\n                    selectedTab = TabSeed.profileTabIndex"))
        let files = ["Tithe/TitheApp.swift", "Tithe/OnboardingState.swift",
                     "Tithe/Services/FocusAuthorizationService.swift", "Tithe/Screens/SettingsView.swift"]
        var offenders: [String] = []
        for path in files {
            let lines = try RedesignSourceScan.sourceFile(path).components(separatedBy: "\n")
            var stack: [(isDebug: Bool, inDebugArm: Bool)] = []
            var references = 0
            for (i, raw) in lines.enumerated() {
                let l = raw.trimmingCharacters(in: .whitespaces)
                if l.hasPrefix("#if ") {
                    let isDebug = l == "#if DEBUG"
                    stack.append((isDebug, isDebug))
                } else if l.hasPrefix("#else"), let top = stack.last {
                    stack[stack.count - 1] = (top.isDebug, false)
                } else if l.hasPrefix("#endif") {
                    _ = stack.popLast()
                } else if !l.hasPrefix("//"), l.contains("SettingsSeed") {
                    references += 1
                    if !stack.contains(where: { $0.inDebugArm }) { offenders.append("\(path):\(i + 1)") }
                }
            }
            XCTAssertGreaterThan(references, 0, "sweep guard: \(path) reads the seed")
        }
        XCTAssertEqual(offenders, [], "SettingsSeed reached outside #if DEBUG")
    }
}
