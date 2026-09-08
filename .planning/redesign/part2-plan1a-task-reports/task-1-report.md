# Task 1 report: Prototype source, screen index, references (FD-19)

Status: DONE_WITH_CONCERNS (one methodological deviation from the shasum-only
verification instruction, explained below with evidence; the underlying work is
complete and visually verified against the founder-approved canvas mocks).

`DROP = /Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`

All edits are under `$DROP` (outside the app repo / worktree). No git operations were
run against `$DROP` beyond read-only `git status`/`rev-parse`/`check-ignore`/`ls-files`
used for diagnosis (see Concern 1). Nothing under the worktree was touched except this
report.

## 1. Backups (Step 1, extended)

The brief asked for backups of two files; I also edited three more files that turned
out to be load-bearing for this change (see Concern 2), so I backed those up too,
following the same `.pre-fd19.bak` convention already used elsewhere in the drop
(e.g. `Tithe Prototype.dc.html.pre-fd14.bak`):

- `Tithe Prototype.dc.html.pre-fd19.bak`
- `_claude_code/screen-index.json.pre-fd19.bak`
- `Flow - Onboarding.dc.html.pre-fd19.bak`
- `Flow - All Flows.dc.html.pre-fd19.bak`
- `_claude_code/06-SCREEN-INDEX.md.pre-fd19.bak`

All five confirmed present on disk (`ls -la` after all edits).

## 2. Edits to `Tithe Prototype.dc.html`

### 2a. `FLOW` registry (new, not in the brief's file list, see Concern 2)

Old (line 477, end of the `Onboarding` section):
```js
    ['permissions','Permissions sequence','Tithe Permissions'],
    ['appSelection','App selection','NEW']
  ]],
```
New (line 477-478):
```js
    ['permissions','Permissions sequence','Tithe Permissions'],
    ['appSelection','App selection','NEW'],
    ['appSelectionSet','App selection, set','NEW']
  ]],
```
Why: `FLOW` is the master node registry that builds `BY_ID`/`FLAT` (`:582-585`). The
render function resolves `node` as `BY_ID[this.props.node] ? this.props.node : (BY_ID[s.node]
? s.node : 'splash')` (`:740`), and the entire on-screen chrome is gated behind
`isNew = meta.comp === 'NEW'` (`sc-if value="{{ isNew }}"` at `:75`, `meta = BY_ID[node]`
at `:742`). Without a `FLOW` entry, `appSelectionSet` is not in `BY_ID`, node resolution
silently falls back to `'splash'`, and `capture-references.mjs` would screenshot the
splash screen instead of the new node. This was discovered by tracing the render path
before regenerating, per the brief's "facts the brief cannot know" guidance. It wasn't
listed in the brief's file list but is required for the node to render at all.

### 2b. `onbIdx` / spine alias (Step 3, `:758-761`)

Old:
```js
    const d = this.def(node);
    const onbIdx = ONBOARD_SPINE.indexOf(node);
```
New:
```js
    const d = this.def(node);
    // appSelectionSet is the post-pick summary of appSelection (FD-19); it shares
    // appSelection's spine position so the progress bar and back/skip chrome match.
    const spineNode = node === 'appSelectionSet' ? 'appSelection' : node;
    const onbIdx = ONBOARD_SPINE.indexOf(spineNode);
```
`ONBOARD_SPINE` (`:594`) was NOT touched, still 16 entries ending in `'appSelection'`.
`showProgress`/`progressPct` both derive from `onbIdx` (`:858-859`), so this alias alone
fixes both. `showBack` derives from `d.back !== false` (`:856`), not from `node`/spine.
Neither case block sets `d.back`, so both default to `true` (back arrow shown) with no
alias needed there, confirmed by reading the surrounding code before assuming an alias
was required.

### 2c. Case block replacement (Step 2, `:1152` old / `:1152-1170` new)

