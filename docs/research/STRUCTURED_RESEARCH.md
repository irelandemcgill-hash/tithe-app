# Structured (structured.app) — Deep Research Report

**Prepared 2026-08-02 for the Tithe calendar/scheduling planning effort (Phase 1 of 3).**
Purpose: understand what makes Structured's scheduling model genuinely good, separately from
what makes it merely sticky, so Phase 3 can adapt the former under Tithe's brand law.

**Method.** Primary sources fetched directly on 2026-08-02: Apple's iTunes Search API
(app metadata), two 50-review samples from Apple's public customer-reviews RSS feed
(US storefront: 50 *most recent* + 50 *most helpful*), Structured's own marketing site,
help center, product blog, and public feedback board, plus founder interviews. Every
non-obvious claim carries an inline source. Claims I could not verify are marked
`[uncertain]`. **Source gaps:** Reddit is not fetchable from this environment (direct fetch
blocked; search-engine site-scoping returned no usable threads), and YouTube reviews could
not be watched — community sentiment below therefore rests on the 100-review App Store
sample, the public feedback board, and interviews. I did not substitute unverifiable
paraphrases for either source.

---

## 0. Product snapshot (verified facts)

| Fact | Value | Source |
|---|---|---|
| App | "Structured: Daily Planner Todo" | [iTunes Search API](https://itunes.apple.com/search?term=structured+daily+planner&country=us&entity=software&limit=5) |
| Developer | unorderly GmbH (founder Leo Mehlig, Berlin; solo-built in ~120 days, launched 2020) | iTunes API · [Starter Story](https://www.starterstory.com/structured-breakdown) |
| First released | 2020-04-09 | iTunes API |
| Current version | 4.5.3, released 2026-07-27 (release notes: Structured Cloud sync now "(almost) real-time" across devices) | iTunes API |
| Minimum OS | iOS 17.0 | iTunes API |
| US App Store rating | 4.79★ across 163,507 ratings (fetched 2026-08-02) | iTunes API |
| Marketing claims | 15M+ downloads · 1.5M active users · 500K+ Pro users · 600K+ tasks created daily · 30+ languages · 400K+ five-star ratings | [structured.app](https://structured.app/) |
| Business scale | ~$200K/mo revenue at 2.5M downloads per Starter Story `[uncertain — Starter Story's snapshot date is unclear]` | [Starter Story](https://www.starterstory.com/structured-breakdown) |
| Platforms | iPhone, iPad, Mac, Apple Watch, Web ([web.structured.app](https://web.structured.app/)), Android — with significant Android/web feature lag (see §1.3) | structured.app · help center |

---

## 1. Functions and features

### 1.1 Free tier

Per Structured's own free-vs-Pro article ([help.structured.app/en/articles/1897986](https://help.structured.app/en/articles/1897986)), the free tier includes:

Timeline tasks · All-day tasks · Inbox tasks · Task duplication · Subtasks · Notes · Icons ·
Color coding · Notifications & alerts · Drag & drop · **Duplicate days** · Sync ("Sync
Schedule" via Structured Cloud) · Timeline views · Widgets · **Energy Monitor** ·
**Cycle Season** · App customization (color, layout, font size, app icon, language).

Two of those deserve attention for Tithe's audience specifically. The
["Align your rhythm"](https://structured.app/align-your-rythm) page describes **Cycle
Season** ("track your phases, boosting productivity during high-energy periods and
scheduling necessary rest") and the **Energy Monitor** ("plan tasks and breaks based on
your natural energy cycles"). Both are free. How energy/cycle data is entered (manual vs
HealthKit) is not documented on the pages fetched `[uncertain]`. Energy levels can
optionally display in the monthly view ([help 3561154](https://help.structured.app/en/articles/3561154)).

### 1.2 Pro tier

Per the same official article: **Structured AI** · **Calendar Import** · **Reminders
Import** · **Recurring Tasks** · **Replan** · Custom Notifications · Custom Color Palette ·
Premium Icons.

Structured AI (expanded in 4.0) can create, edit, delete, or dismiss tasks in the timeline
and inbox, with per-suggestion badges showing which action it took
([structured.app/blog/4-0](https://structured.app/blog/4-0)).

**Pricing.** Monetization evolved free → tip jar → one-time purchase → subscription
([Starter Story](https://www.starterstory.com/structured-breakdown); the shift is
acknowledged in Structured's own post ["Why Structured is moving to subscriptions"](https://structured.app/blog/subscription)).
A lifetime option was retained alongside subscriptions. Current pricing as surfaced from
help-center-derived search results: **$6.49/month, $19.99/year, $64.99 lifetime**, with
regional purchasing-power pricing and weekly plans in some Android regions
`[uncertain — figures come from search-result aggregation of help.structured.app; the
pricing article itself did not render dollar amounts when fetched]`. Historical data
points confirm the price has climbed: a top all-time review cites "$10 annually or $30
lifetime" (Apple RSS, most-helpful sample) and Starter Story cites "$3/month or $33
lifetime" from its earlier snapshot.

### 1.3 Platform parity (matters if Tithe ever ships companion surfaces)

- **Replan**: Apple only — "not available on Android and Structured Web yet" ([help 1990594](https://help.structured.app/en/articles/1990594) via search; [help 4511874](https://help.structured.app/en/articles/4511874)).
- **Weekly/monthly views**: "not available on Android yet" ([help 3561154](https://help.structured.app/en/articles/3561154)).
- **Structured AI**: unavailable on web ([help 380546](https://help.structured.app/en/articles/380546)).

### 1.4 What Structured conspicuously does NOT have

Across the official feature lists, marketing pages, and both 50-review samples, there is
**no mention of: streaks, badges, points, leaderboards, social feeds, friends/followers,
comments, likes, productivity scores, or trend/history analytics.** The strongest
"engagement" surfaces are optional notification prompts (task alerts, Replan prompts) and
the wellness-framed Energy/Cycle features. This is an observed absence from the sources
fetched, not a verified guarantee `[uncertain in the strict sense — no source says "we
have no streaks"; none of ~20 fetched pages nor 100 reviews reference any]`. This absence
is precisely why Structured is a usable donor product for Tithe: its scheduling model
works *without* the mechanics Tithe's brand law bans.

The one growth practice worth flagging: Starter Story attributes part of the 100K+
five-star wall to "strategic review prompts and pricing incentives," including scholarship
grants of Pro access that "encouraged positive reviews"
([Starter Story](https://www.starterstory.com/structured-breakdown)). Ratings volume is
partly manufactured; treat the 4.79★ as a floor of goodwill, not a pure signal.

---

## 2. Flows (actual interaction sequences)

### 2.1 Add a task

Source: [help 338050](https://help.structured.app/en/articles/338050), [help 380546](https://help.structured.app/en/articles/380546).

1. Tap the **large plus button, lower-right** — or tap **"Add Task" inside a free time
   slot** on the timeline (empty time is directly tappable).
2. Task editor opens. Type the **title**; Structured **auto-suggests an icon** from the
   title text; tap the icon to change icon and **task color**.
3. **Date** defaults to the day currently on screen; tap to change.
4. **Duration** defaults to **15 minutes**; adjust with the **Duration slider**; a
   three-dots menu opens finer control.
5. **Time** has two modes: *Standard* (pick a start; end = start + duration) and
   *Detailed* (manual start and end via "three dots in the Time section → Time Picker →
   Detailed").
6. Optional: **Alerts** ("Add Alert", set with time wheels; multiple alerts per task) ·
   **subtasks** ("Add Subtask", individually checkable) · **notes** (field below
   subtasks).
7. Tap **"Create Task"** → the block appears on the timeline.

### 2.2 Capture without scheduling (Inbox)

Source: [help 338178](https://help.structured.app/en/articles/338178).

- Inbox tasks have "no specific time or date." Created via plus button inside the Inbox
  tab (⌘⇧N on Mac/iPad; keystroke "I" on web).
- They can be **checked off directly in the inbox without ever being scheduled**, or
  dragged into the timeline.
- To schedule: tap the plus next to the task title → editor opens → set **Date and
  Time** → checkmark. The task leaves the inbox.
- Reverse direction: drag a timeline task into the inbox, use "Move to Inbox," or remove
  its date.
- Pattern the help center itself suggests: duplicate an inbox task to schedule a copy
  while keeping the original as a reusable template.
- Pro: import from Apple Reminders into the inbox.

### 2.3 Reschedule

- **Drag and drop** the block on the timeline; in cross-day contexts (e.g. Replan), drag
  the task and "hover above a date to switch days before dropping"
  ([help 4511874](https://help.structured.app/en/articles/4511874)).
- Or tap the task → editor → change date/time → **"Update Task."**
- Whole-day tools exist: **Duplicate Days** (free) copies a day's plan onto another day —
  this is Structured's template/routine mechanism alongside recurring tasks.

### 2.4 Complete

- Tap the task and toggle it done, or (inbox) drag it "down to a finished section"
  ([help 338178](https://help.structured.app/en/articles/338178)).
- Completed tasks **stay visible on the timeline**; two reviews in the recent-50 sample
  ask for auto-hide of completed tasks (Apple RSS, most-recent sample, #22, #28) — there
  is no celebratory animation-heavy state documented, and no streak credit anywhere.

### 2.5 Recover from a missed day — **Replan** (the flagship recovery flow)

Sources: [help 4526850](https://help.structured.app/en/articles/4526850),
[help 4511874](https://help.structured.app/en/articles/4511874),
[blog/replan](https://structured.app/blog/replan). Pro, Apple platforms, since v4.2.

- **Entry points:** long-press a past date → **"Replan x Tasks"**; or an optional
  **scheduled prompt** (Settings → Replan → Prompts: **Off / Morning / Evening / Specify
  Time**), with a separate toggle for notification-center alerts.
- Replan presents each unfinished task **one at a time**, with four options mapped to
  swipe directions and colored symbols:
  - **swipe up / tap ↪ (yellow) — Reschedule**
  - **swipe right / tap ✓ (green) — Check off** (it actually got done)
  - **swipe left / tap 📥 (blue) — Move to Inbox** (still matters, no date yet)
  - **swipe down / tap 🗑 (purple) — Delete** (let it go)
- Choosing Reschedule docks the task at the bottom of the screen over today's/tomorrow's
  timeline; drag it into a slot (or to all-day, or hover over another date), or tap to
  edit precisely.
- **Skip** (top-right arrow) and **undo** (top-left arrow) exist; settings control whether
  recurring and all-day tasks are included, and whether calendar events auto-complete.
- **Nothing is automatic.** Structured never silently rolls tasks forward — the user
  adjudicates every unfinished item, one decision at a time. Auto-move is a *declined or
  unshipped* feature request on their public board
  ([feedback.structured.app/p/auto-move-uncompleted-tasks](https://feedback.structured.app/p/auto-move-uncompleted-tasks)).

### 2.6 Overrun (task's time passes while incomplete)

No documented auto-behavior: the block stays where it was planned; the day simply moves
past it, and the task becomes Replan material. Users ask for more automation here —
"travel time integration and automatic task bumping" is requested verbatim in the #1
most-helpful review (Apple RSS, most-helpful sample). One recent review praises "prompts"
asking whether a task has started `[uncertain — mechanism not found in the help center;
possibly the task-start alert or the Pro "Custom Notifications" feature]`.

---

## 3. The timeline model

Sources: [help 380546](https://help.structured.app/en/articles/380546), [help 3561154](https://help.structured.app/en/articles/3561154), [blog/4-0](https://structured.app/blog/4-0), review samples.

- **A day is a single vertical ribbon** with a time axis: tasks and imported calendar
  events sit inline as blocks (icon + title + time span), in start-time order. There is
  an all-day lane, and by default the day is framed by two editable anchor tasks —
  **"Rise and Shine"** and **"Wind Down"** — so the plannable day has explicit edges.
- **Duration is a first-class property** (default 15 min), not an afterthought — blocks
  have visual height proportional to time `[uncertain: proportionality inferred from the
  visual-timeline positioning; not stated numerically anywhere fetched]`.
- **Unallocated time stays visible as gaps**, and the gaps are functional: "Add Task" is
  offered inside a free slot, and the app surfaces the minutes between tasks — an ADHD
  reviewer singles out that it "calculates minutes between tasks" as the thing that
  defeats time blindness (Apple RSS, most-recent sample, #5). Empty time is presented as
  *available*, never as a failure state.
- **Conflict/overlap is tolerated, not solved.** Overlapping blocks render stacked with
  same-width bars; clearer side-by-side rendering is a *requested* feature on the public
  board ([feedback.structured.app/p/side-by-side-visualization-for-overlapping-tasks](https://feedback.structured.app/p/side-by-side-visualization-for-overlapping-tasks)),
  and a recent reviewer asks for better overlap display (most-recent sample, #22).
  Structured does not auto-resolve conflicts, does not reflow the plan, and does not
  nag about them.
- **The plan is a record, not a solver.** Past incomplete tasks stay exactly where they
  were planned until the user processes them through Replan (§2.5). No silent rollover,
  no auto-reschedule, no decay.
- **Zoomed views (4.0+):** *Weekly* — drag/tap the "gray handle" above the daily
  schedule; days render side by side "compressed to their respective task icons";
  tapping an icon opens that task over the daily view. *Monthly* — tap the month name;
  each day shows icon dots; tapping a day jumps to it; can optionally overlay energy
  levels. Long-pressing the Timeline tab button offers all three views. Whether these
  views are Pro-gated is unclear — the official free list says "Timeline Views" but one
  dated review claims the monthly calendar was paywalled `[uncertain]`.

---

## 4. Use cases (the jobs users hire it for, their framing)

Drawn from the two 50-review samples (Apple RSS feeds, fetched 2026-08-02) and founder
interviews:

1. **Externalizing executive function for ADHD/neurodivergent brains** — the dominant
   articulated job. "Only app that works for my adhd beautiful brain"; "helps visualize
   time," manages "time blindness" (multiple reviews, both samples). Users describe the
   timeline as a prosthetic for time perception, not a productivity maximizer.
2. **Running a chaotic household** — "busy mom of 5… helping schedule everything" for a
   family of seven (most-recent sample, #2).
3. **Student life** — scheduling classes/study; students ask for scholarships because Pro
   is out of reach (most-recent #21; Starter Story confirms a scholarship program exists).
4. **Building a daily routine that sticks** — the marketing's own frame ("finally build a
   routine that sticks," iTunes description) matched by reviews about consistency;
   served by Duplicate Days + recurring tasks + the Rise/Wind-Down day frame.
5. **Merging calendar + to-do into one surface** — the founding insight (Mehlig watched
   students hand-drawing daily schedules on paper; [Starter Story](https://www.starterstory.com/structured-breakdown));
   echoed by users with "routine changes everyday" (most-recent #47).
6. **Reducing anxiety about the unplanned** — "lower[s] my stress levels from the unknown
   and unplanned" (most-recent #50).

---

## 5. Why people like it

Quantification basis: 50 most-recent US reviews (tally: 38×5★, 4×4★, 1×3★, 5×2★, 2×1★)
plus 50 most-helpful US reviews (38×5★, 9×4★, 2×3★, 1×2★). Percentages are rough shares
of reviews that articulate a reason at all.

**Stated reasons (what they say):**
- **"I can see my day" / general organization** — the modal stated reason, ~40% of the
  recent sample in some phrasing ("organized," "keeps me on track," "helped me organize my
  day").
- **ADHD/time-blindness relief** — explicitly named in ~12% of recent reviews and the #1
  most-helpful review; the single most *specific* recurring reason.
- **Aesthetics** — "not just useful but pretty," colors/icons praised (~8% recent).
  Aesthetic attachment is real retention for this app.
- **Generous free tier** — several 5★ reviews from free users ("thanks for having a free
  plan"); simultaneously the top complaint when limits are hit (see §6).
- **The inbox as pressure-free capture** — "capturing fleeting thoughts without
  scheduling pressure" (most-helpful #2).
- **Forgiving recovery** — Replan and easy drag-rescheduling: "task replanning… helps
  avoid burnout" (most-helpful #1).

**Revealed reasons (what the praise implies but rarely names):**
- **The app answers "what should I be doing *right now*?"** — the timeline's real job.
  Reviews about stress dropping and days feeling manageable are about *the present moment
  being decided in advance*, not about throughput.
- **Time made physical.** Duration-as-height plus visible gaps turns abstract time into
  something seeable — that is the entire ADHD value proposition, and no numeric stat or
  score is involved anywhere.
- **Recovery without shame.** Nothing punishes a missed block: no red, no broken streak
  (there are no streaks), no guilt copy. Replan reframes failure as four calm choices.
  Users feel this even when they can't name it — it shows up as "burnout avoidance" and
  long-tenure reviews ("used every single day for YEARS").
- **Check-off as ritual pleasure** — "dopamine rewards from checking off tasks"
  (most-helpful #2). The reward is intrinsic to the gesture; Structured adds no confetti
  economy on top of it.

---

## 6. Why people churn or complain

Same quantification basis, plus the public feedback board.

1. **The paywall, overwhelmingly — and specifically recurring tasks.** ~18% of the recent
   sample complains that core-feeling features (recurring tasks above all, plus calendar
   import) are Pro: "Simple repeating task also needs a paid version" (1★, #20); "Why pay
   to repeat?" (3★, #43); "great idea... terrible execution… $100" (1★, #46, figure is
   the reviewer's hyperbole). The subscription pivot itself needed a public justification
   post ([structured.app/blog/subscription](https://structured.app/blog/subscription)).
   Pattern to note: people *love* the product and resent the gate — the complaint is
   about where the line sits, not about value.
2. **Reliability regressions at the edges** — Mac app "horribly unresponsive" after an
   update (#12), Apple Watch sync "needs attention" (#7), notifications silently failing
   until app relaunch (#45). ~6% of recent sample; each ties to the multi-platform
   expansion.
3. **Platform parity gaps** — Android and web lag on Replan, weekly/monthly views, and AI
   (help center, §1.3). `[uncertain how much churn this drives — visible mostly as help
   center caveats, not reviews in the US iOS sample]`
4. **Missing depth features, per the public board and reviews:** due dates on inbox tasks
   (#8), auto-hide completed (#22, #28), clearer overlap rendering
   ([feedback board](https://feedback.structured.app/p/side-by-side-visualization-for-overlapping-tasks)),
   travel time between tasks, automatic bumping of overrun tasks
   ([feedback board](https://feedback.structured.app/p/auto-move-uncompleted-tasks)),
   shared schedules with other people (most-helpful #6).
5. **Manual replanning fatigue** — the flip side of "nothing is automatic": "genuinely
   takes forever to plan my day out" without Pro conveniences (2★, #31). The manual model
   that creates intentionality also creates daily labor.

---

## 7. Signals most relevant to Phase 3 (flagged, not yet resolved)

These observations set up the adoption plan; no recommendations are made here.

- **Structured's core loop needs zero banned mechanics.** Its scheduling value —
  visible time, duration-first blocks, present-moment answer, calm recovery — runs
  entirely without streaks, scores, feeds, or social pressure (§1.4). The donor material
  is largely brand-law-clean at the model level.
- **Replan is the standout adaptable mechanic**: a bounded, user-adjudicated,
  one-decision-per-item recovery ritual with an explicit "let it go" option and no
  automatic forgiveness or automatic guilt. Its entry prompt is opt-in and time-boxed
  (Morning/Evening/Specific), not an engagement hook.
- **The 15-minute default duration + tappable free slots** materially lower the cost of
  planning the next block — relevant to Tithe's "what do I protect next" moment.
- **Rise and Shine / Wind Down** give the day edges without moralizing — a day *frame*,
  not a habit tracker.
- **Cycle Season / Energy Monitor** — free, wellness-framed, cycle-aware planning aimed
  squarely at the demographic Tithe serves; the only mainstream planner feature found
  here that speaks to energy rhythm rather than throughput.
- **Cautions:** review-prompt/ratings manufacturing (§1.4) is off-limits for Tithe;
  aesthetic-customization-as-retention (icons/colors) is benign here but adjacent to
  collection mechanics; the AI planner is an upsell surface first `[uncertain — value
  judgment]`; and Structured's tolerance of overlap/conflict works for tasks but may not
  transfer to enforced focus sessions, which cannot overlap by nature.

---

## Appendix: source inventory

**Primary (fetched 2026-08-02):**
- iTunes Search API — app metadata: https://itunes.apple.com/search?term=structured+daily+planner&country=us&entity=software&limit=5
- Apple customer-reviews RSS, US, most recent (50 reviews): https://itunes.apple.com/us/rss/customerreviews/page=1/id=1499198946/sortby=mostrecent/json
- Apple customer-reviews RSS, US, most helpful (50 reviews): https://itunes.apple.com/us/rss/customerreviews/page=1/id=1499198946/sortby=mosthelpful/json
- structured.app (marketing home, feature/claims inventory): https://structured.app/
- Align your rhythm (Cycle Season, Energy Monitor): https://structured.app/align-your-rythm
- Help — Getting Started: https://help.structured.app/en/articles/380546
- Help — Create/Edit/Delete Tasks: https://help.structured.app/en/articles/338050
- Help — Inbox: https://help.structured.app/en/articles/338178
- Help — Free vs Pro: https://help.structured.app/en/articles/1897986
- Help — What is Replan: https://help.structured.app/en/articles/4526850
- Help — How to Use Replan: https://help.structured.app/en/articles/4511874
- Help — Weekly/Monthly views: https://help.structured.app/en/articles/3561154
- Blog — Structured 4.0 announcement: https://structured.app/blog/4-0
- Starter Story — founder/business breakdown: https://www.starterstory.com/structured-breakdown

**Secondary (surfaced via search, cited where used):**
- Subscription rationale post: https://structured.app/blog/subscription
- Replan blog post: https://structured.app/blog/replan
- Help — Can I Reschedule Unfinished Tasks: https://help.structured.app/en/articles/1990594
- Feedback board — auto-move request: https://feedback.structured.app/p/auto-move-uncompleted-tasks
- Feedback board — overlap rendering request: https://feedback.structured.app/p/side-by-side-visualization-for-overlapping-tasks
- Founder interviews (located, not all fetched): https://thewebappmarket.com/interview-leonard-mehlig-ceo-structured-app/ · https://www.heise.de/hintergrund/Mit-Struktur-zum-Erfolg-Wie-eine-iPhone-App-vom-Hobby-zum-Hauptberuf-wurde-7157566.html

**Inaccessible from this environment:** Reddit (fetch blocked, search-scoping failed);
YouTube walkthroughs (not viewable). Neither is paraphrased anywhere above.
