# Tithe Full Audit — 2026-07-31

**Branch:** `audit-2026-07-31` (off `ui-ux-audit-polish` @ `c02b9f6` — the current, pushed HEAD; auditing `main` would audit stale code). Nothing merges to main from this branch without founder sign-off.
**Checkpoint protocol:** each of the five areas completes, posts a summary, and stops for explicit go-ahead. This file accumulates as areas are approved.
**Relation to `TITHE_AUDIT_REPORT.md`:** that is a prior pass dated 2026-07-02 (baseline `09c1594`, 340 tests). This audit is against today's tree (554 tests). The old report is history; where they disagree, this one is current.

| Area | Status |
|---|---|
| 1 — Fund-transfer verification (proposal only) | ✅ Complete — below |
| 2 — Redirect path cross-contamination | ⏸ Awaiting go-ahead |
| 3 — UI/UX vs. brand standard | ⏸ Awaiting go-ahead |
| 4 — Dead code / crash-risk / Firebase rules | ⏸ Awaiting go-ahead |
| 5 — Release readiness | ⏸ Awaiting go-ahead |

---

## Area 1 — Fund-transfer verification (Plaid-based replacement for Dwolla)

> ⚖️ **This is a written design proposal only. Nothing in this section is implemented, and
> nothing in it is legal clearance. It requires fintech attorney review before any part of
> this ships.** Tithe's money-transmission licensing status is unresolved and remains a
> known legal blocker.

### 1.1 Ground truth — what exists today (all verified in-tree this session)

- **Dwolla is retired in practice, not in code.** `BankConnectionService.createDwollaCustomer`
  (`Tithe/Services/BankConnectionService.swift:393-444`) has **zero call sites** — its intended
  caller (Screen 9A KYC) was deleted. Even flipping the server kill-switch would leave every
  link attempt failing with `dwollaCustomerNotFound` (`backend/functions/index.js:576-578`).
  The Dwolla callables remain deployed-dark behind `isSavingsEnabled()` which **fails closed**
  in the repo (`index.js:48-67`) — ⚠ whether that fail-closed version is *deployed to
  production* is unverified (task #113, founder-gated; `DEPLOYED.md` has no stamp after
  2026-07-09 for functions).
