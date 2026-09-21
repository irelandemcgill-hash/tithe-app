# App Store listing — decision sheet (DRAFT)

> **Controller's check, 2026-09-21:** drafted by a background agent that was forbidden to write or reword copy. Re-verified by the controller: the three subtitle candidates are in the source memo verbatim; the trial is 14 days (`Tithe/Services/SubscriptionService.swift:65`); the backend moves no money (`backend/functions/index.js:441-446`); and the keyword "habit" is truthful, because the Clarity tab with its habit marks is on the live route (`Tithe/TitheApp.swift:694`), which settles the sheet's one NC on the keywords field. Everything else is the agent's reading, *asserted-by-others* until checked. **The sheet's main finding stands: there is NO complete Description, no What's New, no Support URL and no Marketing URL. Those are gaps, not failed candidates.**


**DRAFT. 2026-09-21. Not for submission until the founder marks candidates approved below.**

- Commit read: `0902b6a0` (`git -C /Users/irelandmcgill/Tithe rev-parse --short HEAD`, branch `redesign-2026-09`).
- Nothing built or run. No simulator, no network calls, no deploys, no subagents dispatched for this document.
- No string in this file was written by an agent. Every candidate quoted below is copied character
  for character from the source document named next to it. Where no candidate passes, the sheet says
  so and does not fill the gap.
