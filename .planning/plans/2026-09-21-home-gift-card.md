# Home's obligation cards say the right path for a gift (2026-09-21) — STAGED, unlanded

Lane `redesign-2026-09`, commit read `7c22853b`. Copy proposal: `.planning/proposals/2026-09-21-home-gift-card-copy.md`
(tithe-copywriter; P-64a/b, P-65a/b, P-66a/b; **none approved**). Build branch:
`staged/home-gift-card`, worktree `~/Tithe-staged-ux` is NOT reused: cut a new branch from the lane
in the same folder is forbidden (no branch switching), so the implementer works in a NEW worktree
`~/Tithe-staged-gift`. Nothing lands without the founder's numbered grant.

## Gap Audit

### 1. Checklist

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| H1 | Home, an OUTSTANDING gift | `HomeScreen.swift:534` prints `Copy.toFuture` ("to Future", `:1061`); `:544` the pill `Copy.completeTransferCTA` ("Complete transfer", `:1077`); the note is `refusalNotice`'s second sentence, "Reclaiming starts again once you move it." (`:1072-1076`). None checks the path. A gift reaches the card: `ObligationSurface.swift:21` admits `.cause` | A false statement of where the money goes, and a wrong verb, on the path App Review is steered to (FD-131(d)) | blocks an honest Review walk | this plan |
| H2 | Home, a SETTLED gift | `HomeScreen.swift:741` prints `Copy.reachedFuture` ("reached Future", `:1088`) | same | degrades | this plan |
| H3 | The fulfil screen for a gift | already path-aware: `RedesignObligationMapping.fulfillCopy` (`:132-150`), "Give now" | none; it is the pattern to follow | — | — |
| H4 | The card's tap for a gift | `completeTransfer` closure | *not-yet-checked:* that the closure routes a gift to the give flow and not the transfer flow; the implementer traces it and reports; if it routes wrong, STOP and report, do not fix here | unknown | implementer's trace |

### 2. Interaction model

No async or multi-step change: one boolean decides which of two fixed strings three `Text`s and one pill draw.

```mermaid
stateDiagram-v2
    [*] --> Outstanding
    Outstanding --> FutureWords: record.method == .future
    Outstanding --> GiftWords: record.method == .cause
    FutureWords --> [*]: unchanged, byte-identical to today
    GiftWords --> [*]: P-64 / P-65 / "Give now"
```

```mermaid
sequenceDiagram
    participant F as RedesignHomeFlow (mapping)
    participant C as RedesignHomeContent
    participant S as HomeScreen
    F->>C: obligationIsGift = (record.method == .cause)
    C->>S: content
    S->>S: Copy.destinationLine(isGift:), Copy.blockingNote(isGift:), Copy.obligationCTA(isGift:), Copy.settledLine(isGift:)
```

### 3. Component and state specification

| Component | State | Future (unchanged) | Gift (PROPOSED default on the branch) |
|---|---|---|---|
| outstanding destination line | — | "to Future" | P-64a "to Philanthropy" |
| blocking note | — | "Reclaiming starts again once you move it." | P-65a "Reclaiming starts again once you give it." |
| pill | — | "Complete transfer" | "Give now" (`CopyBank.Obligation.giveCTA`, final) |
| settled line | — | "reached Future" | P-66a "reached Philanthropy" |

