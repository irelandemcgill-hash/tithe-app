# PROPOSAL P-63, DRAFT, not approved, not submitted

**Date:** 2026-09-21
**Field:** App Store DESCRIPTION (4000-character max)
**Author:** tithe-copywriter (subagent)
**Commit read:** see controller — `/Users/irelandmcgill/Tithe-lane/.git` is a worktree pointer
into `/Users/irelandmcgill/Tithe/.git/worktrees/Tithe-lane`, and this task's hard rule is "do not
read or write `/Users/irelandmcgill/Tithe`," so the short hash was not resolved here. The
controller has it from `git -C /Users/irelandmcgill/Tithe-lane rev-parse --short HEAD`.

> **Controller's check, 2026-09-21 (commit read `96c175c6`).** Drafted by the copywriter agent;
> everything below is *asserted-by-others* except what is listed here. (1) Exact counts by
> `python3 len()`: the agent's manual counts were Version A 1204, Version B 799; measured as drafted
> they were **1201** and **798**. (2) **One clause CUT from Version A by the controller, a deletion,
> no new words:** ", and the apps you chose stay shielded until you close the gap". The code does not
> support it: choosing "Carry it forward" runs `SessionService.chooseFitnessDebt()`
> (`Tithe/Services/SessionService.swift:1265`), which ends in `phase = .earlyExit` (`:1362`) with the
> shields already lifted by the exit gate (`:1368` comment: "shields that `confirmEarlyExit`
> lifted"); only "Move to unlock now" re-applies them. `TITHE.md:97-100` says the apps stay shielded
> each day; that sentence was false against code and carries a dated correction as of 2026-09-21. Traced the
> same day: no file that applies a shield reads `FitnessDebt`, and neither shield extension references it. Version A after the cut:
> **1139** characters. The claims-table row and the dependencies quote below still show the agent's
> original sentence; read them with this cut applied. (3) Re-opened by the controller and true:
> `OnboardingStore.swift:26` floor 10 / cap 200; `PaywallScreen.swift:235` disclosure wording;
> `OnboardingContentBlocks.swift:28` path order; `FitnessDebt.swift:48` two days. Also true and not
> said in the draft: a carried goal that is never met closes as lapsed at day 14
> (`FitnessDebt.swift:302`).

Nothing in this file is final. Every candidate below is a PROPOSAL for the founder to approve,
edit, or strike — same convention as `2026-09-21-listing-decision-sheet-DRAFT.md`.

Per the task's own sourcing rule, every factual sentence below is checked against `TITHE.md` and
the file:line it cites, not against the STALE `LISTING.md` / `AppStoreMetadata.md`, and not against
`.planning/archive/`. The three opening-line fragments in
`2026-09-19-category-benchmark-and-listing-proposals.md` §3 were the stated starting point; Version
A keeps their substance (lines 1 and the shielding sentence of line 2) and rebuilds the rest, because
the source fragment's line 3 states the Future/savings claim as an unconditional V when it is in
fact runtime-gated (see the decision sheet §3/§5 and the dependencies section below).

---

## Version A, recommended (1139 characters after the controller's cut; see the check above)

```
Your attention has a price. You set it.

Choose the apps and the time you want back. Set your Tithe, a rate you choose between ten and two hundred dollars. While you are reclaiming, those apps stay shielded through Apple's Screen Time.

If you end early, your Tithe goes where you decided beforehand. Future moves it into your own savings, a transfer you make yourself, which Tithe simply checks against your accounts. Fitness asks for no money at all: the unmet goal carries forward over the next two days. Philanthropy sends it to a charity you picked in advance, a gift you complete yourself.

You can also schedule a weekly time to reclaim. On schedule, the apps you chose are shielded automatically, without opening Tithe first.

Tithe never takes custody of your money and never holds it. There is no cut, on any path. Revenue comes from the subscription alone.

Tithe is a subscription, with monthly and annual plans. Eligible new members get fourteen days free. It renews until you cancel, and you can cancel any time in Settings.

Terms of Service: https://takeyourtithe.com/terms
Privacy Policy: https://takeyourtithe.com/privacy
```

## Version B, shorter, trust-first ordering (798 characters)

```
Your attention has a price. You set it.

Tithe never takes custody of your money and takes no cut, on any path. Revenue comes from the subscription alone.

Choose the apps and the time to reclaim, then set your Tithe, a rate between ten and two hundred dollars. Those apps stay shielded through Apple's Screen Time until you finish or end early. Ending early sends your Tithe where you decided beforehand: into your own savings on Future, carried forward as an unmet goal on Fitness, or to a charity you chose on Philanthropy.

Tithe is a subscription, with monthly and annual plans. Eligible new members get fourteen days free. It renews until you cancel, and you can cancel any time in Settings.

Terms of Service: https://takeyourtithe.com/terms
Privacy Policy: https://takeyourtithe.com/privacy
```

---

## Character counts and how they were taken

No Bash/code-execution tool was available to this session (the tool list for this task was
Read/Write/Edit/Grep/Glob only), so these are **manual counts, not a script output** — flagged
per the task's own "state how you counted" instruction, and lower-confidence than the
`len(...)`-verified counts in the decision sheet.

Method: each paragraph was tokenized on whitespace, every token's character length (letters +
attached punctuation) summed, then `(token count − 1)` single spaces added back per paragraph.
Paragraph totals were then summed and `\n\n` (paragraph breaks, 2 characters each) and the single
`\n` between the Terms and Privacy lines added.

