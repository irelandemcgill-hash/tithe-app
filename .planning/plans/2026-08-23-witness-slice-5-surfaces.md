# Witness Slice 5 — Surfaces Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Wire Home, Ledger, and the break moment to the Slice 4 obligation lifecycle — the three parked hero comps go live, the gaps (lapsed, charity, unlinked, attested, refusal) fill in with the same components, and every Dwolla-era string on those surfaces dies.

**Architecture:** One pure presenter (`ObligationSurface.resolve`) derives the single most urgent surface from the store; HomeView consumes it through `HomeInputs`, replacing `TransferEngineGate`'s three false constants. Claim/attest run through `SettlementService` (attest only off a live capability). Copy lives in a new `CopyBank.Obligation` section, pinned.

**Tech Stack:** Swift/SwiftUI, XCTest, no backend changes.

**Spec:** `.planning/specs/2026-08-23-witness-slice-5-surfaces-design.md`

## Global Constraints

- Ruling H: no copy or CTA implies Tithe moves money; verb is "put … into" (commitment `02adbdf`); never claim money "reached" anywhere unverified (§8.9).
- Ruling C: attestation only off a capability returned by a check run in the same call chain (`refresh: false`, free); `.available` refused; nothing persisted.
- No new comps; compose `HomeOutstandingHero` / `HomeStatusHero` / `HomeSettledHero`.
- Grandfathered (`triggeredAt < ObligationPolicy.witnessLaunchDate`) → no hero, no gate.
- Lapsed/withdrawn never displace `.active`.
- Billed checks (`refresh: true`) only from a deliberate tap; per-record stamp `tithe.witness.lastBilledCheck.<recordID>` disables the CTA for the rest of the foreground.
- Store mutation only via `ConsequenceStore.update(id:mutate:)`; the presenter never mutates.
- New test files need exactly 4 pbxproj entries each (mirror `WCTS0001/WCTS0002`); assert chosen ids unused; `plutil -lint` after.
- TDD every task: failing test → RED for the right reason → GREEN → named mutant killed and reverted by inverse edit. Never `git checkout --`/`reset --hard`/`clean`. Never `firebase deploy`.
- Test env: `export TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-main"` as its own statement; simulator id `3B1D3859-0777-4F3F-AFF6-BEE14DA67F54` (booted iPhone 17).
- Existing interfaces (verbatim): `ObligationPolicy.state(of:now:) -> ObligationState` (`.notAnObligation/.outstanding/.pendingWitness/.verified/.lapsed/.attested`), `ObligationPolicy.gatesNextSession(records:now:)`, `ObligationPolicy.witnessLaunchDate`; `SettlementService.settle(record:userId:) async -> SettleResult`, `SettleResult` cases `.settled(ConsequenceRecord)/.awaitingDonation/.needsRelink/.insufficientFunds(available:)/.failed(String)/.notEligible/.pendingWitness/.withdrawn/.attested(ConsequenceRecord)/.attestationRefused`, `attest(record:capability:) -> SettleResult`, seam `onWitnessCheck: (ConsequenceRecord, Bool) async throws -> WitnessCheckResponse`, `hasLinkedAccount: () -> Bool`; `WitnessCheckResponse.capability: WitnessCapability` (`.available/.notConsented/.refreshUnsupported/.noDestination/.itemDisconnected`); `ConsequenceStore.loadAll()/outstandingOwed()/update(id:mutate:)`; `WitnessRule.windowDays == 7`.

---

### Task 1: `ObligationSurface` — the pure presenter

**Files:**
- Create: `Tithe/Services/ObligationSurface.swift`
- Test: `TitheTests/ObligationSurfaceTests.swift` (pbxproj ids `OBSF0001`/`OBSF0002`)

**Interfaces:**
- Consumes: `ObligationPolicy.state(of:now:)`, `.witnessLaunchDate`; `ConsequenceRecord` fields `id`, `method` (`TitheMethod.future/.cause`), `triggeredAt`, `amountOwed`, `settledAt`, `attestedAt`, `outcome == .owed`.
- Produces: `enum ObligationSurface { case none, outstanding(ConsequenceRecord, othersCount: Int), lapsed(ConsequenceRecord, othersCount: Int), pending(ConsequenceRecord), settledRecede(ConsequenceRecord, attested: Bool) }`, `static func resolve(records: [ConsequenceRecord], now: Date) -> ObligationSurface`, `static let recedeWindow: TimeInterval = 86_400`.

