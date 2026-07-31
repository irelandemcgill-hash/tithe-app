# YC Application — Draft

**READY FOR FOUNDER FINAL PASS AGAINST LIVE FORM**

Updated 2026-07-27 by tithe-cmo (as senior YC judge) after live founder interview. All `[FOUNDER — fill]` placeholders resolved except the three that require external work: (1) the demo video and (2) the founder-intro video — both to be recorded tonight — and (3) the hack story in §2, which is intentionally left open for a short specific Memento story or a defensible short answer.

Narrative spine shared with `APP-STORE-LISTING-DRAFT.md`.

---

## 0. Deadline verification — read this first

**Batch: Fall 2026.** YC now runs three cycles a year (Winter, Summer, Fall).

**On-time deadline: Monday, July 27, 2026, 8:00 PM PT.** That is **today.** Internal target: submit by early evening East Coast time to leave margin against the live form.

Batch runs October–December, in person in San Francisco. Late applications are still reviewed on a rolling basis but without a guaranteed timeline.

**Decisions come back by August 28, interviews run August–September.** That sits directly on top of App Review submission (Aug 1) and public launch (Aug 10). If an interview lands, it lands mid-launch.

**Confidence note.** High confidence in the deadline. Medium-high confidence in the exact wording of the questions below — reconstructed from multiple secondary sources at agreement with each other and with the application's multi-year-stable structure. YC does occasionally tweak wording between batches. **Do one pass against the live form at `apply.ycombinator.com` before submitting.**

---

## 1. Company

**Company name**
> Tithe

**Legal entity name**
> Take Your Tithe LLC, formed in New York state. Happy to convert to a Delaware C-corp per YC standard on acceptance.

**Company url**
> https://takeyourtithe.com

**Demo url**
> [FOUNDER — paste unlisted YouTube URL after recording tonight. A 60–90 second screen recording of the app running: shielding a couple of apps, starting a session, triggering a break, showing the consequence fire. No voiceover, no editing. YC prefers raw over polished.]

**Describe what your company does in 50 characters or less**
> **A focus app that pays your savings when you break.** *(49 characters)*

**What is your company going to make? Please describe your product and what it does or will do.**

> Tithe is an iOS app that puts a real, member-chosen consequence behind a focus session. Before a session starts, the member decides what breaking their own commitment will cost — an amount between $10 and $100 — and where it goes: to their own savings or investment account, to a charity of their choice (processed through Every.org), or to a HealthKit-verified workout they have to complete before their apps unlock again. Once the session starts, the apps they flagged go dark under Apple's Screen Time controls.
>
> If a member tries to leave early, there's no guilt trip and no streak to protect. There's one specific, deliberate confirmation screen showing exactly what they're about to trigger, and if they go through with it, the thing actually happens: real money moves, a real donation posts, a real workout gets logged and verified.
>
> Two more pieces complete the product. The Algorithm Audit is a short, specific quiz that walks a member through the actual manipulation mechanics of the apps they already use — the feed switch, the streak, the variable reward — and ends in commitments the member makes to themselves, not tips from us. Community is the third piece: a small layer carrying Tithe-authored writing on attention and presence, an honest aggregate count of members practicing that week, and, as membership density grows, ambient presence between the people a member has personally chosen to connect with. Never a feed, never likes, never a public profile.
>
> We call the whole thing commitment architecture, not behavior-change software. Tithe doesn't coach and it doesn't nudge. The member is the author; Tithe just holds them to what they already decided.

**Where do you live now, and where would the company be based after YC?**
> New York City. I plan to be in San Francisco for the full three-month batch if accepted.

---

## 2. Founders

**Please enter the url of a 1 minute unlisted (not private) YouTube video introducing the founder(s).**
> [FOUNDER — paste unlisted YouTube URL after recording tonight. Beat sheet is in the Appendix. Continuous take preferred; unlisted, not private.]

**Who writes code, or does other technical work on your product? Was any of it done by a non-founder?**

