import XCTest
@testable import Tithe

// MARK: - ShieldCopyTests
//
// Fix plan A (2026-09-15), Task 4 (gap-audit rows A14, A15; ruling A-7). Two halves:
//
//  1. Pure tests over `ShieldCopy.subtitle(isActive:isFitness:progress:target:unit:secondary:)`.
//     The OS shield is the most-repeated screen in the product and the only one the member
//     cannot refresh, so the one live figure it draws has to be a claim about a session that is
//     actually running. Before this task the fitness variant was keyed on the tithe METHOD
//     alone — a key `SessionService` writes on start and never clears on end — and the figures
//     were read with `double(forKey:)`, which cannot tell an absent key from a real zero. A
//     scheduled window with no session therefore drew "0 / 0 steps" under a title that says
//     "In session".
//
//  2. Source-scan pins over the two extension files. Neither is a member of the test target
//     (`ShieldConfigExtension` compiles `ShieldConfigurationProvider.swift`, `AppGroup.swift`
//     and `ShieldCopy.swift`; `ShieldActionExtension` compiles only its own file and
//     `ManagedSettingsStore+Tithe.swift`), so they are scanned by path, house convention. Every
//     scan strips `//` comments first — a pin a doc comment can satisfy proves nothing.
//
// The OS shield has no fixture route and cannot be walked on the simulator without a real
// blocked-app session, so these pins plus the pure tests are the whole of the verification.
final class ShieldCopyTests: XCTestCase {

    // MARK: - Source scanning

