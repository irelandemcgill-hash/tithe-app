# Build-24 hardware QA runsheet (2026-08-03 · 2.0 (24) · `Tithe-2.0-build24-978a17a`)

**Supersedes 23's runsheet.** 24 = 23 + every walk ruling implemented. Update over 23,
verify five tabs, then walk ONLY what changed (~25 min):

## Leg A — Fitness editor (5 min)
1. Profile → YOUR TITHE → tap the fitness goal row (chevron now). Editor opens: four
   metrics — Steps / Calories / Logged workouts / Active minutes.
2. Pick each metric once; adjust with −/+ (bands shown under the number). Save.
3. Row reflects the chosen metric + target. Reopen — selection persisted.

## Leg B — Exit flow, rebuilt (8 min)
1. Start a 15-min fitness session. Tap "Step away".
2. Gate 2: the track reads **"Slide to step away"**; **"Keep going" is its own button
   below**. Tap Keep going → back in session, shields on (open a blocked app to prove).
3. Step away again → slide fully. Decision screen: **TWO options** — "Move to unlock
   now" and "Carry the weight forward" (no charity). Subtitle shows YOUR goal per day
   for 2 days (no surcharge — the number equals your goal).
4. Choose carry forward → hero says **"Carried."** (not "Your tithe is due.").
5. Dashboard: **"Carried forward: N <unit> per day · 2 days left."** line under greeting.

## Leg C — Session freedom (5 min)
1. Start a session → chevron-down (top right) dismisses the cover; dashboard usable;
   **"In session · return"** pill under the greeting returns to the cover.
2. Session keeps running while hidden (timer correct on return; shields stay on).
3. Natural completion → **"Complete."** — NOT "Carried." (the walk's 2.4 bug).

## Leg D — Charity round trip (from 23's runsheet Leg 4, unchanged; real money, last)
Method → Philanthropy via switcher (labels: Future dimmed / Fitness / Philanthropy,
in that order) → run 23's Leg 4 as written.

**Findings → `QA-FINDINGS-BUILD24.md`.**
