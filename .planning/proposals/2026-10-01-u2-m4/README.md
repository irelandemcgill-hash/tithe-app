# U2, M4 and the gift headline: the pictures for landing (2026-10-01)

Branch `staged/u2-m4`, worktree `~/Tithe-staged-u2m4`, cut from the lane at `02181ae6`.

Plan: `.planning/plans/2026-10-01-u2-m4-gift.md`. It has sections T1 to T8, T3b, U2F, M4F and FR.

Rulings:
- Addendum 45: M4 and M6 converted.
- Addendum 51: her delegated decisions. "End now" records the hour as interrupted with no strike; a goal met after the end counts as met; P-165.
- Addenda 53 and 54: decisions under her delegation of M4.

**Not landed.** Nothing lands before her word: "land U2 and M4".

**Captures:** simulator, Debug, dark, text size 100%, fixture data, taken at `465bb5ed`. iPhone 17 (iOS 26.2), iPhone SE, iPhone 16 Pro (iOS 18.6) and iPhone 15 Pro (iOS 17.5); each picture names its device and route. `final/sheets/u2-m4-pictures.pdf` puts the board beside the app. E7 with no goal readable is a fixture route: since the M4 fixes, a real restore with no goal on record clears out to Home.

**Ship check:** PASS at `465bb5ed` (2026-10-01): iOS 3004 executed / 4 skipped / 0 failed; backend 153/153; Release build. Floor 2951 → 3004 (`018cfed0`) with its history entry. `#if REDESIGN_ENABLED` sites 32; no `#if` in `PaywallScreen.swift`. Gated edits only in `SessionService` and `FitnessConsequenceService`, each named by the plan and covered by addenda 45, 51, 53 and 54. `startGoalPolling` and `performPollTick` are unchanged.

**Review:** every batch was reviewed. M4 had two payments-engineer reads. U2 had a spec review and an accessibility review. Then one whole-branch review, with its fix round (FR).

## What it does

**U2, a paused shield.** When Screen Time access is off while an hour runs, S5 shows "Shield paused", the time left, P-149 to P-151, "Open Settings" and "End now".
- "End now" ends the hour with nothing charged and no strike. The hour is recorded as interrupted, so it is not counted as reclaimed in Clarity or on the widget.
- When access comes back on, the shield resumes.
- VoiceOver announces the pause, and the time reads as words.

**M4, earn back after iOS ends the app.** Earn back comes back exactly as it was. In particular:
- A goal met after the end time counts as met.
- A restore while the phone is locked waits until Health can be read.
- A window that was already decided is never recorded twice.
- An unreadable Health total never carries more than the gap seen before.

**P-165.** The gift sheet reads "Give $25 to American Red Cross." without the "within 7 days" deadline, which the app never enforced.

**E7 with no goal readable** shows the FINAL "Nothing is lost. It just can't be shown yet." instead of a broken line.

## For her word

1. **"land U2 and M4"**, once the pictures read right.
2. **P-171 and P-172 (PROPOSED).** These are U2's lines when the app count is one or unknown: "Screen Time access was turned off, so the app is open." and "Screen Time access was turned off, so your apps are open."
3. **C-2:** a paused hour that runs out is recorded as completed (reclaimed). Recommendation: convert, so it records as interrupted.
4. **C-3:** every return to the app with access still off adds a Screen Time strike. Recommendation: no strike while an hour is paused on U2. This is consequence logic, so it is hers to convert.
5. **C-7:** the live 30-second poller checks the end time before the goal. "Met after the end counts" therefore holds only for an app iOS ended, not one merely suspended. Recommendation: convert.
6. **OccurrenceEvaluator:** a scheduled hour ended with "End now" is still scored as kept. Recommendation: not kept.
7. **The E7 placement** of the FINAL unreadable sub.
8. **Calls taken on her behalf,** to confirm:
   - R-U2-1: no swipe-aside while paused.
   - R-U2-2: a paused hour brings the cover back.
   - R-U2-3: access back on re-applies the shield.
   - R-U2-4: U2 takes precedence over U3.
   - R-M4-1: the fitness observer reads its first value.
   - The cross-fade under Reduce Motion.
   - Addenda 53 and 54.
9. **Carried polish (not built):**
   - The upsell's session count includes interrupted hours.
   - Access re-granted during earn back does not re-shield (older than this branch).
   - A midnight read, and later ticks reading 0 while locked.

## Not verified (said out loud); owed on a phone
- Turning Screen Time access off and on during an hour, with U2 shown and "End now" tapped for real.
- A killed earn back restored with the phone locked, then opened.
- A VoiceOver walk of U2.
- Clarity after an "End now" hour (no seed creates one).
