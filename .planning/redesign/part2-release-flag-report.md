# Redesign flag goes on in Release — plan report (closed 2026-09-19, as of `697aa8b`)

Plan: `.planning/plans/2026-09-19-redesign-flag-release.md`. Origin: register §T's ruling
("B-reduced, freeze new asks, pause token plan after A1"), which decoupled shipping the redesign
from finishing every remaining section — B-reduced ships the flag ON in Release rather than
completing Settings and removing the flag (C7). Founder grant, in stages: "approved, run the flag
plan Task 1"; D-R1 ruled ("D-R1 a, convert link v3, paywall v2, settings re-link"); "P-48 yes, run
Task 2 when the gates pass". Ledger with rulings F-1 to F-5, task reports, and review diffs
archived in `part2-release-flag-task-reports/` (copied at `697aa8b`); logs and captures stay in the
git-ignored workspace `.superpowers/sdd/2026-09-19-redesign-flag-release/`.

## What landed — the plan's own four tasks

| Task | Commits | Result |
|---|---|---|
| 1 · widen the Release compile-boundary guard | `189c6db`, fix round 1 `bde2349`, fix round 2 `f4a5642` | `ReleaseFixtureBoundaryPinTests` now walks a stack of per-`#if` frames (conservative on compound `DEBUG \|\| X` conditions) instead of exempting the `#else` arm of a `DEBUG` fence; zero real hits in the flag-site files or the redesign directories; two I-findings from review (a DEBUG-only extension method invisible to the token scan, four unswept files naming seed types) folded into the sweep in fix round 2 |
| 2 · the flip | `e5e2b66`, fix round 1 `c781e39` | `REDESIGN_ENABLED` added to the project-level Release configuration block (`project.pbxproj:3294`) — one line; `RedesignFlagPinTests` rewritten to parse the `PBXProject`'s `XCConfigurationList`, assert both project-level blocks carry the flag, and refuse ANY target-level override. First-ever compile of `REDESIGN_ENABLED && !DEBUG`: Release BUILD SUCCEEDED, zero errors, first attempt. One-commit revert proven empty-diff in a throwaway worktree. Review (opus) found the savings kill-switch was inert on the flagged route (I1) and traced `SavingsConsequenceService` to dead code, the witness model confirmed live-by-design (I2) |
| 3 · the Release walk | `2419060` (tithe-qa) | Release scheme + 25 labelled captures + `MANIFEST.md`, `.planning/redesign/release-flag-walk/`. Walk ended at Sign in with Apple by rule (a simulator cannot drive Apple's sheet); the plan's expected route was wrong and corrected in the manifest (sign-in precedes Screen Time/app-selection, `OnboardingState.swift:722-733`). Two defects the controller looked at directly: FD-124(a) (the dead email sign-in form) and FD-124(b) (the 135% fork-headline collision) |
| 4 · gates, registers, runsheet Leg I, dated corrections (this report) | `697aa8b` + docs commits | this report |

## What landed the same day, beside the plan's own tasks

The ledger recorded a great deal of additional work on this branch on 2026-09-19, all gated
together with the plan's own tasks at the final floor. Listed here because Task 4's floor
arithmetic and STATUS.md both cover them.

| What | Commit(s) | Founder grant (verbatim) |
|---|---|---|
| Link v3 (live Plaid link over the witness model) | `8957178` | "D-R1 a, convert link v3, paywall v2, settings re-link" |
| Paywall v2 (live StoreKit over the shipped subscription service) | `63e8232` | same |
| Settings re-link (both bank re-link paths routed through the witness-model success rule) | `dd37e17` | same |
| P-48 — OS shield's no-session line says only what is true | `cbf7584`+`01e4788` (worktree), landed `3543e1b`+`48d2a89` | "P-48 yes, run Task 2 when the gates pass" |
| FD-123(a) — same-day transfer recognised, one day of grace | `b82c614` | "FD-123 a yes, b yes, c yes" |
| FD-123(c) — one witness call resolves every outstanding obligation | `ef24b7c` | "convert c and b, P-b-1, accept, yes to both defaults" |
| FD-123(b) — confirm on your word once the window has passed | `47f6f83` | same |
| P-49 — the lapsed screen's line names both ways out | `819dda5` | same ("P-b-1") |
| Text ceiling — app-wide Dynamic Type ceiling is the system default | `e826538` | "i want to cap text at 100%. this is way too large" |
| Sign-in fix — the panel draws only the Apple control and Back | `aa9e7ac`+`3d94760` (worktree), landed `4093eaf`+`000d6d4`+`517e916` | "FD-124 a yes" |

**None of the backend-side pieces of this table are deployed** (`b82c614`, `ef24b7c`, `47f6f83`
change `backend/functions/witnessRule.js`, `index.js`, `ObligationPolicy.swift`'s Swift twin only
in source). The Plaid Identity proposal (`proposals/2026-09-19-drop-plaid-identity.{md,patch}`,
founder verbatim "drop Identity") is staged, not converted.

## Gates verified by run

- **Full iOS suite, erased lane sim `21BBED78-…`, DerivedData `tithe-redesign-p3`: 2568 executed /
  4 skipped / 0 failed**
  (`.superpowers/sdd/2026-09-19-redesign-flag-release/task-4-logs/full.log:9105-9106`). Matches the
  per-commit `func test`-delta arithmetic exactly, computed once with no reconciliation pass needed
  (`scripts/ship-check-history.md`, 2026-09-19 entry): base 2548 (the conversion gates' floor) + 1
  (flag flip) + 1 (P-48) + 7 net (FD-123(a): 8 added, 1 replaced) + 1 (text ceiling) + 4 (FD-123(c))
  + 7 (FD-123(b)) + 0 (P-49) − 1 net (sign-in: 2 removed, 1 added) = 2568.
- **Backend: 122 passed, 122 total** (`cd backend/functions && npm test`) — the plan raised no
  backend floor; `MIN_BACKEND_TESTS` stays 104.
- **Floor bumped 2548 → 2568**, its own `chore(gate):` commit `697aa8b`, history entry in the same
  commit.
- **Ship check PASS**, erased default `iPhone 17` (`EA1F7DA0-…`)
  (`.superpowers/sdd/2026-09-19-redesign-flag-release/task-4-logs/ship-check.log`): iOS 2568/2568
  executed (0 failed, 4 skipped), backend 122/122, Release build clean (zero `error:` lines),
  amount-clamp literal sweep clean (zero hits). `VERDICT: PASS — automated invariants hold. Now
  walk .planning/PRE-SHIP-CHECKLIST.md.`
- Conversion gates (Task 2's precondition, already landed before this Task): focused 111/0 across
  twelve classes; full suite 2548/0 measured = expected arithmetic; floor `d4ed3f8` (2506 → 2548).

## What the reviews caught (specific and honest, including the controller's own errors)

1. **The controller relayed D-R1(a)'s false premise to the founder.** The plan's own decision table
   recommended: "the founder sets `config/launch.savingsEnabled = true` **and** converts the link
   bridge v3, and no code changes — the two choosers become correct by the value they were always
   meant to read." This is false in code — `savingsEnabled` is read in exactly one place in the
   whole app (`Screen6_Redirect.swift:35,280`, the SHIPPED pre-redesign chooser); neither
   `ForkScreen.swift` nor `RedesignSetupFlow.swift` has ever read it, so there was no "value they
   were always meant to read" for the redesign choosers to become correct by. The Task 2 review
   (opus) found this (its finding I1) after the founder had already ruled D-R1 on the plan's own
   wording. The ruling itself stands (Future ships); the reasoning given for why it needed no code
   change was wrong, and is now corrected, visibly and dated, in the plan document itself.
2. **The controller gave the QA agent a wrong onboarding route.** Task 3's dispatch expected the
   Release walk to reach Screen Time and app selection before sign-in. The shipping order is
   `algorithmAudit → signIn → familyControls → appSelection` (`OnboardingState.swift:722-733`), so
   those steps sit BEHIND Apple's sign-in sheet and were never reachable on a simulator walk. The QA
   agent corrected the route in its own manifest rather than silently walking the wrong path.
3. **A bookkeeping miscount of one test surfaced across the FD-123(b)/(c) conversion and
   self-corrected.** The proposal-staging agent's own arithmetic implied a lane base one test lower
   than what the ledger expected (2557 vs 2558) after FD-123(a) landed; the discrepancy was flagged
   in the ledger rather than forced, and this Task 4's own measurement (2568) matched the running
   expected total exactly once every intervening commit was accounted for — see the `func test`
   delta table above, each delta independently confirmed against the actual diff (not merely
   summed from commit messages).
4. **Two documents were found stale during this close-out and corrected, visibly and dated, never
   silently:**
   - `.planning/audits/2026-09-18-launch-critical-path.md`'s flag-site count (33) over-counted a
     prose mention of `#if REDESIGN_ENABLED` inside a comment at `TitheApp.swift:794` as a real
     directive; the true count is 32 (`HomeView.swift` 21 + `TitheApp.swift` 8 +
     `SessionSetupView.swift` 3), already pinned by `RedesignTabsFlowPinTests:57-58`.
   - The same audit's §1 correction row, re-verified by reading (not re-quoted): its claim that a
     flagged Release build falls to `Screen9B_LinkAccounts()`/`Screen13_Paywall()` outside DEBUG is
     now STALE — since the link v3 and paywall v2 conversions landed the same day, those arms render
     `liveLinkAccountsFlow`/`livePaywall` unconditionally
     (`RedesignOnboardingContainerView.swift:158-162,187-191`). The DEBUG-vs-live structural split
     the row described is still correct; only the non-DEBUG destination changed.

## Carried to the founder

- **New FD-125**, "Carried from the Release-flag plan, 2026-09-19" — six items, none blocking: no
  automated tap-target lint remains in the corpus (its one subject was deleted with the sign-in
  fix); the large-text fallback components are structurally unreachable now that the ceiling is
  `.large`; `createDwollaFundingSource` has zero callers; the Release app logs nothing under its own
  subsystem before sign-in; the D-B2 plan awaits "approved" plus a ruling on FD-D-B2-a; the
  token-migration plan's base sweep needs re-capturing before Task A2 resumes.
- **FD-122(b)** updated: founder verbatim "drop Identity" — the proposal is staged, not converted.
- **FD-123** re-stated with a dated status prefix: (a)/(b)/(c) CONVERTED, NONE DEPLOYED; still open
  inside it — the kill-switch filter reaching the four redesign choosers that ignore
  `savingsEnabled`, whether `WitnessRule.swift` joins the digest pin, and whether "Confirm on my
  word" should sit on the lapsed screen itself.
- **FD-124** closed items corrected: (a)'s commit reference fixed from the worktree commit to the
  commits that actually landed on this lane (`4093eaf`+`000d6d4`+`517e916`); (b) marked CLOSED with
  its commit (`e826538`), which had not been marked before this close-out.
- **`must-fix-before-c7.md`** gained one dated note: C7 is deferred past submission by register §T;
  the list's other 12 open items are unchanged by this plan (not re-walked this session).

## Not yet true anywhere but this Mac

- **Nothing in this session's work is deployed.** The backend a member's app talks to today still
  runs the pre-fix `witnessRule.js` and `index.js`; a same-day transfer is EXPECTED to answer "no
  match" until the founder's deploy.
- **Nothing has been seen on hardware.** Every gate and every capture is the lane simulator or a
  `simctl`-driven Release build. The Release build has only ever been walked up to Sign in with
  Apple (Task 3's `MANIFEST.md`) — Screen Time, app selection, the fork screen, linking, the
  paywall, a real session, an early exit, and everything else past sign-in has never run in a
  Release configuration, on any device, before this close-out.
- **No App Store-signed archive exists from this session's work.** The Release build tested here was
  built directly via `xcodebuild` for the simulator, not archived and signed.
- **Leg A2 and the new Leg I are both unwalked.** `QA-RUNSHEET-BUILD29.md` names both as pending a
  fresh install on the founder's device, grouped for the 2026-09-24 hardware walk.

## Next, by the founder's word

Per `STATUS.md` "Do next" item 0: deploy `witnessCheck` with today's fixes; rule the kill-switch
filter yes/no; say "approved" on the D-B2 plan and rule FD-D-B2-a; convert the drop-Identity
proposal; rule the counsel-pack corrections yes/no; rule whether `WitnessRule.swift` joins the
digest pin; set `config/launch.savingsEnabled = true`; re-request PNC and Navy Federal on Plaid;
final photography by 2026-09-23; cut the App Store-signed archive; walk Leg A2 + Leg I on
2026-09-24; push the branch (this session's commits are not yet on origin).
