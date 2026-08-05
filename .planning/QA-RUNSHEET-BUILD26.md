# Build-26 hardware QA runsheet (2026-08-05 · 2.0 (26) · `Tithe-2.0-build26-3faaa51`)

**Supersedes 25's findings brief.** 26 = 25 + the four build-25 walk findings fixed.
Update over 25, then walk ONLY what changed (~20 min):

## Leg A — Keep going, the real test (8 min)
The build-25 probe is answered from code (remaining DOES count down; "0 minutes in"
was display-only) — this leg proves the three fixes on hardware:
1. Start a **45-min** fitness session. **Kill the app** (swipe up), reopen.
   Cover shows the TRUE elapsed ("5 MINUTES IN", not "0 MINUTES IN") — fix 1a.
2. Tap "Step away" → Gate 2 → "Keep going". Back in session, elapsed still true,
   remaining counting down.
3. Step away again → slide → decision screen → **"Continue session"**. Open a
   blocked app: shields ON. Kill the app mid-session, wait for the session's end
   WITHOUT reopening Tithe: shields must LIFT at the scheduled end (fix 1c —
   monitoring restarts on resume; before, shields outlived the session).
4. One more session, short (15 min): sit on the decision screen PAST the session's
   end, then tap "Continue session" → **"Complete."** presents immediately
   (fix 1b — was a silent dead-end).
5. Natural completion with the app open → **"Complete."** presents.

## Leg B — Begin Focus card line (2 min)
1. Fitness method: the card under the duration reads the GOAL line
   ("8,000 steps if you break early") — no dollars (fix 2).
2. Switch to Future/Philanthropy briefly: dollar line with your amount/destination.

## Leg C — Carried-debt line (3 min)
1. Accept a carry-forward this afternoon. Dashboard line reads
   "… · **2 days left**." (not 3) — fix 3. Unit = the metric the session ran under.

## Leg D — "$X given" (2 min, needs the past donation on device)
1. Philanthropy home: context value reads your REAL donated total
   ("$10 given", not "$0 given") — fix 4. The unsettled standing line is unchanged
   and still shows only what's owed.

## Unanswered from the build-25 walk (carried forward)
- Fix-4 charity-row checkboxes on fitness (founder skipped marking them).
- Charity money leg end-to-end on a fixed build (23's Leg 4).
- Design items with Daniel: "Carried." screen redesign, session-freedom flow/layout,
  debt-line spacing (NOT build items).

**Findings → `QA-FINDINGS-BUILD26.md`.**
