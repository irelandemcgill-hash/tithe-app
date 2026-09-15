# Tier 2 — Adjacent apps people love
## Headspace · Calm · Duolingo · Oura · Whoop

**Researched:** 15 September 2026. Web sources only; no local repo material was read.
**Purpose:** input to the values-quiz / daily-habits / "on their word" feature under review.
**Client constraint held in mind throughout:** brand law bans streaks, badges, celebration,
nagging, exclamation points.

### How to read the labels

Every claim below carries one of:

- **[V]** — **verified**: the claim is stated in the cited source, and the source is the
  primary party (the company's own blog, help centre, or an academic paper) or a named
  publication. The citation is the evidence.
- **[S]** — **secondary**: stated in a named third-party teardown, review or trade press.
  Believable but not from the company. A number here has not been traced to a filing.
- **[I]** — **inferred**: my reading across sources. Not stated anywhere as such.

**A sourcing warning that matters for this client.** The single most-repeated number in the
growth-blog literature — "Duolingo's retention went from 12% to 55% because of streaks" —
is **[S] and probably laundered**. It appears verbatim in StriveCloud, Orizon, Propel and a
dozen SEO blogs with no primary citation. The traceable original is Jorge Mazal's account of
Duolingo's DAU growth (Lenny's Newsletter, 2022), which attributes 4.5x DAU growth over four
years to a *portfolio* of work — growth model, notifications, streak, leaderboards, widget —
not to streaks alone. **Do not carry 12%→55% into any Tithe document as a streak fact.**
Duolingo's *own* published streak numbers are much more modest and are listed in §2; use those.

---

## 1. Onboarding questionnaires

### 1.1 Duolingo — the most documented, and the most instrumented

**[S]** Screen-by-screen copy, from a May 2026 teardown (updated July 2026), Gummble:

| Screen | Question (verbatim) | Options (verbatim) |
|---|---|---|
| 2 | "Why are you learning [language]?" | Travel · Career · Brain training · Family · School · Just for fun |
| 3 | "How much will you study per day?" | 5 min (Casual) → 20 min (Insane); **10 min (Regular) pre-selected** |
| 4 | "How did you hear about Duolingo?" | App Store, friend, social media, ad |
| 5 | "What's your level?" | New to [language] · some words · basic conversations · intermediate |

**[S]** Length: ~12 screens; **first lesson at screen 10–11**; account creation deferred to
screen 13, *after* the lesson and after a 1-day streak is awarded. (Gummble, 2026-05-23.)
A separate teardown puts the full modern flow at 38 screens (Tasu.ai, 2026) — **[S]**, and the
two disagree; treat "10–40" as the honest range and the *ordering* as the durable finding.

**[S]** UserGuiding (2024-02-28) describes the mobile signup as a 7-step process whose purpose
is to "allocate where the new learner should be in terms of language proficiency while also
segmenting the users."

**The load-bearing design decisions here, not the copy:**

1. **[V]** Value before account. The lesson happens before the email address. Gummble claims
   30–50% better first-session completion for post-value signup — **[S]**, uncited, treat as
   directional only.
2. **[I]** The daily-goal tier **names are the judgement**, not the minutes. "Casual /
   Regular / Serious / Intense (or Insane)" converts a scheduling answer into a self-image
   answer, and pre-selects the middle. This is the mechanic most directly transferable to a
   values quiz — and the one most at odds with a no-judgement brand law.
3. **[V]** Answers visibly change what you get: the level question routes you into a
   placement test or a first unit; the daily-goal answer sets the XP target shown on the home
   screen from day one.

### 1.2 Headspace

**[S]** Three questions, per the Tear Them Down teardown (2022-09-30) and corroborating
secondary sources:

1. "What's your experience with meditation?" — **None · A little · A lot** (sets the
   suggested daily minutes)
2. "What brings you to Headspace?" — **Sleeping better · Being less stressed · Finding calm ·
   Being more focussed · Managing anxiety · Just checking it out**
3. "When do you want to meditate?" — anchors the habit to an existing routine

**[S]** Time to value: roughly **"9–10 taps on the screen"** to the first session (Tear Them
Down, 2022-09-30). The same teardown criticises the flow's *length* rather than its content.

**[V]** Option 6 — "Just checking it out" — is the most quotable line in the whole corpus for
this client. It is an escape hatch inside a commitment question. It costs nothing and it
removes the feeling of being interrogated.

**[I]** Question 3 is the one that does real work. Asking *when* converts a preference into a
scheduled act; the other two only segment content.

### 1.3 Calm

**[S]** One documented question: **"What brings you to Calm?"**, with the app promising to
"personalize recommendations based on your goals" (User Journeys, 2025-01-04). Option set is
not reliably documented; a 2024 secondary source lists reasons including *reduce stress,
develop gratitude, increase happiness, better sleep, build self-esteem*. **[S], low confidence
on exact wording.**

**[S]** The teardown's main finding is a **negative**: Calm asks for notification permission
and tracking permission and pitches premium **before** the member has perceived any value —
described as "premature notification requests" and "permission overload" (User Journeys,
2025-01-04). Recommended reading as an anti-pattern.

**[V]** First content string on entry: **"take a deep breath."** (same source). The app
delivers an act, not a screen, as its first move.

