import XCTest
@testable import Tithe

// MARK: - LinkFailureCopyTests
//
// Two money-adjacent silent/off-voice failures, fixed in the same lane:
//
//  1. SIGN-IN (Task 1) — AuthService's success-delegate guard fell back to a
//     raw plumbing string ("Sign in with Apple: invalid credential received")
//     when Apple's authorization succeeded but the credential Tithe received
//     back was incomplete. Moved to CopyBank, brand voice, D10 register.
//
//  2. LINK FAILURE (Task 2) — Screen9B_LinkAccounts' onChange handlers only
//     matched `.ready`; a `.error` PlaidLinkState (token-fetch failure, or
//     the public-token exchange failing after Plaid Link itself succeeded)
//     matched nothing. The member tapped Connect, the spinner stopped, and
//     nothing else happened — a genuine silent failure at a money-adjacent
//     entry point. `BankConnectionService.memberLine(for:purpose:)` is the
//     pure mapper that fixes it; this file pins its copy.
//
// D10 register (both sections): member-facing copy never says failure, fail,
// winning, losing, punishment, fine(s), streak, discipline, guilt, owed, or
// window. New failure copy additionally speaks ONLY about the connection —
// never verification, watching, or the transfer — so it also avoids verify,
// verified, watch, watching, transfer. This sweep covers ONLY the new strings
// pinned in this file; it does not touch the pre-existing capability-error
// strings at Screen9B_LinkAccounts.swift:549/591 ("We couldn't set up
// transfers..."), which predate this lane and are a different surface's copy.

// MARK: - Task 1: Sign In

final class SignInErrorCopyTests: XCTestCase {

    /// Pins the new line verbatim. Final wording chosen at implementation —
    /// states the condition (Apple didn't hand back a usable credential) and
    /// the path back, no plumbing, no alarm — per the SignIn register banner
    /// in CopyBank.
    func testInvalidCredentialCopyIsPinnedVerbatim() {
        XCTAssertEqual(
            CopyBank.SignIn.errorInvalidCredential,
            "Apple didn't send back what sign-in needs. Try again."
        )
    }

    /// The whole `SignIn` enum's member-facing strings, swept for the banned
    /// vocabulary. Every static string in the enum is included by name so a
    /// future addition to `SignIn` is reviewed against the same list rather
    /// than silently exempted.
    func testSignInCopyNeverUsesBannedVocabulary() {
        let strings: [String] = [
            CopyBank.SignIn.errorNoAppleAccount,
            CopyBank.SignIn.errorGeneric,
            CopyBank.SignIn.errorInvalidCredential,
            CopyBank.SignIn.createAccount,
            CopyBank.SignIn.signInAction,
            CopyBank.SignIn.createWithApple,
            CopyBank.SignIn.continueWithApple,
            CopyBank.SignIn.continueSignedIn,
            CopyBank.SignIn.back,
            CopyBank.SignIn.aboutHeadline,
            CopyBank.SignIn.aboutBody,
            CopyBank.SignIn.aboutAccessibilityLabel,
        ]
        LinkFailureCopySupport.assertNoBannedVocabulary(in: strings, surface: "CopyBank.SignIn")
    }

    /// The mutant this test exists to kill: AuthService.swift:107 reverted to
    /// the raw literal it replaced. A pin on the CopyBank string alone cannot
    /// catch that regression — nothing would call the string wrong, it would
    /// simply go unused — so this reads the source the way the compiler does
    /// (the same posture as MiddleDotBanTests) and asserts the call site
    /// actually uses the CopyBank symbol, not a hand-typed string.
    func testAuthServiceUsesTheCopyBankStringForInvalidCredential() throws {
        let source = try LinkFailureCopySupport.sourceFile("Tithe/Services/AuthService.swift")
        XCTAssertTrue(
            source.contains("CopyBank.SignIn.errorInvalidCredential"),
            "AuthService.swift's guard-failure branch must assign CopyBank.SignIn.errorInvalidCredential, not a raw literal"
        )
        XCTAssertFalse(
            source.lowercased().contains("invalid credential received"),
            "the raw plumbing literal (\"Sign in with Apple: invalid credential received\") must not remain in AuthService.swift"
        )
    }
}

