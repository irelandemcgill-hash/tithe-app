# FD-123(b) — once the window has passed, the member may confirm on their word

**Status: NOT APPLIED.** Nothing here is deployed, nothing here is merged into the lane, and no
money moved or was simulated at any point. The founder converts this; the agent does not.

| | |
|---|---|
| Date | 2026-09-19 |
| Ruling | founder, 2026-09-19, verbatim: **"FD-123 a yes, b yes, c yes"** |
| Decision row | FD-123(b), `.planning/FOUNDER-OPEN-DECISIONS.md:152` |
| Register | `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §T addendum 5 |
| Code branch | `proposal/attest-after-window` @ `d0733dd`, **stacked on** `proposal/witness-all-obligations` @ `a45de30` |
| Patch | `.planning/proposals/2026-09-19-attest-after-window.patch` (the diff **over proposal 1**) |
| Backend | **untouched.** There is no server-side attest, and none is needed — §4. |
| Swift tests | **full suite: 2568 executed, 4 skipped, 2 failures** — both failures are the digest tripwire in `MoneyPathDigestPinTests`, naming `ObligationPolicy.swift` and `SettlementService.swift`. No other test fails. 11 new pins across the two proposals. |
| Digest re-pin needed | **Yes, one** — `ObligationPolicy.swift`. Digest in §8. Not re-pinned here. |
| Release build | `xcodebuild build -configuration Release` for the simulator, on this stacked branch: **BUILD SUCCEEDED** |
| Copy | **no string is minted.** One `final` register row becomes incomplete and is raised as a P-item — §7. |

---

## 1. The ruling

> "FD-123 a yes, b yes, c yes"
> — founder, 2026-09-19

FD-123's own wording for (b), which this implements:

> "Once the 7-day window has passed, the member may confirm on their word (the existing attest
> path)."

## 2. The defect, in the code

On day 8 a member with a linked, consented, working account can do **nothing**, and there is no
expiry on that.

1. **A later transfer cannot match.** `backend/functions/witnessRule.js:95-96` — the deadline is
   `incurredAt + WINDOW_DAYS * 86400` and a candidate dated past it is refused. Deterministic, so
   "check again later" never helps.
2. **Attestation is refused.** `Tithe/Services/ObligationPolicy.swift:92-97` (pre-patch)
   returns `false` for `.available`, and `:155` (pre-patch) turns that into `nil` — the refusal.
   The capability is the server's fact (`backend/functions/index.js` sets `capability =
   "available"` by default and only downgrades it), and
   `SettlementService.attestWithLiveCapability` (`Tithe/Services/SettlementService.swift:259-270`)
   re-reads it live rather than trusting a cached one. A member whose bank works is therefore
   structurally barred from the word.
3. **The record is `.lapsed` and gates every session.** `ObligationPolicy.state(of:now:)`
   (`:67-76`) answers `.lapsed` once `now > windowCloses`; `gatesNextSession` (`:80-88`) returns
   true for it; `SessionService.canStartSession` refuses the start
   (`Tithe/Services/SessionService.swift:261`, READ-ONLY here and untouched). `lapse(_:)`
   (`:143-145`) only clears `claimedAt` and stamps `lapsedAt` — nothing reopens anything.
4. **The screen promises a remedy the code does not provide.**
   `Tithe/Screens/Redesign/ObligationScreens.swift:156`: "It stays open until you move it.
   Reclaiming cannot start again until it does." Past day 7, moving it changes nothing.

Combined with (a) — a transfer made on the day of the exit could never be witnessed — a member
could reach this state **having actually paid**.

**Verified-in-code.** Every line above was read this session against the current lane head. Note
one correction to the earlier analysis: the prior document said the server "re-checks capability
live server-side", which is easy to read as *the server would refuse an attestation*. It would
not. There is no attest endpoint and no attest concept in `backend/` at all (grepped: the word
appears only in two comments and a test comment). Attestation is written to the device's own
`ConsequenceRecord` (`ObligationPolicy.attest` → `ConsequenceStore.update`), and
`ConsequenceStore` is a `UserDefaults` blob with no Firestore call anywhere in it. **So (b) needs
no backend change and this proposal makes none.**

## 3. The design chosen

**One predicate, in the one pure function that already owns the refusal.**

```swift
static func windowHasPassed(for record: ConsequenceRecord, now: Date) -> Bool {
    now > windowCloses(for: record)
}

