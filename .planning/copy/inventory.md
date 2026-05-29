# Tithe Copy Inventory

**Source of truth as of:** `1846f4a` (density row removal). Updated each time copy ships.
**Maintained by:** engineering Claude (me).
**Reviewed by:** tithe-cmo.

## How to read this

This document inventories every user-facing string surface in the app. It is the working artifact for our per-feature handoff and brand-touching review process. The CMO reviews this, marks strings for rewrite, and the rewrites land in `CopyBank.swift` (or inline at the surface, where the string is structural).

**Each entry follows the same shape:**

- **Surface** — which screen / view / sheet / modal the string lives on
- **Trigger** — when the string fires (on appear, on tap, on success, conditional)
- **Source** — `CopyBank.<path>`, `NotificationService.Copy.<path>`, or `inline @ <file>:<line>`
- **Status** — `current` (in the product, brand-approved), `pending-brand-review` (recently added or changed, needs CMO pass), `deferred` (planned but not yet built), `under-review` (CMO flagged)
- **String(s)** — the exact text, quoted

**Rotating pools** list every variant. Random selection is uniform.

**Brand voice constraints** (from CopyBank.swift line 4 and the strategy docs):
- *Observational, factual, quietly authoritative*
- *The app notices. The app does not coach.*
- No em dashes, no exclamation points, no emoji, no bold in copy (italics only)
- Lowercase as default in essay/long-form contexts; sentence case acceptable in UI labels
- Banned vocabulary is a list of *thinking modes* to avoid, not just word swaps

---

## Pending brand review queue

**This queue has moved.** Per CMO direction in the round 4 wrap-up: the inventory is a *record of what happened*; HANDOFF.json is the *live working surface*. The active queue now lives at `HANDOFF.json` → `pending_brand_review_queue.active`. Engineering adds entries when shipping new user-facing strings; CMO clears entries by approving or rewriting.

Below is the historical archive of cleared queue items so the inventory remains a complete record. New entries do not get added here.

### Historical: cleared during the four-round Wave 2 cycle

| Surface | Item | Resolution |
|---------|------|------------|
| Dashboard | `DashboardAuditCard` strings | round 1 — 6 strings rewritten by CMO, 5 approved as-is, dead `consistencyMilestones` removed alongside |
| SessionCompleteView | Fitness terminal copy | round 2 — 4 strings rewritten by CMO |
| ConsequenceConfirmationView | Title + detail per outcome | round 2 + 2.5 — all outcomes rewritten/approved; `.owed` detail held one round, landed in `a293536` after mechanic verification (no-auto-retry confirmed), later refined to `it's in your ledger.` after the Settlement path existed |
| InviteLinkView | Cap-exhausted button + default Generate label + a11y hint + caption | round 3 — 4 rewritten (incl. mechanic-correction on a11y hint), 1 approved as-is, a11y label consistency carry-over applied |
| Community toast (error) | Six invite error strings | round 3 — all 6 rewritten with intentional button-vs-toast distinction |
| Settings | "Session Sounds" toggle label | CMO approved as-is |
| Settings | "Session Reminders" → "Absence Notifications" | CMO revised — "reminder" is a nudge frame; "absence" names the multi-day-gap trigger without implying frequency |
| Screen13 Paywall | Full surface (24 strings, 3 architectural shifts) | round 4 positioning pass — "No commitment" retired, trial timeline removed, "4 months free" → `for the decided`, fine print to brand register |

---

## Deferred / planned strings (not yet in product)

| Surface | String | Status |
|---------|--------|--------|
| FoundingAcknowledgmentView (full-screen interstitial, deep espresso canvas, gesture dismiss) | `you're here early. we'll remember that.` | `deferred` — pre-TestFlight implementation. Surface design locked by CMO. See `HANDOFF.json` → `pre_testflight_deferred.founding_member_acknowledgment`. |
| Q2 community signal (surface TBD) | `you have been here for 30 days.` (non-consecutive, since signup — replaces strategy's original `30 consecutive days` phrasing per CMO's structural catch) | `deferred` — Q2 work. See `HANDOFF.json` → `cmo_strategy_recommendations_to_file`. |

---

## 1. Onboarding sequence

Linear 14-screen flow. Skipping screens not yet documented here (most are permission-priming variants — Family Controls, HealthKit, Notifications, Bank linking). The brand-load-bearing screens are 1, 2, 3, 4, 14, plus paywall (13).

### 1.1 Screen 1 — Thesis (`Screen1_Thesis.swift`)

**Surface:** Full-screen, skye blue canvas. First impression. Monogram → headline → subtext → "Begin" CTA staggered fade (or instant if Reduce Motion). Voice: declarative, lowercase-lyric.

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Headline | On reveal | `inline @ Screen1_Thesis.swift:35` | `current` | "Your attention is always\ngoing somewhere." |
| Subtext | On reveal | `inline @ Screen1_Thesis.swift:45` | `current` | "Tithe makes sure it goes\nsomewhere worthy." |
| CTA | Tap to advance | `inline @ Screen1_Thesis.swift:55` | `current` | "Begin" |

### 1.2 Screen 2 — Problem (`Screen2_Problem.swift`)

**Surface:** Full-screen, espressoDeep canvas. Three-beat statistic that flips from observation to question.

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Line 1 | On reveal (0.4s delay) | `inline @ Screen2_Problem.swift:19` | `current` | "The average person picks up their phone 96 times a day." |
| Line 2 | On reveal (1.8s delay) | `inline @ Screen2_Problem.swift:26` | `current` | "That's 96 moments your focus could have gone somewhere that matters." |
| Line 3 | On reveal (3.2s delay) | `inline @ Screen2_Problem.swift:33` | `current` | "What if every one of them did?" |
| CTA | Tap to advance | `inline @ Screen2_Problem.swift:44` | `current` | "Continue" |

### 1.3 Screen 3 — Sign in with Apple (`Screen3_SignIn.swift`)

