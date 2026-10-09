# The opening: holistic review (2026-10-09)

Branch `staged/opening` @ `895678ee` (plan `.planning/plans/2026-10-09-the-opening-01-05.md`, her words addendum 68:
"approve the opening plan, board photos for now, dots as indicators. then conduct a holistic code review").

Four read-only reviewers, plus the ship check: holistic quality and security (code-reviewer), Swift (swift-reviewer),
accessibility (a11y-architect), board fidelity (tithe-product-designer). Their findings are asserted-by-others; the
ones marked **checked** were confirmed in code or in the pictures by the controller.

**Decision: REQUEST CHANGES.** No critical finding, no security or privacy issue, no member can be stranded. The ship
check fails on the test floor, and four fixes should land before "land the opening".

## Validation

| Check | Result |
|---|---|
| iOS tests | 3092 executed, 4 skipped, 0 failures |
| Test floor | **FAIL**: 3092 < 3097. Twelve pins of the old opening retired, seven added (net −5). The fix round adds tests; the floor is not lowered |
| Backend | 178/178 |
| Release build | pass |
| Flag sites | 32 |
| Mutants | 5 of 5 die (one first "survived" because the filter named a file, not a class: 0 tests ran; rerun on the right classes, it died with 47 failures) |

## Fix before landing (in the approved plan's scope)

| # | Sev | Where | Finding | Fix |
|---|---|---|---|---|
| 1 | HIGH | ship check | Floor 3097, executed 3092 (checked) | Add the missing pins (rows 5, 6, 8, 12 below) |
| 2 | HIGH | `ManifestoScreen.swift:29,98` | VoiceOver: outgoing and incoming headlines share one focus flag during the 0.4s dissolve; focus can land on the leaving one and drop. A repeat `true` does nothing (Swift, a11y) | Keyed focus: `@AccessibilityFocusState var focusedBeat: Int?`, `.accessibilityFocused($focusedBeat, equals: beatIndex)` |
| 3 | HIGH | `ManifestoScreen.swift:57-60` | Beat 1's crop ignores her board's `view.x = 52.62` (`user-map.json`); the board shows her hand on the $20, the build centres a table knife under "Your attention has a price." (fidelity; checked in the pictures) | Per-beat `focusX` from `user-map.json`, applied with the board's own clamp rule (`image-slot.js`) |
| 4 | HIGH | headline and sub layout | Beat 2 breaks "The world profits / from your / attention every / day." where the board (`text-wrap: pretty`) has "The world / profits from / your attention / every day." (fidelity; checked) | Emulate `pretty`: narrow the measure only until the last line holds two words; never a copy change, never `\n` |
| 5 | MED | `:57-60` | The photo dissolve dips: both images half-transparent at mid-fade (Swift) | Keep lower beats opaque; fade only the top one |
| 6 | MED | container `:60-61`, `:20` | Beat-5 re-entry and the clamp are unpinned; `reset()` leaves a stale back flag (holistic, Swift) | `ManifestoScreen.entryBeat(afterBack:)`, `clampedBeat(_:)`, both tested; `reset()` clears the flag |
| 7 | MED | `OnboardingState.swift:720-800` | The flow table of record still says thesis → problem → tagline (holistic; checked) | Dated correction |
| 8 | MED | a11y | VoiceOver reads the chevron last (tree order) | Chevron first in the stack; Voice Control alias "Back" |
| 9 | MED | `:404-406` | A fast double tap skips a beat (or beat 5) under the finger (Swift) | Ignore taps during the dissolve |
| 10 | MED | `Metrics.subMaxWidth` | 313 is ~3pt short of her 30ch; beats 3 and 5 wrap one word early (fidelity) | Derive 30ch from the font's "0" advance |
| 11 | MED | telemetry | Thesis/Problem/Tagline reach counters stop; the five beats have none (holistic) | Recorded in the register and STATUS; no new counter without her word |
| 12 | MED | `RedesignCorpusAccessibilityTests` | The focus test scans text; it proves nothing about focus (Swift) | Host the screen; assert the header trait and the keyed binding |
| 13 | LOW | dots | Their width animates: movement against "dissolve only" (Swift) | No animation on the dots |
| 14 | LOW | back | `beatIndex -= 1` has no floor (Swift) | `max(0, …)` |
| 15 | LOW | text block | ~3pt low and the sub gap ~4pt tight: CSS line-height half-leading (fidelity) | Add 19 × 0.38 / 2 to the gap and bottom |

## Her decisions

- **A. 09 How it works joins this build?** Recommended: **yes, the visual re-skin**. Today the member taps "Set the terms"
  and meets the pre-handoff 09: the same martini photo as beat 2, a blue Tithe monogram (her Playbook limits it), a solid
  blue Continue (her grammar: glass is the act), a flat scrim, Bold 38. Her board's 09 uses `t3-09-v2`, the opening's
  gradient, the glass pill, Bold 44 and a SET / PROTECT / REDIRECT grid. **Copy:** her board's 09 strings are not in the
  register. Option A: rule them as a P-batch and ship the board's 09 whole. Option B: the visuals with today's strings.
- **B. The photos (D1).** The reviewers ask that the originals arrive before launch: beat 1 is upscaled ~4.9×.
- **C. Small calls:** inactive dots at 0.34 (her board) measure ~2.5:1 against the 3:1 non-text bar; the active dot's
  width and the spoken value carry the state, so keep unless she prefers 0.45. VoiceOver says "Beat 2 of 5"; "2 of 5" is
  the native phrasing (an accessibility string, hers to word).

## Carried

- Thesis, Problem, Tagline screens and the legacy container arms are dead code (cleanup pass).
- Larger text: fine under the app's 100% cap; would need the house size fallback if the cap is ever lifted.
- Memory: five full-size originals would hold ~60 MB; render neighbours only when they arrive.
- The lamb (fidelity reviewer's note): checked, not a rule in her handoff (`Playbook.md`, `Design Rules.md`, `README.md` have no "lamb once" line; it came from the reviewer's own brief). Four app photos already carry a lamb (`communityLamb`, `forkGround`, `pathConcreteGround`, `signInGround`). Dropped.

## Resolution (2026-10-09, after her ruling "A1, voiceover: 2 of 5, keep the inactive dots as recommended", addendum 69)

All fifteen rows fixed on `staged/opening` (`619e9cc1`, `46eb42f3`); 09 rebuilt to her board (A1); VoiceOver reads
"2 of 5"; the dots stay at 0.34. Ship check **PASS** at `46eb42f3`: iOS 3099 / 4 / 0 (floor 3097 → 3099, measured),
backend 178/178, Release build, flag sites 32. Thirteen new named mutants each die (two needed a second attempt: one
was mis-designed and added a declaration rather than a swap; recorded in the ledger). **A correction to my own work:**
the first `text-wrap: pretty` fix measured lines with TextKit, which breaks differently from SwiftUI; its test passed
while the picture still showed "day." alone. Now measured by SwiftUI itself; beat 2 breaks as her board does on
iPhone 17 and SE (pictures retaken). Remaining visible difference: 09's PROTECT line breaks before "you chose." where
her board breaks before "chose." (her board's 09 does not use `text-wrap: pretty`; left as SwiftUI wraps it).
