# TITHE — UI FLOW & PRODUCT DESIGN SPECIFICATION

> **Provenance:** Founder-authored 2026-08-11, built on the build-28 flow spec.
> **Authority:** This is the design source of truth. Where it conflicts with
> shipped copy, prior comments, or earlier rulings, THIS DOCUMENT WINS — the
> deltas against build 28 are registered in
> `SPEC-DELTA-REGISTER-2026-08-11.md` and tracked as implementation work.
> Reflects build 28 (August 2026) plus the approved Dashboard redesign
> direction. iPhone-first with Apple Watch, widget, Live Activity, and
> Screen Time shield companions.

---

# 1. What Tithe Is

## Thesis
Your attention has inherent value, and that value is normally extracted from you by your screens.
Tithe lets a member take that power back by deliberately redirecting the value of their attention somewhere they chose in advance:

**Future** — Their finances
**Fitness** — Their physical goals
**Philanthropy** — A cause they care about

The three paths are peers. None represents a better, more serious, or more valuable use of attention than another.

## The mechanic
A member shields distracting apps for a timed session.
If the full session runs, the time was theirs.
If the member exits early, the tithe they committed is redirected:

**Future** — The member transfers real money into their own savings.
**Fitness** — A real movement goal must be completed or the remaining requirement carries forward.
**Philanthropy** — Real money is donated to a charity.

Tithe does not keep the member's money.

---

# 2. Product Laws

These rules apply to every surface.

## 2.1 The three paths are peers
Whenever all three paths appear, they are always ordered:

**Future → Fitness → Philanthropy**

Do not reorder them based on usage, value, popularity, or visual composition when they appear together as the three product paths.
No path should frame its consequence as punishment.

## 2.2 The voice law
**Acknowledge the act. Never judge the person.**
Let the accumulating record carry the emotional weight instead of congratulatory or corrective language.

Tithe notices. It does not cheer. It does not scold.

For example:

**Preferred**
> 7,000 of 10,000 steps delivered.

**Not**
> You only completed 7,000 steps.

Partial progress remains delivered value.
Every session terminal receives the same quiet audio and haptic cue. Completion is not celebrated more strongly than a carried obligation.

## 2.3 Honest numbers only
No number appears unless Tithe can truthfully compute it from available data.

Never fabricate:
* standards
* averages
* savings
* lifetime figures
* monthly figures
* behavioral conclusions
* zero-value destinations

If the member has never chosen Philanthropy, do not render:
> $0 Philanthropy

Absence is preferable to false completeness.

---

# 3. Core Vocabulary

Use terminology consistently across product, notifications, companion surfaces, and support copy.

| Concept                      | Product language                                |
| ---------------------------- | ----------------------------------------------- |
| User                         | **Member**                                      |
| Committed money or movement  | **Tithe**                                       |
| Timed protected period       | **Session** or **window**, depending on surface |
| Apps made inaccessible       | **Shielded**                                    |
| Completed or protected time  | **Reclaimed**                                   |
| Remaining Fitness obligation | **Carried**                                     |
| Fulfilled obligation         | **Settled**                                     |
| Financial path               | **Future**                                      |
| Movement path                | **Fitness**                                     |
| Charitable path              | **Philanthropy**                                |

### Language to avoid
Avoid language built around:
* failure
* winning
* losing
* punishment
* fines
* streak preservation
* discipline scores
* guilt
* "owed" on the Fitness path

## Reclaimed
**Reclaimed** is the canonical language for time already returned to the member.

Example:
> **1h 13m**
> reclaimed

This remains true even if a two-hour session ended after 1h 13m.
Tithe does not erase delivered value because the full window was not completed.

## Carried
**Carried** means an obligation remains open and moves forward.

Example:
> **1,500 steps a day**
> 2 days remaining
> Carried

## Settled
**Settled** means an obligation has been fulfilled.
Settled states should visually recede rather than become celebratory achievements.

Think:
> a closed chapter

not:
> a win

---

