# The schedule editor stops asking for terms it cannot honour (D-B2) — short plan

> **For agentic workers:** REQUIRED SUB-SKILL: `superpowers:subagent-driven-development`.
> Two tasks; Task 2 is founder-gated (see Founder decisions).

**Founder ruling, 2026-09-19, verbatim:** "D-B2 yes, drop Identity"
(`.planning/SPEC-DELTA-REGISTER-2026-08-11.md:767`, §T addendum 4). Item (1), in the register's
own words: "the schedule editor's Method picker and amount field are removed and nothing is shown
in their place (adopted sessions run on the member's standing terms, FD-119 / D-B1; the two
controls were never read)."

**Goal:** no surface states a price for a single scheduled block, because since FD-119 there is
no such price — a block is adopted as a session on the member's STANDING terms.

**Spec:** `.planning/FOUNDER-OPEN-DECISIONS.md:147` (row D-B2); register §T addendum 4
(`:767`); ledger ruling B-1/D-B1 in
`.superpowers/sdd/2026-09-18-scheduled-blocks-are-sessions/progress.md`.

**Freeze posture (§T, submission 2026-09-28):** this is a truth fix to a shipped screen ruled by
the founder, not a new ask. It deletes controls and deletes the strings that went with them. It
adds no member-facing string, no screen, no layout decision. Everything the audit found that
would need either is listed under *Carried, not settled*.

---

## Gap Audit

Flow audited end to end, per the standing rule: **editor open → edit → save → register →
adoption → Home**, plus the two other surfaces that state a per-block figure.

### 1. Gap Audit Checklist

| # | Flow step | What exists (cited) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| A1 | Editor open (new) | `ScheduleEditorView.swift:72-73` seeds `redirectMethod = "future"`, `redirectAmount = 10.0` | The screen opens already stating a $10 price for the block. Nothing will charge it. | blocks launch (D-B2 ruled) | Task 1 |
| A2 | Editor open (edit) | `prefillIfEditing()` `:334`, `:336` loads the stored pair through `clampPrefilledAmount` | Same false statement, now seeded from stored data | blocks launch | Task 1 |
| A3 | Edit | `redirectSection` `:235-271` — segmented Method picker `:238-242`, Amount field `:259` gated on `redirectMethod != "wellbeing"` `:247` | The member *chooses* terms per block. Choice implies effect; there is none. | blocks launch | Task 1 |
| A4 | Save | `:309-310` (edit) and `:319-320` (new) write both fields | Writes member-chosen values that no reader consumes | blocks launch | Task 1 |
| A5 | Register | `ScheduleService.register` mirrors both into App Group keys `:124-125`; removed at `:220-221` | **No reader exists.** `grep -rn "redirectAmount\|redirectMethod" --include="*.swift" .` returns writers, display sites, tests and one doc comment (`AppGroup.swift:365`) — no read of `tithe.schedule.{uuid}.redirectMethod/.redirectAmount` in the app or in any extension target | dead write, harmless | Task 1 (leave as is; see *Global Constraints*) |
| A6 | Adoption | `ScheduleService.ingest` `:258-289` reads `isEnabled`, the interval, `appSelectionData` and nothing else; the engine writes standing terms | none — this is the fact the ruling rests on, already pinned by `TitheTests/ScheduleAdoptionTests.swift:398-407` (`testIngestReadsNoPerBlockTerms`) | verified | — |
| A7 | Home, redesign arm | `HomeView.swift:296-297` (inside `#if REDESIGN_ENABLED`, opened `:178`) passes `$0.stake` into `RedesignHomeMapping.Upcoming`; the note composes `"%@ to %@ if it ends early"` (`RedesignHomeMapping.swift:368`, composed `:201-204`) | **A stored per-block dollar figure, rendered with an explicit early-exit claim, on the arm that ships.** Ending early costs the member's standing amount, not this one | blocks launch | Task 2 (founder-gated) |
| A8 | Home, shipped arm | `heroContent` startingSoon stake `HomeView.swift:1133`; `HomeUpcomingCard` stake `:1315` | Same falsehood, but both are reached only from the `#else` body at `:1015-1070`; with the flag on in Release they never mount | degrades (rollback only) | *Carried* |
| A9 | Starting-schedule reveal, shipped | `StartingScheduleFlowView.swift:440-442` `consequenceLabel` → `"$\(Int(block.redirectAmount))"` / `"a workout"`, drawn at `:380-384` | Reachable in Release: Profile → `SettingsView.swift:181` `StartingScheduleFlowView()` mounts with no `onDraft`, so the shipped reveal runs (`buildDraft` `:209-211` returns early only when `onDraft` is set). The figure is derived live from the member's standing amount at that moment, so it is true when drawn — a framing risk, not a false statement | degrades | *Founder decision FD-D-B2-b* |
| A10 | Starting-schedule reveal, redesign | `RedesignScheduleRowMapping.rows` builds label / day coverage / time range only (`RedesignScheduleRowMapping.swift:28-36`) | none — the redesign reveal states no price | verified | — |
| A11 | Error states | `showTimeError` `:184-190` is the editor's only validation, on the time pair; no amount validation exists to lose (the field clamped silently) | none new | verified | — |
| A12 | Branch recovery | Cancel `:136` discards; nothing to recover from a control that no longer exists | none new | verified | — |
| A13 | Empty state | After removal the REDIRECT section disappears entirely, not emptied — house rule "empty modules disappear" | none | verified | Task 1 |

