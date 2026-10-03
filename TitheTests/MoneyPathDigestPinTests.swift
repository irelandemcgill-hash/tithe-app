import XCTest
import CryptoKit
@testable import Tithe

// MARK: - MoneyPathDigestPinTests
//
// Plan 7 Task 0 (must-fix 23, carried from plan 6's final review). The Engineering Method's
// money-path gate ("Dwolla / Plaid / StoreKit / settlement / consequence-execution logic is
// NEVER changed autonomously") had no tripwire — nothing failed the suite when one of these twelve (nine until 2026-09-18, ten until 2026-09-19, eleven until 2026-10-03)
// files changed. This test pins each file's SHA-256 digest at the lane head that last changed it
// with the founder's word; any later edit to any of the twelve — intentional or not — fails this
// test until the pin is updated in the SAME commit, which forces the diff to carry its own
// justification rather than sliding through unnoticed inside an unrelated batch.
//
// `RedesignSourceScan.sourceFile(_:)` reads the same file bytes `money-path-digest.sh`
// (`scratchpad/lane-tools/money-path-digest.sh`) hashed to produce the table below — both read
// the file as UTF-8 with no transformation, so the digests agree.
final class MoneyPathDigestPinTests: XCTestCase {
    /// SHA-256 of each money-path file at the lane head that last changed it with the founder's
    /// word. Updated only in a commit whose message says why (the Engineering Method's tripwire).
    static let pinned: [String: String] = [
        // Moved 2026-09-30 on the founder's word (register section T addendum 45, "M8, the
        // linked-account check: convert"): the `hasLinkedAccount` init parameter's default reads
        // `LinkedAccountStore().loadDestination()` (`hasLinkedDestination` reads that closure), and
        // its doc says so. Nothing else changed. (Comment corrected 2026-09-30, final fix wave: it
        // named `hasLinkedDestination` as the default; the digest is unchanged.)
        "Tithe/Services/SettlementService.swift": "caa4c9b261a45de16edc29ade68d877842436f7a639fb2f5d91df71b86438d26",
        "Tithe/Services/ConsequenceService.swift": "311c2befd1f9530441b4d6a5807bee1980106ebba9a606c246e84c112a4f72b3",
        "Tithe/Services/ConsequenceStore.swift": "d5c8898d48f9671e5d20f827543ccbc9779734dd242c5fba12a1cae052d8e8ec",
        // Moved 2026-10-03 on the founder's word ("approve the C-5 plan", register section T
        // addendum 60): `applyOther`, the rule for a witness answer about an obligation the check
        // was not about. Nothing else changed.
        "Tithe/Services/ObligationPolicy.swift": "48f920b65f011deee8e9422b9358feb882c2f4c7fb54e10723270d2ed1caf41d",
        "Tithe/Services/ObligationSurface.swift": "fb35f76b37f63d2617d19cba408f419eb5d82e145504c09750b22738e8bc2ff9",
        "Tithe/Services/DonationService.swift": "f67ef71e6d377a28d4d00352d7b4d724d22a1cb942eef9f6696c8a66d7912e14",
        "Tithe/Services/LinkedAccountStore.swift": "59c1e3eae09d169d38e6ce80e3df8874fd37ad0251783bddcb1163ab62cfb6e1",
        "Tithe/Views/FitnessExitDecisionView.swift": "9b164b1a6782df49cbbb23ab973a75ea7a9784be5314a6b60b3f5e0d2846f004",
        "Tithe/Models/ConsequenceRecord.swift": "6c6f50e7cb34e42d6607f61929aeb3b74a5da24a7736e4cc42c4cb7742fbaa6a",
        // Added 2026-09-18 on the founder's word ("add BankConnectionService to the digest pin"): the
        // link-bridge rebase showed a money-path service could change without this tripwire firing.
        "Tithe/Services/BankConnectionService.swift": "bda34be7980cedf70510f7d8699f64d7650fb67b324c8c945cbfa8e551c100eb",
        // Added 2026-09-19 on the founder's word ("WitnessRule digest pin yes"): the rule that decides
        // whether a bank credit settles an obligation had no tripwire (FD-123).
        "Tithe/Services/WitnessRule.swift": "1faee8cd2dfc5b6cd08e05ba698b5ebbd89585a030cb068f07b561e9e7d622d2",
        // Added 2026-10-03 on the founder's word ("approve the C-5 plan", D2; register section T
        // addendum 60): the decoder that turns the server's answer into the value that settles an
        // obligation had no tripwire.
        "Tithe/Services/WitnessCheckService.swift": "d0125f51c30712895dae08671c4c6a73e478cd7f381f68d3b9c7f73b0de1617d",
    ]

    func test_everyMoneyPathFileMatchesItsPinnedDigest() throws {
        for (path, expected) in Self.pinned {
            let data = Data(try RedesignSourceScan.sourceFile(path).utf8)
            let digest = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
            XCTAssertEqual(digest, expected, "\(path) changed; a money-path edit needs the founder's word and a new pin in the same commit")
        }
    }
}