# 4. Core Product Loop

```text
Choose apps and duration
        ↓
      BEGIN
        ↓
Apps shielded and clock begins
        ↓
      ┌──────────────────────┐
      │                      │
Clock completes        Member exits early
      │                      │
      ↓                      ↓
Session recorded      Confirm early exit
      │                      │
      ↓                 ┌────┼────┐
Time reclaimed         │     │    │
                       ↓     ↓    ↓
                    Future Fitness Philanthropy
```

## Future
Member moves their committed amount between their own accounts.
They return to Tithe, enter the amount from memory, deliberately attest, and regain access.
Tithe verifies the transfer after the fact through Plaid transaction data.

## Fitness
At early exit, the member sees their live progress.
They choose between:

**Move to unlock now**
or
**Carry the gap forward**

If they choose movement now, apps remain shielded until the full requirement is met.
If they carry, only the remaining gap carries.

## Philanthropy
The committed amount is shown.
The member completes the donation through Every.org.
They return to Tithe through the deep link.
Apps unlock.
The obligation enters the Ledger and settles accordingly.

---

# 5. App Skeleton

Tithe is a sequence of full-screen gates before the member reaches the tab bar.

## Gate 0 — Store Unavailable
Shown when the local database cannot open. This blocks everything.

Reason: a session can create a real consequence. Tithe must never allow a commitment to run if it cannot reliably record what happened.

The UI should communicate the seriousness plainly without technical overload.

## Gate 1 — Onboarding
Shown on first run and after account deletion. See Section 7.

## Gate 2 — Authentication
Current implementation: **Sign in with Apple**

Email and password authentication may appear in design explorations but should be clearly identified as proposed rather than shipped.

## Gate 3 — Subscription
Trial / subscription gate.

## Gate 4 — App Proper
Five primary tabs. Recommended design labels:

**Home** · **Schedule** · **Clarity** · **Community** · **Settings**

Internally, Home corresponds to the current Dashboard.

## Reauthorization Gate
Full-screen and undismissable whenever required Screen Time access is lost.

The recovery state changes according to cause:
* permission declined
* restricted device
* Apple Account issue
* unknown authorization state

The screen should explain what is happening and provide the appropriate next action.

## Founding Member Acknowledgment
Full-screen, shown once for the early cohort. This is a sanctioned warmer brand moment.

---

# 6. Permission System

Every permission requires both an intentional priming screen and an honest denial/recovery state where applicable.

## Screen Time / Family Controls

### Purpose
Core shielding mechanic. Without it, Tithe cannot perform its central function.

### If unavailable
App is gated. Copy should explain exactly what is missing and what to do.

The current product concept includes language around:
> Without access, there's nothing to hold.

Because "hold" is no longer preferred product language, redesign this before launch.

Recommended direction:
> **Tithe needs Screen Time access to protect your window.**

Actions vary by cause:
**Open Settings** · **Try again**

Any "continue without blocking" capability should only appear if the product truly supports a meaningful non-shielded mode.

## HealthKit

### Purpose
Fitness verification.

### Product law
A Fitness tithe must never arm when Tithe cannot observe the required Health data.
A member cannot be placed behind a movement requirement the product cannot verify.

### If unavailable
Fitness cannot be selected for an armed session.

Future Settings design should expose:
* Connected
* Denied
* Never asked
* What Tithe reads
* Why Tithe reads it
* Settings recovery action

## Notifications

### Purpose
Session-related events and reminders.

### If unavailable
Product degrades quietly. Notifications are not foundational enough to gate the app.

## Calendar

### Purpose
Scheduled and meeting-aware sessions.

### If unavailable
Calendar-based automation is disabled. Settings must show the connection state truthfully.

## Plaid / Bank Connection

### Purpose
Future verification. Tithe observes transaction-level data required to verify member-initiated transfers. Tithe does not move the money.

### If unavailable
Future setup cannot complete.

---

# 7. Onboarding

Approximately 14 primary screens with several supporting steps.

