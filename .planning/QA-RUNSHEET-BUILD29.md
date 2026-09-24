# Build-29 hardware QA runsheet (2026-09-16 · 2.0 (29) · branch `redesign-2026-09`)

**Why this one is different.** The last hardware pass was build 27 on **2026-08-07**, and the last
time anything ran on a phone at all was **2026-07-12**. Since then: 884 commits, 308 of them the
redesign, plans 1 through 8 and two fix plans. Every screen a member sees has been rebuilt, and
**none of it has been on hardware.**

**What this runsheet deliberately is not.** It is not a walk of the whole app. Everything that a
simulator can answer has been answered — 2402 tests, byte-identical fixture captures on every
node, a ship check, mutation-tested pins. Repeating that on a phone buys nothing. **Every leg
below is scoped to something a simulator structurally cannot tell us**, and each says what that is.

**Read this before you start.** The parts of Tithe that carry the actual promise — the shield
holding, the money moving — are the parts the simulator tells us least about. Family Controls does
not enforce on a simulator at all. Health data is synthetic. Plaid and Dwolla are sandboxed and
StoreKit is local. So the confidence I can honestly offer on those is close to zero, and this
pass is where it gets earned.

**Budget: about 70 minutes**, plus a real 5-minute wait in Leg A and an overnight for Leg F's
midnight check.

---

## Leg A — The shield actually holds (15 min) · THE CRITICAL ONE

**What the simulator cannot answer:** anything. `ManagedSettingsStore` shields are not enforced on
a simulator — the app can set them, the OS ignores them. So across a full core-loop rebuild, the
single promise the product makes has been verified only as code paths and screenshots.

1. Grant Screen Time. Choose a handful of apps you actually reach for, including one you open by
   reflex.
2. Start a 20-minute session, any path.
3. Leave Tithe. Open a shielded app.
   - ✅ The OS shield appears and the app does not open.
   - ✅ The shield's **subtitle** names your real state. Fix plan A corrected this so it no longer
     claims a live session from a stale key. If you are in a session it should read as one; if you
     reach a shield outside a session it must not invent one.
   - ⚠️ **Known:** the shield's **title** still reads "In session" during a schedule window with no
     session. That is P-25, proposed and unwritten, not a regression.
4. From the shield, use every control it offers.
   - ✅ None of them unlocks the app without ending the session properly.
5. End the session normally.
   - ✅ Shields lift within a few seconds, and the apps open.
6. Start another session, then **force-quit Tithe** from the app switcher.
   - ✅ Shields stay up. The session is not cancelled by the app dying.
   - ✅ Reopen Tithe: it knows the session is still running and shows the right remaining time.

**If Leg A fails, stop the pass and tell me.** Nothing below matters as much.

---

## Leg A2 — A scheduled block is a session, and you can always end it (10 min) · added 2026-09-18, closes F-26

**Build 29 is no longer on your phone** — you deleted it the day this leg exists to answer (F-26:
Messages was shielded with no way out, and deleting the app was the only exit). **Start from a
fresh install of whatever build carries this fix.** **Choose a HARMLESS app for every step below,
never Messages or Phone** — one you can live without seeing for a few minutes if something does
not behave as described.

**What the simulator answered already:** the logic, and a seeded block on the lane simulator
(`.superpowers/sdd/2026-09-18-scheduled-blocks-are-sessions/task-4-logs/shots/`). **What only your
phone can answer:** whether the shield actually holds and actually explains itself under real
Family Controls, and whether the app actually opens itself from the background.

1. Schedule a weekly block five minutes out, on your harmless app. At its start, before opening
   Tithe: open that app.
   - ✅ The shield reads **"Reclaiming"** / **"Until \<time\>. Open Tithe to end early."**
2. Open Tithe.
   - ✅ You land on **the active session screen** — time left to the block's own end, your standing
     terms, not idle Home with "Start reclaiming". Open the shielded app again.
   - ✅ The shield now reads **"In session"** (a real session owns it now).
3. End early.
   - ✅ The consequence is your standing terms (sandbox only — do not move real money). The app you
     were shielded from opens. Reopen Tithe.
   - ✅ Idle, not re-shielded — the block is spent for today even though it is still running.
