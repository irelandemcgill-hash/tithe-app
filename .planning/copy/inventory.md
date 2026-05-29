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

Strings added or changed in Wave 2 that have not had a brand pass. CMO clears by approving or rewriting.

| Surface | Item | Status |
|---------|------|--------|
| Dashboard | `DashboardAuditCard` strings (3 states × 2 lines + chevron) | `cleared` — 6 strings rewritten by CMO, 5 approved as-is, shipped in next commit |
| SessionCompleteView | Fitness terminal copy (hero words + detail lines, both variants) | `cleared` — 4 strings rewritten by CMO, shipped |
| InviteLinkView | Cap-exhausted state ("No invites remaining", "Extend an Invitation", "Complete an Algorithm Audit to earn another invitation") | `pending-brand-review` |
| InviteLinkView | Remaining-invites caption format ("N of 3 invitations remaining") | `pending-brand-review` |
| Community toast (error) | Five invite error strings | `pending-brand-review` |
| Settings | "Session Sounds" toggle label | `pending-brand-review` |
| Settings | "Session Reminders" toggle label (renamed from "Consistency") | `pending-brand-review` |
| ConsequenceConfirmationView | Title + detail per outcome | `cleared` — 5 strings rewritten by CMO (3 titles + 2 details), 3 strings approved as-is (fallback title + empty detail + Continue button). One open: `.owed` detail held pending CMO revision (mechanic verification surfaced). |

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

**Surface:** Trial start. Brand-critical conversion moment. **CMO explicitly named as non-unilateral. All strings on this surface require CMO review before TestFlight.**

**Layout:** Headline → trial timeline (3-node visualization) → two inline plan cards → CTA → fine print → Restore Purchases link. Monthly pre-selected; annual shows "4 months free" detail. Trial duration: 14 days.

#### 1.10.1 Headline

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Headline (two-line) | On appear | `inline @ Screen13_Paywall.swift:37` | `pending-brand-review` | "14 days. Full access.\nNo commitment." |

#### 1.10.2 Trial timeline (3-node visual sequence)

| Element | Source | Status | String |
|---------|--------|--------|--------|
| Node 1 title | `inline @ Screen13_Paywall.swift:177` | `pending-brand-review` | "Today" |
| Node 1 subtitle | `inline @ Screen13_Paywall.swift:178` | `pending-brand-review` | "Full access begins" |
| Node 2 title | `inline @ Screen13_Paywall.swift:187` | `pending-brand-review` | "Day 13" |
| Node 2 subtitle | `inline @ Screen13_Paywall.swift:188` | `pending-brand-review` | "Reminder sent" |
| Node 3 title | `inline @ Screen13_Paywall.swift:197` | `pending-brand-review` | "Day 14" |
| Node 3 subtitle | `inline @ Screen13_Paywall.swift:198` | `pending-brand-review` | "Trial ends" |
| Timeline a11y label (concatenated, VoiceOver) | `inline @ Screen13_Paywall.swift:203` | `pending-brand-review` | "Trial timeline: Today full access begins, Day 13 reminder sent, Day 14 trial ends" |

#### 1.10.3 Plan cards (two inline cards, monthly pre-selected)

| Card | Element | Source | Status | String |
|------|---------|--------|--------|--------|
| Monthly | Title | `inline @ Screen13_Paywall.swift:55` | `pending-brand-review` | "Monthly" |
| Monthly | Price (dynamic from StoreKit, fallback shown) | `inline @ Screen13_Paywall.swift:56` | `pending-brand-review` | StoreKit `monthlyProduct.displayPrice` / fallback `"$9.99"` |
| Monthly | Period suffix | `inline @ Screen13_Paywall.swift:57` | `pending-brand-review` | "/month" |
| Monthly | Detail line (none) | n/a | n/a | (no detail string on monthly card) |
| Annual | Title | `inline @ Screen13_Paywall.swift:65` | `pending-brand-review` | "Annual" |
| Annual | Price (dynamic from StoreKit, fallback shown) | `inline @ Screen13_Paywall.swift:66` | `pending-brand-review` | StoreKit `annualProduct.displayPrice` / fallback `"$79.99"` |
| Annual | Period suffix | `inline @ Screen13_Paywall.swift:67` | `pending-brand-review` | "/year" |
| Annual | Detail line | `inline @ Screen13_Paywall.swift:68` | `pending-brand-review` | "4 months free" |
| (Either) | A11y hint | `inline @ Screen13_Paywall.swift:285` | `pending-brand-review` | "Double tap to select this plan" |

#### 1.10.4 Primary CTA + fine print + restore

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Primary CTA | Tap to purchase selected plan | `inline @ Screen13_Paywall.swift:84` | `pending-brand-review` | "Start my free trial" |
| Fine print (with product) — *variable price + period* | Always visible | `inline @ Screen13_Paywall.swift:166` | `pending-brand-review` | "Your card will be charged \(price)/\(period) after 14 days. Cancel anytime in Settings before then." |
| Fine print (fallback — when StoreKit product unavailable) | Conditional | `inline @ Screen13_Paywall.swift:168` | `pending-brand-review` | "Your card will be charged $9.99/month after 14 days. Cancel anytime in Settings before then." |
| Restore link | Tap to restore prior purchase | `inline @ Screen13_Paywall.swift:123` | `pending-brand-review` | "Restore purchases" |