The purpose is to:
**Establish thesis → explain mechanic → let member choose → configure tithe → obtain contextual permissions → convert**

## Sequence

### 1. Thesis
Establish the attention-value argument.

### 2. Problem
Show extraction framing.

### 3. Sign in
Currently Apple-only.

### 4. Tagline
Bridge from thesis into product.

### 5. Intent
What does the member want back?

### 5B. How It Works
Explain the mechanic in three steps.
Whenever all paths are shown: **Future → Fitness → Philanthropy**

### 6. Redirect
The central choice. Three peer cards.

**Future**
> Your attention goes somewhere it compounds.

**Fitness**
> Your attention goes into the body you're building.

**Philanthropy**
> Your attention goes somewhere that outlasts the moment.

These lines establish the tonal register for the rest of the product.

### 6B. Path Made Concrete
Show what the selected mechanism actually means.

### 6C. The Deal
Make the commitment explicit before permissions or money configuration.

### 7. Screen Time Priming
Explain why access is needed. Then trigger Apple's permission surface.

### 8. App Selection
Apple native Family Activity picker.

### 9. Amount
> What's it worth?

Current allowed range: $10–$200 (cap raised from $100 by founder ruling F2a,
2026-08-13; `TitheAmountPolicy` is the single authority — read the bounds from
it, never write either number as a literal).

### 9B. Link Accounts
Future only. Plaid linking.

### 10. HealthKit Priming
Fitness only.

### 11. Fitness Configuration
Supported goal types:
* steps
* active calories
* exercise minutes
* logged workouts

Current floors:
**8,000 steps** · **350 active calories** · **30 exercise minutes** · **1 workout**

### 12. Notification Priming
Contextual explanation before system prompt.

### 13. Paywall
Trial start.

### 14. Completion
The one sanctioned celebratory onboarding moment. Ends at the tab bar.

## Onboarding law
Before onboarding is complete, the member has agreed to no stake.

Therefore:
* Watch cannot begin a valid session
* Calendar cannot begin a valid session
* stale data cannot imply an existing commitment
* session artifacts should not appear

---

# 8. Tab 1 — Home

## Purpose
Home is the **reflective and operational heart of Tithe**.

It answers:
**What matters now?**
**What has my attention returned to me?**
**Is anything still open?**

It is both:
* the doorway into a new session
* the highest-level reflection of accumulated value

It should not become a table of contents for every feature.

## Home design principle
Surface something when it is:

**Operational now**
or
**Material accumulated value**
or
**One genuinely useful insight**

Everything else has another home in the app.

## 8.1 Home Information Architecture

The conceptual hierarchy is:

### NOW
What can or must I do?

### RECORD
What has my attention produced?

### CONTEXT
What is worth understanding?

These headings are **not intended as visible UI labels**. They define information priority.

## 8.2 Global Home UI Rules

### Minimal copy
Every line should perform at least one of four jobs:
* communicate state
* enable action
* explain terms
* show value

If the user would understand the component equally well without the line, remove it.

### Visual structure before punctuation
Use:
* typography hierarchy
* spacing
* widget boundaries
* surface changes
* alignment

to communicate relationships. Do not compress metadata into punctuation-heavy strings.

#### Hard rule
Do not use the middle-dot separator symbol anywhere in Tithe UI.

### Eyebrows
Do not add an eyebrow by default. Use one only when it communicates a state that cannot otherwise be inferred.

Useful:
> TRANSFER PENDING

Unnecessary:
> SHIELD ACTIVE

when the screen already says:
> Your morning is protected until 11.

### Empty sections
Empty modules disappear unless the empty state itself teaches or enables something useful.
Never populate Home with zeroes to preserve visual symmetry.

## 8.3 Default Home — No Active Session

The top of Home serves as the primary entry into Session Setup.

Recommended structure:

**Your time is still yours.**
Set a window for what you want to keep.
**Set the terms**

The CTA opens Session Setup.