4. Schedule a second block. Do **not** open Tithe at all during it.
   - ✅ At the block's end, Tithe opens itself (the `BGAppRefreshTask` path, best-effort — if it
     does not fire within a few minutes of the block's end, that is expected on iOS and not a
     failure; note whether it happened).
5. Schedule a third block, open Tithe during it, and let it run out without ending early.
   - ✅ It completes on its own and **"Reclaimed this month"** moves by the block's length.
6. Schedule a fourth block; while it is running, disable that schedule from Schedule → the toggle,
   BEFORE opening Tithe.
   - ✅ The shielded app opens (shield plan Task 2: disabling the owning schedule lifts its shield).
7. Start a manual session by hand, then disable an UNRELATED schedule while it runs.
   - ✅ The session's own shield HOLDS — an unrelated schedule's removal never touches a live
     session's shield.

**Steps 8–10 added 2026-09-18, whole-plan review + fix wave (FD-121 b, e).** Not checkable on
the simulator: whether iOS actually redelivers `intervalDidStart` on a re-registration, whether
the OS actually lifts a shield unattended, and what the OS shield's copy reads when nobody has
ever opened Tithe during the block.

8. Pay to leave mid-block (as in step 3), then background and foreground Tithe TWICE before the
   block ends.
   - ✅ The app you paid to leave from STAYS OPEN — it must not re-shield. (FD-121 b: every
     foreground re-registers every enabled schedule's `DeviceActivity` monitoring, including one
     whose block is still running; if iOS redelivers a start callback for that re-registration,
     a member who already paid to leave would be shielded again.)
9. Schedule a block, and open Tithe for the first time only in its LAST 10 minutes (under the
   15-minute floor, ruling B-14).
   - ✅ You land on **idle Home**, not the active session screen — no session starts. Force-quit
     Tithe. ✅ At the block's own end, the shielded app opens on its own (the OS lifts the shield
     it raised; nothing in Tithe has to run for this to happen).
10. Schedule a block and never open Tithe at all while it runs. Open the shielded app during the
    block and read the shield's text only.
    - ✅ Matches step 1's text exactly: **"Reclaiming"** / **"Until \<time\>. Open Tithe to end
      early."** — record the exact wording seen, since FD-121 (a) flags that this promised exit
      now costs a Tithe once opening Tithe adopts the block as a session, and promises an exit
      that does not exist at all inside the last 15 minutes.

**What to send back:** pass or fail per step, and for a fail, what you saw, the shield's exact
text if it differs from what is written above, and whether the app opened itself (step 4, 9) or
needed you to open it.

---

## Leg B — Earn-back on real steps (10 min, plus a walk)

**What the simulator cannot answer:** HealthKit on a simulator returns synthetic data you inject.
Real step accumulation, the authorization sheet, background delivery and the goal-met race are all
device-only.

1. Method = Fitness. Reach the Health permission step.
   - ✅ The footnote now reads: *"Tithe reads steps, active minutes, calories, and workouts. Only
     what verifies your goal. Nothing else."* Shipped today; this is its first time on a phone.
   - ✅ Tap through to Apple's own sheet. **The types Apple lists must match those four.** If Apple
     shows a type the sentence does not name, the disclosure is wrong again and I need to know.
2. Set a step goal you can actually reach on a short walk.
3. Start a session, step away, choose to move to unlock.
4. **Background Tithe. Walk. Five real minutes.** Reopen.
   - ✅ Still in the earn-back lock, not a running session, not a timer.
   - ✅ Steps counted are close to what the Health app says. Not exact, close.
5. Meet the goal.
   - ✅ Resolves to cleared, shields lift, and Profile shows exactly one record.

---

## Leg C — Money, sandbox only (10 min)

**What the simulator cannot answer:** Plaid's link SDK behaves differently on device, and the
Dwolla rail has never been exercised from hardware on this build.

> **Sandbox only. Do not move real money, and do not link an account you would mind seeing in a
> sandbox record.** If anything asks for production credentials, stop.

1. Link an account through the real Plaid flow on the phone.
   - ✅ The link screens are the redesign's, and the consent copy is the counsel-locked wording.
2. Reach an obligation. Let one settle attempt fail if the sandbox lets you force it.
   - ✅ Home draws the failure notice. Fix plan A built this and its whole point is that Home says
     so when money did not move. It is retired once you have seen it, not on a timer.
