# Failure States & Onboarding Funnel — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development
> (recommended) or superpowers:executing-plans to implement this plan task-by-task.
> Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Close the two best-practice gaps from the 2026-08-29 user-flow review — silent/off-voice
failures at money-adjacent entry points (Item A) and an unmeasured onboarding funnel (Item B) —
before TestFlight cycle 1 testers arrive.

**Architecture:** Item A is surgical: route one dev-voice auth string through CopyBank, and handle
`linkState == .error` in Screen9B via a new pure `memberLine(for:purpose:)` mapper rendered
through an extracted shared error-line helper. Item B extends the shipped, founder-approved
`ConsequenceTelemetry` Firestore-counter pattern (NOT Firebase Analytics — reversed in review,
D8: the live privacy policy promises "no data for analytics purposes" beyond the member's own
doc, and the published privacy label already covers this pattern) behind an injected
`onScreenTransition` observer seam on `OnboardingState`, so the state machine and its 1114-test
suite stay SDK-free.

**Tech Stack:** SwiftUI, XCTest, FirebaseFirestore (already present). No new dependencies.

**Spec:** No standalone spec — this plan implements the reviewed decisions D4–D12 from the
2026-08-29 /plan-eng-review session (report appended below). Discrepancy source: the user-flow
best-practices analysis of the Designli article, same day.

## Global Constraints

- Vocabulary law (design handoff, Aug 2026): banned member-facing words include failure,
  winning/losing, punishment, fines, streaks, discipline, guilt, owed; "window" retired;
  attested vs verified never blurred. New failure copy speaks ONLY about the connection —
  never about verification, watching, or the transfer (D10 register constraint).
- TDD: RED before implementation for every task; named mutants killed and reverted.
- Floors by execution: `MIN_IOS_TESTS=1114` — bump in the same commit that adds tests.
- pbxproj: 4 entries per new file, project conventions.
- No `git checkout --` / `reset --hard` / `clean`.
- Telemetry events: no PII beyond what the member's user doc already stores (method choice);
  flat fields on the member's own doc, mirroring `ConsequenceTelemetry`'s shape.

---

## What already exists (reused, not rebuilt)

| Existing | Where | Reuse |
|---|---|---|
| Inline brand-voice sign-in errors + retry | Screen3_SignIn.swift:347/415/563, AuthService.memberMessage | Kept; only the :107 string moves to CopyBank |
| Designed link-capability error copy | Screen9B:549/591 | Untouched; new mapper handles the *other* LinkError cases |
| `linkState .error` production | BankConnectionService.swift:184/216/224/261 | Consumed, finally, by the UI |
| Founder-approved telemetry pattern | ConsequenceTelemetry.swift (2026-07-07) | Extended with onboarding events + dwell |
| Onboarding transition choke point | OnboardingState.advance()/goBack() | One seam instruments the whole funnel |
| Banned-word test pattern | CommitmentCopyTests.swift | Copied for the new error copy |

## NOT in scope (considered, deferred)

- **Firebase Analytics SDK** — reversed in review (D8): contradicts the live privacy policy's
  "no analytics" promise and adds identifier collection for a 3-week measurement need.
- **Patching `link-account-comp` (48c7f89)** — D9: lane predates the Aug 28 prototype and needs a
  full re-check before any merge; Task 6 attaches a must-carry-forward note instead.
- **Webhook relink prompt UI** (BankConnectionService.swift:134 audit note) — D12: tracked as a
  task chip; needs the redesigned Settings surface first.
- **Session-loop instrumentation** — funnel scope is onboarding only; the loop is being rebuilt.
- **Handling Plaid Link's own mid-flow errors beyond exit** — Plaid's SDK surfaces its own UI for
  institution errors; our gap was only the pre-Link token fetch.
- **TestFlight tester invites** — founder-owned; the plan only makes their data land.

---

## File Structure

- Modify: `Tithe/Services/AuthService.swift` (one string), `Tithe/Utilities/CopyBank.swift`
  (new SignIn + LinkFailure strings), `Tithe/Services/BankConnectionService.swift`
  (`memberLine` mapper + Dwolla comment fix), `Tithe/Screens/Screen9B_LinkAccounts.swift`
  (`.error` handling + extracted `linkErrorLine`), `Tithe/OnboardingState.swift` (seam),
  `Tithe/Services/ConsequenceTelemetry.swift` (onboarding events + dwell), `Tithe/TitheApp.swift`
  (injection), `.planning/SCREEN-FLOW-MAP-2026-08-26.md` (carry-forward note).
- Test: `TitheTests/LinkFailureCopyTests.swift` (new), `TitheTests/OnboardingFunnelTests.swift`
  (new), additions to existing auth copy tests.

## Failure modes (per new codepath)