static func attest(_ record: ConsequenceRecord, capability: WitnessCapability, now: Date) -> ConsequenceRecord? {
    guard canAttest(capability) || windowHasPassed(for: record, now: now) else { return nil }
    …
}
```

Three things fall out of choosing `attest` rather than `canAttest`:

- **`SettlementService` does not change at all.** It already passes the record and the clock
  (`SettlementService.swift:272-290`) and already treats a nil return as *the* refusal, never
  inferring one locally. The fix reaches the rail through the seam that was already there.
- **`canAttest(_:)` keeps its meaning** — "the witness structurally cannot operate" — so every
  existing pin on it stands unchanged, and nothing else that asks only about capability shifts
  under it.
- **The boundary is the one the app already uses.** `windowHasPassed` is `windowCloses`, the same
  arithmetic `state(of:)` reads and the same the backend rule's deadline uses. Day 7 inclusive is
  still open.

**The window, not `.lapsed`.** The ruling is about the seven days, and `state(of:)` answers
`.outstanding` — never `.lapsed` — for a member who never tapped "I've made the transfer"
(`:74`). Gating on `.lapsed` would leave exactly that member locked out, which is the same defect
in a smaller room. Named mutant (b2) is the pin.

### The UI half, and why it is two lines

The route already exists. Home resolves a lapsed record to `ObLapsedScreen`
(`RedesignHomeFlow.swift:127-138`); its CTA calls `completeTransfer`, which presents
`RedesignFulfillFlow` (`HomeView.swift:355-366`); `FulfillScreen` already draws a quiet
"Confirm on my word" under its pill, gated by `attestVisible`
(`ObligationScreens.swift:150-153`). So the member's door is already on the screen — it was
simply never shown to them.

`RedesignObligationMapping.attestVisible` gains the window fact. It has to, for a reason worth
stating: the old rule reads `settlementService.lastWitnessCapability`, which is `nil` until a
check has run this foreground, and `nil` renders nothing. A lapsed member's ordinary first render
would otherwise have the policy allowing the word and no control to tap. Named mutant (b3).

### The design rejected

**Change `canAttest` to take the state and thread it through every caller.** That was the earlier
sketch. It is strictly larger — a new signature on a pure function, `SettlementService` (a
digest-pinned money-path file) edited to pass a state it does not currently compute, and two
digests to re-pin instead of one. It buys nothing the chosen shape does not already have.

## 4. What attesting actually does, today and after

Unchanged by this patch, stated because the founder should see it plainly:

- `ObligationPolicy.attest` returns a record with `outcome: .completed`, `settledAt: now`,
  `attestedAt: now`, and **no** `witnessedTransactionID` (`:154-157`, pre-patch numbering).
- `state(of:)` reads that as `.attested` (`:70-72`), permanently.
- `gatesNextSession` returns false for `.attested` (`:85`) — **the member can start a session
  again.** That is the point of the ruling.
- `countsTowardPublicTotal` requires `.verified` **and** a witnessed transaction id (`:100-102`),
  so an attested settlement is **never** counted in a public number. Ruling C's discipline is
  intact.
- Home shows the settled card with the caption "on your word"
  (`CopyBank.Obligation.attestedCaption`, `HomeView.swift:1167`); the Ledger row reads "On your
  word" (`RedesignObligationMapping.ledgerStatus`, `:68`). Both are existing `final` strings for
  exactly this state.
- Nothing is written to Firestore. Attestation is a device fact.

## 5. The abuse surface, stated plainly

**A member can now always wait seven days and confirm on their word instead of moving the
money.** That is true, it is the direct consequence of the ruling, and the founder should hold it
consciously rather than discover it.

Three things bound it, none of which is a defence of the door itself:

1. **The door already exists for a large population.** Every member without a linked or consented
   destination account can attest today, on day one, with no wait — `canAttest` returns true for
   `.notConsented`, `.noDestination`, `.itemDisconnected`, `.refreshUnsupported`. This patch
   aligns the witnessed population with the unwitnessed one rather than opening a new kind of
   door. A member who wanted the free exit could already get it by unlinking.
2. **It costs a week of gated sessions.** Until the word is given, `.lapsed` blocks every session
   start. The patient abuser is buying nothing they could not have had faster by unlinking.
3. **It is marked forever and counted never.** `.attested` is permanent, visible in the Ledger as
   "On your word", and excluded from every public total.

What it is weighed against: today, a member who **paid** and was eight days late is locked out of
their own app with no expiry and a screen telling them to do something that cannot work. That is
the failure this closes.

**Not proposed, and available if the founder wants the door narrower:** a cap on how many
obligations one member may settle on their word; or a longer wait than the window itself. Both
are new policy, both need their own ruling, and neither is in this patch.

## 6. Member stories, before and after

| # | Member | Today | With this patch |
|---|---|---|---|
| 1 | Paid on day 8, bank linked and working | no match (deadline passed), no word (capability `.available`), `.lapsed`, every session blocked, forever | taps "I've made the transfer", reaches the fulfill screen, sees "Confirm on my word", settles `.attested`, sessions unblocked |
| 2 | Paid on day 3, bank linked and working | the witness sees it, `.verified` | identical — the first seven days are untouched |
| 3 | Never claimed, day 8, bank working | `.outstanding` forever, every session blocked | can confirm on their word (mutant (b2)'s case) |
| 4 | No linked account, day 1 | can already confirm on their word | identical |
| 5 | Day 7 exactly, at the boundary second | still `.pendingWitness`; the word refused | identical — day 7 inclusive is still the witness's |
| 6 | Attested on day 8, then checks history | n/a | Ledger reads "On your word"; never in a public total |

## 7. Copy — no string is minted here

Two `final` register rows are involved. **Neither is rewritten by this patch.**

### Reused, not written

| String | Register | Where |
|---|---|---|
| **"Confirm on my word"** | `.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv:463`, status `final`, law check `pass` | `FulfillScreen.Copy.secondary`, `Tithe/Screens/Redesign/ObligationScreens.swift:478`; shipped counterpart `CopyBank.Obligation.attestCTA`, `Tithe/Utilities/CopyBank.swift:1877`; prototype `Tithe Prototype.dc.html:1484` |

This is the existing attest affordance on the existing screen. The patch only stops hiding it.
No new string reaches a live surface.

### The row that becomes incomplete — a P-item for the founder

| String | Register | Where |
|---|---|---|
| **"It stays open until you move it. Reclaiming cannot start again until it does."** | `copy-register.csv:450`, status `final`, law check `pass` | `ObLapsedScreen.Copy.sub`, `Tithe/Screens/Redesign/ObligationScreens.swift:156` (the register's own citation, `:124`, is stale by 32 lines — flagged for correction) |

The sentence is not false today. After this patch it is **incomplete**: moving it is no longer
the only thing that reopens reclaiming, and a member reading it would not learn that the word is
now available one screen on. Under the copy rule that is a founder decision, so the lane mints
nothing. Three options, **all proposals**, house voice checked (no em dash, no exclamation, no
emoji, no "owed", no "window", no punishment language, no celebration):

- **P-b-1 (smallest true change, keeps the second sentence exactly).**
  "It stays open until you move it or confirm on your word. Reclaiming cannot start again until
  it does."
  *Why:* one clause added; the pronoun in sentence two still resolves; states the member's real
  options. *Against:* "confirm on your word" now appears on the lapsed screen and again as the
  control's label one screen on, which is repetition rather than new information.

- **P-b-2 (states what changed, which the member cannot infer).**
  "Tithe can no longer watch for this transfer. Confirming it is what reopens reclaiming."
  *Why:* passes the three-question test most cleanly — it explains something the interface
  cannot show, which is that the watching has stopped. Pairs with the headline above it, which
  already says the seven days passed. *Against:* drops "It stays open", a phrase the surface has
  carried since the prototype.

- **P-b-3 (cut to one sentence).**
  "Reclaiming cannot start again until you settle it."
  *Why:* the headline already says the seven days passed and the transfer has not moved; the
  second sentence is the only one that tells the member their current state. *Against:* "settle
  it" is a verb this surface has not used before, and the vocabulary law reserves "Settled" for
  the state.

**A second, related decision, design not copy:** should the lapsed screen carry "Confirm on my
word" **itself**, rather than one screen deeper behind "I've made the transfer"? The patch keeps
the member on the existing route because that route already exists and needs no new control on a
frozen screen. The case for moving it up is that "I've made the transfer" is an odd door to walk
through on the way to saying you have not been witnessed. Raised, not decided; it would be a new
control on `ObLapsedScreen` and belongs in its own plan with a reference PNG.

The lapsed headline ("The 7 days passed. The transfer hasn't moved.", `copy-register.csv:449`)
stays true and is untouched.

## 8. Files touched, and the digest pin

| File | Change | Digest-pinned |
|---|---|---|
| `Tithe/Services/ObligationPolicy.swift` | `windowHasPassed(for:now:)`; one `\|\|` in `attest` | **yes** |
| `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift` | `attestVisible` gains `windowHasPassed:` | no |
| `Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift` | passes the fact | no |
| `TitheTests/ObligationPolicyTests.swift` | five pins | no |
| `TitheTests/RedesignObligationMappingTests.swift` | one pin, one call site updated | no |
| `TitheTests/SettlementWitnessTests.swift` | one pin | no |

`SettlementService.swift` is **not** touched by this proposal (proposal 1 touches it).
`SessionService.swift`, `SessionPhase.swift`, `ShieldEnforcementService.swift`, `Schema*.swift`,
`TitheMigrationPlan.swift` and `LaunchConfigService.swift` are untouched by both. No
`#if REDESIGN_ENABLED` site is added or removed. No member-facing string is added or changed.

