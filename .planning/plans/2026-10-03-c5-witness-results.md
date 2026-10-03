# C-5: the app hears the witness's answer for every obligation a check carries — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Status: PROPOSED, 2026-10-03.** Founder instruction, verbatim: "plan C-5 for build 31". That is a request for this plan, not a conversion. **C-5 is money path** (`SettlementService.swift` and `ObligationPolicy.swift` are on the gated list and in `MoneyPathDigestPinTests`). Nothing here is built until she converts it. The words that convert it: **"approve the C-5 plan"** (with D1 and D2 as recommended unless she says otherwise). The words that land it: **"land C-5"**.

---

## Part 0: Why (the gap, verified in code)

ENG-3 C-2 (deployed 2026-10-03, `DEPLOYED.md`) withdraws a match made on a PENDING bank transfer when Plaid removes that pending row before it posts (`backend/functions/index.js:418-425`). Plaid reports a removal ONCE, in whichever drain happens to collect it; the cursor then moves past it (`index.js:463-465`). The server resolves only the obligations the call lists (`index.js:260-261`, `369`). Two client facts break the loop:

1. **The list leaves the record out.** `WitnessCheckService.others` excludes every `.verified` record (`Tithe/Services/WitnessCheckService.swift:155-158`), including one verified on a pending sighting (`witnessWasPending == true`). Only maintenance checks that record, and only as its own primary (`SettlementService.swift:321-323`). Every check carries the others (`SettlementService.swift:122-128`), so maintenance's check for ANOTHER obligation, or the member's own check, can collect the removal first. The record stays settled on money that never moved.
2. **The app ignores the per-obligation answers.** The server returns `results` keyed by obligation id (`index.js:368`, `384`, `422`, `436-447`, `461`, `470`). The decoder reads only the top-level `outcome` (`WitnessCheckService.swift:59-99`). So even a record that IS in the list and IS withdrawn by the server stays settled on the device; the server has deleted its witness doc (`index.js:419`), so no later check can replay it.

Effect: a false "kept" on an obligation whose transfer the bank cancelled. Tithe never moves money; nothing is taken from anyone. Production has 0 bank links today (2026-10-03 census), so it has not happened.

---

## Part 1: Gap Audit (founder standing rule, 2026-09-09)

Scope: the savings-obligation witness loop end to end: Home / Ledger "I've made the transfer" (claim + billed check), the attest pre-check, foreground maintenance, the callable, and the re-surfaced obligation on Home.

### 1. Gap Audit Checklist

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| G1 | A check lists the member's obligations | `others()` lists outstanding, pending-witness, lapsed (`WitnessCheckService.swift:147-161`) | A record verified on a PENDING transfer is never listed except as maintenance's own primary, so another check can consume its removal | degrades (false "kept") | this plan, T2 |
| G2 | The answer comes back | Server sends `results` per obligation (`index.js:368-470`); client decodes the head only (`WitnessCheckService.swift:59-99`) | Every non-primary answer is dropped: withdrawals are lost for good; matches wait for that obligation's own check to replay (`index.js:427-438`) | degrades | this plan, T1 |
| G3 | The answer is applied | `apply` handles the primary only (`SettlementService.swift:219-243`); maintenance discards the result (`:317-323`) | No rule says what an answer may do to an obligation the check was NOT about | degrades | this plan, T3 + T4 |
| G4 | Maintenance walks every record | Iterates a snapshot taken before any check (`SettlementService.swift:313`) | Once T4 applies other answers, a later iteration acts on a stale state: re-checks a just-withdrawn record, or `lapse`s a record a sibling's answer just settled (writes `claimedAt: nil` and `lapsedAt` onto a settled record) | degrades (created by the fix; closed in the same task) | this plan, T4 |
| G5 | Three call sites call the witness | `:207` (settle), `:275` (attest pre-check), `:317`/`:321` (maintenance) | A new call site could bypass the others' answers | polish (tripwire) | this plan, T4 |
| G6 | The member sees the re-surfaced obligation | Home re-resolves from the store after every check result (`HomeView.swift:1740-1756`, "the store re-resolve renders the truth"); a maintenance withdrawal today is silent (`SettlementService.swift:317-323` discards the result) | A withdrawal of ANOTHER obligation shows no notice; the obligation simply reappears as outstanding and gates the next session. Same as today's maintenance withdrawal. No new string | none (by design, see Part 2) | — |
| G7 | Ledger list | Ledger's `records` reloads on `onAppear` / scene phase only (`SettlementService.swift:177-182` comment) | Until it reappears, Ledger may show the other obligation's old state. Pre-existing, same for maintenance today | polish | carried |
| S-1 | Server: a pending-held match with no posted form and no removal | Falls through to `firstMatch` (`index.js:426-431`, "Deliberately NOT short-circuited") with its own pending id spent | It can take a NEW same-amount credit meant for a newer obligation (server sorts oldest first, `index.js:260-261`). **Pre-existing: maintenance does this every foreground today** (`SettlementService.swift:321-323`). T2 adds the record to more checks, so it happens on more drains, not in more situations. **CORRECTED 2026-10-03 after the payments and Swift reviews: understated. With T2 the pending-held record rides the member's own billed claim for a newer obligation, and the server resolves the older one first, so on that claim the steal goes from "only if the credit synced before the app opened" to nearly always. Effect: the obligation the member just paid shows not yet seen and the older one swaps transactions until posting; the total owed stays right and, in the traced paths, it heals at posting. The fix is S-1 on the server (answer `noMatch` and keep the stored match), which needs her words and her deploy** | degrades | **carried: server proposal for her words, deploy-only, not in build 31** |

### 2. Interaction model (G1 to G4)

**Recommended UX decision.** No new screen and no new string. The device mirrors the server's answer for every obligation it sent, through one rule (`ObligationPolicy.applyOther`) narrower than the primary's: a withdrawal only undoes a match made on a pending transfer; a match only settles an open obligation, or moves a pending-held one to a different transaction. A withdrawn obligation reappears on Home as outstanding and gates the next session, exactly as maintenance's withdrawal does today, silently. Rationale: the member is looking at a different obligation; a notice about one they did not touch would need a new string (copy is FINAL) and would point at no control. The Home obligation surface already tells them what is owed.