Tokens, fonts, spacing: untouched. Carried, not settled: H4 if the trace finds a wrong route; the
"b" candidates (the cause's own name) need a wrap check at 30 characters before they could be chosen.

---

# Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** One unlanded commit in which Home's two obligation cards draw gift words for a gift and today's exact words for Future.

**Architecture:** One `Bool` on `RedesignHomeContent`, set by the mapping from the record's method; four small pure `Copy` functions on `HomeScreen`; fixtures default to `false` so every existing capture is byte-identical.

**Tech Stack:** SwiftUI, XCTest.

**Spec:** the Gap Audit above; `.planning/proposals/2026-09-21-home-gift-card-copy.md`.

## Global Constraints

- Work only in `~/Tithe-staged-gift` on `staged/home-gift-card`. `git add`/`git commit` only; no push, reset, stash, clean, rebase, merge, `checkout --`, branch switching. Commit ends with `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`. The strings are PROPOSED: say so in code comments and the commit; never "approved".
- Do not edit: `ObligationSurface`, `ObligationPolicy`, `ConsequenceRecord`, `ConsequenceService`, `SettlementService`, `DonationService`, `SessionService`, or any other gated file; `CopyBank.swift`'s existing strings; the copy register; `Tithe.xcodeproj`; `PaywallScreen.swift`. No new files. No `#if`.
- Future's words must stay byte-identical: the existing pins on `toFuture`, `completeTransferCTA`, `reachedFuture`, `completeTransferNote` keep passing unchanged.
- This Mac: `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`; simulator `3B1D3859-0777-4F3F-AFF6-BEE14DA67F54` (text size must read `large`; change no setting); DerivedData `$HOME/Library/Developer/Xcode/DerivedData/tithe-lane-origmac` only; `COMPILATION_CACHE_ENABLE_CACHING=NO`; `pgrep -x xcodebuild` empty before any build or stop and report.

### Task 1: the gift words

**Files:** Modify `Tithe/Screens/Redesign/RedesignHomeContent.swift` (add `let obligationIsGift: Bool` with a default of `false` in its initialiser so no fixture call site changes; if the struct uses a memberwise init with no defaults, add an explicit init parameter defaulted to `false` and REPORT how you did it), `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift` (set it from the surfaced record's `method == .cause`; read how `outstandingReclaimedLabel` at `:156` gets its record and use the same source), `Tithe/Screens/Redesign/HomeScreen.swift` (`:534`, `:539-543`, `:544`, `:741`, and the `Copy` enum). Test: the existing Home test file that already pins `HomeScreen.Copy` strings (grep `TitheTests` for `completeTransferCTA`); add the tests there.

- [ ] **Step 1: failing tests** (names exact):

```swift
    /// Home gift card, PROPOSED P-64a / P-65a / P-66a (not approved). Future's words are untouched.
    func test_homeObligationCopyIsPathAware() {
        XCTAssertEqual(HomeScreen.Copy.destinationLine(isGift: false), "to Future")
        XCTAssertEqual(HomeScreen.Copy.destinationLine(isGift: true), "to Philanthropy")
        XCTAssertEqual(HomeScreen.Copy.obligationCTA(isGift: false), "Complete transfer")
        XCTAssertEqual(HomeScreen.Copy.obligationCTA(isGift: true), CopyBank.Obligation.giveCTA)
        XCTAssertEqual(HomeScreen.Copy.blockingNote(isGift: false), "Reclaiming starts again once you move it.")
        XCTAssertEqual(HomeScreen.Copy.blockingNote(isGift: true), "Reclaiming starts again once you give it.")
        XCTAssertEqual(HomeScreen.Copy.settledLine(isGift: false), "reached Future")
        XCTAssertEqual(HomeScreen.Copy.settledLine(isGift: true), "reached Philanthropy")
    }
```

  plus one mapping test, in the file that already tests `RedesignHomeMapping`, asserting `obligationIsGift` is `true` for a `.cause` record and `false` for a `.future` one, built the way that file's existing tests build their inputs.
- [ ] **Step 2:** run the two classes; expected: compile error on the missing members (a succeeding build is the failure signal).
- [ ] **Step 3: implement.** In `HomeScreen.Copy`:

```swift
        // PROPOSED 2026-09-21 (P-64a, P-65a, P-66a; not approved). A gift reaches these cards
        // (`ObligationSurface.swift:21`); Future's words are returned unchanged.
        static func destinationLine(isGift: Bool) -> String { isGift ? "to Philanthropy" : toFuture }
        static func obligationCTA(isGift: Bool) -> String { isGift ? CopyBank.Obligation.giveCTA : completeTransferCTA }
        static func blockingNote(isGift: Bool) -> String {
            isGift ? "Reclaiming starts again once you give it." : completeTransferNote
        }
        static func settledLine(isGift: Bool) -> String { isGift ? "reached Philanthropy" : reachedFuture }
```

  and replace the four uses with `Copy.destinationLine(isGift: content.obligationIsGift)` and so on. Change nothing else in the view.
- [ ] **Step 4:** tests pass; then mutation-verify: (m1) make `destinationLine` ignore `isGift`; (m2) make the mapping always pass `false`. Each must fail its named test. Revert by inverse edit.
- [ ] **Step 5, trace H4 by reading only:** follow the card's `completeTransfer` closure from `HomeScreen` to its binding in the Home flow and say, with file:line, where a `.cause` record is sent. If it is sent to the transfer fulfil flow rather than the gift's, STOP and report; change nothing for it.
- [ ] **Step 6, pictures:** `obOutstanding` and the settled node are fixture screens that default to Future, so they must be byte-identical before and after (capture `-titheScreen obOutstanding` before your edit and after, `cmp`). For the GIFT look, do not add a fixture: report that no fixture draws it, and the controller will decide how to show it.
- [ ] **Step 7:** run `RedesignDesignLinterTests`, `RedesignFlagPinTests`, the two classes you edited, and every test class whose name contains `Home`; report executed / failed per class. Commit `feat(home): the obligation cards say the gift's words for a gift (PROPOSED P-64a/65a/66a; STAGED, unlanded)`.