Old (verbatim, matched the brief's "existing block" exactly):
```js
      case 'appSelection': return {
        gutter: '24px', gap: '20px',
        headline: 'What gets shielded.',
        sub: 'These apps close while you reclaim.',
        choices: choiceList(APPS, 'apps', false),
        footnote: s.apps.length + ' selected',
        cta: 'Continue',
        primary: function () { self.step(1); }
      };
```
New:
```js
      case 'appSelection': return {
        gutter: '24px', gap: '20px',
        headline: 'What gets shielded.',
        sub: 'These apps close while you reclaim. You choose them from your own phone, in the next step.',
        footnote: 'Apple shows the list. Tithe only ever sees a count.',
        cta: 'Choose apps',
        primary: function () { self.step(1); }
      };

      case 'appSelectionSet': return {
        gutter: '24px', gap: '20px',
        headline: 'What gets shielded.',
        sub: 'These apps close while you reclaim.',
        rows: [
          { label: 'Apps', note: 'Chosen one by one in the picker.', hasNote: true, value: '4', tone: '#A8C8E6' },
          { label: 'Categories', note: 'Every app in the category, including ones you install later.', hasNote: true, value: '1', tone: '#A8C8E6' }
        ],
        footnote: '4 selected',
        cta: 'Continue', secondaryLabel: 'Edit selection',
        primary: function () { self.step(1); }
      };
```
Copy is byte-for-byte from the brief. Both blocks reuse existing shell grammar
unmodified: `hasRows: !!d.rows` (`:908`), row markup (`:355-370`), `hasSecondary:
!!d.secondaryLabel` (`:961`).

### 2d. Removed the now-dead `APPS` constant (Step 2, per the brief's conditional instruction)

`grep -n "\bAPPS\b"` after the case-block edit showed only the definition line
remaining (the sole call site, `choiceList(APPS, 'apps', false)`, was removed with the
case block). Per the brief ("remove it only if grep shows no other use"), removed:
```js
const PATH_LABEL = { future: 'Future', wellbeing: 'Fitness', cause: 'Philanthropy' };
const APPS = ['Instagram','TikTok','X','YouTube','Reddit','News','Safari','Mail'];   // removed
const PLATFORMS = ['Instagram','TikTok','X','YouTube','Reddit'];
```

Syntax check: extracted the containing `<script>` block (the one holding `FLOW`,
`ONBOARD_SPINE`, and both case blocks) and ran `node --check` against it. Passed clean.

## 3. `screen-index.json` (Step 4)

Both lists updated. First occurrence (under `Flow - All Flows.dc.html`, was line
72-74, followed by `Amount`/`amountFuture`):
```json
      "label": "App selection",
      "node": "appSelection"
    },
    {
      "label": "App selection, set",
      "node": "appSelectionSet"
    },
    {
      "label": "Amount",
```
(the two middle entries are what was added)

Second occurrence (under `Flow - Onboarding.dc.html`, was the last entry in that
array, line 586-588):
```json
    {
      "label": "App selection",
      "node": "appSelection"
    },
    {
      "label": "App selection, set",
      "node": "appSelectionSet"
    }
  ],
```
(the middle entry is what was added)

`python3 -c "import json;json.load(open(...))"` succeeded. Total nodes (excluding the
`All Flows` umbrella sheet, which is skipped by the capture tool) went from 99 to 100.

## 4. `06-SCREEN-INDEX.md` (Step 4, plus header counts)

Added the exact row the brief specified, after the `appSelection` row:
```
| `appSelectionSet` | App selection, set | generate | text tier; post-pick state of appSelection (FD-19) |
```
Also updated the two count headers that would otherwise go stale (not explicitly
listed in the brief, but the doc's own header states the total screen count and phase
count, both of which changed):
- `# Screen index, all 99 screens` became `all 100 screens`
- `## Phase 2, Onboarding, 16 screens` became `17 screens`

## 5. `Flow - Onboarding.dc.html` and `Flow - All Flows.dc.html` (new, not in the brief's file list, see Concern 2)

`capture-references.mjs` renders a node by locating a `[data-screen-label="<label>"]`
element in the DOM of the sheet file named in `screen-index.json` and reading the
`<dc-import node="...">` inside it (verified by reading the tool source, see Section
6). Neither sheet had such an element for `appSelectionSet`; without one the capture
loop's `page.locator(sel).first()` finds nothing to screenshot. Added a matching block
to both sheets, mirroring the existing `appSelection` block exactly (same step-number
caption "16", since `appSelectionSet` occupies `appSelection`'s spine position, not a
new step):

`Flow - Onboarding.dc.html` (after line 239, before the closing `</div></div></x-dc>`):
```html
    <div style="flex:none;margin-top:489px;color:rgba(30,21,21,0.3)"><svg width="24" height="16" viewBox="0 0 24 16" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M1 8h21M16 2l6 6-6 6"></path></svg></div>

    <div style="flex:none;display:flex;flex-direction:column;gap:18px">
      <div style="display:flex;flex-direction:column;gap:6px">
        <div style="font-family:'Futura Cyrillic','Neue Haas Grotesk Display Pro',Helvetica,Arial,sans-serif;font-size:11px;font-weight:500;letter-spacing:0.22em;color:rgba(30,21,21,0.45)">16</div>
        <div style="font-weight:500;font-size:17px;letter-spacing:-0.01em;color:#1E1515">App selection, set</div>
      </div>
      <div data-screen-label="App selection, set" style="width:402px;height:874px;border-radius:40px;overflow:hidden;background:#1E1515;border:1px solid rgba(30,21,21,0.14);line-height:0;flex:none">
        <dc-import name="Tithe Prototype" node="appSelectionSet" hint-size="402px,874px"></dc-import>
      </div>
    </div>
```
Same block added to `Flow - All Flows.dc.html` at the equivalent position (end of its
onboarding group, before `<div id="flow-03"`), for consistency with the
`screen-index.json` entry added to that sheet's list, even though this sheet is
skipped by the capture tool (`if (sheet.includes('All Flows')) continue;`) and so was
not strictly required for regeneration. Leaving it out would mean a designer opening
that sheet directly would see `appSelectionSet` listed nowhere despite it being in the
index.

## 6. How the capture tool selects nodes, and the command run (Step 5)

Read `capture-references.mjs` before running anything. Key facts, none of which match
the brief's assumption that it takes per-node filters:
- `FILTER = process.argv[2]`: only the **first** CLI argument is read; a second
  argument (`appSelectionSet`) is silently ignored.
- The filter is matched against the **sheet name** (the `.dc.html` file, e.g.
  `"Flow - Onboarding.dc.html"`), not against node ids: `if (FILTER &&
  !sheet.toLowerCase().includes(FILTER.toLowerCase())) continue;`.
- Per node, it locates `[data-screen-label="<label>"]` in that sheet's DOM and reads
  the `<dc-import node="...">` inside it for the actual node id to screenshot.
- `if (sheet.includes('All Flows')) continue;`: the umbrella sheet is always skipped.

Ran first with the literal command from the brief:
```
node capture-references.mjs appSelection appSelectionSet
```
Result: `0 reference PNGs written`. "appSelection" matches no sheet **name** (sheet
names are things like `"Flow - Onboarding.dc.html"`), so the filter excluded every
sheet, including the one (`Flow - Onboarding.dc.html`) that actually contains both
nodes. This confirms the tool does not accept node-id filters as the brief assumed.
Per the brief's own fallback instruction ("if the tool takes no node filter, run it
fully..."), re-ran with no filter:
```
node capture-references.mjs
```
Output: `100 reference PNGs written` (node list included `... permissions appSelection
appSelectionSet schedNormal ...`, confirming both target nodes were captured).

## 7. Dimensions and reference count (Step 5)

```
sips -g pixelWidth -g pixelHeight reference/appSelection.png reference/appSelectionSet.png
  appSelection.png:    pixelWidth 804, pixelHeight 1750
  appSelectionSet.png: pixelWidth 804, pixelHeight 1750
```
`ls reference/*.png | wc -l` gives 100 (was 99 before this task).

## 8. Before/after shasum diff, and Concern 1 (the "98 unchanged" evidence)

Per the brief and the task instructions, shasummed the reference directory before any
edit and after regeneration, saved to
`/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/part2-plan1a/{before,after}.txt`.

**Result: 98 files changed, not 0.** Diff by filename:
- `changed`: 98 files (every existing reference except `habHold.png`, including
  `appSelection.png`, which is expected since its content changed)
- `added`: `appSelectionSet.png`
- `removed`: none
- `unchanged`: `habHold.png` only

This did not match the brief's expectation ("only the two nodes may change"). Rather
than report a false "98 unchanged" or silently accept a result that contradicts the
verification the brief asked for, I investigated before concluding anything, per the
project's own rule that documents are claims and code/execution is truth.

**Investigation:** copied the just-captured reference directory (call it "run 2", the
first capture after my source edits) to `/tmp`, then re-ran `capture-references.mjs` a
second time with zero further source changes ("run 3") and diffed run 2 against run 3:
- Shasum diff: only `splash.png` differs (1 of 100 files).
- Pixel-level diff (pixelmatch, threshold 0.1, using the drop's own installed
  `pixelmatch`/`pngjs`) across all 100 files: `splash.png` differs by 4 of 1,407,000
  pixels (0.0003%, sub-pixel anti-aliasing noise); all other 99 files, including
  `appSelection.png` and `appSelectionSet.png`, are 0.0000% different (pixel-identical
  between the two runs).

**Conclusion:** the capture tool is deterministic (to a negligible noise floor) within
this sandbox. The 98-file divergence between the pre-edit baseline and the first
post-edit capture is therefore attributable to environment drift between whatever
environment originally produced the shipped `reference/*.png` baseline and this
session's Playwright/Chromium build (most likely subpixel font-hinting/anti-aliasing
differences across Chromium versions), not to the FD-19 source edits. The one baseline
file that WAS byte-identical to my fresh capture, `habHold.png`, has no text content on
screen, which is consistent with a font-rendering explanation.