```mermaid
sequenceDiagram
    autonumber
    actor M as Member
    participant H as Home
    participant S as SettlementService
    participant W as WitnessCheckService
    participant F as witnessCheck (server)
    participant P as Plaid
    Note over S: A is verified on PENDING txn pend-A. B is pending witness.
    P-->>P: bank cancels pend-A (removal queued once)
    M->>H: opens the app (foreground)
    H->>S: runWitnessMaintenance()
    S->>W: check(B, others: [A])  (T2: A now listed)
    W->>F: obligations [B, A]
    F->>P: transactionsSync (drain)
    P-->>F: removed: [pend-A]
    F->>F: A: wasPending, no posted form, pend-A removed, no live row: delete witness doc
    F-->>W: outcome noMatch (B), results {B: noMatch, A: withdrawn}
    W-->>S: decoded incl. results (T1)
    S->>S: applyOtherResults: A held on pending + withdrawn → withdraw(A) (T3, T4)
    S->>S: next loop item A read FRESH: outstanding → no check (T4)
    H->>H: re-resolve from store: A outstanding, gates next session
```

```mermaid
stateDiagram-v2
    state "Device record (A)" as Device {
        [*] --> Outstanding
        Outstanding --> PendingWitness: claim
        PendingWitness --> VerifiedOnPending: match (wasPending true)
        Outstanding --> VerifiedOnPending: match (wasPending true)
        VerifiedOnPending --> VerifiedPosted: updated / match to a new txn (own or OTHER check)
        VerifiedOnPending --> Outstanding: withdrawn (own or OTHER check, C-5)
        PendingWitness --> Lapsed: window closes
        Lapsed --> VerifiedPosted: match
    }
    state "Server witness doc (users/uid/witness/A)" as Server {
        [*] --> NoDoc
        NoDoc --> DocPending: firstMatch on a pending row
        DocPending --> DocPosted: posted form reconciles
        DocPending --> NoDoc: pending removed, no live row (C-2)
        DocPending --> DocPosted: pending removed, unlinked posted row (P1-1)
    }
```

The two lanes agree after every check only when the device applies `results` (T1, T3, T4) for a list that includes the pending-held record (T2). Before C-5, the server lane moves `DocPending → NoDoc` while the device stays `VerifiedOnPending` forever.

### 3. Component and state specification

No new screen or state. The existing Home obligation surface and its states are unchanged (`HomeView.swift:1740-1756`); copy is unchanged. State matrix of what changes on Home after a check whose answer withdraws a different obligation:

| Component | Before the check | After |
|---|---|---|
| Obligation surface on Home | the other obligation absent (settled) | the other obligation present as outstanding, existing tokens and strings |
| Next-session gate | open | engaged (`ObligationPolicy.gatesNextSession`, `ObligationPolicy.swift:91-100`) |
| Notice line | unchanged (only the primary's result sets it) | unchanged |

Interaction rules: no navigation, no animation beyond the existing dissolve on re-resolve. Pictures: none required (no drawn change); the plan says so to her in the delivery.

---

**Goal:** Every witness check carries every obligation the server could still change, and the app applies the server's answer for each of them.

**Architecture:** `WitnessCheckResponse` gains `results` (decoded by reusing the head decoder per entry, so no new unknown arm). `others()` also lists records verified on a pending transfer. A pure `ObligationPolicy.applyOther` decides what an answer may do to a non-primary record. `SettlementService` routes all witness calls through one private seam that applies those answers, and maintenance reads each record fresh.

**Tech Stack:** Swift 5 / SwiftUI, XCTest; no backend change, no deploy.

**Spec:** this plan's Part 0 and Part 1; ENG-3 plan `.planning/plans/2026-10-01-eng3-backend-fixes.md` (R5 / C-5, lines 35, 116); register §T addenda 52 and 59.

## Global Constraints

- Money path is a HARD GATE: build only after "approve the C-5 plan"; land only on "land C-5".
- No backend change. `backend/` untouched; jest stays 173/173.
- Digest pins: any edit to `SettlementService.swift` or `ObligationPolicy.swift` updates `TitheTests/MoneyPathDigestPinTests.swift` in the SAME commit, with a comment naming her words.
- New tests go in existing test files only (`WitnessCheckServiceTests.swift`, `ObligationPolicyTests.swift`, `SettlementWitnessTests.swift`). No project-file edit.
- Copy is FINAL: no new member-facing string.
- `REDESIGN_ENABLED` flag sites in `Tithe/` stay 32.
- Every named mutant is applied, seen to fail, and reverted; record each in the ledger.
- Work in worktree `~/Tithe-staged-c5` on branch `staged/c5` cut from the lane head. Git: no push, reset, stash, clean, rebase, `checkout --`. Commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Subagent briefs: no background pollers or wait loops, no desktop automation, no banned git, never read `.env`.

## Decisions for her (recommended answers are what the tasks build)

- **D1. Apply other obligations' MATCHES too, not only withdrawals.** Recommended: yes. Same server truth; today a sibling's match waits until that obligation's own check replays it (`index.js:427-438`), so the member sees it still owed meanwhile. Alternative: withdrawals only (T3's match arms return nil; the match tests in T3 and T4 drop).
- **D2. Add `WitnessCheckService.swift` to the money-path digest pin.** Recommended: yes; it decodes the value that settles an obligation and is not pinned today. Alternative: leave it unpinned (T1 drops its pin step).

## File structure

| File | Change | Responsibility |
|---|---|---|
| `Tithe/Services/WitnessCheckService.swift` | modify | decode `results`; list pending-held records |
| `Tithe/Services/ObligationPolicy.swift` | modify (gated, pinned) | the pure rule `applyOther` |
| `Tithe/Services/SettlementService.swift` | modify (gated, pinned) | one witness seam that applies others' answers; fresh reads in maintenance |
| `TitheTests/WitnessCheckServiceTests.swift` | modify | T1, T2 pins |
| `TitheTests/ObligationPolicyTests.swift` | modify | T3 table |
| `TitheTests/SettlementWitnessTests.swift` | modify | T4 behaviour + seam scan |
| `TitheTests/MoneyPathDigestPinTests.swift` | modify | new digests (T3, T4; T1 if D2) |
| `scripts/ship-check.sh`, `scripts/ship-check-history.md` | modify | floor, measured (T5) |

