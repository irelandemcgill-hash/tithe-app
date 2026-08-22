# The Witness, Slice 4 — the consequence moment under Ruling H: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn a witnessed transfer into a settled obligation, gate the next session on an unsettled one, and replace the ACH debit authorization with the member's own commitment — so the consequence moment is true under Ruling H.

**Architecture:** Approach A. The witness becomes the savings rail inside `SettlementService` (the Dwolla branch is deleted at both the break and at settlement). Every decision — lifecycle state, the window, the gate, attestation eligibility, public-total eligibility, the transitions — lives in a new pure `ObligationPolicy`, table-tested and mutation-verified like `WitnessRule`. `ConsequenceRecord` stores facts (five optional fields); state is derived, never stored.

**Tech Stack:** Swift 6 / SwiftUI / XCTest (iOS) · Node + jest (backend) · Plaid Transactions (already wired by Slice 3).

**Spec:** `.planning/specs/2026-08-22-witness-slice-4-settlement-design.md` — read it first. Sections 4 (lifecycle), 6 (policy), 8 (the check), 9 (attestation).

## Global Constraints

- **One window, one clock:** `incurredAt + WitnessRule.windowDays` (currently 7). The member's claim extends nothing. Day 7 inclusive; day 8 refused.
- **Never settle on a word alone** where the witness can operate. `settledAt` is set only by a verified match or by attestation where `canAttest` is true.
- **Attestation only where the witness structurally cannot operate** (Ruling C): `canAttest(.available) == false`, always.
- **Attested amounts never reach a public total:** `countsTowardPublicTotal` is verified-only, and every stats surface must call it.
- **Grandfather:** obligations incurred before `ObligationPolicy.witnessLaunchDate` never gate.
- **Both session entry points gate** through the one existing precondition `canStartSession(source:)` (SessionService.swift:198; callers at :252 and :387).
- **Tithe never initiates, transmits, holds, or instructs.** No transfer call survives this slice.
- **No deploy.** The backend delta rides the founder's next deploy with Slices 2–3.
- **Commitment wording is the founder's** — the plan ships a draft pinned as a placeholder-of-record; the founder's final text replaces it in one edit and one pin before merge.
- **House verification standard:** TDD (RED for the right reason), named mutants killed and reverted by inverse edit, both full suites at the gate, floors verified by execution. iOS hazards: pbxproj needs **4 entries per new file**; `TITHE_DD` exported as its own statement; Keychain suites are the fresh-simulator flake (#47) — scope runs with `-only-testing:` where noted.
- **Branch:** `witness-slice-4` from the tip of `ui-ux-audit-polish`, worktree `.claude/worktrees/witness-slice-4`, one writer.

---

## File Structure

| File | Action | Responsibility |
|---|---|---|
| `Tithe/Models/ConsequenceRecord.swift` | Modify | Five optional witness fields; decode/encode/memberwise init |
| `Tithe/Services/ObligationPolicy.swift` | **Create** | Pure: `ObligationState`, `WitnessCapability`, state derivation, window, gate, attestation + public-total rules, the five transitions |
| `TitheTests/ObligationPolicyTests.swift` | **Create** | Table tests + mutants for everything above |
| `Tithe/Services/SessionService.swift` | Modify | `canStartSession` gains the obligation gate via an injected closure |
| `TitheTests/SessionGateTests.swift` | **Create** | Both entry points refuse when gated |
| `Tithe/Services/ConsequenceService.swift` | Modify | The break records `.owed` for savings, always; the initiate branch is deleted |
| `backend/functions/index.js` | Modify | `witnessCheck`: `refresh` flag, `capability` in the response, reconcile wired → `updated`/`withdrawn` |
| `backend/functions/__tests__/witnessCheck.test.js` | Modify | Pins for the three backend deltas |
| `Tithe/Services/WitnessCheckService.swift` | Modify | Decode `capability` + `withdrawn`; the callable wrapper `check(obligation:refresh:)` |
| `TitheTests/WitnessCheckServiceTests.swift` | Modify | Decode pins for the new fields |
| `Tithe/Services/SettlementService.swift` | Modify | `settleSavings` → the witness via an injected closure; `runWitnessMaintenance(now:)`; new `SettleResult` cases |
| `TitheTests/SettlementWitnessTests.swift` | **Create** | The savings path and maintenance through the closure seam |
| `Tithe/TitheApp.swift` | Modify | Foreground hook calls `runWitnessMaintenance` |
| `Tithe/Utilities/CopyBank.swift` | Modify | §13 `Commitment` |
| `Tithe/Screens/Screen9B_LinkAccounts.swift` | Modify | Commitment replaces `achAuthorizationText`; key retired |
| `TitheTests/CommitmentCopyTests.swift` | **Create** | Verbatim pin |
| `Tithe.xcodeproj/project.pbxproj` | Modify | 4 entries × 5 new files |

---

### Task 1: `ConsequenceRecord` gains the witness facts

**Files:**
- Modify: `Tithe/Models/ConsequenceRecord.swift:140-262`
- Test: `TitheTests/ConsequenceStoreTests.swift` (append a new test class at the end of the file — no pbxproj change)

**Interfaces:**
- Produces: five new `let` properties on `ConsequenceRecord` — `claimedAt: Date?`, `witnessedTransactionID: String?`, `witnessWasPending: Bool?`, `attestedAt: Date?`, `lapsedAt: Date?` — all defaulting to `nil` in the memberwise init, all `decodeIfPresent`. Every later task reads these.

- [ ] **Step 1: Write the failing tests** — append to `TitheTests/ConsequenceStoreTests.swift`:

```swift
// MARK: - Witness facts (Slice 4, Task 1)

final class ConsequenceRecordWitnessFactsTests: XCTestCase {

    private func baseRecord() -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: Date(timeIntervalSince1970: 1_000_000),
                          method: .future, amountOrGoal: 25, goalType: nil, outcome: .owed)
    }

    func testARecordStoredBeforeTheWitnessDecodesWithNoWitnessFacts() throws {
        // The ledger blob written by every prior build has none of these keys.
        // Mutant that must die: decode() instead of decodeIfPresent() on any
        // new key — every existing member's ledger would fail to decode.
        let legacyJSON = Data("""
        {"id":"00000000-0000-0000-0000-000000000001","triggeredAt":1000000,
         "method":"future","amountOrGoal":25,"outcome":"owed"}
        """.utf8)
        let record = try JSONDecoder().decode(ConsequenceRecord.self, from: legacyJSON)
        XCTAssertNil(record.claimedAt)
        XCTAssertNil(record.witnessedTransactionID)
        XCTAssertNil(record.witnessWasPending)
        XCTAssertNil(record.attestedAt)
        XCTAssertNil(record.lapsedAt)
    }

    func testTheWitnessFactsRoundTrip() throws {
        let stamped = ConsequenceRecord(
            id: UUID(), triggeredAt: Date(timeIntervalSince1970: 1_000_000),
            method: .future, amountOrGoal: 25, goalType: nil, outcome: .owed,
            claimedAt: Date(timeIntervalSince1970: 1_000_100),
            witnessedTransactionID: "txn-1", witnessWasPending: true,
            attestedAt: nil, lapsedAt: Date(timeIntervalSince1970: 1_700_000))
        let data = try JSONEncoder().encode(stamped)
        let decoded = try JSONDecoder().decode(ConsequenceRecord.self, from: data)
        XCTAssertEqual(decoded, stamped)
        XCTAssertEqual(decoded.witnessedTransactionID, "txn-1")
        XCTAssertEqual(decoded.witnessWasPending, true)
    }

    func testTheMemberwiseDefaultsAreNil() {
        let record = baseRecord()
        XCTAssertNil(record.claimedAt)
        XCTAssertNil(record.attestedAt)
    }
}
```

- [ ] **Step 2: Run to verify RED**

```bash
export TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-witness-s4"
xcodebuild build-for-testing -project Tithe.xcodeproj -scheme Tithe \
  -destination 'platform=iOS Simulator,id=3B1D3859-0777-4F3F-AFF6-BEE14DA67F54' \
  -derivedDataPath "$TITHE_DD" 2>&1 | grep -E "error: " | sort -u | head
```
Expected: Swift compile errors in `ConsequenceStoreTests.swift` — `extra argument 'claimedAt' in call`, `has no member 'claimedAt'`. A succeeding build is the failure signal.

- [ ] **Step 3: Add the fields** — in `ConsequenceRecord`:

Properties (after `transferSessionId`):
```swift
    // MARK: - Witness facts (Slice 4). State is DERIVED from these by
    // ObligationPolicy; there is no stored state enum, so a record can never
    // be in a state its facts do not support. All optional, all
    // decodeIfPresent — the settledAt discipline.
    /// The member's "I've made the transfer". Lifts the gate provisionally.
    let claimedAt: Date?
    /// The witnessed credit that settled this obligation.
    let witnessedTransactionID: String?
    /// Whether that credit was still pending when matched — a posted form can
    /// later contradict it (withdraw).
    let witnessWasPending: Bool?
    /// Ruling C: self-reported where the witness could not operate. Permanent.
    let attestedAt: Date?
    /// The last window close that found nothing. Gate re-engaged.
    let lapsedAt: Date?
```

CodingKeys — add:
```swift
        case claimedAt
        case witnessedTransactionID
        case witnessWasPending
        case attestedAt
        case lapsedAt
```

`init(from decoder:)` — add after `transferSessionId`:
```swift
        claimedAt = try container.decodeIfPresent(Date.self, forKey: .claimedAt)
        witnessedTransactionID = try container.decodeIfPresent(String.self, forKey: .witnessedTransactionID)
        witnessWasPending = try container.decodeIfPresent(Bool.self, forKey: .witnessWasPending)
        attestedAt = try container.decodeIfPresent(Date.self, forKey: .attestedAt)
        lapsedAt = try container.decodeIfPresent(Date.self, forKey: .lapsedAt)
```

Memberwise init — add parameters (all `= nil`) after `transferSessionId: String? = nil` and assign them:
```swift
        claimedAt: Date? = nil,
        witnessedTransactionID: String? = nil,
        witnessWasPending: Bool? = nil,
        attestedAt: Date? = nil,
        lapsedAt: Date? = nil
```
```swift
        self.claimedAt = claimedAt
        self.witnessedTransactionID = witnessedTransactionID
        self.witnessWasPending = witnessWasPending
        self.attestedAt = attestedAt
        self.lapsedAt = lapsedAt
```

`updatingTransferStatus` and `markingSettled` construct records positionally — extend both calls to pass the five fields through unchanged (`claimedAt: claimedAt, …`) so existing transitions never drop witness facts.

- [ ] **Step 4: Run to verify GREEN**

```bash
xcodebuild test -project Tithe.xcodeproj -scheme Tithe \
  -destination 'platform=iOS Simulator,id=3B1D3859-0777-4F3F-AFF6-BEE14DA67F54' \
  -derivedDataPath "$TITHE_DD" -only-testing:TitheTests/ConsequenceRecordWitnessFactsTests \
  -only-testing:TitheTests/ConsequenceStoreTests 2>&1 | grep -E "Executed|' failed"
```
Expected: all pass, 0 failures. Confirm the three new test names appear in the log.

- [ ] **Step 5: Mutant** — change `claimedAt = try container.decodeIfPresent(` to `decode(` → run → the legacy pin must fail → revert by inverse edit → green.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Models/ConsequenceRecord.swift TitheTests/ConsequenceStoreTests.swift
git commit -m "feat(witness): ConsequenceRecord gains the five witness facts — legacy ledgers decode nil (Slice 4, Task 1)"
```

---

### Task 2: `ObligationPolicy` — state, window, gate, eligibility

**Files:**
- Create: `Tithe/Services/ObligationPolicy.swift`
- Create: `TitheTests/ObligationPolicyTests.swift`
- Modify: `Tithe.xcodeproj/project.pbxproj` (app target + test target, 4 entries each; mirror `WitnessConsentPrompt.swift` / `WitnessConsentTests.swift` registration, fresh unique 8-char ids)

**Interfaces:**
- Consumes: Task 1's fields; `WitnessRule.windowDays` (Int, exists).
- Produces:
  - `enum ObligationState: Equatable { case notAnObligation, outstanding, pendingWitness, verified, lapsed, attested }`
  - `enum WitnessCapability: String, Codable, Equatable { case available, notConsented, refreshUnsupported, noDestination, itemDisconnected }`
  - `enum ObligationPolicy` with `static let witnessLaunchDate: Date`, `static func windowCloses(for:) -> Date`, `static func state(of:now:) -> ObligationState`, `static func gatesNextSession(records:now:) -> Bool`, `static func canAttest(_:) -> Bool`, `static func countsTowardPublicTotal(_:now:) -> Bool`.

- [ ] **Step 1: Write the failing tests** — `TitheTests/ObligationPolicyTests.swift`:

```swift
import XCTest
@testable import Tithe

// ObligationPolicy — the consequence moment's decisions, pure. Slice 4.
// Every pin mutation-verified; the mutant is named before it is applied.

final class ObligationPolicyStateTests: XCTestCase {

    // An obligation incurred at t0, windowDays later is the boundary.
    static let t0 = Date(timeIntervalSince1970: 1_800_000_000)   // after witnessLaunchDate
    static let legacyT0 = Date(timeIntervalSince1970: 1_700_000_000) // before it
    static let day: TimeInterval = 86_400

    private func record(triggeredAt: Date = t0, outcome: ConsequenceOutcome = .owed,
                        method: TitheMethod = .future, settledAt: Date? = nil,
                        claimedAt: Date? = nil, witnessedTransactionID: String? = nil,
                        attestedAt: Date? = nil, lapsedAt: Date? = nil) -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: triggeredAt, method: method,
                          amountOrGoal: 25, goalType: nil, outcome: outcome,
                          settledAt: settledAt, claimedAt: claimedAt,
                          witnessedTransactionID: witnessedTransactionID,
                          attestedAt: attestedAt, lapsedAt: lapsedAt)
    }

    func testTheWindowIsTheRulesWindowFromTheMomentIncurred() {
        // ONE clock. Mutant that must die: measure from claimedAt.
        let r = record(claimedAt: Self.t0.addingTimeInterval(3 * Self.day))
        XCTAssertEqual(ObligationPolicy.windowCloses(for: r),
                       Self.t0.addingTimeInterval(Double(WitnessRule.windowDays) * Self.day))
    }

    func testAnOwedUnclaimedRecordIsOutstanding() {
        XCTAssertEqual(ObligationPolicy.state(of: record(), now: Self.t0), .outstanding)
    }

    func testAClaimedRecordInsideTheWindowIsPendingWitness() {
        let r = record(claimedAt: Self.t0.addingTimeInterval(Self.day))
        XCTAssertEqual(ObligationPolicy.state(of: r, now: Self.t0.addingTimeInterval(2 * Self.day)),
                       .pendingWitness)
    }

    func testAClaimedRecordWhoseWindowClosedIsLapsed() {
        // Day 7 inclusive is still pending; day 7 + 1s has lapsed.
        let r = record(claimedAt: Self.t0.addingTimeInterval(Self.day))
        let boundary = Self.t0.addingTimeInterval(Double(WitnessRule.windowDays) * Self.day)
        XCTAssertEqual(ObligationPolicy.state(of: r, now: boundary), .pendingWitness)
        XCTAssertEqual(ObligationPolicy.state(of: r, now: boundary.addingTimeInterval(1)), .lapsed)
    }

    func testAWitnessedAndSettledRecordIsVerified() {
        let r = record(settledAt: Self.t0.addingTimeInterval(Self.day), witnessedTransactionID: "txn-1")
        XCTAssertEqual(ObligationPolicy.state(of: r, now: Self.t0.addingTimeInterval(30 * Self.day)), .verified)
    }

    func testAnAttestedRecordIsAttestedForever() {
        let r = record(settledAt: Self.t0.addingTimeInterval(Self.day), attestedAt: Self.t0.addingTimeInterval(Self.day))
        XCTAssertEqual(ObligationPolicy.state(of: r, now: Self.t0.addingTimeInterval(400 * Self.day)), .attested)
    }

    func testASettledRecordWithNeitherMatchNorAttestationIsStillVerified_LegacyCharity() {
        // Charity settles via deep link with no witness fields. It is settled;
        // it is not the witness's business. Treated as verified for gating.
        let r = record(method: .cause, outcome: .completed, settledAt: Self.t0)
        XCTAssertEqual(ObligationPolicy.state(of: r, now: Self.t0), .verified)
    }

    func testFitnessAndFreshCompletedRecordsAreNotObligations() {
        XCTAssertEqual(ObligationPolicy.state(of: record(outcome: .completed, method: .wellbeing), now: Self.t0),
                       .notAnObligation)
        XCTAssertEqual(ObligationPolicy.state(of: record(outcome: .expired, method: .wellbeing), now: Self.t0),
                       .notAnObligation)
    }
}