### 2. The one multi-step flow that changes

Only one flow changes shape: what a schedule's terms are between save and adoption. No async
operation changes, so one sequence diagram covers it and no state machine is needed.

```mermaid
sequenceDiagram
    participant M as Member
    participant E as ScheduleEditorView
    participant DB as SchemaV4.FocusSchedule
    participant S as ScheduleService
    participant EN as session engine (standing terms)
    Note over M,EN: BEFORE — the member states a price the system never reads
    M->>E: picks Method "future", types $10
    E->>DB: redirectMethod="future", redirectAmount=10 (:309-310 / :319-320)
    DB->>S: register → App Group mirror (:124-125)
    Note over S: nothing ever reads it back
    S->>EN: ingest adopts the block (:273-283)
    EN-->>M: early exit costs STANDING $25
    Note over M,EN: AFTER — the member is asked for nothing that is not honoured
    M->>E: day, time, apps
    E->>DB: day / time / apps only; terms keep their stored (or default) values
    DB->>S: register unchanged
    S->>EN: ingest adopts the block (unchanged)
    EN-->>M: early exit costs STANDING $25, and no screen said otherwise
```

### 3. Component & state specification

No new screen and no new state. The specification is a deletion, stated precisely:

| Surface | Component | Before | After |
|---|---|---|---|
| Editor | section stack `:120-126` | `daySection`, `timeSection`, `appSection`, `redirectSection`, `saveButton` | `daySection`, `timeSection`, `appSection`, `saveButton` |
| Editor | "REDIRECT" `sectionGroup` `:236` (`TitheTypography.captionLarge`, `TitheColors.secondaryText`, `tracking(1.0)`) | present | absent — the header goes with its section; no placeholder, no spacer |
| Editor | Method `Picker` `:238-242` (`.segmented`) | 3 segments | absent |
| Editor | Amount `TextField` `:259` (`TitheTypography.bodySmall`, `.frame(width: 100)`) | conditional on `:247` | absent |
| Editor | remaining sections | DAY / TIME / APPS titles, spacing `TitheSpacing.xxl`, surface `TitheColors.surface`, radius `TitheRadius.md` | **unchanged, same order, same labels** |
| Redesign Home | upcoming cell note (`RedesignHomeContent.upcomingNote`) | "$25 to Your Future if it ends early" | empty string → cell draws its title alone (the mapping's own documented "empty means absent" rule, `RedesignHomeMapping.swift:149-151`) |

**VoiceOver order after removal** (top to bottom, unchanged relative order of what remains):
navigation title "Edit Schedule" / "New Schedule" → "Cancel" button → "DAY" header → "Day of
week" menu picker → "TIME" header → "Start" date picker → "End" date picker → (time error, when
shown) → "APPS" header → "Choose Apps, N selected" button → "Save Changes" / "Create Schedule"
button. Two elements leave the tree ("Method" segmented control, "Amount" text field) and one
header ("REDIRECT"); nothing is relabelled and nothing is reordered.

