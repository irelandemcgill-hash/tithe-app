# Dwolla Contingency — Alternative Rails for Me-to-Me Consumer ACH

> **Correction appended 2026-08-13 — wholly historical, kept for its rail comparison.**
> The contingency this document plans for happened: Dwolla was removed on 2026-08-06
> (`7c93a00`, founder ruling). Its claim that the design is "small dollar, capped,
> rate-limited" with a "server-enforced `MAX_TRANSFER_AMOUNT = 100`" describes controls
> that no longer exist — that constant went with the integration, and **no server
> surface enforces an amount ceiling today**. The client cap is $200
> (`TitheAmountPolicy`, ruling F2a). The rail comparison below is still useful input for
> the self-transfer path (D1); the enforcement claims are not.

*Prepared 2026-07-06. Advisory only — this document does not authorize any rail switch, any
account application, or any money movement. It is a decision aid for the founder. All external
pricing/timeline claims below were checked via web search on 2026-07-06 and are cited inline;
where a source could not be independently verified, it is marked **LOW CONFIDENCE**.*

---

## 0. The problem, stated precisely

Dwolla production approval is stuck. Per `.planning/DWOLLA-PRODUCTION-CHECKLIST.md`, the
application was intended to keep a July 1 soft-launch date alive; today is 2026-07-06 and launch
target is **Aug 10**, which means we are already past the date the checklist was built around and
the external approval has not landed. This document exists to answer one question: **if Dwolla
does not clear in time, what is Plan B, and how much of it can we de-risk in parallel, starting
today, without committing to a rail switch?**

The exact use case that any alternative must serve (from `backend/functions/index.js` and
`backend/functions/PAYMENTS-NOTES.md`, not a generic "ACH support" claim):

1. **Consumer, not business.** The Dwolla Customer created in `createDwollaCustomer` is
   `type: "personal"` (verified) or `type: "unverified"` — never a business entity.
2. **Me-to-me, not P2P.** The `.future` (savings) consequence moves money from **the same
   person's** checking account to **the same person's** savings account. `initiateDwollaTransfer`
   takes no counterparty — both `_links.source` and `_links.destination` funding sources belong to
   the calling `uid`.
3. **Charity does not ride Dwolla at all.** `.cause` is a member-initiated donation on
   Every.org's hosted checkout — no Dwolla leg exists (corrected 2026-07-06; code-verified
   trace: `CHARITY-RAIL-PRE-DECISION-MEMO.md`). Any replacement rail is priced against the
   me-to-me savings transfer only.
4. **Small dollar, capped, rate-limited.** Server-enforced `MAX_TRANSFER_AMOUNT = 100` per
   transfer and `MAX_TRANSFERS_PER_HOUR = 10` per user (index.js lines 609, 625).
5. **Funding sources are Plaid-processor-token-created**, not manually entered account/routing
   numbers (`createDwollaFundingSource`, index.js line 481 — calls
   `plaidClient.processorTokenCreate({ processor: "dwolla" })`, then
   `POST {customerUrl}/funding-sources` with `plaidToken`).
6. **KYC is scoped to the savings method only.** `createDwollaCustomer` (index.js line 378)
   branches on whether KYC fields (`address1, city, state, postalCode, dateOfBirth, ssn`) are
   present: present → verified personal customer (required for me-to-me); absent → unverified
   (a legacy fallback branch only — NOT a charity mechanism; charity rides Every.org and no
   non-savings path calls this function since 2026-07-06). A replacement rail therefore needs
   to support the verified-customer me-to-me model only; there is no two-tier requirement, and
   KYC UX stays scoped to the savings subset either way.
7. **Idempotency and webhooks matter.** Transfers carry an `Idempotency-Key`
   (`tithe-transfer-{uid}-{sessionId}`); a webhook (`exports.dwollaWebhook`) verifies an HMAC
   signature (`X-Request-Signature-SHA-256`) and maps `topic` → status via
   `dwollaStatusForTopic`. Any replacement's webhook shape is a real migration cost, not a
   footnote.

