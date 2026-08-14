# Audit Persistence Implementation Plan (ruling G2)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the algorithm audit's closing promise true — the member's platforms, ratings and commitments persist, restore on re-entry, and are retrievable later.

**Architecture:** One `Codable` value (`AuditResult`) written through one store (`AuditResultStore`, App Group JSON, the `PresetStore` shape), saved at the single moment the audit completes, restored when `AuditFlowView` appears. The view keeps its `@State` — the store hydrates it, so the flow's own logic is untouched.

**Tech Stack:** Swift, App Group `UserDefaults`, `Codable`, XCTest.

---

## Why this exists

`AuditFlowView` (`Tithe/Screens/AuditFlowView.swift:12`) closes at `:182` with:

> "Your audit is saved. You can revisit it, or run it again, whenever your patterns shift."

Nothing saves anything. Its four pieces of member input live in `@State` (`:20-25`) and die when the screen changes; `OnboardingContainerView` applies `.id(state.currentScreen)`, so re-entry rebuilds the view at `.intro`. Founder ruling D14 made this worse in practice: the Threshold's Back now lands on `.theDeal`, so a member who backs up and comes forward re-walks the audit from scratch, having been told it was kept.

This is the false-claim class this codebase keeps closing (the privacy-page cuts, the fabricated 60-hour standard, the "SHIPPED" imagery labels). Founder ruling **G2**: persist it and build the save mechanism.

## The state that must survive

From `AuditFlowView.swift:20-25`:

| `@State` | Type | Meaning |
|---|---|---|
| `selectedPlatforms` | `Set<String>` | platform names chosen in A2 |
| `ratings` | `[String: [Int]]` | platform name → per-statement rating (`-1` = unset) |
| `commitments` | `Set<String>` | commitments chosen in A4 |
| `step`, `ratingIndex` | navigation | **not** persisted — position is not a result |

## File structure

```
Tithe/Models/AuditResult.swift            ← NEW: the Codable value (Task 1)
Tithe/Services/AuditResultStore.swift     ← NEW: load/save/clear (Task 2)
Tithe/AppGroup.swift                      ← MODIFY: one key (Task 2)
Tithe/Screens/AuditFlowView.swift         ← MODIFY: save on complete, restore on appear (Task 3)
Tithe/OnboardingState.swift               ← MODIFY: reset() purges the audit (Task 4)
Tithe/Services/OnboardingStore.swift      ← MODIFY: clear() purges the audit (Task 4)
TitheTests/AuditResultStoreTests.swift    ← NEW (Tasks 1, 2, 4)
```

---

### Task 1: `AuditResult` — the value

**Files:** Create `Tithe/Models/AuditResult.swift`; Test `TitheTests/AuditResultStoreTests.swift`

- [ ] **Step 1: Write the failing tests**

```swift
import XCTest
@testable import Tithe

final class AuditResultStoreTests: XCTestCase {

    func testAResultRoundTripsEveryPieceOfMemberInput() throws {
        let result = AuditResult(
            selectedPlatforms: ["Instagram", "TikTok"],
            ratings: ["Instagram": [2, 0, 1], "TikTok": [1, 1, 2]],
            commitments: ["Mornings"],
            completedAt: Date(timeIntervalSince1970: 1_760_000_000)
        )
        let data = try JSONEncoder().encode(result)
        let back = try JSONDecoder().decode(AuditResult.self, from: data)
        XCTAssertEqual(back, result,
                       "every piece of what the member told us survives the trip — that is the whole promise")
    }

    func testAResultKnowsWhetherItHasAnythingToRestore() {
        XCTAssertFalse(AuditResult.empty.isRestorable,
                       "an empty result must not masquerade as a saved audit")
        XCTAssertTrue(AuditResult(selectedPlatforms: ["X"], ratings: [:], commitments: [],
                                  completedAt: Date()).isRestorable)
    }
}
```

- [ ] **Step 2: Run — expect `cannot find 'AuditResult' in scope`**

```bash
TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-audit" \
xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17' \
  -only-testing:TitheTests/AuditResultStoreTests -derivedDataPath "$TITHE_DD" \
  COMPILATION_CACHE_ENABLE_CACHING=NO 2>&1 | tail -15
```

- [ ] **Step 3: Implement**

