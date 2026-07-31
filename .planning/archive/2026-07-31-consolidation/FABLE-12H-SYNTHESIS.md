# FABLE 12-Hour Run — Synthesis + Handoff
*2026-07-06 · branch `ui-ux-audit-polish` · nine local commits, zero pushes, zero deploys · suite 345 → **383 tests, 0 failures** at every gate*

## The run in one paragraph
Four tracks ran in parallel: the app got measurably closer to launch-grade (a real member-facing label bug fixed, money-rail test coverage started, dynamic-type/error-state/a11y/perf fixes across 12 files), the brand world got its first complete set of launch artifacts (landing page, four essays, booklet, App Store pack, emails, 30-day grid), two new consequence-era engines and two staged product layers landed test-covered without touching a live surface, and the founder's two biggest external risks (Dwolla, counsel) each got a decision-ready pack. Every founder-gated line was respected — the money-adjacent fixes the scan wanted are staged as ready-to-apply diffs, not applied.

## Commits (local only — pushing is yours)
| Commit | Track | Contents |
|---|---|---|
| `7d4ad79` | C | Destination-naming layer + predictive-friction v1 (12 tests) |
| `021c971` | C | Annual Account + time-restitution engines (13 tests) |
| `0ea7fe4` | D | Dwolla contingency, pricing scenarios, counsel pack ×5, 5-week runbook |
| `fc13d32` | B | Essays ×4, booklet, App Store pack, emails, 30-day grid, landing page |
| `c0e0f9a` | — | Track-C notes + Watch implementation brief |
| `4316004` | A | Method-label bug fix + DonationService/LiveActivity tests (14) |
| `518be25` | A | Hardening batch: CTAs, habit save gating, sign-out, widget a11y, perf |
| *(pending)* | — | Hardening report, QA runbook, this synthesis, landing README |

## Per-track deliverables

**A — Launch hardening.** The scan found the codebase's remaining gap surface "genuinely narrow" after June's audit; Reduce Motion swept clean. Fixed: the **method-label bug** (every member's commitment card said "to savings" regardless of method — frozen rawValues vs short-string matching), 3 clipping CTAs, 5 optimistic-save paths, the swallowed sign-out throw, widget VoiceOver, formatter/snapshot perf. First tests on `DonationService` (9) + the stake line (5). → `.planning/LAUNCH-HARDENING-REPORT.md`, `.planning/DEVICE-QA-RUNBOOK.md`.

**B — The brand world.** `.planning/brand/`: a browser-verified, all-AA, zero-dependency landing page (app never shown); four Realness Renaissance essays; the 28-page numbered booklet draft; the App Store listing (100-char keyword field verified, subtitle candidates counted) + ASO teardown; six founding-member emails; the 30-day grid (lamb ×6, arrival as an open door).

**C — New surfaces (all staged, nothing wired).** Destination naming (storage + composition, exact-fallback behavior — no greenlight note exists, so no live wiring); predictive friction (context break-risk bands, describes-never-acts); the Annual Account engine + typeset prototype; time restitution as consequence currency #4 proof (zero regulatory surface). → `.planning/NEW-SURFACES-NOTES.md`.

**D — Risk & compliance.** Dwolla contingency ladder (escalate + scope **Moov** today; hold the rest, reasons cited); pricing scenarios (hold $9.99/$79.99, grandfather machinery as standing option, counterargument stated); the counsel pack (assembled privacy draft, compliance matrix, review notes, **22 numbered questions**) which also found real code-vs-policy conflicts; the day-by-day 5-week runbook with your decision dates. → `.planning/risk/`, `.planning/gtm/`.

## Open decisions for Ireland (batched, priority order)

> **Resolved 2026-07-06 (founder confirmations, executed same day):**
> - ~~#1 Money-adjacent fix batch~~ — **Approved & applied** (commit 4c58109), suite-gated.
> - ~~#5 App Store name~~ — **LOCKED: "Tithe: Own Your Attention"** (founder's pick, 25 chars, = the trademark phrase). Subtitle recommendation stands for later sign-off. LISTING.md updated (ad4b466).
> - ~~#6 Destination naming~~ — **Wired, display-only** (exit fork, ledger, dashboard focus card, Live Activity; future-path only, compliance fallbacks verbatim) (4c58109).
> - ~~#7 Watch shell~~ — **Built**: TitheWatch target created, embedded, wrist ready/held views live over WatchConnectivity; phone remains sole authority (2a78da0).
> - Bank test seams — **Approved & added**: 12 BankConnectionService tests via pure KYC-mapping extraction, zero logic change (ad4b466).
> - Push — **Approved & done**: branch pushed through 2a78da0.

Still open:
1. **The Jul 25 / Jul 28 / Jul 31 runbook decision dates** — especially the Dwolla branch (charity+fitness-only vs slip) and the charity-rail doc conflict (Every.org vs Dwolla) the runbook flagged; needs a pre-decision memo confirming which rail charity actually rides.
2. **Moov scoping call + Dwolla escalation** — the contingency memo's "start today at zero cost" ladder.
3. **Counsel pack** — hand `.planning/risk/COUNSEL-PACK/` to counsel on return; Q1 (money-transmitter posture) and Q2 (deletion-vs-retention conflict, both directions) gate the most.
4. **Remaining brand sign-offs:** subtitle + the description's money paragraph (legal); essays' closing product lines; the grid's Aug 28 caption; booklet page count; landing-page copy + waitlist provider + Neue Haas web license.
5. **deleteAccount purge conflicts** — eng-ready the day counsel answers Q2; deliberately untouched until then.

## Recommended next cut (if the next session starts cold)
1. Device-QA runbook pass on hardware (yours — the charity Safari hand-off and Live Activity legs especially; add a paired-Watch leg: begin-from-wrist + countdown mirror).
2. On counsel's answers: publish the privacy policy → unblock Google OAuth (the runbook's week-2 chain).
3. On Daniel's handoff: Clarity wiring (engines + trigger-apps data are already waiting).
4. Watch follow-ons when wanted: complication, watch app icon asset, shared platform-neutral color tokens (WatchPalette is hex-mirrored for now).

## Constraint attestation
Zero money-path logic changes (the label fix is display parsing; the fork/ledger fixes are HELD). Zero pushes, deploys, schema migrations, new targets, new dependencies, frozen-enum edits. No Daniel surface touched (SilverCard fix explicitly deferred for that reason). Every code batch build- and suite-verified; counts reported per batch. Restraint filter applied throughout — the OUT lists live in the research docs and NEW-SURFACES-NOTES.
