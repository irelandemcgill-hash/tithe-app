# Moov Scoping Call — question sheet

**Status: prep document for a 20–30 min sales/solutions-engineering call. Zero commitment.**
Prepared 2026-07-06 per `DWOLLA-CONTINGENCY.md` §2.2. Posture: **Dwolla remains the primary
rail** — this call exists to make the fallback real instead of theoretical. Booking: moov.io
contact/sales form, or a warm intro if available. Ask for a **solutions engineer** on the call,
not just sales.

**One-paragraph context to give them up front:** consumer iOS app; the only money movement is
**me-to-me ACH** — a verified individual moving their own money from their own checking to their
own savings account. Small transfers ($5–$50 typical), low initial volume, bank accounts linked
and verified via Plaid. No customer-to-customer payments, no merchant acquiring, no funds held
by us. We have a complete, tested integration on another rail and are scoping alternatives.

---

## 1. The gating question (if this answer is wrong, the call is over)

- Does Moov's account model support **me-to-me**: ONE verified individual with TWO linked
  external bank accounts, initiating transfers between their own accounts?
- **Do funds transit a Moov wallet in between, or move account-to-account?** If a wallet is in
  the path: who holds those funds, for how long, and does that change the custody/regulatory
  posture vs. a pure pass-through? (Our entire compliance story is "no funds pooled, ever.")
- Any restrictions on same-owner transfers (frequency, amount, purpose coding)?

**Ask explicitly:** will you confirm me-to-me support for this pattern *in writing* after the
call? (Their docs don't advertise it the way Dwolla's do — marketing copy is not confirmation.)

## 2. Underwriting / approval timeline

- For this exact profile — consumer app, behavioral-commitment framing, small me-to-me ACH —
  what does underwriting look like and how long does it take? (Their docs say "most approvals
  instant, high-risk up to two business days" — ask what makes a profile "high-risk.")
- What documents/materials do they need from us to start?
- Can underwriting start **before** any integration work? (We want the approval clock and the
  build clock decoupled.)
- Anything about a stakes/consequence product that lands differently with their compliance team
  than a plain savings app? (Better to hear it now.)

## 3. Pricing (confirm the published numbers at our shape)

- Verified individual (KYC): **$2.50 + $0.50/mo** per person — confirm, and confirm what
  re-verification or failed-KYC attempts cost.
- ACH: **25¢ next-day / 40¢ same-day** per transfer — confirm; any returned-payment (R01/NSF)
  fees?
- The **$500/mo platform minimum**: does it flex for pre-revenue/early-stage? What usage counts
  toward it? When does it start — contract signing or first live transfer?

## 4. Integration mechanics

- **Plaid**: `moov` is a listed Plaid processor — confirm the exact flow (Plaid Link →
  processor token → Moov payment method) and whether re-linking is ever needed.
- Webhook/event model: shapes, retry policy, signature verification. (We're mapping from
  Dwolla's `topic`/`resourceId` model — what's the closest equivalent?)
- Self-serve sandbox: can we get keys today and how faithful is it to production behavior?
- Their honest estimate: for a team with a complete Dwolla integration (customer creation, KYC
  adjudication states, funding sources, transfers, webhooks), what's the typical port effort?

## 5. Compliance & data

- Whose license covers this activity — what exactly does Moov's coverage extend to us, and
  where do our independent obligations start? (Parallel to the question our counsel is
  answering for Dwolla.)
- Moov performs KYC directly: what PII do we transmit vs. what do they collect themselves?
  What do we get back (status only, or data we then have retention duties for)?
- End-user consent/ToS requirements: what must our users accept, where, and how is acceptance
  evidenced?

## 6. Decision rubric (ours, not theirs — fill in after the call)

**Green light for the ladder** (Moov becomes a real rung): written me-to-me confirmation ✚
account-to-account (or acceptably transient wallet) ✚ underwriting ≤ ~1 week for our profile ✚
costs within the pricing model above ✚ sandbox keys in hand.

**Red flags that end the evaluation:** funds parked in a wallet with Moov/us as holder ·
hedging on me-to-me ("technically possible but…") · underwriting that can't start pre-build ·
per-user KYC economics that break at small stakes.

**The ask at close:** written me-to-me confirmation + sandbox access + a named solutions
contact. Nothing else — no contract talk on call one.