---

## Surfaces that state a per-schedule method or amount

| # | Surface | file:line | Arm | Reachable in Release with the flag ON | Verdict |
|---|---|---|---|---|---|
| S1 | Editor Method picker | `Tithe/Screens/Schedules/ScheduleEditorView.swift:238-242` | shipped file, **no flag** | **Yes** — two routes, both verified below | **Task 1: remove (ruled)** |
| S2 | Editor Amount field | `Tithe/Screens/Schedules/ScheduleEditorView.swift:247-268` | shipped file, **no flag** | **Yes** | **Task 1: remove (ruled)** |
| S3 | Redesign Home upcoming note | `Tithe/Screens/Home/HomeView.swift:296-297` → `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:201-204`, `:368` | REDESIGN | **Yes** | **Task 2: draw nothing (founder-gated)** |
| S4 | Shipped Home starting-soon hero stake | `Tithe/Screens/Home/HomeView.swift:1133` | SHIPPED (`#else`, `:1015-1070`) | No (rollback only) | Carried |
| S5 | Shipped Home upcoming card stake | `Tithe/Screens/Home/HomeView.swift:1315` | SHIPPED (`#else`) | No (rollback only) | Carried |
| S6 | Shipped starting-schedule reveal per-block label | `Tithe/Screens/Schedules/StartingScheduleFlowView.swift:380-384`, `:440-442` | shipped file, **no flag**, reached from `SettingsView.swift:181` | **Yes** | Founder decision FD-D-B2-b (recommend defer) |
| S7 | Redesign starting-schedule reveal | `RedesignScheduleRowMapping.swift:28-36` | REDESIGN | Yes | **States no price — nothing to do** |
| S8 | App Group mirror of the two fields | `Tithe/Services/ScheduleService.swift:124-125`, `:220-221` | no flag | Not member-visible | No reader exists; left alone |

**The editor's two Release routes** (the founder's premise, verified): (a) Profile tab →
`SettingsView.swift:159` → `ScheduleListView` → `ScheduleListView.swift:40`
`ScheduleEditorView(schedule:)`; (b) redesign Home starting-soon "View terms"
(`HomeView.swift:367`, inside the redesign arm) sets `showSchedule`, whose destination
`HomeView.swift:982-985` is `ScheduleMonthView()` — **unflagged** — → `ScheduleMonthView.swift:104`
`ScheduleDayView` → `ScheduleDayView.swift:65` `ScheduleEditorView`. `RedesignScheduleTab` itself
never presents the editor (`RedesignScheduleTab.swift:16-18`, pinned by
`RedesignTabsFlowPinTests.swift:72-79`) — but that pin covers the *tab*, not the two routes above.

---

## Findings the controller's brief did not have

1. **The editor's method value has never matched the one Home compares against.** The editor
   writes the lowercase case name — `"future"` / `"wellbeing"` / `"cause"`
   (`ScheduleEditorView.swift:108-116`, deliberately, `:93-98`) — while `HomeView.swift:767`
   tests `slot.redirectMethod == TitheMethod.future.rawValue`, and that raw value is
   **`"Your Future"`** (`Tithe/OnboardingState.swift:52-55`). So **no editor-written schedule has
   ever rendered a Home stake**. The Home figures at S3/S4/S5 come only from schedules written by
   the starting-schedule flow, which stores `state.selectedMethod?.rawValue`
   (`StartingScheduleBuilder.swift:121-122` ← `StartingScheduleFlowView.swift:190-200`). The two
   editor controls were inert twice over: nothing read them, and their vocabulary could not have
   matched the one reader if it had.
