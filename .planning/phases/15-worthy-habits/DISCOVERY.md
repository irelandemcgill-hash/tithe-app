# Phase 15: Worthy Habits — Discovery

> Double Diamond framework: Diamond 1 (Discover + Define).
> Completed before revising GOAL.md.
> **Research inputs**: Tithe Market Research Reference (May 2026), NVA Brand Identity Deck '26, Brand World

---

## Diamond 1A: Discover (Divergent — Explore Broadly)

### User Context

- **Who**: A Tithe user who has just broken focus early — or a user between sessions looking at their Dashboard. Two distinct moments, two distinct emotional states. Demographically, this is primarily ages 20-44 (Millennials + older Gen Z): high screen time (6h 42min–9h daily), high awareness of the problem (69% of under-30s want to reduce), demonstrated subscription spending behavior ($276-377/month), and self-aware about their relationship with technology.

- **When (moment 1 — session break)**: The user has exited a focus session early. They've already faced the consequence screen (savings transfer, charity donation, or fitness debt). The "punishment" is done. Now what? They're holding their phone with 5-40 minutes of reclaimed time and no plan for it. This is the user who checks their phone 96 times daily (Millennials: 324 times) — the pull back to distraction is immediate and habitual.

- **When (moment 2 — between sessions)**: The user opens Tithe outside of a session. They see their Dashboard. They're not in focus mode but want to feel like they're making progress toward something. This is the 53% who want to reduce phone usage but haven't found a tool that sticks — only 52% of people who tried screen time apps found them effective.

- **Emotional state (break)**: Mix of guilt, relief, and restlessness. The consequence redirected money or created debt, but the user's *attention* is still unanchored. This is the highest-risk moment for mindless scrolling — the very behavior Tithe exists to combat. Per the brand identity, the four personas experience this differently:
  - **The Anchor** feels a misalignment between their curated life and uncontrolled attention
  - **The Optimizer** sees a gap in their system — focus broke, momentum interrupted
  - **The Selective** feels the tension between wanting less screen time and being pulled back in
  - **The Feed Native** can't tell if reopening Instagram is "work" or drift

- **Emotional state (between)**: Neutral to aspirational. Open to suggestion. Looking for a reason to feel good about using the app beyond just "blocking stuff." 49% of Americans feel addicted to their devices; 69% of Gen Z openly admit it — this is the user who knows something is off but hasn't found a tool that respects that awareness rather than lecturing about it.

- **Current behavior**: After breaking focus, most users likely default to the apps they just got unblocked from. Tithe currently has no answer for "okay, I broke focus — now what?" The consequence fires and the user is released into the wild. Between sessions, the Dashboard shows stats but no forward-looking actions. At current usage rates, Gen Z will spend 28.8 years of their lifetime on screens — and the gap between wanting to change (53%) and actually trying to (36%) proves that awareness alone doesn't convert to action.

### Research Inputs

- [x] Brand world / design principles alignment — "Your attention should always go somewhere worthy" directly implies that post-exit attention should be redirected, not just penalized
- [x] NVA Brand Identity Deck '26 — four buyer personas (Anchor, Optimizer, Selective, Feed Native), tone of voice principles, messaging pillars, activation triggers
- [x] Market research data — Tithe Market Research Reference (May 2026): behavioral baselines, intent-action gap, competitive landscape, TAM/SAM, demographic fit, WTP validation
- [x] Competitive analysis (below, grounded in market research)
- [x] Assumptions listed
- [ ] User interviews / feedback — not yet conducted (pre-launch)
- [ ] Behavioral data / analytics — not yet available (pre-launch)
- [x] Technical constraints — SwiftData SchemaV3 needed, URL scheme launching for curated apps

### Competitive Landscape

**Market context**: 17% of Americans have used a screen time limiting app; 37% of adults under 30 have tried one. Among those who used screen time apps, only 52% found them effective. The screen time reduction market is $12.87B growing 12-15% annually — the category exists, but hasn't solved the problem.

