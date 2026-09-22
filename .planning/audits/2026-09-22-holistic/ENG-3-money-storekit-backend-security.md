# ENG-3: Money, StoreKit, Backend, Security (Reviews 8, 9, 10, 11, 19 + UX/Eng consistency for obligation, witness, donation, subscription)

> **Controller's check, 2026-09-22.** Report by the payments reviewer (read-only, no edit tools), saved unchanged. The four P1s re-opened in code by the controller and CONFIRMED: C-1 `newestPlaidItem` (`index.js:75-82`) picks by `createdAt` only and `witnessCheck` calls it on the whole `plaidItems` collection (`:255-257`); the client default `hasLinkedAccount: { LinkedAccountStore().load() != nil }` reads the SOURCE slot (`SettlementService.swift:104`). C-2 `removedIds` is built (`transactionsSync.js:80,103-104,112`) and no line in `index.js` reads it. C-3 `revokeBankAuthorization` (`index.js:1240-1281`) contains no `itemRemove` and no `plaidItems` access. C-4 the deletion list (`index.js:1324-1328`) has nine names and `witness` is not one; `witnessCheck` writes `users/{uid}/witness` (`:332`). Everything else in the file is *asserted-by-others*. **Every fix here is a proposal: all four P1s are in gated files and need the founder's words, then a backend deploy she runs.**


Reviewed read-only at `/Users/irelandmcgill/Tithe-lane`, branch `redesign-2026-09`, HEAD `3eb8323e`. Nothing built, run, deployed or called. `.env` not opened. Every file:line below is from this tree. Claims are tagged **verified-in-code** unless marked *inferred* or listed under Needs Verification. Every fix on a money-path file is a proposal for the founder to convert; none is applied.

Production posture assumed per `backend/functions/DEPLOYED.md:168-188`: functions at `0ae5263d` with `PLAID_ENV=production`, rules at `36b36642`, `config/launch.savingsEnabled = true`. The backend source in this tree is unchanged since `0aa9ed0`, so what I read is what runs.

---

## A. Executive Engineering Assessment

1. **The rail is honest about what it is.** No function in `backend/functions/index.js` initiates, holds, or instructs money movement (verified by reading every export; the last Dwolla callables were deleted 2026-08-06 per `DEPLOYED.md:59-69`). The witness (`witnessCheck`, `index.js:224-440`) reads credits on one Plaid account and writes one small doc per match. Auth is enforced on all 13 callables from `request.auth.uid`; the Plaid access token never leaves Firestore (`firestore.rules:114-116` denies all client access); the Plaid webhook verifies ES256 JWS over the raw body and fails closed (`index.js:1731-1777`). FD-127's "verified fine" list still holds.

2. **The witness can watch the wrong account, silently (P1).** `witnessCheck` picks `newestPlaidItem` (`index.js:255-257`, `:75-82`) with no regard for the `purpose` stored on the item (`index.js:492-494`). Two live paths make the newest item the *checking* account: the redesign link flow's "I'll do this later" after linking only checking (`RedesignLinkFlowModel.swift:142-145`), and Settings' "Change" on the checking row (`SettingsView.swift:693-698`, `:841-844`). The client's own "is a destination linked" check reads the *source* Keychain slot (`SettlementService.swift:104`, `LinkedAccountStore.swift:80`), so the fulfil screen says Tithe is watching when it is watching the account the money leaves.

3. **A pending credit that is later removed never un-settles the obligation (P1).** `transactionsSync.js:103-105` collects `removedIds`; `index.js:326-327` discards them. Withdrawal only fires when a *posted* form arrives and contradicts (`index.js:358-369`). A transfer cancelled at the bank while pending leaves the obligation `.verified` forever.

4. **"Remove linked accounts" does not remove the Plaid connection (P1, privacy).** `revokeBankAuthorization` (`index.js:1240-1281`) deletes two legacy Dwolla URL fields and writes a consent doc. It calls no `itemRemove`. The member is told "removes both linked accounts" (`SettingsView.swift:758`); Tithe keeps live Transactions access.

5. **`users/{uid}/witness` survives account deletion (P1, 5.1.1(v)).** The subcollection list in `deleteAccount` (`index.js:1324-1328`) predates Slice 3 and omits `witness`, which stores bank transaction IDs and amounts (`index.js:413-419`).

6. **StoreKit access is derived correctly from `Transaction.currentEntitlements`, not a cached boolean** (`SubscriptionService.swift:331-409`; Gate 3 at `TitheApp.swift:618`). Two gaps: `Transaction.updates` transactions are never finished (`:430-434`), and `setup()` awaits the product fetch *before* the entitlement check (`:162-166`), so Gate 3 fails open for the length of a network round trip on every cold launch.

7. **Obligations are client-authoritative and device-local.** The ledger is a UserDefaults blob in the App Group (`ConsequenceStore.swift:14`, `:24`); the server never learns an obligation exists except via the client's own `witnessCheck` payload. Delete-and-reinstall clears every obligation. This is a product-shape fact (Tithe moves no money), not a bug, but it bounds what "enforcement" means and should be stated plainly in the counsel pack.

8. **Already recorded, cite rather than re-find:** the donation-return nonce and the 5-minute timeout tearing Every.org down mid-payment (FD-127(3), FD-128(b)); the billed-refresh cooldown and totals cap (FD-133, converted and deployed); the rules create branch (FD-127(5), deployed); one-product paywall (FD-136); no-trial copy (FD-135); paywall Terms/Privacy links (FD-128(c), FD-130(c)); silent deletion failure (FD-127(6)/FD-132); sign-out not purging local data (FD-130(a)); crash data linked (FD-142).

9. **Backend tests are strong where they exist** (153 jest cases per FD-133; `witnessCheck.test.js` enumerates the database after each cycle) but have no case for `removed` rows, for item `purpose`, or for the deletion subcollection list (`deleteAccount.test.js` covers only the `sharedMoments` cascade).

---

## B. Architecture Map (this slice)

**Money path, end to end (verified):**