The Schedule tab already exists in persistent navigation, so a redundant "View schedule" link is not required unless usage data shows a real need.

## 8.4 Upcoming Scheduled Session

Do not reserve a permanent "Next Session" module on every Home screen.
Surface an upcoming session contextually when it is sufficiently relevant.

Example:

**Deep Work**
2:00–4:00 PM

A compact terms component may show:

**14 apps** shielded
**$25** Future if ended early

Action: **View terms**

If the session is imminent, timing becomes more prominent.

## 8.5 Active Session

An active session outranks reflective dashboard information.
The interface should become calmer rather than more engaging.

Example:

**Your morning is protected until 11.**
**1h 42m** remaining

Terms component:
**14 apps** shielded
**$25** Future if ended early

Secondary action: **View terms**

No prominent Home CTA. The member has already made the decision. Tithe should not create another reason to remain in the app.

## 8.6 Unsettled Standing

Home must distinguish:

**There is nothing open**
from:
**Tithe cannot currently determine whether something is open**

These are not equivalent states.

### Nothing outstanding
Do not render a permanent reassurance widget. Silence is enough.

### Ledger unreadable
Render an explicit state:

**We can't read your tithe history right now.**

Provide recovery where available. Never present missing data as an empty ledger.

## 8.7 Carried Fitness Obligation

A carried requirement is operationally relevant and appears before reflective statistics.

Recommended compact component:

**1,500 steps a day**
2 days remaining
**Carried**

The component should be calm. Do not render it as:
* red debt
* an overdue bill
* an alert badge
* failure

Carried is a state, not a judgment.

## 8.8 Unsettled Future Obligation

If a member must complete a transfer, that becomes the primary Home action.

Example:

**$25**
ready for Future
Complete the transfer you set.
**Complete transfer**

Associated value may appear beneath:

**1h 13m**
reclaimed from that session

The outstanding action outranks the accumulated dashboard record.

## 8.9 Transfer Pending

This is one of the cases where a status label earns its space.

**TRANSFER PENDING**
**$25**
on its way to Future
We'll update this once it's verified.

Optional: **View details**

Do not state that money "reached" Future until Plaid verification supports that claim.

## 8.10 Transfer Settled

Example:

**$25**
reached Future
Transfer verified

The settled record should then recede into history.
Do not use green success treatment or celebratory motion.

## 8.11 Reclaimed Time

This is the dominant persistent Home metric.

Recommended:

**42h 18m**
reclaimed this month

No additional label is required if hierarchy and layout make the metric clear.
Avoid redundant headings such as:
> Your Return

unless usability testing demonstrates that context is missing.

### Month comparison
Only show a comparison when valid sessions exist in both periods.

Example:
**+8h 12m from July**
or:
**Same as July**
or:
**3h 08m less than July**

No red downward state. The comparison is information, not a grade.

## 8.12 Reclaimed Time Calculation

Reclaimed time should represent actual elapsed time during which the member's selected apps were successfully shielded inside a valid Tithe session.

Example:
Scheduled: 9:00–11:00 AM
Ended: 10:13 AM
Result: **1h 13m reclaimed**

Not zero. A partial session still produced real reclaimed time.

This definition should remain consistent across:
* Home
* Clarity
* history
* notifications
* recaps
* companion surfaces

## 8.13 Monthly Standards

Do not render a monthly standard unless the product actually stores a real member-defined standard.

If that functionality exists, it may appear below reclaimed time:

**42 / 60 hours**
Monthly standard
Progress indicator
**18h remaining**

The standard should remain visually subordinate to reclaimed time.
Avoid enclosing it in a heavy card that competes with the primary metric.

If the functionality does not yet exist in code, do not fabricate it for the design.

## 8.14 Where It Redirects

This section remains intentionally labeled because the heading explains the relationship among otherwise heterogeneous metrics.

### Heading
**WHERE IT REDIRECTS**

Only render paths the member has actually used.
When multiple path cards appear together, preserve:

**Future → Fitness → Philanthropy**

