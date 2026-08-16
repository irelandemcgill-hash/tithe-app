# The Witness, Slice 1 — the matching rule Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Decide, in pure code, whether a credit observed in a member's linked savings account is the transfer that settles a specific obligation.

**Architecture:** Two small `Codable` value types and one pure enum of static functions. **No network, no Plaid calls, no persistence, no UI.** Every rule is a function of its arguments, so every case is pinnable with synthetic data — no bank, no simulator, no fixtures that depend on the weather.

**Tech Stack:** Swift, XCTest. Nothing else.

**Spec:** `.planning/specs/2026-08-13-witness-design.md` — read it first, especially "What Plaid actually provides" and the two positions the design takes.

---

## Why this slice is first, and why it is pure

Founder ruling H: the member moves their own money; Tithe verifies afterward, read-only. Tithe never initiates, transmits, holds, or instructs a financial institution.

**The correctness risk of the whole system lives in this one rule.** A false positive credits a member who never paid — the obligation vanishes and the record lies. A false negative leaves an honest member owing something they already settled, which is the failure that would make someone abandon the product. Both are pure-function bugs, and pure functions are the only part of this system that can be exhaustively tested without a bank.

Slices 2–5 (consent and Transactions enablement, the sync pipe, settlement and attestation, surfaces and stats gating) all depend on this rule being right. Slice 2 in particular is founder- and counsel-gated — it changes what Tithe collects and forces every existing member back through Link — so nothing should touch it until the rule it exists to feed is settled.

---

## Standing context every implementer needs

- **This slice moves no money and touches no member data.** It adds two value types and a rule. If you find yourself writing a network call, a store, or a view, you have left scope.
- **Plaid's sign convention is inverted from intuition: positive is money OUT, negative is money IN.** A credit into savings arrives as a **negative** amount. Getting this backwards would witness withdrawals as deposits — a member who *took money out* of savings would have their obligation cleared. This gets a pinned test and an explicit comment.
- **Authorities:** `.planning/TITHE-UI-SPEC-2026-08-11.md` §2.2 (the voice law), §2.3 (honest numbers only), §3 (avoid-list: no language built around failure).
- **House verification standard:** TDD, test first, watch it fail for the right reason. Mutation-verify every pin, naming the mutant before applying it. Reverts by **inverse edit only** — `git checkout --`, `git reset --hard`, `git clean` are forbidden in this repo's worktrees.
- **Set `TITHE_DD` as its own statement, never as a command prefix.** `VAR=x xcodebuild … -derivedDataPath "$VAR"` passes an *empty* path — the current shell expands `$VAR` before the assignment reaches the child — and xcodebuild silently creates a stray multi-gigabyte tree in Xcode's global location. Use:
  ```bash
  export TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-witness"
  xcodebuild … -derivedDataPath "$TITHE_DD" …
  ```
  The Bash tool does not persist exports across calls, so re-export in each one.
- **Two hazards this repo hit on 2026-08-13, both binding here:**
  1. **The silent green.** A test file absent from the target's Sources build phase compiles nothing and runs nothing while every command reports success. This project uses explicit `PBXBuildFile`/`PBXFileReference` entries. **At the RED step, a *succeeding* build is the failure signal**, and the failure you want is a Swift compile error in the test file — not `Build input file cannot be found`, which aborts before your tests are compiled and proves nothing.
  2. **Time-zone-dependent fixtures.** Any date fixture asserting a day boundary or calendar component pins its zone explicitly. This slice should mostly use absolute `Date(timeIntervalSince1970:)` values, which are zone-free — prefer those.
