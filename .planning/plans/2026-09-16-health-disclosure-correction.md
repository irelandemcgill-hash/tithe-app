# The Health disclosure correction — implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development.

**Goal:** the Health permission step stops telling the member something the code contradicts.

**Founder instruction, 2026-09-16, verbatim:** "correct the copy on the health screens directly."
That also settles the copy-authority question for this string: the correction lands in Swift, not
by waiting on the prototype.

**Spec:** founder ruling **D8**, recorded in `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §D and
quoted in `PermissionsScreen.swift:91-96`. Evidence:
`.planning/audits/2026-09-16-copy-test-pass/CONTROLLER-VERIFIED.md` (D-5).

## The defect

`Copy.step3Footnote` (`Tithe/Screens/Redesign/PermissionsScreen.swift:822`) reads:

> Tithe reads step count and active minutes. Nothing else.

`HealthKitService.swift:169-173` requests **four** types — `stepCount`, `appleExerciseTime`,
`activeEnergyBurned`, `HKObjectType.workoutType()` — and each is genuinely read (`:338`, `:393`,
`:417`, `:442`, `:474`, `:544`). "Nothing else" is the clause that makes the sentence a
disclosure rather than a summary, and it is false by two types. The founder ruled it a
"legal-adjacent OVERCLAIM" and wrote the replacement; the fix never shipped because the lane's rule
sent copy corrections through the prototype and nothing carried them there.

## The one conflict, and how this plan resolves it

D8's prescribed replacement is, verbatim:

> Tithe reads steps, active minutes, calories, and workouts — only what verifies your goal. Nothing else.

**That text contains an em dash, and `CLAUDE.md:104` bans em dashes in UI copy.** The ruling
predates the rule. This plan keeps every word of D8 and replaces the em dash with a full stop,
which is the smallest edit that satisfies both:

> Tithe reads steps, active minutes, calories, and workouts. Only what verifies your goal. Nothing else.

Recorded as **P-37**, `proposed`, because the founder ruled the words and not this punctuation.
If they prefer the em dash kept, the law is what changes, not the string.

## Global Constraints

- `HealthKitService.swift` and every money-path file untouched. This is a copy change only.
- The four types in the new sentence must match `readTypes` exactly; if that set ever changes, this
  string is wrong again. The plan leaves a pin that fails when they diverge.
- No other permission string moves. **Out of scope and still open: the Notifications step's
  register (D6/D15), the sibling unapplied ruling on the next screen.** The founder said "health
  screens"; this plan does not widen that.
- The fixture nodes `permissionsHealth` and `permissionsDone` will change by design. Capture both.

---

## Task 1: the correction

**Files:** `Tithe/Screens/Redesign/PermissionsScreen.swift` (`Copy.step3Footnote`, and the dated
header note at `:78-100`); `TitheTests/OnboardingFinalScreensPinTests.swift:134`.

- [ ] **Step 1: the failing pin.** Replace the pin's assertion with the new sentence, and add a
      second that ties the copy to the code: the footnote names each of the four metrics the
      service requests, derived from `HealthKitService.readTypes` rather than a hand-typed list, so
      a fifth type added to the service fails this test. Run it, expect red.
- [ ] **Step 2: the string.** `Copy.step3Footnote` takes the P-37 text. The file header's D8 block
      is rewritten: the ruling is now APPLIED, dated, with the founder instruction quoted and the
      em-dash resolution stated. The D6/D15 block stays as it is, still open.
- [ ] **Step 3: run** the pin, the focused set, and the FULL iOS suite.
- [ ] **Step 4: mutants.** Restore the old sentence (the pin fails by name); drop one metric from
      the new one (the derived pin fails). Both reverted.
- [ ] **Step 5: capture** `permissionsHealth` and `permissionsDone` before and after, and check the
      footnote fits without truncating — it is longer than what it replaces, and the screen draws it
      in one line today.
- [ ] **Step 6: commit** `fix(redesign): the Health step's footnote states what the app actually reads (D8, applied)`.

## Task 2: registers

- [ ] The register row for the old sentence: status `superseded 2026-09-16`, the dated note naming
      D8 and this plan. A new row for P-37, `proposed`, source "founder ruling D8, em dash resolved".
- [ ] `.planning/redesign/copy-divergence-from-prototype.md`: the Health footnote moves from "the
      governance gap" to "corrected in Swift, prototype still stale", with the node cited.
- [ ] STATUS, `.continue-here.md`, and `FOUNDER-OPEN-DECISIONS.md` (D-5 closed, P-37 filed,
      D6/D15 still open).

## Self-review

- The only member-facing change is one string, whose words are the founder's own ruling.
- The new pin is derived from the service, so the copy cannot silently drift from the code again —
  which is the actual failure this plan exists to prevent, not just the sentence.
- No money-path or engine file is touched; `HealthKitService` is read, never edited.