final class ObligationPolicyGateTests: XCTestCase {
    typealias S = ObligationPolicyStateTests

    private func owed(triggeredAt: Date = S.t0, method: TitheMethod = .future,
                      claimedAt: Date? = nil, settledAt: Date? = nil) -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: triggeredAt, method: method,
                          amountOrGoal: 25, goalType: nil, outcome: .owed,
                          settledAt: settledAt, claimedAt: claimedAt)
    }

    func testAnOutstandingObligationGates() {
        XCTAssertTrue(ObligationPolicy.gatesNextSession(records: [owed()], now: S.t0))
    }

    func testAPendingClaimLiftsTheGate() {
        let r = owed(claimedAt: S.t0.addingTimeInterval(S.day))
        XCTAssertFalse(ObligationPolicy.gatesNextSession(records: [r], now: S.t0.addingTimeInterval(2 * S.day)))
    }

    func testALapsedClaimReEngagesTheGate() {
        // Mutant that must die: treat lapsed like pending.
        let r = owed(claimedAt: S.t0.addingTimeInterval(S.day))
        let afterWindow = S.t0.addingTimeInterval(Double(WitnessRule.windowDays) * S.day + 1)
        XCTAssertTrue(ObligationPolicy.gatesNextSession(records: [r], now: afterWindow))
    }

    func testCharityObligationsGateToo() {
        XCTAssertTrue(ObligationPolicy.gatesNextSession(records: [owed(method: .cause)], now: S.t0))
    }

    func testAGrandfatheredObligationNeverGates() {
        // Incurred before the witness shipped. Mutant that must die: drop the
        // grandfather check — testers are locked out on upgrade.
        XCTAssertTrue(S.legacyT0 < ObligationPolicy.witnessLaunchDate, "fixture must predate launch")
        XCTAssertFalse(ObligationPolicy.gatesNextSession(records: [owed(triggeredAt: S.legacyT0)], now: S.t0))
    }

    func testNoObligationsNoGate() {
        XCTAssertFalse(ObligationPolicy.gatesNextSession(records: [], now: S.t0))
    }
}

final class ObligationPolicyEligibilityTests: XCTestCase {

    func testAttestationIsRefusedWhereTheWitnessCanOperate() {
        // Ruling C as code. Mutant that must die: return true for .available.
        XCTAssertFalse(ObligationPolicy.canAttest(.available))
        XCTAssertTrue(ObligationPolicy.canAttest(.notConsented))
        XCTAssertTrue(ObligationPolicy.canAttest(.refreshUnsupported))
        XCTAssertTrue(ObligationPolicy.canAttest(.noDestination))
        XCTAssertTrue(ObligationPolicy.canAttest(.itemDisconnected))
    }

