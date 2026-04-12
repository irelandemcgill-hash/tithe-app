# TITHE: APP STORE METADATA

## App Name
Tithe

## Subtitle (30 characters max)
Focus with intention.

## Category
Primary: Productivity
Secondary: Health & Fitness

## Price
Free (with subscription)

---

## Description

Your attention has value. Tithe protects it.

Tithe blocks distracting apps during your focus sessions. If you break focus early, your attention is redirected toward something that matters: your savings, a cause you believe in, or your physical wellbeing.

Three ways to redirect your attention:

Future: A transfer moves to your savings account.
Cause: A donation goes to a nonprofit you selected.
Wellbeing: A fitness challenge is logged through Apple Health.

The result is the same. Nothing is wasted. Every lapse becomes proof that your time still went somewhere worthwhile.

Tithe is built on one principle: never punish, always elevate. The app carries no guilt mechanics, no shame loops, no gamified streaks designed to manufacture anxiety. It is a calm, composed system that holds your attention where you placed it and redirects it with purpose when it drifts.

Features:
- Focus sessions with a clean countdown timer
- App blocking during active sessions (via Screen Time)
- Three tithe methods: savings, charity, fitness
- Bank connection via Plaid for automatic savings transfers
- Curated nonprofit selection through Every.org
- HealthKit integration for workout-based tithes
- Scheduled focus windows with per-day-of-week recurrence
- Quick Focus for ad-hoc sessions with a scroll-wheel duration picker
- Calendar integration that auto-starts sessions from confirmed events
- Community tab with aggregate focus stats and friends list
- Invite friends via link to see who is in session
- Paginated session history grouped by date
- Per-category notification controls
- Session stats, streaks, and weekly activity
- Notifications that speak to your higher self

Designed for people who are productive but overstimulated. For those who do not need another productivity tool that talks at them, but a system that speaks with them.

---

## Promotional Text (170 characters max)
Your attention has value. Tithe blocks distractions during focus sessions and redirects any lapse toward your savings, a cause, or your fitness.

## Keywords (100 characters max)
focus,block,distraction,productivity,savings,charity,fitness,screentime,attention,tithe,wellbeing

---

## What's New (Version 1.0)
Tithe is here. Set your first focus session. Choose your tithe method. Begin.

## What's New (Version 2.0)
Scheduled focus windows. Calendar integration. A Community tab where you can see who is in session alongside you. Invite friends, track collective stats, and hold each other accountable. Session history. Per-category notification controls. Your table is set.

---

## App Store Screenshots: Suggested Sequence

1. Dashboard with Quick Focus wheel (dark mode): "Your attention, held."
2. Tithe method picker: "Three ways to redirect."
3. Shield screen with rotating quote: "Your higher self, speaking."
4. Community tab with aggregate stats: "See who is at the table."
5. Session history grouped by date: "Proof of your focus."
6. Scheduled focus windows: "Set it. Forget it. Show up."

---

## App Preview Video: Suggested Structure (15-30 seconds)

Open on the countdown ring. Session starts. Timer runs. Cut to the shield screen with a rotating quote. Session ends. Stats update. Close on the tagline: "Your attention has value."

---

## Age Rating
4+ (no objectionable content)

## Copyright
© 2026 Ireland McGill

---

## Review Notes

These notes address anticipated review flags for Tithe v1.0.

### Financial Mechanism / Savings Transfers

The consequence system is user-configured during onboarding. The user explicitly chooses their tithe method (savings, charity, or fitness) before any session begins. No action is taken without prior consent.

Tithe is not a loan product, a penalty system, or a product that charges users without their knowledge. The user selects a consequence and acknowledges it. The consequence is triggered only if the user breaks focus early — and even then, only if they confirm the early exit through a separate confirmation step.

The savings transfer feature in v1.0 uses Plaid Sandbox exclusively. No real ACH transfers are processed. The backend Cloud Function initiates mock transfers within Plaid's sandbox environment only. No live banking credentials are used. No real money moves.

Plaid is used solely to display the user's linked institution name and masked account number. No account balance data is read. No transaction data is accessed.

### Screen Time / Family Controls Entitlement

Family Controls is used for the user's own device, by the user, for the user. There is no child account involvement, no parental monitoring, and no MDM or enterprise profile dependency.

The user selects which of their own apps to block during focus sessions using the standard FamilyActivitySelection picker. Blocking applies only to the user's active session on their own device. The app is designed for adults who want self-imposed accountability.

Session monitoring begins when the user taps Start and ends when the session completes or the user confirms an early exit. The app does not monitor activity outside of explicitly started focus sessions.

### Plaid Integration

- The Plaid Link flow runs client-side using the official Plaid Link iOS SDK.
- The public token returned by Plaid Link is sent to the app's Firebase Cloud Function backend for server-side exchange.
- The access token is never returned to the client. It is stored only in the secure backend environment.
- The Plaid Transfer product is sandbox-only in v1.0. No live transfers are executed.
- A production Plaid application with Auth and Transfer product approval will be obtained before v2.0 launch.

### Community Tab

The Community tab displays aggregate focus statistics and a friends list with live session status. All data is sourced from Firestore.

- `isInSession` is written exclusively by a server-side Cloud Function. The iOS client never writes this field. Firestore security rules explicitly deny client writes to `isInSession`.
- Aggregate stats use distributed counters aggregated by a scheduled Cloud Function every 5 minutes.
- Invite links use Universal Links (`tithe.app/invite/{token}`). Tokens expire after 48 hours.
- A pre-seeded reviewer account ensures the Community tab displays live data during review.

### Subscription

Tithe uses StoreKit 2 with a 14-day free trial that auto-converts to a paid subscription.

- Monthly: $9.99/month
- Annual: $79.99/year (framed as "4 months free")
- Post-trial hard wall: no new sessions can be started, but existing session history remains viewable.
- Day 12 upsell push notification for the annual plan.

### Demo Instructions for Reviewers

To test the full app:

1. Launch the app and complete onboarding. Any tithe method may be selected:
   - **Your Future** (savings): You will be prompted to connect a bank via Plaid. Select any sandbox institution (e.g., "First Platypus Bank"). Plaid Link sandbox institutions require username `user_good` and password `pass_good`.
   - **A Worthy Cause** (charity): Browse and select a charity from the list.
   - **Your Wellbeing** (fitness): Fitness goal will be configured automatically based on your HealthKit step data.

2. From the Dashboard, use the scroll wheel to set a duration, then tap Start Focus to begin a session. Set any duration (minimum 1 minute for review purposes).

3. When prompted, approve the Screen Time authorization dialog ("Allow Tithe to manage Screen Time"). This is required for app blocking to work. Approve it to proceed.

4. During an active session, open a blocked app to see the branded shield with a rotating quote. Long press to reveal the "Take My Tithe" CTA. Tap to trigger the consequence flow. Confirm the early exit.

5. The consequence is triggered. For the savings method, a sandbox transfer record is created. For charity, a donation entry is logged. For fitness, a HealthKit step goal is set.

6. Navigate to Settings > Session History to view past sessions grouped by date.

7. Tap the Community tab (person.2 icon) to view aggregate stats and the friends list. The pre-seeded reviewer account ensures live data is visible.

8. Tap the invite button to generate an invite link and test the share sheet.

The app will not charge any real money. Plaid Sandbox is used exclusively. Family Controls authorization is required to enable app blocking. Please approve the Screen Time prompt when it appears.
