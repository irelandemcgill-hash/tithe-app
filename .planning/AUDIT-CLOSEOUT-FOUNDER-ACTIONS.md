# Audit close-out — what is needed from you

**2026-07-31.** Everything I could close without you is closed and on `main`. What remains needs a decision, a lawyer, or a physical iPhone.

Ordered by what blocks what. Items 1 and 6 are the only ones touching Aug 1.

---

## Two corrections to my own audit first

**1. `"$10 moves to your savings."` is NOT shipped copy.** I listed it as a live string. It appears only inside a *code comment* at `TitheDesignSystem.swift:265`, quoting old copy while explaining a contrast decision. Nothing renders it. Drop it from the list.

**2. I under-weighted the charity line.** I framed the whole break-flow copy problem as savings-only, and therefore harmless while savings is dark. That was wrong. The `.cause` branch is **live on Aug 10** and it is inaccurate — see Item 1.

---

## ITEM 1 — Break-flow copy · **YOU + COUNSEL** · ~20 min

`ExitConfirmView.swift:46-55` picks one of three lines by method. Two are wrong.

### 1a. Charity — **LIVE Aug 10, this is the one that matters**

**Current:**
> "Goes to your chosen cause in 1 to 3 business days. You'll get a confirmation when it does."

**Why it's wrong:** Every.org resolves through the deep link during the session. `ConsequenceConfirmationView` even says *"the donation is complete."* on the very next screen, and `ConsequenceService` records `.owed` if the member doesn't finish within **five minutes** (`donationTimeoutInterval = 300`). Nothing takes 1-3 business days. The two screens contradict each other, and a member who reads the first one will wait days for a confirmation that already happened.

**My draft — approve, edit, or replace:**
> "You'll finish this with Every.org in a moment. It's done as soon as you are."

### 1b. Savings — dark at launch

**Current:**
> "Settles to your linked account in 1 to 3 business days. You'll get a confirmation when it does."

**Why it's wrong:** under self-transfer, Tithe initiates nothing. Nothing settles.

**My recommendation: do not rewrite this yet.** The honest sentence depends on the self-transfer flow (open bank → move → attest → Plaid verifies), and that UI does not exist. Writing copy now means guessing at a flow, and we would rewrite it when the flow ships. Leave it, keep savings dark, and write it with the screen.

**What I need:** just confirm you agree with deferring it.

### 1c. Fitness / default

**Current:**
> "Your tithe is on its way. You'll get a confirmation when it settles."

**Status: probably unreachable, needs 30 seconds of your knowledge.** This is the `default:` branch. `ExitConfirmView` presents only on `.earlyExitConfirm`, and the wellbeing path routes through `FitnessExitDecisionView` instead. If wellbeing genuinely never reaches this screen it is dead code and should be deleted rather than reworded.

**What I need:** confirm wellbeing never hits the money exit screen. If it can, I'll write an earn-back line instead.

---

## ITEM 2 — Destination-picker subtitle · **YOU** · ~2 min

`Screen9B_LinkAccounts.swift:133`

**Current:**
> "Choose where your money redirects when focus breaks."

**Why:** "your money redirects" is the same passive framing — money moving itself. Member-as-actor is the house rule now.

**My draft:**
> "Choose where you'll send it when focus breaks."

**What I need:** yes / edit.

---

## ITEM 3 — Paywall gate hardening · **YOU (decision only)** · ~5 min

**The situation:** the runtime gate (`TitheApp.swift:346`) fires only when `trialExpired` is true. `trialExpired` needs `trialStartDate`, which is written **only on a successful purchase**. So a member who never buys never trips it. It holds today purely because `Screen13_Paywall` has no skip button — verified. There is no second line of defence.

**My recommended fix:** change the gate to `!isSubscribed && !isInTrial && onboardingComplete`. That fails closed no matter what onboarding does.

**Pick one:**
- **(a)** Do it now, before submission — small change, but it touches the gate protecting all revenue on the eve of shipping.
- **(b)** Do it in the first post-launch build — my recommendation. It holds today, and I would rather not change the revenue gate 24 hours before submitting.
- **(c)** Leave as is, and add a rule that nobody adds a dismiss to Screen 13 without changing the gate first.

**What I need:** a, b, or c.

---

## ITEM 4 — Revocation disclosure · **COUNSEL** · one question

**The mismatch:** Legal L3 discloses a **"3-strike subscription termination."** The code does not terminate a subscription. `FocusAuthorizationService` sets `isMembershipRevoked`, which blocks the app until the member re-grants Family Controls — fully recoverable via `requestAuthorization()` (`:156`).

The published disclosure is *harsher* than the product, which is the safer direction, but it describes a punishment you do not administer.

**Question to send counsel, verbatim:**
> "Our published terms describe a three-strike subscription termination. In the shipped app, three strikes within a single session block access until the member re-grants a system permission — no subscription is cancelled and the block clears as soon as they do. Do we amend the disclosure to match the product, or amend the product to match the disclosure?"

**What I need:** send it with the other open legal items (#58, #103), then tell me the answer.

---

## ITEM 5 — Website decisions · **YOU** · ~15 min → route to `tithe-website`

Not from this audit, but still open and blocking the site rebuild. Four one-liners:

1. **What is Community, publicly, right now?** Records conflict — task #104 says "feed-only per Decision #19"; the YC draft says "no feed, no profiles, nothing user-generated." I won't describe a shipped feature from contradictory sources.
2. **What do we call Worthy Habits** now that it lives inside Clarity?
3. **The three stats** — `$71B`, `23MIN`, `730DAYS` — source them or cut them.
4. **Confirm the CTA headline** replacement (in-app is now *"For those who notice their attention slipping."*).

---

## ITEM 6 — Hardware QA · **ONLY YOU CAN DO THIS** · ~60 min · **before Aug 1**

Neither needs me. Both need a physical iPhone, and the simulator cannot substitute.

**6a. Build 14 hardware walk (task #102, ~35 min).** Update over real data and walk `QA-RUNSHEET-BUILD14`, including the Google Calendar disconnect/reconnect leg. This is the run that previously caught the paywall failure every automated test had passed.

**6b. DEVICE_TEST_CHECKLIST Phase 8 + 9 (task #93, ~25 min).** Money path and Starting Schedule on real hardware.

**Worth doing on the current build specifically**, because it now contains four things no one has exercised on a device: the SwiftData recovery ladder, the shield-restore teardown, the demo-data gating, and the KYC deletion.

---

## Summary

| # | Item | Who | Time | Needed before Aug 1? |
|---|---|---|---|---|
| 1a | Charity break-flow copy | You + counsel | 10 min | **Yes — live path** |
| 1b | Savings copy | You (confirm defer) | 1 min | No |
| 1c | Fitness branch reachable? | You | 1 min | No |
| 2 | Destination subtitle | You | 2 min | No |
| 3 | Paywall gate: a/b/c | You | 5 min | No (recommend b) |
| 4 | Revocation disclosure | Counsel | — | No |
| 5 | Website decisions ×4 | You | 15 min | No |
| 6 | Hardware QA | **You only** | 60 min | **Yes** |

**Only 1a and 6 touch tomorrow.** Everything else can land in the first post-launch build without risk.

Give me 1a, 1c, 2 and 3 and I'll implement, test, and push them in one pass.