### 1.4 Oura

**[S]** Onboarding asks which areas the member wants to focus on — documented examples
"being more present" and "improving athletic performance" — plus questions on sleep quality
and factors affecting sleep (Everyday Industries, 2024-03-07; Tom's Guide, 2026). Tom's Guide
frames it as **four prompts, all skippable** — "answer as honestly as possible, but skip any
that feel uncomfortable." **[S]**

**[V]** Time to value is *deliberately deferred*: Oura states it needs about **two weeks** to
establish a baseline before recommendations are accurate; Resilience appears only after that
window. The app says so up front.

**[S]** The most important review finding for this client, and it is a warning: the Everyday
Industries reviewer chose a focus area and then reported, after a month, that "the focus area
still needs to be clarified as to how my biometrics connect to my chosen focus area" — i.e.
**the quiz answer never visibly returned.** A month in, no "aha" moment. This is exactly the
failure mode a values quiz risks: the member answers sincerely, and the answer disappears.

### 1.5 Whoop

**[S]** Question: **"How can WHOOP best guide you?"** — options include **"Focus on
Wellness"** alongside training/fitness categories. Profile questions then use preset goal
options including **"Improve sleep," "Build muscle," "Increase lifespan"** (Everyday
Industries, 2023-01-04).

**[V]** Time to value is gated and *stated*: Strain Coach unlocked after a **4-day**
calibration; Sleep Coach on **day 7**. The member is told the wait is calibration, not delay.

**[V]** 2026 update: Weekly Plan sets personalised sleep/strain/strength-time goals "using
your physiology," and a Strength Activity Time goal joined Strain and Sleep (Whoop, *2026
What's New*).

### 1.6 What reviews say about personal vs perfunctory

- **[S]** Meditation-app comparison writing in 2026 finds Calm and Headspace's questionnaires
  **thin**: "a weak onboarding questionnaire leads to generic recommendations," with Balance
  and Insight Timer named as asking more and delivering better-matched content
  (Routinebase/Pranadan comparisons, 2026).
- **[V]** Academic backing for the mechanism: actual personalization and **perceived**
  personalization are *distinct constructs* — a personalized message can read as
  non-personalized and vice versa; the effect requires the member to *perceive* it (Li,
  *Computers in Human Behavior*, 2016). And "Personalization Myopia" describes services that
  make users *feel* attended to without personalizing anything (Frontiers in AI, 2022).
- **[I]** Synthesis: the quiz's felt sincerity is decided **after** the quiz, by whether the
  member's own words come back to them in the product. Oura's reviewer answered honestly and
  never saw the answer again — that is the review that turns "personal" into "perfunctory."
  **A values quiz that proposes habits has a structural advantage here: the answer returns the
  next morning as the habit itself.** That is the thing to protect.

---

## 2. Mechanisms of attachment, and what they cost

### 2.1 Streaks (Duolingo) — the best evidence, both directions

**Duolingo's own published numbers** (blog.duolingo.com, *How Duolingo's streak builds a
habit*, **2022-01-31**) — **[V]**, and note how small they are:

| Claim | Number |
|---|---|
| Streak-extension **animations** added | **+1.7%** likelihood a brand-new learner is still there on day 7 |
| Allowing **two** streak freezes equipped at once | **+0.38%** daily active learners |
| Learners reaching a **7-day** streak | **3.6×** more likely to complete their course |
| Motivational asymmetry Duolingo names itself | day 2→3 is a 50% gain; day 200→201 is 0.5% |

**[V]** Duolingo also states the habit rationale plainly: "if you repeat an action often
enough in the same context, the act of doing it will start to feel automatic."

**[V]** On freezes, Duolingo cites the research directly: offering people "a little 'slack' as
they pursue their goals can actually be more motivating than having a rigid set of rules."

**[S]** Jorge Mazal (former CPO), Lenny's Newsletter (2022): reaching a **10-day** streak
substantially reduced drop-off odds; the share of DAU with a 7+ day streak roughly **tripled
to more than half of DAU**; DAU grew **4.5×** over four years across the whole programme.

**[S]** Scale in 2026: >10 million users hold 365+ day streaks, ~20% of daily logins; >5m hold
year-plus streaks (SQ Magazine / Axis Intelligence compilations, 2026). Aggregator-sourced.

**[S]** Duolingo Q1 2026 shareholder letter: DAU grew **49% YoY** in Q1 2025, a quarter the
company says benefited from the Dead Duo campaign; Q1 2026 DAU **56.5m, +21% YoY**.

**The cost — best evidence:**

- **[V] The strongest single citation against streaks.** Silverman & Barasch, *"On or Off
  Track: How (Broken) Streaks Affect Consumer Decisions,"* **Journal of Consumer Research
  49(6), April 2023**, seven studies. Findings that matter here: (a) an **intact** streak
  shown in a log raises subsequent engagement versus a **broken** one shown in the same log —
  *independent of actual past behaviour*, purely a function of how the log represents it;
  (b) users who break streaks show **reduced** engagement afterwards; (c) **knowing the streak
  can be repaired diminishes the motivation to maintain it.** Point (c) is the trap: the
  forgiveness mechanic that makes a streak humane is the same mechanic that drains its power.
  There is no version of a streak that is both kind and potent.
