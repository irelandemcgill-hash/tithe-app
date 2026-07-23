# YC Application — Draft

**DRAFT — FOUNDER REVIEW**

Prepared by tithe-cmo, 2026-07-23 evening. Narrative spine shared with `APP-STORE-LISTING-DRAFT.md` (same night). Source docs read in full: `YC-AND-LISTING-PLAN.md`, `STATUS.md`, `COMMUNITY-SPEC-2026-07-23.md`, `FUTURE-PATH-SELF-TRANSFER.md`, `intelligence/2026-07-22-brief.md` + `2026-07-23-brief.md`, `AppStoreMetadata.md`, `COMPETITIVE-INTELLIGENCE-BRIEF.md`, `DEMO-BRIEF-2026-07-21.md`, the strategy corpus, `CopyBank.swift`.

---

## 0. Deadline verification — read this first

**Batch: Fall 2026.** YC now runs three cycles a year (Winter, Summer, Fall) rather than two — this is a structural change from YC's older Winter/Summer-only cadence, worth knowing going in so the batch name doesn't read as a typo.

**On-time deadline: Monday, July 27, 2026, 8:00 PM PT.** That is **4 days from today** (today is Thursday, July 23). The `YC-AND-LISTING-PLAN.md` working assumption of "~Jul 26" undershoots the real deadline by about a day — good news, it means D3 has slightly more margin than the plan assumed, not less. I'd still hold Jul 26 as the internal target and treat Jul 27 8pm PT as the true hard wall, not the plan.

Batch runs October–December, in person in San Francisco. Late applications are still reviewed on a rolling basis but without a guaranteed timeline, so on-time is the only version of this worth planning around.

**How I verified this:** a direct fetch of `ycombinator.com/apply` today (2026-07-23), cross-checked against two independent web searches that landed on the same date and time independently. I have high confidence in the deadline. I have **medium-high confidence in the exact wording of the questions below** — I reconstructed the question set from multiple secondary sources (founder write-ups, YC-alumni breakdowns, an application-example archive) that agree with each other and with the application's long-standing, multi-year-stable structure, but I could not log into the live applicant portal directly, and YC does occasionally tweak individual question wording between batches. **Do one pass against the live form at `apply.ycombinator.com` before submitting** — treat everything below as "answers ready to paste and adjust for wording drift," not "guaranteed verbatim questions."

If a number belongs somewhere and I don't have it, I wrote `[REAL NUMBER — founder]`. I did not invent one. Ever. If a field is about you personally — background, equity, cofounder status, prior projects — I wrote `[FOUNDER — fill]` with one line on what belongs there. I did not guess at your biography.

---

## 1. Company

**Company name**
> Tithe

**Legal entity name** (for your reference; confirm the exact field format YC wants)
> Take Your Tithe LLC — see §5 on whether this needs a Delaware C-corp conversion before closing, which is YC's standard structure.

**Company url**
> https://takeyourtithe.com

**Demo url**

