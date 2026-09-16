import XCTest
@testable import Tithe
import SwiftUI
import UIKit

// MARK: - SettingsRecordPinTests
//
// Redesign Phase 10, second dispatch: `setHistory`, `setData`, `setDelete` —
// the last three screens of the program. `SettingsPinTests` holds the first
// dispatch and the two shared helpers; this class reuses them rather than
// re-declaring a third copy of the source scanner.
final class SettingsRecordPinTests: XCTestCase {

    private static func source(_ path: String) throws -> String {
        try SettingsPinTests.sourceFile(path)
    }
    private static func code(_ path: String) throws -> String {
        SettingsPinTests.codeOnly(try source(path))
    }
    private static func codeNoStrings(_ path: String) throws -> String {
        SettingsPinTests.codeOnlyNoStrings(try source(path))
    }
    private static let settingsFile = "Tithe/Screens/Redesign/SettingsScreens.swift"

    // MARK: - 1 · Router — the section, and the program, is complete

    func testTheLastThreeSettingsNodesResolve() {
        XCTAssertEqual(DebugScreenRouter.resolve("setHistory"), .setHistory)
        XCTAssertEqual(DebugScreenRouter.resolve("setData"), .setData)
        XCTAssertEqual(DebugScreenRouter.resolve("setDelete"), .setDelete)
    }

    /// All six of `Flow - Settings.dc.html`'s frames, and every one of them a
    /// distinct resolution. The failure mode a section-closing pin exists for
    /// is two nodes quietly resolving to the same screen.
    func testAllSixSettingsNodesResolveAndNoTwoResolveAlike() {
        let nodes = ["profile", "setLinked", "setPresets", "setHistory", "setData", "setDelete"]
        let resolutions = nodes.map { DebugScreenRouter.resolve($0) }
        for (node, resolution) in zip(nodes, resolutions) {
            if case .notYetRebuilt = resolution { XCTFail("\(node) is still a placeholder") }
        }
        for outer in 0..<resolutions.count {
            for inner in (outer + 1)..<resolutions.count {
                XCTAssertNotEqual(resolutions[outer], resolutions[inner],
                                  "\(nodes[outer]) and \(nodes[inner]) must not be the same screen")
            }
        }
    }

    // MARK: - 2 · setHistory (`Tithe Prototype.dc.html:1506-1516`)

    func testSetHistoryCopyIsVerbatim() {
        XCTAssertEqual(SettingsRecordScreen.headline(.setHistory), "History.")
        XCTAssertEqual(SettingsRecordScreen.cta(.setHistory), "Done")
        XCTAssertNil(SettingsRecordScreen.secondary(.setHistory))
        XCTAssertNil(SettingsRecordScreen.sub(.setHistory))
        XCTAssertNil(SettingsRecordScreen.footnote(.setHistory))

        let rows = SettingsRecordScreen.rows(.setHistory)
        XCTAssertEqual(rows.map(\.label), ["Deep work", "Morning routine", "Deep work", "Evening wind down"])
        XCTAssertEqual(rows.map(\.value), ["3h reclaimed", "1h 30m reclaimed", "38m reclaimed", "1h 30m reclaimed"])
        XCTAssertEqual(rows.map(\.note), ["Aug 25", "Aug 25", "Aug 24, stepped away", "Aug 23"])
    }

    /// THE BUG THIS PIN EXISTS FOR. `setHistory` carries "Deep work" twice with
    /// different values and notes, so a list keyed on the LABEL collapses them:
    /// the first build did exactly that and rendered row 1 again in row 3's
    /// place, at a diff of 1.00% that PASSED. Two assertions, deliberately: the
    /// labels are not unique (so label-keying is provably wrong), and the rows
    /// themselves are.
    func testSetHistoryRepeatsALabelSoTheListCannotBeKeyedOnIt() throws {
        let rows = SettingsRecordScreen.rows(.setHistory)
        XCTAssertEqual(Set(rows.map(\.label)).count, 3, "\"Deep work\" appears twice")
        XCTAssertEqual(Set(rows.map { "\($0.label)|\($0.value)|\($0.note)" }).count, rows.count,
                       "the four rows are distinct in content")
        XCTAssertEqual(Set(rows.map(\.id)).count, rows.count, "and distinct in identity")

        let body = try Self.code(Self.settingsFile)
        XCTAssertTrue(body.contains("ForEach(Self.rows(node)) { row in"))
        XCTAssertFalse(body.contains("id: \\.label"), "identity, never content")
    }

