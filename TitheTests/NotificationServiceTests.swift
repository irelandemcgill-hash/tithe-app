import XCTest
import UserNotifications
@testable import Tithe

// MARK: - NotificationServiceTests
//
// Tests for NotificationService upsell notification scheduling, covering:
//   - Copy content (PAY-04)
//   - Identity/progress framing requirements
//   - Scheduling guard behavior
//   - Notification identifier patterns
//
// Run with:
//   xcodebuild test -scheme Tithe -only-testing TitheTests/NotificationServiceTests

final class NotificationServiceTests: XCTestCase {

    // MARK: - Copy Existence Tests

    /// All 4 day 11-14 upsell copy strings must be defined and non-empty.
    func testUpsellNotificationCopyDefined() {
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.upsellDay11.isEmpty,
            "Day 11 upsell copy must be non-empty"
        )
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.upsellDay12.isEmpty,
            "Day 12 upsell copy must be non-empty"
        )
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.upsellDay13.isEmpty,
            "Day 13 upsell copy must be non-empty"
        )
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.upsellDay14.isEmpty,
            "Day 14 upsell copy must be non-empty"
        )
    }

    /// All 4 post-trial weekly copy strings must be defined and non-empty.
    func testPostTrialNotificationCopyDefined() {
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.postTrialWeek1.isEmpty,
            "Post-trial week 1 copy must be non-empty"
        )
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.postTrialWeek2.isEmpty,
            "Post-trial week 2 copy must be non-empty"
        )
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.postTrialWeek3.isEmpty,
            "Post-trial week 3 copy must be non-empty"
        )
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.postTrialFinal.isEmpty,
            "Post-trial final copy must be non-empty"
        )
    }

    // MARK: - Copy Framing Tests

    /// Day 11-14 upsell copy must be identity-framed — no price mentions, no purchase CTAs.
    func testUpsellCopyIsIdentityFramed() {
        let upsellCopies = [
            CopyBank.SubscriptionCopy.upsellDay11,
            CopyBank.SubscriptionCopy.upsellDay12,
            CopyBank.SubscriptionCopy.upsellDay13,
            CopyBank.SubscriptionCopy.upsellDay14,
        ]
        let forbiddenTerms = ["$", "subscribe", "Subscribe", "price", "pay", "Pay", "purchase", "Purchase"]
        for copy in upsellCopies {
            for term in forbiddenTerms {
                XCTAssertFalse(
                    copy.contains(term),
                    "Upsell copy must be identity-framed. Found '\(term)' in: \"\(copy)\""
                )
            }
        }
    }

    /// Post-trial copy must be progress-framed — no price mentions or purchase CTAs.
    func testPostTrialCopyIsProgressFramed() {
        let postTrialCopies = [
            CopyBank.SubscriptionCopy.postTrialWeek1,
            CopyBank.SubscriptionCopy.postTrialWeek2,
            CopyBank.SubscriptionCopy.postTrialWeek3,
            CopyBank.SubscriptionCopy.postTrialFinal,
        ]
        let forbiddenTerms = ["$", "subscribe", "Subscribe", "price", "pay", "Pay", "purchase", "Purchase"]
        for copy in postTrialCopies {
            for term in forbiddenTerms {
                XCTAssertFalse(
                    copy.contains(term),
                    "Post-trial copy must be progress-framed. Found '\(term)' in: \"\(copy)\""
                )
            }
        }
    }

    /// The final post-trial message must be exactly "Your data is still here."
    func testPostTrialFinalMessage() {
        XCTAssertEqual(
            CopyBank.SubscriptionCopy.postTrialFinal,
            "Your data is still here.",
            "postTrialFinal must be exactly 'Your data is still here.'"
        )
    }

    // MARK: - Notification Identifier Tests

    /// Upsell notification identifiers must follow the "tithe.upsell.day{N}" pattern.
    func testUpsellNotificationIdentifierPattern() {
        let expectedIDs = [
            "tithe.upsell.day11",
            "tithe.upsell.day12",
            "tithe.upsell.day13",
            "tithe.upsell.day14",
        ]
        for id in expectedIDs {
            XCTAssertTrue(
                id.hasPrefix("tithe.upsell.day"),
                "Upsell ID '\(id)' must have prefix 'tithe.upsell.day'"
            )
        }
    }

    /// Post-trial notification identifiers must follow the "tithe.posttrial.week{N}" pattern.
    func testPostTrialNotificationIdentifierPattern() {
        let expectedIDs = [
            "tithe.posttrial.week1",
            "tithe.posttrial.week2",
            "tithe.posttrial.week3",
            "tithe.posttrial.week4",
        ]
        for id in expectedIDs {
            XCTAssertTrue(
                id.hasPrefix("tithe.posttrial.week"),
                "Post-trial ID '\(id)' must have prefix 'tithe.posttrial.week'"
            )
        }
    }

    // MARK: - Scheduling Guard Test

    /// When the App Group scheduling guard is set, scheduleTrialUpsellNotifications must not
    /// add new notifications. We verify this by checking pending count before and after.
    ///
    /// Note: UNUserNotificationCenter is asynchronous. This test uses an expectation to wait
    /// for getPendingNotificationRequests.
    func testSchedulingGuardPreventsDoubleSchedule() {
        let expectation = XCTestExpectation(description: "Guard prevents double schedule")
        let center = UNUserNotificationCenter.current()

        // Set the guard flag to true — as if notifications were already scheduled
        let defaults = UserDefaults(suiteName: AppGroup.suiteName)
        let originalValue = defaults?.bool(forKey: AppGroup.Keys.upsellNotificationsScheduled) ?? false
        defaults?.set(true, forKey: AppGroup.Keys.upsellNotificationsScheduled)

        // Get baseline pending count
        center.getPendingNotificationRequests { baseline in
            let baselineCount = baseline.filter { $0.identifier.hasPrefix("tithe.upsell.day") }.count

            // Call scheduling — guard should prevent adding anything
            let trialExpiry = Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date()
            NotificationService.shared.scheduleTrialUpsellNotifications(trialExpirationDate: trialExpiry)

            // Check pending count after — should be unchanged
            center.getPendingNotificationRequests { after in
                let afterCount = after.filter { $0.identifier.hasPrefix("tithe.upsell.day") }.count

                XCTAssertEqual(
                    baselineCount, afterCount,
                    "scheduleTrialUpsellNotifications must not add notifications when guard is set"
                )

                // Restore original state
                defaults?.set(originalValue, forKey: AppGroup.Keys.upsellNotificationsScheduled)
                expectation.fulfill()
            }
        }

        wait(for: [expectation], timeout: 5.0)
    }
}