**Surface:** Full-screen, espressoDeep. Apple-only auth.

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Headline | On reveal | `inline @ Screen3_SignIn.swift:25` | `current` | "Who's redirecting\ntheir attention?" |
| Privacy subtext | On reveal | `inline @ Screen3_SignIn.swift:35` | `current` | "Tithe uses Sign in with Apple. Your name\nand email stay on your device unless\nyou say otherwise." |
| Primary CTA | Tap to sign in | `inline @ Screen3_SignIn.swift:51` | `current` | "Sign in with Apple" |
| Modal trigger link | Tap to open info sheet | `inline @ Screen3_SignIn.swift:65` | `current` | "Why Sign in with Apple?" |
| Modal title | Sheet appears | `inline @ Screen3_SignIn.swift:122` | `current` | "Why Sign in with Apple?" |
| Modal bullets | Sheet content | `inline @ Screen3_SignIn.swift:124-127` | `current` | "No passwords to remember or manage." / "No tracking. No data shared with third parties." / "Your email stays private unless you choose to share it." / "Built into every Apple device you own." |
| Loading state label | During auth | `inline @ Screen3_SignIn.swift:95` | `current` | "Signing in" *(VoiceOver only)* |

### 1.4 Screen 4 — Tagline (`Screen4_Tagline.swift`)

**Surface:** Full-screen, espressoDeep. Single hero line that sets the brand register before the auth screen recedes.

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Headline | On reveal | `inline @ Screen4_Tagline.swift:22` | `current` | "For those who know what\ntheir attention is worth." |
| CTA | Tap to advance | `inline @ Screen4_Tagline.swift:31` | `current` | "Continue" |

### 1.5 Screen 7 — Family Controls priming (`Screen7_FamilyControlsPriming.swift`)

**Surface:** Permission rationale. Two states: priming + denied-fallback.

| Element | State | Source | Status | String |
|---------|-------|--------|--------|--------|
| Headline (priming) | First appearance | `inline @ Screen7_FamilyControlsPriming.swift:54` | `current` | "Tithe needs your permission\nto hold the door." |
| Body (priming) | First appearance | `inline @ Screen7_FamilyControlsPriming.swift:63` | `current` | "Apple requires your consent before any app can block other apps. This permission is what makes Tithe possible. Nothing is sent anywhere. No data leaves your device." |
| Primary CTA (priming) | Request authorization | `inline @ Screen7_FamilyControlsPriming.swift:86` | `current` | "Grant access" |
| Info link (priming) | Open modal | `inline @ Screen7_FamilyControlsPriming.swift:99` | `current` | "Why this matters" |
| Defer link (priming) | Skip step | `inline @ Screen7_FamilyControlsPriming.swift:108` | `current` | "Not now" |
| Headline (denied) | User declined and returned | `inline @ Screen7_FamilyControlsPriming.swift:124` | `current` | "Tithe needs this permission\nto work." |
| Subtext (denied) | Same | `inline @ Screen7_FamilyControlsPriming.swift:132` | `current` | "You can grant it in Settings\nwhenever you're ready." |
| Open Settings CTA | Tap | `inline @ Screen7_FamilyControlsPriming.swift:146` | `current` | "Open Settings" |
| Retry CTA | Tap | `inline @ Screen7_FamilyControlsPriming.swift:161` | `current` | "Try again" |
| Skip CTA | Tap | `inline @ Screen7_FamilyControlsPriming.swift:170` | `current` | "Continue without blocking" |

### 1.6 Screen 9B — Link accounts (`Screen9B_LinkAccounts.swift`)

**Surface:** Bank-linking flow for the `.future` (savings) tithe method. Multi-step: destination choice → checking link → destination link → confirmation.

| Element | State | Source | Status | String |
|---------|-------|--------|--------|--------|
| Destination headline | First step | `inline @ Screen9B_LinkAccounts.swift:98` | `current` | "Where does your\ntithe go?" |
| Destination subtext | First step | `inline @ Screen9B_LinkAccounts.swift:105` | `current` | "Choose where your money redirects\nwhen focus breaks." |
| Checking headline | Step 2 | `inline @ Screen9B_LinkAccounts.swift:168` | `current` | "Link your\nchecking account." |
| Checking subtext | Step 2 | `inline @ Screen9B_LinkAccounts.swift:175` | `current` | "This is where your tithe is drawn from\nwhen you break focus early." |
| Destination headline (variable label) | Step 3 | `inline @ Screen9B_LinkAccounts.swift:209` | `current` | "Link your\n\(label) account." |
| Destination subtext | Step 3 | `inline @ Screen9B_LinkAccounts.swift:216` | `current` | "This is where your tithe lands\nwhen you break focus early." |
| Linked confirmation | Both link steps complete | `inline @ Screen9B_LinkAccounts.swift:261` | `current` | "Linked." |
| Connected badge | Step success | `inline @ Screen9B_LinkAccounts.swift:320` | `current` | "Connected" |
| Confirmation summary (variable amount + destination) | Final review | `inline @ Screen9B_LinkAccounts.swift:287` | `current` | "When focus breaks, $\(Int(state.titheAmount)) moves\nfrom checking to \(state.destinationType.label)." |
| Skip CTA | Defer linking | `inline @ Screen9B_LinkAccounts.swift:409` | `current` | "I'll do this later" |

### 1.7 Screen 10 — HealthKit priming (`Screen10_HealthKitPriming.swift`)

**Surface:** Permission rationale for fitness consequence path.

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Headline | On reveal | `inline @ Screen10_HealthKitPriming.swift:25` | `current` | "Your body keeps\nits own record." |
| Body | On reveal | `inline @ Screen10_HealthKitPriming.swift:34` | `current` | "Tithe reads only what it needs. The metric you chose, during the hours you chose. Nothing is stored off your device. Nothing is shared." |
| Primary CTA | Request auth | `inline @ Screen10_HealthKitPriming.swift:52` | `current` | "Connect Apple Health" |
| Info link | Open detail | `inline @ Screen10_HealthKitPriming.swift:66` | `current` | "What Tithe reads" |

### 1.8 Screen 11 — Fitness config (`Screen11_FitnessConfig.swift`)

**Surface:** Fitness consequence parameters.

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Headline | On reveal | `inline @ Screen11_FitnessConfig.swift:33` | `current` | "Let your body unlock what\nyour mind wants." |
| Subtext | On reveal | `inline @ Screen11_FitnessConfig.swift:42` | `current` | "Pick a metric. Set the threshold.\nYour focus returns when your body earns it." |
| Helper caption | Below selection | `inline @ Screen11_FitnessConfig.swift:76` | `current` | "Changeable in Settings" |

### 1.9 Screen 12 — Notifications priming (`Screen12_NotificationsPriming.swift`)