```swift
import Foundation

/// What the member told the algorithm audit. Persisted so the flow's closing
/// sentence — "Your audit is saved" — is true (founder ruling G2). Navigation
/// position is deliberately absent: where they were is not a result.
struct AuditResult: Codable, Equatable {
    var selectedPlatforms: Set<String>
    /// platform name -> per-statement rating; -1 means unset, the same
    /// sentinel `AuditFlowView` uses in memory.
    var ratings: [String: [Int]]
    var commitments: Set<String>
    var completedAt: Date

    static let empty = AuditResult(selectedPlatforms: [], ratings: [:],
                                   commitments: [], completedAt: .distantPast)

    /// True when there is something worth putting back on screen. An empty
    /// result is not a saved audit — restoring one would show a member their
    /// "saved" audit as a blank checklist.
    var isRestorable: Bool { !selectedPlatforms.isEmpty }
}
```

- [ ] **Step 4: Run — expect PASS (2 tests)**

- [ ] **Step 5: Mutation-verify** — make `isRestorable` return `true` unconditionally; expect `testAResultKnowsWhetherItHasAnythingToRestore` to fail on the empty case. Revert by inverse edit; `git status` clean.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Models/AuditResult.swift TitheTests/AuditResultStoreTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(audit): AuditResult — the value the audit's promise refers to"
```

---

### Task 2: `AuditResultStore` — one door to disk

**Files:** Create `Tithe/Services/AuditResultStore.swift`; Modify `Tithe/AppGroup.swift`; Test (append) `TitheTests/AuditResultStoreTests.swift`

Follow `PresetStore` (`Tithe/Services/PresetStore.swift:6`) exactly — same shape, same App Group defaults, same JSON encoding.

- [ ] **Step 1: Add the key** in `AppGroup.Keys`, beside the other member-data keys:

```swift
/// The algorithm audit's saved result (founder ruling G2). MEMBER DATA —
/// purged by OnboardingStore.clear() and OnboardingState.reset() (task #42's
/// deletion inventory).
static let auditResult = "tithe.audit.result"
```

- [ ] **Step 2: Write the failing tests** (append to the same file)

```swift
    func testAnEmptyStoreReturnsNilNotAnEmptyAudit() {
        let store = AuditResultStore(defaults: Self.freshDefaults())
        XCTAssertNil(store.load(),
                     "no saved audit is nil — never an empty result the UI would render as saved")
    }

    func testSavedResultLoadsBackIdentically() {
        let defaults = Self.freshDefaults()
        let store = AuditResultStore(defaults: defaults)
        let result = AuditResult(selectedPlatforms: ["Reddit"], ratings: ["Reddit": [0, 2]],
                                 commitments: ["Evenings"], completedAt: Date(timeIntervalSince1970: 1))
        store.save(result)
        XCTAssertEqual(store.load(), result)
    }

    func testClearRemovesTheAudit() {
        let defaults = Self.freshDefaults()
        let store = AuditResultStore(defaults: defaults)
        store.save(AuditResult(selectedPlatforms: ["X"], ratings: [:], commitments: [], completedAt: Date()))
        store.clear()
        XCTAssertNil(store.load(), "clear() is the deletion path — a survivor here is member data left standing")
    }

    private static func freshDefaults() -> UserDefaults {
        let suite = UserDefaults(suiteName: "audit.tests.\(UUID().uuidString)")!
        return suite
    }
```

- [ ] **Step 3: Run — expect `cannot find 'AuditResultStore'`**

- [ ] **Step 4: Implement**

```swift
import Foundation

