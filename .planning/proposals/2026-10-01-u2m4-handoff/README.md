# Her U2 / M4 handoff, built (branch `staged/u2m4-handoff`)

Built from her handoff of 2026-10-01 (`HER-HANDOFF.md`, verbatim; register section T addendum 56, her rulings addendum 57). Nothing lands before her word. Pictures were taken at `8b0a68f7`, the last code commit; the README, script, sheet and captures come after it.

Ship check: PASS at `8d82465d` (2026-10-02): iOS 3024 executed / 4 skipped / 0 failed; backend 153/153; Release build. Floor 3004 → 3024 with its history entry. Flag sites 32; no gated file; `MoneyPathDigestPinTests` unchanged.

TitheTests at the head, run once in full: `Executed 3024 tests, with 4 tests skipped and 0 failures (0 unexpected) in 53.686 (54.417) seconds`. `#if REDESIGN_ENABLED` sites: 32. No gated file changed (`git diff f63f5cb2..HEAD` on the gated list is empty).

## What changed

- **U2, Shield paused** (`ShieldScreen`): her frame. No eyebrow; "1h 27m" at 96 over "paused" (P-173); line 1 is P-150 with the count ("so the 14 apps are open.") or P-172 for no count, and for one app until P-175 is released; the instruction; "If you end now, nothing moves." (P-174); the pill reads "Open Settings" (P-180 held); "End now". VoiceOver lands on the time group.
- **E7, Earn back** (`EarnBackScreen`): three frames. Counting is the board's E7. Reading (a restore before its first Health read) is "Reading your steps." (P-176) in the hero's place, with P-137 and the carry link kept. No goal is "Nothing is lost." / "It just can't be shown yet." / P-163 / the end time (P-182, PROPOSED) / the settings action. Two ticks (60 s) with no read fall through to the no-goal frame; a late read brings the figure back (R-E7-1). Every frame focuses its lead when the cover opens, and when the frame changes.
- **E8c, restored past the end** (`ConsequenceCarriedScreen`): the delivered figure at 96 over "of 8,000 steps delivered", a 6pt cream 45% bar on cream 15%, "The time passed." / "It stays on the record." / "Your apps are open." (P-177), "Done".
- **This round (fix round 3)**, one commit each: the 60 s timeout frame draws P-137 when a goal is on record, P-182 only when none is; E7's lead focused on appear for every frame; one all-goals-met until-line (header and focus by `figure == nil`); Home reads the sole-app selection only when the naming switch is on; `unreadableLine` no longer indexes `[1]`; `eyebrowFocused` renamed `leadFocused`; stale comments and citations corrected.
- **Found in the iPhone SE capture and fixed (not on the list):** on the SE the timeout frame's "Open Settings" fell below the fold (P-137 wraps to two lines and the carry link is there too). E7's photograph now gives way on a short phone, as S5's does (`EarnBackScreen.Metrics.photoHeight(forScreenHeight:)`, 400 on the iPhone 17, 317 on the SE). The iPhone 17 captures are byte-identical before and after. New pin `test_e7PhotoGivesWayOnShortPhones`, mutant `e7-photo-fixed`.

Pictures: `final/app/` (18 PNGs: iPhone 17 and iPhone SE, text size 100%, dark, 9:41), `final/sheets/u2m4-handoff-pictures.pdf` (7 pages, her written line on each page), `final/capture.sh`, `final/manifest.tsv`, `final/sheets.py`. The SE simulator draws "Carrier" and "9:41 AM" in its status bar; that is the device's own bar with the time overridden.

## For her word

**The five places her doc asks for something the platform or the money rules do not allow (R-H1 to R-H5).** Each is a recommendation; each is hers to change.

- **R-H1, the U2 button (P-180).** Kept "Open Settings" (`UIApplication.openSettingsURLString`). `App-Prefs:root=SCREEN_TIME` is not a public scheme (App Review Guideline 2.5.1, asserted, not re-fetched), and the public link opens Tithe's own page, not Screen Time, so "Open Screen Time settings" would promise a page it does not open. P-180 is held.
- **R-H2, "so Instagram is open." (P-175).** Built as a spike behind `ShieldScreen.namesTheOneApp = false`; one app reads P-172 meanwhile. The name can only be drawn by the system's `Label(applicationToken)`; tokens cannot be made on the simulator, so the go/no-go is on her phone (G1 to G4, below).
- **R-H3, "Open Health settings" (P-181).** Shown on every no-goal frame, because HealthKit hides read denial and the app cannot tell permission from a transient failure. The label is "Open Settings" until her phone shows Health on Tithe's own page (`EarnBackScreen.Copy.tithePageListsHealth`).
  - **Correction 2026-10-02 (final re-review).** "Reading your steps." clears on an *attempted* Health read, not a successful one. HealthKit reports a denied read as 0, and the resume floors it at the earlier baseline. So a member who denied Health permission sees the counting frame, not the no-goal frame, and never reaches this settings action there. In practice the no-goal frame (with its action) shows only on a read that hangs for 60 s, or with no goal on record. That weakens R-H3's premise. The related gated proposal C-4 (floor the resumed read at the last saved progress too) is hers to convert.
- **R-H4, "Apps stay shielded until 5:30 PM." (P-182).** PROPOSED (below).
- **R-H5, B4 Philanthropy "I already gave it" (P-179).** Not built. It needs `ObligationPolicy.attest` to accept a gift inside its window (today only after: `ObligationPolicy.swift:176-177`), a gated money-path change. Her ruling to confirm: "self-settle on Philanthropy. If struck, delete the quiet action." Flag: retiring "Confirm on my word" also removes the only way after the window to close a gift whose Every.org return never fired.