- [ ] **Step 1: Write the failing tests** — `TitheTests/ObligationSurfaceTests.swift`. Build records with the ObligationPolicyTests fixture pattern (`t0 = Date(timeIntervalSince1970: 1_800_000_000)`, after launch; `legacyT0` before launch). Table:
  - outstanding record → `.outstanding(r, othersCount: 0)`
  - two outstanding → oldest wins, `othersCount: 1`
  - lapsed (claimed, window closed, unmatched) → `.lapsed`
  - outstanding + pending → outstanding wins (gating first)
  - pending only → `.pending`
  - verified `settledAt` 1h ago → `.settledRecede(attested: false)`
  - attested 1h ago → `.settledRecede(attested: true)`
  - verified 25h ago → `.none` (recede window)
  - grandfathered outstanding (`legacyT0`) → `.none`
  - fitness record → never surfaces
  - charity outstanding → `.outstanding` (method carried in the record)
- [ ] **Step 2: Register in pbxproj** (4 entries, ids `OBSF0001`/`OBSF0002`, assert unused first; `grep -c` → 4; `plutil -lint`). Run only this suite. Expected RED: `cannot find 'ObligationSurface'`.
- [ ] **Step 3: Implement** `Tithe/Services/ObligationSurface.swift`:

```swift
import Foundation

/// Slice 5 (spec §4): the single most urgent money-obligation surface,
/// derived — never stored. Pure: no I/O, no clock of its own.
enum ObligationSurface: Equatable {
    case none
    case outstanding(ConsequenceRecord, othersCount: Int)
    case lapsed(ConsequenceRecord, othersCount: Int)
    case pending(ConsequenceRecord)
    case settledRecede(ConsequenceRecord, attested: Bool)

    /// §8.10's recede: a settled card shows for a day, then Home returns to rest.
    static let recedeWindow: TimeInterval = 86_400

    static func resolve(records: [ConsequenceRecord], now: Date) -> ObligationSurface {
        // Money obligations at/after launch — the gate's own filter (spec §3).
        let eligible = records.filter {
            ($0.method == .future || $0.method == .cause)
                && $0.triggeredAt >= ObligationPolicy.witnessLaunchDate
        }
        let byAge = eligible.sorted { $0.triggeredAt < $1.triggeredAt }

        let gating = byAge.filter {
            let s = ObligationPolicy.state(of: $0, now: now)
            return s == .outstanding || s == .lapsed
        }
        if let first = gating.first {
            let others = gating.count - 1
            return ObligationPolicy.state(of: first, now: now) == .lapsed
                ? .lapsed(first, othersCount: others)
                : .outstanding(first, othersCount: others)
        }
        if let pending = byAge.first(where: { ObligationPolicy.state(of: $0, now: now) == .pendingWitness }) {
            return .pending(pending)
        }
        if let receded = byAge.last(where: { r in
            guard let settled = r.settledAt else { return false }
            return now.timeIntervalSince(settled) < recedeWindow
        }) {
            return .settledRecede(receded, attested: receded.attestedAt != nil)
        }
        return .none
    }
}
```

- [ ] **Step 4: GREEN** — run the suite.
- [ ] **Step 5: Mutants** (each applied, killed, reverted by inverse edit): (a) drop the `witnessLaunchDate` filter → grandfather test fails; (b) `sorted >` instead of `<` → oldest-wins test fails; (c) `recedeWindow` comparison `>=` → 25h test fails.
- [ ] **Step 6: Commit** `feat(witness): ObligationSurface — the pure surface presenter (Slice 5, Task 1)`.

---

### Task 2: `CopyBank.Obligation` + break-moment line; Dwolla strings retired

**Files:**
- Modify: `Tithe/Utilities/CopyBank.swift` (new section after `Commitment`; retire 4 `Home` strings)
- Modify: `Tithe/Views/ExitConfirmView.swift:49-58` (`settleCopy`, `.future` case)
- Test: append to `TitheTests/CommitmentCopyTests.swift` (registered) a new class `ObligationCopyTests`