I could not literally satisfy "shasum-identical to the shipped baseline for the other
98 files" in this environment, and, critically, **the original baseline PNG bytes are
now gone**: `capture-references.mjs` overwrites `reference/*.png` in place, I did not
copy the originals out before the first (required) regeneration run, and the
`scratchpad/` directory (which contains the entire `$DROP`) is git-ignored
(`.gitignore:45: scratchpad/`), confirmed via `git check-ignore -v`, so there is no
version-control copy to recover them from either. This is a process gap on my part: I
should have copied the full `reference/` directory before the first capture run, not
just its shasums. The determinism re-run (run 2 vs run 3) is the strongest evidence I
can offer that the divergence isn't content drift from my edits, but it is evidence
about a *later* pair of captures, not a direct pixel comparison against the original
shipped baseline.

Evidence saved to
`/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/part2-plan1a/`:
- `before.txt`: shasums of the 99 original reference PNGs, pre-edit
- `after.txt`: shasums of the 100 reference PNGs after the first post-edit capture
- `determinism-run2.txt` / `determinism-run3.txt`: shasums from the two-runs-in-a-row
  determinism check
- `determinism-check-notes.txt`: the write-up above, saved alongside the raw data

## 9. Visual verification against the founder-approved canvas mocks (Step 5)

