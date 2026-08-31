# Tithe — Complete Screen Flow Map

**Source of truth:** the code on `ui-ux-audit-polish` (build 29, `bec7394`+), extracted
2026-08-26 from `OnboardingState.nextScreen(after:)`, `SessionPhase`, `HomeStateResolver`,
`TitheTabShell`, and the screen files themselves. Where a screen exists in the enum but is
unreachable, it says so — nothing here is aspirational.

**Comp column:** which Claude Design comp governs the screen's visuals.
🟢 implemented & merged · 🟡 implemented, unmerged (`link-account-comp`) · 🔴 comp exists,
never built · ⚪ no comp (designed in code / pre-comp).

---

## 0. Cold start (every launch)

```
Splash (SplashView) → gate checks, in order:
  1. Screen Time re-authorization cover   — blocks the app when the grant was revoked
  2. Sign-in gate                          — if authService.currentUser == nil → Threshold
  3. Onboarding                            — if incomplete → §1 at saved position
  → Tab shell (§2)
(The founding-member acknowledgment cover was removed 2026-08-29 by founder ruling —
 D15 commit; TitheLaunchDate/FoundingMemberKeys deleted with it.)
```

## 1. Onboarding — the exact spine

Linear except where branches are named. Back-chevron reverses each edge
(`previousScreen` mirrors it). "Reclaiming" (`intent`), `kycCollection`,
`healthKitPriming`, and the standalone `notifications` screen remain in the enum
but are **routing-orphaned** — no edge reaches them.

**D15 (2026-08-29): the manifesto is the cold open.** Splash → Manifesto → Thesis → … .
The manifesto is a one-way gate: "Begin" advances to the Thesis, Back is a no-op, and no
later edge re-enters it. Sign-in now advances straight to the permissions sequence.

| # | Screen | File | Comp | Advances to |
|---|---|---|---|---|
| 0 | **Manifesto — five beats (cold open)** | ManifestoView | 🟢 Tithe Manifesto | Thesis ("Begin") |
| 1 | Thesis — "Your attention has a price." | Screen1_Thesis | 🟢 Tithe Flow | Problem |
| 2 | Problem — "Every app was designed by someone…" | Screen2_Problem | 🟢 Tithe Flow | Tagline |
| 3 | Tagline — "With Tithe, you get to set the price." | (tagline) | 🟢 Tithe Flow | How it works |
| 4 | How it works — primer | (howItWorks) | 🟢 Tithe Flow | The fork |
| 5 | **The fork** — "What do you value?" sets `selectedMethod` | (redirect) | 🟢 Tithe Flow | Path made concrete |
| 6 | Path made concrete (method-aware) | (pathConcrete) | 🟢 Tithe Flow | The deal |
| 7 | The deal (method-aware) | (theDeal) | 🟢 Tithe Flow | Algorithm audit |
| 8 | **Algorithm audit** — 5 sub-steps: intro → platforms → ratings → commitments → noted | AuditFlowView | ⚪ | Sign-in |
| 9 | The Threshold — Sign in with Apple | Screen3_SignIn | 🟢 Tithe Sign In | Permissions |
| 10 | **Permissions sequence** — Screen Time + Notifications + (fitness: Health) vignettes | PermissionsSequenceView | 🟢 Tithe Permissions | App selection |
| 11 | App selection — what gets shielded | (appSelection) | 🟢 Tithe Permissions | **BRANCH by method** |

**Branch — Fitness (`wellbeing`):**
| 12F | Fitness config — goal type + target | Screen11_FitnessConfig | ⚪ | Paywall |

**Branch — Savings (`future`):**
| 12S | Amount — "What's it worth?" $10–$200 slider | (amount) | ⚪ | Link accounts |
| 13S | **Link accounts** — 4 sub-steps (§1a) | Screen9B_LinkAccounts | 🟡 **Tithe Link Account** | Paywall |

**Branch — Charity (`cause`):**
| 12C | Amount — same screen as 12S | (amount) | ⚪ | Charity picker |
| 13C | Charity picker (Every.org list) | (charityPicker) | ⚪ | Paywall |

