> **STALE, DO NOT SUBMIT (marked 2026-09-19).** This draft predates the September design law and the removal of the Dwolla rail; it states things the app no longer does (Dwolla ACH, an Apple Watch-verified workout, "Invite-only", "No transaction history is accessed") and uses banned or retired words. Current proposals and the evidence: `.planning/brand/app-store/2026-09-19-category-benchmark-and-listing-proposals.md`. The text below is kept as history.

# TITHE: APP STORE METADATA

## App Record Setup

| Field | Value |
|-------|-------|
| **Platform** | iOS |
| **Name** | Tithe |
| **Primary Language** | English (U.S.) |
| **Bundle ID** | `com.takeyourtithe.tithe` |
| **SKU** | `tithe-ios-v1` |

---

## App Information

| Field | Value |
|-------|-------|
| **Primary Category** | Productivity |
| **Secondary Category** | Lifestyle |
| **Content Rights** | Does not contain third-party content |
| **Age Rating** | **17+** — set to match the Terms of Service, which require members to be 18 or older. A 4+ rating contradicted that on its face for an app that moves real money; 17+ is the highest rating Apple offers. (Corrected 2026-07-24.) |

---

## Pricing

| Field | Value |
|-------|-------|
| **Price** | Free (with in-app subscriptions) |
| **Monthly** | $9.99/month (Apple Tier 10) |
| **Annual** | $79.99/year (Apple Tier 80) |
| **Free Trial** | 14 days |

---

## Copyright

© 2026 Take Your Tithe LLC

---

## Subtitle (30 characters max)

```
Attention priced. Stakes set.
```

## Promotional Text (170 characters max)

```
A focus app for people who don't need another focus app. Your time has a price now.
```

## Keywords (100 characters max)

```
focus,attention,intention,screen time,habit,mindfulness,presence,deep work,productivity,discipline
```

---

## Description (4000 characters max)

```
Your attention always goes somewhere. Tithe makes sure it goes somewhere worthy.

Every day, the world profits from your distraction, your scrolls, your clicks, your wandering focus. Tithe is built on a different principle: that your attention is a form of capital, and it should always earn.

This isn't another focus app. It's a tool for people who understand that where attention goes, value follows.

HOW IT WORKS

Before you begin a focus session, you choose three destinations: personal savings, charitable giving, or physical movement.

If you're tempted to break focus early, your attention doesn't disappear into the void. It redirects. A transfer to your own savings account. A donation to a cause you believe in through Every.org. A fitness activity logged through Apple HealthKit.

The mechanic is simple. The effect compounds. Over time, distraction stops being a leak and becomes a redirect toward something you've chosen to value.

WHAT YOU BUILD

Wealth while you build focus. Support for causes that matter. A body that moves when your mind wanders.

Tithe doesn't gamify your attention or guilt you into productivity. It treats focus as a choice with consequences you control, and benefits you keep.

WHO THIS IS FOR

All are invited. Not all will stay.

Tithe is for those who know what their attention is worth. Who understand that focus isn't discipline, it's allocation. Who are willing to attach stakes to their sessions because they know clarity has a price, and they're ready to pay it.

If you need an app to convince you your time matters, this isn't it.

14 days. Full access. No commitment.

Your attention is already going somewhere. Make sure it's somewhere worthy.

Tithe requires a subscription after a 14-day free trial.
Monthly: $9.99/month
Annual: $79.99/year (save 33%)

Payment is charged to your Apple ID account at confirmation of purchase. Subscription automatically renews unless canceled at least 24 hours before the end of the current period. Your account will be charged for renewal within 24 hours prior to the end of the current period. You can manage and cancel your subscriptions in your Account Settings on the App Store after purchase.

Terms of Service: https://takeyourtithe.com/terms
Privacy Policy: https://takeyourtithe.com/privacy
```

---

## Features

- Focus sessions with a clean countdown timer
- App blocking during active sessions (via Screen Time)
- Three tithe methods: savings, charity, fitness
- Bank linking via Plaid (verification); savings transfers via Dwolla (ACH)
- Curated nonprofit selection through Every.org
- HealthKit integration for workout-based tithes
- Scheduled focus windows with per-day-of-week recurrence
- Quick Focus for ad-hoc sessions with a scroll-wheel duration picker
- Calendar integration that auto-starts sessions from confirmed events
- Community tab with aggregate focus stats and friends list
- Invite friends via link to see who is in session
- Paginated session history grouped by date
- Per-category notification controls
- Session stats and weekly activity
- Algorithm Audit for platform awareness
- Notifications that speak to your higher self

