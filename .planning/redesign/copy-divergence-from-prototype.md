# Copy divergence from the prototype — the lane's record

**Opened 2026-09-16** by Task 5 of `.planning/plans/2026-09-16-copy-test-cuts.md`, under **FD-85**.
**As-of commit:** `4e18294` plus this close-out. **Branch:** `redesign-2026-09`.

---

## THE CHOICE THIS DOCUMENT DOES NOT MAKE

**The founder has not yet ruled between the two governance options, and nothing below should be
read as the ruling having been made.** The plan states both (`2026-09-16-copy-test-cuts.md`,
§"The divergence this plan creates"):

- **(a)** the prototype is corrected at source (Bright Studios) and the lane re-syncs to it, or
- **(b)** the prototype stops being ground truth for COPY, the copy register becomes the only copy
  authority, and the lane keeps a dated divergence list.

The plan *assumes* (b) because (a) cannot be executed from this repo, and it writes this list as
Task 5. **The list is the record either way.** Under (b) it is the authority's own changelog; under
(a) it is the hand-off — the exact set of strings and nodes Bright Studios would have to correct,
and this file is then a punch list, not a policy.

What is already true, and is not a proposal: the nineteen strings in §1 differ in the shipping app
from the node that is still their cited source. That happened by founder instruction under FD-85,
in commits `b5b5439`, `7766dbc`, `f4dff71` and `0be6073`. This file exists so no one has to
reconstruct it from four diffs.

---

## 1 · Where the app now deliberately differs from its prototype node

Every row: the prototype still says the left column, the app now says the right one. Node
citations are the copy register's own `prototype source` column
(`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`), re-read at Task 5.

### 1a · Cut — the app draws nothing where the node draws a string

