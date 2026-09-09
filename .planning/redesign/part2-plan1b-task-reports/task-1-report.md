# Task 1 report — four more reference nodes for the permissions states

`$DROP = /Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`

Status: **DONE_WITH_CONCERNS** (two deviations from the brief's literal text, both required
for correctness and both documented below and in the designer note; one unexpected but benign
finding in the shasum diff — see Concerns).

## 0 . Process note — backup ordering

I made the Step 2 `data-props` edit to `Tithe Permissions.dc.html` before running the Step 1
backup command. I caught this immediately, reverted the edit with an `Edit` call back to the
exact original text (verified with `diff` against the file I had just read), *then* ran the
Step 1 backup script, confirmed the restored file was byte-identical to the new backup, and
only then redid the Step 2 edits. No stale or pre-edited backup exists; `*.pre-plan1b.bak` and
`reference.pre-plan1b/` all capture the true pre-task state.

## 1 . Exact edits

### `Tithe Permissions.dc.html`

**Edit A — `data-props` (line 140).** Appended two entries at the end of the JSON object
(after `doneFootnote`, before the closing `}}`), keeping the existing entries and comma
structure exactly as the brief specified:

Old (end of line 140):
```
...&quot;section&quot;:&quot;4 · Ready&quot;}}">
```
New:
```
...&quot;section&quot;:&quot;4 · Ready&quot;},&quot;startStep&quot;:{&quot;editor&quot;:&quot;enum&quot;,&quot;options&quot;:[&quot;screentime&quot;,&quot;notifications&quot;,&quot;health&quot;,&quot;done&quot;],&quot;default&quot;:&quot;screentime&quot;},&quot;startDenied&quot;:{&quot;editor&quot;:&quot;boolean&quot;,&quot;default&quot;:false}}">
```

**Edit B — `state` initializer (was line 202).** Replaced:
```js
  state = { i: 0, denied: false, done: false };
```
with:
```js
  state = (() => {
    const s = this.props.startStep ?? 'screentime';
    const i = { screentime: 0, notifications: 1, health: 2, done: 2 }[s] ?? 0;
    return { i, denied: !!this.props.startDenied && s !== 'done', done: s === 'done' };
  })();
```
verbatim from the brief, now at lines 202-206.

No other line in this file changed. `renderVals()` (denied alert at :119 keying off
`state.denied`, done rows at :229-247) is untouched, as the brief predicted.

### `Flow - Onboarding.dc.html` and `Flow - All Flows.dc.html`

Inserted four new sibling sections between the existing "Permissions sequence" section and
the "App selection" section (identical insertion in both files, same position relative to the
`permissions` frame). Each section is the existing arrow-connector `<svg>` div, a
number/title label pair, and a 402×874 frame:

```html
<div style="flex:none;margin-top:489px;color:rgba(30,21,21,0.3)"><svg ...></svg></div>

<div style="flex:none;display:flex;flex-direction:column;gap:18px">
  <div style="display:flex;flex-direction:column;gap:6px">
    <div style="...">15</div>
    <div style="...">Permissions, notifications</div>
  </div>
  <div data-screen-label="Permissions, notifications" style="width:402px;height:874px;...">
    <dc-import name="Tithe Permissions" hint-size="402px,874px" mode="espresso" start-step="notifications"></dc-import>
  </div>
</div>
```
repeated for `health` (`start-step="health"`), `done` (`start-step="done"`), and `denied`
(`start-step="screentime" start-denied="{{ true }}"`), each with its own
`data-screen-label` ("Permissions, health" / "Permissions, done" / "Permissions, denied") and
label number "15" (same spine position as "Permissions sequence").

Diff line counts: `Flow - Onboarding.dc.html` +48 lines, `Flow - All Flows.dc.html` +48
lines. No existing line in either file was touched — the "App selection" / "App selection,
set" blocks are byte-identical to backup (confirmed by `diff`).

### `_claude_code/screen-index.json`

Inserted, in both the `Flow - Onboarding.dc.html` and `Flow - All Flows.dc.html` arrays,
immediately after the `{"label":"Permissions sequence","node":"permissions"}` entry:
```json
{ "label": "Permissions, notifications", "node": "permissionsNotifications" },
{ "label": "Permissions, health", "node": "permissionsHealth" },
{ "label": "Permissions, done", "node": "permissionsDone" },
{ "label": "Permissions, denied", "node": "permissionsDenied" }
```
Done via a small Python script (`json.load` / insert / `json.dump(indent=2,
ensure_ascii=False)`) rather than a text edit, to guarantee valid JSON and to disambiguate
the two structurally-identical "Permissions sequence" blocks (one per sheet) without relying
on a non-unique string match. `diff` against the backup shows exactly these 8 added entries
(4 per list) and nothing else. `python3 -c "import json;json.load(open(...))"` passes.
Byte-for-byte EOF (no trailing newline) preserved.