- **[V]** Etkin (Duke, *Journal of Consumer Research*): quantification can "drain the enjoyment
  out of activities we're already motivated to do," converting intrinsic to extrinsic
  motivation. Directly relevant to counting habits.
- **[V]** The Decision Lab, *"Streak Creep"* (**2026-03-02**): streaks produce "hollow
  engagement" — continued use from obligation; users come to value extending the streak "as
  more important than engaging in the underlying activity."
- **[S]** HEAD Foundation digest (**2025-09-21**) and UX literature: hearts/lives, streaks,
  leagues and notifications identified as sources of "anxiety, pressure, and frustration," and
  of "performative learning" where the number matters more than the language.

**[I]** Verdict for this client: **the ban on streaks is defensible on the published evidence,
not merely on taste.** Duolingo's own lifts from streak *ornamentation* are +1.7% and +0.38%.
The 3.6× course-completion figure is almost certainly selection (people who were going to
persist form streaks), and Duolingo does not claim causality for it. The countervailing cost
is a peer-reviewed, seven-study finding that a broken streak actively suppresses subsequent
behaviour. That trade is bad for a product whose members will miss days.

### 2.2 Daily scores (Oura readiness, Whoop recovery/strain)

**[V]** Oura readiness bands, verbatim (Oura Member Care, last updated **2026-07-14**):
**85–100 Optimal · 70–84 Good · 60–69 Fair · 0–59 Pay Attention.** Below 70, the guidance is
that you "may benefit from prioritizing rest and recovery in the indicated areas."

**[V]** Whoop recovery bands (Whoop, *How Does WHOOP Recovery Work*): **Green 67–100%** —
well recovered, "primed to perform," body "signaling that it can handle a strenuous day";
**Yellow 34–66%** — "maintaining and ready to take on moderate amounts of strain"; **Red** —
"rest is likely what your body needs."

**Attachment value: [I]** A score is a reason to open the app before you have a reason to use
it. It is the only mechanic in this set that creates a daily open **without** a demand on the
member — which is why it is the natural streak-substitute for a calm product.

**The cost — strong and current:**

- **[V]** **Orthosomnia** is now a named clinical concern: obsessive pursuit of optimal sleep
  driven by tracker data, recognised by the AASM as paradoxical. (Wikipedia entry; Sleep
  Foundation definition; AASM.)
- **[V]** 2026 US national survey (*SLEEP* 49, Suppl. 1, abstract 0553): **32.4%** of
  respondents used digital sleep tracking, and **30.9% of those screened positive for
  orthosomnia risk.** Roughly one in three trackers.
- **[V]** Cross-sectional prevalence study (PMC11592250): algorithm-identified orthosomnia at
  **3.0% / 8.6% / 14.0%** of the sample under conservative / moderate / lenient definitions.
- **[S]** 81% of Americans report sleep loss driven by sleep-quality anxiety (trade press,
  2026; single-source, treat as soft).
- **[S]** A reviewer's line that is the whole lesson in one sentence: "the sleep score becomes
  meaningful when you stop treating it like a judgment and start treating it like feedback."

**[I]** So a daily score is **not** automatically safe just because it is phrased kindly. One
in three trackers screens positive for score fixation *despite* Oura and Whoop writing
carefully. A number a member can score badly on will be scored on. A **habits count** is a
number of exactly this kind.

### 2.3 Guided programmes (Headspace, Calm)

**[I]** Programmes attach by **sequence, not by loss**: there is a next session, and it is
already chosen. Retention comes from removing the daily decision rather than from penalising
its absence. No published retention number located for programmes specifically — **not
verified either way.**

