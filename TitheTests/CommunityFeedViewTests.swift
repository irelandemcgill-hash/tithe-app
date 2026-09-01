import XCTest
@testable import Tithe

// MARK: - CommunityFeedViewTests
//
// Community peer feed (J.2 override / spec §6). Pure-derivation tests only —
// same convention `CommunityFeedTests.swift` established for
// `CommunityEditorial`: the view's decisions are pulled out into
// `CommunityPeerFeedDisplay`/`SharedMomentDisplay` precisely so they are
// table-testable without rendering SwiftUI. Scope per the plan: state
// selection (commNormal vs commQuiet), the feed-card pure derivations, the
// author-view branch, and the ShareMomentSheet config pin.
@MainActor
final class CommunityFeedViewTests: XCTestCase {

    // MARK: - Fixtures

    private func moment(
        id: String = "m1",
        authorUID: String = "author-uid",
        firstName: String = "Alex",
        durationMinutes: Int = 45,
        pathLabel: String = "Fitness",
        sharedAt: Date = Date(timeIntervalSince1970: 1_756_598_400),
        sourceSessionID: String = "session-123",
        reportCount: Int = 0,
        isHidden: Bool = false
    ) -> SharedMoment {
        SharedMoment(
            id: id, authorUID: authorUID, firstName: firstName,
            durationMinutes: durationMinutes, pathLabel: pathLabel,
            sharedAt: sharedAt, sourceSessionID: sourceSessionID,
            reportCount: reportCount, isHidden: isHidden
        )
    }

    private func session(
        id: UUID = UUID(),
        startedAt: Date = Date(timeIntervalSince1970: 1_756_598_000),
        endedAt: Date = Date(timeIntervalSince1970: 1_756_598_400),
        durationSeconds: Int = 2700,
        targetDurationSeconds: Int = 2700,
        outcome: SessionOutcome = .completed
    ) -> FocusSession {
        FocusSession(
            id: id, startedAt: startedAt, endedAt: endedAt,
            durationSeconds: durationSeconds, targetDurationSeconds: targetDurationSeconds,
            selectedAppNames: [], outcome: outcome
        )
    }

    // MARK: - commNormal vs commQuiet (Step 1 / Test scope)

    func testNotQuietBeforeTheFirstLoadSettles_evenWithZeroMoments() {
        // Mutant that must die: dropping the hasLoadedOnce gate would flash
        // "Quiet, so far." before the real fetch response arrives.
        XCTAssertFalse(
            CommunityPeerFeedDisplay.isQuiet(hasLoadedOnce: false, loadFailed: false, momentCount: 0)
        )
    }

    func testNotQuietWhenTheLoadFailed_evenWithZeroMoments() {
        // A failed read is its own honest state (Step 4) — never relabeled
        // "quiet". Mutant that must die: collapsing failure into quiet.
        XCTAssertFalse(
            CommunityPeerFeedDisplay.isQuiet(hasLoadedOnce: true, loadFailed: true, momentCount: 0)
        )
    }

    func testNotQuietWhenMomentsExist() {
        XCTAssertFalse(
            CommunityPeerFeedDisplay.isQuiet(hasLoadedOnce: true, loadFailed: false, momentCount: 3)
        )
    }

    func testQuietOnlyWhenLoadedNotFailedAndEmpty() {
        XCTAssertTrue(
            CommunityPeerFeedDisplay.isQuiet(hasLoadedOnce: true, loadFailed: false, momentCount: 0)
        )
    }

    func testHeadlineIsCompVerbatimForBothStates() {
        XCTAssertEqual(CommunityPeerFeedDisplay.headline(isQuiet: false), "Members, this week.")
        XCTAssertEqual(CommunityPeerFeedDisplay.headline(isQuiet: true), "Quiet, so far.")
    }

    func testQuietSublineIsCompVerbatim() {
        XCTAssertEqual(CommunityPeerFeedCopy.quietSubline, "What members share lands here.")
    }

    func testPresenceLabelIsCompVerbatim() {
        XCTAssertEqual(CommunityPeerFeedCopy.reclaimingRightNow, "reclaiming right now")
    }

    func testShareRowCopyIsCompVerbatim() {
        XCTAssertEqual(CommunityPeerFeedCopy.shareRowPrompt, "Show where yours went.")
        XCTAssertEqual(CommunityPeerFeedCopy.shareRowLabel, "Share")
    }

    // MARK: - Honest failure state (Step 4) — matches Clarity's grammar

    func testFeedUnreachableCopyMatchesTheHouseUnreadableGrammar() {
        XCTAssertEqual(CommunityPeerFeedCopy.feedUnreachable, "We can't read the feed right now.")
    }

    // MARK: - SharedMomentDisplay.line / .meta (pure, table-tested)

    func testLineNamesFirstNameDurationAndPath() {
        let m = moment(firstName: "Jordan", durationMinutes: 90, pathLabel: "Philanthropy")
        XCTAssertEqual(SharedMomentDisplay.line(for: m), "Jordan reclaimed 1h 30m toward Philanthropy.")
    }

    func testLineNeverMentionsForbiddenSymbols() {
        // Mutant that must die: a future edit that starts interpolating
        // amount/charity/habit/goal/cause into the line.
        let m = moment()
        let lowered = SharedMomentDisplay.line(for: m).lowercased()
        for word in ["amount", "charity", "habit", "goal", "cause", "custom", "$"] {
            XCTAssertFalse(lowered.contains(word), "line() must never mention '\(word)'")
        }
    }

