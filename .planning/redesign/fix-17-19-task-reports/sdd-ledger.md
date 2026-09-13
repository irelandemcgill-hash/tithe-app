# SDD ledger — plan: .planning/plans/2026-09-13-redesign-fixes-17-19.md
Lane redesign-2026-09, checkout ~/Tithe, start HEAD 83f3fc2. Ruling: no separate worktree; the lane's one-writer-per-branch governance holds (this session is the writer; implementers run sequentially on the lane checkout) — cost if wrong: a concurrent writer could clobber, none exists.
Pre-flight scan:
| pair | produces / consumes | found |
|---|---|---|
| T1 / T2 | T1 adds two HomeView flag sites (count 9→11); T2 touches Redesign screens only, no HomeView sites | no conflict |
| T1 / Global 2 | flag sites with bare #else; the pin in T1 asserts it | consistent |
| T2 / HomeScreensPinTests showsRecord window | T2 keeps the three states on the first line | consistent |
| T3 / T1,T2 | floor arithmetic = 2181 + tests added (T1: 2, T2: 2) | consistent |
Each task's tests match its code (names checked: refreshesHome(consequencePhase:), hasReclaimedRecord, showsReclaimedBlock(value:)). Clean.
BASE for Task 1: 2363774
Task 1: dispatched (implementer sonnet, brief task-1-brief.md, BASE 2363774)
Task 1: implementer DONE at 3824374; review package review-2363774..3824374.diff; reviewer (sonnet) dispatched
Task 1: controller walk PASS at 3824374 (idle → terms → Future → slide → unlock → end now → hold → move it → Done → obOutstanding shown immediately; capture scratchpad/walks-2026-09-13/obOutstanding-after-done-fixed17.png)
Task 1: review clean (⚠️ trailer verified by controller: 1 present); minor (deferred): HomeView #Preview lacks consequenceService/settlementService environment objects (pre-existing)
Task 1: complete (commits 2363774..3824374, review clean)
BASE for Task 2: 3824374
Task 2: dispatched (implementer sonnet, brief task-2-brief.md, BASE 3824374)
Task 2: implementer DONE at d6118cb (concern: git stash refused by the classifier; it restored HEAD copies via git show for the before-captures, files verified identical); reviewer (sonnet) dispatched
Task 2: review → Important: cmp proof for only 3 of the 6 nodes constraint 2 names (homeReclaimed, obOutstanding, obPending missing). Ruling: the constraint wins over the step's shorter list — all six get the before/after cmp — because homeReclaimed and obOutstanding render through hunks in this diff; cost if wrong: one extra build-and-capture round. ⚠️ trailer/stash: controller verifies at completion. Minor (deferred): pin tests prove call sites mention the predicate, not the runtime view tree (live capture covers obVerified only).
Task 2: fix round 1/5 dispatched (resume implementer)
Task 2: fix round 1/5 (1 addressed, 0 open — six-node cmp proof, no code change; controller cmp'd all six pairs on disk: identical; commits none, HEAD d6118cb)
Task 2: complete (commits 3824374..d6118cb, review clean after fix round 1)
BASE for Task 3: d6118cb
Task 3: dispatched (implementer sonnet, brief task-3-brief.md, BASE d6118cb)
Task 3: implementer DONE at d4cf56f (suite 2185/2181/4/0 by xcresulttool; ship check PASS, log /tmp/tithe-3544-ios-tests.log verified by controller: Executed 2185, 0 failures; concern: STATUS Tests row read 2151 before, corrected); reviewer (sonnet) dispatched
Task 3: controller check — STATUS Tests row DID read 2151 at d6118cb (plan 5's stamp never bumped the row); the implementer's correction to 2185 stands and the controller's dispatch note ('left it at 2181') was wrong.
Task 3: review → Important: STATUS Tests row changed the ship-check date beside the floor, where the plan said "only the floor". Ruling: the date is the floor's provenance ("ship check green (<date>…)"); a 2185 beside "2026-09-12 evening" would misstate when it was measured, so the date moves with the number — the plan's "only the floor" is read as "only the floor cell", no fix. Cost if wrong: one stale date qualifier. ⚠️ trailer verified by controller (present). Minor (deferred): must-fix 17/19 DONE prefix uses two bold spans where items 1–3 use one (renders identically).
Task 3: complete (commits d6118cb..d4cf56f, review clean after ruling)
Final review: whole-branch package review-2363774..d4cf56f.diff; reviewer (opus) dispatched
Final review (opus): With fixes. Important: (1) no capture of the no-record sheet in its new state (visual gate); (2) comparison Text unguarded inside the new guard at HomeIdleScreen.swift:177-180 and HomeCommitFlowScreens.swift:222-225 (same defect class); (3) STATUS.md:11 contradicts itself ("unchanged at 2181" beside "suite 2185"). Minor: (4) force-unwraps in RedesignSessionLoopFlowPinTests:144-146 (plan-specified; plan at fault); (5) three refresh() passes per money exit; (6) wellbeing path has the analogous race, not closed here; (7) two report slips. Triage: Task 1 preview minor stays deferred; Task 2 runtime-evidence minor = Important 1, fix; Task 3 bold-span minor stays deferred. Ruling: ONE fix wave for 1–4; 5–7 recorded (6 → register line). Cost if wrong: a second review round.
Final fix wave: dispatched (fixer sonnet), FIX_BASE d4cf56f
Final fix wave: fixer DONE at 65167b4 (findings 1–4 + must-fix 21); controller viewed homeSoon-live-norecord.png: a full-height dark sheet with only the drag handle — reads as a placeholder; Ruling: X2 stands on the lane (the sheet is Act II's ground and the fixture route is byte-identical), the picture goes to the founder as FD-43 (collapse the sheet to its handle strip, hide it, or keep it) — cost if wrong: one more Home fix wave. Re-reviewer (sonnet) dispatched, FIX_BASE d4cf56f
Final fix wave: re-review clean (all 4 addressed + must-fix 21; trailer verified by controller). Docs commit 054f815 (FD-43, captures). Ruling: re-run the ship check on the final tree since 65167b4 changed two guard sites after d4cf56f's gate — cost if wrong: 15 minutes.
Final gate on 054f815: ship check PASS (log /tmp/tithe-9840-ios-tests.log: Executed 2185, 0 failures; backend 104/104; Release clean). Plan complete.
