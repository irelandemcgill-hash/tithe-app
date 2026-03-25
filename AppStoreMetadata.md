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

---

## App Store Screenshots: Suggested Sequence

1. Countdown ring (dashboard, dark mode): "Your attention, held."
2. Tithe method picker: "Three ways to redirect."
3. Focus session in progress: "Nothing wasted."
4. Stats and streak view: "Proof of your focus."
5. Shield screen with rotating quote: "Your higher self, speaking."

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

### Demo Instructions for Reviewers

To test the full consequence flow:

1. Launch the app and complete onboarding. Any tithe method may be selected:
   - **Your Future** (savings): You will be prompted to connect a bank via Plaid. Select any sandbox institution (e.g., "First Platypus Bank"). Plaid Link sandbox institutions require username `user_good` and password `pass_good`.
   - **A Worthy Cause** (charity): Browse and select a charity from the list.
   - **Your Wellbeing** (fitness): Fitness goal will be configured automatically based on your HealthKit step data.

2. From the Dashboard, tap the start button to begin a focus session. Set any duration (minimum 1 minute for review purposes).

3. When prompted, approve the Screen Time authorization dialog ("Allow Tithe to manage Screen Time"). This is required for app blocking to work. Approve it to proceed.

4. During an active session, tap the early exit button (red X) to trigger the consequence flow. A confirmation sheet will appear. Confirm the early exit.

5. The consequence is triggered. For the savings method, a sandbox transfer record is created. For charity, a donation entry is logged. For fitness, a HealthKit step goal is set.

6. Navigate to Settings > Tithe History to view the logged consequence record.

The app will not charge any real money. Plaid Sandbox is used exclusively for v1.0. Family Controls authorization is required to enable app blocking — please approve the Screen Time prompt when it appears.
