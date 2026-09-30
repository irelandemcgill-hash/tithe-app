import XCTest
@testable import Tithe

// MARK: - ObligationScreensPinTests
//
// Phase 7 (Obligation, 4 screens) — `_claude_code/screens/07-obligation.md`.
// Pins the things the pixel diff cannot see: the boundary, the copy, the
// section's own acceptance lines, and the two reported divergences (so a
// later round cannot quietly "fix" a ground-truth reading back to the prose).
//
// Named mutants (Phase 7 plan), each run and seen to fail, then restored
// byte-identical — transcript in the Phase 7 report:
//   * add `import StoreKit` to `ObligationScreens.swift`
//   * delete `case .ledger: return .ledger` from `DebugScreenRouter.resolve`
//   * `LedgerScreen`'s pending row `isPending: true` -> `false`
//   * `ObDebtSettleScreen`'s `gutter: .standard` -> `.dense`
//   * `FulfillScreen.Copy.secondary` "Confirm on my word" -> "Confirm as verified"
final class ObligationScreensPinTests: XCTestCase {

    // MARK: - Source access

    private enum SourceScanError: Error, CustomStringConvertible {
        case rootNotFound(String)

        var description: String {
            switch self {
            case .rootNotFound(let from): return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    private static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SourceScanError.rootNotFound(filePath)
    }

    /// Strips `//` line comments and `/* */` blocks so a symbol NAMED in a doc
    /// comment (this phase names several deliberately) is not read as a
    /// reference to it.
    private static func codeOnly(_ source: String) -> String {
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

    private static let phase7Files = [
        "Tithe/Screens/Redesign/ObligationScreens.swift",
        "Tithe/Components/Redesign/ObligationContentBlocks.swift",
    ]

    // MARK: - 1 · Boundary (the HARD GATE, pinned rather than asserted)

    /// Phase 7 is router-only visual. `07-obligation.md` puts this section
    /// closest to the money path of anything after the session loop — a lapsed
    /// transfer, a settle decision, an attested fulfilment, a ledger of moved
    /// money — so the boundary is held as a source scan over BOTH new files,
    /// not as a claim in a report.
    ///
    /// `obDebtSettle` also touches the FD-6 question (whether "Give instead"
    /// may route a Future Tithe to a cause). It renders the fixture value and
    /// wires nothing; `Consequence`/`Settlement`/`Obligation` are all in the
    /// banned list below, so a routing implementation cannot land here without
    /// failing this pin first.
    func testPhase7NeverTouchesTheMoneyPathOrTheObligationEngine() throws {
        let banned = [
            "Dwolla", "Plaid", "StoreKit", "SettlementService", "ConsequenceService",
            "ObligationService", "ObligationStore", "LinkedAccountStore", "TransferService",
            "SessionService", "SessionPhase", "HomeStateResolver", "CopyBank",
        ]
        for path in Self.phase7Files {
            let code = Self.codeOnly(try Self.sourceFile(path))
            for symbol in banned {
                XCTAssertFalse(
                    code.contains(symbol),
                    "\(path) must not reference \(symbol) — Phase 7 is router-only visual"
                )
            }
        }
    }

    // MARK: - 2 · Router coverage

    /// All four node ids resolve to a real screen, none to the honest
    /// placeholder.
    ///
    /// KNOWN DOC DEFECT, pinned so it cannot be re-introduced:
    /// `06-SCREEN-INDEX.md`'s Phase 7 table lists `obLapsed`, `setData`,
    /// `setDelete`. The last two are SETTINGS rows pasted into the wrong
    /// section — the sheet (`Flow - Obligation.dc.html:56-87`),
    /// `screen-index.json`, `07-obligation.md` and the four shipped reference
    /// PNGs all agree the section is `obLapsed`, `obDebtSettle`, `fulfill`,
    /// `ledger`.
    ///
    /// ⚠️ 2026-09-07 DATED CORRECTION (Phase 10, second dispatch). This pin
    /// also asserted `setData`/`setDelete` were still UNBUILT, on the reasoning
    /// that "building them here would be building Phase 10 by mistake". Phase
    /// 10 has now built them ON PURPOSE, so that half went red for a good
    /// reason and is corrected rather than deleted — the doc defect it guards
    /// is unchanged, and the half that never depended on the round is the one
    /// that mattered: the two strays are SETTINGS screens, not Phase 7 ones.
    /// So it now asserts they resolve to their own Settings resolutions and to
    /// none of Phase 7's four.
    func testEveryPhase7NodeResolvesToItsOwnScreenAndTheDocsTwoStraysDoNot() {
        let phase7 = ["obLapsed", "obDebtSettle", "fulfill", "ledger"]
        for node in phase7 {
            XCTAssertNotEqual(
                DebugScreenRouter.resolve(node),
                DebugScreenRouter.Resolution.notYetRebuilt(nodeId: node),
                "\(node) must resolve to a built screen"
            )
        }
        // `06-SCREEN-INDEX.md`'s Phase 7 table lists these two; every other
        // source puts them in Settings, and that is where they resolve.
        XCTAssertEqual(DebugScreenRouter.resolve("setData"), .setData)
        XCTAssertEqual(DebugScreenRouter.resolve("setDelete"), .setDelete)
        let phase7Resolutions = Set(phase7.map { "\(DebugScreenRouter.resolve($0))" })
        for stray in ["setData", "setDelete"] {
            XCTAssertFalse(
                phase7Resolutions.contains("\(DebugScreenRouter.resolve(stray))"),
                "\(stray) is a Settings node mis-listed in 06-SCREEN-INDEX's Phase 7 table"
            )
        }
    }

    // MARK: - 3 · Copy, byte-identical to `Tithe Prototype.dc.html:1429-1483`

    /// Copy test, Task 3 (FD-85, 2026-09-16). `ObligationScreens.swift` comment-stripped, for
    /// the cut sentence's absence pin. Comments are stripped because the cut is documented at
    /// its old site in prose that quotes the cut sentence verbatim, and a raw scan would fail on
    /// the explanation of its own finding. The accessor carries its own tripwire — a size floor
    /// and a marker declaration from the file it claims to be reading — so a stripper that ate
    /// the file cannot satisfy an absence pin for the wrong reason.
    private static func obligationCode() throws -> String {
        let code = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/ObligationScreens.swift")
        )
        XCTAssertGreaterThan(code.count, 10_000, "the ObligationScreens.swift scan read almost nothing")
        XCTAssertTrue(code.contains("struct FulfillScreen"),
                      "the scan is not reading ObligationScreens.swift")
        return code
    }

    func testObligationCopyIsByteIdenticalToThePrototype() throws {
        // `:1447-1455`. The headline's apostrophe is the source's own U+2019;
        // the CTA's is the source's own ASCII '. They differ IN THE SOURCE.
        // Step 2, Task 8 (DATED CORRECTION, 2026-09-29): `ObLapsedScreen` is retired by her v2
        // ("The old full-screen headline and the "View details" button are removed"). H2b is Home's
        // card; its P-99 and P-114 are pinned by value in `HomeScreensPinTests
        // .test_theTransferCardCarriesEachPicturesLines`, and the absence of the old headline and
        // of "View details" in `test_startReclaimingAndViewDetailsAreAbsentWhileATransferIsOpen`.

        // `:1429-1445`.
        XCTAssertEqual(ObDebtSettleScreen.Copy.eyebrow, "Carried 10 days")
        XCTAssertEqual(ObDebtSettleScreen.Copy.headline, "Choose how to settle it.")
        XCTAssertEqual(ObDebtSettleScreen.Copy.cta, "Continue")

        // `:1457-1469` — both link states.
        // Step 2 (2026-09-29, rulings addendum 36, B4): "Move it into %@.", filled by the resolver;
        // it replaced "Move it into your savings." Task 8b (D7, accepted): the not-linked sheet
        // reads the same headline ("Move it into your financial future." with no name on record);
        // "Link the account you put it into." is retired from this sheet.
        XCTAssertEqual(FulfillScreen.Copy.headline(for: .linked, destination: "Chase Savings"), "Move it into Chase Savings.")
        XCTAssertEqual(FulfillScreen.Copy.headline(for: .notLinked, destination: DestinationNaming.noAccountFallback),
                       "Move it into your financial future.")
        XCTAssertFalse(try Self.obligationCode().contains("Link the account you put it into."),
                       "D7 retired the not-linked headline from B4")
        // Copy test, Task 3 (FD-85, 2026-09-16). This asserted
        // `sub(for: .linked) == "Tithe watches for it to arrive."`. That line is CUT — the
        // footnote two blocks below on the same screen states the same mechanic more precisely
        // and partly contradicted it. The equality is replaced by the approved PAIR of absence
        // assertions (the sentence gone from the screen's comment-stripped CODE, and the
        // accessor returning nil), in this same function beside the survivors, so the cut
        // cannot be undone without a red test.
        //
        // *** NAMED MUTANT `t3-fulfill-sub`: return the sentence from the `.linked` arm. ***
        XCTAssertNil(FulfillScreen.Copy.sub(for: .linked),
                     "the fulfill screen's linked sub was cut on 2026-09-16 under FD-85; the "
                     + "footnote carries the check cadence alone")
        XCTAssertFalse(try Self.obligationCode().contains("Tithe watches for it to arrive."),
                       "the cut sentence is back in ObligationScreens.swift")
        XCTAssertEqual(
            FulfillScreen.Copy.sub(for: .notLinked),
            "Tithe cannot see it arrive until the account is linked."
        )
        // The two survivors the cut leaned on are asserted in this same function and were
        // already here, so they are not restated: the headline the linked state still leads
        // with (six lines above) and the footnote that now carries the check cadence by itself
        // (immediately below). Cutting either of THEM and leaving the absence pin green would
        // be the same defect pointed the other way, and both are pinned by value.
        XCTAssertEqual(
            FulfillScreen.Copy.footnote,
            "Tithe checks once each time you open it. It cannot move the money for you."
        )
        // Task 8b: her sheet has no figure block, so `figureLabel` ("outstanding") is retired.
        XCTAssertEqual(FulfillScreen.Copy.cta, "I've made the transfer")
        XCTAssertEqual(FulfillScreen.Copy.secondary, "Confirm on my word")

        // `:1471-1483`.
        XCTAssertEqual(LedgerScreen.Copy.headline, "Every Tithe.")
        XCTAssertEqual(LedgerScreen.Copy.cta, "Done")
    }

    // Step 2, Task 8: `testObLapsedHeadlineBreaksPlaceLinesWithoutChangingTheWords` is retired
    // with the headline it pinned (her v2 removed it; see `HomeScreensPinTests`).

    // MARK: - 4 · Vocabulary law (copy only — node ids are exempt)

    /// `design-law.md` / CLAUDE.md: no failure, punishment, fine, streak,
    /// discipline, guilt, owed in member-facing copy. This section is where
    /// that pressure is highest — a lapsed transfer is exactly what a lesser
    /// product would call a "missed payment".
    ///
    /// The scan is over the rendered STRINGS, not the file: node ids
    /// (`obDebtSettle`), type names (`ObLapsedScreen`) and doc comments are
    /// not member-facing and are deliberately out of scope.
    func testNoObligationCopyUsesABannedWord() {
        let banned = ["failure", "punishment", "fine", "streak", "discipline", "guilt", "owed", "penalty"]
        var strings: [String] = [
            RedesignHomeScreen.transferCardCopy(isLapsed: true, isGift: false, destination: "Chase Savings").body,
            RedesignHomeScreen.transferCardCopy(isLapsed: true, isGift: false, destination: "Chase Savings").firstLine ?? "",
            ObDebtSettleScreen.Copy.eyebrow, ObDebtSettleScreen.Copy.headline,
            ObDebtSettleScreen.Copy.cta,
            FulfillScreen.Copy.footnote,
            FulfillScreen.Copy.cta, FulfillScreen.Copy.secondary,
            LedgerScreen.Copy.headline, LedgerScreen.Copy.cta,
        ]
        for state in [FulfillScreen.LinkState.linked, .notLinked] {
            strings.append(FulfillScreen.Copy.headline(for: state, destination: DestinationNaming.noAccountFallback))
            // Copy test, Task 3 (FD-85, 2026-09-16): `sub(for:)` is optional now — `.linked`
            // returns nil. A banned-word and punctuation sweep over strings that exist, so one
            // fewer string neither weakens nor strengthens it.
            if let sub = FulfillScreen.Copy.sub(for: state) { strings.append(sub) }
            strings.append(contentsOf: FulfillScreen.Copy.rows(for: state, amount: "$25").flatMap { [$0.key, $0.value] })
        }
        strings.append(contentsOf: ObDebtSettleScreen.Copy.cards(carry: "1,500 steps", give: "$25")
            .flatMap { [$0.name, $0.value, $0.line] })
        strings.append(contentsOf: RedesignLedgerRow.fixture.flatMap { [$0.label, $0.status, $0.note] })

        for string in strings {
            let lowered = string.lowercased()
            for word in banned {
                XCTAssertFalse(
                    lowered.contains(word),
                    "\"\(string)\" contains the banned word \"\(word)\""
                )
            }
            XCTAssertFalse(lowered.contains("window"), "\"window\" is retired from member-facing copy")
            XCTAssertFalse(string.contains("\u{2014}"), "no em dashes in UI copy")
            XCTAssertFalse(string.contains("!"), "no exclamation points in UI copy")
        }
    }

    // MARK: - 5 · Section acceptance — `07-obligation.md` §Section acceptance

    /// "Five distinct statuses render with the correct words: Pending,
    /// Verified, Settled, On your word, Lapsed. Attested statuses never read
    /// 'Verified'." And: "No red or green status colour; only pending is
    /// tinted, in baby blue."
    func testLedgerRendersFiveDistinctStatusesAndOnlyPendingIsTinted() {
        let rows = RedesignLedgerRow.fixture
        XCTAssertEqual(rows.map(\.status),
                       ["Pending", "Verified", "Settled", "On your word", "Lapsed"])
        XCTAssertEqual(Set(rows.map(\.status)).count, 5, "five DISTINCT statuses")

        let tinted = rows.filter(\.isPending)
        XCTAssertEqual(tinted.count, 1, "only one row is tinted")
        XCTAssertEqual(tinted.first?.status, "Pending", "and it is the one still moving")

        // "On your word" is the ATTESTED status and is a different row from
        // "Verified" — conflating them is the specific failure this section
        // names twice.
        guard let attested = rows.first(where: { $0.status == "On your word" }) else {
            return XCTFail("the ledger carries the attested status as its own row")
        }
        XCTAssertNotEqual(attested.status, "Verified")
        XCTAssertFalse(attested.isPending, "attested is settled on the member's word, not pending")
    }

    /// "Fitness obligations show native units; currency never appears on a
    /// Fitness row." The third ledger row and `obDebtSettle`'s carry card are
    /// the two places this can go wrong.
    func testFitnessRowsShowNativeUnitsAndNeverCurrency() {
        // Guarded, not force-unwrapped: a mutant that turns the Fitness row
        // into a dollar row must make this pin FAIL, not CRASH the run.
        guard let fitnessRow = RedesignLedgerRow.fixture.first(where: { $0.label.contains("steps") }) else {
            return XCTFail("the ledger carries one Fitness obligation, in native units")
        }
        // DATED CORRECTION 2026-09-30 (step 3, Task 16): the Fitness row reads P-113 beside its figure.
        XCTAssertEqual(fitnessRow.amount, "1,500 steps")
        XCTAssertEqual(fitnessRow.destination, "read from Apple Health")
        XCTAssertFalse(fitnessRow.label.contains("$"), "never dollars on a Fitness row")

        let carry = ObDebtSettleScreen.Copy.cards(carry: "1,500 steps", give: "$25")[0]
        XCTAssertEqual(carry.name, "Carry it forward")
        XCTAssertEqual(carry.value, "1,500 steps")
        XCTAssertFalse(carry.value.contains("$"), "the carry card is the Fitness obligation")
    }

    /// "'Give instead' appears only from `obDebtSettle`. It must not appear on
    /// `fitnessExit` or anywhere earlier." Both decks are checked, because the
    /// rule is about the PAIR — `fitnessExit` offers "Keep reclaiming" in that
    /// slot.
    func testGiveInsteadAppearsOnlyOnObDebtSettle() {
        let settle = ObDebtSettleScreen.Copy.cards(carry: "1,500 steps", give: "$25")
        XCTAssertEqual(settle.count, 2)
        XCTAssertEqual(settle[1].name, "Give instead")
        XCTAssertEqual(settle[1].icon, .give)

        // REWRITTEN 2026-09-30 (step 3, M1): E6's two cards and its quiet "Keep reclaiming".
        let exit = FitnessExitScreen.Card.allCases.map(FitnessExitScreen.Copy.title(for:))
        XCTAssertEqual(exit.count, 2)
        XCTAssertFalse(exit.contains("Give instead"),
                       "ten-days-carried is the only place the give option exists")
        XCTAssertEqual(FitnessExitScreen.Copy.keepReclaiming, "Keep reclaiming")
    }

    /// "`fulfill` follows the fixed order and shows the correct pair of rows
    /// for each link state." Attested vs verified: the two CTAs produce two
    /// different records and are two different strings.
    ///
    /// Step 2, Task 8b (DATED CORRECTION, 2026-09-29): her sheet's rows are "Amount and From";
    /// D7 draws the Amount row alone when nothing is linked.
    func testFulfillRowsSwitchWithTheLinkStateAndKeepAttestedDistinctFromVerified() {
        let linked = FulfillScreen.Copy.rows(for: .linked, amount: "$25")
        XCTAssertEqual(linked.map(\.key), ["Amount", "From"])
        XCTAssertEqual(linked.map(\.value), ["$25", "Chase Checking"])

        let notLinked = FulfillScreen.Copy.rows(for: .notLinked, amount: "$25")
        XCTAssertEqual(notLinked.map(\.key), ["Amount"])
        XCTAssertEqual(notLinked.map(\.value), ["$25"])

        // The attested path never says "verified" to the member.
        XCTAssertEqual(FulfillScreen.Copy.secondary, "Confirm on my word")
        XCTAssertFalse(FulfillScreen.Copy.secondary.lowercased().contains("verif"))

        // The calibration fixture is the state the shipped reference shows.
        XCTAssertEqual(ScreenFixtures.fulfillLinkState, .notLinked)
    }

    // MARK: - 6 · The reported spec/markup divergence, pinned on the markup

    /// `07-obligation.md` says "All four screens use gutter 24".
    /// `Tithe Prototype.dc.html`'s `case 'obDebtSettle'` sets NO `gutter` key,
    /// so the shell default applies (`gutter: d.gutter || '34px'`), and the
    /// shipped `reference/obDebtSettle.png` agrees: its CTA pill spans
    /// x 34.0-367.5pt where `obLapsed`/`fulfill`/`ledger` all span
    /// 24.0-377.5pt (measured on the reference PNGs, Phase 7 report §3).
    ///
    /// Pinned so the doc line cannot be "restored" over the ground truth by a
    /// later reader who checks the prose and not the markup.
    func testObDebtSettleTakesTheShellDefaultGutterAndTheOtherThreeTakeTheDenseOne() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/ObligationScreens.swift"))
        XCTAssertEqual(
            code.components(separatedBy: "gutter: .standard").count - 1, 1,
            "exactly one Phase 7 screen (obDebtSettle) takes the 34pt shell default"
        )
        // Step 2, Task 8 (DATED CORRECTION, 2026-09-29): of the other three, `obLapsed` is retired
        // to Home's card and `fulfill` is B4's sheet at the handoff's 28pt column
        // (`FulfillScreen.Metrics.gutter`); `ledger` alone keeps the dense 24.
        // DATED CORRECTION 2026-09-30 (step 3, Task 16): the ledger is the board's B7 on the
        // handoff's 28pt column (`TitheExitGateFrame`), so no Phase 7 screen takes the dense 24.
        XCTAssertEqual(code.components(separatedBy: "gutter: .dense").count - 1, 0)
        XCTAssertEqual(TitheExitGateMetrics.gutter, 28, "B7 sits on the handoff's 28pt column")
        XCTAssertEqual(FulfillScreen.Metrics.gutter, 28, "B4 sits on the handoff's 28pt column")
        XCTAssertEqual(TitheSpacing.gutter, 34, accuracy: 0.0001)
        XCTAssertEqual(TitheSpacing.gutterDense, 24, accuracy: 0.0001)
    }

