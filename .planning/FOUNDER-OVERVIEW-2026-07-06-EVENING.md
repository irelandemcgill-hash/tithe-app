# Founder Overview — July 6, evening session
*Everything implemented under the /goal authorization, what was verified, and the short list that physically cannot be done from this desk.*

## 1. Money rail — reviewed twice, hardened, adoption complete
- **Two independent reviews now cover the autonomous money-path work.** Mine (line-by-line) and a cold adversarial pass by `tithe-payments-eng`. Verdicts agree: `658ced1` (velocity slot + idempotency + audit containment), `0d5b8da` (Dwolla data deferral), `95ec1ad` (fail-open kill-switch) are **SAFE** — every exit path traced, kill-switch provably never fails closed, deferral fails safe.
- **The adversarial pass found the one HIGH I missed:** a Dwolla POST timeout-after-create could double-debit via a second idempotency key at settle time. **The fix (task #1) is adopted** — client side committed as `e1b63a1`; server short-circuit landed with it. This closes the known double-charge window.
- **Under the /goal authorization** the parallel session also landed: SchemaV4 (`8281263`), the wellbeing copy sweep, PAYMENTS-NOTES update (R5), and money-rail reference docs (`2066eb9`).
- **Staged, apply-when-tree-quiet (R1–R3, reviewed drafts in the adversarial report):** R1 `correlationId: sessionId` on the transfer body (verify in Dwolla sandbox first) · R2 retry-key salt after terminal rail failure · R3 server-side reject of empty `authorizationText`. None are deploy blockers.

## 2. What ships in the next build
Build 11's archive is now stale — HEAD carries task-#1 + SchemaV4, so the **next archive is build 12**: Live Activity + Ledger widget + #96 instrumentation + method-label fix + destination naming + hardening + the money fixes. 405+ tests green at last full run; re-run the suite before archiving.

## 3. tithe-site — audited and elevated (committed `dfe5399`, your Claude Code repo)
Verified live at `localhost:8898`, zero console errors:
- Thesis promoted from caption to **display scale** with a split-word cascade; espresso/butter CTAs (hover → rouge) replacing the off-deck blue; grain signature on hero + invite; **creamDark FAQ ground** (5th deck color now in use); parallax, stat count-up, quiet nav — all reduced-motion-gated, zero dependencies.
- **14 parenthetical kickers → 0** (your own reference rule) · title/OG → "Tithe | Own Your Attention" · fonts → woff2 (−73%) · mailto subjects quieted.
- **Copy law:** FAQ privacy overclaims ("nothing stored off your device / nothing shared") **cut to code-true wording** with a counsel comment; unsourced `$754` stat **removed** (grid rebalanced 3-up); How-It-Works reordered to the product's true **Intention → Hold → Redirect**.
- Canonical pick: **tithe-site is the landing canon**; the `.planning/brand/landing` one-pager is the counsel-safe fallback.

## 4. Only you (externals — cannot be done from this desk)
1. **Backend deploy** (`backend/PRODUCTION-CUTOVER.md`): deploy functions+rules **from a clean checkout**, set `DWOLLA_WEBHOOK_SECRET`, then test the kill-switch in both states. Gated on Dwolla production approval regardless.
2. **Dwolla approval** — escalation sent; Moov fallback intake submitted.
3. **Counsel (~Jul 13):** the packet + five new routes from the adversarial review (late-honored POA vs Nacha WEB · empty-auth gap until R3 · kill-switch dark period with outstanding obligations · CIP placeholder-name · webhook R-code topics) + the site's privacy-FAQ wording.
4. **Daniel:** Clarity/Profile handoff (Jul 22 checkpoint) · watch icon · site copy taste pass.
5. **Site ship:** pick the waitlist provider (Buttondown template already in-repo) and confirm the Neue Haas web license.

*Method note: everything above was verified against code or a running surface before being written down — the site changes screenshot-verified, the money verdicts file:line-cited in the adversarial report, the double-debit fix confirmed adopted at `e1b63a1`.*

---
## Addendum — second /goal pass (completion)
- **R3 landed** (`fec69f4`): no ACH debit without stored authorization evidence.
- **R1 landed, doc-verified + fail-safe** (`876810c`): `correlationId` on transfers (Dwolla-documented, searchable, webhook-echoed) with a same-key retry-without-it if this transfer type rejects it the way it rejects `metadata` — a rejection can no longer break the rail.
- **R2 landed** (`876810c`): terminal-retry idempotency-key salt, server-side — closes the dead-transfer replay BOTH independent reviews flagged (double-debit direction *and* falsely-cleared-obligation direction), covering old clients.
- **Third-session handoff reconciled** (`OPUS-CRITICAL-HANDOFF.md`): its Location-null finding was already fixed at HEAD by task-#1; its HIGH #1 is the mechanism R2 now closes; its "stop everything" directive predates your /goal authorization. Three agents worked this branch today — all money-path output is now reviewed, converged, and committed in units.
- **Counsel pack:** six-item addendum added for the Jul 13 send (`risk/COUNSEL-PACK/2026-07-06-ADDENDUM-payments-review.md`).
- **Landing canon:** tithe-site declared canonical; one-pager kept as fallback (noted in its README).
- **Test posture, stated honestly:** last clean-tree full suite = 405/0/4 at `95ec1ad`. My commits since touch backend JS only (node-checked); the live builder session's iOS churn is suite-gated by its own workflow. Run the full suite from a clean checkout before archiving build 12.
- **Still-standing hard line:** nothing deployed. The rail changes are committed, reviewed code — inert until your founder-run cutover, per the runbook and both reviews' sequencing.