**All paths converge:**
| 14 | Paywall — subscription | Screen13_Paywall / Paywall/ | ⚪ | Starting schedule |
| 15 | Starting schedule — draft schedule handed over | StartingScheduleFlowView | ⚪ | Celebration |
| 16 | Celebration → `isOnboardingComplete = true` | Screen14_Celebration | ⚪ | Tab shell |

### 1a. Link accounts sub-flow (savings only) — `LinkStep`

```
chooseDestination ("Where does your tithe go?" — Savings | Investments)
  → linkChecking   (Plaid Link, source account)
  → linkDestination(consent moment: "Tithe looks. It never touches." → Plaid Link)
  → complete       (LINKED. + the first-person commitment checkbox — S4-2)
"I'll do this later" exits the sub-flow at any step → Paywall (member is UNLINKED; see §5).
```
🟡 The comp redesign (progress bar, icon rows, sentence-case CTA) is implemented on the
unmerged `link-account-comp` lane; b29 ships the pre-comp layout with current copy.

## 2. The tab shell — five tabs

| Tab | Root view | Comp |
|---|---|---|
| Home | HomeView (Focus Home) | 🟢 Focus Home 4a + hero comps |
| Schedule | ScheduleListView → Day/Month/Editor/Overview | ⚪ |
| Clarity | HabitsView (+ AddHabitSheet, DashboardHabitCard) | ⚪¹ |
| Community | CommunityView → Feed / PieceReader / Friends / InviteLink / AggregateStats | ⚪ |
| Profile | SettingsView (§7) | ⚪ |

¹ **Updated 2026-08-31.** The Aug 30 audit's own ruling under R-V2-3 read "Habits
removed entirely." Founder override the same day, verbatim: *"strike task 4 entirely,
i do want the habits feature included."* Habits STAYS — nothing in `HabitsView` was
touched (`.planning/plans/2026-08-31-audit-deltas.md` Task 4; the struck removal
enumeration is preserved in git history at `57abe16` should it ever be revisited). The
comp column stays ⚪ (no comp exists) because none does — see
`.planning/HABITS-FEATURE-HANDOFF.md` for the feature's definition and roadmap, and
note the v2 prototype's Clarity node still omits any Habits treatment; that is a gap
in the NEXT design iteration, not a build gap here.

## 3. Home — one page, eleven states (§8.21 precedence, top wins)

| Rank | State | Card / hero | Comp |
|---|---|---|---|
| 1 | Shield failure | Repair hero — "Restore access" | 🟢 hsFailure |
| 2 | Obligation outstanding / lapsed | §5 card (yields to rank 3 while a session runs) | 🟢 hsEnded + Slice 5 |
| 3 | Session active | Active hero — end early / view terms | 🟢 |
| 4 | Starting soon | Countdown hero | 🟢 hsSoon |
| 5 | Just reclaimed | Reclaimed hero | 🟢 hsReclaimed |
| 6a | Transfer pending | Status hero — "Watching for your transfer." | 🟢 hsPending + Slice 5 |
| 6b | Transfer settled (24h recede) | Settled hero — "reached savings" / "on your word" | 🟢 hsSettled + Slice 5 |
| 7 | Upcoming session | Default entry + context | 🟢 |
| 8 | Idle | Default entry — "Take Your Tithe" | 🟢 |
| — | Record unreadable / empty | Unreadable / empty heroes | 🟢 hsUnreadable |

One-render notice slot under the hero: withdrawn ("Your bank reversed the transfer…"),
check-failed, gate-refusal from other entry points ("Settle what you owe first.").
Recorded divergence: `homeDate` top bar from Tithe Tabs — parked as task #50.

## 4. The session loop (fullScreenCovers over the shell)

**REWRITTEN 2026-08-31** (audit-deltas Task 5) against the MERGED core-loop-rebuild
code on this branch (`ui-ux-audit-polish` @ `e9bb9a5`+) — the previous version of this
section (below) was stale on two counts, both corrected here: the setup cover's 🔴
"SetTermsA/ADark comps NOT BUILT" marker (the three-step `SetupFlowView` container now
implements that comp, merged `d248fec` — matches the gaps table's own "✅ Set Terms"
row, §"The gaps"), and the exit chain, which used to be described as two sequential
covers off a single "STEP AWAY" gate — it is now THREE gates (`commitUnlock` added as
the new leading gate) presented as ONE unified `fullScreenCover`, not two. Every claim
below cites the file it was read from.