**Surface:** Permission rationale for notifications.

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Headline | On reveal | `inline @ Screen12_NotificationsPriming.swift:24` | `current` | "Tithe speaks quietly, and\nonly when it matters." |
| Body | On reveal | `inline @ Screen12_NotificationsPriming.swift:33` | `current` | "A note when a session starts. A note when it ends. A line when your attention redirects somewhere worthy. Nothing more." |
| Primary CTA | Request auth | `inline @ Screen12_NotificationsPriming.swift:51` | `current` | "Allow notifications" |

### 1.10 Screen 13 — Paywall (`Screen13_Paywall.swift`)

**Surface:** Trial start. Brand-critical conversion moment. **CMO-positioning-reviewed; all strings current as of the Paywall positioning pass.**

**Layout (post-positioning-pass):** Headline → two inline plan cards → CTA → fine print → Restore Purchases link. Monthly pre-selected; annual carries posture detail not price detail. Trial duration: 14 days. **Trial timeline removed** per CMO recommendation — the countdown visualization existed to manage anxiety the prior "No commitment" headline manufactured; with the headline reframed, the timeline had nothing to manage. Trial expiration notifications still fire functionally via NotificationService.

#### 1.10.1 Headline

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Headline (two-line) | On appear | `inline @ Screen13_Paywall.swift:44` | `current` (rewritten by CMO; "No commitment" retired) | "14 days to find out\nwhat you already decided." |

#### 1.10.2 Trial timeline — REMOVED

Per CMO positioning recommendation. Decision rationale lives inline as a comment in `Screen13_Paywall.swift`. Strings deleted: "Today" / "Full access begins" / "Day 13" / "Reminder sent" / "Day 14" / "Trial ends" / the concatenated a11y label. Computed properties `trialTimeline`, `timelineNode(...)`, and `timelineLine` removed from source.

#### 1.10.3 Plan cards (two inline cards, monthly pre-selected)

| Card | Element | Source | Status | String |
|------|---------|--------|--------|--------|
| Monthly | Title | `inline @ Screen13_Paywall.swift:65` | `current` (rewritten by CMO — lowercase) | "monthly" |
| Monthly | Price (dynamic from StoreKit, fallback shown) | `inline @ Screen13_Paywall.swift:66` | `current` | StoreKit `monthlyProduct.displayPrice` / fallback `"$9.99"` |
| Monthly | Period suffix | `inline @ Screen13_Paywall.swift:67` | `current` | "/month" |
| Monthly | Detail line (none) | n/a | n/a | (no detail string on monthly card) |
| Annual | Title | `inline @ Screen13_Paywall.swift:83` | `current` (rewritten by CMO — lowercase) | "annual" |
| Annual | Price (dynamic from StoreKit, fallback shown) | `inline @ Screen13_Paywall.swift:84` | `current` | StoreKit `annualProduct.displayPrice` / fallback `"$79.99"` |
| Annual | Period suffix | `inline @ Screen13_Paywall.swift:85` | `current` | "/year" |
| Annual | Detail line | `inline @ Screen13_Paywall.swift:86` | `current` (rewritten by CMO — discount frame retired) | "for the decided" |
| (Either) | A11y hint | `inline @ Screen13_Paywall.swift:228` | `current` (rewritten by CMO — "choose" over "select") | "double tap to choose this plan" |

#### 1.10.4 Primary CTA + fine print + restore

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Primary CTA | Tap to purchase selected plan | `inline @ Screen13_Paywall.swift:101` | `current` (rewritten by CMO — "free trial" reassurance frame retired) | "begin the practice" *(renders as "BEGIN THE PRACTICE" via .textCase(.uppercase))* |
| Fine print (with product) — *variable price + period* | Always visible | `inline @ Screen13_Paywall.swift:189` | `current` (rewritten by CMO — contract register retired) | "after 14 days, \(price)/\(period) moves. cancel before then in settings." |
| Fine print (fallback — when StoreKit product unavailable) | Conditional | `inline @ Screen13_Paywall.swift:191` | `current` (rewritten by CMO) — *engineering follow-up flagged for $9.99 hardcode (CMO structural question 2)* | "after 14 days, $9.99/month moves. cancel before then in settings." |
| Restore link | Tap to restore prior purchase | `inline @ Screen13_Paywall.swift:140` | `current` (CMO approved as-is — App Store Review Guideline 3.1.1 requires this affordance, no brand revision needed) | "Restore purchases" |

#### 1.10.5 Purchase failure alert (system alert)

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Alert title | Purchase throws / returns error | `inline @ Screen13_Paywall.swift:168` | `current` (rewritten by CMO — payment-terminal register retired) | "something interrupted" |
| Alert dismiss button | Tap | `inline @ Screen13_Paywall.swift:169` | `current` (CMO approved as-is — universal dismiss, changing it would make a dismissal precious) | "OK" |
| Alert message body | Dynamic — `subscriptionService.purchaseError` or `error.localizedDescription` from StoreKit | `inline @ Screen13_Paywall.swift:171` | `current` (upstream content from StoreKit — not Tithe-authored, no brand revision possible) | *system-provided StoreKit error text* |

### 1.11 Screen 14 — Celebration (`Screen14_Celebration.swift`)

**Surface:** Final onboarding moment. Routes to dashboard. **Personalized with first name from Sign in with Apple if available.**

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Headline (with name) | On reveal, name available | `inline @ Screen14_Celebration.swift:30` | `current` | "Your attention has\na home now, \(name)." |
| Headline (no name) | On reveal, name unavailable | `inline @ Screen14_Celebration.swift:32` | `current` | "Your attention has\na home now." |
| Subtext | On reveal | `inline @ Screen14_Celebration.swift:60` | `current` | "Every session starts here.\nEvery redirect goes somewhere worthy." |
| CTA | Complete onboarding | `inline @ Screen14_Celebration.swift:75` | `current` | "Lock in" |

---

## 2. Dashboard

The home tab. Renders Begin focus card → Worthy Habits card → Algorithm Audit card → Stats (when earned) → Quote card. Per `DashboardView.swift`.

### 2.1 Greeting and subtitle

