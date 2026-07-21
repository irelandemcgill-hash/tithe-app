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