---

### Task 0: Worktree

- [ ] **Step 1:** From `~/Tithe-lane` at its head:

```bash
git -C ~/Tithe-lane worktree add ~/Tithe-staged-c5 -b staged/c5
ln -s ~/Tithe-lane/backend/functions/node_modules ~/Tithe-staged-c5/backend/functions/node_modules
```

The symlink is untracked and never committed (the ship check's backend step needs it; exit 127 without it).

- [ ] **Step 2:** On the lane, record her conversion as register §T addendum 60 (her words verbatim, D1 and D2 answers, this branch, S-1 carried) before any code; the code comments below cite it.

- [ ] **Step 3:** Start the ledger at `~/Tithe-staged-c5/.superpowers/sdd/c5/progress.md` with the base commit.

---

### Task 1: Decode `results`

**Files:**
- Modify: `Tithe/Services/WitnessCheckService.swift:16-99`
- Test: `TitheTests/WitnessCheckServiceTests.swift` (after `testWithdrawnAndUpdatedDecode`, line 79)
- Modify (D2 only): `TitheTests/MoneyPathDigestPinTests.swift`

**Interfaces:**
- Produces: `WitnessCheckResponse.results: [String: WitnessCheckResponse.Outcome]` (obligation id string → outcome; `[:]` when absent). The memberwise init gains `results:` with default `[:]`, so every existing `WitnessCheckResponse(outcome:refreshUnsupported:capability:)` still compiles.

- [ ] **Step 1: Write the failing tests**

```swift
    // MARK: - C-5: the answer for every obligation the check carried

    func testC5_resultsDecodeOnePerObligation() {
        let response = decode([
            "outcome": "noMatch",
            "results": [
                "ob-B": ["outcome": "noMatch"],
                "ob-A": ["outcome": "withdrawn"],
                "ob-C": ["outcome": "match",
                         "match": ["obligationID": "ob-C", "transactionID": "txn-C",
                                   "amount": 25.0, "wasPending": false]],
            ],
        ])
        XCTAssertEqual(response.outcome, .noMatch, "the head is still the primary's answer")
        XCTAssertEqual(response.results["ob-B"], .noMatch)
        XCTAssertEqual(response.results["ob-A"], .withdrawn)
        XCTAssertEqual(response.results["ob-C"],
                       .match(WitnessMatch(obligationID: "ob-C", transactionID: "txn-C",
                                           amount: 25.0, wasPending: false)))
    }

    /// *** NAMED MUTANT (c5-results-trusting) — decode an entry's "match" without the head
    ///     decoder's payload check: the malformed entry becomes a match. Dies here. ***
    func testC5_aMalformedEntryIsUnknownNeverAMatch() {
        let response = decode([
            "outcome": "noMatch",
            "results": [
                "ob-A": ["outcome": "match"],      // no payload
                "ob-B": "garbage",
                "ob-C": ["outcome": "settled-by-magic"],
                "ob-D": ["outcome": "match", "match": ["transactionID": "t"]],   // partial payload
            ],
        ])
        XCTAssertEqual(response.results["ob-A"], .unknown("match"))
        XCTAssertEqual(response.results["ob-D"], .unknown("match"))
        XCTAssertEqual(response.results["ob-B"], .unknown(""))
        XCTAssertEqual(response.results["ob-C"], .unknown("settled-by-magic"))
    }

    /// *** NAMED MUTANT (c5-results-dropped) — `decode` returns the head without `results`:
    ///     dies on the first test above; this one pins the absent case. ***
    func testC5_noResultsKeyMeansNoOtherAnswers() {
        XCTAssertEqual(decode(["outcome": "noMatch"]).results, [:])
        XCTAssertEqual(decode(["outcome": "noMatch", "results": "nope"]).results, [:])
    }
```

- [ ] **Step 2: Run to see them fail**

Run (lane-private DerivedData, absolute path):
```bash
cd ~/Tithe-staged-c5 && DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination 'id=3B1D3859-0777-4F3F-AFF6-BEE14DA67F54' -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-c5" -only-testing:TitheTests/WitnessCheckServiceTests 2>&1 | tail -20
```
Expected: compile error, `value of type 'WitnessCheckResponse' has no member 'results'`.

- [ ] **Step 3: Implement.** In `WitnessCheckResponse`, after `let capability: WitnessCapability` (line 46), add:

```swift
    /// C-5 (ENG-3 C-2's client half, register §T addendum 60). The server's answer for EVERY
    /// obligation the call carried, keyed by obligation id (`index.js` `results`). Plaid reports
    /// a bank change once, so the answer for an obligation this check was not about is the only
    /// time the app hears it. Each entry is decoded by the same head decoder, so the safety floor
    /// above holds per entry: anything unreadable is `.unknown`, never a match. `[:]` when absent.
    var results: [String: Outcome] = [:]
```

Rename the existing `static func decode(_ raw: Any?) -> WitnessCheckResponse {` (line 59) to `private static func decodeHead(_ raw: Any?) -> WitnessCheckResponse {`, body unchanged, and add above it:

```swift
    /// Decode the callable's raw result (`HTTPSCallableResult.data`).
    static func decode(_ raw: Any?) -> WitnessCheckResponse {
        var response = decodeHead(raw)
        response.results = decodeResults((raw as? [String: Any])?["results"])
        return response
    }

    /// C-5. One head decode per entry: an entry is `{outcome, match?}`, the head's own shape.
    private static func decodeResults(_ raw: Any?) -> [String: Outcome] {
        guard let entries = raw as? [String: Any] else { return [:] }
        var results: [String: Outcome] = [:]
        for (obligationID, entry) in entries {
            results[obligationID] = decodeHead(entry).outcome
        }
        return results
    }
```

Move the existing doc line "/// Decode the callable's raw result (`HTTPSCallableResult.data`)." off `decodeHead` (it now belongs to `decode`); give `decodeHead` the line "/// The head: the PRIMARY obligation's answer, and the shape of every `results` entry.". `test_everyUnknownDecodeArmLeavesATrace` still finds exactly four `outcome: .unknown(` arms, each with its own `logUnknown(`.

- [ ] **Step 4: Run the class.** Same command. Expected: all `WitnessCheckServiceTests` pass, including the four-arm scan.

- [ ] **Step 5: Mutants.** (a) `c5-results-dropped`: in `decode`, delete the `response.results = ...` line → `testC5_resultsDecodeOnePerObligation` fails. Revert. (b) `c5-results-trusting`: in `decodeResults`, replace the loop body with

```swift
            if let e = entry as? [String: Any], let m = e["match"] as? [String: Any],
               let t = m["transactionID"] as? String {
                results[obligationID] = .match(WitnessMatch(obligationID: obligationID, transactionID: t,
                                                            amount: 0, wasPending: false))
            } else {
                results[obligationID] = decodeHead(entry).outcome
            }
```

→ `testC5_aMalformedEntryIsUnknownNeverAMatch` fails on `ob-D`. Revert. Record both in the ledger.

- [ ] **Step 6 (D2 only): Pin.** Compute the digest and add to `MoneyPathDigestPinTests.pinned`:

```bash
shasum -a 256 ~/Tithe-staged-c5/Tithe/Services/WitnessCheckService.swift
```

```swift
        // Added 2026-10-03 on the founder's word ("approve the C-5 plan", D2): the decoder that
        // turns the server's answer into the value that settles an obligation had no tripwire.
        "Tithe/Services/WitnessCheckService.swift": "<the digest printed above>",
```

(The value is the 64-hex output of the command at this commit; the comment sentence in the header "eleven" becomes "twelve (eleven until 2026-10-03)".) Re-run `MoneyPathDigestPinTests`; expected PASS.

- [ ] **Step 7: Commit**

```bash
git -C ~/Tithe-staged-c5 add Tithe/Services/WitnessCheckService.swift TitheTests/WitnessCheckServiceTests.swift TitheTests/MoneyPathDigestPinTests.swift
git -C ~/Tithe-staged-c5 commit -m "feat(witness): decode the answer for every obligation a check carried (C-5 T1, addendum 60)

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 2: List the records held on a pending transfer

**Files:**
- Modify: `Tithe/Services/WitnessCheckService.swift:147-161` (`others`), and its doc comment at `:134-146`
- Test: `TitheTests/WitnessCheckServiceTests.swift` (after `testOthersSelectsOnlyTheMemberOwnUnsettledMoneyObligationsOldestFirst`, line 168)
- Modify (D2 only): `TitheTests/MoneyPathDigestPinTests.swift`

**Interfaces:**
- Produces: `others(besides:in:now:)` unchanged in signature; it now also returns `.verified` records with `witnessWasPending == true`, AFTER every live one (live oldest first, then pending-held oldest first), so the client's 25-entry cap never drops a live obligation for a pending-held one. The server re-sorts by `incurredAt` (`index.js:260-261`), so this order affects only the cap.

- [ ] **Step 1: Write the failing tests**

```swift
    private func heldOnPending(at seconds: TimeInterval, txn: String = "pend-1") -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: Date(timeIntervalSince1970: seconds),
                          method: .future, amountOrGoal: 25, goalType: nil, outcome: .completed,
                          settledAt: Date(timeIntervalSince1970: seconds + 600),
                          claimedAt: Date(timeIntervalSince1970: seconds + 300),
                          witnessedTransactionID: txn, witnessWasPending: true)
    }

    /// *** NAMED MUTANT (c5-list-omits-pending-held) — restore `.verified` to the excluded
    ///     arm: the pending-held record is missing. Dies on the ids. ***
    func testC5_aRecordHeldOnAPendingTransferRidesEveryCheckAfterTheLiveOnes() {
        let now = Date(timeIntervalSince1970: base + 10 * 86_400)
        let primary = record(at: base + 5 * 86_400)
        let live = record(at: base + 3 * 86_400)
        let heldOld = heldOnPending(at: base + 86_400)
        let posted = ConsequenceRecord(id: UUID(), triggeredAt: Date(timeIntervalSince1970: base + 2 * 86_400),
                                       method: .future, amountOrGoal: 25, goalType: nil, outcome: .completed,
                                       settledAt: Date(timeIntervalSince1970: base + 2 * 86_400 + 600),
                                       witnessedTransactionID: "txn-posted", witnessWasPending: false)
        let attested = ConsequenceRecord(id: UUID(), triggeredAt: Date(timeIntervalSince1970: base + 2 * 86_400),
                                         method: .future, amountOrGoal: 25, goalType: nil, outcome: .completed,
                                         settledAt: Date(timeIntervalSince1970: base + 9 * 86_400),
                                         attestedAt: Date(timeIntervalSince1970: base + 9 * 86_400))

        let others = WitnessCheckService.others(besides: primary,
                                                in: [primary, heldOld, posted, attested, live],
                                                now: now)

        XCTAssertEqual(others.map(\.id), [live.id, heldOld.id],
                       "live first; then the record the server can still take back; never a posted or attested one")
    }

    func testC5_theCapKeepsLiveObligationsBeforePendingHeldOnes() {
        let now = Date(timeIntervalSince1970: base + 10 * 86_400)
        let primary = record(at: base + 5 * 86_400)
        let held = (0..<30).map { heldOnPending(at: base + Double($0) * 60, txn: "pend-\($0)") }
        let live = record(at: base + 4 * 86_400)
        let others = WitnessCheckService.others(besides: primary, in: [primary] + held + [live], now: now)
        let sent = WitnessCheckService.payload(for: primary, refresh: false, others: others)["obligations"] as? [[String: Any]]
        XCTAssertEqual(sent?.count, WitnessCheckService.maxObligationsPerCall)
        XCTAssertTrue(sent?.contains { ($0["obligationID"] as? String) == live.id.uuidString } ?? false,
                      "a live obligation is never cut for a pending-held one")
    }