`MoneyPathDigestPinTests` **will fail on this branch**, and that is the tripwire working. It is
deliberately **not** re-pinned here; the digests are reported so the founder's conversion commit
carries them.

| File | Pinned digest (lane) | New digest |
|---|---|---|
| `Tithe/Services/ObligationPolicy.swift` | `ff9851131895bd1b65f85d4b8a08e99a10770def0c64aa29013956ef3d246be0` | `813b5edae928fc2487874c9d60e95c0182a702acac7e34df10480d054a0a5ab0` |
| `Tithe/Services/SettlementService.swift` (from proposal 1) | `0944ffbfb9d36e448dd4ef9d3d34e0db9160a3e331087ef1d2fe9e5d13041403` | `d9b34e475f39e788b4d99567b91de680152a8c7b223aa8e0301bac423a7aa7e6` |

## 9. Tests, counts, mutants

Written before the implementation, in the same sitting.

| Pin | File | What it holds |
|---|---|---|
| `testTheWindowBoundaryIsExactlyTheOneTheStateUses` | `ObligationPolicyTests` | day 7 inclusive is open; day 7 + 1s is not — the same boundary `state(of:)` reads |
| `testAttestIsAllowedOnceTheWindowHasPassedEvenWhereTheWitnessCanOperate` | `ObligationPolicyTests` | the ruling itself, plus `gatesNextSession` false afterwards |
| `testAnUnclaimedObligationPastTheWindowCanAlsoBeAttested` | `ObligationPolicyTests` | the never-claimed member, who is `.outstanding` and not `.lapsed` |
| `testAttestIsStillRefusedInsideTheWindowWhereTheWitnessCanOperate` | `ObligationPolicyTests` | Ruling C intact for the seven days |
| `testCanAttestStillAnswersForCapabilityAlone` | `ObligationPolicyTests` | the capability rule did not shift under anything downstream |
| `test_attestIsVisibleOnceTheWindowHasPassedWhateverTheCapability` | `RedesignObligationMappingTests` | the control is on screen, including on a first render with no capability yet |
| `testAttestIsAllowedOnceTheWindowHasPassedEvenWithAWorkingWitness` | `SettlementWitnessTests` | the rule reaches the rail with no change to `SettlementService`, and the store carries it |

