# The shield line stops promising an exit (P-48) — short plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development. One task.

**Founder ruling, 2026-09-19, verbatim:** "P-48 yes, run Task 2 when the gates pass" (FD-121(a)).
P-48 as proposed to the founder the same day: end time known → **"Until 2:00 PM."**; end time unknown
→ **no second line; the title "Reclaiming" stands alone.**

**Goal:** the OS shield's no-live-session line states only what is true in every case: when it lifts.

**Spec:** `FOUNDER-OPEN-DECISIONS.md` FD-121(a), P-48; register §T (freeze: this is a truth fix to a
`final` string, ruled by the founder, not a new ask).

## Gap Audit (scoped to this one line)

| # | Gap | Evidence | Decision |
|---|---|---|---|
| G1 | The line promises a free exit that now costs the member's Tithe | P-45 "Open Tithe to end early." (`Tithe/ShieldCopy.swift:93`); since FD-119 opening Tithe adopts the block as a session on standing terms (`Tithe/Services/ScheduleService.swift:280-287`) | cut the sentence (P-48) |
| G2 | Under 15 minutes left, opening Tithe ends nothing | `ScheduleAdoption.minimumAdoptableMinutes = 15` (`Tithe/Models/ScheduleAdoption.swift:22`) | same cut covers it |
| G3 | With no end time there is nothing true left to say | calendar owners have no interval in the App Group (`ShieldCopy.swift:88-91` doc comment) | no subtitle; `ShieldConfiguration.subtitle` is optional |
| G4 | Error / recovery states | none new: the line is read-only text on an OS surface; the fitness lock and live-session copy are untouched (R-SH12) | unchanged, pinned |

State matrix (who sees what, after this plan):

| Shield owner | Live session | Title | Subtitle |
|---|---|---|---|
| schedule, end known | no | Reclaiming | Until 2:00 PM. |
| schedule/calendar, end unknown | no | Reclaiming | *(none)* |
| anything | yes | unchanged | unchanged |
| fitness earn-back lock | flag false by design | unchanged | unchanged |

No async or multi-step flow changes, so no sequence diagram applies.

## Global Constraints

- Never edit: the ten digest-pinned money-path files, `SessionService.swift`, `SessionPhase.swift`,
  `ShieldEnforcementService.swift`, `Schema*.swift`, `TitheMigrationPlan.swift`.
- The ONLY member-facing change is the P-48 text above. No other string moves.
- `Tithe/ShieldCopy.swift` compiles into the app AND `ShieldConfigExtension`: build both.
- Runs in an isolated worktree on simulator iPhone 17 Pro `E8ABAB3C-B453-4E75-99E2-B8084043B39E`,
  DerivedData `~/Library/Developer/Xcode/DerivedData/tithe-proposals` (the lane simulator is busy).
- Commits end `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`; never push, reset, stash,
  clean, `checkout --`.

### Task 1: the line, its pins, its register rows

**Files:** Modify `Tithe/ShieldCopy.swift`, `ShieldConfigExtension/ShieldConfigurationProvider.swift`,
`TitheTests/ShieldCopyTests.swift`, `.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`,
`.planning/FOUNDER-OPEN-DECISIONS.md`.

- [ ] **Step 1: failing tests.** In `TitheTests/ShieldCopyTests.swift`, change the P-45 assertions
  (`:229-230`, `:255`, `:275`) to the P-48 truth, and add the promise pin:

```swift
    /// P-48, FINAL 2026-09-19 (founder: "P-48 yes"). The line says when the shield lifts and nothing
    /// else: since FD-119 "end early" costs the member's Tithe, and under fifteen minutes it does
    /// not exist, so no sentence naming Tithe as the way out is true in every case.
    /// *** NAMED MUTANT (p48-promise-returns) — restore the "Open Tithe to end early." tail: dies here. ***
    func test_theForeignLineNamesOnlyWhenItLifts() {
        XCTAssertEqual(ShieldCopy.foreignSubtitle(endsAt: "2:00 PM"), "Until 2:00 PM.")
        XCTAssertNil(ShieldCopy.foreignSubtitle(endsAt: nil), "with no end to name there is nothing true to add; the title stands alone")
    }

    /// *** NAMED MUTANT (p48-tithe-named) — any foreign line that mentions Tithe or ending: dies here. ***
    func test_noForeignLinePromisesAnExit() {
        for endsAt in ["2:00 PM", "14:00", nil] as [String?] {
            let line = ShieldCopy.foreignSubtitle(endsAt: endsAt) ?? ""
            XCTAssertFalse(line.localizedCaseInsensitiveContains("open tithe"), line)
            XCTAssertFalse(line.localizedCaseInsensitiveContains("end early"), line)
        }
    }
```

  The old test at `:227-231` is REPLACED by the first function above (same slot, its `s4-no-way-out`
  mutant retires with it: say so in the test's comment). The locale test at `:275` becomes
  `"Until 2:00\u{202F}PM."`; the composed-subtitle test at `:255` becomes `"Until 2:00 PM."`.
- [ ] **Step 2: run `ShieldCopyTests`: red** (compile error on `XCTAssertNil` of a `String` counts only
  with the compiler's message recorded; then the value failures after Step 3a).
- [ ] **Step 3: implement.** `Tithe/ShieldCopy.swift`:

```swift
    /// P-48, FINAL 2026-09-19 (supersedes P-45's second sentence). When it lifts, and nothing else.
    ///
    /// P-45 ended "Open Tithe to end early." That stopped being true the day a scheduled block
    /// became a session (FD-119): opening Tithe adopts the block on the member's standing terms, so
    /// ending early costs their Tithe; with under fifteen minutes left it adopts nothing at all
    /// (`ScheduleAdoption.minimumAdoptableMinutes`). The one statement true in every case is the end.
    ///
    /// - Parameter endsAt: the owning block's end in the member's own clock, or nil when there is no
    ///   end to name (a calendar owner, or a schedule registered before the interval keys existed).
    /// - Returns: nil when there is nothing true to add; the shield then shows its title alone.
    static func foreignSubtitle(endsAt: String?) -> String? {
        endsAt.map { "Until \($0)." }
    }
```

  `ShieldCopy.subtitle(...)` (`:180-190` region): its return type becomes `String?`; the foreign arm
  returns `foreignSubtitle(endsAt:)` as is; every other arm returns what it returned before, wrapped
  implicitly. `grep -rn "ShieldCopy.subtitle(" Tithe ShieldConfigExtension TitheTests` and fix each
  caller: the provider becomes

```swift
            subtitle: subtitleText.map { ShieldConfiguration.Label(text: $0, color: Self.ink70) },
```

  and its block comment's "names Tithe as the way out" becomes "says when it lifts (P-48)". Tests that
  compare `ShieldCopy.subtitle(...)` to a `String` keep compiling (`XCTAssertEqual` of `String?` to a
  literal); any that need unwrapping get `XCTUnwrap`.
- [ ] **Step 4: green** (`ShieldCopyTests`, `ShieldWayOutTests`); mutants `p48-promise-returns`,
  `p48-tithe-named`, each killed by its named assertion. Build the app scheme (it embeds the shield
  extension) in Debug AND Release configuration for the simulator. Full suite once: expected the
  lane's current total **+1** (two tests added, one replaced).
- [ ] **Step 5: registers.** Copy register (Python `csv`, `lineterminator='\n'`, confirm with
  `git diff --stat` that only intended rows change): row 910's string becomes `Until 2:00 PM.`, its
  location re-grepped, its note gains `P-48 FINAL 2026-09-19 by founder ("P-48 yes"); supersedes P-45's
  second sentence (FD-121(a))`; row 911 (`Open Tithe to end early.`) status `withdrawn` with the same
  note. `FOUNDER-OPEN-DECISIONS.md`: new row **P-48** FINAL with the founder's words; P-45 prefixed
  `SUPERSEDED IN PART 2026-09-19 by P-48`, old text kept; FD-121 item (a) prefixed `CLOSED 2026-09-19`
  with the commit. `/TITHE.md`: the scheduled-blocks section's sentence on the OS shield copy rule is
  corrected, dated, with the new `file:line`.
- [ ] **Step 6: commit** `fix(shield): the no-session line says when it lifts and nothing else (P-48, FD-121(a))`.
