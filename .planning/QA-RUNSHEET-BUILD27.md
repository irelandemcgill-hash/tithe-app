# Build-27 hardware QA runsheet (2026-08-07 · 2.0 (27) · `Tithe-2.0-build27-93fee1e`)

> **RE-CUT 2026-08-07** after the first simulator pass found three defects, now fixed.
> Use the `93fee1e` archive; `b0631de` is superseded — delete it in Organizer so the
> two cannot be confused (same build number, different code).
>
> | Found on the first pass | Now |
> |---|---|
> | "Move to unlock now" fell straight to **"Carried."** | Fixed. This was a REGRESSION from the P0-4 HealthKit guard: it read a missing App Group key as "denied", and DEBUG builds never wrote that key. Would also have hit anyone who authorized HealthKit in a previous version. |
> | **"Complete."** + sound right after onboarding, no session started | Fixed. Stale session keys from an earlier run were read as a completed session. Onboarding now clears them; autoComplete refuses a session with no recorded target. |
> | **Monthly plan "not clickable"** | It always was — selected and unselected rendered the same border colour, and the background ignored selection, so only 0.75pt of border width changed. Selection now carries in colour and surface. Clipped "Recommended" badge also fixed. |

**This is the audit build.** 26 was the last walk; since then a whole-product audit found
7 P0s and ~20 P1s, all fixed, plus the Dwolla integration removed and the backend deployed.
**577 iOS tests / 18 backend tests, 0 failures.**

Three of these can only be verified on hardware. Do **Leg A first** — it is the one that
was silently corrupting sessions.

---

## Leg A — The earn-back sequence (10 min) · THE CRITICAL ONE

Every foreground used to destroy the earn-back: `reconcile()` overwrote the consequence
phase, goal-met stopped resolving, and a broken session was recorded as **completed**.
Walking away is the whole point of earn-back, so this fired for every wellbeing member.

1. Method = Fitness. Start a **20-minute** session.
2. "Step away" → slide → decision screen → **"Move to unlock now"**.
3. **Background Tithe. Wait 5 real minutes. Walk.** Reopen.
   - ✅ You are still in the earn-back lock — NOT a running session, NOT a timer.
   - ✅ Blocked apps still blocked.
4. While locked, try "Take My Tithe" / any exit affordance.
   - ✅ It must NOT unlock your apps. (Two taps used to clear the shields with no goal met.)
5. Meet the goal (or force it) → ✅ resolves to **Cleared.**
6. Check Profile → Session History: ✅ **exactly one** record for this session, and it is
   NOT marked completed if you broke it.

## Leg B — Fitness debt truthfulness (5 min)

7. Break a fitness session → **"Carry the weight forward"**.
   - ✅ Dashboard line names **both** metrics if your goal is compound
     ("8,000 steps + 30 minutes per day") — it used to show only the first, understating
     the debt by half.
   - ✅ "2 days left", never 3.
8. Break a second fitness session while that debt is still open.
   - ✅ The first debt is **not erased**. (It used to vanish while the app said
     "the debt extends".)
   - ⚠️ Note what it shows — the exact extension rule is an open founder ruling (task #20).
9. On the exit screen after 2+ breaks this week: ✅ the line says "third"/"fourth", not
   always "second".

## Leg C — Money truthfulness (5 min) · needs the charity path

10. Method = Philanthropy. Break a session, complete the donation.
    - ✅ Receipt says "What moved." and the ledger settles.
11. Break a session and **abandon** the donation (close Safari).
    - ✅ Receipt says **"What you owe."** and "Recorded · not yet settled" — it used to
      claim "$10.00 · Pending · settles in 1–3 days" on paths where nothing moved.
12. Ledger → fulfil an owed record → complete the donation.
    - ✅ The record **settles**. This path was completely unreachable before: you paid
      Every.org and stayed owed, with the app inviting you to pay again.
13. Dashboard: ✅ "$X given" reflects real settled donations.

## Leg D — Both color schemes (3 min) · NEW

14. Settings → Appearance → **Dark**. Go to the dashboard.
    - ✅ The milestone line ("N hours back…") is **readable**. It rendered black-on-black
      (1.0:1) and was invisible to anyone whose phone is in dark mode.
    - ✅ The hero card has visible edges; module cards are not inverted.
15. Switch to **Light**, break a fitness session to reach the exit-decision screen.
    - ✅ You can see **which option is selected** (was 1.5:1).
    - ✅ The repeat-break warning line is readable.
    - ✅ "Return" on the completion screen looks like a button (was 1.2:1).

## Leg E — The watch (2 min) · only if you have it paired

16. Complete any session on the phone first (this clears the stored app selection).
17. From the wrist, try to start a session.
    - ✅ Begin is **disabled** with the "apps not set up" line — it must NOT start.
      It used to start a fully-charged session with **zero apps blocked**.

## Leg F — Quick regressions (3 min)

18. Home: ✅ one "Begin a session" button, no quick-start card; it opens setup with the
    duration you last used, and Begin honors it.
19. Setup → **Cancel** → ✅ you can still reach the paywall / the app behaves normally
    (Cancel used to park the state machine and suppress the paywall until a cold launch).
20. Start a session, sit on the exit-confirm screen past your session's end.
    - ✅ It **completes** rather than charging you.
21. Profile → edit your display name / toggle a community setting.
    - ✅ It persists. Firestore rules were denying every profile write after your first
      session.

---

## Known, deliberate, not bugs
- **Savings/Future is hidden** from onboarding — the rail is gone (Dwolla removed) and
  verified self-transfer is not built. Fitness and Philanthropy only.
- **The `.web.app` marketing page** still names Dwolla; the fix is staged but hosting was
  not deployed (it would regress the live privacy page). Task #19.
- **Ledger amounts** record what Tithe asked for, not what you actually typed at Every.org.

**Findings → `QA-FINDINGS-BUILD27.md`.**