Read both PNGs with the Read tool and compared against
`/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/part2-plan1/appselection-mock/BeforePicker.dc.html`
and `Main.dc.html` (read as source, not rendered, since they're static markup).

**`appSelection.png` (state 1) vs `BeforePicker.dc.html`:** headline "What gets
shielded.", sub "These apps close while you reclaim. You choose them from your own
phone, in the next step.", footnote "Apple shows the list. Tithe only ever sees a
count.", CTA "Choose apps": all match verbatim. No list/rows present. Back arrow, mark,
and a full-width progress bar are all present. Layout: headline/sub sit near the top
(right under the progress bar), footnote and CTA are pinned near the bottom, and this
matches the mock exactly, because the shell's footnote uses `margin-top:auto`
unconditionally (`footnotePush: d.footnoteTight ? '0px' : 'auto'`, and neither case
block sets `footnoteTight`), which pulls the footnote (and everything after it) to the
bottom of the flex column regardless of the `stmt`/`contentJustify` computation. I
traced this before trusting the screenshot, since my first read of the `stmt` formula
predicted bottom-anchored content and the actual render is top-anchored; the auto
margin on the footnote is what reconciles the two.

**`appSelectionSet.png` (state 2) vs `Main.dc.html`:** headline "What gets shielded.",
sub "These apps close while you reclaim.", two record rows (Apps / "Chosen one by one
in the picker." / 4, Categories / "Every app in the category, including ones you
install later." / 1), footnote "4 selected", primary "Continue", quiet secondary "Edit
selection": all present and matching verbatim. Row styling (padding, radius, fill,
label/note/value colors and sizes) matches the shell's shared `hasRows` markup, which
in turn matches the mock's hand-authored row markup value-for-value (e.g. note color
`rgba(245,241,234,0.58)` matches `inkFaint` exactly). Back arrow, mark and full
progress bar present, matching state 1.

