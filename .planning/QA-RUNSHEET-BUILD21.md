# Build-21 hardware QA runsheet (2026-08-02 · 2.0 (21) · archive `Tithe-2.0-build21-98f4db5`)

**Vehicle:** TestFlight 2.0 (21) — the RC. **Update over your existing install** — the
upgrade is the real-data migration test; your phone is the final word.

**Why this build matters more than a normal walk:** 21 carries everything since build 14
was last on hardware — five uploaded builds *plus* the 18-commit batch *plus* the audit.
Specifically new and never device-tested: the fail-closed paywall gate, the two-day fitness
carry-forward, the fitness money-receipt routing fix, the charity receipt status copy, the
"What's it worth?" amount screen, demo-data opt-in gating, the real-name greeting, and the
shield-restore teardown.

**~55 min total. Order matters — the charity leg moves real money, do it once, last.**

---

## Leg 0 — Update + first launch (5 min)

1. Install 21 from TestFlight **over** your existing build (do not delete first).
2. Cold launch. Expected: **no paywall flash** (you're subscribed — the new gate waits for
   the entitlement check before it can fail closed; a flash here fails the leg), dashboard
   loads, history intact (sessions/ledger survived the update).
3. Greeting reads **"Good [morning/afternoon/evening], Ireland,"** — from your Apple-ID
   profile now, not the old hardcoded token. Same words, different source; what you're
   testing is that a name shows at all.
4. Dashboard shows REAL data only (your true hours, real ledger) — no "42 hours", no
   "$225 redirected" module. Demo content is env-var-gated out of Release builds.

- [ ] **PASS** / **FAIL** — Notes: _______________

## Leg 1 — Fitness path: two-day carry-forward + no money receipt (12 min)

*Method must be Your Wellbeing (switch in Profile → Your Tithe → change method if needed).*

1. Start a short session (15 min) with a fitness goal configured.
2. Break it: Step away → slide to confirm. Expected on the decision screen: three options,
   carry-forward subtitle reads **"per day for the next 2 days"** (was 3 — founder ruling;
   a "3" here fails the leg) and the daily number is your goal + **half** the deficit.
3. Choose **Carry the weight forward.** Expected terminal screen: the **acknowledgment**
   screen ("Your fitness goal is logged.") — **NOT the money receipt.** If you see
   "What moved. / Amount $X / settles in 1–3 days," that's the audit's headline leak
   regressed: hard fail.
4. Ledger afterward: the fitness entry shows a **step/minutes goal, never dollars**, and
   the dashboard's unsettled line does NOT appear (fitness debts are not money owed).
5. Start another session; confirm the elevated goal is what the shield/fitness surfaces
   show, and strikes/permission behavior is unchanged.

- [ ] **PASS** / **FAIL** — Notes: _______________

## Leg 2 — Session integrity spot-checks (8 min)

1. Start a session, open a blocked app: shield shows (standard variant for money methods,
   fitness variant with live progress for wellbeing). Tap Close — app stays blocked.
2. In-session: "Step away" → **Keep going** → session resumes, shields still on (open the
   blocked app again to prove it).
3. Background the app 2+ min mid-session → return: timer correct, session intact.
4. Let one short session complete naturally: completion screen, ledger hour increment,
   Live Activity ends cleanly.

- [ ] **PASS** / **FAIL** — Notes: _______________

## Leg 3 — Starting Schedule (Phase 9 carryover — never hardware-walked) (10 min)

1. Profile → FOCUS SCHEDULES → the guided starting-schedule flow: answer the three intake
   questions → accept the draft.
2. Expected: real schedule rows appear in the Schedule tab (month view dots + overview
   rows), each row shows your method + rate line (fitness members: **no** dollar rate).
3. Wait for (or set) a scheduled window to arrive: shields apply from the schedule with
   the app closed. `sessionIsActive` handoff: opening Tithe during the window shows the
   session as active.
4. Delete/disable one schedule; confirm its window no longer fires.

- [ ] **PASS** / **FAIL** — Notes: _______________

## Leg 4 — Charity path, live money, one pass (Phase 8.3/8.4) (15 min)

*Method = A Worthy Cause. This is the path that's live on launch day. Small real amount,
founder only.*

1. Start a session, break early, slide through both gates. **Exit-confirm screen** should
   read the charity line: **"You'll finish this with Every.org in a moment. It's done as
   soon as you are."** (not "1–3 business days" — that copy is retired on this path).
2. Confirm → Every.org opens in-app with the right charity slug and exact stake amount in
   the URL. Apple Pay offered (device-only capability).
3. Complete the small donation. Expected: automatic return to the app (no manual switch),
   confirmation screen "given. / the donation is complete."
4. **Receipt check (audit fix):** the receipt's Status row reads **"Completing with
   Every.org"** — not the savings settlement line. "Given to date" total counts
   **completed** donations only.
5. Ledger: entry settled (not owed). Later: Every.org receipt email arrives.
6. **Timeout sub-leg (no money):** run one more break, reach Every.org, **close Safari
   without paying**. Expected: "not completed. / the donation did not complete. it's in
   your ledger." — ledger shows owed; dashboard unsettled line appears with the amount;
   Settle from the ledger re-opens Every.org (cancel again; leave it owed or settle it,
   your call).

- [ ] **PASS** / **FAIL** — Notes: _______________

## Leg 5 — Paywall gate + permission edges (5 min)

1. iOS Settings → Screen Time → toggle Tithe's access **off** while NO session runs →
   reopen Tithe: the re-authorization screen appears; Enable Access → straight back in.
   (No strike — strikes only count mid-session revocations.)
2. Airplane mode → cold launch: app opens to dashboard (entitlement resolves from the
   local StoreKit cache — the fail-closed gate must NOT lock a paying member out
   offline). Turn airplane mode off.

- [ ] **PASS** / **FAIL** — Notes: _______________

---

## Not testable on hardware — known, not gaps in the walk

- **Savings/investments legs (8.1/8.2):** rail is dark; production `savingsEnabled=false`
  (verified live 2026-08-02); the picker never offers Future. Nothing to walk.
- **SwiftData recovery ladder:** requires a corrupted store; verified on-sim. The Leg-0
  update-over-data IS the migration test.
- **Shield-restore failure teardown:** requires an App Group read failure that can't be
  manufactured on device; the no-charge guarantee is unit-tested
  (`SessionServiceTests`, both branch sides).

**Known issue riding 21, deliberately (not a fail):** the early-exit screen may show
"Exit N of 3 this session." — it counts permission revocations, not exits (#111, wording
ruling pending; ships since March).

**Report findings into `QA-FINDINGS-BUILD21.md` — anything failed blocks submission.**
