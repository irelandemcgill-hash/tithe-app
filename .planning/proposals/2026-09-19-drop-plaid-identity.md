# Drop Plaid Identity — staged proposal

**Status: NOT APPLIED. NOT DEPLOYED.**
Money-path (Plaid) change. Staged as a branch and a patch under the Engineering
Method's hard gate; the founder converts it, and the founder deploys it.

| | |
|---|---|
| Date | 2026-09-19 |
| Base | `redesign-2026-09` @ `732f916` |
| Code branch | `proposal/drop-plaid-identity` @ `a09f743` |
| Docs branch | `proposal/drop-plaid-identity-docs` (this file) |
| Patch | `.planning/proposals/2026-09-19-drop-plaid-identity.patch` |
| Scope | `backend/functions/` only — **no iOS change** |
| Backend suite | 112 passing (baseline 104), 10 suites |
| Plaid calls made while preparing this | **none** — no network call to any Plaid environment, no key read |

---

## 1. The ruling

**Founder, 2026-09-19, verbatim: "D-B2 yes, drop Identity"**
— `.planning/SPEC-DELTA-REGISTER-2026-08-11.md:767` (§T addendum 4). The register
records the second clause as: *"Plaid Identity is dropped rather than enabled: a
backend proposal removes the `identity` product from the link-token request and
the Identity Match call; this chooses the approach, the founder still converts
and deploys the proposal (FD-122(b))."*

Background, `.planning/FOUNDER-OPEN-DECISIONS.md:150` (FD-122): the Plaid
dashboard, read by the controller with the founder signed in, shows **Auth:
Enabled** and **Transactions: Enabled** for Production; **Identity and Identity
Match carry no Enabled badge** (Identity Match reads "Identity required").

The hazard the ruling closes: sandbox makes every product available, so the
backend asking for `identity` has **never been exercised against an account that
lacks it**. Whether Plaid rejects the link token — which would break *all* bank
linking on launch day — or silently drops the product is *not-verified*, and
verifying it would mean calling Plaid, which this proposal does not do. Not
asking removes the question.

---

## 2. Recon — every occurrence, verified in code

Line numbers are the **before** state, on `redesign-2026-09` @ `732f916`.

### Backend

| # | Location | What it is | Disposition |
|---|---|---|---|
| B1 | `backend/functions/linkTokenRequest.js:33` | `required_if_supported_products: ["identity", "transactions"]` — the only builder that names identity | **Changed** → `["transactions"]` |
| B2 | `backend/functions/linkTokenRequest.js:65-79` `buildRelinkTokenRequest` | Update-mode re-auth builder. Does **not** name identity | Unchanged; now pinned |
| B3 | `backend/functions/linkTokenRequest.js:102-107` `buildTransactionsConsentTokenRequest` | Consent builder. `additional_consented_products: ["transactions"]`. Does **not** name identity | Unchanged; now pinned |
| B4 | `backend/functions/index.js:443-556` `exports.verifyAccountOwnership` | The callable. Auth guard, Firebase Auth profile read, newest-plaidItem lookup, `plaidClient.identityMatch` (`:498`), score extraction, two Firestore writes, sandbox fallback | **Rewritten** as an exported no-op |
| B5 | `backend/functions/index.js:529-530` | Writes `identityMatch` + `identityMatchAt` onto `users/{uid}/plaidItems/{itemId}` | **Removed** (no replacement write) |
| B6 | `backend/functions/index.js:535-536` | Writes `identityVerified` + `identityMatchScores` onto `users/{uid}` | **Removed** (no replacement write) |
| B7 | `backend/functions/index.js:547-550` | Sandbox fallback returning `{ success: true, scores: null, isMatch: null, sandbox: true }` | **Removed** — claiming sandbox in Production would be a lie |
| B8 | `backend/functions/index.js:122` | `createLinkToken` doc comment: "identity + transactions required-if-supported" | **Corrected** |
| B9 | `backend/functions/index.js:397` | `exchangePublicToken` comment: accountId is needed because "processorTokenCreate … and identityMatch both target this specific account" | **Corrected** (accountId is still required — `witnessCheck` reads it, `index.js:241`) |
| B10 | `backend/functions/index.js:59` | `isSavingsEnabled` fail-closed comment, "money movement or identity collection" — refers to the savings/KYC rail, not Plaid Identity | Untouched |
| B11 | `backend/functions/test-pipeline.js:182-194` | Live HTTP pipeline script, Step 6, asserts `r.error === "plaidItemNotFound"` | **Updated** to expect `performed: false`. Not a jest test; it calls **deployed** functions and is not run by this proposal |
| B12 | `backend/functions/test-pipeline.js:22` | `identitytoolkit.googleapis.com` — Firebase Auth REST, unrelated | Untouched |
| B13 | `backend/functions/__tests__/mocks/plaid.js:16` `identityGet` | Mock entry. **`identityGet` is called nowhere in `index.js`** — already orphaned before this change | Left alone (see §7) |
| B14 | `backend/functions/__tests__/linkTokenRequest.test.js:33-36, :199` | The two pins asserting `identity` is requested | **Inverted** |
| B15 | `backend/firestore.rules:47` | `'identityVerified', 'identityMatchScores'` on the **client-write deny-list** for `users/{uid}` | **Untouched — deliberate.** It is not a reader. Same rationale the file already gives for the retained Dwolla fields (`firestore.rules:41-44`): "legacy documents may still carry them, and a client must not be able to write them back" |