```

- [ ] **Step 2: Run to see them fail.** Same command as Task 1 Step 2. Expected: the first test fails with `[live] != [live, heldOld]`; the second fails only if ordering is wrong (it passes today because pending-held are excluded entirely; that is fine, it is the cap's guard after Step 3).

- [ ] **Step 3: Implement.** Replace the body of `others` (lines 150-161) with:

```swift
        let eligible = records.filter { other in
            guard other.id != record.id,
                  other.method == .future,
                  other.triggeredAt >= ObligationPolicy.witnessLaunchDate else { return false }
            switch ObligationPolicy.state(of: other, now: now) {
            case .outstanding, .pendingWitness, .lapsed: return true
            // C-5 (register §T addendum 60): settled on a PENDING sighting, so the server can
            // still take it back (ENG-3 C-2), and Plaid reports that removal once, to whichever
            // check drains it. Never a posted or attested settlement.
            case .verified: return other.witnessWasPending == true
            case .notAnObligation, .attested: return false
            }
        }
        // Live first, then pending-held, each oldest first: the cap (`payload`) cuts from the end,
        // so it never drops a live obligation for one already settled. The server re-sorts.
        let isHeld = { (r: ConsequenceRecord) in r.settledAt != nil }
        return eligible.filter { !isHeld($0) }.sorted { $0.triggeredAt < $1.triggeredAt }
             + eligible.filter(isHeld).sorted { $0.triggeredAt < $1.triggeredAt }
