# The Witness, Slice 2 — consent and enablement: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development
> to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Obtain, record, and honestly describe the member's permission for Tithe to
witness their linked savings account — without reading a single transaction.

**Spec:** `.planning/specs/2026-08-16-witness-slice-2-consent-enablement.md` — read it
first, including §2's code-verified current state and §5's refusals.

**Clearance chain:** counsel cleared scope 2026-08-16 (`DECISION-2026-08-16-counsel-cleared.md`) ·
founder granted the lane the same day ("yes, kick off the Slice 2 lane"). Deploy is
**founder-run only**; this lane stages and tests, it never deploys.

**Branch discipline:** new branch `witness-slice-2` from the tip of `ui-ux-audit-polish`,
own worktree, **one writer**. The `set-terms` lane is owned by another session — do not
touch its files. Check liveness before writing (`git log -1 --format='%h %cd'` +
`git status`, twice, seconds apart).

---

## Standing context every implementer needs

- **This slice reads no transactions.** If you find yourself writing a call to
  `/transactions/sync` or `/transactions/refresh`, or touching the webhook handler,
  you have left scope — that is Slice 3.
- **Money-path hard gate:** the backend change here alters a Plaid request, which is
  money-adjacent. It is covered by the founder's lane grant above, but **deploy is not**:
  the lane ends with tested, staged code and a founder deploy step. Never run
  `firebase deploy`.
- **House verification standard:** TDD, test first, watch it fail *for the right
  reason*. Mutation-verify every pin, naming the mutant before applying it. Reverts by
  inverse edit only — `git checkout --`, `git reset --hard`, `git clean` are forbidden.
- **Backend harness:** jest, `npm test` in `backend/functions/`. `index.js` loads
  unmodified with every boundary mocked via `moduleNameMapper`; callables run as
  `fns.<name>.run({data, auth, rawRequest})`; Firestore is `admin.__fakeDb` with
  `db.__reset()` in `beforeEach`. Mirror `__tests__/disconnectGoogleCalendar.test.js`.
- **iOS hazards, both binding (repo history 2026-08-13):**
  1. **The silent green** — a test file absent from the target's Sources build phase
     compiles nothing while reporting success. Explicit `PBXBuildFile`/`PBXFileReference`
     entries; expect **4** pbxproj entries per added source file; at RED a *succeeding*
     build is the failure signal.
  2. **`TITHE_DD` as its own statement**, exported, never a command prefix.
- **Plaid mechanics to verify at implementation, then pin:** the exact update-mode
  request shape for adding a product to an existing Item (access_token + product
  request). Verify against current Plaid docs before writing Task 2's GREEN step; the
  tests pin **our request shape**, which is what we control. Do not cargo-cult this
  plan's sketch if the docs disagree — fix the plan visibly instead.