| prototype node | the string the node carries | constant | task / commit | why it was cut |
|---|---|---|---|---|
| `Tithe Habits.dc.html:87` | How much practice you want to hold. | `RedesignHabitsScreen.Copy.paceSub` | 1 / `b5b5439` | a sub that restates the control beneath it |
| `Tithe Habits.dc.html:107` | Keep what fits. Swap what doesn't. | `Copy.proposalSub` | 1 / `b5b5439` | instructs the member in the affordance they are already looking at |
| `Tithe Habits.dc.html:125` | Small, repeatable actions that compound. | `Copy.habitsSub` | 1 / `b5b5439` | a definition of the word in the headline above it; the founder's own ruling |
| `Tithe Habits.dc.html:250` | Your own words | `Copy.customEyebrow` | 1 / `b5b5439` | a micro-label naming what the headline under it already names |
| `Tithe Habits.dc.html:200` | You can end a session early at any time. The terms you\nset still apply. | `Copy.bindFootnote` | 1 / `b5b5439` | **dedupe**: the same fact survives on the same screen as `Copy.bindFacts` row 3, untouched |
| `Tithe Tabs.dc.html:1433` | Days | `RedesignClarityScreen.Copy.subTabs` | 2 / `7766dbc` | an inert sub-tab; naming a view the member cannot open |
| `Tithe Tabs.dc.html:361` | August | `Copy.scopes` | 2 / `7766dbc` | an inert scope chip (its dead `showsStandardTrack` arm went with it) |
| `Tithe Tabs.dc.html:1442` | Sessions | `Copy.lenses` | 2 / `7766dbc` | an inert lens chip |
| `Tithe Tabs.dc.html:1410` | Day | `RedesignScheduleScreen.Copy.views` | 2 / `7766dbc` | an inert segment |
| `Tithe Tabs.dc.html:1410` | Month | `Copy.views` | 2 / `7766dbc` | an inert segment |
| `Tithe Tabs.dc.html:1078` | Week | `Copy.views` / `Copy.selectedView` | fix round 1 / `0be6073` | **not a copy-test finding.** With Day and Month gone, "Week" sat alone in a full-width rounded outline that read as an empty text field. Ruling R-C9 took the control's CHROME with its labels; the week grid speaks for itself. Nothing renders a view name on Schedule now |
| `Tithe Tabs.dc.html:673` | This week | `RedesignCommunityScreen.Copy.eyebrow` | 2 / `7766dbc` | a micro-label repeating the Bold-30 headline beneath it |
| `Tithe Prototype.dc.html:1537` | What Tithe holds, and where it sits. | `SettingsRecordScreen.sub(.setData)` | 2 / `7766dbc` | a sub that describes the screen instead of the data on it. **Invisible to members today** — no production call site |
| `Tithe Tabs.dc.html:200` | Tithe can't shield anything without it. | `RedesignHomeScreen.Copy.failureSub` | 3 / `f4dff71` | states the consequence the headline above it has just stated |
| `Tithe Prototype.dc.html:1477` | Tithe watches for it to arrive. | `FulfillScreen.Copy.sub(for: .linked)` | 3 / `f4dff71` | describes a check the member cannot observe. **No capture route draws it** — the `fulfill` debug node hard-codes `.notLinked` |
| `Tithe Commit Flow.dc.html:526` | Finished at 21:22. | `HomeReclaimedScreen.subLine` (the parameter DEFAULT) | 3 / `f4dff71` | **defect D-1, not a copy judgement.** A fixture literal was the default and the flow passed no argument, so a fabricated clock reached live members. The words survive as the mapping's format string (`"Finished at %@."`); only the fabricated value is gone |
| `Tithe Sign In.dc.html:61` | Or use your email | `SignInScreen.Copy.orEmail` | FD-124(a) / `aa9e7ac` | **defect, not a copy judgement (FD-124(a)).** The divider introduced a form with no working control behind it |
| `Tithe Sign In.dc.html:62` | Email | `SignInScreen.Copy.emailPlaceholder` | FD-124(a) / `aa9e7ac` | same defect — there is no email authentication in the app |
| `Tithe Sign In.dc.html:64` | Password | `SignInScreen.Copy.passwordPlaceholder` | FD-124(a) / `aa9e7ac` | same defect |
| `Tithe Sign In.dc.html:65` | Show password | `SignInScreen` (VoiceOver label on the reveal button) | FD-124(a) / `aa9e7ac` | same defect — the reveal control it labelled is gone with the password field |
| `Tithe Sign In.dc.html:114` | Create account | `SignInScreen.Copy.createAccountCTA` | FD-124(a) / `aa9e7ac` | **BLOCKS SUBMISSION (FD-124, controller finding (a)).** `primaryPanelCTA` was `Button(action: {})` — the app's first interactive screen for App Review offered a CTA that did nothing |
| `Tithe Sign In.dc.html:109` | Sign in | `SignInScreen.Copy.signInCTA` | FD-124(a) / `aa9e7ac` | same defect, the "Sign in" state's copy of the dead primary CTA |