```
Home "Take Your Tithe" (idle) → HomeView.setupCover ($showingSetup) → SetupFlowView
  ✅ REBUILT — SetTermsA/ADark comp merged d248fec (HomeView.swift:1173-1184)
  SetupFlowModel: .setup → .paths → .review, one step of back travel at a time
  (SetupFlowView.swift:13-41):
    1. setup   SessionSetupView(onContinue:) — terms: apps count, duration, stake,
               method-aware footer. Does NOT start the session itself (Controller
               Ruling A, SetupFlowView.swift:50-62) — only advances to paths.
    2. paths   CommitPathsView(onBack:onContinue:) — 3 full-bleed photo bands, FIXED
               order Future → Fitness → Philanthropy. Tapping a band both writes
               onboardingState.selectedMethod AND advances — no separate Continue
               control (CommitPathsView.swift:3-24).
    3. review  CommitReviewView(onBack:onCommit:) — "Your Tithe" triplet; SlideToCommit
               crossing 72% fires commitAndStartSession(): reconstructs duration/
               activitySelection from the SAME durable stores SessionSetupView already
               persisted, calls sessionService.startSession(durationMinutes:
               activitySelection:), then dismiss() (SetupFlowView.swift:109-118).

  → phase .active(scheduledEnd:) → HomeView.activeCoverBinding
      (phase.isActive && !sessionCoverHidden, HomeView.swift:1160-1167)
      → ActiveSessionView cover — the dial shield (CountdownDial 296×296,
        minute-precision TimelineView; espresso radial ground DEFAULT, or the
        shieldPhotoGround photograph behind the `sessionGround` Settings toggle,
        CL-8 — ActiveSessionView.swift:54-58,124-148,212-220).
        DISMISSIBLE (build 24 ruling, HomeView.swift:1155-1167): the top-right
        chevron hides the cover only — session/shields/timer keep running; Home's
        "View terms" reopens it (sessionCoverHidden = false).
        Controls (ActiveSessionView.swift:224-254):
          filled "Stay Focused"  — no-op affirm, soft haptic only
          quiet  "Unlock options" → sessionService.requestUnlockOptions()
                                     → phase .earlyExitUnlock

  ── phase .earlyExitUnlock ─────────────────────────────────────────────────
  isActive == true (SessionPhase.swift:73-82 — shields stay up, nothing about
  protection changes) AND isExitChainGate == true (SessionPhase.swift:216-224):
  the ONE unified exit-chain fullScreenCover — chained on the tab shell in
  TitheApp.swift (NOT HomeView; TitheApp.swift:614-620), switching content on
  `sessionService.phase` (TitheApp.swift:391-410) — takes over display, replacing
  what used to be two separate Gate-2/Gate-3 covers (TitheApp.swift:589-604):

  ┌─ CommitUnlockView (Gate 1, commitUnlock — CommitUnlockView.swift) ────────┐
  │ hero elapsed-reclaimed figure + "A month of this" (×4wk) / "A year of     │
  │ this" (×52wk) tiles. NO currency figure anywhere on this screen (spec §8  │
  │ hard rule, CommitUnlockView.swift:40-45).                                │
  │   filled "Keep reclaiming" → sessionService.keepReclaiming()             │
  │                               → phase back to .active (re-derives         │
  │                                 scheduledEnd, SessionService.swift:734-738)│
  │   quiet  "End now"         → sessionService.endNow()                     │
  │                               → phase .earlyExitPending                   │
  │                               (SessionService.swift:742-745)              │
  └────────────────────────────────────────────────────────────────────────┘

  ── phase .earlyExitPending ──→ same unified cover swaps to ──────────────────
  ┌─ EarlyExitDecisionView (Gate 2, exitPending) ──────────────────────────────┐
  │ "Time left" hero (live, sessionService.remainingSeconds) — dark exit-gate  │
  │ family, spec §4.6 (EarlyExitDecisionView.swift:60-90).                     │
  │   filled "Keep going"           → sessionService.reapplyShields()         │
  │                                    → phase back to .active                 │
  │   HoldToConfirm "Hold to step away" (900ms, EarlyExitDecisionView.swift:34)│
  │                                  → sessionService.confirmEarlyExit()       │
  │                                    (SessionService.swift:447-520), which    │
  │                                    branches on the member's method:        │
  │      ├─ wellbeing (fitness) → phase .fitnessExitDecision — its OWN         │
  │      │    SEPARATE fullScreenCover (NOT the exit-chain cover — fitness     │
  │      │    routes around the money chain entirely, TitheApp.swift:611-613,  │
  │      │    621-631) hosts FitnessExitDecisionView (escape label "Keep       │
  │      │    reclaiming" per the Aug 30 audit / this plan's Task 3) →         │
  │      │    charity now | two-day carry-forward → fitnessConsequenceActive   │
  │      │    → …Completed / …Expired covers                                  │
  │      └─ everything else → phase .earlyExitConfirm — same unified cover    │
  │           swaps again, to ↓                                                │
  └────────────────────────────────────────────────────────────────────────┘

  ┌─ ExitConfirmView (Gate 3, exitConfirm — THE MONEY GATE) ───────────────────┐
  │ First currency figure anywhere in the whole exit chain (ExitConfirmView    │
  │ .swift:12-15). Method-aware headline (future/cause; wellbeing/none         │
  │ unreachable here — fitness never reaches this gate).                       │
  │   filled "Move it and step away" (sentence case, deliberate CTA-casing     │
  │            deviation, ExitConfirmView.swift:108-119)                       │
  │                                  → sessionService.confirmTitheAndExit()    │
  │                                    (SessionService.swift:526-…) → records  │
  │                                    `.owed` → phase .earlyExit → §5          │
  │   quiet  "Go back"               → sessionService.reapplyShields()         │
  │                                    → phase back to .active                 │
  └────────────────────────────────────────────────────────────────────────┘

  Session ends naturally (timer reaches 0) → phase .completed.

  Terminal phases (.completed / .earlyExit / .fitnessConsequenceCompleted /
  .fitnessConsequenceExpired — SessionPhase.isTerminal, SessionPhase.swift:190-198)
  → HomeView.terminalCoverBinding (phase.isTerminal, HomeView.swift:1169-1171,
    1193-1209):
      .earlyExit on a non-wellbeing method → ReceiptView (money receipt —
        method guard is load-bearing: 3 fitness paths also land .earlyExit,
        audit 2026-07-31 Area 2, HomeView.swift:1193-1197)
      everything else → SessionCompleteView — "Reclaimed in full" full-bleed
        editorial statement screen (spec §4.8), left-aligned headline/sub
        anchored at Thirds.lower, ONE quiet fade, no confetti/celebration
        (Ceremony Parity ruling, SessionCompleteView.swift:3-37) — "Done" →
        sessionService.returnToIdle() → reclaimed Home.

Consequence confirmation cover (ConsequenceConfirmationView, chained separately
on the tab shell, TitheApp.swift:675-684) presents after a consequence resolves
(consequenceService.consequencePhase == .confirmed).

While an obligation gates (§5): the Start entry is ABSENT; both SessionService
entry points refuse; refusals from calendar/watch surface as the Home notice.
```