    private static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw NSError(domain: "ShieldCopyTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "repo root not found"])
    }

    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }

    private func code(_ path: String) throws -> String {
        Self.codeOnly(try Self.sourceFile(path))
    }

    /// The body between `start` and the next `end`, so a pin can assert a CALL SITE rather than
    /// a token the declaration alone also satisfies (R-3-F3).
    private func body(of source: String, from start: String, to end: String) throws -> String {
        guard let open = source.range(of: start) else {
            throw NSError(domain: "ShieldCopyTests", code: 2, userInfo: [NSLocalizedDescriptionKey: "anchor not found: \(start)"])
        }
        let tail = source[open.upperBound...]
        guard let close = tail.range(of: end) else {
            throw NSError(domain: "ShieldCopyTests", code: 3, userInfo: [NSLocalizedDescriptionKey: "closing anchor not found: \(end)"])
        }
        return String(tail[..<close.lowerBound])
    }

    private static let provider = "ShieldConfigExtension/ShieldConfigurationProvider.swift"
    private static let action = "ShieldActionExtension/ShieldActionExtension.swift"

    // MARK: - 0 · The pure subtitle (ruling A-7)

    /// The most-repeated screen in the product must not say a session is running when none is.
    /// `tithe.session.titheMMethod` survives session end (SessionService.clearActiveSession()
    /// and purgeStaleSessionState() both omit it, while both clear `sessionIsActive`), so the
    /// method key alone can be true long after the session it described.
    ///
    /// Mutant: drop the `isActive` guard in `ShieldCopy.subtitle` — this fails.
    func test_subtitleIsStandardWhenNoSessionIsActive() {
        XCTAssertEqual(ShieldCopy.subtitle(isActive: false, isFitness: true, progress: 120, target: 200, unit: "steps", secondary: nil), ShieldCopy.standardSubtitle)
    }

    /// Absent keys and a zero target are the same sentence: there is no figure to show. The old
    /// provider read `double(forKey:)`, so both cases composed "0 / 0 steps".
    ///
    /// Mutant: drop the `target > 0` guard in `ShieldCopy.progressLine` — this fails.
    func test_subtitleIsStandardWhenTheFitnessKeysAreAbsentOrZero() {
        XCTAssertEqual(ShieldCopy.subtitle(isActive: true, isFitness: true, progress: 0, target: 0, unit: "steps", secondary: nil), ShieldCopy.standardSubtitle)
        XCTAssertEqual(ShieldCopy.subtitle(isActive: true, isFitness: true, progress: nil, target: nil, unit: "steps", secondary: nil), ShieldCopy.standardSubtitle)
    }

    /// The one case that earns the figure: a live wellbeing session with real keys.
    ///
    /// Mutant added in the whole-plan fix wave (ruling R-4-1 / W-5, 2026-09-16): this was the one
    /// test in the file with no named mutant, so nothing showed it could fail.
    ///
    /// *** NAMED MUTANT (w5-progress-format) — close `ShieldCopy.progressLine`'s separator
    /// ("\(Int(progress)) / \(Int(target)) \(unit)" -> "\(Int(progress))/\(Int(target)) \(unit)"):
    /// dies here. It is the format, not the guards, that this test is the only reader of. ***
    func test_subtitleShowsFitnessProgressOnlyForALiveWellbeingSession() {
        XCTAssertEqual(ShieldCopy.subtitle(isActive: true, isFitness: true, progress: 120, target: 200, unit: "steps", secondary: nil), "120 / 200 steps. \(ShieldCopy.standardSubtitle)")
    }

    /// A live session on one of the other two paths has no figure to show at all — the shield
    /// never shows dollars, and the money paths carry no native unit here.
    ///
    /// Mutant: drop the `isFitness` guard — this fails.
    func test_subtitleIsStandardForALiveSessionThatIsNotWellbeing() {
        XCTAssertEqual(ShieldCopy.subtitle(isActive: true, isFitness: false, progress: 120, target: 200, unit: "steps", secondary: nil), ShieldCopy.standardSubtitle)
    }

    /// R-O's fourth test. The compound goal's second metric rides through unchanged into the
    /// shipped `fitnessSubtitle` wording ("… and …"), so both targets a member must clear are
    /// on the shield.
    func test_subtitleCarriesTheSecondaryGoalLineForACompoundSession() {
        XCTAssertEqual(
            ShieldCopy.subtitle(isActive: true, isFitness: true, progress: 120, target: 200, unit: "steps", secondary: "15 / 30 minutes"),
            "120 / 200 steps and 15 / 30 minutes. \(ShieldCopy.standardSubtitle)"
        )
        // …and a secondary the App Group cannot honestly supply is simply absent, never
        // "0 / 0 minutes": the provider composes it through the same `progressLine`.
        XCTAssertNil(ShieldCopy.progressLine(progress: nil, target: nil, unit: "minutes"))
        XCTAssertNil(ShieldCopy.progressLine(progress: 12, target: 0, unit: "minutes"))
        XCTAssertEqual(ShieldCopy.progressLine(progress: 15, target: 30, unit: "minutes"), "15 / 30 minutes")
    }

    // MARK: - 1 · The provider composes through ShieldCopy, gated on the live-session flag

    /// A14, ruling A-7. The composition moved OUT of the extension (which has no test host) and
    /// into `ShieldCopy.subtitle`, and the factory passes the engine's own live flag as
    /// `isActive:`. Pinned at the CALL SITE — `makeShieldConfiguration()`'s body — because the
    /// file-level token would be satisfied by a stray mention anywhere in the file.
    ///
    /// Mutant: pass `isActive: true` (or delete the argument's read) — this fails.
    func testProviderComposesTheSubtitleThroughShieldCopyGatedOnTheLiveSessionFlag() throws {
        let source = try code(Self.provider)
        let factory = try body(of: source, from: "private func makeShieldConfiguration()", to: "return ShieldConfiguration(")

        XCTAssertTrue(factory.contains("ShieldCopy.subtitle("),
                      "makeShieldConfiguration() must compose its subtitle through ShieldCopy.subtitle (ruling A-7)")
        XCTAssertTrue(factory.contains("isActive: isSessionActive"),
                      "the factory must pass the live-session read as isActive: — the fitness variant is a claim about a running session")
        XCTAssertTrue(factory.contains("isFitness: isFitness"),
                      "the factory must pass the wellbeing-method read as isFitness:")
        XCTAssertFalse(source.contains("isFitness ? "),
                       "the old ternary (method key alone decides the variant) must be gone — that is row A14")
    }

    /// A14, hop one of two. The live flag is read from the App Group under the session engine's
    /// own key. `AppGroup.swift` IS compiled into ShieldConfigExtension (verified in
    /// project.pbxproj's FFF20002 Sources phase), so the constant is used rather than a literal.
    ///
    /// Mutant: read `blockingConfirmed` instead — this fails.
    func testProviderReadsTheSessionActiveKeyForTheLiveFlag() throws {
        let source = try code(Self.provider)
        let reader = try body(of: source, from: "private var isSessionActive: Bool {", to: "}")

        XCTAssertTrue(reader.contains("AppGroup.Keys.sessionIsActive"),
                      "isSessionActive must read AppGroup.Keys.sessionIsActive")
        XCTAssertTrue(reader.contains("bool(forKey:"),
                      "the live flag is a Bool — absent reads false, which is the honest default")
    }

    /// A14, hop two of two (R-3-F3: a value crossing two hops is pinned at both). The constant
    /// the provider names still spells the string `SessionService` writes; a rename on either
    /// side without the other silently re-opens the false-session state.
    ///
    /// Mutant: change the constant's literal — this fails.
    func testTheSessionActiveKeyStillSpellsTheSharedString() {
        XCTAssertEqual(AppGroup.Keys.sessionIsActive, "tithe.session.isActive",
                       "the shield's live gate and the session engine must name the same App Group key")
    }

    /// A14's second half. `double(forKey:)` returns 0 for an absent key, which is how the shield
    /// composed "0 / 0 steps" for a member who had no goal at all. The figures are read as
    /// optional objects so `ShieldCopy.subtitle` can tell absent from zero.
    ///
    /// Mutant: read `double(forKey:)` again — this fails.
    func testProviderReadsTheFitnessFiguresAsOptionalsNotZeroDefaultedDoubles() throws {
        let source = try code(Self.provider)
        let reader = try body(of: source, from: "private func fitnessValue(", to: "}")

        XCTAssertTrue(reader.contains("object(forKey:") && reader.contains("as? Double"),
                      "the fitness figures must be read as object(forKey:) as? Double — absent must stay distinguishable from zero")
        XCTAssertFalse(source.contains("double(forKey:"),
                       "no zero-defaulting double(forKey:) read may remain in the provider (row A14)")

        let factory = try body(of: source, from: "private func makeShieldConfiguration()", to: "return ShieldConfiguration(")
        XCTAssertTrue(factory.contains("progress: fitnessValue(AppGroup.Keys.fitnessGoalCurrent)"),
                      "the primary current figure reaches ShieldCopy.subtitle as an optional")
        XCTAssertTrue(factory.contains("target: fitnessValue(AppGroup.Keys.fitnessGoalTarget)"),
                      "the primary target figure reaches ShieldCopy.subtitle as an optional")
    }

    // MARK: - 1b · The shield a no session owns (P-44, P-45 — shield way out, Task 4)
    //
    // REWRITTEN 2026-09-18. This test used to be `testTheShieldTitleIsUnchanged`, and it pinned
    // the defect: the shield said "In session" over a schedule window with no session, because
    // R-P had no final string to offer instead. P-44 and P-45 are now final (founder, 2026-09-18,
    // "strings approved as proposed"), so the pin is the RULE that chooses between the two titles.

    /// Both titles, and the rule. A shield nobody is in session for says what it is, and today's
    /// copy stands everywhere else (ruling R-SH12).
    ///
    /// *** NAMED MUTANTS (s4-title-always-session, s4-foreign-during-session) — die here. ***
    func testTheShieldTitlePinsBothStatesAndTheRuleThatChoosesThem() throws {
        XCTAssertEqual(ShieldCopy.title, "In session")
        XCTAssertEqual(ShieldCopy.foreignTitle, "Reclaiming", "P-44, final 2026-09-18")

        XCTAssertEqual(ShieldCopy.title(isActive: false, ownerIsForeign: true), ShieldCopy.foreignTitle,
                       "no live session and a schedule or calendar owner is the one state P-44 describes")
        XCTAssertEqual(ShieldCopy.title(isActive: true, ownerIsForeign: true), ShieldCopy.title,
                       "a live session on top of a schedule's shield keeps today's copy — the flag decides first")
        XCTAssertEqual(ShieldCopy.title(isActive: false, ownerIsForeign: false), ShieldCopy.title,
                       "an absent or session-owned owner is the Fitness earn-back lock's shape; it is not reclaiming")
        XCTAssertEqual(ShieldCopy.title(isActive: true, ownerIsForeign: false), ShieldCopy.title)

        let source = try code(Self.provider)
        XCTAssertTrue(source.contains("text: ShieldCopy.title(isActive:"),
                      "the provider draws the title through the pure rule — it composes no title of its own")
        XCTAssertFalse(source.contains("\"In session\"") || source.contains("\"Reclaiming\""),
                       "no title literal may live in the extension: the copy register's rows point at ShieldCopy")
    }

    /// P-48, FINAL 2026-09-19 (founder: "P-48 yes"). The line says when the shield lifts and nothing
    /// else: since FD-119 "end early" costs the member's Tithe, and under fifteen minutes it does
    /// not exist, so no sentence naming Tithe as the way out is true in every case.
    /// Replaces `testTheForeignSubtitleNamesTheEndAndTheWayOut` in this slot; that test's
    /// `s4-no-way-out` mutant (the tail it pinned no longer exists) retires with it.
    /// *** NAMED MUTANT (p48-promise-returns) — restore the "Open Tithe to end early." tail: dies here. ***
    func test_theForeignLineNamesOnlyWhenItLifts() {
        XCTAssertEqual(ShieldCopy.foreignSubtitle(endsAt: "2:00 PM"), "Until 2:00 PM.")
        XCTAssertNil(ShieldCopy.foreignSubtitle(endsAt: nil), "with no end to name there is nothing true to add; the title stands alone")
    }

    /// *** NAMED MUTANT (p48-tithe-named) — any foreign line that mentions Tithe or ending: dies here. ***
    func test_noForeignLinePromisesAnExit() {
        for endsAt in ["2:00 PM", "14:00", nil] as [String?] {
            let line = ShieldCopy.foreignSubtitle(endsAt: endsAt) ?? ""
            XCTAssertFalse(line.localizedCaseInsensitiveContains("open tithe"), line)
            XCTAssertFalse(line.localizedCaseInsensitiveContains("end early"), line)
        }
    }

    /// Ruling R-SH12, the narrow gate. Only an owner the OS shield can actually speak for gets the
    /// new copy. An ABSENT owner is the Fitness earn-back lock's own shape — the flag is false by
    /// design and the shield is a consequence in progress — and "Open Tithe to end early." would
    /// misdescribe it.
    ///
    /// *** NAMED MUTANT (s4-foreign-when-ownerless) — treat a nil owner as foreign: dies here. ***
    func testOnlyAScheduleOrCalendarOwnerGetsTheNoSessionCopy() {
        XCTAssertTrue(ShieldCopy.ownerIsForeign("\(AppGroup.Keys.schedulePrefix)7F1E-AAAA"))
        XCTAssertTrue(ShieldCopy.ownerIsForeign("\(ShieldCopy.calendarOwnerPrefix)1790000000.EVENT"))
        XCTAssertFalse(ShieldCopy.ownerIsForeign(nil), "no owner is not a foreign owner — it is unknown")
        XCTAssertFalse(ShieldCopy.ownerIsForeign("tithe.focus.session"), "the session's own shield keeps today's copy")

        // …and the subtitle follows the same gate: an ownerless shield with the flag down still
        // reads the shipped line, not the way out.
        XCTAssertEqual(
            ShieldCopy.subtitle(isActive: false, ownerIsForeign: ShieldCopy.ownerIsForeign(nil), endsAt: nil,
                                isFitness: false, progress: nil, target: nil, unit: "steps", secondary: nil),
            ShieldCopy.standardSubtitle)
        XCTAssertEqual(
            ShieldCopy.subtitle(isActive: false, ownerIsForeign: true, endsAt: "2:00 PM",
                                isFitness: false, progress: nil, target: nil, unit: "steps", secondary: nil),
            "Until 2:00 PM.")
        XCTAssertEqual(
            ShieldCopy.subtitle(isActive: true, ownerIsForeign: true, endsAt: "2:00 PM",
                                isFitness: true, progress: 120, target: 200, unit: "steps", secondary: nil),
            "120 / 200 steps. \(ShieldCopy.standardSubtitle)",
            "a live session's shield is described by the session, whoever raised it first")
    }

    /// The time is the member's own: their locale's clock, their zone. The 12/24-hour split is the
    /// formatter's, never ours — P-45's "2:00 PM" is the template, and what a 24-hour member reads
    /// is "Until 14:00.".
    func testTheEndTimeIsWrittenInTheMembersOwnClock() {
        var calendar = Calendar(identifier: .gregorian)
        let zone = TimeZone(identifier: "America/New_York")!
        calendar.timeZone = zone
        let twoPM = calendar.date(from: DateComponents(year: 2026, month: 9, day: 18, hour: 14, minute: 0))!

        let us = ShieldCopy.endsAtText(twoPM, locale: Locale(identifier: "en_US"), timeZone: zone)
        XCTAssertEqual(us, "2:00\u{202F}PM",
                       "en_US: iOS separates the time from the day period with a NARROW NO-BREAK SPACE (U+202F)")
        XCTAssertEqual(ShieldCopy.foreignSubtitle(endsAt: us), "Until 2:00\u{202F}PM.")

        XCTAssertEqual(ShieldCopy.endsAtText(twoPM, locale: Locale(identifier: "en_GB"), timeZone: zone), "14:00",
                       "a 24-hour member is never shown a 12-hour clock")
    }

    /// The calendar owner prefix is a LITERAL in `ShieldCopy` because the extension compiles
    /// neither `CalendarService` (app-target-only, and a whole service in a 5MB-budget extension)
    /// nor `ManagedSettingsStore+Tithe.swift` (the monitor extension's file). Both other spellings
    /// are pinned to it here: a drift on any side makes a calendar shield read as session-owned
    /// and the member loses the way out again.
    func testTheCalendarOwnerPrefixStillSpellsTheSharedString() {
        XCTAssertEqual(ShieldCopy.calendarOwnerPrefix, CalendarService.startActivityPrefix)
        XCTAssertEqual(ShieldCopy.calendarOwnerPrefix, ShieldIntervalArbitration.calendarPrefix)
        XCTAssertEqual(AppGroup.Keys.schedulePrefix, "tithe.schedule.",
                       "the other half of the same gate, shared through AppGroup.swift")
    }

    /// The provider's side of Task 4: it READS the owner key and hands both lines to the pure
    /// functions. Pinned at the factory body, because a file-level token would be satisfied by the
    /// reader property alone.
    ///
    /// Mutant: compose the title in the extension, or stop reading the owner — this fails.
    func testProviderReadsTheOwnerAndComposesBothLinesThroughShieldCopy() throws {
        let source = try code(Self.provider)
        XCTAssertTrue(source.contains("AppGroup.Keys.shieldOwnerActivity"),
                      "the provider must read the owner key the monitor extension writes")

        let factory = try body(of: source, from: "private func makeShieldConfiguration()", to: "return ShieldConfiguration(")
        XCTAssertTrue(factory.contains("ShieldCopy.ownerIsForeign("),
                      "the owner classification is the pure rule's, not the extension's")
        XCTAssertTrue(factory.contains("ownerIsForeign: ownerIsForeign") && factory.contains("endsAt:"),
                      "the subtitle is composed through ShieldCopy with the owner and the end time")
        XCTAssertTrue(source.contains("ShieldCopy.endsAtText("),
                      "the end time is formatted by the pure, tested formatter")
    }

    // MARK: - 2 · A15 — the action extension does what its comments now say

    /// A15. The file's header described a secondary "Take My Tithe" button that writes
    /// `earlyExitRequested` to the App Group and clears the shields through the named store.
    /// No such code has ever existed here, and `ShieldConfigurationProvider` ships
    /// `secondaryButtonLabel: nil`, so there is no secondary button to press. The comments are
    /// corrected to the code; this pin holds the code the corrected comments describe.
    ///
    /// Mutant: make the secondary arm write the early-exit flag — this fails.
    func testShieldActionExtensionOnlyDismissesAndWritesNothing() throws {
        let source = try code(Self.action)

        XCTAssertFalse(source.contains("earlyExitRequested"),
                       "the action extension writes no early-exit flag — Gate 1 is not implemented here (row A15)")
        XCTAssertFalse(source.contains(".set("),
                       "the action extension performs no App Group write at all")
        XCTAssertFalse(source.contains("ManagedSettingsStore"),
                       "the action extension clears no shields")

        let handler = try body(of: source, from: "private func handleAction(", to: "@unknown default")
        XCTAssertTrue(handler.contains("case .primaryButtonPressed:") && handler.contains("case .secondaryButtonPressed:"),
                      "both named arms are still handled")
        XCTAssertEqual(handler.components(separatedBy: "completionHandler(.close)").count - 1, 2,
                       "both arms dismiss and do nothing else — the two are identical, which is exactly why the provider ships no secondary label")
    }

    /// A15's other half. The provider leaves the secondary slot empty, so the button the old
    /// header described could not be pressed even if the handler wrote the flag.
    ///
    /// Mutant: give the provider a secondary label — this fails.
    func testTheProviderShipsNoSecondaryButton() throws {
        let source = try code(Self.provider)
        XCTAssertTrue(source.contains("secondaryButtonLabel: nil"),
                      "the shield ships no secondary action; ShieldActionExtension's secondary arm is unreachable from the OS shield")
    }

    // MARK: - The shield's logo (2026-09-17, device pass F-14; plan 2026-09-17-shield-logo.md)
    //
    // The provider asks `UIImage(named: "TitheLogo")`. An extension only sees its OWN asset
    // catalog, and this imageset shipped with three slots and no filename, so the lookup was nil
    // and iOS drew its hourglass on every member's shield. This pin reads the imageset's own
    // `Contents.json` from source and fails if no slot names a file, or if the named file is
    // not beside it. Mutant: blank the filename.
    func test_theShieldLogoImagesetIsNotEmpty() throws {
        let relative = "ShieldConfigExtension/Assets.xcassets/TitheLogo.imageset"
        let json = try Self.sourceFile(relative + "/Contents.json")
        let data = Data(json.utf8)
        let root = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        let images = try XCTUnwrap(root["images"] as? [[String: Any]])
        let named = images.compactMap { $0["filename"] as? String }.filter { !$0.isEmpty }
        XCTAssertFalse(named.isEmpty,
                       "the shield's TitheLogo imageset names no file — the shield falls back to Apple's hourglass")
        var directory = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        while directory.path != "/",
              !FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
            directory = directory.deletingLastPathComponent()
        }
        for file in named {
            let path = directory.appendingPathComponent(relative).appendingPathComponent(file).path
            XCTAssertTrue(FileManager.default.fileExists(atPath: path),
                          "the shield's TitheLogo imageset names \(file) but the file is not beside Contents.json")
        }
    }
}
