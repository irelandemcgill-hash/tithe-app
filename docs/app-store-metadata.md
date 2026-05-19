# App Store Connect Metadata — Tithe

Ready to paste into App Store Connect. All fields below.

---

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
| **Category** | Productivity |
| **Secondary Category** | Health & Fitness |
| **Content Rights** | Does not contain third-party content |
| **Age Rating** | 4+ (no objectionable content) |

---

## Pricing

| Field | Value |
|-------|-------|
| **Price** | Free (with in-app subscriptions) |
| **In-App Purchases** | Monthly ($4.99/mo), Annual ($39.99/yr), 14-day free trial |

---

## Version Information

### Subtitle (30 characters max)
```
Focus with real consequences.
```

### Promotional Text (170 characters max — can be updated without a new build)
```
Set a focus session. Choose your consequence. If you break early, it happens — money moves to savings, goes to charity, or you earn your unlock through movement.
```

### Description (4000 characters max)
```
Tithe is a focus app with real stakes.

Choose how long you want to focus. Choose what happens if you break early. Then begin — and your selected apps are blocked until the timer ends.

If you stay focused, nothing happens. You simply get your time back.

If you break early, your tithe is due:

- Your Future — money moves from your checking to your savings account
- A Worthy Cause — a donation goes to the charity of your choice
- Your Wellbeing — your apps stay locked until you hit a fitness goal

This isn't a game. There are no streaks to protect, no badges to collect, no leaderboards to climb. Just you, a timer, and a commitment you made to yourself.

HOW IT WORKS

1. Set your session — 15, 25, 45, 60, or 90 minutes
2. Choose your consequence — savings, charity, or fitness
3. Begin — selected apps are blocked using Screen Time
4. Stay focused or pay your tithe

WORTHY HABITS

Take a short values quiz and Tithe recommends daily habits aligned with what matters most to you. Check them off right from the dashboard — no separate app needed.

BUILT FOR TRUST

Your bank connections are handled by Plaid and Dwolla — the same infrastructure used by Venmo, Robinhood, and thousands of financial apps. Tithe never sees your bank credentials. Money only moves between your own accounts.

We don't track you. No analytics SDKs, no advertising, no behavioral data collection. Your blocked app list never leaves your device.

COMMUNITY

See how many people are focusing right now. Connect with friends via invite link. No social pressure — just quiet solidarity.

SUBSCRIPTION

Tithe requires a subscription after a 14-day free trial.
- Monthly: $4.99/month
- Annual: $39.99/year (save 33%)

Payment is charged to your Apple ID account at confirmation of purchase. Subscription automatically renews unless canceled at least 24 hours before the end of the current period. Your account will be charged for renewal within 24 hours prior to the end of the current period. You can manage and cancel your subscriptions in your Account Settings on the App Store after purchase.

Terms of Service: https://app.takeyourtithe.com/terms
Privacy Policy: https://app.takeyourtithe.com/privacy
```

### Keywords (100 characters max, comma-separated)
```
focus,timer,screen time,block apps,productivity,concentration,deep work,habits,savings,discipline
```

### What's New in This Version
```
First release.
```

### Support URL
```
https://app.takeyourtithe.com
```

### Marketing URL
```
https://app.takeyourtithe.com
```

### Privacy Policy URL
```
https://app.takeyourtithe.com/privacy
```

---

## Encryption Compliance

**Does your app use encryption?** Yes

**Does your app qualify for any of the exemptions provided in Category 5, Part 2 of the U.S. Export Administration Regulations?** Yes

**Does your app implement any encryption algorithms that are proprietary or not accepted as international standards?** No

**Does your app use or access government-owned encryption?** No

> Tithe uses HTTPS (TLS) for network communication only. This qualifies for the standard encryption exemption. No export compliance documentation is required.

---

## App Review Notes

```
Tithe uses Screen Time (FamilyControls) to block apps during focus sessions. This requires the user to authorize Family Controls on first launch.

The app connects to bank accounts via Plaid Link for the savings consequence feature. In sandbox/review mode, you can use Plaid's test credentials:
- Institution: "First Platypus Bank"
- Username: user_good
- Password: pass_good

The fitness consequence uses HealthKit to read step count, active calories, and exercise minutes.

Subscription is required after a 14-day free trial.

Contact: support@takeyourtithe.com
```

---

## Screenshots Needed

| Device | Size | Count |
|--------|------|-------|
| iPhone 16 Pro Max | 6.7" | 6-10 |
| iPhone SE (3rd gen) | 4.7" | 6-10 (optional but recommended) |

### Suggested Screenshot Sequence
1. **Dashboard** — dark mode, showing focus card with "25 min" and consequence line
2. **Active Session** — timer counting down, progress bar, motivational quote
3. **Session Complete** — "Complete." screen with minutes earned back
4. **Worthy Habits** — values quiz result or daily habits checklist
5. **Consequence Choice** — onboarding screen showing three paths (Future/Cause/Wellbeing)
6. **Community** — aggregate stats showing people focusing now