// MARK: - Task 2: Link Failure
//
// `BankConnectionService.memberLine(for:purpose:)` takes a `PlaidLinkError`,
// not a `PlaidLinkState` — `.ready(String)` is a different type entirely and
// cannot type-check as its argument. That is the structural form of the plan's
// CRITICAL regression pin ("`.ready` never routes through the mapper"): a
// compile-time impossibility rather than a runtime behavior, and a stronger
// guarantee than a test could add. (SwiftUI's `onChange` body itself isn't
// unit-observable from XCTest — the reason the plan's original "onChange arm
// removed" mutant was dropped in favor of the purpose-collapse mutant below.)

final class LinkFailureMapperTests: XCTestCase {

    /// `.tokenFetchFailed` is differentiated by purpose: which account role
    /// failed to connect changes which line is right. Purpose-blind copy
    /// would tell someone linking their savings account that "checking"
    /// didn't go through.
    ///
    /// The mutant this test exists to kill: the mapper's `.tokenFetchFailed`
    /// arm collapsed to one string returned for both purposes.
    func testTokenFetchFailedIsDifferentiatedByPurpose() {
        let sourceLine = BankConnectionService.memberLine(for: .tokenFetchFailed, purpose: .source)
        let destinationLine = BankConnectionService.memberLine(for: .tokenFetchFailed, purpose: .destination)

        XCTAssertEqual(sourceLine, CopyBank.LinkFailure.tokenFetchSource)
        XCTAssertEqual(destinationLine, CopyBank.LinkFailure.tokenFetchDestination)
        XCTAssertNotEqual(
            sourceLine, destinationLine,
            "the two purposes must not collapse to the same line"
        )
    }

    /// `.linkError` — the public-token exchange failed after Plaid Link
    /// itself already succeeded and the member already picked an account.
    /// One line regardless of purpose (see CopyBank.LinkFailure.exchangeFailed).
    func testExchangeFailedCopyIsPinnedVerbatim() {
        XCTAssertEqual(
            BankConnectionService.memberLine(for: .linkError("backend detail"), purpose: .source),
            CopyBank.LinkFailure.exchangeFailed
        )
        XCTAssertEqual(
            BankConnectionService.memberLine(for: .linkError("backend detail"), purpose: .destination),
            CopyBank.LinkFailure.exchangeFailed
        )
    }

    /// The mutant this test exists to kill: the mapper returning `""` for any
    /// case. A blank line renders as nothing under `linkErrorLine` — the
    /// exact silent failure this lane fixes, reintroduced one level down.
    /// Covers every case of `PlaidLinkError`, including `.userExited`, which
    /// never actually reaches `linkState` as an `.error` today (`handleExit`
    /// sets `.idle`) but must still resolve to something if it ever did.
    func testMapperNeverReturnsABlankLineForAnyCase() {
        let cases: [(PlaidLinkError, BankConnectionService.LinkingPurpose)] = [
            (.tokenFetchFailed, .source),
            (.tokenFetchFailed, .destination),
            (.linkError("x"), .source),
            (.linkError("x"), .destination),
            (.userExited, .source),
            (.userExited, .destination),
        ]
        for (error, purpose) in cases {
            XCTAssertFalse(
                BankConnectionService.memberLine(for: error, purpose: purpose).isEmpty,
                "\(error) / \(purpose): a blank member line is the silent failure this lane fixes"
            )
        }
    }

    /// The new LinkFailure strings, swept for the banned vocabulary — plus
    /// the D10 connection-only rule (verify/verified/watch/watching/transfer)
    /// since this is new failure copy, not the pre-existing capability-error
    /// strings at Screen9B_LinkAccounts.swift:549/591.
    func testLinkFailureCopyNeverUsesBannedVocabulary() {
        let strings: [String] = [
            CopyBank.LinkFailure.tokenFetchSource,
            CopyBank.LinkFailure.tokenFetchDestination,
            CopyBank.LinkFailure.exchangeFailed,
        ]
        LinkFailureCopySupport.assertNoBannedVocabulary(in: strings, surface: "CopyBank.LinkFailure")
    }

