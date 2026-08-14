import XCTest
@testable import Tithe

/// Pins `TermsPathCard.destination(for:account:charity:healthVerified:)` — the
/// path card's destination-resolution function. Deliberately narrow scope
/// (Task 3, pure-logic half only; the card layout itself is deferred — see
/// the lane brief): this file pins ONLY what the function returns, never how
/// it is drawn.
///
/// The governing rule is spec §2.3, absence over invention: when a method has
/// nowhere to send its redirect, the function must say so with `nil` rather
/// than fabricate a plausible-looking destination. Substituting a fallback
/// prompt ("Link ... account", "Not chosen", a connect CTA) for that `nil` is
/// the CARD's job, not this function's — out of scope here by the same
/// narrowing.
final class SetTermsComponentsTests: XCTestCase {

    // MARK: - The pin from the plan (Step 3), Charity constructed directly —
    // `Charity.fixture` does not exist on `Charity` (Tithe/Models/Charity.swift
    // has no `fixture` static), and every other test file in this target
    // constructs `Charity(name:category:everyOrgSlug:)` directly rather than
    // through a fixture helper, so this follows the established convention.

    func testAPathCardNeverInventsADestination() {
        XCTAssertNil(
            TermsPathCard.destination(for: .future, account: nil, charity: nil, healthVerified: false),
            "no linked account means no destination line — absence over invention (§2.3)"
        )
        let redCross = Charity(name: "Red Cross", category: "Disaster Relief", everyOrgSlug: "red-cross")
        XCTAssertEqual(
            TermsPathCard.destination(for: .cause, account: nil, charity: redCross, healthVerified: false),
            "Red Cross"
        )
    }

    // MARK: - Absence over invention, every method, nothing connected
    //
    // Iterates `TermsDraft.selectableMethods` rather than a hand-written
    // array — R3/§2.1, the same rule the plan calls out for the card list
    // itself: the order (and here, the membership) has exactly one source.

    func testNoMethodInventsADestinationWhenNothingIsConnected() {
        for method in TermsDraft.selectableMethods {
            XCTAssertNil(
                TermsPathCard.destination(for: method, account: nil, charity: nil, healthVerified: false),
                "\(method) must report no destination rather than fabricate one when nothing is connected"
            )
        }
    }

    // MARK: - .future

    func testFutureDestinationReadsTheLinkedAccountsDisplayName() {
        let account = LinkedAccount(
            institutionName: "Chase",
            accountName: "Savings",
            accountMask: "4021",
            accountType: "savings"
        )
        XCTAssertEqual(
            TermsPathCard.destination(for: .future, account: account, charity: nil, healthVerified: false),
            account.displayName,
            "the destination line is the account's own displayName, not a re-derived string"
        )
    }

    // MARK: - .cause

    func testCauseDestinationReadsTheSelectedCharitysName() {
        let charity = Charity(name: "Khan Academy", category: "Education", everyOrgSlug: "khan-academy")
        XCTAssertEqual(
            TermsPathCard.destination(for: .cause, account: nil, charity: charity, healthVerified: false),
            "Khan Academy"
        )
    }

    // MARK: - .wellbeing
    //
    // `healthVerified` is a caller-supplied fact — the function never queries
    // HealthKit itself. The real source is `HealthKitService.hasVerifiedReadAccess`
    // (HealthKitService.swift:133), documented at HealthKitService.swift:250 as
    // the single deduplicated definition of "verified"; this function takes the
    // answer as a parameter rather than opening a second one.

    func testWellbeingDestinationIsAppleHealthOnlyWhenVerified() {
        XCTAssertEqual(
            TermsPathCard.destination(for: .wellbeing, account: nil, charity: nil, healthVerified: true),
            CopyBank.Permissions.Done.rowHealth,
            "verified reads reuse the existing Permissions-sequence string rather than a new one"
        )
        XCTAssertNil(
            TermsPathCard.destination(for: .wellbeing, account: nil, charity: nil, healthVerified: false),
            "unverified reads report no destination, never a placeholder"
        )
    }
}