**[S]** But both apps run streaks anyway (Headspace "run streak", Calm streaks + "mindful
minutes" + 30-day and year-long challenges), and both take criticism for it: Headspace resets
to zero on a break; Calm community members report the streak "stresses them out" and turning
it off (MindTime comparison, 2026; Souluma, 2026).

### 2.4 Mascot (Duo)

**[S]** Dead Duo campaign, 11 Feb 2025: **1.7 billion impressions in two weeks**, ~160,000
pieces of UGC, ~25,560% mention spike, 45,000+ uses of #ripduo, 52% Instagram engagement rate
on the announcement post, 100,000+ new IG followers in a day, 144m views on the first X post.
(Meltwater, Fast Company, PR Daily — all 2025.)

**[V]** Duolingo's shareholder letter ties the quarter to it: 49% DAU growth YoY in Q1 2025,
a quarter the company says benefited from the campaign.

**[I]** Two readings, and the second is the one for this client: the mascot is Duolingo's
**guilt delivery vehicle**. "You made Duo sad" only works because there is a character to
disappoint. A product with no character cannot nag in the second person, which is a
constraint worth keeping on purpose, not a gap to fill.

---

## 3. Handling the missed day

| App | What actually happens | Copy / mechanism |
|---|---|---|
| **Duolingo** | Streak resets to zero unless a freeze is equipped. Freeze **applies silently** — no popup, no confirmation; the member learns retroactively from a snowflake on the calendar. **[S]** Repair costs ~200 gems; Super subscribers get Auto Streak Repair. **[S]** | Push: **"You made Duo sad"**, **"You've let Duo down"**, **"Don't lose your streak!"** and the notorious opt-out **"These reminders don't seem to be working. We'll stop sending them"** **[S]** |
| **Headspace** | Run streak resets to zero **[S]** — but the editorial voice openly disowns the number | **"We all miss days, and that's okay."** · the number has no "capacity to judge us in any way" · **"As long as we are doing our best, that's all we need to know."** · **"If you find the run streak helpful and motivating, embrace it. If you find it off-putting and scary, don't pay it any attention."** **[V]**, Headspace, *Building a meditation practice* |
| **Calm** | Streak resets; streak display can be **turned off** in settings **[S]** | No forgiveness copy located. Members report disabling the feature as the remedy **[S]** |
| **Oura** | **Rest Mode.** Activity Progress Goal, Activity Score and all activity contributors are **disabled** for as long as it is on; "Your Readiness and Sleep insights will also be adjusted to help you prioritize rest and recovery." Oura can **suggest** Rest Mode itself via a notification card when temperature spikes. **[V]**, Oura Member Care, updated **2026-07-06** | On a bad night, Oura does not hide it — but pairs it with: **"It's better to take small steps towards a more consistent routine. Give yourself time, and don't try to fix everything at once."** **[S]**, Everyday Industries 2024. For a missing night, Oura shows an insight on the Readiness card explaining *why* data is missing rather than showing a gap **[S]** |
| **Whoop** | No streak to lose. A bad night becomes **sleep debt** — "the amount of extra sleep you need tonight because of insufficient sleep on previous nights" **[V]** — i.e. a forward-looking quantity, not a backward-looking mark. Red recovery reads as a recommendation: "rest is likely what your body needs" **[V]** | Strain guidance is stated as physiology, not verdict: multiple days below optimal strain targets "will promote recovery" **[S]**, Everyday Industries 2023 |

### The four distinct strategies, named

**[I]** These are genuinely different designs, not variations:

1. **Duolingo — penalise, then sell the pardon.** The lapse is the product surface; repair is
   monetised. Note the honest part: the freeze applies *silently*, so the member is spared the
   moment of being forgiven. That detail is good design inside a bad frame.
2. **Headspace — keep the counter, disown it in the voice.** Cheap, and it half-works: the
   reassurance lives in an article, not on the screen where the zero appears. **[I]** A member
   who breaks a streak sees the zero, not the essay.
3. **Oura — suspend the measure, not the member.** Rest Mode turns the score *off*. Nothing
   is scored, so nothing is failed. This is the single most transferable mechanic in the
   report for a product that bans streaks.
4. **Whoop — convert the lapse into tomorrow's input.** A deficit is a number you *carry*, not
   a number you *lost*. Note the vocabulary overlap with the client's own lexicon (Carried,
   Settled) — Whoop's sleep-debt framing is the nearest existing analogue in a shipping app.

---

## 4. Cadence and ritual

| App | Morning | Evening | Weekly / monthly | The <60-second daily act |
|---|---|---|---|---|
| **Whoop** | **Daily Outlook** — personalised recommendation each morning: "when to push, when to rest" **[V]**. Journal prompt fires automatically once sleep is processed **[V]** | **Day in Review** — end-of-day recap of key metrics and behaviours "to guide your evening routine" **[V]** | **Weekly Performance Assessment**, every Monday, requires ≥5 logged days; covers strain balance against Training Zones (**Restoring · Optimal · Overreaching**) and sleep vs 3-week average **[S]** | Tap the Journal's habit toggles; from 2026, speak or type them to Whoop AI, which logs them for you **[V]** |
| **Oura** | Readiness score + one **daily insight message** on the card | Bedtime guidance / optimal bedtime window | Weekly and monthly trend reports; Resilience after ~2 weeks | Read one sentence. **Nothing is required of the member at all** **[I]** |
| **Duolingo** | Reminder at the member's chosen time | Escalating streak-risk pushes late in the day **[S]** | Weekly league resets, weekly XP recap **[S]** | One lesson, 5–20 min (Casual→Insane) — the *only* one of the five whose daily act does not fit in a minute **[I]** |
| **Headspace** | Session anchored to the time chosen in onboarding | Sleepcasts / wind-downs | Monthly practice stats **[S]** | A one-to-three-minute breathing exercise |
| **Calm** | **Daily Calm** (10 min), **Daily Move**, **Daily Jay**, **Daily Trip** — a named session that refreshes each day **[V]**, Calm Help Center | Sleep Stories; a standalone Calm Sleep iOS app shipped **2025-09-16** (TechCrunch) | Mindful minutes totals; 30-day and year-long challenges **[S]** | Open, tap the Daily, or use the breathe bar |

### Notification tone — the sharpest contrast in the corpus

**[S]** Headspace notifications carry no ask at all. They are the content:
- "Don't go chasing busy traffic in the mind. Simply watch the thoughts, and let them pass."
- "The way we love, support, and reassure a friend in need is the way we need to speak to ourselves."
- "How you're breathing is often how you are feeling."
(ngrow.ai collection of Headspace pushes.) **[I]** Each of these *delivers* the benefit in the
notification. The member gets a thing of value whether or not they tap. That is the only
notification model compatible with a no-nagging law.

