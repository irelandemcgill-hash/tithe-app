# Redesign integration — design (approach C, mainline-first)

**Status:** founder chose C on 2026-09-07 (FD-17). This spec is for founder review before a plan is
written. **Basis:** `integration-recon.md` (0c7e14d) — every count and file below is cited there.
**Ship branch:** `ui-ux-audit-polish` (mainline). **Visual branch:** `redesign-2026-09`.
**Embargo:** nothing to TestFlight until every screen reflects the design.

## 1 · Goal

Replace the shipped visual layer with the 99 redesign screens, wired to the shipped engines, with
the old lanes' non-visual work (habits engine + schema, Day-10 engine, Firestore rules + emulator
suite, migration guards, test corpus) landed first on mainline — so the engines the new screens
need exist and are tested on the branch that ships before any screen depends on them.

## 2 · Non-goals

No money-path change without a founder-converted proposal. No schema ENABLE (V5 lands behind
`isBindingSchemaLive`, off). No Firestore rules deploy. No prototype-source edits beyond recorded
rulings. No copy changes (Your Data rows stay as drawn until the founder rules on the claims memo).

## 3 · Order of work

| step | where | what | founder hard stop |
|---|---|---|---|
| C0 | redesign branch | Release-compile cleanup: strip `#if DEBUG` `ScreenFixtures` defaults from the 12 screen files (recon §2.4); explicit inits; `DebugScreenRouter` supplies fixtures. Prove Release builds. | — |
| C1 | mainline | Port 1 — habits engine + schema from `worthy-habits`: `2aa42d6` (`HabitsService`, `SchemaV5`, `TitheMigrationPlan`), `982b25f` (`isBindingSchemaLive` no-op guard), `6d97832` (isolation sweep), `0f78232` (`HabitCategory` copy). No view files. Floor 1321→1345+. | **Schema stays disabled**; enabling V5 is its own hard stop later |
| C2 | mainline | Port 2 — backend from `tabs-surfaces`: `9d262d5` + `0b94355` (`firestore.rules`, `firestore-rules-tests/`, `SharedMoment.swift`, `CommunityFeedService`). `MIN_BACKEND_TESTS` 99→104. Emulator suite green locally. | **Rules deploy** is a separate founder item |
| C3 | mainline | Port 3 — Day-10 split: land the engine half of `9e47053` (`FitnessDebt.swift`, `FitnessStandingKind.alert`, four test files); stage the `SessionService.swift` + `FitnessExitDecisionView.swift` hunks as a written money-path proposal. Also the remaining non-visual commits from `onboarding-redesign` (`OnboardingState`, `StartingScheduleBuilder` — recon §6 says content not yet read; read before porting). | **Money-path proposal** → founder converts |
| C4 | redesign branch | Merge updated mainline INTO `redesign-2026-09` (known conflicts: `ship-check.sh`, `project.pbxproj`, `TitheApp.swift`, `HabitsView.swift`). Full suite; all 99 diffs re-run (expect 0 change). | — |
| C5 | redesign branch | Wiring, section by section, behind `REDESIGN_ENABLED` build setting (Release OFF until C7): each section gets a mapping layer (recon §2.2: shipped model → redesign view props, formatter in between; §2.1 pure mirrors switch case-for-case), its route point(s) from recon §4.4, and DEBUG seeding so the diff loop still captures each wired node from seeded state, not fixtures. Order: Cold start → Onboarding → Branches → Convergence → Home → Session loop → Obligation → Other tabs → Worthy Habits → Settings. Shipped views stay compiled; the four-cover ceiling (`TitheApp.swift:589-607`) is respected by switching covers, never adding parallel ones. | **Home** and **Session loop** wired = review packets (state machine; money gate wiring is read-only display of shipped state) |
| C6 | redesign branch | Device QA on hardware: full flows, Dynamic Type XL/AX5, VoiceOver (FD-18 option 1), Reduce Motion/Transparency, cold start, kill-during-session, stale session resolve-before-first-paint. | — |
| C7 | redesign branch → mainline | Removal commit: delete shipped views + their ~330 view-coupled pins in the same commit that promotes the redesign pins; flip `REDESIGN_ENABLED` default; merge to mainline (or fast-forward). | **Merge to the ship branch**; then **TestFlight** (embargo lifts only when every screen reflects the design — coverage matrix = 99/99 wired) |

## 4 · Verification standard (every step)

- Existing loop: reference PNG diff per wired node from SEEDED state (FD-11 + FD-16 tiers; masks +
  per-reference crop); band attribution >1.0%; side-by-sides filed.
- Floors exact per commit (`MIN_IOS_TESTS`, `MIN_BACKEND_TESTS`), counts via `xcresulttool`,
  mutants per pin with disjoint detectors, executed-count read every run.
- One writer per branch; reports and ledger tracked in `.planning/redesign/`; foreground builds only.
- Section reports; whole-branch review before C7; scoped re-review after fixes.

## 5 · Risks and how they are held

| risk | hold |
|---|---|
| Money-path hunks entangled with visuals | split at C3, proposals only; C5 displays shipped state, never mutates it |
| Schema V5 enable | never in this spec; separate ruling |
| Four-cover ceiling | switch, don't add; pin the cover count |
| 330 view-coupled tests | stay green through C1–C6; rewritten only in C7 |
| Redesign branch absorbs moving mainline | one merge (C4); conflicts known |
| Fixture defaults break Release | C0 first |
| Embargo | C7's TestFlight gate = coverage matrix 99/99 wired |

## 6 · Open items the plan must carry (not settle)

Your Data claims (memo; founder + engineering); privacy manifest vs "on device"; Export CTA has
no implementation; `schedPerm` takeover vs shipped banner (design vs shipped); `AppSelection`
`Set<String>` vs FamilyControls tokens (design answer needed); Tabs:788 aria-label "Calendar" vs
"Schedule" (prototype source); final photography (slot names filed); FD-12, FD-13, FD-6 open.