### 4a. `SessionPhase` at a glance (`Tithe/Models/SessionPhase.swift`)

The exit chain's three gates read as ordinary "session paused for review" states on
every axis except one — this table is the reason `.earlyExitUnlock` needed its own
case rather than reusing `.active` or `.earlyExitPending` (each column is an
independently exhaustive, no-`default:` switch on the type, so a new phase must be
reviewed against all five before it compiles):

| Phase | `isActive` | `shieldsUp` | `carriesLiveActivity` | `isExitChainGate` | `isTerminal` |
|---|---|---|---|---|---|
| `.active` | ✓ | ✓ | ✓ | — | — |
| `.earlyExitUnlock` (commitUnlock) | ✓ | ✓ | ✓ | ✓ | — |
| `.earlyExitPending` (exitPending) | — | ✓ | ✓ | ✓ | — |
| `.earlyExitConfirm` (exitConfirm) | — | ✓ | ✓ | ✓ | — |
| `.earlyExit` | — | — | — | — | ✓ |
| `.fitnessExitDecision` | — | — | — | — | — |
| `.fitnessConsequenceActive` | ✓ | ✓ | **—** | — | — |
| `.fitnessConsequenceCompleted` / `.fitnessConsequenceExpired` | — | — | — | — | ✓ |
| `.completed` | — | — | — | — | ✓ |