/// The one door between `AuditResult` and disk. Mirrors `PresetStore`: App
/// Group defaults, JSON, no observation. Injectable defaults so tests never
/// touch the real suite.
struct AuditResultStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = AppGroup.defaults) {
        self.defaults = defaults
    }

    func save(_ result: AuditResult) {
        guard let data = try? JSONEncoder().encode(result) else { return }
        defaults.set(data, forKey: AppGroup.Keys.auditResult)
    }

    /// nil when nothing was ever saved, and nil when the blob cannot be
    /// decoded — a corrupt audit is no audit, never a half-restored one.
    func load() -> AuditResult? {
        guard let data = defaults.data(forKey: AppGroup.Keys.auditResult) else { return nil }
        return try? JSONDecoder().decode(AuditResult.self, from: data)
    }

    func clear() {
        defaults.removeObject(forKey: AppGroup.Keys.auditResult)
    }
}
```

- [ ] **Step 5: Run — expect PASS (6 tests total in the file once Step 6a's freeze test lands; 5 before it)**

- [ ] **Step 6: Mutation-verify** — change `load()` to `?? AuditResult.empty` (never nil); expect `testAnEmptyStoreReturnsNilNotAnEmptyAudit` to fail. Revert.

- [ ] **Step 6a: Freeze the persistence keys** (added 2026-08-13 from Task 1's review).

`AuditResult` is keyed by **member-visible display strings**: `selectedPlatforms`
holds `AuditContent.Platform.name`, rendered as UI at `AuditFlowView.swift:91`
and `:116`; `ratings` is keyed by that same string; `commitments` holds
`Commitment.title`, which are full sentences of copy ("Turn off their
notifications"). This is the moment those strings become persisted data.

The failure has a named trigger and no symptom: a copy editor renames `"X"` to
`"X (Twitter)"`, or softens a commitment title. On next launch the filter at
`AuditFlowView.swift:28` drops that platform and `commitments.contains(c.title)`
(`:162`) returns false — so the member's saved answers render as unchecked boxes.
No error, no migration, no log line. **This repo revises copy constantly**, which
is exactly why a rename must fail a named test instead of orphaning a member's
data. (Say it that way in the test's own comment too — it fails the *suite*, not
the build. A sentence overstating the strength of a guarantee, sitting inside the
test that provides it, is this lane's own defect class in miniature.)

```swift
func testAuditContentStringsAreFrozenPersistenceKeys() {
    // These strings are dictionary keys and Set members inside a member's saved
    // AuditResult. Renaming one silently orphans their answers — change this
    // list only alongside a migration.
    XCTAssertEqual(AuditContent.platforms.map(\.name),
                   ["Instagram", "TikTok", "YouTube", "X", "Reddit"])
    XCTAssertEqual(AuditContent.commitments.map(\.title), [
        "Turn off their notifications", "Move them off the home screen",
        "Grayscale during a session", "Log out after each session",
    ])
}
```

Verify both literal lists against `AuditContent` before pinning them — copy them
from the source, do not trust this plan's transcription. Mutation-verify by
renaming one platform and confirming the test names it.

The larger fix — a stable `id` on `Platform`/`Commitment` separate from display
text — is the correct end state but changes a shipped content type and is a
founder call. Record it as a follow-on task; do not do it here.

- [ ] **Step 6b: Carry Task 1's two accepted minors.**
  1. Add the house deletion-inventory marker to `AuditResult`'s doc comment, which
     is currently the only type holding member data without one (compare
     `AppGroup.swift:124-127`, `OnboardingStore.swift:334-338`). **Write it in the
     tense the code is actually in.** An earlier draft of this step said "Purged
     by `OnboardingState.reset()`" — that wiring is Task 4 and does not exist yet,
     so shipping it would plant a false deletion guarantee *inside the deletion
     inventory itself*, the artifact task #42 reads to determine Delete Account's
     blast radius. A reader of an inventory has no second source to check it
     against. Say `NOT YET PURGED as of this commit — that wiring is Task 4`, and
     state it in **one** place with the other referring to it; two copies of a
     purge claim is the same two-inventories-to-sync failure Task 4 was rewritten
     to eliminate.
  2. Make the round-trip fixture representative: `AuditContent.statements.count`
     is **4**, not 3, and the `-1` unset sentinel is part of the documented
     contract but appears in no test. Change the fixture to
     `["Instagram": [2, 0, 1, -1], "TikTok": [1, 1, 2, 3]]` — the sentinel is then
     pinned for free.

- [ ] **Step 7: Commit**

```bash
git add Tithe/Services/AuditResultStore.swift Tithe/AppGroup.swift Tithe/Models/AuditResult.swift TitheTests/AuditResultStoreTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(audit): AuditResultStore — App Group persistence for the saved audit"
```

---

### Task 3: save on completion, restore on appear

**Files:** Modify `Tithe/Screens/AuditFlowView.swift`

The flow keeps its `@State`. Two edits only.

- [ ] **Step 1: Save at the single completion moment.** In `commitmentsStep`'s continue action — the transition into `.noted`, which is the step whose copy makes the promise — write the result before `go(.noted)`:

```swift
// Founder ruling G2: the next screen says "Your audit is saved." This is
// where that becomes true. Position (step, ratingIndex) is deliberately not
// saved — it is navigation, not a result.
AuditResultStore().save(
    AuditResult(selectedPlatforms: selectedPlatforms,
                ratings: ratings,
                commitments: commitments,
                completedAt: Date())
)
go(.noted)
```

- [ ] **Step 2: Restore on appear.** On the view's root, hydrate `@State` from the store — only when there is something restorable, and only at `.intro` so a mid-flow rebuild never yanks a member backward:

```swift
.onAppear {
    guard step == .intro, let saved = AuditResultStore().load(), saved.isRestorable else { return }
    selectedPlatforms = saved.selectedPlatforms
    ratings = saved.ratings
    commitments = saved.commitments
}
```

- [ ] **Step 3: Pin the two behaviors as pure functions.** The view is review-only by house convention, so extract the decision:

```swift
/// Whether an appearing audit should hydrate from the store. Pure so the
/// rule is pinned; the view calls it.
static func shouldRestore(step: Step, saved: AuditResult?) -> Bool {
    step == .intro && (saved?.isRestorable ?? false)
}
```

Tests (append to `AuditResultStoreTests`):

```swift
    func testRestoreHappensOnlyAtTheStartAndOnlyWithRealContent() {
        let real = AuditResult(selectedPlatforms: ["X"], ratings: [:], commitments: [], completedAt: Date())
        XCTAssertTrue(AuditFlowView.shouldRestore(step: .intro, saved: real))
        XCTAssertFalse(AuditFlowView.shouldRestore(step: .ratings, saved: real),
                       "hydrating mid-flow would yank a member backward into old answers")
        XCTAssertFalse(AuditFlowView.shouldRestore(step: .intro, saved: nil))
        XCTAssertFalse(AuditFlowView.shouldRestore(step: .intro, saved: .empty),
                       "an empty saved result is not a saved audit")
    }