**The smaller R-items.** R-E7-1: a read that arrives after the fall-through brings the counting frame back. R-E7-2: the two ticks count from when the wait is on screen and start again when the app returns to the front, only if the frame as left was still reading. R-E8c-1: a compound goal draws the first goal still short as the hero and each further goal as a line ("10 of 30 min delivered") over its own bar (derived; the single goal is exactly her frame). R-E8c-2: her three E8c lines draw at 75% (her text names no ink). R-U2-5: with no eyebrow, U2's time group is the header and VoiceOver's landing. Open items O-1 to O-6 are in the plan, section 5.

**Controller rulings, hers to reverse.**
1. The 60 s timeout frame (no goal readable *because Health did not answer*, with a goal on record) draws the carry link. A goal on record has a real gap, and carrying forward is the way out; her "no readable gap to carry" holds only when no goal is on record. With no goal on record there is no carry link, as she wrote.
2. The same frame draws P-137 ("Apps stay shielded until 8,000 steps, or until 5:30 PM.") in place of P-182. It names the goal as well as the end, and the goal still releases the apps. This differs from her text. P-182 draws only with no goal on record (page 4 of the sheet shows both).

**P-182 is PROPOSED.** "Apps stay shielded until %@." is the agent's time-only form of P-137, drawn only on the no-goal frame with no goal on record. If she strikes it, the mount passes `endTimeLine: nil` (one line, `RedesignExitChain.swift`) and the frame draws nothing there. It is marked PROPOSED on the sheet and in every comment that names it (a pin sweeps for this).

**Held strings and what unlocks each.**
- **P-175** "Screen Time access was turned off, so Instagram is open.": her phone passes G1, G2 and G4 (G3 yes or acceptable to her); then one commit sets `namesTheOneApp = true` with her words quoted.
- **P-180** "Open Screen Time settings": a public link to Screen Time (none exists), or her ruling to accept the non-public one against R-H1.
- **P-181** "Open Health settings": her phone shows that Tithe's own page in Settings lists Health; then one commit sets `tithePageListsHealth = true`.

**The spike's checks on her phone (R-H2, G1 to G4).** Turn on the DEBUG aid `-titheSeedInlineAppName` (or build with the switch on) with one app shielded and U2 showing:
- G1: the app's name draws in the line's type (Neue Haas Roman 17 at 75% cream), not the system font.
- G2: with Tithe's Screen Time access turned OFF (Settings, Screen Time, Apps with Screen Time Access), the name still draws. This is the state U2 exists for.
- G3: VoiceOver reads the whole sentence with the name.
- G4: at 100% text the sentence wraps like text, with no clipped name.
Also owed on her phone: does Tithe's page in Settings show anything Screen Time related (R-H1)? Does it list Health (R-H3)?

**Is "Reading your steps." true for a non-steps goal? No, it is not.** A restored earn back can carry a primary goal other than steps under the single-unit model (OB-2): minutes, calories or a workout.
- `FitnessGoalType` has four cases: steps, activeCalories, exerciseMinutes, specificWorkout (`Tithe/Models/ConsequenceRecord.swift:20-25`).
- Onboarding's fitness rail is a single-select over all four ("steps / calories / minutes / workouts", `Tithe/Screens/Screen11_FitnessConfig.swift:15-17`), and its one write path stores the chosen unit as the primary type (`OnboardingStore.saveSingleUnitFitnessGoal(type:target:)`, `OnboardingStore.swift:325-333`, `savePrimaryGoalType` at :273).
- Onboarding writes `fitnessPrimaryType` (`OnboardingStore.swift:274`); `CompoundFitnessGoal` reads it (`ConsequenceRecord.swift:85`) and persists `primary.type` to `fitnessGoalType` (`:122`); E7 reads `fitnessGoalType` (`RedesignExitChain.swift:217`), so a non-steps primary reaches E7 (corrected 2026-10-02) and the reading frame is chosen by `earnBackFrame` (`RedesignSessionLoopMapping.swift:527`) from goal and first-read only, not from the unit. The words are unconditional (`ConsequenceScreens.swift:423`, `:530`).
So a member whose goal is exercise minutes sees "Reading your steps." while the app reads minutes. The words are hers (P-176, FINAL) and are unchanged. Her options: a unit-aware form (new words), or "Reading Health." style neutral words for non-steps goals, or leave it (steps is the default and the launch goal). The same unit logic already exists in the counting frame ("min to go").

**T6 (B4 Philanthropy) is deferred** until Philanthropy turns on (addendum 55: "coming soon" at launch). No B4 file is touched on this branch.

**The board PNGs are older than her text.** `session/E7 Earn back.png`, `session/E8c Passed.png` and `universal/U2 Active Screen Time revoked.png` pre-date her handoff, and her source board `U2 M4 Workbench.dc.html` is not on disk. The sheet shows the board for the frame only (U2's still reads "SHIELD PAUSED", "1:27", "left to reclaim"; those are retired by her text) and puts her written line on each page.

## Not verified (owed on a phone)

- **VoiceOver**: the landing on U2's time group, the focus lead on E7's three frames (and the all-goals-met until-line), the focus on appear, E8c's hero as header, "Reading your steps." spoken by focus alone. Pinned in source and by the helpers; not heard.
- **The scene-phase sequence**: the wait restarting on `.active` only while E7 is still reading, the held resume in the background. Pinned as a pure step; not driven through a real background/foreground.
- **The restore itself** (M4: iOS ends the app during earn back, the next launch resumes it) and the 60 s timeout on a real clock: the pictures are fixture routes through the live mapping, not a real restore.
- **The spike (G1 to G4)** and the two Settings-page questions, above.
- Dynamic Type above 100% on the SE and Reduce Motion were not captured; the frames cross-fade under Reduce Motion by pin.