```
Early exit (SessionService) -> ConsequenceService.trigger (:125)
  .future  -> triggerSavings (:191) -> ConsequenceStore.append(.owed)      [device blob]
  .cause   -> triggerCharity (:259) -> DonationService.startDonation -> .donating
              -> SafariView fullScreenCover (TitheApp.swift:942-964) -> Every.org
              -> tithe://donation-complete | donation-exit | Close | 5-min timeout
  .wellbeing -> no money; FitnessDebt (other slice)

Obligation state (derived, never stored): ObligationPolicy.state(of:now:) (:79-88)
Gate: ObligationPolicy.gatesNextSession (:92-100) read by SessionService.swift:185,
      ScheduleService.swift:289, HomeView.swift:1565
Home surface: ObligationSurface.resolve (:16-46)

Claim: RedesignFulfillFlow.claim (:138) -> SettlementService.settle (:144)
  -> settleSavings (:165): hasLinkedAccount guard -> ObligationPolicy.claim -> store
  -> WitnessCheckService.check (:184) -> callable "witnessCheck" with primary + others
  -> apply(response) (:217-241): match/updated -> settled; withdrawn -> revert;
     noMatch -> .pendingWitness; notConsented -> .needsRelink
Attest: attestWithLiveCapability (:270) -> free check -> attest(record, capability) (:283)
Maintenance: runWitnessMaintenance (:306) on every scene .active (TitheApp.swift:1226)

Server: witnessCheck (index.js:224-440)
  newestPlaidItem -> relink flag check -> consent (itemGet) -> accountId guard
  -> cooldown-gated transactionsRefresh (billed) -> syncCandidates (cursor drain)
  -> per-obligation: reconcile pending->posted | replay stored match | firstMatch
  -> witness docs written FIRST, cursor LAST
Plaid webhook (index.js:1779-1954): ITEM/ERROR, PENDING_DISCONNECT, USER_PERMISSION_REVOKED,
  LOGIN_REPAIRED -> users/{uid}.plaidNeedsRelink*; TRANSACTIONS/SYNC_UPDATES_AVAILABLE -> syncReady
  (no reader); AUTH/DEFAULT_UPDATE -> plaidNeedsRelink (legacy Dwolla concern, see C-8)
```

**Linking (verified):** `RedesignLinkFlowModel` -> `LinkAccountsLiveBridge.requestLink` -> `BankConnectionService.fetchLinkToken` (`createLinkToken`) -> `PlaidLinkView` (LinkKit) -> `LinkAccountsHandoff.linkSource/linkDestination` -> `exchangePublicToken` (server stores `accessToken`, `itemId`, `purpose`, `accountId` at `index.js:487-504`). Local: source in Keychain `.source` (`OnboardingState.swift:245-254`), destination in `.destination` (`:258-267`), both `WhenUnlockedThisDeviceOnly` (`KeychainService.swift:56`), masked display data only.

**Entitlement (verified):** `SubscriptionService` is the single writer of `isSubscribed`/`hasResolvedEntitlements`. Gate 3 (`TitheApp.swift:618`) = `hasResolvedEntitlements && !isSubscribed && phase == .idle`. Paywall bridge `PaywallLiveBridge` maps `purchase`/`restore` outcomes; pending (Ask to Buy) resolves via `RedesignPaywallFlowModel`'s entitlement-change advance (`:147-152`).

**Firestore surface the client touches (verified by grep):** reads/writes `users/{uid}` (telemetry counters, `habitsBound`, first-sign-in mirror), `users/{uid}/sessionEvents`, `users/{uid}/presence`; reads `users/{uid}/connections`, `communityPosts`, `sharedMoments`, `stats`, `community`; writes `sharedMoments`, `momentReports`. **Nothing on the client writes `users/{uid}/consequences`**, though the rules allow it (`firestore.rules:109-111`).

**Unclear responsibilities:** `BankConnectionService` still carries `verifyAccountOwnership` (server no-op), `revokeBankAuthorization` (Dwolla-era semantics), `createDwollaFundingSource` (refusal stub) and a `needsRelink` flag with no UI consumer (`:172-182`). `SettlementService.hasLinkedDestination` is a source-account check with a destination name.

---

## C. Critical Findings

### C-1
**SEVERITY:** P1
**AREA:** Financial / Plaid: account identification
**FILE(S):** `backend/functions/index.js:255-257, 75-82, 288-290, 326-327, 405-406`; `Tithe/Services/SettlementService.swift:69, 104`; `Tithe/Services/LinkedAccountStore.swift:80-129`; `Tithe/Screens/Redesign/Integration/RedesignLinkFlowModel.swift:142-145`; `Tithe/Screens/SettingsView.swift:693-698, 841-844`
**CODE-SYMBOL:** `newestPlaidItem`, `witnessCheck`, `SettlementService.hasLinkedDestination`, `RedesignLinkFlowModel.skip`, `SettingsView.accountRow(purpose: .source)`
**ISSUE:** The server watches whichever Plaid Item was linked most recently and never checks `item.purpose`. The client's "destination linked" gate reads the source slot.
**USER IMPACT:** (a) A member who links checking then taps "I'll do this later" has checking as the newest Item. Their self-transfer debits checking (positive amount, filtered at `transactionsSync.js:100`), so the witness never sees it; after 7 days they attest. Meanwhile any unrelated credit of the exact amount into checking (a $50 Venmo) settles the obligation. (b) A member with both linked who later taps "Change" on the checking row in Settings creates a new source Item that becomes newest; from then on every obligation is witnessed against checking. In both cases the fulfil screen renders `.linked` and "Tithe is watching for it" (`RedesignFulfillFlow.swift:37`, `CopyBank.swift:1871`).
**ENGINEERING IMPACT:** The witness's correctness depends on link *order*, an invariant nothing enforces. `capability` reads `available`, so attestation is hidden and the member is stuck on "watching" until day 7.
**WHY IT HAPPENS:** `newestPlaidItem` was written for the Dwolla era (comment at `index.js:68-74`, "funding source could be minted from a dead account"), where newest was the right heuristic. The witness model added `accountId` but kept the selector. On the client, `hasLinkedAccount` defaulted to `load()` (source) when the witness only cared that *some* account existed.
**RECOMMENDED FIX (proposal, founder-gated):**
Server: select the newest item **with `purpose === "destination"`**, falling back to nothing (not to the source). Proposed shape at `index.js:257`:
```js
const itemDoc = newestPlaidItem({ empty: false, docs: itemsSnap.docs.filter(d => d.get("purpose") === "destination") });
if (!itemDoc) return { outcome: "notConsented", refreshUnsupported: false, capability: "noDestination" };
```
(with `newestPlaidItem` guarded for an empty filtered list). Client: `SettlementService.init` default `hasLinkedAccount: { LinkedAccountStore().loadDestination() != nil }`, and rename `hasLinkedDestination` honestly. This makes "no destination" surface as `.needsRelink` with the existing `linkInstruction` copy ("Link the account you put it into"), which is what the copy already promises.
**REGRESSION RISK:** Members who linked only checking today will move from a false `.linked` state to `.needsRelink`; that is the truthful state. Legacy items without `purpose` (pre-2026-05) would stop being watched; verify none exist in production before deploy (Needs Verification).
**TESTS REQUIRED:** jest: newest item is `source`, older is `destination` -> the destination is watched; only a `source` item -> `noDestination`. XCTest: `SettlementService` with source present and destination absent returns `.needsRelink` without calling the witness seam (mutant: swap `loadDestination()` back to `load()` must fail).