- Known flake, unrelated: `KeychainServiceTests` etc. fail on fresh simulators with
  OSStatus −34018 (task #47). Scope iOS runs with `-only-testing:`; report, don't chase.

---

## File structure (locked by this plan)

```
backend/functions/index.js                          ← MODIFY (Tasks 1, 2)
backend/functions/linkTokenRequest.js               ← NEW: pure request builders (Tasks 1, 2)
backend/functions/__tests__/linkTokenRequest.test.js ← NEW (Tasks 1, 2)
Tithe/Models/LinkedAccount.swift                    ← MODIFY: witnessConsentGranted (Task 3)
Tithe/Services/LinkedAccountStore.swift             ← MODIFY: consent recording (Task 3)
TitheTests/LinkedAccountConsentTests.swift          ← NEW (Task 3)
Tithe/Screens/Screen9B_LinkAccounts.swift           ← MODIFY: consent copy (Task 4, after signoff)
Tithe/Views/PlaidLinkView.swift                     ← MODIFY only if the SDK surface needs the new token variant (Task 4)
Tithe/PrivacyInfo.xcprivacy                         ← MODIFY (Task 5)
```

The pure-seam extraction (`linkTokenRequest.js`) follows the repo's own pattern
(`savingsEnabled(from:)`, `dwollaCustomerResult`): pull the request construction out of
the callable so every branch is table-testable without Plaid.

---

### Task 1 — the link token asks for the witness (backend)

**What:** extract `buildLinkTokenRequest(userId, env)` into `linkTokenRequest.js`;
`createLinkToken` consumes it. The request gains:

```js
required_if_supported_products: ["identity", "transactions"],
transactions: { days_requested: 30 },
```

`auth` stays in `products`. **Position 3.1 of the spec:** transactions is
required-if-supported so an unsupported institution still links and lands on
attestation — never in `products`, which would lock those members out entirely.

- [ ] **RED:** `linkTokenRequest.test.js` — pins, each with its mutant named first:
  - request includes `transactions` in `required_if_supported_products` and **not** in
    `products` *(mutant: move it to `products` — kills the unsupported-institution pin)*
  - `days_requested` is exactly 30 *(mutant: 90, the Plaid default — kills the
    privacy-floor pin; the copy says 30 because the request says 30)*
  - `auth` remains in `products` *(mutant: drop it — Link stops returning auth data)*
  - `redirect_uri` / `webhook` included only when the env vars are set *(existing
    behavior, index.js:137-146, preserved through the extraction)*
  - watch the suite fail because `linkTokenRequest.js` does not exist
- [ ] **GREEN:** write the builder; wire `createLinkToken` to it; `npm test` green.
- [ ] **Callable-level pin** (mirrors the gcal test): `createLinkToken.run` with a
      mocked `plaidClient.linkTokenCreate` asserts the wired request shape end-to-end
      and the unauthenticated rejection.
- [ ] **In passing (comment-only, no logic):** correct `index.js:157-160` — the "live
      money-movement path is Dwolla me-to-me" note. Truth: Dwolla deleted 2026-08-06
      (`7c93a00`); under Ruling H Tithe moves nothing; the witness verifies read-only.
- [ ] **Mutation pass:** apply each named mutant, watch its pin die, revert by inverse edit.

### Task 2 — the re-link token can ask an existing Item for the same consent (backend)

**What:** `buildRelinkTokenRequest` gains a variant that requests the Transactions
consent on an already-connected Item (spec §2: update-mode plumbing already exists for
`ITEM_LOGIN_REQUIRED`; this adds the product-consent reason). The user-doc mechanism
the webhook already uses (`plaidRelinkReason`, index.js:1595) gains the value
`"TRANSACTIONS_CONSENT"` — written **not by a webhook** but by the callable path the
client invokes when the member accepts the prompt (§6.1).

- [ ] **Verify first** (standing context): current Plaid update-mode + additional-product
      request shape against the live docs; correct this plan visibly if it differs.
- [ ] **RED:** pins for the new variant — access_token present · transactions requested ·
      `days_requested: 30` · the plain re-auth variant (`ITEM_LOGIN_REQUIRED`) unchanged
      *(mutant: collapse both variants into one — kills the unchanged-re-auth pin)*.
- [ ] **GREEN**, callable-level pin, mutation pass, as Task 1.

### Task 3 — consent is a recorded fact, not an inferred one (iOS)

**What:** `LinkedAccount` gains `witnessConsentGranted: Bool`; `LinkedAccountStore`
records it **only** from backend-reported item state (spec position 3.2). Every
account stored before this field exists decodes as `false` — which is true.

- [ ] **RED:** `LinkedAccountConsentTests.swift` —
  - an account stored **before this field existed** decodes with
    `witnessConsentGranted == false` *(mutant: default `true` — the lie that every
    existing member already consented; this is the pin that matters most)*
  - a granted account round-trips `true`
  - the store never flips the flag without a backend-sourced value *(shape: the
    recording API takes the backend payload, not a Bool the UI invents)*
  - **pbxproj discipline:** 4 entries for the new test file; RED's failure is a Swift
    compile error, not `Build input file cannot be found`; confirm the new test names
    appear in the run log.
- [ ] **GREEN**, mutation pass. No UI in this task.

### Task 4 — the consent moment (iOS, copy founder-gated)

**What:** the Link entry points present the four honest sentences (spec §4: read-only ·
one account · 30 days · match-and-discard) — new members at `Screen9B_LinkAccounts`,
existing members behind the §6.1 prompt.

**HARD STOP before this task — status as of 2026-08-16 (`DECISIONS-2026-08-16-witness-slice-2.md`):**
(1) prompt moment **RATIFIED: at the next obligation that needs witnessing**;
(2) copy **NOT approved — founder will revise; this task holds until the lines land.**
The draft that was declined, kept for reference:

> Tithe can see, never touch.
> One account — the savings destination you choose. Read-only, the last 30 days.
> Tithe looks for one thing: the transfer you said you'd make. It keeps no history.

- [ ] Founder has answered §6.1 and signed off copy (quote the grant in the commit).
- [ ] **RED → GREEN:** state-level tests for the prompt's gating (shows only for
      accounts with `witnessConsentGranted == false`; never re-prompts a granted
      account) — copy strings referenced from one place, not scattered.
- [ ] Voice check against §2.2/§2.3 avoid-list; no percentages, no failure language.

### Task 5 — the declarations stop lying (iOS + checklist)

**What:** `Tithe/PrivacyInfo.xcprivacy` gains the financial-info collected-data type
(linked, non-tracking, app-functionality purpose) — covering both the linked-account
metadata the app stores **today** and the transaction access consented to here. The ASC
nutrition-label checklist item (`PRE-SHIP-CHECKLIST.md:90`) gets the exact declaration
list it needs, staged for the founder's ASC pass.

- [ ] Add the collected-data entry; `plutil -lint` **plus** a manual diff against the
      declared-types list (the lint passes on well-formed omissions — repo lesson #2).
- [ ] Append the ASC-side declaration list to `PRE-SHIP-CHECKLIST.md:90`'s item.
- [ ] Cross-check against `deleteAccount` completeness (#62 is open — note in the
      closeout whether the new field rides the existing purge; `AppGroupPurge` sweeps
      `tithe.`-prefixed keys, and `witnessConsentGranted` lives inside `LinkedAccount`,
      which #42 already covers — verify, don't assume).

---

## Gate ritual (close of lane)

- [ ] Full iOS suite + backend suite; floor bump commit
      (`chore(gate): floor 1031 -> <new>`) computed from the test diff against the
      merge-base — never either side's literal (repo lesson #3).
- [ ] `merge(witness-slice-2): …` into `ui-ux-audit-polish` after review + closeout,
      matching the Slice 1 pattern (`6b1fdc3`).
- [ ] Update `.planning/.continue-here.md` (lane state) **and** `.planning/STATUS.md`
      (gate #1 slice count) in the same session — the two-file discipline.
- [ ] **Founder-run, not this lane:** `firebase deploy` + `DEPLOYED.md` stamp; the ASC
      App Privacy questionnaire pass.

## What this lane refuses to do

No transaction reads (Slice 3) · no settlement wiring (Slice 4) · no member-facing
witness states beyond the consent moment (Slice 5) · no deploy, ever · no copy in a
build without the founder's yes.
