# Captures — FD-130(c) paywall Terms/Privacy links

Every capture: **simulator** (iPhone 17 Pro, `E8ABAB3C-B453-4E75-99E2-B8084043B39E`), **Debug**
configuration (`tithe-proposals` derived data), **text size 100%** (default, never enlarged),
**fixture data** — `-titheScreen paywall` (`DebugScreenRouter`) with `ScreenFixtures`' own fixed
plan prices ($79.99 / $9.99, `RedesignPlan.fallbackPrice`), never a real StoreKit product or App
Store sandbox session. Status bar overridden to 9:41 / full signal / charging, the house
calibration convention (`ScreenFixtures.timeLabel`).

| File | Member state | Links layout | Launch args |
|---|---|---|---|
| `eligible-optionA.png` | eligible for the intro offer (`isEligibleForTrial` fixture default `true`) | **Option A — recommended.** One row directly under the compliance disclosure. | `-titheScreen paywall` |
| `eligible-optionB.png` | eligible | Option B. Stacked in the pinned footer beneath "Restore purchases". | `-titheScreen paywall -titheSeedPaywallLinks b` |
| `ineligible-optionA.png` | **not** eligible (`-titheSeedPaywallTrial ineligible`) | Option A | `-titheScreen paywall -titheSeedPaywallTrial ineligible` |

`ineligible-optionA.png` also documents the truth problem this patch does NOT fix: the headline
("Fourteen days, then you decide.") and CTA ("Start the trial") still promise a trial the member
does not get — see `../README.md`'s "truth problem" section.