**[S]** Duolingo's are the inverse — the notification is a debt collection: "Don't lose your
streak!", "Keep Duo Happy!", and the passive-aggressive sign-off.

**[I]** The structural rule: **Headspace's push is a gift; Duolingo's push is an invoice.**
A push that says "you have 3 habits left today" is an invoice regardless of its punctuation.

---

## 5. Language — five verbatim strings each

Short functional UI/editorial strings, quoted for analysis, each attributed.

### Headspace **[V]** unless noted
1. "We all miss days, and that's okay."
2. "As long as we are doing our best, that's all we need to know."
3. "If you find the run streak helpful and motivating, embrace it."
4. "How you're breathing is often how you are feeling." **[S]**
5. "Just checking it out" — onboarding option **[S]**

**Address:** "you" *and* "we" — the "we" is doing heavy lifting; it puts the writer inside the
difficulty rather than above it. **Cheers?** No. It reassures. **Effort:** "doing our best" —
effort is assumed, never graded. **Result:** explicitly denied authority to judge.
**Names the member:** no noun at all. Never "user". Headspace's brand voice is documented as
"calm, clear, measured, authentic, and slightly quirky" — and it has been publicly criticised
(The Way With Words, 2020/2023) for breaking it in marketing with "Hey Buddy" and forced
wordplay. **[V]** Instructive: the voice failures happen in *marketing*, not in product.

### Calm **[S]** (weaker sourcing; strings from the User Journeys teardown, 2025-01-04)
1. "take a deep breath" — first thing shown
2. "What brings you to Calm?"
3. "personalize recommendations based on your goals"
4. "sleep more and stress less live better" — store tagline
5. "Daily Calm" / "Daily Move" / "Daily Jay" — the named dailies **[V]**

**Address:** imperative, softened ("take a deep breath"). **Cheers?** No — but the copy is
marketing-forward, and the teardown's complaint is that the *sell* arrives before the calm.
**[I]** Calm's voice is thinner than Headspace's; its identity is carried by imagery and by
Sleep Stories narrators, not by strings.

### Duolingo **[S]**
1. "Why are you learning [language]?"
2. "How much will you study per day?" — Casual / Regular / Serious / Intense
3. "Don't lose your streak!"
4. "You made Duo sad" / "You've let Duo down"
5. "These reminders don't seem to be working. We'll stop sending them"

**Address:** second person, imperative, frequently negative. **Cheers?** Constantly — and
guilts with equal energy. **Effort:** graded, and the grade is a label about *you*
("Casual"). **Rest:** does not exist as a concept; a rest day is a freeze you buy.
**[I]** Every one of these five strings would be a brand-law violation for the client. Useful
as a complete inverted specification.

### Oura **[V]** unless noted
1. "Pay Attention" — the 0–59 readiness band label (**not** "Poor", **not** "Bad")
2. "you may benefit from prioritizing rest and recovery in the indicated areas"
3. "Rest Mode is a unique mode in the Oura App, designed for days when your body and mind need time to rest."
4. "Your Readiness and Sleep insights will also be adjusted to help you prioritize rest and recovery."
5. "It's better to take small steps towards a more consistent routine. Give yourself time, and don't try to fix everything at once." **[S]**

**Address:** "you" and "your", always about the body — "your body", "your readiness", never
"you failed". **Cheers?** No. Oura's stated rule (see §7) is honesty plus empathy, explicitly
*not* sugarcoating. **Effort:** barely mentioned; the subject is the body's state, not the
member's diligence. **Rest:** the highest-status outcome in the vocabulary. **Names the
member:** **"member"** — Oura's own help centre is "Oura **Member** Care", and Rest Mode
suggestions go to "members". **[V]** The client's own choice of "Member" has a direct
precedent in the most premium product in this set.

### Whoop **[V]** unless noted
1. "primed to perform" — green recovery
2. "your body is signaling that it can handle a strenuous day"
3. "maintaining and ready to take on moderate amounts of strain" — yellow
4. "rest is likely what your body needs" — red
5. "Multiple days below optimal strain targets will promote recovery." **[S]**

**Address:** the grammatical subject is repeatedly **"your body"**, not "you". This is the
single most reusable device in the report: it moves agency to physiology and makes a bad
number an observation rather than an accusation. **Cheers?** Never. **Effort:** "strain" — a
neutral physical quantity, not virtue. **Rest:** prescribed, in the same register as training.
**Names the member:** "member".

---

## 6. Premium feel and identity