### Future
Example:

**$225**
Future

Optional timeframe: all time / this month — depending on the data surface being designed.

Pending and verified amounts must remain distinguishable.

Example:
**$200** verified
**$25** pending

### Fitness
Fitness remains in its native unit.

Examples:

**18,000** steps · Fitness
**620** active calories · Fitness
**95 min** exercise · Fitness
**4** workouts · Fitness

Never convert movement into dollars or an artificial score.
Do not sum unlike Fitness metrics into one invented number.

### Philanthropy
Example:

**$90**
Philanthropy

Only appears when the member has used this path.

## 8.15 Redirection Card Layout

Cards should use component hierarchy rather than metadata strings.

Example:

```text
WHERE IT REDIRECTS
┌────────────────────┐
│ $225               │
│ Future             │
└────────────────────┘
┌────────────────────┐
│ 8,000              │
│ steps              │
│ Fitness            │
└────────────────────┘
┌────────────────────┐
│ $90                │
│ Philanthropy       │
└────────────────────┘
```

If horizontal scrolling is used, allow the next card to visibly enter the viewport to communicate additional content.
Do not force three cards into a cramped layout merely to show all three simultaneously.

## 8.16 Insight / Clarity Teaser

Home may show **one useful insight**.

It should not permanently display separate:
* weekly recap
* audit module
* habit module
* stats module
* method card
* Ledger summary

all at once. One insight is enough.

Example:

**Your strongest hours are before noon.**
18h 34m reclaimed before noon this month.
**See patterns**

Tap routes to Clarity.

Another example:

**Your weekday sessions last 38 minutes longer.**
**See patterns**

If Tithe does not have enough data for a meaningful conclusion:
**Do not render the insight module.**
No placeholder is required.

## 8.17 Method Context

Do not create a permanent Home card stating the member's current path.
Method becomes visible when relevant.

### Session Setup
**$25** Future if ended early

### Open obligation
**$25** ready for Future

### Accumulated record
**$225** Future

Settings owns persistent configuration.

## 8.18 Home Empty State

A new member should not see a wall of zeros.

Before meaningful history exists:

**Your first session starts the count.**

Primary action: **Set the terms**

Only introduce metric modules once they contain something real.

## 8.19 Home Unreadable State

If history cannot be read:

**We can't read your tithe history right now.**

Do not show:
> 0h reclaimed

Do not silently remove all historical modules in a way that resembles a legitimate empty account.

## 8.20 Home Visual Rhythm

Photography remains an important part of Tithe's differentiation, but it should not become wallpaper underneath dense utility content.

Recommended composition:

### Act I — Editorial image
Current-state hero
Primary reclaimed-time metric

### Act II — Solid surface
Standing, when relevant
Where It Redirects
Supporting utility

### Act III — Reflective surface
One Clarity insight
Contextual upcoming session, if relevant

The image should evoke **the life attention returns to**, not productivity tropes.

Avoid:
* generic laptops
* Pomodoro imagery
* "digital detox" iconography
* phone prohibition signs
* productivity desk clichés

## 8.21 Home State Precedence

When multiple states are true, use this priority:

1. **Critical Screen Time / shield failure**
2. **Outstanding action requiring member intervention**
3. **Active session**
4. **Starting-soon session**
5. **Newly reclaimed session state**
6. **Transfer verification state**
7. **Relevant upcoming session**
8. **Default session entry**

Carried Fitness standing should appear high on the page whenever active, but should not displace a more urgent critical system failure.

## 8.22 Home Component System

Build Home from a restrained reusable system.

### Hero
Current action or session state.

### Metric
Large value and short descriptor.

### Terms
Compact structured representation of apps and tithe.

### Standing
Carried or unresolved obligations.

### Destination
Future, Fitness, or Philanthropy.

### Insight
One meaningful behavioral observation.

### Repair
Permission or data problem requiring attention.

### Status
Pending system process.

This creates consistency without forcing every Home state into the same fixed-height dashboard template.

