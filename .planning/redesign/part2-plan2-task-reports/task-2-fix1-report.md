# Plan 2, Task 2 fix round 1 — amount pins follow ruling B1

Branch `redesign-2026-09`, worked at HEAD `01ddfa8`. Read-only reviewer concurrent; only the
two named test files were edited.

## Edits

### `TitheTests/NodePairIdentityPinTests.swift`

`testBothAmountScreensAreCallSitesOfTheOneSharedPicker` — the shared-string loop expected the
literal `"min: 10, max: 200, step: 5"`, which stopped appearing once Task 2 wired both call
sites through `RedesignAmountPolicy.titheBounds`. Replaced that entry with the actual bounds
expression now in `AmountFutureScreen.swift`:

```
"min: RedesignAmountPolicy.titheBounds.min, max: RedesignAmountPolicy.titheBounds.max, step: 5"
```

confirmed present exactly twice (once per call site). The `minLabel: "$10", maxLabel: "$200"`
entry was left unchanged — both call sites still carry that literal. Added a comment citing
ruling B1 (plan `2026-09-10-redesign-branches.md`, Task 2) and ruling S4 explaining the pin
was narrowed, not dropped.

### `TitheTests/BranchesPinTests.swift`

`testNoScreenFileTouchesShippedMoneyPathOrAmountPolicyFiles` — split the single 9-file sweep
into two parts:

- The eight screen files (`AmountFutureScreen.swift` through `CharityPickerScreen.swift`) stay
  in a `forbiddenFiles` loop with the original `XCTAssertFalse(code.contains("TitheAmountPolicy"))`
  and the rest of the money-path bans, unchanged.
- `Tithe/Components/Redesign/BranchContentBlocks.swift` is now handled separately as the one
  permitted bridge: instead of banning `TitheAmountPolicy` outright, the test asserts
  `TitheAmountPolicy.clamp` appears in its code (comments stripped) exactly once —
  `RedesignAmountPolicy.clamped`'s call-through added by Task 2 — and keeps the other
  money-path bans (`BankConnectionService`, `PlaidLinkView`, `WitnessConsentPrompt`, StoreKit,
  `Screen9_Amount`, `Screen9B_LinkAccounts`) on that file too.

Added a comment citing ruling B1 and ruling S4 explaining why exactly one occurrence is
required (a second `TitheAmountPolicy.clamp` call site anywhere in the sweep, or a second
occurrence inside `BranchContentBlocks.swift`, still fails).

Left the numeric `clamped`/`fillFraction`/`grouped` assertions at the original `:83-101`
untouched — they still hold because `RedesignAmountPolicy.clamped`'s call-through returns the
same values.

## Commands and results

Foreground `xcodebuild test`, scheme `Tithe`, project `Tithe.xcodeproj`, destination
`id=A4A9C095-2498-4583-8DB7-53A7713106F0`, derived data
`~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a`. No `CODE_SIGNING_ALLOWED=NO`.

1. Baseline run after the edits — both classes:
   ```
   -only-testing:TitheTests/NodePairIdentityPinTests -only-testing:TitheTests/BranchesPinTests
   -resultBundlePath /private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/task2-fix1-1789073589.xcresult
   ```
   Result: **TEST SUCCEEDED**, 32 tests executed, 0 failures.

2. Mutant run — with `let _ = TitheAmountPolicy.clamp(1)` temporarily inserted as the first
   line of `FitTargetScreen.body` (comment-free, no other change):
   ```
   -only-testing:TitheTests/BranchesPinTests/testNoScreenFileTouchesShippedMoneyPathOrAmountPolicyFiles
   -resultBundlePath /private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/task2-fix1-mutant-1789073635.xcresult
   ```
   Result: **TEST FAILED** — `BranchesPinTests.swift:344: XCTAssertFalse failed -
   Tithe/Screens/Redesign/FitTargetScreen.swift must not reference the SHIPPED amount policy`.
   Mutant killed as expected.

3. Reverted the `FitTargetScreen.swift` edit (removed the inserted line, no residual diff).
   Verified byte-identical to `HEAD`:
   ```
   $ git show HEAD:Tithe/Screens/Redesign/FitTargetScreen.swift | shasum -a 256
   ce9ce34c3284652e77d0509dffa384b5bb523f72f857856500fb3dfb378dc9e1  -
   $ shasum -a 256 Tithe/Screens/Redesign/FitTargetScreen.swift
   ce9ce34c3284652e77d0509dffa384b5bb523f72f857856500fb3dfb378dc9e1  Tithe/Screens/Redesign/FitTargetScreen.swift
   ```
   Match confirmed. `git status --porcelain` after revert showed only the two test files
   modified:
   ```
    M TitheTests/BranchesPinTests.swift
    M TitheTests/NodePairIdentityPinTests.swift
   ```

4. Final verification run (post-revert), both classes again:
   ```
   -only-testing:TitheTests/NodePairIdentityPinTests -only-testing:TitheTests/BranchesPinTests
   -resultBundlePath /private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/task2-fix1-final-1789073717.xcresult
   ```
   Result: **TEST SUCCEEDED**, 32 tests executed, 0 failures.

## Mutant shasums

- `HEAD:Tithe/Screens/Redesign/FitTargetScreen.swift` sha256:
  `ce9ce34c3284652e77d0509dffa384b5bb523f72f857856500fb3dfb378dc9e1`
- Working-tree `Tithe/Screens/Redesign/FitTargetScreen.swift` sha256 after revert:
  `ce9ce34c3284652e77d0509dffa384b5bb523f72f857856500fb3dfb378dc9e1`
- Match: yes.

## Scope

Only `TitheTests/NodePairIdentityPinTests.swift` and `TitheTests/BranchesPinTests.swift` carry
a net diff. `Tithe/Screens/Redesign/FitTargetScreen.swift` was touched only for the mutant
step and reverted to a byte-identical match with `HEAD` before the commit.
