# Delete Account — the purge Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the deletion dialog's promise true — after Delete Account, no member data remains in the App Group.

**Architecture:** One function that sweeps every `tithe.`-prefixed key from the live suite contents, called last in `OnboardingState.reset()`. No list of keys anywhere: the sweep reads what is actually there, so keys nobody remembered — and dynamic keys nobody *can* name — go with everything else.

**Tech Stack:** Swift, `UserDefaults`, XCTest.

**Spec:** `.planning/specs/2026-08-13-delete-account-purge-design.md` — read it first.

---

## Why this matters more than its size

`SettingsView.swift:445` tells a member, at the moment they confirm deletion:

> "This will permanently delete your account, bank connections, session history, and all associated data. This cannot be undone."

**Session history is named, and session history survives.** So do presets, their typed savings-destination label, fitness config, declared intents, shield attempt counts, ledger totals, and ~40 other keys. This is task #42, it is an App Review gate, and the founder ruled: **nothing survives.**

The cause is `OnboardingState.reset()` clearing ~15 of 68 keys by hand-written enumeration. Its own comment admits it: *"Anything member-typed that is not listed here survives deletion."*

---

## Standing context every implementer needs

- **This is a deletion path.** Getting it wrong in one direction leaves member data standing; in the other it deletes something outside the app's footprint. Both matter.
- **`AppGroup.Keys` has 68 static entries AND a dynamic prefix.** `schedulePrefix = "tithe.schedule."` — schedule keys are built at runtime from schedule IDs. **Never** implement this as an enumeration of `AppGroup.Keys`; it cannot name those.
- **Only `tithe.`-prefixed keys.** `UserDefaults.dictionaryRepresentation()` includes values inherited from the global domain — system locale, keyboard settings. Deleting those reaches outside the app's own data.
- **House verification standard:** TDD, test first, watch it fail for the right reason. Mutation-verify every pin, naming the mutant before applying it. Reverts by **inverse edit only** — `git checkout --`, `git reset --hard`, `git clean` are forbidden in this repo's worktrees.
- **`export TITHE_DD` as its own statement, never a command prefix.** `VAR=x xcodebuild … -derivedDataPath "$VAR"` passes an *empty* path — the current shell expands `$VAR` before the assignment reaches the child — and xcodebuild silently creates a stray multi-gigabyte tree. Re-export in each Bash call.
- **Six ways a green proves nothing** are recorded in `.planning/ENGINEERING-METHOD.md`. Two bind here directly: a test file outside the target's Sources build phase compiles nothing while reporting success, and `git status --porcelain` on an untracked file reports `??` regardless of contents.
- `simctl create` your own device; the shared `iPhone 17` is for the gate only. Delete yours when done.
- Known flake, unrelated: `KeychainServiceTests` / `LinkedAccountStoreTests` / `MigrationTests` / `ProtectedDataGuardTests` fail on freshly created simulators with `SecItemAdd failed (OSStatus -34018)` (task #47). Scope runs with `-only-testing:`; report if seen, do not chase.

---

## File structure (locked by this plan)

```
Tithe/Services/AppGroupPurge.swift        ← NEW: the prefix sweep (Task 1)
Tithe/OnboardingState.swift               ← MODIFY: call it, last, in reset() (Task 2)
TitheTests/AppGroupPurgeTests.swift       ← NEW (Tasks 1, 2)
scripts/ship-check.sh                     ← MODIFY: floor (Task 3)
```

---

### Task 1: the sweep

**Files:**
- Create: `Tithe/Services/AppGroupPurge.swift`
- Create: `TitheTests/AppGroupPurgeTests.swift`
- Modify: `Tithe.xcodeproj/project.pbxproj` — service into the **app** target's Sources phase, test into **TitheTests**, mirroring how `Tithe/Services/IntentionStore.swift` and `TitheTests/IntentionTests.swift` are registered.

- [ ] **Step 1: Write the failing tests**

```swift
import XCTest
@testable import Tithe

final class AppGroupPurgeTests: XCTestCase {

    private func freshDefaults() -> UserDefaults {
        let name = "tithe.tests.purge.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    /// THE pin of this design. If the implementation ever regresses to
    /// enumerating `AppGroup.Keys`, this invented key survives and this test
    /// fails by name.
    func testAKeyNobodyHasEverHeardOfIsPurged() {
        let defaults = freshDefaults()
        defaults.set("something", forKey: "tithe.some.future.feature")

        AppGroupPurge.everything(in: defaults)

        XCTAssertNil(defaults.object(forKey: "tithe.some.future.feature"),
                     "the sweep reads the live suite, not a list — a key nobody remembered is deleted anyway")
    }

    /// `schedulePrefix` keys are built at runtime from schedule IDs. No static
    /// enumeration can ever name them, so an enumeration leaves a member's
    /// schedules standing after deletion.
    func testADynamicScheduleKeyIsPurged() {
        let defaults = freshDefaults()
        let dynamicKey = AppGroup.Keys.schedulePrefix + UUID().uuidString
        defaults.set("payload", forKey: dynamicKey)

        AppGroupPurge.everything(in: defaults)

        XCTAssertNil(defaults.object(forKey: dynamicKey),
                     "runtime-constructed keys are exactly what a list cannot cover")
    }

    func testMemberDataKeysArePurged() {
        let defaults = freshDefaults()
        defaults.set("history", forKey: AppGroup.Keys.sessionHistory)
        defaults.set("presets", forKey: AppGroup.Keys.presets)
        defaults.set("Ally Savings", forKey: AppGroup.Keys.destinationName)
        defaults.set("intents", forKey: AppGroup.Keys.declaredIntents)

        AppGroupPurge.everything(in: defaults)

        for key in [AppGroup.Keys.sessionHistory, AppGroup.Keys.presets,
                    AppGroup.Keys.destinationName, AppGroup.Keys.declaredIntents] {
            XCTAssertNil(defaults.object(forKey: key),
                         "\(key) is named in the deletion dialog's promise or is member-typed")
        }
    }

    func testNothingOutsideTheTithePrefixIsTouched() {
        let defaults = freshDefaults()
        defaults.set("keep me", forKey: "com.apple.something")
        defaults.set("keep me too", forKey: "unrelated")
        defaults.set("go", forKey: AppGroup.Keys.sessionHistory)

        AppGroupPurge.everything(in: defaults)

        XCTAssertEqual(defaults.string(forKey: "com.apple.something"), "keep me",
                       "the suite inherits global-domain values — the sweep must not reach outside the app's own data")
        XCTAssertEqual(defaults.string(forKey: "unrelated"), "keep me too")
        XCTAssertNil(defaults.object(forKey: AppGroup.Keys.sessionHistory))
    }

    func testPurgingAnAlreadyEmptySuiteIsHarmless() {
        let defaults = freshDefaults()
        AppGroupPurge.everything(in: defaults)
        XCTAssertTrue(AppGroupPurge.remainingTitheKeys(in: defaults).isEmpty)
    }
}
```

- [ ] **Step 2: Register both files, then run and watch it fail**

`plutil -lint Tithe.xcodeproj/project.pbxproj` → expect `OK`.

```bash
cd /Users/irelandmcgill/Tithe/.claude/worktrees/<lane>
export TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-deletion"
xcodebuild build-for-testing -scheme Tithe \
  -destination "platform=iOS Simulator,id=<YOUR OWN DEVICE UDID>" \
  -derivedDataPath "$TITHE_DD" COMPILATION_CACHE_ENABLE_CACHING=NO \
  CODE_SIGNING_ALLOWED=NO 2>&1 | tail -20
```

Expected: `error: cannot find 'AppGroupPurge' in scope`. **A succeeding build is the failure signal** — it means the test file is not in the Sources phase. `Build input file cannot be found` aborts before your tests compile and proves nothing; create the source file on disk first if you see it.

- [ ] **Step 3: Implement**

```swift
import Foundation

// MARK: - AppGroupPurge

/// Removes every trace of the member from the App Group.
///
/// FOUNDER RULING (2026-08-13): **nothing survives account deletion.** There is
/// no keep-list, deliberately — "the most legally compliant method and protects
/// user info which is always priority."
///
/// Reads the LIVE suite contents rather than any list of keys. Two reasons an
/// enumeration cannot be correct here:
///
/// 1. It drifts. `OnboardingState.reset()` previously cleared ~15 of 68 keys by
///    hand, and its own comment admitted "anything member-typed that is not
///    listed here survives deletion." That is how session history — named
///    verbatim in the deletion dialog — outlived the promise (task #42).
/// 2. It cannot express dynamic keys. `AppGroup.Keys.schedulePrefix` keys are
///    built at runtime from schedule IDs, so no static list can name them and a
///    member's schedules would survive deletion by construction.
///
/// Scoped to the `tithe.` prefix on purpose: a `UserDefaults` suite inherits
/// values from the global domain (system locale, keyboard settings), and
/// deleting those would reach outside this app's own data.
enum AppGroupPurge {

    /// The prefix every Tithe key carries. `AppGroup.Keys` documents the
    /// `tithe.domain.field` pattern; this is the sweep's only knowledge of what
    /// belongs to Tithe.
    static let prefix = "tithe."

    /// Every Tithe key currently present. Exposed so tests can assert emptiness
    /// without duplicating the prefix rule.
    static func remainingTitheKeys(in defaults: UserDefaults) -> [String] {
        defaults.dictionaryRepresentation().keys.filter { $0.hasPrefix(prefix) }
    }

    /// Removes every Tithe key from the suite.
    static func everything(in defaults: UserDefaults = AppGroup.defaults) {
        for key in remainingTitheKeys(in: defaults) {
            defaults.removeObject(forKey: key)
        }
    }
}
```

- [ ] **Step 4: Run — expect 5 tests passing.** Confirm all five names appear in your own log.

- [ ] **Step 5: Mutation-verify**, naming each mutant before applying it:
  1. Replace the sweep body with an enumeration of a few `AppGroup.Keys` constants → `testAKeyNobodyHasEverHeardOfIsPurged` **and** `testADynamicScheduleKeyIsPurged` must both fail.
  2. Drop the `hasPrefix` filter (remove every key) → `testNothingOutsideTheTithePrefixIsTouched` must fail.

  Quote each failure verbatim. Revert by inverse edit. **`AppGroupPurge.swift` is untracked until the commit, so `git status --porcelain` reports `??` regardless of contents** — diff against a pre-mutation copy instead.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Services/AppGroupPurge.swift TitheTests/AppGroupPurgeTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(deletion): sweep every tithe. key from the App Group — no list to drift"
```

---

### Task 2: call it, last

**Files:**
- Modify: `Tithe/OnboardingState.swift` (`reset()`)
- Test (append): `TitheTests/AppGroupPurgeTests.swift`

**The ordering is the whole task.** `OnboardingState`'s properties carry `didSet` observers that **write back to the store**. `reset()` assigns `titheAmount`, `stepsBenchmark`, `caloriesBenchmark`, `activeMinutesBenchmark`, `destinationType`, `linkedAccount`, `selectedCharity`, `isOnboardingComplete` — several of which write a key as a side effect. A purge placed *first* would be partially undone by the assignments that follow, **and it would look correct in review.**

- [ ] **Step 1: Write the failing test**

```swift
    /// The live deletion path end-to-end. `SettingsView` calls
    /// `authService.deleteAccount()` then `onboardingState.reset()`; this pins
    /// the second half.
    ///
    /// It also pins the ORDERING: `OnboardingState`'s didSet observers write
    /// back to the store, so a purge placed before the assignments would be
    /// partially undone and this test would fail.
    func testResetLeavesNoTitheKeyBehind() {
        AppGroup.defaults.set("history", forKey: AppGroup.Keys.sessionHistory)
        AppGroup.defaults.set("presets", forKey: AppGroup.Keys.presets)
        AppGroup.defaults.set("Ally Savings", forKey: AppGroup.Keys.destinationName)
        AppGroup.defaults.set("payload", forKey: AppGroup.Keys.schedulePrefix + UUID().uuidString)
        AppGroup.defaults.set("x", forKey: "tithe.some.future.feature")

        OnboardingState().reset()

        XCTAssertTrue(AppGroupPurge.remainingTitheKeys(in: AppGroup.defaults).isEmpty,
                      "task #42: the dialog promises 'session history, and all associated data' — leftovers: \(AppGroupPurge.remainingTitheKeys(in: AppGroup.defaults))")
    }
```

Note this test uses the **real** App Group suite, matching how `IntentionTests.testDeletingTheAccountPurgesTheIntentionAndTheRecord` and the existing `OnboardingState` tests already work — `OnboardingState` has no defaults-injection seam, and adding one would mean threading it through every `didSet`. If that turns out to be wrong, say so.

- [ ] **Step 2: Run — expect FAIL**, with the assertion message naming the surviving keys.

- [ ] **Step 3: Implement.** In `OnboardingState.reset()`, **after every existing assignment and every existing store call**, replace the four Clarity/audit purge lines with the single sweep:

```swift
        // FOUNDER RULING (2026-08-13): nothing survives account deletion.
        //
        // MUST BE LAST. The assignments above have didSet observers that write
        // back to the store; sweeping before them would be partially undone,
        // and it would look correct in review.
        //
        // No list of keys, deliberately — a hand-maintained inventory drifted
        // for months and left session history standing while the deletion
        // dialog named it (task #42). This reads the live suite instead, so
        // keys nobody remembered and runtime-constructed schedule keys go too.
        AppGroupPurge.everything()
```

The individual `AuditResultStore().clear()`, `IntentionStore().clear()`, `ScheduledOccurrenceStore().clear()` and `saveMonthlyStandardHours(nil)` calls become redundant — the sweep covers all of them. **Remove them**, and say in the commit message that they were subsumed rather than dropped.

- [ ] **Step 4: Run — expect PASS.** Re-run `IntentionTests` and `AuditResultStoreTests` too: their own deletion pins must still pass, now satisfied by the sweep rather than by individual clears.

- [ ] **Step 5: Mutation-verify**, naming each mutant:
  1. Move `AppGroupPurge.everything()` to the **first** line of `reset()` → `testResetLeavesNoTitheKeyBehind` must fail, and its message must name the keys the didSets re-wrote. **Quote that list verbatim — it is the evidence the ordering is load-bearing.**
  2. Delete the `AppGroupPurge.everything()` call entirely → the same test must fail, and so must `testDeletingTheAccountPurgesTheIntentionAndTheRecord` in `IntentionTests`.

- [ ] **Step 6: Commit**

```bash
git add Tithe/OnboardingState.swift TitheTests/AppGroupPurgeTests.swift
git commit -m "fix(deletion): Delete Account now leaves nothing behind — task #42"
```

---

### Task 3: gate

- [ ] **Step 1: Raise the floor.** Count the test cases added across `TitheTests/AppGroupPurgeTests.swift` in this lane's full diff. Read the current `MIN_IOS_TESTS` from `scripts/ship-check.sh` **yourself**; on the integration branch it is **1025**, but confirm rather than trust. Raise by exactly the delta, with a house comment naming the lane, the pins, and the mutants.

- [ ] **Step 2: Run the gate under the house protocol.**
  - Acquire the keyed owner-file lock at `~/.tithe-gate.lock` (`lane=deletion-purge pid=$$ acquired=<ISO time>`). If it names another lane, poll — never delete another lane's lock.
  - Lane-private `TITHE_DD`, per-run `/tmp` log path. The gate's iOS leg uses the shared `iPhone 17`.
  - **A fresh worktree has no `backend/functions/node_modules`** — the backend leg fails with `jest: command not found`. Run `npm ci` there first.
  - **Verify your own new test names appear in the gate's own iOS log.**
  - Release the lock only after re-reading the owner file and confirming it names your lane.

- [ ] **Step 3: Report. Do not merge and do not push.**

---

## Self-review

**Spec coverage:** prefix sweep → Task 1 · empty keep-list → Task 1 (no keep-list exists to write) · dynamic schedule keys → Task 1 pin · global-domain safety → Task 1 pin · purge-last ordering → Task 2, pinned by mutant 1 · dialog copy unchanged → no task, deliberately (the copy becomes true) · gate → Task 3.

**Placeholder scan:** none. Every step carries real code or an exact command.

**Type consistency:** `AppGroupPurge.everything(in:)`, `AppGroupPurge.remainingTitheKeys(in:)` and `AppGroupPurge.prefix` are used with identical names in both tasks. `everything()` defaults its argument to `AppGroup.defaults` so the production call-site reads cleanly while tests inject.

**A risk this plan accepts, stated:** Task 2's test writes to the **real** App Group suite and then wipes it. That is consistent with the existing deletion pins in `IntentionTests` and `AuditResultStoreTests`, which do the same — but it means a test run clears the simulator's Tithe defaults. On a developer's own simulator that is a nuisance, not a hazard, and it is the only way to exercise the live path without inventing an injection seam through every `didSet`. Flagged so nobody is surprised.

**Known limit, carried from the spec:** this makes the promise true for App Group defaults and relies on `AuthService.deleteAccount()` for Firestore, SwiftData, Keychain and the imagery cache. That function's **server** call is not verified by this work — if the backend `deleteAccount` callable fails silently, local data is gone while server data remains. Worth its own task; not solved here.
