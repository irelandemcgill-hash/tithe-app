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
    func testInitiateTransferSignatureAcceptsSessionIdAndAuthorizationText() throws {
        // Stub — will be filled by Plan 01 executor
        // Verify SavingsConsequenceService.initiateTransfer accepts sessionId + authorizationText params
    }

    // SETT-03: liveTransfer failure returns .failed(error:) TransferState
    func testTransferFailureReturnsFailedState() throws {
        // Stub — will be filled by Plan 01 executor
    }
}
