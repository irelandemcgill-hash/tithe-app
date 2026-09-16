# Controller-verified findings (2026-09-16)

> Artifact for the founder: https://claude.ai/artifact/6RNo8tXr7uSUWicN2nRA9E
> Counts across the seven surfaces: 905 read, **47 fail**, 47 exempt, 33 accessibility, 778 pass.
> Recommendations: 21 cut, 18 rewrite, 7 dedupe, 1 keep. Per-surface detail in the sibling files;
> repeats across surfaces in `cross-surface-duplicates.md`; the raw rows in `failures.json`.

Claims I re-checked in code myself rather than accepting from a reviewer.

## D-1 (DEFECT, not a copy failure) — "Finished at 21:22." was composed for live members but never drawn

> **CORRECTED 2026-09-16 by Task 3's implementer, and the correction is against me.** This entry
> first read *"reaches live members"* and I told the founder *"every member is told their session
> finished at 21:22."* **That was overstated.** The code path was real and is really fixed, but the
> sub-line's box sits at y 561-584 while the record sheet rests at y 540, so the line was
> **occluded**: `homeReclaimed`'s BASE and HEAD captures are byte-identical at zero differing
> pixels, which is proof no sighted member ever read it. I verified the default and the missing
> argument in code, which was right, and then inferred visibility without comparing the capture,
> which was not. **One thing is still open:** occlusion does not remove a `Text` from the
> accessibility tree, so VoiceOver may have announced the false time all along. Unresolved; it needs
> a simulator check, and it is the one way this could have been member-facing.

> **SETTLED 2026-09-16 by fix round 1, and it reverses the correction above.** The accessibility
> tree was read directly through `UIAccessibility` (the simulator's inspector was not reachable
> from the session, and the implementer said so rather than guessing). Three results, each with the
> tree printed verbatim in `fix-round-1-report.md` §4:
>
> 1. **The fabricated time WAS announced.** Mutant `f1-reclaimed-a11y-default` restores the
>    pre-Task-3 default and the no-stamp pin goes red. In the stamped tree the sub line announces at
>    frame (26,564,114,16) while the record sheet's own "42h 56m" sits at (26,576,199,54), i.e. the
>    sheet is drawn over it and the line is in the tree regardless. Z-order removes it from the eye,
>    not from VoiceOver.
> 2. At HEAD, `Text("")` produces **no accessibility element at all** — 26 announced elements and
>    none is the sub line, so nothing needed hiding and no `accessibilityHidden` was added.
> 3. With a real stamp, the true time announces once, in reading order, from the mapping's output.
>
> **So the original claim was wrong for sighted members and right for VoiceOver members**, and my
> correction, which said no member ever read it, was itself too broad. The defect was real,
> invisible to every capture, and audible to anyone using VoiceOver. That is the population it
> actually harmed.

## The original entry, as written

`HomeReclaimedScreen.subLine` defaults to the fixture literal `"Finished at 21:22."`
(`HomeCommitFlowScreens.swift:76`). `RedesignHomeFlow` constructs that screen at `:187-198`
and **passes no `subLine`**, so the default renders. A repo-wide grep finds nothing that computes
a finished time for this surface. Every member landing on the just-reclaimed Home variant under
the flag is therefore told their session finished at 21:22, whatever time it actually ended.

Verified 2026-09-16: the default at `:76`, the call site with no argument at `:187`, and the
absence of any `finishedAt` / `reclaimedSubLine` producer. Found by the copy pass; it is a state
line stating someone else's state. **Owed to plan 9's Task 0** with the other fix plan A residuals.

## D-2 (REGISTER GAP) — eight shipped strings have no register row

The copy register's extract predates the 2026-09-15 rulings, so strings that landed with plan 8
and FD-57/FD-63 were never registered. Normalised comparison of every redesign `Copy` literal
against the register (apostrophes and escapes normalised, layout notes and fixture fragments
excluded) returns **8**:

| string | site |
|---|---|
| "After coffee" / "After lunch" / "After the session ends" | `HabitsScreens.swift:1517` (P-16 cue options) |
| "Rest day" / "Today is not counted." | `HabitsScreens.swift:1525-1526` (P-18) |
| "moved to Future — pending" | `RedesignHomeMapping.swift:333` (a ledger status) |
| "Where should it go?" | `TitheStatementScreen.swift:120` |
| "Screen content" | `TitheTermsSheet.swift:122` (check: likely a placeholder, not member-facing) |

Two consequences. **The rule has a hole:** "member-facing copy is FINAL once it is in the register"
cannot hold if code can ship a string the register never saw; the register needs a regeneration
after every plan that adds copy, or a pin that fails when a redesign `Copy` literal has no row.
**This pass is incomplete by those eight:** FD-85(c) rules on "Rest day", a string no slice
covered, because it was not in the register to be sliced.

## D-3 (ACCESSIBILITY DEFECT) — the commit paths announce identically when selected

`TithePathPanel` declares `isSelected: Bool = false` (`SessionLoopContentBlocks.swift:394`) and
uses it for its fill, but its accessibility block ends at `.accessibilityLabel("\(name), \(destination)")`
(`:438`) with no trait. Its sibling in onboarding does it correctly:
`.accessibilityAddTraits(isSelected ? [.isSelected] : [])` (`OnboardingContentBlocks.swift:234`).
So a VoiceOver member choosing a commit path hears the selected and unselected panels announced
the same way. One line, and the property it needs already exists. Verified 2026-09-16; found in
passing by the copy pass, not a copy failure. **Owed to plan 9's Task 0.**

## D-4 (REGISTER GAP, second instance) — the live Clarity insight is in nobody's audit

The Clarity insight block a live member sees is not the block the register carries: the live line
comes from `CopyBank` and is still marked `// pending review` in code. It therefore passed neither
the original copy audit nor this test. Same root cause as D-2: the register is a snapshot, and
code has moved since. It is also the strongest instance of the pattern the test exists to catch,
an interpretation of the member offered with no figure beside it.

## D-5 (FALSE DISCLOSURE, the pass's most serious finding) — the Health footnote overclaims

The Health permission step tells the member, verbatim:

> "Tithe reads step count and active minutes. Nothing else."
> (`PermissionsScreen.swift:822`, `Copy.step3Footnote`)

`HealthKitService.swift:170-173` requests **four** types: `activeEnergyBurned`, `stepCount`,
`appleExerciseTime`, and `workoutType`. The sentence is false on its own terms, and "Nothing else"
is the clause that makes it a disclosure rather than a summary.

**This was already ruled and the fix never landed.** The file's own header (`:91-96`) records
founder decision **D8**: the sentence is "a legal-adjacent OVERCLAIM" and must ship code-true as
"Tithe reads steps, active minutes, calories, and workouts — only what verifies your goal. Nothing
else." The redesign reproduced the overclaim deliberately, because the lane's rule is that the
prototype's ground truth wins and corrections happen in the prototype source, never silently in
Swift. The same header records a second instance at step 2 (the STEPS fallback that D6/D15 ruled
against).

**What this says about the rule, not just the string.** A lock designed to stop agents inventing
copy also stops them fixing a disclosure the founder has already ruled false, and there is no
route in the lane that carries a ruling back into the prototype. Both known-false strings are
shipping today. This is the governance gap the copy test found, and it is worth more than the 47
copy failures beneath it.

Verified 2026-09-16: the string, the four HealthKit types, and the D8 ruling in the file header.
