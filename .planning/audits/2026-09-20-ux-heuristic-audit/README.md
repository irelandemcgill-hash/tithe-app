# Tithe interface — heuristic evaluation, consolidated (2026-09-20)

**Method.** The Unified Usability Framework the founder supplied: Nielsen's ten heuristics, the
laws of UX, perceived performance, mobile ergonomics, the component state contract, accessibility,
mobile anti-patterns; Nielsen's 0 to 4 severity scale. Four evaluators worked independently from
one brief (`evaluators/evaluator-brief.md`) and never saw each other's findings: A first run, B the
core loop, C tabs and Settings, D cross-cutting systems over every screen. Material 3 was not
applied (Tithe is iPhone only; Apple's HIG is the platform standard).

**Evidence.** A fresh sweep of all 104 fixture screens from the lane build at `882e56d`
(simulator, Debug, text size 100%, fixture data), plus the code. Every behavioural claim cites
`file:line`. Raw reports: `evaluators/findings-{A,B,C,D}.md` (79 findings between them).
Pictures for the top findings: `pictures/`.

**Consolidation.** Done by the controller: duplicates merged, severities settled, and every
finding rated 3 or above re-checked in code before it was kept. Labels: **V** = verified in code
by the controller; **E** = the evaluator's evidence, not re-checked; **H** = only hardware or a
real network can settle it.

**What this audit is not.** Nothing in the app was changed. The freeze holds. Motion, haptics,
real latency, VoiceOver reading order, smaller phones and the OS-drawn shield were not seen.

## Verdict

No catastrophe (severity 4). **Fourteen major problems (severity 3)**: a member can get stuck,
misled, or cannot tell working from broken. Nine of the fourteen can be fixed inside the freeze
with no new string and no money-path file. The core of the product holds up well: see "What to
leave alone".

## Dropped after verification (do not act on these)

| Raw finding | Why it is dropped |
|---|---|
| B-9, B-10: two different tab bars, 3.5:1 inactive labels, "COMMUNITY"/"SETTINGS" colliding | Judged the DRAWN tab bar. Members get the system tab bar: the live Home route passes `showsTabBar: false` (`HomeView.swift:230-237`); the drawn bar is fixture-only (`:210-217`). **V** |
| B-11: VoiceOver says "Calendar" on the Schedule tab | The shipping bar's names come from the copy bank (`TitheTabShell.swift:21-24`). **V** |
| D1 rated 4 | Kept, at 3: the member can leave the tab, and re-entering reloads. |
| `homeIdle` "is the springboard" | A mistimed capture, not a crash: re-launched and captured correctly. **V** |

## Severity 3, fixable inside the freeze (no new string, no gated file)

| # | Finding | Evidence | Fix | Pixels change? |
|---|---|---|---|---|
| U-1 | **"Try again" sits under the tab bar on both unreadable states (Schedule, Clarity), and cannot be scrolled to.** The reference picture has the same cut, so it was reproduced faithfully. | `TabSurfaceBlocks.swift:210-238` (`.offset(y: 583)` adds no scroll extent); `pictures/schedUnread.png` shows no button at all. **V** (fixture + code); live in-shell route **H** | Anchor the two unreadable states `.bottom`, as empty and permission already are | yes: show the founder |
| U-2 | **The back arrow on the path-choice screen is drawn and does nothing.** | `ForkScreen.swift:73,114`; the container builds it without a `backAction` (`RedesignOnboardingContainerView.swift:70-71`), unlike its neighbours (`:73-74`). **V** | Pass `{ state.goBack() }` | no |
| U-3 | **"End early" and "View terms" on the running-session Home are about 23pt tall.** The padding that would make them 44pt is on the enclosing row, outside both buttons. | `HomeScreen.swift:607-630`. **V** | Move the padding inside each label | no |
| U-4 | **The sign-in screen's first state has no way back**, the only screen in onboarding that breaks the back-arrow pattern. | `SignInScreen.swift:92-107` (threshold block has no back control). **E** | Add the chevron the rest of the spine uses | yes, small |
| U-5 | **A habit mark on Clarity can fail silently**; the same act in the Habits flow raises the unreadable state. | `RedesignClarityTab.swift:240-245` vs `RedesignHabitsFlow.swift:470-473`. **E** | Use the same path | no |
| U-6 | **Slide to commit does nothing, silently, if the app selection is empty at commit time.** | `RedesignSetupFlow.swift:130-131` (logs and returns). **E** | Open the picker, the answer FD-103(a) already gave on the terms screen | no |
| U-7 | **The selected path on the commit step is a 9pt dot, colour and presence only, and VoiceOver is told nothing.** | `SessionLoopContentBlocks.swift:424-438` (no `.isSelected`). **E** | Add the selected trait now; a visible micro-label needs a string | trait: no |
| U-8 | **The habit-binding screen is reachable and its switch is dead**: drawn, hidden from accessibility, no gesture; the service hard-codes it off. | `RedesignHabitsFlow.swift:102` (reachable); `HabitsService.swift:125-142`. **V** | Hide the entry point until the feature is live | yes: removes a row |
| U-9 | **The disabled primary button's label is 1.53:1**, so a member waiting on it cannot read what it says. | `TithePillButton.swift:235-279`; computed. **E** | Dim the fill only, keep the ink | yes: show the founder |

## Severity 3, needs the founder's word (a string, a design ruling, or a money-path file)

| # | Finding | Evidence | What is needed |
|---|---|---|---|
| U-10 | **There is no loading state anywhere but sign-in.** Every StoreKit and bank wait is just a dead button, so slow looks the same as broken. | `RedesignPaywallFlow.swift:39`, `RedesignLinkFlow.swift:98-101`; the only `ProgressView` is `SignInScreen.swift:333-335`. **E**; how bad it is: **H** | A working label per CTA (the paywall already swaps "Try again" to "Trying…") or a spinner in the pill: a design ruling |
| U-11 | **The money mechanism is explained wrongly before it is explained rightly.** The Future path's first screen says twenty-five dollars "lands in your savings"; "How it works" tells every member their Tithe "moves", which is false on Fitness. Two screens later the app says, correctly, that the member moves it and Tithe never touches it. | `PathConcreteScreen.swift:59`, `HowItWorksScreen.swift:38-44` vs `TheDealScreen.swift:74-76`. **E** | Copy rulings. Onboarding is exempt from critique, not from truth |
| U-12 | **The 7-day deadline on a money obligation is never shown until it has passed** ("The 7 days passed."). Fitness shows "2 days remaining". | `ObligationPolicy.swift:63-65`; `windowCloses` has no render site. **V** | One line from `windowCloses`: a string. Compare FD-129(c): a GIFT has no deadline in code, so word it per path |
| U-13 | **The hold guards the reversible step; the irreversible one is a single tap.** "Hold to step away" moves nothing; the next screen's pill records the obligation. | `SessionExitScreens.swift:75-81` vs `:169`. **V** | A design ruling: swap the pill for the hold button (no string) |
| U-14 | **On Fitness, holding "step away" uses one of the week's breaks, and "Keep reclaiming" never gives it back.** | `SessionService.swift:529`; one writer, no decrement. **V** | Session engine + a pinned file: a staged proposal |

Also rated 3 by an evaluator and held for the founder: "Take my Tithe" is drag-only with no
instruction or arrow (`SessionLoopControls.swift:364,398-409`, **E**, needs a label); the fulfil
screen says "Link the account you put it into." and offers no control that links one
(`ObligationScreens.swift:447-518`, **E**); five bank cards on the bank screen do nothing
(`LinkCheckingScreen.swift:41-45,117-120`, **E**); two dead buttons give no reason
(`habCustom`, `charityPicker`, **E**); the commit screen's fine print is illegible over a bright
photograph (**E**, photography is a stand-in: re-judge on the real image); the OS shield offers no
route back to Tithe (`ShieldConfigurationProvider.swift:185`, **E**, already a ruled area: P-48,
FD-121); onboarding is about thirty screens on Future before anything consequential (**E**,
structural, after launch).

## Severity 2 and 1, grouped (55 findings; full rows in the evaluators' files)

- **Component contract:** quiet text buttons have no pressed and no disabled look (D11, D12); the
  link flow hides its secondary control while waiting, so the layout jumps (D13).
- **Targets:** four back controls at 34 to 42pt (D14, B-23); the paywall's two legal links touch,
  0pt apart (D15: landed today, mine to fix).
- **Contrast:** paper-ground quiet ink 3.63:1 and 4.49:1 (D16); outline borders 1.3 to 2.5:1
  (D17); Home's month-over-month line 4.02:1 (D25).
- **Errors as a system:** failure lines are smaller and lighter than the copy around them; nothing
  replaced the salience that the no-red rule gives up (D10). A named trade-off.
- **Words:** "Verified" and "Settled" both mean finished (C6); "Back to shield" right after
  "Shields are down" (B-21); "View terms" opens the Schedule tab (B-15); two labels for one skip
  (A13); LAPSED rows look like SETTLED rows (D20).
- **Dead or misleading affordances:** "SHIELD THIS" and "SHARE" are labels, not buttons (C1, C3);
  the amount track looks draggable and is not (A4); Savings vs Investments differ only in words
  (A3).
- **Efficiency:** no repeat-yesterday start (B-17); the calendar shortcut sits under the pinned
  button (B-16); deleting a schedule has no confirmation (C11).
- **Help:** nothing after onboarding explains a word (C10).
- **Status:** the progress bar vanishes for the second half of onboarding (A7).
- **Motion:** one transition ignores Reduce Motion (D18).

## Ruled trade-offs, recorded once

Text capped at 100%: four large-text fallbacks are now unreachable code (D26). Only the selected
tab is labelled (R10b): two unconventional glyphs. The spacing system follows the prototype's
pixels, not an 8pt grid (D24). The Settings a member reaches is the pre-redesign screen; the six
redesign Settings drawings do not ship, so the visual gate does not cover the live one (C16).

## What to leave alone (the evaluators agreed, independently)

- The exit chain names no amount until the decision is made; the price is never used to bargain.
- Every async flow guards re-entry and discards late results: no double submit anywhere.
- Empty, unreadable and permission states are different screens with different sentences.
- Claimed is never shown as verified ("ATTESTED today / VERIFIED not yet").
- Error wording is plain, honest and consistent. Do not rewrite it.
- Permission asks explain themselves before the system sheet; every decline is recoverable.
- Bank linking can be deferred at every step.
- Reduce Motion is solved at the source; every icon-only button is labelled; both drag controls
  have an assistive path; no state is told by colour alone (one grid exception, C9).
- Destructive actions in Settings confirm with consequence-specific wording.
- Completion is stated, not performed. It reads as respect.
- "Days practised" is not a streak.

## Proposed order of work (nothing starts without the founder's word where marked)

1. **Now, inside the freeze, no ruling needed:** U-2, U-3, U-5, U-6, U-7 (trait), D15, D18,
   D14/B-23, D11, D12, D13.
2. **Drawn for the founder first (pixels move):** U-1, U-4, U-8, U-9, then D16, D17, D25.
3. **Founder rulings:** U-10 to U-14, and the held severity-3 items above.
4. **After submission:** onboarding length, a repeat start, the Schedule tab's interactivity,
   in-app help, the redesign Settings.