## 8.23 Home Typography

Exact token values remain a visual-design decision, but information roles should be consistent.

### Display
Primary numeric outcomes: **42h 18m** · **1h 42m** · **$225**

### Headline
Current meaning: **Your morning is protected until 11.**

### Body
Clarification only when needed.

### Utility
Dates, units, status, timeframe.

### CTA
Short action language.

Most widgets should use only two or three typographic levels.

## 8.24 Home Spacing

Spacing communicates relationships.

Example:

```text
42h 18m
reclaimed this month

+8h 12m from July
```

The metric and definition sit tightly. Comparison receives additional separation.
Do not add punctuation simply to compress these into one line.

---

# 9. Session Setup

Accessible from Home.

## Required configuration
* duration
* at least one shielded app

Begin is enabled only when both conditions are met.

### Duration
Presets: **15** · **25** · **45** · **60** plus custom wheel.

### App selection
Confirm apps using the native picker.

### Live consequence
The selected tithe appears before Begin.

Example:
**$10** to Future if ended early

The member should know the consequence before committing.

---

# 10. Active Session

Full-screen immersive surface. Always dark.

Displays:
* countdown
* tithe
* selected path
* one route out

Primary escape: **End early** — always triggers confirmation.

The timer survives:
* backgrounding
* force quit
* lock screen

Companion surfaces remain synchronized where technically supported.

---

# 11. Early Exit

## 11.1 Fitness

Lead with the member's actual current position.

Example:
**6,400 of 10,000 steps**

Then present two peer options.

### Option 1 — Move to unlock now
Apps remain shielded until the full movement requirement is met.
Progress refreshes from Health. Unlock occurs automatically once the goal is reached.

### Option 2 — Carry the gap forward
If the goal is 10,000 and 6,400 has been delivered:
Remaining: 3,600
Carry: **1,800 steps a day for 2 days**

Never carry the entire original goal again.

### Already met
If the configured requirement has already been met:

**12,000 of 10,000 steps**
Nothing carries forward.
**Unlock my apps**

There is no false decision screen.

### Context
A factual line such as:
> Third early exit this week.

may appear below the primary decision area. It is context, not judgment.

### Escape
**Continue session** always remains available.

### Health unavailable
Do not arm a movement lock. Exit resolves as a plain early exit.

## 11.2 Future

Member moves money in their own banking app.

On return:
* enter amount from memory
* deliberately attest
* regain access
* verification occurs later through Plaid

Design should distinguish:
**attested** from **verified**

Never imply verification prematurely.

## 11.3 Philanthropy

Display the amount. Launch Every.org. Return through deep link. Apps unlock.
Receipt / obligation state records appropriately in Ledger.
Prior unsettled donations may also be fulfilled from Ledger.

---

# 12. Session Terminal

All terminal states use the same quiet audio and haptic language.
The app does not celebrate completion over carrying.

## Full completion
Recommended revised direction:

**2h reclaimed**

or

**Complete.**
**2h reclaimed**

Keep whichever treatment tests as clearer while avoiding duplicated meaning.

## Fitness with carry
> **7,000 of 10,000 steps delivered.**
> 1,500 steps a day carries for the next 2 days.

## Goal already completed
> **The movement landed.**
> Nothing carries forward.

## Money paths
Name the actual destination.

## Fitness destination framing
> Your movement goes into the body you're building.

---

# 13. Tab 2 — Schedule

## Purpose
Sessions that can begin themselves.

### Components
* month calendar
* recurring starting schedules
* generated blocks informed by Audit
* calendar synchronization
* schedule editor
* schedule list

Each schedule stores its own:
* selected apps
* duration
* redirect path
* tithe configuration

When the three paths appear together: **Future → Fitness → Philanthropy**

Calendar behavior should follow familiar interaction patterns rather than inventing novel date mechanics.

---

# 14. Tab 3 — Clarity

## Purpose
The mirror. This is where members examine their own attention rather than merely operate Tithe.

