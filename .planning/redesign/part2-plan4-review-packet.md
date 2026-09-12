# Home review packet — Part 2 plan 4 (founder hard stop)

Lane `redesign-2026-09`, 2026-09-12. Captures in
`scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/build/shots/` (`<node>-fixture.png` from the
router, `<node>.png` through Gate 4 with `-titheSeedHome <node>`, `<node>-live.png` through Gate 4 with
real values and the shipped bar). Nothing merges past this packet.

Published form, with every capture inline: https://claude.ai/code/artifact/24d8a530-cf5d-47eb-b45c-039b642612d4

## What was wired, in one paragraph

The shipped `HomeView` keeps every piece of orchestration (its inputs, refresh, minute
re-resolution, the four covers, the ledger and schedule reaches, the money-path obligation
actions). Under `REDESIGN_ENABLED` it renders `RedesignHomeFlow` in place of its own
hero-and-record surface: the shipped `HomeStateResolver`'s answer renamed case for case, the
eleven display strings built from the values the shipped heroes read through the shipped
formatters, and the shipped closures handed to the redesign screens' new action parameters.
No money decision is made outside the shipped code.

## The eleven states

| node | live route reachable? | resolver input that selects it | primary on the node | reaches the shipped closure |
|---|---|---|---|---|
| homeFailure | **masked**: cover 1 (`TitheApp.swift`, the re-authorization cover, plan 1's `gateScreenTime`) presents over the same condition, so the member sees the gate, never this state | `!focusAuthService.isAuthorized` | Restore access | `focusAuthService.requestAuthorization()` |
| obOutstanding | yes (`TITHE_OBLIGATION_STATE=outstanding`) | `ObligationSurface.outstanding/lapsed`, no running session | Complete transfer | `obligationPrimaryAction(record:unlinked:)` (SettlementService, money path, unchanged) |
| obDayTen | yes (`-titheSeedHomeDebtDays 8`) | `idle` + `FitnessStandingKind.alert` (day 7, FD-22) | the butter card | `isPresentingDebtSettle = true` (no destination wired in the shipped code yet) |
| homeActive | yes, once the active cover is dismissed (`-titheSeedHomeCoverHidden`) | `phase.isRunningFocusSession` | View terms / End early | `sessionCoverHidden = false` / `sessionService.requestEarlyExit()` |
| homeSoon | yes (`-titheSeedHomeUpcoming 20`) | imminent upcoming session | View terms (the Commit Flow variant's link) | `showSchedule = true` (the shipped soon hero has no terms surface; H7) |
| homeReclaimed | **masked**: `phase == .completed` presents the terminal cover, which cannot be dismissed | `phase == .completed` | none drawn on the variant | (Done / Protect more have no affordance on this variant, FD-32) |
| obPending | yes (`TITHE_OBLIGATION_STATE=pending`) | `ObligationSurface.pending` | Done | `showLedgerFromLine = true` (the shipped view-details reach) |
| obVerified | yes (`TITHE_OBLIGATION_STATE=verified`) | `ObligationSurface.settledRecede` | Done | `dismissRecede(record)` |
| homeIdle | yes (`TITHE_DEMO_DATA`) | nothing higher, history present | Start reclaiming | `beginSetupFlow` (the setup cover) |
| homeEmpty | yes | no reclaimed history | Start reclaiming | `beginSetupFlow` |
| homeUnreadable | yes (a corrupt ledger blob in the app-group container) | `ConsequenceStore.isUnreadable` | Try again | `refresh()` |

`homeActiveBound` (Worthy Habits) is unreachable until Schema V5 is enabled; the count maps.

## Visual gate

| node | seeded vs fixture (pixels) | compare.mjs vs reference | recorded before wiring |
|---|---|---|---|
| homeIdle | 111 (0.004%) | 1.30% ✓ | 2.14 |
| homeEmpty | 81 | 4.35% ✗ (text gate 2.5) | 4.99 ✗ |
| homeUnreadable | 92 | 3.88% ✗ | 4.45 ✗ |
| homeActive | 85 | 6.14% ✗ (photo gate 4.5) | 7.14 ✗ |
| homeSoon | 127 | 2.96% ✓ | 4.09 |
| obOutstanding | 76 | 5.28% ✗ | 5.64 ✗ |
| obPending | 0 | 1.56% ✓ | 1.62 |
| obVerified | 92 | 3.99% ✓ | 4.61 ✗ |
| obDayTen | 91 | 3.94% ✓ | 4.46 |

No node got worse; four that failed their gate before wiring still fail by the same
screen-build residuals (photography placeholders, `coverage-matrix.md:47-57`). The seeded route
is not byte-identical to the fixture route on eight of nine: 76 to 127 pixels on glyph edges,
photograph and geometry identical, and a fixture-vs-fixture relaunch is 0 pixels, so the tab
shell's hosting shifts text rasterization by a sub-pixel phase. The one non-photo node
(`obPending`) is byte-identical. Recorded, not tuned; the founder may rule whether the gate
for in-shell captures is "byte-identical" or "no differing pixel outside glyph edges".

## Divergences for the founder

1. **FD-31, obligation CTA labels.** The node draws one locked "Complete transfer"; the shipped
   Home says "Link…" when the Future destination is unlinked and "Give…" for a cause, and the
   shipped pending hero offers an attest secondary the node does not draw. The wiring invokes
   the right shipped action under the one label.
2. **FD-32, the record sheet.** The redesign sheet drops the monthly standard, the WHERE IT
   REDIRECTS tiles, the upcoming cell and the insight the shipped Home shows; the reclaimed
   variant draws no Done or Protect more; its widget label carries an em dash from the frame.
3. **Two masked states.** `homeFailure` sits behind cover 1 and `homeReclaimed` behind the
   terminal cover, both by shipped design. Either the covers are the surfaces (and the two
   nodes are Debug-only), or the covers are rethought in the Session-loop plan.
4. **The "T" monogram fallback** when no given name is known (PROPOSED).
5. **The sub-pixel residual** above.

## What the founder is asked to rule

Ruling H1 (the seam inside the shipped `HomeView`), H2 (the shipped bar stays functional under
the flag), FD-31, FD-32, the masked-state question, the monogram fallback, and the capture
gate wording. Then the plan moves to Session loop (the second hard stop).

## Live walks

Pending the developer-directory switch on this Mac (the simulator integration refuses until
`sudo xcode-select -s /Applications/Xcode.app/Contents/Developer` runs). Each primary's
closure is the shipped expression, verified in code (`HomeView.swift`, `redesignActions`).