3. Open the ledger.
   - ✅ It scrolls, and the empty state reads "Your tithes will appear here." if you have none.

---

## Leg D — Subscription (5 min)

**What the simulator cannot answer:** StoreKit local testing is not the sandbox. Trial start,
restore, and the receipt path differ.

1. Reach the paywall. Start the trial in the App Store sandbox.
2. Delete and reinstall. Use **Restore purchases**.
   - ✅ Your subscription returns without paying again.
3. ⚠️ **Known:** the paywall's live StoreKit bridge is a staged proposal you have not converted, so
   confirm what you are actually exercising before you judge it.

---

## Leg E — Notifications and the Live Activity (5 min)

**What the simulator cannot answer:** APNs delivery, and Live Activity rendering in the Dynamic
Island, which the simulator gets wrong routinely.

1. Grant notifications. Start a scheduled session.
   - ✅ The notification actually arrives, on time, and its copy is one sentence, not two variants.
     ⚠️ P-26 proposes collapsing the two; if you see either, that is the open item.
2. With a session running, look at the Lock Screen and the Dynamic Island.
   - ✅ The Live Activity shows the countdown and it ticks.
   - ⚠️ **Known:** it ends immediately rather than holding a final state. FD-75 and P-27, proposed.

---

## Leg F — Survival (5 min now, one overnight)

**What the simulator cannot answer:** real backgrounding, OS-initiated termination, and the
midnight rollover with a real clock.

1. Session running: background, wait, reopen. ✅ Countdown is correct, not restarted.
2. Force-quit mid-session, reopen. ✅ Still running, right remaining time.
3. **Overnight:** mark a habit, leave the app open, look at it the next morning.
   - ✅ Today's marks have reset and the day count moved. The rest-day and day-count logic now
     re-reads on foreground, which was a fix; this is the check that it works against a real clock.

---

## Leg G — VoiceOver (10 min) · there is a known finding waiting for you

**What the simulator cannot answer:** I probed the accessibility tree programmatically and my own
reviewer graded that probe as a **proxy that over-collects** — it walks more than VoiceOver
actually reaches, and it does not model traversal order or occlusion. Only a real rotor settles it.

1. Turn VoiceOver on. Open Home.
   - ❓ **FD-86:** my probe says 11 of 26 announced elements on the just-reclaimed Home are
     **decorative texture** — ten stops named "SuedeGrain" plus one named after a ground asset
     file. Swipe through and count what you actually hear. If you hear them, FD-86 is confirmed and
     it is fifteen call sites of mechanical fix.
2. On the same screen, listen for a finish time.
   - ✅ You should hear nothing where there is no timestamp. Until today a fabricated "Finished at
     21:22." was announced there while being invisible on screen. It is fixed; this confirms it.
3. Walk the commit paths in a session setup.
   - ❓ The path panels may not announce which one is selected. The onboarding equivalent does.

---

## Leg H — The redesign on a real display (10 min)

**What the simulator cannot answer:** colour, contrast, photography, and how the type actually
feels at arm's length.

1. Walk Home, the session loop, Worthy Habits, Schedule, Clarity, Community.
   - ✅ The photography reads as intended, not muddy. ⚠️ These are still the drop's stand-in images;
     final photography is its own gate.
   - ✅ The habits head block has the breathing room you asked for (FD-81).
2. Both appearances, and Dynamic Type at a couple of larger sizes.
   - ✅ Nothing truncates. A disclosure that clips is worse than none — that happened today on the
     Health footnote and was caught before it shipped.

---

## Known, deliberate, not bugs

- **Profile and Settings are still the legacy screens.** The redesign versions exist but are wired
  to nothing; the live Profile tab is the old settings view. That is plan 9's subject.
- Several Clarity and Schedule controls are gone rather than inert: labels that named views the app
  cannot open were cut today.
- The **notifications** permission step still ships the register you ruled against (D6/D15). The
  Health step was corrected today; its sibling was deliberately not.
- Six Home surfaces draw money-failure notices under the flag; the shipped route draws fewer.
- Anything reached only by `-titheScreen` is a fixture and not a member path.

## Leg I — the Release build is the redesign (30-40 min) · added 2026-09-19, the flag flip; widened
same day past sign-in once the money-path fixes and the sign-in fix landed

