# Step 3: the session loop — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development. One atlas ID at a time; open `design_handoff_tithe_launch/screenshots/session/<ID> *.png` (and `universal/U2`, `U3`, `U7`) and the board frame before coding it; copy text verbatim from the board or her rulings; tokens only. Every subagent brief carries: no background pollers or wait loops, no desktop automation, no banned git, never read `.env`, reports are asserted-by-others until checked in code. Nothing here is executed before the founder's words on the decisions below and "approve step 3".

**Goal:** the session loop (set up an hour, the shield, every way out, and the transfer, ledger and settle screens) matches the handoff's Session Loop and Universal States boards on the new tokens, under her rulings of 28 and 29 September, so build 31 can be cut and walked end to end.

**Architecture:** every screen in the loop already has a redesign file behind `REDESIGN_ENABLED` except E7 (earn back), U2, U3 and U7, and B7's unreadable arm. Most tasks are re-skins inside those files and their Integration flows; the destination resolver from step 2 (`DestinationNaming.destination`) reaches the exit chain; five board photographs are imported the way step 2 imported Home's. The engine (`SessionService`, `ConsequenceService`, `DonationService`, `SettlementService`, `FitnessExitDecisionView`, the schema) is not edited: where a board screen needs engine behaviour that does not exist, it is listed under "Money-path proposals" and stays out of the tasks until she converts it.

**Tech stack:** SwiftUI, XCTest, asset catalog, `simctl` captures; iOS 26.2, 18.6 and 17.5 simulators.

**Spec:** `design_handoff_tithe_launch/` (README, Playbook, Design Rules, Findings; `boards/Session Loop Workbench.dc.html`, `boards/Universal States Workbench.dc.html`; `screenshots/session/`, `screenshots/universal/`), her rulings (`.planning/DECISIONS-2026-09-28-handoff-rulings.md`; `.planning/DECISIONS-2026-09-29-step2-rulings.html`; register §T addenda 27 to 43), and the reconnaissance of 2026-09-30 (three read-only mappers; every citation below re-checked at lane `68e88b2a` where marked).


---

## REVISION 2026-09-30, against her review "Step 3 plan review: flags before approval" (register §T addendum 44). This section wins over everything below it.

Her review's own rule: "Every item gives a recommendation. Unless the founder rules otherwise by number, apply the recommendation." Applied below. Items it marks as hers to rule are listed first and are NOT applied.

### Still hers to rule (not applied)

