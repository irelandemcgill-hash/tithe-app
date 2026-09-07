# Tithe — what this app is

**This file is canonical.** Where it disagrees with anything in `.planning/`, a task
title, an agent charter, or a prior session's notes, this file wins. Everything else is
history or working material.

Every claim below cites the file that implements it. Nothing here was taken from another
document. Last verified against source: **2026-07-31**, commit `78916a8`.

---

## The mechanism

A member picks a set of apps, a block of time, and a dollar rate. During the block those
apps are shielded at the OS level (Apple Family Controls). If they break the block early,
the rate is **not forfeited to Tithe or to a stranger** — it moves to a destination the
member chose in advance: their own savings, a charity they picked, or it is earned back
through physical movement.

**Tithe never takes custody of that money and takes no cut of it. Revenue is the
subscription, only.**

The second half of that paragraph is the load-bearing design decision. It is what makes
Tithe different from every other commitment-device app, and it is the thing to lead with.

---

## The three destinations

`TitheMethod` — [OnboardingState.swift:38](Tithe/OnboardingState.swift#L38)

| Method | Member-facing | Consequence | Launch status |
|---|---|---|---|
| `.future` | "Your Future" | Moves to the member's **own** savings account | **Dark at launch** — rail blocked, see below |
| `.cause` | "A Worthy Cause" | Donation to a charity they chose, via Every.org | **Live** |
| `.wellbeing` | "Your Wellbeing" | **No money moves.** The unmet fitness goal carries forward | **Live** |

**Savings is dark** because the ACH rail is blocked, not because the feature is unbuilt —
Dwolla was acquired by NMI in May 2026 and onboarding was disrupted (task #92). The
replacement is member-executed self-transfer with Plaid verification: the member moves
their own money and Tithe verifies it happened. That UI does not exist yet, so any copy
describing how savings settles is currently unwritten by design.

**Charity resolves during the session**, not over days. The deep link opens
`every.org/{slug}` ([DonationService.swift:81](Tithe/Services/DonationService.swift#L81)) and
`ConsequenceService` records the obligation as `.owed` if the member does not finish inside
five minutes (`donationTimeoutInterval = 300`,
[ConsequenceService.swift:71](Tithe/Services/ConsequenceService.swift#L71)).

**Wellbeing never reaches the money exit screen.** It routes through
`FitnessExitDecisionView`, where the remaining goal is spread over the next
**two days** and the member's apps stay shielded each day until they meet the elevated
target. No dollars are involved on this path.

The day count is `FitnessDebt.carryForwardDays = 2`
([FitnessDebt.swift](Tithe/Models/FitnessDebt.swift)) — **founder ruling 2026-07-31**,
changed from three. It sets both the length of the window and the height of the daily bar,
since the elevated goal is `originalGoal + deficit / carryForwardDays`. At a 6,000-step
deficit on a 10,000-step goal that is 13,000/day for two days, where three days had been
12,000/day. Fewer days is a harder day but less total work.

Every day-count and divisor in the app derives from that one constant, and
`testCarryForwardDaysIsTwo_founderRuling` fails if it is edited — the number is a founder
decision, not an implementation detail.

---

## The numbers, as implemented

| Thing | Value | Source |
|---|---|---|
| Tithe amount range | **$10 – $200** (corrected 2026-09-07: this row read "$10 – $100" against `OnboardingStore.swift:10`; the code sets `TitheAmountPolicy.floor = 10`, `cap = 200` per founder ruling F2a, 2026-08-13) | [OnboardingStore.swift:26-27](Tithe/Services/OnboardingStore.swift#L26) |
| Free trial | **14 days** | [SubscriptionService.swift:65](Tithe/Services/SubscriptionService.swift#L65) |
| Products | monthly + annual | [SubscriptionService.swift:60](Tithe/Services/SubscriptionService.swift#L60) |
| Fitness goals | steps 8,000–30,000 · active minutes 30–180 | [OnboardingStore.swift:16](Tithe/Services/OnboardingStore.swift#L16) |
| Navigation | 5 tabs: Dashboard · Schedule · Clarity · Community · Profile | [TitheApp.swift:374](Tithe/TitheApp.swift#L374) |

> The live root is Gate 4 of the boot chain at
> [TitheApp.swift:374-433](Tithe/TitheApp.swift#L374). A second, complete 5-tab `TabView`
> used to sit in `Tithe/RedesignRootTabView.swift` and read like the source of truth despite
> never being constructed — **deleted 2026-07-31** (commit `0b07311` holds the last version).
> There is now exactly one tab bar in the codebase.

---

## What Tithe does *not* do

These get misremembered repeatedly. All four are verified false in the shipped code.

1. **It does not terminate subscriptions.** The "3 strikes" mechanic counts one thing only:
   turning Screen Time permission *off while a session is running*
   ([FocusAuthorizationService.swift:121](Tithe/Services/FocusAuthorizationService.swift#L121)).
   Three in a single session revokes app access until the member re-grants the permission.
   Fully recoverable, strikes reset every session, no StoreKit call is made, nothing is
   cancelled or refunded.

   **This IS disclosed in-app**, accurately, at
   [Screen7_FamilyControlsPriming.swift:39](Tithe/Screens/Screen7_FamilyControlsPriming.swift#L39):
   *"Revoking this permission during an active session counts as a strike. After three
   strikes, your Tithe membership is revoked."* Do not conclude otherwise from a CopyBank
   search — that string is a literal in the view, not a CopyBank entry, and searching
   CopyBank + terms + privacy returns nothing. Two open gaps, neither of which is a
   missing disclosure: the sheet does not mention that revocation is recoverable, and the
   counsel pack calls it "subscription termination" (task #110).

   *(Separately, the label on [EarlyExitDecisionView.swift:54](Tithe/Views/EarlyExitDecisionView.swift#L54)
   says "Exit N of 3", which misdescribes what is counted — known defect, task #111.)*
2. **It does not take a cut.** Not of the tithe, not of the donation. Subscription only.
3. **It does not hold member funds.** The savings path is me-to-me; Tithe is never a party.
4. **There is no streak counter**, in any form — settled decision, task #95.

---

## Precedence

1. **This file** — what the app does.
2. **The code** — if this file and the code disagree, the code is the fact and this file is
   the bug. Fix this file.
3. `.planning/YC-PRODUCT-FOUNDATION.md` — the long-form version of this doc, also
   code-derived, with mechanics screen by screen.
4. `.planning/TITHE-NORTH-STAR-VISION.md` — the 2–3 year ceiling. **Ambition, not spec.**
   Never cite it for what the app currently does.
5. Everything else in `.planning/` — working material and history.
6. `.planning/archive/` — superseded. Do not cite at all.

## The sourcing rule

> **Any claim about what the app does must cite a `file:line` under `Tithe/` or
> `backend/`. Never a task title, a planning doc, or a previous session's summary.**

This rule exists because of specific, repeated failures: a code comment quoted as shipped
copy; a "3-strike subscription termination" asserted from a task title and then forwarded
to counsel as fact; an OAuth redirect host stated from memory and corrected by the founder.
Each was a sourcing error, not a memory error. Cite the file.
