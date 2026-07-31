# YC — Paste-Ready Submission Packet

**Deadline: Monday July 27, 8:00 PM PT / 11:00 PM ET.**
Everything below is final copy. Paste each block straight into the matching field at `apply.ycombinator.com`.

**Three fields still need you** — marked 🔴. Everything else is done.

---

## 🔴 BEFORE YOU START — the three gaps

| # | Field | What's needed | Time |
|---|---|---|---|
| 1 | Demo URL | Upload `tithe-demo-final.mov` to YouTube as **unlisted** (not private). Paste URL. | 3 min |
| 2 | Founder video URL | Record ~60s against the beat sheet at the bottom of this file. Unlisted YouTube. | 25 min |
| 3 | Cash + burn | Bank balance and last month's actual expenses. Two numbers. | 2 min |

---

# COMPANY

**Company name**
```
Tithe
```

**Company URL**
```
https://takeyourtithe.com
```

**Demo URL** 🔴
```
[paste unlisted YouTube link to tithe-demo-final.mov]
```

**Describe what your company does in 50 characters or less**
```
A focus app that pays your savings when you break.
```
*(49 characters)*

**What is your company going to make?**
```
Tithe is an iOS app that puts a real, member-chosen consequence behind a focus session. Before a session starts, the member decides what breaking their own commitment will cost — an amount between $10 and $100 — and where it goes: to their own savings or investment account, to a charity of their choice (processed through Every.org), or to a HealthKit-verified workout they have to complete before their apps unlock again. Once the session starts, the apps they flagged go dark under Apple's Screen Time controls.

If a member tries to leave early, there's no guilt trip and no streak to protect. There's one specific, deliberate confirmation screen showing exactly what they're about to trigger, and if they go through with it, the thing actually happens: real money moves, a real donation posts, a real workout gets logged and verified.

Two more pieces complete the product. The Algorithm Audit is a short, specific quiz that walks a member through the actual manipulation mechanics of the apps they already use — the feed switch, the streak, the variable reward — and ends in commitments the member makes to themselves, not tips from us. Community is the third piece: a small layer carrying Tithe-authored writing on attention and presence, an honest aggregate count of members practicing that week, and, as membership density grows, ambient presence between the people a member has personally chosen to connect with. Never a feed, never likes, never a public profile.

We call the whole thing commitment architecture, not behavior-change software. Tithe doesn't coach and it doesn't nudge. The member is the author; Tithe just holds them to what they already decided.
```

**Where do you live now, and where would the company be based after YC?**
```
New York City. I plan to be in San Francisco for the full three-month batch if accepted.
```

---

# FOUNDERS

**Founder video URL** 🔴
```
[paste unlisted YouTube link — beat sheet at bottom of this file]
```

**Who writes code, or does other technical work on your product?**
```
I wrote the entire iOS codebase — Swift, SwiftData, StoreKit 2, the Screen Time / Family Controls extensions, the recovery loader that keeps the store honest through migrations — and the Firebase Cloud Functions that handle Plaid webhooks and paywall entitlements. AI coding tools (Claude Code, Cursor) have been a significant multiplier on my timeline, and I want to be direct about that. In 2026 the honest answer is not "no assistance." But every architectural decision, every non-trivial piece of business logic, every debugging pass, and every compliance-shaped choice is mine. Nothing was contracted out. The technical capability lives inside the company because I am the company.
```

**Cofounder status**
```
Solo. No cofounder. I've built Tithe entirely on my own; a small early-testing circle is on a founder-comp basis and no one else has equity, authority, or day-to-day involvement in the product.
```

**Interesting project two or more of you created together**
```
Not applicable — solo founder.
```

**Something impressive you've built or achieved**
```
I built New York Memento — a nineteen-square-foot film-based memory experience in the West Village where two prints and $11 buy someone four uninterrupted minutes with the people they're with — self-funded, from zero to nearly $400,000 in its first twelve months. Over 24,000 sessions and 50,000+ people through the door in year one, and a dual model spanning walk-in guests and brand partners including Pinterest and Rent the Runway — Pinterest sought us out — entirely before a single outside dollar came in. Memento is now running under an outside operator with minimal founder time. I built it as the first physical proof of a thesis I call the Realness Renaissance — presence is my generation's most valuable asset, and I'm building the brands that create space for it. Tithe is the digital second act on the same thesis.
```