**What the simulator cannot answer:** whether an App Store-signed, Release-configuration build
carries the redesign at all, and — past sign-in — Family Controls enforcement, HealthKit, and real
Plaid/StoreKit. Every walk to date, including Legs A-H and the lane-simulator Release walk
(`.planning/redesign/release-flag-walk/MANIFEST.md`), stopped at Sign in with Apple: a simulator
cannot mint Apple ID credentials. **Nothing past sign-in has been seen running in this build, by
anyone, before this leg.**

### Preconditions — check every box before you start

- [ ] **Fresh install of a RELEASE build via the new `Tithe (Release)` scheme**
      (`Tithe.xcodeproj/xcshareddata/xcschemes/Tithe (Release).xcscheme`), not a Debug install and
      not Xcode Run on the default scheme.
- [ ] **`config/launch.savingsEnabled = true` is set by you** (a founder deploy step, not done by
      an agent — D-R1(a), register §T addendum 2). Until this is set, the shipped (pre-redesign)
      chooser withdraws Future (`Screen6_Redirect.swift:35,280`). *(Corrected 2026-09-19: the
      redesign's fork, setup paths step and recommendation card now honour this flag too — the
      kill switch was converted the same day, `924fa1b`/`f157eef` — so with the flag left `false`
      you should see TWO paths, Fitness and Philanthropy, on every redesign surface, not just the
      shipped ones. See the new steps at the end of this leg for the walk that proves it.)*
- [ ] **The backend is DEPLOYED with the witness fixes** — `b82c614` (same-day calendar-match rule,
      one day of grace) and `ef24b7c` (one witness call resolves every outstanding obligation, not
      just the one being checked). **Until that deploy:** step 11 below (a same-day transfer) is
      EXPECTED to answer "no match" against the currently-deployed server, because the deployed
      `witnessRule.js` still compares Plaid's date-only field against the exit's full timestamp
      (FD-123(a), not yet live). The APP itself works against either server — nothing in the client
      needs this deploy — only the server-side answer to "did this transfer match" changes.
- [ ] **A harmless app is chosen to shield — never Messages or Phone.** The shield blocks the
      chosen apps for the walk's duration; do not select anything you need mid-walk.
- [ ] **Plaid is PRODUCTION in a Release build** (`PlaidConfiguration.isSandbox` is false,
      `PlaidConfiguration.swift:11-17`, confirmed in the lane-simulator walk). Use **real bank
      credentials, your own account only.** Do not test with a stranger's or a test account.

### Steps — each with what success looks like

1. **Sign in with Apple.** Tap the threshold's "Create an account", then the panel. **Success: the
   panel shows only the kicker, the Apple control, and Back** — no email field, no password field,
   no "Or use your email" divider (removed under FD-124(a), commit `4093eaf`; the dead form the
   lane-simulator walk found at `23-signIn-create-panel.png` no longer exists). Apple's sheet
   appears, and on success the app moves on by itself.
2. **Screen Time permission.** Success: the system Screen Time prompt appears; after Allow the row
   reads as done. Also try denying once and confirm the screen says so and offers a way forward.
3. **App selection.** Success: the system picker shows your real installed apps; pick the one
   harmless app from the precondition above; the screen names the count.
4. **The path screen offers Future → Fitness → Philanthropy, in that order and no other.** This is
   the D-R1 evidence from the lane walk (`10-fork.png`) — record whether the order and the set of
   three hold.
5. **Future: amount, then link a real account.** The amount screen: success is the hero figure
   showing your typed number. The link screen: success is Plaid Link opening, walking your source
   account (`LinkAccountsHandoff.swift:50`, `purpose: .source`) then your savings destination —
   **only a Savings card is offered** (`LinkAccountsPolicy.swift:21-22`, brokerage hidden at V1) —
   and the screen reaching its complete state and advancing on its own. If it does not advance,
   write down exactly what the screen says.
6. **Paywall renders real products.** Success: real prices load and the screen does not strand you
   (there is no skip in Release). **Do NOT buy unless you intend to** — if you do not intend to
   purchase, stop here, record what the screen showed, and resume at a later session once you are
   ready to complete a real purchase (steps 7 onward need an active subscription).
7. **Starting schedule.** Check each row's timing label against the hours actually in it (a known
   residual, D-R4 in the plan: an afternoon block can be labelled "Mornings").