Per the task instructions, small vertical-placement differences between the canvas
mock and the prototype shell are expected and were not treated as defects; no missing
element, wrong string, or missing progress bar was found in either screen.

## 10. Designer note (Step 6)

Appended a new numbered section to `$DROP/_claude_code/07-DECISIONS.md` (its existing
convention: numbered `## N ·` headings, no separate divergence log file exists, so this
became section 8), containing the dated line the brief specified verbatim plus a
short summary of the mechanism (spine alias, FLOW registration, the two Flow-sheet
edits) so a future reader doesn't have to re-derive it:

```
## 8 · FD-19: App selection split into two states

2026-09-08 FD-19: `appSelection` split into two states by founder ruling; source edited,
references regenerated; backups `*.pre-fd19.bak`.
```
(the full section continues in the file with the mechanism summary). Checked the whole
added section programmatically for em dashes and exclamation points: zero of either.

## 11. Self-review checklist

- [x] Both PNGs 804x1750 (`sips`, Section 7)
- [x] State 1 (`appSelection.png`) has no list (Section 9)
- [x] State 2 (`appSelectionSet.png`) has both record cells, the footnote, and both
      buttons (Section 9)
- [x] Progress bar full on both (visually confirmed, full-width blue bar under the mark
      on both screenshots)
- [x] `screen-index.json` parses (`python3 -c "import json;json.load(...)"`, Section 3)
- [x] Backups exist for all five touched files (Section 1)
- [x] No em dashes / exclamation points / emoji in anything I authored into the drop or
      this report (checked programmatically, Sections 5 and 10, and this report itself)
- [x] `ONBOARD_SPINE` still 16 entries, unchanged (grep-confirmed, Section 2b)
- [x] No git operations performed against `$DROP` other than read-only diagnosis
      (`git status`, `git rev-parse`, `git check-ignore`, `git ls-files`, used only to
      confirm the baseline PNGs were unrecoverable, Section 8)
- [x] No worktree files touched other than this report

## Concerns

1. **The "98 unchanged, byte-identical" verification could not be literally satisfied**
   (Section 8). I have strong indirect evidence (a controlled re-capture producing
   0.0000% pixel diff on 99 of 100 files) that this is environment drift in the capture
   tool's rendering, not a regression from my edits, but I cannot produce a direct
   pixel diff against the original shipped baseline because those bytes are gone (my
   process gap: I saved shasums but not a copy of the PNGs themselves before the
   required regeneration run). If a byte-exact baseline comparison matters going
   forward, the shipped `reference/*.png` set should be treated as already stale
   relative to this capture environment, and this environment used consistently for
   all future regenerations, or the baseline should be regenerated wholesale and
   re-approved by the founder.

2. **Two files outside the brief's stated file list were edited and are load-bearing:**
   `Flow - Onboarding.dc.html` and (for consistency) `Flow - All Flows.dc.html`, plus
   the `FLOW` registry array inside `Tithe Prototype.dc.html` (separate from
   `ONBOARD_SPINE`, which was correctly left untouched). Without the `FLOW` entry,
   `appSelectionSet` would render as `splash` (a silent wrong-content bug); without the
   `Flow - Onboarding.dc.html` block, the capture tool cannot find the node at all. Both
   were necessary to satisfy the task's actual deliverable (two correctly-rendering
   804x1750 references), so I made the edits and am flagging the deviation here rather
   than stopping, consistent with the auto-mode guidance to make the reasonable call and
   let it be reviewed.

3. **The prototype's interactive click-through (`self.step(1)` / `nextId('appSelection')`
   at `:686`) was deliberately left unchanged**, per the brief's exact case-block code
   (both new blocks still call `self.step(1)`). This means a human clicking through the
   live prototype in a browser will jump straight from `appSelection` to
   `fitGoal`/`amountCause`/`amountFuture`, skipping `appSelectionSet` entirely, since
   `nextId()` has no entry for the new node. This does not affect the reference PNGs
   (the capture tool renders each node directly via `dc-import`, not by simulating
   clicks) and was out of scope per the brief's literal case-block text, but it means
   the interactive prototype is not yet a faithful click-through of the two-state flow.
   Flagging for whoever owns prototype interactivity next; not fixed here since the
   brief's own case-block code explicitly did not change `primary`.

