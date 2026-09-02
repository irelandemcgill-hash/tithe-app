# Library copy fidelity — CuratedHabit.library vs node LIB (2026-09-02)

## What

`Tithe/Models/HabitCategory.swift`'s `CuratedHabit.library` (22 entries, 7
categories) predates the worthy-habits plan (last touched bd1e020, "Margot
UI/UX autoplan") and diverges from the design authority's brand-locked
library. Authority: newest design drop `scratchpad/design-drop-2026-08-31/
design_handoff_tithe_app/Tithe Habits.dc.html` `const LIB` (line 378), backed
by `WORTHY_HABITS.md` §5.07 ("Library copy is brand-written and must not be
edited by anyone but the brand... The full 22 are enumerated in
`Tithe Habits.dc.html` (`LIB`)"). Drops 2026-08-28 and 2026-08-30 exist and
are older; 2026-08-31 is the authority. Flagged by the Task 7 implementer in
the plan ledger ("FLAGGED: CuratedHabit.library copy diverges from the
authority's LIB list"); this plan executes that flag.

## Rules

- `id` fields are load-bearing: `WorthyHabit.curatedID` (SchemaV3.swift:27)
  persists them. NO id changes. Names re-attach to existing ids — semantic
  match where one exists (health-water → the water habit), positional
  otherwise. Array order within each category follows the node's LIB order so
  `libraryByCategory` (order-preserving `Dictionary(grouping:)`) renders the
  sheet in node order.
- `description` fields: the node LIB is label-only and §5.07's habAdd rows
  render label + pill only. The shipped descriptions ("Step outside and move
  your body", "4-7-8 or box breathing", …) are not brand copy — all
  descriptions go to `nil`. `habitDescription` is persisted but rendered
  nowhere (grep: only SchemaV3.swift init path); no UI or test depends on
  the old strings (grep of Tithe/ + TitheTests/: HabitCategory.swift only).

## old → new (name), array reordered to node order per category

Health & Movement:
- health-10min-walk: "Take a 10-minute walk" (unchanged)
- health-stretch: "Stretch for 5 minutes" → "Stretch for five minutes"
- health-breathe: "Do a breathing exercise" → "Take the stairs today"
- health-water: "Drink a full glass of water" → "Drink water before coffee"

Social & Connection:
- social-text-friend: "Text a friend you haven't talked to" (unchanged)
- social-call: "Call someone you care about" → "Call someone older than you"
- social-compliment: "Give someone a genuine compliment" → "Eat one meal with someone"

Learning & Growth:
- learn-read-10: "Read for 10 minutes" → "Read ten pages"
- learn-podcast: "Listen to a podcast episode" → "Learn one word in another language"
- learn-journal: "Write in a journal" → "Watch nothing. Read instead."

Life Admin:
- admin-tidy-10: "Tidy one area for 10 minutes" → "Clear one surface"
- admin-inbox: "Clear 5 emails" → "Answer the email you've been avoiding"
- admin-plan-tomorrow: "Write tomorrow's top 3 priorities" → "Make tomorrow's list"

Creative Expression (create-write moves first, node order):
- create-write: "Write something. Anything." (unchanged)
- create-sketch: "Sketch or doodle for 10 minutes" → "Take one photograph, on purpose"
- create-music: "Play or listen to music intentionally" → "Hum, play, or sing something"

Finances (finance-cancel moves second, node order):
- finance-review: "Review your spending today" → "Review one recurring expense"
- finance-cancel: "Cancel one unused subscription" → "Check your balance without flinching"
- finance-save: "Move a small amount to savings" → "Move a little to savings"

Spiritual & Reflective (spirit-silence moves first, node order):
- spirit-silence: "Sit in silence for 5 minutes" (unchanged)
- spirit-gratitude: "Write down 3 things you're grateful for" → "Write down one thing you're grateful for"
- spirit-meditate: "Meditate for 5 minutes" → "Step outside before your phone"

## The pins (TDD, RED first)

Appended to `TitheTests/HabitsQuizCopyTests.swift` (habits copy-pin home,
avoids pbxproj surgery), 3 tests:
1. `test_libraryMatchesNodeLIBVerbatim` — per-category ordered name arrays,
   verbatim against the node LIB. Mutant: any single-character copy edit or
   reorder in `CuratedHabit.library` dies here.
2. `test_libraryIDsAreStableForPersistedCuratedID` — the 22 ids, in order.
   Mutant: an id rename (orphaning persisted `curatedID` rows) dies here.
3. `test_libraryCarriesNoDescriptions` — all descriptions nil (node LIB is
   label-only). Mutant: reintroducing invented sub-copy dies here.

## Gate

Full `xcodebuild test`; `MIN_IOS_TESTS` 1373 → 1376 (+3) in its own
`chore(gate)` commit, message format per c336af8 lineage.