2. **The copy register carries no row for the editor's strings.** Grepping
   `.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv` for `Method`, `Amount`,
   `REDIRECT` and for `ScheduleEditor` in the location columns returns **no editor row**: the
   register is redesign-sourced and this shipped screen was never filed. The only rows in play are
   **row 340** and **row 472** (both the literal `Amount`, both belonging to the redesign
   *obligation/fulfill* screens — **not this editor, do not touch**) and **row 319**, the redesign
   upcoming note format, which Task 2 withdraws. There is therefore **no register row to withdraw
   for Task 1** — the strings leaving the editor were never in the register.
3. **Money path is clean.** None of the ten digest-pinned files
   (`TitheTests/MoneyPathDigestPinTests.swift:21-34`) nor `SessionService.swift` appears in the
   repo-wide `redirectMethod|redirectAmount` grep. No STOP condition.

---

## Global Constraints

- **Never edit:** the ten digest-pinned money-path files
  (`TitheTests/MoneyPathDigestPinTests.swift:21-34`), `Tithe/Services/SessionService.swift`,
  `Tithe/Models/SessionPhase.swift`, `Tithe/Services/ShieldEnforcementService.swift`,
  `Tithe/Models/Schema*.swift`, `Tithe/Models/TitheMigrationPlan.swift`.
- **Schema stays.** `SchemaV4.FocusSchedule.redirectMethod` / `.redirectAmount`
  (`Tithe/Models/SchemaV4.swift:176-177`, defaults `:187-188`) are **not** touched, and no
  migration is written. What the editor writes after the controls go:
  - **an edited schedule** — nothing. Deleting `:309-310` leaves the stored pair exactly as it
    was, which is the whole point of "load is not consent" one last time.
  - **a new schedule** — the model's own defaults, `redirectMethod = nil` and
    `redirectAmount = 0` (`SchemaV4.swift:187-188`), because deleting `:319-320` leaves
    `SchemaV4.FocusSchedule.init` untouched. Verified those defaults surface as nothing, not
    "$0": `HomeView.swift:766-768` requires `redirectMethod == "Your Future"` **and**
    `redirectAmount > 0` — nil fails both; `StartingScheduleFlowView.consequenceLabel` reads
    draft `StartingScheduleBlock`s, never a stored schedule; `RedesignScheduleTab.input(from:)`
    (`:177-187`) carries no terms at all.
- **The App Group mirror stays** (`ScheduleService.swift:124-125`, `:220-221`): a dead write with
  no reader, inside a service this plan has no ruling to touch. Removing it is a separate,
  unruled change. Listed under *Carried*.
- **No flag site is added or removed** (32 total: 8 / 21 / 3). Task 1 touches a file with no flag.
  Task 2's edit at `HomeView.swift:296-297` is **inside the existing redesign arm** opened at
  `:178` and closed at `:376`; it introduces no `#if` and no `#else`.
- **No new member-facing string.** Every change deletes or nils out an existing one.
- Lane simulator `21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData
  `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3`,
  `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.
- Floor in `scripts/ship-check.sh:84` is **2548 today**; other work is in flight and may move it,
  so the floor change is **measured, with arithmetic** at the moment of the commit (Task 1 Step 6).
- Commits end `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`. Never push, reset,
  stash, clean, or `checkout --`.
- Captures are labelled: simulator / configuration / text size / real or seeded data.

---

### Task 1: the editor stops asking (D-B2, ruled)

**Files:** Modify `Tithe/Screens/Schedules/ScheduleEditorView.swift`,
`TitheTests/ScheduleAdoptionTests.swift`, `TitheTests/OnboardingStoreTests.swift`,
`TitheTests/RedirectOrderTests.swift`, `scripts/ship-check.sh` (comment only, then the floor),
`.planning/FOUNDER-OPEN-DECISIONS.md`, `/TITHE.md`.

- [ ] **Step 1: the failing pin first.** In `TitheTests/ScheduleAdoptionTests.swift`, directly
  after `testIngestReadsNoPerBlockTerms` (`:398-407`), add its sibling. It uses that file's own
  `Self.code` helper (`:412`), which strips `//` comments — so the doc comments left behind in the
  editor cannot satisfy it:

