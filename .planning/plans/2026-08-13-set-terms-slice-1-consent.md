# Set the terms, Slice 1 — the draft learns about consent Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make it impossible to begin a session without the member deliberately affirming the stake this time, enforced in the pure value the whole screen edits.

**Architecture:** One new field and one new refusal on `TermsDraft`, the existing pure struct. No view, no store, no network. The rule becomes a property of the value, so every future surface inherits it and none can route around it.

**Tech Stack:** Swift, XCTest. Nothing else.

**Spec:** `.planning/specs/2026-08-13-set-the-terms-design.md` — read it first, especially "The stake is re-affirmed every time" and "Where the rule is enforced".

---

## Why this slice is first, and why it is tiny

Founder ruling: **every other decision may be remembered; the stake may not be silently carried forward.**

The design is one screen at two densities. A returning member sees their terms as settled text and taps Begin. That is right for the window, the apps and the days — and wrong for the stake, because a one-tap Begin over a tidy summary would quietly re-commit someone to an amount they might have reconsidered if asked fresh.

Slices 2–5 (the settled-terms summary, the expanded state, recurrence and Saved terms, wiring and retirement) all build surfaces that must honour this. If the rule lives in a view, the first surface that forgets it ships a silent re-commitment. Put it in the value and the draft refuses on everyone's behalf.

`TermsDraft` already refuses four things and its blocker order is pinned by test, because the order decides which message a disabled control shows. This adds the fifth.

---

## Standing context every implementer needs

- **What exists.** `Tithe/Screens/Setup/TermsDraft.swift` holds `method`, `amount`, `fitnessGoal`, `hasDestination`, `windowStart`, `windowEnd`, `meetsShieldRequirement`, `shieldDuringCalendarEvents`, `repeatDays`, plus `selectableMethods`, `durationMinutes`, and `commitBlocker`. Its `CommitBlocker` cases today are `windowInverted`, `windowTooShort`, `noAppsSelected`, `methodMissingDestination`, checked in that pinned order. `TermsDraft.fixture(...)` is a **non-private** extension in `TitheTests/TermsDraftTests.swift` — reuse it, do not declare a second.
- **This slice adds no UI.** If you find yourself writing a view, a store, or a network call, you have left scope.
- **Authorities:** `.planning/TITHE-UI-SPEC-2026-08-11.md` §2.2 (the voice law — acknowledge the act, never judge the person), §2.3 (honest numbers only), §3 (avoid-list: **no language built around failure**). `stakeNotAffirmed` is deliberately not failure-named; it describes a state, not a shortcoming.
- **House verification standard:** TDD, test first, watch it fail for the right reason. Mutation-verify every pin, naming the mutant before applying it. Reverts by **inverse edit only** — `git checkout --`, `git reset --hard`, `git clean` are forbidden in this repo's worktrees.
- **Set `TITHE_DD` as its own statement, never as a command prefix.** `VAR=x xcodebuild … -derivedDataPath "$VAR"` passes an *empty* path — the current shell expands `$VAR` before the assignment reaches the child — and xcodebuild silently creates a stray multi-gigabyte tree in Xcode's global location. Use:
  ```bash
  export TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-set-terms"
  xcodebuild … -derivedDataPath "$TITHE_DD" …
  ```
  The Bash tool does not persist exports across calls, so re-export in each one.
- **Two hazards this repo has hit, both binding here:**
  1. **The silent green.** A test file absent from the target's Sources build phase compiles nothing and runs nothing while every command reports success. No new files in this slice, so this is low risk — but confirm your new test names appear in your own run log before trusting a pass.
  2. **Time-zone-dependent fixtures.** Any date fixture asserting a weekday or day boundary pins its zone explicitly. This slice's fixtures are absolute `Date(timeIntervalSince1970:)` values, which are zone-free — keep them that way.