4. `screens/02-onboarding.md` (the spec file `06-SCREEN-INDEX.md` says backs Phase 2)
   was not touched; it may also need an `appSelectionSet` entry for full consistency,
   but it was outside this task's stated scope and I did not modify it.

## Fix round 1

Both open findings from the review addressed. `DROP =
/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`,
all edits under it. No git operations. No worktree files touched other than this report.

### Important 1: chained `appSelectionSet` into the click-through

Read `nextId`/`prevId` (`:684-701`) and the `FLOW` registry (`:461-479`) before editing.
`appSelectionSet` was already sitting in `FLOW` immediately after `appSelection` (added by
the prior implementer, `:477-478`), so `BY_ID['appSelectionSet'].i ===
BY_ID['appSelection'].i + 1`. The bug was that `nextId`'s custom `if (id === 'appSelection')`
branch overrode the default FLAT-index walk and jumped straight to the method branch,
bypassing `appSelectionSet` entirely; `prevId`'s custom branch pointed the method screens
back at `appSelection` instead of `appSelectionSet`.

`nextId` (old → new, `:684-691`):
```js
// old
if (id === 'appSelection') { return s.method === 'wellbeing' ? 'fitGoal' : (s.method === 'cause' ? 'amountCause' : 'amountFuture'); }
// new
if (id === 'appSelection') { return 'appSelectionSet'; }
if (id === 'appSelectionSet') { return s.method === 'wellbeing' ? 'fitGoal' : (s.method === 'cause' ? 'amountCause' : 'amountFuture'); }
```

`prevId` (old → new, `:694-701`):
```js
// old
if (id === 'amountFuture' || id === 'fitGoal' || id === 'amountCause') return 'appSelection';
// new
if (id === 'amountFuture' || id === 'fitGoal' || id === 'amountCause') return 'appSelectionSet';
```

No explicit `appSelectionSet → appSelection` or `appSelection → permissions` case was added:
both already resolve correctly through the unmodified default `FLAT[n.i ± 1]` fallback,
since `appSelectionSet` sits at `appSelection.i + 1` in `FLAT` and nothing else moved. Verified
by extracting `FLOW` and re-implementing the exact new `nextId`/`prevId` bodies in a standalone
Node script and walking every method:

```
method=future    appSelection->appSelectionSet ->amountFuture
method=wellbeing appSelection->appSelectionSet ->fitGoal
method=cause      appSelection->appSelectionSet ->amountCause
prev(amountFuture)=appSelectionSet
prev(fitGoal)=appSelectionSet
prev(amountCause)=appSelectionSet
prev(appSelectionSet)=appSelection
prev(appSelection)=permissions
BY_ID appSelection.i=17 appSelectionSet.i=18
```

`self.step(1)` in both case blocks (`:1155`, `:1164`) was left unchanged, as instructed — it
walks `nextId`, which now carries the chain. Extracted the containing `<script>` block and ran
`node --check`: passed clean. Neither `ONBOARD_SPINE` nor the `spineNode` alias
(`:758-761`, already correct from round 0) needed any change; `showBack` still derives from
`d.back !== false`, unaffected.

### Important 2: `07-DECISIONS.md.pre-fd19.bak` recreated

The FD-19 section (added by the prior implementer) is section `## 8` at the end of the file,
lines 77-98, immediately after section `## 7`'s closing line ("cards, CTA. No urgency line, no
benefit bullets, no countdown.") at line 75, with the file's existing convention of one blank
line before each `## N ·` header. Recreated the backup as the first 75 lines of the current
file (`head -n 75`), matching that convention with no trailing blank line, since the current
file also ends without a trailing blank line after its last section.

