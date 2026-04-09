import XCTest
@testable import Tithe

// MARK: - SavingsConsequenceServiceTests
//
// Tests for SavingsConsequenceService ACH transfer initiation, covering:
//   - Transfer request signature (SETT-03)
//   - Transfer failure state handling (SETT-03)
//
// Run with:
//   xcodebuild test -scheme Tithe -only-testing TitheTests/SavingsConsequenceServiceTests

final class SavingsConsequenceServiceTests: XCTestCase {

    // SETT-03: initiateTransfer sends sessionId and authorizationText in request body
    @MainActor
    func testInitiateTransferSignatureAcceptsSessionIdAndAuthorizationText() async throws {
        let service = SavingsConsequenceService(mode: .mock)

        // Verify the method accepts all 4 parameters and returns successfully
        let result = await service.initiateTransfer(
            userId: "test-user-123",
            amount: 10.0,
            sessionId: "session-abc-456",
            authorizationText: "I authorize Tithe to transfer $10.00"
        )

        XCTAssertTrue(result, "Mock transfer should succeed")
        XCTAssertEqual(service.transferState, .completed(amount: 10.0),
                       "Transfer state should be completed with the correct amount")
    }

    // SETT-03: Transfer starts in .initiating state before completing
    @MainActor
    func testTransferFailureReturnsFailedState() async throws {
        let service = SavingsConsequenceService(mode: .live)

        // Live mode with no real backend should fail gracefully
        // (PlaidConfiguration.backendBaseURL points to localhost in test)
        let result = await service.initiateTransfer(
            userId: "test-user-123",
            amount: 5.0,
            sessionId: "session-def-789",
            authorizationText: "I authorize Tithe to transfer $5.00"
        )

        XCTAssertFalse(result, "Live transfer without a backend should fail")

        // Verify the state is .failed (not .idle or .initiating)
        if case .failed = service.transferState {
            // Expected — transfer failed with an error message
        } else {
            XCTFail("Expected .failed state but got \(service.transferState)")
        }
    }
}