| App | Approach to Habits | What Works | What Doesn't | Market Position |
|-----|-------------------|------------|-------------|-----------------|
| **Opal** | Focus tool with "intention" prompts, no habit follow-through | $10M ARR, 4M+ users, paid-first model validates commercial viability | Asks "what do you really want?" but doesn't suggest answers. $19.99/month prices out the 18.3% willing to pay $10/month | Market leader — proves the model works but leaves the post-exit moment unserved |
| **Freedom** | Cross-device blocking, no habit layer | Multi-platform reach | Pure restriction. $3.33-$8.99/month. Treats attention as a discipline problem | Utility tool, not a behavior-change product |
| **Streaks** | 12-habit limit, icon-based, daily tracking | Simplicity. Visual completion is satisfying | No personalization. No "why" behind the habits. No connection to focus or screen time | Standalone habit tracker — no focus integration |
| **Habitica** | Gamified RPG, rewards/punishments | Engagement through play. Social accountability | Feels juvenile. Complexity overwhelms. Directly contradicts Tithe's brand voice ("no gamification, no streaks, no pressure" — NVA Brand Identity) | Wrong tone for Tithe's personas |
| **Fabulous** | Coach-led journeys, science-backed routines | Personalized onboarding. Emotional framing | Subscription fatigue. Feels like another app to check. Convincing/motivational tone violates "no pressure and pushing" | Too prescriptive for The Anchor and The Optimizer |
| **One Sec / ScreenZen** | Moment-of-impulse intervention (free/freemium) | Friction at point of distraction | No follow-through after intervention. Ask the question but don't answer it | Intervention without redirection |

**Key insight from competitive analysis**: No focus app currently bridges the gap between "you broke focus" and "here's something worthy to do instead." The market research confirms: existing categories treat attention as either a discipline problem (blocking apps), an awareness problem (trackers), or a gamification problem (streaks/rewards). Tithe's category is *economic redirect* — and Worthy Habits extends that from financial redirect to attentional redirect. The positioning angle from market research applies directly: "Blocking apps treat the symptom. Tracking apps create awareness. Neither change the underlying economic incentive."

### Key Assumptions

| # | Assumption | Confidence | How to Validate | Market Research Support |
|---|-----------|------------|-----------------|----------------------|
| 1 | Users want guidance on what to do after breaking focus, not just punishment | High | Post-launch: track whether habit suggestions reduce re-engagement with blocked apps | 53% want to reduce usage but average screen time hasn't dropped — the intent-action gap proves current tools aren't converting desire into behavior. Habits bridge the gap. |
| 2 | A personalized quiz produces better habit engagement than a generic list | Medium | Compare completion rates: quiz-personalized vs. manually-chosen habits | Four distinct personas (Anchor, Optimizer, Selective, Feed Native) have different activation triggers and motivations — generic habits won't resonate across all four. |
| 3 | 7 categories is the right granularity — not too many, not too few | Medium | Monitor which categories have <10% adoption; consider merging or removing | — |
| 4 | Daily streak tracking motivates continued use | Low | Could also create guilt/abandonment. Monitor 7-day and 30-day retention of habit users vs. non-habit users | NVA Brand Identity explicitly warns against gamification for The Anchor ("no gamification, no streaks, no pressure") and The Selective responds to "absence of pressure." Streaks risk contradicting brand voice. Confidence downgraded from Medium. |
| 5 | Users will complete habits *outside* the app (URL scheme to other apps) | Low | This is the biggest unknown. Users may not want Tithe directing them to other apps | The Feed Native's activation trigger is "I opened this for work... why am I scrolling?" — sending them to another app risks recreating the drift problem. |
| 6 | The quiz should live in onboarding | Medium | Could overwhelm an already-long flow (15 screens). Consider Settings-only entry initially | — |
| 7 | Worthy Habits appeals equally to all four personas | Medium | Track habit adoption rate by persona signals (if identifiable through quiz responses) | The Optimizer wants measurable performance gains from habits. The Anchor wants habits that feel like a natural extension of their standards. The Selective wants habits that make stepping away feel like gaining something. The Feed Native wants habits that create clear boundaries. Different value propositions per persona. |

