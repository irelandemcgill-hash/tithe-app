import XCTest
@testable import Tithe

// MARK: - WitnessConsentTests
//
// Witness Slice 2, Task 4 — the consent moment. Two pure seams:
//
//  1. The copy (founder-authored 2026-08-16, D2 in
//     DECISIONS-2026-08-16-witness-slice-2.md; transcription must be exact —
//     a paraphrase is a rulings violation, not a style choice).
//  2. The prompt gate (D1: existing members are asked at their next
//     obligation — the moment consent has a visible purpose — and a granted
//     account is never re-prompted).
//
// The view side is REVIEW-ONLY per the house convention; everything it
// DECIDES lives here.

// MARK: - Copy (founder-authored; transcription must be exact)

final class WitnessConsentCopyTests: XCTestCase {

    func testTheFounderLinesArePinnedVerbatim() {
        // D2 revision 2 (2026-08-20): the founder's Claude Design comp is the
        // copy of record — three icon rows, each headline + body pinned.
        // Mutant that must die: any paraphrase — "cannot" softened to "won't"
        // is a different promise; cannot is true because no transfer callable
        // exists.
        XCTAssertEqual(CopyBank.WitnessConsent.title,
                       "Link Your Financial Account")
        XCTAssertEqual(CopyBank.WitnessConsent.headline,
                       "Tithe looks. It never touches.")
        XCTAssertEqual(CopyBank.WitnessConsent.access,
                       "Tithe gets read-only access to the financial account you link.")
        XCTAssertEqual(CopyBank.WitnessConsent.windowTitle,
                       "A 30 day look back")
        XCTAssertEqual(CopyBank.WitnessConsent.window,
                       "We look back 30 days to verify your transfer. We cannot move your money, and we do not keep your transaction history.")
        XCTAssertEqual(CopyBank.WitnessConsent.retentionTitle,
                       "The match is all we keep")
        XCTAssertEqual(CopyBank.WitnessConsent.retention,
                       "Once the transfer is matched, we keep that match and discard the rest.")
        XCTAssertEqual(CopyBank.WitnessConsent.cta,
                       "Link financial account")
        XCTAssertEqual(CopyBank.WitnessConsent.later,
                       "I'll do this later")
    }

    func testAccountCardStates() {
        // The comp's card states, transcribed exactly. "Cannot be read" is
        // the unreadable tail — Slice 5 wires when it shows; the words are
        // fixed now.
        XCTAssertEqual(CopyBank.WitnessConsent.tailLinked("4289"), "Ending 4289")
        XCTAssertEqual(CopyBank.WitnessConsent.tailPending, "Transfer pending")
        XCTAssertEqual(CopyBank.WitnessConsent.tailUnreadable, "Cannot be read")
    }

    func testTheFourRequiredFactsSurviveInTheCopy() {
        // Spec §4: the moment must state read-only, one account, 30 days,
        // match-and-discard. The verbatim pin above enforces the letter; this
        // pin documents WHY those words cannot drift — each fact is a promise
        // the code behind it keeps (30 because days_requested is 30; cannot
        // move because no transfer callable exists).
        let all = [CopyBank.WitnessConsent.headline,
                   CopyBank.WitnessConsent.access,
                   CopyBank.WitnessConsent.window,
                   CopyBank.WitnessConsent.retention].joined(separator: " ")
        XCTAssertTrue(all.contains("read-only"))
        XCTAssertTrue(all.contains("the financial account you link"))
        XCTAssertTrue(all.contains("30 days"))
        XCTAssertTrue(all.contains("discard"))
        XCTAssertTrue(all.contains("cannot move your money"))
    }

    func testTheCopyHonorsTheVoiceAvoidList() {
        // §2.2/§2.3: no percentages, no em dashes, no exclamation points,
        // no "bank-level security" boilerplate, no "we value your privacy".
        let all = [CopyBank.WitnessConsent.headline,
                   CopyBank.WitnessConsent.access,
                   CopyBank.WitnessConsent.window,
                   CopyBank.WitnessConsent.retention,
                   CopyBank.WitnessConsent.cta].joined(separator: " ")
        XCTAssertFalse(all.contains("%"))
        XCTAssertFalse(all.contains("—"))
        XCTAssertFalse(all.contains("!"))
        XCTAssertFalse(all.lowercased().contains("bank-level"))
        XCTAssertFalse(all.lowercased().contains("we value your privacy"))
    }
}

// MARK: - The prompt gate (D1)

final class WitnessConsentPromptTests: XCTestCase {

    private func account(granted: Bool) -> LinkedAccount {
        LinkedAccount(institutionName: "Chase", accountName: "Savings",
                      accountMask: "4289", accountType: "savings",
                      witnessConsentGranted: granted)
    }

    func testNoLinkedAccountMeansNoPrompt() {
        // There is nothing to re-link; the new-member path handles consent
        // inside Link itself.
        XCTAssertFalse(WitnessConsentPrompt.shouldPrompt(account: nil,
                                                         hasOutstandingObligation: true))
    }

    func testAGrantedAccountIsNeverRePrompted() {
        // Mutant that must die: drop the granted check — a member who said
        // yes gets asked again forever.
        XCTAssertFalse(WitnessConsentPrompt.shouldPrompt(account: account(granted: true),
                                                         hasOutstandingObligation: true))
    }

    func testAnUngrantedAccountIsPromptedOnlyAtAnObligation() {
        // D1 ruled: at the next obligation that needs witnessing — the moment
        // consent has a visible purpose. Not at app open, not from nowhere.
        // Mutant that must die: invert (or drop) the obligation condition.
        XCTAssertTrue(WitnessConsentPrompt.shouldPrompt(account: account(granted: false),
                                                        hasOutstandingObligation: true))
        XCTAssertFalse(WitnessConsentPrompt.shouldPrompt(account: account(granted: false),
                                                         hasOutstandingObligation: false))
    }
}
