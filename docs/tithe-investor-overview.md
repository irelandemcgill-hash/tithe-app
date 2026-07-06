# Tithe: Investor Overview & Go-To-Market Plan

**Prepared by:** Ireland McGill, Founder  
**Entity:** Tithe LLC (New York)  
**Date:** May 2026  
**Contact:** irelandemcgill@gmail.com | support@takeyourtithe.com  
**Web:** takeyourtithe.com  
**Companion documents:** NVA Brand Identity Deck, Tithe Market Research Reference

---

## Table of Contents

1. [Executive Summary](#executive-summary)
2. [The Problem](#the-problem)
3. [The Solution](#the-solution)
4. [How It Works](#how-it-works)
5. [Market Opportunity](#market-opportunity)
6. [Competitive Landscape](#competitive-landscape)
7. [Target Customer & Audience Sequencing](#target-customer--audience-sequencing)
8. [Business Model](#business-model)
9. [Go-To-Market Strategy](#go-to-market-strategy)
10. [Founder Voice & Thought Leadership](#founder-voice--thought-leadership)
11. [Channel Playbook](#channel-playbook)
12. [Product Status & Traction](#product-status--traction)
13. [Brand & Design](#brand--design)
14. [Technology & Architecture](#technology--architecture)
15. [Legal & Compliance](#legal--compliance)
16. [Financial Projections](#financial-projections)
17. [Risks & Counter-Positioning](#risks--counter-positioning)
18. [Team](#team)
19. [Use of Funds](#use-of-funds)
20. [Twelve-Month Operating Calendar](#twelve-month-operating-calendar)

---

## Executive Summary

Tithe is a premium iOS app that blocks distracting apps during focus sessions. If you break focus early, your attention doesn't disappear into the void. It redirects to something you've pre-committed to: a transfer to your savings account, a donation to a charity you believe in, or a fitness activity logged through Apple HealthKit.

The mechanic is simple: every exit has a transaction attached. The effect compounds. Over time, distraction stops being a leak and becomes a redirect toward something you've chosen to value.

**The category for focus apps already exists.** Screen time management is a $3.8B market growing at 10.9% CAGR, and Opal has proven $10M ARR is reachable with an 11-person team. The opportunity sits one level deeper: authoring a new sub-category inside it, built on economic redirect, attention as capital, and the assumption that the user already understands the problem.

**Where we are:** The product is code-complete with 98 Swift files, 241 passing tests, 17 deployed Cloud Functions, and production-approved integrations with Plaid (banking), Dwolla (ACH transfers), and HealthKit. Brand identity delivered by Non-Verbal Agency (NVA). TestFlight imminent. App Store submission to follow.

**The model:** 14-day free trial, then $9.99/month or $79.99/year. No free tier. The brand, the aesthetic, and the worldview filter for the user who understands what their attention is worth. That self-selection is the product's competitive moat.

**The North Star for Year One is cultural ownership of the language of attention as capital.** If Tithe owns that language by Q2 2027, growth follows. Download volume is the trailing indicator, not the leading one; chasing downloads first would dilute the position and force Tithe to compete inside Opal's category instead of creating its own.

---

## The Problem

### The baseline reality

- Americans average **7 hours 2 minutes of daily screen time**. Gen Z averages 9 hours.
- The average person checks their phone **96 times daily**. Millennials: 324 times.
- At current rates, Gen Z will spend **28.8 years of their lifetime on screens**.
- **67% of adults report being concerned about their own screen time** (Deloitte 2026 Digital Media Trends).
- **49% of Americans feel addicted** to their devices. 69% of Gen Z openly admit it.

### The intent-action gap

- **53% of Americans want to reduce phone usage**, up 33% from 2023.
- Yet only **36%** have actually tried to reduce screen time in the past year.
- Average screen time **hasn't dropped** despite rising awareness.
- Screen time management app downloads grew **30% year-over-year** (SQ Magazine, 2026), indicating accelerating demand for solutions.
- Over **60% of users aged 18-34** have at least one screen time management app installed.

Awareness is at an all-time high, but execution has not followed. The market has validated demand without solving conversion. The missing element is not information; it is incentive.

### Why existing tools fail

Existing solutions fall into three categories, all of which treat attention as a discipline problem:

1. **Blocking apps** (Opal, Freedom, Cold Turkey) require willpower to set limits and willpower to maintain them. Users override their own restrictions within weeks.
2. **Awareness tools** (Apple Screen Time, Google Digital Wellbeing) surface the problem but create no economic incentive to change. Knowing you spent 7 hours on your phone doesn't prevent the 8th.
3. **Gamified focus timers** (Forest, Flora, Pomodoro apps) reward streaks and levels with intrinsic motivation. No real consequence for breaking.

Among users who have tried screen time apps, **only 52% found them effective**. None attach a real-world transaction to the moment of distraction. None make your attention worth something the instant you lose it.

---

## The Solution

Tithe reframes attention as capital. When you break focus early, your attention's value doesn't vanish. It gets redirected to one of three destinations you've chosen in advance:

| Redirect Path | Mechanism | What Happens |
|---------------|-----------|--------------|
| **Future** (Savings) | Plaid + Dwolla ACH | Money moves from your checking to your savings account |
| **Cause** (Charity) | Every.org | A donation goes to a cause you believe in |
| **Wellbeing** (Fitness) | Apple HealthKit | A fitness activity is logged as your cost back in |

All three are positive outcomes, never punishments. The user decides the stakes, the amount, and the destination. The consequence is always something the user has pre-committed to: building wealth, supporting a cause, or moving their body.

**The key insight:** the threat of consequence is often enough. Users who set real stakes complete their sessions at higher rates than users of blocking-only apps. The money rarely moves. But the fact that it could is what changes behavior.

**The category we are creating:** Economic redirect. A sub-category in which the consequence of broken focus is a real-world transaction toward something the user has chosen to value.

**The language we own:** Attention as capital. The premise that attention is a currency, that the platforms have understood this for a decade, and that the user is the last party to act on the understanding.

---

## How It Works

### User flow

1. **Onboard.** Sign in with Apple. Choose your redirect method (savings, charity, or fitness). Link your bank account or select a charity. Set your tithe amount.
2. **Select apps to block.** Choose which apps get blocked during focus sessions using Apple's FamilyControls framework.
3. **Start a session.** Set duration (5-120 minutes). Apps are blocked immediately.
4. **Focus.** During the session, selected apps display a branded shield overlay. No access.
5. **Complete or exit.** Complete the session and your focus is earned. Exit early and your tithe is due: money moves, a donation fires, or a fitness challenge activates.

### Ongoing features

- **Scheduled sessions.** Set recurring focus windows per day of week, each with its own app list.
- **Quick Focus.** Ad-hoc sessions with a scroll wheel timer.
- **Session history.** Full analytics: sessions completed, money redirected, streaks, patterns.
- **Community tab.** Anonymous aggregate stats (how many people are focusing right now) plus an opt-in friends layer with live session status. Positioned as ambient presence, not gamified social. No leaderboards, no competitive metrics.
- **Worthy Habits.** A values quiz that surfaces daily habits aligned with what the user actually cares about, prompted after each focus session.

---

## Market Opportunity

### Total Addressable Market (TAM)

| Market | Size (2025) | Projected | CAGR | Source |
|--------|-------------|-----------|------|--------|
| Global Wellness Management Apps | $25.26B | $61.27B (2033) | 11.74% | Fortune Business Insights, SNS Insider |
| Screen Time Management Software | $3.8B | $9.7B (2034) | 10.9% | DataIntelo |

### Serviceable Addressable Market (SAM)

| Metric | Value | Source |
|--------|-------|--------|
| U.S. Wellness Management Apps | $9.22B (2025) | SNS Insider |
| iOS market share in U.S. | 57.97% | TechRT |
| **U.S. iOS Wellness Market** | **$5.35B** | Calculated |

### Serviceable Obtainable Market (SOM)

Derived from the user funnel: 2.7-4.2M US users demonstrate willingness to pay $10+/month for premium focus and wellness apps (see funnel below). At Tithe's blended ARPU of $96/year, this segment represents **$259-403M** in total annual revenue at Tithe's price point.

Tithe does not need to capture the segment. It needs to capture a small, durable share of it.

### User funnel

| Metric | Value |
|--------|-------|
| US smartphone users ages 20-44 | 120M |
| Express desire to reduce screen time | 63.6M (53%) |
| Have tried screen time apps | 15-23M (17-37% by age) |
| Demonstrate premium WTP ($10+/mo) | 2.7-4.2M |

### Tithe capture scenarios

Blended ARPU: $8.00/month ($96/year), reflecting 60% annual plan mix at $79.99/yr and 40% monthly at $9.99/mo.

| Penetration of WTP pool (2.7-4.2M) | Users | Gross ARR | Net ARR (after Apple 15%) |
|--------------------------------------|-------|-----------|--------------------------|
| 1% | 27-42K | $2.6-4.0M | $2.2-3.4M |
| 2.5% | 67-105K | $6.4-10.1M | $5.5-8.6M |
| 5% | 135-210K | $13.0-20.2M | $11.0-17.1M |

*Benchmark: Opal reached ~$10M ARR with approximately 40-50K paying users at a higher price point ($19.99/month or $99/year).*

### Category momentum

- Screen time management app downloads grew **30% year-over-year** (SQ Magazine)
- Desire to reduce screen time up **33% in two years** (2023-2025)
- **66.6% of wellness app revenue** comes from paid features (Grand View Research)
- **45+ US states** have pending legislation on children and social media
- The U.S. decreased screen time by 23 minutes YoY, suggesting digital wellness tools are having measurable impact (BlankSpaces, 2026)

### Competitive validation

Opal reached an estimated $10M ARR with an 11-person team, demonstrating that the focus app category supports venture-scale economics on a small team. Calm (4.5M paid subscribers) and Headspace (2.8M paid subscribers) demonstrate subscription scale potential at premium price points in the wellness category. Opal's pricing ($19.99/month or $99/year) is at a premium to Tithe's, validating market willingness to pay for focus tools at this price range.

---

## Competitive Landscape

### Category map

| Category | Players | Approach | Limitation |
|----------|---------|----------|------------|
| **Blocking** | Opal, Freedom, Cold Turkey | Lock apps, require willpower | Users override; no consequence for failure |
| **Awareness** | Apple Screen Time, Google Digital Wellbeing, RescueTime | Surface data | Information without incentive |
| **Gamification** | Forest, Flora, focus timers | Virtual rewards, streaks | No real stakes; novelty fades |
| **Commitment devices** | Beeminder (2011), StickK (2008), Forfeit (2022) | Financial stakes on goals or habits | Web-first, manual verification, utilitarian UX; no native app blocking or automated banking |
| **Economic redirect** | **Tithe** | Native app blocking + real transactions on failure | New sub-category |

### Prior art: commitment devices

The idea of financial stakes for behavior change is not new. Beeminder (founded 2011) charges users when they fail to meet quantified goals. StickK (founded 2008, based on Yale behavioral economics research) lets users set commitment contracts with financial anti-charity stakes. Forfeit (founded 2022) uses photo verification with financial penalties for missed habits.

Tithe differs from all three in five ways: (1) native iOS integration with Apple FamilyControls for real app blocking, not self-reported compliance; (2) automated me-to-me ACH transfers through Plaid and Dwolla, not manual payments or credit card charges; (3) three redirect paths (savings, charity, fitness) rather than a single penalty mechanic; (4) a heritage luxury brand identity that positions the product as a lifestyle object, not a behavioral tool; and (5) the consequence is always a positive outcome (your own savings, a cause you chose, your own fitness), not a loss to an anti-charity or the platform itself.

### Competitive frame

Opal, Freedom, and Cold Turkey compete on blocking strength. Apple Screen Time competes on free, native, and default. Forest competes on charm. Beeminder and StickK compete on behavioral economics credibility. Tithe operates outside all of these axes. The brand sits closer to personal finance, wellness identity, and curated lifestyle products than to productivity software. Aesop, Aman, and Olivia von Halle are more useful brand references than any productivity app.

### Defensible moat

1. **Brand and voice.** Difficult to replicate without taste discipline. The heritage luxury aesthetic, editorial restraint, and brand voice rules require a worldview and a discipline that startup teams typically lack.
2. **Self-selection through brand and worldview.** The heritage luxury aesthetic, editorial voice, and no-free-tier positioning filter for committed users. Users who subscribe because they identify with the brand churn at lower rates than users acquired through deep discounts (Adapty 2026).
3. **Founder as author.** Ireland McGill becomes the named voice of the attention-as-capital thesis. By month 24, the accumulated body of work becomes a moat that competitors cannot replicate in less than three years.
4. **Production infrastructure.** Plaid production approval, Dwolla integration, and Apple FamilyControls entitlement represent months of work for any new entrant.
5. **Me-to-me transfers.** Tithe never holds, pools, or touches user funds. This eliminates regulatory complexity and builds trust.
6. **Three redirect methods.** Competitors offer one mechanic (blocking). Tithe offers three consequence paths, each with different emotional weight.

---

## Target Customer & Audience Sequencing

### Primary demographic

Ages 20-44 (Millennials + older Gen Z). Productivity-focused professionals who are self-aware about their relationship with technology, financially capable of subscription spending, and motivated by outcomes over features.

### Four buyer personas (from NVA Brand Identity Deck)

| Persona | Age | Profile | Activation Trigger |
|---------|-----|---------|-------------------|
| **The Feed Native** | 26-39 | Platform-dependent professional (creator, marketer, media). Needs phone for work, battles it personally. | Recognizes professional tools are also personal traps |
| **The Optimizer** | 27-40 | Performance-oriented professional. Measures everything. | Sees data proving attention has measurable economic value |
| **The Selective** | 18-29 | Wants their life back. Less ideological, more practical. | Reaches a breaking point with phone dependency |
| **The Anchor** | 25-50 | Taste-driven, standards-oriented. Sees focus as self-respect. | Discovers a tool that matches their aesthetic standards |

### Audience sequencing

The personas do not all activate at the same time. Sequencing them correctly is one of the most important decisions in this plan.

**Phase 1 (TestFlight): The Feed Native leads.**
The first 100-500 users should be Feed Natives. They live inside the platforms Tithe blocks. They have the highest pain frequency and the strongest existing awareness of the problem. They generate the most usable product feedback because they encounter every edge case daily, and their professional identity makes them strong early references for press and creator partnerships.

**Phase 2 (Public Launch): The Optimizer leads, the Feed Native compounds.**
Optimizers are the cleanest fit for App Store discovery and productivity press. They search for tools, read reviews, and value performance language. They convert quickly because the redirect mechanic maps directly to their existing systems thinking. Feed Natives continue to drive word of mouth.

**Phase 3 (Growth): The Selective enters.**
The Selective is the persona that turns Tithe from a productivity tool into a cultural movement. They do not respond to functional messaging. They respond to a worldview. Once the brand has accumulated press, founder authorship, and community proof, the Selective sees Tithe as identity rather than utility. This is the persona that takes the brand from $1M ARR to $10M.

**Phase 4 (Saturation): The Anchor arrives.**
The Anchor has the longest sales cycle and the highest lifetime value. They will not adopt early. They watch and wait for the brand to prove permanence. They activate when Tithe shows up in the right hotel rooms, members clubs, and editorial features. This is the persona that earns the brand luxury partnerships and eventual exit valuation.

### Why this audience pays

- Millennials spend **$276/month on subscriptions** and 51% are growing that spend year-over-year
- Gen Z spends **$377/month on subscriptions** with highest willingness for wellness subscriptions
- **18.3% of smartphone users** already pay up to $10/month for app subscriptions
- Average app subscription price is **$17.53/month**; Tithe at $9.99 is priced competitively within a premium brand frame
- iOS users demonstrate higher willingness-to-pay than Android users across all app categories

---

## Business Model

### Revenue structure

| Plan | Price | Annual Equivalent |
|------|-------|-------------------|
| Monthly | $9.99/month | $119.88/year |
| Annual | $79.99/year | $6.67/month (save 33%) |
| Free trial | 14 days, full access | |

### Key metrics (projected at steady state)

| Metric | Target | Industry Context |
|--------|--------|-----------------|
| Trial-to-paid conversion | 20%+ | Health and fitness trial-to-paid range: 15-30% (Adapty 2026). Tithe's 20% target is conservative within that range. |
| Monthly churn | 7% or below | Premium pricing reduces churn vs discount-acquired users |
| Day-30 retention | 50%+ | |
| Session completion rate | 70%+ | |
| Annual plan mix | 60%+ | Annual plans dominate H&F category revenue (Adapty) |
| LTV (blended) | $80-120 | |
| CAC target (blended) | $15-40 | First six months of paid spend will skew toward the high end before creative optimization and lookalike audiences bring costs down |
| LTV:CAC ratio | 3x+ | Paid channels scale only if this ratio holds |

### Monetization philosophy

No free tier. The paywall is part of the product thesis: Tithe works because the user has skin in the game. A free version would attract users who are not willing to attach stakes to their attention, which is the exact population the product is not built for. The no-free-tier decision, combined with the brand's aesthetic and voice, filters for commitment before the user ever starts a session.

### Unit economics

- **Apple's 15% commission** under the Small Business Program (developers earning under $1M/year qualify from launch)
- **Plaid fees:** ~$0.30 per ACH transfer (working assumption: absorbed by Tithe — formally still an open item in the Monetization Decision Log; reconcile before investor use)
- **Firebase/infrastructure:** $50-200/month at early scale, growing with users
- **Margin:** 60-70% gross margin after Apple's cut; strong contribution margin at scale

### Pricing validation

| App | Price | Positioning |
|-----|-------|-------------|
| Opal | $19.99/mo or $99/yr | Market leader, blocking |
| Calm | ~$69.99/yr | Premium wellness |
| Headspace | ~$69.99/yr | Premium wellness |
| RescueTime | $78/yr | Awareness/tracking |
| Freedom | $8.99/mo or $129/3yr | Cross-device blocking |
| **Tithe** | **$9.99/mo or $79.99/yr** | **Economic redirect** |

Tithe is priced competitively within the premium focus and wellness category. At $9.99/month, the price point filters for committed users while remaining accessible relative to Opal ($19.99/month) and Calm ($69.99/year). The heritage luxury aesthetic, editorial voice, and no-free-tier commitment reinforce self-selection through brand.

---

## Go-To-Market Strategy

### Strategic thesis

The North Star for Year One is cultural ownership of the language of attention as capital. Distribution follows from authority earned through restraint, repetition, and a willingness to leave conventional startup marketing moves on the table.

### Phase 1: TestFlight Beta (Late May to Mid-July 2026)

**Objective:** Validate the core loop, refine onboarding conversion, and build a small reference base of credible early users.

**Audience:** 100-500 invited Feed Natives. Recruited from the existing waitlist, personal network, and targeted outreach to founders, creative directors, freelance strategists, and in-house brand managers in New York, Los Angeles, and London.

**Channels:** Direct email outreach. Personal introductions. Founder-led DMs on Instagram and X. No public posting until results are in hand.

**Success criteria:**
- 70% session completion rate
- 20%+ trial-to-paid conversion
- Net Promoter Score of 50+
- 10 qualitative quotes usable for App Store and press
- 3 identifiable Feed Native users willing to be named publicly post-launch

**What to listen for:**
- The redirect path chosen most often (savings, cause, or wellbeing)
- The persona segment with the highest day-30 retention
- The features users describe to their friends without prompting
- The moments in onboarding where drop-off concentrates

### Phase 2: Public Launch (Late July 2026)

**Objective:** Establish a defensible position in the App Store, generate press around the founder and the thesis, and reach the first 10,000 downloads.

Launch happens in waves across six weeks. Concentrated single-day launches consume goodwill and produce a spike followed by a trough. A six-week wave sustains attention and gives press a reason to keep returning.

**Wave 1 (Week of July 27): Founder-led launch**
- App goes live on the App Store
- Founder publishes a 2,000-word essay on Substack: "Attention as capital: what the platforms have known for a decade"
- Coordinated Instagram and X posts from the founder, not the brand account
- Email to full waitlist with TestFlight social proof and beta user quotes
- Goal: 2,000 downloads, 1,400 trial starts

**Wave 2 (First two weeks of August): Tier-one press**
- Embargoed pitch sent two weeks ahead to three publications
- Primary targets: The Cut, Fast Company, The Verge
- Secondary targets: TechCrunch, Wired, Cool Hunting
- Cultural angle leads, product detail follows
- Goal: one major feature, two tier-two mentions

**Wave 3 (Second half of August): Creator and newsletter partnerships**
- 5-7 editorial partnerships with writers whose audiences include Feed Natives and Optimizers
- Editorial collaborations rather than paid sponsorships; the creator authors original commentary on attention and value.
- Goal: 4,000-6,000 downloads, a sustained press cycle

**Wave 4 (First week of September): Cultural anchor moment**
- One large-format brand moment timed to the closing week of the US Open in New York
- Three formats under consideration: a print insert in a culture publication, US Open-adjacent physical advertising (taxi tops, downtown wild postings, Manhattan transit), or a small physical activation co-hosted with a heritage partner
- This is the moment that translates Tithe from app to cultural object
- Goal: brand permanence, press recyclability, and photo/video assets for the rest of the year

### Phase 3: Growth & Community (September 2026 to Q2 2027)

**Referral engine:**
In-app invite system (already built) with personal incentive: invited users get a 30-day trial extension, and the inviter sees the activation in a shared dashboard. No cash bounty, which would attract the wrong user segment.

Tiered merch rewards above the trial-extension mechanic:
- **3 referrals:** Numbered enamel pin
- **10 referrals:** Skye-blue cotton tee with a single Rouge line of locked copy
- **25 referrals:** Hand-bound notebook with the founder essay collection

The merch doubles as social proof and press photography.

**University and creative community pilots:**
Target five graduate programs with established student culture: NYU Stern, Parsons, Columbia Journalism, Stanford GSB, and RISD. Offer a co-branded student edition with a first-year free annual subscription for one cohort. The goal is to seed Tithe inside the rooms where future Selectives and Optimizers live, with revenue secondary to presence.

**Editorial brand partnerships:**
Begin conversations with four hospitality and members-club brands (Aman, Ace, 1 Hotels, and Soho House) about Tithe as an in-room or members-only amenity for digital detox positioning. Framed as brand affinity placements rather than transactional deals. Soho House is the highest-priority target because the membership base maps directly onto the Anchor and Selective personas, and the global house network creates a natural rollout sequence.

### Phase 4: Expansion (2027 and beyond)

- **Android development** begins in Q3 2027 if iOS subscriber base passes 5,000
- **International expansion** to UK, Canada, and Australia in Q4 2027 / Q1 2028
- **Enterprise and corporate wellness** exploration begins Q1 2028
- **Series Seed** preparation if Year One metrics warrant outside capital

---

## Founder Voice & Thought Leadership

Ireland McGill is positioned as the primary author of the attention-as-capital thesis. The thesis becomes intellectual infrastructure that Tithe owns by virtue of repetition, depth, and consistency over time. This is the single most defensible distribution asset Tithe has.

### Voice principles

- Calm authority with measured distance
- First-person ownership over corporate plural
- Declaration over instruction
- Editorial cadence rather than viral cadence

### Substack

Weekly essay published Mondays. Editorial calendar locked one month ahead. Each essay anchors one of four themes:

1. **Attention as capital** (economic framing)
2. **The willpower myth** (psychology and behavior)
3. **What the feed costs you** (data and culture)
4. **Designing for self-respect** (product and brand)

Each essay produces three derivative assets: an Instagram carousel, an X thread, and a one-quote email. Distribution multiplies on top of one writing input.

### Podcast strategy

Target 12 podcast appearances in Year One. Skip productivity podcasts. Prioritize culture, design, and finance. Initial target list: Acquired, Below the Line, A Bit of Optimism, Lex Fridman, Conversations with Tyler, How I Built This.

### Year One thought leadership goals

- 52 weekly Substack essays published
- 12 podcast appearances completed
- One signature talk delivered at a culture or design event (Cannes Lions side stage, SXSW, or Print New York)
- One long-form profile of the founder in a tier-one publication

The founder asset compounds. By month 24, the accumulated body of work (100+ essays, a known readership, a press cycle that returns to the founder as named source) becomes a moat that competitors cannot replicate in less than three years.

---

## Channel Playbook

### Press and earned media

Cultural angle leads, product follows. Every pitch anchors to one of three stories:
- **The willpower myth:** why blocking apps fail and what attention economics looks like
- **Attention as asset class:** a profile of the founder making the case
- **Accessible premium:** why the focus app with the most exclusive brand is also the most accessible in price

**Press list (priority order):**
- Cultural: The Cut, The Atlantic Ideas, New York Magazine, Vox Future Perfect
- Tech/Design: Fast Company, The Verge, Wired, TechCrunch
- Design/Brand: Cool Hunting, It's Nice That, Sight Unseen
- Financial angle: Bloomberg Personal Finance, Morning Brew

**Cadence:** Press push at launch. Founder-as-source pitch every six weeks thereafter, always paired with new data, new perspective, or a current cultural hook.

### Organic social

The brand account is calm, restrained, and infrequent. Three posts per week, maximum.

**Content mix:**
- 40% brand voice statements (locked copy and pillar language)
- 25% user moments (anonymized data points, redirect amounts, session counts)
- 20% cultural commentary (attention economics, platform critique, design observations)
- 15% product context (feature explanations, not feature announcements)

**Visual discipline:** Skye/Rouge/Cream/Espresso palette only. Romelu Vomelu and Royale Couture typefaces only. Photography references the NVA aesthetic library. No stock photography, no startup illustration, no abstract gradients.

### Creator and editorial partnerships

The default model is editorial collaboration. Paid sponsorship is the exception. The creator writes or films their own commentary on attention, time, or platforms. Tithe is mentioned as the product they use, with a unique invite link.

**Initial creator targets:**
Anu Atluru (Working Theorys), Anne Helen Petersen (Culture Study), Casey Lewis (After School), Khe Hy (RadReads), Avery Trufelman (Articles of Interest), Cleo Abram (Huge If True).

### App Store optimization

- **Keywords (priority):** focus, deep work, screen time, app blocker, attention, distraction blocker, savings habit, charity donation, productivity, discipline
- **Review prompt:** at the end of a user's 10th completed session, never earlier. Higher threshold filters for engaged users likely to leave 5-star reviews.
- **Screenshot strategy:** Tell the redirect story in three images: the moment a user opens a blocked app, the shield overlay appears, and the transaction confirmation.

### Paid acquisition

Activated in November 2026, once launch-wave CAC and conversion benchmarks are in hand.

- **Apple Search Ads** from November 2026 on brand and category keywords. Starting budget: $5,000/month.
- **Meta paid testing** from December 2026, targeting iOS users aged 25-45 in high-income US zip codes. Three creative formats: founder talking head, product demo, brand statement. Starting budget: $7,500/month.
- **No TikTok paid spend** until brand presence is mature organically on the platform.

Paid scales only if blended CAC stays at or below $40 and LTV:CAC stays at or above 2x. The first six months of paid spend will likely run above this target as creative is tested and lookalike audiences are built; the $15-40 range reflects the expected trajectory from launch to optimization.

---

## Product Status & Traction

### Development status: code-complete, pre-launch

| Milestone | Status |
|-----------|--------|
| v1.0 (core blocking + consequences) | Complete |
| v2.0 (auth, paywall, community, schedules, history) | Complete |
| Onboarding revision (15 screens) | Complete |
| Phase 15: Worthy Habits | Code complete |
| Pre-launch hardening (12 items) | Complete |
| Security hardening (8 items) | Complete |
| NVA brand palette integration | Shipped |
| Marketing website | Live |
| Privacy policy & terms of service | Live |
| Plaid production approval | Approved |
| Dwolla ACH integration | Deployed |
| TestFlight upload | Imminent |
| App Store submission | Pending |

### Codebase metrics

| Metric | Value |
|--------|-------|
| Swift files | 98 |
| Lines of code (iOS) | ~17,000 |
| Backend Cloud Functions | 17 (Node.js 22) |
| Automated tests | 241 passing |
| Xcode targets | 4 (app + 2 extensions + shield) |
| Test coverage | All critical services covered |

### Pre-launch traction

- Waitlist signups collecting via takeyourtithe.com (Firestore backend)
- Brand identity completed by professional agency (Non-Verbal Agency)
- Production banking integrations approved (Plaid + Dwolla)
- All legal infrastructure in place (Tithe LLC, NY; privacy policy; terms of service)
- Full App Store metadata, privacy declarations, and encryption compliance prepared

---

## Brand & Design

### Brand positioning

Tithe is positioned as a heritage luxury product, closer to a private members club than a productivity tool. The design language, copy voice, and pricing all reinforce self-selection: this isn't for everyone, and that's the point.

No competitor in the focus app category looks, sounds, or feels like Tithe. Opal is mainstream productivity. Freedom is utility. Forest is gamified. Tithe is heritage luxury, editorial in voice, restrained in design, priced for self-selection. That position is hard to copy because it requires a worldview and a discipline that startup teams typically lack.

### Visual identity (by Non-Verbal Agency, May 2026)

**Four-color system:**

| Color | Hex | Role |
|-------|-----|------|
| Skye (blue) | #C8D4E5 | Primary brand color: calm, confident, heritage blue |
| Rouge (red) | #9B332A | Consequence, weight, action (used sparingly as punctuation) |
| Cream | #FAF6EE | Warmth, light backgrounds, breathing room |
| Espresso | #2A2025 | Dark backgrounds, depth, immersive sessions |

**Typography:**
- Display: Romelu Vomelu (serif; headlines, brand voice moments)
- Body: Royale Couture Sans (functional copy, labels, buttons)
- Accent: Luxurious Script (quotes, celebrations; used sparingly)

**Aesthetic references:** Chateau Marmont, The Peninsula, Olivia von Halle, Proenza Schouler. Vintage Cadillac interiors, cashmere, burl wood, linen. Private club luxury that whispers.

### Brand voice

- Calm, certain, slightly distant
- No pressure, no pushing, no convincing
- Ownership language over product language
- Declaration language over instruction language
- No em dashes, no exclamation points, no emoji
- Italic is the only emphasis style (no bold, no underline)

### Locked copy

| Surface | Copy |
|---------|------|
| Welcome | For those who know what their attention is worth. |
| Tagline | Your attention should always go somewhere worthy. |
| Subheading | The world profits from your attention. It's time you did too. |
| Brand pillar | All are invited. Not all will stay. |

---

## Technology & Architecture

### Stack

| Layer | Technology |
|-------|------------|
| **Frontend** | SwiftUI, iOS 17+, iPhone only |
| **Auth** | Sign in with Apple, Firebase Auth |
| **Database (local)** | SwiftData (VersionedSchema V1-V3) |
| **Database (cloud)** | Cloud Firestore |
| **Backend** | Firebase Cloud Functions (Node.js 22) |
| **Banking** | Plaid Link SDK + Dwolla ACH |
| **Donations** | Every.org API |
| **Health** | Apple HealthKit |
| **App blocking** | FamilyControls + ManagedSettingsStore |
| **Payments** | StoreKit 2 (Apple native) |
| **Crash reporting** | Firebase Crashlytics |
| **Hosting** | Firebase Hosting + Netlify |

### Architecture highlights

- **Me-to-me ACH only.** Plaid connects the user's accounts; Dwolla executes transfers between the user's own checking and savings. Tithe never holds, pools, or intermediates funds.
- **Production-approved integrations.** Plaid production access approved (May 2026). Dwolla sandbox deployed with production-ready code.
- **Extension architecture.** Three Xcode extension targets handle app blocking and shield UI in separate processes, as required by Apple's FamilyControls framework.
- **Protocol-based services.** All services are protocol-backed for testability with mock/live dual-mode pattern.
- **Centralized design system.** All colors, fonts, and tokens flow through a single file (TitheDesignSystem.swift). Brand updates are a single-file edit.

### Security

- All client-server communication via Firebase `onCall` (Firebase Auth auto-verified)
- Plaid tokens stored in iOS Keychain (not UserDefaults)
- Firestore security rules enforce server-only writes for sensitive data
- Account deletion implemented end-to-end (Cloud Function + client)
- Identity verification via Plaid Identity Match before ACH transfers
- No fund pooling, no intermediary role, no stored payment credentials

---

## Legal & Compliance

### Entity

**Tithe LLC.** New York limited liability company. US-only service, 18+ age requirement.

### Regulatory positioning

- **Not a bank, money transmitter, broker-dealer, or financial advisor.** Tithe facilitates me-to-me transfers between a user's own accounts. No funds are held, pooled, or intermediated.
- **Money transmission opinion letter.** In process. Three law firms contacted (Cogent Law, Faison Law Group, Dilendorf Law). The me-to-me transfer model and use of licensed partners (Plaid, Dwolla) is expected to support a clean opinion.
- **Plaid production compliance.** Application approved May 2026. All security requirements met.
- **Apple compliance.** Family Controls entitlement approved. App Store metadata, privacy declarations, and encryption compliance prepared.

### Privacy & data

- Privacy policy and terms of service live at takeyourtithe.com/privacy and takeyourtithe.com/terms
- Data collected: Name, email (Sign in with Apple), user ID, crash data, fitness data
- No data used for tracking. All data linked to user identity for app functionality only.
- HealthKit data handled per Apple's strict privacy requirements

---

## Financial Projections

### Year 1 (conservative, public launch late July 2026)

| Metric | Q3 2026 | Q4 2026 | Q1 2027 | Q2 2027 | Year 1 Total |
|--------|---------|---------|---------|---------|--------------|
| Downloads | 2,000 | 5,000 | 8,000 | 12,000 | 27,000 |
| Trial starts (70%) | 1,400 | 3,500 | 5,600 | 8,400 | 18,900 |
| Paid conversions (20%) | 280 | 700 | 1,120 | 1,680 | 3,780 |
| Active subscribers (EOQ) | 250 | 800 | 1,600 | 2,800 | |
| MRR (EOQ, blended $8.00) | $2,000 | $6,400 | $12,800 | $22,400 | |
| Gross bookings | $14,600 | $39,800 | $68,200 | $107,400 | $230,000 |

**Year 1 gross bookings:** ~$230,000 (annual plan bookings of $181,400 plus monthly plan billing of $48,600)
**Year 1 net revenue** (after Apple's 15% Small Business Program commission): ~$195,500
**EOY annualized run rate:** $22,400 MRR = ~$268,800 ARR

*Blended ARPU: $8.00/month, reflecting 60% annual plan mix ($79.99/yr = $6.67/mo effective) and 40% monthly ($9.99/mo).*

*Assumptions: 70% trial start rate, 20% trial-to-paid conversion, 7% monthly churn, 60% annual plan mix. The 20% trial-to-paid target is conservative within the 15-30% range reported for health and fitness apps with trial paywalls (Adapty 2026). The often-cited 1.78% figure is install-to-paid across all app categories, measuring from first install to subscription; it includes users who never start a trial and is not a comparable benchmark.*

### Year 2 (growth scenario)

| Metric | Value |
|--------|-------|
| Active subscribers (EOY) | 8,000-15,000 |
| Gross ARR | $768K-$1.44M |
| Monthly churn | 5-6% (improving with community features) |
| CAC | $15-40 (blended organic + paid; narrowing as creative optimizes) |
| LTV | $80-120 |

### Year 3 (scale scenario)

| Metric | Value |
|--------|-------|
| Active subscribers (EOY) | 25,000-50,000 |
| Gross ARR | $2.4-$4.8M |
| Android launch | Doubles addressable market |
| International expansion | UK, Canada, Australia |

### Cost base and monthly burn

| Category | Pre-funding | Post-funding (with first hire) |
|----------|-------------|-------------------------------|
| Founder compensation | $0 (self-funded through launch) | $5,000-8,000/mo |
| Growth/Marketing Lead | n/a | $6,000-9,000/mo |
| Infrastructure (Firebase, Plaid, Dwolla, hosting) | $200-500/mo | $500-1,500/mo |
| NVA ongoing creative direction | $2,000-3,000/mo | $2,000-3,000/mo |
| Legal (MTL opinion, compliance retainer) | $500/mo (after $3-5K one-time MTL) | $500-1,000/mo |
| Insurance, tools, miscellaneous | $300-500/mo | $500-800/mo |
| **Monthly burn** | **$3,000-5,000** | **$14,500-23,300** |

Pre-funding burn is funded by the founder. Post-funding burn assumes the first hire (Growth/Marketing Lead) arrives in Q4 2026. Paid acquisition spend ($12,500/month starting November 2026) sits on top of the operating burn and scales only if LTV:CAC holds at 3x or above.

### Path to profitability

- **Pre-hire breakeven at ~625 active subscribers** (~$5K MRR at blended $8.00 ARPU, covering pre-funding burn after Apple's 15%)
- **Post-hire breakeven at ~2,750 active subscribers** (~$22K MRR) with the Growth Lead on payroll
- Infrastructure costs scale linearly but slowly (Firebase, Plaid per-transaction)
- No content costs (user-generated engagement via community tab)
- Apple takes 15% under the Small Business Program from launch (developers earning under $1M/year qualify)

### Monthly cost base (pre-hire)

| Category | Monthly Cost |
|----------|-------------|
| Founder compensation | $3,000-5,000 |
| Infrastructure (Firebase, Plaid, Dwolla, hosting) | $200-500 |
| NVA ongoing creative direction | $2,000-3,000 |
| Legal retainer and compliance | $500-1,000 |
| Insurance, tools, customer support | $300-500 |
| **Total monthly burn (pre-hire)** | **$6,000-10,000** |

With the first hire (Growth/Marketing Lead, Q4 2026), monthly burn increases to $12,000-16,000. Breakeven on a pre-hire cost base requires approximately 750-1,250 active subscribers at blended $8.00 ARPU. Post-hire breakeven requires approximately 1,500-2,000 subscribers.

---

## Risks & Counter-Positioning

### Risk 1: Apple ships native financial consequences inside Screen Time

- **Likelihood:** Low in Year One, moderate by Year Three
- **Mitigation:** Brand and self-selection moats are the long-term defense. The product becomes a feature; the brand stays a destination.

### Risk 2: Opal or Freedom copies the redirect mechanic

- **Likelihood:** High within 18 months
- **Mitigation:** Own the language by being first and most articulate. By the time the mechanic is copied, the worldview belongs to Tithe. The technical moat is real but temporary. The brand moat is permanent.

### Risk 3: Money transmission opinion comes back unfavorable

- **Likelihood:** Low based on the me-to-me architecture and licensed partners
- **Mitigation:** Alternative structures are available. The savings path can be removed without breaking the product; charity and fitness paths are independent of the banking integration and would continue operating. TestFlight will provide the first real data on redirect path preference across the user base.

### Risk 4: Brand exclusivity filters too narrowly

- **Likelihood:** Low, given the breadth of the four-persona model and the accessible $9.99/month price point
- **Mitigation:** The brand filters for commitment; the price widens the funnel. University pilot programs, creator partnerships, and the referral engine all expand reach without diluting the core positioning. If brand-driven acquisition underperforms, the $9.99 price point allows competitive paid acquisition targeting within the category.

### Risk 5: Founder voice cannot scale to required cadence

- **Likelihood:** Real and worth planning around
- **Mitigation:** Hire a founder-voice ghostwriter in Q4 2026. Voice fidelity is a discipline, separable from the founder's personal time commitment.

---

## Team

### Ireland McGill, Founder

- Full-stack product development: designed, built, and shipped the entire iOS app, backend infrastructure, and marketing website as a solo technical founder
- Brand strategy and creative direction: worked with Non-Verbal Agency on brand identity; wrote all product copy and brand voice guidelines
- Business development: Plaid production approval, Dwolla integration, legal entity formation, attorney engagement for regulatory opinion
- Positioned as the primary author of the attention-as-capital thesis and Tithe's first distribution channel

### Non-Verbal Agency (NVA), Brand Partner

- Delivered complete brand identity system (May 2026): color palette, typography, persona research (4 personas), messaging pillars, tone of voice guidelines, 24-page brand identity deck
- Ongoing creative direction for per-screen visual refinement

### Solo founder capacity and priorities

As a solo technical founder through launch, bandwidth is the binding constraint. The current allocation:

- **Pre-launch (May through mid-July):** 60% product and engineering (TestFlight, App Store submission, device QA), 40% GTM preparation (press pitches, Substack launch, hospitality outreach, waitlist activation). The GTM load is front-weighted because embargoed press and partnership conversations require lead time before the late-July launch.
- **Launch through Q3 2026:** 40% product iteration based on beta feedback, 35% founder-led distribution (essays, social, press outreach, podcast appearances), 25% operations and fundraising.
- **Q4 2026 onward:** First hire (Growth/Marketing Lead) absorbs distribution work. Founder shifts to 60% product, 20% thought leadership, 20% company building.

What gets de-prioritized until funding: paid acquisition (no spend until November 2026), Android development (deferred to 2027), enterprise sales exploration (deferred to 2028), and physical brand activations beyond the September cultural anchor moment. The hospitality partnership conversations (Soho House, Aman) begin in June but will not produce signed agreements until Q4 2026 at the earliest. The Q4 first-hire timeline assumes the pre-seed round closes by Q3 2026 (see Use of Funds).

### Key hires (planned with funding)

1. **Growth / Marketing Lead** (first hire, Q4 2026): acquisition channels, press strategy, community growth, and founder-voice content distribution. This is the highest-leverage hire because it frees the founder to stay on product and thought leadership.
2. **iOS Engineer** (Q1 2027): accelerate feature development, handle Android port planning.
3. **Founder-voice ghostwriter** (Q4 2026): scale weekly essay output while maintaining voice fidelity.
4. **Part-time Designer** (Q1 2027): App Store screenshots, marketing assets, merch design, ongoing visual refinement.

---

## Use of Funds

*Seeking pre-seed investment to fund 12-18 months of runway through public launch and initial growth. Targeting close by Q3 2026 to support the first hire (Growth/Marketing Lead) in Q4 2026 and paid acquisition activation in November 2026. The operating calendar assumes this timeline; if close slips to Q4 2026, the first hire and paid spend shift by one quarter.*

| Category | Allocation | Purpose |
|----------|------------|---------|
| **Engineering** | 30% | iOS development, Android port groundwork, backend scaling |
| **Marketing & Growth** | 30% | Paid acquisition (ASA + Meta from Nov 2026), press strategy, content, creator partnerships, cultural anchor moment production |
| **Operations & Legal** | 15% | Money transmission opinion, ongoing compliance, insurance, ghostwriter |
| **Design & Brand** | 15% | NVA continued engagement, merch production (enamel pins, tees, notebooks), marketing assets, App Store creative |
| **Infrastructure** | 10% | Firebase, Plaid, Dwolla, hosting, tools |

---

## Twelve-Month Operating Calendar

### Now (Late May 2026)

- TestFlight beta launches with 200 invited Feed Natives
- Founder Substack publishes its first weekly essay
- Press list and pitch materials drafted
- App Store screenshots and listing copy finalized

### June 2026

- TestFlight cohort fully active, with weekly qualitative interviews
- Founder Substack and X cadence established
- Embargoed press pitches sent to tier-one publications with a late-July launch date
- Soho House and hospitality partnership conversations opened

### July 2026 (first three weeks)

- TestFlight closes; success criteria reviewed
- App Store submission filed by July 13 to allow review buffer
- Beta user quotes and case studies packaged for App Store reviews and press
- Cultural anchor moment (US Open week activation or print insert) confirmed and produced

### Week of July 27, 2026: Public Launch

- App Store goes live
- Founder essay "Attention as capital" publishes on Substack the same week
- Waitlist email and founder-led social activate
- Launch wave begins

### August 2026

- Tier-one press wave runs through the first two weeks
- Creator and newsletter partnerships activate through the second half
- In-app referral engine and tiered merch rewards go live
- Target: first 10,000 downloads achieved by end of month

### Early September 2026

- Cultural anchor moment lands during US Open closing week
- Brand photo and video assets produced for the rest of the year
- Launch wave closes; results reviewed against success criteria

### Q4 2026 (October to December)

- Community tab opens to opt-in friend layer
- University pilots launched in two programs
- Apple Search Ads activated in November; Meta paid testing begins in December
- First Soho House or hospitality LOI signed
- Founder-voice ghostwriter hired

### Q1 2027 (January to March)

- ~1,600 active subscribers (conservative); growth accelerating with paid channels active
- First hospitality partnership goes live
- Long-form founder profile published in tier-one outlet
- Brand activation #2 produced (Spring cultural moment)

### Q2 2027 (April to June)

- Android development scoped and timeline committed
- Series Seed conversations open if metrics warrant
- International market scoping for UK, Canada, Australia
- First full Year One review and Year Two plan

---

## Why Now

Three forces converge to make this the optimal launch window.

**The cultural conversation has matured.** The question has moved past whether to use the phone less and arrived at the harder one: what system will hold a user accountable when willpower fails. Tithe answers that question with a mechanism. Every competitor answers it with willpower. Desire to reduce screen time is up 33% in two years. 45+ US states have pending legislation on social media. The cultural tailwind is real and accelerating.

**The economic infrastructure is ready.** Plaid, Dwolla, HealthKit, and Apple FamilyControls all reached production maturity in the past 24 months. Two years ago a solo founder could not have built this product. The technical moat is real but temporary, and the company should expect competitors to copy the mechanic within 18 months of public launch.

**The brand window is open.** No competitor looks, sounds, or feels like Tithe. That position is hard to copy because it requires a worldview and a discipline that startup teams typically lack. The window closes when a well-funded competitor builds an economic redirect mechanic, or Apple ships native financial consequences inside Screen Time. Both are survivable if the brand authority is established first.

Year One is the window in which Tithe claims the language of attention as capital, Year Two is consolidation, and Year Three is scale.

The product is built, the brand is finished, the thesis is correct, and the timing is rare.

---

*Your attention is already going somewhere. Make sure it's somewhere worthy.*

---

### Sources

- Fortune Business Insights (Wellness Management Apps Market Report)
- SNS Insider (Wellness Management Apps Market Analysis, January 2026)
- DataIntelo (Screen Time Management Software Market Research, March 2026)
- Deloitte (2026 Digital Media Trends)
- SQ Magazine (Mobile Phone Usage & Screen Time Statistics, February 2026)
- Adapty (Health & Fitness Subscription Benchmarks; State of In-App Subscriptions 2026)
- Grand View Research (Wellness Apps Market Report)
- TechRT (iPhone Screen Time Statistics, January 2026)
- DataReportal / App Annie (Global Digital Overview)
- BlankSpaces (Screen Time Statistics, March 2026)
- RevenueCat (State of Subscription Apps 2024-2025)
- NVA Brand Identity Deck (May 2026)
- Tithe Market Research Reference (May 2026)