## Audit
Flow includes:
* platform selection
* time assessment
* trigger identification
* emotional response
* intended behavioral changes
* values and goals
* past audit detail
* periodic check-ins
* retake

Output should provide an honest summary of:
* when attention is most vulnerable
* where it goes
* which platforms dominate
* what the member says matters
* optional recommended schedules

Observed session behavior can deepen Clarity later.
Do not design around unsupported claims that Tithe automatically "discovers patterns after a week."

## Habits
Habit cards tracked alongside sessions.

## Session History
Raw historical record.

---

# 15. Tab 4 — Community

## Purpose
Presence, not performance.

Current / planned concepts include:
* opt-in member presence
* invitation links
* reciprocal connections
* community feed

Nothing should publish, connect, or expose member activity without consent.
Community should avoid competitive productivity mechanics. No leaderboard mentality.

---

# 16. Tab 5 — Settings

## Current sections

### Schedules

### Calendar
Connected state and honest disconnect language.

### Account
* Sign out
* Delete Account

Deletion copy must describe what the product actually deletes, not what it intends to delete later.

### Subscription

### Tithe Configuration
* selected path
* amount
* Fitness goals

### Habits

### Audit

### Session

### Appearance

### Legal
* Privacy Policy
* Terms

---

# 17. Your Data

High-priority new Settings section.
This should become the single place where the member can understand every external data relationship.

Reference philosophy: **Oura-style data transparency**

## Apple Health
Show:
* Connected
* Denied
* Never asked
* What Tithe reads
* Why
* Recovery action

## Bank
Show:
* connected institution
* transaction-level verification scope
* what Tithe can read
* what Tithe cannot do
* disconnect

Make it explicit that Tithe does not move the member's money.

## Calendar
Show:
* connection
* scope
* disconnect
* stored-data behavior

## Delete Account
Include a clear data-control entry point.

---

# 18. Companion Surfaces

## Apple Watch
Mirror active sessions.

Can offer **Begin** only when:
* onboarding is complete
* a valid app selection exists
* the phone can honor the request

Never illuminate an action the phone will reject.

## Widgets
Ledger snapshot. Numbers must follow the same honesty rules as the primary app.

## Live Activity
Reflect active session state from lock screen.

## Shield Surface
The interface shown inside a shielded app is part of the Tithe product.
It should be deliberately designed.

Potential content:
* Tithe identity
* current session state
* concise quote
* path-aware context when useful

Avoid turning the shield into an engagement surface.

---

# 19. Universal Screen States

Every relevant screen should be designed against these states.

## 1. Empty
Warm. No zero-filled dashboards. One useful action where appropriate.

## 2. Unreadable
Distinct from empty.

Example:
> We can't read your tithe history right now.

## 3. Permission Denied
Cause-specific. Actionable. Never blaming.

## 4. Carried
An open obligation. Calm. Factual.

## 5. Settled
Resolved. Visually receding. Not celebratory.

## 6. Light and Dark
Every standard surface supports both.
Immersive session and consequence surfaces remain intentionally dark.

---

# 20. Visual System

## Typography
Primary family: **Neue Haas Display**
Weights: Bold · Medium · Roman

Micro-label family: **Futura Cyrillic**
Use for genuinely useful tracked-cap micro labels only.
Do not create micro labels simply to fill hierarchy slots.

## Buttons
Full capsule / pill treatment is the standard button language.

## Palette
Anchors include:
* espresso darks
* cream
* bone
* paper
* baby blue
* oxblood / rouge

Use semantic carried and settled roles carefully.
No automatic red-for-negative or green-for-success behavior.

## Elevation
Use:
* surface tone
* hairlines
* spacing

Avoid drop shadows except for the one explicitly sanctioned exception in the design system.

## Numbers
Always digit-grouped.

Durations:
> **2h 30m**

Do not use compressed punctuation-heavy constructions when component layout can provide separation.

---

# 21. UI Composition Laws

These should be treated as design-system rules.