```swift
    /// D-B2, ruled 2026-09-19 (founder: "D-B2 yes"; register §T addendum 4). The editor is the
    /// only schedule editor, and it no longer asks for terms it cannot honour: a block is adopted
    /// on the member's STANDING method and amount (`testIngestReadsNoPerBlockTerms` above), so a
    /// per-block Method picker or amount field is a price statement the system never charges.
    /// Source-scanned because the controls were `private var`s on a `View`, unreachable from here.
    /// *** NAMED MUTANT (db2-editor-terms-return) — restore the picker, the amount field, or
    /// either save assignment: dies here. ***
    func testTheScheduleEditorWritesNoPerBlockTerms() throws {
        let source = try Self.code("Tithe/Screens/Schedules/ScheduleEditorView.swift")
        XCTAssertFalse(source.contains("redirectMethod"),
                       "the editor states no per-block method: adoption uses the standing one")
        XCTAssertFalse(source.contains("redirectAmount"),
                       "the editor states no per-block amount: early exit costs the standing one")
        XCTAssertFalse(source.contains("REDIRECT"),
                       "the section goes with its controls — empty modules disappear, they are not emptied")
    }
```

- [ ] **Step 2: run it red.**

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,id=21BBED78-8619-4DEC-863D-BC0822AC0764' \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3 \
  -only-testing:TitheTests/ScheduleAdoptionTests/testTheScheduleEditorWritesNoPerBlockTerms
```

  Record the three failures.

- [ ] **Step 3: delete from the editor.** In `Tithe/Screens/Schedules/ScheduleEditorView.swift`:
  - the whole clamp preamble and its three helpers, `:6-61` (`clampPrefilledAmount`,
    `clampTypedAmount`, `amountAfterTypedEdit`) — dead once the field is gone;
  - `@State private var redirectMethod` `:72` and `@State private var redirectAmount` `:73`;
  - the `redirectOptions` table and its doc comment `:81-116`;
  - `redirectSection` from the section stack — `:124` — leaving

```swift
            VStack(spacing: TitheSpacing.xxl) {
                daySection
                timeSection
                appSection
                saveButton
            }
```

  - the `typedAmount` binding `:222-233` and `redirectSection` `:235-271` entire, together with
    the `// MARK: - Redirect Section` heading `:220`;
  - the two save assignments `:309-310` and `:319-320`;
  - the two prefill lines `:334` and `:335-336` (the comment "Cap only — see clampPrefilledAmount"
    goes with them).

  Then add, immediately above `private func save()`, the one comment that keeps the fact findable:

```swift
    // D-B2, ruled 2026-09-19 (founder: "D-B2 yes"; register §T addendum 4). This editor sets a
    // block's DAY, TIME and APPS and nothing else. It used to carry a Method picker and an amount
    // field; since FD-119 a scheduled block is adopted as a real session on the member's STANDING
    // terms (`ScheduleService.ingest`, which reads neither), so those controls stated a per-block
    // price that nothing charged — and their lowercase vocabulary never even matched the one
    // reader (`HomeView` compares against `TitheMethod.future.rawValue`, "Your Future").
    // `SchemaV4.FocusSchedule` keeps both stored fields: an edited row's values are left exactly
    // as the member last set them, and a new row gets the model's own nil/0 defaults, which every
    // display site already reads as "no stake".
```

