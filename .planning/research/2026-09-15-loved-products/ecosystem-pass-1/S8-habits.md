# S8 Worthy Habits — loved-products scorecard (pass 1, 2026-09-15)

Scored twice: **today** = the redesign as the code at `8c50865` renders it under `REDESIGN_ENABLED`;
**after plan 8** = `.planning/plans/2026-09-14-redesign-worthy-habits.md` as amended 2026-09-15
(`:262-271`) with rulings H1–H15 and the six approved changes on this surface (FD-57, FD-61, FD-62,
FD-63, FD-64, PC-9). Every claim is *verified-in-code* with a `file:line` unless marked *inferred*.
The gap analysis's own §3 A rows are not repeated; this is what it missed.

## Surface as read

Twelve states in one router view, `RedesignHabitsScreen` (`HabitsScreens.swift:35-64`): three quiz
screens, the proposal, the habits view in three marked states, the library overlay, the custom
habit, the opt-in, the hold (two), the lifted terminal, empty and unreadable. Every value is a
`HabitsFixture` constant (`HabitsContentBlocks.swift:23-141`); every closure is `() -> Void`
(`HabitsScreens.swift:92-100`), and the habit row's own `action` (`HabitsContentBlocks.swift:624-632`)
is never passed at the call site (`HabitsScreens.swift:360-363`). The Clarity card
(`ClarityScreen.swift:213-291`) draws the same fixture rows beneath a **live** count
(`RedesignClarityTab.swift:170-173`), and its two links are plain `Text` in an `HStack`
(`ClarityScreen.swift:296-306`). Home's bound cell (`HomeScreen.swift:497-500`, `:542-568`) is the
one live member of the family and is dead by construction (`HabitsService.swift:93` `isBindingSchemaLive
= false`). The copy the surface carries: "What matters to you." / "What weighs on you." / "Your pace."
(`:989`, `:992`, `:995`), "Five habits, proposed." (`:1005`), "Your habits live here." (`:1013`),
"Marked on your word. Never verified." (`:1016`), "Tithe can hold this, but never check it." (`:1037`),
"Only that you marked them. It never checks the act." (`:1102`), "The shield lifts in 10 minutes
either way." (`:1121`). Shipped route, reachable today from Settings only: `HabitsView.swift`,
`DashboardHabitCard.swift`, `AddHabitSheet.swift`, the four `Quiz/` screens, `QuizViewModel.swift`,
`HabitRecommendationEngine.swift`.

## Scorecard

