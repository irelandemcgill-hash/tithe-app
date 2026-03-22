# Feature Landscape

**Domain:** iOS Focus / App Blocking with financial consequences
**Researched:** 2026-03-22
**Apps surveyed:** Forest, Opal, One Sec, ScreenZen, Freedom, Focus Lock, FocusBubble, FocuTime, BUSY, Lock In

---

## Table Stakes

Features users expect. Missing = product feels incomplete or untrustworthy.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Real app blocking | Core promise of any focus tool — users leave if blocking can be bypassed | High | Requires Family Controls entitlement. Currently blocked (active item). Non-negotiable for launch. |
| Session timer with visual indicator | Users need to see how much time remains. All competitors have a countdown ring or progress bar. | Low | Already exists as countdown ring in DashboardView. Needs live session data wired in. |
| Saved session preferences | Users expect their blocked apps and duration to persist between sessions | Low | Currently in "Active" scope (Screen6 persistence). Absence breaks every repeat use. |
| Session history (streaks, totals) | Users expect to see their progress over time. Missing history = no retention signal | Low-Med | Exists as mock stats. Needs real persistence. |
| Consequence enforcement on early exit | The core differentiator *is* the consequence — but consequence must actually fire | High | Requires Family Controls + Plaid/Every.org/HealthKit chain to be wired end-to-end. |
| Notifications | Session start, session end, re-engagement reminders | Low | Already exists. Local notifications implemented. |
| Blocking cannot be trivially bypassed | Users specifically choose focus apps over iOS Screen Time because they want something harder to cheat | Med | Deep Focus / Locked Mode equivalents. Design decision: how strict is early exit? |
| Quick session start | Users expect to start a focus session in one or two taps from the main screen | Low | Current dashboard has the ring timer. Start flow needs to be frictionless. |

---

## Differentiators

Features that set a product apart. Not universally expected, but create competitive advantage when well-executed.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| Financial / physical consequence for early exit | No other focus app does this. Tithe's core identity. | High | End-to-end consequence loop (Plaid transfer, Every.org donation, HealthKit commitment) is the entire product thesis. |
| Heritage luxury aesthetic | Competitors feel clinical (Opal) or playful (Forest). Tithe's private-club tone is a real gap. | Low | Already designed. Needs consistent execution in shield UI and session screens. |
| Tithe method choice (savings / charity / fitness) | Different emotional weight for different users. Charity path has no direct competitor. | Med | Three methods are already implemented at the onboarding level. |
| Session presets (saved configurations) | Power users want one-tap start with their preferred apps and duration | Low-Med | Forest and FocusBubble do this well. "Work," "Deep Focus," "Writing" presets — stored locally. |
| Ambient focus sounds | Forest, Freedom, and FocusPledge all offer this. Differentiator from clinical tools. | Low | Audio files + simple player. Could be on-brand (library ambiance, fireplace, quiet club). |
| Weekly progress summary | Opal and Freedom surface usage analytics. Users want to see their focus investment compound. | Med | The weekly activity chart already exists on dashboard. Needs real data backing it. |
| Apple Watch integration | Most serious focus apps have it. Allows session monitoring without phone interaction. | Med | SwiftUI + watchOS target required. High effort but high perceived quality. |
| Live Activity / Dynamic Island | Competitors use this for session progress always visible on Lock Screen | Med | Requires ActivityKit. Medium effort, strong UX signal of quality app. |
| Tithe history (consequence ledger) | A log of what was donated, saved, or earned — makes the consequence feel real and cumulative | Med | Unique to Tithe. A ledger of "You've donated $47 to clean water" compounds the emotional investment. |

---

## Anti-Features

Features to explicitly NOT build for this milestone.

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| Social / friends mode | Forest and Opal both offer this. Tithe is a private, individual commitment tool. Social accountability contradicts the "private club" ethos. | Keep it personal. The consequence to self or charity is the accountability mechanism. |
| Leaderboards and public streaks | Creates a different kind of addiction. Freedom explicitly avoids this by design principle. | Internal streak visible to user only. |
| Gamification points / badges / rewards | Forest's tree gamification works because it ties to the timer metaphor. Arbitrary badges feel cheap against Tithe's luxury aesthetic. | Use financial consequence framing — "You've protected $240 of future earnings" is more on-brand than a badge. |
| AI insights / productivity analysis | Lock In and Rize do this. Tithe is not an analytics product. | Show totals and streaks. Reserve AI analysis for a post-v1 consideration. |
| Cross-device / desktop blocking | Freedom, One Sec and Opal extend to Mac and browser. Tithe is iPhone-only by explicit constraint. | iPhone only for v1. Document as future scope. |
| App-delay / friction-before-opening mechanic | One Sec and ScreenZen specialize in this pattern. Tithe's model is a session-based hard block, not friction-before-access. | Do not dilute with soft interventions. The consequence model requires commitment, not a one-second pause. |
| Website blocking | Freedom and Opal block sites. Tithe focuses on app blocking via Family Controls. Adding website blocking is significant scope. | App blocking only for v1. |
| Subscription paywall | Explicitly out of scope per PROJECT.md. Creates friction for adoption. | Free for v1. Monetization later. |
| Scheduling / recurring sessions | Opal, Freedom and others automate this. It is a real user expectation but requires significant UX and data modelling. | Manual session start only for v1. Schedule as v2 feature. |