    func testOnlyVerifiedCountsTowardThePublicTotal() {
        let t = Date(timeIntervalSince1970: 1_800_000_000)
        let verified = ConsequenceRecord(id: UUID(), triggeredAt: t, method: .future, amountOrGoal: 25,
                                         goalType: nil, outcome: .owed, settledAt: t,
                                         witnessedTransactionID: "txn-1")
        let attested = ConsequenceRecord(id: UUID(), triggeredAt: t, method: .future, amountOrGoal: 25,
                                         goalType: nil, outcome: .owed, settledAt: t, attestedAt: t)
        let outstanding = ConsequenceRecord(id: UUID(), triggeredAt: t, method: .future, amountOrGoal: 25,
                                            goalType: nil, outcome: .owed)
        XCTAssertTrue(ObligationPolicy.countsTowardPublicTotal(verified, now: t))
        // Mutant that must die: count attested — one member's self-report
        // inflates a number shown to everyone (task #54).
        XCTAssertFalse(ObligationPolicy.countsTowardPublicTotal(attested, now: t))
        XCTAssertFalse(ObligationPolicy.countsTowardPublicTotal(outstanding, now: t))
    }
}
```

- [ ] **Step 2: Register both files in `project.pbxproj`** — app source mirrors the `WCNP0001/WCNP0002 WitnessConsentPrompt.swift` lines (PBXBuildFile, PBXFileReference with `path = Tithe/Services/ObligationPolicy.swift; sourceTree = SOURCE_ROOT`, group child next to `WitnessConsentPrompt.swift`, Sources phase); test file mirrors `WCTS0001/WCTS0002 WitnessConsentTests.swift`. Use ids `OBPL0001/OBPL0002` and `OBPT0001/OBPT0002` after asserting none exist. Verify: `grep -c ObligationPolicy.swift` → 4, `grep -c ObligationPolicyTests.swift` → 4, `plutil -lint` OK. Create `Tithe/Services/ObligationPolicy.swift` containing only `import Foundation` so the build reaches the test file.

- [ ] **Step 3: Run to verify RED** — the build-for-testing command from Task 1. Expected: `cannot find 'ObligationPolicy' in scope` / `cannot find type 'WitnessCapability'` in the test file. Not "Build input file cannot be found".

- [ ] **Step 4: Write the policy** — `Tithe/Services/ObligationPolicy.swift`:

```swift
import Foundation

// MARK: - ObligationState

/// The lifecycle of a money obligation under Ruling H, DERIVED from a
/// record's facts — never stored. Spec: witness Slice 4 §4.
enum ObligationState: Equatable {
    /// Fitness, expired, or a fresh completed record — nothing is owed.
    case notAnObligation
    /// Owed, unclaimed. GATES the next session.
    case outstanding
    /// The member said "I've made the transfer"; the window is open; the
    /// witness keeps looking. Gate lifted.
    case pendingWitness
    /// Settled by a witnessed match (or, for charity, by its own round trip).
    case verified
    /// The claim's window closed with nothing seen. GATES again.
    case lapsed
    /// Ruling C: self-reported where the witness could not operate. Settled
    /// for the member; unverified forever; never counted publicly.
    case attested
}

// MARK: - WitnessCapability

/// Whether the witness can structurally operate on the member's item —
/// computed SERVER-SIDE from facts and returned by witnessCheck. The client
/// never infers it. Attestation is offered only when this is not .available.
enum WitnessCapability: String, Codable, Equatable {
    case available
    case notConsented
    case refreshUnsupported
    case noDestination
    case itemDisconnected
}

// MARK: - ObligationPolicy

/// Pure. No I/O, no clock of its own. Every decision the consequence moment
/// makes lives here and is table-tested + mutation-verified
/// (ObligationPolicyTests), the WitnessRule discipline.
enum ObligationPolicy {

    /// Obligations incurred before the witness shipped never gate (spec §10).
    /// Set to the merge day of this slice; a surprise lockout on upgrade is
    /// the wrong first impression of the mechanic.
    static let witnessLaunchDate = Date(timeIntervalSince1970: 1_787_400_000) // 2026-08-22T12:00:00Z

    /// ONE clock: the rule's window, measured from the moment incurred. The
    /// member's claim extends nothing.
    static func windowCloses(for record: ConsequenceRecord) -> Date {
        record.triggeredAt.addingTimeInterval(Double(WitnessRule.windowDays) * 86_400)
    }

    static func state(of record: ConsequenceRecord, now: Date) -> ObligationState {
        // Fitness never owes money; expired and fresh-completed owe nothing.
        guard record.method != .wellbeing, record.outcome != .expired else { return .notAnObligation }
        if record.settledAt != nil {
            return record.attestedAt != nil ? .attested : .verified
        }
        guard record.outcome == .owed else { return .notAnObligation }
        guard record.claimedAt != nil else { return .outstanding }
        return now <= windowCloses(for: record) ? .pendingWitness : .lapsed
    }

    /// The teeth (S4-1): any money obligation outstanding or lapsed blocks the
    /// next session — except those incurred before the witness shipped.
    static func gatesNextSession(records: [ConsequenceRecord], now: Date) -> Bool {
        records.contains { record in
            guard record.triggeredAt >= witnessLaunchDate else { return false }
            switch state(of: record, now: now) {
            case .outstanding, .lapsed: return true
            case .notAnObligation, .pendingWitness, .verified, .attested: return false
            }
        }
    }

    /// Ruling C as code: attestation only where the witness structurally
    /// cannot operate.
    static func canAttest(_ capability: WitnessCapability) -> Bool {
        switch capability {
        case .available: return false
        case .notConsented, .refreshUnsupported, .noDestination, .itemDisconnected: return true
        }
    }

    /// Only a witnessed settlement reaches a number shown to everyone.
    static func countsTowardPublicTotal(_ record: ConsequenceRecord, now: Date) -> Bool {
        state(of: record, now: now) == .verified && record.witnessedTransactionID != nil
    }
}
```

Note for the implementer: `countsTowardPublicTotal` requires `witnessedTransactionID` so the legacy-charity "verified" (settled by deep link, no witness) does NOT count — charity totals come from their own path today and Slice 5 decides their public treatment. Pin as written.

- [ ] **Step 5: Run to verify GREEN** — `-only-testing:TitheTests/ObligationPolicyStateTests -only-testing:TitheTests/ObligationPolicyGateTests -only-testing:TitheTests/ObligationPolicyEligibilityTests`. Expected: 16 tests, 0 failures; names in the log.

- [ ] **Step 6: Mutation pass** — apply, watch the named pin die, revert by inverse edit, confirm green after each:
  1. `windowCloses`: `record.triggeredAt` → `(record.claimedAt ?? record.triggeredAt)` — kills the one-clock pin.
  2. `state`: `now <= windowCloses` → `now < windowCloses` — kills the day-7-inclusive pin.
  3. `gatesNextSession`: delete the `witnessLaunchDate` guard — kills the grandfather pin.
  4. `gatesNextSession`: `case .outstanding, .lapsed: return true` → `case .outstanding: return true` with `.lapsed` moved to false — kills the lapsed-re-engages pin.
  5. `canAttest`: `.available: return false` → `true` — kills the Ruling C pin.
  6. `countsTowardPublicTotal`: drop the `== .verified` (return `record.settledAt != nil`) — kills the attested-never-counts pin.

- [ ] **Step 7: Commit**

```bash
git add Tithe/Services/ObligationPolicy.swift TitheTests/ObligationPolicyTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(witness): ObligationPolicy — state from facts, one clock, the gate, Ruling C, the public-total rule (Slice 4, Task 2)"
```

---

### Task 3: `ObligationPolicy` — the five transitions

**Files:**
- Modify: `Tithe/Services/ObligationPolicy.swift` (append)
- Modify: `TitheTests/ObligationPolicyTests.swift` (append a class)

**Interfaces:**
- Consumes: `WitnessMatch` (Slice 1: `obligationID`, `transactionID`, `amount`, `wasPending`).
- Produces: `static func claim(_:now:) -> ConsequenceRecord`, `apply(_ match: WitnessMatch, to:now:) -> ConsequenceRecord`, `lapse(_:now:) -> ConsequenceRecord`, `withdraw(_:) -> ConsequenceRecord`, `attest(_:capability:now:) -> ConsequenceRecord?` (nil when refused).

- [ ] **Step 1: Write the failing tests** — append:

```swift
final class ObligationPolicyTransitionTests: XCTestCase {
    typealias S = ObligationPolicyStateTests

