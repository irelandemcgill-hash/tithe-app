# Trial-Ending Notice Implementation Plan (ruling G1)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Restore the commerce notice the Home rebuild dropped — a member in the last days of trial learns the fact and has a path to plans, without being nudged.

**Architecture:** A pure `TrialNotice.state(daysRemaining:isSubscribed:)` decides everything; a small contextual module in Home's record section renders what it returns and nothing else. No new storage, no new service — `SubscriptionService.trialDaysRemaining` already exists and `PaywallView` is already the destination.

**Tech Stack:** SwiftUI, StoreKit-backed `SubscriptionService`, XCTest.

---

## Why this exists

Slice B's review found the one member-facing regression in the Home rebuild. `TrialBannerCardView` (now deleted, recoverable from git history) fired at `trialDaysRemaining <= 4`, re-appeared each day (its dismissal was keyed to the day count, so dismissing day 4 did not silence day 3), and carried the only in-Home path to `PaywallView`.

What survives is `HomeView.evaluateUpsell()` (`Tithe/Screens/Home/HomeView.swift:1082-1088`): fires once at `trialDaysRemaining <= 3`, gated by `@AppStorage("tithe.upsell.dismissed") hasSeenUpsell` (`:139`) — a permanent flag. Dismiss it once and days 2, 1 and 0 pass in silence with no route to plans.

Founder ruling **G1**: commission a replacement — §22-compliant contextual module, states the fact without exhortation (§2.2), one path to plans, disappears when the trial ends or the member subscribes. **Copy goes to the founder before it ships.**

## Design constraints this must satisfy

- **§22 scope guardrail:** Home carries contextual modules only. This one renders during the final trial days and at no other time — it is not a permanent surface.
- **§2.2 (no cheering, no pressure):** state the fact. No countdown urgency, no "don't lose your progress", no exclamation. The register that survived every other copy pass: plain, member's own frame.
- **§3 avoid-list:** no streak/loss/guilt vocabulary.
- **The upsell modal stays.** This module is the persistent, quiet notice; the modal is the one-time interruption. They must not both fire on the same day — the module's presence is what makes the modal unnecessary, so this plan retires the modal's trigger and keeps the modal itself for the paywall route.

## File structure

```
Tithe/Screens/Home/TrialNotice.swift        ← NEW: the pure state + the module (Tasks 1, 2)
Tithe/Screens/Home/HomeView.swift           ← MODIFY: mount it, retire evaluateUpsell's trigger (Task 3)
Tithe/Utilities/CopyBank.swift              ← MODIFY: CopyBank.Trial (Task 2)
TitheTests/TrialNoticeTests.swift           ← NEW (Tasks 1, 2)
```

---

### Task 1: `TrialNotice.state` — the pure decision

**Files:** Create `Tithe/Screens/Home/TrialNotice.swift`; Test `TitheTests/TrialNoticeTests.swift`

- [ ] **Step 1: Write the failing tests**

```swift
import XCTest
@testable import Tithe

/// SEAM: when the notice appears, and when it must not. The surface it
/// replaces failed the other way — it went silent for the last three days of
/// a member's trial because a single dismissal set a permanent flag.
final class TrialNoticeTests: XCTestCase {

    func testTheNoticeAppearsOnEachOfTheFinalDays() {
        for day in 0...4 {
            XCTAssertNotNil(TrialNotice.state(daysRemaining: day, isSubscribed: false),
                            "day \(day) of the trial's end must carry the notice — the deleted banner ran 4 down to 0")
        }
    }

    func testTheNoticeIsAbsentEarlyInTheTrial() {
        XCTAssertNil(TrialNotice.state(daysRemaining: 5, isSubscribed: false),
                     "§22: this is a contextual module, not a permanent fixture")
        XCTAssertNil(TrialNotice.state(daysRemaining: 14, isSubscribed: false))
    }

    func testASubscribedMemberNeverSeesIt() {
        for day in 0...4 {
            XCTAssertNil(TrialNotice.state(daysRemaining: day, isSubscribed: true),
                         "a member who already subscribed is not being sold to")
        }
    }

    func testTheFinalDayReadsDifferentlyFromTheDaysBefore() {
        guard case .lastDay = TrialNotice.state(daysRemaining: 0, isSubscribed: false) else {
            return XCTFail("day zero is its own state — '0 days left' is not a sentence")
        }
        guard case .daysLeft(let n) = TrialNotice.state(daysRemaining: 3, isSubscribed: false) else {
            return XCTFail("days 1...4 carry their count")
        }
        XCTAssertEqual(n, 3)
    }

    func testANegativeOrExpiredTrialShowsNothing() {
        XCTAssertNil(TrialNotice.state(daysRemaining: -1, isSubscribed: false),
                     "the trial is over; the paywall owns that member, not a Home module")
    }
}
```