- [ ] **Step 4: retire the tests whose subject is gone.** Deleting them is the honest move — a
  test kept alive for a deleted helper is the helper's last caller.
  - `TitheTests/OnboardingStoreTests.swift`: delete
    `test_scheduleEditor_typedAmount_admitsTwoHundred_raisesNineToFloor` (`:125-148`, with its doc
    comment), `test_scheduleEditor_prefill_preservesStoredFiveAndZero_clampsCapOnly` (`:150-182`),
    `test_scheduleEditor_typedEdit_isIdempotent_soAFieldRewriteIsNotConsent` (`:184-196`).
    **Nothing else in that file moves** — the `TitheAmountPolicy` and store round-trip tests below
    them still pin the policy itself, which is untouched and still used by the redesign amount
    screens.
  - `TitheTests/RedirectOrderTests.swift`: delete
    `testScheduleEditorRedirectPickerDerivesItsLabelsFromTheFounderBank` (`:101-105`) and
    `testScheduleEditorPickerTagsStayThePersistedCaseNames` (`:117-122`), with their doc comments.
    `testTitheMethodDeclarationOrderIsTheRuling` and the redesign card-order tests **stay**: the
    Future → Fitness → Philanthropy ruling is pinned there and is not this plan's to weaken.
    `CopyBank.Redesign.Onboarding.redirectLabel(for:)` keeps live callers
    (`SessionSetupView.swift:146`, `SettingsView.swift:562`) and is not orphaned.
  - Net: **−5 tests, +1 pin = −4**.

- [ ] **Step 5: the ship-check sweep entry — amended, not removed.** `scripts/ship-check.sh:148-170`
  ("Amount clamp literals") greps `^[^/]*min\(max\(` across
  `Tithe/Screens/Schedules/ScheduleEditorView.swift`, `Tithe/Screens/Redesign/*.swift` and
  `Tithe/Screens/Redesign/Integration/*.swift`. **What it guarded:** the editor's clamps were
  unit-tested only through named helpers, so a literal written back *inline in the view body*
  would bypass them and go uncaught (F2a review, Minor 7) — plus, since redesign Part 2 plan 2, the
  same hole on the redesign amount screens (G4). **Why it no longer applies to this file:** after
  Step 3 the editor has no amount at all, so it has no clamp to bypass; its half of the guard has
  no subject.
  **The file stays in the sweep.** Removing it would trade a free tripwire for nothing: the grep
  over a file with no amount costs one `grep` and still fails loudly the day an amount field comes
  back inline. Change only the comment, so the gate never carries a stale reason:

```sh
# Amount-clamp literal guard (F2a review, Minor 7). A literal written back
# INLINE in a view body would bypass the policy helpers and go uncaught.
#
# `ScheduleEditorView.swift` NO LONGER CARRIES AN AMOUNT (D-B2, ruled
# 2026-09-19: the Method picker and amount field were removed because a
# scheduled block is adopted on the member's standing terms). Its F2a clamps
# and their tests went with them. The path stays in this sweep deliberately,
# now as a RE-INTRODUCTION tripwire: if an amount ever returns to the schedule
# editor with an inline literal, this fails before it ships.
#
# `^[^/]*` skips comment lines, which quote the retired literal deliberately.
```

  Everything below `note "Amount clamp literals"` is unchanged.