---

## What's New

### Version 1.0
Tithe is here. Set your first focus session. Choose your tithe method. Begin.

### Version 2.0
Scheduled focus windows. Calendar integration. A Community tab where you can see who is in session alongside you. Invite friends, track collective stats, and hold each other accountable. Session history. Per-category notification controls. Your table is set.

---

## App Store Screenshots

| Device | Size | Count |
|--------|------|-------|
| iPhone 16 Pro Max | 6.7" | 6-10 |
| iPhone SE (3rd gen) | 4.7" | 6-10 (optional) |

### Suggested Sequence
1. Dashboard with Quick Focus wheel (dark mode): "Your attention, held."
2. Tithe method picker: "Three ways to redirect."
3. Shield screen with rotating quote: "Your higher self, speaking."
4. Community tab with aggregate stats: "See who is at the table."
5. Session history grouped by date: "Proof of your focus."
6. Scheduled focus windows: "Set it. Forget it. Show up."

---

## App Preview Video (15-30 seconds)

Open on the countdown ring. Session starts. Timer runs. Cut to the shield screen with a rotating quote. Session ends. Stats update. Close on the tagline: "Your attention has value."

---

## Encryption Compliance

| Question | Answer |
|----------|--------|
| Does your app use encryption? | Yes |
| Qualifies for Category 5, Part 2 exemption? | Yes |
| Proprietary encryption algorithms? | No |
| Government-owned encryption? | No |

Tithe uses HTTPS (TLS) for network communication only. This qualifies for the standard encryption exemption. No export compliance documentation is required.

---

## URLs

| Field | URL |
|-------|-----|
| Support | https://app.takeyourtithe.com |
| Marketing | https://app.takeyourtithe.com |
| Privacy Policy | https://takeyourtithe.com/privacy |

---

## Review Notes

These notes address anticipated review flags.

<!--
  PROVIDER ARCHITECTURE (source of truth, confirmed against backend/functions/index.js):
    - PLAID = account linking + verification ONLY. createLinkToken / exchangePublicToken /
      verifyAccountOwnership (Identity Match) / createRelinkToken, plus a pre-transfer
      balance read (/accounts/balance/get).
    - DWOLLA = the ACH money-movement rail. createDwollaCustomer / createDwollaFundingSource /
      initiateDwollaTransfer / getDwollaTransferStatus. The iOS app's live savings path calls
      initiateDwollaTransfer + getDwollaTransferStatus.
  The legacy Plaid `initiateTransfer` export is dead (not called by the app) — cleanup candidate.

  ENVIRONMENT GATE: the sandbox-vs-production posture below is keyed to the DEPLOYED
  DWOLLA_ENV / PLAID_ENV. The ACTIVE section reflects the recommended TestFlight/initial-review
  posture: BOTH rails in sandbox, so the reviewer demo path (Plaid test creds
  user_good/pass_good) works end-to-end and no real money moves.

  >>> PRE-SUBMISSION CHECKLIST (confirm DEPLOYED values, not just local .env): <<<
    [ ] DWOLLA_ENV = sandbox   (local .env @ May 14: sandbox ✅ — matches ACTIVE)
    [ ] PLAID_ENV  = sandbox   (local .env @ May 14: PRODUCTION ⚠️ — MISMATCH)
        ^ If Plaid stays production, the reviewer cannot complete the savings
          demo (they will not link a real bank), and steps below break. Flip
          PLAID_ENV=sandbox + redeploy, OR adopt the production-Plaid reviewer
          workaround noted in "Demo Instructions" before submitting.
    Gen-2 functions bake .env at deploy time; verify deployed values via the
    Cloud Console (Functions > initiateDwollaTransfer > Variables) or gcloud,
    since `firebase functions:config:get` does NOT read Gen-2 env vars.
  A PRODUCTION variant of the financial section is staged below for the
  public-launch flip (both rails production).