- **A plan's example tests are a floor, not the pin set.** If a mutant survives the tests written here, add the test that kills it and say so. On 2026-08-13 a prescribed mutant turned out to be *inert* against the implementation; the lane reported it rather than substituting an easier one, and the pin was rewritten. Do that.
- Known flake, unrelated: `KeychainServiceTests` / `LinkedAccountStoreTests` / `MigrationTests` / `ProtectedDataGuardTests` fail on freshly created simulators with `SecItemAdd failed (OSStatus -34018)` (task #47). Scope your runs with `-only-testing:` to avoid them. Report if seen; do not chase.

---

## File structure (locked by this plan)

```
Tithe/Models/WitnessCandidate.swift    ← NEW: the observed credit + the match result (Task 1)
Tithe/Services/WitnessRule.swift       ← NEW: the pure matching rule + the window policy (Task 2, 3)
TitheTests/WitnessRuleTests.swift      ← NEW (Tasks 1, 2, 3)
```

Three files. No changes to any existing source file in this slice.

---

### Task 1: the two values

**Files:**
- Create: `Tithe/Models/WitnessCandidate.swift`
- Create: `TitheTests/WitnessRuleTests.swift`
- Modify: `Tithe.xcodeproj/project.pbxproj` (model → **app** target Sources; test → **TitheTests** Sources, mirroring how `Tithe/Models/Intention.swift` and `TitheTests/IntentionTests.swift` are registered)

- [ ] **Step 1: Write the failing tests**

```swift
import XCTest
@testable import Tithe

final class WitnessRuleTests: XCTestCase {

    func testACreditIsMoneyInAndADebitIsNot() {
        // Plaid's convention, preserved as received: POSITIVE is money OUT,
        // NEGATIVE is money IN. A credit into savings arrives negative.
        XCTAssertTrue(WitnessCandidate.fixture(amount: -25).isMoneyIn,
                      "a negative amount is money arriving — Plaid's convention, not intuition's")
        XCTAssertFalse(WitnessCandidate.fixture(amount: 25).isMoneyIn,
                       "a positive amount is money leaving; a withdrawal must never settle an obligation")
    }

    func testTheMagnitudeIsTheAmountWitnessedRegardlessOfSign() {
        XCTAssertEqual(WitnessCandidate.fixture(amount: -25).magnitude, 25, accuracy: 0.001)
    }

    func testACandidateKnowsWhetherItIsThePostedFormOfAnEarlierSighting() {
        XCTAssertNil(WitnessCandidate.fixture().pendingTransactionID)
        XCTAssertEqual(
            WitnessCandidate.fixture(pendingTransactionID: "pending-1").pendingTransactionID,
            "pending-1",
            "the posted form carries the id of the pending sighting it replaces — without it one transfer looks like two")
    }

    func testAMatchRecordsWhatWasWitnessedAndWhetherItHadSettled() {
        let match = WitnessMatch(obligationID: "ob-1", transactionID: "txn-1",
                                 amount: 25, wasPending: true)
        XCTAssertEqual(match.obligationID, "ob-1")
        XCTAssertEqual(match.transactionID, "txn-1")
        XCTAssertEqual(match.amount, 25, accuracy: 0.001)
        XCTAssertTrue(match.wasPending,
                      "a match on a pending sighting is provisional — the posted form can still contradict it")
    }
}

extension WitnessCandidate {
    static func fixture(
        transactionID: String = "txn-1",
        pendingTransactionID: String? = nil,
        accountID: String = "acct-1",
        amount: Double = -25,
        date: Date = Date(timeIntervalSince1970: 1_760_000_000),
        isPending: Bool = false
    ) -> WitnessCandidate {
        WitnessCandidate(transactionID: transactionID,
                         pendingTransactionID: pendingTransactionID,
                         accountID: accountID, amount: amount,
                         date: date, isPending: isPending)
    }
}
```

The fixture extension is **not** `private` — Tasks 2 and 3 reuse it.

- [ ] **Step 2: Register both files, then run and watch it fail**

Run `plutil -lint Tithe.xcodeproj/project.pbxproj` → expect `OK`.

```bash
export TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-witness"
xcodebuild build-for-testing -scheme Tithe \
  -destination "platform=iOS Simulator,id=<YOUR OWN DEVICE UDID>" \
  -derivedDataPath "$TITHE_DD" COMPILATION_CACHE_ENABLE_CACHING=NO \
  CODE_SIGNING_ALLOWED=NO 2>&1 | tail -20
```

Expected: `error: cannot find 'WitnessCandidate' in scope`. **A succeeding build means the test file is not in the Sources phase — fix that before writing another line.** If you get `Build input file cannot be found`, create the source file on disk first so the compiler reaches your tests.

- [ ] **Step 3: Implement**

```swift
import Foundation

// MARK: - WitnessCandidate

/// A credit observed in the member's linked destination account, reduced to
/// only what the matching rule needs.
///
/// Tithe WITNESSES transfers; it never makes them (founder ruling H). This type
/// describes something that already happened at the member's own bank.
struct WitnessCandidate: Codable, Equatable {
    let transactionID: String
    /// Set when this is the POSTED form of a sighting already seen while
    /// pending. Plaid populates it as `pending_transaction_id`. Without
    /// honouring it, a single transfer is witnessed twice.
    let pendingTransactionID: String?
    let accountID: String
    /// **Plaid's sign convention, preserved exactly as received: POSITIVE is
    /// money OUT of the account, NEGATIVE is money IN.** A credit into savings
    /// is negative. Do not normalise this at the boundary — the raw convention
    /// is what the source of truth uses, and quietly flipping it here would
    /// hide the error rather than prevent it.
    let amount: Double
    let date: Date
    /// Pending transactions are returned by `/transactions/sync` and are what
    /// make the witness fast — the credit is visible as soon as the bank
    /// records it, rather than 1–5 business days later when it posts. Their
    /// name and amount can still change before settling.
    let isPending: Bool

    /// True only for money arriving. A withdrawal of the right size must never
    /// settle an obligation.
    var isMoneyIn: Bool { amount < 0 }

    /// The size of the movement, sign discarded.
    var magnitude: Double { abs(amount) }
}

// MARK: - WitnessMatch

/// The finding that one observed credit settles one outstanding obligation.
struct WitnessMatch: Codable, Equatable {
    let obligationID: String
    let transactionID: String
    /// The magnitude witnessed, always positive.
    let amount: Double
    /// True when the sighting was still pending. A provisional match: the
    /// posted form can still contradict it, and then the match is withdrawn
    /// and the obligation re-surfaces (the integrity-bound settlement pattern
    /// `SettlementService` already uses).
    let wasPending: Bool
}
```

- [ ] **Step 4: Run — expect 4 tests passing.** Confirm all four names appear in your own log.

- [ ] **Step 5: Mutation-verify**, naming each mutant before applying it:
  1. `isMoneyIn` → `amount > 0` → `testACreditIsMoneyInAndADebitIsNot` must fail on **both** assertions.
  2. `magnitude` → `amount` (drop `abs`) → `testTheMagnitudeIsTheAmountWitnessedRegardlessOfSign` must fail.

  Revert each by inverse edit; `git status --porcelain` empty after each.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Models/WitnessCandidate.swift TitheTests/WitnessRuleTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(witness): the observed credit and the match it produces"
```

---

### Task 2: the window policy, and the rule for a single candidate

**Files:**
- Create: `Tithe/Services/WitnessRule.swift`
- Test (append): `TitheTests/WitnessRuleTests.swift`
- Modify: `Tithe.xcodeproj/project.pbxproj`

**The window is a founder-tunable number with a defensible default.** A member who ends a session early on Tuesday might move the money that evening, or on the weekend. Too narrow strands honest members; too wide risks matching an unrelated transfer that happens to be the same amount — and amounts are constrained to $10–$200 in $5 steps, so collisions are plausible rather than theoretical. **The default is 7 days**, which covers "I'll do it this weekend" while keeping the collision surface to a single week. It lives in one named constant so the founder can move it by changing one number.

- [ ] **Step 1: Write the failing tests**

```swift
    // MARK: The window

    func testTheWindowIsSevenDaysAndLivesInOnePlace() {
        XCTAssertEqual(WitnessRule.windowDays, 7,
                       "founder-tunable: covers 'I'll do it this weekend' without widening the collision surface")
    }

    // MARK: Matching one candidate

    /// The obligation: $25, incurred at t=1_000_000.
    private static let incurred = Date(timeIntervalSince1970: 1_000_000)
    private static let obligation = 25.0

    private func matches(_ candidate: WitnessCandidate) -> Bool {
        WitnessRule.settles(candidate: candidate,
                            destinationAccountID: "acct-1",
                            obligationAmount: Self.obligation,
                            incurredAt: Self.incurred)
    }

    func testACreditOfTheRightAmountInsideTheWindowSettles() {
        XCTAssertTrue(matches(.fixture(amount: -25,
                                       date: Self.incurred.addingTimeInterval(3_600))))
    }

    func testACreditIntoADifferentAccountNeverSettles() {
        // Plaid returns transactions for EVERY account on the Item. A member
        // whose checking and savings are at the same bank has both here.
        XCTAssertFalse(matches(.fixture(accountID: "some-other-account", amount: -25,
                                        date: Self.incurred.addingTimeInterval(3_600))),
                       "money arriving in checking is not the member paying into savings")
    }

    func testADebitOfTheRightAmountNeverSettles() {
        XCTAssertFalse(matches(.fixture(amount: 25,
                                        date: Self.incurred.addingTimeInterval(3_600))),
                       "money leaving the account is not the member paying their stake")
    }

    func testAnAmountThatDoesNotMatchToTheCentNeverSettles() {
        XCTAssertFalse(matches(.fixture(amount: -24.99,
                                        date: Self.incurred.addingTimeInterval(3_600))))
        XCTAssertFalse(matches(.fixture(amount: -30,
                                        date: Self.incurred.addingTimeInterval(3_600))))
    }

    func testACreditBeforeTheObligationExistedNeverSettles() {
        XCTAssertFalse(matches(.fixture(amount: -25,
                                        date: Self.incurred.addingTimeInterval(-60))),
                       "a transfer made before the stake was incurred cannot be payment for it")
    }

    func testACreditBeyondTheWindowNeverSettles() {
        let justPast = Self.incurred.addingTimeInterval(Double(WitnessRule.windowDays) * 86_400 + 1)
        XCTAssertFalse(matches(.fixture(amount: -25, date: justPast)))
    }

    func testTheWindowBoundaryIsInclusive() {
        let lastMoment = Self.incurred.addingTimeInterval(Double(WitnessRule.windowDays) * 86_400)
        XCTAssertTrue(matches(.fixture(amount: -25, date: lastMoment)),
                      "the final day of the window still counts — a member who pays on day seven has paid")
    }

    func testACreditAtTheExactMomentOfTheObligationSettles() {
        XCTAssertTrue(matches(.fixture(amount: -25, date: Self.incurred)))
    }
```

- [ ] **Step 2: Run — expect `cannot find 'WitnessRule' in scope`** (a Swift compile error in the test file, not an input-file abort).

- [ ] **Step 3: Implement**

```swift
import Foundation

// MARK: - WitnessRule

/// Decides whether an observed credit is the transfer that settles a given
/// obligation. Pure: no network, no persistence, no clock of its own.
///
/// Tithe never initiates, transmits, holds, or instructs (founder ruling H).
/// This rule reads a movement the member already made at their own bank.
enum WitnessRule {

    /// How long after incurring an obligation a settling transfer will be
    /// recognised. FOUNDER-TUNABLE — change this one number.
    ///
    /// Seven days covers "I'll do it this weekend" without widening the
    /// collision surface: stakes are $10–$200 in $5 steps, so an unrelated
    /// transfer of the identical amount is plausible rather than theoretical,
    /// and every extra day admits more of them.
    static let windowDays = 7

    /// Whether one candidate settles one obligation.
    ///
    /// Deliberately NOT matched on merchant name, category or description:
    /// those are institution-dependent, unstable between pending and posted,
    /// and matching on them would make the rule work at some banks and fail
    /// silently at others.
    static func settles(
        candidate: WitnessCandidate,
        destinationAccountID: String,
        obligationAmount: Double,
        incurredAt: Date
    ) -> Bool {
        // Plaid returns transactions for EVERY account on the Item. A member
        // whose checking and savings are at the same bank has both here, so a
        // credit arriving in CHECKING of the right amount would otherwise
        // settle an obligation the member never paid into savings.
        guard candidate.accountID == destinationAccountID else { return false }
        guard candidate.isMoneyIn else { return false }
        guard abs(candidate.magnitude - obligationAmount) < 0.005 else { return false }
        guard candidate.date >= incurredAt else { return false }
        let deadline = incurredAt.addingTimeInterval(Double(windowDays) * 86_400)
        return candidate.date <= deadline
    }
}
```

- [ ] **Step 4: Run — expect 13 tests in the file (4 from Task 1 + 9 new).**

- [ ] **Step 5: Mutation-verify**, naming each mutant first:
  1. Drop the `isMoneyIn` guard → `testADebitOfTheRightAmountNeverSettles` must fail.
  1a. Drop the `accountID == destinationAccountID` guard → `testACreditIntoADifferentAccountNeverSettles` must fail.
  2. Widen the amount tolerance to `< 1.0` → `testAnAmountThatDoesNotMatchToTheCentNeverSettles` must fail on the `-24.99` case.
  3. Change `candidate.date >= incurredAt` to `>= incurredAt.addingTimeInterval(-86_400)` → `testACreditBeforeTheObligationExistedNeverSettles` must fail.
  4. Change `<= deadline` to `< deadline` → `testTheWindowBoundaryIsInclusive` must fail.

  **If any of these mutants turns out to be inert against your implementation, say so and write the pin that does kill it.** That happened on 2026-08-13 in the Clarity lane — a prescribed mutant could not fail because the guarantee came from statement ordering rather than the condition named.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Services/WitnessRule.swift TitheTests/WitnessRuleTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(witness): the matching rule — direction, amount, window"
```

---

### Task 3: choosing among candidates, and pending → posted

**Files:**
- Modify: `Tithe/Services/WitnessRule.swift`
- Test (append): `TitheTests/WitnessRuleTests.swift`

- [ ] **Step 1: Write the failing tests**

```swift
    // MARK: Choosing among candidates

    func testTheEarliestQualifyingCreditWins() {
        let early = WitnessCandidate.fixture(transactionID: "early", amount: -25,
                                             date: Self.incurred.addingTimeInterval(3_600))
        let late = WitnessCandidate.fixture(transactionID: "late", amount: -25,
                                            date: Self.incurred.addingTimeInterval(90_000))

        let match = WitnessRule.firstMatch(among: [late, early],
                                           destinationAccountID: "acct-1",
                                           obligationID: "ob-1",
                                           obligationAmount: Self.obligation,
                                           incurredAt: Self.incurred,
                                           alreadySpent: [])

        XCTAssertEqual(match?.transactionID, "early",
                       "the member's first qualifying transfer is the one that settled it")
    }

    func testATransactionThatAlreadySettledSomethingCannotSettleAnother() {
        let candidate = WitnessCandidate.fixture(transactionID: "txn-1", amount: -25,
                                                 date: Self.incurred.addingTimeInterval(3_600))

        XCTAssertNil(WitnessRule.firstMatch(among: [candidate],
                                            destinationAccountID: "acct-1",
                                            obligationID: "ob-2",
                                            obligationAmount: Self.obligation,
                                            incurredAt: Self.incurred,
                                            alreadySpent: ["txn-1"]),
                     "one transfer settles one obligation — otherwise a single $25 movement clears a whole backlog")
    }

    func testThePostedFormOfAnAlreadySpentPendingSightingCannotSettleAnother() {
        // The pending sighting "pending-1" already settled ob-1. Its posted form
        // arrives under a DIFFERENT transactionID — checking only that id would
        // let one transfer settle a second obligation.
        let posted = WitnessCandidate.fixture(transactionID: "posted-1",
                                              pendingTransactionID: "pending-1",
                                              amount: -25,
                                              date: Self.incurred.addingTimeInterval(3_600))

        XCTAssertNil(WitnessRule.firstMatch(among: [posted],
                                            destinationAccountID: "acct-1",
                                            obligationID: "ob-2",
                                            obligationAmount: Self.obligation,
                                            incurredAt: Self.incurred,
                                            alreadySpent: ["pending-1"]),
                     "the same transfer, seen twice, still settles once")
    }

    func testNoQualifyingCandidateProducesNoMatch() {
        XCTAssertNil(WitnessRule.firstMatch(among: [.fixture(amount: 25)],
                                            destinationAccountID: "acct-1",
                                            obligationID: "ob-1",
                                            obligationAmount: Self.obligation,
                                            incurredAt: Self.incurred,
                                            alreadySpent: []))
    }

    func testAMatchOnAPendingSightingIsMarkedProvisional() {
        let pending = WitnessCandidate.fixture(amount: -25,
                                               date: Self.incurred.addingTimeInterval(3_600),
                                               isPending: true)
        XCTAssertEqual(WitnessRule.firstMatch(among: [pending],
                                              destinationAccountID: "acct-1",
                                              obligationID: "ob-1",
                                              obligationAmount: Self.obligation,
                                              incurredAt: Self.incurred,
                                              alreadySpent: [])?.wasPending,
                       true)
    }

    // MARK: Pending becomes posted — one sighting, not two

    func testThePostedFormOfAKnownSightingUpdatesTheMatchRatherThanDuplicatingIt() {
        let existing = WitnessMatch(obligationID: "ob-1", transactionID: "pending-1",
                                    amount: 25, wasPending: true)
        let posted = WitnessCandidate.fixture(transactionID: "posted-1",
                                              pendingTransactionID: "pending-1",
                                              amount: -25, isPending: false)

        let resolved = WitnessRule.reconcile(existing: existing, posted: posted)

        XCTAssertEqual(resolved, .updated(WitnessMatch(obligationID: "ob-1",
                                                       transactionID: "posted-1",
                                                       amount: 25, wasPending: false)),
                       "the same transfer, now settled — it must not read as a second payment")
    }

    func testAPostedAmountThatNoLongerMatchesWithdrawsTheMatch() {
        let existing = WitnessMatch(obligationID: "ob-1", transactionID: "pending-1",
                                    amount: 25, wasPending: true)
        let posted = WitnessCandidate.fixture(transactionID: "posted-1",
                                              pendingTransactionID: "pending-1",
                                              amount: -19, isPending: false)

        XCTAssertEqual(WitnessRule.reconcile(existing: existing, posted: posted), .withdrawn,
                       "the obligation re-surfaces — the same integrity-bound pattern SettlementService already uses")
    }

    func testAPostedTransactionUnrelatedToTheMatchLeavesItAlone() {
        let existing = WitnessMatch(obligationID: "ob-1", transactionID: "pending-1",
                                    amount: 25, wasPending: true)
        let unrelated = WitnessCandidate.fixture(transactionID: "posted-9",
                                                 pendingTransactionID: "pending-9",
                                                 amount: -25, isPending: false)

        XCTAssertEqual(WitnessRule.reconcile(existing: existing, posted: unrelated), .unchanged)
    }
```

- [ ] **Step 2: Run — expect compile errors for `firstMatch`, `reconcile` and `Reconciliation`.**

- [ ] **Step 3: Implement** — add to `WitnessRule`:

```swift
    /// What a posted transaction does to an existing match.
    enum Reconciliation: Equatable {
        /// The same transfer, now settled. Replaces the provisional match.
        case updated(WitnessMatch)
        /// The posted form contradicts the sighting — the obligation
        /// re-surfaces.
        case withdrawn
        /// Unrelated to this match.
        case unchanged
    }

    /// The earliest qualifying credit, or nil.
    ///
    /// `alreadySpent` carries the transaction ids that have settled other
    /// obligations. One transfer settles one obligation — without this, a
    /// single $25 movement would clear an entire backlog of $25 stakes.
    static func firstMatch(
        among candidates: [WitnessCandidate],
        destinationAccountID: String,
        obligationID: String,
        obligationAmount: Double,
        incurredAt: Date,
        alreadySpent: Set<String>
    ) -> WitnessMatch? {
        candidates
            .filter { candidate in
                // Both ids, not just one. When a PENDING sighting settled an
                // obligation and its POSTED form arrives, the posted row carries
                // a different transactionID — checking only that id would let the
                // same transfer settle a second obligation.
                if alreadySpent.contains(candidate.transactionID) { return false }
                if let pendingID = candidate.pendingTransactionID,
                   alreadySpent.contains(pendingID) { return false }
                return true
            }
            .filter { settles(candidate: $0,
                              destinationAccountID: destinationAccountID,
                              obligationAmount: obligationAmount,
                              incurredAt: incurredAt) }
            .min(by: { $0.date < $1.date })
            .map {
                WitnessMatch(obligationID: obligationID,
                             transactionID: $0.transactionID,
                             amount: $0.magnitude,
                             wasPending: $0.isPending)
            }
    }

    /// Resolves a posted transaction against a match made while it was pending.
    ///
    /// Plaid sets `pending_transaction_id` on the posted form. Ignoring it
    /// would witness one transfer twice: once pending, once posted.
    static func reconcile(existing: WitnessMatch, posted: WitnessCandidate) -> Reconciliation {
        guard posted.pendingTransactionID == existing.transactionID else { return .unchanged }
        guard posted.isMoneyIn,
              abs(posted.magnitude - existing.amount) < 0.005 else { return .withdrawn }
        return .updated(WitnessMatch(obligationID: existing.obligationID,
                                     transactionID: posted.transactionID,
                                     amount: posted.magnitude,
                                     wasPending: false))
    }
```

- [ ] **Step 4: Run — expect 21 tests in the file (13 + 8 new).**

- [ ] **Step 5: Mutation-verify**, naming each mutant first:
  1. `.min(by:)` → `.first` → `testTheEarliestQualifyingCreditWins` must fail.
  2. Remove the `alreadySpent` `transactionID` check → `testATransactionThatAlreadySettledSomethingCannotSettleAnother` must fail.
  2a. Remove ONLY the `pendingTransactionID` half of the `alreadySpent` filter → `testThePostedFormOfAnAlreadySpentPendingSightingCannotSettleAnother` must fail while the plain-id test stays green (the two halves are independently load-bearing).
  3. In `reconcile`, return `.updated` instead of `.withdrawn` on an amount mismatch → `testAPostedAmountThatNoLongerMatchesWithdrawsTheMatch` must fail.
  4. In `reconcile`, drop the `pendingTransactionID == existing.transactionID` guard → `testAPostedTransactionUnrelatedToTheMatchLeavesItAlone` must fail.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Services/WitnessRule.swift TitheTests/WitnessRuleTests.swift
git commit -m "feat(witness): earliest-wins selection and pending-to-posted reconciliation"
```

---

### Task 4: gate

- [ ] **Step 1: Raise the floor.** Count the test cases added across `TitheTests/WitnessRuleTests.swift` in this lane's full diff. Read the current `MIN_IOS_TESTS` from `scripts/ship-check.sh` **yourself** rather than trusting a number here. Raise it by exactly that delta, with a house comment naming the lane, the new tests, and the mutants that verified them.

- [ ] **Step 2: Run the gate under the house protocol.**
  - Acquire the keyed owner-file lock: write `lane=witness pid=$$ acquired=<ISO time>` to `~/.tithe-gate.lock`. **If it exists and names another lane, do not proceed** — poll until it clears (staleness is mtime >45 min AND no builds running). Never delete another lane's lock.
  - Lane-private `TITHE_DD`, per-run `/tmp` log path. The gate's iOS leg uses the shared `iPhone 17` — the one time that device is correct.
  - **A fresh worktree has no `backend/functions/node_modules`**, and the gate's backend leg then fails with `jest: command not found`. Run `npm ci` there first.
  - **Verify your own new test names appear in the gate's own iOS log** — stale-bundle detection.
  - Release the lock **only after** re-reading the owner file and confirming it still names your lane.

- [ ] **Step 3: Report. Do not merge and do not push.**

---

## Self-review

**Spec coverage:** `WitnessCandidate` / `WitnessMatch` → Task 1 · sign convention → Task 1 (type + pin) · the four match conditions → Task 2 · earliest-wins → Task 3 · uniqueness via `alreadySpent` → Task 3 · pending→posted reconciliation and withdrawal → Task 3 · the window as a founder-tunable constant → Task 2.

**Deliberately out of this slice, and specced elsewhere:** the link-token change and re-consent (Slice 2), `/transactions/refresh` and `SYNC_UPDATES_AVAILABLE` (Slice 3), settlement wiring and the attestation fallback (Slice 4), the §8.9 surfaces and community-stats gating (Slice 5). This plan adds **no** network call, **no** store, and **no** view — if an implementer writes one, the review should reject it.

**Placeholder scan:** none. The one genuinely open product judgement — the window width — is resolved to a named constant with a defensible default and its reasoning written at the site, rather than left as a TBD. The founder can change one number.

**Type consistency:** `WitnessCandidate` / `WitnessMatch` / `WitnessRule.settles` / `firstMatch` / `reconcile` / `Reconciliation` / `windowDays` are used with identical names in every task. `WitnessCandidate.fixture` is defined non-private in Task 1's test file and reused in Tasks 2 and 3.

**The known limit of this slice, stated rather than hidden:** the rule cannot distinguish a member's stake payment from an unrelated transfer of the same amount into the same account inside the window. Nothing available in Transactions data can — description and category are institution-dependent and unstable. The mitigations are the narrow window, cent-exact matching, and one-transfer-one-obligation. Slice 4 must not present a witnessed match as proof of intent; it is evidence that a qualifying movement occurred.