### C-2
**SEVERITY:** P1
**AREA:** Financial / Plaid: reversals, pending vs posted
**FILE(S):** `backend/functions/transactionsSync.js:103-105, 112`; `backend/functions/index.js:326-327, 352-403`
**CODE-SYMBOL:** `syncCandidates` (returns `removedIds`), `witnessCheck` (drops them)
**ISSUE:** A match made on a pending credit is only ever contradicted by a posted row with `pending_transaction_id` equal to the stored id (`witnessRule.js:140-159`). Plaid reports a pending transaction that never posts in `removed`; the function computes `removedIds` and never reads them.
**USER IMPACT:** A member initiates a transfer, Tithe witnesses the pending credit and settles (`ObligationPolicy.apply`, `.verified` with `witnessWasPending == true`), the member cancels the transfer at the bank before it posts. The obligation stays settled and the gate stays lifted. The same happens for a bank-side reversal of a pending credit.
**ENGINEERING IMPACT:** The one enforcement mechanism of the Future path has an un-closed loop. The maintenance re-check for verified-pending records (`SettlementService.swift:317-320`) runs on every foreground and can never fire a withdrawal for this case.
**WHY IT HAPPENS:** Slice 4 built the pending->posted reconcile and the sync engine returned `removedIds` for it, but the consumer was never wired.
**RECOMMENDED FIX (proposal, founder-gated):** In the per-obligation loop, before the posted-form lookup:
```js
if (existing && existing.wasPending && removedIds.includes(existing.transactionID)) {
  await witnessCol.doc(ob.obligationID).delete();
  results[ob.obligationID] = { outcome: "withdrawn" };
  continue;
}
```
with `removedIds` destructured at `:326`. The client already handles `withdrawn` (`SettlementService.swift:231-233`, `CopyBank.Obligation.withdrawnNotice`).
**REGRESSION RISK:** Low; it adds one branch that only fires when Plaid reports a removal of the exact stored id. §3.3 still holds (the branch removes a document, never adds one).
**TESTS REQUIRED:** jest: pending match stored, next drain carries the id in `removed` -> `withdrawn`, doc deleted, cursor advanced. Mutant: drop the `removedIds` check -> test must fail. Add to `witnessCheck.test.js` alongside `:271`.

### C-3
**SEVERITY:** P1
**AREA:** Security & privacy: least privilege, member promise
**FILE(S):** `backend/functions/index.js:1240-1281`; `Tithe/Screens/SettingsView.swift:734-760, 814-830`; `Tithe/Services/BankConnectionService.swift:398-411`
**CODE-SYMBOL:** `revokeBankAuthorization`, `SettingsView.revokeBankAuthorization`
**ISSUE:** The member-facing "Remove linked accounts" clears two legacy Dwolla fields, writes an `ach_revocation` consent record, and clears the local Keychain. The Plaid Items and their access tokens remain in `users/{uid}/plaidItems`; no `itemRemove` is called (contrast `deleteAccount`, `index.js:1293-1309`).
**USER IMPACT:** The member reads "removes both linked accounts. You can re-link anytime." and believes Tithe no longer has access to their bank. Tithe retains live read access to 30 days of transactions on that Item, the bank's connected-apps list still shows Tithe, and Plaid continues to bill the Item.
**ENGINEERING IMPACT:** Orphaned Items accumulate per member (nothing ever removes superseded Items either, `index.js:68-71`). Plaid's production requirements around user-initiated disconnect are a policy question (routed below).
**WHY IT HAPPENS:** The function was written for Dwolla funding-source removal; when Dwolla was deleted (2026-08-06) the body was hollowed out but the Plaid half was never added because the linked accounts were then "dark."
**RECOMMENDED FIX (proposal, founder-gated):** In `revokeBankAuthorization`, iterate `plaidItems`, call `plaidClient.itemRemove` per item (best-effort, logged), delete each item doc, and clear `plaidNeedsRelink*` fields on the user doc. Return `{ success, removedItems }`. Separately, the dialog copy at `SettingsView.swift:758` ("revokes your authorization for Tithe to debit your account") describes a debit authorization that no longer exists under Ruling H; that is a copy hold for the founder and counsel, not engineering.
**REGRESSION RISK:** A member who removes then re-links gets a fresh Item (already the case). The `ach_revocation` consent write can stay for audit continuity.
**TESTS REQUIRED:** jest: two item docs seeded -> `itemRemove` called twice, both docs gone, `plaidNeedsRelink` cleared; Plaid throwing on one does not block the other or the response.