- [ ] **Step 2: Run — expect `cannot find 'TrialNotice' in scope`**

```bash
TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-trial" \
xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17' \
  -only-testing:TitheTests/TrialNoticeTests -derivedDataPath "$TITHE_DD" \
  COMPILATION_CACHE_ENABLE_CACHING=NO 2>&1 | tail -15
```

- [ ] **Step 3: Implement the decision**

```swift
import SwiftUI

/// The trial-ending notice (founder ruling G1). Replaces the deleted
/// `TrialBannerCardView`, whose job — telling a member their trial is ending
/// and offering one route to plans — no surviving surface did.
enum TrialNotice {

    /// What the notice says, or nothing at all.
    enum State: Equatable {
        /// 1...4 days remain.
        case daysLeft(Int)
        /// The trial ends today. "0 days left" is not a sentence.
        case lastDay
    }

    /// The final stretch, matching the deleted banner's window exactly.
    static let noticeWindowDays = 4

    /// Pure. nil means render nothing — §22: this module exists only in its
    /// window, and a member who subscribed or whose trial already ended is
    /// not in it.
    static func state(daysRemaining: Int, isSubscribed: Bool) -> State? {
        guard !isSubscribed else { return nil }
        guard daysRemaining >= 0, daysRemaining <= noticeWindowDays else { return nil }
        return daysRemaining == 0 ? .lastDay : .daysLeft(daysRemaining)
    }
}
```

- [ ] **Step 4: Run — expect PASS (5 tests)**

- [ ] **Step 5: Mutation-verify (two)**

(a) Add a `hasSeenNotice` flag term so it fires once — expect `testTheNoticeAppearsOnEachOfTheFinalDays` to fail on the later days, naming the exact regression this task reverses.
(b) Drop the `isSubscribed` guard — expect `testASubscribedMemberNeverSeesIt` to fail.
Revert each by inverse edit; clean tree between.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Screens/Home/TrialNotice.swift TitheTests/TrialNoticeTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(trial): TrialNotice.state — the notice window, pinned on every final day"
```

---

### Task 2: the copy and the module

**Files:** Modify `Tithe/Utilities/CopyBank.swift`; Modify `Tithe/Screens/Home/TrialNotice.swift`; Test (append) `TitheTests/TrialNoticeTests.swift`

**Copy goes to the founder before this ships** (the ruling says so). These are the proposed strings — plain fact, no urgency, no exhortation:

```swift
// MARK: - Trial (the G1 ending notice)
// pending review — commerce copy, founder reads verbatim
enum Trial {
    /// 1...4 days. Placeholder: the day count and its noun.
    static func daysLeft(_ days: Int) -> String {
        "\(days) \(days == 1 ? "day" : "days") left in your trial."
    }
    static let lastDay = "Your trial ends today."
    /// The one route to plans. A destination, not a demand.
    static let seePlans = "See plans"
}
```

Rejected on purpose, recorded so the choice is visible: "Don't lose your reclaimed hours" (loss framing, §3), "Only 2 days left!" (urgency, §2.2), "Upgrade now to keep going" (exhortation).

- [ ] **Step 1: Write the failing copy tests**

```swift
    func testTheNoticeCopyStatesAFactAndNothingMore() {
        XCTAssertEqual(CopyBank.Trial.daysLeft(3), "3 days left in your trial.")
        XCTAssertEqual(CopyBank.Trial.daysLeft(1), "1 day left in your trial.",
                       "the singular noun — '1 days' is the kind of slip a member reads as carelessness")
        XCTAssertEqual(CopyBank.Trial.lastDay, "Your trial ends today.")
        XCTAssertEqual(CopyBank.Trial.seePlans, "See plans")
    }

    func testTheNoticeCarriesNoUrgencyOrLossVocabulary() {
        let all = [CopyBank.Trial.daysLeft(2), CopyBank.Trial.lastDay, CopyBank.Trial.seePlans]
        for line in all {
            for banned in ["!", "lose", "losing", "hurry", "now", "don't", "expire", "last chance", "upgrade"] {
                XCTAssertFalse(line.localizedCaseInsensitiveContains(banned),
                               "§2.2/§3: '\(banned)' in '\(line)' — this module states a fact, it does not press")
            }
        }
    }