| Review item | Question | Its recommendation |
|---|---|---|
| 3 (M6) | U2 "End now" with the shield down | "End now" ends the hour with nothing charged, because the shield was down; U2 does not ship without it |
| 6 (U7) | No queue, and U7 as a line on E4 instead of its own screen (changes ruling 9's wording) | confirm no queue and the E4 line; while offline E4 hides "I've made the transfer" and keeps "Later" |
| 12 | "Your Tithe" or "Your tithe" | hers to pick; applied to P-122, P-153 and every string that uses it |
| 24 | E4 Philanthropy says "Settled. Nothing is carried." at once, on an amount Tithe asked for | keep "Settled." or use "Given, on your word." (would be P-162) |
| 25 | "Lapsed" on B7 rows | confirm or name a replacement |
| 1, 2, 4, 5 | Convert M2 and M4 (E7), M1 (E6), M5 (B8), M8 (B4 not linked)? | each task below has an outcome for both answers |
| Date | Ruling 10 (1 October) replaced | she sets the new date with the approval |

### Applied (plan edits)

- **Item 1, E7 (Task 13):** if M2 and M4 are converted, E7 ships with "Carry it forward instead". If not, the link is not drawn, and the force-quit risk (the poller is not restored after a kill, so the apps can stay shielded with nothing updating) is written into Findings for her sign-off before build 31.
- **Item 2, E6 (Task 12):** if M1 is converted, the board's E6 replaces the shipped `FitnessExitDecisionView` and the count fix lands. If not, the count fix does NOT land (so the member never sees both), and the shipped view ships with copy fixes only.
- **Item 4, B8 (Task 17):** if M5 is not converted, B8 does not ship at launch; "Carry it forward" is already the default state.
- **Item 5, B4 not linked (Task 15):** M8 is converted with Task 15, or the not-linked arm's "Link the account" does not ship.
- **Item 7, Q6:** only a swipe down steps the cover aside; "or the tab bar" is removed (the Playbook: covers have no tab bar).
- **Item 8:** S5, E2, U2 and U3 build every duration with `TitheType.fmtDur`; the boards' "1:27" is superseded (addendum 36). Design updates the boards.
- **Item 11, Q17:** discharged and no-goal early exits draw E8b's form ("Settled. Nothing is carried."); Health unverified and a failed shield restore draw E9; S6 only for an hour that ran out on its own.
- **Item 13:** the red rule is quoted as the Playbook words it, "the shield and its schedule" (which is why H8 and H11's Upcoming cards keep the edge); E7's progress track fill is allowed. §1.3's "only on the shielded cell" is corrected to that.
- **Item 21, S1:** the calendar card and the calendar toggle come off S1 for launch (the start is always now, Q1); calendar-driven time belongs to Schedule. P-117 is withdrawn; no calendar-card strings are numbered.
- **Item 22, B4:** all four variants (linked, not linked, Philanthropy, checking) follow the step 2 sheet: the headline leads, the amount is a row, no "outstanding" hero, destinations from the resolver.
- **Item 23, S2:** verified in code, already true: the onboarding fork reads `launchConfig.savingsEnabled` too (`ForkScreen.swift:108,148`, commit `924fa1b9`), so both hide Future by the same rule. Task 6 adds a pin that holds them together.
- **Item 26, E7 photo:** `user-e7.webp` is in the package's map; Task 1 imports it with the others.
- **The date and email:** email sign-in is landed on the lane (merge `088fcffd`, 29 September; register addendum 35); the Email/Password provider is on by her report (not checked by the agent); sign-in against the real project is not verified.

### P-batch changes

| P | Change |
|---|---|
| P-117 | withdrawn (item 21) |
| P-135 | now "%@ a day for the next %@ days." (item 20) |
| **P-154** | S6: "Finished on its own. Nothing moves." replaces the FINAL "Finished on its own. Nothing is due." (item 9) |
| **P-155** | E8c: "%@ of %@ steps delivered. It stays on the record." replaces "N steps were not delivered."; E8c draws no days-remaining line (item 10) |
| **P-156** | E3 Philanthropy: "To %@, given by you." (register row: derived; numbered for her word) (item 14) |
| **P-157** | E1: "%@ hours a year is a language begun, an instrument learnt, a body retrained. One evening a week does that." (register: derived) (item 15) |
| **P-158** | S3: "%@. Reclaim them." with the length from `fmtDur` ("2h 30m. Reclaim them."); replaces the FINAL "Two hours. Reclaim them." (item 16) |
| **P-159** | E8 footnote: "Tithe reads this from Apple Health. Nothing is settled until the target is reached." (register: derived) (item 18) |
| **P-160** | E8: "%d days remaining" (register: derived; also on H11 Carried) (item 18). "The movement is open." is already FINAL. |
| **P-161** | S1 Fitness: "End early and %@ steps are yours to deliver." (item 19) |
| P-162 | only if she picks it for item 24: "Given, on your word." |

The batch is now P-118 to P-161 (43 strings; P-117 withdrawn), plus P-162 if she chooses it.

---

## 0. What she decides before the tasks that name them

Each has a recommendation. "approve step 3" takes every recommendation unless she says otherwise by number.

### Setup and shield
- **Q1. S1 Starts and Ends are tappable on the board, but the engine only starts now** (`SessionService.startSession` has no start-time parameter). Recommend: Starts reads "Now" and is not tappable; Ends is tappable (it sets the length); Length is derived. A scheduled start stays with Schedule.
- **Q2. S1 keeps the app selection between hours?** Today it is deleted after every hour (`SessionService.clearActiveSession`, gated). Recommend: keep the last selection under a new key the setup screen writes and reads (no engine change; the shield's own key is untouched).
- **Q3. S1 for a Fitness member.** The board draws money only. Recommend: the same screen with the goal ("8,000 steps") in the hero's place and no slider, as the shipped setup does today.
- **Q4. S2 on every setup, or only from S1's destination line?** Today it is step 2 of 3 every time and a tap commits. Recommend: reached only by tapping S1's "To Chase Savings" line; a tap selects and returns; S3 follows S1 directly.
- **Q5. S3 when the engine refuses to start.** Today the cover closes silently. Recommend: a one-line notice on S3 above the slider, one string per reason the engine publishes (P-batch).
- **Q6. S5 without "Stay focused".** The board drops it; it is today the only way to Home during an hour. Recommend: a swipe down (or the tab bar) steps the cover aside, as the staged FD-35 change does (`782ec43e`, `staged/ux-rulings-2026-09-21`, not landed); land it with this step.
- **Q7. S7 "Keep this shape?"** Presets are never read on the new route, and "Saved to Schedule for next time" is not true today. Recommend: drop S7 for launch; bring it back when Schedule can read a preset.
- **Q8. U2 (Screen Time turned off during an hour, app in front).** Under addendum 43 the background case is the full-screen gate; U2 covers the foreground case. Recommend: build it; the clock keeps running; "End now" ends the hour with nothing charged (the shield was down), which is an engine question (proposal M6).
- **Q9. U3 (offline during an hour).** "Your record updates when you're back" is true only for the Community presence write; the record itself is local. Recommend the line: P-batch "No connection. The shield holds on this phone." (drops the second sentence).

### Exit chain
- **Q10. E1** drops its headline and rounds the line to "28 hours" as the board does. Recommend: yes.
- **Q11. E2's hold fill:** board cream 15%, code rouge. Recommend: cream (red marks the shield only, her 29 Sept rule).
- **Q12. E3's labels:** board "Your Tithe" (code "Your Tithe is due", final) and a Philanthropy CTA "Give and step away" (new). Recommend: both, as the board; the Future line becomes "Into %@, moved by you." with the resolver (her "never hard-code your savings").
- **Q13. E4 Future becomes a claim surface:** "Yours to move. Tithe starts checking once you say it's done, for seven days." with "I've made the transfer" and "Later"; retires "Tithe is watching for it." and "Transfer pending". Note: the seven days run from the exit, not from the claim (`ObligationPolicy`). Recommend: yes, with the line reworded to be exact: P-batch "Yours to move. Tithe checks once you say it's done, until seven days from now."
- **Q14. E5 (a gift that did not complete):** the board redraws it with "Give now" and "Later". Recommend: yes; "Later" returns Home, where the H2 card holds it.
- **Q15. E6 (Fitness decision):** the board's three choices (Move now, Carry it forward, Keep reclaiming) against the held FD-139(b)/FD-140(b). The redesign screen is unreachable today (a counting bug in the cover's test). Recommend: the board's three choices; the cover fix is non-gated; replacing the shipped `FitnessExitDecisionView` is proposal M1.
- **Q16. E7 (earn back):** a new screen (steps to go, a progress track, "or until 5:30 PM", "Carry it forward instead"). The display is buildable; carry-forward from here, keeping the Live Activity and restoring after a kill are engine changes (M2 to M4). Recommend: build the display now; the exit link waits on M2.
- **Q17. E8 when nothing is carried** (discharged, no goal, Health unverified, shield restore failed) draws "Carried" with nothing in it. Recommend: those cases draw S6 ("Finished") or E9, decided in the terminal flow without an engine change.
- **Q18. E8c:** "The time passed." replaces "The two days passed."; timing stays at the hour's end. Recommend: yes.
- **Q19. E9:** an in-app sheet with the board's body, replacing the system alert and its "session", "owed" and "charged". Recommend: yes.

### Transfer, ledger, settle
- **Q20. B4 not linked:** the board adds "Link the account". Recommend: the pill opens the onboarding link flow in a sheet (no gated change if the existing bridge serves); the headline stays D7's.
- **Q21. B4 Philanthropy:** add "To Feeding America" and "The gift opens on Every.org. Tithe never touches it." Recommend: yes.
- **Q22. B4 while checking:** a visible "Checking for your transfer" line (today VoiceOver only). Recommend: yes, pill dim as built.
- **Q23. B7 (the ledger):** bare rows with opacity tiers and an X, per the board; one ledger (Settings' B9 opens the same). Recommend: yes; "Your Tithes will appear here." with the capital as drawn.
- **Q24. B8 (settle another way):** both choices only close the screen today (FD-6). Recommend: ship the board's two card lines with Carry it forward working (it is today's state) and Give instead converted under proposal M5; if M5 is not converted, Give instead is not drawn.
- **Q25. U7 (a transfer owed while offline):** the board's "It moves when you're back online" contradicts Ruling H (nothing of Tithe's moves) and nothing is queued: the obligation is written locally at once. Recommend: no queue; the line "Your tithe is set. Tithe checks for your transfer when you're back online." (P-batch) on the E4 surface when offline.

### The P-batch
Every board string not already FINAL, numbered from **P-117** (§3). Her word: "P-117 to P-1xx final" or edits by number.

---

## 1. Gap Audit (founder standing rule, 2026-09-09)

### 1.1 Checklist

| # | Step | What exists | Gap | Severity | Owner |
|---|---|---|---|---|---|
| 1 | S1 set up | `Screens/SessionSetupView.swift:36`, mounted `Integration/RedesignSetupFlow.swift:55` | shipped layout; selection lost after every hour; X top-left; "Recurring" section; hard-coded "your Future" | blocks the walk | E (Q1 to Q3) |
| 2 | S1h Health | `Redesign/PermissionsScreen.swift` `.health` | onboarding layout reused; board copy new | degrades | E |
| 3 | S2 | `CommitFlowSessionScreens.swift:45` | asked every setup, commits on tap; old photos | degrades | E (Q4) |
| 4 | S3 refused | `RedesignSetupFlow.swift:131-137` ignores the Bool | silent dismissal | error state missing | E (Q5) |
| 5 | S5 | `CommitFlowSessionScreens.swift:369`, `RedesignShieldFlow.swift` | dial, "Stay focused", no photo, no stake cells, "Redirecting to Future" | blocks the walk | E (Q6) |
| 6 | S6 | `SessionExitScreens.swift:206` | photo, mark | polish | E |
| 7 | S7 | `HomeView.swift:2196-2265` | shipped sheet; presets unread | decision | F (Q7) |
| 8 | E1 to E3 | `CommitFlowSessionScreens.swift:488`, `SessionExitScreens.swift:35,131`, `RedesignExitChain.swift` | copy and fill diffs; no resolver | degrades | E (Q10 to Q12) |
| 9 | E4 | `ConsequenceScreens.swift:237` | statement, not a claim; dead chevron; "Future" fallback | blocks the walk | E (Q13) |
| 10 | E5 | shipped `Views/ConsequenceConfirmationView.swift` fallback | pre-redesign | blocks the walk | E (Q14) |
| 11 | E6 | shipped `FitnessExitDecisionView` always shows; redesign unreachable (`RedesignExitChain.swift:~83` count read after increment) | three-choice board | blocks the walk | E + M1 (Q15) |
| 12 | E7 | shipped `ActiveSessionView` | new screen; progress never shown | blocks the walk | E + M2 to M4 (Q16) |
| 13 | E8/E8b/E8c | `ConsequenceScreens.swift:28,155` | empty "Carried"; dead chevrons; E8c headline | degrades | E (Q17, Q18) |
| 14 | E9 | system `.alert` `TitheApp.swift:~1153` | banned words; not a sheet | degrades | E (Q19) |
| 15 | B4 | step 2 sheet | link route, gift lines, checking line | degrades | E (Q20 to Q22) |
| 16 | B7 unreadable | falls to shipped `LedgerView` | new arm | error state missing | E (Q23) |
| 17 | B8 | `RedesignDebtSettleFlow.swift:27` both dismiss | FD-6 | decision | F + M5 (Q24) |
| 18 | U2 | none | foreground revoke during an hour | error state missing | E + M6 (Q8) |
| 19 | U3 | none; no reachability reader in the app | offline notice | error state missing | E (Q9) |
| 20 | U7 | none | offline E4 line | error state missing | E (Q25) |
| 21 | photos | `user-s2a/b/c`, `user-s5`, `user-s6` not in the catalog | import | degrades | E |
| 22 | destination | the exit chain never calls `DestinationNaming` (`RedesignSessionLoopMapping.swift:36,101-103,278`; `RedesignShieldFlow.swift:29`) | "Future" / "your savings" literals | blocks (her rule) | E |

### 1.2 Interaction models (the asynchronous gaps)

**U3 and U7: offline.** Design decision: a reachability reader (`NWPathMonitor`, a new non-gated file) publishes online or offline; the shield and the obligation are local and do not wait on it; the only offline surfaces are a one-line notice on S5 (U3) and the E4 line (U7). Nothing is queued by Tithe because nothing of Tithe's moves.

```mermaid
sequenceDiagram
    participant R as Reachability (new, read-only)
    participant S as S5 shield
    participant X as Exit chain (E1 to E4)
    participant C as ConsequenceService (gated, unchanged)
    R-->>S: offline
    S->>S: draws the U3 line under the cells
    S->>X: End early
    X->>C: confirmTitheAndExit (as today)
    C-->>X: owed record written locally
    X->>X: E4 draws the U7 line while offline
    R-->>X: online
    X->>X: E4 drops the line, witness check runs on next foreground (as today)
```

```mermaid
stateDiagram-v2
    [*] --> Online
    Online --> Offline: path unsatisfied
    Offline --> Online: path satisfied
    state Offline {
        [*] --> ShieldHolds
        ShieldHolds --> OwedLocally: end early
    }
```

**E4 as a claim surface (Q13).** "I've made the transfer" calls the same `settlementService.settle` the B4 sheet calls; results route as B4's do (settled to H7, pending to H6, failed stays with P-98). "Later" returns Home, where H2 holds the transfer.

```mermaid
sequenceDiagram
    participant E as E4
    participant V as SettlementService (gated, unchanged)
    participant H as Home
    E->>V: I've made the transfer
    V-->>E: pending, settled, or failed
    E-->>H: pending, H6
    E-->>H: settled, H7
    E-->>E: failed, P-98 on E4
    E-->>H: Later, H2
```

**B7 unreadable (Q23).** Design decision: a redesign arm with "Try again" that re-reads the store once; still unreadable keeps the arm; readable draws the rows.

```mermaid
stateDiagram-v2
    [*] --> Reading
    Reading --> Rows: records read
    Reading --> Empty: no records
    Reading --> Unreadable: store throws
    Unreadable --> Reading: Try again
```

**U2 (Q8).** Design decision: while an hour runs and access turns off with the app in front, S5 draws U2 in place (eyebrow "Shield paused", the time left, the two lines, "Open Settings", "End now"); access back on returns to S5.

```mermaid
stateDiagram-v2
    [*] --> Shielded
    Shielded --> Paused: authorization off, app in front
    Paused --> Shielded: authorization back on
    Paused --> Ended: End now (M6 decides what is recorded)
    Shielded --> Gate: authorization off while backgrounded (addendum 43)
```

### 1.3 State matrices for new screens and states

| Screen | States | Components that change |
|---|---|---|
| E7 earn back | counting, target reached (to E8b), time ran out (to E8c) | figure (steps to go), red track fill, end-time line |
| U2 | paused, resumed | eyebrow, body lines, pill "Open Settings", link "End now" |
| U3 | online, offline | one notice line under the cells |
| U7 | online, offline | E4's sub line |
| B7 unreadable | reading, unreadable, rows, empty | body, "Try again" pill |
| S3 refused | ready, refused(reason) | notice line above the slider; slider stays enabled |
| E9 sheet | shown, dismissed | sheet with headline, body, "Continue" |

Component hierarchy and tokens follow step 2: `TitheDark` ground `#22160C`, surface `#2E1F13`, glass and quiet-tone pills, `TitheType.fmtDur` for every duration, the 3px red edge only on the shield's shielded cell, photos through `HomeBoardPhoto`/`TitheFramedPhoto`.

---

## 2. Global constraints

- Copy FINAL through the register; new strings only as P-117 onward on her word. Never hard-code "Future" or "your savings" (addendum 36). Durations read "1h 27m", never "1:27" (addendum 36). Banned words: window, session (except grammatical fallback), owed, unlock, streak, discipline, failure, punishment.
- Money path is a hard gate: no edits to SettlementService, ConsequenceService, ConsequenceStore, ObligationPolicy, ObligationSurface, DonationService, LinkedAccountStore, FitnessExitDecisionView, ConsequenceRecord, BankConnectionService, WitnessRule, SessionService, SessionPhase, ShieldEnforcementService, LaunchConfigService, Schema*.swift, TitheMigrationPlan, QuizViewModel, HabitRecommendationEngine, SubscriptionService. Calling their existing public methods from a new surface is allowed and is named in the task.
- `#if REDESIGN_ENABLED` sites stay 32. No `#if` in `PaywallScreen.swift`.
- Dark only; no hairlines, shadows or middle dots; one display number per screen; nothing below 55%; the red edge marks the shield only.
- Pictures before landing, labelled; tested on iOS 26.2 and on the 18.6 and 17.5 simulators for any change to the shell or covers.
- Floor 2876 plus tests added, history entry in its own commit.
- Branch `staged/step3-session-loop` in `~/Tithe-staged-step3` from the lane head; one writer; subagent-driven with task reviews and a final whole-branch review, as step 2.

## 3. P-batch (board strings not FINAL; PROPOSED until her word)

| P | String (verbatim from the board, or reworded where a rule requires, marked) | Where |
|---|---|---|
| P-117 | Also during calendar events | S1 toggle |
| P-118 | End early and %@ moves to %@, by you. (resolver; board "to your savings") | S1 line |
| P-119 | Fitness reads from Apple Health. | S1h |
| P-120 | Only needed when your time goes to Fitness. Future and Philanthropy work without it. | S1h |
| P-121 | %@ steps, Apple Health | S2 Fitness panel |
| P-122 | Your Tithe | S3 cell, E3 label |
| P-123 | To | S3 cell |
| P-124 | (one line per start refusal the engine publishes; drafted at execution, listed for her word) | S3 notice |
| P-125 | If ended early | S5 cell |
| P-126 | Give and step away | E3 Philanthropy |
| P-127 | Into %@, moved by you. (resolver; replaces the FINAL "Into your savings, moved by you.") | E3 Future |
| P-128 | Yours to move. Tithe checks once you say it's done, until seven days from now. (reworded for accuracy, Q13) | E4 Future |
| P-129 | Later | E4, E5 |
| P-130 | The gift didn't complete. | E5 |
| P-131 | It stays open in your record. Give when you're ready. | E5 |
| P-132 | %@ of %@ steps delivered. | E6 |
| P-133 | Move now | E6 |
| P-134 | Apps stay shielded until %@ steps. | E6 |
| P-135 | %@ a day for the next 2 days. | E6 |
| P-136 | steps to go | E7 |
| P-137 | Apps stay shielded until %@ steps, or until %@. | E7 |
| P-138 | Carry it forward instead | E7 |
| P-139 | The time passed. | E8c |
| P-140 | Your apps could not be shielded again, so the time ended. Nothing moved and nothing is carried. Start again whenever you like. | E9 |
| P-141 | Link the account | B4 not linked |
| P-142 | The gift opens on Every.org. Tithe never touches it. | B4 Philanthropy |
| P-143 | To (B4 row) | B4 Philanthropy |
| P-144 | Checking for your transfer (visible; today VoiceOver only) | B4 checking |
| P-145 | Your Tithes will appear here. | B7 empty |
| P-146 | We can't read your record right now. | B7 unreadable |
| P-147 | %@ steps. Stays open. Nothing changes. | B8 card 1 |
| P-148 | %@ to a cause you choose. Settled once given. | B8 card 2 |
| P-149 | Shield paused | U2 |
| P-150 | Screen Time access was turned off, so the %@ apps are open. | U2 |
| P-151 | Turn access back on and the shield resumes. | U2 |
| P-152 | No connection. The shield holds on this phone. (board adds a second sentence that is not true; Q9) | U3 |
| P-153 | Your tithe is set. Tithe checks for your transfer when you're back online. (reworded for Ruling H; Q25) | U7 |

Strings the board uses that are already FINAL keep their numbers (ruling 1): among them "Keep reclaiming" (P-77), "End early" (P-79), "Settled. Nothing is carried.", "I've made the transfer", "Confirm on my word", "Give now", "Every Tithe.", "Choose how to settle it.", "Carry it forward", "Give instead", "Continue", "Open Settings", "Try again", "Nothing is lost. It just can't be shown yet."

## 4. Money-path proposals (not tasks; each needs her conversion)

- **M1.** Replace the shipped `FitnessExitDecisionView` with the board's E6 and retire its three-screen variants (FD-139(b)/FD-140(b)); moves the digest pin.
- **M2.** `SessionService`: a transition from earn back (E7) to carry it forward (today `chooseFitnessDebt` guards on the decision phase).
- **M3.** `SessionService`/`SessionPhase`: keep the Live Activity through earn back.
- **M4.** `SessionService.reconcile`: restore the earn-back poller after the app is killed (FD-36).
- **M5.** B8 "Give instead": open the gift flow and close the debt only on the gift's completion (convert `.planning/proposals/2026-09-13-fitness-debt-give-instead.md`, FD-6).
- **M6.** U2 "End now" with the shield down: what is recorded and charged (`SessionService`, `ConsequenceService`).
- **M7.** FD-140(a) "settle survives a kill" (staged `1f684304`, reviewed safe, unconverted).
- **M8.** `SettlementService.hasLinkedDestination` reads the source account, so "not linked" on B4 tests the wrong account (ENG-3 C-1).
- **M9.** A kill during the Every.org handoff within five minutes writes no record (Findings E4).

## 5. Tasks (order; one atlas ID at a time; captures after each)

1. **Photos.** Import `user-s2a`, `user-s2b`, `user-s2c`, `user-s5`, `user-s6` with `scripts/import-handoff-photos.py`'s pattern; slot pins.
2. **The exit chain reads the destination.** `RedesignSessionLoopMapping` (`:36`, `:101-103`, `:278`) and `RedesignShieldFlow` (`:29`) take `DestinationNaming.destination`; P-127; pins that no literal "Future" or "your savings" remains in the loop's Integration files.
3. **S5 shield** (Q6, Q11 context): photo, eyebrow (time of day), duration figure, cells "Shielded / N apps" (red edge) and "If ended early / $N / to %@", link "End early" (P-79); the dial and "Stay focused" go; the cover steps aside per Q6.
4. **S6 reclaimed:** photo `user-s6`, mark above the headline, quiet-tone "Done".
5. **S3 review** (Q5): sentence-case headline, 2x2 cells with "Time / Your Tithe / Shielded / To", 12-hour times, the refusal notice from the Bool `commitAndStartSession` already returns (no engine change).
6. **S2** (Q4): photos, P-121, reached from S1's line; select-and-return.
7. **S1 terms** (Q1 to Q3): the board's layout, the selection kept under a new key, Starts "Now", tappable Ends, Fitness hero variant, P-117, P-118; "Recurring" goes.
8. **S1h Health:** the session variant of `PermissionsScreen` with P-119, P-120.
9. **E1 to E3** (Q10 to Q12): copy and fill per the board; P-122, P-126, P-127.
10. **E4** (Q13): the claim surface calling `settlementService.settle` (named call, no edit); P-128, P-129; no back chevron.
11. **E5** (Q14): the redesign screen replacing the shipped fallback in the consequence cover; P-129 to P-131.
12. **E6** (Q15): fix the cover's count read so the redesign screen is reachable (non-gated); draw the board's three choices wired to the existing `chooseFitnessEarnBack` / `chooseFitnessDebt` / `reapplyShields`; M1 retires the shipped view.
13. **E7** (Q16): the earn-back display reading the progress `FitnessConsequenceService` already writes; the "Carry it forward instead" link waits on M2.
14. **E8, E8b, E8c, E9** (Q17 to Q19): terminal-flow branching for "nothing carried", chevrons removed, P-139, the E9 sheet with P-140.
15. **B4 additions** (Q20 to Q22): the link route (onboarding link flow in a sheet, if the bridge serves unchanged), P-141 to P-144.
16. **B7** (Q23): bare rows, opacity tiers, X, the unreadable arm with "Try again", one ledger for Settings; P-145, P-146.
17. **B8** (Q24): the two card lines; Give instead only if M5 is converted.
18. **U3 and U7** (Q9, Q25): a reachability reader (new file, four project lines), the S5 notice and the E4 line.
19. **U2** (Q8): the paused state on S5; "End now" waits on M6.
20. **Pictures, gate, floor, build 31 readiness:** every state captured on iOS 26.2 plus the shell and covers on 18.6 and 17.5; ship check; floor; STATUS. Nothing lands before her word on the pictures. Cutting build 31 is hers.

## 6. The date

Step 3 is the largest step: 20 tasks, 25 decisions, a 37-string P-batch and nine engine proposals. At step 2's pace (13 tasks in about a day and a half with reviews) it is two to three days of execution after her approval, plus pictures and her review. 1 October is not reachable for steps 1 to 3. Recommendation: cut build 31 at the end of step 3 and set the submission date when she approves this plan.

## Self-review

Every atlas ID in the Session Loop board (S1, S1h, S2, S3, S5, S6, S7, E1 to E9, B4 x4, B7 x3, B8) and U2, U3, U7 has a row in §1.1 and a task or a decision (S7 by Q7). Every gated change is in §4 and out of §5. The P-batch lists only strings not FINAL; the ones that stay are named. Placeholder check: P-124's exact lines depend on the refusal reasons the engine publishes (two today: `lastStartRefusal`); they are drafted at execution and brought to her by number before landing, which is the P-batch rule, not a gap in the plan.
