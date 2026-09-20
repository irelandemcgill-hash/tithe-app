# Clarity's dead chips and Community's "right now" (FD-53, P-23) — short plan

> **For agentic workers:** REQUIRED SUB-SKILL: `superpowers:subagent-driven-development`.
> Two tasks; **both are founder-gated** — do not execute either until its Founder decision is
> answered. As-of commit `6c7eb0d`, branch `redesign-2026-09`.

**Work order, founder, 2026-09-19, verbatim:** "all, in that order" (§T addendum 13,
`.planning/SPEC-DELTA-REGISTER-2026-08-11.md:791`), item (3): "FD-53 / P-23 (the 'AUGUST' chip;
'right now' over a weekly figure). Each gets a plan first; any screen or string change is shown to
the founder before it lands. This is a work order, not a copy approval: strings still go through
P-numbers."

**Goal:** close FD-53 truthfully (recon below finds it already closed in code — the register is
what's stale) and give the founder P-23's exact wording so the Community presence caption stops
claiming an instant reading of a weekly figure.

**Freeze posture (submission 2026-09-28):** the smallest truthful change. Task 1 turns out to need
**zero app-code changes** — a register correction only. Task 2 needs one string swap once the
founder picks a wording; no new screen, no layout change, no new flag.

---

## Gap Audit (scoped to the Clarity record card and the Community presence cell)

### 1 · Gap Audit Checklist

| # | Flow step | What exists (cited) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| A1 | Clarity tab renders the scope/lens row | `Tithe/Screens/Redesign/ClarityScreen.swift:693-701` — `Copy.scopes = ["All time"]`, `Copy.lenses = ["Time"]`, single-element, no `Button`/gesture attached (checked: no `onTapGesture`/`Button(` near `scopes`/`lensCard`, `:591-608`) | **None.** FD-53's "AUGUST" scope chip and "Sessions" lens chip were already cut 2026-09-16 (commit `7766dbc`, copy-test findings 32/34) — see §"FD-53 recon" below. The register (`FOUNDER-OPEN-DECISIONS.md:64`) is the only place still describing them as live. | verified — register is stale, not the code | Task 1 (docs only) |
| A2 | Clarity live route wires scope/lens | `Tithe/Screens/Redesign/Integration/RedesignClarityTab.swift:190-204` — `scope`/`lens` pass `Copy.activeScope`/`Copy.activeLens`; `standardFraction: nil, standardLabel: nil` at `:204-205` with comment "parameters stay for the founder's Month alternative" | none — matches the FD-53 row's own "leave them nil" instruction | verified | — |
| A3 | Community presence cell | `Tithe/Screens/Redesign/CommunityScreen.swift:130-148` (`presence(_:)`), `Copy.presenceCaption = "reclaiming right now"` (`:273`) | The caption states an instant ("right now") over a figure that is a rolling 7-day count (see A4). Untrue. | blocks nothing technically, but a live false statement — freeze-eligible truth fix | Task 2 (founder-gated on wording) |
| A4 | The figure's real source | `Tithe/Screens/Redesign/Integration/RedesignCommunityTab.swift:80` → `feedService.practicingCount` → `Tithe/Services/CommunityFeedService.swift:119` (`CommunityPresence.displayCount`) ← Firestore `practicingThisWeek` (`Tithe/Models/CommunityModels.swift:43`) ← `backend/functions/index.js:964-975` (`rollupStats`, every 5 minutes): distinct `users` docs with `lastSessionAt >= now − 7 days`, excluding `PRESENCE_EXCLUDED_UIDS` | confirms A3 — a **rolling 7-day trailing window**, recomputed every 5 minutes, not a calendar week and not an instant | verified | — |
| A5 | Shipped precedent for the same figure | `Tithe/Utilities/CopyBank.swift:708-710` — `practicingLabel = "Practicing This Week"`, with its own doc comment: "Reads the server's practicingThisWeek field … confirming the copy's 'week'" | none — this is supporting precedent for P-23's wording, not a gap | verified | — |
| A6 | Old shipped Community arm | `Tithe/TitheApp.swift:694-696` — `#if REDESIGN_ENABLED { RedesignCommunityTab() } #else { CommunityFeedView() }` | `CommunityFeedView` (with the correct "Practicing This Week" label) is compiled but **unreachable in Release** while the redesign flag is on; only `RedesignCommunityTab`'s wrong caption ships | not a gap this plan creates; noted so the fix targets the reachable surface | verified — Task 2 targets `RedesignCommunityScreen.Copy.presenceCaption` only |
| A7 | Tests pinning both strings | `TitheTests/OtherTabsPinTests.swift:521-528` (Clarity single-element scopes/lenses), `:554` (Community caption, inside `testEveryPhaseEightStringIsByteIdenticalToTheMarkup`) | none — both already pin today's state; Task 2 moves the caption's assertion out of the "byte-identical to the markup" test (P-23 deliberately diverges from the prototype) into its own dated pin | verified | Task 2 |
| A8 | Error / empty / branch-recovery states | Neither surface is async or multi-step: the chip row is static text, the presence cell either shows a count or is absent (`content.presenceCount == nil` hides the whole block, `CommunityScreen.swift:86-89`) | none new | verified | — |

No async or multi-step logic changes on either surface, so no sequence diagram or state machine
applies (same posture as the P-48 and D-B2 short plans).

### 2 · Component & state specification

No new screen, no new state, no layout change on either task.

| Surface | Component | Before | After (once ruled) |
|---|---|---|---|
| Clarity record card | scope/lens row | `Copy.scopes = ["All time"]`, `Copy.lenses = ["Time"]` (already single-element, static `TitheMicroLabel`s, no gesture) | **unchanged** — Task 1 touches no Swift file |
| Community presence cell | `Text(Copy.presenceCaption)` (`CommunityScreen.swift:138`, `TitheTypography.bodySmall`, `TitheDark.ink70`) | `"reclaiming right now"` | one of the two P-23 options below — same font, same token, same layout box |

---

## FD-53 recon — the chips are already gone

**Claim (verified-in-code):** the "AUGUST" scope chip and the "Time"/"SESSIONS" lens chip the
FOUNDER-OPEN-DECISIONS.md row describes were removed from the app on 2026-09-16, under a *different*
decision (FD-85's copy-test pass, findings 32 and 34), landed in commit `7766dbc`. FD-53 itself was
never marked closed — the register row is the only place this is still described as open and live.

**What drew them (before the cut).** Original code, commit `7af7bc0`:
`RedesignClarityScreen.Copy.scopes = ["August", "All time"]`, `Copy.lenses = ["Time", "Sessions"]`
(`ClarityScreen.swift:297,300` at that commit), rendered by `scopes`/`lensCard` as a `ForEach` of
plain `TitheMicroLabel`s — **no `Button`, no `.onTapGesture`, no gesture of any kind** (confirmed
absent then and now: `grep -n "onTapGesture\|Button(" Tithe/Screens/Redesign/ClarityScreen.swift`
returns three hits, all inside the habits card and audit card, none near `scopes`/`lensCard`).

**Were they interactive-looking?** The lens chips, yes, more than the scope chips: each was wrapped
in a filled `Capsule()` (`lensCard`, `:483-496` at `7af7bc0`) — the exact silhouette the design law
reserves for buttons ("every button is a Capsule"), one filled dark (the "active" one) beside one
outline-toned inert twin. The scope chips were plain `TitheMicroLabel`s with no capsule background,
a weaker affordance but still drawn as a two-item row where only one tone read "selected." Neither
had a tap target. This absence of any gesture — a control that *looks* like a segmented switcher but
has zero code path from a tap to a state change — is what made "remove" cheaper and safer than "wire
up": there was no partial wiring to finish, only a static picture to delete or keep.

**What removing them did to the layout.** Nothing — the `ForEach` shrank from two elements to one;
no spacer, no conditional wrapper, no frame depended on the count. `HStack(spacing: Metrics
.subTabGap) { ForEach(Copy.scopes, ...) }` and the lens `HStack` both still compile and render with
one element exactly as they did with two, just narrower. Confirmed by the re-baselined capture:
`clarNormal` reads **0.00%** against its post-cut reference (`.planning/redesign/copy-divergence-
from-prototype.md:193`), and the pre-cut number was already a passing **2.03%**
(`clarNormal-t2head.png`) — the cut did not break the gate, it tightened it.

**Does the fixture keep them anywhere, DEBUG-only?** No. `Copy.scopes`/`Copy.lenses` are single
identifiers shared by both the fixture route (`RedesignClarityContent.fixture`,
`RedesignClarityMapping.swift:71-72`, reads `Copy.activeScope`/`Copy.activeLens`) and the live route
(`RedesignClarityTab.swift:195-196`, same two constants). There is no second, DEBUG-only literal
array anywhere that still says "August" or "Sessions" — `grep -rn "AUGUST" Tithe --include='*.swift'`
returns only comments (design-system citation prose, none live). The reference-PNG gate does not
need them either: `clarNormal`'s reference was re-baselined to the one-chip picture, not held at the
two-chip original (the original is preserved separately at `_prototype-originals-2026-09-16/
clarNormal.png` for option (a), never as a fixture literal).

**The standard-track parameters the FD-53 row mentions:** already nil on the live route exactly as
instructed — `RedesignClarityTab.swift:204-205`, `standardFraction: nil, standardLabel: nil`, with
the comment "the parameters stay for the founder's Month alternative." `Copy.standardLabel` /
`Copy.standardPct` (`ClarityScreen.swift:707-708`) are untouched, register `final`, and have no
route to the screen (§`ClarityScreen.swift:135-149`'s dated correction: `showsStandardTrack` is now
`false` for every input, both routes already resolve `scope` to the single active value).

**The copy register already agrees.** Rows 46-56 of
`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv` carry `August` and `Sessions`
as `cut 2026-09-16`, `pass`, with the commit cited; the survivors `All time`/`Time` are `final`,
`pass`. **Only `FOUNDER-OPEN-DECISIONS.md:64` (FD-53) is stale.**

**The deferred alternative, for the record (not recommended, not sized to build):** "make the scope
real" would mean wiring a Month scope that actually re-buckets `figure`/`bars`/`stats` to the
calendar month and un-hides the standard track via `showsStandardTrack`'s now-dead arm. Rough size:
`LedgerNarrative.Period` already has a month case (`Tithe/Models/LedgerNarrative.swift:100`, cited
by the register's own `August` row), so the aggregation exists; new work would be a scope-selection
control with real state (currently none — the row is static text), a live month bucketing call in
`RedesignClarityMapping`, restoring `showsStandardTrack`'s month arm and its dead-arm pin
(`OtherTabsPinTests.swift:274-299`), and a design decision on what a monthless month's bar row looks
like (already half-answered by the doc's own "blank track, not a zero bar" note, `ClarityScreen.swift
:12-20`). Order of magnitude: a small task, not a one-liner — a new interactive control plus a data
path, during a freeze week that bans new screen/layout decisions. Not proposed for this cycle.

### Task 1 — FOUNDER-GATED: close FD-53 in the register (no code change)

> **Do not touch this task's files until the founder answers "FD-53: remove the chips" below.**
> Since removal already shipped, the founder's word here is a **confirmation to close**, not a
> build order — but a `final`/open decision only closes on the founder's word, never on an
> agent's inference from the diff.

**Files:** Modify `.planning/FOUNDER-OPEN-DECISIONS.md` only. No Swift file, no test, no register
CSV row (the CSV is already correct — see recon above), no capture (no screen or string changes).

- [ ] **Step 1: dated correction, not a silent edit.** At `FOUNDER-OPEN-DECISIONS.md:64` (the FD-53
  row), prefix the existing text — keep it verbatim, do not delete it — with:

  ```
  CORRECTED 2026-09-20 — the recon for this plan
  (.planning/plans/2026-09-20-clarity-chip-and-presence-caption.md) found the chips already
  removed. The inactive "August" scope chip and "Sessions" lens chip were cut 2026-09-16 under a
  DIFFERENT decision (FD-85's copy-test pass, findings 32/34, commit 7766dbc) — before this row
  was ever closed. Copy.scopes / Copy.lenses (ClarityScreen.swift:693,700) are single-element
  today; the copy register (rows 46-56) already carries them as `cut 2026-09-16`. Nothing in this
  row's two options ("make real" / "replace with the live month") is what happened — the third
  option, remove, is what shipped, by accident of a broader sweep rather than by a ruling on this
  row. CLOSED 2026-09-20 pending founder confirmation below.
  ```

- [ ] **Step 2: no build, no test run.** Nothing compiles differently; the existing pins
  (`OtherTabsPinTests.swift:521-528`, `:592-593`, `testEveryPhaseEightStringIsByteIdenticalToTheMarkup`
  `:476-533`) already hold this state and need no new assertion — they would fail today if anyone
  reintroduced `"August"` or `"Sessions"`, which is the tripwire this task relies on rather than
  duplicates.
- [ ] **Step 3: commit** `docs(register): close FD-53 — the chips were already removed 2026-09-16 under FD-85`.

---

## P-23 recon — the exact string, the true window, the wording

**Current string:** `"reclaiming right now"` — `RedesignCommunityScreen.Copy.presenceCaption`,
`Tithe/Screens/Redesign/CommunityScreen.swift:273`. Rendered at `:138` beside the count at `:132`
inside `presence(_:)` (`:130-148`), inside the presence cell that draws only when
`content.presenceCount != nil` (`:86-89` — absent, not zeroed, when the figure can't be read).

**Where it renders (redesign node + mapping).** `RedesignCommunityTab.swift:80`:
`presenceCount: RedesignCommunityMapping.presence(feedService.practicingCount)`. The caption itself
is not overridden by the mapping — it is the same `Copy.presenceCaption` on both the fixture and the
live route, so whatever it says applies to the real 7-day figure whenever the redesign flag is on.

**Is a shipped arm still reachable under the flag?** No. `Tithe/TitheApp.swift:694-696`:
`#if REDESIGN_ENABLED { RedesignCommunityTab() } #else { CommunityFeedView() }`. With the redesign
flag ON in Release (per the freeze context), the shipped `CommunityFeedView` — which uses the
*correct* label `CopyBank.Community.practicingLabel = "Practicing This Week"`
(`Tithe/Utilities/CopyBank.swift:710`) — never mounts. Only the wrong caption ships.

**The figure's real source and window (verified-in-code, both layers):**
- iOS: `RedesignCommunityTab.swift:80` → `CommunityFeedService.practicingCount`
  (`Tithe/Services/CommunityFeedService.swift:45`, published) → set at `:119`,
  `CommunityPresence.displayCount(snapshot, now:)` → `Tithe/Models/CommunityModels.swift:43-74`,
  which reads Firestore's `practicingThisWeek` field verbatim (`:43`).
- Backend: `backend/functions/index.js:948-999` (`rollupStats`, `onSchedule("every 5 minutes")`).
  `:969-975`:
  ```js
  const sevenDaysAgo = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);
  const practicingSnap = await db.collection("users")
    .where("lastSessionAt", ">=", admin.firestore.Timestamp.fromDate(sevenDaysAgo))
    .get();
  const practicingThisWeek = practicingSnap.docs
    .filter((doc) => !PRESENCE_EXCLUDED_UIDS.has(doc.id))
    .length;
  ```
  **The window is a rolling trailing 7 days from the moment the scheduled function runs (every 5
  minutes), not a calendar week and not an instant.** The function's own doc comment
  (`:929-934`) calls it "the launch presence STATE… ONE number. No trend, no history… presence is a
  state, never a metric (brand law §6.6)" — supporting a wording that names a window, not a
  live-ticking metric.

**Shipped precedent for naming this same figure:** `CopyBank.swift:708-710`,
`practicingLabel = "Practicing This Week"`, doc comment: "Reads the server's practicingThisWeek
field (Decision #28 rollup — the window IS a trailing week, confirming the copy's 'week')." This is
the same figure, same backend field, already correctly named on the reachable-pre-redesign surface.

**Register row:** `.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv:125`:
`reclaiming right now,Tithe/Screens/Redesign/CommunityScreen.swift:261,RedesignCommunityScreen.Copy
.presenceCaption,Tithe Tabs.dc.html:685,none,final,pass,` — status `final`. **Location has drifted**:
the register cites `:261`, the constant is at `:273` today (file grew under the Worthy Habits and
copy-test commits); re-grep at execution, do not trust the stale line number.

**Tests that pin it today:**
- `TitheTests/OtherTabsPinTests.swift:554` — inside `testEveryPhaseEightStringIsByteIdenticalToTheMarkup`
  (`:476`), asserting byte-identity to the prototype's own `"reclaiming right now"`
  (`Tithe Tabs.dc.html:685`). **This assertion must be deleted from that test**, not edited in
  place — P-23 is a deliberate divergence from the prototype, the same category as the FD-53 cuts
  already removed from this test's neighbourhood (`:527-529`).
- `TitheTests/OtherTabsPinTests.swift:334` (`testCommunityCarriesNoScoreRankOrReactionCount`) and
  `:584-593` (`allStrings`, the banned-word/punctuation sweep) — both reference
  `Copy.presenceCaption` symbolically, not its literal value; they keep compiling and keep passing
  under either wording option below with no edit needed.

**P-23's final wording options** (2, house voice — no em dashes, no exclamation points, "Member"
vocabulary elsewhere on the tab untouched; both pass the three-question test's second prong, "does
this tell me what my current state is"):

- **Option A — recommended: `"reclaiming this week"`.** A one-word swap ("right now" → "this
  week") of the existing caption; same length class, same layout box, no truncation risk. Matches
  the founder's own example in the register row (`FOUNDER-OPEN-DECISIONS.md:98`, P-23: "e.g.
  'reclaiming this week'"). Keeps the tab's only verb ("reclaiming") consistent with every other
  string on this screen.
- **Option B — alternative: `"practicing this week"`.** Matches the shipped precedent's exact
  label family (`CopyBank.swift:710`, `"Practicing This Week"`) and the backend field's own name
  verbatim (`practicingThisWeek`). Cost: introduces a second verb ("practicing") onto a Community
  tab whose only other verb is "reclaiming" (`Copy.headline`, `Copy.presenceCaption` today,
  `Copy.shareLine`'s "yours"), a minor internal-consistency trade Option A avoids.

Both are lowercase (matching the current string's own casing, `TitheTypography.bodySmall`, no
`.textCase` applied at the call site — confirmed, `:138` has no `.textCase` modifier), both fit the
existing `HStack` with `Spacer(minLength: 0)` trailing (`:141`), so neither risks a wrap under
Dynamic Type differently from today's string: all three are 20 characters —
"reclaiming right now" (today), "reclaiming this week" (Option A), "practicing this week"
(Option B) — same word count, same length.

### Task 2 — FOUNDER-GATED: the presence caption states its true window

> **Do not execute this task until FD-P23-wording (below) picks Option A or Option B.**

**Files:** Modify `Tithe/Screens/Redesign/CommunityScreen.swift`, `TitheTests/OtherTabsPinTests.swift`,
`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`,
`.planning/FOUNDER-OPEN-DECISIONS.md`, `.planning/redesign/copy-divergence-from-prototype.md`.
The two options below are written out in full — pick one, run only that one; nothing is inferred
at execution time.

- [ ] **Step 1: failing test first.** In `TitheTests/OtherTabsPinTests.swift`:
  - Delete the single line at `:554` (`XCTAssertEqual(RedesignCommunityScreen.Copy.presenceCaption,
    "reclaiming right now")`) from `testEveryPhaseEightStringIsByteIdenticalToTheMarkup` — that test
    asserts byte-identity to the prototype node, and P-23 is a deliberate, founder-ruled departure
    from it (`Tithe Tabs.dc.html:685` keeps saying "reclaiming right now"; the app now doesn't).
    Leave every other assertion in that test untouched.
  - Add a new, dedicated test directly after it (same file, same class), using **Option A's**
    string — swap to Option B's string throughout if that is what the founder picked:

  ```swift
      /// P-23, FINAL <date to fill in at execution> (founder: "<quote to fill in at execution>").
      /// The caption read "right now" over a figure that is Firestore's practicingThisWeek — a
      /// ROLLING TRAILING 7-DAY count recomputed every 5 minutes by backend/functions/index.js's
      /// rollupStats (`lastSessionAt >= now - 7 days`, :969-975), never an instantaneous reading.
      /// "right now" was untrue of a weekly figure; this line names the window instead.
      /// *** NAMED MUTANT (p23-right-now-returns) — restore "right now" anywhere in the caption:
      /// dies here. ***
      func test_theCommunityPresenceCaptionNamesItsWeeklyWindowNotAnInstant() {
          XCTAssertEqual(RedesignCommunityScreen.Copy.presenceCaption, "reclaiming this week")
          XCTAssertFalse(
              RedesignCommunityScreen.Copy.presenceCaption.localizedCaseInsensitiveContains("right now"),
              "the figure is a rolling 7-day count (backend/functions/index.js rollupStats), never instantaneous"
          )
      }
  ```

- [ ] **Step 2: run it red.**
  ```
  export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
  xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,id=21BBED78-8619-4DEC-863D-BC0822AC0764' \
    -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3 \
    -only-testing:TitheTests/OtherTabsPinTests/test_theCommunityPresenceCaptionNamesItsWeeklyWindowNotAnInstant
  ```
  Confirm the run executed **1 test, 0 passed** (compiles — `presenceCaption` already exists as a
  `String`; only the value assertion fails) before touching `CommunityScreen.swift`.
- [ ] **Step 3: implement — Option A** (swap every occurrence below to Option B's string if that is
  the founder's pick): `Tithe/Screens/Redesign/CommunityScreen.swift:273`:
  ```swift
      /// P-23, FINAL <date> (founder: "<quote>"). Was "reclaiming right now" — an instant claim
      /// over a figure that is Firestore's practicingThisWeek, a rolling trailing-7-day count
      /// (backend/functions/index.js rollupStats, re-run every 5 minutes). Supersedes the
      /// prototype's own literal (Tithe Tabs.dc.html:685); divergence recorded in
      /// .planning/redesign/copy-divergence-from-prototype.md.
      static let presenceCaption = "reclaiming this week"
  ```
- [ ] **Step 4: green.** Re-run the same `-only-testing` target: expect it to execute and pass.
  Then the full suite once on the lane simulator; expected total is the lane's current floor **+1**
  (one test added; the byte-identical test loses one assertion line, which is not a test, so the
  method count is unchanged). Mutant `p23-right-now-returns` is killed by the new test's second
  assertion. Debug **and** Release builds of the `Tithe` scheme for the simulator (the string
  compiles into both), then `scripts/ship-check.sh`. Bump `MIN_IOS_TESTS` at
  `scripts/ship-check.sh:84` from its value at execution time to that **measured** total, with the
  arithmetic in the commit message (today's floor is 2597; if untouched by other work,
  `2597 + 1 = 2598`).
- [ ] **Step 5: captures.** Lane simulator `21BBED78-8619-4DEC-863D-BC0822AC0764`, **Debug**, text
  size **100%**, fixture route `commNormal` (`Tithe/Debug/DebugScreenRouter.swift:711-712`; also
  capture `commQuiet` `:713-714` since the presence cell can appear there too when
  `content.presenceCount` is non-nil) — before and after. The presence cell's count/caption pairing
  is the only thing that should differ; confirm no wrap, no clipping, same cell height.
- [ ] **Step 6: registers, edited in place (P-48's own pattern, not a new row).** Copy register
  (Python `csv`, `lineterminator='\n'`, confirm with `git diff --stat` that only this row changes):
  re-grep the current line for `RedesignCommunityScreen.Copy.presenceCaption` (register says `:261`,
  drifted to `:273`), then on that row: `string` column → `reclaiming this week`; `redesign
  file:line` → the re-grepped line; `status` stays `final`; `notes` column gains:
  `P-23 FINAL <date> by founder ("<quote>"); supersedes "reclaiming right now" — the figure is
  Firestore's practicingThisWeek, a rolling trailing 7-day count (backend/functions/index.js:964-
  975, rollupStats), not an instantaneous reading. location re-grepped from :261 to :273 (file grew
  under later commits).`
  `FOUNDER-OPEN-DECISIONS.md:98` (the P-23 row): prefix `FINAL <date> by founder ("<quote>")`,
  keeping the original "PROPOSED (FD-72)" text after it, per the house dated-correction rule.
  `.planning/redesign/copy-divergence-from-prototype.md`: add one entry under "Founder rulings that
  diverge from the prototype" (same style as the P-49/P-50 entries at the file's tail), naming the
  prototype's `"reclaiming right now"` (`Tithe Tabs.dc.html:685`), the app's new string, the
  founder's quote, and that `commNormal`/`commQuiet`'s reference PNGs will read non-zero against
  their current (already re-baselined) references until re-baselined again via
  `scratchpad/lane-tools/rebaseline-references.mjs` (same procedure §3 of that file documents,
  since the reference directory lives under the gitignored `scratchpad/` per that file's own
  warning at `:178-181`).
- [ ] **Step 7: commit** `fix(community): the presence caption names its weekly window, not an instant (P-23)`.

---

## Global Constraints

- **Never edit:** the eleven digest-pinned money-path files
  (`TitheTests/MoneyPathDigestPinTests.swift:21-34`), `Tithe/Services/SessionService.swift`,
  `Tithe/Models/Schema*.swift`. Neither task touches money-path, session, or schema code — both
  are copy/register only.
- **No flag site added or removed** (32 total). Neither task introduces or removes an `#if`.
- **No new screen, no layout decision.** Task 1 is a docs edit. Task 2 changes one string in place,
  same font, same token, same frame.
- **Text ceiling 100% for captures**, per the freeze (`.planning/SPEC-DELTA-REGISTER-2026-08-11.md`
  §T addendum 6 — the app-wide Dynamic Type ceiling is `.large` as of that ruling, so a single
  100%-text capture reflects the shipping ceiling; no separate accessibility-size capture is owed
  here since neither string changes length materially, per the character-count check above).
- Lane simulator `21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData
  `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3`,
  `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.
- Floor `scripts/ship-check.sh:84` is **2597** as of this writing (measured, with arithmetic, at the
  moment of Task 2's commit — Task 1 adds no test and does not touch the floor).
- Commits end `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`. Never push, reset, stash,
  clean, or `checkout --`. One writer per branch — run this in a worktree branched from `HEAD`
  (`worktree.baseRef: "head"`), consistent with the one-writer-per-branch rule, since the lane
  branch may have other work in flight.
- Any NEW test file would need registering in `Tithe.xcodeproj/project.pbxproj` — moot here, both
  tasks edit an existing test file (`OtherTabsPinTests.swift`) and an existing doc.

---

## Founder decisions

**FD-53: remove the chips — CONFIRM CLOSE, do not re-open.** The register (`FOUNDER-OPEN-DECISIONS
.md:64`) still frames this as a live choice between "make the chips real" and "replace the literal
with the live month." Recon (above) finds a third thing already happened: the inactive "August"
scope chip and "Sessions" lens chip were deleted from the code on 2026-09-16, under FD-85's copy-test
pass (findings 32/34, commit `7766dbc`) — a sweep that was hunting banned words and dead controls
across the whole app, not answering this row. The result matches this row's own controller
recommendation ("under the freeze, REMOVE the chips… rather than make them real") by coincidence, not
by ruling. *Recommendation: confirm the closure as stated in Task 1's dated correction — nothing to
build, nothing to revert. If the founder instead wants the deferred alternative ("make the scope
real"), that is new work, sized above, and explicitly not proposed for this freeze week.*

**FD-P23-wording: Option A `"reclaiming this week"` or Option B `"practicing this week"` — BLOCKS
TASK 2.** Both are drafted in full above with tests, register rows and the divergence-doc entry
ready to run for either pick; nothing else about Task 2 changes based on which is chosen.
*Recommendation: Option A — the smaller diff (one word swapped, not two), and it keeps the
Community tab's single existing verb ("reclaiming") rather than introducing "practicing" beside it.*

---

## LIVE-FALSE / FIXTURE-ONLY / FINE — every other literal in the Clarity and Community mappings

Grepped `RedesignClarityMapping.swift`, `RedesignCommunityMapping.swift`, and the `Fixture`/`Copy`
enums they read from in `ClarityScreen.swift` / `CommunityScreen.swift`, for string literals that
are not from the copy register as a live (not fixture) value. No fix is proposed for any of these
beyond FD-53 and P-23 themselves; anything marked LIVE-FALSE is raised here per the work order.

| Literal | Location | Classification | Why |
|---|---|---|---|
| `Copy.scopes`/`Copy.lenses` "August"/"Sessions" | `ClarityScreen.swift:693,700` (historical, `7af7bc0`) | **LIVE-FALSE, already remediated** | See FD-53 recon — cut 2026-09-16, register rows 46-56 `cut`, `pass`. |
| `Copy.figure = "186h 40m"` | `ClarityScreen.swift:703` | FIXTURE-ONLY | Live route overrides via `RedesignClarityMapping.figure(allTimeFocusSeconds:)` (`RedesignClarityTab.swift:188`); fixture literal never reaches a member (state starts `nil`, screen draws only ground+bar until the first load resolves, `RedesignClarityTab.swift:39-45`, `:97-98`). |
| `Copy.standardLabel`/`standardPct` ("of your 50h standard", "84%") | `ClarityScreen.swift:707-708` | FIXTURE-ONLY | Live route passes `standardFraction: nil, standardLabel: nil` (`RedesignClarityTab.swift:204-205`); register `final`, `pass`, no live route per ruling T6. |
| `Fixture.bars` ("SMTWTFS" sample heights) | `ClarityScreen.swift` `Fixture` enum | FIXTURE-ONLY | Live route computes bars from real session seconds (`RedesignClarityMapping.bars(sessionSeconds:)`). |
| `Fixture.splits` (Future 54h / Fitness 41h / Philanthropy 31h) | `ClarityScreen.swift` `Fixture` enum | FIXTURE-ONLY | Live route passes `splits: []` (ruling T7 — `FocusSession` carries no per-path hours; module disappears, never zero-filled). |
| `Copy.auditTaken = "Taken 12 July"` | `ClarityScreen.swift:735` (approx.) | FIXTURE-ONLY | Live route computes the real date via `RedesignClarityMapping.auditTaken(completedAt:locale:)`. |
| `Copy.habitsCount = "2 of 5 today"` | `ClarityScreen.swift` `Copy` enum | FIXTURE-ONLY (grammar generalized live) | Already a filed proposal (P-11, register row 70, `proposed`), not new; `RedesignClarityMapping.habitsCount(total:unmarkedToday:)` generalizes the grammar for the live count. |
| `Copy.figureCaption = "reclaimed all time"`, `Fixture.stats` labels | `ClarityScreen.swift:704,722-723`; `RedesignClarityMapping.swift:118-119` | FINE | Register rows 59/99/101/297/298, all `final`, `pass`; shared verbatim by fixture and live, truthfully describes an all-time/weekly sum in both. |
| `Copy.headline = "Members, this week."` | `CommunityScreen.swift:270` (approx.) | FINE | A section title, not tied to the presence figure's window; register `final`, `pass`; untouched by P-23. |
| `Copy.presenceCaption = "reclaiming right now"` | `CommunityScreen.swift:273` | **LIVE-FALSE** | This is P-23 — see recon and Task 2 above. |
| `Fixture.items` (three sample posts, names "Nadia"/"Theo"/"Ines") | `CommunityScreen.swift` `Fixture` enum | FIXTURE-ONLY | Live route builds `items` from `feedService.posts` via `RedesignCommunityMapping.items(posts:assetExists:)`, `byline: nil` always on the live route (ruling T8); fixture names never render live. |
| `Fixture.presenceCount = "3"` | `CommunityScreen.swift:282` (approx.) | FIXTURE-ONLY | Live route computes `RedesignCommunityMapping.presence(feedService.practicingCount)` from the real Firestore figure. |

---

## Carried, not settled

- **FD-53's deferred "make the scope real" alternative** — not sized to build this cycle; a new
  interactive control plus a live month-bucketing data path, explicitly out of scope for a freeze
  week that adds no new screen or layout decision. Owner: whoever next revisits Clarity's Month
  scope, post-launch.
- **The Community presence cell has no combined VoiceOver sentence** the way the shipped
  `CommunityFeedView`'s `practicingAccessibilityLabel(count:)` does (`CopyBank.swift:719-724+`,
  which spells the count and reads as a sentence). `RedesignCommunityScreen.presence(_:)`
  (`:130-148`) draws the count `Text` and the caption `Text` as two separate elements with no
  `.accessibilityElement(children: .combine)` and no custom label — VoiceOver reads "3", then
  whichever caption wins here, as two stops rather than one sentence. Not part of P-23's wording
  question; flagged for `a11y-architect` on the next screen-file touch, per the CLAUDE.md cadence
  rule ("Dispatch `a11y-architect` after any screen file edit") that Task 2's edit to
  `CommunityScreen.swift` will itself trigger.
- **`Copy.headline`'s "This week" framing** is a section title, not a data claim, and stays outside
  this plan's scope (see LIVE-FALSE table, marked FINE).
