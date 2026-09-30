# Step 3, the session loop: the pictures for landing (2026-09-30)

Branch `staged/step3-setup`, worktree `~/Tithe-staged-step3a`. The exits half (`staged/step3-exits`) is merged in (`0d121e0f`). Approved by the founder, verbatim: "approve step 3" (register §T addendum 46); strings: "approve new strings" (addendum 47). Built to her rulings (addenda 44, 45). **Not landed. Nothing lands before her word on these pictures: "land step 3".**

**Captures:** simulator, Debug, dark, text size 100% (`content_size large`), fixture data. iPhone 17 (iOS 26.2) for every state; the covers and the transfer sheet again on iPhone 16 Pro (iOS 18.6) and iPhone 15 Pro (iOS 17.5). Each picture is labelled with its device, iOS version and route. "Live cover" means the real cover presented over Home by a seeded session. "Fixture route" means a DEBUG launch route that draws the screen directly. `final/sheets/step3-pictures.pdf` puts the board frame and the app side by side, one page per state (23 pages, 51 pictures in `final/app/`, routes and devices in `final/app/manifest.tsv`; retake with `final/capture.sh`, rebuild with `final/sheets.py`). Taken at `37857c73`.

**Reading the pictures (fixture data, not defects):**
- The simulator has no linked bank, so the amount is $25 and the destination reads "your financial future" where the board has $40 and Chase Savings.
- The cause is American Red Cross.
- S1 to S3 read the 8,000-step floor, while the session seeds on S5 and after carry 1,500 steps. A real member sees one goal throughout.
- "S1 last selection" reads "Select apps": the simulator has no app tokens to draw. The kept key was checked in the App Group.
- B4 follows her step 2 v2 sheet (addenda 36 and 37: no lines, the days-left line, no hero), not this older board frame. "Confirm on my word" shows on every B4 picture because the fixture seeds force it.
- B7 live shows 5 rows; the board shows 7.
- The S5 column scrolls on an iPhone SE, so the stake's destination and "End early" sit below the fold. That fold is a device check.
- U3 keeps the photo and "End early" and drops the board's third sentence (Q9).
- U7 is E4 with the offline line and the claim hidden, as she ruled (no queue).
- S6 "Nothing moves." is P-154 and E4 Philanthropy "Given, on your word." is P-162, both FINAL.

**Ship check:** PASS at `37857c73` (2026-09-30): iOS 2937 executed / 4 skipped / 0 failed; backend 153/153; Release build. Floor 2876 → 2937 with its history entry (`37857c73`). `#if REDESIGN_ENABLED` sites 32. No `#if` in `PaywallScreen.swift`. Gated files touched only by the converted M2 (`SessionService`) and M8 (`SettlementService`, digest moved in the same commit).

**Review:** every task was reviewed for spec and quality, with fix rounds until clean. Then came one whole-branch review (money path clean: the only gated lines are the converted M2 and M8), one fix wave, and its scoped re-review, which found every item addressed and nothing new broken. Every decision taken on her behalf is in the ledgers (`.superpowers/sdd/step3/progress.md` and the exits ledger), on lines beginning "Ruling:".

## For her word

1. **"land step 3"**, once the pictures read right to her.
2. **U2 "End now"** (her ruling: the hour ends with nothing charged). Still hers:
   - (a) What the record says. `.interrupted`: the time does not count as reclaimed (the agent leans this way). `.earlyExit`: the time counts, but the record reads "ended early".
   - (b) Whether the Screen Time strike added at the foreground check counts in this case.

   U2 is not built until she answers.
3. **M4, earn back after iOS ends the app.** If the goal was met after the app was ended and the end time has also passed, does it count as met? Recommendation: yes. **M4 must land before build 31** (FINDINGS-FOR-FOUNDER.md, finding 1).
4. **F6 tripwires.** Add `SessionService.swift` and `FitnessConsequenceService.swift` to the money-path digest pins, so any change to them fails the suite until she converts it. Recommendation: yes.
5. **P-124, S3's refusal lines** (PROPOSED; drawn today in the "S3 refused" picture):
   - (a) Tithe due: reuse FINAL "Your Tithe is due. Reclaiming starts again once you move it."
   - (b) Already reclaiming: "You are already reclaiming. This can start once that time ends."
   - (c) Anything else: "This could not start. Nothing is shielded and nothing moves."
6. **Derived copy forms.** FINAL strings are composed for shapes the board does not draw. Each needs her word, or a different form:
   - Compound goals are joined with "and": "3,200 of 8,000 steps and 10 of 30 min delivered."; "Apps stay shielded until 8,000 steps and 30 min."; "2,400 steps and 10 min a day for the next 2 days."
   - Other units carry their own word: "10 of 30 min delivered."; "Apps stay shielded until 30 min."; "10 min a day for the next 2 days."
   - E7's second short goal: "20 min to go".
   - S1 and S3 for a Fitness goal: "30 min, Apple Health"; the To cell "Apple Health".
   - B7 unreadable: P-146, with the FINAL "Nothing is lost. It just can't be shown yet." under it.
   - E1: "reclaimed so far", lower case after the figure.
7. **Rulings taken on her behalf, to confirm:**
   - An early exit whose Health reading could not be verified reads "Settled. Nothing is carried." (E8b), not the E9 sheet.
   - A Future member with savings off who picks Future is sent to S2 first.
   - The unit substitution in item 6.
   - E5's "Give now" waits for a connection.
   - S2's Fitness photo differs from the board's.
8. **Two FINAL strings on the Fitness variant, for her eye.**
   - S1 Fitness keeps "What's your attention worth?" over the steps figure.
   - S3 Fitness keeps "Nothing moves unless you end early.", which a Fitness member may read as movement.
   - Keep both, or name a Fitness form (a new P-item).
9. **Found in the final captures.** E7 with no goal readable draws "Apps stay shielded until , or until 3:06 PM." It was reached only by forcing the phase with no goal on record, and the M4 restore (not yet built) is specified to clear an earn back that has no goal. Proposed fix, not gated and no new words: E7 omits that line when no goal is readable. It is built on her word.
10. **Found in review, outside step 3** (proposals, not built):
   - Home's upcoming-schedule slot counts apps only. `HomeView.swift:957-959`, not gated, a follow-up.
   - The session record's "N apps" counts apps only. `SessionService.swift:348`, gated, a proposal.
   - FINDINGS-FOR-FOUNDER.md findings 2 (the link flow can change the destination type) and 3 (B7 shows two rows for one earn-back break; the fix is in the gated `ConsequenceService`).

## Not verified (said out loud); owed on a phone before build 31

- The S5 swipe live, and its fold on an iPhone SE.
- The E7 route live, from a real fitness break.
- E9's timing on the money route.
- The B4 link sheet over Plaid (the agent never drives Plaid).
- A Future-to-Fitness pick through savings off.
- Settings → B7 chrome.
- The result notice under the cover.
- Email sign-in against the real Firebase project.
- VoiceOver on a device.