-->

### Financial Mechanism / Savings Transfers — ACTIVE (sandbox posture)

The consequence system is user-configured during onboarding. The user explicitly chooses their tithe method (savings, charity, or fitness) before any session begins. No action is taken without prior consent.

Tithe is not a loan product, a penalty system, or a product that charges users without their knowledge. The user selects a consequence and acknowledges it. The consequence is triggered only if the user breaks focus early, and only if they confirm the early exit through a separate confirmation step.

The savings transfer flow uses two providers. **Plaid** links and verifies the user's bank account (institution name, masked account number, account-ownership Identity Match, and a balance check). **Dwolla** is the ACH transfer rail that moves money between the user's own accounts.

In this build, the Dwolla transfer rail runs in **sandbox** (`DWOLLA_ENV=sandbox`). No real ACH transfers are processed and no real money moves — transfers are executed against Dwolla's sandbox with mock funding sources. No live banking credentials are used to move funds.

Plaid reads the linked account's institution name, masked account number, account-ownership signal (Identity Match), and available balance (used to confirm sufficient funds before a transfer is attempted). No transaction history is accessed.

<!--
### Financial Mechanism / Savings Transfers — PRODUCTION VARIANT (paste over ACTIVE when DWOLLA_ENV=production)

The consequence system is user-configured during onboarding. The user explicitly chooses their tithe method (savings, charity, or fitness) before any session begins. No action is taken without prior consent.

Tithe is not a loan product, a penalty system, or a product that charges users without their knowledge. The user selects a consequence and acknowledges it. The consequence is triggered only if the user breaks focus early, and only if they confirm the early exit through a separate confirmation step.

The savings transfer flow moves real money between the user's own linked accounts via ACH. **Plaid** links and verifies the bank account (institution name, masked account number, account-ownership Identity Match, and a pre-transfer balance check). **Dwolla**, a licensed money-transfer provider, executes the ACH transfer. Every transfer carries NACHA Proof of Authorization (user UID, session ID, amount, timestamp, and the authorization text the user accepted), recorded server-side in Firestore.

Real ACH transfers are processed (`DWOLLA_ENV=production`). Money moves only after: (1) the user pre-selected the savings method and amount, (2) the user broke a focus session early, and (3) the user confirmed the early exit through a separate confirmation step. The app never charges the user without this chain of explicit, prior, user-initiated consent.
-->


### Screen Time / Family Controls Entitlement

Family Controls is used for the user's own device, by the user, for the user. There is no child account involvement, no parental monitoring, and no MDM or enterprise profile dependency.

The user selects which of their own apps to block during focus sessions using the standard FamilyActivitySelection picker. Blocking applies only to the user's active session on their own device. The app is designed for adults who want self-imposed accountability.

Session monitoring begins when the user taps Start and ends when the session completes or the user confirms an early exit. The app does not monitor activity outside of explicitly started focus sessions.

### Guideline 4.10 — Monetizing built-in capabilities (Screen Time API)

Tithe's subscription does not monetize Apple's Screen Time / Family Controls API. The subscription ($9.99/month or $79.99/year) pays for the full Tithe service: the focus-session system, the consequence engine (savings via ACH, charitable giving, and Apple HealthKit-verified fitness), the Algorithm Audit, scheduling, and the invite-only community. App blocking via the Screen Time API is one mechanism within that service — used on the user's own device for self-imposed accountability — not a standalone paid feature. The API is free to use within the app; the subscription is for the surrounding product and content.

### Guideline 3.2.1(viii) — Financial-services submission entity

Tithe is a technology platform, not the financial institution that performs money movement. ACH transfers are executed by **Dwolla, Inc.**, a licensed money-transfer provider; bank linking and verification are performed by **Plaid**. Tithe never holds, custodies, or moves user funds directly. The savings consequence is a **me-to-me ACH transfer between the user's own two linked accounts** (checking → savings) via Dwolla; charitable giving routes through **Every.org** (the user completes the donation on Every.org's own checkout — it never touches Dwolla, and Tithe never handles the funds). Tithe provides no loans, investing, trading, or management of third-party funds. (If review requires the submitting entity to be the licensed institution, we will engage Apple Developer Relations; state money-transmitter licensing is under separate counsel review.)