8. **Celebration, then Home.** Success: Home shows only modules with something in them — no zeros,
   no placeholders.
9. **Start a session.** Success: the shield appears on the app you chose, with truthful copy — the
   no-live-session line under a shield you are not in reads **"Until \<time\>." and nothing else**
   when an owning block's end is known, or the title "Reclaiming" alone with no subtitle when it is
   not (P-48, FD-121(a), commit `48d2a89` — the old "Open Tithe to end early." promise is gone; it
   was false once opening Tithe during a block became a paid adoption).
10. **End early on Future.** Hold to confirm (about one second). Success: the exit chain ends on the
    obligation screen reading **"Transfer pending"** (`CopyBank.swift:423`,
    `ObPendingScreen.swift:147`). **Do not settle it unless you mean to move real money — MONEY.**
11. **Make a same-bank transfer of the exact amount, the SAME DAY as the exit.** This is the FD-123(a)
    fix under test (commit `b82c614`, one day of grace, calendar-day match — see the precondition
    above on whether it is deployed yet).
12. **Tap "I've made the transfer."** Success: it settles. **Note bank posting latency separately
    from a match failure** — a real transfer can take hours, or until the next business day, to
    appear in Plaid's feed; seeing "no match yet" right away is NOT by itself a failure of this fix.
    What the member sees meanwhile: the obligation stays in "Transfer pending" with the same
    "Tithe is watching for it" language, and can be tapped again later without any limit
    (`ObligationPolicy.swift`, FD-123(b), commit `47f6f83` — once 7 days pass with still no match,
    the same screen additionally offers confirming on your word, P-49's lapsed line, commit
    `819dda5`).
13. **Settings → change linked account.** Success: it works with no Dwolla-era error (Settings
    re-link, converted same day as the link/paywall bridges, register §T addendum 2).
14. **A scheduled block with at least 15 minutes left becomes a session when Tithe opens** (cross-
    reference Leg A2 above, which is the same mechanism, walked on Debug — this step confirms it
    holds in Release too). Success: the shield line reads **"Until \<time\>." and nothing else**, as
    in step 9.