| Q | Today | After plan 8 | Evidence (file:line) | One-line reason |
|---|---|---|---|---|
| Q1 the cue | **Missing** | **Behind** | `HabitsScreens.swift:989`, `:992`, `:995`, `:1040`; FD-57 (`FOUNDER-OPEN-DECISIONS.md:68`), P-16 (`:79`) | Three questions ask value, threat and pace and never "when"; FD-57 puts "When?" on `habProposal` rows **only**, so a library add or a custom habit still has no cue and none can be added later (F4). |
| Q2 nothing contingent | **Ahead** | **Ahead** | `HabitsScreens.swift:23-27`, `:404-417`, `HabitsContentBlocks.swift:636-639`, `HabitsScreens.swift:1121` | `habNone` and `habAll` are the same screen with a different count, a marked row recedes rather than lights up, no red in the file, and the bound hold is ceilinged at ten minutes either way. |
| Q3 the lapse is not a wound | **Ahead** | **Behind** | `SchemaV3.swift:81-86`, plan `:754-767` (H5), FD-61 (`:72`), FD-62 (`:73`), FD-63 (`:74`) | Today a miss is absence and tenure is a monotone tally. After plan 8 the tally becomes the hero while H5's unmark deletes today's completions — the hero can go **down** — and on day one it renders a zero at 60–76pt (F2). |
| Q4 value before the ask | **Behind** | **At** | `ClarityScreen.swift:248-258` vs `RedesignClarityTab.swift:170-173`; `HabitsScreens.swift:1138-1139`; `WORTHY_HABITS.md:303` (no permission) | Today the first thing offered is five habits the member never chose beside their real count (F6). After plan 8 entry works, nothing asks identity, money or permission, and `habEmpty` offers the library in one tap beside the three-question quiz. |
| Q5 friction tells the truth | **Behind** | **At** | `HabitsScreens.swift:174-180` (`.custom` gated forever), `:1001`, `:990` vs `QuizViewModel.swift:24-26`; `:1109`, `:606` | Today both gates lie: "Add to your habits" can never fire, and the shipped 2–4 gate contradicts final copy "Choose any". H3/FD-54 fixes the quiz gate and H8 the custom one; the surface's best Q5 moment ("N habits left to mark" over an inert CTA) stays fixture-only behind FD-56. |
| Q6 timing handed to the member | **Ahead** | **Ahead** | grep `habit` in `NotificationService.swift` / `CopyBank.swift`: **no match**; `SchemaV3.swift:93`, `HabitsService.swift:58-64` | Worthy Habits sends nothing, ever — the one surface where the shield-only promise is already true in code. The single recurring moment, the local-midnight reset that clears every mark, is never stated (F8, low). |
| Q7 quiet, immediate acknowledgement | **Missing** | **Behind** | `HabitsContentBlocks.swift:594-660` (no a11y, no animation); grep `TitheHaptics` in the three Redesign habits files: **no match**; `WORTHY_HABITS.md:157`; PC-9 (plan `:268`) | Today a mark cannot even be made. After PC-9 there is a haptic, but the spec's 200ms colour transition has no `.animation(_:value:)` anywhere in the plan and the row carries no accessibility value — a VoiceOver member gets no acknowledgement and cannot perceive the state at all (F5). |
| Q8 an artefact | **Behind** | **Behind** | `HabitsFixture.habits:83-89`; `SchemaV3.swift:81-86`; no `WorthyHabit` reference outside `HabitsService.swift` + the model files; no CloudKit in `ModelContainerLoader.swift` | FD-62 makes real tenure the hero, which is the right artefact and a genuine advance. It is also device-local with no sync, no backup path and no export: one reinstall ends it, and nothing tells the member (F7). |
| Q9 a published refusal | **Ahead** | **Ahead** | `HabitsScreens.swift:1016`, `:1037`, `:1102`, `:1123` | Four flat refusals on one surface ("Marked on your word. Never verified.", "Tithe can hold this, but never check it.", "Only that you marked them. It never checks the act.", "Marked on your word. Tithe never checks."). The gap analysis scored the app's refusals Behind as "only on the permissions footnote" (§3 B) — this surface is the counter-example it missed. |
| Q10 the end is the memory | **Behind** | **At** | `HabitsScreens.swift:704-726` (`habLifted`), plan G18 (`:117`), H14 (`:374`), FD-56 | The drawn terminal — "2h 30m / reclaimed / The shield lifts. / Five habits marked, on your word. Nothing redirected." — is calm and correct, and `RedesignTerminalFlow` never mounts it before and after plan 8. After plan 8 the flow's end is the habits view then a pop to the Clarity card: calm, no celebration at "5 of 5", but the designed last note stays staged. |

## Findings

- **F1 · high · `HabitRecommendationEngine.swift:23-27`, `:56`; `QuizViewModel.swift:38-45`; H3/FD-54 ·
  Q5, Q4.** Widening the values gate to ≥1 ("Choose any", `HabitsScreens.swift:990`) also removes the
  shipped upper bound of four (`QuizViewModel.swift:24-26`), which makes over-selection reachable for
  the first time. The engine takes one habit per chosen category, then `Array(selected.prefix(targetCount))`
  (`:56`) — so seven categories at Gentle pace (4) silently drops three of the member's own values,
  and *which* three is decided by `Array(selectedCategories)` over a `Set` (`QuizViewModel.swift:40`),
  whose order is hash-seeded per process. Member experience: the screen whose whole promise is "your
  own answers come back" returns a different subset on different launches, with no line saying three
  values did not fit. Same class as the insight-line tie flip already filed. Fixed: the proposal is
  deterministic and honest about the pace's ceiling. Cost: low (sort the categories; state the rule).
  **New** — FD-54 ruling (c)'s `toppedUp` (plan `:269-270`) handles the *shortfall* case only, never
  the overflow.
- **F2 · high · `SchemaV3.swift:81-86` + plan `:754-767` (H5) + FD-61/FD-62 · Q3, Q8.** FD-62 makes the
  practice's tenure the hero "a tally that cannot break". Two things in the code break it. (a) `daysActive`
  counts distinct days among `completions`; H5's unmark **deletes** today's completions, so mark-then-unmark
  returns the number to its prior value — the hero visibly decrements by the member's own hand. (b) FD-61
  lands the member on this screen on day one, when the tally is 0 — a zero at the screen's largest type,
  against Do-NOT #8 and against P-15's own rule that tenure is absent at zero (`plan:249`). Compounding:
  FD-62's field is unspecified — there is no per-practice tenure anywhere in the model (`daysActive` is
  per-habit; `WorthyHabit.createdAt` `:27` and `HabitQuizResponse.completedAt` are the only candidates),
  and FD-63's rest day, the release valve FD-62 was paired with, is "plan 8 **or the next**"
  (`FOUNDER-OPEN-DECISIONS.md:74`). Fixed: the hero states a fact that only ever grows. Cost: low for the
  derivation ruling, medium if the rest day must ship with it. **New.**