**The count, measured rather than assumed.** The full suite on the stacked branch executed
**2568** tests (4 skipped) with **2 failures**, both of them assertions inside the single test
`MoneyPathDigestPinTests.test_everyMoneyPathFileMatchesItsPinnedDigest` — one for
`ObligationPolicy.swift`, one for `SettlementService.swift`. Nothing else fails. The two
proposals add **11** tests (4 in proposal 1, 7 here), corroborated by a static count across
`TitheTests` at the lane head versus this branch (2563 → 2574, +11). That implies a lane
baseline of **2557 executed**, one below the 2558 the brief expected — flagged rather than
asserted, since this session did not run the suite on the bare lane head.

**Named mutants, killed by named assertions:**

- **(b1) — restore `guard canAttest(capability)` alone.** Dies on
  `testAttestIsAllowedOnceTheWindowHasPassedEvenWhereTheWitnessCanOperate`
  (`XCTAssertEqual(attested?.attestedAt, pastWindow)` on a nil) and on
  `testAttestIsAllowedOnceTheWindowHasPassedEvenWithAWorkingWitness`
  (`XCTFail("the member with a working bank is still locked out past the window")`).
  Applied and run: **2 failures** in `ObligationPolicyTransitionTests` plus the `SettlementWitnessTests` pin.
- **(b2) — gate on `state(of:) == .lapsed` instead of the window.** Dies on
  `testAnUnclaimedObligationPastTheWindowCanAlsoBeAttested`'s `XCTAssertNotNil`.
  Applied and run: **1 failure**, exactly that test (plus the `SettlementWitnessTests` pin, whose fixture is also never-claimed).