```

`Step` must become non-private (internal) for the test to name it; keep it nested and document why.

- [ ] **Step 4: Run — expect PASS**

- [ ] **Step 5: Mutation-verify** — drop the `step == .intro` term; expect the mid-flow row to fail. Revert.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Screens/AuditFlowView.swift TitheTests/AuditResultStoreTests.swift
git commit -m "feat(audit): save on completion, restore on re-entry — the closing promise is now true"
```

---

### Task 4: deletion inventory (task #42)

**Files:** Modify `Tithe/Services/OnboardingStore.swift`, `Tithe/OnboardingState.swift`

The audit is member data. `SettingsView.swift:443` promises Delete Account removes
"session history, and all associated data" — this task is what makes that true of
the audit.

> **REWRITTEN 2026-08-13 after Task 1's review. The original version of this task
> would have passed while testing nothing that runs.** It asserted against
> `OnboardingStore.clear()`, and mutated `clear()` to prove the pin. But
> `clear()` has **zero production callers** — every call site is in
> `TitheTests/OnboardingStoreTests.swift`. The live path a member actually
> triggers is `OnboardingState.reset()` (`Tithe/OnboardingState.swift:486`),
> called once, from `SettingsView.swift:436`, immediately after
> `authService.deleteAccount()` — and `AuthService.deleteAccount()`
> (`Tithe/Services/AuthService.swift:249`) touches **no App Group defaults at
> all** (Firestore, SwiftData, Keychain, imagery cache only).
> So the purge line on the live path would have shipped untested and unmutated,
> held in place by nothing but a comment telling future editors that two
> inventories must stay in sync. **A deletion guarantee maintained by comment is
> the defect class this whole lane exists to close** — the same shape as "Your
> audit is saved" with nothing saving it.

**Step 1 — collapse the two inventories into one.** Rather than adding the key to
both lists and hoping they stay in sync, make `OnboardingState.reset()` call
`OnboardingStore(defaults:).clear()` and delete its parallel list. One inventory
means a future key can only be forgotten once, and the test below then covers the
live path by construction. Add defaults injection to `OnboardingState` the way
`AuditResultStore` has it if it is not already there.

If — and only if — collapsing turns out to be unsafe (e.g. `reset()` must clear
something `clear()` must not, or ordering matters against SwiftData teardown),
keep both lists, **say in your report exactly what forced that**, and write two
tests and two mutants instead of one, naming `reset()` explicitly in both.

- [ ] **Step 2: Write the failing test against the LIVE path**

```swift
    func testDeletingTheAccountPurgesTheSavedAudit() {
        let defaults = Self.freshDefaults()
        AuditResultStore(defaults: defaults).save(
            AuditResult(selectedPlatforms: ["X"], ratings: [:], commitments: [], completedAt: Date()))

        // reset() is what SettingsView:436 calls after deleteAccount(); clear()
        // has no production callers, so pinning clear() alone pins nothing.
        OnboardingState(defaults: defaults).reset()

        XCTAssertNil(AuditResultStore(defaults: defaults).load(),
                     "task #42: Delete Account must leave no audit standing")
    }
```