    // MARK: - 7 · `TitheMoveRows` — the shell block this section is first to need

    /// `Tithe Prototype.dc.html:328-336`: block `margin-top:2px`, row
    /// `padding:15px 0` and `gap:16px`, a 1pt rule above every row AND a
    /// closing rule under the last one. The closing rule is the reason this is
    /// a block and not a repeated cell, so it is pinned by name.
    func testMoveRowsGeometryMatchesTheShellBlock() throws {
        XCTAssertEqual(TitheMoveRows.Metrics.blockTopMargin, 2, accuracy: 0.0001)
        XCTAssertEqual(TitheMoveRows.Metrics.rowVerticalPadding, 15, accuracy: 0.0001)
        XCTAssertEqual(TitheMoveRows.Metrics.gap, 16, accuracy: 0.0001)
        XCTAssertEqual(TitheMoveRows.Metrics.hairlineWidth, 1, accuracy: 0.0001)

        // 15 is NOT TitheFactCell's 16 — two different blocks, two literals.
        XCTAssertNotEqual(TitheMoveRows.Metrics.rowVerticalPadding,
                          TitheFactCell.Metrics.paddingVertical)

        let code = Self.codeOnly(try Self.sourceFile("Tithe/Components/Redesign/ObligationContentBlocks.swift"))
        XCTAssertTrue(code.contains(".overlay(alignment: .top) { rule }"),
                      "every row draws its own top rule")
        XCTAssertTrue(code.contains("}\n            rule\n        }"),
                      "and the block draws one more under the last row")
    }