- **(b3) — ignore `windowHasPassed` in `attestVisible`.** Dies on
  `test_attestIsVisibleOnceTheWindowHasPassedWhateverTheCapability`'s two assertions.
  Applied and run: **2 failures**, both in that test.

## 10. Backward compatibility, and the ship/deploy order

**This proposal changes no wire format and no server behaviour.** The four-cell matrix is
therefore degenerate, and that is the useful fact:

| Client | Server | What happens |
|---|---|---|
| old client / old server | today: no route out past day 7. |
| old client / new server | identical — the server has no attest concept to change. |
| new client / old server | the attest path works. It never touched the backend; it writes the device's own record. `attestWithLiveCapability` still runs one free `witnessCheck` first (so the witness always wins over the word), and the deployed server answers that exactly as it does now. |
| new client / new server | identical to the row above. |

So (b) can ship with the app **whether or not the founder has deployed (c)**. There is no
ordering hazard between them. The only coupling is the shared branch: proposal 2 is stacked on
proposal 1, so applying 2 without 1 requires re-basing the patch.

**One behaviour worth naming across the two:** proposal 1's stored-match replay means a check
can answer `match` from a document written on an earlier call, including after the window has
closed. So a member who genuinely paid inside the window and is attesting late may find the
witness settles it `.verified` instead — which is better than `.attested` and happens on its own,
because `attestWithLiveCapability` runs the free check first (`SettlementService.swift:259-266`).
The two proposals compose in the member's favour.

## 11. Conversion steps (the founder's, not the agent's)

1. Read this document and rule the **copy P-item in §7** (and the design question beneath it).
   The code does not wait on it — the sentence is incomplete, not false — but it should not sit.
2. Apply, **in order**, on a branch cut from the lane head:
   ```
   git checkout -b <branch> redesign-2026-09
   git apply .planning/proposals/2026-09-19-witness-all-obligations.patch
   git apply .planning/proposals/2026-09-19-attest-after-window.patch
   ```
   `git apply --check` has been run for both, in that order, against a clean checkout of
   `redesign-2026-09`, and passes.
3. Swift: full suite. Expected 2568 executed, 4 skipped, and the two digest-pin failures until step 4 is done.
4. **Re-pin** `ObligationPolicy.swift` **and** `SettlementService.swift` in
   `TitheTests/MoneyPathDigestPinTests.swift` with the digests in §8, **in the same commit**,
   with a message quoting the founder's grant. This agent wrote no approval language and none
   appears in either branch.
5. **No deploy is required for (b).** Proposal 1's deploy is separate and is the founder's step,
   stamped in `backend/functions/DEPLOYED.md` in the same sitting.

## 12. Deferred, deliberately

1. **The shipped (pre-redesign) Home has no attest affordance for a lapsed record.** Its
   `.pending` hero carries the attest link (`HomeView.swift:1150-1155`) and a lapsed record never
   reaches that hero — `ObligationSurface.resolve` answers `.lapsed`
   (`ObligationSurface.swift:26-35`). Release ships the redesign (`RedesignFlagPinTests`), so
   this is the rollback surface only. Adding a control there would put "Confirm on my word" on a
   surface the register does not carry it for. **Raised, not built.**
2. **"Confirm on my word" on the lapsed screen itself** rather than one screen deeper — §7.
3. **A cap on attestations per member** — §5.
4. **The register's stale line citation** for `ObLapsedScreen.Copy.sub` (`:124` → `:156`) — a
   one-cell correction, not made here because the register is copy-authority territory.

## 13. What the 2026-09-24 hardware walk must show

1. Incur a Future obligation on a **linked and consented** account, so the capability is genuinely
   `.available` (the simulator cannot produce this — it is the whole reason this is a hardware
   item).
2. Move the clock past day 7 (or use a seeded record with `TITHE_WITNESS_LAUNCH_EPOCH`, the
   existing DEBUG seam, `ObligationPolicy.swift:47-59`).
3. Home must show the lapsed screen. Tap "I've made the transfer".
4. **"Confirm on my word" must be on the fulfill screen** — pre-patch it is not, because the
   capability is `.available`.
5. Tap it. The obligation must settle, the Ledger row must read "On your word", and **a session
   must start**. That last one is the ruling.
6. Confirm the Clarity/public totals do **not** move: an attested settlement is never counted.