> I wrote the entire iOS codebase — Swift, SwiftData, StoreKit 2, the Screen Time / Family Controls extensions, the recovery loader that keeps the store honest through migrations — and the Firebase Cloud Functions that handle Plaid webhooks and paywall entitlements. AI coding tools (Claude Code, Cursor) have been a significant multiplier on my timeline, and I want to be direct about that. In 2026 the honest answer is not "no assistance." But every architectural decision, every non-trivial piece of business logic, every debugging pass, and every compliance-shaped choice is mine. Nothing was contracted out. The technical capability lives inside the company because I am the company.

**If you have a cofounder, how long have you known one another and how did you meet? Have any of the founders not met in person?**

> Solo. No cofounder. I've built Tithe entirely on my own; a small early-testing circle is on a founder-comp basis and no one else has equity, authority, or day-to-day involvement in the product.

**Please tell us about an interesting project, preferably outside of class or work, that two or more of you created together.**
> Not applicable — solo founder.

**Please tell us in one or two sentences about something impressive each founder has built or achieved.**

> I built New York Memento — a nineteen-square-foot film-based memory experience in the West Village where two prints and $11 buy someone four uninterrupted minutes with the people they're with — self-funded, from zero to nearly $400,000 in its first twelve months. Over 24,000 sessions in year one, and a dual model spanning walk-in guests and brand partners including Pinterest and Rent the Runway, entirely before a single outside dollar came in. Memento is now running under an outside operator with minimal founder time. I built it as the first physical proof of a thesis I call the Realness Renaissance — presence is my generation's most valuable asset, and I'm building the brands that create space for it. Tithe is the digital second act on the same thesis.

**Please tell us about the time you most successfully hacked (in a good way) some (non-computer) system to your advantage.**

> The clearest instance: while I was inside Google Ads — being paid to help brands buy human attention — my honors thesis on Gen Z consumer behavior argued the opposite was about to be worth more. Culture was going to swing hard toward presence, the tangible, and the analog before the word came into circulation. So I did something slightly disloyal to the industry paying me: I acted on the thesis on their time. I opened a nineteen-square-foot booth in the West Village charging $11 for four minutes of a technology — film photography — that had been dead for a decade, on the bet that presence would get repriced fast. Twelve months later, 24,000 people had paid; Pinterest's offline-experience team found the booth organically; Fortune reclassified analog nostalgia as a $5B category. The hack wasn't a favor or a permit trick — it was taking an uncontested position on where consumer attention was going while I was still inside the incumbent that was moving the other way. And the tactical version of the same instinct was the price: $11 for two pieces of paper, deliberately — cheap enough to be an impulse, expensive enough to feel sacred. What people were paying for wasn't the paper. It was the ritual, and the price told them so.

---

## 3. Progress

**How far along are you?**