```

and add to the doc comment above it (after "worth a server loop either."):

```swift
    ///
    /// C-5: also a record verified on a pending transfer (`witnessWasPending`), after every live
    /// one, because the server can still withdraw it and the app hears that only in `results`.
```

- [ ] **Step 4: Run the class.** Expected PASS, including the unchanged `testOthersSelectsOnlyTheMemberOwnUnsettledMoneyObligationsOldestFirst` (its settled record has `witnessWasPending == nil`).

- [ ] **Step 5: Mutant `c5-list-omits-pending-held`:** change `case .verified: return other.witnessWasPending == true` to `case .verified: return false` → the first new test fails. Revert. Mutant `c5-cap-order`: replace the two-part return with `eligible.sorted { $0.triggeredAt < $1.triggeredAt }` → the cap test fails (30 older pending-held fill the 24 slots). Revert. Ledger.

- [ ] **Step 6 (D2 only):** Recompute the `WitnessCheckService.swift` digest and update its pin line in the same commit.

- [ ] **Step 7: Commit** (`feat(witness): every check carries the obligations held on a pending transfer (C-5 T2, addendum 60)`), files as Task 1.

---

### Task 3: The rule for an answer about another obligation

**Files:**
- Modify: `Tithe/Services/ObligationPolicy.swift` (append after `withdraw`, line 186)
- Test: `TitheTests/ObligationPolicyTests.swift` (new class at the end of the file)
- Modify: `TitheTests/MoneyPathDigestPinTests.swift` (`ObligationPolicy.swift` digest)

**Interfaces:**
- Consumes: `WitnessCheckResponse.Outcome` (Task 1), `ObligationPolicy.state/apply/withdraw`.
- Produces: `static func applyOther(_ outcome: WitnessCheckResponse.Outcome, to record: ConsequenceRecord, now: Date) -> ConsequenceRecord?` — nil means leave the record alone.

- [ ] **Step 1: Write the failing tests** (append to `ObligationPolicyTests.swift`):

```swift
// MARK: - C-5: an answer about an obligation the check was NOT about (register §T addendum 60)

final class ObligationPolicyApplyOtherTests: XCTestCase {

    static let t0 = Date(timeIntervalSince1970: 1_800_000_000)
    private var now: Date { Self.t0.addingTimeInterval(3_600) }

