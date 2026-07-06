import XCTest
@testable import Tithe

/// Money-rail coverage (mock/sandbox only — behavior of the existing
/// service, never logic changes). DonationService was one of the two
/// money-adjacent services with zero test coverage (audit finding).
@MainActor
final class DonationServiceTests: XCTestCase {

    override func setUp() {
        super.setUp()
        clearDonationKeys()
    }

    override func tearDown() {
        clearDonationKeys()
        super.tearDown()
    }

    private func clearDonationKeys() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.lastDonation)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedCharity)
    }

    private var charity: Charity { Charity.curated[0] }

    // MARK: - donateURL composition (pure; the P0-fix hardening)

    func test_donateURL_composesEveryOrgURLWithRedirects() throws {
        let service = DonationService(mode: .live)
        let url = try XCTUnwrap(service.donateURL(charity: charity, amount: 7))
        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))

        XCTAssertEqual(components.host, "www.every.org")
        XCTAssertTrue(components.path.contains(charity.everyOrgSlug))

        let query = Dictionary(uniqueKeysWithValues: (components.queryItems ?? []).map { ($0.name, $0.value ?? "") })
        XCTAssertEqual(query["amount"], "7")
        XCTAssertEqual(query["frequency"], "ONCE")
        XCTAssertEqual(query["success_url"], "tithe://donation-complete")
        XCTAssertEqual(query["exit_url"], "tithe://donation-exit")
    }

    func test_donateURL_truncatesFractionalAmounts() throws {
        let service = DonationService(mode: .live)
        let url = try XCTUnwrap(service.donateURL(charity: charity, amount: 7.9))
        XCTAssertTrue(url.query?.contains("amount=7") == true)
    }

    func test_donateURL_percentEncodesUnusualSlugs() throws {
        // Documents modern Foundation behavior: URLComponents(string:) on
        // iOS 17 percent-encodes rather than rejecting, so a slug with
        // spaces still yields a (404-bound but well-formed) URL. The nil
        // guard in donateURL remains as defense-in-depth; slug hygiene is
        // owned by the curated Charity list.
        let service = DonationService(mode: .live)
        let unusual = Charity(name: "Bad", category: "Test", everyOrgSlug: "bad slug with spaces")
        let url = try XCTUnwrap(service.donateURL(charity: unusual, amount: 5))
        XCTAssertTrue(url.absoluteString.contains("bad%20slug%20with%20spaces"))
    }

    // MARK: - Mock flow (DEBUG rail — no network, no browser)

    func test_mockDonation_completesAndPersistsResult() async {
        let service = DonationService(mode: .mock)
        await service.startDonation(charity: charity, amount: 7)

        guard case .completed(let result) = service.donationState else {
            return XCTFail("expected .completed, got \(service.donationState)")
        }
        XCTAssertEqual(result.amount, 7)
        XCTAssertEqual(result.charitySlug, charity.everyOrgSlug)
        XCTAssertNotNil(service.lastDonation)
    }

    // MARK: - Deep-link handlers (state machine)

    func test_handleDonationComplete_withoutCharity_setsFailed() {
        let service = DonationService(mode: .live)
        service.selectedCharity = nil
        service.handleDonationComplete()
        XCTAssertEqual(service.donationState, .failed)
    }

    func test_handleDonationComplete_withCharity_recordsResult() {
        let service = DonationService(mode: .live)
        service.selectedCharity = charity
        service.pendingAmount = 5
        service.handleDonationComplete()

        guard case .completed(let result) = service.donationState else {
            return XCTFail("expected .completed, got \(service.donationState)")
        }
        XCTAssertEqual(result.amount, 5)
        XCTAssertEqual(service.lastDonation?.charitySlug, charity.everyOrgSlug)
    }

    func test_handleDonationExit_returnsToIdle() {
        let service = DonationService(mode: .live)
        service.selectedCharity = charity
        service.handleDonationExit()
        XCTAssertEqual(service.donationState, .idle)
    }

    func test_reset_returnsToIdle() {
        let service = DonationService(mode: .mock)
        service.reset()
        XCTAssertEqual(service.donationState, .idle)
    }
}