    /// "A session that ended early still reports what was reclaimed; the fact
    /// that it ended early is a note, not a verdict. Never 'incomplete', never
    /// 'failed'." (`10-settings.md`). The third row is that rule in the data.
    func testSetHistoryReportsAnEarlyExitAsANoteAndNeverAsAVerdict() {
        let rows = SettingsRecordScreen.rows(.setHistory)
        XCTAssertEqual(rows[2].note, "Aug 24, stepped away")
        XCTAssertEqual(rows[2].value, "38m reclaimed")
        for row in rows {
            for verdict in ["incomplete", "failed", "failure", "missed", "abandoned", "broken"] {
                XCTAssertFalse(row.value.lowercased().contains(verdict))
                XCTAssertFalse(row.note.lowercased().contains(verdict))
            }
            // Every row states what WAS reclaimed, including the short one.
            XCTAssertTrue(row.value.hasSuffix("reclaimed"))
        }
    }

    /// Dates read `Aug 25` (`10-settings.md`'s section acceptance), and
    /// durations keep the house format on this screen too.
    func testSetHistoryDatesAndDurationsUseTheHouseFormats() {
        for row in SettingsRecordScreen.rows(.setHistory) {
            XCTAssertTrue(row.note.hasPrefix("Aug "), "\(row.note) must read `Aug 25`")
            XCTAssertFalse(row.note.contains("/"), "no numeric date format")
            XCTAssertFalse(row.value.contains("min"))
            XCTAssertFalse(row.value.contains("."))
        }
    }

    // MARK: - 3 · setData (`Tithe Prototype.dc.html:1518-1529`)

    /// *(RE-CITED 2026-09-16 — copy test, Task 2, finding 46.)* This asserted
    /// `sub(.setData) == "What Tithe holds, and where it sits."`. The sub is CUT — it described
    /// the shape of the list the member was already looking at. The pin is re-cited as the pair
    /// the house pattern uses: the accessor answers nil for this node, and the sentence is absent
    /// from the screen's comment-stripped code. The headline and the four rows it described are
    /// asserted in this same function, so a future edit cannot cut them and leave this green.
    func testSetDataCopyIsVerbatim() throws {
        XCTAssertEqual(SettingsRecordScreen.headline(.setData), "Your data.")
        XCTAssertNil(SettingsRecordScreen.sub(.setData))
        let code = try Self.code(Self.settingsFile)
        XCTAssertFalse(code.contains("What Tithe holds, and where it sits."),
                       "the cut sentence is gone from the code, not merely unreturned")
        XCTAssertTrue(code.contains("static func sub(_ node: Node) -> String? {"),
                      "the sub slot is kept, so this absence pin has something to be absent from")
        XCTAssertEqual(SettingsRecordScreen.cta(.setData), "Export everything")
        XCTAssertEqual(SettingsRecordScreen.secondary(.setData), "Delete account")
        XCTAssertNil(SettingsRecordScreen.footnote(.setData))

        let rows = SettingsRecordScreen.rows(.setData)
        XCTAssertEqual(rows.map(\.label), [
            "App usage and shield activity", "Reclaimed time and history",
            "Bank connection", "Health activity",
        ])
        XCTAssertEqual(rows.map(\.value), ["On device", "Synced", "Read only", "On device"])
    }

    /// "This is the transparency surface. Each row states a location and a
    /// limit" (`10-settings.md`). Pinned as a shape, not a vibe: every row has
    /// a location word in its trailing value and a sentence in its note.
    func testEverySetDataRowStatesALocationAndALimit() {
        let locations = ["On device", "Synced", "Read only"]
        for row in SettingsRecordScreen.rows(.setData) {
            XCTAssertTrue(locations.contains(row.value), "\(row.value) is not a location")
            XCTAssertFalse(row.note.isEmpty, "\(row.label) states no limit")
        }
        XCTAssertEqual(SettingsRecordScreen.rows(.setData)[2].note,
                       "Balances and transfers in, nothing out")
    }