**Interfaces:**
- Produces: `CopyBank.Obligation` statics — `putInstruction(amount: Int, destination: String) -> String`, `linkInstruction`, `giveInstruction(amount: Int, cause: String) -> String`, `lapsedLine`, `withdrawnNotice`, `checkFailedNotice`, `refusalNotice`, `watchingLine`, `capabilityLine(_: WitnessCapability) -> String`, `claimCTA`, `linkCTA`, `giveCTA`, `attestCTA`, `attestedCaption`, `reachedCaption(destination: String) -> String`, `andMore(_ n: Int) -> String`, `breakMomentLine(destination: String) -> String`.
- Retires: `CopyBank.Home.toFutureCaption`, `.completeTransferCTA`, `.pendingNote`, `.settledCaption` (deleted; compile errors surface remaining readers — Tasks 4–5 replace them; this task may leave `Home` readers temporarily pointing at `Obligation` equivalents ONLY where the task text below says so).

- [ ] **Step 1: Failing tests** (append to `TitheTests/CommitmentCopyTests.swift`):

```swift
final class ObligationCopyTests: XCTestCase {
    func testInstructionsArePinned() {
        XCTAssertEqual(CopyBank.Obligation.putInstruction(amount: 25, destination: "savings"),
                       "Put $25 from checking into your savings.")
        XCTAssertEqual(CopyBank.Obligation.giveInstruction(amount: 25, cause: "Direct Relief"),
                       "Give $25 to Direct Relief within 7 days.")
        XCTAssertEqual(CopyBank.Obligation.linkInstruction,
                       "Link the account you put it into so Tithe can look.")
        XCTAssertEqual(CopyBank.Obligation.lapsedLine, "The 7 days passed. The transfer is still owed.")
        XCTAssertEqual(CopyBank.Obligation.withdrawnNotice, "Your bank reversed the transfer. It’s still owed.")
        XCTAssertEqual(CopyBank.Obligation.watchingLine, "Watching for your transfer.")
        XCTAssertEqual(CopyBank.Obligation.refusalNotice, "Settle what you owe first.")
        XCTAssertEqual(CopyBank.Obligation.claimCTA, "I’ve made the transfer")
        XCTAssertEqual(CopyBank.Obligation.attestCTA, "Confirm on my word")
        XCTAssertEqual(CopyBank.Obligation.attestedCaption, "on your word")
        XCTAssertEqual(CopyBank.Obligation.reachedCaption(destination: "investments"), "reached investments")
        XCTAssertEqual(CopyBank.Obligation.andMore(1), "and 1 more")
    }
    func testWindowTracksTheRule() {
        XCTAssertTrue(CopyBank.Obligation.giveInstruction(amount: 1, cause: "x")
            .contains("within \(WitnessRule.windowDays) days"))
        XCTAssertTrue(CopyBank.Obligation.breakMomentLine(destination: "savings")
            .contains("within \(WitnessRule.windowDays) days"))
    }
    func testCapabilityLinesNeverBlameTheMember() {
        XCTAssertEqual(CopyBank.Obligation.capabilityLine(.notConsented), "Tithe isn’t allowed to look yet.")
        XCTAssertEqual(CopyBank.Obligation.capabilityLine(.refreshUnsupported), "Your bank doesn’t let Tithe look right away.")
        XCTAssertEqual(CopyBank.Obligation.capabilityLine(.noDestination), "No account to watch.")
        XCTAssertEqual(CopyBank.Obligation.capabilityLine(.itemDisconnected), "Your bank disconnected.")
        XCTAssertEqual(CopyBank.Obligation.capabilityLine(.available), "")
    }
    func testTheBreakMomentIsHonest() {
        XCTAssertEqual(CopyBank.Obligation.breakMomentLine(destination: "savings"),
                       "You put it into your savings within 7 days. Tithe looks for the transfer.")
        let s = CopyBank.Obligation.breakMomentLine(destination: "savings").lowercased()
        XCTAssertFalse(s.contains("settles")); XCTAssertFalse(s.contains("business days"))
    }
}
```