**A time you hacked a non-computer system**
```
The clearest instance: while I was inside Google Ads — being paid to help brands buy human attention — my honors thesis on Gen Z consumer behavior argued the opposite was about to be worth more. Culture was going to swing hard toward presence, the tangible, and the analog before the word came into circulation. So I did something slightly disloyal to the industry paying me: I acted on the thesis on their time. I opened a nineteen-square-foot booth in the West Village charging $11 for four minutes of a technology — film photography — that had been dead for a decade, on the bet that presence would get repriced fast. Twelve months later, 50,000+ people had paid across 24,000 sessions; Pinterest's offline-experience team sought the booth out and partnered with us; Fortune reclassified analog nostalgia as a $5B category. The hack wasn't a favor or a permit trick — it was taking an uncontested position on where consumer attention was going while I was still inside the incumbent that was moving the other way. And the tactical version of the same instinct was the price: $11 for two pieces of paper, deliberately — cheap enough to be an impulse, expensive enough to feel sacred. What people were paying for wasn't the paper. It was the ritual, and the price told them so.
```

---

# PROGRESS

**How far along are you?**
```
Tithe is built and running today. Build 2.0 (20) is live on TestFlight, and the purchase flow — both the monthly and annual subscription, StoreKit 2, 14-day trial — is verified end to end on hardware. The core product is in that build: focus sessions with real consequences (charity donations through Every.org and HealthKit-verified fitness earn-back are fully live today; the third consequence, a transfer to the member's own savings or investment account, is built and tested behind a server-side kill switch and activates in the weeks after launch), the Algorithm Audit, scheduling, and Community.

On Community specifically: today it ships as the editorial and aggregate-count layer — eight Tithe-written pieces plus a weekly count of members practicing, no feed, no profiles, nothing user-generated. The peer-to-peer presence layer activates post-launch, once there's enough member density for it to mean anything rather than being an empty room.

We're carrying 545 passing tests across the iOS suite (0 failing, 4 skipped) and 48 passing backend tests covering the money-rail and calendar-disconnect paths. Outside counsel is mid-review of our compliance pack. We submit to App Review on August 1 and expect to be live for a small, invite-only founding cohort by August 10.

A small deliberate cohort of 10–25 people has the TestFlight build installed today, and a subset have completed at least one focus session. A handful more have said, verbally, that they'll subscribe when the paywall turns on August 10 — no written pre-commitments.
```

**How long have you been working on this? How much full-time?**
```
The idea crystallized in early 2026. Coding began three to four months ago. Full-time since May 2026 — roughly seven months from decision to App Store submission, with TestFlight live since July 21 and public launch on August 10. Prior to that I was operating New York Memento (running today under an outside operator) and, before that, on the buy side of digital advertising at Google.
```

**When will you have a prototype or beta?**
```
We have one now, live on TestFlight since July 21, 2026.
```

**How many active users or customers? How many paying?**
```
10–25 people have the current TestFlight build installed; a subset have completed at least one focus session. Nobody is paying yet, by design — the app is pre-revenue until the August 10 public launch, when the 14-day trial and the $9.99/month or $79.99/year subscription go live. A handful of testers have said verbally they'll subscribe at launch; nothing signed. No pre-commitments in writing.
```

**Revenue / key business metrics**
```
Pre-revenue. The trajectory that matters right now isn't revenue — it's the compliance and infrastructure work that had to land before the paywall could turn on responsibly. The money-movement architecture was rebuilt in the last three weeks specifically so it could launch without a licensed money-transmitter relationship, and that work is now done and tested, not still in progress. Bottoms-up internal targets for month 12 post-launch: roughly 1,200–1,800 paying members and $8,000–$12,000 MRR on premium subscription with no discounting and no paid acquisition, scaling toward $20,000+ MRR at 18–24 months.
```

**Anything else about revenue or growth rate?**
```
In May 2026 Pinterest launched a brand campaign built on the line "The best thing you can find online is a reason to go offline" — plus "Less URL. More IRL." — positioning itself as the anti-social-media app. That is a large tech company arriving publicly at the thesis Memento had already tested at retail, and Pinterest's own team found Memento organically and reached out. I expect that validation vector to repeat for Tithe post-launch.
```