## Copy handles meaning
Use words when the interface cannot communicate the idea on its own.

## Typography handles hierarchy
Large numbers should carry visual weight where the number is the value.

## Spacing handles relationships
Closer elements belong together. More space signals a new concept.

## Widgets handle grouping
Use cards when information truly forms a separate conceptual unit.
Do not card every piece of information.

## Icons handle recognition
Use only when they improve comprehension or navigation.
Do not add icons as decoration.

## Punctuation does not replace layout
Avoid visually dense metadata strings.
Do not use the middle-dot separator.

---

# 22. Dashboard-Specific Scope Guardrail

The Home screen should **not permanently render** all currently available Dashboard material simply because the backend exposes it.

Do not automatically create permanent modules for:
* greeting / presence
* method context
* miscellaneous stats
* weekly recap
* Audit
* Habits
* Ledger summary
* upcoming schedule
* Community preview

Each may surface contextually when useful.

The default test is:
> **Does the member need this now, or does it materially show what their attention has produced?**

If neither is true, it belongs elsewhere.

---

# 23. Final Home Blueprint

A default member with history, no active obligation, and no active session might see:

```text
Tuesday, Aug 11

[EDITORIAL IMAGE]

Your time is still yours.
Set a window for what you want to keep.

[ Set the terms ]

42h 18m
reclaimed this month

+8h 12m from July

WHERE IT REDIRECTS

┌──────────────────┐
│ $225             │
│ Future           │
└──────────────────┘
┌──────────────────┐
│ 8,000            │
│ steps            │
│ Fitness          │
└──────────────────┘
┌──────────────────┐
│ $90              │
│ Philanthropy     │
└──────────────────┘

Your strongest hours are before noon.
18h 34m reclaimed before noon this month.
See patterns

Home   Schedule   Clarity   Community   Settings
```

An active Fitness obligation would change the hierarchy:

```text
Your time is still yours.
[ Set the terms ]

┌─────────────────────────┐
│ 1,500 steps a day       │
│ 2 days remaining        │
│ Carried                 │
└─────────────────────────┘

42h 18m
reclaimed this month

WHERE IT REDIRECTS
...
```

An active session would instead become:

```text
Your morning is protected until 11.

1h 42m
remaining

┌──────────────┐
│ 14 apps      │
│ shielded     │
└──────────────┘
┌──────────────┐
│ $25          │
│ Future       │
│ if ended     │
│ early        │
└──────────────┘

View terms

42h 18m
reclaimed this month
```

And an unresolved Future obligation would take precedence:

```text
$25
ready for Future
Complete the transfer you set.

[ Complete transfer ]

1h 13m
reclaimed from that session
```

---

# 24. The Three Questions Before Diverging

Before adding or changing any Tithe surface, ask:

### 1. Is this surface deciding or reflecting?
Decision surfaces may need consequence and unlock language.
Reflective surfaces should use reclamation and redirection language.

### 2. Is every number honest?
If the product cannot compute it reliably, it does not appear.

### 3. Which state breaks this design?
Test against:
* empty
* unreadable
* permission denied
* carried
* settled
* light and dark

A design that only works with perfect data is incomplete.

---

## What this version locks

* **Future, Fitness, and Philanthropy remain equal peers in that order.**
* **Reclaimed** is the canonical language for time returned to the member.
* **Carried** represents an open Fitness obligation.
* **Settled** represents resolution and visually recedes.
* Home is both the session doorway and reflective record, but it does not become an index of every feature.
* Current operational state always outranks reflective information.
* Monthly reclaimed time remains the strongest persistent Home metric.
* Where It Redirects displays only truthful, actually used paths in native units.
* Clarity contributes at most one useful insight to Home.
* Typography, spacing, and widgets do the structural work; copy stays minimal.
* No middle-dot separators anywhere in the product.
* No zeros merely to fill empty cards.
* No invented standards or behavioral conclusions.
* No celebration hierarchy between completion and carrying.
