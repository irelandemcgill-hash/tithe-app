# Task 4 — the Philanthropy surfaces tell the truth (executor notes, 2026-09-20)

Branch `fix/philanthropy-truth`, worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/agent-ad823beac619afcf4`, based on `9d1d2bc`
(contains `abc6406`). Code commit `66f5203`. **The captures below are PROPOSALS: nothing lands
until the founder has seen them.**

---

## 1. What changed, and where

| Hunt | Defect (verified in code at `9d1d2bc`) | Fix |
|---|---|---|
| #17 | `ConsequenceConfirmScreen` drew "Transfer pending" / "Tithe is watching for it." unconditionally (`ConsequenceScreens.swift:281-282`), and `RedesignExitChain.consequenceNodeApplies` routes `(.cause, .completed)` to it (`:99-104`) — money already given, announced as an outstanding transfer | `eyebrow`/`sub` injected with today's values as defaults; `ConsequenceConfirmScreen.copy(for:method:)` answers them; `RedesignExitChain.consequenceConfirm` passes them. The routing table is untouched |
| #20 | `RedesignFulfillFlow` handed every record to `FulfillScreen`, which drew transfer words and then opened Every.org | `RedesignObligationMapping.fulfillCopy(method:amount:destination:linkState:rows:)`; `FulfillScreen` gains four defaulted overrides (`headlineOverride`, `subVisible`, `footnoteVisible`, `ctaOverride`) |
| #1 (UI half) | `RedesignObligationMapping.attestVisible` offered "Confirm on my word" for any method past the window (`:138-142`) | `method` is now the first parameter, `guard method == .future else { return false }`. Policy untouched — see §6 |
| #18 | No cause set → `.failed("Could not open donation flow")` → "Couldn't check just now.", with no route to the picker | `RedesignFulfillFlow.needsCauseBeforeGiving(method:hasSelectedCharity:)`, answered in `claim()` **before** `settlementService.settle`; presents `Screen9C_CharityPicker(settingsMode: true)` |

**Money path untouched.** No digest-pinned file is in the diff (`git diff --name-only` over the
eleven names returns nothing) and `MoneyPathDigestPinTests` executed 1 test, 0 failures.

**Flag sites still 34**: `TitheApp.swift` 9, `HomeView.swift` 21, `SessionSetupView.swift` 3,
`CommitFlowSessionScreens.swift` 1 (`grep -rc "#if REDESIGN_ENABLED"`). **`HomeView.swift` is not
in this diff at all** — see §7.

---

## 2. Strings — every one already existed

| String | Source | Status |
|---|---|---|
| "Settled. Nothing is carried." | copy register **row 149**, `final`; `ConsequenceScreens.swift:209` (`ConsequenceCompletedScreen.Copy.sub`) | existing, new surface |
| "Give now" | `CopyBank.swift:1876` (`Obligation.giveCTA`), shipped at `HomeView.swift:1144` | existing, new surface |
| "Give $25 to American Red Cross within 7 days." | `CopyBank.swift:1865` (`Obligation.giveInstruction(amount:cause:)`), shipped at `HomeView.swift:1433` | existing, new surface |
| "Amount" (row key) | already a `fulfillRows` label, `RedesignObligationMapping.swift:101` | existing |
| "your cause" (fallback noun) | the shipped Home's own fallback, `HomeView.swift:1435` | existing |

**Nothing was written.** The gift arms *omit* the eyebrow, the sub, the account rows and the
footnote rather than replacing them. Three register rows appended, marked
`existing string, new surface` (diffstat: `1 file changed, 3 insertions(+)`).

> The citations `HomeView.swift:1103` / `:1393-1395` in the task brief are four and forty lines
> stale on this branch; the live lines are `:1144` and `:1433-1436`, read at `9d1d2bc`. Register
> rows carry the live numbers.

---

## 3. TDD record

**Red (run 1, the three pin classes).** The test target did not compile — the pins name symbols
that did not exist:

```
RedesignObligationFlowPinTests.swift:230: error: type 'RedesignFulfillFlow' has no member 'needsCauseBeforeGiving'
… :231, :232, :233 (same), plus "cannot infer contextual base in reference to member 'cause'/'future'/'wellbeing'"
** TEST FAILED **  (3 failures reported by the build)
```

The compile stopped at the first failing group, so `RedesignObligationMappingTests`
(`attestVisible(method:…)`, `fulfillCopy`) and `ObligationScreensPinTests`
(`ConsequenceConfirmScreen.copy(for:method:)`) are red in the same run by construction — one
Swift test target, one compile. Each of those two pins was then proved to fail *on its own
assertion* by its named mutant (§4), which is the stronger statement.

**Green (run 2).** `-only-testing` the three classes plus the digest pin:

| Class | Executed | Failures |
|---|---|---|
| `RedesignObligationMappingTests` | 15 | 0 |
| `ObligationScreensPinTests` | 14 | 0 |
| `RedesignObligationFlowPinTests` | 14 | 0 |
| `MoneyPathDigestPinTests` | 1 | 0 |

**Green (run 3), the blast radius**: the four above plus `DebugScreenRouterPinTests` (18),
`ReleaseFixtureBoundaryPinTests` (11), `SessionLoopPinTests` (16), `RedesignFixPlanAPinTests` (31),
`ObligationPolicyTests`, `SettlementWitnessTests` (14) — **134 executed**, 0 failures after the two
dated corrections in §5. Every class executed > 0 tests.

---

## 4. Named mutants — five, each killed by its own named assertion, each restored by editor

| Mutant | Edit | Died on |
|---|---|---|
| `attest-offered-on-a-gift` | drop `guard method == .future` in `attestVisible` | `test_theWordIsNeverOfferedOnACharityObligation` — `RedesignObligationMappingTests.swift:149, :150`, `XCTAssertFalse failed` (2 failures) |
| `settled-gift-still-pending` | `copy(for:method:)` returns the unconditional pair | `test_aSettledGiftIsNotAnnouncedAsPending` — `:458` `XCTAssertNil failed: "Transfer pending"`, `:459` `("Tithe is watching for it.") is not equal to ("Settled. Nothing is carried.")` |
| `gift-with-no-cause-reaches-the-rail` | `needsCauseBeforeGiving` returns `false` | `test_aGiftWithNoCauseChosenOpensThePickerInsteadOfTheRail` — `:235` `XCTAssertTrue failed` |
| `fulfil-says-transfer-for-a-gift` | the gift arm returns `FulfillScreen.Copy.cta` | `test_aCharityObligationIsDescribedInGivingWords` — `:166` `("I've made the transfer") is not equal to ("Give now")` |
| `the-branch-catches-fitness-too` | widen the guard to `method != .future` | `test_theMethodBranchLeavesFutureAndFitnessByteIdentical` — 9 failures, all labelled `wellbeing …` |

No mutant was reverted with git; each was undone by editing the same line back.

---

## 5. Two existing pins carry dated corrections (rule unchanged, asserted literal updated)

* `RedesignObligationFlowPinTests.test_theFulfillWorkingStateCarriesTheShippedVoiceOverLabel`:
  `.accessibilityLabel(workingLabel ?? Copy.cta)` → `… ?? ctaOverride ?? Copy.cta`. The rule is
  "the label falls back to the SIGHTED CTA copy"; on a gift the sighted copy is "Give now", so the
  old literal would have held VoiceOver to the transfer words on a giving screen.
* `RedesignFixPlanAPinTests.testTheFourPillSitesWithTheirOwnHapticOptOut`:
  `TithePillButton(Copy.cta, haptic: .none, …)` → `TithePillButton(ctaOverride ?? Copy.cta, haptic: .none, …)`.
  The rule it holds is the `haptic: .none` opt-out, which is unchanged — `RedesignFulfillFlow.claim`
  still plays the one haptic on that tap, including on the arm that opens the picker.

Both call sites' existing sibling assertions (`ObLapsedScreen` keeps the default `.action`, etc.)
are untouched and still green.

---

## 6. The three-method table, before and after

`fulfillCopy` over `{.future, .wellbeing, .cause} × {.linked, .notLinked}`, amount 25
(`test_theMethodBranchLeavesFutureAndFitnessByteIdentical` asserts every cell):

| Method | headline | sub | rows | footnote | CTA |
|---|---|---|---|---|---|
| `.future` **before & after** | `FulfillScreen.Copy.headline(for:)` | `Copy.sub(for:)` | `Copy.rows(for:amount:)` | `Copy.footnote` | "I've made the transfer" |
| `.wellbeing` **before & after** | identical to `.future` | identical | identical | identical | identical |
| `.cause` **before** | "Move it into your savings." / "Link the account you put it into." | the link sentence | From / Into | the watching footnote | "I've made the transfer" |
| `.cause` **after** | "Give $25 to American Red Cross within 7 days." | *absent* | `[("Amount", "$25")]` | *absent* | "Give now" |

The word (`attestVisible`), same table: `.future` unchanged case for case (`nil`/`false`,
`.available`/`false`, `.noDestination`/`true`, window-passed/`true`); `.cause` false in every
case; `.wellbeing` false, which is **not** a Fitness regression — a fitness record is never a money
obligation (`ObligationPolicy.state`, `:81`) and never reaches this screen. **Do-NOT #12 holds:
no dollar figure is introduced anywhere for `.wellbeing`.**

---

## 7. What remains attestable through the POLICY alone

Closing the mapping closes the control a finger can reach on the redesign fulfil screen. It does
**not** close the rule:

* `ObligationPolicy.attest(_:capability:now:)` (`ObligationPolicy.swift:176-177`, digest-pinned)
  still takes **no method**: past the window it converts **any** record, including a `.cause` one,
  to `.completed` with `settledAt`/`attestedAt` set. Nothing in the policy layer knows the
  difference between a transfer and a gift. **This is Proposal 2 — the founder's to convert.**
* `SettlementService.attestWithLiveCapability` (`:270-296`) applies that policy to whatever record
  it is handed, with no method guard of its own (digest-pinned; read only).
* Live callers of that method, enumerated by grep — exactly two:
  1. `RedesignFulfillFlow.attest` (`:111`) — its control is now hidden for `.cause` by this task.
     A hidden control is not a removed capability: any future caller of `attest()` on this view, or
     a restored `attestVisible: true` default, re-opens it.
  2. `HomeView.obligationAttest` (`:1464`), reached from the **shipped** pending hero's secondary
     control (`:1195-1196`), which offers "Confirm on my word" whenever `lastCheckCapability` is
     non-available and **does not branch on method**. That hero is the non-redesign arm's Home.
* Is that second route reachable for a gift **today**? Not by construction: the hero renders only
  for `ObligationSurface`'s `.pending`, which needs `claimedAt` (`ObligationPolicy.state:86`), and
  the charity arm of `SettlementService.settle` (`settleCharity`, `:344-370`) writes
  `settlingRecordId`/`awaitingDonation*` and **never** `claimedAt`. So the gap is closed by an
  accident of the charity flow's shape, **not by a guard** — one future write of `claimedAt` on a
  `.cause` record re-opens "one tap closes a gift no charity received" on the shipped Home.

**Recommendation to the founder (not executed here):** convert Proposal 2 —
`guard record.method == .future` inside `ObligationPolicy.attest` — which closes all three routes
at once and makes the mapping guard a redundancy rather than the only defence.

---

## 8. Captures — proposals, iPhone 17 Pro (E8ABAB3C) · Debug · text size 100% · fixture route

All ten files in `.planning/redesign/philanthropy-truth/`. Status bar overridden to 9:41.
`-titheCauseVariant` is a DEBUG-only capture flag read inside the **existing** `conseqConfirm` and
`fulfill` fixture cases (`DebugScreenRouter.swift`), resolving through the live
`ConsequenceConfirmScreen.copy` / `RedesignObligationMapping.fulfillCopy` / `attestVisible` — no new
`ScreenNode` (`DebugScreenRouterPinTests` still pins 104), `ReleaseFixtureBoundaryPinTests` green.

| File | What I see |
|---|---|
| `conseqConfirm-future-before.png` / `-after.png` | Photo statement screen. Tracked caps eyebrow "TRANSFER PENDING", headline "$25 to American Red Cross.", sub "Tithe is watching for it.", "Done" pill. **Unchanged — `cmp` byte-identical.** |
| `conseqConfirm-cause-before.png` | The base has no cause arm, so this *is* what a member whose gift completed saw: the same "TRANSFER PENDING" screen. Byte-identical to `conseqConfirm-future-before.png` |
| `conseqConfirm-cause-after.png` | Same photo, same headline, **no eyebrow**; sub now "Settled. Nothing is carried."; "Done". The headline block sits ~1 rung lower because the eyebrow and its 16pt gap are gone (bottom-anchored statement layout); nothing else moved |
| `fulfill-future-before.png` / `-after.png` | "$25 / OUTSTANDING" hero, "Link the account you put it into.", "Tithe cannot see it arrive until the account is linked.", AMOUNT $25 / INTO Not linked, the once-per-open footnote, "I've made the transfer", "Confirm on my word". **Unchanged — `cmp` byte-identical.** |
| `fulfill-cause-before.png` | Byte-identical to the Future before: the transfer screen is exactly what a charity obligation drew |
| `fulfill-cause-after.png` | "$25 / OUTSTANDING" hero; headline "Give $25 to American Red Cross within 7 days."; **no sub**; a single AMOUNT $25 row; **no footnote**; "Give now"; **no "Confirm on my word"** |
| `obLapsed-before.png` / `-after.png` | The Future lapsed screen ("The 7 days passed. The transfer hasn't moved.", "I've made the transfer", "View details"). **Unchanged — `cmp` byte-identical**, included because #1 touches the word this screen's sibling offers |

`cmp` results, all five pairs:

```
conseqConfirm-future : byte-identical
fulfill-future       : byte-identical
obLapsed             : byte-identical
conseqConfirm-cause  : differs (the fix)
fulfill-cause        : differs (the fix)
```

**One thing for the founder's eye:** with the footnote and the second row gone, the gift fulfil
screen carries a large empty band between the AMOUNT row and the "Give now" pill (the two existing
`Spacer(minLength:)` rungs absorb it). It is calm and on-token, and no constant was invented to
close it — but if the founder wants the block re-balanced, that is a layout decision, not a copy
one, and it is a separate change.

**Not captured, deliberately:** the "cause with the picker presented" state. Reaching it means
tapping "Give now" on a live route, and the instruction for this task is that captures stop at the
screen. The guard is proved instead by `test_aGiftWithNoCauseChosenOpensThePickerInsteadOfTheRail`,
which also asserts the guard precedes `settlementService.settle` in source order.

---

## 9. `HomeView.swift` — deliberately NOT edited

The dispatch note said the #18 fix lands in `HomeView.applyObligationResult` (which is where the
hunt's own "suggested fix" column points, `.planning/audits/2026-09-20-silent-failure-hunt.md`
row 18 — a column that row marks `fix site no`, i.e. unverified). **The task brief and the plan
both say the opposite**, and they are later and more specific:

* brief Step 7: "**`HomeView.applyObligationResult` is deliberately NOT edited**: the fix belongs
  where the fact is known, one layer earlier, and that keeps this task out of the 21-site flag
  file entirely."
* plan Global Constraints: "The one task that edits a flag-site file is **Task 6**."

So the guard sits in `RedesignFulfillFlow.claim()`, before the rail, and **no `HomeView.swift`
commit exists on this branch**. That also keeps this task clear of the two `.onChange` observers
another task is adding to that file right now (`b09712e`, `a87a963`) — zero conflict surface.

The residual the brief names stays open: on the **pre-flag shipped route** a `.cause` `.failed`
still maps to "Couldn't check just now." (`HomeView.swift:1497`). That is **Proposal 5**, recorded,
not fixed here.

**One deviation from the brief's own code, and why.** Step 7 writes
`@EnvironmentObject var donationService: DonationService` into `RedesignFulfillFlow`. That would
break an existing money-path pin: `RedesignObligationFlowPinTests
.test_theClaimAndTheAttestMakeExactlyTheShippedCalls` bans the token `DonationService` in that
exact file. Rather than weaken a money-path guard to fit the brief, `claim()` reads
`DonationStore().loadSelectedCharity() != nil` — the same stored fact
`SettlementService.settleCharity` reaches through `donationService.selectedCharity` (loaded from
that store at `DonationService.swift:52`, written alongside it by the picker,
`Screen6_Redirect.swift:213-214`) — at **tap** time, so returning from the picker and tapping again
goes through. The pin stayed green, untouched.

The brief's Step 5 named three `FulfillScreen` overrides; a fourth, `subVisible`, was needed: a
Philanthropy member has no linked destination, so `linkState` is `.notLinked`, whose sub is "Tithe
cannot see it arrive until the account is linked." — false of a gift, and the state matrix
(plan §3.3) says the sub is absent. It is defaulted `true`, so no existing call site moves.

---

## 10. Verification totals

* Full suite, one run on this branch, simulator `E8ABAB3C`, DerivedData `tithe-proposals`:
  **2615 executed, 4 skipped, 0 failures — `** TEST SUCCEEDED **`**.
  This task adds **5** tests (`test_theWordIsNeverOfferedOnACharityObligation`,
  `test_aCharityObligationIsDescribedInGivingWords`,
  `test_theMethodBranchLeavesFutureAndFitnessByteIdentical`,
  `test_aSettledGiftIsNotAnnouncedAsPending`,
  `test_aGiftWithNoCauseChosenOpensThePickerInsteadOfTheRail`), so the base at `9d1d2bc` measures
  **2610** — consistent with the lane's last known 2603+ plus the four fix commits between them.
  `MIN_IOS_TESTS` is **not** bumped here: the plan gives the floor bump to its own close-out
  `chore(gate):` commit.
* Debug build: **SUCCEEDED** (the build the captures were taken from).
* Release build: **SUCCEEDED**, simulator, `-configuration Release` (redesign flag ON), no errors.
* `scripts/ship-check.sh` was **not** run (it targets the lane's simulator and DerivedData).