**Did anything change? / What did you learn?**
```
This is a first application, but the idea went through a real pivot three weeks ago, and it's the most important thing in this application, so I'll tell it in full.

Tithe was built to run its savings consequence through Dwolla, a licensed ACH processor: link a bank via Plaid, transfer real money through Dwolla when a member breaks a session. On July 21, Dwolla came back with enterprise-floor terms for production approval — roughly $5,000 a month minimum, a reserve requirement, and $100k a month in processing history for three months just to qualify. That's priced for a company at a scale we aren't at yet, not a pre-launch app.

We could have gone shopping for a cheaper processor. Instead we asked a different question: does Tithe actually need to move the money at all?

The answer was no. We rebuilt the consequence path so the member moves their own money, between their own linked accounts, at the moment they break a session. Tithe never originates a transfer, never touches the funds, never needs a money-transmitter relationship. It only verifies, after the fact, using the same read-only Plaid connection we'd already built for account linking, that the transfer actually happened.

That single architectural move deleted money transmission, KYC and SSN collection, processor minimums, and reserve requirements, and it made the product better, not just cheaper to run. The old design was a silent debit — convenient, but something that happened to the member. The new design is a deliberate act performed at the exact moment of temptation: the member has to physically open their own banking app and move the money themselves, which is a more honest test of whether they meant it when they set the consequence than an automatic transfer ever was. We didn't route around a regulatory problem. The regulatory problem was pointing at a design flaw, and fixing the design fixed the regulatory exposure as a side effect, not the other way around.

What I learned: the cheapest version of a hard constraint to solve is usually not "find a workaround" — it's "ask whether the constraint is describing something true about the product." This one was.
```

**Prior incubator / accelerator**
```
None.
```

---

# THE IDEA

**Why did you pick this idea? Domain expertise? How do you know people need it?**
```
I spent two-plus years at Google working on the buy side of the attention economy, watching brands pay more each quarter to reach an audience that was reaching back less. Prior to that, my collegiate honors thesis on Gen Z consumer behavior had already read the direction before it even surfaced: culture was going to swing hard back toward presence, the tangible, and the human. I took a bet on that thesis and built New York Memento, a physical memory experience in the West Village where paying $11 buys you minutes of uninterrupted time with the people you're with, even just yourself. In the first twelve months, 50,000+ people resonated and paid for it.

Running Memento showed me something the market data alone wouldn't have: members would walk out of the booth, film prints still warm in their hand, and unlock their phones on the sidewalk within twenty feet of the door. The intervention was working, and it was working exactly as far as the sidewalk. The next honest form of the same thesis had to move onto the phone itself.

The demand signal is now everywhere. Nearly half of people under thirty are actively cutting screen time. Phone-free events grew 567% globally between 2024 and 2025, with U.S. event volume up 388% and attendance up 913%. The demand is outrunning supply, which is the key signal that matters. In May 2026 Pinterest built an entire brand campaign on the line "The best thing you can find online is a reason to go offline" — a large tech company arriving publicly at a thesis Memento had already tested a year prior. I know they got there independently, because they came to us: Pinterest sought Memento out as one of the brands already leading that shift, and we partnered with them on it. When a platform that size goes looking for proof the offline thesis works and lands on a nineteen-square-foot booth in the West Village, that tells you where this is heading. But here's the paradox: we can't actually leave. Our work, our money, our people are inside the phone. The answer isn't deleting the app or throwing away the device. It's making our attention finally give something back. Everything shipping today either restricts access or reports on it after the fact. Nothing prices the specific moment attention leaves. That's the gap Tithe closes.
```

**What's new about what you're making? What substitutes do people use?**
```
We talk about the attention economy — but no one defined the currency, and it only flows one way: to the brands, the algorithms, the person on the other side of the screen. With Tithe, you finally get a return on it.

Right now people resort to: turning off notifications and hoping it holds; screen-time reports that produce guilt with no consequence attached to it; blockers that can be swiped past or disabled in ten seconds because there's nothing real at stake in disabling them; deposit-contract apps that send the forfeited money to a stranger's pool, or to the app itself; or just switching to a dumbphone, which solves the problem by removing the computer instead of changing the person's relationship to it. None of these price the actual moment of temptation. They either have no teeth, or the teeth bite in the wrong direction — money that leaves the person's life for good, or worse, ends up in the product's own revenue.
```

**Who are your competitors? What do you understand that they don't?**
```
The closest comparisons are Opal, one sec, Forfeit, and the ScreenZen class of app. Opal and one sec are friction and blocking with no real financial stakes attached — either wrapped in streaks and gamification that its own users say cheapens the emotional work ("streaks and gems make the emotional work feel performative" is a real line from Opal's own reviews), or bottomed out at a soft "wait ten seconds and continue." Forfeit is the one competitor with real money on the line, but the money leaves the member forever — it goes to a stranger, a cause the app picked, or the app's own account, which is structurally identical to a fine. Fines make people feel punished, and punished people either rationalize their way past it ("I'll just eat the loss") or quit the app.

What we understand that they don't: no shipping product routes a broken commitment's money back into the member's own future. Every competitor's stake is a loss to someone else. Tithe's default consequence makes the member richer for having failed — which sounds like a paradox until you notice what it removes: the "I'll just eat the loss" rationalization gets much harder when the loss is your own money moving to your own account, and the profit-motive suspicion users level at every other stakes app disappears, because Tithe's revenue is the subscription, not the failure. Nobody else can copy this without unwinding their own business model. Several of these competitors need the failure — financially or through engagement metrics — in order to work. We don't.
```

