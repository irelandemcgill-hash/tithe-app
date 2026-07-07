# Me-to-me ACH rail bake-off — Tithe

> Durable record of the savings-rail vendor diligence. Companion to `DECISIONS-2026-07-07.md` #9.
> **Pre-legal research on public docs — not a substitute for counsel review before go-live.**
> Every capability below is *asserted from public docs / marketing* until a vendor confirms it
> **in writing**; treat unconfirmed rows as unverified.

## The one qualifying question (fire at every candidate, in writing)

> *"Do you support same-owner, account-to-account (me-to-me) ACH — debiting a consumer's
> external checking and crediting that same consumer's external savings/brokerage — where
> **you** are the money transmitter of record and my platform never takes custody of the funds?
> Please confirm in writing."*

A written YES qualifies a rail. Anything softer is a soft no. **This is the filter that
correctly excluded Plaid Transfer** (see below).

## Permanently excluded

- **Plaid Transfer — OUT (verified 2026-07-07).** Plaid's own docs: *"Plaid Transfer does not
  support peer to peer transfers or transfers between two accounts held by the same person."*
  ([Creating transfers](https://plaid.com/docs/transfer/creating-transfers/)). Git history
  confirms the old Plaid `transferCreate` was a `type:"debit"` stub, never a me-to-me rail —
  which is exactly why the team built Plaid(link) + Dwolla(move) in June.

## Candidate comparison (founder diligence, publicly-sourced, July 2026)

Legend: ✓✓ confirmed + best-in-class · ✓ confirmed · ~ partial / needs verification · ! risk flag

| Criterion | Astra | Sila | **Dwolla** | Moov |
|---|---|---|---|---|
| Me-to-me ACH named in docs | ✓ Accelerated ACH guide | ✓ checking→savings | ✓✓ dedicated guide + code | ~ A2A yes, no me-to-me guide |
| Regulated entity confirmed | ~ Cross River is; Astra's own MTL unclear | ✓ ToS: Evolve Bank | ✓✓ agent of Veridian CU + KeyBank (FDIC) | ✓ ToS §1.3 FI partners transmit |
| Zero platform custody | ~ FBO settlement acct for fast rails | ✓ ToS supports non-custodial | ✓✓ funds held by Veridian/KeyBank, not Dwolla | ✓ FI partners hold in Holding Account §4.1 |
| Sponsor bank health | ✓ Cross River — well-capitalized, FDIC | ~ **Evolve — 2024 Fed enforcement; verify current** | ✓✓ Veridian + KeyBank; removed Evolve Oct 2025 | ✓ Veridian + SouthState (FDIC) |
| Consumer onboarding / KYC | ✓ multi-point + ownership | ✓ SSN; Plaid/MX linking | ✓✓ SSN/DOB/addr; full verified-customer flow | ✓ KYC/KYB + OFAC built in |
| Brokerage as destination | ~ not explicit; ext bank accts | ~ not explicit; ext bank ACH | ~ savings confirmed; **brokerage needs sales confirmation** | ! **ToS bars investment advisory / securities brokers** |
| Speed to integrate | ~ API-first; less consumer guidance | ✓ sandbox; JS/Py/Ruby/PHP SDKs | ✓✓ full sandbox, 5-lang examples, drop-in | ✓ strong docs; OSS SDKs |
| Key risk flag | ! Astra's own MTL status unconfirmed publicly | ! Evolve regulatory history; confirm active sponsors | ~ me-to-me routes through Dwolla Balance (wallet) as interim stop | ! ToS bars securities-broker use; brokerage ACH needs written approval |
| **Founder grade** | B | B+ | **A** | B |

**Ranking (full scope = savings + investments):** 1) Dwolla — most explicit me-to-me docs,
cleanest bank partners, no Evolve exposure. 2) Sila — best ToS language, but **verify current
sponsor bank** before trusting. 3) Moov — clean tech/ToS, but brokerage use case needs written
clearance. 4) Astra — solid ACH automation, least regulatory transparency for this use case.

**Conductor notes to weight against the ranking:**
- **Descope investments → savings-only at launch.** Brokerage-as-destination is `~`/`!` for
  *all four*. Savings-only shrinks the clearance problem to the one thing Dwolla explicitly
  confirms, and drops the thorniest legal item (#69/#70).
- **Ranking is destination-dependent.** For savings-only, Sila's Evolve risk outweighs its ToS
  polish → Moov may edge above Sila.
- **Dwolla's "Balance/wallet interim stop" is a `~`, not an `!`, for Tithe** — it's *Dwolla's*
  wallet, not Tithe's, so Tithe still takes no custody. Confirm before it enters a legal packet.

## The NMI acquisition (the reason this is now active, not theoretical)

**NMI acquired Dwolla — announced 2026-05-19** — *for* Dwolla's A2A/me-to-me infrastructure
(NMI CEO's stated rationale). Dwolla CEO → NMI COO; ~60 staff + 400 customers migrate.
- **Product:** safe — the me-to-me capability is the crown jewel of the deal.
- **Risk:** onboarding a small pre-launch account during early integration gets deprioritized;
  Dwolla sales are unreachable because of it. **Aug 10 cannot depend on Dwolla onboarding.**
- **Response:** savings-dark locked for launch (Decision #9); qualify a live backup now via the
  Plaid-partner me-to-me list (Plaid-partner = lower friction, already integrated).

## Open items

- [ ] Get the Plaid-partner me-to-me list from the AM; cross-reference against this table.
- [ ] Fire the qualifying question (in writing) at the top 1–2 candidates + re-fire at Dwolla/NMI.
- [ ] Verify Sila's **current** sponsor bank (Evolve status) — decides its rank.
- [ ] Confirm Dwolla "Balance interim stop" custody posture before the counsel packet.
- [ ] Counsel: which rails keep Tithe out of money-transmitter status (with Q1/Q2).
