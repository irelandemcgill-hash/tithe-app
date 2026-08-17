import XCTest
@testable import Tithe

/// Witness Slice 2, Task 3 — consent is a recorded fact, not an inferred one.
///
/// `LinkedAccount.witnessConsentGranted` mirrors what the backend reports the
/// Item actually granted (spec position 3.2). These pins are deliberately
/// pure — no Keychain, no store I/O — because the Keychain-backed suites are
/// the known fresh-simulator flake (task #47), and nothing here needs them:
/// the store's record path is a thin load→copy→save over behavior pinned
/// elsewhere.
final class LinkedAccountConsentTests: XCTestCase {

    // MARK: - The pin that matters most

    func testAnAccountStoredBeforeThisFieldExistedDecodesAsNotGranted() throws {
        // Every LinkedAccount persisted before witnessConsentGranted existed
        // has no such key. It must decode as FALSE — none of those members
        // granted anything. Mutant that must die: default the decode to true,
        // the lie that every existing member already consented.
        let legacyJSON = Data("""
        {"institutionName":"Chase","accountName":"Savings",
         "accountMask":"4289","accountType":"savings"}
        """.utf8)

        let account = try JSONDecoder().decode(LinkedAccount.self, from: legacyJSON)
        XCTAssertFalse(account.witnessConsentGranted,
                       "an account stored before the field existed must decode as not-granted — that is the truth")
    }

    func testAFreshlyConstructedAccountIsNotGrantedUntilTheBackendSaysOtherwise() {
        // BankConnectionService constructs LinkedAccount from Link metadata.
        // Link metadata is not a backend report; the default must be false.
        let account = LinkedAccount(institutionName: "Chase", accountName: "Savings",
                                    accountMask: "4289", accountType: "savings")
        XCTAssertFalse(account.witnessConsentGranted)
    }

    // MARK: - Round trip

    func testAGrantedAccountRoundTripsTrue() throws {
        let granted = LinkedAccount(institutionName: "Chase", accountName: "Savings",
                                    accountMask: "4289", accountType: "savings",
                                    witnessConsentGranted: true)
        let data = try JSONEncoder().encode(granted)
        let decoded = try JSONDecoder().decode(LinkedAccount.self, from: data)
        XCTAssertTrue(decoded.witnessConsentGranted,
                      "a granted account must survive the encode/decode round trip")
        XCTAssertEqual(decoded, granted)
    }

    // MARK: - The copy discipline

    func testGrantingConsentProducesANewValueAndTouchesNothingElse() {
        let before = LinkedAccount(institutionName: "Chase", accountName: "Savings",
                                   accountMask: "4289", accountType: "savings")
        let after = before.granting(witnessConsent: true)

        XCTAssertTrue(after.witnessConsentGranted)
        XCTAssertFalse(before.witnessConsentGranted, "the original value is untouched — immutable copy, not mutation")
        XCTAssertEqual(after.institutionName, before.institutionName)
        XCTAssertEqual(after.accountName, before.accountName)
        XCTAssertEqual(after.accountMask, before.accountMask)
        XCTAssertEqual(after.accountType, before.accountType)
    }

    // MARK: - The backend report is the only source

    func testTheReportDecodesFromABackendPayloadNotAUIBool() throws {
        // The recording API takes WitnessConsentReport — a value that can only
        // be built by decoding a backend response — never a bare Bool a view
        // could invent. Mutant that must die: treat an absent key as granted.
        let grantedPayload = Data(#"{"witnessConsentGranted":true}"#.utf8)
        let granted = try JSONDecoder().decode(WitnessConsentReport.self, from: grantedPayload)
        XCTAssertTrue(granted.witnessConsentGranted)

        let silentPayload = Data("{}".utf8)
        let silent = try JSONDecoder().decode(WitnessConsentReport.self, from: silentPayload)
        XCTAssertFalse(silent.witnessConsentGranted,
                       "a backend that reports nothing has granted nothing")
    }

    func testDisplayNameIsUnchangedByConsent() {
        // The §8.2 mask rendering must not vary with the new field.
        let account = LinkedAccount(institutionName: "Chase", accountName: "Savings",
                                    accountMask: "4289", accountType: "savings",
                                    witnessConsentGranted: true)
        XCTAssertEqual(account.displayName, "Chase Savings ••••4289")
    }
}