- **The design direction is already ratified**, not open: `.planning/FUTURE-PATH-SELF-TRANSFER.md`
  (Decisions #23–#27, flow-of-record v2 authored by the founder 2026-07-22) and
  `.planning/SELF-TRANSFER-DESIGNER-BRIEF.md` v2. This proposal *synthesizes and
  live-verifies* that direction; it does not compete with it. Counsel question **Q26** is
  drafted in that doc and pending.
- **Plaid integration state:** production link tokens request `products: ["auth"]` +
  `required_if_supported_products: ["identity"]` (`backend/functions/index.js:139-140`).
  Transactions is not enabled. Because production Plaid was never activated, there are **no
  production Items** — enabling Transactions for new links has an empty re-consent
  population (verified claim from the ratified plan, consistent with the code).
- **Nothing of the verification engine is built.** No `expectedTransfers` collection, no
  `registerExpectedTransfer`/`getVerificationStatus` callables, no attestation code in the
  iOS target (greps clean, this session).
- **Reusable machinery already in production:** JWS-verified Plaid webhooks
  (`index.js:2235-2281`), the local consequence ledger with `.owed`/settle/revert semantics
  (`ConsequenceStore`, `SettlementService`), and `recordConsent` server-side consent records.

### 1.2 Proposed architecture (the ratified model, stated precisely)

**One sentence:** the member moves their own money between their own accounts using their
own bank; Tithe never initiates, holds, routes, or instructs — it *witnesses* the transfer
afterward through read-only data the member consented to share.

**Flow (v2, flow of record):**

1. **Obligation created.** Member on the Future path breaks a session →
   `ConsequenceRecord(outcome: .owed)` locally + `registerExpectedTransfer` (new callable)
   writes an expectation server-side: amount, source/destination account pair, window,
   baseline balance snapshot. Client-write-denied Firestore collection, same posture as
   `transfers`.
2. **The errand.** Consequence screen shows the amount and the member's own linked accounts,
   with best-effort "Open [Bank]" (universal link keyed off Plaid `institution_id`; written
   instructions with copy-button as source of truth beneath). Deliberately lands on the bank's
   home screen — a pre-filled transfer would rebuild the silent auto-ACH this design escapes.
3. **Arming = a backgrounding clock, not a tap.** Leaving Tithe starts a silent
   server-configurable threshold (~20s). Return past threshold → attestation is armed.
   Deep-link and copy-details paths run identical rules.
4. **Self-confirmation, concretely — two components:**
   - **(a) Recall-entry attestation:** the member enters the amount *from memory* (no amount
     displayed, no autofill); must match to unlock; one miss → reveal, never trap. Then the
     terminal slide gesture. This is a deliberate act with teeth ("if it doesn't arrive, it
     stays on your ledger"), recorded via the existing `recordConsent` machinery as a new
     consent type — timestamped, server-side, IP-stamped.
   - **(b) Read-only verification:** a scheduled matcher compares the expectation against
     Plaid data on the member's own linked accounts — Transactions-grade matching (amount ±$1,
     window, account pair, direction) where enabled; balance-delta fallback otherwise.
     Verified → the existing ledger settles the record. Not verified in window → the record
     sits **unsettled** in the existing ledger surfaces. V1 standing is display-only; session
     gating is V1.1 against real member data.
5. **Unlock is immediate on attestation** (attest-then-verify). A hard verification gate was
   explicitly rejected: bank posting lag (pending in hours, postings 1–2 days, same-bank
   internals sometimes ambiguous) would jail compliant members for their bank's speed.
6. **Reversals:** watched inside the verification window only, logged internally, nothing
   member-facing in V1. Structural defense: different-institution destination marked
   "recommended" at setup.
7. **Shield-during-errand** (Decision #26): optional one-time "point at your bank app" picker
   at setup mints the bank's opaque `ApplicationToken`; it is subtracted from the shield set
   only while an errand is open, with web fallback. (Bundle-ID-based exemption is impossible —
   shields are opaque tokens, `ShieldEnforcementService.swift:47`.)

**Build phasing** (from the ratified plan; unchanged): P1 backend deployed dark behind the
same kill-switch → P2 iOS in the first post-launch update → P3 sandbox e2e → production
cutover → kill-switch flip. Launch (Aug 10) ships savings-dark regardless.

### 1.3 Plaid product selection

| Product | Role | Status |
|---|---|---|
| **Auth + Identity** | Account linking, ownership match | Already live (`index.js:139-140`, `verifyAccountOwnership`) |
| **Transactions** | Primary verification signal (read-only) | To enable for new links — products-array change, empty re-consent population; consent recorded at link per Plaid's Data Transparency Messaging |
| **Balance** | Fallback matcher (balance-delta), pre-errand display | Available on existing Items |
| **Transfer** | ❌ **Excluded, deliberately.** Plaid's docs are explicit that the Plaid customer **is the originator** of transfers it requests — using it would make Tithe the ACH originator, re-creating the exact flow-of-funds posture (and the processor/underwriting/Nacha stack) this design exists to eliminate. | Never |

Plaid connections are read-only by default; Transactions writes nothing to member accounts.
[UNVERIFIED — pricing] Per-Item Transactions pricing was asserted "trivial vs any rail" in
the ratified plan; current pricing was not re-verified this session and should be confirmed
before the P1 build (the plan itself flags this).

### 1.4 How comparable products confirm transfers — and why Tithe's posture differs

- **Wise** holds state money-transmitter licenses in nearly every state, and operates
  through partner Community Federal Savings Bank where not directly licensed — because it
  *receives customer funds and pays them out*. Notably, Wise entered a **multi-state consent
  order in 2025** — evidence that even fully licensed players draw coordinated state
  scrutiny. Its mechanism is not available to Tithe without that licensing stack.
- **Acorns** moves money into custody through its own regulated stack (broker-dealer +
  partner bank custody) [UNVERIFIED — exact custody chain not confirmed from primary
  sources this session]. Same conclusion: its confirmation mechanism sits inside licenses
  Tithe does not hold.
- **Commitment-device incumbents (stickK, Beeminder)** solve it by *being the payee*: they
  charge the user's card as a merchant and forward stakes onward. That is merchant
  acquiring, not money transmission — but it means the company takes the money, which
  Tithe's product thesis categorically forbids ("the money never goes to Tithe").
- **The genuinely comparable posture is PFM apps** (read-only budgeting/tracking tools):
  they observe user-initiated transactions via aggregators and never touch funds. No
  money-transmitter licensing applies to pure observation. Tithe's model is PFM-posture
  observation **plus** an app-behavior consequence keyed to what is observed — the delta
  that only counsel can bless (Q26).

**No national license exists** — money transmission is licensed state-by-state (~50
applications, bonds, net-worth requirements), which is why "get licensed" is not a viable
alternative for a pre-launch company and why the no-custody design is the correct
architecture *if* counsel confirms the read below.

### 1.5 Where legal risk still sits (the honest list)

1. **Federal (FinCEN/BSA):** money transmission requires **both** "acceptance" of funds
   *and* "transmission" (31 CFR 1010.100(ff)(5)). Tithe accepts nothing and transmits
   nothing — a strong textual argument of non-applicability. **Argument, not clearance.**
2. **State layer:** definitions vary; some states reach "facilitating" or advertising
   transmission. A 50-state read is counsel's job. **This is the core of Q26(a).**
3. **Conditioning app functionality on a member's own financial transfer** is novel.
   Precedent in-product: the HealthKit-verified fitness unlock, already counsel-reviewed.
   Whether transfer-as-unlock-condition raises consumer-protection issues beyond that
   precedent is **Q26(b)**. Copy discipline is load-bearing: Tithe must never say "we
   transfer/move your money" — voice of record: *"your money never touches us; you move it;
   the app witnesses it."* (UDAP exposure lives in sloppy copy.)
4. **Plaid's own permission layer — NEW FLAG, not in the ratified plan:** Plaid's Developer
   Policy requires clients to access end-user data only for **"the use case reviewed and
   permitted by Plaid in writing."** Using Transactions data to verify consequence transfers
   and affect account standing is a specific use case that should be **confirmed with Plaid
   in writing** before P1 ships — alongside the express-consent requirements (clear and
   conspicuous, categories + purposes specified, revocation path). 🚩 Add to the P0
   checklist next to the pricing re-verification.
5. **Privacy surface expansion:** enabling Transactions expands collected data → privacy
   policy + App Store data declarations must update first (already counsel-routed as
   decision #5's condition; note the live privacy policy independently carries two known
   false claims — task #103 — fix together, not separately).
6. **Reg E posture [UNVERIFIED — attorney question, not researched to conclusion]:**
   since Tithe initiates no EFTs, error-resolution obligations should sit with the member's
   banks — but attestation UI must never mimic transfer-authorization language, or it
   invites the argument that Tithe "authorized" something.
7. **Residual Dwolla machinery:** consents, POA text, and KYC strings still in the tree are
   wrong-copy hazards for self-transfer members (a debit authorization for a debit Tithe
   never makes). The ratified plan already schedules their removal (P2, decision #8);
   Areas 2–4 of this audit will inventory the surfaces.

### 1.6 Area 1 log

**Fixed:** nothing — by design. This area is proposal-only; no code was written or changed.

**Flagged:**
- 🚩 **Requires fintech attorney review before any part of this ships** — the whole design;
  concretely Q26(a)/(b)/(c) as drafted in `FUTURE-PATH-SELF-TRANSFER.md:82-95`, still unsent
  pending the overdue counsel batch (STATUS.md gate #2, 🔴).
- 🚩 **Plaid written use-case permission** for verification-gating via Transactions data —
  new item, add to P0 (§1.5.4).
- 🚩 **Transactions pricing re-verification** before P1 (§1.3, flagged by the plan itself).
- 🚩 **Production deploy state of the fail-closed kill-switch unverified** (task #113) —
  prerequisite hygiene for *any* rail work.
- 🚩 **Q26 not yet sent** — it rides the counsel channel that is 8+ days overdue; escalation
  is already the top item in STATUS.md's do-next.

**Sources (live-verified this session):**
[Plaid Transfer docs — originator definition](https://plaid.com/docs/transfer/) ·
[Plaid Transfer glossary](https://plaid.com/docs/transfer/glossary/) ·
[31 CFR 1010.100 (eCFR)](https://www.ecfr.gov/current/title-31/subtitle-B/chapter-X/part-1010/subpart-A/section-1010.100) ·
[FinCEN CVC guidance FIN-2019-G001 (acceptance + transmission framework)](https://www.fincen.gov/system/files/2019-05/FinCEN%20Guidance%20CVC%20FINAL%20508.pdf) ·
[Wise US — how customer funds are protected / partner bank](https://wise.com/help/articles/5toCJQjm9MkTs8bEKSm30O/how-our-us-entity-wise-us-inc-protects-customer-funds) ·
[Wise multi-state consent order (CA DFPI, 2025)](https://dfpi.ca.gov/wp-content/uploads/2025/07/Consent-Order-Wise-US-Inc.-Multi-State.pdf) ·
[Plaid Developer Policy — written use-case permission](https://plaid.com/developer-policy/) ·
[Plaid Data Transparency Messaging — Transactions consent scope](https://plaid.com/docs/link/data-transparency-messaging-migration-guide/)

---

*Areas 2–5 pending checkpoint go-ahead.*