    private func owed() -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: S.t0, method: .future,
                          amountOrGoal: 25, goalType: nil, outcome: .owed)
    }
    private func match(for r: ConsequenceRecord, pending: Bool) -> WitnessMatch {
        WitnessMatch(obligationID: r.id.uuidString, transactionID: "txn-1", amount: 25, wasPending: pending)
    }

    func testClaimStampsClaimedAtAndNothingElse() {
        let before = owed()
        let after = ObligationPolicy.claim(before, now: S.t0.addingTimeInterval(S.day))
        XCTAssertEqual(after.claimedAt, S.t0.addingTimeInterval(S.day))
        XCTAssertNil(after.settledAt, "a claim is a word; it never settles")
        XCTAssertEqual(after.id, before.id)
        XCTAssertNil(before.claimedAt, "immutable copy — the original is untouched")
    }

    func testApplyingAMatchSettlesAndRecordsTheWitness() {
        let r = ObligationPolicy.claim(owed(), now: S.t0)
        let settled = ObligationPolicy.apply(match(for: r, pending: true), to: r, now: S.t0.addingTimeInterval(S.day))
        XCTAssertEqual(settled.settledAt, S.t0.addingTimeInterval(S.day))
        XCTAssertEqual(settled.witnessedTransactionID, "txn-1")
        XCTAssertEqual(settled.witnessWasPending, true)
        XCTAssertEqual(settled.outcome, .completed)
        XCTAssertEqual(ObligationPolicy.state(of: settled, now: S.t0.addingTimeInterval(2 * S.day)), .verified)
    }

    func testLapseClearsTheClaimAndStampsLapsedAt() {
        let r = ObligationPolicy.claim(owed(), now: S.t0)
        let lapsed = ObligationPolicy.lapse(r, now: S.t0.addingTimeInterval(8 * S.day))
        XCTAssertNil(lapsed.claimedAt)
        XCTAssertEqual(lapsed.lapsedAt, S.t0.addingTimeInterval(8 * S.day))
        XCTAssertEqual(ObligationPolicy.state(of: lapsed, now: S.t0.addingTimeInterval(8 * S.day)), .outstanding)
    }

    func testWithdrawRevertsASettlementToOutstanding() {
        // The integrity-bound pattern: the posted form contradicted the match.
        let r = ObligationPolicy.claim(owed(), now: S.t0)
        let settled = ObligationPolicy.apply(match(for: r, pending: true), to: r, now: S.t0)
        let withdrawn = ObligationPolicy.withdraw(settled)
        XCTAssertNil(withdrawn.settledAt)
        XCTAssertNil(withdrawn.witnessedTransactionID)
        XCTAssertNil(withdrawn.claimedAt)
        XCTAssertEqual(withdrawn.outcome, .owed)
        XCTAssertEqual(ObligationPolicy.state(of: withdrawn, now: S.t0), .outstanding)
    }

    func testAttestSettlesOnlyWhereTheWitnessCannotOperate() {
        let r = owed()
        // Mutant that must die: attest regardless of capability.
        XCTAssertNil(ObligationPolicy.attest(r, capability: .available, now: S.t0))
        let attested = ObligationPolicy.attest(r, capability: .refreshUnsupported, now: S.t0)
        XCTAssertEqual(attested?.attestedAt, S.t0)
        XCTAssertEqual(attested?.settledAt, S.t0)
        XCTAssertNil(attested?.witnessedTransactionID, "an attestation is not a witness")
        XCTAssertEqual(ObligationPolicy.state(of: attested!, now: S.t0), .attested)
    }
}
```

- [ ] **Step 2: Run to verify RED** — expected: `has no member 'claim'` etc.

- [ ] **Step 3: Write the transitions** — append inside `enum ObligationPolicy`:

```swift
    // MARK: - Transitions (each returns a NEW record; slot into
    // ConsequenceStore.update(id:mutate:))

    private static func copy(_ r: ConsequenceRecord,
                             outcome: ConsequenceOutcome? = nil,
                             settledAt: Date?? = nil,
                             claimedAt: Date?? = nil,
                             witnessedTransactionID: String?? = nil,
                             witnessWasPending: Bool?? = nil,
                             attestedAt: Date?? = nil,
                             lapsedAt: Date?? = nil) -> ConsequenceRecord {
        ConsequenceRecord(
            id: r.id, triggeredAt: r.triggeredAt, method: r.method,
            amountOrGoal: r.amountOrGoal, goalType: r.goalType,
            secondaryGoalType: r.secondaryGoalType, secondaryAmountOrGoal: r.secondaryAmountOrGoal,
            outcome: outcome ?? r.outcome,
            transferId: r.transferId, transferStatus: r.transferStatus,
            settledAt: settledAt ?? r.settledAt,
            transferSessionId: r.transferSessionId,
            claimedAt: claimedAt ?? r.claimedAt,
            witnessedTransactionID: witnessedTransactionID ?? r.witnessedTransactionID,
            witnessWasPending: witnessWasPending ?? r.witnessWasPending,
            attestedAt: attestedAt ?? r.attestedAt,
            lapsedAt: lapsedAt ?? r.lapsedAt)
    }

    /// "I've made the transfer." A word — it never settles.
    static func claim(_ record: ConsequenceRecord, now: Date) -> ConsequenceRecord {
        copy(record, claimedAt: .some(now))
    }

    /// A witnessed match settles the obligation.
    static func apply(_ match: WitnessMatch, to record: ConsequenceRecord, now: Date) -> ConsequenceRecord {
        copy(record, outcome: .completed, settledAt: .some(now),
             witnessedTransactionID: .some(match.transactionID),
             witnessWasPending: .some(match.wasPending))
    }

    /// The window closed with nothing seen: back to outstanding, gate re-engaged.
    static func lapse(_ record: ConsequenceRecord, now: Date) -> ConsequenceRecord {
        copy(record, claimedAt: .some(nil), lapsedAt: .some(now))
    }

    /// The posted form contradicted the match: the integrity-bound revert.
    static func withdraw(_ record: ConsequenceRecord) -> ConsequenceRecord {
        copy(record, outcome: .owed, settledAt: .some(nil), claimedAt: .some(nil),
             witnessedTransactionID: .some(nil), witnessWasPending: .some(nil))
    }

    /// Ruling C. Returns nil — refused — where the witness can operate.
    static func attest(_ record: ConsequenceRecord, capability: WitnessCapability, now: Date) -> ConsequenceRecord? {
        guard canAttest(capability) else { return nil }
        return copy(record, outcome: .completed, settledAt: .some(now), attestedAt: .some(now))
    }
```

- [ ] **Step 4: Run to verify GREEN** — `-only-testing:TitheTests/ObligationPolicyTransitionTests`. Expected: 5 pass.

- [ ] **Step 5: Mutants** — (1) `claim` also sets `settledAt: .some(now)` — kills "a claim never settles"; (2) `attest` drops the `canAttest` guard — kills the Ruling C transition pin; (3) `withdraw` keeps `witnessedTransactionID` — kills the withdraw pin. Revert each by inverse edit.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Services/ObligationPolicy.swift TitheTests/ObligationPolicyTests.swift
git commit -m "feat(witness): ObligationPolicy transitions — claim, apply, lapse, withdraw, attest (Slice 4, Task 3)"
```

---

### Task 4: The gate — both session entry points refuse

**Files:**
- Modify: `Tithe/Services/SessionService.swift:198` (`canStartSession`) and the initializer
- Create: `TitheTests/SessionGateTests.swift` (pbxproj: test target, 4 entries, ids `SGTT0001/SGTT0002`)

**Interfaces:**
- Consumes: `ObligationPolicy.gatesNextSession(records:now:)`, `ConsequenceStore().outstandingOwed()` (exists, returns `[ConsequenceRecord]`).
- Produces: `SessionService` gains `init` parameter `obligationGate: @escaping () -> Bool` (default reads the store through the policy) and the refusal reason `SessionService.lastStartRefusal: StartRefusal?` with `enum StartRefusal: Equatable { case lifecycleInProgress, obligationOutstanding }` — Slice 5's surface reads this to explain the refusal.

- [ ] **Step 1: Read the initializer** — `grep -n "init(" Tithe/Services/SessionService.swift | head -3` and note how other closures are injected (the file already takes injected dependencies; mirror the style exactly).

- [ ] **Step 2: Write the failing tests** — `TitheTests/SessionGateTests.swift`:

```swift
import XCTest
import FamilyControls
@testable import Tithe

/// The teeth (Slice 4, S4-1). A gate with a side door is not a gate: BOTH
/// start entry points must refuse through the one shared precondition.
@MainActor
final class SessionGateTests: XCTestCase {

    private func service(gated: Bool) -> SessionService {
        SessionService(obligationGate: { gated })
    }

    func testStartSessionRefusesWhenAnObligationGates() {
        let s = service(gated: true)
        XCTAssertFalse(s.startSession(durationMinutes: 25, activitySelection: FamilyActivitySelection()))
        XCTAssertEqual(s.lastStartRefusal, .obligationOutstanding)
    }

    func testStartSessionWithoutShieldsRefusesToo() {
        // Mutant that must die: gate only startSession — the shield-less path
        // becomes the side door.
        let s = service(gated: true)
        XCTAssertFalse(s.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"]))
        XCTAssertEqual(s.lastStartRefusal, .obligationOutstanding)
    }

    func testAnUngatedStartProceeds() {
        let s = service(gated: false)
        XCTAssertTrue(s.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"]))
        XCTAssertNil(s.lastStartRefusal)
    }
}
```

If `SessionService`'s initializer requires other arguments without defaults, pass the test doubles the existing `SessionService` tests already use (read `TitheTests/` for the established construction — e.g. `ConsequenceServiceTests.swift` — and mirror it). Do not construct live shields.

- [ ] **Step 3: Register, RED** — pbxproj 4 entries; build-for-testing; expected `extra argument 'obligationGate'` / `has no member 'lastStartRefusal'`.

- [ ] **Step 4: Implement** — in `SessionService`:

```swift
    /// Why the last start attempt was refused. Slice 5's surface reads this
    /// to say so; nil after a successful start.
    enum StartRefusal: Equatable { case lifecycleInProgress, obligationOutstanding }
    @Published private(set) var lastStartRefusal: StartRefusal?

    /// The teeth (S4-1). Injected so the gate is a pure input; the default
    /// asks ObligationPolicy about the ledger.
    private let obligationGate: () -> Bool
```
Initializer: add `obligationGate: @escaping () -> Bool = { ObligationPolicy.gatesNextSession(records: ConsequenceStore().outstandingOwed(), now: Date()) }` and assign it.