```

- [ ] **Step 2: Run — expect FAIL (`Trial` not found)**
- [ ] **Step 3: Add the `Trial` enum to `CopyBank` exactly as above**
- [ ] **Step 4: Run — expect PASS**

- [ ] **Step 5: Build the module** in `TrialNotice.swift` — a quiet row, not a card, so it reads as part of Home's record rather than an ad:

```swift
struct TrialNoticeRow: View {
    let state: TrialNotice.State
    let seePlans: () -> Void

    private var line: String {
        switch state {
        case .daysLeft(let days): return CopyBank.Trial.daysLeft(days)
        case .lastDay:            return CopyBank.Trial.lastDay
        }
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: TitheSpacing.md) {
            Text(line)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheTabsTheme.inkSoft)
            Spacer(minLength: TitheSpacing.sm)
            Button(action: seePlans) {
                Text(CopyBank.Trial.seePlans)
                    .font(TitheTypography.labelSmall)
                    .foregroundColor(TitheTabsTheme.tabActive)
            }
            .buttonStyle(PressOpacityStyle())
        }
        .padding(.vertical, TitheSpacing.md)
        .contentShape(Rectangle())
    }
}
```

- [ ] **Step 6: Mutation-verify the copy pin** — change `daysLeft` to always use the plural noun; expect the singular assertion to fail. Revert.

- [ ] **Step 7: Commit**

---

### Task 3: mount it, and retire the one-shot trigger

**Files:** Modify `Tithe/Screens/Home/HomeView.swift`

- [ ] **Step 1: Mount in the record section**, beneath the unsettled line — where Home's other quiet facts live, and inside the region `showsRecord(for:)` already gates, so it inherits the empty/unreadable rules for free:

```swift
if let trial = TrialNotice.state(daysRemaining: subscriptionService.trialDaysRemaining,
                                 isSubscribed: subscriptionService.isSubscribed) {
    TrialNoticeRow(state: trial) { showPaywall = true }
}
```

Use the app's real subscribed accessor — read `SubscriptionService` and use whatever it exposes (`isSubscribed`/`hasEntitlement`/equivalent); do not invent a name.

- [ ] **Step 2: Retire the modal's automatic trigger.** `evaluateUpsell()` (`:1082`) and its `.task`/`onChange` callers (`:557`, `:561`) fire a one-time modal in the same window this module now covers permanently. Delete the automatic trigger and the `hasSeenUpsell` flag; **keep `PaywallView` and the presentation path** — the module's button is now what opens it. State in the commit message that the modal's job moved to the row.

- [ ] **Step 3: Pin the mount rule** — a test asserting the row renders exactly where `showsRecord(for:)` is true and the state is non-nil (table over the eleven Home states), the shape `HomeViewTests` already uses.

- [ ] **Step 4: Mutation-verify** — mount the row outside the record gate; expect the empty/unreadable rows to fail.

- [ ] **Step 5: Screenshots** — days 4, 1, and 0 on a lane-private simulator clone, light and espresso, into `.planning/review-shots/trial-notice/`. These go to the founder with the copy.

- [ ] **Step 6: Full gate** under the house protocol (keyed owner-file lock, lane-private `TITHE_DD`, verify your test names in your own gate log), floor **949** → land exactly, house comment. Commit.

---

### Task 4: review

- [ ] Dispatch the code-reviewer. Highest-value targets: a member who subscribes mid-trial still seeing the row; the row surviving past day 0; the deleted `evaluateUpsell` leaving a dangling paywall path; and whether removing `hasSeenUpsell` orphans a stored key (if so, purge it in `OnboardingStore.clear()` with the task-#42 marker).

---

## Self-review

**Spec coverage:** renders only in the final days → Task 1 · states the fact without exhortation → Task 2 (with a banned-vocabulary sweep, not just a pin) · one path to plans → Task 2's button + Task 3's mount · disappears on subscribe or trial end → Task 1's two guards · copy to the founder before shipping → Task 3 Step 5 delivers copy + screenshots.

**Placeholder scan:** none. The one unresolved name (`SubscriptionService`'s subscribed accessor) is called out explicitly with instructions to read rather than invent.

**Type consistency:** `TrialNotice.State` / `TrialNotice.state(daysRemaining:isSubscribed:)` / `TrialNoticeRow(state:seePlans:)` / `CopyBank.Trial` used identically across tasks.

**Deliberate scope exclusion:** this plan does not touch pricing, the paywall's own copy, or StoreKit configuration. It restores a notice and a route.