This is a **narrow, low-risk consumer profile** — small-dollar, rate-limited, same-person transfers
— which matters for underwriting: it is not the profile (P2P marketplace, high-value B2B, crypto
off-ramp) that gets flagged for extended review at any of the rails below. That said, every rail's
own marketing page describes "days" or "instant" approval; **treat every headline timeline below
as a floor, not an expectation**, per the confidence notes at the end of each entry.

---

## 1. Comparison table (at a glance)

| Rail | Approval timeline for this profile | Pricing at list | KYC/BSA adjudicator | Plaid processor token? | Migration effort from current stack |
|---|---|---|---|---|---|
| **Dwolla (escalate)** | Unknown — already weeks in, no committed date | ~0.5% capped at $5/txfr on pay-as-you-go; Increment plans from ~$250/mo ([Dwolla pricing page](https://www.dwolla.com/pricing), **LOW CONFIDENCE** on exact current figures — see §2.1) | Dwolla (via a third-party identity vendor scoring the submission) ([Dwolla docs](https://developers.dwolla.com/docs/balance/personal-verified-customer/handle-verification-statuses)) | **Yes** — `dwolla` is a native Plaid processor ([Plaid processor list](https://plaid.com/docs/api/processors/)) | **None** — this is the null option |
| **Moov** | "Most approvals happen instantly... high-volume or high-risk profiles may take up to two business days" per Moov's own underwriting docs ([Moov underwriting guide](https://docs.moov.io/guides/accounts/requirements/underwriting/)) — self-reported, unverified by outside review | ACH same-day 40 cents/txn, next-day 25 cents/txn; verified individual (KYC) $2.50 + $0.50/mo; verified business (KYB) $4.50; $500/mo minimum, no setup fee ([Moov pricing](https://moov.io/pricing/)) | **Moov performs KYC directly** and charges for it per-individual — this is a materially different model from Dwolla's flow | **Yes** — `moov` is a native Plaid processor ([Plaid processor list](https://plaid.com/docs/api/processors/)) | **Low-to-moderate** — same processor-token pattern, but Moov's KYC is priced per-user (see §2.2), and its "wallet" account model differs from Dwolla's Customer/funding-source model |
| **Increase** | Not published; requires direct engagement, no self-serve approval process documented | Same-day ACH origination $2.00/txn, next-day $0.50/txn; returns $5, unauthorized returns $15, late return requests $25 ([Increase fees](http://www.increase.com/fees)) | Increase is not itself the bank — "banking products and services offered by FDIC insured bank partners" ([Increase bank accounts page](https://increase.com/products/bank-accounts)); adjudication model for a fully external Tithe use case is unclear from public docs | **No** — `increase` does not appear in Plaid's processor enum ([Plaid processor list](https://plaid.com/docs/api/processors/)) | **High** — see §2.3, architectural mismatch |
| **Column** | Not published; sponsor-bank-adjacent onboarding for fintechs commonly runs 3–12 months even where Column's own charter shortens parts of it ([Lithic bank-partner guide](https://www.lithic.com/blog/bank-partners); **general BaaS benchmark, not Column-specific**) | Not disclosed publicly; sales-gated. Industry commentary cites usage-based fees "like $0.50 per ACH transfer" with monthly minimums as directionally typical of Column's model ([Sacra](https://sacra.com/c/column/), **LOW CONFIDENCE**, secondary source) | Column holds a national bank charter and is itself the regulated entity — Column adjudicates KYC/BSA directly, no sponsor bank in between ([Column overview](https://column.com/)) | **No** — `column` does not appear in Plaid's processor enum ([Plaid processor list](https://plaid.com/docs/api/processors/)) | **High** — requires a Third-Party-Sender agreement and a different bank-linking flow (see §2.4) |
| **Modern Treasury** | "What previously required months of bank onboarding... can now be launched in days" via MT's own PSP layer, launched Spring 2026 ([MT Spring 2026 recap](https://www.moderntreasury.com/journal/spring-product-release-recap)) — vendor claim about their own new product, unproven at Tithe's specific profile | Usage-based, not publicly listed; enterprise-quoted per volume/rails/banks connected ([MT pricing search summary](https://www.moderntreasury.com/pricing)) | Model depends on path chosen: MT-as-PSP (MT/its underlying bank adjudicates) vs. MT-as-orchestration-layer-over-a-bank-you-underwrite-with-directly (that bank adjudicates) | **Yes** — `modern_treasury` is a native Plaid processor ([Plaid processor list](https://plaid.com/docs/api/processors/)) | **Moderate** — processor-token compatible, but MT is fundamentally an orchestration/ledger layer sitting on top of a bank relationship, which reintroduces the exact underwriting dependency you're trying to route around unless you use their new integrated-PSP mode (untested, months old as of this writing) |
| **Stripe (ACH / Financial Connections)** | Stripe accounts activate largely self-serve/near-instantly for standard use cases; ACH-specific risk review can extend this, no published SLA for this specific profile | ACH Direct Debit: 0.8%, capped at **$5** per transaction ([Stripe/Swipesum ACH fee summary](https://www.swipesum.com/insights/guide-to-stripe-fees-rates-for-2025)); returns ~$4/each | Stripe itself, under its own money-transmission licensing / bank-partner stack — mature, well-documented KYC flow for standard Connect/Treasury use | **No dedicated Plaid processor entry** for a generic Stripe ACH debit flow analogous to `dwolla`/`moov`/`modern_treasury` — Stripe instead uses its own **Financial Connections** product as the account-linking layer, displacing Plaid Link entirely rather than plugging into it | **High** — not a drop-in replacement; means swapping the linking layer (Plaid Link → Financial Connections) as well as the transfer layer |

**Read the table with this caveat up front:** nobody in this table has a publicly verifiable SLA
for "how long does approval take for a consumer, me-to-me, small-dollar ACH use case specifically."
Every timeline claim above is either (a) the vendor's own marketing page describing their own best
case, or (b) a general BaaS-industry benchmark that is not vendor-specific. Treat all of them as
**optimistic floors**. The one data point that is *not* a marketing claim — the several-weeks,
still-pending status of the actual Dwolla application in front of us — is the only ground truth
anyone has about how long "fast" onboarding takes in practice for this exact company today
(Capterra-aggregated Dwolla user reports describe multi-week waits and unresponsive support during
active applications — [Capterra Dwolla reviews](https://www.capterra.com/p/148014/Dwolla/reviews/),
**anecdotal, not a controlled sample**).

---

## 2. Per-rail detail

### 2.1 Dwolla — keep and escalate (the null option)

**What "escalate" means concretely:** this is not "wait." It means (a) get a named contact and a
committed date, not a queue position; (b) ask directly whether the app is stuck on a specific
missing item (the checklist in `.planning/DWOLLA-PRODUCTION-CHECKLIST.md` lists exactly what
Dwolla's intake form asks for — controller SSN/DOB, use-case description, expected volume — if any
of those fields were vague or incomplete, that is very plausibly the hold-up and is fixable in a
day); (c) escalate through any warm channel (a Dwolla AE, a mutual investor/advisor connection, a
support ticket marked with the specific business impact and date) rather than resubmitting the
same form into the same queue.

- **Pricing at list:** Dwolla's public pricing page describes a pay-as-you-go tier (~0.5% per
  transfer, capped at $5) and Increment/custom plans starting around $250/month for higher-volume
  platforms ([Dwolla pricing](https://www.dwolla.com/pricing)). **LOW CONFIDENCE on the exact
  current numbers** — third-party aggregator pages (G2, Capterra, GetApp) largely restate each
  other rather than quoting Dwolla's page verbatim, and Dwolla pricing has historically been
  negotiated per-account rather than published as a hard rate card. The existing internal estimate
  in `strategy` docs of ~$0.25/transfer historically plus Plaid balance-check cost
  (~$0.05–$0.15) is the more defensible number to plan around, since it reflects an actual
  quoted/negotiated rate rather than a rate-card scrape.
- **KYC/BSA model:** Dwolla adjudicates identity verification through a third-party identity
  vendor that returns a score; Dwolla's platform translates that score into a Customer status
  (`verified`, `document`, `retry`, `suspended`) ([Dwolla verification-status docs](https://developers.dwolla.com/docs/balance/personal-verified-customer/handle-verification-statuses)).
  This is exactly the model already coded in `createDwollaCustomer` — the two-tier
  verified/unverified branch, KYC scoped to savings users only.
- **Plaid compatibility:** native and already built. `dwolla` is a first-class entry in Plaid's
  processor-token enum.
- **Me-to-me support:** explicit and already working end-to-end in sandbox
  (`PAYMENTS-NOTES.md`: "7/0, real sandbox calls, no mocks").
- **Migration effort:** zero — this is what is already built. The only unresolved cost is
  **time-to-approval**, which is externally controlled and currently the single largest risk to
  Aug 10.

**Recommendation on Dwolla specifically:** escalate hard and in parallel with everything below.
Nothing here says "abandon Dwolla" — the sandbox integration is real, tested, and the cheapest path
to Aug 10 if approval lands even a week or two before launch. The risk is treating "we already
applied" as sufficient; it isn't, given how long it's already been stuck.

### 2.2 Moov

- **Approval/underwriting timeline for this risk profile:** Moov's own documentation describes a
  tiered underwriting flow gated by two baseline questions (US-only vs. international, and
  monthly-volume bracket) — a "fast path" exists for US-only accounts under $10k/month projected
  volume, which is very likely where Tithe sits at launch
  ([Moov underwriting docs](https://docs.moov.io/guides/accounts/requirements/underwriting/)).
  Moov's own claim is "most approvals happen instantly," with high-risk/high-volume profiles
  taking up to two business days. **This is Moov's own self-reported number, not independently
  audited** — treat it as a best case, but it is a materially more specific and more favorable
  claim than any other rail in this table makes about itself, precisely because Moov's
  underwriting model is designed to be usage-tier-gated rather than a single manual review queue.
- **Pricing at list:** ACH same-day 40 cents/transaction, next-day 25 cents/transaction; wallet
  fee 50 cents/month per active wallet; verified-individual (KYC) fee $2.50 one-time + $0.50/month
  per verified individual; verified-business (KYB) $4.50; PCI compliance $2.00/month per business;
  **$500/month minimum**, no setup fee ([Moov pricing page](https://moov.io/pricing/)). The $500/mo
  minimum is a real fixed cost this profile has to clear before variable transfer volume matters —
  worth flagging against current member-count assumptions (see the runway sensitivity note in §3).
- **KYC/BSA model:** Moov performs identity verification directly and bills for it per verified
  individual — a materially different commercial model from Dwolla, where KYC cost is bundled into
  the transfer/platform fee rather than itemized per person. This makes Moov's *cost per verified
  savings-method user* explicit and easy to model (a fixed $2.50 + $0.50/mo per person who opts
  into `.future`), which is arguably a modeling advantage even though it's a new line item.
- **Plaid compatibility:** native. `moov` is in Plaid's processor enum, so the funding-source
  creation step (`processorTokenCreate({ processor: "moov" })`) is a near drop-in replacement for
  the Dwolla equivalent.
- **Me-to-me support explicitly:** Moov's account model supports linked external bank accounts and
  wallet-to-wallet or wallet-to-external transfers; the product literature doesn't use the phrase
  "me-to-me" the way Dwolla's docs do, but nothing in Moov's model prevents a single verified
  individual from holding two linked funding sources and transferring between them — this needs a
  direct confirmation call with Moov before committing, not an assumption from marketing copy.
  **Flag: verify explicitly with Moov sales/solutions engineering before starting a build.**
- **Migration effort from current integration:**
  - Token exchange: same shape (`processorTokenCreate`), different `processor` string.
  - Funding-source model: Moov's "wallets" and "accounts" concept is not a 1:1 match to Dwolla's
    Customer + funding-source object model — the `createDwollaFundingSource` function's logic
    (attach a Plaid-derived funding source to a Customer, tag it `source`/`destination`) would need
    to be rewritten against Moov's account primitives, not just re-pointed.
  - Webhook shapes: Moov's webhook/event model differs from Dwolla's `topic`/`resourceId` shape;
    `dwollaWebhook`'s HMAC verification and `dwollaStatusForTopic` mapping function would both need
    to be rebuilt against Moov's event schema.
  - **Net:** a real backend rewrite of three functions (`createDwollaCustomer` →
    `createMoovAccount`-equivalent, `createDwollaFundingSource`, `initiateDwollaTransfer`) plus the
    webhook handler — call it a multi-week engineering effort, not a config change, even though the
    Plaid side barely changes.

### 2.3 Increase

- **Approval/underwriting timeline:** not published for a self-serve consumer-money-movement use
  case; Increase's public materials are oriented around business banking customers building
  ledgered accounts, not a fintech originating consumer-to-consumer-account ACH the way Tithe does.
  No credible timeline claim to cite either way.
- **Pricing at list:** same-day ACH origination $2.00/transaction, next-day $0.50/transaction,
  returns $5.00, unauthorized returns $15.00, late return-request processing $25.00
  ([Increase fees page](http://www.increase.com/fees)). Notably **more expensive per-transfer**
  than every other option in this table at list.
- **KYC/BSA model:** Increase itself states it is not a bank — "banking products and services
  offered by FDIC insured bank partners" — so the actual BSA officer of record is Increase's
  underlying bank partner, not Increase directly ([Increase bank-accounts page](https://increase.com/products/bank-accounts)).
- **Plaid compatibility:** **`increase` is not in Plaid's supported processor-token list**
  ([Plaid processor enum](https://plaid.com/docs/api/processors/)). This is the load-bearing fact
  for this row.
- **Me-to-me support explicitly:** architecturally, Increase is built around **holding the
  account** — a business opens ledgered "for the benefit of" sub-accounts at Increase, and Plaid
  connects *into* an Increase-held account the way it connects into any other bank (Increase shows
  up as a searchable institution in Plaid Link, not as a processor Tithe calls)
  ([search summary of Increase's Plaid integration docs](https://increase.com/documentation/integrations)).
  That is close to the inverse of what Tithe needs: Tithe needs to originate a transfer *between
  two external banks the user already has* (their existing checking and savings, at whatever banks
  those happen to be), not to hold user funds inside a Tithe-controlled Increase account.
  Increase's ACH-origination API *can* pull from and push to external accounts in principle
  (it's a general-purpose ACH origination API), but the product's natural fit and its own
  integration story are built around holding the ledger, not around processor-token-style
  pass-through transfers between two accounts Tithe never touches.
- **Migration effort:** **high, and possibly the wrong shape entirely.** Without a Plaid processor
  token, funding-source verification would have to be rebuilt on manual account/routing entry with
  Plaid micro-deposit verification (Plaid's own fallback path when a target isn't a supported
  processor) — adding 1–2 business days of user-facing friction per account link that the current
  instant-verification flow doesn't have. Recommend **not pursuing Increase further** for this
  specific use case unless a call with Increase's team reveals a processor-style integration path
  not visible in public docs.

### 2.4 Column

- **Approval/underwriting timeline:** Column holds its own national bank charter (acquired via the
  Northern California National Bank purchase), which structurally removes one *layer* of
  underwriting (no separate sponsor bank to also satisfy) — but "removes a layer" is not the same
  as "fast." General BaaS/sponsor-bank onboarding timelines cited across industry sources run
  3–12 months depending on completeness of the applicant's own compliance program
  ([Lithic bank-partner guide](https://www.lithic.com/blog/bank-partners)) — this is a
  **general industry benchmark, not a Column-specific number**, and Column's marketing implies
  faster ("quick onboarding via documentation and sales support") without a public SLA. No
  independently verified timeline exists for Column specifically at Tithe's profile.
- **Pricing at list:** not publicly disclosed; Column's ACH page emphasizes speed and Fed-direct
  settlement rather than listing a rate card, and the pricing page requires sales contact.
  Secondary-source commentary (Sacra, a startup-research aggregator) describes Column's typical
  model as usage-based fees "like $0.50 per ACH transfer... and monthly minimums"
  ([Sacra](https://sacra.com/c/column/)) — **this is a third party's characterization of Column's
  business model in general, not a quoted rate for Tithe's volume, and should be treated as
  directional only.**
- **KYC/BSA model:** Column is itself the regulated bank; it adjudicates KYC/BSA directly with no
  intermediary sponsor bank ([Column homepage](https://column.com/)). This is a genuine structural
  advantage over sponsor-bank-model competitors (Increase, Treasury Prime, Unit) in that there's
  one fewer institution's risk appetite to clear — but it does not mean Column's own underwriting
  bar is lower; a chartered bank still has to satisfy its own BSA officer and its own regulator
  (OCC), and a chartered bank arguably has *more* to lose from a bad account than a processor does.
- **Plaid compatibility:** **`column` is not in Plaid's supported processor-token list**
  ([Plaid processor enum](https://plaid.com/docs/api/processors/)).
- **Me-to-me support explicitly:** Column's own documentation confirms ACH origination that can
  **pull funds from an external account** into a Column-held account, with standard ACH-debit
  return-risk windows (60 days for a consumer-originated pull, 2 days for business)
  ([Column payment-origination guide](https://column.com/docs/guides/payment-origination)). This
  confirms the architecture *can* move money between two external-to-Column bank accounts, but —
  same as Increase — Column's native pattern is "pull into a Column-held ledger account," and doing
  a true checking-to-savings pass-through where Column never holds the balance requires a
  **Third-Party-Sender agreement**, an explicit regulatory arrangement Column's own docs flag as a
  requirement for this kind of arrangement.
- **Migration effort:** **high.** No Plaid processor token means funding-source verification would
  again fall back to manual entry + micro-deposits (or a direct Column-specific linking flow not
  covered in public docs — would need direct engineering-level sales conversation to confirm).
  Additionally, the Third-Party-Sender agreement is itself a compliance artifact that likely
  requires legal review before Column would even quote pricing for this use case
  — this is not a self-serve path, and should be routed to a real payments/BSA counsel
  conversation before any engineering time is spent.

### 2.5 Modern Treasury

- **Approval/underwriting timeline:** Modern Treasury's own Spring 2026 announcement claims its
  new integrated-PSP mode ("Modern Treasury Payments") lets customers go live "in days" instead of
  the 6–12 months a direct bank-onboarding path would take
  ([MT Spring 2026 recap](https://www.moderntreasury.com/journal/spring-product-release-recap)).
  This is a **vendor's own claim about a product that launched this same year** — there is no
  independent evidence yet of real customers hitting that timeline, and it is explicitly the
  newest, least-battle-tested option in this entire table.
- **Pricing at list:** not publicly listed; usage-based across rails (ACH, wire, RTP/FedNow,
  push-to-card, stablecoin), quoted per volume/rails/banks-connected
  ([MT pricing search summary](https://www.moderntreasury.com/pricing)).
- **KYC/BSA model:** depends entirely on which of MT's two modes is used. If Tithe went the
  traditional route (MT as an orchestration/ledger layer sitting on top of a bank relationship
  Tithe negotiates directly), the underlying bank partner adjudicates KYC/BSA — meaning Tithe would
  *still* need to clear a bank's underwriting, the exact bottleneck this document exists to route
  around. If Tithe used the new integrated-PSP mode, MT (via its own underlying banking
  infrastructure) adjudicates — closer to a Moov/Dwolla-style single-vendor model, but unproven.
- **Plaid compatibility:** native — `modern_treasury` is a first-class Plaid processor.
- **Me-to-me support explicitly:** not directly documented for a consumer me-to-me use case in the
  materials reviewed; Modern Treasury's core customer base and marketing skew toward B2B payment
  operations (payables/receivables, marketplaces, embedded finance for platforms), not consumer
  savings-nudge apps. **Needs direct confirmation from MT sales before this is anything more than
  a hypothesis.**
- **Migration effort:** moderate on the Plaid side (processor token is compatible), but MT's
  fundamental value proposition — a ledger/orchestration layer over a bank relationship — means
  that in its traditional mode, the actual underwriting dependency doesn't go away; it moves from
  "underwrite with Dwolla" to "underwrite with whatever bank MT connects you to," which could
  easily be the same multi-week-to-multi-month wait. Only the brand-new integrated-PSP mode
  plausibly avoids that, and it's the least-proven option here.

### 2.6 Stripe (ACH / Treasury / Financial Connections)

- **Approval/underwriting timeline:** Stripe's standard account activation for common use cases is
  largely self-serve and can be near-instant, but ACH-specific and money-movement-specific
  underwriting can extend this with no published SLA found for this exact profile. Stripe is the
  most mainstream, most reviewed platform in this table, which is itself a soft positive signal
  (large developer community, well-worn integration paths) even without a hard number.
- **Pricing at list:** ACH Direct Debit at 0.8% of the transaction, **capped at $5**
  ([Swipesum/Stripe fee summary](https://www.swipesum.com/insights/guide-to-stripe-fees-rates-for-2025));
  returns ~$4 each. At Tithe's typical small-dollar transfer sizes (the checklist itself describes
  expected transfers as "$5–$50"), 0.8% of a $20 transfer is 16 cents — cheaper per-transfer than
  Dwolla's historical ~$0.25 estimate at the low end of that range, and comparable at the high end.
  This is the most transparently-priced option in the table.
- **KYC/BSA model:** Stripe itself, under its own money-transmission/bank-partnership
  infrastructure — a mature, extremely well-documented compliance stack (Stripe is the largest
  platform in this comparison by a wide margin).
- **Plaid compatibility:** **this is the structurally important difference.** Stripe does not
  appear as a named entry in Plaid's processor-token enum the way Dwolla/Moov/Modern Treasury do.
  Instead, Stripe has built its **own** account-linking product, Financial Connections, which
  performs the same job Plaid Link performs today (instant bank-account verification, balance
  checks) but is a **Stripe-owned replacement for Plaid**, not a Plaid-compatible processor.
- **Me-to-me support explicitly:** Stripe's ACH Direct Debit + Treasury stack is general-purpose
  enough to support a checking → savings pattern for the same underlying customer, but this is not
  a named, documented "me-to-me consequence app" use case anywhere in Stripe's public materials —
  it would be built from Stripe's general primitives (a Customer with two linked bank accounts, a
  debit from one, a payout/transfer to the other), not from an off-the-shelf pattern.
- **Migration effort:** **high, and different in kind from every other row.** Every other
  alternative in this table can, in principle, keep the existing `Plaid Link → processor token →
  [rail] funding source` pipeline intact and swap only the rail. Stripe requires replacing **the
  linking layer itself** (Plaid Link → Stripe Financial Connections), which touches the iOS client
  (wherever Plaid Link's SDK is invoked), the token-exchange function (`exchangePublicToken`), the
  processor-token step, the funding-source model, and the webhook handler — effectively a full
  rewrite of the entire money-rail integration, not a rail swap underneath an unchanged linking
  layer. This is the largest migration lift in the table specifically because it changes the piece
  everything else is built on top of.

---

## 3. The honest recommendation ladder

Ordered by what to do **today**, in parallel, versus what to explicitly hold.

### Start today, in parallel, at zero cost to the Dwolla path

1. **Escalate the existing Dwolla application with specificity.** Get a named human, a specific
   blocking reason if one exists, and a committed date — not a re-submission into the same queue.
   This is the single highest-leverage action available and costs nothing.
2. **Open a scoping conversation with Moov.** Of every alternative reviewed, Moov is the only one
   that (a) is Plaid-processor-compatible today, (b) publishes a specific, favorable-sounding
   underwriting claim for exactly the "US-only, low monthly volume" profile Tithe fits, and (c) has
   a transparent, if unusual, per-user KYC pricing model that's easy to model against a small
   member base. A scoping call (not a build) this week costs a few hours and produces a real
   answer to the "verify me-to-me support explicitly" and "what's our actual approval timeline"
   questions that public docs can't answer. **This is the top contingency candidate.**
3. **Get a real, current Dwolla-specific quote in writing** rather than continuing to plan against
   the ~$0.25–$0.50/transfer historical estimate in the internal docs. If Dwolla's rate card has
   moved to the ~0.5%-capped-at-$5 structure some aggregators describe, that changes the unit
   economics materially at Tithe's transfer sizes (a $50 transfer at 0.5% = $0.25, in line with the
   old estimate; a $100 transfer at 0.5% = $0.50, also in line — so this may be a non-issue, but it
   should be confirmed, not assumed, given how LOW CONFIDENCE this document's Dwolla pricing
   citation is).

### Hold — do not spend engineering time yet

4. **Do not start a Moov (or any rail) backend migration** until the scoping call in item 2
   confirms both explicit me-to-me support and a real underwriting-timeline commitment — not the
   marketing-page claim. A migration is a multi-week rewrite of three Cloud Functions plus the
   webhook handler (§2.2); that is real engineering cost that should only be spent once there's a
   confirmed reason to believe it lands faster than Dwolla's own escalation might.
5. **Do not pursue Increase or Column** as anything more than a background awareness item. Both
   lack Plaid processor-token support (meaning a manual-entry + micro-deposit fallback, adding
   friction the current product doesn't have), and both carry underwriting models (sponsor-bank or
   bank-charter) that historically run 3–12 months in the general BaaS literature — almost
   certainly slower than escalating the existing, already-weeks-in Dwolla application. If Dwolla
   fails entirely and Moov also stalls, these become worth a real look, but not before.
6. **Do not pursue Modern Treasury's new integrated-PSP mode** as a near-term contingency — it
   launched this year, has no track record at Tithe's profile, and in its traditional mode doesn't
   actually remove the underlying-bank-underwriting dependency this document exists to route
   around. Worth a watching-brief conversation, not a scoping call yet.
7. **Do not pursue Stripe** unless every other option (including staying on Dwolla) fails, given
   that it requires rebuilding the account-linking layer itself, not just the transfer rail — by
   far the largest migration cost of any option reviewed, even though its pricing (0.8% capped at
   $5) is the most transparent and plausibly the cheapest at Tithe's transfer sizes.

### If forced to choose one contingency rail today, with the information available

**Moov**, contingent on a scoping call confirming (a) explicit me-to-me support and (b) a real,
not-marketing-page underwriting timeline. It is the only alternative that keeps the Plaid-Link
front end intact, publishes a specific and favorable timeline claim for exactly Tithe's volume
tier, and has a KYC cost model transparent enough to plan a budget around. It is not proven — none
of these are — but it is the least-unproven.

---

## 4. What this document cannot tell you

- **No rail here has a legally binding SLA for approval time.** Every number above, including
  Dwolla's, is either a marketing claim or an anecdote. Do not commit a launch date to any single
  rail's stated timeline.
- **Compliance/BSA exposure from a rail switch is a legal question, not an engineering one.**
  Column's Third-Party-Sender agreement requirement, any KYC-data-handling change (who stores
  SSN/DOB, under what agreement), and the general question of whether switching rails mid-launch
  creates any new disclosure obligation to existing sandbox testers or App Store review should be
  routed to actual payments/BSA counsel before a switch is executed — this is explicitly flagged,
  not solved, here.
- **This document does not recommend abandoning Dwolla.** The sandbox integration is real,
  verified end-to-end, and the cheapest path to launch if approval lands in time. Everything above
  is preparation for the scenario where it doesn't, not a case against Dwolla itself.

---

*Sources cited inline throughout. Confidence flags (LOW CONFIDENCE, self-reported, general
industry benchmark not vendor-specific, etc.) are placed next to every claim that isn't a primary
vendor pricing/docs page. Re-verify all pricing and timeline claims directly with each vendor
before any commitment — this document is dated 2026-07-06 and payments-industry pricing changes
without notice.*