`canStartSession(source:)` becomes:
```swift
    private func canStartSession(source: SessionSource) -> Bool {
        switch phase {
        case .idle, .setup, .completed, .earlyExit,
             .fitnessConsequenceCompleted, .fitnessConsequenceExpired:
            break
        case .active, .earlyExitPending, .earlyExitConfirm,
             .fitnessExitDecision, .fitnessConsequenceActive:
            TitheLog.session.info("Session start (\(source.rawValue)) deferred — a session lifecycle is already in progress")
            lastStartRefusal = .lifecycleInProgress
            return false
        }
        // The teeth: an outstanding obligation holds the terms the member set.
        if obligationGate() {
            TitheLog.session.info("Session start (\(source.rawValue)) refused — an obligation is outstanding")
            lastStartRefusal = .obligationOutstanding
            return false
        }
        lastStartRefusal = nil
        return true
    }
```
Both callers (lines ~252 and ~387) already `guard canStartSession(source:)` — no change there.

- [ ] **Step 5: GREEN** — `-only-testing:TitheTests/SessionGateTests`. Expected 3 pass.

- [ ] **Step 6: Mutant** — move the `obligationGate()` check OUT of `canStartSession` and into `startSession` only → `testStartSessionWithoutShieldsRefusesToo` must fail → revert.

- [ ] **Step 7: Commit**

```bash
git add Tithe/Services/SessionService.swift TitheTests/SessionGateTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(witness): the teeth — an outstanding obligation refuses BOTH session entry points (Slice 4, Task 4)"
```

---

### Task 5: The break records the obligation — and initiates nothing

**Files:**
- Modify: `Tithe/Services/ConsequenceService.swift:225-262` (the savings branch of `trigger`)
- Test: `TitheTests/ConsequenceServiceTests.swift` (append)

**Interfaces:**
- Consumes: nothing new.
- Produces: for `method == .future`, `trigger(...)` ALWAYS appends `ConsequenceRecord(outcome: .owed)` and sets `consequencePhase = .confirmed(.owed)`. `savingsService.initiateTransfer` is never called from the break.

- [ ] **Step 1: Write the failing test** — append to `ConsequenceServiceTests.swift`, mirroring how the file constructs `ConsequenceService` with a fake `SavingsConsequenceService` / store (read its existing setup and reuse it):

```swift
    // MARK: - Ruling H: the break owes; it never moves (Slice 4, Task 5)

    func testASavingsBreakRecordsOwedAndInitiatesNoTransfer() async {
        // Even WITH an authorization text present — the text no longer
        // authorizes anything Tithe does. Mutant that must die: restore the
        // initiate branch.
        UserDefaults.standard.set("legacy text", forKey: "tithe.poa.authorizationText")
        defer { UserDefaults.standard.removeObject(forKey: "tithe.poa.authorizationText") }

        let (service, store, savings) = makeService()   // the file's existing factory
        await service.trigger(method: .future, titheAmount: 25, fitnessGoal: nil,
                              sessionScheduledEnd: Date(), userId: "u1")

        let records = store.loadAll()
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(records[0].outcome, .owed)
        XCTAssertEqual(records[0].method, .future)
        XCTAssertNil(records[0].settledAt)
        XCTAssertEqual(savings.initiateCallCount, 0, "Tithe never initiates a transfer")
    }
```
If the file's fake savings service has no call counter, add `var initiateCallCount = 0` incremented in its `initiateTransfer` — test-only code stays in the test target.

- [ ] **Step 2: RED** — run `-only-testing:TitheTests/ConsequenceServiceTests`. Expected: the new test fails on `initiateCallCount` (1, not 0) or on the record's outcome (`.pending`, not `.owed`).

- [ ] **Step 3: Implement** — in `ConsequenceService.trigger`, the savings branch: delete everything from `consequencePhase = .confirmingSavings` through the end of the `initiateTransfer` handling, leaving:

```swift
        // Ruling H (Slice 4): the break incurs an obligation. Tithe records
        // it and looks for the member's own transfer later (the witness). It
        // never initiates, transmits, holds, or instructs.
        let record = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .future,
            amountOrGoal: amount,
            goalType: nil,
            outcome: .owed
        )
        consequenceStore.append(record)
        lastOutcome = .owed
        consequencePhase = .confirmed(.owed)
        return
```
Remove the now-unused `sessionId` and `authorizationText` reads. If `savingsService` becomes unused by `ConsequenceService`, leave the property in place this task (other code may reference it); note it for the Slice 5 cleanup.

- [ ] **Step 4: GREEN** — full `ConsequenceServiceTests` + `SavingsConsequenceServiceTests`. Some existing tests may assert the OLD initiate behavior at the break; those tests encoded Dwolla-era truth — update each to assert `.owed` and `initiateCallCount == 0`, citing Ruling H in the test comment. Do not delete tests; retarget them.

- [ ] **Step 5: Commit**

```bash
git add Tithe/Services/ConsequenceService.swift TitheTests/ConsequenceServiceTests.swift
git commit -m "feat(witness): the break owes; it never moves — initiate branch deleted (Slice 4, Task 5)"
```

---

### Task 6: Backend — `refresh` flag, `capability`, and the reconcile wiring

**Files:**
- Modify: `backend/functions/index.js` (`witnessCheck`, lines ~165-280)
- Modify: `backend/functions/__tests__/witnessCheck.test.js` (append a describe)

**Interfaces:**
- Consumes: `reconcile` from `witnessRule.js` (exists: `reconcile(existing, posted) -> {kind: "updated", match} | {kind: "withdrawn"} | {kind: "unchanged"}`).
- Produces: request accepts `refresh: boolean` (default `true`); every response carries `capability: "available"|"notConsented"|"refreshUnsupported"|"noDestination"|"itemDisconnected"`; new outcomes `"updated"` (match rewritten to the posted form) and `"withdrawn"` (stored match deleted; obligation re-surfaces).