### `_claude_code/06-SCREEN-INDEX.md`

- Header: `# Screen index — all 100 screens` → `# Screen index — all 104 screens`.
- Phase 2 heading: `## Phase 2 · Onboarding — 17 screens` → `## Phase 2 · Onboarding — 21
  screens`.
- Inserted four rows after the `permissions` row, before `appSelection`:
```
| `permissionsNotifications` | Permissions, notifications | generate | text tier; step 2 state of the permissions node, plan 1b |
| `permissionsHealth` | Permissions, health | generate | text tier; step 3 state of the permissions node, plan 1b |
| `permissionsDone` | Permissions, done | generate | text tier; done state of the permissions node, plan 1b |
| `permissionsDenied` | Permissions, denied | generate | text tier; step 1 denied state of the permissions node, plan 1b |
```
The two count-header edits were not in the brief's literal text but are required so the
file's own self-description (`all N screens`, `Phase 2 ... — N screens`) stays true, per the
same "code/doc is truth, don't leave a stale claim" standard the FD-19 precedent followed
(its own header already reads "100", i.e. FD-19 updated the same counters when it added
`appSelectionSet`).

### `_claude_code/07-DECISIONS.md`

Appended `## 9 · Plan 1b: four permissions state nodes`, a dated 2026-09-09 entry containing
the exact required sentence — "`Tithe Permissions` gained `startStep`/`startDenied` props;
four state nodes added for verification; no visual change to `permissions`." — plus the
mechanism, node ids, backup paths, and the appSelection/appSelectionSet finding (full text in
the file). Not backed up (the brief's own Step 1 file list excludes it, matching the FD-19
precedent, which also didn't back up `07-DECISIONS.md`).

## 2 . Two deviations from the brief's literal text, and why

**(a) Which component the sibling frames import.** The brief assumed the "permissions"
frame in the Flow files contains `<dc-import name="Tithe Permissions" ...>` directly. It
doesn't: it contains `<dc-import name="Tithe Prototype" node="permissions"
hint-size="402px,874px">` — the frame renders the whole interactive prototype router, which
internally shows `Tithe Permissions` only when `state.node === 'permissions'`
(`Tithe Prototype.dc.html:41-42`, `isPermissions: node === 'permissions'` at :797), via a
**hardcoded** `<dc-import name="Tithe Permissions" hint-size="402px,874px"
mode="espresso"></dc-import>` with no prop-forwarding for anything like `start-step`. Adding
`start-step="notifications"` etc. to a `<dc-import name="Tithe Prototype" node="permissions"
start-step="...">` sibling would have been silently ignored — Tithe Prototype's own internal
import never reads `props.startStep`. So each new sibling frame imports `Tithe Permissions`
**directly** (`<dc-import name="Tithe Permissions" hint-size="402px,874px" mode="espresso"
start-step="...">`), exactly mirroring the syntax Tithe Prototype's own template already uses
at line 42, which is the only way to actually get the new props to the component. Verified in
code (`Tithe Prototype.dc.html:41-42,476,797`) before editing, per the brief's own
instruction to read the precedent first.

**(b) `data-screen-label` value.** The brief says to use `permissionsNotifications` etc. as
the `data-screen-label` value. `capture-references.mjs:58-59` selects
`` `[data-screen-label="${label}"]` `` using the `label` field from `screen-index.json` — not
the `node` field. The FD-19 precedent confirms this: `appSelectionSet`'s frame has
`data-screen-label="App selection, set"` (the label text), not `data-screen-label
="appSelectionSet"`. Using the literal node-id string as `data-screen-label` while the
`screen-index.json` `label` field reads `"Permissions, notifications"` would have made the
selector never match, and the tool would have thrown reaching for `.screenshot()` on an
empty locator. I used the human-readable label text ("Permissions, notifications" / "...,
health" / "..., done" / "..., denied") for `data-screen-label`, matching the `label` field
and the precedent. Confirmed by the successful run below — all four new node ids appear in
the tool's output and their PNGs exist.

## 3 . State-initializer form used

**IIFE arrow-function form**, as given verbatim in the brief (not the constructor fallback).
Verified in `support.js` before choosing: `StreamableLogic`'s constructor
(`support.js:817-824`) does `this.props = props || {}` synchronously in its own constructor
body. `Component` (in `Tithe Permissions.dc.html`) declares no explicit constructor, so JS
gives it the implicit derived-class constructor `constructor(...args){ super(...args); }`,
and per the class-fields spec, a derived class's own field initializers run immediately after
`super()` returns — i.e. after `StreamableLogic`'s constructor body has already set
`this.props`. So `this.props.startStep` is defined by the time the `state = (() => ...)()`
initializer runs. This matches the brief's own claim ("`this.props` is available at
field-initializer time in this runtime exactly as `renderVals` reads it") and the constructor
fallback was not needed.

## 4 . Capture command and output

```
cd "$DROP/_claude_code/tools" && /usr/local/bin/node capture-references.mjs 2>&1 | tail -3
```
Output: all 104 node ids listed, including
`permissions permissionsNotifications permissionsHealth permissionsDone permissionsDenied`
in that order (confirming the four new frames were found and rendered), followed by:
```
104 reference PNGs written to .../design_handoff_tithe_app/_claude_code/reference
```
(100 before this task, +4 = 104, matching the four new nodes.)

## 5 . Shasum diff

```
cd "$DROP/_claude_code" && diff <(cd reference.pre-plan1b && shasum *.png) <(cd reference && shasum *.png)
```
```
3,4c3,4
< 6d786582505cba171865917cc76b3d3645349ab0  appSelection.png
< 8ae9273fb41f39606b98e9fd9935fd85bf7d2f70  appSelectionSet.png
---
> 5929cb0413e30a5d52dc38ec1395bf6822614a2d  appSelection.png
> 8be48f3c1c6152291ea913c07e00cc180376ce12  appSelectionSet.png
76a77,80
> 27ebba43e324692584102079cad159c221997bf3  permissionsDenied.png
> 11eb3c3b54f48fb6d3c6f8748006dc35aa867e84  permissionsDone.png
> 72f0ec29756503aaa80aa6b9ccd8e7424921e838  permissionsHealth.png
> 56c86d35dfd9771992efe1a8c3974334451965c3  permissionsNotifications.png
```
The four new lines are exactly the four new nodes, as expected. `splash.png` (the brief's
named exception) did **not** change this run. `appSelection.png` and `appSelectionSet.png`
**did** change hash, which the brief did not predict — see Concerns.

`permissions.png` shasum: `491f8a1396e504bdb812a4f102766581d71457b2` before and after —
byte-identical, confirmed separately.

## 6 . `sips` dimensions

```
sips -g pixelWidth -g pixelHeight reference/permissions*.png
```
All five files (`permissions`, `permissionsNotifications`, `permissionsHealth`,
`permissionsDone`, `permissionsDenied`) report `pixelWidth: 804`, `pixelHeight: 1750`.

## 7 . What each PNG shows (looked at with the Read tool)

- **`permissionsNotifications.png`** — step 2. Headline "The shield arrives when you reach
  for the feed." renders whole, wrapped across three lines, centered. Sub "That is all Tithe
  will ever send you." Device mock shows a lock-screen notification ("Evening Wind Down
  Routine Starting Soon / This is the hour it profits you.", "2:41", "Wednesday, 14 August").
  Footnote "No reminders. No encouragement. No streaks." CTA "Turn on notifications" (blue
  pill), secondary "Not now" visible (this step has a secondary action).
- **`permissionsHealth.png`** — step 3. Headline "Earn the unlock through movement." (two
  lines), sub "Only needed if you send your time to Fitness." (two lines). Device mock shows
  a red heart glyph on a radial glow, "930 steps recorded. / The feed opens at 1,500."
  Footnote "Tithe reads step count and active minutes. Nothing else." CTA "Connect Apple
  Health" — rendered in the *last-step* cream/dark palette (`lastCtaBg`/`lastCtaInk`, since
  `i === STEPS.length - 1` for `health`), matching `s3` being the final step in `STEPS`.
  Secondary "Not now" visible.
- **`permissionsDone.png`** — the ready summary. Headline "That's all", sub "Set the terms.
  Start reclaiming." Three rows exactly as specified: "Screen Time — On", "Notifications —
  Shield only", "Apple Health — On", each with a check mark, no dividers below the last row's
  content area (empty space below, matching the template's fixed-height flex layout).
  Footnote "You can change any of this later in your profile." Primary CTA "Set The Terms"
  (blue pill). No secondary button, no "Later" link (top-right), back arrow present and dim.
- **`permissionsDenied.png`** — step 1 (screentime) with `denied` forced true. Headline
  "Tithe shields through Screen Time.", sub "It closes only the apps you choose, for the time
  you set." Device mock shows the Tithe wordmark/mark placeholder (screentime device state).
  Below the device: the red-tinted alert box (`role="alert"`, red circle-exclamation icon,
  "Nothing is shielded without it. Open Settings, then Screen Time, and turn on access for
  Tithe.") in place of the footnote — the plain footnote is not shown (`sc-if
  value="{{ notDenied }}"` is false). No "Not now" secondary button is visible, because step
  1's `secondary` string is empty (`STEPS[0].secondary === ''`), so `secondaryOpacity` is 0
  regardless of `denied` — this is also why step 1's denied state could never be reached
  through the live UI (its own secondary handler is a no-op when `s.secondary` is falsy),
  making the `start-denied` prop the only way to produce this reference.

## 8 . Backup paths

- `Tithe Permissions.dc.html.pre-plan1b.bak`
- `Flow - Onboarding.dc.html.pre-plan1b.bak`
- `Flow - All Flows.dc.html.pre-plan1b.bak`
- `_claude_code/screen-index.json.pre-plan1b.bak`
- `_claude_code/06-SCREEN-INDEX.md.pre-plan1b.bak`
- `_claude_code/reference.pre-plan1b/` (full pre-task reference directory, 100 PNGs +
  `captured.json` + `README.md` + `_calibration-diff/`)

All five file backups and the directory backup verified present after the run (`ls` /
existence check).

## 9 . Designer note text (appended to `07-DECISIONS.md`)

```
## 9 · Plan 1b: four permissions state nodes

2026-09-09 plan 1b: `Tithe Permissions` gained `startStep`/`startDenied` props; four
state nodes added for verification; no visual change to `permissions`.

`Tithe Permissions.dc.html` gained two `data-props` entries, `startStep` (enum:
screentime/notifications/health/done, default screentime) and `startDenied` (boolean,
default false), and its `state` field initializer now derives `{ i, denied, done }` from
`this.props` instead of always starting at step 1. Four sibling nodes were registered —
`permissionsNotifications` (step 2), `permissionsHealth` (step 3), `permissionsDone`
(the done summary, three rows On / Shield only / On), and `permissionsDenied` (step 1
with `startDenied="{{ true }}"`, showing the red-tinted alert in place of the footnote,
no "Not now" since screentime has no secondary action) — each a direct
`<dc-import name="Tithe Permissions" ...>` (not routed through `Tithe Prototype`'s node
router, which does not forward extra props to its own hardcoded `Tithe Permissions`
import) in a new `data-screen-label` frame in `Flow - Onboarding.dc.html` and
`Flow - All Flows.dc.html`, and in both `screen-index.json` lists and
`06-SCREEN-INDEX.md`, immediately after `permissions`. Backups: `*.pre-plan1b.bak` for
each edited file, `reference.pre-plan1b/` for the prior reference set. References
regenerated at 804x1750: `reference/permissionsNotifications.png`,
`reference/permissionsHealth.png`, `reference/permissionsDone.png`,
`reference/permissionsDenied.png` (all new); `reference/permissions.png` is
byte-identical to its backup. The before/after shasum diff of `reference/` also showed
`appSelection.png` and `appSelectionSet.png` with changed hashes but 0 and 4 differing
pixels respectively (of 1,407,000) — render-noise consistent with the `splash.png`
non-determinism already noted in FD-19, not a content change; neither file's source was
touched by this task.
```

## 10 . Concerns

1. **`appSelection.png` / `appSelectionSet.png` hash drift, not predicted by the brief.**
   The before/after shasum diff (§5) shows these two files changed hash even though this
   task never touched `Tithe Prototype.dc.html` (confirmed: `diff` of `Flow -
   Onboarding.dc.html` / `Flow - All Flows.dc.html` against their backups shows zero lines
   touching the "App selection" / "App selection, set" blocks — my insertion is purely
   additive, entirely before those blocks). I quantified the actual pixel difference with the
   tool's own `pixelmatch`/`pngjs` devDependencies: `appSelection.png` — **0** differing
   pixels of 1,407,000; `appSelectionSet.png` — **4** differing pixels of 1,407,000
   (0.0003%). This is visually imperceptible and reads as the same class of render-timing /
   PNG-encoding non-determinism the brief already names for `splash.png` (which, notably,
   did *not* drift this run — the non-determinism moved to a different pair of files between
   runs, which is itself worth the founder's or a future session's awareness: the "known
   exception" set is not stable from run to run). I did not attempt to eliminate this — it
   is upstream of this task (shared `Tithe Prototype` component render timing) and out of
   this task's scope.
2. **Two deviations from the brief's literal instructions** (§2 above: which component the
   new frames import, and what string goes in `data-screen-label`) were necessary for the
   nodes to render at all / render the right props. Both are verified against the actual
   runtime and the FD-19 precedent, not guesses; flagging per the brief's own "say so in the
   report" pattern for the state-initializer ambiguity.
3. **06-SCREEN-INDEX.md count-header edits** (100→104, 17→21) were not explicitly listed in
   the brief's file-edit description but are required for the file to stay internally
   consistent; noted in §1 above.
4. Nothing in the app repo (`/Users/irelandmcgill/Tithe`) or worktree was touched — confirmed
   with a `find -newer` sweep against the brief file, scoped outside this task's own report
   folder, returning no results.