[FOUNDER — fill. This is the one field the plan already flagged as your call (`YC-AND-LISTING-PLAN.md` Track A): an external TestFlight link (needs 1–2 days of Apple beta review, so start it Jul 24 morning if you want it live) or a 60–90 second screen-recorded demo video (zero Apple dependency, safer given the clock). The plan's own recommendation is both — start the beta review today as a stretch goal, cut the video as the guaranteed fallback, and use whichever is ready when you submit.]

**Describe what your company does in 50 characters or less**
> Real consequences when you break focus.
*(39 characters)*

**What is your company going to make? Please describe your product and what it does or will do.**

> Tithe is an iOS app that puts a real, member-chosen consequence behind a focus session. Before a session starts, the member decides what breaking their own commitment will cost, an amount between $10 and $100, and where it goes: to their own savings or investment account, to a charity of their choice (processed through Every.org), or to a HealthKit-verified workout they have to complete before their apps unlock again. Once the session starts, the apps they flagged go dark under Apple's Screen Time controls.
>
> If a member tries to leave early, there's no guilt trip and no streak to protect. There's one specific, deliberate confirmation screen showing exactly what they're about to trigger, and if they go through with it, the thing actually happens: real money moves, a real donation posts, a real workout gets logged and verified.
>
> Two more pieces complete the product. The Algorithm Audit is a short, specific quiz that walks a member through the actual manipulation mechanics of the apps they already use, the feed switch, the streak, the variable reward, and ends in commitments the member makes to themselves, not tips from us. Community is the third piece: a small layer carrying Tithe-authored writing on attention and presence, an honest aggregate count of members practicing that week, and, as membership density grows, ambient presence between the people a member has personally chosen to connect with. Never a feed, never likes, never a public profile.
>
> We call the whole thing commitment architecture, not behavior-change software. Tithe doesn't coach and it doesn't nudge. The member is the author; Tithe just holds them to what they already decided.

**Where do you live now, and where would the company be based after YC?**

[FOUNDER — fill. State your current city, and your honest plan for the batch (YC batches run in person in SF; most companies say SF for the duration). Don't overstate a relocation you're not actually planning.]

---

## 2. Founders

**Please enter the url of a 1 minute unlisted (not private) YouTube video introducing the founder(s).**

[FOUNDER — fill. See the video script scaffold in the Appendix. Record after the D2 voice pass per the plan; unlisted, not private, or YC can't view it.]

**Who writes code, or does other technical work on your product? Was any of it done by a non-founder?**

[FOUNDER — fill. Name who actually wrote the Swift/iOS codebase and the backend Cloud Functions — you, a cofounder, or contractors, and whether any of it is agency/contractor work. This is a real diligence question for YC; answer it plainly rather than glossing it.]

**If you have a cofounder, how long have you known one another and how did you meet? Have any of the founders not met in person?**

[FOUNDER — fill entirely — solo or cofounder status, and the real story if there's a cofounder. If you're applying solo, say so plainly; YC has funded many solo founders and a manufactured cofounder story reads worse than an honest solo answer.]

**Please tell us about an interesting project, preferably outside of class or work, that two or more of you created together.**

[FOUNDER — fill if there's a cofounder. Not applicable if solo — say so.]

**Please tell us in one or two sentences about something impressive each founder has built or achieved.**

[FOUNDER — fill. This is a credibility question, not a resume line — pick the thing that's actually impressive, not the thing that sounds impressive.]

**Please tell us about the time you most successfully hacked (in a good way) some (non-computer) system to your advantage.**

[FOUNDER — fill. Biographical; YC uses this to see how you think, not to test computer skills. Keep it real and specific, not a parable.]

---

## 3. Progress

**How far along are you?**

> Tithe is built and running today. Build 2.0 (19) is live on TestFlight, and the purchase flow, both the monthly and annual subscription, StoreKit 2, 14-day trial, is verified end to end on hardware. The core product is in that build: focus sessions with real consequences (charity donations through Every.org and HealthKit-verified fitness earn-back are fully live today; the third consequence, a transfer to the member's own savings or investment account, is built and tested behind a server-side kill switch and activates in the weeks after launch, the full story of why is below, under "did anything change"), the Algorithm Audit, scheduling, and Community.
>
> On Community specifically, to be precise about what's live versus what's coming: today it ships as the editorial and aggregate-count layer, eight Tithe-written pieces plus a weekly count of members practicing, no feed, no profiles, nothing user-generated. The peer-to-peer presence layer (members seeing each other's live status) activates post-launch, once there's enough member density for it to mean anything rather than being an empty room.
>
> We're carrying 511 passing tests across the iOS suite (0 failing, 4 skipped) and 48 passing backend tests covering the money-rail and calendar-disconnect paths. Outside counsel is mid-review of our compliance pack. We submit to App Review on August 1 and expect to be live for a small, invite-only founding cohort by August 10.
>
> [REAL NUMBER — founder: how many people have the TestFlight build installed today] have the build installed, and [REAL NUMBER — founder: how many have completed onboarding or run at least one session] have run at least one session. [REAL NUMBER — founder: waitlist or founding-cohort signups, if any, ahead of Aug 10].

**How long have each of you been working on this? How much of that has been full-time?**

[FOUNDER — fill. Timeline and time commitment, per founder if there's more than one.]

**When will you have a prototype or beta?**

> We have one now, live on TestFlight since July 21, 2026. [FOUNDER — fill: paste the demo URL here once decided, matching whichever path you picked in §1.]

**How many active users or customers do you have? How many are paying? Who is paying you the most, and how much do they pay you?**

> [REAL NUMBER — founder: active TestFlight testers]. Nobody is paying yet, by design, the app is pre-revenue until the August 10 public launch, when the 14-day trial and the $9.99/month or $79.99/year subscription go live. [REAL NUMBER — founder: if any founding members have made a verbal or written commitment ahead of launch, note it here; otherwise say so plainly, "no pre-commitments," rather than leaving this implicit.]

**If you have revenue, please list the month-by-month revenue for the last few months. If not, use the space to explain the trajectory of any key business metrics.**

> Pre-revenue. The trajectory that matters right now isn't revenue, it's the compliance and infrastructure work that had to land before the paywall could turn on responsibly: the money-movement architecture was rebuilt in the last three weeks specifically so it could launch without a licensed money-transmitter relationship (full story below, under "did anything change"), and that work is now done and tested, not still in progress. [REAL NUMBER — founder: if you want to give MRR/subscriber targets here, the internal plan targets $1,500–$3,500 MRR and 150–350 paying subscribers by end of Q1 post-launch, and $8,000–$12,000 MRR by month 12 — these are our own internal targets, not achieved numbers; say so if you use them.]

**Anything else you would like us to know regarding your revenue or growth rate?**

[FOUNDER — fill, optional. Only add something here if there's a real number or fact that belongs, not padding.]

**If you're applying with the same idea as before, did anything change? If you applied with a different idea, tell us why you changed and what you learned.**

> This is a first application, but the idea went through a real pivot three weeks ago, and it's the most important thing in this application, so I'll tell it in full here rather than gesture at it.
>
> Tithe was built to run its savings consequence through Dwolla, a licensed ACH processor: link a bank via Plaid, transfer real money through Dwolla when a member breaks a session. On July 21, Dwolla came back with enterprise-floor terms for production approval, roughly $5,000 a month minimum, a reserve requirement, and $100k a month in processing history for three months just to qualify. That's priced for a company at a scale we aren't at yet, not a pre-launch app.
>
> We could have gone shopping for a cheaper processor. Instead we asked a different question: does Tithe actually need to move the money at all?
>
> The answer was no. We rebuilt the consequence path so the member moves their own money, between their own linked accounts, at the moment they break a session. Tithe never originates a transfer, never touches the funds, never needs a money-transmitter relationship. It only verifies, after the fact, using the same read-only Plaid connection we'd already built for account linking, that the transfer actually happened.
>
> That single architectural move deleted money transmission, KYC and SSN collection, processor minimums, and reserve requirements, and it made the product better, not just cheaper to run. The old design was a silent debit, convenient, but something that happened to the member. The new design is a deliberate act performed at the exact moment of temptation: the member has to physically open their own banking app and move the money themselves, which is a more honest test of whether they meant it when they set the consequence than an automatic transfer ever was. We didn't route around a regulatory problem. The regulatory problem was pointing at a design flaw, and fixing the design fixed the regulatory exposure as a side effect, not the other way around.
>
> What I learned: the cheapest version of a hard constraint to solve is usually not "find a workaround," it's "ask whether the constraint is describing something true about the product." This one was.

**If you have already participated or committed to participate in an incubator, "accelerator," or "class" of any kind, please tell us about it.**

[FOUNDER — fill. If none, say "none."]

---

## 4. The idea

**Why did you pick this idea to work on? Do you have domain expertise in this area? How do you know people need what you're making?**

> [Domain/market portion, drafted:] The evidence that people need this arrived from two directions at once. The cultural one: the average knowledge worker now has roughly an hour and twelve minutes of genuinely uninterrupted focus in a workday, attention has gone from an abundant resource to a scarce one, and 88% of heavy AI users report rising burnout even as the tools promising to fix their output multiply. The product one: the behavioral-finance and focus-app category is publicly, visibly searching for a model that holds real financial stakes without either gamifying them (the exact complaint Opal's own users make about streaks and gems) or turning them punitive (the complaint aimed at apps like Forfeit, where the money just disappears). Nobody has shipped the answer. We have a specific, non-obvious reason to believe we know what it is: the self-transfer pivot described above under "did anything change," which turned out to be as much a product insight as a compliance fix.
>
> [FOUNDER — fill: add 1–2 sentences on your own personal relationship to this problem, why you specifically noticed it, tried to solve it for yourself first, whatever the real origin is. This is the part that has to be personal, not researched.]

**What's new about what you're making? What substitutes do people resort to because it doesn't exist yet (or they don't know about it)?**

> Right now people resort to: turning off notifications and hoping it holds; screen-time reports that produce guilt with no consequence attached to it; blockers that can be swiped past or disabled in ten seconds because there's nothing real at stake in disabling them; deposit-contract apps that send the forfeited money to a stranger's pool, or to the app itself; or just switching to a dumbphone, which solves the problem by removing the computer instead of changing the person's relationship to it. None of these price the actual moment of temptation. They either have no teeth, or the teeth bite in the wrong direction, money that leaves the person's life for good, or worse, ends up in the product's own revenue.

**Who are your competitors? What do you understand about your business that they don't?**

> The closest comparisons are Opal, one sec, Forfeit, and the ScreenZen class of app. Opal and one sec are friction and blocking with no real financial stakes attached, either wrapped in streaks and gamification that its own users say cheapens the emotional work ("streaks and gems make the emotional work feel performative" is a real line from Opal's own reviews), or bottomed out at a soft "wait ten seconds and continue." Forfeit is the one competitor with real money on the line, but the money leaves the member forever, it goes to a stranger, a cause the app picked, or the app's own account, which is structurally identical to a fine. Fines make people feel punished, and punished people either rationalize their way past it ("I'll just eat the loss") or quit the app.
>
> What we understand that they don't: no shipping product routes a broken commitment's money back into the member's own future. Every competitor's stake is a loss to someone else. Tithe's default consequence makes the member richer for having failed, which sounds like a paradox until you notice what it removes: the "I'll just eat the loss" rationalization gets much harder when the loss is your own money moving to your own account, and the profit-motive suspicion users level at every other stakes app disappears, because Tithe's revenue is the subscription, not the failure. Nobody else can copy this without unwinding their own business model. Several of these competitors need the failure, financially or through engagement metrics, in order to work. We don't.

**How do or will you make money? How much could you make?**

> Subscription. $9.99/month or $79.99/year, a 14-day free trial, annual presented first. Both products are live in App Store Connect today and the purchase flow is verified end to end on hardware.
>
> On sizing: third-party research firms size the broader screen-time-and-digital-wellbeing app category anywhere from roughly $3.8 billion in 2025 (screen-time management software specifically, one estimate) to tens of billions depending on what's bundled into the category definition (mental health, meditation, wellness apps generally). These are industry estimates, not our own research, and the category boundaries vary enough between reports that [REAL NUMBER — founder or route to tithe-finance: pick and verify the TAM framing you actually want to stand behind before this ships] is worth settling before submission. What I'd say with more confidence is our own internal plan: 1,500–3,000 paying subscribers and $8,000–$12,000 MRR by month 12, scaling toward $20,000+ MRR at 18–24 months, built on word-of-mouth and editorial distribution rather than paid acquisition, no discounting, ever, which is itself a small bet worth naming (the category's standard playbook is perpetual sales and win-back discounts; we're testing whether price integrity is retention, not against it).

**Which category best describes your company?**

[FOUNDER — fill if the live form asks this separately; likely something like Fintech / Consumer / Health & Wellness. Worth a quick gut check against whatever categorization gets you in front of the right partner group.]

**If you had any other ideas you considered applying with, please list them.**

[FOUNDER — fill, optional. Only fill this in if it's true and interesting; leave blank rather than manufacture a list.]

---

## 5. Equity and finances

*(Context, not a question: YC's standard deal is $500,000 for 7% on a post-money SAFE plus an uncapped MFN SAFE. Keep that in mind sizing the "planned equity breakdown" answer if the company isn't formed yet, or the actual breakdown if it is.)*

**Have you formed any legal entity yet?**

> Yes. Take Your Tithe LLC. [FOUNDER — fill: state of formation, and whether conversion to a Delaware C-corp, YC's standard structure, is already done, in progress, or still to be decided. This matters, don't leave it vague.]

**If you have formed a legal entity, please list all legal entities you have and where each was formed.**

[FOUNDER — fill.]

**Please describe the breakdown of the equity ownership among the founders, employees, and any other stockholders, in percentages. If there are multiple founders, give each founder's equity and title.**

[FOUNDER — fill. Explicitly flagged as founder-only per this task's instructions — I'm not touching cap table specifics.]

**Have you taken any investment yet?**

[FOUNDER — fill.]

**How much money do you spend per month?**

[REAL NUMBER — founder]

**How much money does your company have in the bank now?**

[REAL NUMBER — founder]

**How long is your runway?**

[REAL NUMBER — founder, derived from the two answers above.]

---

## 6. Closing

**Please tell us something surprising or amusing that one of you has discovered.**

[FOUNDER — fill. This is the one question YC explicitly wants to be fun and real, don't strategize it, just tell the true, small, odd thing.]

**What convinced you to apply to Y Combinator?**

> [Starting scaffold, personalize before sending:] Tithe is built on refusing most of what growth marketing rewards, no discounts, no streaks, no paid acquisition, no urgency mechanics, enforced as a standing rule, not a guideline. That works, but it's slow by design. The regulatory and rails problem we solved ourselves this month (see §3–4) is exactly the kind of problem a room full of people who've solved something adjacent before could have shortened by months, and the batch is as much a test of the plan as it is capital.
>
> [FOUNDER — fill in your own real reason if this scaffold doesn't match how you'd actually say it.]

**How did you hear about Y Combinator?**

[FOUNDER — fill.]

---

## Appendix — 60-second founder video, beat scaffold

Per the plan, this is a beat sheet, not a script to read off a teleprompter. YC explicitly prefers raw over polished. Say each beat in your own words, in one continuous take if you can, cut only if you have to.

**Beat 1 — Who I am**
[FOUNDER — fill entirely. Name, and only the context that's actually load-bearing for why you're the person building this. Don't perform a resume.]

**Beat 2 — What Tithe does, in one sentence**
> "Tithe is an iOS app where breaking your own focus session costs you something real, money moves toward your own savings, to a charity, or your apps stay locked until you've earned them back by moving your body."
Say it in your own cadence; the sentence above is a starting point, not a line to memorize.

**Beat 3 — The insight**
- We built this to run on Dwolla, a licensed ACH processor.
- Dwolla came back with enterprise pricing we couldn't justify pre-launch, [REAL NUMBER — founder, if you want to say the figure on camera: roughly $5,000 a month minimum, plus a reserve and $100k/month in processing history for three months just to qualify].
- We didn't go shop for a cheaper processor. We asked whether Tithe needed to touch the money at all.
- It didn't. Now the member moves their own money between their own accounts, and Tithe just verifies it happened, over a read-only bank connection, after the fact.
- Say what that deleted: money transmission, KYC and SSN collection, processor minimums, reserve requirements.
- Say why it's a better product, not just a cheaper one: the member has to actually get up and do it, at the moment of temptation, instead of a silent debit happening to them.

**Beat 4 — Where we are**
- TestFlight build live, purchase flow verified on hardware.
- 511 iOS tests passing, 48 backend tests passing.
- App Review submission August 1. Public launch August 10.
- [REAL NUMBER — founder: say a real number here if you have one you're proud of, testers, sessions run, whatever's true. Skip it entirely rather than round up.]

**Beat 5 — Why me**
[FOUNDER — fill entirely. This is the one beat that has to be personal, not strategic. The real reason, not the polished reason.]

---

## Before you submit

- [ ] Confirm the question wording against the live form at `apply.ycombinator.com` (see confidence note in §0).
- [ ] Fill every `[FOUNDER — fill]` and `[REAL NUMBER — founder]` bracket, do not leave any in the submitted copy.
- [ ] Decide the demo-access path (§1) and start the TestFlight beta review this morning if you want that option live in time.
- [ ] Route the entity/equity answers (§5) and the TAM framing note (§4) past whoever handles Tithe's finance side before they go in writing to YC.
- [ ] Record the video (Appendix) after your D2 voice pass, per the plan; unlisted YouTube, not private.
- [ ] Submit with real margin before July 27, 8:00 PM PT, treat July 26 as your actual deadline.

Sources: [YC Apply page](https://www.ycombinator.com/apply), [Zyner — YC application deadline dates](https://zyner.io/blog/yc-application-deadline), [Flowjam — How to Get Into Y Combinator in 2026](https://www.flowjam.com/blog/yc-application-tips-2025), [Leland — YC Application Guide](https://www.joinleland.com/library/a/yc-application), [Shizune — 32 Successful YC Application Examples](https://shizune.co/yc-application-examples), [Dataintelo — Screen Time Management Software Market](https://dataintelo.com/report/screen-time-management-software-market).
