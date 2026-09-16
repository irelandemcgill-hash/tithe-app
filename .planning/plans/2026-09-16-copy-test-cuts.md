# Copy test cuts and rewrites — implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: use superpowers:subagent-driven-development to
> implement this plan task by task. Steps use checkbox (`- [ ]`) syntax.

**Goal:** land the 34 findings of the three-question pass that survive the founder's exemption:
16 cuts, 15 rewrites, 2 dedupes, 1 keep, across 14 redesign screen files.

**Architecture:** every finding is a change to a `Copy` constant in a redesign screen file or its
mapping. Each change breaks one to three pin tests that cite the string, and changes the render of
at least one fixture node. The plan re-cites the pins in the same commit as the string, and
re-captures every affected node so the founder judges the new pictures.

**Spec:** `.planning/audits/2026-09-16-copy-test-pass/` (per-surface reports, `failures.json`,
`CONTROLLER-VERIFIED.md`, `cross-surface-duplicates.md`). Artifact:
https://claude.ai/artifact/6RNo8tXr7uSUWicN2nRA9E. Law: `CLAUDE.md` Brand Voice, the
three-question test and its exemption. Register: **FD-85**.

## Global Constraints

- **The rewrites are founder-gated and are NOT in this plan's first tasks.** New member-facing copy
  goes through the register: drafted with a P-number, marked `proposed`, final only on the
  founder's word. Task 4 lands them and runs only after that word. Tasks 1 to 3 are the cuts and
  dedupes, which need no new string.
- Money-path files, `SessionService.swift`, `SessionPhase.swift`, `ShieldEnforcementService.swift`,
  `Schema*.swift`, `TitheMigrationPlan.swift`, `QuizViewModel.swift`,
  `HabitRecommendationEngine.swift`: untouched. `MoneyPathDigestPinTests` green every task.
- Every `#if REDESIGN_ENABLED` carries a bare `#else`; no new flag site is expected.
- **Fixture byte-identity is deliberately broken here, and that is the point.** A cut changes the
  render. So the gate inverts: every affected node is re-captured, the diff is attributed band by
  band to the cut line and nothing else, and the new capture is delivered to the founder. A node
  whose diff shows movement the cut does not explain is a defect.
- Pins that cite a cut string are re-cited in the same commit, never deleted or weakened; each
  keeps a named mutant (plan 6/7/8 precedent, and the forward rules from fix plan A: a mutant is
  killed by the NAMED pin's assertion with zero build failures; pins guard call sites; comments
  cite symbols).
- Full iOS suite once per task that moves a literal another file greps for, which is every task
  here. Floor stays 2394 unless the count moves.

## The divergence this plan creates (read before Task 1)

`design-law.md` and the lane's rule say the prototype's ground truth wins and copy corrections
happen in the prototype source, never silently in Swift. **This plan breaks that rule on purpose,
by founder instruction.** Thirty-four strings the prototype carries are cut or rewritten in Swift
because they fail the founder's test.

That rule is also why **D-5 shipped**: the Health footnote is false, the founder ruled it false
under D8, and the correction had no route into the prototype, so the redesign faithfully
reproduced it. One governance choice resolves both, and it is the founder's:

- **(a)** the prototype is corrected at source (Bright Studios) and the lane re-syncs, or
- **(b)** the prototype stops being ground truth for COPY, the register becomes the only copy
  authority, and the lane keeps a dated divergence list.

This plan assumes **(b)** and writes the divergence list as Task 5, because (a) cannot be done from
this repo. If the founder picks (a), Task 5 becomes a hand-off instead.

---

## Gap Audit

**Happy path.** A string fails the test → the constant changes or is deleted → the screen renders
without it → pins that named it are re-cited → the node is re-captured → the founder sees the
picture. Closed by Tasks 1 to 4.

**Gaps found in the flow this plan touches:**

1. **A cut can orphan the layout around it.** Several cut strings are the only `.content` child of
   a spacing rung (the habits sub-line is the middle of the head block FD-81 just spaced). Cutting
   it leaves a rung with nothing to separate. **Decision:** every cut is inspected for the rung
   above and below it, and a rung left adjacent to another rung collapses to one. Captures prove
   it. FD-81's three head-block rungs are re-measured with `inkbands.mjs` after the habits cut,
   because that cut sits between two of them.
2. **A cut can strand an accessibility label.** A caption carrying `accessibilityLabel` on a parent
   leaves the parent labelled for a child that no longer exists. **Decision:** every cut greps for
   its own string in `accessibilityLabel`/`accessibilityHint` and in the VoiceOver rows of the
   register (status `derived (VoiceOver)`), and those are corrected with it.
3. **Two cuts are on strings the LIVE route never renders** (Clarity's inert chips, the standard
   track). Cutting a string nothing draws changes no picture and no pin. **Decision:** these are
   cut, and recorded as cosmetic in the report so the count is not read as 34 visible changes.
4. **One "rewrite" is not copy at all.** `HomeReclaimedScreen.subLine` needs a real end time
   plumbed from the record (D-1). **Decision:** it is a code task, Task 3, and lands with the cuts
   rather than waiting on a string, because the fix is "show the record's time, and no line when
   there is no stamp" — no new string beyond an existing format.
5. **Two rewrites are already open founder decisions** (P-23 the presence caption, P-24 the
   cadence line, both under FD-72). **Decision:** they are not re-proposed; Task 4 lands them if
   and when those P-items go final, and skips them otherwise.