---

## Feature Dependencies

```
Session persistence (Screen6 prefs) → Quick session start (one-tap reuse)
Real session data persistence → Session history / stats display
Family Controls entitlement → App blocking (the core product feature)
App blocking → Consequence enforcement on early exit
Consequence enforcement → End-to-end tithe loop (Plaid/Every.org/HealthKit)
End-to-end tithe loop → Tithe history ledger (consequence ledger)
Real session data → Weekly summary chart (existing chart, needs real backing data)

Session presets → Quick session start
Live Activity → Lock Screen session progress
Apple Watch target → Watch session monitoring
```

---

## MVP Recommendation

The current "Active" scope in PROJECT.md is correct. For this milestone, prioritize in order:

**Must ship (blocking everything else):**
1. Session data persistence — streak, total sessions, focus hours stored in persistent layer (not mock)
2. Screen6 session preferences persistence — blocked apps and duration survive relaunch
3. End-to-end blocking loop — start session, block apps, timer runs, consequence fires on early exit
4. Shield UI with brand styling — users see Tithe identity during the blocked state, not a generic screen

**High value, lower risk:**
5. Session presets — save named configurations for one-tap reuse. Low complexity, high daily-use friction reduction.
6. Tithe history ledger — a log of past consequences. Creates the emotional "investment" feeling that makes Tithe sticky.
7. Live Activity / Dynamic Island — session progress on Lock Screen. Signals quality; all serious competitors have it.

**Defer:**
- Apple Watch target — high effort, not blocking, reasonable v2 feature
- Ambient focus sounds — nice, not core to the consequence model
- Scheduled / recurring sessions — meaningful UX work, can wait for post-launch feedback
- Website blocking — out of scope for iOS app-blocking approach

---

## Confidence Assessment

| Area | Confidence | Basis |
|------|------------|-------|
| Competitor feature inventory (Forest, Opal, One Sec, ScreenZen, Freedom) | HIGH | Official app pages, App Store listings, 2025 reviews |
| User expectations / table stakes | HIGH | Multiple review roundups, App Store reviews, community threads |
| Anti-features rationale | MEDIUM | Freedom's published design philosophy + Tithe's explicit brand constraints |
| Feature complexity estimates | MEDIUM | Based on SwiftUI/iOS framework knowledge and existing codebase context |
| Scheduling / recurring session scope | MEDIUM | Feature prevalence in competitors is confirmed; effort estimate is an approximation |

---

## Sources

- [Forest App — Official Site](https://www.forestapp.cc/)
- [Forest App Review — Nerdynav 2025](https://nerdynav.com/forest-vs-flora-pomodoro/)
- [Opal — Official Site](https://www.opal.so/)
- [Opal App Review — Mindsight 2025](https://mindsightnow.com/blogs/mindful-matters/opal-app-review)
- [One Sec — Official Site](https://one-sec.app/)
- [ScreenZen — Official Site](https://screenzen.co/)
- [ScreenZen Review — Diary of the Mind](https://diaryofthemind.com/screenzen-review-everything-you-need-to-know/)
- [Freedom for iOS Features](https://freedom.to/freedom-for-ios)
- [Freedom Features Page](https://freedom.to/features)
- [Best Focus Apps for iPhone 2025 — Refocus](https://www.refocusapp.co/articles/best-focus-apps-for-iphone)
- [10 Focus Apps That Actually Work 2025 — Frogged](https://getfrogged.app/blog/best-focus-apps/)
- [Focus Lock App Store](https://apps.apple.com/us/app/focus-lock-hide-apps-to-focus/id1494966346)
- [FocusBubble App Store](https://apps.apple.com/us/app/focusbubble-app-blocker/id6742646493)
- [Most-Wanted iOS App Blocker Features — Ask MetaFilter](https://ask.metafilter.com/383315/Looking-for-an-app-that-will-block-distracting-apps-for-ios)