15. **Text size.** Turn iOS's Larger Text up (Settings → Accessibility → Display & Text Size →
    Larger Text). Success: **Tithe's own text stays at the default size** — the app-wide ceiling is
    now `.large`, the system default (`TitheApp.swift:1321`, founder ruling 2026-09-19 "i want to
    cap text at 100%", commit `e826538`), so nothing in Tithe should visibly grow past what you see
    with the OS setting off. This replaces the older instruction to repeat screens AT 135%: that
    ceiling no longer exists on this build.

### Kill switch + restore purchases hardware steps · added 2026-09-19

Simulator captures already prove the filter and its two states (`.planning/proposals/2026-09-19-kill-switch-redesign.md`,
"What the hardware walk must show"). What only hardware can prove is the live Firestore **fetch**,
which Debug skips entirely, and the real restore control.

16. **Fresh Release install with `config/launch.savingsEnabled = false`.** Cold launch, walk
    onboarding to the path screen. Success: **two paths**, Fitness then Philanthropy, in that
    order; Continue stays inert until one is tapped.
17. **Founder flips the flag to `true`. Relaunch.** Walk to the path screen again. Success:
    **three paths**, Future first.
18. **With the flag `true`, force-quit and cold-launch standing on the path screen from the first
    frame** (do not navigate to it from onboarding — relaunch directly into it if your build/test
    route allows, otherwise reach it as fast as possible after launch). The on-device seed reads
    `false` until the fetch returns, so the screen should open with **two paths** and **Future must
    APPEAR on its own, without you navigating anywhere**, the moment the fetch completes. If Future
    never appears without a navigation, the `@ObservedObject` wiring is wrong — record exactly what
    you saw and after how long.
19. **The Settings method switcher, both directions**, to confirm it is unchanged by the kill
    switch: three rows always shown, Future dimmed and unselectable while the flag is dark, and a
    member already stored on Future can still save Future.
20. **The paywall shows "Restore purchases" under "Start the trial."** Success: the quiet text
    control sits below the pill, subordinate to it, same posture as "I'll do this later" elsewhere
    in the redesign. **Do NOT tap it unless you intend to** — it calls StoreKit's real restore.

**If step 2 shows the pre-redesign UI at all:** `git revert <flip sha>` restores the pre-redesign
Release UI in one commit. The sha is recorded in `.planning/STATUS.md`.

### Leg I, added 2026-09-20: starting a session, Health, and two small fixes (15 min)

Landed 2026-09-20 on your word ("FD-103 a, P-57 yes", register §T addendum 14). No simulator can
show any of this: on a simulator the app-picker check is bypassed and Health is a mock that always
says yes. **Release configuration, real device, a Health-capable Apple Account.**

- **S1. No apps chosen.** Home → "Start reclaiming" → on "Set the terms" clear the shielded apps.
  The button must still look live. Tap it: the app picker opens. It must never start a session.
- **S2. Screen Time declined.** With Screen Time off for Tithe, tap the "Shielded" row: you get the
  Screen Time prompt, not an empty picker.
- **S3. Fitness, first ask.** Path = Fitness, Health never granted: tapping through to commit
  raises the Health screen. Connect → the iOS Health sheet → allow → the session starts once, with
  no flashing or stuck screen.
- **S4. Fitness, declined.** Same, but turn everything off in the Health sheet: no session starts;
  the Health screen shows its own denial line; "Later" / back returns you where you were.
- **S5. The path changed late.** Start as Future, open setup, change the path to Fitness on the
  paths step, commit: the Health screen must appear THERE. (This was the hole in the first build
  of the fix.)
- **S6. Revoked while open.** Grant Health, open setup, leave the app, turn Health off for Tithe in
  Settings → Health → Data Access, come back, commit as Fitness: it must ask again, not start.
- **S7. Back out mid-request.** Health screen → Connect → immediately tap the back arrow → then
  commit and Connect again. The reopened screen must be clean (no denial you never saw) and only
  one session may start.
- **S8. An older grant.** If Health was granted by an earlier install: one tap, no system sheet,
  the session starts.
- **S9. Screen Time revoked mid-flow**, then commit: the button does nothing. That is a known,
  ruled gap (it is logged, not shown). Tell me if you hit it without trying to.
- **S10. A failed deletion.** Airplane mode on → Profile → Delete Account → confirm. You must see
  "Your account was not deleted." with "Try again". Airplane mode off → "Try again" → the account
  is deleted and the app returns to the opening screen.
- **S11. VoiceOver.** On Home, count the stops: the grain texture should no longer be any of them
  (this settles FD-86). On the first manifesto screen, the first swipe must not land on "Previous".

- **S12. Onboarding resumes.** Fresh install → go through onboarding as far as the sign-in screen
  (a path chosen) → swipe the app away → open it again. You must land on the path screen with your
  path still selected, not back at the first manifesto screen. Then: fresh install, quit BEFORE
  choosing a path, reopen: the manifesto, as before.
- **S13. The paywall (sandbox tester).** A fresh tester: the first frame reads "Fourteen days,
  then you decide." / "Fourteen days free…" / "Start the trial", with Terms of Service and Privacy
  Policy under the disclosure; both open. A tester who has USED the trial: "Choose your plan." /
  no "Fourteen days free" / "Subscribe". Airplane mode: the notice and "Try again" sit above the
  two links, and the wording is the trial wording. If only one product is live in App Store
  Connect: one card, selected, with its own price line.

- **S14. A reversed step-away costs no break (Fitness).** Start a Fitness session, hold "step
  away", and on the settle screen choose "Keep reclaiming": the shields come back. Later the same
  week, end a Fitness session early for real. It must be treated as the week's first break, not a
  second. (Known and NOT yet fixed, so expect it: the older settle screen still reads "Second
  early exit this week." on a true first; that is FD-139(b) / FD-140(b), waiting on your ruling.)

- **S15. VoiceOver fix wave (added 2026-09-21; turn VoiceOver on: Settings → Accessibility, or
  triple-click the side button if you have set the shortcut).** Six checks, each device-only:
  (a) End a Fitness session early and hold "step away". On "How do you want to settle it?" the two
  cards should read as ONE stop that says the selected card's name and words. Swipe UP with one
  finger: it should move to "Keep reclaiming" and say so. Double tap "Continue": the shields must
  come back. Before this fix "Continue" always chose "Carry it forward" for a VoiceOver member.
  (b) The same on a carried goal's "Choose how to settle it." screen: swipe up reaches "Give
  instead". (c) On the running-session cover, swipe right from the top: you should reach the clock
  without passing through a run of silent stops. (d) On an exit confirm screen, a row such as
  Amount reads as one stop, label then figure. (e) Profile tab: each switch says its row's name
  ("Reminders", and so on), and a double tap still flips it. (f) In onboarding, after each
  "Continue", VoiceOver should start reading the new screen from its top; and on ending a money
  session early, each of the three gates should be read as it arrives.

- **S16. Production Plaid (added 2026-09-23; functions deployed with `PLAID_ENV=production` on
  09-22).** On the Future path, "Link account" must open Plaid with REAL institutions (Chase, Bank
  of America, your own bank), never "Platypus" or "First Platypus Bank". If you see sandbox banks,
  stop and say so: the deploy did not take.
- **S17. Future appears.** A fresh install's path screen shows three paths: Future, Fitness,
  Philanthropy. Two paths means the savings flag is not being read.
- **S18. Link complete shows YOUR bank (landed 09-22, P-68).** After linking, the headline reads your
  bank and type and last four digits ("<Bank> Savings, ending NNNN."), never "Chase Checking,
  ending 4289." (unless that is really yours).
- **S19. The gift card (landed 09-22, P-64a/65a/66a).** End a Philanthropy session early and close
  Every.org without giving. Home's card must read "$N / to Philanthropy / Reclaiming starts again
  once you give it. / Give now". Anything saying "Future" or "transfer" here is wrong.
- **S20. The knob (landed 09-22).** On "Take My Tithe": TAP the knob once. It should nudge right a
  little and settle back with a light tick, and NOTHING should happen (no exit). Then drag it: the
  exit proceeds. If a tap ever confirms, stop: that is the one thing this change must never do.
- **S21. VoiceOver, second wave (landed 09-22).** With VoiceOver on, walk session setup, the
  permissions steps, a bank link, and the audit: after each step change VoiceOver should read the
  new screen from its top. Listen for a DOUBLE read where a sheet closes at the same time (habits,
  link, setup); note it if it happens.
- **S22. Start during the Fitness lock (audit finding, NOT fixed; the A3 patch is held).** Hold
  "Move to unlock now" on a Fitness break so the earn-back lock is on. Dismiss the cover. Is
  "Start reclaiming" offered on Home? If you tap it, what happens to the lock and the shield? Do
  this LAST in the walk: it can leave a broken session behind.
- **S23. Calendar re-shield (audit finding, NOT fixed).** With a synced calendar event running,
  start its session, pay to leave, then background and foreground the app. If the apps re-shield
  for the rest of the meeting, that is the defect; note the time.
- **S24. Delete account, then check the bank's connected apps (audit finding, NOT fixed).** After
  "Remove linked accounts" in Settings, open your bank's connected-apps list: Tithe should be gone,
  and today it will NOT be. Record what you see; do not re-link on this walk.
- **S25. A Fitness session must end on the Fitness screen (founder report 2026-09-24, build 30, NOT explained).** Fresh install. Home, Start reclaiming, on the terms screen pick Fitness and a step count, Continue, on the paths step confirm Fitness is the one drawn as selected, Continue, on Review read the path line aloud (it must name steps, not dollars), Start. Open a blocked app once and note what the shield says (a step goal, or a dollar amount). Then end early through the shield. Expected: the Fitness decision screen, never a dollar figure. On 09-24 this ended on the $10 Future gate; the code has no automatic path writer, so the walk records where the path shows Future first: paths step, Review, the shield, or the exit. Screenshot each.

Still open and NOT fixed by this, by your earlier rulings: a Fitness session started from the
Watch, from a calendar event, or by a scheduled block does not ask for Health.

**Send back for this leg specifically:** which numbered step, what you saw, a screenshot. If a step
cannot be reached (the paywall stop, for instance), say which steps after it you could not test and
resume the walk once you can.

---

## What to send back

Per leg: pass or fail, and for a fail, what you saw and where. Screenshots for anything visual.
For Leg A, if the shield does not hold, say so first and stop. For Leg G, the count of texture
stops you actually hear settles FD-86 either way.