### C-4
**SEVERITY:** P1
**AREA:** Security & privacy: account deletion completeness (App Store 5.1.1(v))
**FILE(S):** `backend/functions/index.js:1324-1328` vs `:332, :413-419`
**CODE-SYMBOL:** `deleteAccount` (`subcollections` list), `witnessCheck` (writes `users/{uid}/witness/{obligationID}`)
**ISSUE:** `witness` is not in the deletion list. Its documents hold `transactionID`, `pendingTransactionID`, `amount`, `matchedAt`. FD-127 verified "nine subcollections" against the list, not against the set of collections functions write.
**USER IMPACT:** After "Delete account," bank transaction identifiers tied to the deleted uid persist indefinitely in Firestore.
**ENGINEERING IMPACT:** Firestore does not cascade subcollection deletes on parent delete (the file's own comment at `:1321-1323`). The user doc is gone, so nothing can find these by normal navigation; they are only reachable via collection-group query.
**WHY IT HAPPENS:** Slice 3 (2026-08-23) added the `witness` collection after the deletion list was last audited (2026-08-06).
**RECOMMENDED FIX (proposal, founder-gated):** Add `"witness"` to `subcollections`. Also add a jest enumeration test that fails when any `db.collection("users").doc(...).collection("<name>")` write site in `index.js` names a collection absent from the list (the §3.3 discipline applied to deletion).
**REGRESSION RISK:** None beyond one more batch delete.
**TESTS REQUIRED:** As above, plus a one-off production sweep for orphaned `witness` docs under uids with no user doc (founder-run, Admin SDK, read first).

### C-5
**SEVERITY:** P2
**AREA:** Financial / Plaid: pending vs posted across obligations
**FILE(S):** `Tithe/Services/WitnessCheckService.swift:147-161`; `Tithe/Services/SettlementService.swift:309-324`; `backend/functions/index.js:352-390`
**CODE-SYMBOL:** `WitnessCheckService.others(besides:in:now:)`, `runWitnessMaintenance`
**ISSUE:** `others()` includes only `.outstanding/.pendingWitness/.lapsed`. A record already `.verified` on a pending credit is checked as *primary* only by maintenance. If a manual claim for another obligation drains the posted form first, the posted row is consumed (cursor advances) and the verified-pending record's reconcile never runs: a contradicting posted amount is never withdrawn, and the server doc stays `wasPending: true`, so maintenance re-checks it on every foreground forever.
**USER IMPACT:** Rare, but it is the same "one drain, one cursor" defect FD-123(c) closed for outstanding obligations, left open for the pending-verified case.
**RECOMMENDED FIX (proposal):** Include records where `state == .verified && witnessWasPending == true` in `others()`. Server needs no change; the reconcile branch already handles them when present in `toCheck`.
**REGRESSION RISK:** Slightly larger payloads (still capped at 25).
**TESTS REQUIRED:** XCTest on `others()`; jest: A verified-pending stored, B primary with A in the list, drain carries A's posted form with a different amount -> `results[A] = withdrawn`.

### C-6
**SEVERITY:** P2
**AREA:** UX/Eng consistency: obligation after the window
**FILE(S):** `Tithe/Services/SettlementService.swift:165-213`; `Tithe/Services/ObligationPolicy.swift:75-88`; `backend/functions/witnessRule.js:95-96`
**CODE-SYMBOL:** `settleSavings`, `ObligationPolicy.windowHasPassed`
**ISSUE:** A claim tapped after day 7 stamps `claimedAt`, spends the one billed `transactionsRefresh`, gets `noMatch` (the server deadline has passed, so nothing can match), and returns `.pendingWitness`. `state(of:)` reads the same record as `.lapsed` (claimedAt set, now past close). Home renders the pending capability path (`HomeView.swift:1510-1513`) while the gate stays engaged; next foreground, `lapse()` clears the claim.
**USER IMPACT:** The member is told Tithe is watching for a transfer it cannot, by rule, ever see; a Plaid bill is spent for nothing; the honest control ("Confirm on my word") is already visible on the same screen.
**RECOMMENDED FIX (proposal):** At the top of `settleSavings`, `if ObligationPolicy.windowHasPassed(for: current, now: stamp) { return .pendingWitness }` is *not* right either; add a `SettleResult.windowClosed` case, return it before any claim or network call, and have Home map it to `lapsedLine`. This is a money-path file; founder converts.
**REGRESSION RISK:** Low; the pinned `settle` tests need one new case.
**TESTS REQUIRED:** XCTest: record 8 days old -> `settle` makes no witness call and returns `.windowClosed`.

### C-7
**SEVERITY:** P2
**AREA:** Networking / backend: error classification
**FILE(S):** `backend/functions/index.js:263-272, 277, 311, 326, 434-438, 1830-1833, 1919-1922`
**CODE-SYMBOL:** `witnessCheck` catch-all, `plaidWebhook` 200-on-error
**ISSUE:** `itemDisconnected` is reported only if the webhook already landed `plaidNeedsRelink`. If the webhook write failed (the handler returns 200 on internal error, so Plaid does not retry) or arrived after the item broke, `itemGet`/`transactionsSync` throw `ITEM_LOGIN_REQUIRED`, which the catch-all converts to `HttpsError("internal")`. The client shows "Couldn't check just now." (`CopyBank.Obligation.checkFailedNotice`) instead of the link instruction, and `capability` is never `itemDisconnected`, so attestation is not offered.
**RECOMMENDED FIX (proposal):** In the catch, map `err?.response?.data?.error_code` in `{ITEM_LOGIN_REQUIRED, ITEM_NOT_FOUND, ACCESS_NOT_GRANTED}` to `{ outcome: "notConsented", capability: "itemDisconnected" }` and set the same user-doc flags the webhook sets. Separately, return 5xx from the webhook when the Firestore write fails so Plaid retries (its retry is bounded).
**REGRESSION RISK:** Low; the response shape is unchanged.
**TESTS REQUIRED:** jest: `transactionsSync` rejects with `ITEM_LOGIN_REQUIRED` -> capability `itemDisconnected`, flag written, no throw.

### C-8
**SEVERITY:** P2
**AREA:** Networking / backend: webhook semantics under the witness model
**FILE(S):** `backend/functions/index.js:1924-1950, 263-272`
**CODE-SYMBOL:** `plaidWebhook` AUTH/DEFAULT_UPDATE branch
**ISSUE:** `AUTH/DEFAULT_UPDATE` (account or routing number changed) sets `plaidNeedsRelink`, which `witnessCheck` reads as `itemDisconnected`: the witness stops looking and attestation becomes available. The Item is healthy for Transactions; the flag was a Dwolla processor-token concern (comment at `:1925-1927`).
**RECOMMENDED FIX (proposal):** Log and acknowledge AUTH webhooks without flagging.
**REGRESSION RISK:** None for the witness.
**TESTS REQUIRED:** jest: AUTH/DEFAULT_UPDATE leaves the user doc untouched.

### C-9
**SEVERITY:** P2
**AREA:** StoreKit 2: transaction lifecycle
**FILE(S):** `Tithe/Services/SubscriptionService.swift:430-434, 148-151`
**CODE-SYMBOL:** `listenForTransactionUpdates`
**ISSUE:** Every transaction delivered on `Transaction.updates` is dropped without `transaction.finish()`; `Transaction.unfinished` is never drained. Renewals, Ask-to-Buy approvals and refunds therefore stay unfinished and are re-delivered on later launches.
**USER IMPACT:** Entitlement itself is computed from `currentEntitlements` (`:336-353`), so access is not affected. The cost is redundant refreshes on every launch and, for a `.pending` purchase, an approval transaction that is never acknowledged to the App Store.
**RECOMMENDED FIX (proposal, StoreKit is money-path):** `for await result in Transaction.updates { if case .verified(let t) = result { await t.finish() }; await refreshSubscriptionStatus() }`, and iterate `Transaction.unfinished` once in `setup()`.
**REGRESSION RISK:** Low; `finish()` on an already-finished transaction is a no-op.
**TESTS REQUIRED:** The service already has a `productFetcher` seam; add an injectable updates source so a test can assert `finish` is invoked (or pin by a StoreKit test configuration in a UI test; note none exists today).

### C-10
**SEVERITY:** P2
**AREA:** StoreKit 2: entitlement resolution order
**FILE(S):** `Tithe/Services/SubscriptionService.swift:162-166, 96-111`; `Tithe/TitheApp.swift:618`
**CODE-SYMBOL:** `SubscriptionService.setup`, Gate 3
**ISSUE:** `setup()` awaits `fetchProducts()` (network) before `refreshSubscriptionStatus()` (local cache). Until `hasResolvedEntitlements` flips, Gate 3 is skipped and a non-subscriber sees the full tab shell; if they start a session in that window, `phase != .idle` defers the paywall until the session ends. The doc comment at `:100-105` names the window and chooses fail-open.
**RECOMMENDED FIX (proposal):** Reorder to `await refreshSubscriptionStatus(); async let _ = fetchProducts(); ...`, or run both concurrently and set `hasResolvedEntitlements` from the entitlement pass alone. `PaywallLiveBridge.prepare` calls `setup()` again when products are empty (`:35-36`), so the paywall still gets products.
**REGRESSION RISK:** Low; `refreshSubscriptionStatus` does not depend on `products`.
**TESTS REQUIRED:** XCTest with a slow `productFetcher`: `hasResolvedEntitlements` becomes true before the fetcher returns.

### C-11
**SEVERITY:** P2
**AREA:** Backend: deletion failure posture
**FILE(S):** `backend/functions/index.js:1283-1478`
**CODE-SYMBOL:** `deleteAccount`
**ISSUE:** Every step is try/catch-and-continue, `admin.auth().deleteUser` runs last, and the function returns `{ success: true }` unconditionally. A transient Firestore failure mid-way leaves data behind under a uid whose Auth user is then deleted, so no one can retry.
**RECOMMENDED FIX (proposal):** Collect step failures; if any Firestore purge failed, skip the Auth delete and throw `HttpsError("unavailable")` so the client (FD-132's alert) invites a retry. Delete the Auth user only after a clean purge.
**REGRESSION RISK:** A member with a persistently failing purge cannot delete until the cause is fixed; that is the honest state.
**TESTS REQUIRED:** jest with `fakeFirestore` throwing on one subcollection -> Auth delete not called, error thrown.

### C-12
**SEVERITY:** P2
**AREA:** Firestore rules: least privilege
**FILE(S):** `backend/firestore.rules:109-111, 97-99`; `backend/functions/index.js:902-956, 736-878`
**CODE-SYMBOL:** `consequences` rule, `onConsequenceRecord`, `onSessionEvent`
**ISSUE:** `users/{uid}/consequences` is client-writable, but no client writes it (verified by grep across `Tithe/`). The only reachable effect of the rule is that a member's own token can create documents that the trigger folds into public totals; FD-127(7) capped the *amount* per doc, not the *count*, so `redirectBreakdown`/`causeBreakdown` and `totalRedirectedAllTime` (at $200 each) remain inflatable by volume. `sessionEvents` is likewise client-writable with a client-supplied `sessionStartTimestamp` worth up to 24h per `end` event (`:803-810`).
**USER IMPACT:** Community figures every member sees can be griefed by any one member. No cross-member data exposure.
**RECOMMENDED FIX (proposal, rules + trigger):** `allow write: if false` on `consequences` (there is no writer to break); for `sessionEvents`, either move the write behind a callable or have the trigger ignore `end` events with no matching `start` within the same uid and cap hours at the session's own maximum.
**REGRESSION RISK:** None for `consequences`. `sessionEvents` change touches presence (other slice); coordinate.
**TESTS REQUIRED:** rules test: owner create on `consequences` is denied.

### C-13
**SEVERITY:** P2
**AREA:** Plaid: OAuth resume after termination
**FILE(S):** `Tithe/Services/BankConnectionService.swift:73-81, 162-168`; `Tithe/Views/PlaidLinkView.swift:48-56`
**CODE-SYMBOL:** `continueFromOAuth`, `activeHandler`, `currentLinkToken`
**ISSUE:** OAuth institutions bounce the member to the bank's app or Safari. If iOS terminates Tithe meanwhile, `activeHandler` is nil on return and the redirect is logged and dropped (`:163-166`). The link token is held only in `linkState` (in memory), so the member must restart Link. LinkKit supports resuming with the same token via `resumeAfterTermination(from:)` only if the token is persisted.
**RECOMMENDED FIX (proposal):** Persist the active link token (and purpose) to the App Group when `.ready` is reached; on the `/oauth` universal link with no handler, recreate the handler with the stored token and call `resumeAfterTermination(from:)`. Clear on success/exit. (Also the doc comment says `tithe://plaid-oauth`; the live route is `https://app.takeyourtithe.com/oauth`, `TitheApp.swift:442-446`.)
**REGRESSION RISK:** Moderate; touches the Link presentation seam. Needs hardware verification with an OAuth bank.
**TESTS REQUIRED:** XCTest on the persistence seam; manual OAuth walk on hardware (owed anyway per FD-126).

### C-14
**SEVERITY:** P3 (cleanup, each one line)
- `syncReady` is written by the webhook (`index.js:1822`) and read by nothing in `backend/` or `Tithe/`.
- `AppGroup.Keys.isSubscribed`/`subscriptionExpiryDate` are written (`SubscriptionService.swift:402-408`) and read by no extension (grep).
- `verifyAccountOwnership` is a server no-op still awaited on every source link (`LinkAccountsHandoff.swift:57`); one wasted round trip per link.
- `createRelinkToken` (update mode, `index.js:569-606`) has no client caller; every "relink" creates a new Item.
- `backend/functions/e2e-money-path.js` and `test-pipeline.js` read `.env` and would target `PLAID_ENV=production` if run; delete or move out of `functions/`.
- Callables throw plain `Error` in several places (`index.js:146, 467, 509, 603, 1114-1136`), which the client sees as `internal` with the reason lost; use `HttpsError`.
- Webhook "replay guard" is an `iat` freshness window (`index.js:1762-1764`), not a nonce cache; acceptable because handlers are idempotent flag sets, but the comment overstates it. Cached JWKs are never re-validated for `expired_at` (`:1717-1719`).
- `momentReports` written by a member (`CommunityFeedService.swift:312`) are not purged in `deleteAccount`.
- `SecRandomCopyBytes` return value unchecked (`AuthService.swift:397`); Apple sample-code shape, harmless in practice.
- `validateObligation` accepts any positive `amount` (`index.js:216`); reusing `isValidConsequenceAmount` would refuse shapes the app cannot produce (self-affecting only).

---

## D. Severity summary

| Sev | Count | Items |
|---|---|---|
| P0 | 0 | none found; nothing here lets one member read another's data, exposes a secret, or moves money |
| P1 | 4 | C-1 wrong account watched; C-2 removed pending never withdraws; C-3 "Remove" keeps Plaid access; C-4 `witness` survives deletion |
| P2 | 9 | C-5 through C-13 |
| P3 | 10 | C-14 |

Already recorded and not re-scored here: FD-127(3) nonce, FD-128(b) donation timeout/kill, FD-127(6)/FD-132, FD-128(c)/FD-130(c), FD-129(a)/FD-136, FD-135, FD-130(a), FD-142.

---

## E. State-Machine Audit

### E-1 Obligation (derived from `ConsequenceRecord` facts by `ObligationPolicy.state`, `:79-88`)

```
notAnObligation   method == .wellbeing || outcome == .expired || (outcome != .owed && settledAt == nil)
outstanding       outcome == .owed && settledAt == nil && claimedAt == nil
pendingWitness    outcome == .owed && settledAt == nil && claimedAt != nil && now <= triggeredAt + 7d
lapsed            outcome == .owed && settledAt == nil && claimedAt != nil && now >  triggeredAt + 7d
verified          settledAt != nil && attestedAt == nil
attested          settledAt != nil && attestedAt != nil

Transitions (ObligationPolicy :143-179, all return new records):
outstanding --claim--> pendingWitness (or lapsed immediately if past close; see C-6)
pendingWitness --apply(match)--> verified
pendingWitness --lapse (maintenance)--> outstanding (claimedAt nil, lapsedAt set)
verified(wasPending) --withdraw--> outstanding
outstanding|lapsed --attest(capability != available || windowHasPassed)--> attested
verified --(witness posted match)--> verified   [amount contradiction -> withdraw]
```

**Gate:** `outstanding || lapsed` with `triggeredAt >= 2026-08-23T10:46:40Z` (`:92-100`).

**Illegal or ambiguous states found:**
- `lapsed` is transient: it exists between window close and the next `runWitnessMaintenance`, then becomes `outstanding` with `lapsedAt` set. `ObligationSurface` handles both, but a claim after close lands in `lapsed` immediately while the UI is told `.pendingWitness` (C-6).
- `verified` with `witnessWasPending == true` and a server doc whose pending id was removed: unreachable withdrawal (C-2).
- `.owed` with `method == .future` produced by the nil-method fallback (`ConsequenceService.swift:135-149`) has no destination context; it gates like any other. Reachable only if onboarding persisted no method; note as a Needs Verification on the redesign path.
- Charity: `outcome == .completed` written on `tithe://donation-complete` without any receipt (FD-127(3)); `.owed` written at 5 minutes with the cover torn down (FD-128(b)).
- The whole machine lives in one UserDefaults blob; there is no server copy, so `now` is the device clock. A member can move the clock 8 days to make `windowHasPassed` true and attest. Self-affecting; consistent with FD-127's "gains nothing" but should be stated in the counsel pack as the enforcement's actual boundary.

### E-2 Witness (server side, per obligation, `index.js:352-427`)

```
[no item]                          -> notConsented / noDestination
[item flagged relink]              -> notConsented / itemDisconnected  (touches no Plaid endpoint)
[not consented, Plaid says no]     -> notConsented / notConsented
[consented, no accountId]          -> notConsented / noDestination
[existing.wasPending, posted in drain, contradicts] -> withdrawn (doc deleted)
[existing.wasPending, posted agrees]                -> updated (doc rewritten, wasPending false)
[existing.wasPending, no posted in drain]           -> falls to firstMatch (usually noMatch)   <- pending replay gap, C-2/C-5
[existing posted]                  -> match (replay)
[firstMatch finds credit]          -> match (doc written, id spent)
[else]                             -> noMatch
Cursor persisted LAST, only if non-empty (:425-427).
```

Failure posture: any thrown error -> `internal` (fails closed for settlement; C-7 for classification). `transactionsRefresh` failure never fails the check (`:310-323`), correct direction. `MAX_DRAIN_PAGES = 50` throw leaves the cursor un-advanced: a pathological Item re-drains and re-fails every check (acceptable at 30-day windows).

Idempotency: retrying the same call re-drains from the same cursor and rewrites identical docs; `alreadySpent` is read once per call, so two *concurrent* calls for the same member could both assign the same credit to the same obligation (idempotent) or, with different lists, to different obligations. The client sends the full sorted list on every call (FD-123(c)), so both calls assign deterministically. *Inferred*: safe; not pinned.

### E-3 Donation (`ConsequenceService` + `DonationService`)

```
idle --triggerCharity--> awaitingDonation (donationState .donating, cover presented)
awaitingDonation --tithe://donation-complete--> confirmed(.completed)   [amount = pendingAmount, unverified]
awaitingDonation --tithe://donation-exit | Close--> confirmed(.owed)
awaitingDonation --5 min (in-process Task or foreground check)--> confirmed(.owed), donationService.reset() -> cover dismissed
[app killed] cold launch: phase .idle; awaitingDonationSince persisted
   elapsed < 5 min -> persistence cleared, NO record (obligation lost, FD-128(b))
   elapsed >= 5 min -> .owed
Settlement variant keyed on settlingRecordId: complete -> markingSettled; exit/timeout -> record stays owed
```

The timing assumption (300 s) and the unauthenticated return link are the two defects already in FD-127(3)/FD-128(b). One addition not in those rows: `handleDonationComplete` after a late return (post-timeout) falls to the phase guard and writes nothing (`:496-499`), so a member who paid at minute six keeps an `.owed` record and the ledger asks them to give again; only the nonce plus a receipt-bearing return can make this branch safe.

### E-4 Entitlement (`SubscriptionService`)

```
launch: isSubscribed=false, hasResolvedEntitlements=false  -> Gate 3 skipped (fails open, C-10)
setup(): fetchProducts (network) -> refreshSubscriptionStatus -> checkTrialEligibility
refreshSubscriptionStatus: for each verified, non-revoked currentEntitlement with our two IDs:
   subscribed = true; inTrial = offer.paymentMode == .freeTrial (iOS 17.2+)
   hasResolvedEntitlements = true (set last, never reset)
Gate 3 (TitheApp:618): resolved && !subscribed && phase == .idle -> PaywallView
purchase: .success -> finish -> refresh -> .subscribed | .userCancelled -> .cancelled | .pending -> .pending
Transaction.updates -> refresh (never finish, C-9)
restore: AppStore.sync -> refresh; error surfaced via purchaseError
```

Verified good: revocation honored (`:338`), verification enforced (`:337`), single writer of the booleans, paywall never gates on the `trialStartDate` sentinel (comment at `TitheApp.swift:622-627` records the old fail-open). Grace period and family sharing behave however App Store Connect configures `currentEntitlements` (Needs Verification). Offline: `currentEntitlements` is local, so `hasResolvedEntitlements` flips without network.

---

## F. Cross-Cutting Architecture Issues

1. **Dwolla-era scaffolding still shapes live behavior.** `newestPlaidItem` (C-1), `revokeBankAuthorization` (C-3), the AUTH webhook (C-8), `verifyAccountOwnership`, `createDwollaFundingSource`, `transfers`/`transferLookup`/`counters` rules and `ACH_RETENTION_HOLD` all survive. Each is individually harmless except where it silently changes the witness's meaning. A single "Ruling H sweep" that lists every Dwolla-era symbol and rules keep/delete would remove the class.

2. **Source vs destination is an invariant with no owner.** The client stores two Keychain roles, the server stores `purpose`, the fulfil screen reads the source slot for a destination fact, and Settings can re-link either. No layer asserts "the witnessed account is the destination." C-1's fix puts the assertion on the server, where the account id lives.

3. **Obligations are device-only; witness docs are server-only.** The server cannot enumerate obligations, so it cannot proactively withdraw, cannot survive reinstall, and cannot be the authority the brief asks about. This is a deliberate consequence of "Tithe moves no money"; it should be a stated design fact (counsel pack, App Review notes), not an implicit one.

4. **`SettleResult` is the seam between rail and UI and it now carries UI meaning** (`.needsRelink` doubles as "no local account", "no server item", "not consented", "item disconnected"). Home maps all four to `linkInstruction`. Fine at launch; before scale, carry `capability` on the result so the notice can be specific.

5. **Trigger-driven public aggregates trust client-written documents.** `onSessionEvent` and `onConsequenceRecord` are exactly-once (marker transactions, verified at `:681-702`) but not truthful (C-12).

---

## G. Technical Debt

**Necessary before launch (proposals; founder converts and deploys):**
- C-1 destination-item selection (server + client default). This is the one that makes the shipped Future path wrong for a plausible member.
- C-4 add `witness` to deletion (one line; App Store 5.1.1(v)).
- C-3 `itemRemove` on "Remove linked accounts" (privacy promise the UI already makes).
- C-2 consume `removedIds` (enforcement integrity).
- Copy hold, not engineering: `SettingsView.swift:758` debit-authorization wording under Ruling H.

**Before scale:**
- C-5, C-6, C-7, C-8, C-9, C-10, C-11, C-13.
- App Check on callables (FD-133 recommends post-launch; agree, an enforcement rollout at submission can lock real members out).
- Superseded Plaid Items are never removed; add `itemRemove` of the older `purpose`-matching Item on a successful re-link.
- Move the deletion subcollection list to a single exported constant shared with an enumeration test.

**Safe to defer:**
- C-12 (community integrity; no member data at risk).
- C-14 cleanups.
- `ACH_RETENTION_HOLD` scaffolding and `transfers`/`transferLookup`/`counters` rules: delete when counsel closes Q2.

---

## H. Test Plan (minimum regression suite for this slice)

**Backend (jest, `backend/functions/__tests__/`), extend `witnessCheck.test.js` and `deleteAccount.test.js`:**
1. Destination selection: `{source newer, destination older}` watches destination; `{source only}` -> `noDestination`; legacy item without `purpose` -> documented behavior (founder rules which).
2. `removed` carrying a stored pending id -> `withdrawn`, doc deleted, cursor advanced; mutant: ignore `removedIds` must fail.
3. Verified-pending record present in the list, posted form contradicts under another primary -> `withdrawn`.
4. `transactionsSync` rejecting `ITEM_LOGIN_REQUIRED` -> `capability: itemDisconnected`, no throw.
5. AUTH/DEFAULT_UPDATE leaves `plaidNeedsRelink` untouched.
6. `deleteAccount`: enumeration test that every `users/{uid}/<sub>` write site in `index.js` is in the deletion list; `witness` docs removed; a throwing subcollection purge does not delete the Auth user.
7. `revokeBankAuthorization`: `itemRemove` per item, docs deleted, one Plaid failure does not block the rest.
8. Rules (`firestore-rules-tests`): owner create on `consequences` denied (after C-12); `witness` read/write denied to the owner (today's default-deny, pin it).

**iOS (XCTest):**
9. `SettlementService`: source present, destination absent -> `.needsRelink`, witness seam not called.
10. `SettlementService`: record older than 7 days -> no claim, no network, `.windowClosed` (after C-6).
11. `WitnessCheckService.others`: includes verified-pending records.
12. `SubscriptionService`: slow `productFetcher` still yields `hasResolvedEntitlements == true` before products arrive (after C-10); `Transaction.updates` path finishes verified transactions (needs an injectable updates seam).
13. `BankConnectionService`: `/oauth` universal link with no active handler and a persisted token resumes rather than logs (after C-13).

**Hardware walks (owed, not automated):** production Plaid link with an OAuth institution including a mid-flow app switch; a real same-day self-transfer witnessed end to end; "Remove linked accounts" followed by a check of the bank's connected-apps list; Every.org round trip on device including the `tithe://` return inside `SFSafariViewController`.

---

## I. Remediation Sequence (dependency-ordered, incremental)

1. **Server, one deploy:** C-4 (`witness` in deletion) + C-1 server half (destination selection) + C-2 (`removedIds`) + C-8 (AUTH no-flag). All four are additive branches in `index.js`; tests 1, 2, 5, 6 land with them. Founder deploys `--only functions`.
2. **Client, one conversion:** C-1 client half (`hasLinkedAccount` reads destination) + C-5 (`others()` includes verified-pending). Both are `SettlementService`/`WitnessCheckService` edits; tests 9, 11.
3. **Server:** C-3 (`itemRemove` in revoke) + C-7 (error classification) + C-11 (deletion failure posture). Tests 4, 6, 7. Copy hold on `SettingsView.swift:758` resolved by the founder in the same window.
4. **Client, StoreKit:** C-10 reorder, C-9 finish. Test 12.
5. **Client:** C-6 `.windowClosed`, C-13 OAuth resume. Tests 10, 13.
6. **Rules:** C-12 `consequences` deny (test 8), coordinated with the community slice for `sessionEvents`.
7. **Cleanup:** C-14 items; Ruling H sweep list.

Steps 1 and 2 can ship independently but the fulfil screen is only truthful once both are live.

---

## Needs Verification (unproven; do not treat as fact)

- **Plaid Link account selection cardinality.** `PlaidLinkView.swift:28` takes `metadata.accounts.first`. If Link is configured (dashboard customization or default) to allow multi-select for Auth, `.first` is arbitrary and the watched `accountId` may not be the savings account. Check the Link customization in the Plaid dashboard.
- **Legacy `plaidItems` docs without `purpose`** in production: C-1's fix would stop watching them. Count before deploy (Admin SDK read, founder-run).
- **Update-mode exchange semantics.** If a future relink uses `createRelinkToken`, exchanging its public token writes `plaidItems/{itemId}` with `set` (`index.js:504`), which would wipe `transactionsCursor`/`transactionsConsented`/`lastBilledRefreshAt`. No caller today; confirm before adding one.
- **App Store Connect:** Billing Grace Period enabled or not (affects whether `currentEntitlements` keeps access during retry); Family Sharing on the group; both products approved (FD-136 handles the one-product case).
- **Firebase Auth providers.** Only Sign in with Apple is wired in code (`AuthService.swift`); if Anonymous or Email providers are enabled in the console, any device can mint a token and call `createLinkToken` (no App Check). Console check.
- **Every.org honoring `tithe://` in `success_url`/`exit_url` inside `SFSafariViewController`** (`DonationService.swift:88-89`), and whether the custom-scheme hop prompts "Open in Tithe?". Never walked on hardware per TITHE.md:88-89.
- **Plaid production requirements for user-initiated disconnect** (C-3): whether Plaid requires an in-app Item removal; route to compliance.
- **`BGAppRefreshTaskRequest` without `UIBackgroundModes`.** No `UIBackgroundModes` key exists in `Tithe/Info.plist` or `project.pbxproj`, yet `CalendarService.swift:499` submits a `BGAppRefreshTaskRequest` and `TitheApp.swift:358` registers the handler. My recollection is that submit fails with `notPermitted` without the fetch mode, which would mean the 15-minute refresh path in TITHE.md never runs. Handed to the engine slice to verify by running.

## Items routed to legal / policy (flagged, not ruled)

- `SettingsView.swift:758` and `.accessibilityLabel` at `:749`: "revoke debit authorization" language with no debit authorization in existence (Ruling H). Copy hold plus counsel.
- `revokeBankAuthorization` writing `type: "ach_revocation"` consent records (`index.js:1273-1277`) and `recordConsent` still accepting `dwolla_tos`/`ach_authorization`: whether these records should keep being written under Ruling H.
- `ACH_RETENTION_HOLD` (`index.js:1339`) and the `transfers` rule: still awaiting counsel Q2.
- Plaid production disconnect requirement (C-3).
- App Store 3.1.2 disclosure items already in FD-128(c)/FD-130(c); 5.1.1(v) completeness (C-4, FD-132).
- Whether the device-local, reinstall-erasable obligation ledger changes any representation in the ToS or App Review notes ("Tithe verifies the transfer" is true only while the app is installed).

## Handed to another slice (one line each)

- Engine/Screen Time: `UIBackgroundModes` absent while `BGAppRefreshTask` is scheduled (`CalendarService.swift:499`, `TitheApp.swift:358`); verify by running.
- Concurrency/SwiftUI: `SettlementService.runWitnessMaintenance` and a manual claim can interleave on the main actor across awaits; `apply` is idempotent, so no corruption found, but it is untested under timing pressure.
- Error handling: `witnessCheck`'s `.failed` and the paywall's `purchaseError` surface `localizedDescription` strings from Firebase/StoreKit to the member (`SettlementService.swift:206`, `PaywallLiveBridge.swift:51`); copy register question.
- Persistence: `ConsequenceStore` refuses writes while the blob is undecodable (`:47-50`) so a corrupt ledger silently drops new obligations; the UI reads `isUnreadable` on the Ledger only.
- Community: `sessionEvents` hours griefing and `momentReports` not purged on deletion (noted in C-12, C-14).

## What I did not verify, and why

No build, test run, emulator, simulator, network call, Plaid or StoreKit call, and `.env` unopened, per the brief. So: no confirmation that the jest suite is green at this HEAD (FD-133 says 153/153 at `0aa9ed0`); no confirmation of Plaid's actual `removed` semantics for cancelled pending transfers beyond the SDK field names the sync engine already reads; no confirmation of LinkKit's multi-select default; no App Store Connect state. Every "Needs Verification" line above is a thing I would have run.

---

**Top findings, five lines:**
1. **P1** Witness watches the newest Plaid Item regardless of `purpose`; source-only link or a Settings checking re-link makes it watch checking while the UI says it is watching savings (`index.js:255-257`, `SettlementService.swift:104`).
2. **P1** Pending credits reported as `removed` never withdraw a settlement; `removedIds` is computed and discarded (`transactionsSync.js:103-112`, `index.js:326`).
3. **P1** "Remove linked accounts" never calls `itemRemove`; Tithe keeps live bank read access after telling the member it is gone (`index.js:1240-1281`, `SettingsView.swift:758`).
4. **P1** `users/{uid}/witness` (bank transaction IDs) is not in the account-deletion list (`index.js:1324-1328`).
5. **P2** StoreKit: `Transaction.updates` never finished and Gate 3 fails open until the product fetch returns (`SubscriptionService.swift:162-166, 430-434`); plus post-window claims returning `.pendingWitness` and spending a billed refresh (`SettlementService.swift:165-213`).
