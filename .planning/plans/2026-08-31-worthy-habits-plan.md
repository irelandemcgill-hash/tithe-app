# Worthy Habits — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development.
> Steps use checkbox (`- [ ]`) syntax.

**Goal:** All 22 HABITS nodes of the coverage matrix flipped to DESIGN-BUILT — the
values quiz, the register (view/add/custom + every state), and habits-in-the-terms
(gated) — pixel-faithful to `WORTHY_HABITS.md` and the served `.dc.html` prototypes,
under the two-goal operating model, inside the HABITS/TABS-SURFACES hard file border.

**Architecture:** `HabitsService` becomes the single value-type read/write surface
over the existing `SchemaV3.WorthyHabit`/`HabitCompletion`/`HabitQuizResponse`
SwiftData models — every screen and the (gated) session-engine hook reads/writes
`HabitRecord`/`HabitCompletionRecord`/`HabitsBindingState` structs, never a live
`@Model` reference, so the binding hook can check "any unmarked?" from `SessionService`
without holding a `ModelContext`. Espresso/paper grounds extend the existing token
system (`TitheDark` for the fixed-dark rungs it is missing; a new adaptive
`TitheColors.Habits` namespace, built with the same `UIColor{traits}` idiom already
used for `TitheColors.background`, for the paper/espresso pair — see Task 1 for why
`TitheDark` alone does not fit). The habits-hold mechanism (Phase 2, gated) reuses
the **exact shipped pattern** `CalendarService.registeredIntervalEnd` /
`ShieldIntervalArbitration` already use for D19's padded calendar intervals: pad the
`DeviceActivitySchedule`'s `intervalEnd` past the visible session clock; the extension
tears the shield down unconditionally at the padded edge even if the app is dead; the
app clears early the moment every habit is marked. No new arbitration rule is needed —
it is the same named store, the same ownership key, the same idempotent
`clearAllSettings()`.

**Spec:** `.planning/specs/2026-08-31-worthy-habits-design.md` (founder-approved
2026-08-31 under register §K) — binding, incl. R-H1 (§2), the custom-habit isolation
constraints (§3), the sessionBinding naming guard (§4), and the hard file border (§8).
Design authority: `scratchpad/design-drop-2026-08-31/design_handoff_tithe_app/
WORTHY_HABITS.md` + `Tithe Habits.dc.html` + `Flow - Worthy Habits.dc.html`
(READ-ONLY, node CSS transcribed exactly). Shield-hold mechanism recon:
`scratchpad/shield-hold-ceiling-recon.md`. Coverage tracking:
`.planning/DESIGN-COVERAGE-MATRIX-2026-08-31.md` — update at the gate.

## Global Constraints

- **Attestation-only invariant (pin, binding):** `HabitsService` contains zero
  verification, measurement, or scoring logic — no HealthKit call, no network
  verification call, no streak computation anywhere in the type. Pinned by
  `HabitsServiceTests.test_noVerificationAPISurface` — a source-scan test asserting
  `Tithe/Services/HabitsService.swift` contains none of `HKHealthStore`, `streak`,
  `verify`, `score` (case-insensitive) as identifiers. Mutant: reintroduce any → pin
  dies.
- **Custom-text isolation pin (§3, binding):** a source-scan test
  (`HabitsIsolationTests.test_customHabitFieldNeverLeavesAuthorSurface`) asserts the
  `WorthyHabit` field carrying custom text (`name`, when `isCustom == true`) is never
  read in `Tithe/Services/CommunityService.swift`, `Tithe/Services/
  CommunityFeedService.swift`, `Tithe/Services/ConsequenceTelemetry.swift`, or any v1
  support-export path. Currently trivially true (verified 2026-08-31: zero matches in
  any of those files) — the pin exists so it STAYS true. Lands with Task 8 (habCustom)
  and is re-run at every later task touching those files.
- **Judgment-vocabulary ban pin (§4/§6, binding):** a copy source-scan test asserts
  none of "incomplete", "failed", "you still owe", "requirement", "locked out", "you
  must" appear in any Habits-owned CopyBank enum or `hab*`/`clarHabits*`/
  `homeActiveBound` view file. Lands with Task 8 (first user-facing copy) and is
  re-run through Task 20.