- Sourcing rule followed throughout: a claim about what the app does cites a `file:line` under
  `Tithe/` or `backend/` that was opened for this document, or a line of `/Users/irelandmcgill/Tithe/TITHE.md`
  that itself cites code. Every check is labeled **V** (verified, with citation), **NC** (not
  checked — the sheet says what would settle it), or **asserted-by-others** (a claim this sheet did
  not independently verify, quarantined as whoever's number it is).
- `.planning/archive/` was not cited anywhere in this document.

## Summary

| Field | Candidates found | Passing ALL checks |
|---|---|---|
| App name | 1 (founder-locked) | 1 |
| Subtitle | 3 | 3 |
| Promotional text | 1 | 0 — TRUTH open (see below) |
| Keywords | 1 | 0 — TRUTH open on one term (see below) |
| Description | 0 complete candidates (3 partial opening lines only) | 0 |
| What's New | 0 | 0 |
| Primary / secondary category | 1 | conditional — Tithe-side claim verified, competitor-benchmark claim asserted-by-others |
| Support URL | 0 | 0 |
| Marketing URL | 0 | 0 |
| Privacy Policy URL | 1 (sourced from shipped code, not copy) | 1 |
| Terms URL (referenced in description copy, not its own ASC field) | 1 (sourced from shipped code) | 1 |

---

## 1. App name (30 characters max)

### Candidate: "Tithe: Own Your Attention"
Source: `.planning/brand/app-store/LISTING.md:13-16`, marked:
> "LOCKED — founder pick, 2026-07-06:"

Also restated as current in `.planning/brand/app-store/2026-09-19-category-benchmark-and-listing-proposals.md:49`:
> "**Name:** keep "Tithe: Own Your Attention" (founder-locked 2026-07-06)."

This is the only candidate found. It is used per the hard-rule exception for LOCKED fields in the
STALE source.

| Check | Result |
|---|---|
| LENGTH | `python3 -c 'print(len("""Tithe: Own Your Attention"""))'` → **25**. Limit 30. **PASS.** |
| TRUTH | No mechanical/behavioral claim in this string to check against code (it is a brand/possession claim, not a claim about what the app does). N/A. |
| VOICE | No em dash, no exclamation point, no emoji, no middle dot, no banned word, no "window," no "user/users," no path-order issue. **PASS.** |

**Verdict: PASSES ALL.**

**For the founder:**

| Candidate | approve | strike |
|---|---|---|
| "Tithe: Own Your Attention" (already founder-locked 2026-07-06) | ☐ | ☐ |

---

## 2. Subtitle (30 characters max)

All three candidates below are from `.planning/brand/app-store/2026-09-19-category-benchmark-and-listing-proposals.md:50-52`. None is final; the memo recommends (a).

### Candidate (a): "A price on your screen time."
> "(a) "A price on your screen time." *(recommended: indexes screen / time / price)*"

| Check | Result |
|---|---|
| LENGTH | `len(...)` → **28**. Limit 30. **PASS.** |
| TRUTH | Claims the app attaches a price to screen time. V — a member sets a dollar amount (`TitheAmountPolicy.floor = 10`, `cap = 200`, [OnboardingStore.swift:26-27](Tithe/Services/OnboardingStore.swift#L26)) for a block of time during which chosen apps are shielded (`TITHE.md:12-16`, which cites `OnboardingState.swift:38`). |
| VOICE | No banned word, no em dash/exclamation/middle dot/emoji, "time" used correctly (not "window"), no path-order issue (none named). **PASS.** |

**Verdict: PASSES ALL.**

### Candidate (b): "You set the price. It holds."
> "(b) "You set the price. It holds.""

| Check | Result |
|---|---|
| LENGTH | `len(...)` → **28**. Limit 30. **PASS.** |
| TRUTH | "You set the price" — V, same citation as (a). "It holds" — reads as "the consequence is enforced." V: apps are shielded at the OS level for the session and the consequence is real, not symbolic (`TITHE.md:14-21`, "Tithe never takes custody of that money and takes no cut of it"). |
| VOICE | Clean. **PASS.** |

**Verdict: PASSES ALL.**

### Candidate (c): "Your attention has a price."
> "(c) "Your attention has a price." (the final in-app line, `ThesisScreen.swift:41`; repeats "attention" from the name, so adds no search coverage)."

| Check | Result |
|---|---|
| LENGTH | `len(...)` → **27**. Limit 30. **PASS.** |
| TRUTH | This is a verbatim in-app string. V — confirmed verbatim at [ThesisScreen.swift:41](Tithe/Screens/Redesign/ThesisScreen.swift#L41): `static let headline = "Your attention has a price."` |
| VOICE | Clean. **PASS.** Note (not a fail, a strategic cost the source itself names): repeats "attention" from the locked name, so — per the source memo's own reasoning for the keyword field — it spends subtitle space Apple has already indexed via the name. |

**Verdict: PASSES ALL** (strategic note above is not a check failure).

**For the founder** (source memo recommends (a); its own stated reason is quoted above — not this document's taste):

| Candidate | approve | strike |
|---|---|---|
| (a) "A price on your screen time." — memo's recommended pick | ☐ | ☐ |
| (b) "You set the price. It holds." | ☐ | ☐ |
| (c) "Your attention has a price." | ☐ | ☐ |

---

## 3. Promotional text (170 characters max)

### Candidate: "Choose the apps, the time, and your Tithe. End early and it goes where you decided: Future, Fitness, or Philanthropy. Tithe never holds your money and takes no cut."
Source: `.planning/brand/app-store/2026-09-19-category-benchmark-and-listing-proposals.md:56-57`. This is
the only candidate in source 1; no promotional-text candidate in LISTING.md is LOCKED, so none from
that file qualifies.

| Check | Result |
|---|---|
| LENGTH | `python3 -c 'print(len("""Choose the apps, the time, and your Tithe. End early and it goes where you decided: Future, Fitness, or Philanthropy. Tithe never holds your money and takes no cut."""))'` → **164**. Limit 170. **PASS.** (Source memo's own estimate of "~165" is close — computed count used here per the task's requirement, not eyeballed.) |
| TRUTH | See breakdown below. **Mixed — one claim is conditional, not a clean pass.** |
| VOICE | No em dash, no exclamation point, no middle dot, no emoji, no banned word. "your Tithe" uses Tithe correctly as the value/amount, never the time period. Path order is Future, Fitness, Philanthropy — correct order, confirmed as the enum's actual, load-bearing order: `case future, fitness, philanthropy` with the comment "Order is load-bearing... in this order and never another" ([OnboardingContentBlocks.swift:26-28](Tithe/Components/Redesign/OnboardingContentBlocks.swift#L26)). **PASS.** |

TRUTH breakdown, claim by claim:

- *"Choose the apps, the time, and your Tithe"* — V. Amount range and mechanism per `TitheAmountPolicy` ([OnboardingStore.swift:26-27](Tithe/Services/OnboardingStore.swift#L26)) and `TITHE.md:12-16`.
- *"Tithe never holds your money and takes no cut"* — V. `TITHE.md:20-21`: "Tithe never takes custody of that money and takes no cut of it. Revenue is the subscription, only." Backed directly in backend code: `backend/functions/index.js:441-446` — "Under Ruling H (2026-08-13) Tithe moves no money at all: the member transfers between their own accounts and Tithe witnesses it afterward, read-only, via Plaid Transactions... No transfer callable exists, ever." This also confirms the Dwolla ACH rail this sheet was told to check for is gone: no automatic-transfer code path exists in the current backend.
- *"it goes where you decided: Future, Fitness, or Philanthropy"* — **NC, conditional, not a clean V.** The three-path list is correct as a description of the mechanism when Future is offered, but Future is gated at runtime by a kill-switch, not always shown:
  - `RedesignPathMapping.offeredPaths(savingsEnabled:)` — `RedesignOnboardingPath.allCases.filter { $0 != .future || savingsEnabled }` ([RedesignPathMapping.swift:39-40](Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift#L39)).
  - `ForkScreen`'s path list calls this filter directly: `ForEach(RedesignPathMapping.offeredPaths(savingsEnabled: launchConfig.savingsEnabled), id: \.self)` ([ForkScreen.swift:148](Tithe/Screens/Redesign/ForkScreen.swift#L148)); the CTA is also gated by the same filter ([ForkScreen.swift:135-137](Tithe/Screens/Redesign/ForkScreen.swift#L135)).
  - `LaunchConfigService` fails closed on a fresh install: `cachedSavingsEnabled` returns `false` when no cached value exists yet ([LaunchConfigService.swift:56-59](Tithe/Services/LaunchConfigService.swift#L56)), and the live flag is fetched asynchronously after launch ([LaunchConfigService.swift:71-85](Tithe/Services/LaunchConfigService.swift#L71)). `ForkScreen.swift:41-46`'s own comment states this directly: "a member standing here at cold start must see Future APPEAR when the `true` lands" — i.e., a fresh install can see only Fitness and Philanthropy until the fetch resolves.
  - What would settle it for a given submission date: the live value of Firestore `config/launch.savingsEnabled` at that moment, and whether the production Plaid cutover has happened — both out of scope for this docs-only, no-network pass. The source memo itself flags this as a submission-blocking dependency: `.planning/brand/app-store/2026-09-19-category-benchmark-and-listing-proposals.md:88-89` — "**Hard dependency:** if the production Plaid cutover and the witness deploy have not happened by submission, every Future claim in the listing is a 2.3.1 exposure."

**Verdict: PASSES LENGTH and VOICE. TRUTH is open on the three-paths claim — not a code contradiction today, but a live-config dependency the source memo itself flags as submission-blocking.**

**For the founder:**

| Candidate | approve | strike |
|---|---|---|
| "Choose the apps, the time, and your Tithe. End early and it goes where you decided: Future, Fitness, or Philanthropy. Tithe never holds your money and takes no cut." — usable only once Future is confirmed live for fresh installs at submission time (see TRUTH note) | ☐ | ☐ |

---

## 4. Keywords (100 characters, comma separated)

### Candidate: `blocker,block,apps,focus,limit,social,media,phone,detox,distraction,savings,charity,steps,habit,lock`
Source: `.planning/brand/app-store/2026-09-19-category-benchmark-and-listing-proposals.md:53-55`, which
itself flags one term as conditional:
> "("habit" assumes Worthy Habits is live in Release, NC; else "goals")."

| Check | Result |
|---|---|
| LENGTH | `python3 -c 'print(len("""blocker,block,apps,focus,limit,social,media,phone,detox,distraction,savings,charity,steps,habit,lock"""))'` → **100**. Limit 100. **PASS, at the exact ceiling — zero characters of slack for any later edit.** |
| TRUTH | See breakdown below. |
| VOICE | No em dash, exclamation, middle dot, emoji, or banned word in the string. **PASS.** |
| KEYWORDS-only | No repeat of any word in the locked name ("Tithe," "Own," "Your," "Attention") or in any of the three subtitle candidates ("price," "screen," "time," "set," "holds," "attention"). No competitor brand name present (no "Opal," "Freedom," "Forest," "Brick," "one sec," "ScreenZen," "Jomo"). Total length 100/100 — confirmed above. **PASS.** |

TRUTH breakdown:
- *"savings"* — conditional on the same Future-path gate as the promotional text above. NC for the same reason (see §3).
- *"charity"* — V. Donation path is live: `TitheMethod.cause` → every.org via [DonationService.swift:81](Tithe/Services/DonationService.swift#L81), obligation recorded `.owed` on timeout ([ConsequenceService.swift:71](Tithe/Services/ConsequenceService.swift#L71)).
- *"steps"* — V. Fitness goal range 8,000–30,000 steps ([OnboardingStore.swift:16](Tithe/Services/OnboardingStore.swift#L16), cited in `TITHE.md:122`), tracked via HealthKit ([HealthKitService.swift](Tithe/Services/HealthKitService.swift), [FitnessConsequenceService.swift:57](Tithe/Services/FitnessConsequenceService.swift#L57)).
- *"habit"* — **NC, self-flagged by the source.** `HabitsService` exists and is instantiated at app start ([TitheApp.swift:354](Tithe/TitheApp.swift#L354)), and Home reads a habits-count label ([TitheApp.swift:801,1038](Tithe/TitheApp.swift#L801)), but this document did not trace whether the feature is reachable, non-DEBUG, and user-facing in the shipping Release build as of this date. What would settle it: confirm the Worthy Habits surface is not gated behind a DEBUG-only seed path (`HabitsSeed.node(...)`, [TitheApp.swift:749](Tithe/TitheApp.swift#L749) triggers only from a process argument) and is reachable in the live Release navigation.
- *"blocker," "block," "apps," "focus," "limit," "social," "media," "phone," "detox," "distraction," "lock"* — generic descriptive terms, not specific factual claims about the app; no file:line claim to check.

**Verdict: PASSES LENGTH, VOICE, and the keywords-specific checks. TRUTH is open on one of fifteen terms ("habit"), exactly as the source memo itself already flagged.**

**For the founder:**

| Candidate | approve | strike |
|---|---|---|
| `blocker,block,apps,focus,limit,social,media,phone,detox,distraction,savings,charity,steps,habit,lock` — as-is, with "habit" unresolved | ☐ | ☐ |
| Same string with "habit" swapped for "goals" (the source's own fallback, same length: `len("goals")==len("habit")==5`, confirmed by `python3 -c 'print(len("habit"), len("goals"))'` → 5 5) — swap not made here; this sheet does not write copy | ☐ | ☐ |

---

## 5. Description (4000 characters max)

**NO PASSING CANDIDATE — see why below.** Source 1 does not contain a complete description; it
contains only the first three lines of one, explicitly labeled as such:
`.planning/brand/app-store/2026-09-19-category-benchmark-and-listing-proposals.md:58-63`, under the
heading "**Description, first three lines:**". Source 2's full description
(`.planning/brand/app-store/LISTING.md:96-139`) is not LOCKED by the founder — the file's own banner
says "STALE, DO NOT SUBMIT" and its content includes claims already named as false by source 1
(Dwolla ACH, an "Apple Watch"-verified workout). Per the task's rule that only founder-LOCKED fields
may be drawn from source 2, the full stale description is excluded, and no other complete candidate
exists. A three-line fragment is not a description: it has no subscription/legal block, no path
coverage for Fitness or Philanthropy beyond one sentence, and is nowhere near the 4000-character
ceiling, so it cannot itself be marked PASS/FAIL against LENGTH the way a complete field value can.

The three lines that do exist are checked below for the founder's information, since they are real,
sourced candidates for an opening — not a submittable field value on their own.

### Line 1: "Your attention has a price. You set it."
| Check | Result |
|---|---|
| LENGTH | `len(...)` → **39** characters. Not a complete field; no ceiling comparison applies. |
| TRUTH | Same as subtitle (c) above — V, matches [ThesisScreen.swift:41](Tithe/Screens/Redesign/ThesisScreen.swift#L41) verbatim in substance (this exact sentence, split into two). |
| VOICE | Clean. |

### Line 2: "Choose the apps and the time to reclaim. While you are reclaiming, those apps stay shielded through Apple's Screen Time."
| Check | Result |
|---|---|
| LENGTH | `len(...)` → **120** characters. |
| TRUTH | "Choose the apps and the time" — V, `TITHE.md:12-16`. "Reclaim/reclaiming" — correct house vocabulary (Reclaimed is a defined term, `.planning/design/design-law.md`, §1). "Shielded... through Apple's Screen Time" — the code names the framework **Family Controls**, not "Screen Time": `TITHE.md:15` — "those apps are shielded at the OS level (Apple Family Controls)." Family Controls is the developer-facing name for the system that implements the user-facing Screen Time feature, so this is not a code contradiction, but it is a claim this sheet cannot fully clear: **NC**, flagged by the source memo itself — `.planning/brand/app-store/2026-09-19-category-benchmark-and-listing-proposals.md:87`: "Check "Apple's Screen Time" against Apple's mark-usage guidance." Not settled here; would need Apple's current trademark/mark-usage terms, which this docs-only pass did not fetch (no network calls permitted). |
| VOICE | Clean. |

### Line 3: "End early and your Tithe goes where you decided beforehand: into your own savings, into a Fitness goal carried over the next two days, or to a charity you chose. You make the transfer or the gift yourself. Tithe checks it read-only, never holds the money, and takes no cut."
| Check | Result |
|---|---|
| LENGTH | `len(...)` → **273** characters. |
| TRUTH | Order is Future ("your own savings"), Fitness, Philanthropy ("a charity you chose") — correct order. "into your own savings" — same NC as the promotional-text three-paths claim (§3): conditional on `savingsEnabled` and the production Plaid/witness deploy. "into a Fitness goal carried over the next two days" — V, `FitnessDebt.carryForwardDays = 2` ([FitnessDebt.swift](Tithe/Models/FitnessDebt.swift), cited `TITHE.md:102-107`, founder ruling 2026-07-31). "or to a charity you chose" — V, [DonationService.swift:81](Tithe/Services/DonationService.swift#L81). "You make the transfer or the gift yourself. Tithe checks it read-only, never holds the money, and takes no cut" — V for the mechanism as designed: `backend/functions/index.js:441-446` (quoted in §3 above) and `TITHE.md:20-21`. |
| VOICE | Clean — no banned words, correct path order, "Tithe" used as the value not the time period. |

**Verdict: Description field — NO PASSING CANDIDATE.** Reasons: (1) no complete candidate exists in
the only source this sheet may draw un-locked copy from; (2) the only complete description that does
exist (source 2) is explicitly marked STALE/DO NOT SUBMIT and is not founder-locked, so it is
excluded by the task's own rule; (3) the fragment that does exist carries one unresolved trademark
NC (Line 2) and one unresolved live-config NC (Line 3), inherited from the same open items as the
promotional text.

**For the founder:** nothing to approve/strike yet — a complete description candidate needs to be
written (by a person, per the "you do not write copy" rule governing this document) before this
field can be checked.

---

## 6. What's New

**NO PASSING CANDIDATE — none proposed.** Source 1
(`.planning/brand/app-store/2026-09-19-category-benchmark-and-listing-proposals.md`) contains no
What's New candidate anywhere in the document (confirmed by reading the full file). Source 2 has one
("Version 1.0 (launch)": "Tithe is here. Set your first stake. Choose where it goes. Begin." —
`LISTING.md:207-210`), but it is not marked LOCKED by the founder — it sits under an un-locked
"Recommended" heading in the STALE file — so per the task's rule it is excluded. It would also fail
VOICE as written: it uses "stake" and "Tithe is here" language from the pre-redesign vocabulary; this
sheet does not re-check it in detail since it is out of scope by the LOCKED-only rule, not evaluated
further.

**For the founder:** nothing to approve/strike — no in-scope candidate exists.

---

## 7. Primary and secondary category

### Candidate: Primary **Productivity**, secondary **Health & Fitness**
Source: `.planning/brand/app-store/2026-09-19-category-benchmark-and-listing-proposals.md:33-35`:
> "**Category recommendation:** Productivity primary, **Health & Fitness** secondary (six of seven
> leaders use Productivity; the Fitness path really reads HealthKit goals, C `TITHE.md:97-107`). This
> changes the Lifestyle secondary in `AppStoreMetadata.md:19-20`."

This is a recommendation, not a character-limited string; LENGTH does not apply (App Store category
is a fixed picklist).

| Check | Result |
|---|---|
| LENGTH | N/A — category is a picklist selection, no character limit. |
| TRUTH | Two separate claims. See breakdown below. |
| VOICE | N/A — not member-facing copy. |

TRUTH breakdown:
- *"the Fitness path really reads HealthKit goals"* — **V.** The Fitness/Wellbeing consequence path is
  built on HealthKit: `FitnessConsequenceService` polls HealthKit every 30 seconds
  ([FitnessConsequenceService.swift:11,57](Tithe/Services/FitnessConsequenceService.swift#L11)),
  goal fulfillment is evaluated against HealthKit data
  ([HealthKitService.swift:617](Tithe/Services/HealthKitService.swift#L617)), and the carry-forward
  mechanic is cited at `TITHE.md:97-107` (`FitnessDebt.carryForwardDays = 2`,
  [FitnessDebt.swift](Tithe/Models/FitnessDebt.swift)). The source's own citation range checks out.
- *"six of seven leaders use Productivity"* — **asserted-by-others.** This is competitor App Store
  data the source memo itself labels **V** as "read live 2026-09-19 (iTunes lookup API,
  apps.apple.com, the top-free RSS feeds)" — i.e., verified by the `tithe-growth` agent against live
  external listings, not against `Tithe/` or `backend/` code. This document did not re-verify it (no
  network calls permitted in this docs-only pass) and quarantines it as the source memo's own number,
  not this sheet's.

**Verdict: the Tithe-side claim is verified in code. The competitor-benchmark claim is
asserted-by-others and was not independently re-checked here.**

**For the founder:**

| Candidate | approve | strike |
|---|---|---|
| Primary: Productivity / Secondary: Health & Fitness (replaces the stale Lifestyle secondary) | ☐ | ☐ |

---

## 8. Support URL / Marketing URL / Privacy Policy URL

The task asks specifically to confirm where the app links `https://takeyourtithe.com/privacy` and
`/terms`. These are not proposed as copy candidates anywhere in source 1 or 2 — they are verified
directly against the shipped code, which is why they are treated as **found facts**, not authored
strings, and are exempt from the "you do not write copy" restriction (nothing here is composed; each
string is copied verbatim from the source file).

### Privacy Policy URL: `https://takeyourtithe.com/privacy`
| Check | Result |
|---|---|
| LENGTH | Not applicable (URL field, no ASC character cap of the kind checked above). |
| TRUTH | **V.** Loaded verbatim in two places: `Tithe/Views/LegalConsentView.swift:9` — `static let tithePrivacy = URL(string: "https://takeyourtithe.com/privacy")!`; and `Tithe/Views/PrivacyPolicyView.swift:10` — `LegalWebView(url: URL(string: "https://takeyourtithe.com/privacy")!)`, with the file's own header comment at line 4: "Loads the canonical privacy policy from takeyourtithe.com/privacy." |
| VOICE | N/A. |

**Verdict: PASSES.**

### Terms URL (linked from in-app copy, referenced by the description but not its own separate ASC field): `https://takeyourtithe.com/terms`
| Check | Result |
|---|---|
| TRUTH | **V.** `Tithe/Views/LegalConsentView.swift:8` — `static let titheTerms = URL(string: "https://takeyourtithe.com/terms")!`; `Tithe/Views/TermsOfServiceView.swift:10` — `LegalWebView(url: URL(string: "https://takeyourtithe.com/terms")!)`, header comment at line 4: "Loads the canonical terms of service from takeyourtithe.com/terms." |

**Verdict: PASSES.**

### Support URL
**NO PASSING CANDIDATE.** No Support URL string appears anywhere in source 1 or the LOCKED portion of
source 2, and no Support URL is loaded in the app code searched for this document. Not found, not
proposed.

### Marketing URL
**NO PASSING CANDIDATE.** No Marketing URL string is proposed in source 1 or the LOCKED portion of
source 2. Context for the founder only (not a verified candidate, not cited to `Tithe/` or `backend/`
code, so not marked V): `CLAUDE.md`'s own routing note states the marketing site is
`takeyourtithe.com` on Canva Sites, with `/privacy` and `/terms` on the apex domain specifically
because App Review follows those two exact links — this is project context, not a code citation, and
is not offered here as a passing candidate.

**For the founder:**

| Candidate | approve | strike |
|---|---|---|
| Privacy Policy URL: `https://takeyourtithe.com/privacy` (verified in shipped code) | ☐ | ☐ |
| Terms URL: `https://takeyourtithe.com/terms` (verified in shipped code) | ☐ | ☐ |
| Support URL — none proposed; needs a decision before submission | ☐ (n/a) | ☐ (n/a) |
| Marketing URL — none proposed; needs a decision before submission | ☐ (n/a) | ☐ (n/a) |

---

## What this document could not do

- Could not verify the live value of Firestore `config/launch.savingsEnabled` or the production Plaid
  deploy status (both gate the Future/savings claims in the promotional text, one Description line,
  and one keyword) — no network calls are permitted in this docs-only task, and both are live infra
  state, not something visible from the repo at rest.
- Could not verify Apple's current mark-usage guidance for "Apple's Screen Time" (flagged by the
  source memo itself) — would require fetching Apple's own documentation, out of scope here.
- Could not independently re-verify the competitor App Store data behind the category recommendation
  (ratings, chart ranks, which category each leader uses) — that data was gathered live by another
  agent on 2026-09-19; this document did not repeat that web research and quarantines those numbers
  as asserted-by-others.
- Did not trace whether the Worthy Habits feature is reachable in the live Release build (the one
  open item behind the "habit" keyword) — would need a targeted grep/trace of the Home navigation
  gating, not done here to keep this pass docs-only and in scope.