**Surface:** Top of scroll, time-of-day adaptive.

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Greeting (multi-line, time-of-day) | On appear | `inline @ DashboardView.swift:266-271` | `current` | "Good\nmorning." / "Good\nafternoon." / "Good\nevening." |
| Subtitle (first session) | `totalSessions == 0` | `inline @ DashboardView.swift:326` | `current` | "Whenever you are ready." |
| Subtitle (steady state) | `totalSessions > 0` | `inline @ DashboardView.swift:330` | `current` | "Your attention is yours to direct." |
| Dashboard greeting pool | Used by `CopyBank.randomDashboard()` (not currently consumed inline — *coverage note: may be dead code, confirm*) | `CopyBank.dashboardGreetings` | `under-review` | "Ready when you are." / "What will you protect today?" / "Your time. Your direction." / "Whenever you are ready." |

### 2.2 Begin focus card

**Surface:** Primary CTA on dashboard.

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Trailing action | Always visible | `inline @ DashboardView.swift:303` | `current` | "Change apps" |
| Duration chip labels | Inline numerics | `inline @ DashboardView.swift:361` | `current` | "\(mins)" (15 / 25 / 50 / 90 etc.) |
| Consequence preview (variable) | Below chips | `inline @ DashboardView.swift:383` | `current` | "$\(amount) to \(methodLabel) if you break early" |
| CTA | Tap to start session | `inline @ DashboardView.swift:473` | `current` | "Begin" |
| Card a11y label | VoiceOver | `inline @ DashboardView.swift:296` | `current` | "Focus session, \(focusDurationMinutes) minutes" |
| Card a11y hint | VoiceOver | `inline @ DashboardView.swift:297` | `current` | "Select a duration chip, then tap Begin" |

### 2.3 Algorithm Audit card (`DashboardAuditCard.swift`)

**Surface:** Three states: no audit / due (≥30 days since last) / current. Tap routes to retake (no-audit or due) or history (current).

| Element | State | Source | Status | String |
|---------|-------|--------|--------|--------|
| Header label | All states | `inline @ DashboardAuditCard.swift:67` | `current` (CMO approved as-is) | "ALGORITHM AUDIT" |
| Primary (no-audit) | First view | `inline @ DashboardAuditCard.swift:102` | `current` (rewritten by CMO) | "The platforms you use are designed to keep you there." |
| Subtitle (no-audit) | First view | `inline @ DashboardAuditCard.swift:129` | `current` (rewritten by CMO) | "This is how they do it." |
| Primary (due) | ≥30 days since last | `inline @ DashboardAuditCard.swift:107` | `current` (CMO approved as-is) | "Audit due." |
| Subtitle (due) | Same | `inline @ DashboardAuditCard.swift:132` | `current` (rewritten by CMO) | "The platforms have changed since your last one." |
| Primary (current — today) | <1 day since last | `inline @ DashboardAuditCard.swift:119` | `current` (CMO approved as-is) | "Audited today." |
| Primary (current — yesterday) | 1 day since last | `inline @ DashboardAuditCard.swift:120` | `current` (CMO approved as-is) | "Audited yesterday." |
| Primary (current — N days) | 2-29 days since last | `inline @ DashboardAuditCard.swift:121` | `current` (CMO approved as-is) | "Audited \(days) days ago." |
| Primary (current — fallback) | days unknown | `inline @ DashboardAuditCard.swift:118` | `current` (CMO approved as-is) | "Audited recently." |
| Subtitle (current) | Commitments present | `inline @ DashboardAuditCard.swift:140` | `current` (rewritten by CMO) | "\(total) commitment\|commitments on record." |
| A11y label (no-audit) | VoiceOver | `inline @ DashboardAuditCard.swift:210` | `current` (rewritten by CMO) | "Algorithm Audit. Not started." |
| A11y label (due) | VoiceOver | `inline @ DashboardAuditCard.swift:213` | `current` (rewritten by CMO) | "Algorithm Audit due. The platforms have changed since your last one." |
| A11y hint (no-audit/due) | VoiceOver | `inline @ DashboardAuditCard.swift:236` | `current` (CMO approved as-is) | "Double tap to begin the audit" |
| A11y hint (current) | VoiceOver | `inline @ DashboardAuditCard.swift:238` | `current` (CMO approved as-is) | "Double tap to view your audit history" |

### 2.4 Stats section

**Surface:** Only renders after `totalSessions > 0`.

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Stat label 1 | Always visible (in section) | `inline @ DashboardView.swift:485` | `current` | "Sessions" |
| Stat label 2 | Same | `inline @ DashboardView.swift:486` | `current` | "Hours" |
| Stat label 3 | Same | `inline @ DashboardView.swift:487` | `current` | "Tithes" |

### 2.5 Quote card

**Surface:** Bottom of scroll. Contextual script copy.

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Rotating quote | Time-of-day or session-state contextual; selection logic in `currentQuote` computed property | `CopyBank.blockScreenGreetings` (10 strings) | `current` | See Section 3.2 pool |

---

## 3. Active Session (block screen)

**Surface:** Immersive dark canvas presented as `fullScreenCover`. Timer is the hero.

### 3.1 Session context line

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Session label | On appear | `inline @ ActiveSessionView.swift:90` | `current` | "\(durationMinutes) min session" |

### 3.2 Rotating block-screen quotes

**Trigger:** Rotates every 45s via Combine timer. Initial index randomized on appear.

**Source:** `CopyBank.blockScreenGreetings`

**Pool (10 strings, `current` status):**

- "Your attention is the most valuable thing you own."
- "What you protect today compounds tomorrow."
- "This hour is accounted for."
- "Silence has a return on investment."
- "The only screen worth watching is the one you chose."
- "Nothing here requires your attention. That is the point."
- "Time set aside is time that belongs to you."
- "Your attention is not available right now."
- "Focus is not a feeling. It is a decision you already made."
- "The work you are not doing on your phone is the work that matters."

### 3.3 Take My Tithe button

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Exit button | Tap → Gate 2 confirmation | `inline @ ActiveSessionView.swift:163` | `current` | "Take My Tithe" |
| A11y label | VoiceOver | `inline @ ActiveSessionView.swift:172` | `current` | "Take My Tithe" |
| A11y hint | VoiceOver | `inline @ ActiveSessionView.swift:173` | `current` | "Ends the session early and triggers your consequence" |
| Timer a11y label | VoiceOver | `inline @ ActiveSessionView.swift:108` | `current` | "Time remaining" |

---

## 4. Consequence flow (early exit)