    /// The mutant this test exists to kill: the `.error` arm never wired into
    /// Screen9B's onChange handlers at all (the state before this lane).
    /// SwiftUI's onChange body isn't unit-observable, so this reads the
    /// source the way the compiler does (MiddleDotBanTests' posture) and
    /// asserts both call sites actually consult the mapper.
    ///
    /// DATED CORRECTION (2026-09-11, Part 2 plan 2 Task 6 v2, witness model): the count moves
    /// from 2 to 4. The two onChange handlers below are unchanged (the token-fetch-failure
    /// path, `.error` reached directly from `bankService.linkState`). Two NEW call sites were
    /// added inside `linkFailureLine(purpose:)`, the helper that replaced the two Dwolla-era
    /// hardcoded strings for a `.failed` outcome from `LinkAccountsHandoff.linkSource`/
    /// `linkDestination` (the witness-exchange-failure path, a different failure moment from
    /// the token-fetch one the onChange handlers cover). Both moments now consult the same
    /// mapper; neither introduces a new user-facing string.
    func testScreen9BWiresBothOnChangeSitesToTheMapper() throws {
        let source = try LinkFailureCopySupport.sourceFile("Tithe/Screens/Screen9B_LinkAccounts.swift")
        let mapperCallCount = source.components(separatedBy: "BankConnectionService.memberLine(for:").count - 1
        XCTAssertEqual(
            mapperCallCount, 4,
            "expected two onChange call sites (source step + destination step, token-fetch failure) "
            + "plus two inside linkFailureLine (source step + destination step, witness-exchange failure)"
        )
        XCTAssertTrue(source.contains("sourceLinkError = BankConnectionService.memberLine(for: linkError, purpose: .source)"),
                     "the source step's onChange must set sourceLinkError from the mapper")
        XCTAssertTrue(source.contains("destinationLinkError = BankConnectionService.memberLine(for: linkError, purpose: .destination)"),
                     "the destination step's onChange must set destinationLinkError from the mapper")
        XCTAssertTrue(source.contains("sourceLinkError = linkFailureLine(purpose: .source)"),
                     "the source step's witness-exchange failure must set sourceLinkError from linkFailureLine")
        XCTAssertTrue(source.contains("destinationLinkError = linkFailureLine(purpose: .destination)"),
                     "the destination step's witness-exchange failure must set destinationLinkError from linkFailureLine")
        XCTAssertTrue(source.contains("return BankConnectionService.memberLine(for: linkError, purpose: purpose)"),
                     "linkFailureLine must derive from a real .error linkState when one is present")
        XCTAssertTrue(source.contains("return BankConnectionService.memberLine(for: .linkError(\"\"), purpose: purpose)"),
                     "linkFailureLine must fall back to the generic exchange-failed line via an EXISTING PlaidLinkError case, never a new string")
    }