| Codepath | Realistic production failure | Test? | Handled? | Member sees |
|---|---|---|---|---|
| `.error` onChange arm | Backend down at token fetch | Task 2 | yes — designed line + re-enabled retry | clear error (was: silence — the critical gap this plan closes) |
| `memberLine` mapper | Unknown/new LinkError case added later | Task 2 exhaustive switch | compiler-enforced | n/a |
| `.ready` regression | New arm breaks Plaid open | Task 2 CRITICAL pin | yes | unchanged flow |
| Observer seam | Nil observer (tests, previews) | Task 4 | yes — optional, no-op | nothing (correct) |
| Telemetry write | Offline / Firestore rejection | existing pattern: best-effort, silent | yes — never blocks onboarding | nothing (correct: measurement must never gate the member) |
| Dwell computation | Clock skew across background/foreground | Task 5 caps gap at 30 min | yes | n/a |

No critical gaps remain: every new path has a test AND handling AND a deliberate member-visible
(or deliberately invisible) outcome.

## Worktree parallelization

| Step | Modules touched | Depends on |
|---|---|---|
| Tasks 1–3 (Item A) | Services/, Screens/, Utilities/CopyBank | — |
| Tasks 4–5 (Item B) | OnboardingState, Services/ConsequenceTelemetry, TitheApp | — |
| Task 6 (docs note) | .planning/ | — |
| Task 7 (reader script) | tools/ | Task 5 field names |

Lane A: Tasks 1→2→3 (sequential, shared CopyBank + bank service).
Lane B: Tasks 4→5→7 (sequential, shared telemetry).
Lane C: Task 6 (independent).
Launch A + B in parallel worktrees if desired; both touch `CopyBank.swift`? No — only Lane A
does. No conflicts. Merge order free; Task 8 (full-suite + floor bump) runs after both merge.

---

### Task 1: Auth invalid-credential string → CopyBank

**Files:** Modify `Tithe/Utilities/CopyBank.swift`, `Tithe/Services/AuthService.swift:107`;
Test: existing sign-in copy test file (or `LinkFailureCopyTests.swift` §auth).
**Interfaces:** Produces `CopyBank.SignIn.errorInvalidCredential: String`.