| | Pricing (2026) | Framing | Pride signal |
|---|---|---|---|
| **Whoop** | $30/mo · $239/yr (Peak) · ~$399/24mo; tiers $199–$359/yr **[S]**, trade compilations | **"Whoop doesn't sell you a device — they sell you a membership."** Hardware is bundled; the strap is inert without the membership **[S]** | Visible band; screenless by design — **[I]** no notifications, no clock, nothing to show but the fact that you wear it. The absence of a screen *is* the signal |
| **Oura** | Ring purchase + monthly membership; ~$493–$553 total over 24 months **[S]** | Hardware once, membership ongoing — lower monthly than Whoop **[S]** | **[S]** "For many, the Oura ring is not just a wellness gadget — it is a statement." Deliberately positioned as jewelry, not a smartwatch; Prince Harry (2018), Aniston, Paltrow, Kardashian. Ring 5 (June 2026) is 40% smaller, 6.09mm, "looks less like a tracker and more like a wedding band". Oura leads the smart-ring market with projected 2026 sales of **$1.5–2bn** |
| **Headspace** | $12.99/mo · **$69.99/yr** **[S]** | Craft and lineage: founded 2010 by a former Buddhist monk, Andy Puddicombe, who narrates **[V]** | The illustration language — a proprietary, non-photographic, warm visual world **[I]**; and the founder's voice as an authenticity guarantee |
| **Calm** | **$69.99/yr** **[S]** | Breadth: "50,000 minutes of audio" **[S]** | Nature imagery + celebrity Sleep Story narrators **[I]** |
| **Duolingo** | Super / Max subscriptions | Gamified free tier; subscription removes friction | **The streak number itself** — **[I]** and this is the point: Duolingo's pride signal *is* the mechanic the client has banned. A 1,000-day streak is a screenshot people post |

### What actually produces pride — **[I]**, synthesised

Three distinct sources across these five, and only the third is available to a software-only,
streak-free product:

1. **An object worn on the body** (Oura, Whoop). Not replicable in software.
2. **A number that can be shown to others** (Duolingo). Banned by brand law, and §2 gives the
   evidence that the ban is right.
3. **A visual and verbal world that is unmistakably one product's** (Headspace). Headspace's
   illustration language is proprietary and instantly recognisable; its editorial voice is
   documented and defended. **This is the only pride mechanism of the three that a calm,
   restrained attention app can own** — and note that the client's design law (Neue Haas
   Grotesk Display, no shadows, no celebration, hero figures at 60–76pt, layout instead of
   punctuation) is already a bid for exactly it.

**[I]** Corollary worth stating plainly: **restraint is the pride signal.** Oura's smaller
ring, Whoop's missing screen, Headspace's refusal to cheer — in all three cases members are
proud of what the product *declines* to do. A product whose brand law is a list of refusals
is not handicapped in this market; it is positioned in it.

---

## 7. Data as a mirror — the insight-sentence patterns

### Oura's stated writing rules — **[V]**, *Inside the Ring: The Story Behind Oura's Daily Insight Messages*, **2024-07-25**

This is the most directly useful source in the report for the client's weekly insight line.

- Voice: "warmth, empathy, and encouragement", while staying **"brief and direct"**.
- Bias: messages **prioritise rest over overexertion**, often reminding members to slow down.
- **The honesty rule, and it is explicit:** Oura will not "hide a bad night's sleep or poor
  recovery" — but will "encourage you to be kind to yourself along the process of improvement."
- Purpose: translate algorithms "into simple, actionable guidance"; surface "an important,
  interesting, or insightful trend"; promote "a strategy", **not medical advice**.
- Scale: thousands of distinct messages, selected by which data point the algorithm
  prioritises (e.g. elevated body temperature, resting heart rate).

### The sentence patterns, reverse-engineered — **[I]** from the examples below

Observed examples (**[S]**, Oura Advisor coverage 2025–2026): "You're well-recovered. Today's
a good day for a strength workout." · "Great recovery overnight! Your readiness is 88 — a
high-intensity session is ideal."

Across Oura and Whoop the non-judgmental insight sentence has a consistent three-part shape:

> **[observation about the body] + [what that state affords] + [no instruction to the person]**

- Oura: *"You're well-recovered."* (state) → *"Today's a good day for a strength workout."*
  (affordance). No verdict on yesterday.
- Whoop: *"your body is signaling that it can handle a strenuous day"* — the **body** is the
  subject and the verb is *signaling*, so the sentence reports rather than instructs.
- Whoop red: *"rest is likely what your body needs"* — note **"likely"**. The hedge is the
  politeness; it leaves the member the final authority.

**The four devices that do the non-judgement work — [I], extracted:**

1. **Make the body, not the person, the grammatical subject.** "Your body is maintaining",
   not "you didn't do enough".
2. **Hedge the recommendation.** "likely", "may benefit from", "is ideal" — never "you must".
3. **Name the state, not the shortfall.** "Pay Attention" for 0–59, not "Poor". A band label
   is a category, and a category cannot be failed.
4. **Point forward, never back.** Sleep *debt* is what tonight needs, not what last night lost.

### Direct application to the client's two surfaces — **[I]**

**The weekly insight line.** Oura's rule set transfers almost unchanged: brief and direct;
name the trend; don't sugarcoat; don't instruct. The shape to write to is *observation +
affordance*, with the member's own quiz-stated value supplying the affordance clause — which
is precisely how the quiz answer "returns" and avoids the Oura reviewer's complaint in §1.4.
**One sentence. Hedged verb. No count in it.**

**The habits count.** This is the risky surface, and §2.2 is the evidence: one in three
trackers screens positive for score fixation *despite* careful writing. A count is a score.
Two mitigations with precedent in shipping products:

- **Oura's Rest Mode precedent** — a member-invoked state in which the count is *not computed
  and not shown*, rather than shown as zero. Suspending the measure is the only forgiveness
  mechanic in this set that the Silverman finding does not undermine, because there is no
  broken chain in the log to represent. (Silverman's effect is driven by **how the log
  represents** behaviour — so a log with nothing to represent has no effect to suppress.)