    /// EMBEDDED BREAK, asserted BOTH ways — the words with the break removed,
    /// and the literal with it in place. Same treatment `problem` established
    /// and Phases 8 and 9b repeated.
    func testSetDataHealthNoteCarriesTheReferencesOwnBreak() {
        let note = SettingsRecordScreen.rows(.setData)[3].note
        XCTAssertEqual(note, "Steps and workouts, read when a\nTithe is carried")
        XCTAssertEqual(note.replacingOccurrences(of: "\n", with: " "),
                       "Steps and workouts, read when a Tithe is carried")
        XCTAssertEqual(note.split(separator: "\n").count, 2)
    }

    /// `:1528` — `setData`'s secondary routes to `setDelete`, which is the only
    /// route into the destructive screen in this section.
    func testSetDataIsTheRouteIntoSetDelete() throws {
        XCTAssertEqual(SettingsRecordScreen.secondary(.setData), "Delete account")
        // And `setDelete`'s own secondary routes back out to `profile` (`:1537`).
        XCTAssertEqual(SettingsDeleteScreen.Copy.secondaryCTA, "Keep my account")
    }

    // MARK: - 4 · setDelete (`Tithe Prototype.dc.html:1531-1538`)

    func testSetDeleteCopyIsByteIdentical() {
        XCTAssertEqual(SettingsDeleteScreen.Copy.headline, "Delete your account.")
        XCTAssertEqual(SettingsDeleteScreen.Copy.sub,
                       "Your record, your schedule and your linked accounts are removed. "
                       + "Open Tithes are not cancelled by deleting.")
        XCTAssertEqual(SettingsDeleteScreen.Copy.footnote, "This cannot be undone.")
        XCTAssertEqual(SettingsDeleteScreen.Copy.primaryCTA, "Delete everything")
        XCTAssertEqual(SettingsDeleteScreen.Copy.secondaryCTA, "Keep my account")
        // Counsel-adjacent copy: no break was embedded and none may be.
        XCTAssertFalse(SettingsDeleteScreen.Copy.sub.contains("\n"))
    }

    /// `stmt` is TRUE for this node and this node alone in the section
    /// (`:764`: no block + a headline on a dark ground). So the headline is the
    /// 38pt statement rung, the sub takes the 1.5 line at the 30ch measure, the
    /// content is bottom-anchored, and the CTA block has no top padding.
    func testSetDeleteIsTheOneStatementScreenInTheSection() throws {
        let body = try Self.code(Self.settingsFile)
        XCTAssertTrue(body.contains("TitheTypography.statementHeadline"))
        XCTAssertTrue(body.contains(".titheLineBox(.subLargeStatement)"))
        XCTAssertTrue(body.contains("TitheSubMeasure.statement"))
        XCTAssertTrue(body.contains("justify: .bottom"))
        XCTAssertEqual(SettingsDeleteScreen.Metrics.headGap, 16)      // stmt -> 16, not 11
        XCTAssertNotEqual(SettingsDeleteScreen.Metrics.headGap,
                          SettingsRecordScreen.Metrics.headGap)
    }

    func testSetDeleteRowOverridesMatchTheMarkup() {
        XCTAssertEqual(SettingsDeleteScreen.Metrics.contentTop, 291)  // `:1532`
        XCTAssertEqual(SettingsDeleteScreen.Metrics.contentGap, 14)   // `gap: '14px'`
        XCTAssertEqual(SettingsDeleteScreen.Metrics.ctaBlockGap, 8)
    }

    /// THE FILL IS ROUGE AND THE INK IS PAPER — `:1537`'s own
    /// `ctaBg: '#D32929', ctaInk: '#FAF8F0'`, which `reference/setDelete.png`
    /// shows and `10-settings.md` states in words. 02-TOKENS §5's Destructive
    /// row says the opposite (clear fill, rouge INK); the markup wins
    /// (07-DECISIONS §1) and the table is the reported divergence. Pinned as a
    /// pair so neither half can drift back to the table.
    func testSetDeleteDrawsARougeFillWithPaperInkNotTheTokenTablesRougeInk() throws {
        let body = try Self.code(Self.settingsFile)
        XCTAssertTrue(body.contains("baseFill: TitheColors.rouge"))
        XCTAssertTrue(body.contains("labelInk: TitheColors.paper"))
        // The §5 Destructive style — clear fill, rouge ink — must NOT be used.
        XCTAssertFalse(body.contains("style: .destructive"))

        func hex(_ color: Color) -> String {
            let ui = UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            ui.getRed(&r, green: &g, blue: &b, alpha: &a)
            func byte(_ v: CGFloat) -> Int { Int((min(max(v, 0), 1) * 255).rounded()) }
            return String(format: "#%02X%02X%02X", byte(r), byte(g), byte(b))
        }
        XCTAssertEqual(hex(TitheColors.rouge), "#D32929")
        XCTAssertEqual(hex(TitheColors.paper), "#FAF8F0")
    }