- **F3 · high · `SchemaV3.swift:69`; `SchemaV3Tests.swift:151`; `HabitCategory.swift:66-101` · Q1.** The gap
  analysis says `habitDescription` is "nullable and unused" (§3 A) so FD-57 can store the cue there. It is
  neither: `WorthyHabit(from: curated)` writes `habitDescription: curated.description` on every curated add
  (`:69`), and a test pins that coupling (`SchemaV3Tests.swift:151`). It is nil today only because all 22
  library entries pass `description: nil` — which the library's own comment calls a property of the LIB
  being "label-only", not a guarantee. Member experience if the library ever gains descriptions: every
  curated habit's cue is overwritten on the next add or reactivation (`plan:770`), silently. Fixed: the
  cue survives a library edit. Cost: trivial (a distinct field, or a documented invariant plus a pin that
  the library's descriptions stay nil). **New.**
- **F4 · high · `HabitsScreens.swift:872-911` (`habAdd`), `:917-972` (`habCustom`), `:336-396` (habits view);
  FD-57, P-16 · Q1.** FD-57 attaches the cue to `habProposal` rows. Two of the three ways a habit comes into
  existence never pass through that screen — the 22-row library and "Write your own", whose only structural
  question is "Where it belongs" (`:1040`), a category — and the habits view offers no way to add or change
  a cue afterwards. Member experience: the evidenced lever (d = 0.65) reaches the five habits the quiz
  proposed and no others, and a cue is unrevisable once set. Fixed: the cue is a property of a habit rather
  than of one screen. Cost: medium (one affordance on `habCustom` and on the habits row; P-16's list already
  covers the strings). **New** — FD-57's scope as registered is the proposal only.
- **F5 · medium · `HabitsContentBlocks.swift:594-615`, `:624-660`; `WORTHY_HABITS.md:157`; PC-9 · Q7.**
  PC-9 adds `TitheHaptics.tap()` and closes the haptic half. Two halves stay open. (a) The spec's
  acknowledgement is "no animation beyond the 200ms color transitions"; no `.animation(_:value:)` bound to
  `marked` exists in `HabitsMarkCircle`, `HabitsHabitRow` or anywhere in plan 8 (the only animation named is
  `.easeOut(duration: 0.24)` on `step`, `plan:809`), and the flow's `reload()` replaces `records` wholesale,
  so the colour snaps. (b) Neither the row nor the circle carries `.accessibilityLabel/Value/AddTraits` —
  the only a11y in the two Redesign files is the back button (`HabitsContentBlocks.swift:455`) and the
  hidden bind switch (`HabitsScreens.swift:558`) — so marked state is conveyed by colour alone and a
  VoiceOver member receives no acknowledgement and cannot read the state. The shipped route already does
  both (`HabitsView.swift:297-299`, `DashboardHabitCard.swift:106-109`); the redesign regresses it. Fixed:
  the mark is felt, seen and heard. Cost: trivial. **Partly covered by PC-9**; the a11y and transition
  halves are new.
- **F6 · medium · `ClarityScreen.swift:248-258` vs `RedesignClarityTab.swift:170-173` · Q4, and the method's
  truth rule.** Under the flag today the card's header count is computed from the member's real habits while
  the five rows beneath it are `HabitsFixture.habits` with fabricated tenures. A member with three habits,
  one marked, reads "1 of 3 today" above "Take a 10-minute walk · 12 days" and four others they never chose.
  This is filed in the Gap Audit as G2 ("blocks", T0/T1) on wiring grounds; its severity is higher than
  that — it is a false statement about the member on a live surface, and it is the first thing this surface
  ever says. **Covered by plan 8 T0/T1**; recorded here so the ordering is not treated as cosmetic.
- **F7 · medium · no `WorthyHabit` reference outside `HabitsService.swift` and `Models/`; no CloudKit
  configuration in `ModelContainerLoader.swift` · Q8.** Habits, completions and quiz responses never leave
  the device — correct for the privacy law (`WORTHY_HABITS.md:221`, custom text "shown only to its author")
  and correct for Q9. It also means the surface's one artefact, the tenure FD-62 is about to make the hero,
  has no export, no restore and no statement of that fact anywhere in the flow. Member experience: a new
  phone or a reinstall ends a 200-day practice with no warning. Fixed: the artefact becomes something the
  member can trust enough to mind losing (the rubric's own test). Cost: high if solved by sync (a privacy
  decision, not an engineering one); trivial for the honest version — say so once. **New**; adjacent to
  PC-11 but PC-11 is scoped to the reclaimed-time record, not to habits.
- **F8 · low · `plan:864` (`toggleMark` in the Clarity tab) vs PC-9's "callers" (gap-analysis §6) · Q7.**
  PC-9 puts the haptic in "`RedesignHabitsWrites.toggleTodayMark` callers", plural; the plan's Task 1 Step 5
  writes the Clarity-card caller with no haptic. The same act would acknowledge itself on one screen and not
  on the other. The amendment says task briefs are regenerated before dispatch, so this is a risk in the
  written plan rather than a settled defect. Cost: trivial.

## Proposed changes (new findings only)

- **S8-1 (F1) · eng, plan 8 Task 0.** Sort the chosen categories deterministically before the engine
  (`Array(selectedCategories).sorted { $0.rawValue < $1.rawValue }` at `QuizViewModel.swift:40`, or in the
  mapping so the shipped model is untouched), and pin it. Decide separately whether an over-selection needs
  a member-facing line — if it does, it is a **P-item** (new string), not an eng call.
- **S8-2 (F2) · FD.** Rule what FD-62's tenure counts and from which field, and rule the floor: the hero is
  absent (not "0") until the tally is ≥1, matching P-15 and Do-NOT #8. Rule whether FD-63's rest day must
  land in plan 8 rather than "the next" given that it is FD-62's release valve. Amends FD-62/FD-63 and P-18.
- **S8-3 (F3) · eng, plan 8 Task 1.** Either give the cue its own field, or pin that `CuratedHabit.library`
  carries `description: nil` for all 22 rows and that `addCurated`'s reactivation never rewrites
  `habitDescription`. Either way, correct the gap-analysis §3 A sentence that calls the field unused
  (dated correction, per the method).
- **S8-4 (F4) · FD, extends FD-57.** Decide whether the cue is a property of a habit (reachable from
  `habCustom`, the library add, and the habits row) or of the proposal screen only. P-16's cue list already
  covers the copy for either.
- **S8-5 (F5) · eng, plan 8 Task 0.** `.accessibilityLabel(label)` / `.accessibilityValue(marked ? … : …)` /
  `.accessibilityAddTraits(marked ? .isSelected : [])` on `HabitsHabitRow` and the Clarity card row, matching
  the shipped route's existing strings, and an `.animation(TitheAnimation.motion(…), value: marked)` at the
  spec's 200ms on `HabitsMarkCircle`. The a11y values are system-register strings, not member-facing copy;
  if the founder reads them as copy, they are a **P-item**.
- **S8-6 (F7) · FD.** Decide whether the habits record stays device-only and, if it does, whether the surface
  says so once (a **P-item**, in the register of the refusals already on the screen).

## Not verified

- **FD-62's own evidence gate.** The register requires checking NCT07220044 (streak vs tally, n = 7,004,
  results unposted) before the draw (`FOUNDER-OPEN-DECISIONS.md:73`). Not checked here; no network research
  was in scope for this pass.