    /// The `moveRows` value rung is Medium 18 / 1.32 / -0.015em
    /// (`Tithe Prototype.dc.html:331`) — 02-TOKENS §3's "Terms value" row,
    /// whose tracking this phase was the first to need.
    func testMoveRowsValueUsesTheTermsValueRung() {
        XCTAssertEqual(TitheTypography.LineBox.labelMedium.size, 18, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.LineBox.labelMedium.lineHeight, 1.32, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.RedesignTracking.labelMedium, -0.27, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.RedesignTracking.labelMedium, 18 * -0.015, accuracy: 0.0001)
    }

    // MARK: - 8 · The tinted-value seam on TitheFactCell

    /// `ledger` is the only screen that needs a trailing value in a HUE rather
    /// than an alpha of cream, and the parameter added for it defaults to nil
    /// so every prior call site is unchanged. Pinned both ways.
    func testFactCellValueInkDefaultsToNilSoExistingRowsAreUnchanged() {
        let plain = TitheFactCell.Config("Amount", "$25")
        XCTAssertNil(plain.valueInk, "every pre-Phase-7 call site keeps creamInk")

        let tinted = TitheFactCell.Config(
            "$25 to savings", "Pending", note: "Opened 2 hours ago",
            tone: .flat, valueInk: TitheColors.skye
        )
        XCTAssertEqual(tinted.valueInk, TitheColors.skye)
        XCTAssertEqual(tinted.tone, .flat, "the markup's #A8C8E6 carries no alpha")
    }

