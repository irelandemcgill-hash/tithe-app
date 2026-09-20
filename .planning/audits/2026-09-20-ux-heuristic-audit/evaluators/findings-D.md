The harness blocked writing a report file (`findings-D.md`), so the full deliverable is below as text — please save it to `/Users/irelandmcgill/Tithe/scratchpad/ux-audit-2026-09-20/findings-D.md`.

**Counts:** 26 findings — Sev 4 × 1 · Sev 3 × 9 · Sev 2 × 13 · Sev 1 × 3.

**Top three:**
1. **D1 (4):** the only recovery control on both unreadable states (`clarUnread`, `schedUnread`) is drawn under the tab bar and cannot be scrolled to — `.offset(y: 583)` adds no scroll extent (`TabSurfaceBlocks.swift:216-238, :309`); the reference PNG has the same bug, so it was reproduced faithfully.
2. **D2 (3):** the back arrow on `fork` — the path/money-destination screen — is drawn and inert (`ForkScreen.swift:72,114`; the container never passes a `backAction`).
3. **D3 (3):** the redesign has no loading state at all; every StoreKit/Plaid wait renders only as a dead pill, and that dead pill's label is 1.53:1 (D4), so "working" and "broken" look identical.

---

# Evaluator D — cross-cutting systems (component states, errors, ergonomics, accessibility, perceived performance)

Scope: the RELEASE redesign (`Tithe/Screens/Redesign/`, `Tithe/Components/Redesign/`, `Tithe/Design/TitheDesignSystem.swift`), read against 45 sweep captures and the code. Pre-redesign and fixture-only surfaces are labelled where they appear.

**Route note that shapes several rows below.** `SessionSetupScreen` and `SettingsDeleteScreen` have no caller outside `Tithe/Debug/DebugScreenRouter.swift` and their own `#Preview` — they are drawn but not wired. The tab bar in every sweep capture is `TitheTabBar`, a decorative bar with **no action closure** (`TitheTabBar.swift:277-289` says so explicitly); Release renders the system `TabView` bar (`Tithe/Design/TitheTabShell.swift`), because `showsTabBar` defaults `false` on the live route (`HomeView.swift:237`). I judged the system bar for navigation and the drawn bar only for occlusion.

## Findings

