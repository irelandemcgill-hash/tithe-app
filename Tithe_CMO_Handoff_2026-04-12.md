# Tithe — CMO Handoff
**Date:** April 12, 2026
**From:** Ireland McGill
**Status:** Code complete. Pre-launch.

---

## What Tithe Is

Tithe is a native iOS app that blocks distracting apps during focus sessions. If the user breaks focus early, their attention is redirected toward something worthy: their savings account, a charitable cause, or a fitness goal.

Neither option is a punishment. Both are positive outcomes.

**Tagline:** Your attention should always go somewhere worthy.

---

## Product Status

### The app is built.

All code is written, tested (197 tests passing), and the backend is deployed. We are in the final pre-launch phase: device testing, App Store asset creation, and submission.

| Milestone | Status |
|-----------|--------|
| Core blocking loop (sessions, shields, consequences) | Complete |
| Authentication (Sign in with Apple + email) | Complete |
| Subscription paywall (14-day trial, $9.99/mo or $79.99/yr) | Complete |
| Scheduled focus sessions + calendar integration | Complete |
| ACH savings transfers (Plaid, sandbox) | Complete |
| Session history + notification system | Complete |
| Community tab (stats, friends, invite links) | Complete |
| Backend (Firebase Cloud Functions, security rules) | Deployed |
| App Store submission | Pending |

---

## What the User Experiences

### Onboarding
1. Animated logo reveal
2. "The world profits from your attention every day. Tithe makes sure you do too."
3. Select apps to block
4. Choose redirect method (savings / charity / fitness)
5. Set amount or threshold
6. Grant permissions
7. Sign in with Apple
8. 14-day free trial begins

### Core Loop
- Set a focus duration (scroll wheel, 5-120 minutes) or use a recurring schedule
- Blocked apps show a branded shield with rotating quotes
- Long press to reveal "Take My Tithe" — the only way out
- Consequence fires: ACH transfer, charity donation, or fitness goal
- Session recorded to history

### Community Tab
- See collective focus stats (total hours, total redirected, active streaks, live members)
- Friends list with live "in session" status dots
- Invite friends via shareable link
- Private, invite-only. No feed, no social noise.

---

## Monetization

| Plan | Price | Framing |
|------|-------|---------|
| Monthly | $9.99/month | Standard |
| Annual | $79.99/year | "4 months free" (highlighted as recommended) |

- 14-day Apple-native free trial (opt-out, card on file, auto-converts)
- Post-trial hard wall: no new sessions, history viewable only
- Day 12 upsell: push notification + in-app modal with personalized trial stats
- CTA: "Start My Free Trial"

---

## Brand Identity

- **Aesthetic:** Heritage luxury / private club
- **Typography:** Cormorant Garamond (display), Inter (body)
- **Colors:** Court Green (#1B3A2D) primary, Ink (#0F0F0E) background, Cream accents
- **Voice:** Higher Self — composed, unhurried, direct. Never punish, always elevate.
- **Copy rules:** No em dashes. No emojis. No exclamation marks. "Redirect" in system language; "Tithe" in brand copy.

### Locked Copy

| Surface | Copy |
|---------|------|
| Welcome | For those who know what their attention is worth. |
| App-wide | Your attention should always go somewhere worthy. |
| Logo subheading | The world profits from your attention. It's time you did too. |
| Brand pillar | All are invited. Not all will stay. |
| Supporting | We don't decide who belongs. Your habits do. |
| Shield | The world profits from your attention every day. This is the hour it profits you. |
| Community empty state | This is a members' table. Invite someone worth sitting with. |

---

## App Store Listing

- **Name:** Tithe
- **Subtitle:** Focus with intention.
- **Categories:** Productivity (primary), Health & Fitness (secondary)
- **Age Rating:** 4+
- **Keywords:** focus, block, distraction, productivity, savings, charity, fitness, screentime, attention, tithe, wellbeing

### Screenshot Sequence (6 screens)
1. Dashboard with Quick Focus wheel — "Your attention, held."
2. Tithe method picker — "Three ways to redirect."
3. Shield screen with quote — "Your higher self, speaking."
4. Community tab with stats — "See who is at the table."
5. Session history — "Proof of your focus."
6. Scheduled focus windows — "Set it. Forget it. Show up."

**Screenshots need to be captured.** App is ready to run on device for this.

---

## Target Audience

Productivity-focused professionals who are productive but overstimulated. People who do not need another app that talks at them, but a system that speaks with them.

Not gamified. Not guilt-driven. Not another streak counter designed to manufacture anxiety.

---

## What's Left Before Launch

| Task | Owner | Status |
|------|-------|--------|
| Physical device test (Sign in with Apple + blocking loop) | Ireland | Pending |
| App Store screenshots (6 screens) | Marketing | Not started |
| App preview video (15-30 sec, optional) | Marketing | Not started |
| Connect tithe.app domain to Firebase Hosting | Ireland | Pending |
| Create App Store reviewer account + seed data | Ireland | Pending |
| Bump version to 2.0 in Xcode | Ireland | Pending |
| Archive + upload to TestFlight | Ireland | Pending |
| TestFlight beta testing | Team | Pending |
| App Store submission | Ireland | Pending |

---

## Key Links

- **App Store Connect:** Apple ID 6760127743
- **Firebase Console:** project `tithe-app-192e5`
- **Landing Page:** ~/TakeYourTithe/ (static HTML)
- **Brand World:** ~/Downloads/Tithe_Brand_World (1).docx
- **Marketing Checklist:** Tithe Marketing Checklist.xlsx
- **Decision Log:** ~/Downloads/Tithe_Decision_Log_v2.docx

---

## Feature Scope (what ships in v1)

**In:**
App blocking, savings/charity/fitness redirects, scheduled sessions, Quick Focus, calendar integration, community tab (aggregate stats + friends), invite links, session history, push notifications, StoreKit 2 paywall, Sign in with Apple

**Explicitly out:**
Investment accounts, full social graph, activity feed, Fitbit/Garmin, Android, widget, Watch app, Siri Shortcuts, AI recommendations, multiplayer focus, contacts import

**Deferred to post-launch:**
Algorithm Audit tool (per-platform questionnaire + commitment generator), onboarding revision
