# Future Path — Verified Self-Transfer (decision brief)

**Origin:** founder, 2026-07-21, same-day as Dwolla's enterprise-floor terms.
**Question:** can the Future (savings/brokerage) consequence run WITHOUT Tithe
originating ACH — the member moves their own money, Tithe verifies via Plaid?
**Short answer:** yes. It reuses the built Plaid layer, deletes the rail-vendor
dependency, and is arguably stronger product than auto-ACH. Launch unaffected.

---

## The model

Break a session on the Future path → consequence moment shows the amount and the
member's own linked accounts → "Open your bank" (bank app URL scheme when
installed; instructions otherwise) → member transfers $X checking→savings
themselves → member attests in Tithe → **apps unlock immediately** → Plaid
verifies the transfer within ~48h against the linked accounts.

- Verified → ledger entry settles (existing ledger).
- Not verified in window → the transfer sits **unsettled** (existing unsettled
  ledger + standing line). Persistent non-settlement gates new session starts —
  the app notices; it does not police. No shame copy; standing framing.

## Why attest-then-verify (not hard-lock-until-verified)

Plaid posting lag: pending txns in hours, postings up to 1–2 days, same-bank
internal transfers sometimes ambiguous in the feed. A hard verification gate
punishes compliant members for their bank's posting speed. Attest-then-verify
keeps the unlock immediate (matches fitness earn-back's feel) and moves
enforcement to standing — brand-correct and fair.

## What it eliminates

- ACH origination by Tithe: no processor, no $5k/mo floors, no reserve, no
  underwriting, no member KYC flow, no Nacha origination posture, no written
  debit-authorization machinery (P1-1 class dissolves for this path).
- The rail funnel (Dwolla/Sila/Astra/NMI) → downgraded from critical path to
  OPTIONAL future upgrade (auto-transfer convenience at scale; possibly
  brokerage destinations).

## What it requires

1. **Verification engine (server, read-only):** match expected transfer
   (amount ± tolerance, window, account pair) against Plaid transactions /
   balance deltas on the linked accounts; JWS-verified Plaid webhooks already
   in production (SEC C3). Design review: tithe-payments-eng.
2. **Product decisions (founder):** tolerance window (48h?), partial/mismatched
   amounts, escalation shape for persistent non-settlement (session gating vs
   membership standing), brokerage handling (Plaid investments coverage varies —
   possibly savings-only for self-transfer V1).
3. **Counsel check (append to open pack as Q26):** confirm the
   no-money-transmission read when Tithe never initiates/custodies/instructs an
   institution — only the member acts; and confirm transfer-as-unlock-condition
   raises nothing new given the accepted fitness earn-back precedent.
4. **Copy (CMO):** consequence-moment instructions, attestation language,
   unsettled/standing states. Voice: "your money never touches us; you move it;
   the app witnesses it."
5. **UX (product-designer):** the redirect surface (member's linked-accounts
   profile as the consequence destination), bank-app handoff, attestation
   control with non-gesture a11y path.

## Honest costs

- Follow-through < auto-ACH's 100%. Some members won't complete transfers;
  standing + session gating is the mitigation. Measure post-launch.
- Verification edge cases (same-bank internals, slow posts) need grace-first
  handling — assume good faith, surface persistent mismatch only.
- Higher friction at the consequence moment — which is aligned: the friction IS
  the product ("deliberate friction, chosen on purpose").

## Recommendation

- **Launch (Aug 1/10): unchanged — savings-dark.** No new scope in demo/RC week.
- **Activation path: verified self-transfer replaces "wait for a vendor."**
  Target: spec + counsel answer this week; build behind the same kill-switch;
  activate savings in the weeks after launch with zero vendor dependency.
- **Vendor funnel: keep warm, deprioritized.** Jared reply probes a startup
  tier; Sila/Astra clocks run to Jul 29 as insurance and as the someday
  auto-transfer upgrade. No vendor is on the critical path anymore if this
  brief is ratified.

**Draft counsel Q26 (ready to send with/after their current answers):**
> "We are considering changing the savings consequence from Tithe-originated
> ACH (via a processor) to member-executed transfers: at the consequence
> moment, the member moves $10–$100 between their OWN checking and savings
> accounts at their own institution(s), using their own banking access. Tithe
> never initiates, transmits, custodies, or instructs any institution — it
> only verifies after the fact that the transfer occurred, via read-only Plaid
> data the member consented to. App functionality (ending the block session)
> unlocks on the member's attestation, with later verification affecting
> account standing. (a) Does this remove money-transmission/Nacha-origination
> concerns entirely? (b) Does conditioning app-unlock on the member's own
> attested transfer raise any consumer-protection issue beyond the
> HealthKit-verified fitness unlock you have already reviewed? (c) Any
> disclosure language you would require at the consequence moment?"

---

# THE PLAN (v2 — grounded by payments-eng analysis, 2026-07-21)

**Analysis verdict (file:line evidence in the payments-eng report):** both the source
checking and destination savings are FULL Plaid Items with independent read access —
both sides of a member's self-transfer are observable today. Balance-delta verification
needs zero consent changes; Transactions-grade (high-confidence) verification is a
products-array change with an EMPTY re-consent population (production Plaid never
activated — no production Items exist). The existing ledger absorbs attest-then-verify
with no new outcome vocabulary (transferStatus is a free string; settle/revert/
outstanding machinery reused verbatim). Build-cost centers: matcher ambiguity handling
+ consequence-moment UX — not rails.

## Phases

**P0 — Decisions & checks (this week, parallel to RC; no code):**
founder decision packet below · Q26 to counsel (numbering vs the 25-question pack
confirmed) · verify current Plaid docs for products/consent/Transactions pricing
(analysis flagged its Plaid-platform claims as knowledge-dated, must re-verify) ·
launch posture unchanged (savings-dark).

**P1 — Backend, deployed dark (Jul 28–Aug 8; kill-switch-gated, zero launch risk):**
`expectedTransfers` collection + rules (client-write-denied, transfers posture) ·
`registerExpectedTransfer` callable (auth, bounds incl. server-side $10 floor,
per-session dedupe, kill-switch) · balance-delta matcher (scheduled; baseline balance
snapshot at registration; idempotent one-transaction-one-obligation markers;
terminal-status regression guard) · `getVerificationStatus` callable ·
**Plaid products flip for new links (+ TRANSACTIONS webhook branch + transactions
matcher) — sequenced BEFORE production cutover so the re-consent population stays
empty** · emulator/e2e coverage.

**P2 — iOS (first post-launch update; product-designer flow first):**
consequence-moment surface: member's linked accounts + open-bank handoff + attestation
control (non-gesture a11y path) · new attestation consent type (recordConsent
extension) · ConsequenceService `.future` rewire + reconciliation-loop swap +
SettlementService.settleSavings swap · the required needsRelink UI surface
(promoted from dormant flag to verification-integrity requirement) · `unverifiable`
state distinct from `unsettled` (bank-hiccup ≠ non-compliance) · Screen9B ACH-POA
removed/reworded for self-transfer members (a debit authorization for a debit Tithe
never makes is wrong copy) · Screen9A KYC removed from this path (data minimization;
SSN handling → zero).

**P3 — Verify & activate (mid-late August):**
sandbox e2e loop → Plaid-only production cutover → kill-switch flip = savings LIVE
with no vendor on the critical path.

## Founder decision packet (defaults recommended; veto anything)

| # | Decision | Recommended default |
|---|---|---|
| 1 | Tolerance & windows | Exact amount (±$1 grace); attest window 48h; verification grace 5 business days before standing is touched |
| 2 | Evidence standard | Destination credit alone suffices (the money reached their savings — that IS the consequence) |
| 3 | Partial/mismatched amounts | `mismatch` state, surfaced in ledger, never auto-punished |
| 4 | Escalation | V1 = standing display only (existing unsettled surfaces); session gating ships V1.5 after real-member data |
| 5 | **Plaid Transactions enablement** | **YES for all new links** — high-confidence verification; per-item monthly cost trivial vs any rail; REQUIRES privacy-policy + App Store data-declaration updates (counsel routed) — **needs your yes (cost + privacy posture)** |
| 6 | Reversal re-scan | V2 |
| 7 | Brokerage | V2 (Plaid Investments = separate evaluation; positioning copy stays "savings or brokerage" per Decision #15 — verification ships savings-first) |
| 8 | **KYC + ACH-POA in onboarding** | **Strip from the member-facing path now** (self-transfer needs neither; Dwolla machinery stays dormant server-side for the someday auto-ACH upgrade) — **needs your yes (onboarding flow change)** |
| 9 | Docs (PAYMENTS-NOTES, PRODUCTION-CUTOVER) | Follow ratification |

**The three that need you:** ratify the plan overall · #5 · #8. Everything else
proceeds on the defaults unless vetoed.

---

# FLOW OF RECORD — consequence moment (2026-07-21 working session)

Decided with the founder walking the flow (artifact: self-transfer-flow). These are rulings; the schema is built against them.

1. **Gating: Option C, pure — "attest with teeth," no escape.** The friction is the
   ERRAND, not the wait. Apps do not return until the member has done the transfer; the
   only two paths at the consequence moment are DO IT or STAY IN THE SESSION. Nothing
   unlocks on a promise ("I'll do it later" rejected). Hard verification-gate rejected as
   unfair to bank posting lag (jails the compliant member); pure attest-then-unlock
   (Option B) rejected as too soft (a lie-able button). C keeps the founder's hard-gate
   instinct (you must physically go) while respecting posting lag (verify after; standing
   enforces).

2. **Step 3/4: Plaid is data + verify, NOT navigation.** Plaid cannot open a bank's
   transfer screen (its only transfer-originating product = Plaid Transfer, platform-
   originated ACH, excluded). Hand-off = best-effort iOS universal-link "Open [Bank]"
   keyed off Plaid's institution_id, a small maintained map of major consumer banks +
   App Store fallback. Lands on the bank HOME screen, not a pre-filled transfer. The
   written instruction (amount, from ••mask → to ••mask, copy button) is the source of
   truth beneath the button. Imperfection is aligned — a seamless pre-filled transfer
   would rebuild the silent auto-ACH we're escaping.

3. **Screen sequence (pure C):** pause (EXISTS, unchanged) → instruction (rate + route +
   Open-bank; attestation slider DISARMED) → the errand → RETURN arms the slider ("I
   moved it" + teeth: "if it doesn't arrive, it stays on your ledger") → unlocked ("we'll
   confirm it landed"). THE ARMING RULE is the heart: the slider is inert until the member
   taps Open-bank / Copy-details — no hand-off, no unlock; you cannot slide back in from
   the couch. Draft copy in the artifact; CMO pass pending.

4. **No-detectable-errand edge (web-only / uninstalled bank): NO screenshot upload.**
   Rejected — forgeable (faster to fake than to transfer; waves through the exact person
   it should catch); redundant (Plaid verifies the real movement for these members
   regardless — the gap is only arming ceremony, the lowest-stakes part); and a financial-
   PII liability (storing bank-account images) directly against the data-minimization win
   (no KYC/SSN) that made self-transfer attractive. Resolution: these members fall to the
   same backstop as everyone — attest, unlock, Plaid verifies, standing catches a no-show
   — with an OPTIONAL zero-data dwell ritual for ceremony. If ever revisited, screenshots
   route to counsel first (collection / retention / App Store declarations).

## Still open before schema
- **Sub-decision (deferrable):** WHEN standing gates new sessions (threshold). Rec: V1
  display-only; add gating after real-member behavior. Net-new logic — nothing gates
  sessions today.
- **The two plan-packet yeses that gate the build (need founder):**
  - **#5 Plaid Transactions ON for new links** — high-confidence verification; per-item
    monthly cost trivial vs any rail; BUT a privacy-posture expansion → privacy policy +
    App Store data declarations + counsel. Rec: YES.
  - **#8 Strip KYC + ACH-POA from the member path** — self-transfer needs neither; SSN
    handling → zero; Dwolla machinery stays dormant server-side for the someday auto-ACH
    upgrade. Rec: YES.

---

# FLOW v2 (founder-authored, 2026-07-22) — supersedes the v1 arming mechanic

The founder reworked the consequence mechanics; SELF-TRANSFER-DESIGNER-BRIEF.md v2 is
now the flow of record. What changed from v1:

- **Arming is a backgrounding CLOCK, not a tap.** No confirmation control on the
  instruction screen at all. Leaving Tithe starts a silent threshold (20s,
  server-configurable). Early return → same screen, uncommented. Return past
  threshold → attestation. Deep-link and copy-details paths run on IDENTICAL rules
  (the v1 tap-to-arm treated the deep-link tap as evidence; it was gameable from the
  couch and unequal across bank types — the clock prices the errand for everyone).
- **Attestation = RECALL ENTRY + terminal slide.** Amount not displayed; member enters
  it from memory (number pad, whole dollars, no symbol/autofill); must match to
  unlock; one miss → reveal, never trap. Slide stays the only "this is done" gesture.
- **Standing V1 locked: display + presence, NO gate** — ledger, dashboard line, and a
  standing line on the pre-session shield (within Apple's shield template). Gating is
  V1.1 against real settlement data. Unsettled/mismatch surface on next open or
  pre-session — never cold push.
- **Reversals:** watch inside the existing verification window only; log internally;
  nothing member-facing. Structural defense = different-institution destination marked
  "recommended" at setup (annual-plan pattern; same-institution allowed).
- **Ledger elevated to first-class surface** — the consequence accrues to the member.
- **Copy:** "Your redirect" label; destination noun always dynamic (savings OR
  brokerage — Decision #15 honored). CMO pass pending via CopyBank.

**Engineering correction applied to the founder's draft (v2 §4):** the draft claimed a
"time-boxed shield exemption for the linked institution's app." IMPOSSIBLE as written —
shields are opaque ApplicationTokens (ShieldEnforcementService.swift:47); tokens cannot
be derived from bundle IDs nor inspected, so we cannot find the bank inside the blocked
set. Implementable variants — RESOLVED 2026-07-22: (a) chosen with (c) as built-in fallback (Decision #26):
  (a) RECOMMENDED — member-assisted: optional one-time "point at your bank app" picker
      at destination setup mints the bank's token; subtract it from the shield set only
      while an errand is open. Smallest honest scope; adds one small setup surface.
  (b) Time-boxed FULL shield drop during an open errand. No design surface; briefly
      unshields everything (teeth soften for the errand window; needs a re-shield
      timeout for the never-returns case).
  (c) Accept rarity + web fallback: Open [Bank] falls back to the bank's website when
      the app is shielded/absent. Zero new surface; weakest hand-off.

New engineering items from v2: backgrounding-clock state machine + server-config
threshold · recall-match unlock (+ reveal-on-miss) · shield standing line (App Group →
shield subtitle) · reversal watch (log-only) · destination-recommendation setup pill ·
shield-during-errand: setup-time bank-app picker token + errand-window exemption, web fallback for skippers (Decision #26). Threshold tuning: founder, post-TestFlight.
