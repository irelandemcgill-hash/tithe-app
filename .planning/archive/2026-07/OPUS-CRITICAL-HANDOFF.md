# Tithe — Session Overview & Verified Handoff
**2026-07-06 · founder-readable · review/coordination session (Opus)**

---

## ⚠️ CORRECTION (2026-07-06, later same day) — supersedes the alarm below

**An earlier version of this doc said "DO NOT DEPLOY — HIGH money bug — 35-file uncommitted money pile." That verdict was correct *for the snapshot it saw* (mid-batch, ~2 hours earlier) and is now STALE. Verified against the committed code, here is the truth:**

1. **The HIGH settlement-idempotency bug is FIXED — server-side, which is stronger than the client-side fix the review proposed.** `backend/functions/index.js:925-929` salts the Dwolla Idempotency-Key with the count of prior *terminal* transfers for the session (`…-r${priorTerminalCount}`), so a retry after a dead transfer is never deduped onto it. Shipped in `876810c` ("terminal-retry idempotency-key salt (R2); both adversarial reviews converge; founder-approved"). The duplicate-session short-circuit (`:702-728`) and the R3 non-empty-authorization gate (`fec69f4`) are likewise committed.
2. **There is no uncommitted money pile.** All Swift/backend code — including the money changes — is **committed and pushed**. The only uncommitted files are 28 docs / design mockups / marketing drafts (zero code).
3. **The suite is green: 417 tests, 0 failures, 4 skipped** (`TEST SUCCEEDED`, verified this session).

**This is the Engineering Method working as intended** — "code is truth, documents are claims." My own prior claim hardened into a false alarm; the shipping code refuted it. The correction is logged here rather than silently edited so the reconciliation is visible.

*The three items below (bug #2, ACH returns, audit-trail completeness) are real but were always MED / counsel-queued — never deploy blockers. They remain accurately described.*

---

## 1. The money rail — verified against committed code

The batch ran its own adversarial passes (R1/R2/R3), which **converged with** the independent `tithe-payments-eng` review. Net state, each traced to file:line:

| Item | Status | Evidence |
|---|---|---|
| **Droppable debit on settle-retry (was HIGH #1)** | **FIXED** | Server salts Idempotency-Key by prior-terminal count — `index.js:925-929`; dup-session short-circuit `:702-728` |
| **Lost-response double-debit** | **Guarded** | Same-session live-transfer returns existing, no new POST — `:720-733` |
| **Debit on absent authorization (R3)** | **FIXED** | Non-empty `authorizationText` required both layers — `SettlementService.swift:194-197`, `index.js` gate; commit `fec69f4` |
| **correlationId rejection (R1)** | **Fail-safe** | Retry without correlationId on rejection, same key — `index.js:964-976` |
| **Location-null orphan (was MED/HIGH #2)** | **Documented-deliberate** | 2xx-without-Location → success+null id, slot stays consumed, client `.owed`+polling reconcile — `:1000-1010`. Residual "no audit row for a malformed 2xx" is an extreme Dwolla-edge case, **counsel-queued**, not a blocker |
| **ACH returns/R-codes (MED #3)** | **Counsel-queued** | Only `_completed/_failed/_cancelled` mapped; reversals to polling — `:1963` |
| **Server-side money tests (MED #4)** | **Partial** | No formal jest suite, but `e2e-money-path.js` + `test-pipeline.js` now exist; iOS suite covers the settlement seam |
| **Velocity boundary burst (LOW #5)** | **Documented** | ~2× across a clock hour; own-account, bounded — `:740` |

**Deploy remains a founder action** (the method's hard rule) and the founder has been running it ("deploy recorded", `56a3d05`). Counsel review (~Jul 13) covers #2/#3.

---

## 2. What this session did (verified, safe)

- **Re-verified the entire money rail against the committed code** (not the stale doc) — traced idempotency, dup-session, authorization, Location-null, returns, velocity to file:line. Confirmed the batch's R1/R2/R3 fixes are real and correct.
- **Ran the full suite: 417/0/4-skipped green.** (Executed, not read — the method's "run the thing.")
- **Corrected this doc's false alarm** (above) so the founder does not halt a safe deploy on stale information.
- **Independent adversarial money review** earlier (`tithe-payments-eng`) — its findings converged with the batch's own and are all now fixed or counsel-queued.
- Prior committed work: Engineering Method → `CLAUDE.md` (`c69a8aa`), build-number reconcile (`cd2cd8d`), `/health` 8.8/10 baseline.

---

## 3. Design-token "gap" — reframed (belongs to the design-system formalization, not autonomous churn)

`/health` flagged ~17 sites: 10 `.custom(AppFont.blackFace, size:)` hero call sites + 7 `Color(hex:)` in wash components. **On inspection these are not clear violations to sweep:**
- The 10 font sites use a **token** (`AppFont.blackFace`), not a raw string, at bespoke per-hero sizes — and `AppDesignSystem.swift:128-130` **documents this as intentional** ("also referenced directly by per-screen hero/numeral call sites").
- The 7 colors are **gradient stops** in `TemperatureWash` / `TitheSuedeBackground` — atomic design primitives, and those files are owned by the **active suede design-system formalization plan** (`zippy-petting-falcon`).

Autonomously migrating them would pre-empt the designer's formalization with my naming and mis-tokenize gradient atoms — churn, not improvement. **Flagged for the formalization plan + designer; deliberately not touched.**

---

## 4. What genuinely remains (honest — none blocked on me)

| Item | Owner | Note |
|---|---|---|
| Backend deploy cadence | Founder | Method hard-rule; founder already deploying |
| Counsel Q1/Q2 (~Jul 13) — audit-trail #2, ACH returns #3 | Real counsel | Documented + queued; not blockers |
| Formal server-side money test suite (#4) | Eng (supervised) | Upgrade the e2e scripts to a real harness |
| Design-system formalization + token/color hygiene | Designer + suede plan | Section 3 — flagged, not churned |
| App Store upload | Founder | Apple auth |
| Dwolla production approval (#92), Daniel's Clarity/Profile + watch icon | External | Unchanged |
| 28 uncommitted docs/mockups/drafts | Founder | Non-code; left for founder to commit/triage |

---

## 5. Where things stand

- **Money rail:** hardened (R1/R2/R3), committed, pushed, green. Deploy is the founder's.
- **Suite:** 417 tests, 0 failures. **Branch:** `fdf93e9`, fully pushed, working tree = docs only.
- **Live to testers:** build 10 (2.0). A new build can be archived from HEAD when the founder is ready — no money-code blocker stands in the way now.

*Bottom line, corrected: the launch branch is in good shape. The money rail was hardened and verified, the suite is green, and the earlier "do not deploy" alarm was stale — refuted by the code itself. What's left is counsel review, the design-system formalization, and the normal external gates — none of it blocked on this session.*