- [ ] **Step 2: RED** (`has no member 'Obligation'`). **Step 3: Implement** the section in `CopyBank.swift` (format strings interpolate `WitnessRule.windowDays`, never a literal 7; `andMore(n)` returns `"and \(n) more"`). Replace `ExitConfirmView.settleCopy` `.future` return with `CopyBank.Obligation.breakMomentLine(destination: onboardingState.destinationType.label)` and delete the stale comment block; delete the four retired `Home` strings and patch their current readers minimally: `HomeOutstandingHero` → `Obligation.putInstruction` placeholder note param comes in Task 4, so for THIS task point the component's two `Text` lines at `CopyBank.Obligation.claimCTA` / empty caption via literal `""` is NOT allowed — instead defer deletion of `toFutureCaption`+`completeTransferCTA`+`pendingNote`+`settledCaption` to Task 4 if the build would break; the pin for their absence runs at Task 4's gate. (Executor: check readers with `grep -rn "toFutureCaption\|completeTransferCTA\|pendingNote\|settledCaption" Tithe` — if only `HomeComponents.swift` reads them, defer the deletion; note it in the commit body.)
- [ ] **Step 4: GREEN** — `-only-testing:TitheTests/CommitmentCopyTests`. **Step 5: Mutant** — flip `breakMomentLine` to "Tithe puts it into" → member-agency test fails; revert.
- [ ] **Step 6: Commit** `feat(witness): CopyBank.Obligation — the surface register; the break moment tells the truth (Slice 5, Task 2)`.

---

### Task 3: SettlementService — live-capability attest + billed-check stamp

**Files:**
- Modify: `Tithe/Services/SettlementService.swift`
- Test: append to `TitheTests/SettlementWitnessTests.swift` (registered)

**Interfaces:**
- Produces: `func attestWithLiveCapability(record:userId:) async -> SettleResult`; `static func billedCheckKey(_ id: String) -> String` returning `"tithe.witness.lastBilledCheck.\(id)"`; billed checks stamp `defaults.set(now, forKey: billedCheckKey(record.id))`; `func hasRecentBilledCheck(_ record: ConsequenceRecord) -> Bool` (stamp exists and `runWitnessMaintenance` clears all stamps at its start — foreground boundary). `SettleResult.insufficientFunds` deleted.
- Consumes: existing `attest(record:capability:)`, `onWitnessCheck`.

- [ ] **Step 1: Failing tests** (fake `onWitnessCheck` already exists in the file’s harness):
  - `testAttestWithLiveCapabilityRunsAFreeCheckFirst` — fake returns capability `.noDestination`, outcome `.noMatch`; assert the seam saw `refresh == false` and result is `.attested`.
  - `testAttestRefusedWhenLiveCapabilityIsAvailable` — fake returns `.available`; result `.attestationRefused`; record unchanged.
  - `testAttestFailsClosedWhenTheCheckThrows` — fake throws; result is `.failed`, record unchanged.
  - `testBilledCheckStampsAndMaintenanceClears` — after a claim (`settle` on outstanding), `hasRecentBilledCheck(r)` true; after `runWitnessMaintenance()`, false.
  - `testFreeRecheckDoesNotStamp` — second `settle` on the now-pending record (free path) leaves the stamp cleared state unchanged.
- [ ] **Step 2: RED** (missing symbols). **Step 3: Implement**: `attestWithLiveCapability` = `do { let resp = try await onWitnessCheck(record, false); if case .match = resp.outcome { /* the witness found it while we were about to attest */ return await settle(record: record, userId: userId) }; return attest(record: record, capability: resp.capability) } catch { return .failed("attest check failed") }`. Stamp inside `settleSavings` immediately after a billed (`!alreadyPending`) check returns. Clear stamps in `runWitnessMaintenance` first line (`defaults.dictionaryRepresentation().keys.filter { $0.hasPrefix("tithe.witness.lastBilledCheck.") }.forEach(defaults.removeObject)`). Delete `.insufficientFunds` and its LedgerView switch arm.
- [ ] **Step 4: GREEN** — `-only-testing:TitheTests/SettlementWitnessTests -only-testing:TitheTests/SettlementServiceTests`. **Step 5: Mutants**: (a) `attestWithLiveCapability` passes `true` to the seam → refresh-flag pin fails; (b) skip the stamp → stamp test fails. Revert both.
- [ ] **Step 6: Commit** `feat(witness): attest only off a live capability; billed checks stamped per record (Slice 5, Task 3)`.