Routes after user taps "Take My Tithe" during active session. Two paths: standard (`EarlyExitDecisionView`) and fitness (`FitnessExitDecisionView`).

### 4.1 Early Exit Decision (`EarlyExitDecisionView.swift`)

**Surface:** Immersive dark. Slide-to-confirm pattern.

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Headline | On appear | `inline @ EarlyExitDecisionView.swift:29` | `current` | "This ends your session." |
| Strike count (variable, conditional) | When `strikeCount > 0` | `inline @ EarlyExitDecisionView.swift:46` | `current` | "Exit \(strikeCount) of 3 this session." |
| Consequence message (variable) | Via `CopyBank.redirectWarningMessage(method:amount:charityName:)` | `CopyBank.redirectWarningMessage` | `current` | Method-dependent: "\(amount) moves to your savings." / "\(amount) goes to \(name)." / "\(amount) goes to charity." / "Your apps unlock when the fitness threshold is met." |
| Slide track label | Above track | `inline @ EarlyExitDecisionView.swift:93` | `current` | "Slide to confirm your exit" |
| Slide button label | Inside track | `inline @ EarlyExitDecisionView.swift:113` | `current` | "Pay My Tithe" |
| Continue button | Escape route | `inline @ EarlyExitDecisionView.swift:176` | `current` | "Continue session" |
| Continue a11y hint | VoiceOver | `inline @ EarlyExitDecisionView.swift:184` | `current` | "Returns to your focus session without triggering a consequence" |

### 4.2 Fitness Exit Decision (`FitnessExitDecisionView.swift`)

**Surface:** Immersive dark. Two-option chooser (charity vs carry-forward).

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Headline | On appear | `inline @ FitnessExitDecisionView.swift:88` | `current` | "Your session ended early." |
| Repeat-break callout (conditional) | When `weeklyBreakCount > 1` | `inline @ FitnessExitDecisionView.swift:94` | `current` | "This is the second break this week. The pattern is on the record." |
| Subhead | Above options | `inline @ FitnessExitDecisionView.swift:100` | `current` | "Two options forward." |
| Continue button | Escape route | `inline @ FitnessExitDecisionView.swift:223` | `current` | "Continue session" |
| Continue a11y hint | VoiceOver | `inline @ FitnessExitDecisionView.swift:231` | `current` | "Returns to your focus session without triggering a fitness consequence" |
| *Option card labels (Charity / Carry forward), confirm button label* | *Coverage gap* | *needs full read of FitnessExitDecisionView* | *coverage gap* | *Not fully inventoried; flag for pass before TestFlight* |

### 4.3 Consequence Confirmation (`ConsequenceConfirmationView.swift`)

**Surface:** Full-screen dark, post-consequence acknowledgment. Auto-dismisses (3.5s normal, 8s with VoiceOver). Fires light Tock audio on appear. **Title and detail are dynamic per outcome and method.**

| State | Trigger | Source | Status | Title | Detail |
|-------|---------|--------|--------|-------|--------|
| Completed + savings | `outcome=.completed`, method=.future | `inline @ ConsequenceConfirmationView.swift:114,128` | `current` (rewritten by CMO) | "on its way." | "the transfer is in motion." |
| Completed + charity | `outcome=.completed`, method=.cause | `inline @ ConsequenceConfirmationView.swift:114,127` | `current` (rewritten by CMO) | "given." | "the donation is complete." |
| Owed | `outcome=.owed` (any method) | `inline @ ConsequenceConfirmationView.swift:118,138` | `current` (rewritten by CMO, mechanic-verified) | "not completed." | "the consequence did not execute. the record remains." |
| Default fallback | Other | `inline @ ConsequenceConfirmationView.swift:120,141` | `current` (CMO approved as-is) | "Done" | "" |
| Manual dismiss button | Tap | `inline @ ConsequenceConfirmationView.swift:50` | `current` (CMO approved as-is) | "Continue" |

---

## 5. Session Complete (`SessionCompleteView.swift`)

**Surface:** Immersive dark, four possible terminal phases, two-phase reveal ritual (hero word at 0.8s, content at 2.2s). Tone differs per outcome — celebratory variants play audio + haptic; debt variants land in silence.

### 5.1 Hero word (phase 1 reveal)

| Phase | Trigger | Source | Status | String |
|-------|---------|--------|--------|--------|
| `.completed` (natural completion) | Timer reached zero | `inline @ SessionCompleteView.swift:122` | `current` | "Complete." |
| `.fitnessConsequenceCompleted` (goal met) | Fitness goal achieved post-break | `inline @ SessionCompleteView.swift:112` | `current` (rewritten by CMO) | "Cleared." |
| `.fitnessConsequenceExpired` (window closed) | Fitness window ended without completion | `inline @ SessionCompleteView.swift:115` | `current` (rewritten by CMO) | "Carried." |
| Default (early exit, tithe due) | Standard early exit | `inline @ SessionCompleteView.swift:125` | `current` | "Your tithe\nis due." |

### 5.2 Detail line (phase 2 reveal)

| Phase | Trigger | Source | Status | String |
|-------|---------|--------|--------|--------|
| `.completed` (variable minutes) | Phase 2 | `inline @ SessionCompleteView.swift:132` | `current` | "\(minutes) minutes of focus earned back." |
| `.fitnessConsequenceCompleted` | Phase 2 | `inline @ SessionCompleteView.swift:127` | `current` (rewritten by CMO) | "the deficit is closed." |
| `.fitnessConsequenceExpired` | Phase 2 | `inline @ SessionCompleteView.swift:132` | `current` (rewritten by CMO) | "the window closed. the debt extends." |
| Default (variable elapsed) | Phase 2 | `inline @ SessionCompleteView.swift:138` | `current` | "\(elapsed) of \(target) minutes" |

### 5.3 Script line (phase 2 reveal — completion and early exit only)

| Phase | Trigger | Source | Status | String |
|-------|---------|--------|--------|--------|
| `.completed` | Phase 2 (random from pool) | `CopyBank.randomComplete()` | `current` | See pool below |
| Default (early exit, variable amount) | Phase 2, method-aware | `inline @ SessionCompleteView.swift:158-165` (`earlyExitMessage`) | `current` | "Your \(amount) goes to \(destinationType.label)." / "Your \(amount) goes to charity." / "Your fitness goal is logged." / "Your tithe is noted." |
| `.fitnessConsequence*` | Suppressed | n/a | n/a | None |

