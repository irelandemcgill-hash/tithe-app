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

## Landed (register §T addendum 14, "paywall option A, P-55 yes"; `land/paywall-terms-links-option-a`)

Option A shipped, Option B withdrawn and deleted from code (`PaywallScreen.TermsLinksLayout` no
longer exists — `-titheSeedPaywallLinks` retired with it). P-55 is FINAL. Three new captures,
same simulator/Debug/text-size/fixture-price conditions as the table above:

| File | Member state | Launch args |
|---|---|---|
| `landed-eligible.png` | eligible | `-titheScreen paywall` |
| `landed-ineligible.png` | not eligible (P-55, FINAL) | `-titheScreen paywall -titheSeedPaywallTrial ineligible` |
| `landed-unreachable.png` | store unreachable (products can't load) | `-titheScreen paywall -titheSeedPaywallStore unavailable` |

`landed-eligible.png` and `landed-ineligible.png` are **byte-identical** (`cmp -s`) to
`eligible-optionA.png` / `ineligible-optionA.png` above — landing this branch deleted dead code
(the enum, Option B, the fixture) and touched no pixel of the shipped layout.
`landed-unreachable.png` is new: it proves the links row survives the store-unreachable state
(Guideline 3.1.2, `test_legalLinksRowIsNotGatedOnProductsAvailableOrTheFootnote`), which no
capture before this landing exercised.

`eligible-optionB.png` stays as a historical record of the withdrawn option; it can no longer be
recaptured (the code it depicts is deleted).

**Stale elsewhere, found while landing, not corrected here (scope: this folder only):**
`.planning/redesign/paywall-store-unreachable/{paywall-normal-before,paywall-normal-after,
paywall-unreachable,paywall-retrying}.png` and `.planning/redesign/release-day-wave/
paywall-with-restore.png` all predate the legal-links row and show a paywall with no Terms/Privacy
row at all — that gap is exactly the compliance issue this patch closes, so those five files now
misrepresent the shipped screen. They are dated documentation of a prior fix (Hunt #9,
2026-09-20), not a living visual-verification gate, so they were not overwritten here; flagged for
whoever next owns that fix's record. Separately: `_claude_code/reference/` (CLAUDE.md's own
visual-verification hard gate location) **does not exist on this machine** — not in this worktree,
not in the main checkout, not tracked by git on any branch checked (`main`, this lane, the source
proposal branch) — so there is no canonical `paywall*.png` reference to diff against or replace;
this is reported as a repo-state finding, not fabricated.