- [ ] **Step 3: Run — expect FAIL (the audit survives)**
- [ ] **Step 4: Add `defaults.removeObject(forKey: AppGroup.Keys.auditResult)` to the single surviving inventory**, with a `// task #42 — MEMBER DATA` comment beside its neighbours.
- [ ] **Step 5: Run — expect PASS**
- [ ] **Step 6: Mutation-verify — remove the line and confirm the test fails naming #42.** The mutant must be applied to the code path `reset()` actually executes; if you kept two inventories, mutate each separately and show both failures. Revert by inverse edit.
- [ ] **Step 7:** While you are here, check whether any of the *other* App Group keys in the inventory are missing from the live path — the same dead-`clear()` problem may already be hiding an older deletion gap. Report what you find; **fix nothing outside the audit key in this task** (that is task #42's own scope and may be legal-adjacent).
- [ ] **Step 8: Commit**

---

### Task 5: gate and review

- [ ] **Step 1:** Full gate under the house protocol — keyed owner-file lock for the shared iPhone 17, `TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-audit"`, `COMPILATION_CACHE_ENABLE_CACHING=NO`, verify your new test names appear in your own gate log, floor **949** → land exactly on the new count with a house comment naming the tests and mutants.
- [ ] **Step 2:** Dispatch the code-reviewer. Highest-value targets: a restore path that can show a member someone else's/stale answers, a save that fires more than once or on an abandoned flow, and the deletion inventory (a survivor is legal-adjacent).

---

## Self-review

**Spec coverage:** persistence → Tasks 1–2 · save mechanism → Task 3 Step 1 · restore → Task 3 Step 2 · retrievable later → the store's `load()` is public API; a Settings surface to browse past audits is NOT in this plan (the ruling asks for persistence and a save mechanism; a viewer is a separate feature and would need its own founder call on what it shows) · deletion → Task 4.

**Placeholder scan:** none — every step carries real code. The one conditional ("if `OnboardingStore`'s initializer does not take defaults") names the exact remedy and its precedent.

**Type consistency:** `AuditResult` / `AuditResultStore` / `AppGroup.Keys.auditResult` / `AuditFlowView.shouldRestore(step:saved:)` used identically in every task. `AuditResult.empty` is defined in Task 1 and used in Tasks 1 and 3.

**Open item for the founder, not this plan:** the closing sentence also says "you can revisit it." Persistence makes revisiting *possible*; nothing in the app yet takes a member back to a saved audit. If they want a viewer, it is a separate plan.

## Amendments from Task 1's review (2026-08-13)

Task 1 was approved with zero criticals, but its review found two forward-looking
defects **in this plan**, both now folded in above:

1. **Task 4 was rewritten.** As originally written it asserted against, and
   mutated, `OnboardingStore.clear()` — which has no production callers. The pin
   would have been green while the code a member's Delete Account actually runs
   shipped untested. Task 4 now targets `OnboardingState.reset()` and prefers
   collapsing the two parallel deletion inventories into one.
2. **Task 2 gained Step 6a**, freezing the platform and commitment strings, because
   this plan makes display copy into persistence keys and a routine copy edit would
   silently orphan a member's saved answers.

Task 3 must also normalize on save: deselecting a platform after rating it leaves
its `ratings` entry behind in memory (`AuditFlowView.swift:93`, `:244-247` mutate
only the `Set`), and `orderedSelected` hides it, so an unnormalized save would
persist input the member visibly withdrew. Filter with
`ratings.filter { selectedPlatforms.contains($0.key) }` at the save site.

## House verification standard — additions 2026-08-13

- **A new test file is not verified until it is in the target's Sources build phase.**
  This project uses explicit `PBXBuildFile`/`PBXFileReference` entries, not
  synchronized folder groups. A lane hit the silent-green today: it wrote a new
  test file, ran `build-for-testing`, and the build **succeeded** while the file's
  reference to a not-yet-written type was unresolved — because the file was not in
  the phase, so nothing compiled it and nothing ran it. That defeats TDD at the
  RED step specifically: the failure you expected does not appear, and the obvious
  conclusion ("the type must already exist") is wrong. After adding any file,
  confirm your own new test names appear in your own run log before trusting a
  green. Gate check proposed as task #59.
- **Treat the plan's example tests as a floor, not the full pin set.** Today a
  prescribed test passed under a mutant that a lane's own additional test caught —
  the plan pinned one method's behavior and the guarantee was about all three.