**Session complete script pool (`CopyBank.sessionComplete`, 5 strings, `current`):**

- "Noted."
- "On the record."
- "That time is yours."
- "Logged."
- "Done."

### 5.4 Return button

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Return CTA | Tap to dismiss to dashboard | `inline @ SessionCompleteView.swift:210` | `current` | "Return" |

---

## 6. Settings (`SettingsView.swift`)

**Surface:** Navigation-pushed view. Multiple grouped sections. **CMO explicitly named the notification copy and destructive actions as non-unilateral.**

### 6.1 Section headers (all uppercase, captionLarge)

| Header | Source | Status |
|--------|--------|--------|
| "FOCUS SCHEDULES" | `inline @ SettingsView.swift:61` | `current` |
| "CALENDAR" | `inline @ SettingsView.swift:71` | `current` |
| "ACCOUNT" | `inline @ SettingsView.swift:105` | `current` |
| "SUBSCRIPTION" | `inline @ SettingsView.swift:179` | `current` |
| "YOUR TITHE" | `inline @ SettingsView.swift:228` | `current` |
| "WORTHY HABITS" | `inline @ SettingsView.swift:440` | `current` |
| "ALGORITHM AUDIT" | `inline @ SettingsView.swift:463` | `current` |
| "SESSION" | `inline @ SettingsView.swift:515` | `current` |
| "NOTIFICATIONS" (sub-header) | `inline @ SettingsView.swift:519` | `current` |
| "SOUND" (sub-header, new in Wave 2) | `inline @ SettingsView.swift:571` | `pending-brand-review` |
| "APPEARANCE" | `inline @ SettingsView.swift:596` | `current` |
| "LEGAL" | `inline @ SettingsView.swift:629` | `current` |

### 6.2 Toggle rows and action labels

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Calendar sync toggle | Tap | `inline @ SettingsView.swift:74` | `current` | "Sync with Calendar" |
| Sign Out | Tap | `inline @ SettingsView.swift:118` | `current` | "Sign Out" |
| Delete Account (resting) | Tap | `inline @ SettingsView.swift:141` | `current` | "Delete Account" |
| Delete Account (in-progress) | During delete | `inline @ SettingsView.swift:136` | `current` | "Deleting..." |
| Delete Account confirmation body | Dialog | `inline @ SettingsView.swift:170` | `current` | "This will permanently delete your account, bank connections, session history, and all associated data. This cannot be undone." |
| Manage Subscription | Tap | `inline @ SettingsView.swift:190` | `current` | "Manage Subscription" |
| Change destination | Tap | `inline @ SettingsView.swift:355` | `current` | "Change" |
| Notifications denied warning | When `!isAuthorized` | `inline @ SettingsView.swift:530` | `current` | "Enable notifications in Settings to use these options." |
| Notification toggle 1 | Tap | `inline @ SettingsView.swift:538` | `current` | "Reminders" |
| Notification toggle 2 (renamed Wave 2) | Tap | `inline @ SettingsView.swift:548` | `current` (CMO-revised) | "Absence Notifications" |
| Notification toggle 3 | Tap | `inline @ SettingsView.swift:552` | `current` | "Summaries" |
| Notification toggle 4 | Tap | `inline @ SettingsView.swift:561` | `current` | "Subscription" |
| Sound toggle (new Wave 2) | Tap | `inline @ SettingsView.swift:577` | `current` (CMO approved) | "Session Sounds" |
| Nav row 1 | Tap | `inline @ SettingsView.swift:582` | `current` | "Presets" |
| Nav row 2 | Tap | `inline @ SettingsView.swift:588` | `current` | "Session History" |
| Appearance pill 1 | Tap | `inline @ SettingsView.swift:599` | `current` | "System" |
| Appearance pill 2 | Tap | `inline @ SettingsView.swift:600` | `current` | "Light" |
| Appearance pill 3 | Tap | `inline @ SettingsView.swift:601` | `current` | "Dark" |

*(Legal section nav row labels — Privacy Policy, Terms of Service — coverage gap, not inventoried here. Routes to dedicated views with their own copy that is not in scope for app-voice review since legal language is governed elsewhere.)*

---

## 7. Community

The second tab. Two main sections per `CommunityView.swift`: aggregate stats ("The Collective") and friends list ("Your Circle"). Plus the InviteLinkView sheet.

### 7.1 The Collective stats

**Source:** `CopyBank.Community.*`

| Element | Source | Status | String |
|---------|--------|--------|--------|
| Header | `CopyBank.Community.statsHeaderTitle` | `current` | "The Collective" |
| Subtitle | `CopyBank.Community.statsSubtitle` | `current` | "Community Focus Activity" |
| Stat label 1 | `CopyBank.Community.hoursLabel` | `current` | "Hours Reclaimed" |
| Stat label 2 | `CopyBank.Community.redirectedLabel` | `current` | "Redirected" |
| Stat label 3 | `CopyBank.Community.activeLabel` | `current` | "Returning Daily" |
| Stat label 4 | `CopyBank.Community.liveLabel` | `current` | "Members Active" |
| Load error | `CopyBank.Community.loadErrorMessage` | `current` | "Could not load community data." |
| Retry | `CopyBank.Community.retryLabel` | `current` | "Try again" |

### 7.2 Friends list

| Element | Source | Status | String |
|---------|--------|--------|--------|
| Section header | `CopyBank.Community.friendsHeaderTitle` | `current` | "Your Circle" |
| Empty state headline | `CopyBank.Community.emptyStateHeadline` | `current` | "This is a members' table." |
| Empty state subhead | `CopyBank.Community.emptyStateSubheadline` | `current` | "Invite someone worth sitting with." |
| Connection toast prefix | `CopyBank.Community.connectionToastPrefix` | `current` | "Connected with" (concatenated with display name) |
| Search placeholder | `CopyBank.Community.searchPlaceholder` | `current` | "Search by name" |

### 7.3 InviteLinkView (sheet)

