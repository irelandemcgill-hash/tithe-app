# Category benchmark and listing PROPOSALS — read 2026-09-19, for the 2026-09-28 submission

> Source: the `tithe-growth` agent's memo, saved by the controller (the agent cannot write files).
> Labels: **V** read live on 2026-09-19 (iTunes lookup API, apps.apple.com, the top-free RSS feeds);
> **C** verified in code / `/TITHE.md`; **NC** not checked. Every draft here is a PROPOSAL: nothing
> is final until the founder says so. Founder goal, verbatim (2026-09-19): "get Tithe launch ready
> against the benchmark of being #1 in is app store category".

## 1. What "#1 in category" means in numbers (V)

Literal #1 is not reachable by any app in this niche: top free Productivity is Meta's Muse, then
ChatGPT, Gemini, Gmail; Health & Fitness is Strava, Planet Fitness, Flo; Lifestyle is T-Life,
Pinterest; Finance is Kalshi, Polymarket, Cash App (and Finance draws the closest 3.2.1(viii) scrutiny).
The screen-time leaders sit at **#91 to #199 of Productivity**.

| App | Primary / secondary | Subtitle | Ratings | Chart rank shown | Model |
|---|---|---|---|---|---|
| Opal | Productivity / Health & Fitness | Focus, App Blocker & Timer | 4.72 · 88,124 | #96 | Free; $19.99/mo, $99.99/yr |
| Brick | Productivity / Lifestyle | Make your phone a tool again | 4.94 · 54,434 | #91 | Free app with hardware |
| ScreenZen | Productivity / Health & Fitness | App blocker, limit screen time | 4.86 · 49,965 | #188 | Free with tips |
| Forest | Productivity / Lifestyle | Pomodoro Timer, ADHD & Study | 4.80 · 49,406 | #199 | Free + IAP |
| one sec | Productivity / Health & Fitness | App & Website Limit, Blocker | 4.83 · 23,567 | not shown | $6.99/mo, $19.99/yr |
| Freedom | Productivity / Health & Fitness | Block Apps. Stay Focused. | 4.44 · 5,869 | not shown | $8.99–12.99/mo |
| Jomo | Productivity / Health & Fitness | Self Control & Focus | 4.78 · 2,408 | not shown | $5.99/mo, $29.99/yr |

Public proxies for the leader tier: 50,000 to 88,000 ratings at 4.7 or better; an update inside the
last two weeks (all seven updated 2026-08-27 to 2026-09-14); 4 to 30 localisations. Screenshot
captions are baked into images and were not readable; none is guessed here.

**Honest benchmark (proposal):** the screen-time niche's leader tier. A 90-day target of the 4.8-star
band with 100 ratings and ranking for the long-tail keywords below; chart position follows ratings.

**Category recommendation:** Productivity primary, **Health & Fitness** secondary (six of seven leaders
use Productivity; the Fitness path really reads HealthKit goals, C `TITHE.md:97-107`). This changes the
Lifestyle secondary in `AppStoreMetadata.md:19-20`.

## 2. The existing listing drafts are STALE and must not ship

`.planning/brand/app-store/LISTING.md` (2026-07-06) and `/AppStoreMetadata.md` predate the September
design law and state things the code no longer does: a Dwolla ACH rail (removed); "a workout your Apple
Watch has to verify" (in code an unmet goal carries forward two days); "Invite-only"; the banned words
"failure", "discipline"; the retired "stake", "session", "focus"; and "either way the money is still
yours" (the banned win-either-way framing). `AppStoreMetadata.md:220-267` (Review Notes) says Dwolla ACH
and "No transaction history is accessed": both false now, a 2.3.1 problem if submitted. **The Review
Notes need a rewrite, routed through legal/compliance; not drafted here.**

## 3. Listing PROPOSALS

- **Name:** keep "Tithe: Own Your Attention" (founder-locked 2026-07-06).
- **Subtitle (30):** (a) "A price on your screen time." *(recommended: indexes screen / time / price)*;
  (b) "You set the price. It holds."; (c) "Your attention has a price." (the final in-app line,
  `ThesisScreen.swift:41`; repeats "attention" from the name, so adds no search coverage).
- **Keywords (100, never displayed, no trademarks, no name/subtitle words):**
  `blocker,block,apps,focus,limit,social,media,phone,detox,distraction,savings,charity,steps,habit,lock`
  ("habit" assumes Worthy Habits is live in Release, NC; else "goals").
