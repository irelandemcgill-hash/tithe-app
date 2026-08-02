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
- **Moov — OUT (written confirmation from Moov, 2026-07-07).** Their reply: *"we do not support
  your use case. Me-to-Me at Moov is only allowed for banks funding an account or wallets
  approved by Visa for funding another wallet… No P2P/consumer wallet use cases (Moov currently
  supports business wallets only)."* Moov's "me-to-me" = funding a wallet (e.g. checking →
  Venmo), **not** moving between a consumer's two own external bank accounts. Definitive no for
  Tithe. (Was ranked #3 in the matrix below — the qualifying question correctly killed it.)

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

## PRIMARY ACTIVE PATH — NMI-via-Dwolla (2026-07-07)

**We are not shopping for a new rail. We are an already-integrated Dwolla customer, live in
sandbox, whose production approval stalled *because of* the NMI acquisition.** That makes the
NMI call the lowest-friction path to a live savings rail by far — zero new integration, no new
vendor risk, no Evolve exposure. Founder has requested a call with NMI.

- **NMI's own dev docs ([docs.nmi.com](https://docs.nmi.com/)) offer nothing usable** — pure
  card-payment gateway (Payment API, Query API, Customer Vault, card-present SDKs); zero ACH
  me-to-me / A2A / Dwolla content. The me-to-me capability stayed on the Dwolla API we're
  already built on.
- **Combined-platform page** ([dwolla-joins-nmi](https://www.dwolla.com/updates/dwolla-joins-nmi)):
  confirms existing customers/capabilities continue; **silent on new-customer onboarding,
  timeline, pricing** — the exact ambiguity the call must resolve.

**NMI call agenda (frame: "unstick the customer you already inherited"):**
1. Continuity — does the Dwolla API (verified customers, funding sources, me-to-me) continue
   unchanged under NMI, or will we migrate to a combined platform?
2. The ask — complete our production approval; the integration is done, we need a signature.
3. Timeline — realistic path to production go-live for an already-built customer (launch ~Aug 10).
4. Terms — pricing / onboarding / product changes post-acquisition to plan for.
5. Ownership — single point of contact going forward (Dwolla- or NMI-side).
6. In writing — the me-to-me qualifying question + brokerage-destination clearance.

## NMI call outcome (2026-07-09)

Founder took the call. **Rep was kind but had no in-the-moment solution** — she is not the
owner and couldn't approve or commit a timeline. She asked for a **follow-up email
summarizing the issue + what we need**, which she'll use to try to find and connect us with
the right internal person. Follow-up email drafted + sent by founder (already-integrated
posture, production-approval ask, me-to-me written-confirmation ask, named-contact ask;
savings-dark leverage deliberately withheld).

- **Read:** goodwill, no timeline. This confirms the acquisition-integration risk is real —
  even a live human at NMI can't yet route a small pre-launch account to an approver. It is
  a warm relay, not a decision. Do not treat it as progress toward a *date*.
- **Net:** NMI stays the strongest *eventual* path (product safe, now a human in the loop),
  but it is **no longer safe to assume it clears before Aug 10.** The email → internal-contact
  loop could take days to weeks during integration.
- **Consequence:** savings-dark is now the *expected* launch posture, not just the floor.
  Re-weight effort: (a) keep the NMI relay warm, (b) **activate the Astra backup now** (the
  last untested me-to-me candidate — a written YES from Astra would give a real alternative
  if NMI stays slow), (c) lock the savings-dark launch checklist so Aug 10 needs zero rail.

## Dwolla developer-support ticket (2026-07-14) — new channel, chase downgraded

Post-call relay went quiet: the follow-up email plus **two founder pushes in the week after
the call got no response.** Read: acquisition-integration freeze (sales/partnerships can't
route or commit during re-org), not a signal about Tithe. Response:

- **Filed a Dwolla developer-support ticket (2026-07-14, founder)** — the one untried channel.
  We are an *existing sandbox developer* with a complete integration, which support can see on
  the account; sales-frozen orgs usually keep support queues alive. Ask: current process +
  expected timeline for production/go-live approval post-acquisition; whether onboarding is
  paused (and until when); a partnerships contact accepting new applications. Even "paused
  until Q4" is actionable intelligence.
- **Chase downgraded to passive cadence:** one polite NMI nudge every two weeks — **next
  2026-07-27** — zero founder attention otherwise. Respond same-day if either channel surfaces
  a contact.
- **Leverage note:** post-Aug-10 we re-engage as a live app with paying members and a built
  integration — a materially stronger partner posture. September remains the realistic
  rail-activation window; the acquisition settling and our launch run on the same clock.
- Launch impact: **none.** Savings-dark unchanged as the base case.

## Qualifying notes fired — Sila + Astra (2026-07-15)

Founder ruling: savings going live matters enough to widen the funnel now rather than wait
out NMI's silence ("I really don't want to go live without it"). Both remaining candidates
got the written qualifying question the same day, via their own intake forms:

- **Sila — UN-PARKED, question fired 2026-07-15** (intake form: products = ACH + KYC only;
  bootstrapped answered truthfully; use-case note in the message field). Three written asks:
  (1) the me-to-me shape with Sila as regulated transfer agent, (2) **which sponsor bank a
  new program lands on — GBank availability specifically**, (3) agreement→production
  timeline + monthly minimums at launch volume. **Evolve remains disqualifying regardless
  of their answer** — the GBank condition from the Jul-8 deep-dive stands unchanged.
- **Astra — UN-DEFERRED, question fired 2026-07-15** (astrafi.com/demo intake). The one
  written ask: platform-initiated transfers between a single user's own linked accounts,
  Astra as the regulated party, platform never in the flow of funds. Plus timeline +
  minimums if yes.

**Response clocks:** if either is silent by **2026-07-22**, one nudge each; silent by
**2026-07-29**, treat as a pass and note it here. Timeline honesty (set with the founder
Jul-14): even a written YES this week does not make savings live *by* Aug 10 — new-vendor
onboarding + integration + money-path testing doesn't compress into 26 days — but it
plausibly makes savings live *in August*, well ahead of waiting out NMI. Launch posture
(savings-dark) unchanged.

## Board state (2026-07-07, updated 2026-07-15)

- **NMI-via-Dwolla — strongest EVENTUAL path; relay unanswered, chase downgraded (2026-07-14).**
  95% built; blocker is a signature. Post-call relay + two pushes unanswered (acquisition
  freeze). Now: developer-support ticket filed 2026-07-14 (untried channel), biweekly nudge
  cadence (next 2026-07-27), full re-engage post-launch with live-app leverage. **Do not
  assume it clears before Aug 10 — or in August at all.**
- **Sila — question FIRED 2026-07-15 (un-parked); Evolve still disqualifying.** Deep-dive
  stands: sponsored by **Evolve Bank & Trust** (Synapse 5-month freeze, June-2024 Fed
  cease-and-desist, 2024 breach, CEO FBI-arrested Oct 2025). Viable ONLY on **GBank**
  (their Feb-2025 second sponsor) — the written question asks exactly this. Also
  capital-light (no raise since Jul 2021); minimums asked up front for the same reason.
- **Moov — OUT** (written no, 2026-07-07). **Plaid Transfer — OUT** (docs-verified).
- **Astra — question FIRED 2026-07-15 (un-deferred).** Was the last untested me-to-me
  candidate (ranked #4, least transparency); their original core product was self-transfers
  between a user's own accounts, which is exactly our shape. A written YES is the strongest
  possible outcome of this round.
- **Savings-dark — the guaranteed Aug 10 floor** regardless of any vendor outcome.

**Signal:** 2 of 4 alternatives now definitively eliminated on the *same* me-to-me question.
True external→external same-owner me-to-me (provider as MT, platform takes no custody) is
**rare** — most providers only fund wallets (Moov) or move to/from the platform (Plaid, Stripe).
This *reinforces* that Dwolla was the right architectural choice and that our already-built
integration is the asset. The NMI call is now the critical path.

## Open items (updated 2026-07-14)

- [x] **NMI call** — done 2026-07-09; goodwill, no timeline; follow-up email sent, rep relaying internally.
- [x] **NMI relay follow-through** — email + two pushes unanswered by 2026-07-14 → chase
      downgraded to **biweekly nudge (next 2026-07-27)**; respond same-day if a contact surfaces.
- [x] **Dwolla developer-support ticket** — filed 2026-07-14 (production-approval path/timeline
      post-acquisition). Await response; log the answer here.
- [ ] **Lock the savings-dark launch checklist** (Fable, by Jul 20) — Aug 10 must need zero rail (base case).
- [x] Astra qualifying note — **FIRED 2026-07-15** (founder un-deferred given NMI silence).
      Nudge if silent by 2026-07-22; treat as a pass by 2026-07-29.
- [x] Sila written questions — **FIRED 2026-07-15** (me-to-me shape, GBank availability,
      timeline + minimums). Evolve stays disqualifying. Same clocks: nudge 07-22, pass 07-29.
- [ ] Get the Plaid-partner me-to-me list from the AM; cross-reference against this table.
- [ ] Counsel: which rails keep Tithe out of money-transmitter status — **in counsel's hands
      as of the 2026-07-14 pack send (Q1/Q2)**; custody-posture question (Dwolla "Balance
      interim stop") rides the same pack.

## Dwolla responds — terms received (2026-07-21)

Jared (Dwolla, via Sindi) replied in writing after five weeks of channel silence.
**The terms, verbatim class:**
- Pricing "generally begins around **$5,000 per month**" (platform fee + minimum usage commitment)
- Risk review requires **three months of business bank statements showing ~$100,000 ending balances**
- **Reserve account required** before go-live (amount set in underwriting)
- Timeline: 3–4 weeks initial-to-production; risk review 5–7 business days once docs complete
- Asked for: expected ACH txns/month at launch + 6–12-month scaling projection

**Assessment (recommended posture, founder decision pending):** enterprise-floor terms —
de-facto disqualifying at launch stage. The $5k/mo minimum is ~$60k/yr, roughly the
subscription revenue of ~750 annual members, against launch ACH volume measured in
hundreds of $10–$100 me-to-me transfers/month (the product succeeds when money does NOT
move). Fee would plausibly exceed volume moved. The statements/reserve profile targets
funded, at-volume platforms.

**Status change: Dwolla → PRICED OUT AT STAGE (revisit at scale).** No longer the
long-term primary by default; the primary slot is open to whichever backup clears.
**Activation path now runs through Sila / Astra** (founder-nudged 2026-07-21; treat-as-pass
2026-07-29). Useful residue: Jared's letter previews the underwriting shape (statements,
reserve, volume forecast) the backups will rhyme with in milder form — fold into the
vendor-qualification checklist. Recommended reply: honest volumes + "is there an entry
tier below $5k/mo?" + warm close; no call before the Jul 22 demo clears.

**2026-07-21 (later):** Founder replied to Jared same-day — honest launch volumes,
direct startup-tier question, call proposed Thu/Fri. Awaiting response. In parallel,
the verified self-transfer concept (FUTURE-PATH-SELF-TRANSFER.md) is under
payments-eng feasibility analysis — if ratified, no vendor sits on the critical
path and this funnel becomes the someday auto-transfer upgrade.

## Plaid AM contacted — start-date push requested (2026-07-21)

Founder emailed the Plaid account manager (sent 2026-07-21). Three things, all framed
around the Dwolla disruption as the no-fault cause:
1. **Named Dwolla explicitly** — NMI acquisition (May 2026) froze production onboarding,
   then returned enterprise-floor terms ($5k/mo) unfit for a launching consumer app.
2. **Product-mix change flagged** — re-architected to member-executed self-transfer
   verified via Plaid (no third-party ACH originator); requests enabling **Transactions
   for new Link sessions** alongside current Auth/Balance/Identity.
3. **The ask** — move the Plaid **commitment start date** to align with the actual
   money-movement go-live (delayed by Dwolla from the Aug launch to later this fall),
   since the Plaid-heavy feature won't be live on day one. App still launches on schedule;
   commitment should reflect real usage. Awaiting AM reply; call offered this week.

Rationale strength: the account is *adding* Plaid product (Transactions), not churning —
a growing account asking timing grace, not a discount. Treat a start-date "yes" as bonus;
fallback is Plaid billing running a few weeks ahead of savings activation (annoyance, not
a launch threat — app ships regardless). Ties to Decision #24 (self-transfer build) and
FUTURE-PATH-SELF-TRANSFER.md.

## Plaid Transactions product application SUBMITTED (2026-08-02)

Filed via the Plaid dashboard's "Add products" flow (Transactions, $0.30/connected
account/month). Use case category: **Other** — none of the eight "Financial Management"
options (budgeting, tax prep, rewards, investment advice, SMB bookkeeping/invoicing/expense)
describe a verify-then-unlock consequence mechanism, and "Rewards" was the nearest-sounding
false match (built for partner loyalty/cashback programs, not app-blocking).

Description submitted, verbatim:

> Tithe is a focus app: members shield a set of apps for a chosen block of time and commit a
> dollar amount that redirects if they break the block early. One redirect destination is
> the member's own savings account, funded by a transfer the member initiates themselves in
> their own banking app — Tithe never originates, holds, or instructs any transfer at any
> institution. We request Transactions to verify, read-only and after the fact, that a
> self-initiated transfer of the expected amount occurred between the member's own linked
> checking and savings accounts within a short window. We do not provide budgeting advice,
> categorize or aggregate spending, or use transaction data for anything beyond this
> single-event match.

Deliberately the same framing already sent to the Plaid AM (2026-07-21 email) and queued for
counsel's Q26 — one description across all three audiences, so nothing to reconcile later.
Per the MSA §1.7 (Compliance Reviews), this description is now the contractually permitted
use case; drift from it is groundable for suspension without notice.

**Status: awaiting Plaid's review decision.** Not yet reflected in pricing/billing — the
$0.30/account/month line item starts once approved and Transactions is actually requested on
new Link sessions, which per Decision #24 rides the self-transfer build, not this submission
by itself.