#### 1.10.5 Purchase failure alert (system alert)

| Element | Trigger | Source | Status | String |
|---------|---------|--------|--------|--------|
| Alert title | Purchase throws / returns error | `inline @ Screen13_Paywall.swift:147` | `pending-brand-review` | "Purchase Failed" |
| Alert dismiss button | Tap | `inline @ Screen13_Paywall.swift:148` | `pending-brand-review` | "OK" |
| Alert message body | Dynamic — `subscriptionService.purchaseError` or `error.localizedDescription` from StoreKit | `inline @ Screen13_Paywall.swift:150` | `pending-brand-review` | *system-provided StoreKit error text* — not a Tithe-authored string; surface is brand-touching but content is upstream |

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
| Owed | `outcome=.owed` (any method) | `inline @ ConsequenceConfirmationView.swift:118` (title) / `:138` (detail) | title `current` (rewritten by CMO); detail `held-pending-cmo-revision` — see open issues below | "not completed." | "Recorded." *(holding — CMO's proposed "the amount carries to your next session." was rejected because there is no automatic retry mechanic for .owed financial consequences in the codebase)* |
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
| Notification toggle 2 (renamed Wave 2) | Tap | `inline @ SettingsView.swift:547` | `pending-brand-review` | "Session Reminders" |
| Notification toggle 3 | Tap | `inline @ SettingsView.swift:552` | `current` | "Summaries" |
| Notification toggle 4 | Tap | `inline @ SettingsView.swift:561` | `current` | "Subscription" |
| Sound toggle (new Wave 2) | Tap | `inline @ SettingsView.swift:576` | `pending-brand-review` | "Session Sounds" |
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
| Remaining-invites caption (variable, singular/plural) | When loaded | `inline @ InviteLinkView.swift:165` (`remainingInvitesText`) | `pending-brand-review` | "\(remaining) of \(limit) invitation\|invitations remaining" |
| Generate button label (default) | Cap available | `inline @ InviteLinkView.swift:119` | `pending-brand-review` | "Extend an Invitation" |
| Generate button label (exhausted) | Cap at 0 | `inline @ InviteLinkView.swift:116` | `pending-brand-review` | "No invites remaining" |
| Share button label | After generation | `inline @ InviteLinkView.swift:86` | `current` | "Share Invite" |
| Share message prefix | iOS share sheet content | `inline @ InviteLinkView.swift:149` | `current` | "Join me on Tithe. \(url)" |
| A11y hint (exhausted) | VoiceOver | `inline @ InviteLinkView.swift:134` | `pending-brand-review` | "Complete an Algorithm Audit to earn another invitation" |
| Generate button label (legacy fallback) | Per `CopyBank.Community.inviteButtonTitle` (not currently used at site — *coverage note: confirm if dead*) | `CopyBank.Community.inviteButtonTitle` | `under-review` | "Generate Invite Link" |

### 7.4 Community error toasts (Wave 2 — B7)

**Trigger:** Any of these surface as a destructive-colored toast for 4 seconds when the Cloud Function returns an error.

**Source:** `inline @ CommunityService.swift:267-274` (`inviteErrorMessage(from:)`)

| Error code | Status | String |
|------------|--------|--------|
| `invite-limit-reached` | `pending-brand-review` | "No invites remaining." |
| `invalid-token` | `pending-brand-review` | "That invite link isn't recognized." |
| `token-already-used` | `pending-brand-review` | "That invite has already been used." |
| `token-expired` | `pending-brand-review` | "That invite has expired." |
| `cannot-connect-to-self` | `pending-brand-review` | "You can't invite yourself." |
| Other / unknown | `pending-brand-review` | "Something went wrong. Try again." |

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

### `ConsequenceConfirmationView` `.owed` detail string

**Status:** `held-pending-cmo-revision`

**Current product behavior** (verified against `ConsequenceService.swift` and `SessionService.swift`):
- `.owed` records sit in `ConsequenceStore` as an append-only log.
- There is **no automatic retry mechanic** for failed financial consequences. A failed ACH transfer or aborted donation does NOT re-attempt at next session start.
- The only "carry-forward" mechanic in the codebase is the fitness debt (`FitnessDebt`, 3-day carry-forward for wellbeing sessions). That mechanic surfaces in `SessionCompleteView` for `.fitnessConsequenceExpired`, NOT in `ConsequenceConfirmationView`.

**Why this matters:** the CMO's proposed `.owed` detail revision (`"the amount carries to your next session."`) assumed an automatic retry mechanic. That claim would ship inaccurate copy.

**Action:** CMO has been sent the mechanic verification with a request for a revised string. Holding current `"Recorded."` until the revision lands. Inline `TODO(copy/owed-detail):` comment in source explains the hold.
