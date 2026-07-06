# Pricing Scenarios — The $9.99 Signal Question, Modeled

*Prepared 2026-07-06. Advisory only. All external fee-schedule facts (Apple) verified via web
search on this date and cited inline. All volume, mix, and churn figures are estimates/scenarios,
explicitly labeled as such — Tithe has no live billing data yet, so every number below is a
sensitivity, not a forecast.*

---

## 0. The decision this document informs

Tithe's founder is deciding whether to hold list price at $9.99/mo · $79.99/yr through launch, or
move to a higher tier now, before the first cohort exists and before any grandfathering complexity
is live. The Competitive Landscape research (`.planning/research/COMPETITIVE-LANDSCAPE.md`, §6
item 5) names this precisely: **"$9.99/mo sits in an awkward middle: 4–5x one sec ($19/yr), 2.7x
Jomo ($29.99/yr), yet too cheap to price-signal luxury the way Equinox ($230+/mo) or Soho House
($1,950+/yr) do."** This document takes that question seriously and models it, rather than
asserting an answer either way.

**This is a reconciliation document, not just a pricing model.** Where a scenario or conclusion
below **diverges from the locked Monetization Decision Log**
(`.planning/gtm/Tithe_Monetization_Decision_Log.txt`, last updated 2026-03-17, status "Locked —
ready for implementation"), it is marked explicitly: **DIVERGES FROM DECISION LOG**. Nothing here
silently overrides a locked decision. Every divergence is a recommendation to revisit, stated as
such, with the counterargument for staying locked given equal weight.

---

## 1. Known facts (Apple fee schedule) — not estimates

- **Small Business Program (SBP): 15% commission on ALL subscription years**, for developers with
  proceeds under $1M in the previous calendar year — not just year one. The 30%-year-one /
  15%-year-two-plus split is exclusively the **large-developer** schedule that applies once a
  developer is outside the SBP. ([RevenueCat SBP guide](https://www.revenuecat.com/blog/engineering/small-business-program/),
  verified 2026-07-06) This is a meaningful refinement of the North Star doc's framing (§7): at
  Tithe's actual current scale, the relevant Apple rate today is a **flat 15%**, not a blended
  30%/15% split — the 30% year-one rate is a future-state cost that only appears after Tithe
  crosses $1M in proceeds (proceeds, not gross sales — proceeds are gross minus Apple's cut and
  applicable taxes).
- **The $1M line is a cliff, not a phase-in.** Cross it, and the *current* calendar year's future
  proceeds move to the large-developer schedule (30%/15% by subscriber-year) until the next annual
  reset; the previous 15% SBP proceeds already collected are not retroactively changed.
  ([RevenueCat](https://www.revenuecat.com/blog/engineering/small-business-program/))
- **Apple supports native price-grandfathering with zero user friction.** "Preserve current prices
  for existing subscribers" is a built-in App Store Connect toggle: existing subscribers keep their
  price when a new list price is introduced for new subscribers, no consent screen required.
  Grandfathering is lost if a subscriber lapses (unless corrected within a 60-day billing-retry
  grace window) or if the subscriber changes tier within the subscription group.
  ([Apple docs via RevenueCat / Apple Developer Forums](https://developer.apple.com/help/app-store-connect/manage-subscriptions/manage-pricing-for-auto-renewable-subscriptions/),
  verified 2026-07-06)

These two facts matter directly to the scenarios below: (1) Tithe's real, current Apple cost is
**15% flat**, not the 30%→15% blend the North Star doc's illustrative table implies at scale — that
blend is a **future-state number for after $1M in proceeds**, and should not be used to model
near-term unit economics; (2) any price-tier change can be executed as a pure grandfather (existing
members untouched, forever, barring lapse) with no engineering beyond the App Store Connect
console — this is a policy decision, not a technical one.

---

## 2. Estimates and assumptions (state these explicitly — nothing below is a known fact)

- **Annual/monthly mix scenarios:** modeled at 60/40 and 80/20 (annual/monthly), bracketing the
  Decision Log's own cited Health & Fitness-category benchmark of 60–68% annual adoption
  ([RevenueCat/Adapty, cited in Decision Log §5](.)) and the Competitive Landscape's luxury-cohort
  assumption that a membership-register brand should skew toward the high end of that range, not
  the low end. 80/20 is treated as the "membership behaving like a luxury brand" case, and 60/40 as
  the "membership behaving like a typical subscription app" case — both plausible, neither proven.
- **Churn/retention is entirely unmodeled from real data.** Tithe has no cohort history. All churn
  figures below are **required-retention thresholds for a given scenario to break even against the
  status quo**, not predictions of what retention will be. This is a deliberate framing choice —
  it lets the founder ask "does this look achievable" rather than pretending a number is known.
  The North Star doc's own retention target ("churn well under 40%/yr," §7) is the reference floor
  used throughout.
- **No trial-conversion-rate change is assumed** across scenarios. The Decision Log's trial
  mechanics (14-day opt-out, StoreKit-native, ~44–45% conversion per the Log's cited RevenueCat
  data) are held constant; this document models list price only, not funnel mechanics.
- **No volume/member-count forecast is asserted.** All tables below are **per-member-year**
  figures — multiply by whatever member count assumption is appropriate elsewhere; this document
  does not manufacture a membership-size forecast.

---

## 3. Reconciliation against the Decision Log

The Decision Log (locked 2026-03-17) sets:

| Decision | Log's answer |
|---|---|
| Monthly price | $9.99/month |
| Annual price | $79.99/year (~$6.67/mo effective, "4 months free" framing) |
| Annual discount depth | ~33% off monthly-equivalent, chosen as "intentionally moderate rather than aggressive" |
| Pricing rationale | Position between Freedom ($8.99/mo) and Opal ($14.99/mo); "$4.99 reads as cheap utility... round or confident pricing outperforms charm pricing" (Apphud, cited in Log) |
| Discount/sales policy | Not explicitly stated in the Log as reviewed here, but the Log's Surface 3 copy ("no urgency tactics... the Higher Self doesn't beg") and the North Star doc's "no sales, no urgency mechanics, no win-back discounts" (§7) are consistent and treated as binding together |

**This document's scenarios do not silently override any of these.** Where a scenario below (e.g.,
$14.99/$119) sits above the Log's locked price, it is presented as **a live option to weigh against
the locked default**, explicitly marked, with the Log's own stated rationale carried forward as
the counterargument for staying at status quo. The Log's competitive-positioning logic (Opal at
$14.99/mo as the ceiling reference) is *reused*, not discarded, in the higher-tier scenarios below —
notably, the Log's own comparison table already put Tithe's $9.99/mo *below* Opal's $14.99/mo, which
raises the direct question the Competitive Landscape research surfaces independently: is sitting
below the category's commercial ceiling the right place for a luxury-registered product, or does it
under-signal.

**One direct tension to flag up front, not resolved by fiat:** the Decision Log's own rationale
selected $9.99 partly *because* it undercuts Opal — a positioning logic borrowed from the
utility/tool register the Competitive Landscape explicitly says Tithe should not be competing in.
The Log was locked before the Competitive Landscape research existed (Log: 2026-03-17; Landscape:
2026-07-06) and could not have reconciled against an argument that didn't exist yet. This document
treats that as a legitimate reason to revisit, not a reason to overrule silently — flagged as
**DIVERGES FROM DECISION LOG (in framing, not in locked price)** below.

---

## 4. Scenarios

All figures are **per retained member-year**, gross of Apple's cut unless labeled "net." "Effective
net" = annual list price × (1 − Apple's 15% SBP rate), since Tithe is unambiguously under the $1M
proceeds threshold today and will be for some time — the 30%/15% blended schedule is not yet the
relevant one (see §1).

### Scenario A — Status quo ($9.99/mo · $79.99/yr) — the Decision Log's locked price

| | Monthly member-year | Annual member-year |
|---|---|---|
| Gross list price/year | $119.88 (12 × $9.99) | $79.99 |
| Apple's cut (15% SBP, flat) | $17.98 | $12.00 |
| **Effective net/member-year** | **$101.90** | **$67.99** |

- **Blended net at 60/40 (annual/monthly) mix:** (0.60 × $67.99) + (0.40 × $101.90) = $40.79 +
  $40.76 = **$81.56/member-year**
- **Blended net at 80/20 mix:** (0.80 × $67.99) + (0.20 × $101.90) = $54.39 + $20.38 =
  **$74.77/member-year**

Note the counterintuitive direction: a *higher* annual-mix share **lowers** blended net-per-member
in Scenario A, because the annual plan's steep effective discount ($6.67/mo vs. $9.99/mo, a 33%
discount per the Log) means each annual member is worth less than each monthly member, even though
annual members are the Log's own preferred product for cash-flow and commitment reasons. This is
already true today and isn't new information — it's the arithmetic underneath the Log's own
"4 months free" framing — but it is worth stating plainly since it means **the annual-mix lever
cuts against revenue-per-member exactly as it helps retention and cash flow.** The two goals are in
real tension, not aligned, at this discount depth.

### Scenario B — $12.99/mo · $99/yr

A ~30% nominal lift on monthly, ~24% lift on annual, while holding the "4-ish months free" framing
roughly intact ($99/12 = $8.25/mo effective vs. $12.99/mo full price — a ~36% annual discount,
slightly steeper than status quo's 33%).

| | Monthly member-year | Annual member-year |
|---|---|---|
| Gross list price/year | $155.88 | $99.00 |
| Apple's cut (15%) | $23.38 | $14.85 |
| **Effective net/member-year** | **$132.50** | **$84.15** |

- **Blended net at 60/40:** (0.60 × $84.15) + (0.40 × $132.50) = $50.49 + $53.00 =
  **$103.49/member-year** (+27.0% vs. Scenario A's 60/40 blend)
- **Blended net at 80/20:** (0.80 × $84.15) + (0.20 × $132.50) = $67.32 + $26.50 =
  **$93.82/member-year** (+25.5% vs. Scenario A's 80/20 blend)

### Scenario C — $14.99/mo · $119/yr

This sits at approximate parity with Opal's current $14.99/mo monthly price and above Opal's
$99.99/yr annual price ([Competitive Landscape §2.1](.), Opal pricing verified 2026-07-06) —
explicitly no longer "positioned below the category ceiling," which directly answers the tension
flagged in §3.

| | Monthly member-year | Annual member-year |
|---|---|---|
| Gross list price/year | $179.88 | $119.00 |
| Apple's cut (15%) | $26.98 | $17.85 |
| **Effective net/member-year** | **$152.90** | **$101.15** |

- **Blended net at 60/40:** (0.60 × $101.15) + (0.40 × $152.90) = $60.69 + $61.16 =
  **$121.85/member-year** (+49.4% vs. Scenario A's 60/40 blend)
- **Blended net at 80/20:** (0.80 × $101.15) + (0.20 × $152.90) = $80.92 + $30.58 =
  **$111.50/member-year** (+49.2% vs. Scenario A's 80/20 blend)

### Founding-member grandfathering mechanics (applies to Scenarios B and C, not a separate price)

For any move off status quo, Apple's native "Preserve current prices for existing subscribers"
toggle (§1) grandfathers every existing subscriber at $9.99/$79.99 permanently, with these
mechanics:

- **No consent screen, no user-facing disruption** — the existing base simply keeps paying what
  they already pay; only new subscribers see the new price.
- **This is the technical implementation of the North Star's "founding-member layer"** (§7: "Early
  members are named, remembered, and acknowledged permanently — a numbered place in the world, not
  a discount tier"). A price grandfather is not framed to members as a discount; it is the price
  they joined at, held. The distinction matters for brand register (§9 principle 6: "clear for
  money") — the framing should never read as "you're paying less," only as "this is what you
  joined at, and it doesn't change."
- **Two real leakage risks in the mechanism, not just the brand framing:**
  1. **Lapse risk.** A grandfathered subscriber who lets billing fail and doesn't correct it within
     60 days loses the grandfathered price on re-subscription — meaning a price change creates a
     latent, silent risk that a subset of the *existing* base gets bumped to the new price entirely
     via a billing hiccup, not a decision. This should be monitored (dunning/retry visibility) if a
     price change is executed, not assumed away.
  2. **Tier-change forfeiture.** Any existing subscriber who changes plans within the subscription
     group (e.g., monthly→annual or vice versa) loses grandfathering and moves to current list
     price. This directly collides with the Log's own Surface 2 mechanic (the Day-12 annual
     upsell) — **a grandfathered monthly subscriber who takes the annual upsell after a price
     change would silently lose their $9.99 grandfather and move to the new annual price.** This is
     a real product-and-copy problem to solve *before* shipping any price change, not a footnote:
     either the annual-upsell surface needs to explicitly disclose this tradeoff to grandfathered
     users, or the upsell should be suppressed for the grandfathered cohort, or the founder accepts
     the tradeoff knowingly. **Flagging this as a concrete build item if any price scenario above
     status quo is chosen — it is not resolved by this document.**
- **No discounting, no sale framing, ever** — this is consistent with both the Log and the North
  Star's "no sales, no urgency mechanics, no win-back discounts" (§7) and should be maintained
  through any transition: the founding cohort's held price is a *provenance* artifact (per the
  Competitive Landscape's P7, "price is information... provenance instead of tiers"), never
  marketed as a discount, a deal, or a loyalty reward.

---

## 5. The luxury price-signal argument, both directions

This is the actual disagreement in the room. Stated fairly on both sides, using only what the
research documents actually say.

### The case for raising price (the signal argument)

- Competitive Landscape §6 item 5, verbatim: "$9.99/mo sits in an awkward middle: 4–5x one sec
  ($19/yr), 2.7x Jomo ($29.99/yr), yet too cheap to *price-signal* luxury the way Equinox ($230+/mo)
  or Soho House ($1,950+/yr) do — luxury pricing usually does the talking, and at $9.99 the brand
  must do all of it."
- Competitive Landscape P7 (luxury-membership principle): "Price is information... Erewhon's tiers
  run $100/$200/yr up to Reserve status... Equinox starts ~$230+/mo and says so plainly." The
  broader luxury-membership pattern in the research is that price itself carries brand meaning, and
  a genuinely luxury-registered product does not need to out-argue its price with copy — the price
  argues for itself.
- The Decision Log's own cited pricing psychology supports directional upward pressure, not just
  status quo: "Higher-priced subscriptions have higher trial-to-paid conversion rates" (RevenueCat,
  cited in the Log) and "For premium/aspirational brands, round or confident pricing outperforms
  charm pricing" (Apphud, cited in the Log) — the Log used this to justify $9.99 over $4.99, but the
  same logic, taken to its conclusion, argues $14.99 over $9.99 with equal force, since Tithe is
  explicitly positioning as more aspirational than either Freedom or Opal, not level with them.
  This is a real internal tension in the Log's own reasoning, not an external attack on it.
- Every free/near-free competitor (ScreenZen, one sec) is explicitly the "floor" problem named in
  Competitive Landscape §6 item 5 ("ScreenZen is free and genuinely good; the 'why pay at all' floor
  keeps rising") — moving further from that floor, not closer to it, may be the correct response to
  a rising floor, not a risk from it.
- Apple's own SBP math (§1) means a price increase's *effective net* gain is not diluted by Apple's
  cut proportionally differently across scenarios — 15% comes off every scenario equally at
  current scale, so a nominal price increase converts to net revenue at the same 85-cents-on-the-
  dollar rate regardless of which scenario is chosen. There's no Apple-fee reason to hold price low.

### The case against raising price (the counterargument, stated fairly)

- **The Decision Log's positioning logic was deliberate, not accidental — it explicitly rejected
  the top of the luxury range as the wrong reference class.** The Log positions between Freedom
  ($8.99/mo) and Opal ($14.99/mo) *by design*, and its own rationale is not "we couldn't afford to
  charge more" but a specific value-based argument: "Tithe does not just block apps — it creates
  an automated savings, charity, and fitness redirect system. A user redirecting $10 per session
  can move $200+ per month to savings, making the subscription pay for itself with a single
  redirect." That argument is about the mechanic's tangible utility, independent of brand register,
  and it does not become weaker at $9.99 vs. stronger at $14.99 — the "subscription pays for
  itself" math is the same regardless of subscription price, since it's driven by the consequence
  amount, not the membership fee.
- **The luxury comparables cited (Equinox $230+/mo, Soho House $1,950+/yr, Erewhon $15-43k/yr) are
  not software.** They are physical-space, physical-service memberships with real marginal cost per
  member (gym floor space, clubhouse square footage, curated grocery aisles) that justify — and
  require — radically higher price points to sustain the underlying cost structure. Tithe's own
  Competitive Landscape research is explicit that Tithe's moat and differentiation is *not*
  price-as-signal the way a physical luxury brand uses it, but **the empty cell**: hard, real-world
  consequence in a considered register, which is a mechanic-and-brand argument, not fundamentally a
  price-level argument. Conflating "luxury register" with "luxury price point" risks solving the
  wrong problem — the brand's differentiation claim (§6 items 1–5 of the Landscape doc) rests on
  refusal of gamification, business-model honesty, and the world (essays, lamb, editions), none of
  which requires a price increase to be true.
- **A price increase before a single cohort exists is an unforced, unnecessary risk at exactly the
  wrong moment.** The product has no retention data, no consequence-engagement data, and (per the
  Competitive Landscape §6 item 6, "the Margot paradox") an entirely unproven hypothesis about
  whether the target audience arms a real-money stake at all. Raising price before any of that is
  known adds a second unproven variable (does the target audience pay $12.99–$14.99/mo for an
  unproven mechanic) on top of the first (does the mechanic work at all) — this compounds risk at
  launch rather than isolating it. The Decision Log's trial-conversion research (44–45% conversion
  at 5+ day trials, RevenueCat) was benchmarked against the tested price point; a materially higher
  price at first launch is testing an assumption the trial-conversion data doesn't cover.
- **Grandfathering solves "we can raise it later" cleanly — there's no forced first-mover cost to
  waiting.** Because Apple's price-preservation mechanism (§1, §4) lets Tithe move existing members
  to a new price for new subscribers only, with zero engineering cost beyond the App Store Connect
  console, there's no structural penalty to launching at status quo and raising price once real
  retention/engagement data exists to make the raise evidence-based rather than a bet on an
  argument. The optionality to raise later is nearly free; the optionality to *lower* price later
  (if $14.99 turns out to suppress trial starts) is reputationally costly, since it reads as
  "backing down," which is precisely the "price is the price" spine (§9 principle) the brand has
  committed to never showing weakness on.

---

## 6. Churn-sensitivity table — what retention each scenario needs to beat status quo LTV

**Method:** simplified perpetuity LTV = (blended net/member-year) ÷ (annual churn rate), the
standard subscription-LTV approximation (ignoring discounting for clarity — directionally correct,
not precise to the decimal for a document with no real cohort data to calibrate against anyway).
"Break-even churn" = the maximum annual churn rate a given scenario can sustain while its LTV still
equals or exceeds Scenario A's LTV at a **reference churn rate of 35%/year** (chosen as a plausible
point just under the North Star's "well under 40%" retention bar, §7 — not a prediction, a
reference point for comparison across scenarios).

**Scenario A reference LTV (60/40 mix, 35% annual churn):** $81.56 ÷ 0.35 = **$233.03**
**Scenario A reference LTV (80/20 mix, 35% annual churn):** $74.77 ÷ 0.35 = **$213.63**

| Scenario | Blended net/yr (60/40) | Break-even churn vs. Scenario A (60/40) | Blended net/yr (80/20) | Break-even churn vs. Scenario A (80/20) |
|---|---|---|---|---|
| A — status quo | $81.56 | 35.0% (reference) | $74.77 | 35.0% (reference) |
| B — $12.99/$99 | $103.49 | **44.4%** (churn can rise to this and still match A's LTV) | $93.82 | **43.9%** |
| C — $14.99/$119 | $121.85 | **52.3%** | $111.50 | **52.1%** |

**Reading this table correctly matters more than the numbers themselves.** This says Scenario C
can tolerate churn rising all the way to ~52% per year and *still* match Scenario A's LTV at a 35%
reference churn — which sounds like enormous headroom, and directionally it is real: a higher price
point is genuinely more forgiving of churn, because each retained member is worth more per year
before they leave. **But this cuts both ways and the table should not be read as "therefore raise
price."** It equally says: if a *higher* price *causes* churn to rise even partway toward that
ceiling (a real risk the counterargument in §5 names — an unproven, more-expensive ask to an
unproven audience) — the two effects (higher net-per-member, higher churn) could net out to
roughly the same or worse LTV than staying at status quo. **The table quantifies the tradeoff; it
does not resolve which side of the tradeoff wins**, because that depends on whether raising price
*causes* meaningfully higher churn, which is not something this document — or any document without
real cohort data — can determine.

**The one firm, defensible read from this table:** the downside case for any price increase is
much narrower than the upside case makes it look. Scenario C only needs churn to stay *below*
~52% to beat status quo, and the North Star's own retention bar is "well under 40%" — meaning if
Tithe hits its own stated retention target at all, every scenario above beats status quo on pure
LTV math, regardless of which price is chosen. **The real risk is not "will retention support a
higher price" — on this math, it clearly can. The real risk is whether raising price suppresses
trial starts and conversions in the first place, which this LTV table cannot see, because it starts
counting only from an already-subscribed member.** That funnel risk is real and unmodeled here —
flagged, not resolved.

---

## 7. Recommendation, with the counterargument stated fairly

**Recommendation: hold status quo ($9.99/$79.99) through initial launch and the first retention
cohort; build the grandfathering mechanism into the launch plan now, as a standing option, not a
committed near-term action.**

**Reasoning, in order of weight:**

1. The Decision Log's positioning logic (§3, §5) is a real, considered argument, not an oversight —
   it was built on the mechanic's own tangible-value math ("the subscription pays for itself with a
   single redirect"), which doesn't strengthen with a higher membership price. Overriding a locked
   decision requires a materially stronger case than "the research suggests it," and the case here
   is genuinely two-sided (§5), not one-sided.
2. Raising price now stacks an unproven pricing assumption on top of the far larger, already-named
   unproven assumption in the product itself — whether the target audience arms a real consequence
   at all (Competitive Landscape §6 item 6, the Margot paradox). Isolate the variable being tested
   at launch; don't test two at once.
3. Grandfathering is close to free (§1, §4) and directional (§6) math shows every scenario clears
   status-quo LTV once Tithe hits its own stated retention bar — meaning **the option to raise
   price later, once real retention and consequence-engagement data exist, costs almost nothing to
   preserve and converts the pricing decision from a bet on an argument into a decision informed by
   real cohort data.** There is no "waiting too long" cost here the way there might be in a
   fast-moving competitive category — Tithe's own thesis is that this is a slow-compounding brand
   business (§9), and a launch-price decision should match that time horizon, not a growth-hacking
   one.

**The strongest counterargument, stated as strongly as it deserves:** the Competitive Landscape
research is not wrong that $9.99 is genuinely an awkward middle, and there is a real cost to
under-signaling that compounds the *longer* it's left uncorrected, not just at launch. Every month
Tithe operates at a mid-market utility-app price point while claiming a luxury-house register is a
month the brand's own pricing is working against its stated positioning, and "we'll fix it later
with grandfathering" is a real deferral, not a neutral one — it means the first cohort, including
the founding-member cohort the North Star doc treats as culturally load-bearing ("the first hundred
stay named and numbered the way a first edition stays a first edition," §2), joins at a price the
brand's own research calls too cheap to be taken at face value as luxury. If price genuinely is
information (Competitive Landscape P7), then the founding cohort — the members whose provenance
matters most — are the ones anchored to the weakest price signal in the company's history, at
exactly the moment the brand has the least other proof (no essays read by outsiders yet, no room,
no waitlist) to compensate for it. **This is a real cost of the recommendation above, not a
strawman, and the founder should weigh it as such rather than treating "hold status quo" as a
free or obviously safe choice.**

---

## 8. Divergences from the Decision Log, summarized

- **No locked price is overridden here.** Status quo ($9.99/$79.99) remains the recommendation.
- **DIVERGES FROM DECISION LOG (in framing, not in locked price):** the Log's positioning
  rationale ("position between Freedom and Opal") predates the Competitive Landscape research
  (2026-03-17 vs. 2026-07-06) and could not have addressed the luxury price-signal argument the
  newer research raises. This document treats that gap as worth a conscious re-affirmation, not a
  silent inheritance — the founder should know the original rationale was written without the
  newer counter-evidence in view, even though this document's own recommendation happens to land
  on the same price.
- **No divergence on discount/sales policy** — this document's grandfathering mechanics are
  explicitly built to avoid ever reading as a discount or sale, consistent with both the Log and
  the North Star doc.
- **Refinement, not divergence, on Apple's fee schedule:** the North Star doc's illustrative
  "15%→30%" framing (§7) describes the state *after* Tithe crosses $1M in proceeds; at current
  scale the accurate number is a flat 15% under the Small Business Program (§1). This doesn't
  contradict the North Star doc — it was written as a scale-out illustration — but any near-term
  unit-economics model should use 15% flat, not the blended 30%/15% figure, until Tithe is
  materially closer to the $1M proceeds line.

---

## 9. What this document cannot tell you

- **No real churn, conversion, or consequence-engagement data exists yet.** Every LTV and
  break-even figure in §6 is a sensitivity table, not a forecast — it exists so the founder can ask
  "is this achievable" against the North Star's own stated retention target, not to predict an
  actual number.
- **Whether a higher price suppresses trial starts is unmodeled and unmodelable without live data.**
  This is flagged explicitly in §6 and §7 as the actual open risk — not the LTV math, which
  favors higher price scenarios once a member is retained, but the funnel-entry question, which
  this document has no data to address.
- **Any live price change, and the founding-member grandfather mechanics specifically, should be
  reviewed with counsel/finance on revenue-recognition treatment** before execution — annual
  subscription revenue recognition (deferred-revenue schedules) and any grandfathering cohort
  accounting are accounting-standard questions, not modeled here, consistent with the North Star
  doc's own flag ("annual-subscription... revenue recognition needs an accountant," §7).
- **This document does not model discounts, sales, or win-backs of any kind, by design** — per the
  task's explicit constraint and both source documents' price-integrity stance. If that stance is
  ever revisited, it needs its own document, not an addendum to this one.

---

*All Apple fee-schedule facts cited inline and verified 2026-07-06 — re-verify before any
submission-facing or investor-facing use, as Apple's schedule has changed multiple times
historically. All competitor pricing reused from `.planning/research/COMPETITIVE-LANDSCAPE.md`
(compiled 2026-07-06) rather than re-verified independently here — see that document's own
confidence notes (§7) for per-competitor caveats.*
