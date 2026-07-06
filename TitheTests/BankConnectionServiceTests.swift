import XCTest
@testable import Tithe

/// Money-rail coverage for the Plaid link service (mock mode + pure logic
/// only — zero network, zero logic changes). The KYC-adjudication branch
/// table is the highest-value logic here: production onboarding outcomes
/// ride on it, and it was previously reachable only through a live
/// Firebase call.
@MainActor
final class BankConnectionServiceTests: XCTestCase {

    override func setUp() {
        super.setUp()
        clearKeychain()
    }

    override func tearDown() {
        clearKeychain()
        super.tearDown()
    }

    private func clearKeychain() {
        KeychainService.clear()
        KeychainService.clear(key: .source)
        KeychainService.clear(key: .destination)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.linkedAccount)
    }

    // MARK: - KYC adjudication branch table (pure)

    func test_kycMapping_verified() {
        XCTAssertEqual(
            BankConnectionService.dwollaCustomerResult(from: ["success": true, "status": "verified"]),
            .verified
        )
    }

    func test_kycMapping_retry() {
        XCTAssertEqual(
            BankConnectionService.dwollaCustomerResult(from: ["success": true, "status": "retry"]),
            .retry
        )
    }

    func test_kycMapping_document() {
        XCTAssertEqual(
            BankConnectionService.dwollaCustomerResult(from: ["success": true, "status": "document"]),
            .needsDocument
        )
    }

    func test_kycMapping_suspendedAndDeactivated() {
        XCTAssertEqual(
            BankConnectionService.dwollaCustomerResult(from: ["success": true, "status": "suspended"]),
            .suspended
        )
        XCTAssertEqual(
            BankConnectionService.dwollaCustomerResult(from: ["success": true, "status": "deactivated"]),
            .suspended
        )
    }

    func test_kycMapping_legacyVerifiedBoolAndUnverifiedDefault() {
        XCTAssertEqual(
            BankConnectionService.dwollaCustomerResult(from: ["success": true, "verified": true]),
            .verified
        )
        XCTAssertEqual(
            BankConnectionService.dwollaCustomerResult(from: ["success": true]),
            .unverified
        )
    }

    func test_kycMapping_failureAndMissingSuccess() {
        XCTAssertEqual(
            BankConnectionService.dwollaCustomerResult(from: ["success": false, "status": "verified"]),
            .failed
        )
        XCTAssertEqual(
            BankConnectionService.dwollaCustomerResult(from: [:]),
            .failed
        )
    }

    // MARK: - Link state machine (mock mode — no Plaid, no Firebase)

    func test_mockFetchLinkToken_reachesReady() async {
        let service = BankConnectionService(mode: .mock)
        await service.fetchLinkToken()
        XCTAssertEqual(service.linkState, .ready("mock-link-token"))
    }

    func test_mockFetchLinkToken_failureReachesError() async {
        let service = BankConnectionService(mode: .mock)
        service.shouldFailMock = true
        await service.fetchLinkToken()
        XCTAssertEqual(service.linkState, .error(.tokenFetchFailed))
    }

    func test_handleSuccess_inMockMode_recordsAccountWithoutNetwork() {
        let service = BankConnectionService(mode: .mock)
        let mock = service.mockLinkedAccount
        service.handleSuccess(
            publicToken: mock.publicToken,
            institutionName: mock.institutionName,
            accountName: mock.accountName,
            accountMask: mock.accountMask,
            accountType: mock.accountType
        )

        guard case .success(let account) = service.linkState else {
            return XCTFail("expected .success, got \(service.linkState)")
        }
        XCTAssertEqual(account.institutionName, "Chase")
        XCTAssertEqual(account.accountMask, "4289")
        XCTAssertEqual(service.linkedAccount?.accountName, "Checking")
    }

    func test_handleExit_returnsToIdle() {
        let service = BankConnectionService(mode: .mock)
        service.handleExit()
        XCTAssertEqual(service.linkState, .idle)
    }

    func test_disconnect_clearsAccountAndState() {
        let service = BankConnectionService(mode: .mock)
        let mock = service.mockLinkedAccount
        service.handleSuccess(
            publicToken: mock.publicToken,
            institutionName: mock.institutionName,
            accountName: mock.accountName,
            accountMask: mock.accountMask,
            accountType: mock.accountType
        )
        service.disconnect()
        XCTAssertNil(service.linkedAccount)
        XCTAssertEqual(service.linkState, .idle)
    }

    func test_mockLinkedAccount_switchesWithPurpose() {
        let service = BankConnectionService(mode: .mock)
        service.linkingPurpose = .destination
        XCTAssertEqual(service.mockLinkedAccount.institutionName, "Ally Bank")
        service.linkingPurpose = .source
        XCTAssertEqual(service.mockLinkedAccount.institutionName, "Chase")
    }
}