- [ ] **Step 1: Write the failing tests** — append to `witnessCheck.test.js` (reuse the file's `seedConsentedItem`, `onePage`, `settlingTxn`, `call` helpers):

```js
describe("Slice 4 deltas — refresh flag, capability, reconcile", () => {
  test("refresh:false drains the cursor without calling transactionsRefresh", async () => {
    // The free auto-check. Mutant that must die: refresh regardless of the flag.
    await seedConsentedItem();
    onePage({ added: [settlingTxn()] });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("match");
    expect(plaidMocks.transactionsRefresh).not.toHaveBeenCalled();
    expect(plaidMocks.transactionsSync).toHaveBeenCalled();
  });

  test("the default still refreshes (the billed manual check)", async () => {
    await seedConsentedItem();
    onePage();
    await call();
    expect(plaidMocks.transactionsRefresh).toHaveBeenCalledTimes(1);
  });

  test("every response carries the capability the client must not infer", async () => {
    await seedConsentedItem();
    onePage();
    expect((await call()).capability).toBe("available");

    plaidMocks.transactionsRefresh.mockRejectedValue(Object.assign(new Error("x"),
      { response: { data: { error_code: "PRODUCTS_NOT_SUPPORTED" } } }));
    onePage();
    expect((await call()).capability).toBe("refreshUnsupported");
  });

  test("no consent reports capability notConsented; no item reports noDestination", async () => {
    await db.doc(ITEM_PATH).set({ accessToken: "access-1", itemId: "item-1", accountId: DEST });
    expect((await call()).capability).toBe("notConsented");
    db.__reset();
    db.doc(`users/${UID}`).set({ email: "wc@test" });
    expect((await call()).capability).toBe("noDestination");
  });

  test("a pending match whose posted form disagrees is WITHDRAWN — and the doc is removed", async () => {
    // §3.3 still holds: withdrawal removes a document, it never adds one.
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ transaction_id: "pend-1", pending: true })] });
    expect((await call()).outcome).toBe("match");
    const before = new Set(db.docs.keys());

    onePage({ added: [settlingTxn({ transaction_id: "post-1", pending_transaction_id: "pend-1",
                                    amount: -19, pending: false })] });
    const res = await call();
    expect(res.outcome).toBe("withdrawn");
    expect(res.match).toBeUndefined();
    expect(db.docs.has(`users/${UID}/witness/ob-1`)).toBe(false);
    expect([...db.docs.keys()].filter((p) => !before.has(p))).toEqual([]);
  });

  test("a pending match whose posted form agrees is UPDATED to the posted id", async () => {
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ transaction_id: "pend-1", pending: true })] });
    await call();
    onePage({ added: [settlingTxn({ transaction_id: "post-1", pending_transaction_id: "pend-1",
                                    pending: false })] });
    const res = await call();
    expect(res.outcome).toBe("updated");
    const doc = (await db.doc(`users/${UID}/witness/ob-1`).get()).data();
    expect(doc.transactionID).toBe("post-1");
    expect(doc.wasPending).toBe(false);
  });
});
```

- [ ] **Step 2: RED** — `cd backend/functions && npx jest __tests__/witnessCheck.test.js`. Expected: the six new tests fail (`capability` undefined; refresh called; outcome `noMatch` instead of `withdrawn`/`updated`).

- [ ] **Step 3: Implement** — in `witnessCheck`:

(a) Destructure the flag: `const { obligationID, amount, incurredAt, refresh = true } = request.data ?? {};`

(b) Capability, computed from the facts already at hand, threaded into every return:
```js
      let capability = "available";
      if (!itemDoc) {
        return { outcome: "notConsented", refreshUnsupported: false, capability: "noDestination" };
      }
      // … after the consent guard:
      if (!consented) {
        return { outcome: "notConsented", refreshUnsupported: false, capability: "notConsented" };
      }
      if (!item.accountId) {
        return { outcome: "notConsented", refreshUnsupported: false, capability: "noDestination" };
      }
```
Replace the `failed-precondition` throw with that `noDestination` return. In the refresh block: `if (refresh) { try { … } catch … }` and set `capability = "refreshUnsupported"` alongside `refreshUnsupported = true`.

(c) Reconcile, BEFORE `firstMatch`: load the existing witness doc for this obligation; if it exists and `wasPending`, find any candidate whose `pendingTransactionID === existing.transactionID` and run `reconcile`:
```js
      const { reconcile } = require("./witnessRule.js"); // top of file with firstMatch
      const witnessRef = db.collection("users").doc(userId).collection("witness").doc(obligationID);
      const existingSnap = await witnessRef.get();
      if (existingSnap.exists && existingSnap.data().wasPending) {
        const existing = existingSnap.data();
        const posted = candidates.find((c) => c.pendingTransactionID === existing.transactionID);
        if (posted) {
          const verdict = reconcile(
            { obligationID, transactionID: existing.transactionID, amount: existing.amount, wasPending: true },
            posted);
          if (nextCursor) await itemDoc.ref.update({ transactionsCursor: nextCursor });
          if (verdict.kind === "withdrawn") {
            await witnessRef.delete();
            return { outcome: "withdrawn", refreshUnsupported, capability };
          }
          if (verdict.kind === "updated") {
            await witnessRef.set({
              transactionID: verdict.match.transactionID,
              pendingTransactionID: posted.pendingTransactionID ?? null,
              amount: verdict.match.amount, wasPending: false,
              matchedAt: admin.firestore.FieldValue.serverTimestamp(),
            });
            return { outcome: "updated", refreshUnsupported, capability, match: verdict.match };
          }
        }
      }
```
(d) Add `capability` to the existing `noMatch` and `match` returns.

- [ ] **Step 4: GREEN** — `npx jest`. Expected: all suites pass (86 + 6 = 92).

- [ ] **Step 5: Mutants** — (1) ignore the flag (`if (true)`) — kills the refresh:false pin; (2) on `withdrawn`, `set({…withdrawn:true})` instead of `delete()` — kills the no-new-doc enumeration pin; (3) return `capability: "available"` unconditionally — kills the notConsented/noDestination pin. Revert each.

- [ ] **Step 6: Commit**

```bash
git add backend/functions/index.js backend/functions/__tests__/witnessCheck.test.js
git commit -m "feat(witness): witnessCheck gains the refresh flag, reports capability, reconciles pending->posted (updated/withdrawn) (Slice 4, Task 6)"
```

---

### Task 7: `WitnessCheckService` — decode the new fields and wrap the callable

**Files:**
- Modify: `Tithe/Services/WitnessCheckService.swift`
- Modify: `TitheTests/WitnessCheckServiceTests.swift` (append)

**Interfaces:**
- Consumes: Task 6's response shape; `WitnessCapability` (Task 2).
- Produces: `WitnessCheckResponse.Outcome` gains `.updated(WitnessMatch)` and `.withdrawn`; `WitnessCheckResponse` gains `let capability: WitnessCapability` (absent/unknown → `.available`? **No** — absent decodes to `.notConsented`-safe? Decide: absent or unrecognized capability decodes as `.available`? That would let the client offer attestation never; unrecognized as `.available` is the SAFE default because attestation is the privilege being guarded). `struct WitnessCheckService { func check(obligation: ConsequenceRecord, refresh: Bool) async throws -> WitnessCheckResponse }` calling `Functions.functions().httpsCallable("witnessCheck")` with `["obligationID": id.uuidString, "amount": amountOrGoal, "incurredAt": triggeredAt.timeIntervalSince1970, "refresh": refresh]`.

- [ ] **Step 1: Write the failing tests** — append to `WitnessCheckServiceTests`:

```swift
    // MARK: - Slice 4: capability + reconcile outcomes

    func testCapabilityDecodesAndDefaultsToAvailable() {
        // Safe default: .available means attestation is NOT offered.
        // Mutant that must die: default to .notConsented — attestation leaks
        // to members whose bank can be witnessed.
        XCTAssertEqual(decode(["outcome": "noMatch", "capability": "refreshUnsupported"]).capability, .refreshUnsupported)
        XCTAssertEqual(decode(["outcome": "noMatch"]).capability, .available)
        XCTAssertEqual(decode(["outcome": "noMatch", "capability": "somethingNew"]).capability, .available)
    }

    func testWithdrawnAndUpdatedDecode() {
        XCTAssertEqual(decode(["outcome": "withdrawn"]).outcome, .withdrawn)
        let updated = decode(["outcome": "updated",
                              "match": ["obligationID": "ob-1", "transactionID": "post-1",
                                        "amount": 25.0, "wasPending": false]])
        XCTAssertEqual(updated.outcome,
                       .updated(WitnessMatch(obligationID: "ob-1", transactionID: "post-1", amount: 25.0, wasPending: false)))
        // An updated outcome with a malformed payload is unknown — never a match.
        XCTAssertEqual(decode(["outcome": "updated", "match": ["amount": "x"]]).outcome, .unknown("updated"))
    }

    func testTheRequestPayloadCarriesTheObligationAndTheFlag() {
        let record = ConsequenceRecord(id: UUID(), triggeredAt: Date(timeIntervalSince1970: 1_800_000_000),
                                       method: .future, amountOrGoal: 25, goalType: nil, outcome: .owed)
        let payload = WitnessCheckService.payload(for: record, refresh: false)
        XCTAssertEqual(payload["obligationID"] as? String, record.id.uuidString)
        XCTAssertEqual(payload["amount"] as? Double, 25)
        XCTAssertEqual(payload["incurredAt"] as? Double, 1_800_000_000)
        XCTAssertEqual(payload["refresh"] as? Bool, false)
        XCTAssertNil(payload["windowDays"], "the window is the server's law; the client never sends one")
    }
```

- [ ] **Step 2: RED** — expected `has no member 'capability'`, `'withdrawn'`, `'payload'`.

- [ ] **Step 3: Implement** — in `WitnessCheckService.swift`:

Add to `Outcome`: `case updated(WitnessMatch)` and `case withdrawn`. Add `let capability: WitnessCapability` to the struct and to every `WitnessCheckResponse(...)` construction in `decode` (default `.available`). In `decode`, after reading `outcomeString`:
```swift
        let capability = (dict["capability"] as? String).flatMap(WitnessCapability.init(rawValue:)) ?? .available
```
Add cases:
```swift
        case "withdrawn":
            return WitnessCheckResponse(outcome: .withdrawn, refreshUnsupported: refreshUnsupported, capability: capability)
        case "updated":
            guard let match = decodeMatch(dict["match"]) else {
                return WitnessCheckResponse(outcome: .unknown(outcomeString), refreshUnsupported: refreshUnsupported, capability: capability)
            }
            return WitnessCheckResponse(outcome: .updated(match), refreshUnsupported: refreshUnsupported, capability: capability)
```
Extract the existing match-payload decoding into `private static func decodeMatch(_ raw: Any?) -> WitnessMatch?` and use it for both `"match"` and `"updated"`.

Append the service:
```swift
import FirebaseFunctions

/// The callable wrapper. Thin: builds the payload (pinned) and decodes the
/// answer (pinned). No UI, no persistence — SettlementService owns those.
struct WitnessCheckService {
    static func payload(for record: ConsequenceRecord, refresh: Bool) -> [String: Any] {
        [
            "obligationID": record.id.uuidString,
            "amount": record.amountOrGoal,
            "incurredAt": record.triggeredAt.timeIntervalSince1970,
            "refresh": refresh,
        ]
    }

    func check(obligation record: ConsequenceRecord, refresh: Bool) async throws -> WitnessCheckResponse {
        let callable = Functions.functions().httpsCallable("witnessCheck")
        let result = try await callable.call(Self.payload(for: record, refresh: refresh))
        return WitnessCheckResponse.decode(result.data)
    }
}
```
(Check `BankConnectionService.swift` for the exact `Functions` import and call style and mirror it.)

- [ ] **Step 4: GREEN** — `-only-testing:TitheTests/WitnessCheckServiceTests`. Expected: 9 pass.

- [ ] **Step 5: Mutant** — capability default `.available` → `.notConsented` — kills the safe-default pin. Revert.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Services/WitnessCheckService.swift TitheTests/WitnessCheckServiceTests.swift
git commit -m "feat(witness): WitnessCheckService — capability, updated/withdrawn, the callable wrapper; the client never sends a window (Slice 4, Task 7)"
```

---

### Task 8: `SettlementService` — the witness is the savings rail; maintenance on foreground

**Files:**
- Modify: `Tithe/Services/SettlementService.swift` (init seam, `SettleResult`, `settleSavings`, new `runWitnessMaintenance`)
- Modify: `Tithe/TitheApp.swift:758` (foreground hook)
- Create: `TitheTests/SettlementWitnessTests.swift` (pbxproj ids `SWTT0001/SWTT0002`)

**Interfaces:**
- Consumes: `ObligationPolicy` (Tasks 2–3), `WitnessCheckResponse` (Task 7), `ConsequenceStore.update(id:mutate:)`, `ConsequenceStore.loadAll()`.
- Produces:
  - `SettleResult` gains `case pendingWitness`, `case attested(ConsequenceRecord)`, `case attestationRefused`.
  - `init` gains `onWitnessCheck: ((ConsequenceRecord, Bool) async throws -> WitnessCheckResponse)? = nil` (the closure-injection seam; default `nil` → use `WitnessCheckService().check`).
  - `func attest(record:capability:) -> SettleResult`.
  - `func runWitnessMaintenance() async` — lapses expired claims, then auto-checks every `pendingWitness` record with `refresh: false`.
  - `onInitiateSavingsTransfer`, `authorizationText`, `savingsService` paths are **deleted** from this service.

- [ ] **Step 1: Write the failing tests** — `TitheTests/SettlementWitnessTests.swift`:

```swift
import XCTest
@testable import Tithe

/// The witness is the savings rail (Slice 4, Task 8). Everything through
/// the closure-injected seam; no network, no Keychain.
@MainActor
final class SettlementWitnessTests: XCTestCase {

    private var store: ConsequenceStore!
    private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    override func setUp() {
        super.setUp()
        let suite = UserDefaults(suiteName: "SettlementWitnessTests-\(UUID().uuidString)")!
        store = ConsequenceStore(defaults: suite)   // the store's injectable defaults, as ConsequenceStoreTests uses
    }

    private func owed() -> ConsequenceRecord {
        let r = ConsequenceRecord(id: UUID(), triggeredAt: t0, method: .future,
                                  amountOrGoal: 25, goalType: nil, outcome: .owed)
        store.append(r)
        return r
    }

    private func service(now: Date? = nil,
                         witness: @escaping (ConsequenceRecord, Bool) async throws -> WitnessCheckResponse)
    -> SettlementService {
        SettlementService(consequenceStore: store, now: { now ?? self.t0.addingTimeInterval(3_600) },
                          hasLinkedAccount: { true }, onWitnessCheck: witness)
    }

    func testAMatchSettlesTheRecordAndRecordsTheWitness() async {
        let r = owed()
        let match = WitnessMatch(obligationID: r.id.uuidString, transactionID: "txn-1", amount: 25, wasPending: false)
        let s = service { _, refresh in
            XCTAssertTrue(refresh, "the manual check is the billed one")
            return WitnessCheckResponse(outcome: .match(match), refreshUnsupported: false, capability: .available)
        }
        let result = await s.settle(record: r, userId: "u1")
        guard case .settled(let settled) = result else { return XCTFail("\(result)") }
        XCTAssertEqual(settled.witnessedTransactionID, "txn-1")
        XCTAssertNotNil(store.loadAll()[0].settledAt)
    }

    func testNoMatchClaimsAndStaysPending_GateLifted() async {
        let r = owed()
        let s = service { _, _ in WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available) }
        let result = await s.settle(record: r, userId: "u1")
        XCTAssertEqual(result, .pendingWitness)
        let stored = store.loadAll()[0]
        XCTAssertNotNil(stored.claimedAt)
        XCTAssertNil(stored.settledAt, "never settled on a word alone")
        XCTAssertFalse(ObligationPolicy.gatesNextSession(records: [stored], now: t0.addingTimeInterval(3_600)))
    }

    func testNotConsentedWithAvailableCapabilityDoesNotSettleOrAttest() async {
        let r = owed()
        let s = service { _, _ in WitnessCheckResponse(outcome: .notConsented, refreshUnsupported: false, capability: .notConsented) }
        let result = await s.settle(record: r, userId: "u1")
        XCTAssertEqual(result, .needsRelink)   // the D1 prompt path
        XCTAssertNil(store.loadAll()[0].settledAt)
    }

    func testAttestIsRefusedWhereTheWitnessCanOperate() {
        let r = owed()
        let s = service { _, _ in fatalError("not called") }
        XCTAssertEqual(s.attest(record: r, capability: .available), .attestationRefused)
        XCTAssertNil(store.loadAll()[0].settledAt)
    }

    func testAttestSettlesUnverifiedWhereItCannot() {
        let r = owed()
        let s = service { _, _ in fatalError("not called") }
        guard case .attested(let a) = s.attest(record: r, capability: .refreshUnsupported) else { return XCTFail() }
        XCTAssertNotNil(a.attestedAt)
        XCTAssertFalse(ObligationPolicy.countsTowardPublicTotal(a, now: t0.addingTimeInterval(3_600)))
    }

    func testMaintenanceLapsesAnExpiredClaimAndAutoChecksALiveOne() async {
        let expired = owed()
        store.update(id: expired.id) { ObligationPolicy.claim($0, now: self.t0) }
        let live = ConsequenceRecord(id: UUID(), triggeredAt: t0.addingTimeInterval(6 * 86_400), method: .future,
                                     amountOrGoal: 25, goalType: nil, outcome: .owed)
        store.append(live)
        store.update(id: live.id) { ObligationPolicy.claim($0, now: self.t0.addingTimeInterval(6 * 86_400)) }

        var checked: [(UUID, Bool)] = []
        let now = t0.addingTimeInterval(Double(WitnessRule.windowDays) * 86_400 + 60)
        let s = service(now: now) { record, refresh in
            checked.append((record.id, refresh))
            return WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available)
        }
        await s.runWitnessMaintenance()

        let records = Dictionary(uniqueKeysWithValues: store.loadAll().map { ($0.id, $0) })
        XCTAssertNotNil(records[expired.id]?.lapsedAt, "the closed window lapsed")
        XCTAssertNil(records[expired.id]?.claimedAt)
        // Mutant that must die: auto-check with refresh:true — every foreground bills.
        XCTAssertEqual(checked.map { $0.0 }, [live.id])
        XCTAssertEqual(checked.map { $0.1 }, [false])
    }

    func testWithdrawnRevertsASettledRecord() async {
        let r = owed()
        store.update(id: r.id) { ObligationPolicy.apply(WitnessMatch(obligationID: r.id.uuidString, transactionID: "pend-1", amount: 25, wasPending: true), to: $0, now: self.t0) }
        let s = service { _, _ in WitnessCheckResponse(outcome: .withdrawn, refreshUnsupported: false, capability: .available) }
        await s.runWitnessMaintenance()
        // Maintenance re-checks verified-while-pending records too; withdrawn reverts.
        let stored = store.loadAll()[0]
        XCTAssertNil(stored.settledAt)
        XCTAssertEqual(ObligationPolicy.state(of: stored, now: t0), .outstanding)
    }
}
```
Note: `SettleResult` must be `Equatable` for `XCTAssertEqual` — it already is.

- [ ] **Step 2: Register, RED** — pbxproj 4 entries; build. Expected: `extra argument 'onWitnessCheck'`, `no member 'pendingWitness'`, `no member 'attest'`, `no member 'runWitnessMaintenance'`.

- [ ] **Step 3: Implement** — in `SettlementService`:

`SettleResult` — add:
```swift
        /// The member claimed; the witness saw nothing yet; the window is open
        /// and the gate is lifted. Never "settled".
        case pendingWitness
        /// Ruling C: settled unverified where the witness could not operate.
        case attested(ConsequenceRecord)
        /// Attestation was requested where the witness CAN operate. Never shown
        /// as a choice; reaching it is a caller bug.
        case attestationRefused