- [ ] Write failing test: pins `CopyBank.SignIn.errorInvalidCredential` verbatim (line to be
      drafted in the brand register, connectivity-only, e.g. "Something broke on Apple's side.
      Try signing in again." — final wording at implementation, banned-word-checked), plus a
      banned-word assertion sweep over all `CopyBank.SignIn` strings.
- [ ] RED, implement (`AuthService.swift:107` uses the CopyBank string), GREEN.
- [ ] Mutant: revert :107 to the literal — copy pin dies. Restore.
- [ ] Commit `fix: auth invalid-credential error line moves to brand voice (CopyBank)`.

### Task 2: Token-fetch failure surfaces — the silent-failure fix

**Files:** Modify `Tithe/Services/BankConnectionService.swift` (add
`static func memberLine(for error: LinkError, purpose: LinkingPurpose) -> String` + fix the
stale Dwolla comment at :102), `Tithe/Utilities/CopyBank.swift` (LinkFailure strings),
`Tithe/Screens/Screen9B_LinkAccounts.swift` (both `onChange` sites gain an
`if case .error(let e)` arm setting `sourceLinkError`/`destinationLinkError` via the mapper).
Test: `TitheTests/LinkFailureCopyTests.swift` (new — pbxproj 4 entries).
**Interfaces:** Consumes `LinkError` cases; produces `memberLine(for:purpose:)` used by Screen9B.

- [ ] Write failing tests: exhaustive `memberLine` switch (`.tokenFetchFailed` source +
      destination, `.linkError` exchange failure — copy pinned verbatim, non-blank), banned-word
      + register assertions (no "verify", "watch", "transfer", "owed", "failure" in any line),
      and the CRITICAL regression pin: `.ready` behavior unchanged (state-level: `.ready` never
      routes through the mapper / mapper never consulted on `.ready`).
- [ ] RED, implement mapper + CopyBank strings + both onChange arms, GREEN.
- [ ] Fix the Dwolla comment (:102) in the same commit — describe accountId's actual role
      (witness verification account selection).
- [ ] Mutants: (a) onChange arm removed — restores the silent failure, member-line test at the
      view seam dies via mapper-unused assertion; (b) mapper returns "" — non-blank pin dies.
      Restore both.
- [ ] Commit `fix: token-fetch failure shows designed error line (was silent) + Dwolla comment rot`.

### Task 3: Extract shared `linkErrorLine`

**Files:** Modify `Tithe/Screens/Screen9B_LinkAccounts.swift` (three consumers:
:217 source block, :309 destination block, and Task 2's new renders collapse into one helper).
**Interfaces:** Private view helper; no external interface.

- [ ] Extract `private func linkErrorLine(_ message: String) -> some View` with the existing
      styling (bodySmall / oxblood / centered / lineSpacing 4); replace all three sites.
- [ ] Full existing Screen9B-adjacent tests still GREEN (no behavior change; visual-only refactor).
- [ ] Commit `refactor: single linkErrorLine helper (rule of three)`.

### Task 4: OnboardingState observer seam

**Files:** Modify `Tithe/OnboardingState.swift`; Test: `TitheTests/OnboardingFunnelTests.swift`
(new — pbxproj 4 entries).
**Interfaces:** Produces
`var onScreenTransition: ((OnboardingScreen, OnboardingScreen, TitheMethod?) -> Void)?`
(nil-safe, fired by `advance()`, `goBack()` when a transition occurs, and the defensive
forward-skip hops — one call per hop; NOT fired by the manifesto goBack no-op or any
call that leaves `currentScreen` unchanged).

- [ ] Write failing tests: full D15 spine walk with a recorder closure yields one ordered
      (from, to, method) tuple per beat, method non-nil only after the fork; goBack fires with
      reversed pair; manifesto goBack fires NOTHING; nil observer changes no behavior
      (existing suite is this pin, plus one explicit test).
- [ ] RED, implement, GREEN. Mutant: fire on no-op goBack — manifesto test dies. Restore.
- [ ] Commit `feat: onboarding transition observer seam (SDK-free, test-pinned)`.

### Task 5: Funnel events on ConsequenceTelemetry + dwell

**Files:** Modify `Tithe/Services/ConsequenceTelemetry.swift` (onboarding event writes:
flat `telemetry_onboarding_<beat>` counters + `telemetry_onboarding_<beat>_dwell_s` coarse
seconds-since-previous-beat, capped at 1800; `telemetry_onboarding_complete` once),
`Tithe/TitheApp.swift` (inject the logger into `onboardingState.onScreenTransition` with
`[weak]` capture; DEBUG/test builds inject nothing — observer stays nil).
**Interfaces:** Consumes Task 4's closure signature; produces field names Task 7 reads.

- [ ] Write failing tests: dwell gap computation pure function (normal gap, first beat = no
      dwell, cap at 1800 s covering background/foreground clock gaps), field-name shape
      (lowercase, no spaces, per-beat stable), complete-fires-once.
- [ ] RED, implement, GREEN. Best-effort writes — a Firestore rejection never surfaces to the
      member (mirrors the shipped pattern).
- [ ] Mutant: uncap dwell — cap test dies. Restore.
- [ ] Commit `feat: onboarding funnel telemetry (extends ConsequenceTelemetry; drop-off + dwell)`.

### Task 6: Carry-forward note for link-account-comp

**Files:** Modify `.planning/SCREEN-FLOW-MAP-2026-08-26.md` gaps table.

- [ ] Add to the 🟡 link-account-comp row: "MUST CARRY FORWARD on any merge or supersession:
      Task 2's `.error` onChange handling — the lane's rewritten Screen9B (48c7f89) matches
      only `.ready` and would silently reintroduce the token-fetch silent failure. Service-layer
      fix carries automatically (file byte-identical); the two UI onChange arms do not."
- [ ] Commit `docs: link-account-comp must-carry-forward note (silent-failure fix)`.

### Task 7: Funnel reader script

**Files:** Create `tools/funnel-report.mjs` (or .sh + firebase CLI) in the app repo.
**Interfaces:** Consumes Task 5's field names; produces a per-beat table: members reaching
each beat, median dwell, completion count.

- [ ] Script queries the users collection (existing admin credentials path used by ops scripts),
      aggregates the flat fields, prints the funnel table sorted in spine order.
- [ ] Verify against a seeded emulator/sandbox doc; document one-line usage in the script header.
- [ ] Commit `feat(tools): onboarding funnel report`.

### Task 8: Full suite + floors

- [ ] Full iOS suite GREEN; bump `MIN_IOS_TESTS` to the new count in the same commit as the
      final merge (house rule).
- [ ] Ship-check PASS.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 (fresh) | — | — |
| Codex Review | `/codex review` | Independent 2nd opinion | 0 | — (not installed; Claude subagent ran as outside voice) | 9 findings |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | CLEAR (PLAN) | 9 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 (fresh) | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 (fresh) | — | — |

**CROSS-MODEL:** Outside voice (Claude subagent, fresh context) overturned one review decision —
Firebase Analytics reversed to a ConsequenceTelemetry extension (D8) after verifying the live
privacy policy's "no analytics purposes" promise and the already-published label coverage.
Its other verified findings (link-account-comp carry-forward, banned-word tests, register
constraint, dwell-in-schema) were each user-approved and folded (D9–D11).

**VERDICT:** ENG CLEARED — ready to implement. Prior Aug 6 review entries are stale (>7 days,
different plan).

NO UNRESOLVED DECISIONS