- **Promotional text (~165):** "Choose the apps, the time, and your Tithe. End early and it goes where
  you decided: Future, Fitness, or Philanthropy. Tithe never holds your money and takes no cut."
- **Description, first three lines:** (1) "Your attention has a price. You set it." (2) "Choose the apps
  and the time to reclaim. While you are reclaiming, those apps stay shielded through Apple's Screen
  Time." (3) "End early and your Tithe goes where you decided beforehand: into your own savings, into a
  Fitness goal carried over the next two days, or to a charity you chose. You make the transfer or the
  gift yourself. Tithe checks it read-only, never holds the money, and takes no cut."
  (C: `TITHE.md:14-21, 60-65, 91-107`.)
- **Six screenshots (capture via `DebugScreenRouter`; show the app in use, not onboarding type):**

| # | Node | Caption |
|---|---|---|
| 1 | `homeIdle` | Your attention has a price. You set it. |
| 2 | `sessionSetup` | Choose the apps. Choose the time. |
| 3 | `commitPaths` | Future, Fitness, Philanthropy. Decided before you start. |
| 4 | `shield` | Reclaiming. The apps you chose stay shielded. |
| 5 | `exitConfirm` (Future, dollars) | End early, and your Tithe goes where you said. |
| 6 | `ledger` | Everything reclaimed and settled, on the record. |

Screenshot 1 depends on final photography. A Fitness-path screenshot never shows dollars.

## 4. App Review positioning

Describe the mechanic as what it is: the member sets an amount in advance; ending early takes a separate
confirmation; the member then moves their own money between their own accounts, or completes a donation
on every.org in the browser (C `DonationService.swift:81`); Tithe verifies through read-only Plaid
transaction access, is never a party to the transfer, never holds funds, takes no cut; revenue is the
subscription only (C `TITHE.md:20-21, 60-72, 155-156`).
Words to keep out of the listing: "stake(s)" (gambling, 5.3); "earn back", "getting paid", "capital"
(implied financial return, 3.2.1(viii)); "save 33%" (a discount; brand law); "Apple Watch" (false);
"addiction", "dopamine", "ADHD" (1.4.1). Name Plaid and Every.org in the review notes only. Check
"Apple's Screen Time" against Apple's mark-usage guidance.
**Hard dependency:** if the production Plaid cutover and the witness deploy have not happened by
submission, every Future claim in the listing is a 2.3.1 exposure.

## 5. Day-one measurement (gaps only)

| Number | Source | Gap |
|---|---|---|
| Listing view → install | App Store Connect, free | lags 1–2 days |
| Onboarding complete | C `OnboardingState.swift:566`; redesign `RedesignOnboardingContainerView.swift:234` | mirror needs a signed-in member (`ActivationMilestones.swift:51`); pre-sign-in drop-off invisible; no aggregate view (owner-only rules) |
| First session | C `SessionStore.swift:28,30` | same aggregate gap |
| Day-7 retained | App Store Connect (opt-in, thresholded) | a small cohort will show nothing; no in-app last-active marker |
| Trial start → paid | App Store Connect subscription reports | cannot be split by path |

There is no analytics SDK in the app (`Analytics.` / `logEvent`: zero matches). `firstConsequenceRecorded`
is defined and never called; `ConsequenceTelemetry` already covers that metric.

## 6. Ratings

The code already asks inside brand law: `ReviewPromptGate.swift:60`, fired from `HomeView.swift:1859`
on completed → idle, needs ≥3 completed sessions and no consequence in the prior 72 hours, once per
version; never after an early exit. NC: the same block sets `showSavePresetSheet = true`
(`HomeView.swift:1856`); a system rating prompt may collide with that sheet: walk it.

## 7. Cheapest moves that close the most distance

1. Replace the July listing and Review Notes with versions that are true today (no code).
2. "screen time" in the subtitle plus the generic keyword field: the only search surface a
   zero-rating app controls.
3. A reviewer demo path on Philanthropy or Fitness (no bank link needed), "What to Test", and the
   privacy label ("Other Financial Info", `PRE-SHIP-CHECKLIST.md:93-102`): a rejection costs more of
   launch week than any copy wins back.

## Founder decisions

1. Category: Productivity + Health & Fitness (recommended).
2. Subtitle pick (recommended: "A price on your screen time."). Name stays.
3. Screenshot order (the six above; #1 waits on photography).
4. Whether Future claims stay in the listing if production Plaid is not live by submission.
