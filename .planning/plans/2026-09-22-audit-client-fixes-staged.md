# Audit client fixes, built UNLANDED (2026-09-22)

Source: `.planning/audits/2026-09-22-holistic/EXECUTIVE-ASSESSMENT.md` findings 1, 7, 8, all confirmed by
the controller in code. Pattern: ruling G-3 (build the recommended answer on a side branch; nothing
lands without the founder's words). Branch `staged/audit-client-fixes`, worktree `~/Tithe-staged-audit`.
Lane commit read `4c4e81a0`. Each task is its own commit and its own grant.

## Gap Audit

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| A1 | Onboarding, link complete | `LinkCompleteScreen.Copy.headline = "Chase Checking, ending 4289."` (`LinkCompleteScreen.swift:79`), no account parameter (`:24-30`); live route passes none (`RedesignLinkFlow.swift:112-116`); the real masked account is in `LinkedAccountStore` (`LinkedAccount.swift:5-9`: institutionName, accountName, accountMask, accountType) | Every member sees a fixture bank | blocks an honest Review walk | Task 1; grant "P-68 and go link name" |
| A2 | Bank link, exchange fails | `LinkAccountsLiveBridge.swift:232-240` calls `recordLinkedAccount` before the awaited exchange; `BankConnectionService.recordLinkedAccount` (`:147-152`) saves unconditionally; nothing clears on failure | A failed link is remembered as linked; relaunch skips the link step | degrades, money-adjacent | Task 2, **proposal patch only** (`BankConnectionService` is gated) |
| A3 | Fitness earn-back lock, Home | `SessionService.beginSetup()` sets `phase = .setup` unguarded (`:240-242`); `canStartSession` refuses `.fitnessConsequenceActive` only if it is still the phase (`:249-259`) | Start during the lock destroys the lock; next sweep lifts its shields | degrades, session engine | Task 3, **proposal patch only** (`SessionService` is gated) |

Interaction model for A1 (the only one with a new string): the screen receives the linked
account's display values and draws them in the headline's existing slot. PROPOSED template
**P-68**: "<Institution> <Type>, ending <mask>." built from `LinkedAccount.institutionName`,
`accountType.capitalized`, `accountMask` (the exact shape the fixture literal already has: "Chase
Checking, ending 4289."); with no account on record the sub-line alone is drawn and the headline
slot is empty (absence over fabrication, design law). No other pixel moves. Carried, not settled:
findings 2, 3, 4, 5 (backend, ENG-3's patches) and 6 (needs the FD-6 ruling first).

---

# Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development or superpowers:executing-plans. Steps use `- [ ]`.

**Goal:** three unlanded commits: one client fix (A1) with its captures, two proposal patches (A2, A3) with tests, none applied to a gated file on the branch.

## Global Constraints

- Work only in `~/Tithe-staged-audit` on `staged/audit-client-fixes`. `git add`/`git commit` only; no push, reset, stash, clean, rebase, merge, `checkout --`, branch switching. Commits end with `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`. Never "approved".
- Task 1 may edit `LinkCompleteScreen.swift`, `RedesignLinkFlow.swift`, and the fixture/debug files needed to keep the fixture capture byte-identical. Tasks 2 and 3 edit NO source: they produce `.patch` files under `.planning/proposals/2026-09-22-audit-client-fixes/` (made with `git diff` from a scratch edit that is then reverted by inverse edit, `git status` clean), each with its test file changes INCLUDED in the patch and a one-page proposal note. `git apply --check` must pass against the branch.
- No new source files, no `Tithe.xcodeproj` edit, no `#if` (flag sites stay 32). `PaywallScreen.swift`, `TitheApp.swift`, `HomeView.swift` untouched.
- This Mac: `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`; never run any `xcodebuild` without `-derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-lane-origmac"`; `COMPILATION_CACHE_ENABLE_CACHING=NO`; simulator `3B1D3859-0777-4F3F-AFF6-BEE14DA67F54`, text size must read `large`; `pgrep -x xcodebuild` empty first, else stop and report. Disk is tight; no other build folder.

### Task 1: link complete shows the member's own account (A1)

- [ ] Step 1, failing test in the test file that already pins `LinkCompleteScreen.Copy` (grep `TitheTests` for `"Chase Checking, ending 4289."`; keep that pin for the FIXTURE route so the fixture capture stays byte-identical, and add): `test_linkCompleteHeadlineIsBuiltFromTheLinkedAccount` asserting `LinkCompleteScreen.headline(institution: "Chase", type: "checking", mask: "4289") == "Chase Checking, ending 4289."` and `headline(institution: "Ally", type: "savings", mask: "0071") == "Ally Savings, ending 0071."`, and that the view's `account` parameter defaults to nil.
- [ ] Step 2, RED (compile error). Step 3: add `var account: LinkedAccount? = nil` to `LinkCompleteScreen`; add `static func headline(institution:type:mask:) -> String` (PROPOSED P-68; comment says so) reusing `RedesignObligationMapping.accountLabel(institution:type:)` + ", ending " + mask + "."; in `head`, draw `account.map { Self.headline(...) } ?? Copy.headline` ONLY on the fixture route: i.e. when `account == nil` keep `Copy.headline` so the `linkComplete` fixture node is byte-identical; on the live route (`RedesignLinkFlow.swift:112`) pass `account: LinkedAccountStore().loadDestination() ?? LinkedAccountStore().load()` (destination first: it is the account the member just linked on this screen; read the flow to confirm which slot `.complete` follows and say so). If neither is present, the live route draws NO headline (empty slot), not the fixture.
- [ ] Step 4, GREEN; mutation-verify (swap the mask order; break the fallback). Step 5, captures: fixture `linkComplete` before/after byte-identical (`cmp`); live look via the DEBUG seam that seeds a linked account (find it: grep `Debug/` for `LinkedAccount(` or `-titheSeedLink`); if none exists, report that and do not add one. Save captures under `.planning/proposals/2026-09-22-audit-client-fixes/captures/` with a README labelling simulator, configuration, text size, data.
- [ ] Step 6, commit `feat(link): link complete draws the member's own account (PROPOSED P-68; STAGED, unlanded)`.

### Task 2: proposal patch, link recorded only after the exchange succeeds (A2)

- [ ] Read `LinkAccountsHandoff.linkSource` / `linkDestination` and `LinkAccountsLiveBridge.swift:220-260` fully. Scratch edit: move `recordLinkedAccount` to run after the awaited exchange returns success, and on a thrown exchange leave the store untouched (and clear any partial `linkState`). Add a test in the existing bridge/handoff test file: exchange throws -> `LinkedAccountStore` still empty; exchange succeeds -> saved. Run the focused class; mutation-verify. Produce `A2-link-after-exchange.patch` + `A2.md` (what, why, files, the test names, `git apply --check` result), then revert every source edit by inverse edit, `git status` shows only the proposal files. Commit `docs(proposal): link recorded only after the exchange succeeds (A2; patch, gated file, unapplied)`.

### Task 3: proposal patch, `beginSetup()` refuses during the earn-back lock (A3)

- [ ] Scratch edit in `SessionService.beginSetup()`: `guard phase == .idle || phase == .completed || phase == .earlyExit || phase == .fitnessConsequenceCompleted || phase == .fitnessConsequenceExpired else { TitheLog.session.info("beginSetup refused: \(phase)"); lastStartRefusal = .lifecycleInProgress; return }` (use the exact set `canStartSession` admits, `:249-253`, and the same refusal value). Test in `SessionServiceTests`: phase `.fitnessConsequenceActive`, call `beginSetup()`, phase unchanged and refusal set; phase `.idle`, call, phase becomes `.setup`. Mutation-verify (drop the guard). Also trace and REPORT whether Home offers "Start reclaiming" during the lock (`HomeView.makeInputs`, `isRunningFocusSession`), with file:line; do not change Home. Produce `A3-beginSetup-guard.patch` + `A3.md`, revert by inverse edit, commit `docs(proposal): beginSetup refuses during the Fitness earn-back lock (A3; patch, gated file, unapplied)`.

### Close-out

Run `RedesignDesignLinterTests`, `RedesignFlagPinTests`, the link-flow test classes, and (with each patch temporarily applied then reverted) `SessionServiceTests`; report executed / failed per run. Do not run the full suite or the ship check.