    /// 2026-09-19, `proposal/settings-relink-witness`. The defect this pins shut:
    /// `SettingsView`'s two re-link paths gated on the retired Dwolla funding-source call, a
    /// hard `return false` since 2026-08-06, so in a Release build (`mode == .live`) BOTH paths
    /// reverted the member's displayed account and showed Dwolla-era copy — while the converted
    /// onboarding screen succeeded on the same account. Two shipped surfaces disagreeing about
    /// one bank account.
    ///
    /// Settings' logic is reachable only through the view, so this reads the source the way the
    /// compiler does — the same posture as `testScreen9BWiresBothOnChangeSitesToTheMapper`
    /// above and `RedesignOnboardingContainerPinTests` — and asserts three things: the retired
    /// gate is gone, the SAME witness functions the onboarding screen calls are called here,
    /// and the failure line comes from the SAME mapper (no new member-facing string).
    ///
    /// The mutants this kills: (a) the funding-source gate reintroduced in either path;
    /// (b) either Dwolla-era literal typed back in; (c) a re-link "succeeding" without the
    /// public-token exchange, i.e. the handoff call dropped while the revert stays.
    func testSettingsRelinkRunsTheSameWitnessSequenceAsOnboarding() throws {
        let source = try LinkFailureCopySupport.sourceFile("Tithe/Screens/SettingsView.swift")

        XCTAssertFalse(
            source.contains("createDwollaFundingSource"),
            "SettingsView must not gate a re-link on the retired Dwolla funding-source call — it has returned false unconditionally since 2026-08-06"
        )
        XCTAssertTrue(
            source.contains("LinkAccountsHandoff.linkSource(bankService: bankService"),
            "the Settings source re-link must await the same witness sequence Screen9B_LinkAccounts awaits"
        )
        XCTAssertTrue(
            source.contains("LinkAccountsHandoff.linkDestination(bankService: bankService"),
            "the Settings destination re-link must await the same witness sequence Screen9B_LinkAccounts awaits"
        )
        XCTAssertTrue(
            source.contains("bankService.recordLinkedAccount(account)"),
            "the live source re-link must do its local bookkeeping through recordLinkedAccount, not handleSuccess, whose detached Task would exchange the same public token a second time"
        )
        XCTAssertTrue(
            source.contains("sourceRelinkError = linkFailureLine(purpose: .source)"),
            "a failed source re-link must show the mapper's line, not a hand-typed string"
        )
        XCTAssertTrue(
            source.contains("destinationRelinkError = linkFailureLine(purpose: .destination)"),
            "a failed destination re-link must show the mapper's line, not a hand-typed string"
        )
        XCTAssertFalse(
            source.contains("We couldn't set up transfers"),
            "both Dwolla-era re-link literals must be gone — they name a rail that no longer exists"
        )
    }

    /// F8 (whole-plan review W-1, 2026-09-19). The pin above proves the handoff call is TYPED
    /// into the file. It passes unchanged if the awaited `outcome` is then thrown away and the
    /// optimistic account write is simply kept — which is the shipped defect class this whole
    /// arm exists to prevent (a displayed account the backend holds no access token for). This
    /// pin proves the RESULT gates the state: for each purpose, the revert and the mapper line
    /// live INSIDE a `switch` on the awaited outcome, in its non-`.linked` arm, and neither runs
    /// before that switch.
    ///
    /// Mutants this kills: (a) the revert hoisted above `switch outcome`, so it runs on every
    /// outcome including a successful link; (b) the failure arm emptied to `break`, so a failed
    /// exchange leaves the new account displayed and says nothing; (c) `switch outcome` replaced
    /// by an unconditional revert.
    func testSettingsRelinkLetsTheAwaitedOutcomeGateTheStateChange() throws {
        let source = RedesignSourceScan.codeOnly(
            try LinkFailureCopySupport.sourceFile("Tithe/Screens/SettingsView.swift"))

        let arms: [(purpose: String, call: String, revert: String, line: String)] = [
            ("source",
             "let outcome = await LinkAccountsHandoff.linkSource(",
             "onboardingState.linkedAccount = previousSource",
             "sourceRelinkError = linkFailureLine(purpose: .source)"),
            ("destination",
             "let outcome = await LinkAccountsHandoff.linkDestination(",
             "onboardingState.linkedDestinationAccount = previous",
             "destinationRelinkError = linkFailureLine(purpose: .destination)"),
        ]

        for arm in arms {
            guard let call = source.range(of: arm.call) else {
                return XCTFail("the \(arm.purpose) re-link no longer awaits LinkAccountsHandoff at all")
            }
            // Everything the arm runs AFTER the await returns. The revert cannot legitimately
            // appear before this point: `previous`/`previousSource` is captured before the call,
            // but the write back to `onboardingState` is the thing under test.
            let afterTheAwait = String(source[call.upperBound...])

            guard let switchStart = afterTheAwait.range(of: "switch outcome {") else {
                return XCTFail("the \(arm.purpose) re-link does not examine the outcome it awaited")
            }
            guard let revert = afterTheAwait.range(of: arm.revert) else {
                return XCTFail("the \(arm.purpose) re-link never reverts the optimistic account write")
            }
            XCTAssertLessThan(
                switchStart.lowerBound, revert.lowerBound,
                "the \(arm.purpose) revert runs BEFORE the outcome is examined — it would undo a successful link too"
            )

            let switchBody = try Self.braceBody(after: "switch outcome {", in: afterTheAwait)
            // `.failed, .exited` is the last arm, so its body runs to the end of the switch.
            let failureArm = try Self.suffix(of: switchBody, after: "case .failed, .exited:")
            XCTAssertTrue(
                failureArm.contains(arm.revert),
                "the \(arm.purpose) revert must live in the non-linked arm: without it a failed exchange leaves an account displayed that the backend holds no token for"
            )
            XCTAssertTrue(
                failureArm.contains(arm.line),
                "the \(arm.purpose) failure arm must show the mapper's line — a silent revert is the original defect with the account put back"
            )
            let linkedArm = try Self.slice(switchBody, from: "case .linked:", to: "case .failed, .exited:")
            XCTAssertFalse(
                linkedArm.contains(arm.revert),
                "a successful \(arm.purpose) link must not revert the account it just linked"
            )
        }
    }

