# Task 7 dispatch context (controller notes; the brief is the requirements)

## Where this fits
Plan 2 (Branches) Tasks 1 to 6 are done and reviewed. Task 7 closes: full suite, floor, ship check, the section report, the register rows, must-fix and STATUS.

## Commits on the lane since the plan (fc49cf8 was plan 1b's start; plan 2 starts at e56c23b)
e56c23b plan; db476ac merge mainline (C4); fcd8102 floor 1931 -> 1997; 6992324 Task 2 amount; d4b7ee7 plan text (Task 3 minor); 01ddfa8 Task 3 fitness; 71f7d87 Task 2 fix round (pins, S4); c57d40a Task 4 charity; 93e0824 Task 5 link flow; c726435 Task 5 fix round (S7); a24acdb Task 6 proposal docs; c0ff681 Task 6 fix-round docs. Run `git log --oneline e56c23b^..HEAD` for the exact list.

## Nine-node table facts (from the task reports; cite them)
| node | container case | seeded args (after `-titheSeedOnboarding <case> -titheSeedMethod <m>`) | cmp | compare.mjs now | registration-round | pass/fail |
| amountFuture | .amount | amount, future | identical | 3.93 | 3.93 | over 2.5, attributed residual (amount block ~13.5pt low, attribution-register) |
| amountCause | .amount | amount, cause | identical | 3.96 | 3.96 | over, same residual |
| fitGoal | .fitnessConfig | fitnessConfig, wellbeing, -titheSeedFitness fitGoal | identical | 2.02 | 2.02 | pass |
| fitTarget | .fitnessConfig | fitnessConfig, wellbeing, -titheSeedFitness fitTarget -titheSeedFitnessUnit steps -titheSeedFitnessDial 500,5000,250,1500 | identical | 3.56 | 3.56 | over, attributed residual; plus fitTarget-live.png at the policy band (8,000 of 8,000 to 30,000) labelled |
| charityPicker | .charityPicker | charityPicker, cause, -titheSeedCharityCatalogue spec | identical | 7.82 | 7.82 (S5 corrects the plan's 0.00) | over, attributed to the FD-13 CTA fill; plus charityPicker-live.png with Charity.curated names pending FD-24 |
| linkChoose | .linkAccounts (DEBUG seed route) | linkAccounts, future, -titheSeedLink choose | identical | 2.84 | 2.84 | over, attributed (Lucide glyph substitution) |
| linkChecking | same | -titheSeedLink checking | identical | 1.71 | 1.71 | pass |
| linkConsent | same | -titheSeedLink consent | identical | 2.69 | 2.69 (S6 corrects the plan's 4.27) | over, attributed (SF Symbol glyphs) |
| linkComplete | same | -titheSeedLink complete | identical | 1.57 | 1.57 | pass |
Take the exact numbers and bundle paths from `task-2-report.md`, `task-3-report.md`, `task-4-report.md`, `task-5-report.md`, `task-5-fix1-report.md`.

## Live walks with evidence
Task 3 fitness walk: `scratchpad/redesign-phase0-evidence/part2-plan2/fitness-live-0N.png` (Minutes, 30 to 180 step 5, saved exerciseMinutes 40, activeMinutesEnabled false; the App Group was read from the plist because `simctl defaults read` returned a stale snapshot). Amount and charity: seeded-route captures only (no walk needed beyond the writes, which are pinned). Link: seeded bridge only; the live route is the Task 6 proposal (not applied).

## Rulings to reproduce verbatim in the report
B1 to B6 from the plan's Gap Audit; S1 to S8 from `progress.md` (copy them; do not paraphrase).

## Gap Audit disposition
G1 T1 done; G2 none; G3, G4 T2 done; G5 T5 (seeded) + T6 (proposal, founder converts); G6, G7, G8 (S7), G11 T5 done; G9 B4 (FD-25 carried); G10 FD-12 carried; G12, G13, G14 T3 done; G15 T4 done + FD-24 carried; G16 FD-13 carried (register hygiene); G17 T2 to T5 done; G18 C6 carried; G19 T3, T5 done; G20 recorded with S5 and S6 corrections.

## Register rows to add to `.planning/FOUNDER-OPEN-DECISIONS.md` (Open table)
- FD-24: which five causes ship in the charity picker and the every.org slugs for any not in `Charity.curated` (spec names American Red Cross, World Central Kitchen, charity: water are absent; Khan Academy, The Nature Conservancy, St. Jude are shipped but not in the spec). Live route renders the shipped catalogue until ruled.
- FD-25: the linkComplete commitment act. Ruling B4 records the consent on Continue under a static "Agreed" row (prototype); the shipped screen uses a toggle. Recommendation: keep B4; if the toggle is wanted, one row control and a `hasCommitted` gate.
Also note the Task 6 conversion as a founder action (proposal `2026-09-10-link-accounts-live-bridge.md`), and that the shipped `createDwollaFundingSource` returns false today (Dwolla retired), so live linking cannot succeed on either the shipped screen or the bridge until gate 5.

## must-fix-before-c7.md
Add item 7: the link flow's live bridge is a staged proposal; until converted the flagged build shows the shipped `Screen9B_LinkAccounts` for `.linkAccounts` (four redesign nodes captured only on the DEBUG seed route). Owner: Founder (convert), then a one-commit container flip is already inside the patch.

## STATUS.md
Gate 1 row: plan 2 Branches done (nine nodes; link live bridge pending conversion). Do-next: Convergence next (3 nodes), then Home (hard stop). Keep the rest.

## Floor
`MIN_IOS_TESTS` is 1997 after Task 1; measure the full suite on the lane at HEAD and set it to the exact total (Task 5's fix-round full run read 2068; later tasks added none on the lane, Task 6's tests live on the proposal branch only). History line lane `tithe-redesign-p2a`.