**Webhook handlers:** none reference identity. The Plaid webhook handler
(`index.js:1794` onward) handles `TRANSACTIONS` and item status only.

**`witnessCheck` / consent logic:** `index.js:230-238` reads
`itemResp.data.item?.consented_products` and tests it for **`"transactions"`**
only. Identity never entered the consent path. Untouched.

### iOS — every caller, and whether it blocks

| # | Location | Blocking? | Needs a change? |
|---|---|---|---|
| I1 | `Tithe/Screens/Redesign/Integration/LinkAccountsHandoff.swift:50` — `let _ = await bankService.verifyAccountOwnership(purpose: .source)` | **Non-blocking.** The result is bound to `_` and discarded. The returned `LinkOutcome` is decided solely by `exchangePublicToken` (`:49`, `:52`). This is the **only** production call site | **No** |
| I2 | `Tithe/Services/BankConnectionService.swift:335-375` — the callable wrapper | n/a (the wrapper) | **No** — it already decodes the proposed shape. See §3 |
| I3 | `Tithe/Screens/Redesign/Integration/LinkAccountsHandoff.swift:73-80` `linkDestination` | Does **not** call it at all — destination linking never verified ownership | **No** |
| I4 | `TitheTests/LinkAccountsLiveBridgeTests.swift:49, :63, :341, :362-364` | Spy on a `BankConnectionService` subclass; assert the call *happens* and is non-blocking. `:63` reads "identity verification still runs; it is non-blocking, not skipped" | **No** — the call still happens; the backend just does nothing. The spy never reaches the network |
| I5 | Readers of `identityVerified` / `identityMatchScores` / `identityMatch` in `Tithe/` or `TitheTests/` | — | **None exist.** `grep -rn "verifyAccountOwnership\|identityVerified\|identityMatch" Tithe TitheTests` returns only I1–I4 and code comments |

Link v3 and the Settings re-link, both converted 2026-09-19, were read in their
current state: the Settings re-link path (`SettingsView.swift`) goes through
`createRelinkToken` → `buildRelinkTokenRequest`, which never named identity.

---

## 3. The change

**(a) `identity` leaves every link-token request shape.**
`linkTokenRequest.js:33` becomes `required_if_supported_products: ["transactions"]`.
`products: ["auth"]` and `transactions: { days_requested: 30 }` are untouched.
The other two builders never named it; a new test pins all three.

**(b) `verifyAccountOwnership` stops calling Plaid.** The whole body becomes:

```js
if (!request.auth) {
  throw new HttpsError("unauthenticated", "Sign-in required");
}

return { success: true, performed: false, isMatch: null, scores: null };
```

Why that exact shape — traced from the caller, not assumed:

- `BankConnectionService.swift:351-355` treats a falsy `success` as failure and
  logs at **`.error`** level. A `{ success: false, error: "notPerformed" }`
  would put an error line in the log on **every source link**. `success: true`
  takes the quiet branch.
- `:359-362` special-cases `sandbox == true`. Reusing that key in Production
  would be a lie, so the proposal does not; `performed: false` is a new key the
  Swift decoder ignores.
- With `scores` and `isMatch` null, `:366-370` yields
  `IdentityMatchResult(isMatch: nil, nameScore: nil, emailScore: nil)` — which
  I1 discards. Nothing throws, nothing gates, nothing changes for the member.

**It writes nothing.** No `identityVerified`, no score, and no
`identityCheck: "not_performed"` marker either. The marker was considered and
rejected: no reader of those fields exists in `backend/`, `Tithe/` or
`TitheTests/` (§2 B15, I5), so a marker would be a write with no consumer, and
a per-link Firestore write for a fact the code already states. If a reader ever
appears — a counsel-pack attestation, say — the marker becomes justified and is
one line. **A dropped check is never recorded as a cleared one**, which is the
property the test pins.

**(c) The callable stays exported.** An installed build calls it on every source
link (I1). Removing the export would turn a harmless no-op into a client-visible
error on the first screen of the money path.

**Dead code deleted, inside the touched function only:** the Firebase Auth
profile read, the name split (`firstName`/`lastName` were computed and never
used even before this change — `index.js:482-483`), the plaidItem lookup, the
match request, the score extraction and threshold, both Firestore writes, the
sandbox fallback, the catch block. `newestPlaidItem` survives — three other call
sites (`index.js:210, 473→gone, 590`, i.e. `witnessCheck` and
`createRelinkToken`). `admin.auth()` survives — one other call site.

---

## 4. What this does **not** touch

- **Auth** — `products: ["auth"]` unchanged. Linking still works.
- **Transactions** — `required_if_supported_products`, `days_requested: 30`
  privacy floor, `additional_consented_products` consent variant: all unchanged.
- **The witness check** — `witnessCheck`, `witnessRule.js`, `transactionsSync.js`,
  the `consented_products` guard: untouched.
- **Token exchange** — `exchangePublicToken` logic unchanged (one comment
  corrected). `accountId` is still required and still warned about.
- **`backend/firestore.rules`** — unchanged (§2 B15).
- **Dwolla / StoreKit / settlement / consequence execution** — untouched.
- **Any iOS file** — zero.

---

## 5. Tests

TDD order, as run:

1. Inverted `__tests__/linkTokenRequest.test.js:33-36` and the callable
   assertion at `:199`; added a pin that **no** builder's serialized shape
   matches `/identity/i`. Added `__tests__/verifyAccountOwnership.test.js`
   (7 tests). Added `identityMatch` to `__tests__/mocks/plaid.js` so "Plaid
   Identity is never called" asserts against a real method rather than an
   undefined one.
2. **Red:** 6 failed, 106 passed.
3. Changed `linkTokenRequest.js` and `index.js`.
4. **Green:** **112 passed, 10 suites, 0 failed** (baseline 104).

The new suite asserts: `identityMatch` never called *and every Plaid method has
zero calls*; the exact `{ success: true, performed: false, isMatch: null,
scores: null }` result; `success: true` with no `error` and no `sandbox` key;
**no Firestore write** (a seeded user doc and plaidItem doc come back byte-equal);
the same answer for a member with no linked item; auth still required; the
export still present.

**Mutation verification** — each mutant applied, suite run, mutant reverted:

| Mutant | Result |
|---|---|
| `"identity"` restored to `required_if_supported_products` | 3 tests fail |
| `isMatch: true, performed: true` returned | 2 tests fail |
| `await plaidClient.identityMatch(...)` restored in the body | 1 test fails |

No iOS test was run (no simulator, no `xcodebuild` — other agents hold them).
None is needed: no Swift file changes, and the iOS spy at I4 never contacts the
backend.

---

## 6. Documents that become inaccurate if this converts

**None are edited by this proposal.** Listed for the founder and for counsel.