**How will you make money? How much could you make?**
```
How we make money, today: subscription. $9.99/month or $79.99/year, a 14-day trial, annual presented first. Both products are live in App Store Connect and the purchase flow is verified end to end on hardware. No free tier, no ads, no selling data, and — because of the self-transfer architecture — no cut of anyone's money. The subscription is the entire revenue model at launch, and it is deliberately the first real stake a member puts down.

How big — sized bottoms-up, not off a TAM chart.

Start with demonstrated intent rather than total smartphone users. 53% of U.S. adults say they want to reduce their screen time, and 36% have actively tried in the last twelve months. Against roughly 260M U.S. adults, that is ~94M people who have already taken an action against their own phone use. Under 30 the numbers are steeper — 69% want to cut, 47% have tried — and among 18–44s specifically the active-intent pool is ~47M. That is the population Tithe is built for: people who have already decided, and failed, on their own.

The category is barely penetrated. Opal is the current leader at roughly $10M ARR on ~4M users — call it ~125K paying subscribers. Against a ~94M active-intent pool, the category leader has converted about 0.13%. This is not a saturated market being fought over; it is a market where nobody has yet built the thing that works, which is exactly why intent keeps rising while average screen time does not fall.

At a blended ~$80 annual revenue per member (annual-first pricing, $79.99/yr and $9.99/mo), against the ~47M core U.S. segment:

- 0.5% penetration → ~235K members → ~$19M ARR
- 1% → ~470K members → ~$38M ARR
- 2% → ~940K members → ~$75M ARR

Two percent of the people who have already tried to cut their screen time is a $75M ARR business in the U.S. alone, before any international expansion, and Calm demonstrated that a category winner in adjacent consumer wellness reaches several million paying subscribers — an order of magnitude above that.

But the focus app is the wedge, not the company. Tithe converts a person's intention, at the moment of their clearest judgment, into real financial action they would not otherwise take. Today it is pointed at attention. The mechanic — real stakes on a pre-committed decision — is the most validated intervention in behavioral economics, and it generalizes to every domain where people fail to do what they intend: saving, investing, giving, health. The automated-savings and micro-investing category (Acorns and its cohort) already proved two things: consumers will attach money movement to behavior, and doing it well builds a large company. Those apps made saving passive and frictionless. Tithe makes it consequential and active, which is a stronger behavioral hook — and the self-transfer pivot means we do it without becoming a money transmitter, so the money layer scales without the regulatory weight that caps everyone else.

That opens three revenue lines that compound as the money layer activates after launch, none of which break the model:

1. Subscription (live) — premium ARPU. The no-discount brand is the pricing-power and retention engine, not a growth limiter.
2. Destination partnerships (post-launch, brand-safe) — Tithe routes verified, high-intent value into investment accounts, IRAs, and vetted causes. A brokerage will pay to acquire a member who is actively moving money toward savings; that revenue aligns with the member's interest instead of extracting from it, and it scales with money-movement volume rather than headcount.
3. Commitment expansion (post-launch) — once a member trusts Tithe to hold them to one commitment with real stakes, the same architecture extends to savings, fitness, and habit goals directly.

What has to be true. The venture case rests on one number I do not have yet, because we are pre-launch: retention at premium price. The refusal brand — no discounts, no streaks, no paid acquisition — is a coherent venture bet only if it produces the low churn and zero-CAC word-of-mouth it is built for. If it does, "we grow slower and keep members for years at full price" beats a discount-and-churn consumer app. If it does not, we are the $20–40M focus app — still a good outcome, just not the one I am building for. The first cohort after August 10 is that test.
```

**Category**
```
Consumer
```

**Other ideas you considered**
```
None.
```

---

# EQUITY & FINANCES

**Have you formed a legal entity?**
```
Yes. Take Your Tithe LLC, formed in New York state. Happy to convert to a Delaware C-corp per YC standard on acceptance.
```

**List all legal entities**
```
Take Your Tithe LLC — New York
New York Memento LLC — New York (prior venture, currently running under an outside operator)
```

**Equity breakdown**
```
Founder & CEO: 100%. No outside investors, no issued advisor stock, no employees.
```

**Have you taken any investment?**
```
None.
```