    private func record(settledAt: Date? = nil, claimedAt: Date? = nil, txn: String? = nil,
                        wasPending: Bool? = nil, attestedAt: Date? = nil,
                        method: TitheMethod = .future) -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: Self.t0, method: method, amountOrGoal: 25, goalType: nil,
                          outcome: settledAt == nil ? .owed : .completed,
                          settledAt: settledAt, claimedAt: claimedAt,
                          witnessedTransactionID: txn, witnessWasPending: wasPending, attestedAt: attestedAt)
    }
    private func heldOnPending() -> ConsequenceRecord {
        record(settledAt: Self.t0.addingTimeInterval(600), claimedAt: Self.t0.addingTimeInterval(300),
               txn: "pend-A", wasPending: true)
    }
    private func match(_ r: ConsequenceRecord, _ txn: String, pending: Bool = false) -> WitnessMatch {
        WitnessMatch(obligationID: r.id.uuidString, transactionID: txn, amount: 25, wasPending: pending)
    }

    func testAWithdrawalRevertsARecordHeldOnAPendingTransfer() {
        let next = ObligationPolicy.applyOther(.withdrawn, to: heldOnPending(), now: now)
        XCTAssertNotNil(next)
        XCTAssertEqual(next.map { ObligationPolicy.state(of: $0, now: now) }, .outstanding)
        XCTAssertNil(next?.witnessedTransactionID)
    }

    /// *** NAMED MUTANT (c5-withdraw-any) — return `withdraw(record)` for every `.withdrawn`:
    ///     the posted, attested and open records are reverted. Dies on the first nil. ***
    func testAWithdrawalTouchesNothingElse() {
        let posted = record(settledAt: Self.t0.addingTimeInterval(600), txn: "txn-1", wasPending: false)
        let attested = record(settledAt: Self.t0.addingTimeInterval(600), attestedAt: Self.t0.addingTimeInterval(600))
        let pendingWitness = record(claimedAt: Self.t0.addingTimeInterval(60))
        let outstanding = record()
        for r in [posted, attested, pendingWitness, outstanding] {
            XCTAssertNil(ObligationPolicy.applyOther(.withdrawn, to: r, now: now),
                         "\(ObligationPolicy.state(of: r, now: now)) is never reverted by another check")
        }
    }

    func testAMatchSettlesAnOpenRecord() {
        let lapsedNow = Self.t0.addingTimeInterval(Double(WitnessRule.windowDays + 1) * 86_400)
        let cases: [(ConsequenceRecord, Date)] = [
            (record(), now),                                                // outstanding
            (record(claimedAt: Self.t0.addingTimeInterval(60)), now),       // pending witness
            (record(claimedAt: Self.t0.addingTimeInterval(60)), lapsedNow), // lapsed
        ]
        for (r, at) in cases {
            let next = ObligationPolicy.applyOther(.match(match(r, "txn-C")), to: r, now: at)
            XCTAssertEqual(next?.witnessedTransactionID, "txn-C")
            XCTAssertEqual(next.map { ObligationPolicy.state(of: $0, now: at) }, .verified)
        }
    }

    /// *** NAMED MUTANT (c5-id-unchecked) — drop the obligationID guard: another obligation's
    ///     match settles this one. Dies here. ***
    func testAMatchNamingADifferentObligationIsIgnored() {
        let r = record()
        let other = WitnessMatch(obligationID: UUID().uuidString, transactionID: "txn-C", amount: 25, wasPending: false)
        XCTAssertNil(ObligationPolicy.applyOther(.match(other), to: r, now: now))
        XCTAssertNil(ObligationPolicy.applyOther(.updated(other), to: r, now: now))
    }

    /// *** NAMED MUTANT (c5-rematch-same) — drop the `!= witnessedTransactionID` guard: the
    ///     same transaction rewrites `settledAt`. Dies on the first nil. ***
    func testAHeldOnPendingRecordMovesOnlyToADifferentTransaction() {
        let held = heldOnPending()
        XCTAssertNil(ObligationPolicy.applyOther(.match(match(held, "pend-A", pending: true)), to: held, now: now))
        let moved = ObligationPolicy.applyOther(.updated(match(held, "txn-posted")), to: held, now: now)
        XCTAssertEqual(moved?.witnessedTransactionID, "txn-posted")
        XCTAssertEqual(moved?.witnessWasPending, false)
        let posted = record(settledAt: Self.t0.addingTimeInterval(600), txn: "txn-1", wasPending: false)
        XCTAssertNil(ObligationPolicy.applyOther(.match(match(posted, "txn-2")), to: posted, now: now),
                     "a posted settlement is never moved by another check")
    }

    func testOtherOutcomesAndNonSavingsRecordsChangeNothing() {
        for outcome: WitnessCheckResponse.Outcome in [.noMatch, .notConsented, .unknown("x")] {
            XCTAssertNil(ObligationPolicy.applyOther(outcome, to: heldOnPending(), now: now))
            XCTAssertNil(ObligationPolicy.applyOther(outcome, to: record(), now: now))
        }
        let cause = record(method: .cause)
        XCTAssertNil(ObligationPolicy.applyOther(.match(match(cause, "txn-C")), to: cause, now: now))
    }
}
```

- [ ] **Step 2: Run to see them fail.** `-only-testing:TitheTests/ObligationPolicyApplyOtherTests`. Expected: compile error, `type 'ObligationPolicy' has no member 'applyOther'`.

- [ ] **Step 3: Implement.** In `ObligationPolicy.swift`, after `withdraw` (line 186), add:

```swift
    /// C-5 (ENG-3 C-2's client half; founder conversion, register §T addendum 60). What the
    /// witness's answer for an obligation the check was NOT about does to that obligation.
    /// nil leaves the record alone.
    ///
    /// Narrower than the primary's handling on purpose. A withdrawal reverts only a record
    /// settled on a PENDING sighting: the only kind the server can take back. A match settles
    /// only an open record, or moves a pending-held one to a DIFFERENT transaction (its posted
    /// form, `index.js` P1-1). A posted or attested settlement is never touched.
    static func applyOther(_ outcome: WitnessCheckResponse.Outcome,
                           to record: ConsequenceRecord, now: Date) -> ConsequenceRecord? {
        guard record.method == .future else { return nil }
        let current = state(of: record, now: now)
        let heldOnPending = current == .verified && record.witnessWasPending == true
        switch outcome {
        case .withdrawn:
            return heldOnPending ? withdraw(record) : nil
        case .match(let match), .updated(let match):
            guard match.obligationID == record.id.uuidString else { return nil }
            switch current {
            case .outstanding, .pendingWitness, .lapsed:
                return apply(match, to: record, now: now)
            case .verified:
                guard heldOnPending, match.transactionID != record.witnessedTransactionID else { return nil }
                return apply(match, to: record, now: now)
            case .notAnObligation, .attested:
                return nil
            }
        case .noMatch, .notConsented, .unknown:
            return nil
        }
    }
```

- [ ] **Step 4: Run.** Expected: `ObligationPolicyApplyOtherTests` PASS; `MoneyPathDigestPinTests` FAILS on `ObligationPolicy.swift` (expected: the tripwire).

- [ ] **Step 5: Update the pin.** `shasum -a 256 ~/Tithe-staged-c5/Tithe/Services/ObligationPolicy.swift`; replace the `ObligationPolicy.swift` value and add above it:

```swift
        // Moved 2026-10-03 on the founder's word ("approve the C-5 plan", register section T
        // addendum 60): `applyOther`, the rule for a witness answer about an obligation the check
        // was not about. Nothing else changed.