| File:line | The claim |
|---|---|
| `.planning/risk/COUNSEL-PACK/03-APP-REVIEW-NOTES.md:29` | Names what Plaid is used for including "account-ownership Identity Match" |
| `.planning/risk/COUNSEL-PACK/03-APP-REVIEW-NOTES.md:208` | Same, in the longer App Review narrative: "…account-ownership Identity Match, and a pre-transfer available-balance check" |
| `.planning/risk/COUNSEL-PACK/05-SELF-TRANSFER-TECHNICAL-SUMMARY.md:79` | "**Today's scopes:** account linking (Auth), account-ownership check (Identity Match…)" |
| `.planning/risk/COUNSEL-PACK/01-PRIVACY-POLICY-DRAFT.md:372-374` | Privacy policy draft, "Identity verification" bullet: "…using Plaid Identity Match to compare your name and email against bank records" |
| `.planning/risk/COUNSEL-PACK/01-PRIVACY-POLICY-DRAFT.md:414` | "Plaid also receives your name and email for identity verification (Plaid Identity Match)" |
| `Tithe/Utilities/CopyBank.swift:1672-1676` | Code comment recording the compliance pass's traced data path: "PlaidLinkView -> exchangePublicToken -> Identity Match -> plaidWebhook -> createDwollaFundingSource" |
| `Tithe/Screens/Redesign/Integration/LinkAccountsHandoff.swift:36` | Doc comment: "then (non-blocking on the result, a fraud signal not a gate) Plaid Identity Match verification" |
| `Tithe/Services/BankConnectionService.swift:320-334` | `// MARK: - Identity Verification`, and the doc comment "Verifies the authenticated user's identity … using Plaid Identity Match" |
| `TitheTests/LinkAccountsLiveBridgeTests.swift:63` | Assertion message "identity verification still runs" — the *call* still runs, the verification does not |

**No member-facing string is affected.** `grep -i` over `Tithe/Views/PrivacyPolicyView.swift`,
`Tithe/Views/TermsOfServiceView.swift`, `Tithe/Components/Redesign/TitheTermsSheet.swift`
and `Tithe/PrivacyInfo.xcprivacy` finds **no** occurrence of "identit". Every hit
above is a planning document or a code comment.

**Privacy label / data-collection disclosure.** Identity data from the bank
(legal name, and the address/email an Identity response carries) would **no
longer be collected at all** — Plaid never returns it because Tithe never asks.
This *narrows* what Tithe collects, so it cannot make a filed disclosure
under-inclusive; but the App Store privacy label, the published privacy policy,
and any Plaid-scope representation to counsel become **over-inclusive** — they
describe a collection that no longer happens. `Tithe/PrivacyInfo.xcprivacy` was
checked and names no identity type, so the manifest itself needs no edit.

---

## 7. Orphaned elsewhere — listed, not removed

- `__tests__/mocks/plaid.js:16` `identityGet` — mocked, called by nothing in
  `index.js`. **Already orphaned before this change**; left alone rather than
  widening the diff.
- `BankConnectionService.swift:369` logs
  `"Identity match: name=-1, email=-1, match=false"` at `.info` on every source
  link once this converts. Harmless (a debug log, and the values are honest
  nulls rendered as `-1`), but its wording will read as a *failed* match rather
  than an *absent* one. Fixing it is an iOS change and is **out of this
  proposal's scope** — raise it with the other comment corrections in §6.
- `test-pipeline.js` calls `createDwollaCustomer`, `initiateDwollaTransfer`,
  `getDwollaTransferStatus` — the Dwolla integration the repo records as removed
  (`firestore.rules:41-44`). The script is stale independently of this change.

---

## 8. Conversion steps (the founder's, not the agent's)

1. `git checkout redesign-2026-09` (or the lane head at the time) and
   `git apply .planning/proposals/2026-09-19-drop-plaid-identity.patch`.
   Verified to apply cleanly with `git apply --check` against a **clean checkout
   of `redesign-2026-09` @ `732f916`** (a throwaway worktree, since removed).
   Equivalently: merge `proposal/drop-plaid-identity`.