- **A plan's example tests are a floor, not the pin set.** If a mutant survives the tests written here, add the test that kills it and say so. This has already happened twice in this project: a prescribed mutant proved inert because the guarantee came from statement ordering rather than the condition named, and a reviewer proved a validation order was pinned by nothing at all.
- Known flake, unrelated: `KeychainServiceTests` / `LinkedAccountStoreTests` / `MigrationTests` / `ProtectedDataGuardTests` fail on freshly created simulators with `SecItemAdd failed (OSStatus -34018)` (task #47). Scope runs with `-only-testing:TitheTests/TermsDraftTests`. Report if seen; do not chase.

---

## File structure (locked by this plan)

```
Tithe/Screens/Setup/TermsDraft.swift    ← MODIFY: one field, one blocker case, one guard
TitheTests/TermsDraftTests.swift        ← MODIFY: the fixture gains a parameter; new pins
```

Two files. No new files, so no `project.pbxproj` change.

---

### Task 1: the fifth refusal

**Files:**
- Modify: `Tithe/Screens/Setup/TermsDraft.swift`
- Modify: `TitheTests/TermsDraftTests.swift`

- [ ] **Step 1: Write the failing tests**

Append to `TermsDraftTests.swift`:

```swift
    // MARK: The stake is re-affirmed every time

    func testADraftWhoseStakeHasNotBeenAffirmedIsNotCommittable() {
        let draft = TermsDraft.fixture(stakeAffirmed: false)
        XCTAssertEqual(draft.commitBlocker, .stakeNotAffirmed,
                       "every other decision may be remembered; the stake may not be silently carried forward")
    }

    func testAffirmingTheStakeClearsTheRefusal() {
        XCTAssertNil(TermsDraft.fixture(stakeAffirmed: true).commitBlocker)
    }

    func testTheStakeRefusalIsReportedLastOfAll() {
        // Configuration errors come first: a member should be told their window
        // is inverted or nothing is shielded BEFORE being told to touch the
        // stake. The stake is the final act, so its refusal is the final one.
        let start = Date(timeIntervalSince1970: 36_000)
        let inverted = TermsDraft.fixture(windowStart: start,
                                          windowEnd: start.addingTimeInterval(-60),
                                          stakeAffirmed: false)
        XCTAssertEqual(inverted.commitBlocker, .windowInverted)

        let unshielded = TermsDraft.fixture(meetsShieldRequirement: false, stakeAffirmed: false)
        XCTAssertEqual(unshielded.commitBlocker, .noAppsSelected)

        let noDestination = TermsDraft.fixture(hasDestination: false, stakeAffirmed: false)
        XCTAssertEqual(noDestination.commitBlocker, .methodMissingDestination)
    }

    func testTheWellbeingPathAffirmsItsGoalTheSameWay() {
        // On the fitness path the GOAL is the stake. The control differs; the
        // rule does not — consent never carries forward from last session.
        let draft = TermsDraft.fixture(method: .wellbeing,
                                       fitnessGoal: FitnessDraftGoal(type: .steps, target: 10_000),
                                       stakeAffirmed: false)
        XCTAssertEqual(draft.commitBlocker, .stakeNotAffirmed)
    }
```

And change the fixture's signature — it is a shared non-private extension, so **update the existing declaration rather than adding a second**:

```swift
        stakeAffirmed: Bool = true,
```

Default `true` so every pre-existing test keeps testing what it was written to test. Only the new tests opt into `false`.

- [ ] **Step 2: Run and watch it fail**

```bash
cd /Users/irelandmcgill/Tithe/.claude/worktrees/set-terms
export TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-set-terms"
xcodebuild build-for-testing -scheme Tithe \
  -destination "platform=iOS Simulator,id=<YOUR OWN DEVICE UDID>" \
  -derivedDataPath "$TITHE_DD" COMPILATION_CACHE_ENABLE_CACHING=NO \
  CODE_SIGNING_ALLOWED=NO 2>&1 | tail -20
```

Expected: a Swift compile error naming `stakeAffirmed` and `.stakeNotAffirmed` as unknown.

- [ ] **Step 3: Implement**

Add the case, **last** in the enum:

```swift
    enum CommitBlocker: Equatable {
        case windowInverted
        case windowTooShort
        case noAppsSelected
        case methodMissingDestination
        /// The member has not touched the stake control this session.
        /// Deliberately not failure-named (§3): it describes a state that has
        /// not happened yet, not a shortcoming of the person.
        case stakeNotAffirmed
    }
```

Add the field, beside `amount`:

```swift
    /// Whether the member has touched the stake control THIS session.
    ///
    /// FOUNDER RULING: every other decision may be remembered; the stake may
    /// not be silently carried forward. The control arrives pre-positioned at
    /// last session's value — that is recognition, and it spares the member
    /// having to recall a number. Arming it is consent, and consent does not
    /// survive from last time.
    ///
    /// This lives on the draft rather than in view state so the refusal is a
    /// property of the value: it gets a pinned test like the other four
    /// refusals, and no surface can route around it. A future screen that
    /// forgets to ask is refused here.
    ///
    /// On the `.wellbeing` path the fitness goal is the stake; the control
    /// differs, the rule does not.
    var stakeAffirmed: Bool
```

Add the guard **last** in `commitBlocker`, after every existing check:

```swift
        // Last, deliberately. Configuration errors are reported first — a
        // member should learn their window is inverted or nothing is shielded
        // before being told to touch the stake. The stake is the final act.
        if !stakeAffirmed { return .stakeNotAffirmed }
```

- [ ] **Step 4: Run — expect PASS.** Report the file's total test count. Confirm your four new names appear in your own log.

- [ ] **Step 5: Mutation-verify**, naming each mutant before applying it:

  1. **Delete the `if !stakeAffirmed` guard** → `testADraftWhoseStakeHasNotBeenAffirmedIsNotCommittable` and `testTheWellbeingPathAffirmsItsGoalTheSameWay` must both fail.
  2. **Move the guard to the top of `commitBlocker`** → `testTheStakeRefusalIsReportedLastOfAll` must fail on all three of its assertions. This is the pin that matters most: precedence is what a member reads when a control is disabled, and this project has already shipped a validation order that nothing pinned.
  3. **Change the fixture default to `false`** → a broad swathe of pre-existing tests must fail. Revert immediately; this one exists only to prove the default is load-bearing, and you should expect noisy output.

  Revert each **by inverse edit only**; confirm `git status --porcelain` after each.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Screens/Setup/TermsDraft.swift TitheTests/TermsDraftTests.swift
git commit -m "feat(set-terms): the stake is re-affirmed every time — a fifth refusal on the draft"
```

---

### Task 2: gate

- [ ] **Step 1: Raise the floor.** Count the test cases added in this lane's full diff against `ui-ux-audit-polish`. Read the current `MIN_IOS_TESTS` from `scripts/ship-check.sh` **yourself** rather than trusting any number written here — another lane raised it recently. Raise it by exactly your delta, with a house comment naming the lane, the new tests, and the mutants that verified them.

- [ ] **Step 2: Run the gate under the house protocol.**
  - Acquire the keyed owner-file lock: write `lane=set-terms pid=$$ acquired=<ISO time>` to `~/.tithe-gate.lock`. **If it exists and names another lane, do not proceed** — poll until it clears (staleness is mtime >45 min AND no builds running). Never delete another lane's lock.
  - Lane-private `TITHE_DD`, per-run `/tmp` log path. The gate's iOS leg uses the shared `iPhone 17` — the one time that device is correct.
  - **A fresh worktree has no `backend/functions/node_modules`** and the gate's backend leg then fails with `jest: command not found`. Check, and run `npm ci` there if needed.
  - **Verify your own new test names appear in the gate's own iOS log** — stale-bundle detection.
  - Release the lock **only after** re-reading the owner file and confirming it still names your lane.

- [ ] **Step 3: Report. Do not merge and do not push.**

---

## Self-review

**Spec coverage:** the `stakeAffirmed` field → Task 1 · the fifth `CommitBlocker` case → Task 1 · precedence pinned last → Task 1's third test and second mutant · the wellbeing path treated identically → Task 1's fourth test · enforcement in the value rather than view state → the whole design of this slice.

**Deliberately out of scope, and specced elsewhere:** the settled-terms summary (Slice 2), the expanded state and path step (Slice 3), recurrence and the Saved terms rename (Slice 4), wiring and `SessionSetupView`'s retirement (Slice 5). This plan adds **no view**. A review should reject one.

**Placeholder scan:** none. Every step carries real code or an exact command.

**Type consistency:** `TermsDraft` / `CommitBlocker` / `stakeAffirmed` / `stakeNotAffirmed` / `FitnessDraftGoal(type:target:)` are used with identical names throughout, and `FitnessDraftGoal`'s member is `target` — renamed from `value` during Task 1's review of the earlier plan, matching `FitnessGoal.target` in `ConsequenceRecord.swift`.

**The one risk worth naming:** defaulting `stakeAffirmed` to `true` in the shared fixture keeps every existing test meaningful, but it means a *future* test author gets an affirmed draft without thinking about it. That is the right trade — the alternative is rewriting a dozen unrelated tests and burying this slice's signal in the noise — and mutant 3 exists specifically to demonstrate the default is load-bearing rather than incidental.