**Surface:** Modal sheet presented from FriendsListView empty state or "+" button.

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Headline | On appear | `inline @ InviteLinkView.swift:31` | `current` | "Invite to Your Table" |
| Body | On appear | `inline @ InviteLinkView.swift:37` | `current` | "Share a private link with someone who takes their focus seriously. The connection is mutual and immediate." |
| Remaining-invites caption (variable, singular/plural) | When loaded | `inline @ InviteLinkView.swift:168` (`remainingInvitesText`) | `current` (rewritten by CMO — dropped "remaining") | "\(remaining) of \(limit) invitation\|invitations" |
| Generate button label (default) | Cap available | `inline @ InviteLinkView.swift:122` | `current` (CMO approved as-is) | "Extend an Invitation" |
| Generate button label (exhausted) | Cap at 0 | `inline @ InviteLinkView.swift:119` | `current` (rewritten by CMO) | "no invitations to extend" |
| Share button label | After generation | `inline @ InviteLinkView.swift:86` | `current` | "Share Invite" |
| Share message prefix | iOS share sheet content | `inline @ InviteLinkView.swift:149` | `current` | "Join me on Tithe. \(url)" |
| A11y label (exhausted) | VoiceOver — mirrors visual button label | `inline @ InviteLinkView.swift:138` | `current` (consistency carry-over to match rewritten visual) | "no invitations to extend" |
| A11y hint (exhausted) | VoiceOver — mechanic-corrected | `inline @ InviteLinkView.swift:145` | `current` (rewritten by CMO — mechanic verified against F1 backend) | "when someone you invited completes their first session, this restores" |
| Generate button label (legacy fallback) | Per `CopyBank.Community.inviteButtonTitle` (not currently used at site — *coverage note: confirm if dead*) | `CopyBank.Community.inviteButtonTitle` | `under-review` | "Generate Invite Link" |

### 7.4 Community error toasts (Wave 2 — B7)

**Trigger:** Any of these surface as a destructive-colored toast for 4 seconds when the Cloud Function returns an error.

**Source:** `inline @ CommunityService.swift:267-274` (`inviteErrorMessage(from:)`)

| Error code | Status | String |
|------------|--------|--------|
| `invite-limit-reached` | `current` (rewritten by CMO) | "no invitations left to extend." |
| `invalid-token` | `current` (rewritten by CMO) | "that link is not recognized." |
| `token-already-used` | `current` (rewritten by CMO) | "that invitation has already been accepted." |
| `token-expired` | `current` (rewritten by CMO) | "that invitation has expired." |
| `cannot-connect-to-self` | `current` (rewritten by CMO) | "that link is yours." |
| Other / unknown | `current` (rewritten by CMO) | "something went wrong on our end." |

---

## 8. Algorithm Audit

The audit flow: onboarding entry → platform selection → question loop (per platform) → commitment review → completion → check-in modal (later) → history (Settings).

### 8.1 Audit copy (`CopyBank.AlgorithmAudit.*`)

All strings `current` unless flagged.

| Element | Source | Status | String |
|---------|--------|--------|--------|
| Section title (Settings + notifications) | `sectionTitle` | `current` | "Algorithm Audit" |
| Onboarding intro headline | `onboardingIntro` | `current` | "The platforms you use are designed to keep you scrolling. This is how." |
| Skip button (onboarding) | `onboardingSkip` | `current` | "Skip for now" |
| Platform selection title | `selectPlatformsTitle` | `current` | "Which platforms compete for your attention?" |
| Platform selection subtitle | `selectPlatformsSubtitle` | `current` | "Select the ones you use most." |
| Question context prefix | `questionContextPrefix` | `current` | "How it works: " |
| Commitment title | `commitmentTitle` | `current` | "Your commitments" |
| Commitment subtitle | `commitmentSubtitle` | `current` | "Concrete changes you can make. Select the ones that fit." |
| Completion interstitial | `auditComplete` | `current` | "Noted." |
| 30-day check-in notif body | `checkInPrompt` | `current` | "It has been 30 days. Worth checking in." |
| History screen title | `historyTitle` | `current` | "Audit History" |
| Retake action | `retakeAction` | `current` | "Take the audit again" |
| Empty history state | `noAuditsYet` | `current` | "No audits yet." |

### 8.2 Response options (audit questions)

**Trigger:** Shown as four-pill selector under each question.

| Source | Status | String |
|--------|--------|--------|
| `responseNever` | `current` | "Never" |
| `responseRarely` | `current` | "Rarely" |
| `responseSometimes` | `current` | "Sometimes" |
| `responseOften` | `current` | "Often" |

### 8.3 Check-in modal trigger copy

**Surface:** `AuditCheckInView`, presented as modal sheet from behaviour triggers.

| Trigger reason | Source | Status | Header | Subtitle |
|----------------|--------|--------|--------|----------|
| Redirect rate up | `checkInRedirectHeader` + `checkInRedirectSubtitle` | `current` | "Your redirect rate is up." | "You have been breaking focus more often this week. Something may have shifted." |
| New platform added | `checkInNewPlatformHeader` + `checkInNewPlatformSubtitle` | `current` | "New platform on the list." | "You added a new app to your block list. Worth understanding how it works." |
| 30-day periodic | (reuses redirect header) + `checkInPeriodicSubtitle` | `current` | "Your redirect rate is up." | "Your last audit was a while ago. Platforms change. Your awareness should keep pace." |

