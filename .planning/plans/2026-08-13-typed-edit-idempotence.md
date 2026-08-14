# Typed-Edit Idempotence — close the cap review's one open residual

**Goal:** Make the schedule editor's amount write idempotent, so a write-back that carries the value already stored cannot be mistaken for member input and cannot apply the floor to a stake the member never touched.

**Architecture:** One pure function decides whether a write from the amount field is an edit at all. The binding calls it; the binding itself gains no logic. This keeps the load-vs-input split that `e7ea4a6` established and makes the new rule testable, which the binding wiring itself is not.

**Tech Stack:** Swift, SwiftUI `TextField(value:format:)`, XCTest.

---

## Why this exists

`e7ea4a6` split amount clamping in two — `clampPrefilledAmount` (cap only, so loading an existing schedule never rewrites a stored stake) and `clampTypedAmount` (both bounds, for what the member types). The review that approved it left one thing explicitly unconfirmed:

> whether SwiftUI's `TextField(value:format:)` invokes the binding `set` on focus loss when the member typed nothing. If it does, tapping into and out of the amount field on a stored $5 schedule would raise it to $10 — a much narrower echo of the original defect.

**We are not going to resolve that by determining what SwiftUI does.** The behavior is version-dependent, this screen has no UI-test harness to pin it with, and a correctness property that holds only on the SwiftUI versions we happened to check is not a property. The write should be idempotent either way — then the question stops mattering.

The stake is small but real and member-visible: a member opens a schedule they set under the old $1 floor, taps the amount field, taps away without typing, saves — and their $5 commitment has become $10. Nothing warned them. That is the same "load is not consent" failure the review already caught once, one layer down.

## The rule

A write carrying the value already stored is **not** an edit. Only a write that changes the figure is member input, and only member input gets the floor.

Consequence worth stating plainly: a member holding a legacy $5 stake who types `5` again keeps $5. They did not change anything, so nothing changes. That is consistent with the load path and is the conservative reading; the alternative (treating a no-op retype as consent to the floor) would surprise them in exactly the way this plan exists to prevent.

---

## Task 1: `amountAfterTypedEdit` — the pure decision

**Files:**
- Modify: `Tithe/Screens/Schedules/ScheduleEditorView.swift` (the `typedAmount` binding and a new static)
- Test: `TitheTests/OnboardingStoreTests.swift` (alongside the two existing clamp pins)

- [ ] **Step 1: Write the failing test**

```swift
func test_scheduleEditor_typedEdit_isIdempotent_soAFieldRewriteIsNotConsent() {
    // A write-back carrying the stored figure is not an edit, so the floor
    // does not apply: the sub-floor stake a member never touched survives.
    XCTAssertNil(ScheduleEditorView.amountAfterTypedEdit(incoming: 5, current: 5),
                 "a field that re-commits the stored value is not member input")
    XCTAssertNil(ScheduleEditorView.amountAfterTypedEdit(incoming: 0, current: 0),
                 "the no-stake sentinel survives a focus round-trip")

    // A real change is member input and takes both bounds.
    XCTAssertEqual(ScheduleEditorView.amountAfterTypedEdit(incoming: 9, current: 5), 10,
                   "changing the figure IS consent — the floor applies")
    XCTAssertEqual(ScheduleEditorView.amountAfterTypedEdit(incoming: 250, current: 25), 200,
                   "and so does the cap")
}
```

- [ ] **Step 2: Run it and watch it fail.** Expected: `cannot find 'amountAfterTypedEdit'`.

- [ ] **Step 3: Implement**

```swift
/// What a typed edit should store, or `nil` when the write is not an edit at all.
///
/// LOAD IS NOT CONSENT, one layer down. `TextField(value:format:)` keeps its own
/// text state and can re-commit the parsed value when editing ends even though
/// the member typed nothing. Routing that through `clampTypedAmount` would apply
/// the floor to a stored sub-floor stake on nothing more than a tap in and a tap
/// away. Whether SwiftUI actually does this is version-dependent and this screen
/// has no UI-test harness to pin it — so the write is made idempotent instead,
/// and the question stops mattering.
static func amountAfterTypedEdit(incoming: Double, current: Double) -> Double? {
    guard incoming != current else { return nil }
    return clampTypedAmount(incoming)
}
```

and the binding becomes:

```swift
private var typedAmount: Binding<Double> {
    Binding(
        get: { redirectAmount },
        set: { incoming in
            guard let edited = Self.amountAfterTypedEdit(incoming: incoming,
                                                         current: redirectAmount) else { return }
            redirectAmount = edited
        }
    )
}
```

- [ ] **Step 4: Run — expect PASS.** Confirm the two existing pins (`..._typedAmount_admitsTwoHundred_raisesNineToFloor`, `..._prefill_preservesStoredFiveAndZero_clampsCapOnly`) still pass unchanged; this task must not alter either behavior.

- [ ] **Step 5: Mutation-verify**, naming each mutant first:
  - (a) drop the `guard`, returning `clampTypedAmount(incoming)` always → the two `XCTAssertNil` cases must fail. Quote the failure verbatim.
  - (b) invert to `guard incoming == current` → the two changed-value assertions must fail.
  Revert each **by inverse edit only**; `git status --porcelain` empty after each.

- [ ] **Step 6: Raise the floor** in `scripts/ship-check.sh` by exactly the number of tests added (1), with the house comment naming this lane. Current floor on the base commit: **954**.

- [ ] **Step 7: Gate** under the house protocol — acquire the keyed owner-file lock at `~/.tithe-gate.lock` (`lane=<name> pid=<pid> acquired=<time>`), lane-private `TITHE_DD`, verify your own test names appear in the gate's own iOS log, and release only after re-reading the owner file and confirming it names your lane.

- [ ] **Step 8: Commit.**

## Self-review

**Coverage:** the residual names one scenario (focus round-trip on a stored sub-floor stake); the pin covers it plus the `0` sentinel, plus both directions of a real edit.

**Placeholder scan:** none — every step carries its code and its expected output.

**Scope:** deliberately does not touch `clampPrefilledAmount`, `clampTypedAmount`, `TitheAmountPolicy`, or any server surface. It adds one guard in front of an existing path.

**The thing this plan refuses to do:** determine what SwiftUI does and depend on the answer. If a future reader wants that answer they should add a UI-test harness for this screen — a separate, larger piece of work — not weaken this guard.
