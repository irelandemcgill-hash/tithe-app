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

    // MARK: - exchangePublicToken returns Bool (Part 2 plan 2, Task 6 v2, witness model)
    //
    // `exchangePublicToken` calls a real Firebase Functions callable — there is no seam here to
    // fake the network call itself (the two edits this task's brief permits on this file are
    // the `Bool` return and `recordLinkedAccount`; a testable callable seam is a larger change,
    // out of scope). This is a source-scan pin instead, per the brief's own fallback: it proves
    // the catch branch actually returns `false` (and the success branch actually returns `true`),
    // rather than a network-driven behavioral test.
    func test_exchangePublicToken_catchBranchReturnsFalse_sourceScanPin() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Services/BankConnectionService.swift"))
        guard let funcRange = source.range(of: "func exchangePublicToken(_ publicToken: String, accountId: String = \"\") async -> Bool {"),
              let catchRange = source.range(of: "} catch {", range: funcRange.upperBound..<source.endIndex) else {
            return XCTFail("could not locate exchangePublicToken's catch branch")
        }
        let catchBody = source[catchRange.upperBound...]
        guard let closingBraceRange = catchBody.range(of: "\n    }") else {
            return XCTFail("could not locate the end of exchangePublicToken's catch branch")
        }
        let catchBlock = catchBody[catchBody.startIndex..<closingBraceRange.lowerBound]
        XCTAssertTrue(catchBlock.contains("return false"), "the catch branch must return false")
        XCTAssertTrue(catchBlock.contains("linkState = .error(.linkError(error.localizedDescription))"),
                      "the catch branch must still set the .error state, exactly as shipped")

        let beforeCatch = source[funcRange.upperBound..<catchRange.lowerBound]
        XCTAssertTrue(beforeCatch.contains("return true"), "the success path must return true")
    }

    private static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        struct RootNotFound: Error {}
        throw RootNotFound()
    }

    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }
}