**2026-09-19, FD-124(a), founder verbatim "FD-124 a yes":** unlike every other row in this table,
these six are not a copy judgement — the founder ruled on a BLOCKING DEFECT (a button and two
fields that did nothing, App Review's first interactive screen) and the fix happened to be a cut.
`Copy.createAccount`/`Copy.signIn` (the kicker), `Copy.createWithApple`/`Copy.continueWithApple`,
and `Copy.back` are untouched — the panel still draws its kicker, the working Apple control, and
Back. See `Tithe/Screens/Redesign/SignInScreen.swift`'s own FD-124(a) header note for the full
trace and `.planning/redesign/signin-apple-only/REPORT.md` for the before/after captures.

### 1b · Truncated — the app keeps clause 1 and drops the rest

No word was minted; each surviving clause is byte-verbatim with its own terminal stop (Ruling P-1).

| prototype node | the node's string | the app's string | task / commit |
|---|---|---|---|
| `Tithe Habits.dc.html:314` | 22 habits, written small on purpose. | **22 habits.** | 1 / `b5b5439` |
| `Tithe Habits.dc.html:254` | Small enough to do today. Worded however you'd say it. | **Small enough to do today.** | 1 / `b5b5439` |

### 1c · Reused — the app names an already-final string from somewhere else

| prototype node | the node's string | the app's string | task / commit |
|---|---|---|---|
| `Tithe Tabs.dc.html:138` | Complete the transfer you set. | **Reclaiming starts again once you move it.** — the second clause of `CopyBank.Obligation.refusalNotice` (`CopyBank.swift:1873`), named by the screen rather than re-typed | 3 / `f4dff71` |

Under Ruling R-C13 this mints no word and says on the obligation card the fact the card omitted.
**The placement is a separate question from the words**, and it has its own register row
(`final (placement proposed 2026-09-16)`) so the founder can veto where the clause appears without
re-litigating what it says.

### 1d · The survivors of a cut control — same string, changed meaning

Not divergences of text, but of what the text now IS. Three Clarity controls are now one-option
controls: `Copy.subTabs == ["The record"]`, `Copy.scopes == ["All time"]`, `Copy.lenses == ["Time"]`.
Each identity is pinned so it cannot drift into "whatever is left in the array"
(`OtherTabsPinTests.swift:476`, `:498-500`). Ruling R-C9 took Schedule's equivalent control away
entirely rather than leave it looking like an empty field; **the same argument has not been applied
to Clarity's three, and that is an open inconsistency the founder should see rather than inherit.**

---

## 2 · The same governance gap, seen from the other end

Two strings this plan did **not** cut belong here, because they are the identical failure with the
sign reversed: the founder has ALREADY ruled, and the ruling has no route into the prototype, so
the lane faithfully reproduces a string the founder rejected. Under (a) these are the first two
corrections. Under (b) they are simply register work that can finally be done.

> **DATED UPDATE, 2026-09-16.** The first of the two (§2a, the Health footnote) is **corrected in
> Swift** under an explicit founder instruction; the prototype node is still stale. The second
> (§2b, the notifications register) is **untouched and still open** — the instruction named the
> health screens and this lane did not widen it.

### 2a · The Health footnote (defect D-5, ruling D8) — **CORRECTED IN SWIFT 2026-09-16; the prototype is still stale**

> **CLOSED 2026-09-16.** The founder settled it, verbatim: *"correct the copy on the health
> screens directly."* The correction landed in Swift under
> `.planning/plans/2026-09-16-health-disclosure-correction.md`. This section is kept, not
> deleted: the divergence did not disappear, it **reversed** — the app is now right and the
> prototype node is wrong, so `permissionsHealth` is a node where ground truth is no longer the
> authority. That is the same governance question §3 puts to the founder, now with a second
> instance.

| where | what |
|---|---|
| former shipping string | "Tithe reads step count and active minutes. Nothing else." (register row now `superseded 2026-09-16`) |
| shipping string since 2026-09-16 | **"Tithe reads steps, active minutes, calories, and workouts. Only what verifies your goal. Nothing else."** — filed **P-37**, `proposed` |
| site | `PermissionsScreen.swift:841`, `Copy.step3Footnote` |
| what the code actually reads | **four** types — `activeEnergyBurned`, `stepCount`, `appleExerciseTime`, `workoutType` (`HealthKitService.swift:169-174`, the one set handed to `requestAuthorization(toShare:read:)` at `:245`) |
| the ruling | **D8**: the old sentence is "a legal-adjacent OVERCLAIM" and must ship code-true as "Tithe reads steps, active minutes, calories, and workouts — only what verifies your goal. Nothing else." |
| the one departure | D8's text carries an **em dash**, banned in UI copy by `CLAUDE.md:104`. Every word is kept; the dash became a full stop. That is why P-37 is `proposed` and not `final`: the founder ruled the words, not the punctuation. If the dash is wanted, the law changes, not the string |
| what stops it drifting again | `OnboardingFinalScreensPinTests.testHealthFootnoteNamesEveryTypeTheServiceRequests` derives the metric list from `HealthKitService.readTypes`' own declaration and asserts the footnote names each one. A fifth type in the service turns the sentence red instead of silently false |
| what is still open | the **prototype node still renders the overclaim** (`Tithe Permissions.dc.html:169`). It is a source correction nobody has made, and until it is made, `reference/permissionsHealth.png` is a picture of a sentence the app has deliberately stopped saying |

"Nothing else" is the clause that made this a disclosure rather than a summary. It was the most
serious thing the copy test found, and it was **not a copy-test finding at all** — it was a ruling
with nowhere to land. It now has somewhere: Swift, by founder instruction, for the health screens
only.

**One layout consequence, recorded because it was nearly shipped.** The corrected sentence is one
line longer, and the step's content column was exactly filled, so the first capture after the
correction rendered it **truncated** — "Tithe reads steps, active minutes, calories, and
workout…" — a disclosure with its disclosure clipped off, which is worse than the overclaim it
replaced. Fixed in the same commit: the footnote `Text` takes `fixedSize` so it wraps instead of
compressing, and `health`'s 20pt bottom-block drop is reduced by the one `subtitleSmall` line box
the footnote gained (derived from the type role, not measured), so the primary button stays on the
718pt anchor. `permissions`, `permissionsNotifications`, `permissionsDone` and `permissionsDenied`
re-captured at **1.93% / 3.23% / 2.16% / 2.18%** — identical to their recorded baselines, so no
other step moved. `permissionsHealth` moves **2.79% → 2.98%**, still the parked residual ruling Q7
already covers, and the delta is the reference's own stale sentence, not a layout defect.

### 2b · The notifications register (D6/D15) — the superseded register is the one that ships

| where | what |
|---|---|
| shipping strings | `Copy.step2Headline` "The shield arrives when you reach for the feed." · `Copy.step2Sub` "That is all Tithe will ever send you." · `Copy.step2Footnote` "No reminders. No encouragement. No streaks." (`PermissionsScreen.swift:777-781`) |
| the ruling | **D6**, later trimmed by **D15**: the Notifications step ships the *reminders* philosophy register (the props-default copy), **superseding** the STEPS-fallback "no reminders, no streaks" register for this surface |
| why the superseded one ships | `Tithe Permissions.dc.html`'s own import call site passes no `step2*` props, so that file's `STEPS` array FALLBACK wins — and the fallback is the register D6 ruled against. Either D6/D15 never reached this handoff drop, or the drop is stale on this node |

Recorded verbatim from `PermissionsScreen.swift:79-101`, which flags both at the top of the file
and asks that no future edit "fix" the string locally without re-reconciling the prototype source
and re-ruling D6/D8 first. **This file does not fix them. It names them.**

---

## 3 · The visual references, re-baselined

`compare.mjs` reads a reference PNG as the PROTOTYPE's own picture. Once a string is cut in Swift
and not in the prototype, the reference describes a screen the app has deliberately stopped being,
and the gate reports a CORRECT screen as a failure. Eighteen nodes were in that state.

**What was done.** Each affected reference's SCREEN REGION was replaced from the post-cut capture;
the prototype frame, its lip and its corner geometry are byte-untouched. The capture is sampled by
exactly the transform `compare.mjs` applies to a shot (nearest-neighbour to the frame's own
804×1748 at 2 px/pt, then the first 1744 rows), so the same capture now reads **0.00%** against its
new reference by construction. Script:
`scratchpad/lane-tools/rebaseline-references.mjs`. Reference directory:
`scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/_claude_code/reference/`.

> **`_claude_code/reference/` does not exist at the repo root.** The brief cited that path; in this
> checkout the real baseline lives under the design drop in `scratchpad/`, which is
> **gitignored** (`.gitignore:45`). So the re-baseline is a working-tree fact, not a committed one,
> and a fresh clone has no references at all until the drop is restored. That is a pre-existing
> property of the lane, stated here rather than discovered later.

**The prototype's own pictures were preserved, not overwritten away.** Each original is kept at
`_claude_code/reference/_prototype-originals-2026-09-16/<node>.png`, following the
`_shipped-originals` precedent. Option (a) stays open: if the prototype is corrected at source, the
originals are still on disk to diff against.

| node | re-baselined from | gate BEFORE the plan (prototype ref) | gate AFTER the plan, before re-baseline | after re-baseline | the divergence being absorbed |
|---|---|---|---|---|---|
| `clarNormal` | `clarNormal-t2head.png` | 2.03% ✓ | 2.18% ✓ | 0.00% | Days / August / Sessions |
| `schedNormal` | `schedNormal-f1head.png` | 1.49% ✓ | **10.57% ✗** | 0.00% | Day / Month, then the whole segmented control (R-C9) |
| `schedEmpty` | `schedEmpty-f1head.png` | 0.92% ✓ | 1.55% ✓ | 0.00% | the header is shared with `.normal` |
| `commNormal` | `commNormal-t2head.png` | 2.15% ✓ | **19.45% ✗** | 0.00% | the "This week" eyebrow and its rung; everything below rises 25pt |
| `commQuiet` | `commQuiet-t2head.png` | 1.07% ✓ | 2.28% ✓ | 0.00% | same eyebrow |
| `setData` | `setData-f1head.png` | 2.10% ✓ | **2.68% ✗** | 0.00% | the `setData` sub and one `headGap` |
| `homeFailure` | `homeFailure-t3head2.png` | 1.60% ✓ | 2.65% ✓ | 0.00% | `failureSub` and its rung |
| `obOutstanding` | `obOutstanding-t3head2.png` | **5.28% ✗** | **5.38% ✗** | 0.00% | the reused clause — **and a 5.28% failure that PRE-DATES this plan, see the warning below** |
| `habQuizPace` | `habQuizPace-t1head.png` | 0.77% ✓ | **7.83% ✗** | 0.00% | `paceSub` and its rung |
| `habProposal` | `habProposal-t1head.png` | 1.86% ✓ | **3.34% ✗** | 0.00% | `proposalSub` and its rung |
| `habView` | `habView-t1head.png` | 1.40% ✓ | **4.44% ✗** | 0.00% | `habitsSub` and the rung collapse |
| `habNone` | `habNone-t1head.png` | 1.38% ✓ | **4.22% ✗** | 0.00% | same |
| `habAll` | `habAll-t1head.png` | 1.36% ✓ | **4.83% ✗** | 0.00% | same |
| `habViewLight` | `habViewLight-t1head.png` | 1.81% ✓ | **4.90% ✗** | 0.00% | same |
| `habViewBound` | `habViewBound-t1head.png` | 1.48% ✓ | **3.29% ✗** | 0.00% | same, plus the relaxed rung opening 6pt |
| `habAdd` | `habAdd-t1head.png` | 1.98% ✓ | 1.98% ✓ | 0.00% | the cut sub on the backdrop behind the sheet, and `librarySub`'s truncation |
| `habCustom` | `habCustom-t1head.png` | 1.17% ✓ | **6.92% ✗** | 0.00% | `customEyebrow` cut and `customSub` truncated |
| `habBind` | `habBind-t1head.png` | 2.45% ✓ | **13.84% ✗** | 0.00% | `bindFootnote` cut; the flex column then returned ~46pt to rungs it had been compressing |

**Two corrections to the numbers this task was briefed with, stated rather than smoothed over.**

1. **The brief said the gate "would read a CORRECT Community screen at 35.35%".** It reads
   **19.45%**. 35.35% is `commNormal`'s BASE↔HEAD *capture-to-capture* diff from Task 2's report —
   a different measurement from the gate, which compares a capture against the prototype reference
   through the island/corner mask. The same applies to the 16.60% cited for `setData`, which reads
   2.68% at the gate. The conclusion is unchanged and the corrected numbers are still failures.
2. **The brief named seven nodes. Eighteen were stale.** `schedEmpty` was missing from the list
   (the Schedule header is shared by the `.normal` and `.empty` branches), and all ten habits nodes
   Task 1 re-captured were missing from it (`habQuizPace`, `habProposal`, `habView`, `habNone`,
   `habAll`, `habViewLight`, `habViewBound`, `habAdd`, `habCustom`, `habBind`). Re-baselining seven
   of eighteen would have left eight failing nodes for someone else to trip over, so all eighteen
   were done.

> ### WARNING — what a re-baseline forgives, and `obOutstanding` is the proof
>
> Re-baselining a node zeroes **everything** that node was diverging on, not only this plan's cuts.
> `obOutstanding` was failing its gate at **5.28% BEFORE this plan touched it** — a pre-existing
> divergence nobody has attributed — and it now reads 0.00%. That failure has not been fixed; it
> has been absorbed into the baseline. The same is true, in smaller amounts, of the 0.77–2.45%
> every other node was already carrying against its prototype reference.
>
> **`habView.png` is one of the nine SHIPPED CALIBRATION references** (`reference/README.md`,
> "Shipped calibration set" — the Record/list grammar's calibrator). Its prototype picture is now
> in `_prototype-originals-2026-09-16/`, and the calibration set is one node short of being the
> prototype's until the founder rules.
>
> **What the gate means on these eighteen nodes from now on.** It is a REGRESSION gate — does the
> build still look like the build did on 2026-09-16 — not a CONFORMANCE gate against the design.
> On the other ninety nodes it is still conformance. That split is the direct, physical consequence
> of option (b), and it is the strongest argument for (a) that this document can make.

---

## 4 · How to keep this list true

- A string cut or changed in Swift against its node gets a row in §1 **in the same commit**, and
  its register row takes `cut YYYY-MM-DD` — never a deletion.
- A reference re-baselined gets a row in §3 with its source capture and its before/after numbers.
- If the founder picks **(a)**, §1 and §2 become the correction list handed to Bright Studios, and
  §3's `_prototype-originals-2026-09-16/` is what the re-synced drop is checked against.
- If the founder picks **(b)**, D-2's hole is the next thing to close: eight shipped strings have
  no register row at all, so the register cannot be the authority until a pin fails when a redesign
  `Copy` literal has none.

## Founder rulings that diverge from the prototype, 2026-09-19

- **`obLapsed` sub line (P-49).** Prototype (`Tithe Prototype.dc.html:1466`): "It stays open until you move it. Reclaiming cannot start again until it does." App: "It stays open until you move it or confirm on your word. Reclaiming cannot start again until it does." Founder, verbatim: "convert c and b, P-b-1, accept, yes to both defaults". Reason: FD-123(b) gives a lapsed obligation a second way out, so the prototype line became incomplete. The node's reference PNG now differs by this text; captures in `.planning/redesign/p49-lapsed-line/` (simulator iPhone 17, Debug, text 100%, fixture route `obLapsed`).

- **2026-09-19, `paywall` restore control (P-50, FD-29).** Prototype (`paywall` node): draws no restore control. App (`Tithe/Screens/Redesign/PaywallScreen.swift:131`): draws "Restore purchases" as a `TitheQuietTextButton` under the CTA pill, the shipped paywall's own label (`Screen13_Paywall.swift:280`) reproduced verbatim because App Review Guideline 3.1.1 requires a restore control wherever an auto-renewing subscription is sold, and the redesign paywall is now the App Store paywall. Founder, verbatim: "convert kill switch, FD-29 yes" (register §T addendum 12). Landed `c9510da`. The node's reference PNG (`reference/paywall.png`) will differ — the commit's own note records the pill sitting roughly 52pt higher than that reference, since the pill and the new control now share one bottom-anchored `VStack` — and must be re-baselined when the design drop is next re-synced; this is not drift, it is the surface the reference has not caught up to yet.

- **2026-09-19, `paywall` path screen / path chooser draw two paths when `savingsEnabled` is false (kill switch, FD-29).** Prototype: no state for a withdrawn path exists — every path node and the path chooser draw all three (Future, Fitness, Philanthropy). App (`ForkScreen.swift`, `RedesignSetupFlow.swift`, the setup paths step, and the recommendation card via `RedirectRecommendationEngine.swift`): when `config/launch.savingsEnabled` is false, Future is withdrawn and exactly two paths render, Fitness then Philanthropy, preserving path order. Founder, verbatim: "convert kill switch, FD-29 yes". Landed `924fa1b` (compiled and first run at `f157eef`, see `scripts/ship-check-history.md`). No prototype state exists for this and none is being requested — the fixture/reference routes are unaffected because the flag is off there; only the live route under the kill switch shows two paths.

## 2026-09-21 — "Take My Tithe"

The exit fork's confirm label reads "Take My Tithe" in the app; the prototype (`Tithe Shield.dc.html:121`) reads "Take my Tithe". Founder wording, verbatim in register §T addendum 20. Its sibling controls stay in sentence case ("Stay in session", "Keep reclaiming"); recorded, not relitigated. Pin: `SessionLoopPinTests.swift` (dated comment at the assertion).