    func testMetaUnderOneMinuteReadsJustNow() {
        let now = Date(timeIntervalSince1970: 1_756_598_430)  // +30s
        XCTAssertEqual(SharedMomentDisplay.meta(for: moment(), now: now), "just now")
    }

    func testMetaUnderOneHourReadsMinutesAgo() {
        let now = Date(timeIntervalSince1970: 1_756_598_400 + 60 * 15)  // +15m
        XCTAssertEqual(SharedMomentDisplay.meta(for: moment(), now: now), "15m ago")
    }

    func testMetaUnderOneDayReadsHoursAgo() {
        let now = Date(timeIntervalSince1970: 1_756_598_400 + 3600 * 5)  // +5h
        XCTAssertEqual(SharedMomentDisplay.meta(for: moment(), now: now), "5h ago")
    }

    func testMetaAtOneDayOrLaterFallsBackToTheAbbreviatedDate() {
        let now = Date(timeIntervalSince1970: 1_756_598_400 + 86400 * 3)  // +3d
        let meta = SharedMomentDisplay.meta(for: moment(), now: now)
        XCTAssertFalse(meta.hasSuffix("ago"))
    }

    // MARK: - Author view (Step 3 / Screen Interrogation: own moment)

    func testIsOwnMomentTrueWhenAuthorUIDMatchesCurrentUID() {
        XCTAssertTrue(SharedMomentDisplay.isOwnMoment(moment: moment(authorUID: "u1"), currentUID: "u1"))
    }

    func testIsOwnMomentFalseWhenAuthorUIDDiffers() {
        XCTAssertFalse(SharedMomentDisplay.isOwnMoment(moment: moment(authorUID: "u1"), currentUID: "u2"))
    }

    func testIsOwnMomentFalseWhenSignedOut() {
        // Mutant that must die: force-unwrapping or defaulting a nil
        // currentUID to "" and accidentally matching an empty authorUID.
        XCTAssertFalse(SharedMomentDisplay.isOwnMoment(moment: moment(authorUID: ""), currentUID: nil))
    }

    // MARK: - Path icon (decorative-only, no fabricated imagery)

    func testPathIconMapsAllThreeAllowedLabels() {
        XCTAssertEqual(SharedMomentDisplay.iconName(forPathLabel: "Future"), "building.columns.fill")
        XCTAssertEqual(SharedMomentDisplay.iconName(forPathLabel: "Fitness"), "figure.run")
        XCTAssertEqual(SharedMomentDisplay.iconName(forPathLabel: "Philanthropy"), "heart.fill")
    }

    func testPathIconFallsBackHonestlyForAnUnknownLabel() {
        // Never crashes on a label outside the allowlist (defense in depth —
        // the rules already forbid this server-side).
        XCTAssertEqual(SharedMomentDisplay.iconName(forPathLabel: "Anything Else"), "building.columns.fill")
    }

    // MARK: - "Show where yours went." session selection

    func testMostRecentCompletedSessionSkipsEarlyExitsAndInterruptions() {
        let completed1 = session(endedAt: Date(timeIntervalSince1970: 100), outcome: .completed)
        let earlyExit = session(endedAt: Date(timeIntervalSince1970: 200), outcome: .earlyExit)
        let completed2 = session(endedAt: Date(timeIntervalSince1970: 300), outcome: .completed)
        let interrupted = session(endedAt: Date(timeIntervalSince1970: 400), outcome: .interrupted)

        let result = CommunityPeerFeedDisplay.mostRecentCompletedSession(
            in: [completed1, earlyExit, completed2, interrupted]
        )
        // Mutant that must die: taking `.last` unfiltered would return the
        // interrupted session instead of the most recent COMPLETED one.
        XCTAssertEqual(result?.id, completed2.id)
    }

    func testMostRecentCompletedSessionIsNilWhenNoneCompleted() {
        let onlyEarlyExit = session(outcome: .earlyExit)
        XCTAssertNil(CommunityPeerFeedDisplay.mostRecentCompletedSession(in: [onlyEarlyExit]))
    }

    func testMostRecentCompletedSessionIsNilForEmptyHistory() {
        XCTAssertNil(CommunityPeerFeedDisplay.mostRecentCompletedSession(in: []))
    }

    // MARK: - ShareMomentSheet config pin (opt-in, OFF by default — Step 1)

    func testShareMomentSheetDefaultsToOptedOut() {
        // The named config pin itself: a future edit that flips the sheet's
        // initial toggle state to `true` (share-by-default) fails this test
        // directly, before it ever reaches a device.
        XCTAssertFalse(ShareMomentSheet.defaultIsOptedIn)
    }

    // MARK: - "a member" fallback stays exactly as shipped (founder copy queue)
    //
    // Task 2's review confirmed this fallback is queued for founder copy
    // review and must not be changed or reworded by this task. Pinned here
    // too (in addition to CommunityServiceTests' own coverage) because this
    // is the surface that actually calls `deriveFirstName` for a real share.

    func testDeriveFirstNameFallbackIsUnchanged() {
        XCTAssertEqual(CommunityFeedService.deriveFirstName(fromDisplayName: ""), "a member")
        XCTAssertEqual(CommunityFeedService.deriveFirstName(fromDisplayName: "   "), "a member")
    }
}
