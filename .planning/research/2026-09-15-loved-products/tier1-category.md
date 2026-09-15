# Tier 1 category research — Opal, Brick, Forest, one sec

Compiled 2026-09-15. Web sources only; nothing in this repo was read.

**Labelling convention used throughout**
- **[V]** verified — a cited URL states it, with the source's own date noted.
- **[V-2nd]** verified secondhand — the cited source quotes app copy or a review it saw; I did not see the app itself.
- **[I]** inferred — my reading across sources, not stated by any one of them.

**Standing caveat.** No one on this task installed any of the four apps. Every claim about
onboarding order, screen copy and paywall timing is somebody else's observation of a build that
may have shipped months ago. Where two sources disagree (Opal's onboarding step count, one sec's
lifetime price) I have kept the conflict visible rather than picking a winner.

---

## 1. Opal

### Store facts [V]
App Store listing fetched 2026-09-15: "Opal: Screen Time Control", subtitle "Focus, App Blocker
& Timer". **4.7★ / 88K ratings**, Editors' Choice. Version 4.15, updated within a day of fetch.
In-app purchases listed: Weekly $4.99 · Monthly $19.99 · Yearly $99.99 · Opal Student Weekly
$9.99 · Opal Pro $49.99.
(https://apps.apple.com/us/app/opal-screen-time-control/id1497465230, fetched 2026-09-15)

A secondary review lists a ~$399 lifetime tier and a 50% student discount
(https://makeheadway.com/blog/opal-app-review/, published 2026-07-29) **[V-2nd]**.

### 1. The first open

Onboarding is a **quiz-first, paywall-before-product** flow.

- Step count is disputed: screensdesign's teardown counts **24 onboarding steps**
  (https://screensdesign.com/showcase/opal-screen-time-control, no date shown); a separate
  breakdown describes "approximately 12 steps" asking about mobile usage habits
  (surfaced via search of dev.to/paywallpro, undated). **[V, conflicting]**
- The quiz output is a **"Focus Report"** that quantifies the member's projected lifetime spent
  on the phone — the shock number is the hook. **[V-2nd]**
- A **fist-bump commitment animation** sits at ~01:46, immediately before the paywall at ~01:48.
  **[V]** (screensdesign)
- **The paywall lands before core functionality.** 7-day free trial on the yearly plan, social
  proof "1,500+ Reviews" and press logos on the sheet; dismissing it reportedly surfaces a
  cheaper weekly plan. screensdesign flags a "high barrier to entry" for exactly this reason.
  **[V]**
- Permission ask: **Screen Time API access**, framed as privacy-preserving, at the end of the
  profile steps. Opal's own help centre has a dedicated page for members whose "Screen Time
  permissions screen is stuck", which tells you how often this step fails.
  (https://opalapp.com/help/why-do-you-need-to-grant-screen-time-api-access) **[V]**
- Opal also asks about **trial-reminder preference** during onboarding — a documented
  cancellation-deflection pattern. **[V-2nd]**

Promise in its own words (homepage, fetched 2026-09-15, https://opalapp.com/):
- "Attention on autopilot."
- "Opal protects your focus automatically, so you can make technology work for you, not against you."
- "5 to 6 hours. That's the average time you'll spend on your phone today — often without realizing."
- App Store claims: members save "1 hour and 23 minutes per DAY"; "94% of Opal members are less
  distracted"; "93% are more productive".

### 2. The friction moment

Opal does not stage a ritual at the moment of blocking; it stages a **negotiation about escape**.
The design energy is in the difficulty ladder chosen *up front*, not in the block screen.

Session difficulty strings, verbatim from Opal's own help centre
(https://opalapp.com/help/what-are-sessions, no date shown) **[V]**:
- "Yes, make it easy" — "Take short breaks or cancel."
- "Yes, but make it harder" — "You have to wait more before each break."
- "No way, I'm hardcore" — "Can't take breaks or leave early. Get 1 emergency pass a week."

Button labels from the same page: "+ New Block", "Block Now", "Break", "Stop",
"Use My Emergency Pass". A 2026 review names the same ladder as Normal / Timeout / Deep Focus
(makeheadway, 2026-07-29) — **[V, conflicting]**: the help centre and the review use different
names, so at least one is stale.

Website copy for the paid strict tier: "Hard Mode—No way out. You can't turn Opal off."
(opalapp.com, fetched 2026-09-15) **[V]**

It does not shame. The register is **contractual** — you agreed to this, here is your emergency
pass. **[I]**

How members describe it: the most-repeated praise is the *inability* to escape.
"Even uninstalling the app doesn't remove the block—it's brutal" (ELBUHOMIKE, 2025-04-22, App
Store) and "Opal gives me the strict controls I need to resist" (Iconic_Bond, 2026-03-21) **[V]**.
The mirror complaint is that it is escapable: "this app virtually doesn't work anymore… I can
still go on social sites through my browser" (jessiek234, 2023-01-28) **[V]**.

### 3. Cadence

The heaviest cadence layer of the four. **[I]**

- **Focus Score®** — a daily score. Opal's copy: it "uses live data from your phone's activity to
  measure your focus automatically, granting you the power to change", analysing "your pickups,
  notifications, and time spent on different apps and websites".
  (https://opalapp.com/help/what-is-focus-score) **[V]**
- **Streaks** — "the number of consecutive days you've had an active Session, Time Limit, and/or
  Open Limit". A streak breaks on any day without one, and Opal explicitly voids streaks earned
  by changing the device clock. (https://opalapp.com/help/what-are-streaks-and-focus-hours) **[V]**
- **Focus Hours** — "Every minute you spend in a Session adds to your Focus Hours. Break times
  are subtracted, so only pure focus time counts." **[V]**
- **Focus Gems™** — 20+ collectibles keyed to usage consistency (2, 5, 10 days), focus hours
  (10 → 1,000), inviting friends, and seasonal unlocks. (opalapp.com homepage) **[V]**
- **Focus Report®** — requires at least one full week of use, then reports daily average, share of
  waking day, comparison to install date, most productive and most distracted day, projected
  years reclaimed, and "Your average improvement compared to your peers".
  (https://opalapp.com/help/what-is-focus-report) **[V]**
- Leaderboard with friends; shareable milestones. (makeheadway, 2026-07-29) **[V-2nd]**

After a lapse: the streak resets, silently. No source describes a recovery ritual or a message
acknowledging the lapse. **[I — absence of evidence, not evidence of absence]**

### 4. Language and tone

Second person, brisk, product-managerial. Trademark symbols on nearly every noun (Opal Score®,
Focus Rules®, Focus Timer®, Focus Gems™) push it toward **corporate-premium** rather than warm. **[I]**

Verbatim strings **[V]**:
1. "Attention on autopilot." (homepage)
2. "No way, I'm hardcore" (session difficulty option)
3. "Can't take breaks or leave early. Get 1 emergency pass a week." (same)
4. "Hard Mode—No way out. You can't turn Opal off." (homepage)
5. "Your day in one score" (Opal Score feature tagline)
6. "Unlock precious Milestones" (Focus Gems tagline)
7. "Opal opens faster from cold • Creating and editing a Rule is clearer — each Rule now asks for
   things in the order you actually think about them" (v4.15 release notes, ~2026-09-14)

Note the release-notes voice is markedly warmer and more human than the marketing voice. **[I]**

Failure language: Opal frames the member's baseline as the failure (5–6 hours, years of your
life) and the product as the rescue. It does not scold you after a lapse in any copy I found.
Apps get labelled on a scale from "Very Productive" to "Very Distracting" — a judgement applied
to software, not to the person. **[V]**

### 5. Visual identity

Dark navy/near-black grounds with glowing yellow, ice-blue and electric-blue gradients; clean
geometric sans; product mockups, real-user testimonial photography, and luminous gem
collectibles with halos. Reads **premium, slightly luxury-tech** — closer to a wearable brand
than a utility. (opalapp.com, fetched 2026-09-15) **[V]**

No published design writing by the Opal team was found. **[V — searched, not found]**

### 6. What members love and hate

4.7★ / 88K ratings (2026-09-15) **[V]**.

Most-repeated praise:
1. It actually holds. "This app cured my social media addiction…substantially improved my life."
   (b837492, 2025-07-18) **[V]**
2. Immediate effect. "Already Changed me in One Day" (Iconic_Bond, 2026-03-21) **[V]**
3. Measurable drop. "My daily screen-time dropped so much…this is the only app I've EVER written
   a review for." (loloflo09, 2024-03-23) **[V]**

Most-repeated complaints:
1. **Price and auto-renewal.** $99.99/yr is the category's top of market; auto-renew billing
   surprises are named as a key complaint (makeheadway, 2026-07-29) **[V-2nd]**. Opal's own
   community forum carries a thread titled "7 days into a full year seems extreme"
   (community.opalapp.com/t/955) **[V]**.
2. **Bypassability without the paid strict tier** — "Useful til it's not" (Kathxn, 2024-08-27);
   browser workarounds (jessiek234, 2023-01-28) **[V]**.
3. **Platform gaps** — Android and Mac lag iPhone; "I wish I could use this app on Windows!"
   (ELBUHOMIKE, 2025-04-22) **[V]**.

Churn reason, category-wide: a 2026 competitor round-up argues store ratings are inflated because
people rate in the hopeful first week, while 1–3★ reviews are written at week three when the
trial converts — and names auto-renew as the single biggest category complaint
(https://unstar.app/blog/opal-forest-freedom-one-sec-jomo-screen-time-apps-ranked-2026, 2026)
**[V-2nd, competitor-authored — treat as a claim, not a finding]**.

### 7. Habit or practice layer

Thin. Opal offers Focus Timer sessions and activity tagging, but a 2026 review lands the critique
cleanly: "a blocker takes a habit away, but it doesn't hand you a better one"
(makeheadway, 2026-07-29) **[V-2nd]**. Gems and streaks are a *scoring* layer, not a practice
layer. **[I]**

### 8. Identity and pride

The identity signal is the **score and the gem shelf** — quantified-self, shareable, comparative
("your average improvement compared to your peers", leaderboards, invite-a-friend gems). One
review reframes it as self-concept: Opal is "a tool that helps you grow and use your phone as a
tool that connects you to your best self" (ELBUHOMIKE, 2025-04-22) **[V]**. Pride here is
*performance* pride, closest in shape to a fitness tracker. **[I]**

---

## 2. Brick

### Store and product facts [V]
App Store listing fetched 2026-09-15: "Brick - Ditch Distractions", subtitle "Make your phone a
tool again". **4.9★ / 54K ratings** — the highest rating and, for a hardware-gated product, a
remarkable volume. App free; version 2026.37.1, updated within a day of fetch.
(https://apps.apple.com/us/app/brick-ditch-distractions/id6448794069)

Device **$59**, no subscription, free shipping on 2+, HSA/FSA eligible
(https://getbrick.com/, fetched 2026-09-15). Founded 2023 by TJ Driver and Zach Nasgowitz
(UW-Madison), Germantown WI. **[V]**

### 1. The first open

Uniquely, the first open is **an unboxing**, not an install. The packaging carries the line
"Your phone is about to become a tool again" (Dazed, 2025-11-18) **[V-2nd]**.

The app-side setup is short and repeatedly described as easy: choose apps (up to 50 per mode),
tap the Brick, done. NBC's tester: "Setup was also extremely easy, which I appreciate as someone
who isn't very tech-savvy" (Mili Godio, NBC News Select, updated 2026-08-14) **[V]**.

**There is no paywall.** The money moment happened before the app existed for this member. That
single structural fact removes the category's biggest churn driver. **[I]**

Site promise, verbatim (getbrick.com, fetched 2026-09-15) **[V]**:
- "Take back your time to do more of what matters"
- "Rediscover your phone's true purpose with a simple tap"
- "The physical device that puts you back in control"
- "Tap to disconnect from distractions and take back control of your time. No overrides or
  workarounds, just uninterrupted time until you're ready to reconnect"
- Three-step frame: "Choose apps" · "Tap Brick" · "Live fully"
- Philosophy line: "Tech's best features are the ones you choose"
- Social proof: "55,000+ 5-star reviews"

### 2. The friction moment

The strongest friction design of the four, and the only one whose friction is **physical
distance** rather than screen copy.

Block screen copy, as quoted by reviewers **[V-2nd]**:
> "You've turned [app name] off. Your phone is currently Bricked. To access this app, tap your
> Brick."

And crucially, the dismiss button at the bottom is not "Ignore" — it reads **"Back to living."**
(surfaced via Apartment Therapy's review; Dazed independently quotes "Your phone is currently
Bricked", 2025-11-18.) **[V-2nd]**

The mechanic: the phone cannot be unblocked without an NFC tap on the physical puck. Members
deliberately exile the puck. Slate's writer put it "in the kitchen, 15 feet away from the den
where I work" and observed that the barrier is **self-respect, not capability**: "I'd rather go
another few minutes without vertical video than humble myself" (Slate, 2025-09-05) **[V]**.
Reviewers keep it "in a drawer", "in my truck" (App Store, 2026-03-26 and undated) **[V]**.

Shame: Brick's *copy* does not shame — "Back to living" is an invitation, not a rebuke. But the
*mechanic* recruits shame, and one NBC tester said the phone felt like it was "shaming" them when
they tried to use it (Brown, NBC, 2026-08-14) **[V]**. This is the sharpest finding in the file:
**an un-shaming voice wrapped around a shame-recruiting mechanic**, and members like it. **[I]**

Five **Emergency Unbricks** exist as the escape hatch — and they are a lifetime allowance per
account, not a weekly refresh; exhausting them means filling in a form (~48h)
(https://getbrick.com/pages/faq; corroborated by whatifididnt.com) **[V]**.

### 3. Cadence

The lightest cadence of the four, deliberately. **[I]**

- A **count-up timer on the home screen** showing how long the phone has been Bricked — the one
  gamified element, and the one reviewers most often praise. **[V-2nd]**
- **Modes** (deep work, family time, workouts) and **scheduled auto-brick** by time of day or day
  of week. **[V-2nd]**
- Notifications from blocked apps are silenced while Bricked. **[V-2nd]**
- **No streaks, no score, no badges, no weekly report** surfaced in any source. **[V — searched,
  not found]**
- After a lapse: you tap the Brick, use the phone, tap again. There is no lapse *state* to
  recover from, because the unit of the product is the session, not the streak. **[I]**

Counter-evidence on the timer: NBC's Godio disliked it — "The more time that goes by, the more I
think about how much I'm missing by not scrolling" (2026-08-14) **[V]**. A count-up can become a
countdown in the member's head.

### 4. Language and tone

Second person, plain, warm-but-unsentimental. Short imperative sentences. No jargon, no
trademarks, no fear statistics on the homepage. Brick's FAQ voice is peer-to-peer: "We've been
there too, which is why we built Brick with Strict Mode…" (getbrick.com/pages/faq) **[V]**.

Verbatim strings **[V / V-2nd as marked]**:
1. "Make your phone a tool again" (App Store subtitle) **[V]**
2. "Your phone is currently Bricked" (block screen) **[V-2nd]**
3. "Back to living." (block-screen dismiss button) **[V-2nd]**
4. "Your phone is about to become a tool again" (packaging) **[V-2nd]**
5. "Tech's best features are the ones you choose" (homepage) **[V]**
6. "Choose apps · Tap Brick · Live fully" (homepage three-step) **[V]**
7. "We've been there too" (FAQ) **[V]**
8. "Life is better when our phones help us do more of what matters, instead of constantly
   distracting us with things that don't." (quoted by NBC, 2026-08-14) **[V-2nd]**

Notice the vocabulary: *tool*, *living*, *matters*, *choose*. Nothing about productivity, nothing
about failure, no percentages. **[I]**

### 5. Visual identity

Light grey device, white grounds, black type, a clean modern sans. Product photography places the
puck in ordinary domestic settings — kitchen counter, desk, grass, fabric — plus lifestyle
photography of people jogging, studying, with family. Press logos (WSJ, CNN, Vogue, FT).
(getbrick.com, fetched 2026-09-15) **[V]**

Reads **premium-mundane**: deliberately unremarkable object, expensively photographed. Slate's
less flattering read: a "$59 fridge magnet", a "4-square-inch trinket" (2025-09-05) **[V]**.

### 6. What members love and hate

4.9★ / 54K ratings (2026-09-15) **[V]**. Price $59 one-time; no subscription is itself a
frequently-cited praise. **[I]**

Most-repeated praise:
1. **Uncircumventable.** "You CANNOT OVERRIDE THE BLOCKS. Any other screen time limiting app I've
   tried allows you to ignore or override previous blocks." (5★, 2026-01-21) **[V]**
2. **The reflex fades.** A month-long reviewer: the reach-for-the-phone reflex "has noticeably
   faded" (cybernews, 2026) **[V-2nd]**.
3. **Calmer, not just less online.** "reduces anxiety and improves mood" (cocosed, 5★,
   2026-01-21); an NBC tester's three-hour cooking session was "glorious" (2026-08-14) **[V]**.

Most-repeated complaints:
1. **Schedules misfire.** "Schedules Don't Work…Once Again" — 4★, recurring failure to auto-unbrick,
   workaround is a phone restart (@unique_physique_13, 2026-05-17) **[V]**.
2. **It is bypassable after all.** "Incredibly easy to get out of" — 1★, disabling via Screen Time
   settings without a password (C Parlee, 2025-12-07) **[V]**.
3. **The object is a chore.** NFC taps sometimes need several tries; you must carry or be near it;
   Android blocking is softer (apps briefly open before closing); Emergency Unbricks are a
   lifetime five (cybernews / whatifididnt / getbrick FAQ, 2026) **[V-2nd]**.
4. **Displacement.** "Most of what I do on my phone I can also do on my laptop, so is it solving
   distraction or just shifting it?" (Brown, NBC, 2026-08-14) **[V]**.

### 7. Habit or practice layer

**None.** Brick proposes no positive habit — it removes and then gets out of the way. The
"habit" is supplied by the member's own life, which several reviewers describe filling with
cooking, reading, family. This is a deliberate absence and arguably the cleanest positioning in
the category. **[I, strongly supported]**

### 8. Identity and pride

The strongest identity signal of the four, by a distance.

- The verb entered the language: "I bricked my phone." TikTok has standing discovery pages for
  "Bricked Phone" and "Brick Phone" (tiktok.com/discover, 2026) **[V]**.
- SSENSE ran an editorial titled "How Brick Became a Status Symbol for the Aspirationally
  Offline", noting users skew 20–35 and are "not quiet about their usage" **[V-2nd — the page
  itself returned 403; this is from the indexed summary, treat as secondhand]**.
- Dazed's writer describes the tap as "the now familiarly satisfying feeling" — the ritual itself
  becomes the pleasure (2025-11-18) **[V-2nd]**.
- AOL/press framing: "Bricking your phone is the new Dry January" (2026) **[V]**.

The object is the badge. It is visible on a desk, it is giftable, it is photographable, and
crucially **it is proof you bought the way you want to live** — a one-time $59 purchase reads as
commitment in a way a $99/yr auto-renewal never does. **[I]**

---

## 3. Forest

### Store facts [V]
App Store fetched 2026-09-15: "Forest: Focus for Productivity", subtitle "Pomodoro Timer, ADHD &
Study". **4.8★ / 49K ratings**. Version 5.26.0, released ~2026-09-12. Free with in-app purchases.
IAPs listed: Plus Monthly (Early Bird) $5.99 · Plus Annual (Early Bird) $32.49 / $35.99 · plus
consumable coin/crystal packs ($0.99–$21.99).
(https://apps.apple.com/us/app/forest-focus-for-productivity/id866450515)

Note the shift: Forest was historically a one-time paid app (~$2–$3.99 on iOS). A 2026 review
cites Plus at $39.99/yr (techweez, 2026-07-24) against the store's $32.49–$35.99 — **[V,
conflicting]**, likely regional or promotional.

### 1. The first open

The fastest and lightest first open of the four. "You can set up Forest and plant your first tree
within two minutes" (learningwithangie.com; corroborated by multiple 2026 reviews) **[V-2nd]**.

There is no quiz, no fear statistic, no permission wall before value. You set a timer (10 minutes
to 2 hours) and a tree starts growing. The paywall is **deferred** — the free tier is genuinely
usable (focus timer, Deep Focus app blocking, Time Guard on one app, one soundscape, group focus)
and Plus is upsold later against seasonal trees, insights, custom allowlists, 3× coins and the
real-tree feature (forestapp.cc, fetched 2026-09-15) **[V]**.

Promise in its own words (forestapp.cc) **[V]**:
- "Spend your time well with Forest."
- "Take back the hours you keep losing"
- "A mindful focus timer for intentional living"
- "You decide where your hours go — not your feeds"
- "The original focus app that plants real trees on Earth"
- "Take your time. Spend it well."

### 2. The friction moment

Forest's friction is not at the moment of opening a blocked app — it is at the moment of
**abandoning a session**, and its instrument is a death.

- The tree withers if you leave the app before the timer ends, or if you press **"Give Up"**
  (Forest FAQ, faq.seekrtech.com/Forest/articles/146; Wikipedia) **[V]**.
- Deep Focus mode: "when you try to switch apps mid-focus, Deep Focus pulls you back, and the only
  way out is to give up and let the tree die" (forestapp.cc / 2026 round-ups) **[V-2nd]**.
- The dead tree is **kept**, not erased — it stands as a stump in the forest record. **[I,
  consistent with all descriptions of the forest-as-history]**

Does it shame? **Yes, and it says so.** A 2026 review: "That feeling of guilt is central to how
the app works" (techweez, 2026-07-24) **[V]**. This is the category's clearest example of
designed guilt, and it is also the mechanic members most often name as the reason it works.

Member framing is notably affectionate rather than resentful: "This app gives me a time limit that
has a tangible consequence for breaking, because the flower…will die if I break the rules."
(Jinxer52, "Tangible for ADHD", 5★, 2022-11-15) **[V]**

### 3. Cadence

Ritual cadence rather than notification cadence. **[I]**

- **Coins** per completed session (~0.3–0.4/minute, tripled with Plus) **[V-2nd]**.
- **2,500 coins = one real tree**, planted via Trees for the Future; the site counts
  **2,102,946 real trees** planted since 2014 (forestapp.cc, fetched 2026-09-15) **[V]**.
  Reported figures vary by source and date (1.5M in a mid-2026 round-up) — **[V, conflicting]**.
- **The forest itself** is the report: a diorama of every session, by day and season. This is the
  cadence device. No streak counter is central to the product. **[I]**
- Achievements, tree species unlocks, friends co-planting (shared sessions where one person's
  lapse kills the group tree), global leaderboards **[V]**.
- **Time Guard** schedules blocked windows; **Mindful Space** offers soundscapes, breathing and
  animations for breaks — "turns breaks into real rest, not scrolling" (forestapp.cc) **[V]**.
- After a lapse: a dead tree in the record, and nothing else. No message chasing you back. **[I]**

### 4. Language and tone

Second person, gentle, unhurried, explicitly anti-hustle: the site's own framing is "mindful
productivity, not hustle" and it emphasises "gentle accountability" over pressure
(forestapp.cc, fetched 2026-09-15) **[V]**.

Verbatim strings **[V]**:
1. "Spend your time well with Forest." (homepage headline)
2. "Take your time. Spend it well." (tagline)
3. "You decide where your hours go — not your feeds"
4. "Procrastination, phone addiction, endless feeds — sometimes we all scroll too long" (homepage)
5. "Every minute of focus, grown into a forest"
6. "Give Up" (the in-session abandon button) — the bluntest string in the app
7. "Stay Focused" / "Get Motivated" (App Store description section heads)
8. "Time Guard: Block Distractions on Schedule" · "Mindful Space: Reset Your Mind" (App Store)

The tell: the homepage says "sometimes we all scroll too long" — first-person-plural absolution —
while the button says "Give Up". Forest is warm in prose and brutal in interaction labels. **[I]**

### 5. Visual identity

Soft natural tones, green-dominant; hand-drawn, whimsical trees and botanical illustration; clean
modern sans; growing-sapling animation as the core motion; seasonal forest dioramas. Reads
**playful and gentle**, closer to a children's-book palette than to a productivity tool
(forestapp.cc, fetched 2026-09-15) **[V]**. It is the only one of the four with a mascot-like
visual protagonist (the tree). **[I]**

### 6. What members love and hate

4.8★ / 49K ratings (2026-09-15) **[V]**.

Most-repeated praise:
1. **Longevity.** Members stay for years. "I started using this app in high school and I am now in
   law school." (Liz, 5★, 2024-12-01); "Consistent user since 2016, love it!" (nessesque,
   2022-03-28) **[V]**
2. **Works for ADHD** because the consequence is concrete (Jinxer52, 2022-11-15) **[V]**.
3. **The real trees.** 2.1M planted; cited across reviews as the thing that makes it feel worth
   doing **[V]**.

Most-repeated complaints:
1. **The subscription turn.** Long-time one-time buyers are the angriest cohort: features that
   were paid-for are now behind Plus. A quoted review: "You gotta be going real broke or ur
   looking for more profit if you're asking for a paid subscription in a PAID app"
   (surfaced via 2026 aggregation) **[V-2nd — I did not see the original listing]**.
2. **Gamification fatigue.** "Month 2+: Forest becomes a timer app"; the real-trees link feels
   "abstract after the first week" (screentimeindex, 2026-07-18) **[V-2nd]**.
3. **It is not a blocker.** It relies on a guilt-nudge rather than OS-level enforcement; useless
   against compulsive checking outside a session (screentimeindex, 2026-07-18) **[V-2nd]**.
   Secondary: bugs and sync/account issues after recent updates **[V-2nd]**.

### 7. Habit or practice layer

The most developed of the four, and the only one where the *positive* act is the product.
Forest does not primarily remove — it asks you to **plant**, and the session is framed as an act
of making rather than abstaining. Mindful Space extends this into breaks (soundscapes, breathing)
so the recovery period is also designed, not just the work period. **[V for features, I for the
framing claim]**

Does it work, per reviews? For discrete study/work sessions and for guilt-responsive people, yes,
durably — the multi-year reviews are the evidence. For compulsion outside sessions, no: that is
the single most consistent criticism. **[V-2nd]**

### 8. Identity and pride

Two signals, one weak and one strong.

- **Weak:** the real trees. Genuinely real (Trees for the Future, 2.1M) but reviewers report it
  fading to abstraction after the first weeks **[V-2nd]**.
- **Strong:** the forest itself as an **autobiography of attention**. A dense, seasonal, years-long
  visual record that belongs to you and cannot be reconstructed. Members describe it as a record
  spanning high school to law school. That is identity through accumulation, not through a badge.
  **[I, well-supported by the longevity reviews]**

---

## 4. one sec

### Store facts [V]
App Store fetched 2026-09-15: "one sec | screen time + focus", subtitle "App & Website Limit,
Blocker". **4.8★ / 24K ratings**. Version 6.0, updated within a day of fetch. Accessibility
support is declared (VoiceOver, larger text, dark interface, sufficient contrast, reduced motion)
— the only one of the four whose listing advertised this.
(https://apps.apple.com/us/app/one-sec-screen-time-focus/id1532875441)

Pricing conflict, worth flagging **[V, conflicting]**:
- App Store IAPs (fetched 2026-09-15): $2.99/mo · $19.99/yr · $99.99 lifetime · family $4.99–$149
- one sec's own FAQ (one-sec.app/faq, fetched 2026-09-15): 3,99 €/mo · **14,99 €/yr** · 99,99 € lifetime
- Reviews from 2024 complain about a lifetime price of $25 → $40 → $50 (see §6)

Built by indie developer Frederik Riedel (Germany). **[V]**

### 1. The first open

The shortest onboarding of the four: **4 steps** (screensdesign.com/showcase/one-sec-screen-time-focus,
no date shown) **[V]**.

1. A brief **psychological quiz** (~0:30) that "makes the setup feel scientific and tailored".
2. A **recommended Intervention Mode** (~0:42) based on the answers.
3. **Soft paywall at ~0:45** — free vs pro comparison table, Individual and Family plans,
   testimonials, an "App Store App of the Day" badge, 1-week trial converting to yearly.
4. On subscribing, "a smiling flower character animates to welcome the user."

Then the real cost: **technical setup**. On iOS, one sec runs through **Shortcuts automations**,
one per protected app, plus a Safari extension for websites. Every 2026 review names this as the
friction that loses people — "more steps than most app blockers require" (habitdoom, 2026) and
"switching between apps during this setup presents noted friction points" (screensdesign) **[V-2nd]**.

Promise in its own words (one-sec.app, fetched 2026-09-15) **[V]**:
- "Cut your screen time in half"
- "Rewire your brain to hate scrolling."
- "one sec is the screen time app that truly works – scientifically."
- "Add friction to change your habits long-term"
- "Gain back 2 hours per day."
- "57% fewer app openings, on average" · "~2 more hours of sleep per week, on average"
- "3000 years saved from scrolling every week" · "100K 5-star reviews"
- Research attribution: peer-reviewed work with the Max Planck Institute and Heidelberg University

### 2. The friction moment

The most *designed* moment of the four, and the only one that is a **ritual rather than a wall**.

The sequence, as reviewers describe it **[V-2nd]**: tap Instagram → a dark screen with a gradient
bar → **"It's time to take a deep breath…"** → a breathing exercise (default ~7–10s, configurable)
→ a screen showing how many times you have already opened this app today → then two choices:

> "I don't want to open Instagram"   /   "Continue to Instagram"

(Copy quoted by Yoga Journal and Refinery29; the phrase "It's time to take a deep breath" is
confirmed as the default intervention phrase in one sec's own tutorials
https://tutorials.one-sec.app/en/articles/3310978.) **[V / V-2nd]**

Six intervention types, verbatim from one sec's tutorials **[V]**:
- Breathing exercise (default) — "Forces you to take a deep breath before opening the target app."
- Minimal breathing exercise — "Less colorful version of the breathing exercise."
- Follow the dot — "Follow the dot with your finger for 10 seconds to unlock the target app."
- Black screen — "Your screen turns black for 10 seconds before allowing you to continue."
- Rotate phone — "Rotate your phone three times around its axis to unlock the target app."
- Mirror — "Look in your own eyes and tell yourself that you really want to open that app right now."

Shaming: **no**, structurally. The exit is always offered, named neutrally, and the affirmative
option is phrased as the member's own preference ("I don't want to…"), not as obedience. one sec's
own word for the mechanic is a **"gentle pause"** (one-sec.app/faq) **[V]**.

The counterweight, and it is the app's central weakness: **habituation**. Reviewers converge on
two weeks. "The 10-second pause stopped producing a behavior change as users started tapping
through automatically" (habitdoom, 2026); "Habituation is real" (browwwser, 2026-08-19); the pause
becomes "just another thing to tap through" (whistleout, updated 2026-06-22) **[V-2nd]**.

Notably, the *statistic* outlives the *breath*: "Most of the time, seeing that I've already tried
to open YouTube 47 times that day is enough to make me realize I don't actually need to see
what's happening there" (whistleout tester, updated 2026-06-22) **[V]**. The counter beats the
ritual.

### 3. Cadence

- **The attempt counter**, shown inside every intervention — the most-cited retention device
  **[V-2nd]**.
- **"Don't get Lost" reminder notifications**: after you open a target app, one sec pings you to
  check whether you are still doing what you intended
  (https://tutorials.one-sec.app/app-closing-reminder-notifications) **[V]**.
- **Intention tracking**: you state why you are opening the app; it is replayed to you later **[V]**.
- Weekly stats framed positively — e.g. how many times you chose *not* to open an app **[V-2nd]**.
- **No streaks, no score, no badges** found. **[V — searched, not found]**
- After a lapse: nothing happens. There is no lapse state; every open is a fresh decision. **[I]**

### 4. Language and tone

Lowercase wordmark ("one sec"), first-person founder voice on the about page, second person in
product. Conversational, reassuring, a little indie-German-earnest. Exclamation points appear
("No worries!") and emoji are used sparingly (a ✌️ on the about page). Vocabulary is
**intentional / gentle / interruption / habits**, never *failure* or *discipline*. **[V]**

Verbatim strings **[V / V-2nd as marked]**:
1. "It's time to take a deep breath" (default intervention phrase) **[V]**
2. "I don't want to open Instagram" / "Continue to Instagram" (post-pause choice) **[V-2nd]**
3. "Look in your own eyes and tell yourself that you really want to open that app right now."
   (Mirror intervention) **[V]**
4. "An interruption (or intervention) is a gentle pause that one sec inserts before you open a
   distracting app or website." (FAQ) **[V]**
5. "Rewire your brain to hate scrolling." (homepage) **[V]**
6. "the secret to a healthy balance with social media is not quitting completely. The real secret
   is gaining back control and building intentional habits" (about page) **[V]**
7. "intentional social media use actually adds value to our lives." (about page) **[V]**

The homepage voice ("Rewire your brain to hate scrolling", "Gain back 2 hours per day") is
markedly harder and more performance-marketed than the in-product voice ("gentle pause"). That
seam is visible to anyone who reads both. **[I]**

### 5. Visual identity

White grounds, dark text, blue/teal accents; flat modern illustration with soft shadows;
minimalist icons (hourglass, bear, cat, brain) and a smiling flower character in onboarding; the
intervention itself is a dark screen with a colour gradient bar and a calm animation
(one-sec.app + screensdesign, fetched 2026-09-15) **[V]**. Reads **clinical-friendly** — closer to
a well-made health app than to either Opal's luxury-dark or Forest's storybook. **[I]**

The team publishes a developer blog (one-sec.riedel.wtf/blog) and press resources
(one-sec.app/press) **[V]**; I did not find a published design-rationale piece. **[V — searched,
not found]**

### 6. What members love and hate

4.8★ / 24K ratings (2026-09-15) **[V]**. A 2026 third-party review scores it 3.5/5
(browwwser, 2026-08-19) **[V]**.

Most-repeated praise:
1. **It makes the unconscious conscious.** "After I downloaded one sec and bought premium it made
   my unconscious habit conscious…I'm a lot more mindful and in the moment than I was before."
   (Robley B, 5★, 2024-12-23) **[V]**
2. **Dramatic, fast numbers.** "my instagram screen time was cut down from 5h1m the day before to
   53m the next day" (crabbytabby123, 5★, 2026-02-13) **[V]**;
   "Now I'm opening Instagram just a couple times a week." (Paula b d, 5★, 2024-10-13) **[V]**
3. **Fills the time with something.** "I've started journaling, meditating, budgeting better."
   (andrewcayer, 5★, 2024-03-19) **[V]**

Most-repeated complaints:
1. **Price, and specifically price *increases* on the lifetime tier.** "Lifetime license costing a
   whopping FIFTY dollars…I would probably pay $15 maximum" (Tech How, 3★, 2024-12-16);
   "The price had increased from $25 to $40…This is really shortsighted and selfish of the
   developer" (Anonymous19901, 2★, 2024-04-18) **[V]**. The listed lifetime price is now $99.99.
2. **Too easy to switch off.** "It's too easy to turn off blocks and interventions…I wish I could
   setup a passcode" (Bob Goodenhym, 4★, 2023-01-06) **[V]**.
3. **Setup complexity / navigation.** "The app itself is confusing and difficult to navigate"
   (ProudlyUn-Cool727, 3★, 2024-08-16) **[V]**; the Shortcuts requirement generally **[V-2nd]**.
4. **Habituation after ~2 weeks** (see §2) **[V-2nd]** — the likeliest churn reason. **[I]**

Note: the free tier protects **one app** and is widely described as a demo rather than a product
(habitdoom / blok, 2026) **[V-2nd]**.

### 7. Habit or practice layer

Partially. one sec does not propose an alternative activity, but it does three things adjacent to
a practice: the breath itself is a practice; **intention tracking** asks you to name a purpose;
and **"Don't get Lost"** checks back against that stated intention. one sec's own FAQ can show
"healthy alternatives" during an intervention (listed as an iOS customisation parameter) **[V]**.
Per reviews, the sustaining element is not the breath but the **data** (the counter) — evidence
that a practice layer built on awareness beats one built on ritual, at least here. **[I]**

### 8. Identity and pride

The weakest identity signal of the four. There is no object, no score, no forest, no shareable
artefact — nothing that says "this is who I am" to anyone else. What members report instead is a
private self-description: mindful, present, awake to their own reaching. "It made my unconscious
habit conscious" (2024-12-23) is an identity claim, but an interior one. **[I]**

---

## Cross-app comparison

| | **Opal** | **Brick** | **Forest** | **one sec** |
|---|---|---|---|---|
| **First-open promise** [V] | "Attention on autopilot." Quiz → shock "Focus Report" → paywall *before* the product (~1:48 in) | "Make your phone a tool again." Unboxing first; ~2-min app setup; **no paywall** | "Spend your time well with Forest." First tree in ~2 min; paywall deferred, free tier usable | "Cut your screen time in half." 4-step quiz → paywall at ~0:45 → then Shortcuts setup |
| **Friction mechanic** [V/V-2nd] | Pre-committed difficulty ladder ("No way, I'm hardcore"); breaks, waits, 1 emergency pass/week | Physical NFC tap on an exiled object; "Your phone is currently Bricked" / "Back to living."; 5 lifetime Emergency Unbricks | Loss aversion: the tree withers; the only exit is "Give Up"; the dead tree is kept | A ~7–10s breath + attempt counter, then "I don't want to open Instagram" / "Continue to Instagram" |
| **Cadence** [V] | Heaviest: daily Focus Score®, Streaks, Focus Hours, 20+ Gems, leaderboard, weekly Focus Report with peer benchmark | Lightest: a count-up timer, modes, schedules. No streaks/score/badges | Ritual: coins → 2,500 = a real tree; the forest diorama as autobiography; achievements; Mindful Space breaks | Counter inside each pause; "Don't get Lost" reminders; intention tracking. No streaks/score |
| **Tone in three words** [I] | Contractual, quantified, premium | Plain, warm, unsentimental | Gentle, whimsical, guilt-tinged | Earnest, clinical, reassuring |
| **Identity signal** [I] | Performance pride — the score, the gem shelf, peer comparison | **Strongest**: a visible object, a verb ("I bricked my phone"), a one-time purchase as proof of commitment | Accumulation pride — a years-long forest that can't be faked; real trees as a weak secondary | **Weakest**: interior only — "it made my unconscious habit conscious" |
| **Top praise** [V] | It genuinely can't be escaped ("Even uninstalling the app doesn't remove the block") | "You CANNOT OVERRIDE THE BLOCKS" (5★, 2026-01-21) | Multi-year loyalty; "tangible consequence" works for ADHD (2022-11-15) | Instant, legible drops; makes the habit conscious (2024-12-23) |
| **Top complaint** [V] | $99.99/yr + auto-renew surprise; bypassable without the paid strict tier | Schedules misfire; NFC finicky; still bypassable via Screen Time (1★, 2025-12-07) | Subscription turn on a once-paid app; gamification fatigue by month 2 | Habituation in ~2 weeks; lifetime price rises ($25→$40→$99.99 listed) |

### Five things the category teaches, stated plainly

1. **The paywall's position predicts the complaint.** Opal and one sec paywall before value and
   own the category's billing rage; Forest defers it and Brick has none — and Brick carries the
   highest rating at the largest hardware-gated volume (4.9★ / 54K). **[I from V data]**
2. **Friction decays; evidence doesn't.** one sec's breath habituates in about two weeks, but its
   *attempt counter* keeps working. The durable intervention is the one that tells you something
   true about yourself, not the one that slows you down. **[I, supported by multiple 2026 reviews]**
3. **The mechanic may recruit shame; the copy must not.** Brick's "Back to living." is the best
   string in the category precisely because the phone is doing the hard thing while the words stay
   kind. Forest inverts this — warm prose, a button that says "Give Up". **[I]**
4. **Escape hatches are brand statements.** "1 emergency pass a week" (Opal), "five Emergency
   Unbricks" for life (Brick), "Continue to Instagram" (one sec), "Give Up" (Forest). How an app
   names the way out is the clearest read available on how it regards the member. **[V strings, I reading]**
5. **Identity needs an artefact.** The two apps with a durable external artefact — Brick's object,
   Forest's accumulated forest — are the two with multi-year loyalty and organic social spread. The
   two with scores and stats have interior or competitive pride, which travels less far. **[I]**

---

## Sources (with the date each carries or the date fetched)

**Primary listings and official sites** (all fetched 2026-09-15)
- Opal App Store — https://apps.apple.com/us/app/opal-screen-time-control/id1497465230
- Opal reviews page — .../id1497465230?see-all=reviews
- Opal site — https://opalapp.com/ (formerly opal.so, 301)
- Opal help: Sessions — https://opalapp.com/help/what-are-sessions
- Opal help: Focus Score® — https://opalapp.com/help/what-is-focus-score
- Opal help: Streaks and Focus Hours — https://opalapp.com/help/what-are-streaks-and-focus-hours
- Opal help: Focus Report — https://opalapp.com/help/what-is-focus-report
- Opal community forum thread "7 days into a full year seems extreme" — https://community.opalapp.com/t/955
- Brick App Store — https://apps.apple.com/us/app/brick-ditch-distractions/id6448794069 (+ ?see-all=reviews)
- Brick site — https://getbrick.com/ (getbrick.app 301s here)
- Brick FAQ — https://getbrick.com/pages/faq
- Forest App Store — https://apps.apple.com/us/app/forest-focus-for-productivity/id866450515 (+ ?see-all=reviews)
- Forest site — https://www.forestapp.cc/
- Forest FAQ (withering) — https://faq.seekrtech.com/Forest/articles/146 and /408
- one sec App Store — https://apps.apple.com/us/app/one-sec-screen-time-focus/id1532875441 (+ ?see-all=reviews)
- one sec site — https://one-sec.app/ · FAQ https://one-sec.app/faq/ · about https://one-sec.app/about/
- one sec tutorials: intervention customisation — https://tutorials.one-sec.app/en/articles/3310978
- one sec tutorials: "Don't get Lost" reminders — https://tutorials.one-sec.app/app-closing-reminder-notifications

**Teardowns**
- screensdesign, Opal UI breakdown — https://screensdesign.com/showcase/opal-screen-time-control (no date)
- screensdesign, one sec UI breakdown — https://screensdesign.com/showcase/one-sec-screen-time-focus (no date)

**Press and reviews (dates as published/updated)**
- Slate, Brick — 2025-09-05 — https://slate.com/technology/2025/09/brick-app-review-digital-detox-instagram-tiktok.html
- Dazed, Brick — 2025-11-18 — https://www.dazeddigital.com/life-culture/article/69100/1/could-bricking-my-phone-help-me-feel-more-present
- NBC News Select, Brick (multiple testers) — updated 2026-08-14 — https://www.nbcnews.com/select/shopping/brick-phone-app-blocker-review-rcna259740
- Cybernews, Brick — 2026 — https://cybernews.com/reviews/brick-phone-blocker-review/ (403 on direct fetch; via indexed summary)
- SSENSE, "How Brick Became a Status Symbol…" — 403 on fetch; via indexed summary **[V-2nd]**
- nss magazine, Brick — 2026 — https://www.nssmag.com/en/lifestyle/43406/what-is-brick-device
- Fast Company, TJ Driver interview — 403 on fetch; via indexed summary **[V-2nd]**
- Makeheadway, Opal review — 2026-07-29 — https://makeheadway.com/blog/opal-app-review/
- Mindsight, Opal review — 2025-07-23 — https://mindsightnow.com/blogs/mindful-matters/opal-app-review
- Techweez, Forest — 2026-07-24 — https://techweez.com/2026/07/24/forest-productivity-app-review/
- Screen Time Index, Forest — 2026-07-18 — https://screentimeindex.com/posts/forest-app-review/
- Blok, one sec — 2026-03-12 — https://www.blok.so/resources/one-sec-app-review-does-adding-friction-actually-reduce-screen-time
- WhistleOut, one sec — updated 2026-06-22 — https://www.whistleout.com/CellPhones/Apps/one-sec-app-review
- Browwwser, one sec — 2026-08-19 — https://www.browwwser.com/resources/one-sec-app-review-2026/
- Refinery29, one sec — 2022-10-07 — https://www.refinery29.com/en-gb/one-sec-app-review
- Habit Doom, one sec alternatives — 2026 — https://habitdoom.com/blog/one-sec-alternative-iphone
- Unstar, category ranking — 2026 — https://unstar.app/blog/opal-forest-freedom-one-sec-jomo-screen-time-apps-ranked-2026 **(competitor-authored)**
- Wikipedia, Forest (application) — https://en.wikipedia.org/wiki/Forest_(application)

**Known gaps (not padded over)**
- No first-hand install of any app; all onboarding sequencing is secondhand.
- Forest's exact wither/notification strings were not recoverable; the FAQ pages render empty to
  fetching. Only "Give Up" is confirmed as a label.
- Opal's block-screen copy was not recoverable in any source — only the session-difficulty and
  break/stop strings.
- Brick's block-screen strings ("Your phone is currently Bricked", "Back to living.") come from
  reviewers, not from Brick's own published material.
- No Reddit threads were retrievable through this tool's search (site: queries returned store
  listings). Community sentiment here rests on App Store reviews and press testers only.
- Opal's Play Store rating/volume, and Forest's and one sec's Play figures, were not obtainable —
  Play listings render truncated to the fetcher.