- **The 200ms transition as rendered.** Read-only pass: no build, no simulator, no diff numbers. That a
  colour snaps rather than transitions is *inferred* from the absence of any `.animation(_:value:)` bound to
  `marked` and from `reload()` replacing `records`; it was not observed.
- **VoiceOver output.** That the marked state is unreadable is *inferred* from the absence of accessibility
  modifiers on the row and circle, not from a VoiceOver run.
- **`Set` iteration order (F1).** Swift's per-process hash seeding is documented behaviour, not measured
  here; that the dropped categories differ *between launches* is *inferred* from it. That three categories
  are dropped at all is verified from `HabitRecommendationEngine.swift:56`.
- **Whether the six approved changes land in plan 8 at all.** FD-63 and FD-64 are registered "plan 8 **or
  the next**" (`:74`, `:75`); the amendment repeats that hedge (`plan:267-268`). The "after plan 8" column
  scores them as landing; if they slip, Q1 (FD-64's reword is the IKEA lever) and Q3 (FD-63's rest day) are
  worse than scored.
- **The hold family.** `habHold`, `habHoldClear`, `habLifted` stay fixture-only after plan 8 by constraint 2
  (`plan:300-302`) pending FD-17 and FD-56; their Q5 and Q10 quality could not be scored as reachable code.