### Insights

1. **The post-exit moment is Tithe's biggest unserved opportunity.** The consequence redirects money/effort, but the user's *attention* remains unanchored. Market data confirms: 53% of Americans want to reduce phone usage, but average screen time hasn't dropped. Desire is climbing faster than execution. Tithe's consequence addresses the financial side of the intent-action gap; habits address the behavioral side. Both are needed to close the loop.

2. **"Worthy" is the brand differentiator, not "productive."** Competitors frame habits as productivity optimization. Tithe should frame them as values alignment — "things that matter to you" not "things that make you more efficient." The NVA Brand Identity reinforces this: Pillar No. 4 is "You decide what your time is for." The quiz should feel like the user defining what their time is for, not configuring a productivity tool. The Anchor is drawn to intention and curation; the Optimizer will adopt for performance; the Selective wants to feel like they're choosing, not being managed.

3. **The quiz is a values exercise, not a feature selection.** The onboarding quiz shouldn't feel like configuring an app. It should feel like a moment of self-reflection: "What matters to you? Where does stress come from? What pace feels right?" Per brand voice: "We do not convince... we let people decide by providing enough facts and information." The quiz gives structure to something the user already knows — Messaging Pillar No. 3: "Tithe speaks to those who already understand."

4. **Habit streaks likely contradict the brand identity.** The NVA Brand Identity is explicit: The Anchor expects "no gamification, no streaks, no pressure." The Selective's activation trigger is "absence of pressure — nothing is pushing them to act, which is exactly why they trust it." The brand tone says "no pressure and pushing." If missing a habit streak feels punishing, it contradicts both the brand voice and Tithe's core philosophy that "neither option is punishment." Consider: completion as quiet acknowledgment, not streak celebration. Show "days active" not "streak count." No shame on missed days — "Pick up where you left off."

5. **The active session integration is the most novel part.** No competitor suggests specific actions during a focus break. This is where Tithe's "Do something worthy" prompt could create a genuinely new behavior pattern. Market research confirms the white space: existing categories are blocking (Opal, Freedom), awareness (Apple Screen Time), or gamified focus (Forest) — none redirect attention to a worthy alternative in the post-exit moment.

6. **Each persona needs a different entry point to habits.** The Anchor is drawn to habits that feel curated and intentional — "this is how I live." The Optimizer wants habits framed as the missing layer in their system. The Selective needs habits to feel like gaining something back, not adding another obligation. The Feed Native needs habits that create a clear boundary between "work" and "drift." The quiz can serve as persona-signal detection: responses reveal which framing will resonate, informing how habits are presented (not just which habits are suggested).

7. **The market validates willingness to pay for this category.** 18.3% of smartphone users pay up to $10/month for app subscriptions. Tithe at $9.99/month sits below median app subscription pricing ($17.53) and below Opal ($19.99/month). The question isn't whether users will pay for focus tools — Opal's $10M ARR proves they will. The question is whether Worthy Habits increases retention and perceived value enough to justify the subscription. Habits could be the feature that converts free-trial users to paid: "your habits are personalized and tracked" as a premium value prop.

---

## Diamond 1B: Define (Convergent — Focus the Problem)

### Problem Statement

When a Tithe user breaks focus early, they have redirected value (money/effort) but not attention — leaving them likely to return to the 5+ hours of daily phone usage that 53% of Americans already want to reduce but can't. They need a curated, personalized set of small actions tied to their actual values, surfaced at the right moment, so that every exit from focus leads somewhere worthy — closing the intent-action gap that the entire screen time reduction market ($12.87B) has failed to solve.

### What This Is NOT

