# Method — how the audit ran

Date 2026-09-14, 12:41 to 13:15 EDT. Repo `~/Tithe`, branch `redesign-2026-09`, HEAD `6d39ab9`, working tree clean before and after (the only untracked path is this folder). Nothing under `Tithe/`, `backend/`, `.planning/` (outside this folder) or the design drop was edited; no commit, stash, checkout or reset was run. `Tithe/Services/` was only read.

Every claim in the five files is labelled verified-in-code (cited `file:line`), verified-in-markup (cited `.dc.html:line`), asserted-by-others (a document's own number), or not-yet-checked. No fact was settled by majority among documents.

## 1. The copy register (copy-register.csv / .md)

**Mechanical extraction.** `tools/extract_copy.py` walks `Tithe/Screens/Redesign/**/*.swift` and `Tithe/Components/Redesign/**/*.swift`, blanks comments (keeping line numbers), tokenises every string literal (escapes, `\u{…}`, interpolations), records the enclosing declaration chain (`enum Copy`, `enum Fixture`, `static func … -> String`, `#Preview` blocks), the nearest doc comment above the statement (from which the prototype citation such as `` `:61` `` is lifted), and classifies the literal: `copy`, `fixture`, `derived` (interpolation or format string), `a11y` (`accessibilityLabel/Hint/Value`), `inline` (`Text("…")`), `preview`, `other`. Exclusions by context (`Image(`, `systemName:`, `Font.custom(`, loggers, `UserDefaults`, date formats …) and by value (identifiers, asset names `xGround-default`, SF symbols, hex, pure numbers, empty). Raw rows: 1,057.

**Prototype lookup.** For each value, all `*.dc.html` files in the drop (never the `.bak` copies) are searched, preferring the prototype named in the source file's own header. Pass 1: the string as a whole quoted token or whole element text (`'v'`, `"v"`, `>v<`); pass 2: token-boundary match; variants tried: HTML-escaped, `&#39;`, JS `\uXXXX` escapes, `\'`, curly ↔ straight apostrophe, `&mdash;`. Format strings and interpolations are searched as a pattern (placeholders → `.{0,40}?`); a final fallback searches the longest 4- to 6-word window and reports it as `partial`.

**Shipped counterpart.** Exact (or apostrophe-variant) match across `Tithe/**/*.swift` excluding the two Redesign folders and `Tithe/Debug/`; first hit cited. This finds strings the redesign *reuses*; a replaced string with different wording shows `none` and lives in conflicts.md instead (CONF-1 to CONF-5).

**Law check.** Word-boundary, case-insensitive regexes for failure/failed/failing, win/winning/lose/losing/loss, punish*, fine(s/d), streak(s), disciplin*, guilt*, owed, window(s), user(s), held, "Giving", "your body", "greater purpose"; plus em dash (U+2014, including the `\u{2014}` escape), `!` (outside interpolation), middle dot, emoji. Two nuances recorded rather than hidden: "lost" (three prototype-final strings) is flagged as the winning/losing family for the founder (D-12), and "No streaks." as a negated banned word (D-12).

**Register build.** `tools/build_register.py` turns the rows into the CSV/MD: drops `#Preview`-only strings (117) and identifiers/assets (37), assigns `status` (`final` = exact markup hit; `proposed (P-n / FD-n)` from the doc comment or the hand table; `derived` for counts, formats, VoiceOver strings; `divergent` otherwise), applies 60 hand annotations (each one read this session and stated in the `notes` column: template instantiations, P-items, the FD-32 em dash, the FD-5 line, the three mis-cited sample rows). Both scripts are in `tools/` and re-run in six seconds; the register regenerates from HEAD.

**Result:** 903 rows *(905 from 2026-09-16, the two rows noted below; **906 from 2026-09-16, the copy-test cuts — see the second dated block**)* (719 distinct strings; 367 have an exact shipped counterpart, 90 of them in `CopyBank.swift` and 63 in `HabitCategory.swift`).

> **Two rows added by hand, 2026-09-16** (fix plan A's whole-plan fix wave, ruling W-3). The
> register now carries **905** rows. `RedesignHomeMapping.Copy.upcomingNoteFormat`
> (`"%@ to %@ if it ends early"`) and `RedesignHomeMapping.Copy.upcomingTitleFormat`
> (`"%@ %@ to %@"`) were mounted by fix plan A Task 2 (gap-audit row A5, the upcoming cell),
> which landed AFTER this audit ran, so neither reached a live surface through the register
> path the brand law requires. Both are the prototype's own composition
> (`Tithe Commit Flow.dc.html:534` and `:113-117`) rather than new strings — which is why they
> are filed rather than proposed as P-items.
>
> **Two facts stated rather than smoothed over.** (1) `tools/build_register.py` assigns
> `derived` to every format string, so a regeneration from HEAD would file these two as
> `derived`, not `final`; they are hand annotations of the same kind the 60 already recorded
> here, and the `notes` column on each row says so. (2) The title format carries one recorded
> divergence from the markup (ruling R-X): the clock renders in the member's locale short time
> style, where the design tool's capture shows a 24-hour clock. The only member-facing WORD in
> that format is "to".

| status | rows |
|---|---|
| final | 793 *(795 from 2026-09-16; **776 from 2026-09-16 after the copy-test cuts**)* |
| final (truncated 2026-09-16) | **2** |
| final (reused clause 2026-09-16) | **1** |
| final (placement proposed 2026-09-16) | **1** |
| cut 2026-09-16 | **16** |
| derived (64) + derived VoiceOver (16) | 80 |
| proposed (P-1 to P-3, P-5 to P-8, P-10 to P-13, two plan-6 fallbacks, FD-28) | 27 |
| divergent | 3 |

> **CORRECTION AND ADDITION, 2026-09-16 (the copy-test cuts,
> `.planning/plans/2026-09-16-copy-test-cuts.md`, FD-85).** The block above read **905** rows and
> **`final` 795**; both numbers are superseded, and the correction is recorded here rather than
> made silently, the same way the hand-edit above it was. The register now carries **906** data
> rows and **776** rows at bare `final`. The arithmetic: 795 − 16 cut − 2 truncated − 1 reused = 776,
> and 905 + 1 new row = 906. Nothing was deleted — a cut string keeps its row and takes the status
> `cut 2026-09-16`, so the register stays the record of what the app once said as well as what it
> says now.
>
> **What the four new statuses mean.** `cut 2026-09-16` — the string no longer reaches any surface;
> the constant is deleted or the accessor returns nil. `final (truncated 2026-09-16)` — a clause was
> dropped from a final string and the surviving clause is unchanged, so no word was minted (Ruling
> P-1). `final (reused clause 2026-09-16)` — the surface now names an already-final string from
> another site instead of carrying its own literal (Ruling R-C13). `final (placement proposed
> 2026-09-16)` — the WORDS are already final and registered; it is the second PLACEMENT that awaits
> the founder, which is the one row this plan added.
>
> **Sixteen cuts, and not all of them are sixteen visible changes.** Three of the sixteen are on
> surfaces no member reaches today — the `setData` sub on an unwired Settings screen, and (on the
> cut side of the ledger) the Clarity standard-track predicate that was dead on both routes. The
> per-row `notes` say which. The full accounting is
> `.planning/redesign/part2-copy-cuts-report.md` §3.
>
> **The deeper gap this pass exposed is NOT fixed by these rows.** D-2 records eight shipped
> strings that never had a register row at all, so "member-facing copy is FINAL once it is in the
> register" cannot hold while code can ship a string the register never saw. A regeneration after
> every plan that adds copy, or a pin that fails when a redesign `Copy` literal has no row, is the
> fix; neither exists yet.

Law-check failures: 6 (1 ruled exception FD-32; 4 negated banned words in prototype-final copy, D-12; 1 force-unwrap `!` inside an interpolation, not copy).

**Hand verification (10 %).** Seeded sample (`random.seed(20260914)`) of the `final` rows, 74 rows in round 1 (`evidence/hand-check-sample-round1.txt`: code value beside the markup line), read one by one: 71 confirmed byte-identical at the cited line; 3 had the right string at a different occurrence (`ObligationScreens.swift:451` "Amount", `ScheduleScreen.swift:437-440` day numbers, `SessionSetupScreen.swift:341` "2h 30m") and were re-cited by hand; 2 (`RedesignObligationMapping.swift:83` "Opened ", `RedesignHomeMapping.swift:243` "apps") were reclassified from `final` to `proposed`/`derived`. Round 2, after the capitalised-single-word rows were added (65 rows): 8 of them checked (`TitheTabBar.swift:126, :148`, `RedesignObligationMapping.swift:69, :115`, `SettingsScreens.swift:164`, `BranchContentBlocks.swift:334`, `OnboardingContentBlocks.swift:34`, `StartingScheduleScreen.swift:123`); 6 confirmed, 2 re-cited by hand ("Lapsed" to the ledger row `:1495`; "Checking" reclassified as the plan-6 fallback). Lesson recorded: for one- and two-word strings the mechanical source line is best-effort and the `notes` column says where a hand correction was applied.

**The pin tests.** Run first, as the fastest proof that the redesign strings match the markup today:

```
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild test -scheme Tithe \
  -destination "platform=iOS Simulator,id=21BBED78-8619-4DEC-863D-BC0822AC0764" \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3 COMPILATION_CACHE_ENABLE_CACHING=NO \
  -only-testing:TitheTests/WorthyHabitsPinTests -only-testing:TitheTests/HomeCopyPinTests \
  -only-testing:TitheTests/ObligationScreensPinTests -only-testing:TitheTests/OtherTabsPinTests \
  -only-testing:TitheTests/RedesignCorpusAccessibilityTests
```

Result 12:52:38 EDT: 75 tests, 0 failures (WorthyHabitsPinTests 28, OtherTabsPinTests 17, ObligationScreensPinTests 13, RedesignCorpusAccessibilityTests 13, HomeCopyPinTests 4); `evidence/pin-tests-2026-09-14.txt`; xcresult at `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3/Logs/Test/Test-Tithe-2026.09.14_12-52-13--0400.xcresult`. The full suite was not run (the floor 2254 is verified as the constant in `scripts/ship-check.sh:74`, not as an executed count).

## 2. The document inventory (document-inventory.md)

Three read-only sub-audits ran in parallel, each writing one report (kept verbatim in `evidence/`): (A) `.planning/` root, `.continue-here.md`, `HANDOFF.json`, seven repo-root docs; (B) `.planning/redesign/`, `plans/`, `proposals/`, `audit-intake/`, `tithe-intelligence-briefs/`; (C) the design drop. Each row: class, the document's own claim (quoted), the last ISO date literally in the file, drift (citations resolved with `sed -n` at the cited line and labelled resolves / lands-in-comment / wrong-symbol; counts re-counted from the source; statements checked against code), disposition with the exact correction text.

Depth: the deep set (TITHE.md every citation; STATUS.md every count; FOUNDER-OPEN-DECISIONS.md; SPEC-DELTA-REGISTER; FOUNDER-FEEDBACK; ENGINEERING-METHOD; AGENT-ROSTER; `integration-recon.md` all 134 citation tokens, 105 unique, 6 not reached; the session-loop plan; the worthy-habits plan all 39 G-row citations; must-fix-before-c7 counted item by item; the cheatsheet; `07-DECISIONS.md`; `WORTHY_HABITS.md`; `design-law.md`; the screen index counted four ways) got every citation; every other document got class / claim / date plus three spot-checked citations (first, middle, last unique) or a one-line existence check. Task-report subdirectories (13 directories, 78 files) and proposal report folders were counted, not read. The iCloud folder was listed by filename and mtime only (`ls -la`; slow, one call).

The law check was also run on the authority itself: every `*.dc.html` scanned for the banned tokens, em dash, middle dot, exclamation and emoji, each hit classified as member copy, sheet chrome, rail label, prop or JS. Two member-facing hits in the whole authority (`Tithe Commit Flow.dc.html:531`, `Tithe Permissions.dc.html:159`).

Rows: 271 (A 81, B 110, C 80); dispositions binding 36, keep 112, correct visibly 51, archive 72.

## 3. Conflicts and decisions

A fourth read-only sub-audit re-verified every seeded discrepancy at HEAD (quoting both sources, the code, still-holds / no-longer-holds, class, resolution) and swept the two Redesign folders for banned words in string literals (a perl pass over comment-stripped literals, cross-checked with `grep`). Its report is `evidence/conflicts-verifier-report.md`. Where two sub-audits disagreed (whether `reference/habHold.png` shows the FD-5 line), the PNG was opened and viewed in this session: it does. conflicts.md was written from that evidence plus the inventories' class-B drift; decisions-for-founder.md lists every class-C item and every `proposed` string, one entry each, under five lines.

Counts: 40 conflicts (A 8, B 20, C 12; 6 of them closed on re-check); 20 founder decisions (D-1 to D-20, D-8 withdrawn) plus 27 proposed strings under P-1 to P-15, two plan-6 fallbacks and one FD-28 sub-item.

## 4. Commands and tools (read-only)

`git status`, `git rev-parse`, `git branch -a`, `git remote -v`, `git log`, `git cat-file -t`, `git ls-files`, `git check-ignore`; `ls -la`, `find`, `wc`, `grep -n` / `grep -rn --include="*.swift"` (globs quoted; an unquoted `=====` on a zsh command line is expanded as `=command` and aborted two early reads, re-run quoted), `sed -n 'a,bp'`, `cut -c`, `diff`, `cmp`, `shasum`, `stat -f '%Sm'`, `sips -g pixelWidth -g pixelHeight`; `python3` (the two register scripts; node counts in the three `screen-index.json` versions; the law scan over the prototypes); one `xcodebuild test` (above); one image read of `habHold.png`. No `git apply --check` on any patch (per the brief). `xcrun simctl` was not used beyond the test destination; no app was launched.

## 5. Time per section (wall clock 12:41 to 13:15 EDT, 34 minutes; sections overlapped because the four sub-audits ran in parallel with the register work; estimates, labelled as such)

| section | minutes |
|---|---|
| orientation (CLAUDE.md, TITHE.md, method, STATUS, register, design-law, decisions) | 5 |
| pin tests (background, 13 s of test time after a warm build) | 1 |
| register: extractor, three matcher revisions, hand check (82 rows), corrections | 18 |
| document inventory: three sub-audits in parallel (13, 13 and 17 min of their own time) and the merge | 17, overlapping |
| conflicts verification (sub-audit, 10 min of its own time) and conflicts.md | 8, overlapping |
| decisions-for-founder.md and this file | 6 |

## 6. What could not be verified

- Whether the flag build renders every register row exactly as the markup draws it (pixels): only the copy pins and the reference diffs recorded in the phase reports speak to that; no capture was made today.
- STATUS.md's "59 of 100 wired": no machine-readable source; its own decomposition sums to 59. "81 of 99 inside the pixel gate" is the progress ledger's number; the coverage matrix still says 75 of 99 and no `compare.mjs --all` was run.
- Whether builds 25 and 26 were founder-walked (STATUS vs the QA findings): a founder fact (D-15).
- Live environment values (`PLAID_ENV`, `savingsEnabled` remote config, `takeyourtithe.com/terms` status) and the task-tracker ids (#54, #59, #92, #95, #110, #111).
- The plan-7 mutant logs behind the "three runs, not eight" correction (session evidence, not in the repo).
- FD-29 (`Screen13_Paywall.swift:238-256`) and FD-30 (`:180-208`) citation ranges: a one-token grep was inconclusive.
- Which of the drop's `04-STATE-MODEL.md §4` and `04-convergence.md` carry the FD-5 ceiling note and the retired paywall footnote; whether `#1A1211` is a `TitheColors` token; the `design-assets/` brand marks against `Assets.xcassets`.
- The iCloud strategy documents' contents (listed only) and whether `TITHE Brand Guidleines.pdf` is the "build 28" specification `design-law.md:1` cites.
- Six `integration-recon.md` citations the resolver did not reach (marked [N] in Part B §1a).
- The 78 task-report files and the two proposal report folders (counted, not read).
- The register's shipped-counterpart column finds exact reuse only; a replaced string with different wording is not paired mechanically (the notable pairs are in conflicts.md CONF-1 to CONF-5).

## 7. Files

- `copy-register.csv`, `copy-register.md` — 903 rows.
- `document-inventory.md` — 271 rows plus the TITHE.md correction block and the iCloud appendix.
- `conflicts.md` — CONF-1 to CONF-40.
- `decisions-for-founder.md` — D-1 to D-20 and the proposed strings.
- `method.md` — this file.
- `tools/extract_copy.py`, `tools/build_register.py` — regenerate the register from HEAD (`python3 tools/extract_copy.py rows.json && python3 tools/build_register.py <outdir>`; the scripts read the repo and the drop at their fixed paths).
- `evidence/` — the four sub-audit reports verbatim, the round-1 hand-check listing, the seeded final sample, the pin-test summary.