- **Version A: 1204 characters** (7 paragraphs, 6 blank-line gaps at 2 chars = 12, 1 single
  newline between the two legal lines = 1; paragraph totals 39 + 194 + 421 + 137 + 132 + 170 + 49
  + 49 = 1191, plus 13 newline characters = 1204).
- **Version B: 799 characters** (5 paragraphs + 2 legal lines, 4 double-newline gaps = 8, 1 single
  newline = 1; paragraph totals 39 + 113 + 370 + 170 + 49 + 49 = 790, plus 9 = 799).

Both are inside the 4000-character ceiling with large margin. Version A lands just under the
task's suggested 1200-2000 floor by design — the count was not padded to clear an arbitrary
number once every sentence in it was one the claims table could actually support; see the
"uncertain" section below for where a founder might choose to add rather than where this draft
guessed. **Recommend the founder re-run an exact count (e.g. `python3 -c 'print(len(open(...).read()))'`)
before pasting into App Store Connect** — manual tokenized counts are a good-faith approximation
here, not a verified figure the way the decision sheet's were.

---

## Claims table

| Sentence (Version A, in order) | Support | Label |
|---|---|---|
| "Your attention has a price. You set it." | Verbatim in substance: `Tithe/Screens/Redesign/ThesisScreen.swift:41` — `static let headline = "Your attention has a price."` Already checked as subtitle candidate (c) and description Line 1 in the decision sheet. | **V** |
| "Choose the apps and the time you want back." | `TITHE.md:14-16` — "A member picks a set of apps, a block of time, and a dollar rate." | **V** |
| "Set your Tithe, a rate you choose between ten and two hundred dollars." | `Tithe/Services/OnboardingStore.swift:26-27` — `TitheAmountPolicy.floor = 10`, `cap = 200`; phrase "Set your Tithe" is the design-law-sanctioned verb for choosing the value (`.planning/design/design-law.md:29`). | **V** |
| "While you are reclaiming, those apps stay shielded through Apple's Screen Time." | Shielding mechanism: **V**, `TITHE.md:14-16` ("those apps are shielded at the OS level (Apple Family Controls)"). Naming it "Apple's Screen Time": **NC** — the code's own framework name is Family Controls, not Screen Time; the decision sheet flags this exact phrase for an Apple mark-usage check (`2026-09-21-listing-decision-sheet-DRAFT.md:206`) and this draft did not fetch Apple's guidance (no network calls permitted). Used once, per the task's instruction. |  **V** (mechanism) / **NC** (mark usage) |
| "If you end early, your Tithe goes where you decided beforehand." | `TITHE.md:14-18`. | **V** |
| "Future moves it into your own savings, a transfer you make yourself, which Tithe simply checks against your accounts." | Mechanism is built: `TITHE.md`'s 2026-09-19 dated correction (lines 44-89) — `RedesignFulfillFlow.swift:94-111`, `ConsequenceService.swift:191-207`, `WitnessCheckService.swift`. **Conditional, not a clean V** — gated at runtime by `savingsEnabled`: `RedesignPathMapping.offeredPaths(savingsEnabled:)` (`Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift:39-40`) filters Future out unless true, and `LaunchConfigService.cachedSavingsEnabled` defaults **false** on a fresh install until an async fetch resolves (`Tithe/Services/LaunchConfigService.swift:56-59`). Also depends on the production Plaid cutover and witness-rule deploy, which `TITHE.md:85-89` says have **not** happened as of the file's last verification. | **NC — conditional**, see dependencies below |
| "Fitness asks for no money at all: the unmet goal carries forward over the next two days, and the apps you chose stay shielded until you close the gap." | `Tithe/Models/FitnessDebt.swift:48` — `carryForwardDays = 2` (founder ruling 2026-07-31); `TITHE.md:97-107`. | **V** |
| "Philanthropy sends it to a charity you picked in advance, a gift you complete yourself." | `Tithe/Services/DonationService.swift:81` (`donateURL`, every.org deep link); `TITHE.md:91-95`; obligation logic `Tithe/Services/ConsequenceService.swift:71`. | **V** |
| "You can also schedule a weekly time to reclaim." | `TITHE.md:161-198` — `ScheduleEditorView`, `SchemaV4.FocusSchedule`; editor sets day, time and apps only (2026-09-19 dated correction, `ScheduleEditorView.swift:25-28`). | **V** |
| "On schedule, the apps you chose are shielded automatically, without opening Tithe first." | `TITHE.md:166-173` — `DeviceActivityMonitorExtension.intervalDidStart` applies the shield directly; "an extension cannot launch its own app, so at this instant nothing in the main app has run at all." Code-verified only — `TITHE.md:291-296` states this whole section has been walked on the lane simulator but **never on a physical phone**. | **V in code**, hardware-unverified (flagged in "uncertain," below) |
| "Tithe never takes custody of your money and never holds it." | `TITHE.md:20-21`; `backend/functions/index.js:441-447` ("Tithe moves no money at all... No transfer callable exists, ever"). | **V** |
| "There is no cut, on any path." | `TITHE.md:20-21, 155-156`. | **V** |
| "Revenue comes from the subscription alone." | `TITHE.md:20-21`; `backend/functions/index.js:441-447`. | **V** |
| "Tithe is a subscription, with monthly and annual plans." | `Tithe/Services/SubscriptionService.swift:60-61` — `monthlyProductID`, `annualProductID`. | **V** |
| "Eligible new members get fourteen days free." | `Tithe/Services/SubscriptionService.swift:65` — `trialDurationDays = 14`. "Eligible" matches the live gate: `Tithe/Screens/Redesign/PaywallScreen.swift:229-238` (P-55, FINAL 2026-09-20) — a member `isEligibleForTrial` says cannot get the offer is never shown the trial line. | **V** |
| "It renews until you cancel, and you can cancel any time in Settings." | Reused from the shipped, FINAL disclosure: `Tithe/Screens/Redesign/PaywallScreen.swift:234-238` — `Copy.footnoteText`: `"\(price) \(period), renewing until you cancel. Cancel any time in Settings."` (P-55, FINAL 2026-09-20). Prices intentionally omitted per this task's instruction, not because the shipped string omits them. | **V** (pattern reused, prices deliberately dropped) |
| "Terms of Service: https://takeyourtithe.com/terms" / "Privacy Policy: https://takeyourtithe.com/privacy" | `Tithe/Views/LegalConsentView.swift:8-9`; already verified in `2026-09-21-listing-decision-sheet-DRAFT.md` §8. | **V** |