```

Dependencies — delete `savingsService`, `authorizationText`, `onInitiateSavingsTransfer` (and `SavingsTransferOutcome`, `mapSavingsServiceOutcome`). Add:
```swift
    private let onWitnessCheck: (ConsequenceRecord, Bool) async throws -> WitnessCheckResponse
```
Init: parameter `onWitnessCheck: ((ConsequenceRecord, Bool) async throws -> WitnessCheckResponse)? = nil`, assigned as `self.onWitnessCheck = onWitnessCheck ?? { record, refresh in try await WitnessCheckService().check(obligation: record, refresh: refresh) }`. Remove the deleted parameters; fix the `TitheApp.swift:169` construction accordingly.

`settleSavings`:
```swift
    /// Ruling H: the member moved their own money; Tithe looks. The member's
    /// tap is the claim (lifts the gate for the window) and the billed
    /// manual check (refresh: true).
    private func settleSavings(record: ConsequenceRecord, userId: String) async -> SettleResult {
        guard hasLinkedAccount() else { return .needsRelink }
        let stamp = now()
        let claimed = ObligationPolicy.claim(record, now: stamp)
        consequenceStore.update(id: record.id) { _ in claimed }

        let response: WitnessCheckResponse
        do {
            response = try await onWitnessCheck(claimed, true)
        } catch {
            return .failed(error.localizedDescription)
        }
        return apply(response, to: claimed, now: stamp)
    }

    /// One place applies a witness answer to a record — used by the manual
    /// check and by maintenance.
    private func apply(_ response: WitnessCheckResponse, to record: ConsequenceRecord, now stamp: Date) -> SettleResult {
        switch response.outcome {
        case .match(let match), .updated(let match):
            let settled = ObligationPolicy.apply(match, to: record, now: stamp)
            consequenceStore.update(id: record.id) { _ in settled }
            return .settled(settled)
        case .withdrawn:
            let reverted = ObligationPolicy.withdraw(record)
            consequenceStore.update(id: record.id) { _ in reverted }
            return .pendingWitness   // the obligation re-surfaces; the caller re-reads state
        case .noMatch:
            return .pendingWitness
        case .notConsented:
            return .needsRelink      // the D1 consent prompt; attestation only via attest(record:capability:)
        case .unknown:
            return .pendingWitness   // never a match; the window keeps running
        }
    }

    /// Ruling C. Refused where the witness can operate.
    func attest(record: ConsequenceRecord, capability: WitnessCapability) -> SettleResult {
        guard let attested = ObligationPolicy.attest(record, capability: capability, now: now()) else {
            return .attestationRefused
        }
        consequenceStore.update(id: record.id) { _ in attested }
        return .attested(attested)
    }

    /// Foreground maintenance: lapse closed windows, then the FREE auto-check
    /// (refresh: false) for every live claim and every pending-witnessed
    /// settlement (so a posted form can still withdraw).
    func runWitnessMaintenance() async {
        let stamp = now()
        for record in consequenceStore.loadAll() where record.method == .future {
            switch ObligationPolicy.state(of: record, now: stamp) {
            case .lapsed:
                consequenceStore.update(id: record.id) { ObligationPolicy.lapse($0, now: stamp) }
            case .pendingWitness:
                if let response = try? await onWitnessCheck(record, false) {
                    _ = apply(response, to: record, now: stamp)
                }
            case .verified where record.witnessWasPending == true:
                if let response = try? await onWitnessCheck(record, false) {
                    _ = apply(response, to: record, now: stamp)
                }
            case .notAnObligation, .outstanding, .verified, .attested:
                continue
            }
        }
    }