    /// "Rouge appears only on `setDelete`'s primary CTA" (`10-settings.md`'s
    /// section acceptance). Scanned across BOTH Phase 10 files, so a later red
    /// treatment anywhere in Settings fails here.
    func testRougeAppearsNowhereElseInTheSettingsSection() throws {
        let settings = try Self.code(Self.settingsFile)
        let profile = try Self.code("Tithe/Screens/Redesign/ProfileScreen.swift")
        XCTAssertEqual(settings.components(separatedBy: "TitheColors.rouge").count - 1, 1,
                       "exactly one rouge reference, and it is the delete pill")
        for red in ["rouge", "rougeWarm", "rougeDark", "Color.red", ".red"] {
            XCTAssertFalse(profile.contains(red), "profile must carry no red at all")
        }
        XCTAssertFalse(settings.contains("rougeWarm"))
        XCTAssertFalse(settings.contains("rougeDark"))
    }

    /// The hold, both halves. CLAUDE.md's animation rules: "Hold-to-confirm
    /// gestures run 900ms with a progress fill (step-away and destructive
    /// actions)", and 03-PRIMITIVES §2's "early release cancels".
    func testSetDeleteHoldRunsNineHundredMillisecondsWithAProgressFill() throws {
        XCTAssertEqual(TitheHoldButton.Metrics.holdDuration, 0.9, accuracy: 0.0001)
        XCTAssertEqual(TitheHoldButton.Metrics.releaseDrainDuration, 0.2, accuracy: 0.0001)
        let body = try Self.code(Self.settingsFile)
        XCTAssertTrue(body.contains("TitheHoldButton("), "the destructive CTA is a hold, not a tap")
        XCTAssertTrue(body.contains("fillColor: TitheColors.paper"), "the sweep is the node's own ink")
        // "do not add a second confirmation dialog on top of the hold."
        XCTAssertFalse(body.contains(".alert("))
        XCTAssertFalse(body.contains(".confirmationDialog("))
    }

    /// Early release cancels cleanly, and completion fires exactly once —
    /// driven through the primitive's own pure state machine rather than a live
    /// gesture, which is what it was extracted for.
    func testEarlyReleaseCancelsAndCompletionFiresExactlyOnce() {
        var state = TitheHoldButton.HoldState()
        // Early release: begin, release before the deadline, nothing completes.
        state.begin()
        XCTAssertTrue(state.isHolding)
        state.release()
        XCTAssertFalse(state.isHolding)
        XCTAssertFalse(state.complete(), "a released hold must not complete")

        // A full hold completes once and only once.
        state.begin()
        XCTAssertTrue(state.complete())
        XCTAssertFalse(state.complete(), "completion fires exactly once per hold")

        // And a fresh hold after a completed one starts clean.
        state.release()
        state.begin()
        XCTAssertTrue(state.complete())
    }

    /// `baseFill` defaults to `.clear`, so every pre-Phase-10 hold button is
    /// unchanged by the parameter this dispatch added. The same "adding the
    /// parameter moved nothing" pin Task 0(b)'s `borderAlpha` carries.
    func testTheHoldButtonsNewBaseFillDefaultsToClearSoNoExistingCallSiteMoves() throws {
        let primitive = try Self.code("Tithe/Components/Redesign/TitheHoldButton.swift")
        XCTAssertTrue(primitive.contains("var baseFill: Color = .clear"))
        XCTAssertTrue(primitive.contains("baseFill: Color = .clear"))
        XCTAssertTrue(primitive.contains(".fill(baseFill)"))
        XCTAssertEqual(TitheHoldButton.Metrics.defaultFillOpacity, 0.22, accuracy: 0.0001)
    }

