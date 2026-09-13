# Part 2 plan 5 review packet: the Session loop (founder hard stop)

Published: https://claude.ai/code/artifact/ed938b34-e31b-41bf-ba27-25355019bb16
(private artifact; the HTML with every capture embedded is in the session scratch, `plan5/session-review-packet.html`).

What it shows, node by node (17): the fixture-route capture, the seeded capture through the real
cover, the live-seam capture where a shipped seam already reaches the state, the phase that
selects the node, the exact shipped call each control makes, the seeded-vs-fixture pixel count
and the compare.mjs score where a reference exists. Then the list of what only the founder can
rule:

1. **L2, the money gate.** The redesign gate calls the shipped `confirmTitheAndExit()` and nothing else. Accept the pass-through, or keep the shipped `ExitConfirmView` for this one gate under the flag.
2. **FD-34, the terms builder.** Keep the shipped, functional terms builder (same prototype) or commission a state-driven rebuild of the node with an app picker drawn.
3. **FD-35, the shield's exit.** The node draws no hide control; a running session locks the member into the cover under the flag.
4. **FD-36, fitness exit.** Two cards means charity-at-exit, earn-back, the repeat-break line and the discharged state have no draw; they keep the shipped view. The "Keep reclaiming" card is FD-3's escape hatch if agreed.
5. **FD-37, no money terminal.** The lane auto-returns to idle after the money gate; alternatives are the shipped receipt or a drawn terminal.
6. **FD-38 and P-4.** The confirmation node covers Future-owed and cause-completed; the Future wording is proposed.
7. **FD-33, carried.** `sessionComplete` is the surface and Done goes to idle; `homeReclaimed` stays Debug-only unless the hide-the-cover seam is ruled (needs FD-32's Done).
8. **P-1 to P-3.** Spelled-out hours on the review headline beyond "Two hours."; the shield name from the clock; the one-day window line.
9. **L7.** Unlock tiles multiply the session's duration (spec), not elapsed time (shipped).
10. **Correction, 2026-09-13 (live walk, after the packet was published).** The packet and the plan
    said the consequence trigger is awaited before `.earlyExit`. It is not: `confirmTitheAndExit`
    fires it in an unawaited `Task` (`Tithe/Services/SessionService.swift:610-618`) and sets the
    phase first (`:643`). Under L9 Home auto-returns and refreshes before the record is appended,
    and cover 5's Done refreshes nothing, so after the money gate the flagged Home shows idle over
    an owed record until the next foreground (walked, `part2-live-walks-2026-09-13.md` W1). The
    FD-37 alternatives stand, with this fact: the receipt option masks the race, the auto-return
    exposes it. Fix in the plan 5 fix wave (must-fix 17), whichever you rule.

Report: `part2-plan5-report.md`. Plan: `.planning/plans/2026-09-12-redesign-session-loop.md`.