```

`TitheApp.swift:758` — add beneath `checkPendingTransfers()`:
```swift
                    // Witness maintenance (Slice 4): lapse closed windows, then the
                    // free auto-check for live claims. Never bills a Refresh.
                    Task { await settlementService.runWitnessMaintenance() }
```

- [ ] **Step 4: GREEN** — `-only-testing:TitheTests/SettlementWitnessTests`. Expected: 7 pass. Then run any existing `SettlementService` tests in the suite: those asserting the Dwolla savings path are Dwolla-era truth — retarget them to the witness outcomes or delete ONLY tests whose subject (`onInitiateSavingsTransfer`) no longer exists, citing Ruling H.

- [ ] **Step 5: Mutants** — (1) `settleSavings` calls `onWitnessCheck(claimed, false)` — kills the "manual check is billed" pin; (2) maintenance calls with `true` — kills the auto-check pin; (3) `apply` treats `.noMatch` as `.settled` — kills "never settled on a word"; (4) `attest` ignores the policy's nil — kills the refusal pin. Revert each.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Services/SettlementService.swift Tithe/TitheApp.swift TitheTests/SettlementWitnessTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(witness): the witness is the savings rail — claim, check, apply, attest, foreground maintenance; Dwolla path deleted (Slice 4, Task 8)"
```

---

### Task 9: The commitment replaces the ACH authorization

**Files:**
- Modify: `Tithe/Utilities/CopyBank.swift` (new §13 after §12)
- Modify: `Tithe/Screens/Screen9B_LinkAccounts.swift:340-345, 375-395, 480-486`
- Modify: `Tithe/Screens/SettingsView.swift:784` (also clear the new keys on account removal)
- Create: `TitheTests/CommitmentCopyTests.swift` (pbxproj ids `CMCT0001/CMCT0002`)

**Interfaces:**
- Produces: `CopyBank.Commitment.statement(amount: Int) -> String`, `CopyBank.Commitment.moves(amount: Int, destination: String) -> String`; UserDefaults keys `tithe.commitment.text` and `tithe.commitment.acceptedAt`.

**FOUNDER GATE:** the draft below is a placeholder-of-record. Before merge, the founder rules the wording (counsel sees it); the implementer replaces the strings and the pins in one commit. Until then the draft ships nowhere.

- [ ] **Step 1: Write the failing test** — `TitheTests/CommitmentCopyTests.swift`:

```swift
import XCTest
@testable import Tithe

/// The commitment (Slice 4, S4-2): the member's promise, not Tithe's permission.
/// Pinned verbatim; the founder's final wording replaces both string and pin
/// in one commit. Mutant that must die: any wording in which Tithe is the
/// one who moves the money.
final class CommitmentCopyTests: XCTestCase {

    func testTheStatementIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Commitment.statement(amount: 25),
            "When I end a session early, I move $25 from my checking to my savings within 7 days. Tithe looks for the transfer. It never makes it.")
    }

    func testTheWindowInTheCopyIsTheRulesWindow() {
        // The number in the sentence is the number in the code.
        XCTAssertTrue(CopyBank.Commitment.statement(amount: 25).contains("within \(WitnessRule.windowDays) days"))
    }

    func testTheMemberIsTheAgentNeverTithe() {
        let s = CopyBank.Commitment.statement(amount: 25).lowercased()
        XCTAssertFalse(s.contains("authorize"))
        XCTAssertFalse(s.contains("debit"))
        XCTAssertFalse(s.contains("tithe to transfer"))
        XCTAssertTrue(s.hasPrefix("when i end a session early, i move"))
    }

    func testTheMovesLineNamesTheMemberAsMover() {
        XCTAssertEqual(CopyBank.Commitment.moves(amount: 10, destination: "savings"),
                       "When focus breaks, you move $10 from checking to savings.")
    }
}
```

- [ ] **Step 2: Register, RED.** Expected: `has no member 'Commitment'`.

- [ ] **Step 3: Implement** — `CopyBank` §13:

```swift
    // ============================================================
    // MARK: 13. The Commitment (Slice 4, S4-2)
    // ============================================================
    // Replaces the ACH debit authorization. First person — the member's
    // promise, which the session gate later holds them to. The number is
    // WitnessRule.windowDays so the sentence can never drift from the code.
    // FOUNDER GATE: draft of record until the founder rules the wording;
    // counsel sees the final. CommitmentCopyTests pins it verbatim.
    // pending review

    enum Commitment {
        static func statement(amount: Int) -> String {
            "When I end a session early, I move $\(amount) from my checking to my savings within \(WitnessRule.windowDays) days. Tithe looks for the transfer. It never makes it."
        }

        /// The completion screen's one-line restatement — the member is the mover.
        static func moves(amount: Int, destination: String) -> String {
            "When focus breaks, you move $\(amount) from checking to \(destination)."
        }
    }
```

Screen9B — replace `achAuthorizationText` with:
```swift
    /// The commitment (S4-2). Written verbatim to `tithe.commitment.text` on
    /// acceptance; the session gate enforces it.
    private var commitmentText: String {
        CopyBank.Commitment.statement(amount: Int(state.titheAmount))
    }
```
Replace the `"When focus breaks, " + $X + " moves\nfrom checking to …"` composition at ~375-380 with `Text(CopyBank.Commitment.moves(amount: Int(state.titheAmount), destination: state.destinationType.label))`. Rename `hasAuthorizedDebit` → `hasCommitted`. At ~480-486, replace the `tithe.poa.authorizationText` write with:
```swift
                    UserDefaults.standard.set(commitmentText, forKey: "tithe.commitment.text")
                    UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "tithe.commitment.acceptedAt")
```
Leave any server-side consent-record call that follows intact but pass `commitmentText`.

`SettingsView.swift:784` — alongside the existing removal, add `removeObject(forKey: "tithe.commitment.text")` and `"tithe.commitment.acceptedAt"`.

Search the app for any other reader of `tithe.poa.authorizationText` (`grep -rn "tithe.poa.authorizationText" Tithe`) — `ConsequenceService` (Task 5 removed it) and `SettlementService` (Task 8 removed it) should be the only ones; if a reader remains, it is a Dwolla remnant: remove the read.

- [ ] **Step 4: GREEN** — `-only-testing:TitheTests/CommitmentCopyTests` then the full iOS suite.

- [ ] **Step 5: Mutant** — change `"I move"` to `"Tithe moves"` → the agent pin dies → revert.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Utilities/CopyBank.swift Tithe/Screens/Screen9B_LinkAccounts.swift Tithe/Screens/SettingsView.swift TitheTests/CommitmentCopyTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(witness): the commitment replaces the ACH authorization — the member's promise, pinned; poa key retired (Slice 4, Task 9)"
```

---

### Task 10: Gate ritual and closeout

- [ ] Full backend suite on the lane tip: `cd backend/functions && npx jest` — expected 92/92.
- [ ] Full iOS suite on the lane tip (all of it, not `-only-testing`): expected 1050 + (3+16+5+3+1+3+7+4 = 42) = **1092**, 0 failures. Compute the real number from the run; the floor is what EXECUTES.
- [ ] Walk the flow on the simulator: `TITHE_START_SCREEN=14`, link (mock), reach the completion step — the commitment text renders, the "you move" line reads correctly. Screenshot to the founder.
- [ ] Founder rules the commitment wording → one commit replacing string + pin (if it changes).
- [ ] `chore(gate): floor 1050 -> <n> iOS, 86 -> 92 backend`; `merge(witness-slice-4)` into `ui-ux-audit-polish` on the founder's word; both state files (`STATUS.md` gate #1 → Slices 1–4 merged; `.continue-here.md`).
- [ ] Move `FINDING-2026-08-20-ach-authorization-contradicts-ruling-h.md` to `archive/2026-08/` with a one-line resolution note.
- [ ] **Founder-run, never this lane:** `firebase deploy` (now Slices 2+3+4's backend together, one stamp) · the Slice 5 comps for the outstanding card, the "I've made the transfer" CTA, pending/verified/attested states, and the gate's refusal surface (`SessionService.lastStartRefusal` is ready for it).

---

## Self-review (run before handing off)

**Spec coverage:** §4 lifecycle → Tasks 2–3 · §5 data → Task 1 · §6 policy + both-gates → Tasks 2–4 · §7 commitment → Task 9 · §8 check (manual/auto/lapse/withdraw) → Tasks 6–8 · §9 attestation + capability → Tasks 2, 6, 7, 8 · §10 grandfather/charity/fitness/surfaces-deferred → Tasks 2, 5, 10 · §11 refusals → pinned across 2, 3, 5, 8 · §12 done → Task 10. **Gap found and closed:** the break itself still initiated a transfer — Task 5 added.

**Type consistency:** `WitnessCapability` (Task 2) is the type Task 7 decodes and Task 8 consumes · `WitnessCheckResponse.Outcome` cases `.match/.updated/.withdrawn/.noMatch/.notConsented/.unknown` used identically in Tasks 7 and 8 · `ObligationPolicy.apply(_:to:now:)` signature identical in Tasks 3 and 8 · `SettleResult` cases `.pendingWitness/.attested/.attestationRefused` identical in Task 8's tests and code · `ConsequenceStore.update(id:mutate:)` used with the existing signature throughout.

**Placeholder scan:** the commitment wording is an explicit founder gate, not a TBD — the draft is real text, pinned, with the replacement procedure named.
