# Build-23 hardware QA runsheet (2026-08-03 · 2.0 (23) · archive `Tithe-2.0-build23-fafef79`)

**Supersedes `QA-RUNSHEET-BUILD21.md`** — 21 was never installed (its archive was invisible
to Organizer; the "22" on TestFlight is an old binary with a bumped number — expire it in
ASC, walk nothing on it). 23 = everything in 21 **plus the walk's two findings fixed**:
the charity picker + nil-charity guard (the launch-path P0) and the Settings method
switcher.

**Vehicle:** TestFlight 2.0 (23), update over your existing install.
**Verify before walking: five tabs on launch = you are on the right binary.**

## Legs 0, 1, 2, 3, 5 — unchanged from the build-21 runsheet
Run exactly as written in [`QA-RUNSHEET-BUILD21.md`](QA-RUNSHEET-BUILD21.md). (~40 min)

## NEW Leg 6 — method switcher + charity picker (run BEFORE Leg 4; ~7 min)

1. Profile → YOUR TITHE → **Method** row. Expected: the switcher sheet opens directly —
   no "identity verification" warning, no habits quiz. Cards: **Your Wellbeing** and
   **A Worthy Cause** only (Your Future hidden — savings dark).
2. Select **A Worthy Cause**. Expected: a "Choose your cause." section appears inline
   with the five curated charities; **Save stays disabled until one is chosen.**
3. Pick a charity → Save. Expected: sheet closes; Method row reads "A Worthy Cause";
   a new **Cause** row shows your charity; the "Tithe amount" row replaces the
   steps/minutes rows.
4. Tap **Cause** → change to a different charity → confirm the row updates.
5. Start a session, then open Profile → Method. Expected: sheet content disabled with
   "Finish your session first." End the session (Keep going → complete or step away).
6. Switch back and forth Wellbeing ↔ Cause once more; confirm every surface follows
   (dashboard module, session-setup consequence line, Live Activity if running).

- [ ] **PASS** / **FAIL** — Notes: _______________

## Leg 4 — charity live round trip — NOW UNBLOCKED (~15 min)

Precondition is now real: switch to A Worthy Cause via Leg 6 and pick your charity.
Then run Leg 4 exactly as written in the build-21 runsheet, with one addition:

- **4b (guard check, no money):** the exit-confirm consequence line and Every.org URL
  must show the charity you picked in Leg 6 — not "your cause", not a default.

*(The nil-charity → visible `.owed` guard itself is unit-tested; on-device it is
unreachable once a charity exists, which is the point.)*

- [ ] **PASS** / **FAIL** — Notes: _______________

**Report findings into `QA-FINDINGS-BUILD23.md` — anything failed blocks submission.**