    /// The body of a brace block, brace-depth counted from just after `needle`'s opening `{` to
    /// its matching `}` — never a fixed-length prefix, which would run past the block or go
    /// vacuous as the body grows. Local copy for the same reason `LinkFailureCopySupport
    /// .sourceFile` is one: this project has no test-utilities target.
    private static func braceBody(after needle: String, in source: String) throws -> String {
        guard let found = source.range(of: needle) else { throw Fault.notFound(needle) }
        var depth = 1
        var index = found.upperBound
        while index < source.endIndex, depth > 0 {
            if source[index] == "{" { depth += 1 }
            if source[index] == "}" { depth -= 1 }
            if depth > 0 { index = source.index(after: index) }
        }
        return String(source[found.upperBound..<index])
    }

    private static func slice(_ source: String, from: String, to: String) throws -> String {
        guard let start = source.range(of: from) else { throw Fault.notFound(from) }
        guard let end = source.range(of: to, range: start.upperBound..<source.endIndex) else {
            throw Fault.notFound(to)
        }
        return String(source[start.upperBound..<end.lowerBound])
    }

    private static func suffix(of source: String, after needle: String) throws -> String {
        guard let found = source.range(of: needle) else { throw Fault.notFound(needle) }
        return String(source[found.upperBound...])
    }

    private enum Fault: Error, CustomStringConvertible {
        case notFound(String)
        var description: String {
            switch self { case .notFound(let needle): return "not in source: \(needle)" }
        }
    }
}

// MARK: - Shared test-file plumbing

/// Non-test namespace so both sections (and any future one added to this
/// file) can share the source-locating and banned-vocabulary helpers without
/// XCTest trying to run them as test cases.
enum LinkFailureCopySupport {

    /// D10 register + the new-copy connection-only rule, applied together.
    /// Case-insensitive substring match — deliberately blunt, the same
    /// posture as WitnessConsentTests' voice-avoid-list sweep.
    static let bannedWords = [
        "failure", "fail", "winning", "losing", "punishment", "fine", "fines",
        "streak", "discipline", "guilt", "owed", "window",
        "verify", "verified", "watch", "watching", "transfer",
    ]

    static func assertNoBannedVocabulary(in strings: [String], surface: String,
                                          file: StaticString = #filePath, line: UInt = #line) {
        let joined = strings.joined(separator: " \u{2029} ").lowercased()
        for word in bannedWords {
            XCTAssertFalse(
                joined.contains(word),
                "\(surface) contains the banned word \"\(word)\" — member-facing copy must not say it",
                file: file, line: line
            )
        }
    }

    private enum SweepError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from):
                return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    /// Walks up from this file to the repo root (the directory holding
    /// Tithe.xcodeproj), then reads `relativePath` from there. Same approach
    /// as MiddleDotBanTests.repositoryRoot — duplicated locally rather than
    /// shared, since there is no test-utilities target in this project.
    static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SweepError.rootNotFound(filePath)
    }
}