Version B repeats the same sentences in a different arrangement (trust statement moved second,
the three paths condensed into one sentence) — no new claims, same labels apply to the shared
substance. The one B-only line, "into your own savings on Future, carried forward as an unmet
goal on Fitness, or to a charity you chose on Philanthropy," inherits the same **NC — conditional**
label as the Future sentence above for its first clause; the Fitness and Philanthropy clauses are
**V** on the same citations.

---

## Dependencies — what becomes false, and the cut that keeps the field true

**(a) `config/launch.savingsEnabled` is not `true` at submission time (or its default-false
pre-fetch state is what App Review's device actually sees).**
Every "Future" / "your own savings" sentence becomes an overclaim: a fresh install would not
even offer the Future path (`RedesignPathMapping.offeredPaths` filters it out;
`LaunchConfigService` seeds `false`). Exact cut, Version A:

> Delete: *"Future moves it into your own savings, a transfer you make yourself, which Tithe
> simply checks against your accounts."*

and open the next sentence plainly rather than as a continuation of three:

> Replace with: *"Fitness asks for no money at all: the unmet goal carries forward over the next
> two days, and the apps you chose stay shielded until you close the gap. Philanthropy sends it to
> a charity you picked in advance, a gift you complete yourself."*

(This is just the existing Fitness/Philanthropy sentences with the Future sentence in front of them
removed — a true two-path description needs no new copy.)

Exact cut, Version B: delete the clause *"into your own savings on Future,"* from the compound
sentence, leaving: *"Ending early sends your Tithe where you decided beforehand: carried forward
as an unmet goal on Fitness, or to a charity you chose on Philanthropy."*

**(b) The production Plaid cutover / witness-rule deploy has not happened.**
Per `TITHE.md:85-89`, even with `savingsEnabled` true, the deployed backend answers a same-day
self-transfer as "no match" today, because the witness-rule fixes are in source but not deployed.
This does not make the description sentence itself false — the mechanism described ("you make the
transfer, Tithe checks it") is what the code does — but it means a member on Future could see the
verification behave unreliably at submission time. Same cut as (a) is the safe move if this has not
shipped; there is no sentence-level fix for "the check sometimes says no match," only "don't offer
the path."

**(c) Subscription products are not purchasable (StoreKit products not returned / not yet approved
in App Store Connect).**
The closing subscription paragraph does not become false — it describes what the product is
supposed to do — but Apple's review of a build whose IAP products do not resolve is a 2.1
completeness rejection independent of what the description says. No copy edit fixes this; it is a
submission blocker to flag to `tithe-legal-compliance` / whoever owns the App Store Connect
product records, not a wording problem.

---

## Where the voice law was unclear to me

1. **Whether the $10-$200 Tithe range counts as "a price" the task told me not to state.** The
   task's "DO NOT state prices" instruction sits under the Subscription bullet specifically
   ("$9.99/month, $79.99/year"-style figures). I read it as scoped to subscription pricing only,
   not the member-chosen consequence amount (which is a product mechanic, not a price Tithe
   charges), and included the range, grounded in `OnboardingStore.swift:26-27`. Flagging this
   reading for confirmation before it ships — if it's wrong, the fix is deleting seven words in P2
   of Version A ("a rate you choose between ten and two hundred dollars" → "a rate you choose").
2. **"Apple's Screen Time" mark usage.** Used exactly once per version per the task's instruction;
   the decision sheet already flags this phrase as unresolved and this draft did not (could not,
   no network calls) settle it.
3. **The weekly-scheduling paragraph rests on code the app has never been walked past sign-in on
   physical hardware** (`TITHE.md:291-296`). It is accurately described against the shipping code,
   but I was unsure whether a first-submission description should carry a claim that has only been
   verified in the simulator. Left it in Version A (cuttable independently of the money-path
   dependencies above, since it costs nothing about Future/Fitness/Philanthropy) and left it out of
   the shorter Version B.
4. **"close the gap"** (my phrase for finishing a carried Fitness debt) is not a canon term from
   `TITHE.md`, design law, or CopyBank — I avoided the banned "earn back"/"owed" language but wrote
   original phrasing rather than quoting a "final" register string, since I did not find one that
   fits an App Store sentence. Flagging for a CMO pass rather than treating it as settled.
5. **`~/Desktop/Tithe/strategy/03_account_strategy.md`` exists on this machine but describes a
   different, all-lowercase "content pillar" voice for a different account/product context** (its
   opening line: "the ideas are public. the mirror is private."), inconsistent with this app's
   standard-capitalization, no-em-dash CLAUDE.md/design-law voice. Read it per the task's "if
   present" instruction, then set it aside as out of scope for this specific product's App Store
   listing rather than let it override `.planning/design/design-law.md`, which is this app's own
   binding law and was listed as a required "READ FIRST" source.