- **sessionBinding naming guard (§4, binding):** every architectural name (service,
  model, enum case, method) uses `sessionBinding`/`habitsBound`/`bindingHold` —
  never `terms` as an identifier. User-facing strings that must say "terms" (there are
  several — the spec's own copy uses the word throughout, e.g. "Put your habits in
  the terms.") are ordinary `CopyBank` string literals, each a one-string swap when
  the product noun is decided (K.11) — no code-level renaming later. A source-scan
  test asserts zero occurrences of `Terms` in any new Swift TYPE/CASE/METHOD name
  introduced by this plan (regex against declaration sites, not string literals).
- **"window" is banned vocabulary globally (K.3).** Never introduce a new instance in
  any Habits string. None of the locked WORTHY_HABITS.md copy uses it — hold the line.
- **Brand voice / design system rules** (`/Users/irelandmcgill/Tithe/CLAUDE.md`):
  `TitheColors.*`/`TitheTypography.*` tokens only, no `Color(hex:)` outside the design
  system file, no bold/semibold (italic only), lowercase quiet headers where the comp
  draws them lowercase, no em dash, no exclamation points, no emoji, dissolve-only
  transitions (~400ms ease-in-out), no loading spinners, no confetti/celebration
  motion — binding, doubly so for habLifted (§6: "the gain is the hero... never the
  trophy").
- **xcresulttool floors:** `MIN_IOS_TESTS` currently **1321** in `scripts/ship-check.sh`
  — **re-read it yourself at floor-bump time**, never trust this number; another lane
  may have moved it. Bump by exactly this plan's added-test delta in a `chore(gate)`
  commit, authoritative counts via `xcresulttool` with `-resultBundlePath` pinned.
- **Named mutants** on every pin (stated per task). **feat-before-chore sequencing**:
  floor bump and matrix update land last, in their own `chore` commits.
- **Tokens only** — every new color/space/radius value from WORTHY_HABITS.md §4
  becomes a named token (Task 1) before any screen consumes a literal hex or magic
  number.
- **TestFlight embargo in force** (register, 2026-08-31) — merges are plumbing;
  nothing distributes until the full coverage matrix reads DESIGN-BUILT.
- **Test command:** `xcodebuild test -project Tithe.xcodeproj -scheme Tithe
  -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:TitheTests/
  <Class> -quiet`. pbxproj: full 4-entry pattern (PBXBuildFile / PBXFileReference /
  PBXGroup / PBXSourcesBuildPhase or PBXResourcesBuildPhase) per new file. Never
  `git checkout --` / `reset --hard` / `clean`.
- **Hard border with TABS-SURFACES (§8, binding):** HABITS owns
  `SettingsView.swift`'s `habitsSection` (960-976) ONLY — no other line of
  `SettingsView.swift`; `Tithe/Screens/Habits/*`; `Tithe/Screens/Quiz/*`;
  `Tithe/Services/HabitsService.swift`; `Tithe/Models/HabitCategory.swift`; the
  Habits-owned CONTENT inside `DashboardHabitCard.swift` (already a Habits-owned
  file — its mount point `AuditHistoryView.swift:194` is NOT touched). TABS owns
  everything else, INCLUDING `Tithe/Screens/Home/HomeView.swift` and
  `HomeComponents.swift` — the homeActiveBound third cell is staged as a **Ruling
  proposal**, never merged directly into those files (Task 16). Any other
  shared-file need routes through the controller as a Ruling, same discipline.
- **Slice Operating Model** (`.planning/SLICE-OPERATING-MODEL-2026-08-31.md`): visual
  fidelity leads; a Screen Interrogation runs per screen before its task closes
  (purpose → member flows incl. empty/denied/interrupt → wiring trace → WIRING-FLAG
  in the ledger); confirmed bugs fixed in-slice; missing screens follow the
  derivative-in-house protocol (none anticipated here — all 22 nodes are drawn).
- **Schema-file coordination risk (flagged, not yet a conflict):** `Tithe/Models/
  SchemaV4.swift` is the current head; this plan's Task 2 needs a `SchemaV5` for
  `habitsBound`. TABS-SURFACES (K.9's Community Firestore/schema work) may ALSO need
  a `SchemaV5` concurrently, and `.planning/specs/2026-08-31-worthy-habits-design.md`
  §8 does not assign schema-file ownership to either lane. Per `CLAUDE.md`'s
  multi-session governance rule, schema migrations are a one-writer resource — Task 2
  starts by checking whether `Tithe/Models/SchemaV5.swift` already exists on
  `worthy-habits`'s merge base before creating it; if TABS has landed one first, ADD
  the habits fields to it rather than forking a second `SchemaV5`, and record the
  coordination in this plan's task log rather than silently resolving it.

## What already exists / NOT in scope

Shipped and NOT rebuilt from scratch: `Tithe/Models/HabitCategory.swift` (the
22-habit library — unchanged, verified against WORTHY_HABITS.md §7's library table),
`Tithe/Services/HabitRecommendationEngine.swift` (`recommend(categories:
stressSources:pace:) -> [CuratedHabit]` and `derivePersonaSignal` — engine contract
unchanged per spec §5.05), `SchemaV3.WorthyHabit/HabitCompletion/HabitQuizResponse`
(extended, not replaced). NOT in scope: Home/Ledger/Community/Schedule surfaces
(TABS lane), routing outside the Habits nav map, WitnessConsent/pledge text, money-path
or consequence-execution logic, final photography (WORTHY_HABITS.md §10: no new
assets — every Habits screen is non-photographic).

---

# PHASE 1 — dispatchable immediately (not gated on R-H1)

Tasks 1-11. Covers 15 of the 22 nodes: `clarHabits`, `clarHabitsUnset`,
`habQuizValues`, `habQuizUnanswered`, `habQuizWeighs`, `habQuizPace`, `habProposal`,
`habView`, `habViewLight`, `habNone`, `habAll`, `habEmpty`, `habUnreadable`, `habAdd`,
`habCustom`. `habitsBound` is a stored, inert `false`-only field in Phase 1 — no
screen in this phase renders a bound state; `habView`'s invitation row always shows
(Task 5).

### Task 1: Habits design tokens

**Files:** Modify `Tithe/Design/TitheDesignSystem.swift` (append to the existing
`TitheDark` enum at line 968, and add a new top-level extension
`TitheColors.Habits`); Test: create `TitheTests/HabitsDesignTokenTests.swift`
(pbxproj 4-entry).

**Why not a new namespace wholesale:** `TitheDark`'s own header (line 957-967) says
"Extend THIS enum for later core-loop tasks — never start a second dark palette."
`TitheDark.ground` (`#1A1211`), `.ink` (`#F5F1EA`), `.ink70`/`.ink62` (the
`inkFaint`/`inkFaintest` rungs), `.hairline` (`hair`), `.tile` (`#241A18`, i.e.
`sheetBg`), `.blue` (`#A8C8E6`), `.inkOnBlue` (`#1E1515`) are EXACT matches for
WORTHY_HABITS.md §4's espresso column — reuse them verbatim, do not redeclare.
`TitheDark` is documented as a FIXED, non-adaptive palette for screens that are
"ALWAYS dark" (shield/exit-chain) — Habits screens are NOT always-dark: WORTHY_HABITS.md
§4 draws both `mode`s (`habView` = espresso = dark appearance, `habViewLight` = paper
= light appearance) as the SAME screen adapting to system appearance, matching
`TitheColors`' own adaptive-`UIColor{traits}` construction (e.g.
`TitheColors.background`, `TitheDesignSystem.swift:102-108`), not `TitheDark`'s
fixed-dark contract. So: the missing ESPRESSO-only rungs extend `TitheDark`; the
PAPER counterpart is new, built with the adaptive idiom, and reused as `.Habits.*`
for both grounds (resolves to the espresso hex under dark, paper hex under light).

- [ ] **Step 1: Write the failing token-existence tests.**

```swift
import XCTest
@testable import Tithe

final class HabitsDesignTokenTests: XCTestCase {
    func test_darkExtensionAddsInkQuietRailCellRungs() {
        // TitheDark.inkQuiet == ink @ 0.55 (new rung — not one of the 4-step ladder)
        XCTAssertEqual(TitheDark.inkQuiet, TitheDark.ink.opacity(0.55))
        XCTAssertEqual(TitheDark.rail, TitheDark.ink.opacity(0.30))
        XCTAssertEqual(TitheDark.cellBg, TitheDark.ink.opacity(0.07))
        XCTAssertEqual(TitheDark.cellBgAlt, TitheDark.ink.opacity(0.10))
        XCTAssertEqual(TitheDark.cellHover, TitheDark.ink.opacity(0.08))
    }

    func test_habitsAdaptivePaletteResolvesBothGrounds() {
        let lightGround = UIColor(TitheColors.Habits.ground)
            .resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        let darkGround = UIColor(TitheColors.Habits.ground)
            .resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
        XCTAssertEqual(lightGround, UIColor(Color(hex: "FAF8F0")))   // paper
        XCTAssertEqual(darkGround, UIColor(Color(hex: "1A1211")))    // espresso
    }
}
```

- [ ] **Step 2: Run — verify RED (compile failure, tokens don't exist yet).**

Run: `xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination
'platform=iOS Simulator,name=iPhone 17' -only-testing:TitheTests/
HabitsDesignTokenTests -quiet`
Expected: FAIL (build error — `TitheDark.inkQuiet`/`TitheColors.Habits` undeclared).

- [ ] **Step 3: Extend `TitheDark`** (append after line 994, before the exit-chain
      section at 1003):

```swift
    /// Quiet rung — de-emphasized labels (marked habit rows). Not one of the
    /// four-step ladder above; a fifth, Habits-specific alpha (WORTHY_HABITS.md
    /// §4 `inkQuiet`). Alpha 0.55.
    static let inkQuiet = ink.opacity(0.55)
    /// Rail — quiz progress track, quiet dividers. Ink @ 0.30.
    static let rail = ink.opacity(0.30)
    /// Cell background — habit row fill. Ink @ 0.07.
    static let cellBg = ink.opacity(0.07)
    /// Alternate cell fill — "Added" pill, status cells. Ink @ 0.10.
    static let cellBgAlt = ink.opacity(0.10)
    /// Cell hover/press wash. Ink @ 0.08.
    static let cellHover = ink.opacity(0.08)
```

- [ ] **Step 4: Add the adaptive `TitheColors.Habits` namespace** (new extension,
      appended at the end of `TitheDesignSystem.swift`):

```swift
// MARK: - Habits Palette (2026-08-31, Worthy Habits — WORTHY_HABITS.md §4)
//
// Unlike TitheDark (fixed, always-dark), Habits screens adapt to system
// appearance: espresso under dark, paper under light — the comp's own `mode`
// switch. Built with the same UIColor{traits} idiom as TitheColors.background
// (TitheDesignSystem.swift:102-108), not folded into TitheDark.
extension TitheColors {
    enum Habits {
        static var ground: Color {
            Color(UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(Color(hex: "1A1211"))
                    : UIColor(Color(hex: "FAF8F0"))
            })
        }
        static var sheetBg: Color {
            Color(UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(Color(hex: "241A18"))
                    : UIColor(Color(hex: "F1F1EB"))
            })
        }
        static var ink: Color {
            Color(UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(Color(hex: "F5F1EA"))
                    : UIColor(Color(hex: "2B1F14"))
            })
        }
        static var inkFaint: Color { ink.opacity(0.70) }      // 0.68 paper, 0.70 espresso — see note
        static var inkFaintest: Color { ink.opacity(0.62) }
        static var inkQuiet: Color { ink.opacity(0.55) }
        static var rail: Color {
            Color(UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(ink.opacity(0.30))
                    : UIColor(ink.opacity(0.28))
            })
        }
        static var hair: Color {
            Color(UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(ink.opacity(0.15))
                    : UIColor(ink.opacity(0.14))
            })
        }
        static var cellBg: Color {
            Color(UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(ink.opacity(0.07))
                    : UIColor(ink.opacity(0.06))
            })
        }
        static var cellBgAlt: Color { ink.opacity(0.10) }
        static var scrim: Color {
            Color(UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(Color(red: 10/255, green: 7/255, blue: 6/255).opacity(0.58))
                    : UIColor(Color(red: 30/255, green: 21/255, blue: 21/255).opacity(0.42))
            })
        }
        /// Same both grounds (WORTHY_HABITS.md §4).
        static let accent = Color(hex: "A8C8E6")
        static let accentInk = Color(hex: "1E1515")
    }
}
```

- [ ] **Step 5: Run — verify GREEN.**
      Mutant: change `inkQuiet` alpha from 0.55 to 0.5 → `test_darkExtensionAdds...`
      dies.

- [ ] **Step 6: Commit.**

```bash
git add Tithe/Design/TitheDesignSystem.swift TitheTests/HabitsDesignTokenTests.swift
git commit -m "feat(habits): design tokens — extend TitheDark, add adaptive Habits palette"
```

### Task 2: HabitsService — value-type register + SchemaV5 migration

**Files:** Create `Tithe/Services/HabitsService.swift` (pbxproj 4-entry); Create
`Tithe/Models/SchemaV5.swift` (pbxproj 4-entry, or extend an existing one per the
coordination check above); Modify `Tithe/Models/TitheMigrationPlan.swift`; Test:
create `TitheTests/HabitsServiceTests.swift`, `TitheTests/SchemaV5Tests.swift`
(pbxproj 4-entry each).

**Interfaces:**

```swift
// Tithe/Models/SchemaV5.swift
import SwiftData

/// V5 — Worthy Habits binding state. The only change: `habitsBound` on
/// UserProfile. Every other model is unchanged from V4 and shared by reference
/// (SwiftData versioned-schema convention — see SchemaV4.swift's own header).
enum SchemaV5: VersionedSchema {
    static var versionIdentifier = Schema.Version(5, 0, 0)
    static var models: [any PersistentModel.Type] {
        [
            UserProfile.self,
            // Unchanged since their introducing version.
            SchemaV4.FocusSchedule.self,
            SchemaV4.AlgorithmAudit.self,
            SchemaV4.AuditResponse.self,
            SchemaV4.AuditCommitment.self,
            SchemaV4.FocusSession.self,
            SchemaV1.PlatformAudit.self,
            SchemaV3.WorthyHabit.self,
            SchemaV3.HabitCompletion.self,
            SchemaV3.HabitQuizResponse.self
        ]
    }
}

extension SchemaV5 {
    @Model
    final class UserProfile {
        // ... every SchemaV4.UserProfile field, unchanged, PLUS:

        /// Whether the member has put their habits in the terms (spec §4/§6).
        /// Default false — off by default, chosen per-session at setup, never
        /// sticky. This field is the PERSISTED PREFERENCE the setup screen
        /// writes; SessionService reads it once at session start and does not
        /// re-read it mid-session (Task 13).
        var habitsBound: Bool = false

        // (init unchanged from SchemaV4.UserProfile, + habitsBound: Bool = false param)
    }
}
```

```swift
// Tithe/Services/HabitsService.swift

/// Value-type snapshot of SchemaV3.WorthyHabit — Sendable, Codable, safe to
/// pass across the SessionService/binding-hook boundary without a ModelContext.
struct HabitRecord: Identifiable, Equatable, Codable, Sendable {
    let id: UUID
    let name: String
    let categoryRawValue: String
    let curatedID: String?
    let isCustom: Bool
    let isActive: Bool
    let createdAt: Date

    var category: HabitCategory { HabitCategory(rawValue: categoryRawValue) ?? .healthAndMovement }
}

struct HabitCompletionRecord: Identifiable, Equatable, Codable, Sendable {
    let id: UUID
    let habitId: UUID
    let completedAt: Date
}

/// Attestation-only register. NO verification API, NO measurement, NO scoring —
/// pinned by HabitsServiceTests.test_noVerificationAPISurface (Global Constraints).
@MainActor
final class HabitsService: ObservableObject {
    private var modelContext: ModelContext?

    /// Called from TitheApp.init() after the ModelContainer is ready — same
    /// convention as AuditService.configure(modelContext:).
    func configure(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    /// All active habits as value-type snapshots, sorted by category.
    func activeHabits() -> [HabitRecord] {
        guard let modelContext else { return [] }
        let descriptor = FetchDescriptor<SchemaV3.WorthyHabit>(
            predicate: #Predicate { $0.isActive == true },
            sortBy: [SortDescriptor(\.categoryRawValue)]
        )
        return ((try? modelContext.fetch(descriptor)) ?? []).map(Self.record(from:))
    }

    /// Habits still unmarked today — the exact predicate the (gated) binding
    /// hook needs: `sessionHoldActive = bound && time elapsed && unmarked > 0`
    /// (spec state table). Built now so Task 13 only wires it in, never reasons
    /// about SwiftData directly.
    func unmarkedTodayCount() -> Int {
        activeHabits().filter { !isCompletedToday($0.id) }.count
    }

    func isCompletedToday(_ habitId: UUID) -> Bool {
        guard let modelContext else { return false }
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let descriptor = FetchDescriptor<SchemaV3.HabitCompletion>(
            predicate: #Predicate { $0.habit?.id == habitId && $0.completedAt >= startOfDay }
        )
        return ((try? modelContext.fetch(descriptor))?.isEmpty == false)
    }

    /// The member's persisted binding preference. Inert in Phase 1 — no
    /// screen sets this to true until Task 14 (habBind) ships.
    func isBound() -> Bool {
        guard let modelContext else { return false }
        let descriptor = FetchDescriptor<SchemaV5.UserProfile>()
        return (try? modelContext.fetch(descriptor))?.first?.habitsBound ?? false
    }

    func setBound(_ bound: Bool) {
        guard let modelContext else { return }
        let descriptor = FetchDescriptor<SchemaV5.UserProfile>()
        guard let profile = try? modelContext.fetch(descriptor).first else { return }
        profile.habitsBound = bound
        try? modelContext.save()
        syncBindingPreferenceIfSignedIn(bound: bound)
    }

    private static func record(from habit: SchemaV3.WorthyHabit) -> HabitRecord {
        HabitRecord(
            id: habit.id, name: habit.name, categoryRawValue: habit.categoryRawValue,
            curatedID: habit.curatedID, isCustom: habit.isCustom, isActive: habit.isActive,
            createdAt: habit.createdAt
        )
    }

    // MARK: - Additive Firestore sync (member-scoped, §3/§6)
    //
    // Writes to the EXISTING users/{uid} document — the shipped, real path
    // AuthService.swift:352-360 already uses — NOT a new callable/collection.
    // AuditService's Firestore mirror (AuditService.swift:276-282) was REMOVED
    // 2026-07-08 because it targeted a `recordAuditCompletion` callable that
    // was never shipped server-side: an undocumented data flow the App
    // Privacy label doesn't cover. This sync does not repeat that: it writes
    // additive fields to a collection/document that already exists and is
    // already reviewed. It NEVER writes `name` for isCustom == true habits —
    // only curatedID/category/completion dates — satisfying §3's isolation
    // guarantee at the sync boundary, not just the UI boundary.
    private func syncBindingPreferenceIfSignedIn(bound: Bool) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let ref = Firestore.firestore().collection("users").document(uid)
        Task {
            do {
                try await ref.setData(["habitsBound": bound], merge: true)
            } catch {
                TitheLog.general.error("HabitsService: Firestore habitsBound sync failed — \(error)")
            }
        }
    }
}
```

- [ ] **Step 1: Coordination check.** `git log --all --oneline -- Tithe/Models/
      SchemaV5.swift` on the merge base. If TABS-SURFACES has already landed a
      `SchemaV5.swift`, ADD `habitsBound` to its `UserProfile` re-declaration
      instead of forking a second V5 file — record which happened in this task's
      checkbox notes before continuing.
- [ ] **Step 2: Write failing tests** — `SchemaV5Tests.test_userProfileDefaultsHabitsBoundFalse`
      (insert, fetch, assert `false`), `HabitsServiceTests.test_unmarkedTodayCountExcludesCompleted`
      (insert 3 active habits, complete 1, assert `unmarkedTodayCount() == 2`),
      `HabitsServiceTests.test_noVerificationAPISurface` (source-scan, Global
      Constraints), `HabitsIsolationTests.test_customHabitFieldNeverLeavesAuthorSurface`
      (source-scan against the file list in Global Constraints).
- [ ] **Step 3: Run — verify RED.**
- [ ] **Step 4: Implement** `SchemaV5.swift`, add the migration stage to
      `TitheMigrationPlan.swift`:

```swift
    static var schemas: [any VersionedSchema.Type] { [SchemaV1.self, SchemaV2.self, SchemaV3.self, SchemaV4.self, SchemaV5.self] }
    static var stages: [MigrationStage] {
        [
            MigrationStage.lightweight(fromVersion: SchemaV1.self, toVersion: SchemaV2.self),
            MigrationStage.lightweight(fromVersion: SchemaV2.self, toVersion: SchemaV3.self),
            MigrationStage.lightweight(fromVersion: SchemaV3.self, toVersion: SchemaV4.self),
            // V4→V5: adds habitsBound (default false) to UserProfile — every
            // new attribute defaulted, lightweight stage.
            MigrationStage.lightweight(fromVersion: SchemaV4.self, toVersion: SchemaV5.self)
        ]
    }
```

      Implement `HabitsService.swift`, wire `TitheApp.init()` to call
      `habitsService.configure(modelContext:)` alongside the existing
      `auditService.configure(modelContext:)` call site.
- [ ] **Step 5: Run — verify GREEN.**
      Mutants: drop the `unmarkedTodayCount` completion filter → dies; remove
      the `isCustom` guard from the Firestore sync (sync `name` unconditionally)
      → `test_customHabitFieldNeverLeavesAuthorSurface` dies (it also scans this
      file's sync method, not only Community files); rename `habitsBound` to
      `termsBound` → the naming-guard source-scan pin (Global Constraints) dies.
- [ ] **Step 6: Commit.**

```bash
git add Tithe/Services/HabitsService.swift Tithe/Models/SchemaV5.swift \
  Tithe/Models/TitheMigrationPlan.swift TitheTests/HabitsServiceTests.swift \
  TitheTests/SchemaV5Tests.swift TitheTests/HabitsIsolationTests.swift
git commit -m "feat(habits): HabitsService value-type register + SchemaV5 (habitsBound)"
```

### Task 3: habQuizValues + habQuizUnanswered + habQuizWeighs

**Files:** Modify `Tithe/Screens/Quiz/QuizScreen1_WhatMatters.swift`,
`Tithe/Screens/Quiz/QuizScreen2_StressSources.swift`,
`Tithe/Screens/Quiz/QuizViewModel.swift:24-26`; CopyBank; Test: create
`TitheTests/HabitsQuizCopyTests.swift` (pbxproj 4-entry).

**Conflict found in recon:** shipped `QuizViewModel.canProceedFromWhatMatters`
requires `selectedCategories.count` in **2...4**
(`Tithe/Screens/Quiz/QuizViewModel.swift:24-26`,
`QuizScreen1_WhatMatters.swift:28,37,42,46`: "Choose 2 to 4.", pill disabled past 4).
WORTHY_HABITS.md §5.02/§5.10 is explicit: sub is **"Choose any. Your habits are drawn
from these."**, and `habQuizUnanswered`'s ONLY gate is "at least one" — no upper
cap, no floor above 1. This plan follows the design authority (WORTHY_HABITS.md is
"design complete, ready to implement" and copy is locked) over the shipped 2-4 cap.

- [ ] **Step 1: Failing pins.**

```swift
func test_canProceedFromWhatMattersRequiresOnlyOne() {
    let vm = QuizViewModel()
    XCTAssertFalse(vm.canProceedFromWhatMatters)
    vm.selectedCategories = [.healthAndMovement]
    XCTAssertTrue(vm.canProceedFromWhatMatters)   // was: false, needed 2
    vm.selectedCategories = Set(HabitCategory.allCases)   // all 7
    XCTAssertTrue(vm.canProceedFromWhatMatters)   // was: false, capped at 4
}
func test_quizValuesHeadlineAndSub() {
    XCTAssertEqual(CopyBank.HabitsQuiz.valuesHeadline, "What matters to you.")
    XCTAssertEqual(CopyBank.HabitsQuiz.valuesSub, "Choose any. Your habits are drawn from these.")
    XCTAssertEqual(CopyBank.HabitsQuiz.unansweredFootnote, "Choose at least one to continue.")
    XCTAssertEqual(CopyBank.HabitsQuiz.weighsHeadline, "What weighs on you.")
    XCTAssertEqual(CopyBank.HabitsQuiz.weighsSub, "Name it plainly. It shapes what's proposed.")
}
```

- [ ] **Step 2: Run — verify RED.**
- [ ] **Step 3: Implement.**
  - `QuizViewModel.swift:24-26`:
    ```swift
    var canProceedFromWhatMatters: Bool { !selectedCategories.isEmpty }
    ```
  - `QuizScreen1_WhatMatters.swift`: remove the `atLimit` cap entirely (pills
    never disable on count), sub → `CopyBank.HabitsQuiz.valuesSub`, add the
    inert-CTA footnote for `habQuizUnanswered`:
    ```swift
    if !viewModel.canProceedFromWhatMatters {
        Text(CopyBank.HabitsQuiz.unansweredFootnote)
            .font(TitheTypography.captionLarge)
            .foregroundColor(TitheColors.Habits.inkQuiet)
            .multilineTextAlignment(.center)
            .padding(.top, 8)
    }
    ```
    (CTA opacity/disabled logic at line 71-73 already reads
    `canProceedFromWhatMatters` — no change needed there.)
  - `QuizScreen2_StressSources.swift`: headline/sub → `CopyBank.HabitsQuiz.
    weighsHeadline`/`.weighsSub`. `canProceedFromStressSources` stays
    unchanged (spec §5.10: "Questions 2 and 3 are not gated" the same way —
    Q2 requires non-empty, which the shipped code already enforces correctly).
  - Add `CopyBank.HabitsQuiz` enum with the four strings above plus
    `paceHeadline = "Your pace."` / `paceSub = "How much practice you want to
    hold."` (consumed by Task 4).
- [ ] **Step 4: Run — verify GREEN.**
      Mutant: restore the `count <= 4` cap → `test_canProceedFromWhatMattersRequiresOnlyOne`
      dies.
- [ ] **Step 5: Commit.**

```bash
git add Tithe/Screens/Quiz/QuizScreen1_WhatMatters.swift \
  Tithe/Screens/Quiz/QuizScreen2_StressSources.swift Tithe/Screens/Quiz/QuizViewModel.swift \
  Tithe/Utilities/CopyBank.swift TitheTests/HabitsQuizCopyTests.swift
git commit -m "fix(habits): quiz Q1 'choose any' (was 2-4 cap) + Q1/Q2 node copy"
```

### Task 4: habQuizPace + habProposal

**Files:** Modify `Tithe/Screens/Quiz/QuizScreen3_Pace.swift`,
`Tithe/Screens/Quiz/QuizScreen4_Results.swift`; CopyBank; Test: extend
`HabitsQuizCopyTests.swift`.

- [ ] **Step 1: Failing pins.**

```swift
func test_paceRowsCarryHabitCount() {
    XCTAssertEqual(PacePreference.gentle.habitCount, 4)
    XCTAssertEqual(PacePreference.moderate.habitCount, 5)
    XCTAssertEqual(PacePreference.ambitious.habitCount, 6)   // already true — regression pin
}
func test_proposalHeadlineFollowsPace() {
    XCTAssertEqual(CopyBank.HabitsQuiz.proposalHeadline(count: 4), "Four habits, proposed.")
    XCTAssertEqual(CopyBank.HabitsQuiz.proposalHeadline(count: 5), "Five habits, proposed.")
    XCTAssertEqual(CopyBank.HabitsQuiz.proposalHeadline(count: 6), "Six habits, proposed.")
    XCTAssertEqual(CopyBank.HabitsQuiz.proposalEyebrow, "From your answers")
    XCTAssertEqual(CopyBank.HabitsQuiz.proposalSub, "Keep what fits. Swap what doesn't.")
    XCTAssertEqual(CopyBank.HabitsQuiz.proposalFootnote, "Yours to change any time.")
}
```

- [ ] **Step 2: Run — verify RED.**
- [ ] **Step 3: Implement.**
  - `QuizScreen3_Pace.swift`: headline/sub → `CopyBank.HabitsQuiz.paceHeadline`/
    `.paceSub` (drop the shipped "What pace feels right?" / "You can always
    change this."). Row treatment already matches the design (selected =
    filled pill via `TitheSelectionPill`) — retint to `TitheColors.Habits.accent`/
    `.accentInk` on selection instead of the generic accent tokens.
  - `QuizScreen4_Results.swift`: headline via
    `CopyBank.HabitsQuiz.proposalHeadline(count:)`, eyebrow/sub/footnote from
    the new CopyBank entries. Add the per-row "Swap" button: cycles the row's
    habit through `CuratedHabit.libraryByCategory[row.category]`, excluding
    already-proposed IDs, wrapping to the first alternate after the last:
    ```swift
    private func swap(_ current: CuratedHabit) -> CuratedHabit {
        let alternates = CuratedHabit.libraryByCategory[current.category] ?? [current]
        guard let idx = alternates.firstIndex(where: { $0.id == current.id }) else { return current }
        return alternates[(idx + 1) % alternates.count]
    }
    ```
  - Add `CopyBank.HabitsQuiz.proposalHeadline(count:)`:
    ```swift
    static func proposalHeadline(count: Int) -> String {
        let word = ["4": "Four", "5": "Five", "6": "Six"]["\(count)"] ?? "\(count)"
        return "\(word) habits, proposed."
    }
    ```
- [ ] **Step 4: Run — verify GREEN.**
      Mutant: swap ignores category (cycles the whole library) → a new
      `test_swapStaysWithinCategory` pin dies.
- [ ] **Step 5: Commit.**

```bash
git add Tithe/Screens/Quiz/QuizScreen3_Pace.swift Tithe/Screens/Quiz/QuizScreen4_Results.swift \
  Tithe/Utilities/CopyBank.swift TitheTests/HabitsQuizCopyTests.swift
git commit -m "feat(habits): habQuizPace + habProposal node grammar, category-scoped swap"
```

### Task 5: habView core + habNone/habAll

**Files:** Modify `Tithe/Screens/Habits/HabitsView.swift` (near-total rebuild of
`body`, `emptyState` untouched — see Task 6); CopyBank; Test: create
`TitheTests/HabitsViewTests.swift` (pbxproj 4-entry).

**Interfaces:** `HabitsView` switches from `@Query` (live SwiftData) to reading
`HabitsService.activeHabits()`/`.unmarkedTodayCount()`/`.isBound()` via
`@EnvironmentObject var habitsService: HabitsService` — the value-type boundary
Task 2 built. Count block, per-row tenure ("12 days" from `daysActive`, already on
`SchemaV3.WorthyHabit` at `SchemaV3.swift:81-85` — expose via a
`HabitsService.daysActive(habitId:)` passthrough), footnote, conditional
invitation row (always shown in Phase 1 — `isBound()` always `false`), bottom
"Add a habit" / "Retake the values quiz".

- [ ] **Step 1: Failing pins.**

```swift
func test_habViewCopyLocked() {
    XCTAssertEqual(CopyBank.HabitsView.title, "Your habits live here.")
    XCTAssertEqual(CopyBank.HabitsView.sub, "Small, repeatable actions that compound.")
    XCTAssertEqual(CopyBank.HabitsView.markedTodayCaption, "marked today")
    XCTAssertEqual(CopyBank.HabitsView.footnote, "Marked on your word. Never verified.")
    XCTAssertEqual(CopyBank.HabitsView.invitationTitle, "Put them in the terms")
    XCTAssertEqual(CopyBank.HabitsView.invitationSub, "Optional. The shield holds until they're marked.")
    XCTAssertEqual(CopyBank.HabitsView.addHabitCTA, "Add a habit")
    XCTAssertEqual(CopyBank.HabitsView.retakeQuizCTA, "Retake the values quiz")
}
func test_countBlockReadsZeroOfFiveForHabNone() {
    // habNone: 0 marked, every circle empty — no color change, no nudge (§5.11)
}
```

- [ ] **Step 2: Run — verify RED.**
- [ ] **Step 3: Implement** the rebuilt `HabitsView.body` on
      `TitheColors.Habits.ground`, count block (`"\(marked) of \(total)"` at
      40px/700 tabular-nums + `markedTodayCaption`), habit rows (28px circle,
      unmarked = 1.5px `rail` stroke transparent fill; marked = `accent` fill +
      13px check in `accentInk`; marked labels drop to `inkFaintest`), footnote,
      invitation row (bordered, `TitheColors.Habits.rail` 1px, chevron →
      `habBind` — Task 14; in Phase 1 this NavigationLink is inert/disabled with
      a `// TODO(Phase 2, gated on R-H1)` since `habBind` does not exist yet —
      DO NOT route it to a placeholder screen), bottom CTAs.
- [ ] **Step 4: Run — verify GREEN.**
      Mutant: habAll's completion filter inverted → count block reads wrong,
      pin dies.
- [ ] **Step 5: Screen Interrogation.** Purpose: the register's daily surface.
      Flows: tap row (toggle mark via `HabitsService`), tap "Add a habit" (Task
      7), tap "Retake the values quiz" (routes to `ValuesQuizContainerView`,
      unchanged), tap invitation row (inert, flagged above — not a silent gap,
      a documented Phase 1 boundary). WIRING-FLAG: none found.
- [ ] **Step 6: Commit.**

```bash
git add Tithe/Screens/Habits/HabitsView.swift Tithe/Services/HabitsService.swift \
  Tithe/Utilities/CopyBank.swift TitheTests/HabitsViewTests.swift
git commit -m "feat(habits): habView node grammar — count block, rows, invitation row (inert)"
```

### Task 6: habEmpty + habUnreadable + habViewLight

**Files:** Modify `Tithe/Screens/Habits/HabitsView.swift` (empty/unreadable
branches); CopyBank; Test: extend `HabitsViewTests.swift`.

- [ ] **Step 1: Failing pins.**

```swift
func test_emptyAndUnreadableAreDistinctCopy() {
    XCTAssertEqual(CopyBank.HabitsView.emptyHeadline, "Nothing chosen yet.")
    XCTAssertEqual(CopyBank.HabitsView.emptySub, "The values quiz proposes a few. You keep what fits.")
    XCTAssertEqual(CopyBank.HabitsView.emptyCTA, "Take the values quiz")
    XCTAssertEqual(CopyBank.HabitsView.emptySecondary, "Choose from the library instead")
    XCTAssertEqual(CopyBank.HabitsView.unreadableHeadline, "We can't read your habits right now.")
    XCTAssertEqual(CopyBank.HabitsView.unreadableSub, "Nothing is lost. It just can't be shown yet.")
    XCTAssertEqual(CopyBank.HabitsView.unreadableRetryCTA, "Try again")
    XCTAssertNotEqual(CopyBank.HabitsView.emptyHeadline, CopyBank.HabitsView.unreadableHeadline)
}
```

- [ ] **Step 2: Run — verify RED.**
- [ ] **Step 3: Implement.** Replace the shipped `emptyState` (currently "Your
      habits live here." — that string now belongs to the populated title,
      moved in Task 5) with `habEmpty`'s own copy (32px/700 headline, 14ch
      measure) and two CTAs. Add an `unreadableState` branch, entered when
      `HabitsService.activeHabits()`'s underlying fetch throws (wrap the
      `FetchDescriptor` call in `do/catch`, surface a `@Published var
      loadFailed: Bool` on `HabitsService`, same shape as `Ledger.unreadable`'s
      established pattern at `CopyBank.swift:359-370`). `habViewLight`: no new
      code — `TitheColors.Habits.*` is already adaptive (Task 1); confirm via a
      light-appearance `resize_window`/simulator screenshot in the walk, no
      separate view branch.
- [ ] **Step 4: Run — verify GREEN.**
      Mutant: empty and unreadable branches collapsed to one `if activeHabits.
      isEmpty` check (losing the distinct unreadable case) → `test_emptyAnd
      UnreadableAreDistinctCopy`'s `XCTAssertNotEqual` still passes but a new
      `test_unreadableNeverRendersAsEmpty(loadFailed: true, habits: [])` pin
      (assert the VIEW branch, not just the copy) dies.
- [ ] **Step 5: Commit.**

```bash
git add Tithe/Screens/Habits/HabitsView.swift Tithe/Services/HabitsService.swift \
  Tithe/Utilities/CopyBank.swift TitheTests/HabitsViewTests.swift
git commit -m "feat(habits): habEmpty/habUnreadable distinct states + habViewLight paper ground"
```

### Task 7: habAdd — the library sheet

**Files:** Modify `Tithe/Screens/Habits/AddHabitSheet.swift` (remove the tab
switcher, restructure to the node's single-scroll grammar); CopyBank; Test:
create `TitheTests/AddHabitSheetTests.swift` (pbxproj 4-entry).

**Structural change:** WORTHY_HABITS.md's nav map has `habCustom` as its OWN
screen reached by tapping a bordered "Write your own" ROW inside `habAdd`, not a
tab within the sheet (`habView ─ Add a habit ──► habAdd (sheet) ─ Write your own
─► habCustom`; "Back from habCustom returns to the library sheet"). The shipped
`AddHabitTab` enum/`tabPicker` (`AddHabitSheet.swift:17-21,52-78`) is removed;
`customForm` (lines 167-255) is EXTRACTED to its own file in Task 8, not deleted —
`AddHabitSheet` gains a `NavigationLink` row instead.

- [ ] **Step 1: Failing pins.**

```swift
func test_libraryHeaderCopy() {
    XCTAssertEqual(CopyBank.HabitsAdd.header, "The library")
    XCTAssertEqual(CopyBank.HabitsAdd.subheader, "22 habits, written small on purpose.")
    XCTAssertEqual(CopyBank.HabitsAdd.writeYourOwnTitle, "Write your own")
    XCTAssertEqual(CopyBank.HabitsAdd.writeYourOwnSub, "Nothing here says it the way you would.")
    XCTAssertEqual(CopyBank.HabitsAdd.doneCTA, "Done")
}
func test_noTabPickerRemains() {
    // source-scan: AddHabitTab / tabPicker no longer declared in AddHabitSheet.swift
}
```

- [ ] **Step 2: Run — verify RED.**
- [ ] **Step 3: Implement.** Remove `AddHabitTab`/`selectedTab`/`tabPicker`.
      Header (`header`/`subheader`), first row = bordered "Write your own" →
      `NavigationLink(destination: HabitCustomView())` (Task 8's new file),
      then `ForEach(HabitCategory.allCases)` groups (26px gap, sub-eyebrow +
      rows of label + "Add"/"Added" pill — the existing `libraryList` body,
      lines 88+, already has this shape; retint to `TitheColors.Habits.*`,
      swap the section container for `sheetBg`/28px top corners/36×4px grab
      handle per §4). Footer CTA `doneCTA` replaces the toolbar "Done" button
      the design draws inline instead of in a nav bar.
- [ ] **Step 4: Run — verify GREEN.**
      Mutant: "Write your own" row routes to the OLD `customForm` (inline tab)
      instead of `HabitCustomView` → a `test_writeYourOwnRoutesToOwnScreen`
      navigation-destination pin dies (added same task, since Task 8 doesn't
      exist yet at this commit — write it as `XCTExpectFailure`-free and let
      Task 8 satisfy it, OR sequence: land this task's failing nav pin, Task 8
      turns it green. Documented here so the pin isn't lost between tasks.)
- [ ] **Step 5: Commit.**

```bash
git add Tithe/Screens/Habits/AddHabitSheet.swift Tithe/Utilities/CopyBank.swift \
  TitheTests/AddHabitSheetTests.swift
git commit -m "feat(habits): habAdd library sheet — remove tab switcher, node grammar"
```

### Task 8: habCustom — new screen + isolation pin

**Files:** Create `Tithe/Screens/Habits/HabitCustomView.swift` (pbxproj 4-entry);
Modify `Tithe/Services/HabitsService.swift` (add `createCustomHabit`); CopyBank;
Test: create `TitheTests/HabitCustomViewTests.swift`,
`TitheTests/HabitsIsolationTests.swift` (pbxproj 4-entry each — the isolation
pin from Global Constraints lands here, its first real enforcement point).

**Interfaces:**

```swift
struct HabitCustomView: View {
    @EnvironmentObject var habitsService: HabitsService
    @Environment(\.dismiss) private var dismiss
    @State private var text: String = ""
    @State private var category: HabitCategory = .healthAndMovement

    static let characterLimit = 60   // WORTHY_HABITS.md §5.08, hard cap
}
```

- [ ] **Step 1: Failing pins.**

```swift
func test_sixtyCharacterCapEnforced() {
    let habit = HabitsService.makeCustomRecord(
        rawText: String(repeating: "a", count: 80), category: .lifeAdmin
    )
    XCTAssertEqual(habit?.name.count, 60)
}
func test_ctaInertOnWhitespaceOnly() {
    XCTAssertFalse(HabitCustomView.canSubmit(text: "   "))
    XCTAssertTrue(HabitCustomView.canSubmit(text: "Take a 10-minute walk"))
}
func test_remainingCounterCountsDown() {
    XCTAssertEqual(HabitCustomView.remainingCount(text: "Take a 10-minute walk"), 60 - 21)
}
func test_customHabitNeverReadByNonAuthorFile() {
    // HabitsIsolationTests: grep Tithe/Services/CommunityService.swift,
    // CommunityFeedService.swift, ConsequenceTelemetry.swift, and the v1
    // support-export doc/screen for any read of WorthyHabit.name when
    // isCustom == true. Zero matches required — this is the pin from Global
    // Constraints, first enforced here because habCustom is the first place
    // custom text is actually WRITTEN.
}
```

- [ ] **Step 2: Run — verify RED.**
- [ ] **Step 3: Implement.** `HabitCustomView`: single-line field (no box, 1px
      `TitheColors.Habits.rail` bottom border, placeholder "Take a 10-minute
      walk"), `.onChange(of: text) { text = String(text.prefix(60)) }` for the
      hard cap, split row (left: "Tithe can hold this, but never check it."
      static; right: live `"\(remaining) left"`), category chips (single-select,
      7 `HabitCategory` cases), CTA `CopyBank.HabitsCustom.ctaTitle = "Add to
      your habits"` inert until `canSubmit`. On submit, calls
      `habitsService.createCustomHabit(name: text.trimmed, category:)` (wraps
      `SchemaV3.WorthyHabit(name:categoryRawValue:isCustom: true)`, mirrors the
      shipped save-error handling at `AddHabitSheet.swift:233-239`), then
      `dismiss()` — per the nav map, back/dismiss returns to `habAdd`, not
      `habView`.

      Add `HabitsService.makeCustomRecord(rawText:category:) -> HabitRecord?`
      (pure, testable: trims whitespace, caps at 60, returns `nil` for
      whitespace-only input) and `createCustomHabit(name:category:)` (the
      SwiftData-writing counterpart).
- [ ] **Step 4: Run — verify GREEN.**
      Mutants: remove the `.prefix(60)` clamp → cap pin dies; add a `habit.name`
      read to `ConsequenceTelemetry.swift` behind a feature check → isolation
      pin dies (prove the pin actually catches a violation, not just documents
      one).
- [ ] **Step 5: Wire Task 7's stub.** Point `AddHabitSheet`'s "Write your own"
      `NavigationLink` at `HabitCustomView()` — this turns Task 7's
      `test_writeYourOwnRoutesToOwnScreen` pin GREEN.
- [ ] **Step 6: Commit.**

```bash
git add Tithe/Screens/Habits/HabitCustomView.swift Tithe/Screens/Habits/AddHabitSheet.swift \
  Tithe/Services/HabitsService.swift Tithe/Utilities/CopyBank.swift \
  TitheTests/HabitCustomViewTests.swift TitheTests/HabitsIsolationTests.swift
git commit -m "feat(habits): habCustom screen — 60-char cap + counter, isolation pin enforced"
```

### Task 9: clarHabits + clarHabitsUnset

**Files:** Modify `Tithe/Screens/Habits/DashboardHabitCard.swift` (near-total
rebuild — content only, mount point `AuditHistoryView.swift:194` untouched);
CopyBank; Test: create `TitheTests/DashboardHabitCardTests.swift` (pbxproj
4-entry).

- [ ] **Step 1: Failing pins.**

```swift
func test_clarHabitsCopyLocked() {
    XCTAssertEqual(CopyBank.ClarHabits.title, "Worthy Habits")
    XCTAssertEqual(CopyBank.ClarHabits.countFormat, "%d of %d today")
    XCTAssertEqual(CopyBank.ClarHabits.footnote, "Marked on your word. Never verified.")
    XCTAssertEqual(CopyBank.ClarHabits.allHabitsLink, "All habits")
    XCTAssertEqual(CopyBank.ClarHabits.unsetBody, "Three questions, and Tithe proposes a few. You keep what fits.")
    XCTAssertEqual(CopyBank.ClarHabits.unsetLink, "Take the values quiz")
}
func test_unsetVariantHidesFootnoteAndCount() {
    // no "0" and no "Not set up" in the header — the unset header shows NO count at all
}
```

- [ ] **Step 2: Run — verify RED.**
- [ ] **Step 3: Implement.** Card: 20px padding, 20px radius,
      `TitheColors.surface` fill (unchanged card chrome — only the interior
      grammar changes), header row baseline-aligned (title left, count right,
      `String(format: CopyBank.ClarHabits.countFormat, marked, total)`, hidden
      entirely — not "0 of 5" — when `activeHabits.isEmpty`), habit rows (26px
      circle, `TitheColors.Habits.accent` fill + check when marked, 13px/500
      label, marked labels → `TitheColors.Habits.inkFaintest`), footnote,
      quiet "All habits" link + arrow → `HabitsView()` (unchanged
      `NavigationLink`, already correct). `clarHabitsUnset`: gate the whole
      body on `activeHabits.isEmpty && !HabitQuizResponse exists` — body line +
      "Take the values quiz" link → `ValuesQuizContainerView` fullScreenCover
      (mirrors `showValuesQuiz` state already in `SettingsView`; add the same
      `@State` here, scoped to this card).
- [ ] **Step 4: Run — verify GREEN.**
      Mutant: unset header renders "0 of 5" instead of nothing → pin dies (a
      view-level snapshot-style assertion on the header's conditional, not
      just the copy strings).
- [ ] **Step 5: Screen Interrogation.** Purpose: Clarity's daily habits glance.
      Flows: tap row (mark), tap "All habits" (→ habView), tap "Take the values
      quiz" (unset only, → quiz). WIRING-FLAG: none.
- [ ] **Step 6: Commit.**

```bash
git add Tithe/Screens/Habits/DashboardHabitCard.swift Tithe/Utilities/CopyBank.swift \
  TitheTests/DashboardHabitCardTests.swift
git commit -m "feat(habits): clarHabits + clarHabitsUnset node grammar (content-only, shell untouched)"
```

### Task 10: Settings row wiring

**Files:** Modify `Tithe/Screens/SettingsView.swift:960-976` ONLY (the hard
border's one Habits-owned line in a Tabs-owned file); Test: extend
`HabitsViewTests.swift`.

- [ ] **Step 1: Failing pin.**

```swift
func test_manageHabitsRowValueReflectsBinding() {
    // Phase 1: habitsBound is always false — row reads "Manage habits" with
    // no value suffix (unchanged from shipped). Phase 2 (Task 14+) will add
    // the "5 chosen, in the terms" value per WORTHY_HABITS.md §9 — NOT built
    // here, gated.
}
```

- [ ] **Step 2: Run — verify RED (compile-time only if the row label helper
      doesn't exist yet; otherwise this is a documentation-only pin proving
      Phase 1 makes no behavior change here).**
- [ ] **Step 3: Implement.** Confirm `habitsSection` (`SettingsView.swift:
      960-976`) already routes `NavigationLink(destination: HabitsView())` for
      "Manage habits" and the `showValuesQuiz` fullScreenCover for "Retake
      values quiz" — BOTH already correct (verified in recon, no bug). The
      only change: leave a `// Phase 2 (gated, R-H1): row reads "N chosen, in
      the terms" when HabitsService.isBound() — see Task 14` comment at line
      964, so the next task lands exactly here. No functional diff in Phase 1.
- [ ] **Step 4: Run — verify GREEN (no-op change, documents intent).**
- [ ] **Step 5: Commit.**

```bash
git add Tithe/Screens/SettingsView.swift TitheTests/HabitsViewTests.swift
git commit -m "docs(habits): pin the Phase-2 Settings row seam at habitsSection (960-976)"
```

### Task 11: Phase 1 close-out — floor + partial matrix update

**Files:** Modify `scripts/ship-check.sh` (MIN_IOS_TESTS); Modify
`.planning/DESIGN-COVERAGE-MATRIX-2026-08-31.md`.

- [ ] **Step 1: Full iOS suite for the Habits-touched classes** (not the whole
      app yet — Phase 2 isn't built): `xcodebuild test -project Tithe.xcodeproj
      -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17'
      -only-testing:TitheTests/HabitsDesignTokenTests -only-testing:TitheTests/
      HabitsServiceTests -only-testing:TitheTests/SchemaV5Tests
      -only-testing:TitheTests/HabitsQuizCopyTests -only-testing:TitheTests/
      HabitsViewTests -only-testing:TitheTests/AddHabitSheetTests
      -only-testing:TitheTests/HabitCustomViewTests -only-testing:TitheTests/
      HabitsIsolationTests -only-testing:TitheTests/DashboardHabitCardTests
      -resultBundlePath /tmp/habits-phase1.xcresult -quiet`.
- [ ] **Step 2: Read the CURRENT `MIN_IOS_TESTS` yourself** from
      `scripts/ship-check.sh` (do not trust the 1321 cited in Global
      Constraints — TABS-SURFACES runs concurrently and may have moved it).
      Count this phase's added test cases via `xcresulttool get
      --path /tmp/habits-phase1.xcresult --format json`. Bump by exactly that
      delta, with a house comment naming this lane, the new test files, and
      the mutants each pin's step verified.
- [ ] **Step 3: Screenshot walk** (standard + AX5, both grounds since Habits
      is adaptive, not fixed-dark) of all 15 Phase 1 nodes:
      `clarHabits`/`clarHabitsUnset`/`habQuizValues`/`habQuizUnanswered`/
      `habQuizWeighs`/`habQuizPace`/`habProposal`/`habView`/`habViewLight`/
      `habNone`/`habAll`/`habEmpty`/`habUnreadable`/`habAdd`/`habCustom`.
      Update `.planning/DESIGN-COVERAGE-MATRIX-2026-08-31.md`'s HABITS row:
      these 15 flip OC/NB → DB; `habBind`/`habViewBound`/`homeActiveBound`/
      `habHold`/`habHoldClear`/`habLifted`/`clarHabitsBound` remain NB (Phase
      2, gated).
- [ ] **Step 4: Commit.**

```bash
git add scripts/ship-check.sh .planning/DESIGN-COVERAGE-MATRIX-2026-08-31.md
git commit -m "chore(gate): Habits Phase 1 — floor bump + 15/22 nodes to DESIGN-BUILT"
```

---

# PHASE 2 — GATED on R-H1 plan-review confirmation + the 4 device tests

**Do not dispatch Tasks 12-20 until the founder has confirmed the hold-ceiling
number** (spec R-H1 / register K.6: 10-minute maximum is the current default,
founder free to tighten to 5 or to zero/post-shield at this review) **and Task 12's
4 device tests pass.** Per spec §9's refusal: "No shield-hold implementation before
R-H1 ratification + 4 device tests pass." If the founder rules zero-hold
(post-shield attestation), Task 13's config flip (Step 6) is exercised instead of
the padded-schedule path — both are built now so the ruling is a config change, not
a rewrite.

### Task 12: The 4 device tests (must pass BEFORE Task 13)

**Files:** none modified (verification-only task, run against the current shipped
mechanism); Document: findings recorded in this plan's checkboxes and in
`scratchpad/shield-hold-ceiling-recon.md` as a dated addendum.

Per `scratchpad/shield-hold-ceiling-recon.md`'s "needs-device-test" list:

- [ ] **Test 1 — same-name pre-padded registration at session start.** On a
      physical device, start a session with a padded `DeviceActivitySchedule`
      (`intervalEnd` = scheduledEnd + 10 min) via a DEBUG-only test harness
      call to `ShieldEnforcementService.startMonitoring(durationMinutes:hold
      AllowanceMinutes:)` (Task 13). Confirm: no double-fire of
      `intervalDidStart`, no gap where shields are down between the app's
      `applyShields` call and the extension's own application.
- [ ] **Test 2 — intervalDidEnd reliability for a fully-killed app over 10+
      real minutes.** Force-quit the app immediately after session start with
      a 10-minute pad on a 2-minute session. Confirm shields lift at
      scheduledEnd + 10 min (not before, not never) with the app still dead —
      the extension's `intervalDidEnd` (`DeviceActivityMonitorExtension.swift:
      90-111`) is the sole clearer in this scenario.
- [ ] **Test 3 — Apple-side max interval length.** Register a schedule with
      `intervalEnd` 10 minutes past a short session's end (well under the
      empirically-safe ≤8h ceiling the recon already notes) — confirm
      `DeviceActivityCenter().startMonitoring` does not throw for this
      duration on-device.
- [ ] **Test 4 — monitor-extension execution budget for `intervalDidEnd`.**
      Confirm the extension's `intervalDidEnd` callback (which does real work:
      `ManagedSettingsStore(named: .titheSession).clearAllSettings()` +
      `UserDefaults` writes) completes within its OS-granted execution window
      when firing at the padded (not the original) edge — no observed
      truncation/silent failure in Console logs across 5 runs.

- [ ] **Step: Record pass/fail for all 4 against the CURRENT founder-confirmed
      ceiling number** (read it from the register/plan-review record — do not
      assume 10 minutes if the founder tightened it). **If any test fails,
      STOP — do not proceed to Task 13's padded-schedule path; fall back to
      Task 13 Step 6 (post-shield attestation, zero-hold) instead**, per spec
      §4/§9's standing fallback.

### Task 13: SessionService binding hook + padded schedule

**Files:** Modify `Tithe/Models/SessionPhase.swift` (new case + every exhaustive
switch); Modify `Tithe/Services/SessionService.swift` (`tick`, `completeNaturally`,
`autoComplete`, `reconcile`, new `endBindingHoldEarly()`/`liftBindingHold()`);
Modify `Tithe/Services/ShieldEnforcementService.swift` (`startMonitoring`
overload, `makeSchedule`); Modify `Tithe/AppGroup.swift` (new keys); Test: create
`TitheTests/SessionBindingHoldTests.swift` (pbxproj 4-entry).

**Mechanism (spec R-H1 Option A, already shipped for D19 calendar padding —
`CalendarService.swift:319-341`):** the DeviceActivity interval is padded past the
visible session clock; the padded LATE end is inert-by-ownership if the app
already tore the store down (`ShieldIntervalArbitration.intervalEndClears`,
unchanged — no new arbitration rule needed, same owning activity name). The
in-app `scheduledEnd` used for the timer/UI/`autoComplete` stays UNPADDED.

**Interfaces:**

```swift
// Tithe/Models/SessionPhase.swift — new case
/// Scheduled time reached with habits still unmarked and binding on. Shields
/// stay up (the padded DeviceActivity interval is still running — see
/// ShieldEnforcementService.startMonitoring(durationMinutes:holdAllowance
/// Minutes:)). NOT `.completed`: the session record is not written until
/// every habit is marked or "End now instead" runs the ordinary exit chain.
/// `holdDeadline` is scheduledEnd + the founder-confirmed ceiling (Task 12).
case sessionBindingHold(scheduledEnd: Date, holdDeadline: Date)
```

Every exhaustive switch in `SessionPhase.swift` gets an explicit arm:
`isActive` → `true` (shields up, same reasoning as `.fitnessConsequenceActive`);
`isRunningFocusSession` → `false` (clock has stopped, mirrors
`.fitnessConsequenceActive`'s own doc comment reasoning exactly);
`shieldsUp` → `true`; `carriesLiveActivity` → `false` (same restraint rationale
as `.fitnessConsequenceActive` — no Lock Screen countdown for a hold the member
didn't choose to watch); `isTerminal` → `false`; `isExitChainGate` → `false`
(it has its OWN exit method, `endBindingHoldEarly()`, not the three exit-chain
gates).

```swift
// Tithe/Services/ShieldEnforcementService.swift — additive overload
func startMonitoring(durationMinutes: Int, holdAllowanceMinutes: Int = 0) {
    let schedule = makeSchedule(durationMinutes: durationMinutes, holdAllowanceMinutes: holdAllowanceMinutes)
    do {
        try DeviceActivityCenter().startMonitoring(Self.activityName, during: schedule)
    } catch {
        TitheLog.session.error("DeviceActivityCenter.startMonitoring failed: \(error)")
    }
}

/// Pads intervalEnd past durationMinutes by holdAllowanceMinutes — the exact
/// shape CalendarService.registeredIntervalEnd already uses for D19's padded
/// calendar intervals (CalendarService.swift:319-341). Zero allowance
/// (default, and every non-Habits caller) reproduces the original schedule
/// byte-for-byte — a regression pin on the existing 4-arg-less call sites.
func makeSchedule(durationMinutes: Int, holdAllowanceMinutes: Int = 0) -> DeviceActivitySchedule {
    let now = Date()
    let end = now.addingTimeInterval(Double((durationMinutes + holdAllowanceMinutes) * 60))
    let calendar = Calendar.current
    let fullComponents: Set<Calendar.Component> = [.era, .year, .month, .day, .hour, .minute, .second]
    return DeviceActivitySchedule(
        intervalStart: calendar.dateComponents(fullComponents, from: now),
        intervalEnd: calendar.dateComponents(fullComponents, from: end),
        repeats: false
    )
}
```

```swift
// Tithe/Services/SessionService.swift — the hook
private func completeNaturally() {
    // BINDING HOOK — before any shield/state teardown. If bound and habits
    // remain unmarked, hold instead of completing. The fitness invariant
    // (SessionService.swift:1267-1270) is UNTOUCHED: this hook fires only on
    // the NATURAL-completion path, never inside chooseFitnessEarnBack's
    // earn-back deadline logic.
    if habitsService.isBound(), habitsService.unmarkedTodayCount() > 0 {
        let scheduledEnd = loadScheduledEnd() ?? Date()
        let holdDeadline = scheduledEnd.addingTimeInterval(Double(Self.bindingHoldAllowanceMinutes * 60))
        AppGroup.defaults.set(holdDeadline.timeIntervalSince1970, forKey: AppGroup.Keys.sessionBindingHoldDeadline)
        stopTimer()
        remainingSeconds = 0
        phase = .sessionBindingHold(scheduledEnd: scheduledEnd, holdDeadline: holdDeadline)
        return
    }
    // ... existing body unchanged (shields clear, record written, .completed)
}

/// The founder-confirmed ceiling (Task 12's device tests validate it before
/// this constant is ever read in production). Config flip only — R-H1
/// tightening to 5 minutes or to 0 (post-shield fallback, Step 6) changes
/// this ONE line, never the mechanism.
static let bindingHoldAllowanceMinutes = 10

/// "Lift the shield" once every habit is marked — the app-alive early clear.
/// Mirrors clearShields()'s own idempotency guarantee: calling stopMonitoring
/// here means the extension's later padded intervalDidEnd finds no owner key
/// and no-ops safely (ShieldIntervalArbitration.intervalEndClears legacy
/// branch — unconditional clear against an already-empty store).
func liftBindingHold() {
    guard case .sessionBindingHold = phase else { return }
    guard habitsService.unmarkedTodayCount() == 0 else { return }
    completeNaturally()   // re-enter the unchanged tail: shields clear, record written, .completed
}

/// "End now instead" — spec §4/§6: ALWAYS runs the ordinary early-exit chain,
/// same consequences as any early exit, nothing extra. Deliberately its OWN
/// guard (not requestEarlyExit()'s isRunningFocusSession, which is false
/// here by design — same reasoning .fitnessConsequenceActive documents).
func endBindingHoldEarly() {
    guard case .sessionBindingHold = phase else { return }
    phase = .earlyExitPending
}
```

`tick(scheduledEnd:)` is unchanged — it already calls `completeNaturally()` at
`remaining <= 0`, which now contains the hook. `reconcile()` gains one branch
before its existing `autoComplete` call (line 690-694):

```swift
} else {
    // Session has already expired.
    guard phase != .completed else { return }
    let holdDeadlineInterval = AppGroup.defaults.double(forKey: AppGroup.Keys.sessionBindingHoldDeadline)
    if holdDeadlineInterval > 0 {
        let holdDeadline = Date(timeIntervalSince1970: holdDeadlineInterval)
        if now < holdDeadline, habitsService.unmarkedTodayCount() > 0 {
            // Still inside the padded window — the extension has not fired
            // intervalDidEnd yet, shields are genuinely still up. Re-enter
            // the hold rather than autoComplete.
            phase = .sessionBindingHold(scheduledEnd: scheduledEnd, holdDeadline: holdDeadline)
            return
        }
        // Past the ceiling OR everything got marked while the app was dead —
        // the extension already cleared shields at holdDeadline (or will,
        // imminently). autoComplete's own shieldService.clearShields() call
        // is the existing safe no-op for "already cleared" (comment at
        // SessionService.swift:1590).
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionBindingHoldDeadline)
    }
    autoComplete(scheduledEnd: scheduledEnd)
}
```

`startSession(...)` (line 241) gains one line at its `shieldService.
startMonitoring(durationMinutes:)` call site: pass
`holdAllowanceMinutes: habitsService.isBound() ? Self.bindingHoldAllowanceMinutes : 0`.

**New AppGroup key:** `Tithe/AppGroup.swift`, `Keys` enum:
```swift
static let sessionBindingHoldDeadline = "tithe.session.bindingHoldDeadline"
```

- [ ] **Step 1: Failing tests.**

```swift
func test_completeNaturallyHoldsWhenBoundAndUnmarked() {
    // stub HabitsService: isBound() = true, unmarkedTodayCount() = 2
    sut.simulateTick(scheduledEnd: Date().addingTimeInterval(-1))
    guard case .sessionBindingHold = sut.phase else { XCTFail(); return }
}
func test_completeNaturallyCompletesWhenBoundButAllMarked() {
    // isBound() = true, unmarkedTodayCount() = 0 → .completed, unchanged
}
func test_completeNaturallyCompletesWhenNotBound() {
    // isBound() = false → .completed, regression pin (Phase 1 behavior)
}
func test_liftBindingHoldRefusesWithUnmarkedRemaining() {
    // enter .sessionBindingHold, unmarkedTodayCount() = 1, call liftBindingHold()
    // phase stays .sessionBindingHold
}
func test_endBindingHoldEarlyEntersOrdinaryExitChain() {
    // enter .sessionBindingHold, call endBindingHoldEarly()
    XCTAssertEqual(sut.phase, .earlyExitPending)   // the SAME phase requestEarlyExit() reaches
}
func test_fitnessEarnBackDeadlineUnaffectedByBindingHook() {
    // REGRESSION PIN, SessionService.swift:1267-1270 — chooseFitnessEarnBack's
    // scheduledEnd read is untouched by this task's changes. Enter
    // .fitnessExitDecision, call chooseFitnessEarnBack(), assert the deadline
    // still equals loadScheduledEnd() with NO holdAllowance added.
}
func test_makeScheduleZeroAllowanceMatchesOriginalShape() {
    // regression: makeSchedule(durationMinutes: 25, holdAllowanceMinutes: 0)
    // produces an intervalEnd identical to the pre-Task-13 makeSchedule(durationMinutes: 25)
}
func test_reconcileReentersHoldWithinPaddedWindow() {
    // App-killed path: persist sessionBindingHoldDeadline 5 min in the future,
    // scheduledEnd 1 min in the past, unmarkedTodayCount() = 1. reconcile()
    // → .sessionBindingHold, not autoComplete's .completed.
}
```

- [ ] **Step 2: Run — verify RED.**
- [ ] **Step 3: Implement** exactly the interfaces above.
- [ ] **Step 4: Run — verify GREEN.**
      Mutants: drop the `unmarkedTodayCount() > 0` guard in `completeNaturally`
      (hold fires even when nothing is unmarked) → dies; change
      `endBindingHoldEarly`'s target phase from `.earlyExitPending` to a new
      ad-hoc phase → the "ordinary exit chain" pin dies; add
      `holdAllowanceMinutes` to `chooseFitnessEarnBack`'s `scheduledEnd`
      computation → `test_fitnessEarnBackDeadlineUnaffectedByBindingHook`
      dies (this is the binding regression pin on the UNTOUCHABLE invariant).
- [ ] **Step 5: Screen Interrogation** on the phase machine itself (no view
      yet — Task 18 renders it): every exhaustive switch in `SessionPhase.swift`
      recompiles clean (no `default:` anywhere — a missed arm is a build
      error, not a silent gap, by the file's own existing discipline).
- [ ] **Step 6: The zero-hold / post-shield fallback (config only, exercised if
      Task 12 fails OR the founder rules zero at plan review).** Set
      `bindingHoldAllowanceMinutes = 0`. With allowance 0,
      `makeSchedule`'s padded `intervalEnd` equals the unpadded one — the
      extension clears at the ORIGINAL scheduledEnd exactly as it does today,
      and `completeNaturally`'s hook still holds (`.sessionBindingHold` is
      entered with `holdDeadline == scheduledEnd`, i.e. already past) — so
      "attestation post-shield" falls out of the SAME code path: the shield
      itself never held a millisecond longer, but the member still sees
      `habHold` and attests before the app calls `liftBindingHold()`'s
      already-idempotent teardown. No second implementation.
- [ ] **Step 7: Commit.**

```bash
git add Tithe/Models/SessionPhase.swift Tithe/Services/SessionService.swift \
  Tithe/Services/ShieldEnforcementService.swift Tithe/AppGroup.swift \
  TitheTests/SessionBindingHoldTests.swift
git commit -m "feat(habits): sessionBinding hold hook — padded schedule, gated on R-H1 (Task 12 pass)"
```

### Task 14: habBind

**Files:** Create `Tithe/Screens/Habits/HabitBindView.swift` (pbxproj 4-entry);
Modify `Tithe/Screens/SettingsView.swift:964` (the "N chosen, in the terms" row
value seam Task 10 pinned); CopyBank; Test: create
`TitheTests/HabitBindViewTests.swift` (pbxproj 4-entry).

- [ ] **Step 1: Failing pins.**

```swift
func test_habBindCopyLocked() {
    XCTAssertEqual(CopyBank.HabitBind.eyebrow, "Optional")
    XCTAssertEqual(CopyBank.HabitBind.headline, "Put your habits in the terms.")
    XCTAssertEqual(CopyBank.HabitBind.sub, "The shield holds past the time until you've marked them. Your Tithe stays exactly as you set it.")
    XCTAssertEqual(CopyBank.HabitBind.toggleTitle, "Habits in the terms")
    XCTAssertEqual(CopyBank.HabitBind.onStateLine, "On. Five habits, every session.")
    XCTAssertEqual(CopyBank.HabitBind.offStateLine, "Off. Your Tithe holds the terms alone.")
    XCTAssertEqual(CopyBank.HabitBind.howItReadsEyebrow, "How it reads")
    XCTAssertEqual(CopyBank.HabitBind.factDuringSession, "Nothing changes. The apps you chose stay shielded.")
    XCTAssertEqual(CopyBank.HabitBind.factWhenTimeEnds, "The shield holds until you've marked all five.")
    XCTAssertEqual(CopyBank.HabitBind.factIfEndNow, "The terms you set apply, the same as any early exit.")
    XCTAssertEqual(CopyBank.HabitBind.factWhatTitheSees, "Only that you marked them. It never checks the act.")
    XCTAssertEqual(CopyBank.HabitBind.footnote, "You can end a session early at any time. The terms you set still apply.")
}
func test_bindingOffByDefaultConfigPin() {
    // Global Constraints pin: a fresh HabitsService.isBound() reads false
    // with no prior setBound() call — SchemaV5.UserProfile.habitsBound
    // defaults false at the model level (SchemaV5Tests already covers the
    // model; this pin covers the SCREEN's initial toggle state)
    let view = HabitBindView()
    XCTAssertFalse(view.initialToggleState)
}
```

- [ ] **Step 2: Run — verify RED.**
- [ ] **Step 3: Implement.** Toggle row (`TitheColors.Habits.cellBg`, 18px
      radius, 52×32 pill switch, on = `.accent` track/`.accentInk` knob, off =
      `.cellBgAlt` track/`.rail` knob, 220ms), four fact rows (118px key
      column, `inkFaintest` 14px key / 15.5px/500 value), CTA label follows
      switch state ("Keep it on" / "Leave it off"), footnote. On CTA:
      `habitsService.setBound(toggleState)`, navigate back to `habView`
      (`habViewBound` — Task 15 — renders on return since `isBound()` now
      reads true). Update `SettingsView.swift:964`'s "Manage habits" row: when
      `habitsService.isBound()`, append `", 5 chosen, in the terms"` (or the
      member's actual habit count) per WORTHY_HABITS.md §9's noted value
      string — still ONE line inside the already-owned `habitsSection`.
- [ ] **Step 4: Run — verify GREEN.**
      Mutant: CTA writes `setBound(true)` unconditionally regardless of toggle
      position → a `test_ctaWritesCurrentToggleState` pin dies.
- [ ] **Step 5: Commit.**

```bash
git add Tithe/Screens/Habits/HabitBindView.swift Tithe/Screens/SettingsView.swift \
  Tithe/Utilities/CopyBank.swift TitheTests/HabitBindViewTests.swift
git commit -m "feat(habits): habBind — opt-in toggle, off-by-default config pin"
```

### Task 15: habViewBound

**Files:** Modify `Tithe/Screens/Habits/HabitsView.swift` (activate the inert
invitation-row seam from Task 5); CopyBank; Test: extend `HabitsViewTests.swift`.

- [ ] **Step 1: Failing pin.**

```swift
func test_boundStatusCellReplacesInvitationRow() {
    XCTAssertEqual(CopyBank.HabitsView.boundStatusTitle, "In the terms")
    XCTAssertEqual(CopyBank.HabitsView.boundStatusSub, "The shield holds past the time until all five are marked.")
    XCTAssertEqual(CopyBank.HabitsView.changeCTA, "Change")
}
```

- [ ] **Step 2: Run — verify RED.**
- [ ] **Step 3: Implement.** Replace `HabitsView`'s inert invitation row with a
      live conditional: `habitsService.isBound() ? statusCell :
      invitationRow`. `statusCell` — `cellBgAlt`, 16px radius, title/sub,
      quiet "Change" → `HabitBindView()` (now a real destination, Task 14
      landed it). Remove the `// TODO(Phase 2...)` comment from Task 5.
- [ ] **Step 4: Run — verify GREEN.**
      Mutant: `isBound()` check inverted (status cell shows when NOT bound) →
      dies.
- [ ] **Step 5: Commit.**

```bash
git add Tithe/Screens/Habits/HabitsView.swift Tithe/Utilities/CopyBank.swift \
  TitheTests/HabitsViewTests.swift
git commit -m "feat(habits): habViewBound — status cell replaces the Phase-1 inert invitation row"
```

### Task 16: clarHabitsBound + homeActiveBound (Ruling-staged)

**Files:** Modify `Tithe/Screens/Habits/DashboardHabitCard.swift`
(clarHabitsBound — Habits-owned, direct edit); Create
`Tithe/Screens/Habits/HomeHabitsChipContent.swift` (pbxproj 4-entry — the
CONTENT view, Habits-owned); Create (NOT merge) a Ruling proposal file
`.planning/rulings/2026-08-31-homeActiveBound-mount-request.md` describing the
exact one-line diff TABS-SURFACES must apply to
`Tithe/Screens/Home/HomeComponents.swift`'s `HomeActiveHero` — this task does
NOT touch `HomeComponents.swift` or `HomeView.swift` (hard border, §8); CopyBank;
Test: create `TitheTests/HomeHabitsChipContentTests.swift` (pbxproj 4-entry).

**Why staged, not merged:** `HomeActiveHero`/`HomeTermsPair` live in
`HomeComponents.swift`, which spec §8 assigns to TABS ("everything else
including the shells"). WORTHY_HABITS.md §5.18-19 needs a THIRD cell mounted
inside `HomeActiveHero.body` — a shell change. Per Global Constraints, that is a
Ruling, not a HABITS edit.

- [ ] **Step 1: Failing pins (Habits-owned pieces only).**

```swift
func test_clarHabitsBoundFootnoteSwap() {
    XCTAssertEqual(CopyBank.ClarHabits.boundFootnote, "In the terms. The shield holds past the time until all five are marked.")
}
func test_homeChipContentCopy() {
    XCTAssertEqual(CopyBank.HomeHabitsChip.caption, "habits to mark before the shield lifts")
}
```

- [ ] **Step 2: Run — verify RED.**
- [ ] **Step 3: Implement `clarHabitsBound`** — `DashboardHabitCard`'s
      footnote swaps to `CopyBank.ClarHabits.boundFootnote` when
      `habitsService.isBound()`, everything else (rows, header, "All habits"
      link) identical to the unbound card. **Implement
      `HomeHabitsChipContent`** — a small, fully self-contained view matching
      the existing `HomeTermsPair` tile's exact visual contract (1px
      `rgba(245,241,234,0.20)` border, 16px radius,
      `rgba(30,21,20,0.38)` + 14px backdrop blur — copy `HomeTermsPair`'s
      `tile(value:caption:)` private helper's styling into this new file
      since it cannot import a private method from a file this lane doesn't
      own) rendering figure (`"\(count)"`, 17px/700, tabular-nums) +
      `CopyBank.HomeHabitsChip.caption`, taking `count: Int` as its only
      parameter — zero dependency on `SessionService`/`HomeView` state, so
      TABS can mount it with a single argument.
- [ ] **Step 4: Write the Ruling proposal doc** —
      `.planning/rulings/2026-08-31-homeActiveBound-mount-request.md`:
      states the exact diff TABS applies at `HomeComponents.swift:333-336`
      (inside `HomeActiveHero.body`, after the existing `HomeTermsPair` block):
      ```swift
      if let habitsRemainingCount {
          Spacer().frame(height: 10)
          HomeHabitsChipContent(count: habitsRemainingCount)
      }
      ```
      plus one new optional parameter on `HomeActiveHero`:
      `var habitsRemainingCount: Int? = nil`, and the one-line call-site change
      in `HomeView.swift:713-714`'s `HomeActiveHero(...)` construction to pass
      `habitsRemainingCount: sessionService.phase.isBoundHoldEligible ?
      habitsService.unmarkedTodayCount() : nil` (or TABS' own equivalent —
      the doc proposes, TABS decides the exact call-site wiring since it owns
      that file). Recorded in
      `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` as a new open item under a
      dated addendum, not silently assumed adopted.
- [ ] **Step 5: Run — verify GREEN** (Habits-owned pieces only; the mount
      itself is NOT testable from this worktree — `HomeHabitsChipContentTests`
      covers the standalone view's rendering/copy only, not its mount point).
      Mutant: `boundFootnote` swap condition inverted → dies.
- [ ] **Step 6: Commit.**

```bash
git add Tithe/Screens/Habits/DashboardHabitCard.swift Tithe/Screens/Habits/HomeHabitsChipContent.swift \
  .planning/rulings/2026-08-31-homeActiveBound-mount-request.md Tithe/Utilities/CopyBank.swift \
  TitheTests/HomeHabitsChipContentTests.swift
git commit -m "feat(habits): clarHabitsBound + homeActiveBound content (mount staged as a Ruling)"
```

### Task 17: habHold + habHoldClear

**Files:** Create `Tithe/Screens/Habits/HabitHoldView.swift` (pbxproj 4-entry);
CopyBank; Test: create `TitheTests/HabitHoldViewTests.swift` (pbxproj 4-entry) —
the judgment-vocabulary ban pin (Global Constraints) gets its first
screen-specific enforcement here, since this is the screen the spec explicitly
calls out ("Never: 'incomplete', 'failed'...").

- [ ] **Step 1: Failing pins.**

```swift
func test_habHoldCopyLocked() {
    XCTAssertEqual(CopyBank.HabitHold.eyebrow, "Shield holding")
    XCTAssertEqual(CopyBank.HabitHold.captionPlural, "habits left to mark")
    XCTAssertEqual(CopyBank.HabitHold.captionSingular, "habit left to mark")
    XCTAssertEqual(CopyBank.HabitHold.line, "The time is done. Your habits are still in the terms.")
    XCTAssertEqual(CopyBank.HabitHold.footnote, "Marked on your word. Tithe never checks.")
    XCTAssertEqual(CopyBank.HabitHold.liftCTA, "Lift the shield")
    XCTAssertEqual(CopyBank.HabitHold.endNowCTA, "End now instead")
    XCTAssertEqual(CopyBank.HabitHold.clearLine, "All five marked. The shield can lift.")
}
func test_captionSingularAtExactlyOne() {
    XCTAssertEqual(HabitHoldView.caption(remaining: 1), CopyBank.HabitHold.captionSingular)
    XCTAssertEqual(HabitHoldView.caption(remaining: 2), CopyBank.HabitHold.captionPlural)
}
func test_liftCTAInertUntilZero() {
    XCTAssertFalse(HabitHoldView.canLift(remaining: 1))
    XCTAssertTrue(HabitHoldView.canLift(remaining: 0))
}
func test_judgmentVocabularyBanOnHoldScreen() {
    // source-scan HabitHoldView.swift + CopyBank.HabitHold for the banned list
    // (Global Constraints) — belt-and-suspenders on top of the file-wide pin
}
```

- [ ] **Step 2: Run — verify RED.**
- [ ] **Step 3: Implement.** Eyebrow, hero figure (68px/700 tabular-nums,
      `remainingCount`), singular/plural caption, line, tappable habit list
      (no tenure column — reuse `habView`'s row treatment minus the tenure
      text), footnote. CTA `liftCTA` — inert (`cellBgAlt`/`inkQuiet`) until
      `remaining == 0`, calls `sessionService.liftBindingHold()` (Task 13).
      Always-available quiet `endNowCTA` — calls
      `sessionService.endBindingHoldEarly()` (Task 13), which is the ONLY
      call this button makes: no penalty copy, no extra confirmation beyond
      whatever the ordinary `.earlyExitPending` chain already shows (spec
      §6/§4: "costs nothing beyond the terms the member already set").
      `habHoldClear`: same view, `line` swaps to `clearLine` when
      `remaining == 0`, `liftCTA` goes live — NOT a separate file, a
      conditional inside `HabitHoldView` (mirrors `habNone`/`habAll` being
      one view with conditional content, established in Task 5/6).
- [ ] **Step 4: Run — verify GREEN.**
      Mutants: `caption(remaining:)` returns plural at `remaining == 1` →
      dies; `liftCTA` callable at `remaining == 1` → dies; `endNowCTA` routes
      through a NEW consequence path instead of `endBindingHoldEarly()` →
      the "ordinary exit chain" pin (also checked in Task 13) dies here too
      at the UI call-site level.
- [ ] **Step 5: Screen Interrogation.** Purpose: the hold's own screen —
      member sees exactly what's outstanding and has an always-visible way
      out. Flows: mark a habit from the list (writes through
      `HabitsService`, live-updates `remaining`), tap `liftCTA` (only when
      zero), tap `endNowCTA` (always). Empty/denied/offline: N/A — no
      network call on this screen at all (attestation-only). WIRING-FLAG:
      none.
- [ ] **Step 6: Commit.**

```bash
git add Tithe/Screens/Habits/HabitHoldView.swift Tithe/Utilities/CopyBank.swift \
  TitheTests/HabitHoldViewTests.swift
git commit -m "feat(habits): habHold + habHoldClear — judgment-vocabulary ban pin enforced"
```

### Task 18: habLifted

**Files:** Create `Tithe/Screens/Habits/HabitLiftedView.swift` (pbxproj
4-entry); Modify wiring so `liftBindingHold()`'s `.completed` transition
routes here instead of the plain `SessionCompleteView` when the just-ended
session was bound (a `wasBindingHold: Bool` flag threaded through, or a
dedicated `.completed(wasBindingHold: Bool)` — see Step 3 for the
non-invasive choice); CopyBank; Test: create `TitheTests/HabitLiftedViewTests.swift`
(pbxproj 4-entry).

- [ ] **Step 1: Failing pins.**

```swift
func test_habLiftedCopyLocked() {
    XCTAssertEqual(CopyBank.HabitLifted.headline, "The shield lifts.")
    XCTAssertEqual(CopyBank.HabitLifted.sub, "Five habits marked, on your word. Nothing redirected.")
    XCTAssertEqual(CopyBank.HabitLifted.reclaimedCaption, "reclaimed")
    XCTAssertEqual(CopyBank.HabitLifted.doneCTA, "Done")
}
func test_noCelebrationMotionOnLiftedScreen() {
    // source-scan: no .scaleEffect/.confetti/spring animation curve in
    // HabitLiftedView.swift — dissolve-only per CLAUDE.md Animation Rules,
    // doubly true here per spec §6 ("never the trophy")
}
```

- [ ] **Step 2: Run — verify RED.**
- [ ] **Step 3: Implement.** Rather than a new `SessionPhase` case (the
      existing `.completed` already routes to `SessionCompleteView` — adding
      a SECOND terminal case for the same money-state would duplicate the
      exhaustive-switch surface Task 13 just finished threading through six
      switches for no product reason), thread a `@Published private(set) var
      lastCompletionWasBindingHold: Bool = false` on `SessionService`, set
      `true` only inside `liftBindingHold()` immediately before it calls
      `completeNaturally()`, reset `false` in `returnToIdle()`. The
      `.completed` presentation site (wherever `TitheApp`/the root view
      switches on `phase == .completed`) branches on this flag:
      `HabitLiftedView` when true, `SessionCompleteView` when false. Hero
      (68px/700, `"\(hours)h \(minutes)m"` + `reclaimedCaption`), headline,
      sub (locked verbatim, no template — always exactly 5 for v1 since pace
      max is `ambitious` = 6 and the design's own copy hardcodes "Five" for
      the shipped default pace; if the member's pace was `ambitious` (6) or
      `gentle` (4) the count must NOT hardcode "Five" — build
      `CopyBank.HabitLifted.sub(count:)` as a template even though the one
      pinned test above uses the pace-5 case, to avoid shipping a false claim
      for gentle/ambitious members. This is a REAL bug the literal design
      copy would ship if transcribed verbatim without this generalization —
      flag it as a WIRING-FLAG resolved in-slice, not deferred).
      `doneCTA` → `sessionService.returnToIdle()` → Home.
- [ ] **Step 4: Run — verify GREEN.**
      Mutant: `lastCompletionWasBindingHold` not reset in `returnToIdle()` →
      the NEXT ordinary (unbound) session's completion wrongly shows
      `HabitLiftedView` → a `test_flagResetsOnReturnToIdle` pin dies.
- [ ] **Step 5: Commit.**

```bash
git add Tithe/Screens/Habits/HabitLiftedView.swift Tithe/Services/SessionService.swift \
  Tithe/Utilities/CopyBank.swift TitheTests/HabitLiftedViewTests.swift
git commit -m "feat(habits): habLifted — generalized habit count (WIRING-FLAG: pace-aware sub)"
```

### Task 19: Fitness-invariant + binding regression suite

**Files:** No production changes; Test: extend `TitheTests/
SessionBindingHoldTests.swift`, add `TitheTests/CoreLoopPhaseTests.swift`
coverage for the six new exhaustive-switch arms (that file already exists per
the core-loop-rebuild plan and is the house home for `SessionPhase` table
pins).

- [ ] **Step 1: Failing pins** — the full `SessionPhase.sessionBindingHold`
      row across all six properties (`isActive == true`, `isRunningFocusSession
      == false`, `shieldsUp == true`, `carriesLiveActivity == false`,
      `isTerminal == false`, `isExitChainGate == false`), as a single
      parameterized table test matching the file's existing style.
- [ ] **Step 2: Run — verify RED.**
- [ ] **Step 3: No implementation — Task 13 already shipped it.** This task
      exists solely to give the phase table its OWN pin file (house
      convention: `CoreLoopPhaseTests` is the canonical home, not buried
      inside `SessionBindingHoldTests`), matching how every other phase case
      is pinned there.
- [ ] **Step 4: Run — verify GREEN** (already green from Task 13 — this
      confirms it from the canonical test home, catching any future edit to
      `SessionPhase.swift` that forgets this arm).
      Mutant: flip `carriesLiveActivity` for `.sessionBindingHold` to `true` →
      dies (guards the "no Lock Screen countdown for the hold" product
      decision from silent drift).
- [ ] **Step 5: Commit.**

```bash
git add TitheTests/CoreLoopPhaseTests.swift
git commit -m "test(habits): sessionBindingHold — canonical CoreLoopPhaseTests table row"
```

### Task 20: Phase 2 close-out — floor + full matrix

**Files:** Modify `scripts/ship-check.sh`; Modify
`.planning/DESIGN-COVERAGE-MATRIX-2026-08-31.md`.

- [ ] **Step 1: Full iOS suite for all Habits classes** (Phase 1 + Phase 2),
      `-resultBundlePath` pinned, `xcresulttool` for authoritative count.
- [ ] **Step 2: Read current `MIN_IOS_TESTS` yourself; bump by exactly this
      phase's delta**, house comment naming the lane/files/mutants.
- [ ] **Step 3: Screenshot walk** of the remaining 7 nodes (`habBind`,
      `habViewBound`, `clarHabitsBound`, `homeActiveBound` — content only,
      via a temporary host harness since the real mount is Ruling-pending —
      `habHold`, `habHoldClear`, `habLifted`), standard + AX5, both grounds.
      Update the matrix: HABITS row → 22/22 DESIGN-BUILT (or 21/22 if
      `homeActiveBound`'s TABS-side mount hasn't landed yet — record which,
      do not claim DB for a screen this lane cannot itself render end-to-end).
- [ ] **Step 4: Commit.**

```bash
git add scripts/ship-check.sh .planning/DESIGN-COVERAGE-MATRIX-2026-08-31.md
git commit -m "chore(gate): Habits Phase 2 — floor bump + remaining nodes to DESIGN-BUILT"
```

---

## Task 21: Final Gate

- [ ] Full suite (pinned `xcresult`), floors re-read + bumped in a
      `chore(gate)` commit if any task left a delta uncounted, ship-check
      PASS.
- [ ] Screenshot walk: all 22 HABITS nodes, standard + AX5, both grounds
      (`showThirds` where the house convention uses it); per-screen
      WIRING-FLAG roll-up from every task's interrogation seat (Tasks 5, 9,
      17 explicitly ran one; note any carried from Task 18's pace-aware-sub
      finding as RESOLVED, not open).
- [ ] Confirm the four naming/vocabulary pins (attestation-only, custom-text
      isolation, judgment-vocabulary ban, sessionBinding naming guard) all
      still pass against the FULL diff, not just their landing task's diff —
      a later task editing a Habits file could reintroduce a violation
      another pin doesn't cover.
- [ ] Confirm the fitness invariant regression pin
      (`test_fitnessEarnBackDeadlineUnaffectedByBindingHook`) passes.
- [ ] Update `.planning/DESIGN-COVERAGE-MATRIX-2026-08-31.md`: HABITS 22/22
      (or 21/22 + the Ruling's status, per Task 20 Step 3's honesty
      requirement).
- [ ] **STOP — founder gate before merge.**

## Failure modes

| Codepath | Failure | Guard |
|---|---|---|
| Quiz Q1 gate | 2-4 cap silently reintroduced | `test_canProceedFromWhatMattersRequiresOnlyOne` |
| Custom habit | text leaks to a non-author surface | source-scan isolation pin, re-run every later task |
| Binding hook | fires when nothing is unmarked (unnecessary hold) | `test_completeNaturallyCompletesWhenBoundButAllMarked` |
| Binding hook | fitness earn-back deadline gains the hold allowance | `test_fitnessEarnBackDeadlineUnaffectedByBindingHook` (SessionService.swift:1267-1270) |
| habHold | "End now instead" triggers extra consequence copy/logic | `endBindingHoldEarly` targets `.earlyExitPending` only, pinned |
| Padded schedule | non-Habits callers of `makeSchedule`/`startMonitoring` change shape | `test_makeScheduleZeroAllowanceMatchesOriginalShape` |
| habLifted | hardcodes "Five" for gentle(4)/ambitious(6) pace members | `CopyBank.HabitLifted.sub(count:)` template, WIRING-FLAG resolved Task 18 |
| Schema | SchemaV5 forked twice (Habits + Tabs) | Task 2 Step 1 coordination check |
| homeActiveBound | merged directly into a TABS-owned file | Task 16 stages a Ruling doc instead |

## Parallelization

Sequential within Phase 1 (shared `CopyBank`/`HabitsService`/token dependencies).
Phase 2 is sequential after Phase 1 AND gated as a block behind Task 12. Lane
TABS-SURFACES runs concurrently in its own worktree; this lane touches only the
files listed in Global Constraints' hard-border paragraph, plus the one Ruling
proposal doc (never a TABS-owned `.swift` file) for the homeActiveBound mount.

## Self-review (writing-plans skill)

- **Spec coverage:** R-H1 (§2) → Task 12 gate + Task 13 Step 6 fallback. §3
  custom-habit isolation → Task 2 (sync boundary) + Task 8 (write boundary,
  first real enforcement). §4 sessionBinding naming guard + "End now instead"
  → Task 13 (`endBindingHoldEarly`) + Task 17 (UI call-site). §5 all 22
  screens → Tasks 3-9, 14-18 (one task per node cluster, verified against the
  §5/§6 node list). §6 engine (unchanged `HabitRecommendationEngine`,
  `sessionHoldActive` derivation) → confirmed unchanged in "What already
  exists," derivation reproduced in Task 13's hook. §7 testing pins → each
  named explicitly in Global Constraints and re-cited at its landing task.
  §8 hard border → Global Constraints paragraph + Task 16's Ruling-staging.
  §9 refusals → Task 12's STOP gate, Task 8's isolation pin, Task 14's
  off-by-default pin. No spec section found without a task.
- **Placeholder scan:** every step carries real file paths, real existing
  line numbers (verified via `grep`/`Read` during recon, not assumed), and
  runnable code — no "TBD," no "add appropriate handling," no
  "similar to Task N" without the actual code repeated. The one deliberately
  narrower scope is Task 20 Step 3's `homeActiveBound` screenshot, which is
  honestly qualified as "content only... via a temporary host harness" rather
  than claimed as the real mount.
- **Type consistency:** `HabitRecord`/`HabitCompletionRecord` (Task 2) are the
  ONLY types Tasks 5-18's view code reads from `HabitsService` — no task
  reaches back into `SchemaV3.WorthyHabit` directly after Task 2 lands.
  `habitsBound`/`isBound()`/`setBound()` naming is consistent from Task 2
  through Task 16. `bindingHoldAllowanceMinutes`/`holdAllowanceMinutes`/
  `sessionBindingHoldDeadline` names match exactly between `SessionService`,
  `ShieldEnforcementService`, and `AppGroup.Keys` across Task 13's own
  interfaces. `endBindingHoldEarly()`/`liftBindingHold()` are the two, and
  only two, exit points from `.sessionBindingHold` — no task introduces a
  third. Fixed one drift during review: Task 17's original draft called the
  lift method `liftShield()`; renamed to `liftBindingHold()` to match Task 13.