*(Inline coverage note: the periodic case currently uses the redirect-increase header. Likely a bug worth flagging — header doesn't match trigger.)*

### 8.4 Audit screens — inline strings

| Element | Surface | Source | Status | String |
|---------|---------|--------|--------|--------|
| Empty commitments | `AuditCommitmentView` | `inline @ AuditCommitmentView.swift:44` | `current` | "No commitments generated." |
| Continue CTA | `AuditCommitmentView` | `inline @ AuditCommitmentView.swift:78` | `current` | "Continue" |
| Next button | `AuditQuestionView` | `inline @ AuditQuestionView.swift:75` | `current` | "Next" |
| Not now (check-in dismiss) | `AuditCheckInView` | `inline @ AuditCheckInView.swift:59` | `current` | "Not now" |

### 8.5 Audit question bank

**Source:** `AuditQuestionBank.swift`. ~7 platforms × ~4 questions each. Each question has a `questionText`, a `context` explanation (paired with the "How it works: " prefix), and a generated `commitmentText`.

**Coverage:** *Inventoried at structural level only. Per-platform question content is editorial-heavy and best handled as a dedicated review pass — flagged as a separate deliverable.* The Snapchat streak-question commitment options were cleaned up in Fork 2 commit `fb7513b`.

---

## 9. Notifications

All notification copy lives in `NotificationService.Copy`. Each fires with title `"Tithe"` and a body from one of the pools below.

### 9.1 Focus reminders

**Trigger:** Scheduled before typical focus times. Gated on `notifRemindersEnabled`.

**Source:** `NotificationService.Copy.focusReminders` (3 strings, `current`)

- "Your focus window is approaching. Set your intention."
- "The next hour belongs to you. Begin when you are ready."
- "A clear block of time is waiting. Step into it."

### 9.2 Session summaries

**Trigger:** Fires after a completed session. Gated on `notifSummariesEnabled`.

**Source:** `NotificationService.Copy.sessionComplete` (2 strings, `current`)

- "Session complete. Your attention stayed where you placed it."
- "Logged."

### 9.3 Redirect encouragement

**Trigger:** Fires after a tithe is fulfilled.

**Source:** `NotificationService.Copy.redirectComplete` (2 strings, `current`)

- "Your tithe has been fulfilled. Even a lapse became something worthwhile."
- "Attention redirected. Nothing was wasted."

### 9.4 Re-engagement

**Trigger:** User hasn't opened the app in 3+ days. Gated on `notifStreaksEnabled` (key name is legacy; toggle in Settings is "Session Reminders").

**Source:** `NotificationService.Copy.reengagement` (1 string, `current`)

- "It has been a few days. Your next session is ready when you are."

### 9.5 Subscription upsells (in CopyBank, not NotificationService)

**Trigger:** Daily notification on day 11–14 of the 14-day trial.

**Source:** `CopyBank.SubscriptionCopy.*`

| Day | Source | Status | String |
|-----|--------|--------|--------|
| Day 11 | `upsellDay11` | `current` | "Eleven days. The pattern is on the record." |
| Day 12 | `upsellDay12` | `current` | "Twelve days. This is no longer a trial." |
| Day 13 | `upsellDay13` | `current` | "Three days left. Your data is here when you decide." |
| Day 14 | `upsellDay14` | `current` | "Last day. You already know." |

### 9.6 Post-trial messaging

**Trigger:** Weekly cadence for 30 days after trial ends.

**Source:** `CopyBank.SubscriptionCopy.*`

| Week | Source | Status | String |
|------|--------|--------|--------|
| Week 1 | `postTrialWeek1` | `current` | "Your sessions are still on record." |
| Week 2 | `postTrialWeek2` | `current` | "The hours you directed are still logged." |
| Week 3 | `postTrialWeek3` | `current` | "Your history is here." |
| Week 4 (30-day final) | `postTrialFinal` | `current` | "Your data is still here." |

---

## 10. Redirect prompts (legacy / partial usage)

**Note:** These pools were created earlier in the project and overlap with the consequence flow. They may be partly or fully dead code — consumed by accessor functions (`CopyBank.randomRedirectPrompt()`, etc.) that need a usage audit. Flagged as `under-review` until that audit happens.

### 10.1 Redirect confirmation pool (warning step, before commit)

**Source:** `CopyBank.redirectConfirmation` (4 strings, `under-review`)

- "You set this intention for a reason."
- "Your tithe was chosen before this moment."
- "This is the terms you agreed to."
- "The cost was set when you began."

### 10.2 Redirect prompts pool (after confirming redirect)

**Source:** `CopyBank.redirectPrompts` (5 strings, `under-review`)

- "Redirect confirmed. The amount has been logged."
- "Your tithe goes where you directed it."
- "This is the system working as designed."
- "Logged. Your attention was redirected."
- "The redirect is on record."

### 10.3 Charity redirect prompts pool

**Source:** `CopyBank.charityRedirectPrompts` (3 strings, `under-review`)

- "Your redirect has been directed to the cause you chose."
- "Logged. The donation is in process."
- "Your attention was converted. The amount is on its way."

### 10.4 Fitness progress messages

**Trigger:** Returned by `CopyBank.fitnessMessage(progress:)` — selection based on progress quartile. Consumed by shield extensions and the fitness consequence view.

**Source:** `CopyBank.fitnessProgress` (12 strings across 4 quartiles, `current`)

| Range | Strings |
|-------|---------|
| 0.0–0.25 | "In progress." / "Threshold: 25% met." / "Moving." |
| 0.25–0.50 | "Threshold: halfway." / "Progress is being tracked." / "Continuing." |
| 0.50–0.75 | "Past halfway." / "Threshold: 75% met." / "The remainder is measurable." |
| 0.75–1.0 | "Nearly there." / "Final stretch." / "Threshold is close." |

---

## 11. Dead or stale copy (recommended removals)

*This section is currently empty. `consistencyMilestones` was removed in the same commit that landed the Dashboard Audit Card rewrites — six dead-code strings using the "consecutive days" framing the CMO retracted from the strategy.*

---

## Coverage notes

**Where this inventory is strong:**
- All CopyBank.swift content (100% coverage)
- All NotificationService.Copy content (100% coverage)
- Major brand-load-bearing surfaces: onboarding screens 1–4 and 14, active session, session complete, dashboard primary card, consequence confirmation, settings notification + sound rows, community sheet, invite errors
- Wave 2 additions clearly marked as `pending-brand-review`

**Where this inventory has gaps:**
- **Fitness exit option cards** — the two choice cards in `FitnessExitDecisionView` (charity vs carry-forward) not fully read.
- **`AuditQuestionBank.swift`** — structural mention only. The per-platform question + context + commitment text is editorial-heavy and warrants its own pass.
- **Permission denied / error states** — partial coverage. Bank linking errors, HealthKit denied state, etc.
- **Worthy Habits cards** — `DashboardHabitCard.swift` and `HabitsView.swift` strings not inventoried.
- **Schedules / Calendar** — `ScheduleEditorView`, `ScheduleListView`, `PresetsManagementView` not inventoried.
- **Re-authorization modal** — `ReAuthorizationModalView` strings not inventoried (rare-surface, high-stakes).
- **Subscription paywall labels and plan strings** — same gap as Paywall section above.

**Recommended next pass:** Worthy Habits + Audit question bank + Fitness exit option cards. Paywall coverage was closed in the same batch as the consequence cluster (Section 1.10 fully inventoried — every Paywall string now flagged `pending-brand-review` for CMO).

---

## Open issues

*No open issues. The `.owed` detail string was resolved in a follow-up CMO pass — see commit history.*