- **Whoop's carry-forward precedent** — express a shortfall as something tonight/tomorrow
  needs, never as something yesterday lost. This aligns with the client's existing "Carried"
  vocabulary.

And one thing to avoid on the evidence: **do not build a repair/forgiveness mechanic that the
member must invoke after a miss.** Silverman et al. (2023) found that the *availability* of
repair reduces the motivation to maintain the behaviour in the first place. Suspension chosen
in advance (Rest Mode) and carry-forward (sleep debt) do not have this property; repair does.

---

## 8. Summary table

| | Quiz questions | Attachment mechanic | Lapse treatment | Cadence | Tone in three words | Pride signal | Best-evidenced retention claim |
|---|---|---|---|---|---|---|---|
| **Headspace** | **3** **[S]** (experience · what brings you · when) | Guided programme sequence + run streak | Streak resets to zero **[S]**; voice disowns the number: "We all miss days, and that's okay." **[V]** | Anchored daily session; monthly stats | Calm, measured, permissive **[V]** brand voice documented as "calm, clear, measured, authentic, slightly quirky" | Proprietary illustration world + founder's narrating voice **[I]** | **None located.** No published retention number for programmes or the run streak — **not verified** |
| **Calm** | **1 documented** **[S]** ("What brings you to Calm?") | Named daily sessions (Daily Calm/Move/Jay/Trip) + streak + mindful minutes | Streak resets; remedy is **turning the streak off** in settings **[S]** | Daily named session; Sleep Stories at night; 30-day and year challenges | Soothing, broad, sales-forward **[I]** | Nature imagery + celebrity Sleep Story narrators **[I]** | **None located.** Teardown finding is a negative: permission and paywall precede value **[S]** |
| **Duolingo** | **4** **[S]** (why · daily goal · how heard · level), inside ~10–40 screens | **Streak**, XP, leagues, hearts, mascot | Reset to zero; **silent** freeze; paid repair (~200 gems); guilt push **[S]** | One lesson 5–20 min daily; weekly league reset | Playful, competitive, guilt-tripping **[S]** | The streak number, screenshot-able **[I]** | **[V] Duolingo's own:** streak animations **+1.7%** D7 retention for new learners; 2 equipped freezes **+0.38%** DAU; 7-day streak → **3.6×** more likely to complete course (correlational). **[S]** Mazal: 10-day streak substantially cuts drop-off; 7+ day streak share tripled to >half of DAU. **[S] Reject 12%→55%** — uncited |
| **Oura** | **~4, all skippable** **[S]** (focus areas, sleep quality, sleep factors) | **Daily readiness score** + one insight sentence | **Rest Mode**: Activity Score and contributors **disabled**; Readiness/Sleep insights adjusted **[V]**. App may suggest it unprompted **[V]** | Morning score + one sentence; bedtime window; weekly/monthly trends; Resilience after ~2 weeks | Honest, empathetic, brief **[V]** — stated rules, 2024-07-25 | The ring as jewelry: "not just a wellness gadget — it is a statement" **[S]**; market leader, $1.5–2bn projected 2026 sales **[S]** | **No retention figure published.** Strongest verified engagement claim is structural: **~2-week baseline before recommendations are accurate**, stated up front **[V]** |
| **Whoop** | **~3–5** **[S]** ("How can WHOOP best guide you?" + preset goals) | **Recovery / strain / sleep scores** + Journal behaviours + Weekly Plan | **No streak exists.** Shortfall becomes **sleep debt** = extra sleep tonight **[V]**; red recovery = "rest is likely what your body needs" **[V]** | Daily Outlook (morning) → Journal → Day in Review (evening); **Weekly Performance Assessment** every Monday, needs ≥5 logged days **[S]** | Clinical, physiological, non-judgmental **[I]** | Membership-not-device; screenless band **[S]/[I]** | **No retention figure published.** Verified structure: 4-day calibration to Strain Coach, day-7 Sleep Coach — **value gated and disclosed** **[V]** |

### Three findings a reader should leave with — **[I]**

1. **The retention evidence for streaks is weaker than the folklore, and the harm evidence is
   peer-reviewed.** Duolingo's own numbers for streak ornamentation are +1.7% and +0.38%;
   against that stands a seven-study JCR paper showing broken streaks *suppress* subsequent
   behaviour and that repair mechanics erode the motivation they are meant to protect. The
   client's ban is evidence-backed, and the report above gives the citations to say so.