> Tithe is built and running today. Build 2.0 (20) is live on TestFlight, and the purchase flow — both the monthly and annual subscription, StoreKit 2, 14-day trial — is verified end to end on hardware. The core product is in that build: focus sessions with real consequences (charity donations through Every.org and HealthKit-verified fitness earn-back are fully live today; the third consequence, a transfer to the member's own savings or investment account, is built and tested behind a server-side kill switch and activates in the weeks after launch — the full story of why is below, under "did anything change"), the Algorithm Audit, scheduling, and Community.
>
> On Community specifically, to be precise about what's live versus what's coming: today it ships as the editorial and aggregate-count layer — eight Tithe-written pieces plus a weekly count of members practicing, no feed, no profiles, nothing user-generated. The peer-to-peer presence layer (members seeing each other's live status) activates post-launch, once there's enough member density for it to mean anything rather than being an empty room.
>
> We're carrying 545 passing tests across the iOS suite (0 failing, 4 skipped, 549 total) and 48 passing backend tests covering the money-rail and calendar-disconnect paths. Outside counsel is mid-review of our compliance pack. We submit to App Review on August 1 and expect to be live for a small, invite-only founding cohort by August 10.
>
> A small deliberate cohort of 10–25 people has the TestFlight build installed today, and a subset of those testers have completed at least one focus session. A handful more have said, verbally, that they'll subscribe when the paywall turns on August 10 — no written pre-commitments. The public waitlist at takeyourtithe.com/join went live July 24.

**How long have each of you been working on this? How much of that has been full-time?**

> The idea crystallized in early 2026. Coding began three to four months ago. Full-time since May 2026. That means idea to App Store submission in roughly seven months, TestFlight since July 21, and public launch on August 10. Prior to that I was operating New York Memento (running today under an outside operator) and, before that, on the buy-side of digital advertising at Google — described in the founder section and in §4.

**When will you have a prototype or beta?**
> We have one now, live on TestFlight since July 21, 2026. Demo URL above (§1).

**How many active users or customers do you have? How many are paying? Who is paying you the most, and how much do they pay you?**

> 10–25 people have the current TestFlight build installed; a subset has completed at least one focus session. Nobody is paying yet, by design — the app is pre-revenue until the August 10 public launch, when the 14-day trial and the $9.99/month or $79.99/year subscription go live. A handful of testers have said verbally they'll subscribe at launch; nothing signed. No pre-commitments in writing.

**If you have revenue, please list the month-by-month revenue for the last few months. If not, use the space to explain the trajectory of any key business metrics.**

> Pre-revenue. The trajectory that matters right now isn't revenue — it's the compliance and infrastructure work that had to land before the paywall could turn on responsibly. The money-movement architecture was rebuilt in the last three weeks specifically so it could launch without a licensed money-transmitter relationship (full story below, under "did anything change"), and that work is now done and tested, not still in progress. Bottoms-up internal targets for month 12 post-launch: roughly 1,200–1,800 paying members and $8,000–$12,000 MRR on premium subscription (no discounting, no paid acquisition), scaling toward $20,000+ MRR at 18–24 months.

**Anything else you would like us to know regarding your revenue or growth rate?**

> In May 2026 Pinterest launched a brand campaign built on the line "The best thing you can find online is a reason to go offline" — plus "Less URL. More IRL." — positioning itself as the anti-social-media app. That is a large tech company arriving publicly at the thesis Memento had already tested at retail, and Pinterest's own team found Memento organically and reached out. I expect that validation vector to repeat for Tithe post-launch.

**If you're applying with the same idea as before, did anything change? If you applied with a different idea, tell us why you changed and what you learned.**

> This is a first application, but the idea went through a real pivot three weeks ago, and it's the most important thing in this application, so I'll tell it in full.
>
> Tithe was built to run its savings consequence through Dwolla, a licensed ACH processor: link a bank via Plaid, transfer real money through Dwolla when a member breaks a session. On July 21, Dwolla came back with enterprise-floor terms for production approval — roughly $5,000 a month minimum, a reserve requirement, and $100k a month in processing history for three months just to qualify. That's priced for a company at a scale we aren't at yet, not a pre-launch app.
>
> We could have gone shopping for a cheaper processor. Instead we asked a different question: does Tithe actually need to move the money at all?
>
> The answer was no. We rebuilt the consequence path so the member moves their own money, between their own linked accounts, at the moment they break a session. Tithe never originates a transfer, never touches the funds, never needs a money-transmitter relationship. It only verifies, after the fact, using the same read-only Plaid connection we'd already built for account linking, that the transfer actually happened.
>
> That single architectural move deleted money transmission, KYC and SSN collection, processor minimums, and reserve requirements, and it made the product better, not just cheaper to run. The old design was a silent debit — convenient, but something that happened to the member. The new design is a deliberate act performed at the exact moment of temptation: the member has to physically open their own banking app and move the money themselves, which is a more honest test of whether they meant it when they set the consequence than an automatic transfer ever was. We didn't route around a regulatory problem. The regulatory problem was pointing at a design flaw, and fixing the design fixed the regulatory exposure as a side effect, not the other way around.
>
> What I learned: the cheapest version of a hard constraint to solve is usually not "find a workaround" — it's "ask whether the constraint is describing something true about the product." This one was.

**If you have already participated or committed to participate in an incubator, "accelerator," or "class" of any kind, please tell us about it.**
> None.

---

## 4. The idea

**Why did you pick this idea to work on? Do you have domain expertise in this area? How do you know people need what you're making?**

> I spent two-plus years in ad sales at Google — the buy-side of the attention economy — watching brands pay more each quarter to reach an audience that was reaching back less. My honors thesis on Gen Z consumer behavior had already read the direction: culture was going to swing hard back toward presence, the tangible, and the human. I took a bet on that thesis and built New York Memento, a physical memory experience in the West Village where paying $11 buys four minutes of uninterrupted time with the people you're with. In the first twelve months, 24,000 people paid for it.
>
> Running Memento showed me something the market data alone wouldn't have: members would walk out of the booth, film prints still warm in their hand, and unlock their phones on the sidewalk within twenty feet of the door. The intervention was working, and it was working exactly as far as the sidewalk. The next honest form of the same thesis had to move onto the phone itself.
>
> The demand signal is now everywhere. Forty-seven percent of people under thirty are actively cutting screen time. Phone-free events grew 567% globally between 2024 and 2025, with U.S. event volume up 388% and attendance up 913% — demand outrunning supply, which is the signal that matters. In the first quarter of 2026 alone, phone-free events already reached over a third of all of 2025's global volume. In May 2026 Pinterest built an entire brand campaign on the line "The best thing you can find online is a reason to go offline" — a large tech company arriving publicly at a thesis Memento had already tested at retail two years earlier. But here's the paradox: we can't actually leave. Our work, our money, our people are inside the phone. The answer isn't deleting the app or throwing away the device. It's making our attention finally give something back. Everything shipping today either restricts access or reports on it after the fact. Nothing prices the specific moment attention leaves. That's the gap Tithe closes.

*(Sourcing note: the 567% figure and its sub-metrics come from Eventbrite's 2026 phone-free events analysis, independently verified against DJ Mag, Mixmag, Fitt Insider, and Good News Network. Holds under diligence.)*

**What's new about what you're making? What substitutes do people resort to because it doesn't exist yet (or they don't know about it)?**

> We talk about the attention economy — but no one defined the currency, and it only flows one way: to the brands, the algorithms, the person on the other side of the screen. With Tithe, you finally get a return on it.
>
> Right now people resort to: turning off notifications and hoping it holds; screen-time reports that produce guilt with no consequence attached to it; blockers that can be swiped past or disabled in ten seconds because there's nothing real at stake in disabling them; deposit-contract apps that send the forfeited money to a stranger's pool, or to the app itself; or just switching to a dumbphone, which solves the problem by removing the computer instead of changing the person's relationship to it. None of these price the actual moment of temptation. They either have no teeth, or the teeth bite in the wrong direction — money that leaves the person's life for good, or worse, ends up in the product's own revenue.

**Who are your competitors? What do you understand about your business that they don't?**

> The closest comparisons are Opal, one sec, Forfeit, and the ScreenZen class of app. Opal and one sec are friction and blocking with no real financial stakes attached — either wrapped in streaks and gamification that its own users say cheapens the emotional work ("streaks and gems make the emotional work feel performative" is a real line from Opal's own reviews), or bottomed out at a soft "wait ten seconds and continue." Forfeit is the one competitor with real money on the line, but the money leaves the member forever — it goes to a stranger, a cause the app picked, or the app's own account, which is structurally identical to a fine. Fines make people feel punished, and punished people either rationalize their way past it ("I'll just eat the loss") or quit the app.
>
> What we understand that they don't: no shipping product routes a broken commitment's money back into the member's own future. Every competitor's stake is a loss to someone else. Tithe's default consequence makes the member richer for having failed — which sounds like a paradox until you notice what it removes: the "I'll just eat the loss" rationalization gets much harder when the loss is your own money moving to your own account, and the profit-motive suspicion users level at every other stakes app disappears, because Tithe's revenue is the subscription, not the failure. Nobody else can copy this without unwinding their own business model. Several of these competitors need the failure — financially or through engagement metrics — in order to work. We don't.

**How do or will you make money? How much could you make?**

> **How we make money, today:** subscription. $9.99/month or $79.99/year, a 14-day trial, annual presented first. Both products are live in App Store Connect and the purchase flow is verified end to end on hardware. No free tier, no ads, no selling data, and — because of the self-transfer architecture — no cut of anyone's money. The subscription is the entire revenue model at launch, and it is deliberately the first real stake a member puts down.
>
> **How big — honestly, in two parts.**
>
> The focus app is the wedge, not the company. As a premium subscription focus app alone, the ceiling is roughly the ceiling of this category's winners: Calm reached several million paying subscribers, Opal hundreds of thousands. A category-defining premium app here plausibly reaches low-hundreds-of-thousands of paying members, on the order of $10–40M ARR. That is a real business. On its own it may not be a fund-returner, and I would rather say that plainly than point at a TAM chart.
>
> The company is the layer underneath. Tithe converts a person's intention, at the moment of their clearest judgment, into real financial action they would not otherwise take. Today it is pointed at attention. The mechanic — real stakes on a pre-committed decision — is the most validated intervention in behavioral economics, and it generalizes to every domain where people fail to do what they intend: saving, investing, giving, health. The automated-savings and micro-investing category (Acorns and its cohort) already proved two things: consumers will attach money movement to behavior, and doing it well builds a large company. Those apps made saving passive and frictionless. Tithe makes it consequential and active, which is a stronger behavioral hook — and the self-transfer pivot means we do it without becoming a money transmitter, so the money layer scales without the regulatory weight that caps everyone else.
>
> That opens three revenue lines that compound as the money layer activates after launch, none of which break the model:
>
> 1. **Subscription** (live) — premium ARPU. The no-discount brand is the pricing-power and retention engine, not a growth limiter.
> 2. **Destination partnerships** (post-launch, brand-safe) — Tithe routes verified, high-intent value into investment accounts, IRAs, and vetted causes. A brokerage will pay to acquire a member who is actively moving money toward savings; that revenue aligns with the member's interest instead of extracting from it, and it scales with money-movement volume rather than headcount.
> 3. **Commitment expansion** (post-launch) — once a member trusts Tithe to hold them to one commitment with real stakes, the same architecture extends to savings, fitness, and habit goals directly, deepening retention and share of the behavior-change wallet.
>
> **What has to be true.** The venture case rests on one number I do not have yet, because we are pre-launch: retention at premium price. The refusal brand — no discounts, no streaks, no paid acquisition — is a coherent venture bet only if it produces the low churn and zero-CAC word-of-mouth it is built for. If it does, "we grow slower and keep members for years at full price" beats a discount-and-churn consumer app. If it does not, we are the $10–40M focus app — still a good outcome, just not the one I am building for. The first cohort after August 10 is that test. Bottoms-up for month 12: roughly 1,200–1,800 paying members and $8,000–$12,000 MRR, scaling toward $20,000+ MRR at 18–24 months, on word-of-mouth and editorial distribution rather than paid acquisition.

**Which category best describes your company?**
> Consumer.

**If you had any other ideas you considered applying with, please list them.**
> None.

---

## 5. Equity and finances

*(Context, not a question: YC's standard deal is $500,000 for 7% on a post-money SAFE plus an uncapped MFN SAFE.)*

**Have you formed any legal entity yet?**
> Yes. Take Your Tithe LLC, formed in New York state. Happy to convert to a Delaware C-corp per YC standard on acceptance.

**If you have formed a legal entity, please list all legal entities you have and where each was formed.**
> - Take Your Tithe LLC — New York
> - New York Memento LLC — New York (prior venture, currently running under an outside operator with minimal founder time)

**Please describe the breakdown of the equity ownership among the founders, employees, and any other stockholders, in percentages.**
> Founder & CEO: 100%. No outside investors, no issued advisor stock, no employees.

**Have you taken any investment yet?**
> None.

**How much money do you spend per month?**
> $1,000–$3,000/month, primarily infrastructure (Apple, Firebase, domain, subscriptions) and outside counsel for the compliance review of the payments architecture. No founder draw. [FOUNDER — refine to exact figure before submission.]

**How much money does your company have in the bank now?**
> $10,000–$50,000. [FOUNDER — refine to exact figure before submission.]

**How long is your runway?**
> Roughly 6–12 months at current burn, and the paywall turns on with the public launch on August 10 — at which point the revenue picture changes and I'd rather report on the first cohort than project runway on the pre-revenue baseline. [FOUNDER — refine once exact cash + burn are locked.]

---

## 6. Closing

**Please tell us something surprising or amusing that one of you has discovered.**

> I was privately certain for years that people were quietly desperate for the same thing I was — a way to feel present, on purpose. I thought I was alone in it. Twenty-four thousand Memento sessions later, I found out I wasn't. What surprised me wasn't that Memento worked. It was how many people had been walking around with the same specific loneliness I'd assumed was mine alone.

**What convinced you to apply to Y Combinator?**

> Tithe is built on refusing most of what growth marketing rewards — no discounts, no streaks, no paid acquisition, no urgency mechanics, enforced as a standing rule, not a guideline. That works, but it's slow by design. The regulatory and rails problem we solved ourselves this month (see §3–4) is exactly the kind of problem a room full of people who've solved something adjacent before could have shortened by months, and the batch is as much a test of the plan as it is capital. I've watched founders I know go through YC and change what they were building for the better; I want the same room, in the same way, at this next phase.

**How did you hear about Y Combinator?**
> Through founders I know who went through it.

---

## Appendix — 60-second founder video, beat scaffold

This is a beat sheet, not a script. YC explicitly prefers raw over polished. Say each beat in your own words, in one continuous take if you can, cut only if you have to.

**Beat 1 — Who I am**
> Ireland McGill. Two-plus years at Google in ad sales — the buy-side of the attention economy. Before that, honors research on Gen Z consumer behavior. In 2024 I built New York Memento, a nineteen-square-foot film-based memory experience in the West Village that did nearly $400,000 in twelve months, self-funded. Memento is now running under an outside operator with minimal founder time. Tithe is the digital second act on the same thesis: presence is my generation's most valuable asset.

**Beat 2 — What Tithe does, in one sentence**
> "You set a session, and if you break early, your attention redirects into something worthy: money into your savings, a donation to a cause you believe in, or a goal toward your own fitness."

**Beat 3 — The insight**
- We built this to run on Dwolla, a licensed ACH processor.
- Dwolla came back with enterprise pricing we couldn't justify pre-launch.
- We didn't go shop for a cheaper processor. We asked whether Tithe needed to touch the money at all.
- It didn't. Now the member moves their own money between their own accounts, and Tithe just verifies it happened, over a read-only bank connection, after the fact.
- Say what that deleted: money transmission, KYC and SSN collection, processor minimums, reserve requirements.
- Say why it's a better product, not just a cheaper one: the member has to actually get up and do it, at the moment of temptation, instead of a silent debit happening to them.

**Beat 4 — Where we are**
- TestFlight build live, purchase flow verified on hardware.
- 545 iOS tests passing, 48 backend tests passing.
- App Review submission August 1. Public launch August 10.
- A small deliberate cohort of 10–25 people on the TestFlight build today.

**Beat 5 — Why me**
> I've been building for this cultural shift for years, before it had a name. My Google-era research pointed at where culture was going; Memento was the first physical bet I placed and it worked; Tithe is the digital form of the same thesis. The mechanic works — I know because I ran it at 24,000 sessions. What I'm doing with Tithe is moving the same intervention onto the phone itself, where it can meet people at the moment of temptation instead of the moment they walk into a booth. I've done the work of turning a private conviction into a business once. I'd like to do it at the next scale, and this is the batch that shortens the loop.

---

## Before you submit

- [ ] Confirm the question wording against the live form at `apply.ycombinator.com` (see confidence note in §0).
- [ ] Refine cash-in-bank and monthly-burn to exact figures in §5, then update runway.
- [ ] Add the hack story in §2 — a short specific story from Memento's early days (recommended), or a defensible short answer leaning on operator-side seam-finding.
- [ ] Confirm exact TestFlight install count and sessions-completed count from App Store Connect; drop into §3 if you want exact numbers instead of the 10–25 range.
- [ ] Record the 60–90s demo screen recording tonight; upload unlisted; paste URL into §1.
- [ ] Record the 1-min founder-intro video against the Appendix beat sheet tonight; upload unlisted (not private); paste URL into §2.
- [ ] Do one pass against the live form and adjust for wording drift.
- [ ] Submit before Monday, July 27, 8:00 PM PT — treat early evening ET as the internal wall.

Sources: [YC Apply page](https://www.ycombinator.com/apply), [Eventbrite phone-free events analysis (via DJ Mag)](https://djmag.com/news/phone-free-events-567-2024-report-finds), [Shizune — 32 Successful YC Application Examples](https://shizune.co/yc-application-examples).