**How much do you spend per month?** 🔴
```
[exact figure — was in the $1,000–$3,000 range. Infrastructure (Apple, Firebase, domain, subscriptions) + outside counsel for the payments compliance review. No founder draw.]
```

**How much money does the company have in the bank?** 🔴
```
[exact figure — was in the $10,000–$50,000 range]
```

**How long is your runway?** 🔴
```
[cash ÷ burn = N months. Then add: "The paywall turns on with the public launch on August 10, at which point the revenue picture changes."]
```

---

# CLOSING

**Something surprising or amusing you've discovered**
```
I was privately certain for years that people were quietly desperate for the same thing I was — a way to feel present, on purpose. I thought I was alone in it. Fifty thousand people later, I found out I wasn't. What surprised me wasn't that Memento worked. It was how many people had been walking around with the same specific loneliness I'd assumed was mine alone.
```

**What convinced you to apply to YC?**
```
Tithe is built on refusing most of what growth marketing rewards — no discounts, no streaks, no paid acquisition, no urgency mechanics, enforced as a standing rule, not a guideline. That works, but it's slow by design. The regulatory and rails problem we solved ourselves this month is exactly the kind of problem a room full of people who've solved something adjacent before could have shortened by months, and the batch is as much a test of the plan as it is capital. I've watched founders I know go through YC and change what they were building for the better; I want the same room, in the same way, at this next phase.
```

**How did you hear about YC?**
```
Through founders I know who went through it.
```

---

# 🎥 FOUNDER VIDEO — beat sheet

~145 words, ~60 seconds at a natural pace. Say it in your own cadence. One continuous take. YC explicitly prefers raw over polished — do not over-produce this.

> Hi YC, I'm Ireland McGill, founder of Tithe.
>
> I spent two years at Google in ad sales — the buy side of the attention economy — while my research on Gen Z was reading a shift that was still coming: culture was going to swing hard back to presence.
>
> In 2024 I bet on it with New York Memento, a physical presence business I self-funded to $400K in year one. Tithe is the digital second act on the same thesis.
>
> We call it the attention economy, but no one ever defined the currency — and it only flows one way, to the brands, the algorithms, the person on the other side of the screen. With Tithe, you finally get a return on it. You set a focus session. If you break it early, real money moves — into your own savings, a charity you choose, or a workout you have to complete before your apps unlock. Member-chosen. Real. Not a fine.
>
> Three weeks ago we deleted our money-transmitter dependency by redesigning the mechanic so members move their own money at the moment of temptation. That made the product better, not just cheaper.
>
> TestFlight is live. App Review August 1. Launch August 10.
>
> Your attention is the most valuable currency you own. Tithe makes sure it always goes somewhere worthy.

**Recording notes**
- Unlisted YouTube, **not private** — private means YC cannot watch it.
- Phone camera is fine. Good light on your face, quiet room, look at the lens.
- If you flub a line, keep going. A real take with one stumble beats a polished third take.

---

# ✅ FINAL CHECKLIST

- [ ] Upload `tithe-demo-final.mov` → unlisted YouTube → paste into Demo URL
- [ ] Record founder video → unlisted YouTube → paste into Founder video URL
- [ ] Fill exact cash, exact burn, derived runway
- [ ] Read every answer once against the live form (wording may differ slightly from this packet)
- [ ] Confirm the 50-char line fits the field
- [ ] Submit — target 9:00 PM ET, hard wall 11:00 PM ET

---

# ⚠️ NOT FOR YC — engineering note for after submission

The demo build carries four `#if DEBUG` bypasses added today so the simulator could reach the demo path. All are compiled out of Release, so **TestFlight and App Review are unaffected**. Listed so they are not a surprise later:

| File | Bypass |
|---|---|
| `LaunchConfigService.swift` | savings flag defaults on; Firebase refresh skipped |
| `OnboardingState.swift` | KYC screen removed from routing (permanent — matches the pivot, not Debug-only) |
| `Screen13_Paywall.swift` | paywall auto-advances |
| `SessionSetupView.swift` | Begin enabled without app selection |

`SessionSetupView.swift` also carries a **real device-side bug fix**: Begin previously required individual app tokens while the summary line accepted categories, so a member who shielded only a category saw their selection acknowledged and Begin stay dead. Both now agree.

Still open for Aug 1: full Dwolla teardown (dead files, unused APIs, stale UserDefaults keys, LegalLinks), StoreKit scheme config to un-skip the 4 subscription tests, and the destination-naming inconsistency (session says "your Future", receipt says "Your Future", ledger says "Savings").