    // MARK: - 5 · Voice law over the second dispatch's strings

    func testTheSecondDispatchCopyCarriesNoBannedWordAndNoWindow() {
        var strings: [String] = [
            SettingsDeleteScreen.Copy.headline,
            SettingsDeleteScreen.Copy.sub,
            SettingsDeleteScreen.Copy.footnote,
            SettingsDeleteScreen.Copy.primaryCTA,
            SettingsDeleteScreen.Copy.secondaryCTA,
        ]
        for node in [SettingsRecordScreen.Node.setHistory, .setData] {
            strings.append(SettingsRecordScreen.headline(node))
            strings.append(SettingsRecordScreen.cta(node))
            if let sub = SettingsRecordScreen.sub(node) { strings.append(sub) }
            if let secondary = SettingsRecordScreen.secondary(node) { strings.append(secondary) }
            strings += SettingsRecordScreen.rows(node).flatMap { [$0.label, $0.value, $0.note] }
        }

        let banned = ["failure", "punishment", "streak", "discipline", "guilt", "owed", "window"]
        for string in strings {
            let lowered = string.lowercased()
            for word in banned {
                XCTAssertFalse(lowered.contains(word), "\"\(string)\" contains \"\(word)\"")
            }
            XCTAssertFalse(string.contains("\u{2014}"), "\"\(string)\" contains an em dash")
            XCTAssertFalse(string.contains("!"))
            XCTAssertFalse(string.contains("\u{00B7}"))
        }
    }

    /// A destructive screen is where scolding would creep in. It does not:
    /// the copy states what happens and what does not, and nothing warns,
    /// pleads or judges.
    func testSetDeleteStatesTheConsequenceWithoutScoldingOrPleading() {
        let all = [SettingsDeleteScreen.Copy.headline, SettingsDeleteScreen.Copy.sub,
                   SettingsDeleteScreen.Copy.footnote, SettingsDeleteScreen.Copy.primaryCTA,
                   SettingsDeleteScreen.Copy.secondaryCTA].joined(separator: " ").lowercased()
        for plea in ["are you sure", "warning", "careful", "danger", "please", "don't", "regret"] {
            XCTAssertFalse(all.contains(plea), "the delete screen must not say \"\(plea)\"")
        }
        // It DOES say the two things it must.
        XCTAssertTrue(SettingsDeleteScreen.Copy.footnote.contains("cannot be undone"))
        XCTAssertTrue(SettingsDeleteScreen.Copy.sub.contains("Open Tithes are not cancelled"))
    }

    // MARK: - 6 · Boundary — the one that matters most in this section

    /// `setData` exports and `setDelete` deletes, in the shipped app, through
    /// engines this program is forbidden to touch. Neither view may reference
    /// one. String literals are stripped first, for the reason
    /// `SettingsPinTests.codeOnlyNoStrings` documents.
    func testNeitherDestructiveScreenReachesAnEngineOrAService() throws {
        let forbidden = [
            "AccountDeletionService", "DataExportService", "DeleteAccount", "ExportService",
            "KeychainService", "Firestore", "Dwolla", "Plaid", "StoreKit", "SessionEngine",
            "ShieldService", "SettlementService", "Auth.auth", "UserDefaults",
            "@StateObject", "@EnvironmentObject", "URLSession", "FileManager",
        ]
        for file in [Self.settingsFile, "Tithe/Screens/Redesign/ProfileScreen.swift"] {
            let stripped = try Self.codeNoStrings(file)
            for symbol in forbidden {
                XCTAssertFalse(stripped.contains(symbol), "\(file) must not reference \(symbol)")
            }
        }
    }

    /// And the actions really are inert closures with no default behaviour —
    /// a `setDelete` whose `deleteAction` defaulted to anything but `{}` would
    /// be a router screen that deletes.
    func testTheDestructiveActionsDefaultToNoOps() throws {
        let body = try Self.code(Self.settingsFile)
        XCTAssertTrue(body.contains("var deleteAction: () -> Void = {}"))
        XCTAssertTrue(body.contains("var keepAction: () -> Void = {}"))
        XCTAssertTrue(body.contains("var primaryAction: () -> Void = {}"))
        XCTAssertTrue(body.contains("var secondaryAction: () -> Void = {}"))
    }
}