- Not a full habit-tracking app (we're not competing with Streaks or Habitica)
- Not a coach or therapist (no prescriptive wellness programs — violates "no convincing" brand principle)
- Not productivity optimization ("drink water" and "review your goals" are not Tithe habits — see Insight #2)
- Not a social feature (habits are private, not shared with friends)
- Not required — users who don't want habits should never feel pressured ("no pressure and pushing" — NVA Brand Identity)
- Not gamified — no points, badges, levels, or competitive mechanics (contradicts The Anchor persona)

### Success Metrics

| Metric | Target | How Measured | Market Benchmark |
|--------|--------|-------------|-----------------|
| Quiz completion rate | >70% of users who start it | SwiftData: quiz started vs. completed | — |
| Daily habit completion | Average 2+ habits/day among active habit users | SwiftData: daily completion count | — |
| Post-exit habit engagement | >30% of early exits lead to a habit completion within 10 min | Timestamp comparison: exit time vs. habit completion time | Only 52% of screen time app users found existing tools effective — 30% post-exit engagement would outperform the category |
| 7-day habit retention | >50% of habit users still completing habits after 7 days | SwiftData: last habit completion date | 36% of people who want to reduce screen time have actually tried — sustained engagement above baseline is the bar |
| Category diversity | Users engage with 2+ categories | SwiftData: distinct categories with completions | — |
| Subscription conversion lift | Habit users convert to paid at higher rate than non-habit users | Compare trial→paid conversion rates | Opal achieved $10M ARR (~40-50K paying users) with pure blocking — habits as premium differentiator could improve conversion |

### User Stories

1. As a user who just broke focus, I want to see 2-3 suggested worthy actions so that my reclaimed time goes somewhere meaningful instead of back to Instagram. *(Addresses: The Selective's desire to "gain something back"; The Feed Native's need for clear boundaries)*

2. As a user between sessions, I want to see today's habit progress on my Dashboard so that I feel a sense of forward motion even when I'm not in a focus session. *(Addresses: The Optimizer's need for measurable progress; The Anchor's desire for intentional living)*

3. As a new user, I want to tell the app what matters to me so that the habits it suggests actually resonate with my life — not generic wellness advice. *(Addresses: Messaging Pillar No. 3 — "speaks to those who already understand"; all four personas arrive at Tithe through different paths)*

4. As a user who missed a day, I want the app to acknowledge my return without judgment so that I don't feel punished for being human. *(Addresses: brand principle "neither option is punishment"; The Anchor's expectation of "no pressure"; The Selective's "absence of pressure" trigger)*

### Brand Alignment Check

- **"Your attention should always go somewhere worthy"** — This feature is the literal embodiment. After consequence redirects value, habits redirect attention. The loop closes. Per Messaging Pillar No. 2: "You stay, it holds. You leave, it moves." Habits are where attention moves to.

- **Higher Self voice** — Habit suggestions should feel like a calm nudge from your better self, not a nagging notification. "You have 20 minutes. Here's something worthy." Not "You haven't completed your habits today!" Per brand voice: "Keep it simple. Say things in a way that's easy to understand." And: "Write like a person, not a brand."

- **Neither option is punishment** — Critical: missing a habit must never feel punishing. The brand identity is explicit across all personas: The Anchor expects "no gamification, no streaks, no pressure." The Selective is activated by "absence of pressure." Tone of voice: "No pressure and pushing." The copy should frame missed days as neutral: "Pick up where you left off" not "You broke your streak."

- **Persona alignment** — Worthy Habits must resonate across all four personas without defaulting to Optimizer language (which would alienate The Anchor and The Selective). The quiz provides the differentiation layer: same feature, different framing per persona signal.

- **"Not for everyone"** — Brand tone principle: "The tone should resonate naturally with people who already understand the value of their attention." Habits shouldn't explain *why* attention matters — the user already knows. Habits should answer *where* attention should go.

---

## Diamond 1 → Diamond 2 Handoff

### Refined Feature Brief

Worthy Habits gives users a personalized set of small, values-aligned daily actions that surface at the moment they need them most — after breaking focus. A brief onboarding quiz identifies what matters to each user (functioning as a values exercise, not feature configuration), then the app curates habits from seven life categories. Progress shows on the Dashboard as quiet acknowledgment, not streak pressure. During active sessions, a "Do something worthy" prompt suggests relevant habits when the user considers exiting. The feature closes Tithe's core loop — attention always goes somewhere worthy, even when focus breaks — and addresses the intent-action gap that the $12.87B screen time reduction market has identified but not solved.

### Open Questions for Development

1. **Quiz placement**: Should the quiz live inside onboarding (Screen 14.5?) or be Settings-only initially? The onboarding flow is already 15 screens. Adding 4 more could cause drop-off. Consider: surface a simplified 2-question version in onboarding, full quiz in Settings.

2. **URL scheme app launching**: Is launching third-party apps from habit suggestions genuinely useful, or is it a distraction from the moment? The Feed Native persona's core tension — "I opened this for work... why am I scrolling?" — suggests that sending users to other apps risks recreating the drift problem. Consider starting without this and adding it if users request it.

3. **Streak tone**: The brand identity is explicit about no gamification and no pressure. How do we show progress without streaks? Options: "days active this week" (count, not streak), completed habits as a quiet tally, no penalty framing for missed days. Design the progress UI to test this in QA.

4. **Habit density**: Is 6-10 habits the right number from the quiz? Too many feels overwhelming (contradicts "keep it simple" brand voice). Too few feels limiting. Consider starting with 4-6 and letting users add more.

5. **Persona-differentiated presentation**: Should habit suggestions be presented differently based on quiz-detected persona signals? The Optimizer wants "this improves your output." The Anchor wants "this aligns with how you live." The Selective wants "here's something worth your time." Same habits, different copy. Adds complexity but could significantly improve engagement.

### Go / No-Go

- [x] Problem validated — the post-exit attention gap is real and unserved; market data confirms 53% want to reduce but only 36% have tried, and only 52% of those found tools effective
- [x] Aligned with brand philosophy — habits are the attention side of the consequence coin; directly embodies "your attention should always go somewhere worthy" and Pillar No. 2 ("you stay, it holds; you leave, it moves")
- [x] Scope is achievable within current architecture — SwiftData V3, no new backend needed
- [x] Success metrics defined and measurable
- [x] Market validates category — $12.87B market, 12-15% CAGR, Opal's $10M ARR proves commercial model

**Decision**: Proceed to GOAL.md revision

---

### GOAL.md Revisions Recommended (from Discovery)

Based on this Discovery and grounding in market research + brand identity, the current GOAL.md should be updated to reflect:

1. **Reframe the quiz**: It's a values exercise, not feature configuration. Copy and UI should reflect introspection, not setup. Per Messaging Pillar No. 3: "Tithe speaks to those who already understand." The quiz puts structure around something the user already knows.

2. **Remove or fundamentally redesign streaks**: The brand identity explicitly warns against gamification across multiple personas. Success criteria #4 mentions "streaks reset if a day is missed" — this directly contradicts "no pressure and pushing" and "absence of pressure" activation triggers. Replace with: quiet progress indicators (days active, total completions) with no penalty framing.

3. **Deprioritize URL scheme launching**: Move from core requirement to stretch goal. The Feed Native persona's core tension makes app-launching risky — it recreates the drift problem. Start with in-app habit completion; add app launching only if validated post-launch.

4. **Consider quiz placement**: Add a note that quiz placement (onboarding vs. Settings-only) should be tested before committing to onboarding integration. Current 15-screen flow is already long.

5. **Add success metrics with market benchmarks**: The current GOAL.md has success criteria but no measurable targets. Add the metrics from this Discovery, including the subscription conversion lift metric — habits as premium differentiator.

6. **Add persona-awareness to habit presentation**: The four personas have different activation triggers and motivations. Even if V1 doesn't differentiate copy per persona, the GOAL should acknowledge that habit framing matters as much as habit selection.

7. **Ground the "why now" in market data**: The intent-action gap is widening — desire to reduce screen time up 33% in two years, but actual reduction attempts are flat. Tithe's Worthy Habits enters a $12.87B market where 52% of existing users find current tools ineffective. The timing is validated.

---

*Discovery completed 2026-05-14. Framework: Double Diamond, Diamond 1.*
*Research inputs: Tithe Market Research Reference (May 2026), NVA Brand Identity Deck '26, Brand World.*