```

Re-run both classes: PASS.

- [ ] **Step 6: Mutants** `c5-withdraw-any` (`case .withdrawn: return withdraw(record)`), `c5-id-unchecked` (delete the `guard match.obligationID ...` line), `c5-rematch-same` (delete `, match.transactionID != record.witnessedTransactionID`). Each dies on its named test; revert each; the digest returns to the pinned value. Ledger.

- [ ] **Step 7: Commit** (`feat(obligation): the rule for an answer about another obligation (C-5 T3, addendum 60)`), with `ObligationPolicy.swift`, `ObligationPolicyTests.swift`, `MoneyPathDigestPinTests.swift`.

---

### Task 4: One witness seam that applies the others' answers; maintenance reads fresh

**Files:**
- Modify: `Tithe/Services/SettlementService.swift:207`, `:275`, `:309-326`; add the seam after `apply` (line 243)
- Test: `TitheTests/SettlementWitnessTests.swift` (before the final `}`)
- Modify: `TitheTests/MoneyPathDigestPinTests.swift` (`SettlementService.swift` digest)

**Interfaces:**
- Consumes: `WitnessCheckResponse.results` (T1), `ObligationPolicy.applyOther` (T3).
- Produces: private `checkWitness(_:refresh:)`; no public API change. `SettleResult` unchanged.

- [ ] **Step 1: Write the failing tests**

```swift
    // MARK: - C-5: the answers for the obligations a check was not about (register §T addendum 60)

    private func stored(_ id: UUID) -> ConsequenceRecord { store.loadAll().first { $0.id == id }! }

    private func heldOnPending(at offset: TimeInterval = 0) -> ConsequenceRecord {
        let r = ConsequenceRecord(id: UUID(), triggeredAt: t0.addingTimeInterval(offset), method: .future,
                                  amountOrGoal: 20, goalType: nil, outcome: .completed,
                                  settledAt: t0.addingTimeInterval(offset + 600),
                                  claimedAt: t0.addingTimeInterval(offset + 300),
                                  witnessedTransactionID: "pend-A", witnessWasPending: true)
        store.append(r)
        return r
    }

    /// The C-5 case itself: B's check drained the removal of A's pending transfer.
    /// *** NAMED MUTANT (c5-seam-skips-others) — `checkWitness` returns without
    ///     `applyOtherResults`: A stays settled. Dies here. ***
    func testC5_aWithdrawalReportedForAnotherObligationRevertsIt() async {
        let a = heldOnPending()
        let b = owed()
        let s = service { record, _ in
            XCTAssertEqual(record.id, b.id)
            return WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available,
                                        results: [b.id.uuidString: .noMatch, a.id.uuidString: .withdrawn])
        }
        let result = await s.settle(record: b, userId: "u1")
        XCTAssertEqual(result, .pendingWitness, "the primary's own answer is unchanged")
        let at = t0.addingTimeInterval(3_600)
        XCTAssertEqual(ObligationPolicy.state(of: stored(a.id), now: at), .outstanding)
        XCTAssertNil(stored(a.id).witnessedTransactionID)
        XCTAssertTrue(ObligationPolicy.gatesNextSession(records: store.loadAll(), now: at),
                      "the re-surfaced obligation gates the next session, as a maintenance withdrawal does")
    }

    func testC5_aMatchReportedForAnotherObligationSettlesIt() async {
        let b = owed()
        let c = owed()
        let m = WitnessMatch(obligationID: c.id.uuidString, transactionID: "txn-C", amount: 25, wasPending: false)
        let s = service { _, _ in
            WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available,
                                 results: [c.id.uuidString: .match(m)])
        }
        _ = await s.settle(record: b, userId: "u1")
        XCTAssertEqual(stored(c.id).witnessedTransactionID, "txn-C")
        XCTAssertEqual(ObligationPolicy.state(of: stored(c.id), now: t0.addingTimeInterval(3_600)), .verified)
    }

    /// *** NAMED MUTANT (c5-primary-twice) — drop `id != primaryID`: the primary's `results`
    ///     entry overrides its own head answer. Dies here. ***
    func testC5_thePrimarysOwnEntryInResultsIsNeverApplied() async {
        let b = owed()
        let m = WitnessMatch(obligationID: b.id.uuidString, transactionID: "txn-X", amount: 25, wasPending: false)
        let s = service { _, _ in
            WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available,
                                 results: [b.id.uuidString: .match(m)])
        }
        let result = await s.settle(record: b, userId: "u1")
        XCTAssertEqual(result, .pendingWitness)
        XCTAssertNil(stored(b.id).settledAt, "the head is the primary's answer; results never overrides it")
    }

    func testC5_theAttestPreCheckAppliesTheOthersToo() async {
        let a = heldOnPending()
        let b = owed()
        let s = service { _, _ in
            WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .notConsented,
                                 results: [a.id.uuidString: .withdrawn])
        }
        _ = await s.attestWithLiveCapability(record: b, userId: "u1")
        XCTAssertNil(stored(a.id).settledAt)
    }

    /// *** NAMED MUTANT (c5-maintenance-snapshot) — iterate the snapshot without the fresh read:
    ///     A, already reverted by B's check, is checked again. Dies on the call list. ***
    func testC5_maintenanceDecidesEachRecordFromTheStoreAsItIsNow() async {
        let b = ConsequenceRecord(id: UUID(), triggeredAt: t0, method: .future, amountOrGoal: 25,
                                  goalType: nil, outcome: .owed, claimedAt: t0.addingTimeInterval(60))
        store.append(b)                                   // pending witness, first in the store
        let a = heldOnPending(at: 120)                    // held on pending, second
        var calls: [UUID] = []
        let s = service { record, _ in
            calls.append(record.id)
            return WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available,
                                        results: record.id == b.id ? [a.id.uuidString: .withdrawn] : [:])
        }
        await s.runWitnessMaintenance()
        XCTAssertEqual(calls, [b.id], "A was reverted by B's check; it is not re-checked as held on pending")
        XCTAssertNil(stored(a.id).settledAt)
    }

    /// *** NAMED MUTANT (c5-bypass) — call `onWitnessCheck(` directly at any site: count 2. ***
    func testC5_everyWitnessCallGoesThroughTheOneSeam() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/SettlementService.swift"))
        XCTAssertEqual(code.components(separatedBy: "await onWitnessCheck(").count - 1, 1,
                       "one call to the witness, inside checkWitness, so no check can skip the others' answers")
    }
```

- [ ] **Step 2: Run to see them fail.** `-only-testing:TitheTests/SettlementWitnessTests`. Expected: the first, second, fourth and fifth fail on the store assertions; the seam scan fails (count 4).

- [ ] **Step 3: Implement.** After `apply(_:to:now:)` (ends line 243) add:

```swift
    // MARK: - C-5: one witness seam (ENG-3 C-2's client half, register §T addendum 60)

    /// The ONE way this service calls the witness. A check drains the bank's changes once for
    /// EVERY obligation it carries, and Plaid reports each change once, so the answer for an
    /// obligation this check was not about is the only time the app hears it. Applied here,
    /// before the caller handles the primary's own answer.
    private func checkWitness(_ record: ConsequenceRecord, refresh: Bool) async throws -> WitnessCheckResponse {
        let response = try await onWitnessCheck(record, refresh)
        applyOtherResults(response, besides: record.id)
        return response
    }

    /// Fresh-transform per record, through `ObligationPolicy.applyOther`; the primary's own
    /// entry is skipped (its head answer is the caller's to apply).
    private func applyOtherResults(_ response: WitnessCheckResponse, besides primaryID: UUID) {
        let stamp = now()
        for (key, outcome) in response.results {
            guard let id = UUID(uuidString: key), id != primaryID,
                  let current = consequenceStore.loadAll().first(where: { $0.id == id }),
                  ObligationPolicy.applyOther(outcome, to: current, now: stamp) != nil else { continue }
            consequenceStore.update(id: id) { fresh in
                ObligationPolicy.applyOther(outcome, to: fresh, now: stamp) ?? fresh
            }
        }
    }