2. `cd backend/functions && npm ci && npm test` → expect **112 passing**.
3. Review §6 and decide what gets corrected, and when — especially whether
   counsel needs a note before the App Review submission.
4. **DEPLOY IS YOURS, at the 2026-09-26 cutover.** No agent deploys this.
   `firebase deploy --only functions` from `backend/functions`, then stamp
   `backend/functions/DEPLOYED.md` per the multi-session governance rule.
5. Nothing to do in the Plaid dashboard. Identity stays not-enabled — that is
   now the intended state, not a gap. (If Identity ever **is** wanted, this
   patch reverses cleanly; the pins are the only thing to re-invert.)

**Ordering note:** this patch must be deployed **before or with** the next
Production link. Between now and the deploy, the live backend still requests
`identity` from an account that does not carry it.

---

## 9. What the first production link on hardware must show

Run on a real device against the deployed Production backend, with a real bank:

1. **Plaid Link opens and completes.** The link token is created without a Plaid
   error — this is the whole point: the token no longer names a product the
   account lacks.
2. **Firebase logs for `createLinkToken`:** no Plaid error, no
   `INVALID_PRODUCT` / `PRODUCTS_NOT_SUPPORTED` / `invalid_request`.
3. **Firebase logs for `verifyAccountOwnership`:** the call arrives, returns, and
   emits **no error line**. No `[Tithe] Identity match…` log, because that line
   is gone.
4. **Device console (`TitheLog.bank`):** no `verifyAccountOwnership failed` and
   no `verifyAccountOwnership error`. One `.info` line reading
   `Identity match: name=-1, email=-1, match=false` is **expected** and is the
   stale wording noted in §7 — not a failure.
5. **Firestore:** `users/{uid}` gains **no** `identityVerified` and no
   `identityMatchScores`; `users/{uid}/plaidItems/{itemId}` gains **no**
   `identityMatch` / `identityMatchAt`. The doc carries `accessToken`, `itemId`,
   `createdAt`, `purpose`, `accountId` and nothing else new.
6. **Onboarding advances to the linked state** exactly as before. The witness
   path (`witnessCheck` → Transactions consent) is unaffected; verify a
   subsequent obligation still witnesses.
7. **Plaid dashboard:** the Auth counter increments; the Identity card stays
   un-enabled and unused.

---

## 10. Open risks and founder questions

1. **Did anything consume the identity signal for a decision? No — verified.**
   Searched `backend/functions/*.js`, `backend/firestore.rules`, `Tithe/`,
   `TitheTests/`. `identityVerified` / `identityMatchScores` / `identityMatch`
   have **no reader anywhere**: only the writes at `index.js:529-536`, the
   client-write deny-list at `firestore.rules:47`, and the discarded callable
   result at `LinkAccountsHandoff.swift:50`. No fraud gate, no KYC step, no
   settlement-eligibility check, no "verified" badge. The signal was written and
   never read. *(This is a stronger statement than FD-122 assumed; it does not
   soften §6 — the counsel pack still describes a check that will stop
   happening.)*
2. **Fraud posture, for the founder.** The check was non-blocking and unread, so
   dropping it removes no enforcement. What it removes is a *record* that could
   have been used later. If account-ownership assurance is wanted before launch,
   the alternative is enabling Identity + Identity Match on the dashboard and
   reverting this patch — a founder decision, not an engineering one.
3. **Counsel timing.** §6 lists five counsel-pack passages and a privacy-policy
   draft bullet that become inaccurate. Given the history this repo's method
   section cites (a claim asserted from a task title and forwarded to counsel as
   fact), the founder should decide whether counsel is told **before** the App
   Review submission, not after.
4. **Not verified, and deliberately so:** whether Plaid would have rejected the
   link token. No call to any Plaid environment was made. The proposal makes the
   question moot rather than answering it.
5. **`performed: false` is a new response key.** Harmless to today's Swift
   decoder, which reads only `success`, `sandbox`, `scores`, `isMatch`. Flagged
   because response-shape changes on the money path are exactly what this repo
   has been bitten by.