### Bank Linking & Transfers (Plaid + Dwolla)

- The Plaid Link flow runs client-side using the official Plaid Link iOS SDK.
- The public token returned by Plaid Link is sent to the app's Firebase Cloud Function backend for server-side exchange.
- The access token is never returned to the client. It is stored only in the secure backend environment.
- Plaid is used for account linking and verification: institution name, masked account number, account-ownership Identity Match, and a pre-transfer available-balance check. Plaid does not move money in this app.
- Dwolla is the ACH transfer rail that moves funds between the user's own accounts. In this build the Dwolla rail runs in **sandbox** (`DWOLLA_ENV=sandbox`) — no live transfers execute and no real money moves. (For the production launch, `DWOLLA_ENV=production` enables real ACH with NACHA Proof of Authorization recorded server-side; see the production variant in the Financial Mechanism section.)

### Community Tab

The Community tab is a Tithe-authored, read-only editorial feed: editorial cards (title + short excerpt, with card imagery where available) that open into a full-text reader, plus one rotating Tithe-authored quote card. An anonymous aggregate count of members practicing this week is displayed; no per-member data is visible. There is no user-generated content of any kind — no posting, comments, likes, profiles, or messaging. The only outbound action is the system share sheet.

- Content is published exclusively by Tithe via the Firebase Admin SDK into a read-only Firestore collection (`communityPosts`); security rules deny all client writes unconditionally. This is first-party editorial content, not UGC.
- The build also bundles the same pieces as a local fallback, so the tab renders even offline or before first fetch.
- The aggregate count is a single server-computed number (read-only `stats/global` document; client writes denied by security rules). It carries no names, no per-member activity, no history, and no trends. If the server value is absent or stale, the line is simply not rendered.
- Friends lists and invite links are NOT part of this release — that social layer is deferred to a post-launch update and does not render anywhere in this build.

### Subscription

Tithe uses StoreKit 2 with a 14-day free trial that auto-converts to a paid subscription.

- Monthly: $9.99/month
- Annual: $79.99/year
- Post-trial hard wall: no new sessions can be started, but existing session history remains viewable.

### Demo Instructions for Reviewers

To test the full app:

1. Launch the app and complete onboarding. Any tithe method may be selected. **For the fastest review path, choose A Worthy Cause (charity) or Your Wellbeing (fitness) — neither requires linking a bank account.**
   - **A Worthy Cause** (charity): Browse and select a charity from the list. No bank link required.
   - **Your Wellbeing** (fitness): Fitness goal is configured automatically from HealthKit step data. No bank link required.
   - **Your Future** (savings): You will be prompted to connect a bank via Plaid Link. This build runs Plaid in **sandbox** — select any sandbox institution (e.g., "First Platypus Bank") and use username `user_good`, password `pass_good`. No real bank credentials are needed and no real money moves (the Dwolla transfer rail is also in sandbox).

2. From the Dashboard, use the scroll wheel to set a duration, then tap Start Focus to begin a session. Set any duration (minimum 1 minute for review purposes).

3. When prompted, approve the Screen Time authorization dialog ("Allow Tithe to manage Screen Time"). This is required for app blocking to work. Approve it to proceed.

4. During an active session, open a blocked app to see the branded shield with a rotating quote. Long press to reveal the "Take My Tithe" CTA. Tap to trigger the consequence flow. Confirm the early exit.

5. The consequence is triggered. For the savings method, a Dwolla sandbox transfer record is created (no real money moves). For charity, a donation entry is logged. For fitness, a HealthKit step goal is set.

6. Navigate to Settings > Session History to view past sessions grouped by date.

7. Tap the Community tab (person.2 icon) to view the Tithe-authored editorial feed: editorial cards published by Tithe that open into a full-text reader. An anonymous aggregate count of members practicing this week is displayed; no per-member data is visible. Content is read-only — there is no user-generated content in this app.

8. Tap the share icon on any piece to test the system share sheet (shares the piece text only).

The app will not charge any real money in this build — the Dwolla transfer rail runs in sandbox. Plaid is used only to link and verify the bank account. Family Controls authorization is required to enable app blocking. Please approve the Screen Time prompt when it appears.

Contact: support@takeyourtithe.com