2. **Oura and Whoop have already solved "a daily number without a verdict"** — with four
   transferable devices (body as subject, hedged verb, band label not shortfall, forward not
   backward) and one transferable mechanic (**suspend the measure, don't zero it**). This is
   the closest existing model for a habits count under a no-celebration, no-failure law.
3. **The quiz's sincerity is settled after the quiz, not during it.** Oura's reviewer answered
   honestly and never saw the answer again — a month in, no "aha". A values quiz that returns
   the member's own stated value as tomorrow's proposed habit is structurally better placed
   than any of these five to feel personal rather than perfunctory. That return trip is the
   feature; the questions are just the intake.

---

## Sources

Dated as published or last-updated where the page states it.

**Company-primary (strongest)**
- Duolingo blog, *How Duolingo's streak builds a habit* — **2022-01-31** — https://blog.duolingo.com/how-duolingo-streak-builds-habit/
- Oura blog, *Inside the Ring: The Story Behind Oura's Daily Insight Messages* — **2024-07-25** — https://ouraring.com/blog/inside-the-ring-the-story-behind-ouras-daily-insight-messages/
- Oura Member Care, *Readiness Score* — updated **2026-07-14** — https://support.ouraring.com/hc/en-us/articles/360025589793-Readiness-Score
- Oura Member Care, *Rest Mode* — updated **2026-07-06** — https://support.ouraring.com/hc/en-us/articles/360057065433-Rest-Mode
- Whoop, *How Does WHOOP Recovery Work* — https://www.whoop.com/us/en/thelocker/how-does-whoop-recovery-work-101/ (403 to fetch; bands quoted via indexed excerpt)
- Whoop, *2026 What's New at WHOOP* — **2026** — https://www.whoop.com/us/en/thelocker/2026-whats-new/
- Whoop Support, *What is the Weekly Performance Assessment (WPA)?* — https://support.whoop.com/hc/en-us/articles/360019454194 (401 to fetch; content via indexed excerpt)
- Headspace, *Building a meditation practice / your run streak* — undated — https://www.headspace.com/articles/building-a-meditation-practice
- Calm Help Center, *What are the Calm Dailies?* — https://support.calm.com/hc/en-us/articles/115005140414
- Duolingo Q1 2026 shareholder letter (via press coverage) — DAU 56.5m, +21% YoY

**Peer-reviewed**
- Silverman, J. & Barasch, A., *On or Off Track: How (Broken) Streaks Affect Consumer Decisions*, **Journal of Consumer Research 49(6), April 2023** — https://academic.oup.com/jcr/article-abstract/49/6/1095/6623414
- Etkin, J. (Duke), on quantification and intrinsic motivation, *Journal of Consumer Research*
- *Exploring the Prevalence of Sleep Tracking and Orthosomnia in a National Survey of Adults in the US*, **SLEEP 49, Suppl. 1 (2026)**, abstract 0553 — https://academic.oup.com/sleep/article/49/Supplement_1/A246/8674102
- *Prevalence of Orthosomnia in a General Population Sample: A Cross-Sectional Study* — https://www.ncbi.nlm.nih.gov/pmc/articles/PMC11592250/
- Li, C., *When does web-based personalization really work? Actual vs perceived personalization*, **Computers in Human Behavior (2016)**
- *Mitigating Issues With/of/for True Personalization* ("Personalization Myopia"), **Frontiers in AI, 2022** — https://www.frontiersin.org/journals/artificial-intelligence/articles/10.3389/frai.2022.844817/full

**Teardowns and named press**
- Gummble, *Duolingo onboarding flow analysis* — **2026-05-23**, upd. 2026-07-08 — https://gummble.com/blog/duolingo-onboarding-flow-analysis
- The Decision Lab, *Streak Creep* — **2026-03-02** — https://thedecisionlab.com/insights/consumer-insights/streak-creep-the-perils-of-too-much-gamification
- Everyday Industries, *Oura Ring onboarding UX evaluation* — **2024-03-07** — https://everydayindustries.com/oura-ring-onboarding-user-experience-evaluation/
- Everyday Industries, *WHOOP UX evaluation* — **2023-01-04** — https://everydayindustries.com/whoop-wearable-health-fitness-user-experience-evaluation/
- User Journeys, *Calm App Review* — **2025-01-04** — https://www.userjourneys.blog/blog/calm
- Tear Them Down, *Headspace: user onboarding personalization* — **2022-09-30** — https://tearthemdown.substack.com/p/headspace
- UserGuiding, *Duolingo onboarding UX breakdown* — **2024-02-28** — https://userguiding.com/blog/duolingo-onboarding-ux
- Lenny's Newsletter, Jorge Mazal, *How Duolingo reignited user growth* — **2022** — https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth
- The Way With Words, *Understanding Headspace's Tone of Voice* — **2020-02-19**, upd. 2023-11-17 — https://www.thewaywithwords.co.uk/tone-of-voice-blog/headspace-tone-of-voice
- Meltwater, *Duo Is Dead: The Data* — **2025**; Fast Company — **2025**; PR Daily — **2025**
- TechCrunch, *Calm launches standalone iOS sleep app* — **2025-09-16**; *Oura Ring 5 review* — **2026-06-04**
- ngrow.ai, *8 push notifications from Headspace* — Headspace push copy
- HEAD Foundation digest, *Winning at What Cost?* — **2025-09-21**
- Trade compilations for 2026 pricing (TrackerVS, Runners Picks, Nexragear, ChoosingTherapy) — **[S]**, aggregator-sourced, not vendor-confirmed

**Explicitly rejected**
- "Duolingo retention 12% → 55% because of streaks" — appears uncited across StriveCloud,
  Orizon, Propel, DeconstructorOfFun and similar. **No primary source located. Do not cite.**
- "Streak Freeze reduced churn 21%" — same problem, uncited. **Do not cite.**