```

Replace the four call sites:
- `:207` `response = try await onWitnessCheck(claimed, !alreadyPending)` → `response = try await checkWitness(claimed, refresh: !alreadyPending)`
- `:275` `let response = try await onWitnessCheck(record, false)` → `let response = try await checkWitness(record, refresh: false)`
- `:317` and `:321` `if let response = try? await onWitnessCheck(record, false) {` → `if let response = try? await checkWitness(record, refresh: false) {`

Replace the maintenance loop head (`:313`) `for record in consequenceStore.loadAll() where record.method == .future {` with:

```swift
        for snapshot in consequenceStore.loadAll() where snapshot.method == .future {
            // C-5: an earlier check in this loop may have changed this record through its
            // answers for the others, so decide from the store as it is now.
            guard let record = consequenceStore.loadAll().first(where: { $0.id == snapshot.id }) else { continue }
```

- [ ] **Step 4: Run.** Expected: `SettlementWitnessTests` all PASS (the 19 existing included); `MoneyPathDigestPinTests` FAILS on `SettlementService.swift` (the tripwire).

- [ ] **Step 5: Update the pin.** `shasum -a 256 ~/Tithe-staged-c5/Tithe/Services/SettlementService.swift`; replace its value and the comment above it with:

```swift
        // Moved 2026-10-03 on the founder's word ("approve the C-5 plan", register section T
        // addendum 60): every witness call goes through `checkWitness`, which applies the server's
        // answers for the other obligations the check carried; maintenance decides each record
        // from the store as it is now. Nothing else changed.
```

- [ ] **Step 6: Mutants** `c5-seam-skips-others`, `c5-primary-twice`, `c5-maintenance-snapshot` (replace the `guard let record = ...` line with `let record = snapshot`), `c5-bypass` (change `:275` back to `onWitnessCheck(record, false)`). Each dies on its named test; revert; ledger.

- [ ] **Step 7: Commit** (`fix(settlement): apply the witness's answer for every obligation a check carried; maintenance reads fresh (C-5 T4, addendum 60)`), with `SettlementService.swift`, `SettlementWitnessTests.swift`, `MoneyPathDigestPinTests.swift`.

- [ ] **Step 8: Reviews (read-only agents, in parallel):** `tithe-payments-eng` on the whole branch diff against Part 0 and S-1 (does any path settle, revert or move a record the server did not answer for; can a stale `results` revert a record settled after the request left); `swift-reviewer` on the diff. Briefs carry the standing subagent rules. Fix rounds follow the same mutant discipline. Their findings are asserted-by-others until checked in code.

---

### Task 5: Gate, floor, records

- [ ] **Step 1: Ship check** under the gate lock:

```bash
mkdir ~/.tithe-gate.lock && cd ~/Tithe-staged-c5 && TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-c5" DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer scripts/ship-check.sh; rmdir ~/.tithe-gate.lock
```

Expected: iOS `Executed N tests, with 4 tests skipped and 0 failures` where N = 3046 + the tests added (17 as written: T1 3, T2 2, T3 6, T4 6; under D1's alternative the match tests go and N is lower); backend `Tests: 173 passed, 173 total`; Release build; flag sites 32.

- [ ] **Step 2: Floor.** Set `MIN_IOS_TESTS` in `scripts/ship-check.sh:84` to the MEASURED N; append to `scripts/ship-check-history.md`:

```markdown
## 2026-10-03 — floor 3046 → N (C-5: the app hears the witness's answer for every obligation a check carried; register T addendum 60)

| Contributor | Branch | Δ | Tests |
|---|---|---|---|
| C-5 T1 to T4 on `staged/c5` | `<head>` | +(N − 3046) | WitnessCheckServiceTests, ObligationPolicyApplyOtherTests, SettlementWitnessTests |

3046 + (N − 3046) = **N**, the count the suite executed. Ship check PASS at `<head>`: backend 173/173, Release build. Flag sites 32; gated files changed on her word: ObligationPolicy, SettlementService (digests moved in the same commits).
```

(`N` and `<head>` are the measured count and commit; written after the run, never before.)

- [ ] **Step 3: Records.** Register §T addendum 60 gains the result (head, PASS numbers, reviews). STATUS.md and `.continue-here.md` dated entries. Launch board row `c5`. No pictures: no drawn change (Part 1 §3); say so in the delivery.

- [ ] **Step 4: Hand over.** Branch `staged/c5` at its head, PASS numbers, reviews' verdicts. Lands only on "land C-5", by merge onto the lane, then a lane ship check; the floor then merges with the revocation branch's +27 by measurement.

---

## Carried, not settled

- **S-1 (server, money path, deploy):** a pending-held match with no posted form and no removal falls through to `firstMatch` and can take a newer obligation's same-amount credit (`index.js:426-431`). Pre-existing (maintenance, every foreground). Proposal: answer `unchanged` (keep the stored match, report `match` with the stored row) in that branch. Needs her words, a backend plan, and her deploy; independent of build 31.
- **G7:** Ledger shows the other obligation's old state until it reappears. Pre-existing.
- ENG-3's other carried items are unchanged: the Remove dialog copy hold; the hardware walk.

## Self-review

- Part 0 gaps 1 and 2 → T2 and T1; G3 → T3, T4; G4 → T4 (fresh read, its own mutant); G5 → T4 seam scan; G6 by design, no task; G7, S-1 carried.
- No placeholders except the measured `N`, `<head>` and digests, each produced by a named command in its step.
- Names: `results`, `decodeHead`, `decodeResults` (T1); `others` (T2); `applyOther` (T3, consumed in T4); `checkWitness`, `applyOtherResults` (T4). Consistent across tasks.
