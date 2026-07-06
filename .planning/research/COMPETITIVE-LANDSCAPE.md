# TITHE — COMPETITIVE LANDSCAPE

*Track 2 research deliverable · compiled 2026-07-06 · all pricing/claims re-verified via web search on this date unless flagged in Confidence Notes.*
*Scope: (1) focus/commitment/wellbeing competitors, (2) luxury-membership mechanics worth translating, (3) the intention-economy thesis and Tithe's claim to it. Documentation only — no implementation proposals.*

---

## 1. Positioning map

Two axes. **X — stakes hardness:** what actually happens when you fail. **Y — brand register:** how the product speaks and dresses.

```
BRAND REGISTER
(considered /
 premium /            ┌────────────────────────────────────────────────────────┐
 editorial)           │                                          ★ TITHE       │
      ▲               │                                    (money to your own  │
      │               │                                     future · charity · │
      │               │                                     verified sweat)    │
      │               │                 Brick ▪ Unpluq                         │
      │               │              (object-as-friction,                      │
      │               │               minimal-consumer)                        │
      │               │                                                        │
(polished             │        Opal                          BePresent         │
 consumer)            │   (slick but gamified:            (money stakes +      │
      │               │    gems, streaks, milestones)      XP/prizes — stakes  │
      │               │        Jomo   Roots                 wearing a varsity  │
      │               │                                     jacket)            │
      │               │   one sec                                              │
      │               │  (science-backed pause)                                │
      │               │                                                        │
(gamified /           │  Finch          Forest · Flora                         │
 cute)                │ (no stakes,    (symbolic loss:                         │
      │               │  pet + praise)  tree dies; Flora adds                  │
      │               │                 opt-in $ to charity)                   │
      │               │                                                        │
(utility /            │  ScreenZen      Freedom            Focusmate           │
 tool)                │  (free pause)  (hard block,       (human witness)      │
      │               │                 cross-platform)    stickK · Beeminder  │
      │               │                                   (raw commitment      │
      │               │                                    contracts, $ lost)  │
      │               └────────────────────────────────────────────────────────┘
      └──────────────────────────────────────────────────────────────────────▶
        none /        symbolic        friction         restriction     REAL-WORLD
        positive-only (virtual loss)  (pause/object)   (hard block)    CONSEQUENCE
                                                                       (money, body,
                                                                        witness)
                                                          STAKES HARDNESS
```

**The read:** the right column (real stakes) is occupied only by utility-register products (stickK, Beeminder, Forfeit, Focusmate) and one gamified one (BePresent). The top row (considered/premium register) is occupied only by soft-friction products (Brick, Unpluq — and they are hardware-minimal, not luxury). **The top-right cell — hard, real-world consequence delivered in a luxury register — is empty. That is Tithe's cell.** The second structural gap: every money-stakes product routes forfeited money *away* from the user (charity, anti-charity, the company itself, a prize pool). No shipping product routes it to the user's own savings/investments. Tithe's me-to-me ACH consequence is mechanically unoccupied territory.

---

## 2. Per-competitor briefs