---

### Task 4: Resolver + components take the surface

**Files:**
- Modify: `Tithe/Screens/Home/HomeStateResolver.swift` (delete `TransferEngineGate`; `HomeInputs` gains `obligation: ObligationSurface = .none`, drops `pendingTransferAction`/`transferPending`/`transferSettled`; resolver maps the surface, lapsed-yields-to-active)
- Modify: `Tithe/Screens/Home/HomeComponents.swift` (`HomeOutstandingHero` gains `note: String`, `ctaTitle: String`; `HomeStatusHero` gains `note: String`, optional `secondaryTitle: String?`+`secondaryAction`; `HomeSettledHero` gains `caption: String`; retired `Home` strings deleted here with their readers)
- Test: extend `TitheTests/HomeStateResolverTests.swift` (registered; find exact name with `grep -rn "HomeStateResolver" TitheTests`)

**Interfaces:**
- Consumes: `ObligationSurface` (Task 1), `CopyBank.Obligation` (Task 2).
- Produces: resolver mapping used by Task 5: `.outstanding/.lapsed` → `.outstandingAction` unless `sessionActive`; `.pending` → `.transferPending`; `.settledRecede` → `.transferSettled`.

- [ ] **Step 1: Failing resolver tests**: outstanding surface → `.outstandingAction`; lapsed + `sessionActive` → `.active`; outstanding + `sessionActive` → `.active` (gating never displaces a running session — it gates the NEXT one); pending → `.transferPending`; settledRecede → `.transferSettled`; `.none` → prior behavior. Update any existing tests that set the three deleted booleans.
- [ ] **Step 2: RED.** **Step 3: Implement** resolver:

```swift
switch i.obligation {
case .outstanding, .lapsed:
    if !i.sessionActive { return .outstandingAction }        // 2, yields to 3
case .pending, .settledRecede, .none: break
}
if i.sessionActive { return .active }                        // 3
// … startingSoon, reclaimed unchanged …
if case .pending = i.obligation { return .transferPending }  // 6a
if case .settledRecede = i.obligation { return .transferSettled } // 6b
```

  Component params with defaults preserving current call sites where possible; delete the four retired `CopyBank.Home` strings together with their component readers (`grep` must come back empty for all four).
- [ ] **Step 4: GREEN** resolver suite + full app build. **Step 5: Mutant** — drop the `!i.sessionActive` guard → lapsed-yields-to-active test fails; revert.
- [ ] **Step 6: Commit** `feat(witness): resolver + heroes take ObligationSurface; TransferEngineGate retired (Slice 5, Task 4)`.

---

### Task 5: HomeView wiring — cards, CTAs, notices, Start control

**Files:**
- Modify: `Tithe/Screens/Home/HomeView.swift` (~160-260 inputs; ~655-700 hero switch; Start control; notice slot)

**Interfaces:**
- Consumes: everything above; `settlementService.settle(record:userId:)`, `.attestWithLiveCapability`, `.hasRecentBilledCheck`; `sessionService.lastStartRefusal`; `ObligationPolicy.gatesNextSession(records:now:)`.
- Produces: `@State private var obligationNotice: String?` (one-render notice slot), `@State private var lastCheckCapability: WitnessCapability?` (this-render only), `@AppStorage`-style recede dismissal via app-group defaults key `tithe.witness.recedeDismissed.<recordID>`.

- [ ] **Step 1:** Inputs: `obligation:` = `ObligationSurface.resolve(records: consequenceStore.loadAll(), now: Date())`, mapped to `.none` when its record's recede-dismissed flag is set. Start control (`grep -n "Start now\|startSession" HomeView.swift` for the exact site): wrap in `if !ObligationPolicy.gatesNextSession(records: consequenceStore.outstandingOwed(), now: Date())`. Refusal notice: `.onChange(of: sessionService.lastStartRefusal)` → if `.obligationOutstanding`, `obligationNotice = CopyBank.Obligation.refusalNotice`.
- [ ] **Step 2:** Hero switch — `.outstanding(r, others)` / `.lapsed(r, others)`:

```swift
let method = r.method
let unlinked = method == .future && !settlementService.hasLinkedDestination
let note: String = {
    var n: String
    if case .lapsed = surface { n = CopyBank.Obligation.lapsedLine }
    else if unlinked { n = CopyBank.Obligation.linkInstruction }
    else if method == .cause { n = CopyBank.Obligation.giveInstruction(amount: Int(r.amountOwed), cause: r.charityName ?? "your cause") }
    else { n = CopyBank.Obligation.putInstruction(amount: Int(r.amountOwed), destination: onboardingState.destinationType.label) }
    if others > 0 { n += " " + CopyBank.Obligation.andMore(others) }
    return n
}()
HomeOutstandingHero(
    reclaimedValue: LedgerNarrative.formatDuration(seconds: r.sessionSeconds ?? 0),
    stake: String(format: "$%.0f", r.amountOwed),
    note: note,
    ctaTitle: unlinked ? CopyBank.Obligation.linkCTA
             : method == .cause ? CopyBank.Obligation.giveCTA
             : CopyBank.Obligation.claimCTA,
    completeTransfer: { claim(r, unlinked: unlinked) }
)
```

  (Executor: check `ConsequenceRecord` for the real duration/charity field names — `grep -n "sessionSeconds\|charityName\|durationSeconds\|cause" Tithe/Models/ConsequenceRecord.swift` — and use what exists; fall back to omitting the reclaimed line's session tie rather than reading `sessionService`. Expose `hasLinkedDestination` on SettlementService as `hasLinkedAccount()` passthrough if not already public.)
  `claim(_:unlinked:)`: unlinked → route to Screen9B destination step (existing navigation: `grep -n "showLedgerFromLine\|Screen9B\|linkAccounts" HomeView.swift` and reuse the app's screen-routing pattern; if none exists from Home, set the existing `showLedgerFromLine = true` fallback and note it); linked → guard `!settlementService.hasRecentBilledCheck(r)`, set working state, `Task { let result = await settlementService.settle(record: r, userId: uid); await MainActor.run { apply(result) } }`.
  `apply(result)`: `.settled/.attested` → nothing (store re-resolve shows recede); `.pendingWitness` → `lastCheckCapability` from the service's last response if exposed, else nil; `.withdrawn` → `obligationNotice = CopyBank.Obligation.withdrawnNotice`; `.needsRelink` → route to linking; `.failed/.notEligible` → `obligationNotice = CopyBank.Obligation.checkFailedNotice`; `.awaitingDonation` → existing charity behavior (no notice).
- [ ] **Step 3:** `.pending(r)` → `HomeStatusHero(amount:, note: lastCheckCapability.flatMap { $0 == .available ? nil : CopyBank.Obligation.capabilityLine($0) } ?? CopyBank.Obligation.watchingLine, secondaryTitle: (lastCheckCapability != nil && lastCheckCapability != .available) ? CopyBank.Obligation.attestCTA : nil, secondaryAction: { Task { apply(await settlementService.attestWithLiveCapability(record: r, userId: uid)) } }, viewDetails: { showLedgerFromLine = true })`. `.settledRecede(r, attested)` → `HomeSettledHero(amount:, caption: attested ? CopyBank.Obligation.attestedCaption : CopyBank.Obligation.reachedCaption(destination: onboardingState.destinationType.label), done: { markRecedeDismissed(r.id) })`. Notice slot: a one-line `Text(obligationNotice)` under the hero, cleared on next `resolve`.
- [ ] **Step 4:** Build + full iOS suite (this task is wiring; its behavior pins live in Tasks 1–4 and the Task 7 walk). VoiceOver: `accessibilityLabel` on the claim CTA = its title; working state announces "Checking".
- [ ] **Step 5: Commit** `feat(witness): Home renders the lifecycle — claim, attest, notices, the gate's absence (Slice 5, Task 5)`.

---

### Task 6: Ledger rows

**Files:**
- Modify: `Tithe/Screens/LedgerView.swift`
- Test: append to `TitheTests/SettlementWitnessTests.swift` only if a pure helper is extracted; row rendering is verified in Task 7's walk

**Interfaces:**
- Consumes: `ObligationPolicy.state(of:now:)`, `CopyBank.Obligation`.

- [ ] **Step 1:** Row treatment by state: `.lapsed` → `CopyBank.Obligation.lapsedLine` caption under the amount, fulfill CTA kept; `.pendingWitness` → caption `CopyBank.Obligation.watchingLine`, fulfill CTA hidden; `.attested` → caption `CopyBank.Obligation.attestedCaption` beside the settled badge. Find the row builder with `grep -n "isOutstanding\|settled badge\|fulfill" LedgerView.swift`.
- [ ] **Step 2:** Build; run `-only-testing:TitheTests/SettlementWitnessTests` (regression) + the ledger's existing suites (`grep -rn "Ledger" TitheTests --include=*.swift -l`).
- [ ] **Step 3: Commit** `feat(witness): ledger rows speak the lifecycle (Slice 5, Task 6)`.

---

### Task 7: Debug seeding + the walk + screenshots

**Files:**
- Modify: `Tithe/OnboardingState.swift` (or `TitheApp.swift` — wherever `applyDebugStartOverridesIfNeeded` lives) — `TITHE_OBLIGATION_STATE` env, DEBUG-only, same pattern as `TITHE_START_SCREEN`
- No test file; the deliverable is the walk

- [ ] **Step 1:** In the DEBUG override block: read `TITHE_OBLIGATION_STATE` ∈ `outstanding|lapsed|pending|verified|attested|charity|unlinked`; seed `ConsequenceStore()` with one matching record (`triggeredAt` now-1h for live states, now-8d claimed-unmatched for lapsed, `settledAt` now-1h for verified/attested), set `isOnboardingComplete = true`. For `unlinked`, also clear the linked-account store.
- [ ] **Step 2:** Walk all seven on the booted simulator (`SIMCTL_CHILD_TITHE_OBLIGATION_STATE=…`), screenshot each to the scratchpad, send to the founder. Verify: gate hides Start on outstanding/lapsed; pending shows no claim CTA; attested caption reads "on your word"; VoiceOver labels via the accessibility inspector dump (`xcrun simctl accessibility` not available — read the view code instead and confirm labels set).
- [ ] **Step 3: Commit** `feat(witness): TITHE_OBLIGATION_STATE debug seeding; the seven-card walk (Slice 5, Task 7)`.

---

### Task 8: Gate ritual

- [ ] Full iOS suite + backend suite on the tip; floors by execution (`MIN_IOS_TESTS`/`MIN_BACKEND_TESTS` in `scripts/ship-check.sh` — bump in the same commit, say why).
- [ ] Chore, same commit or its own: delete `TitheTests/SavingsConsequenceServiceTests.swift` (unregistered, tests a rail that no longer exists) AND `Tithe/Services/SavingsConsequenceService.swift` if `grep -rn "SavingsConsequenceService" Tithe TitheTests` shows no remaining production reader; cite Ruling H in the commit.
- [ ] `bash scripts/ship-check.sh` → PASS.
- [ ] Update `.planning/STATUS.md` (gate #1: Slice 5 built) + `.planning/.continue-here.md`.
- [ ] Founder gates recorded, not performed: TestFlight build; counsel packet (commitment variants + the new surface copy).

## Self-review (done at write time)

- **Spec coverage:** §4→T1 · §5 cards/notices/dismissal→T2/T4/T5 · §5 break moment→T2 · §6 service→T3 · §7 ledger→T6 · §8 debug+walk+a11y→T7 · §9 refusals pinned across T1/T3/T4 · §10→T8. S5-6 (stats) is a documented no-op — no task, by ruling.
- **Placeholder scan:** none; executor-verification greps are explicit commands, not TBDs.
- **Type consistency:** `ObligationSurface` cases match between T1/T4/T5; `attestWithLiveCapability(record:userId:)` consistent T3/T5; `CopyBank.Obligation` names consistent T2/T5/T6.
- **Known unknowns named for the executor:** exact `ConsequenceRecord` duration/charity field names (T5 Step 2 grep); Home→Screen9B routing existence (T5); ledger row builder location (T6); resolver test file name (T4).