6. **Pins asserting a whole screen's copy list** (`HabitsQuizCopyTests`, `HomeCopyTests`) may count
   strings rather than name them. **Decision:** Task 0 greps every affected pin first and reports
   which are count pins, because a count pin moves arithmetic the way HomeView's flag count did.

**State matrix, per finding:** cut / dedupe → string gone, pins re-cited, node re-captured.
rewrite → string replaced from the register, same three. keep → no change, recorded.

---

## Task 0: The pin and label survey (no code)

**Files:** read only; writes `.planning/audits/2026-09-16-copy-test-pass/pin-survey.md`.

- [ ] For each of the 34 findings in `failures.json` (excluding the 13 exempt), grep `TitheTests/`
      for the string and record every pin that cites it, whether the pin NAMES the string or COUNTS
      strings, and the fixture nodes the string's screen renders.
- [ ] Grep `Tithe/` for the string inside `accessibilityLabel` / `accessibilityHint`.
- [ ] Report the total: pins to re-cite, count pins whose arithmetic moves, a11y labels to correct,
      fixture nodes to re-capture. No code changes.

## Task 1: The habits cuts (9 findings)

**Files:** `Tithe/Screens/Redesign/HabitsScreens.swift`; pins in `WorthyHabitsPinTests.swift`,
`HabitsQuizCopyTests.swift`, `RedesignHabitsFlowPinTests.swift`.

- [ ] Cut `Copy.habitsSub`, `Copy.paceSub`, `Copy.proposalSub`, `Copy.customEyebrow`; the
      `Copy.bindFootnote` dedupe; `Copy.librarySub` and `Copy.customSub` keep clause 1 only (no new
      words, a truncation of the existing string, so not a new string).
- [ ] Re-cite every pin from Task 0's survey; each keeps a named mutant.
- [ ] Re-measure the head block with `scratchpad/lane-tools/inkbands.mjs` (Gap Audit 1) and collapse
      a doubled rung if the cut leaves one.
- [ ] Re-capture all 22 habits nodes; attribute every diff band to its cut line.
- [ ] Full suite; commit.

## Task 2: Clarity, Schedule, Community, Settings, Profile cuts (7 findings)

**Files:** `ClarityScreen.swift`, `ScheduleScreen.swift`, `CommunityScreen.swift`,
`SettingsScreens.swift`; pins in `RedesignTabsMappingTests.swift`, `OtherTabsPinTests.swift`.

- [ ] Cut the six inert segment labels (Clarity's Days / August / Sessions, Schedule's Day / Month)
      and `RedesignCommunityScreen.Copy.eyebrow`, `SettingsRecordScreen.sub(.setData)`,
      Clarity's `showsStandardTrack` string.
- [ ] Record which of these the live route never draws (Gap Audit 3).
- [ ] Re-cite pins with mutants; re-capture the affected tab nodes; full suite; commit.

## Task 3: Home and obligation cuts, and the real finish time (D-1)

**Files:** `HomeScreen.swift`, `HomeCommitFlowScreens.swift`, `ObligationScreens.swift`,
`Tithe/Screens/Home/HomeView.swift` (the flow's argument only).

- [ ] Cut `RedesignHomeScreen.Copy.failureSub` and `FulfillScreen.Copy.sub(for: .linked)`.
- [ ] **D-1:** `HomeReclaimedScreen.subLine` takes the record's real end time, and draws no line
      when there is no stamp (the screen's widget already follows that rule). Remove the fixture
      literal as the parameter default so a missing value renders nothing rather than 21:22. Pin the
      call site passes a value and the default is empty; mutant restores the literal.
- [ ] `completeTransferNote` reuses the SHIPPED string "Reclaiming starts again once you move it."
      (`CopyBank.Obligation`), so no new string is minted. Pin that the screen names the CopyBank
      source, not a literal.
- [ ] Re-capture the Home and obligation nodes; full suite; commit.

## Task 4: The rewrites (founder-gated, runs only after the P-items go final)

**Files:** as the approved P-items name.

- [ ] Land each P-item's final string at its constant; re-cite pins; re-capture; full suite.
- [ ] Skip any P-item still `proposed`; list what was skipped.

## Task 5: Register, divergence list, report, gates

- [ ] Every changed or cut string's register row updated: status, a dated note naming the test and
      FD-85, and for a cut, the row marked `cut 2026-09-16` rather than deleted.
- [ ] `.planning/redesign/copy-divergence-from-prototype.md`: every string where the app now
      deliberately differs from the prototype node, with the node cite and the reason. This is the
      artefact option (b) needs.
- [ ] `.planning/redesign/part2-copy-cuts-report.md`; STATUS; `.continue-here.md`; floor if the
      count moved; ship check.

## Self-review

- Every one of the 34 maps to a task; the 13 exempt appear nowhere.
- No task invents a member-facing string: Tasks 1 to 3 cut or truncate or reuse a shipped string;
  Task 4 lands only what the founder has marked final.
- Types: `Copy` constants by their exact names from `failures.json`; pins by the file names Task 0
  surveys.
- The money path and the engine are untouched throughout.

## Carried, not settled

The four rewrites that are product decisions rather than copy drafts (the quiz's second-step sub,
the unlock gate's headline, Community's empty state under FD-72, and Profile's section label versus
the tab's own name). They are P-items with a stated intent and no draft, because a draft would be
the lane writing product.