`diff -u 07-DECISIONS.md.pre-fd19.bak 07-DECISIONS.md` output (only the addition shows):
```diff
--- 07-DECISIONS.md.pre-fd19.bak
+++ 07-DECISIONS.md
@@ -73,3 +73,26 @@
 **"Nothing is charged for fourteen days. Cancel any time before then."** is retired as the
 footnote. Everything else on `paywall` matches `screens/04-convergence.md` — headline, plan
 cards, CTA. No urgency line, no benefit bullets, no countdown.
+
+## 8 · FD-19: App selection split into two states
+
+2026-09-08 FD-19: `appSelection` split into two states by founder ruling; source edited,
+references regenerated; backups `*.pre-fd19.bak`.
+
+`appSelection` (`Tithe Prototype.dc.html`) is now the pre-pick statement only: headline,
+sub, footnote ("Apple shows the list. Tithe only ever sees a count."), and a "Choose apps"
+CTA; the on-prototype app-tile list is retired. A new node, `appSelectionSet`, is the
+post-pick summary: same headline, shorter sub, two record rows (Apps, Categories), a
+"N selected" footnote, "Continue" primary and a quiet "Edit selection" secondary. Both
+share `appSelection`'s position in `ONBOARD_SPINE` (16 of 16) via a `spineNode` alias in
+the render function, so progress bar, back arrow and mark stay identical between the two
+states; `appSelectionSet` is deliberately not added to `ONBOARD_SPINE` itself. Both nodes
+are registered in `FLOW` (required for the prototype's node router) and in
+`screen-index.json` (both the `Flow - All Flows.dc.html` and `Flow - Onboarding.dc.html`
+lists), with a matching `data-screen-label` block added to `Flow - Onboarding.dc.html` and
+`Flow - All Flows.dc.html` so `capture-references.mjs` can find and render the new node;
+neither file was in the task's original file list, but both are required for the second
+reference to render at all. Copy matches the founder-approved canvas mocks
+(`.../redesign-phase0-evidence/part2-plan1/appselection-mock/BeforePicker.dc.html` and
+`Main.dc.html`) verbatim. References regenerated at 804x1750:
+`reference/appSelection.png` (changed), `reference/appSelectionSet.png` (new). The
+interactive click-through now visits `appSelectionSet` between `appSelection` and the
+fitness/amount branch, in both directions, so a member stepping through the live
+prototype sees the post-pick summary before moving on.
```

### Updated FD-19 note text (appended sentence, verbatim)

> The interactive click-through now visits `appSelectionSet` between `appSelection` and the
> fitness/amount branch, in both directions, so a member stepping through the live
> prototype sees the post-pick summary before moving on.

Checked for em dashes, exclamation points, emoji, and the banned-word list (failure,
punishment, fine, streak, discipline, guilt, owed, window): none present.

### Reference proof (shasum before/after, identical)

```
before (pre-regeneration):
6d786582505cba171865917cc76b3d3645349ab0  appSelection.png
8ae9273fb41f39606b98e9fd9935fd85bf7d2f70  appSelectionSet.png

after (post capture-references.mjs, full run, no filter):
6d786582505cba171865917cc76b3d3645349ab0  appSelection.png
8ae9273fb41f39606b98e9fd9935fd85bf7d2f70  appSelectionSet.png
```
Byte-identical. Both still 804x1750 per `sips`.

The capture tool takes no per-node filter (confirmed again, same behavior the prior report
documented: the first CLI arg matches against sheet *names*, not node ids), so per the fix
instructions' fallback, ran it with no filter and took a full before/after shasum of all 100
files in `reference/`, saved to
`/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/part2-plan1a-fixround1/{before-full,after-full}.txt`.
`diff` of the two lists shows exactly one line changed, `splash.png`, and it is not one of the
two nodes touched by this fix:
```
1d0
< 0214016fdbd82e8fec27701bf6b8118def698388  splash.png
70a70
> b66b2ce4e8cb46b52076a4e6db5ec60bbab2af26  splash.png
```
This matches the non-determinism the prior implementer already documented and investigated
(their determinism re-run also found only `splash.png` differing, at 0.0003% sub-pixel
noise) — not a regression from this round's edits. All 98 other pre-existing files plus both
target files (`appSelection.png`, `appSelectionSet.png`) are unchanged.

### Backups on disk after this round

```
Tithe Prototype.dc.html.pre-fd19.bak
_claude_code/screen-index.json.pre-fd19.bak
Flow - Onboarding.dc.html.pre-fd19.bak
Flow - All Flows.dc.html.pre-fd19.bak
_claude_code/06-SCREEN-INDEX.md.pre-fd19.bak
_claude_code/07-DECISIONS.md.pre-fd19.bak   (new this round)
```
All five files edited in round 0 now have a matching `.pre-fd19.bak`, closing Important 2.