| # | Heuristic / law | Screen (node or file) | What a member experiences | Evidence (file:line and/or picture) | Sev | Smallest fix | New string? | Effort |
|---|---|---|---|---|---|---|---|---|
| D1 | H9 recover from errors; H3 control | `clarUnread`, `schedUnread` | The **only** recovery control on the two unreadable states — "Try again" — is drawn under the tab bar. On `clarUnread` just the top arc of the capsule shows; on `schedUnread` nothing of it shows. It cannot be scrolled to: the block is positioned with `.offset`, which adds no scroll extent, so the in-shell `ScrollView` arm does not reach it either. A member whose record fails to load is stuck on that tab. | `TabSurfaceBlocks.swift:216-238` (`.lowTop` = `.offset(y: 583)`), `:309`, `:60-92` (in-shell ScrollView); only the two `unreadable` states pass `anchor: .lowTop` (`ClarityScreen.swift:174`, `ScheduleScreen.swift:98`) — empty/permission use `.bottom` and clear the bar. Pictures `clarUnread.png`, `schedUnread.png` vs `clarEmpty.png`, `schedPerm.png`. Comment at `:195-209` records the **reference PNG shows the same clipping**. | **4** | Clamp `.lowTop` the way `.bottom` is clamped, or switch the two unreadable states to `anchor: .bottom`. | n | S |
| D2 | H3 user control; H4 consistency | `fork` (live onboarding) | The back arrow on the path-choice screen is **drawn and inert**. `ForkScreen` declares `var backAction: () -> Void = {}` and the live container constructs it with `initialSelection:primaryAction:` only. | `ForkScreen.swift:72`, `:114`; `RedesignOnboardingContainerView.swift:66-71`. Picture `fork.png`. | **3** | Add `backAction` to `ForkScreen.init` and pass `{ state.goBack() }`; or hide the arrow. | n | S |
| D3 | Perceived performance (indicator past 2-3s); H1 | `paywall`, `linkChecking`, `linkConsent`, `linkComplete` | **No loading state exists.** Every in-flight request renders as one thing: the primary pill goes dead. A slow network is indistinguishable from a broken button. | `RedesignPaywallFlowModel.swift:107-109`, `RedesignPaywallFlow.swift:39`, `PaywallScreen.swift` `bottomCTA`; `RedesignLinkFlowModel.swift:102-117`, `RedesignLinkFlow.swift:98-101`. The lone exception: `SignInScreen.swift:333-335` is the only `ProgressView` in the redesign. | **3** | A `working` pill state that swaps the label (the paywall already does this on retry: `PaywallScreen.swift:290`) and keeps the fill full-strength. | y (1–2/CTA) | M |
| D4 | Accessibility (contrast); H1 | every dead CTA — `charityPicker`, `commitPaths`, `linkChecking` while requesting | The disabled primary pill is **1.53:1**: `skye@0.4` fill with `espressoDeep@0.4` ink *over that already-dimmed fill*. The member cannot read what the button they are waiting on says. | `TithePillButton.swift:235-246`, `:248-279`; `TitheDesignSystem.swift:2558`. Computed 1.53 / 1.57 / 1.54 on the three dark grounds; enabled is 10.29. Picture `charityPicker.png`. | **3** | Dim the fill only, keep the ink full (≈4.6:1), or adopt `.gated` (4.95:1) as the one disabled look. | n | S |
| D5 | H1 visibility; error prevention | `charityPicker`, `habCustom` | A dead CTA with **no stated reason**. On `habCustom` the field shows "Take a 10-minute walk" in grey — the *placeholder* — so the member sees a filled field and a dead "Add to your habits". The primitive has a reason slot; this call site does not use it. | `HabitsContentBlocks.swift:915-931` (`footnote`), used at `HabitsScreens.swift:360-366`, `:453`; **not** at `:1409`. Placeholder token + its own warning: `TitheDesignSystem.swift:1724`. Pictures `habCustom.png`, `charityPicker.png`. | **3** | Pass the existing `footnote:`; add one line under `charityPicker`'s CTA. | y (2) | S |
| D6 | H9 errors; H4 consistency | Clarity tab (live) | Marking a habit from Clarity can fail silently — the `catch` logs and `reload()`s, so the row snaps back with no message. The same act in the Habits flow sets the unreadable state. | `RedesignClarityTab.swift:240-245` vs `RedesignHabitsFlow.swift:470-473`. Not in the 2026-09-20 silent-failure hunt (#16 lists only `RedesignHabitsFlow`). | **3** | Use the same unreadable path, or keep the mark optimistic and surface the house notice line. | n | S |
| D7 | Contrast over imagery; H8 | `commitReview` (live, money commit) | "Nothing moves unless you end early." and "SLIDE TO COMMIT" are drawn at low alpha directly over a bright photograph with no scrim. On the tennis-court asset they are effectively unreadable — on the screen where a member commits an amount. | Picture `commitReview.png`; `SessionLoopControls.swift:253-285`. | **3** | A 40–60pt bottom scrim (`TitheColors.scrimBase` already exists for this). | n | S |
| D8 | Fitts; mobile targets | `homeActive`, `homeActiveBound` (live Home) | "View terms" and **"End early"** — the money action on an active session — have tap targets ~**23pt tall**. The 10pt padding that would have made them 43pt is applied to the enclosing `HStack`, outside both `Button`s. | `HomeScreen.swift:605-629` (buttons close at `:616`/`:626`; `.padding(.vertical,…)` lands at `:628`), `:1162`. Contrast `AuditContentBlocks.swift:56` (44). Picture `homeActive.png`. | **3** | Move the padding inside each label, or `.frame(height: 44)` + `.contentShape`. | n | S |
| D9 | H4 (iOS HIG); mystery meat | `linkChecking` (live) | The screen asks "Which account does it leave from?" and shows five tappable-looking cards — Chase, BofA, Wells Fargo, Capital One, "Search all institutions" — **none of which does anything**. They are named `InertRow` in the source. | `LinkCheckingScreen.swift:41-45`, `:117-120`. Picture `linkChecking.png`. | **3** | Wire them to Plaid, or restyle as non-interactive illustration and say the bank is picked on the next screen. | y (1) | M |
| D10 | H9; H4 (errors as a system) | every failure surface | **Errors are per-screen, not a system.** One surface draws a rouge alert panel with a red `!` (`permissionsDenied`); every other failure is an uncoloured sentence rendered at `subtitleSmall`/`faint (0.58)` — *smaller and lighter than the body copy around it*. The no-failure-red rule is defensible; nothing was substituted for the lost salience. | Rouge: `PermissionsScreen.swift:752-760`, picture `permissionsDenied.png`. Quiet lines: `LinkCheckingScreen.swift:94-99`, `PaywallScreen.swift:205-208`. Computed: error line 6.06:1 vs surrounding sub copy 7.53:1. | 2 | Promote the notice recipe to `bodyMedium` at the `ink` rung, directly above the CTA it explains; apply at both sites + `schedUnread`. | n | S |
| D11 | Component contract (pressed) | `TitheQuietLink`, `TitheQuietTextButton` (~9 live sites) | The two quiet-text primitives have **no pressed state**. "Restore purchases", "I'll do this later", "Not now", "End now instead" give a haptic and nothing visual. The pill does the opposite. | `AuditContentBlocks.swift:42-53`, `SessionExitScreens.swift:412-421` vs `TithePillButton.swift:177-197`. | 2 | Add the pill's `isPressed` treatment to both (~8 lines each). | n | S |
| D12 | Component contract (disabled) | `paywall` "Restore purchases" / "Try again" | `TitheQuietTextButton` has **no disabled treatment**; `.disabled(!isRestoreEnabled)` changes nothing drawn because the label sets `.foregroundStyle` explicitly. Retry escapes only because its caller swaps the word. | `AuditContentBlocks.swift:42-53`; `PaywallScreen.swift:255`, `:236-238`. | 2 | Read `\.isEnabled` in the primitive, drop ink to `faint`. | n | S |
| D13 | H1; layout stability | `linkChoose`, `linkChecking`, `linkConsent` | While requesting, the secondary control is **hidden, not disabled**, so the row collapses and the layout jumps exactly when the member is waiting. | `RedesignLinkFlow.swift:85,99,108`; `LinkCheckingScreen.swift:77-79`. | 2 | Keep it in the tree and disable it (needs D12). | n | S |
| D14 | Mobile targets (44pt) | `commitPaths` 34pt; `shieldConfirm`, `commitReview`, `commitUnlock` 42pt | Four back controls below 44pt, one by 10pt. `commitPaths` also pulls its 34pt box 9pt into the gutter (~15pt from the screen edge). This is what the retired 44pt lint (FD-125(a)) would have caught. | `CommitFlowSessionScreens.swift:154`, `:157`, `:334`, `:617`; `ShieldPhaseScreens.swift:205`. Conforming siblings: `OnboardingContentBlocks.swift:174` (48), `SessionSetupScreen.swift:354` (44). | 2 | Raise the four to 44; the glyph is 20pt either way so no capture moves. | n | S |
| D15 | Targets (8pt separation, WCAG 2.5.8) | `paywall` legal row | "Terms of Service" and "Privacy Policy" are in an `HStack(spacing: 0)` — tap targets **flush, 0pt apart**. The 36pt strip between the words splits arbitrarily between two legal documents. | `PaywallScreen.swift:307-316`; `AuditContentBlocks.swift:57` (18pt padding). Picture `paywall.png`. | 2 | `HStack(spacing: 8)`. | n | S |
| D16 | Contrast (WCAG 1.4.3) | `habViewLight` (the one paper node) | On the paper ground the quiet rung is **3.63:1** and the faintest **4.49:1** — both under 4.5 for body. The dark grounds clear comfortably, so light mode is the one place the ladder does not hold. | `TitheDesignSystem.swift:1749`, `:1747`. Picture `habViewLight.png` ("12 days" column). | 2 | Take the paper quiet rung to 0.70 (5.79:1). | n | S |
| D17 | Contrast (WCAG 1.4.11 non-text) | every outlined control and card | Outline boundaries are **1.46–2.52:1**, all under 3:1. The outline pill's border is 1.50, so "Try again" on `homeUnreadable` is identified by its label alone and the capsule vanishes over photography. Card borders 1.70; progress track 1.59 — you cannot see where the bar ends. | `TithePillButton.swift:291-300`; `HomeScreen.swift:1256`, `:1260`; `ConvergenceContentBlocks.swift:217`. Pictures `homeUnreadable.png`, `conseqExpired.png`. | 2 | Raise only the boundaries that *are* the affordance (outline pill 0.15 → 0.40, a value the prototype already uses per `TithePillButton.swift:67-68`; track 0.16 → 0.30). | n | S |
| D18 | Reduce Motion | Worthy Habits flow (live) | One screen transition ignores Reduce Motion — the single gap in the corpus. | `RedesignHabitsFlow.swift:139` (`.animation(.easeOut(duration: 0.24), value: step)`). Contrast `RedesignSetupFlow.swift:75`, `PermissionsScreen.swift:263/313/344`. | 2 | Wrap it (2 lines). | n | S |
| D19 | H4; affordance | `setDelete` (**fixture-only**) | The destructive hold control's label does not say it is a hold: `exitPending` says "Hold to step away"; this says "Delete everything" on a solid rouge pill. A tap does nothing with no feedback. During the hold the sweep and the label are both `paper`, so the label drops to 3.59:1. | `SettingsScreens.swift:361-367`, `:388`; `TitheHoldButton.swift:160-164` (drag-only). Picture `setDelete.png`. | 2 | Label it "Hold to delete"; make `fillColor` ≠ `labelInk`. | y (1) | S |
| D20 | H1; H8 | `ledger` (live) | PENDING / VERIFIED / SETTLED / ON YOUR WORD / LAPSED are identical tracked caps at identical weight. A **LAPSED** row that needs action is indistinguishable from a finished **SETTLED** one. | Picture `ledger.png`; `RedesignLedgerRow`. | 2 | Keep the words; give the action-needing states the row's own surface tone (the house elevation mechanism). | n | S |
| D21 | H6 recognition; H4 iOS HIG | shipping tab bar | Only the selected tab carries a label; four destinations are bare glyphs, two of them unconventional ("waveform" = Clarity, "slider.horizontal.3" = Settings). Founder ruling R10b — a named trade-off, recorded because it is the largest recognition cost in the app and is **invisible in the sweep** (captures show the decorative bar, which labels all five). | `TitheTabShell.swift:59-104`; `TitheTabsTheme.swift:167-181`, `:440-455`. VoiceOver unaffected (`TitheTabShell.swift:108-113`). | 2 (trade-off) | If revisited: labels on all five at `tabIdle` (7.79:1), already defined. | n | S |
| D22 | H1; layout | `sessionSetup` (**fixture-only**) | The pinned "Start reclaiming" pill covers the suggestion card's own "Use this time" button — the clipped label reads through the gradient — and the screen does not scroll despite the member being named `scrollBody`. | `SessionSetupScreen.swift:78-92` (plain `VStack`), `:288-313`. Picture `sessionSetup.png`. | 2 | `ScrollView` + `.safeAreaInset(edge: .bottom) { ctaBar }`. | n | S |
| D23 | Perceived performance (optimistic UI) | Clarity mark, Habits mark | A tap waits on a local SwiftData write before the mark appears, then reloads the tab. The round trip buys nothing. | `RedesignClarityTab.swift:236-245`; `RedesignHabitsFlow.swift:465-473`. | 1 | Set row state first, write after, revert on throw (also gives D6 something to revert). | n | S |
| D24 | 8pt grid; H4 | system-wide | The spacing system is not on an 8pt grid and does not claim to be: gutters 34/30/32/24, content tops 124/142/170/583, bottom 38, quiet padding 18, plan radius 22, card gap 5. Five screens spot-checked, each with ≥3 off-grid literals, each cited to a prototype pixel. Deliberate fidelity trade; the cost is that no new screen can be laid out from the tokens alone. | `TitheDesignSystem.swift:2247-2251`, `:2318-2330`; `ConvergenceContentBlocks.swift:180`, `:206`; `AuditContentBlocks.swift:57`; `TitheGroundScreen.swift:52-57`. | 1 (trade-off) | None now; post-launch publish the measured values as the grid. | n | — |
| D25 | H1; contrast | `homeActive`, `homeReclaimed` | The month-over-month line ("+8h 12m from July") is alpha 0.44 — **4.02:1**, the one dark-ground rung that fails body text. | `TitheDesignSystem.swift:2626` (its own comment notes it fits no ladder rung). Picture `homeActive.png`. | 1 | Move to `ink55` (5.42:1). | n | S |
| D26 | Accessibility (already ruled — **new angle only**) | system-wide | The 100% cap (`TitheApp.swift:1335`) is ruled with its cost stated (FD-125(b), FD-126). **New:** it silently disables *four* accessibility mechanisms, not one. Besides `TitheAccessibilitySizeFallback`, also dead are `Screen13_Paywall.swift:347,367` (AX card layout), `EarlyExitDecisionView.swift:238` (the scroll fallback on the money gate, written after a 2026-07-06 QA finding that AX5 clipped both actions off-screen), and `TitheTabBar.Metrics.labelFixedSizeCeiling` (`:415`), whose conditional can never take its second branch. Four live paths that look like coverage and are not. | as cited. | 2 (ruled) | Nothing pre-launch; post-launch either lift to `.xLarge` (which the visual gate already requires screens to survive) or delete the four dead paths. | n | M |

## Component state matrix

| Component | default | pressed (<100ms) | focused | disabled | loading | error | Evidence |
|---|---|---|---|---|---|---|---|
| `TithePillButton` | yes | **yes** — brightness 0.96 + 1pt settle, 140ms, Reduce-Motion-wrapped, + `TitheHaptics.action()` | no | yes, but 1.53:1 (D4) | **no** | — | `TithePillButton.swift:177-206`, `:235-279` |
| `TithePillButton(.gated)` | yes | n-a (inert) | no | yes — own treatment, 4.95:1; correctly `enabled: false` at both sites | **no** | — | `:240,273-275`; `HabitsContentBlocks.swift:925`, `HabitsScreens.swift:1001` |
| `TitheHoldButton` | yes | **progress only** — fill sweeps; no discrete press mark, no haptic until completion | no | **no** (no `enabled` param) | n-a | — | `TitheHoldButton.swift:139-164`, `:213-243` |
| `TitheQuietTextButton` | yes | **no** (haptic only) | no | **no** (D12) | **no** | — | `AuditContentBlocks.swift:42-58`; `PaywallScreen.swift:255` |
| `TitheQuietLink` | yes | **no** (haptic only) | no | **no** | **no** | — | `SessionExitScreens.swift:412-426` |
| `TitheFactCell` | yes | n-a | n-a | n-a | n-a | n-a | `TitheFactCell.swift` — no `Button`, no a11y modifiers |
| `TithePlanCard` | yes | **no** (selection is the only feedback) | no | n-a | n-a | n-a | `ConvergenceContentBlocks.swift:130-162`; `.isSelected` `:161` |
| path cells / choice rows / chips | yes | **no** | no | only via the CTA | n-a | n-a | `BranchContentBlocks.swift:292`, `AuditContentBlocks.swift:186,349`, `HabitsContentBlocks.swift:768` |
| `HabitsCTABlock` | yes | inherits pill | no | yes + **explicit reason slot**, used 2 of 4 (D5) | no | — | `HabitsContentBlocks.swift:915-931` |
| `TitheTabBar` (drawn, fixture) | yes | n-a — **no action closure**; deliberately not `.isButton` | n-a | n-a | n-a | n-a | `TitheTabBar.swift:268-289` |
| System tab bar (ships) | yes | system | system | n-a | n-a | n-a | `TitheTabShell.swift:55-104` |
| sheets / `TitheTermsSheet` | yes | system | system | n-a | **no** | — | `TitheTermsSheet.swift`; `RedesignPaywallFlow.swift:76-81` |
| `TitheDegradedBlock` | yes | inherits | — | — | — | yes — CTA unreachable in `.lowTop` (D1) | `TabSurfaceBlocks.swift:171-251` |

**Double-submit protection: clean.** Guarded at the model, not just the view — `RedesignPaywallFlowModel.swift:88,106,132,162`; `RedesignLinkFlowModel.swift:103,122,143,155`; `RedesignPermissionsFlowModel.swift:46`; `LinkAccountsLiveBridge.swift:84-86`. Each also discards stale outcomes. No path fires one request twice.

## Contrast table

WCAG 2.x relative luminance, each alpha composited onto its real ground.

| Pair | Ratio | Where used | Verdict |
|---|---|---|---|
| ink 1.00 `#F5F1EA` on `#1A1211` | 16.38 | headlines, hero figures | pass |
| ink80 / ink70 / ink62 on dark grounds | 10.69 / 8.40 / 6.81 | secondary–tertiary copy | pass |
| `soft 0.66` on `#1E1515` | 7.40 | sub copy, quiet button ink | pass |
| `faint 0.58` on `#1E1515` | 5.99 | labels, footnotes, **error notice** | pass (but quieter than the body above it — D10) |
| `ink55` on `#1A1211` | 5.60 | habits footnote, tenure, gated label | pass |
| skye on dark grounds | 9.78–11.23 | accent, progress fill | pass |
| gold `#E3C87E` on `#1A1211` | 11.27 | "TRANSFER PENDING" | pass |
| espressoDeep on skye (enabled CTA) | 10.29 | every primary CTA | pass |
| espressoDeep on statementInk (cream CTA) | 15.90 | `sessionSetup` | pass |
| plan note, unselected / selected | 6.32 / 4.95 | `paywall` | pass |
| `paperInk68` on paper | 5.42 | `habViewLight` sub | pass |
| **`paperInk62` on paper** | **4.49** | `habViewLight` faintest | **fail (body)** — D16 |
| **`paperInk55` on paper** | **3.63** | `habViewLight` tenure / quiet rung | **fail (body)** — D16 |
| **`comparisonLine 0.44` on dark** | **4.02 / 3.95 / 4.00** | Home "+8h 12m from July" | **fail (body)** — D25 |
| **disabled primary pill label** | **1.53** | every dead CTA | **fail** (WCAG-exempt as inactive; illegible) — D4 |
| disabled pill fill vs ground | 2.68 | — | pill still locatable |
| disabled **cream** pill label | 1.69 | `sessionSetup` | same class |
| **outline pill border 0.15** on `#1A1211` | **1.50** | every `outlineDark` CTA | **fail 1.4.11** — D17 |
| outline pill border 0.40 (per-node override) | 3.18 | `homeUnreadable`, `obVerified` | pass — the value the table should adopt |
| **Habits outline border 0.30** | **2.52** | "Add a habit", "Try again" | **fail 1.4.11** |
| **outline-on-paper 0.14** | **1.34** | light-ground outlines | **fail 1.4.11** |
| **plan card border 0.24** | **2.06** | `paywall` Monthly | **fail 1.4.11** |
| **Home card border 0.18** | **1.70** | record card, fact cells | **fail 1.4.11** |
| **Home progress track 0.16** | **1.59** | `conseqExpired`, Fitness progress | **fail 1.4.11** |
| Home upcoming chevron 0.40 | 3.50 | upcoming cell | pass (UI) |
| paper on rouge, resting / swept | 4.79 / **3.59** | `setDelete` (fixture) | pass / **fail** — D19 |
| idle tab label `tabIdle` | 7.79 | shipping bar | pass |
| text over photography (`commitReview`, `signIn`, `fork`) | **unmeasurable** | live | D7 |

**Colour independence:** no state is told by colour alone anywhere. PENDING is skye *and* says "PENDING"; selection carries `.isSelected` and a checkmark; paths are never colour-coded. The no-failure-red rule costs noticeability (D10), not correctness.

## What Tithe does well

- **Reduce Motion is solved at the source.** `TitheAnimation.motion(_:reduceMotion:)` returns `nil`; 10 of 10 imperative sites use it, and the declarative ones are wrapped too. One gap (D18) in the whole corpus.
- **Async state machines are genuinely correct.** Every flow model guards re-entry *and* discards outcomes landing after the member left the step (`RedesignLinkFlowModel.swift:106-109`, `RedesignPaywallFlowModel.swift:92,110`) — the bug class that normally produces double charges is closed.
- **The dark-ground ink ladder is excellent**, and was deliberately made asymmetric for light mode rather than mirrored (`TitheDesignSystem.swift:2578-2601`).
- **Error copy is plain, honest and non-blaming, and consistent across four surfaces** ("We can't read your Tithe history right now. / Nothing is lost. It just can't be shown yet."). Do not rewrite these.
- **Empty and unreadable are genuinely different screens** — different copy, different CTA style, different anchor. Most apps collapse them.
- **Haptics were solved at the primitive, not at 66 call sites**, with an opt-out list asserted by call graph (`TithePillButton.swift:83-124`).
- **VoiceOver labelling of icon-only controls is complete** — every `Image(systemName:)` inside a `Button` has a label; decorative chevrons are hidden (`HomeScreen.swift:870`); the grain layer is hidden (`TitheGroundScreen.swift:227`); the hold control has a named rotor action and a progress value.
- **Announcements are re-fired on a second failure** (`PaywallScreen.swift:210-216`) — almost nobody does this.
- **No artificial delay anywhere in the redesign** — one `asyncAfter`, the intentional 900ms hold. Durations 140–420ms, inside Doherty.
- **The "one frame before the first answer" pattern** draws chrome, not an empty state, while the first read is outstanding (`RedesignHabitsFlow.swift:134-137`).
- **Reduce Transparency is honoured on the tab bar** with an opaque fallback (`TitheTabBar.swift:250-258`).

## What I could not evaluate

- **Real latency.** Everything is a fixture; I inferred D3 from the code path. Measured wait times decide whether D3 is a 3 or a 4.
- **Haptics.** Call sites are verifiable, feel is not — especially whether the quiet-text `tap()` substitutes for the missing pressed visual (D11).
- **Motion in flight** — whether the 140ms settle registers, and whether the 900ms sweep reads as progress.
- **VoiceOver reading order** on `homeActive`, `profile`, `habNone`. Labels and traits are right; order needs a live run.
- **Text over photography.** D7 is judged on one stand-in asset.
- **Smaller devices.** Every reference is 402×874 with fixed-point layout and no `ScrollView` on most screens (`contentTopLow = 583` alone). Whether content clips on an SE/13-mini class device needs one simulator pass.
- **The live tab shell** — judged from `TitheTabShell.swift` / `TitheTabsTheme.swift` only, never from a picture.