`carriesLiveActivity` is DELIBERATELY narrower than `shieldsUp` on exactly one case:
`.fitnessConsequenceActive` keeps shields up but drops the Live Activity — "the
consequence window is an in-app moment," a stated product choice, not an oversight
(`SessionPhase.swift:151-183`). `shieldsUp` differs from `isActive` on
`.earlyExitPending`/`.earlyExitConfirm` — shields never come down while the member is
in either money-review gate, even though the session clock isn't classified
`isActive` there (`SessionPhase.swift:109-149`).

## 5. The obligation lifecycle (Witness, Slices 4–5)

```
break → OUTSTANDING  — Home card "$10 / Put $10 from checking into your savings."
   │        CTA "I've made the transfer" (billed check, once per foreground)
   │        unlinked member: "Link the account you put it into…" → §1a
   │        charity: "Give $10 to <cause> within 7 days." → Every.org round trip
   ├─ claim → PENDING — "TRANSFER PENDING / Watching for your transfer."
   │        capability-blocked bank only: "Confirm on my word" → ATTESTED
   ├─ witness match → VERIFIED — "reached savings" (24h recede, Done)
   ├─ window closes unmatched → LAPSED — "The 7 days passed. The transfer is still owed."
   └─ posted contradicts match → back to OUTSTANDING + withdrawn notice
Ledger (Home → line / View details): rows carry the same states; FulfillSheet is the
second claim path; attested rows read "on your word".
```

## 6. Shield moments (Screen Time)

The shield itself (what a member sees on a BLOCKED app) is drawn by
ShieldConfigExtension. 🔴 **The Tithe Shield comp was never implemented** — current
shield is the pre-comp treatment. In-app shield-failure states are §3 rank 1.

## 7. Settings (Profile tab) branches

```
SettingsView
 ├─ Linked accounts → relink / unlink (clears commitment keys)
 ├─ Presets management (PresetsManagementView)
 ├─ Session history (SessionHistoryView)
 ├─ Notifications / audio / haptics toggles
 ├─ Legal links (terms / privacy — live URLs)
 └─ Delete account → full purge (App Group + backend deleteAccount)
      known issue: Keychain residue survives on-device (finding #47, fix on
      unmerged `keychain-purge` lane)
```

## 8. Debug-only entry points (DEBUG builds; stripped by ios-clean)

`TITHE_START_SCREEN=<n>` · `TITHE_START_METHOD` · `TITHE_SESSION_PHASE` ·
`TITHE_OBLIGATION_STATE` · `TITHE_WITNESS_LAUNCH_EPOCH` · `TITHE_DEMO_DATA`.

---

## The gaps, in one place

| Gap | What it is | Action |
|---|---|---|
| ⛔ Link Account comp | RETIRED 2026-08-30 (founder: "merge all four" table) — superseded by the Aug 30 prototype; merging would reintroduce the token-fetch silent failure (see carry-forward note). Branch ref kept pending explicit discard. | —. MUST CARRY FORWARD on any merge or supersession: Task 2's `.error` onChange handling — the lane's rewritten Screen9B (48c7f89) matches only `.ready` and would silently reintroduce the token-fetch silent failure. Service-layer fix carries automatically (file byte-identical); the two UI onChange arms do not. |
| ✅ Set Terms | REBUILT by core-loop slice (merged d248fec); `set-terms` lane RETIRED 2026-08-30, branch ref kept pending explicit discard | Done |
| ✅ Tithe Shield | Restyled by core-loop T12 (espresso, window-free register; merged d248fec) | Done |
| ⚪ Audit flow, Amount, Paywall, Charity picker, Schedules, Clarity, Community, Settings | No comps exist — designed in code | Founder decides which get comps |
| task #50 | `homeDate` bar from Tithe Tabs deliberately not built | Open ruling |
| finding #47 | RESOLVED — keychain-purge merged cfd8a61 (2026-08-31) | Done |