### 2.1 Opal — the category's commercial ceiling
- **Mechanic:** iOS Screen Time API blocking with schedulable sessions, "Deep Focus" (harder-to-bypass) mode, focus scores, gems, streaks, milestone rewards. ([opal.so](https://www.opal.so/))
- **Price:** $99.99/yr ($8.29/mo effective), $19.99/mo monthly, $399 lifetime. ([opal.so/pricing](https://www.opal.so/pricing), [blok.so review](https://www.blok.so/resources/opal-app-review-is-it-worth-100-year-for-screen-time-management))
- **Scale:** ~5M downloads, >1M DAU, ~$10M ARR, profitable with ~11 people; raised ~$7.6M (seed) + reported later $10M. ([Speedinvest](https://www.speedinvest.com/knowledge/scaling-smart-how-opal-built-a-10m-arr-business-in-just-2-years), [RevenueCat/Sub Club](https://www.revenuecat.com/blog/growth/kenneth-schlenker-sub-club-podcast-2026/), [TechCrunch 2021](https://techcrunch.com/2021/01/26/opal-raises-4-3-million-for-its-digital-wellbeing-assistant-for-iphone/), [Crunchbase](https://www.crunchbase.com/organization/opal-4768))
- **Positioning:** "The #1 Screen Time App" — polished, mass-consumer, self-improvement.
- **Does well:** best-in-class iOS execution; proved a hard paywall works in this category ($0→$5M ARR with six people); proved consumers pay ~$100/yr for attention control.
- **Leaks:** gamification bloat — reviewers cite "streaks and gems make the emotional work of changing behaviour feel performative" as a churn reason; price resentment ("$100/yr for a blocker"); Android an afterthought with ads on free tier; every block is ultimately bypassable software. ([calmloop](https://www.calmloop.app/en/opal-app-alternative), [screenbuddy](https://www.screenbuddyapp.com/blog/opal-app-review), [tryhugo](https://www.tryhugo.app/blog/opal-app-review-2026))
- **Consequence relationship:** soft friction + symbolic scores. No real stakes anywhere.
- **Tithe takes:** Opal is the price-anchor proof (members pay $99/yr for *less* than a real consequence) and the cautionary tale — its own users name the gamification as the thing that cheapens it. Tithe's refusal of gems/streaks is not a handicap; it is the differentiator Opal's churners are asking for.

### 2.2 one sec — the evidence-backed pause
- **Mechanic:** intercepts the target-app open with a breathing exercise/friction task before allowing entry. Peer-reviewed: PNAS 2023 study found users abandoned 36% of app-open attempts and attempted 37% fewer opens by week six. ([PNAS](https://www.pnas.org/doi/10.1073/pnas.2213114120), [one-sec.app/research](https://one-sec.app/research/))
- **Price:** ~$19/yr Pro; free tier = one target app. ([blok.so](https://www.blok.so/resources/one-sec-app-review-does-adding-friction-actually-reduce-screen-time), [tutorials.one-sec.app](https://tutorials.one-sec.app/en/articles/3036418))
- **Does well:** cheapest credible intervention; 100K+ five-star ratings; the only competitor with a publishable RCT-grade citation.
- **Leaks:** the "one more minute" bypass makes it "almost useless for anyone with impulse-control challenges" ([screenbuddy](https://www.screenbuddyapp.com/blog/one-sec-app-review)); indie-scale product, no world around it; works on habit, not on addiction or ambition.
- **Consequence relationship:** pure friction. Failure costs nothing.
- **Tithe takes:** the PNAS finding is quietly enormous for Tithe's shield moment — *a pause alone kills a third of impulses*. Tithe's shield inherits that free win before the consequence is ever needed. Also a warning on price perception: at $19/yr, one sec sets the floor for "friction-only" value. Tithe cannot be priced like friction; it must be priced like membership, which it is.

### 2.3 Brick — friction as an object
- **Mechanic:** $59 NFC totem; tap to block a chosen app-set, must physically return to the Brick to unblock. Five lifetime "Emergency Unbricks." ([NBC Select](https://www.nbcnews.com/select/shopping/brick-phone-app-blocker-review-rcna259740), [Consumer Reports](https://www.consumerreports.org/electronics-computers/cell-phones/can-brick-solve-my-screen-time-problem-a3152096219/))
- **Price:** device $49–59 one-time; app free; no subscription.
- **Does well:** "the only mainstream blocker with genuine physical friction" — spatial distance as consequence; no-subscription honesty buys goodwill; strong word-of-mouth/TikTok organic growth.
- **Leaks:** commodity industrial design ("if you were hoping for something premium-looking, it might underwhelm" — [heather-grace.com](https://www.heather-grace.com/blog/i-tried-brick-my-review-and-discount)); browser workarounds documented; no desktop coverage; one-time purchase = no recurring revenue to fund depth.
- **Consequence relationship:** friction made physical; still no stakes — failure costs a walk to the kitchen.
- **Tithe takes:** Brick validates the vision doc's screenless-object instinct (§5) — people pay for a physical token of intention. But Brick monetizes the object *instead of* a relationship. Tithe's future object should be an edition inside a membership, not a gadget with an app attached. Also: Brick's aesthetic gap is an open goal.

### 2.4 Unpluq — Brick with a subscription
- **Mechanic:** NFC tag as physical key to unlock blocked apps; 7 barrier types. **Price:** $26.50 tag + $66/yr Premium. Claims avg. 1h20m/day screen-time reduction. ([unpluq.com](https://www.unpluq.com/products/unpluq-tag), [whatifididnt.com](https://whatifididnt.com/blog/unpluq-review/))
- **Leak:** charging a subscription for what Brick sells once creates persistent "why am I paying rent on a keychain" resentment in reviews. **Tithe takes:** if you charge recurring, the recurring thing must be alive (community, intelligence, world) — not a static unlock method.

### 2.5 Forest — the symbolic-loss ancestor
- **Mechanic:** start a session, a virtual tree grows; leave early, it dies. Coins → cosmetic tree species; partner Trees for the Future plants real trees. ([forestapp.cc](https://forestapp.cc/))
- **Price:** $3.99 one-time iOS; free-with-ads Android. ([productivewithchris](https://productivewithchris.com/tools/forest/))
- **Does well:** the most legible consequence metaphor ever shipped in this category; enormous installed base; real-tree planting gave the symbol a body.
- **Leaks:** academics literally wrote the paper on its contradiction — *"the design and paradoxes of gamified digital disconnection"* ([ResearchGate](https://www.researchgate.net/publication/385812746_Stay_focused_and_grow_a_Forest_The_design_and_paradoxes_of_gamified_digital_disconnection)): an anti-phone app that needs you engaged with the app. Adults age out of the cuteness; monetization friction on Android.
- **Consequence relationship:** symbolic only. A dead pixel-tree is grief-flavored, not costly.
- **Tithe takes:** Forest proved loss aversion works even at symbolic intensity — Tithe's real-money version is the same psychology with the theater removed. Do not take: the mascot-economy. The lamb appears once; it is never a Tamagotchi.

### 2.6 Flora — the honor-system money stake
- **Mechanic:** Forest-like tree sessions, plus **"Flora Price"**: opt-in real-money bet on a session; if you kill the tree *and confirm it*, you're charged, and the money funds tree-planting via Trees for the Future / Eden Reforestation. Also Flora Care: $1.99–$9.99/yr recurring tree-planting. ([flora.appfinca.com](https://flora.appfinca.com/en/), [nerdynav](https://nerdynav.com/forest-vs-flora-pomodoro/), [trees.org](https://trees.org/sponsor/flora/))
- **Does well:** first consumer proof that people will voluntarily arm a real-money stake on a focus session.
- **Leaks:** the charge fires only on self-confession ("you are not charged unless you confirm you killed a tree") — the consequence is theater the moment you decline to confirm; free app, thin business; zero brand gravity.
- **Consequence relationship:** real money, honor-enforced, charity-directed.
- **Tithe takes:** the honor-system hole is the whole lesson. A consequence that requires self-report is an intention, not an architecture. Tithe's rail-executed, watch-verified consequence is Flora Price with a spine.

### 2.7 Freedom — the incumbent utility
- **Mechanic:** cross-platform (Mac/Windows/iOS/Android) app+website blocklists, scheduled/recurring sessions, Locked Mode. **Price:** $8.99/mo, $39.96/yr, Forever $159.99–199 (perpetually "on sale"). ([freedom.to/premium](https://freedom.to/premium), [getapp](https://www.getapp.com/marketing-software/a/freedom/pricing/))
- **Does well:** the only real cross-device answer (Tithe's admitted gap until Mac/iPad ships); trusted by a writer/professional demographic; simple, honest tool.
- **Leaks:** dated brand energy; discount-forever pricing erodes price integrity; blocking is adversarial — a "war of attrition" product in exactly the sense Tithe's thesis names; no community, no world, no why.
- **Consequence relationship:** restriction, not consequence. Failure = turning the blocker off.
- **Tithe takes:** Freedom's perma-discounting is the anti-model for §7's "the price is the price." And its cross-platform coverage is the single most legitimate feature envy Tithe should feel — sessions that don't follow you to the laptop leak meaning.

### 2.8 ScreenZen — the free-floor
- **Mechanic:** free pause-before-open with schedules, per-app limits, gesture unlocks. Donation-supported. ([screenzen.co](https://screenzen.co/), [WhistleOut](https://www.whistleout.com/CellPhones/Guides/screenzen-app-review))
- **Does well:** genuinely free and genuinely liked; testers report Instagram from 8h/wk to 1h.
- **Leaks:** "doesn't block apps — it delays them"; no business model = no depth; utilitarian to the bone.
- **Consequence relationship:** friction only.
- **Tithe takes:** ScreenZen is why Tithe must never sell *blocking* as the value. Blocking is free now. The membership sells consequence, identity, and the room — things a donation app can't give.

### 2.9 Jomo & Roots — the fast-followers
- **Jomo:** rule-flexible iOS blocker; free tier; $29.99/yr; $99.99 lifetime; strict mode; earn-time-by-walking templates. 4.8★/5k+ ratings. Leaks: auto-renew complaints ("charged $34.99 while it sat unused"), "rewards tinkerers and frustrates everyone else," post-update blocking bugs. ([App Store](https://apps.apple.com/us/app/jomo-screen-time-blocker/id1609960918), [coldiq](https://coldiq.com/tools/jomo), [TapSmart](https://www.tapsmart.com/apps/review-jomo/))
- **Roots:** freemium blocker with Balance Score, Monk Mode, uninstall protection — *and streaks, challenges, "Digital Dopamine"*. Refund-guarantee + needs-based pricing are humane touches. Leaks: bugginess in blocking/tracking; gamification stack. ([getroots.app](https://www.getroots.app/pricing), [App Store reviews](https://apps.apple.com/us/app/roots-screen-time-control/id6446800962?see-all=reviews&platform=iphone))
- **Tithe takes:** both show the mid-market is crowded, feature-race-y, and differentiated by nothing durable. Jomo at $29.99/yr also brackets Tithe's $79.99 from below; the delta must be visibly *worlds*, not features.

### 2.10 Finch — the anti-Tithe (and the audience-adjacent one)
- **Mechanic:** self-care pet: journaling, mood tracking, micro-goals; the bird grows on positive reinforcement only — explicitly no penalties ever. **Price:** free core; Finch Plus ~$70/yr. ([Internet Matters](https://www.internetmatters.org/advice/apps-and-platforms/wellbeing/finch/), [Selfpause](https://www.selfpause.com/resources/finch))
- **Does well:** the most-loved product in wellbeing; shame-free design earns fierce loyalty in a female-skewing audience demographically adjacent to Margot.
- **Leaks:** even praise-only gamification produces pressure — users report streak guilt and stone-collection obligation ([aidorable](https://www.aidorable.ai/blog/finch-self-care-pet-app)); zero behavior-change teeth; cuteness caps the price and the seriousness.
- **Consequence relationship:** none, by principle. The opposite pole.
- **Tithe takes:** Finch proves the warm register retains — and proves *any* engagement mechanic, even a kind one, eventually reads as a leash. Tithe's warmth must live in language, materials, and dignity, never in a creature that misses you.

### 2.11 Focusmate — consequence as witness
- **Mechanic:** booked 25/50/75-min silent video co-working with a stranger; the stake is a human expecting you. **Price:** 3 sessions/wk free; $8/mo annual. ([focusmate.com/pricing](https://www.focusmate.com/pricing/))
- **Does well:** social stakes with near-zero infrastructure; beloved by ADHD users; cheap.
- **Leaks:** logistics (scheduling, camera fatigue); no brand aspiration; consequence evaporates if you stop booking.
- **Tithe takes:** direct evidence for the "chosen witness" consequence currency in the vision's engine roadmap (§3) — presence of another person is a real stake, and Tithe's Room can hold it with more dignity than a Zoom grid.

### 2.12 stickK — the commitment-device ancestor
- **Mechanic:** Yale behavioral economics (Karlan/Ayres, 2008): sign a Commitment Contract, set stakes, name a referee; failure charges your card, money to charity, **anti-charity** (a cause you hate), or a person. Claims up to 3x success-rate lift. ([stickk.com/tour](https://www.stickk.com/tour), [FAQ](https://www.stickk.com/faq/stakes/Commitment+Contracts))
- **Price/model:** free to consumers, no cut of stakes; revenue is B2B corporate-wellness portals — ~$1.8M/yr as of mid-2025. ([workplaces.stickk.com](https://workplaces.stickk.com/), [LeadIQ](https://leadiq.com/c/stickk/5a1d8d9c54000052007428b3), [Wikipedia](https://en.wikipedia.org/wiki/StickK))
- **Does well:** invented the category's intellectual foundation; the anti-charity remains the sharpest loss-aversion device ever productized; referee = social verification layer.
- **Leaks:** consumer product frozen circa 2012 — web-first, self-report + referee verification, zero automation, zero brand warmth; 17 years in, still ~$1.8M revenue: proof that *mechanism without world doesn't compound*.
- **Consequence relationship:** hard stakes, self/referee-verified, never routed to the user's own benefit (paying yourself is explicitly not offered — it would gut the incentive under their model).
- **Tithe takes:** stickK is the proof-of-mechanism and the proof-of-limits. Tithe's divergence — automatic verification (rails, HealthKit) and the *self-beneficial* consequence — resolves stickK's two structural weaknesses (verification friction, punitive-only stakes). The anti-charity is powerful but shame-adjacent; it fails §9's "never punitive" test. Leave it.

### 2.13 Beeminder — stakes for the quantified-self priesthood
- **Mechanic:** graph your goal against a Bright Red Line fed by integrations; derail and you're charged an escalating pledge: $5→$10→$30→$90→$270→$810→$2,430→$7,290. **Beeminder keeps the money** — derailment revenue is the business model, plus premium plans. ([beeminder.com/money](https://www.beeminder.com/money), [help: pledges](https://help.beeminder.com/article/20-how-much-do-i-pledge-on-my-goals))
- **Does well:** deepest automation/integration layer in commitment tech; radical transparency (they blog their own perverse-incentive problem and argue "derailing is not failing"). ([blog.beeminder.com/incentalign](https://blog.beeminder.com/incentalign), [/defail/](https://blog.beeminder.com/defail/))
- **Leaks:** they profit when you fail, and no amount of essays fully launders that; self-described nerd tool with a dated UI; exponential pledges read as cruelty to outsiders.
- **Consequence relationship:** the hardest recurring stakes in consumer software — collected by the house.
- **Tithe takes:** Beeminder is the single most useful *contrast object* for Tithe's business section: "our revenue does not grow when members fail" is a sentence Beeminder structurally cannot say. Use the contrast (internally, in positioning logic — never as a public attack; the brand doesn't punch).

### 2.14 Forfeit — stakes with a drill sergeant's voice
- **Mechanic:** stake money on any task with a deadline; prove completion via photo/video/GPS/health-data/screen-block; fail and the card is charged (Stripe pre-auth captured). "Overlord" AI accountability chatbot, tunable to "brutal honesty." Claims 20k+ users, 94% success across 75k+ goals. ([forfeit.app](https://www.forfeit.app/), [App Store](https://apps.apple.com/us/app/forfeit-habit-contracts/id1633125787))
- **Price/model:** subscription ~$7.99–12.99/mo required to set forfeits; forfeited money destination has been described as 100%-to-GiveDirectly at launch ([Product Hunt](https://www.producthunt.com/products/forfeit)) but current marketing leans "we take your money" ([Fondo](https://fondo.com/blog/forfeit-launches)) — see Confidence Notes.
- **Does well:** verification engineering (AI + human photo review, health-data sync) is the most advanced consequence-verification stack shipping; proves subscription + stakes can coexist.
- **Leaks:** the register is punitive machismo — "Overlord," "we take your money," "emails your dad." It sells discipline as domination; churn risk when shame stops being funny; trust question over fund destinations.
- **Consequence relationship:** hard, verified, punitively framed.
- **Tithe takes:** Forfeit's verification stack is the technical bar for the fork/settlement moments. Its voice is the perfect negative image of Tithe's clear register: same money movement, opposite dignity. "You set this consequence — we're just keeping your word" vs. "Overlord took your money."

### 2.15 BePresent — the closest mechanical neighbor
- **Mechanic:** screen-time commitments you can back with a **monetary stake — overshoot and the stake's gone** — wrapped in streaks, XP, group "BEAST MODE" sessions, sponsored rewards (Headspace, ClassPass), $1,000-prize challenges. **Price:** ~$59.99/yr after trial. ([App Store](https://apps.apple.com/us/app/bepresent-screen-time-control/id1644737181), [bepresentapp.com](https://www.bepresentapp.com/), [Plugged In review](https://www.pluggedin.com/blog/bepresent-screen-time-app-review/))
- **Does well:** it already ships stake-on-screen-time on iOS — the mechanic's feasibility and App Store survivability are demonstrated.
- **Leaks:** identity crisis — real-money gravity dressed in summer-camp gamification; stakes flow to the company/prize economy, not the user's future; rewards are sponsor coupons (the attention economy sneaking back in through the prize door).
- **Consequence relationship:** real money + gamified everything.
- **Tithe takes:** BePresent is the copycat-question made flesh: the mechanic alone, without the refusal, becomes *this*. It is also useful precedent that Apple has approved stake-forfeiture on screen-time commitments (see §5 policy risk — precedent, not immunity). A smaller entrant, Real Stake ([App Store](https://apps.apple.com/us/app/real-stake-habit-discipline/id6749678473)), signals more of the same coming.

### 2.16 Non-competitors worth one line each
- **Rocky.AI** — B2B/white-label AI leadership-coaching platform (~$10/user/mo, coach-pays); different market, no overlap beyond the word "coach." ([rocky.ai/pricing](https://www.rocky.ai/pricing))
- **Clearspace** — YC-backed; pay the toll in pushups/squats/steps to unlock apps; free for students, avg. IAP ~$37 ([YC](https://www.ycombinator.com/companies/clearspace), [apptail estimate](https://apptail.io/app/clearspace-reduce-screen-time-nvz/united-states)). Direct precedent for the bodily-consequence currency; buggy rep-counting shows verification is the hard part.
- **Yondr** — B2B phone-locking pouches: 3M+ students, all 50 states, 48 countries; 58% of countries now have national school-phone policies (vs 24% in June 2023). Not a competitor; the strongest institutional evidence that phone-absence is becoming policy, not preference. ([Businesswire 2026](https://www.businesswire.com/news/home/20260413255451/en/As-Yondr-Reaches-3-Million-Students-Worldwide-New-Report-Tracks-the-Impact-of-a-Phone-Free-Education), [Fast Company](https://www.fastcompany.com/90977982/yondr-graham-dugoni-live-events-school-cellphone), [NBC](https://www.nbcnews.com/business/consumer/schools-spend-millions-yondr-pouches-store-cellphones-rcna230454))

### 2.17 Category-level leak (applies to nearly all of the above)
Resolution-cohort economics: self-improvement apps see 3–4x signups in January, 50–70% cohort decay by March, and Feb–Mar churn at 2–3x baseline ([retentioncheck benchmarks](https://retentioncheck.com/churn-benchmarks/fitness-apps)). Every subscription competitor above rides that wave and pays for it; most respond with the exact retention mechanics (streak guilt, win-back discounts, notification pressure) Tithe forbids. This is the industry's open wound and Tithe's stated do-not-copy list in one dataset.

---

## 3. Luxury-membership principles (and the Tithe translation)

Nine named principles. Each: the house that proves it, the evidence, the digital translation — gimmick-free.

**P1 · Scarcity is manufactured upstream, never advertised.** *Hermès.* No ads for Birkin/Kelly, no e-commerce, no official waitlist — allocation flows through relationship and purchase history ($10–20k of house spend before a bag is offered); production is deliberately capped. ([AMW](https://amworldgroup.com/blog/how-hermes-turned-scarcity-and-silence-into-the-ultimate-luxury-power-move), [Romestation](https://romestation.ca/blogs/news/the-truth-about-the-hermes-waiting-list-how-it-really-works)) → **Tithe:** the invite is the allocation. Never announce caps, never count down seats, never "limited spots" banners — scarcity is practiced in the mechanism (three invites, numbered cohorts) and never performed in the marketing.

**P2 · The mark precedes explanation.** *Hermès' horse; The Row's logolessness.* The Row sells a $550 logo-free t-shirt and barely posts; identification happens through form, not labels. ([Kellogg](https://www.kellogg.northwestern.edu/academics-research/research/detail/2025/the-row-can-quiet-luxury-grow-without-becoming-loud/), [FashionUnited](https://fashionunited.com/news/fashion/the-row-and-strategic-power-of-silent-marketing/2025122969797)) → **Tithe:** already canon (lamb ubiquitous outside, once inside). The competitive note: *no focus app has a mark at all* — the lamb is an unclaimed asset class in this category.

**P3 · Small rooms, remembered names.** *Aman.* Resorts average ~35 keys; no signage, no gold leaf; staff remember returning guests; "Aman junkies" plan lives around properties — all without advertising. ([CoStar](https://www.costar.com/article/914617292/luxury-brand-aman-builds-loyalty-with-focus-on-service), [EHL Insights](https://insights.ehl.edu/aman-hospitality)) → **Tithe:** the founding hundred stay named and numbered forever; Community ships small and dignified rather than large and loud. Retention through being *known*, not through being *scored*.

**P4 · No loyalty program is the loyalty program.** *Aman again* — it has never run one ([StarsDesk](https://www.starsdesk.com/blog/aman-loyalty-what-exists-what-doesnt-amp-how-to-maximize-value)). → **Tithe:** the Ledger is memory, not points. This principle is the luxury-world proof that refusing streaks is not commercial self-harm — the most-retained brand in hospitality retains on meaning alone.

**P5 · The waitlist is part of the product.** *Soho House.* 111,000-person waitlist against ~212k members; membership $1,950–$4,500/yr US; under-27 tier feeds the pipeline; founders sit on curation committees. ([The Caterer](https://www.thecaterer.com/news/soho-house-waitlist-hits-100000-as-member-spending-slows), [sohohouse.com/pricing](https://www.sohohouse.com/en-us/pricing), [Skift](https://skift.com/2022/08/17/soho-house-parent-touts-waitlist-and-retention-rates-at-pre-pandemic-level/)) → **Tithe:** entry that must be waited for or given by a member converts joining into an event. Caution in the same dataset: Soho House also shows the failure mode — expansion diluted the room ("member spending slows," losses persist). Gathering beats scaling; the vision already says so.

**P6 · Refuse the wrong customer, publicly if necessary.** *Equinox.* "We Don't Speak January" — on Jan 1, 2023 it refused new memberships outright, citing that resolution joiners quit within weeks while its own members retain at a claimed 95% with 2.8 visits/week; result: 504% brand-conversation lift, 2.4B earned impressions. ([The One Club](https://www.oneclub.org/awards/adcawards/-award/46930/equinox-we-dont-speak-january/), [Fast Company](https://www.fastcompany.com/90821120/equinox-weird-new-years-ban-marketing)) → **Tithe:** the paywall-as-filter and no-discount stance are the quiet version of this. Tithe never needs the stunt; it needs the spine — no January promos, no win-backs, ever. Refusal is retention strategy, not just taste.

**P7 · Price is information.** *Erewhon; Equinox.* Erewhon's tiers run $100/$200/yr up to Reserve status gated on ~$15k annual spend (reported ~$43k for NYC entry), converting groceries into rank; Equinox starts ~$230+/mo and says so plainly. ([Forbes](https://www.forbes.com/sites/dougmelville/2025/09/03/erewhon-is-coming-to-nyc-but-access-comes-with-a-36000-membership/), [CommsTrader](https://commstrader.com/lifestyle/erewhons-new-membership-tier-unlocks-ultra-luxe-benefits-for-shoppers-but-youll-have-to-spend-a-fortune/), [Goodfeed](https://www.goodfeed.com/Jlavraie25/story/equinox-s-january-1st-anti-campaign-when-pretentiousness-is-part-of-the-brand)) → **Tithe:** hold the price with total integrity — but reject Erewhon's *visible caste ladder*. One membership, one price, provenance (founding numbers) instead of tiers. Inside the room, no member outranks another; that is the difference between provenance and hierarchy.

**P8 · Silence as strategy.** *The Row.* Banned phones at its FW24 Paris show; hardly advertises; communicates sparsely and consistently, optimizing "long-term desirability over engagement metrics." ([Garnette Report](https://thegarnettereport.com/fashion/the-rows-no-phone-policy-is-peak-quiet-luxury/), [FashionUnited](https://fashionunited.com/news/fashion/the-row-and-strategic-power-of-silent-marketing/2025122969797)) → **Tithe:** publish when there is something to say; no launch-cycle noise; the app never shown on the grid. The Row is also *content* evidence: the most-discussed fashion show of the season was the one you couldn't photograph. Presence restriction generates its own coverage.

**P9 · Belonging is the growth engine.** *Private-club economics generally.* US club membership among 18–29s has doubled since 2016; the private-social-club market: ~$12.8B (2025) → ~$19.5B (2034); clubs grow via member-proposal and vetting, not acquisition funnels. ([Private Club Marketing](https://privateclubmarketing.com/6-emerging-u-s-markets-for-private-members-club-growth/), [Dataintelo](https://dataintelo.com/report/private-social-club-membership-market), [Hospitality Net](https://www.hospitalitynet.org/opinion/4129008/private-members-clubs-20-evolution-continues)) → **Tithe:** "[Name] thinks you belong here" is a proposal-and-vetting model in five words. The macro-trend says a generation is already re-learning to pay for vetted rooms; Tithe's Room arrives with the tide, not against it.

---

## 4. The intention economy — thesis, momentum, Tithe's claim

### The thesis, in three layers
1. **Diagnosis — attention as harvested commodity.** Tim Wu, *The Attention Merchants* (2016): the century-old model of every ad-funded medium is "free diversion in exchange for a moment of your time, sold in turn to the highest-bidding advertiser"; attention traded like "wheat, pork bellies, or crude oil"; the book closes on a call to reclaim one's own attention. ([Penguin Random House](https://www.penguinrandomhouse.com/books/234876/the-attention-merchants-by-tim-wu/), [Goodreads](https://www.goodreads.com/book/show/28503628-the-attention-merchants))
2. **Counter-model — intent belongs to the customer.** Doc Searls coined "the intention economy" (Linux Journal, 2006; book 2012; ProjectVRM at Harvard's Berkman Klein): markets where buyers are the scarce asset, customers control their own data, "dictate their own terms of service," and demand drives supply directly. ([Wikipedia](https://en.wikipedia.org/wiki/Intention_economy), [Searls' blog](https://doc.searls.com/2021/10/04/where-intention/), [Berkman Klein](https://cyber.harvard.edu/events/2012/05/searls))
3. **Reform movement — humane design.** Tristan Harris's "Time Well Spent" (2014) became the Center for Humane Technology; it pushed Apple into shipping Screen Time (2018) and mainstreamed the critique via *The Social Dilemma*. ([CHT impact](https://www.humanetech.com/impact-and-story), [Wikipedia](https://en.wikipedia.org/wiki/Center_for_Humane_Technology)) The reform layer created the OS APIs (Screen Time / Family Controls) that Tithe's product is literally built on.

### The 2024–26 escalation: from attention to intent
Cambridge researchers Chaudhary & Penn, in *Harvard Data Science Review* ("Beware the Intention Economy: Collection and Commodification of Intent via Large Language Models," Dec 2024), document an emerging "digital marketplace for commodified signals of intent" — LLMs positioned to "elicit, infer, collect… forecast, and ultimately manipulate, modulate, and commodify human plans and purposes." ([HDSR](https://hdsr.mitpress.mit.edu/pub/ujvharkk/release/1), [Fast Company ME](https://fastcompanyme.com/technology/frustrated-with-todays-attention-economy-youre-really-going-to-hate-what-comes-next/)) The cultural narrative is moving exactly one layer deeper than Wu: first they priced your attention; now they are pricing your *intentions*. A product whose entire function is that **you** price your own attention and **you** direct where the consequence flows is the precise consumer-side inverse of that paper — arriving on time.

### Momentum evidence (behavior, policy, market)
- **Policy:** 58% of countries now have national school-phone policies (24% in June 2023); US bell-to-bell school policies 60%→75% in one year; Yondr past 3M students. ([Businesswire](https://www.businesswire.com/news/home/20260413255451/en/As-Yondr-Reaches-3-Million-Students-Worldwide-New-Report-Tracks-the-Impact-of-a-Phone-Free-Education), [NBC](https://www.nbcnews.com/business/consumer/schools-spend-millions-yondr-pouches-store-cellphones-rcna230454))
- **Market:** screen-time-management software ~$3.8B (2025) → ~$9.7B (2034, 10.9% CAGR) ([Dataintelo](https://dataintelo.com/report/screen-time-management-software-market)); Opal alone: profitable $10M ARR at ~$100/yr price point ([Speedinvest](https://www.speedinvest.com/knowledge/scaling-smart-how-opal-built-a-10m-arr-business-in-just-2-years)).
- **Consumer behavior:** US feature-phone sales ~2.8M units/yr and rising, Canadian basic-phone sales +25% (2022→23), #BringBackFlipPhones ~60M TikTok views ([Accio trend digest](https://www.accio.com/business/dumbphone-trend) — low-authority, directional); 68% of luxury travelers report "digital exhaustion" as a booking motivation, 52% sought phone-free stays (2024, 14 markets) ([Hotel News Resource](https://www.hotelnewsresource.com/article135811.html)); luxury-events forecasting names "quiet is the ultimate status symbol" for 2026 ([Hospitality Net](https://www.hospitalitynet.org/news/4129757.html)).
- **Verification of the pause:** the PNAS one-sec study (36% of app-opens abandoned at a single moment of friction) is peer-reviewed proof the core behavioral bet is real. ([PNAS](https://www.pnas.org/doi/10.1073/pnas.2213114120))

### Tithe's authentic claim to the narrative
Three things make the claim legitimate rather than borrowed:
1. **Structural alignment, not stated values.** Membership revenue only; no ads, no data sale, no cut of any consequence; revenue does not grow when members fail. Beeminder's revenue *is* derailment; Forfeit markets "we take your money"; BePresent's rewards are sponsor placements. Tithe is the only stakes product whose P&L cannot be accused by its own users.
2. **The mechanic implements the literature.** Wu's "reclaim your attention" and Searls' "customer sets the terms" are, in Tithe, one screen: the member names the hour's worth and the consequence's destination. Priced attention isn't the marketing metaphor; it's the transaction log.
3. **The vocabulary preceded the product.** The Realness Renaissance published "The Intention Economy" (May 14, 2026) and eleven other essays before launch — the brand named the territory publicly before asking anyone to buy it (internal: strategy/03_account_strategy.md, essay archive). Cultural claims are earned by prior speech; Tithe has the receipts.

---

## 5. Where Tithe differentiates

1. **The empty cell.** Hard, real-world consequence × luxury register — no occupant (see map). Every stakes product is utilitarian or punitive; every premium-feeling product is toothless.
2. **The self-beneficial consequence.** Money to *your own* savings/investments is offered by no shipping competitor — stickK routes to charity/anti-charity/others, Beeminder and (at least rhetorically) Forfeit keep it, Flora plants trees, BePresent feeds a prize pool. "You lose the moment; you keep the money" is an unclaimed sentence.
3. **Business-model honesty as positioning.** "Tithe never takes a cut of a consequence" survives adversarial scrutiny; each stakes rival carries a perverse-incentive asterisk it must blog its way out of ([Beeminder does, at length](https://blog.beeminder.com/incentalign)).
4. **Refusal as retention design.** The category's leaks are uniform: gamification resentment (Opal, Roots, Finch), discount erosion (Freedom), auto-renew grievance (Jomo), shame register (Forfeit). Tithe's brand law forbids every one of those failure modes *a priori* — and Aman/Equinox prove restraint retains at luxury scale.
5. **The world.** Essays, lamb, editions, tables, the Room. No competitor has any world at all — not one owns a publication, an object, or a gathering. The moat isn't the feature set (clonable in a quarter, per the vision doc); it's that a venture-scale copier structurally cannot refuse growth mechanics.
6. **Female-skewing premium whitespace.** The stakes corner is culturally male (Overlord, BEAST MODE, pledge ladders); the warm corner (Finch) is consequence-free. Margot — a woman who wants teeth *and* dignity — is served by neither.
7. **Verified consequence.** Rail-executed ACH, Every.org-verified giving, watch-verified workouts: automatic where stickK is self-reported and Flora is honor-system. Trust is the product; verification is the trust.

## 6. Where Tithe is vulnerable

Honest list — each item is real and none is fully mitigated today.

1. **Single-platform + API fragility.** iOS-only at launch; the entire shield rests on Family Controls / Screen Time APIs that developers publicly describe as fragile: entitlement approvals stuck for weeks, extension memory capped at 6MB causing crashes, TestFlight testing blocked without distribution entitlements ([Apple dev forums](https://developer.apple.com/forums/thread/821157), [entitlement thread](https://developer.apple.com/forums/thread/809208), [developer guide](https://medium.com/@juliusbrussee/a-developers-guide-to-apple-s-screen-time-apis-familycontrols-managedsettings-deviceactivity-e660147367d7)). Apple has previously purged screen-time apps en masse (2019, MDM misuse). One policy memo in Cupertino can break the product's spine; Freedom-style cross-platform rivals don't carry this single point of failure.
2. **App Store policy on money-consequences.** The consequence charge must live outside IAP as a real-world service (per [3.1.3(e)](https://developer.apple.com/app-store/review/guidelines/): physical goods/services consumed outside the app must not use IAP). Guideline 3.2.1(viii) requires apps for "financial trading, investing, or money management" to be "submitted by the financial institution performing such services" with licensing — Tithe is not Dwolla, and a strict reviewer could invoke this; needs standing legal posture (flag to counsel, not solved here). Charity flows survive via 3.2.1(vi)/3.2.2(iv) only through an approved nonprofit platform (Every.org qualifies — dependency risk on that partner). A squinting reviewer could also smell 5.3 (real-money consequence ≠ gambling, but "consideration + chance + prize" pattern-matching is a review-roulette hazard). Mitigating precedent: BePresent and Forfeit ship stake-forfeiture on iOS today — precedent, not immunity.
3. **The copycat clock.** The vision doc concedes the mechanic clones in a quarter. BePresent already couples money stakes to screen-time on iOS; Forfeit has the verification stack; Opal has $10M ARR, 1M DAU, 11 employees, and the distribution to ship "Opal Stakes" in one release. Tithe's counter is the world and the refusal — real, but slow-compounding, and unproven as a defense in software (The Row's silence works partly because clothing is scarce by physics; code is not).
4. **Churn gravity.** The category retains like resolutions: 2–3x churn Feb–Mar, 50–70% January-cohort decay by March ([retentioncheck](https://retentioncheck.com/churn-benchmarks/fitness-apps)). The business needs membership-brand retention (churn well under 40%/yr per §7 of the vision) while refusing every standard retention lever (streaks, notifications, win-backs). Aman and Equinox prove restraint-retention *with physical rooms and $3k–$40k price points*; nobody has proven it at $79.99/yr in an app. This is the load-bearing bet.
5. **Price-signal squeeze.** $9.99/mo sits in an awkward middle: 4–5x one sec ($19/yr), 2.7x Jomo ($29.99/yr), yet too cheap to *price-signal* luxury the way Equinox ($230+/mo) or Soho House ($1,950+/yr) do — luxury pricing usually does the talking, and at $9.99 the brand must do all of it. Meanwhile ScreenZen is free and genuinely good; the "why pay at all" floor keeps rising.
6. **Consequence-engagement uncertainty (the Margot paradox).** The shipping stakes audience today is disproportionately male self-optimizers; the warm, female-skewing audience (Finch's) has been trained on shame-free, consequence-free design. Whether Margot arms a real-money stake at meaningful rates is the #3 metric in the vision's own business section and entirely unproven. If consequence engagement is low, Tithe is an expensive blocker with beautiful essays.
7. **Rail and partner dependencies.** Dwolla production approval pending (the vision names it "the long pole"); KYC adjudication failure states; $100 per-transfer cap limits stake ceilings; Plaid/Dwolla/Every.org are three partner-shaped single points of failure in the product's most sacred moment (the settlement). Per-event rail costs (~$0.30–0.50) scale with the exact behavior (armed consequences) the product must maximize.
8. **The empty-room problem.** Community as "intentional coming-soon" at launch means the luxury promise (the Room, belonging) trails the price. Soho House sells a building; at arrival Tithe sells a tab that says soon. The world-building must outrun member patience.

---

## 7. Confidence notes

- **Pricing is perishable.** All app prices checked 2026-07-06 via secondary sources and vendor pages; Opal ($99.99/yr / $19.99/mo / $399 lifetime), Freedom ($39.96/yr; Forever quoted variously $95.99–$199 across sources — Freedom discounts constantly), Jomo ($29.99/yr / $99.99 lifetime), BePresent ($59.99/yr), Finch Plus (£70.99/yr UK figure; USD typically ~$69.99), Focusmate ($8/mo annual). **one sec** shows conflicting figures ($19/yr per multiple 2026 reviews; historical $39.99 lifetime; vendor store page not directly confirmed) — treat as ~$20/yr.
- **Clearspace pricing** is an estimate (avg IAP $37.32 via apptail scraping); the company doesn't publish a clean price page.
- **Forfeit's fund destination is genuinely ambiguous:** Product Hunt launch materials say 100% of forfeits → GiveDirectly with no cut; later marketing says "we take your money"; there is also a *second, unrelated* app named Forfeit (forfeit.tech) with a 70/30 prize-pool split. Do not repeat any single version without direct confirmation from forfeit.app's current FAQ.
- **Claimed metrics from vendors** (Forfeit's 94% success rate; Unpluq's 1h20m saved; Equinox's 95% retention / 2.8 visits; Opal's "#1" claim) are marketing numbers, cited as claims, not facts. Soho House does **not** disclose a retention percentage — "high retention" is their language ([FY2024 results](https://www.businesswire.com/news/home/20250331564637/en/Soho-House-Co-Inc.-Announces-Fourth-Quarter-and-Fiscal-Year-2024-Results)).
- **Market-size figures are low-confidence.** Digital-detox-tourism estimates diverge absurdly ($1.2B→$4.8B vs $65B→$466B across research mills); screen-time-software ($3.8B, Dataintelo) and private-club ($12.8B, Dataintelo) figures come from second-tier research vendors — use directionally, never in investor materials without a primary source.
- **Dumbphone stats** (2.8M US units, +25% Canada, TikTok views) trace to aggregator/trend-mill content; directionally consistent with reputable coverage but not individually audited.
- **Erewhon NYC "$43k membership"** rests on a single Forbes piece dated 2025-09; the LA tier structure ($100/$200/spend-gated Premier ~$5k/Reserve ~$15k) is better corroborated.
- **Apple guideline text** quoted from the live guidelines page 2026-07-06; guideline numbering shifts across revisions — recheck before any submission-facing use. The 3.2.1(viii) exposure analysis is this researcher's read, **not legal advice**; route to payments counsel (per the vision doc's own professional-review flags).
- **Churn/retention benchmarks** (2–3x Feb–Mar churn, 50–70% cohort decay) are from a fitness-app benchmark site; the pattern is well-attested across consumer subscription literature but the specific percentages are category-adjacent, not screen-time-specific.
- Opal financials ($10M ARR, profitable, 11 people, 1M DAU) come from its investor (Speedinvest) and founder podcast appearances — believable, self-reported.