    // MARK: - 9 · The settled gift's terminal (pre-release fixes Task 4, hunt #17)

    /// Hunt #17 (2026-09-20), REWRITTEN 2026-09-30 (step 3, Task 10). A completed gift is E4
    /// Philanthropy: P-162 "Given, on your word." (her item 4), never "Transfer pending" or "Tithe
    /// is watching for it." (both retired from E4). The Future claim reads P-128.
    /// *** NAMED MUTANT (settled-gift-still-pending): the given variant draws the claim line; dies. ***
    func test_aSettledGiftIsNotAnnouncedAsPending() {
        XCTAssertEqual(ConsequenceConfirmScreen.Copy.line(variant: .given, isOnline: true), "Given, on your word.")
        XCTAssertEqual(ConsequenceConfirmScreen.Copy.line(variant: .given, isOnline: false), "Given, on your word.")
        XCTAssertEqual(ConsequenceConfirmScreen.Copy.line(variant: .claim, isOnline: true),
                       "Yours to move. Tithe checks once you say it's done, until seven days from now.")
        let source = RedesignSourceScan.codeOnly(try! RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/ConsequenceScreens.swift"))
        XCTAssertFalse(source.contains("Transfer pending"))
        XCTAssertFalse(source.contains("Tithe is watching for it."))
    }

    // MARK: - 10 · U-12 (UX audit group 3, PROPOSAL 2026-09-20, drawn/staged, not converted)

    /// `windowLabel` defaults to `nil`, so every existing `FulfillScreen(...)` call site (every
    /// fixture, every reference capture) is untouched unless it opts in.
    func test_fulfillWindowLabelDefaultsToAbsent() {
        let screen = FulfillScreen(amount: "$25")
        XCTAssertNil(screen.windowLabel)
    }

    /// The line renders at the same fine-print token/ink rung the screen's own footnote already
    /// uses, directly under the amount figure, and only when the label is non-empty.
    ///
    /// Named mutant: delete the `if let windowLabel, !windowLabel.isEmpty` guard (always render)
    /// — dies on the "absent when empty" half; this pin checks both.
    func test_fulfillWindowLabelUsesTheFootnoteRungAndIsAbsentWhenEmpty() throws {
        // Step 2, Task 8b (DATED CORRECTION, 2026-09-29): her sheet has no figure block, so the
        // line moved from under the figure to directly above the footnote, on the footnote's rung.
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/ObligationScreens.swift"))
        guard let start = source.range(of: "struct FulfillScreen"),
              let bodyStart = source.range(of: "var body: some View {", range: start.upperBound..<source.endIndex),
              let footnote = source.range(of: "if footnoteVisible {", range: bodyStart.upperBound..<source.endIndex),
              let footnoteEnd = source.range(of: ".padding(.top, Metrics.footnoteGap)", range: footnote.upperBound..<source.endIndex),
              let window = source.range(of: "if let windowLabel, !windowLabel.isEmpty", range: bodyStart.upperBound..<footnote.lowerBound) else {
            return XCTFail("could not isolate the window line above the footnote")
        }
        let line = String(source[window.upperBound..<footnote.lowerBound])
        let foot = String(source[footnote.upperBound..<footnoteEnd.upperBound])
        // 2026-09-30 (step 3 picture fixes, T4, R1): both lines are sentences, now at 16; still
        // the same token as each other.
        XCTAssertTrue(line.contains(".font(TitheTypography.bodySmall)") && foot.contains(".font(TitheTypography.bodySmall)"),
                      "the same token the footnote uses")
        XCTAssertTrue(line.contains(".foregroundStyle(TitheDark.ink70)") && foot.contains(".foregroundStyle(TitheDark.ink70)"),
                      "the same ink rung the footnote uses")
    }
}
