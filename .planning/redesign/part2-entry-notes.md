# Part 2 entry notes — decisions taken in the Part 1 fix dispatch

**Date:** 2026-09-07
**Source:** `.planning/redesign/integration-part1-review.md` §8 + the controller rulings
recorded in `.superpowers/sdd/2026-09-07-redesign-integration-part1/progress.md`.
This file records the decisions Part 2's first wiring plan must build on. It does not
supersede the review's §9 entry criteria — it settles the ones §9 left open.

## The `habitsService` seam (review MEDIUM-2) — DECIDED: the DEBUG router receives it

Part 1's Task 2 attached `.environmentObject(habitsService)` to the shipped tab shell
(`Tithe/TitheApp.swift:601`) and its comment said the `#if DEBUG` `DebugScreenRouter`
branch "deliberately does NOT receive it, so no router screen may depend on it." The
whole-branch review found the contradiction that only the merged tree makes visible: the
redesign is reachable **only** through that router branch
(`Tithe/TitheApp.swift:745` `DebugScreenRouter(node: node)`, inside the `#if DEBUG` at
`:718`), and `RedesignHomeContent.boundHabitsCountLabel`
(`Tithe/Screens/Redesign/RedesignHomeContent.swift:51`) is precisely a habits value — so as
fenced, Part 2's Home mapping could not populate it from inside the router at all.

The controller ruled the seam open rather than leaving Part 2 to improvise it mid-task.
As of this dispatch the router branch carries the **same** `@StateObject` the shipped
root gets: `Tithe/TitheApp.swift:747`, `.environmentObject(habitsService)` attached to
`DebugScreenRouter(node: node)`, and the withholding comment at the tab-shell injection is
replaced by one that names this seam. **Part 2's Home plan builds `RedesignHomeContent`
from `HabitsService` through this seam** — reading the register out of the router's
environment inside `Tithe/Screens/Redesign/`, not by constructing the content above the
router and threading it down. Nothing consumes the object today; the injection is additive,
changes no boot gate, and still compiles out of Release entirely (the `#else` branch is
untouched and `DebugScreenRouterPinTests.testTitheAppRouterCallSiteIsFencedWithAMatching
ReleaseFallback` still holds).

Because no router screen reads it yet, **nothing at runtime would fail if the modifier were
dropped again** — a source-scan pin is the only thing that would notice, so one exists:
`TitheTests/DebugScreenRouterPinTests.swift:355`,
`testTitheAppRouterBranchCarriesTheHabitsServiceSeam`. Named mutant (delete
`.environmentObject(habitsService)` from the router's modifier chain) run 2026-09-07 and
seen to fail exactly that test, 17 of 18 in the class still passing; file restored
shasum-verified.

Visual impact: none, measured. The eight Home nodes are the eight `RedesignHomeScreen`
router call sites — the surface this seam feeds — `homeFailure`, `obOutstanding`,
`obDayTen`, `homeActive`, `obVerified`, `homeEmpty`, `homeUnreadable`, `homeActiveBound`
(`Tithe/Debug/DebugScreenRouter.swift:486, 493, 500, 508, 538, 545, 552, 711`). Captured
on `tithe-redesign-p10-sim` from a Debug build of the tree WITHOUT the change and again
from the same tree WITH it: **8 of 8 byte-identical** (`cmp` on the PNGs, and matching
sha256 per node — reported per node per the T8 corrected standard, not as an aggregate
percentage). The router's screens ignore the object today, so no rendered pixel depends
on it.

Carried unchanged into Part 2 from review §9: `ScreenFixtures.homeContent(for:)` still
ignores its `state` parameter and **must** vary, with a test asserting two distinct
`RedesignHomeState` values produce two distinct `RedesignHomeContent` values; and the
`sanctionedHabitsServiceAccessors` allowlist is re-widened with `makeCustomRecord` /
`createCustomHabit` (comments restored from `6d97832`) in the same commit that gives the
`habCustom` node a `HabitsService` call — not before.