- [ ] **Step 6: green, then the floor, measured.** Run the full suite once on the lane simulator
  and read the executed count from the report:

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,id=21BBED78-8619-4DEC-863D-BC0822AC0764' \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3 2>&1 | tail -40
```

  Expected: the lane's current total **−4**. Then Debug **and** Release builds of the `Tithe`
  scheme for the simulator, and `scripts/ship-check.sh`.
  The floor at `scripts/ship-check.sh:84` is `MIN_IOS_TESTS=2548` as of this writing. Bump it to
  the **measured** new total with the arithmetic written into the commit message —
  `2548 − 4 = 2544`, adjusted if another lane moved the floor first, in which case the arithmetic
  is `<floor at HEAD> − 4`. Per the file's own rule (`:50-84`) a floor may drop **only** in the
  commit that deletes the tests, saying why: "D-B2 removed the editor's amount field, so its three
  clamp helpers and their five pins have no subject; one source pin replaces them."
  The mutant `db2-editor-terms-return` is killed by `testTheScheduleEditorWritesNoPerBlockTerms`.

- [ ] **Step 7: captures.** Lane simulator, **Debug**, seeded data (`-titheSeedTab sched…` or a
  schedule created by hand — say which in the label), before **and** after, at **default text
  size** and at the app's ceiling **`.accessibility1`** (`TitheApp.swift:1221` renders
  `accessibility-extra-large` and above at `.accessibility1`): the editor sheet in **edit** mode
  and in **new** mode. Four after-shots minimum. Open each and describe it: DAY / TIME / APPS /
  save button, no gap where REDIRECT was, nothing clipped at the ceiling. A passing build and a
  passing lint are not a capture.

- [ ] **Step 8: registers and the truth document.**
  - `.planning/FOUNDER-OPEN-DECISIONS.md:147`: prefix the D-B2 clause `RULED 2026-09-19 ("D-B2
    yes") — CLOSED by <commit>`, keeping the original wording; D-B3, D-B4 and D-S4 in that same
    row stay **OPEN, untouched**.
  - `/TITHE.md`: the scheduled-blocks section gains a dated line — the schedule editor sets day,
    time and apps only; a block runs on the member's standing terms — with the new `file:line`.
  - **Copy register: no Task 1 row.** The editor's strings were never filed (see *Findings* 2).
    Do not invent rows, and do not touch rows 340 / 472 ("Amount", the redesign fulfill screens).
- [ ] **Step 9: commit** `fix(schedule): the editor asks for day, time and apps only — the per-block Method and amount go (D-B2)`.

---

### Task 2 — FOUNDER-GATED: the redesign Home upcoming cell stops quoting a per-block price

> **Do not execute this task until FD-D-B2-a is answered.** Task 1 does not depend on it.

**Files:** Modify `Tithe/Screens/Home/HomeView.swift` (**redesign arm only**),
`TitheTests/RedesignHomeMappingTests.swift`,
`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`.

- [ ] **Step 1: the pin.** In `TitheTests/RedesignHomeMappingTests.swift`:

```swift
    /// FD-D-B2-a. The note read "$25 to Your Future if it ends early" from the SLOT'S OWN stored
    /// amount (`HomeView.swift:296-297` → `HomeScheduleSlot.redirectAmount`). Since FD-119 ending
    /// an adopted block early costs the member's STANDING amount, so the cell was naming a figure
    /// the early exit does not charge. The mapping keeps its "empty means absent" rule: with no
    /// amount the cell draws its title alone.
    /// *** NAMED MUTANT (db2-upcoming-note-returns) — pass an amount and a path again: dies here. ***
    func test_theUpcomingCellQuotesNoPerBlockPrice() throws {
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let s = RedesignHomeMapping.Sources(
            upcoming: .init(start: start, end: start.addingTimeInterval(3_600), amount: nil, pathName: nil)
        )
        XCTAssertEqual(RedesignHomeMapping.content(s).upcomingNote, "",
                       "no amount, no path, no note — the cell draws its title alone")

        let source = try Self.code("Tithe/Screens/Home/HomeView.swift")
        XCTAssertFalse(source.contains("amount: $0.stake"),
                       "the redesign arm passes no slot stake into the upcoming cell")
    }
```

  (Use that file's existing source-reading helper; if it has none, copy `ScheduleAdoptionTests`'
  `code(_:)` locally, as that file itself did and documents at `:409-411`.)
- [ ] **Step 2: red.** Run `-only-testing:TitheTests/RedesignHomeMappingTests`.
- [ ] **Step 3: implement — one call site, redesign arm.** `Tithe/Screens/Home/HomeView.swift`,
  inside `redesignLiveSurface` (**the `#if REDESIGN_ENABLED` arm opened at `:178`; the shipped
  `#else` body is not touched**), `:294-298` becomes:

```swift
            // FD-D-B2-a (D-B2's sibling, ruled 2026-09-19). The cell states WHEN, never what it
            // costs: the slot's stored `redirectAmount` is not what ending the adopted session
            // charges — the member's standing amount is (FD-119; `ScheduleService.ingest` reads
            // no per-block terms). With no amount and no path the mapping's note is absent and
            // the cell draws its title alone.
            upcoming: upcoming.map {
                RedesignHomeMapping.Upcoming(start: $0.start, end: $0.end, amount: nil, pathName: nil)
            }
```

  Nothing else changes: `Upcoming.amount` / `.pathName` and `Copy.upcomingNoteFormat` stay in the
  mapping (removing them reaches into `RedesignHomeContent` and the screen, which is a wider
  change than a freeze week wants). The pin above is what keeps them unused.
- [ ] **Step 4: green**, mutant `db2-upcoming-note-returns` killed. Debug and Release builds;
  full suite expected **+1** against Task 1's total.
- [ ] **Step 5: capture.** Lane simulator, Debug, seeded upcoming session, before/after at default
  text size **and** at `.accessibility1`: redesign Home with the upcoming cell. Confirm the cell
  shows the title line with no note and no residual gap.
- [ ] **Step 6: copy register.** Edit with Python `csv`, `lineterminator='\n'`, and confirm with
  `git diff --stat` that only the intended row changes. **Row 319**
  (`%@ to %@ if it ends early`, `RedesignHomeMapping.Copy.upcomingNoteFormat`, status `final`):
  status → `withdrawn`, note gains
  `withdrawn 2026-09-19 under FD-D-B2-a (founder ruling quoted): the note named the slot's stored
  amount, which is not what ending the adopted session costs (FD-119 / D-B2, register §T addendum
  4); the cell now draws its title alone.` Rows 340 and 472 are **not** touched.
- [ ] **Step 7: commit** `fix(home): the redesign upcoming cell states when, not a per-block price (FD-D-B2-a)`.

---

## Founder decisions

**FD-D-B2-a — the redesign Home upcoming cell's note. BLOCKS TASK 2 ONLY.**
`HomeView.swift:296-297` feeds the slot's stored `redirectAmount` into a cell that renders
"$25 to Your Future **if it ends early**" (`RedesignHomeMapping.swift:368`). Since FD-119, ending
that block early costs the member's standing amount, so the sentence names a figure the exit does
not charge. It is a `final` register string (row 319), and withdrawing a `final` string is a
founder decision — as P-48 was.
*Recommendation: yes — pass no amount and no path, so the note is absent and the cell draws its
title alone. No new string, no layout decision; the mapping already treats empty as absent. It is
the same falsehood D-B2 just removed from the editor, on the arm that ships.*
Task 1 is independent and proceeds either way.

**FD-D-B2-b — the shipped starting-schedule reveal's per-block figure. BLOCKS NOTHING.**
`StartingScheduleFlowView.swift:440-442` draws "$25" or "a workout" beside each drafted block, and
that flow is reachable in Release from Profile (`SettingsView.swift:181`), because only the
redesign onboarding route sets `onDraft` and skips the shipped reveal.
*Recommendation: defer past submission. Unlike the two above, this figure is derived live from the
member's standing amount at the moment it is drawn (`buildDraft` `:194-196` →
`StartingScheduleBuilder.swift:121-122`), so it is true when the member reads it; nothing stale is
shown. It is a framing risk — a per-block figure implying a per-block price — not a false
statement, and cutting it in freeze week touches a shipped onboarding surface for no truth gain.*

---

## Carried, not settled

- **S4 / S5** — the shipped `#else` Home arm still states a per-block stake
  (`HomeView.swift:1133`, `:1315`). Unreachable once the flag is on in Release; it becomes live
  again only on a rollback. Owner: whoever retires the `#else` arm after launch.
- **The App Group mirror** (`ScheduleService.swift:124-125`, `:220-221`) writes two keys nothing
  reads. Harmless, in an unruled service; delete it in the post-launch schedule cleanup.
- **`SchemaV4.FocusSchedule.redirectMethod` / `.redirectAmount`** now have no writer in the editor
  and no reader anywhere except display sites this plan silences. Removing the fields is a schema
  migration and is explicitly out of scope, now and in freeze.
- **`RedesignHomeMapping.Upcoming.amount` / `.pathName` and `Copy.upcomingNoteFormat`** become
  unused if Task 2 runs; the pin holds them unused. Tidy after launch.
- **FD-45** (no add-schedule affordance under the redesign flag,
  `RedesignScheduleTab.swift:17-18`) remains open and untouched here.
- **D-B3, D-B4, D-S4** (`FOUNDER-OPEN-DECISIONS.md:147`) stay open; this plan closes only D-B2.
