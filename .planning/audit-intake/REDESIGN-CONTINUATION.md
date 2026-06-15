# Redesign continuation — outdated-screen sweep + build 6

**Branch:** `ui-ux-audit-polish` · **Build live on TestFlight:** v2.0 (4); **archived, awaiting upload:** v2.0 (5, validation build). Next cut = **build 6** (the clean, no-cliff walkthrough) after this sweep.

**Design language:** "Dev Handoff Part 1" heritage-luxury editorial (Helvetica Neue Black display via bundled **Archivo Black**, Helvetica Neue body, mist/blue/blueDeep/cream temperature arc, **oxblood = the single accent / money**, no dark mode, no shadows except `Elevation.floatingControl`, no springs). Tokens VERIFIED identical to the mockups' `T` palette.

## The kit (already built — compose from these)
- `Tithe/Design/AppDesignSystem.swift` — `AppColor`, `AppFont` (+ `.Track`), `Space`, `Radius`, `Elevation`. (`Color(hex:)` lives in `Theme.swift` — reuse, don't re-declare.)
- `Tithe/Components/AppControls.swift` — `PressOpacityStyle`, `AppText` (eyebrow/displayHero/displayTitle/displaySection), `SolidPill`, `GhostPill`, `QuietAction`, `PageHeader`, `FieldRow`, `EmptyState`, `NoteBlock`, `DestinationCard`, `AppSurface`.
- `Tithe/Components/TemperatureWash.swift` — `TempPhase` + `.temperatureWash()`, `CommitmentCover` (espresso ground), `BreathingWash` (session cover).
- `AuditMistGround` (in `AuditFlowView.swift`) — the mist instrument ground used by every setup screen.

## Conversion recipe (per screen)
1. Read the current screen; **preserve ALL logic** (auth, Plaid/Dwolla, Family Controls, HealthKit, StoreKit, persistence, accessibility, Reduce Motion). Reskin visuals only.
2. Ground: `AuditMistGround()` for setup/mist screens; `CommitmentCover()` for espresso commitment covers; photo backdrop + `BreathingWash`/scrims for core-loop covers.
3. Self-chrome: add a back chevron (`Image(systemName:"chevron.left")` → `state.goBack()`), and **move the screen out of `usesSuedeChrome` into `usesAppChrome`** in `OnboardingState.swift` (the container skips its overlay for `usesAppChrome`).
4. Type via `AppText.displayTitle` etc.; CTAs = `SolidPill`/`GhostPill`/`QuietAction`; transparency rows = `NoteBlock`; form fields = `FieldRow`.
5. Copy: LOCKED v2 doc / R2-tightened wins over mockup copy; net-new mockup copy (NoteBlocks etc.) → flag for CMO in the commit.
6. `xcodebuild build … iPhone 17 Pro` green → commit per cluster → push.

## Remaining screens → source mockup module (in `.planning/audit-intake/mockups/`)
> NOTE: each module exists twice (two HTML exports, `_<uuid>` suffixes) — near-identical; read either.

| Screen | File | Module | Caution |
|---|---|---|---|
| **KYC / Verify identity (09a)** | `Screen9A_KYCCollection.swift` | `tithe-act-3-per-path-money-goal-setup` | ⚠️ SSN/Dwolla. `FieldRow`s; SSN `.privacySensitive()`; `TitheConsentRow(onSuede:)`; errors → `AppColor.oxblood`. Preserve ALL KYC/Dwolla logic + consent records. |
| **Link & authorize (09b)** | `Screen9B_LinkAccounts.swift` | same | ⚠️ Plaid + Dwolla, 4 link states (choice/loading/verify/linked). Destination choice → radio; ACH consent row; preserve funding-source recreation logic. Biggest file — verify each state. |
| **Connect Health (10)** | `Screen10_HealthKitPriming.swift` | same | Moment screen + `NoteBlock`. Preserve HealthKitService read-only auth. |
| **Fitness goals (10b)** | `Screen11_FitnessConfig.swift` | same | List screen; metric/threshold pills; preserve steps/calories benchmark persistence. |
| **Paywall (+2)** | `Screen13_Paywall.swift` | `tithe-act-3-the-close` | ⚠️ StoreKit 2. Reskin layout only; CMO copy verbatim; preserve all PurchaseOutcome logic + entry refresh (task #76). |
| **Starting schedule (+3)** | `Schedules/StartingScheduleFlowView.swift` | `tithe-act-3-the-close` | Dual-context (`onSuede`/`onDark`) — only reskin the onboarding (onSuede) branch; Settings branch stays adaptive. |
| **World / Session / Moved** | core-loop views | `tithe-three-states-as-editorial-image-le` | Net-new image-led covers. `temperatureWash` (blue→blueDeep→cream), `BreathingWash` on the held session. Photography placeholders (F6). |
| **Exit warning / Exit confirm / Receipt** | core-loop money moment | `tithe-the-money-moment-core-loop-exit-13` | ⚠️ Exit Confirm = the money moment (numeralHero oxblood `$5.00`, transparency settlement line). Glass nav-pill on Exit Warning. Preserve session/consequence logic. |

## After the sweep
1. Bump `CURRENT_PROJECT_VERSION` 5 → 6 (`sed` all occurrences), commit.
2. Archive Release (`generic/platform=iOS`, `-allowProvisioningUpdates`), verify CFBundleVersion=6 + Archivo bundled, stage in `~/Library/Developer/Xcode/Archives/<today>/` — founder uploads to TestFlight.

## Still deferred (separate, money-careful step — NOT part of this sweep)
**The flow-rewire:** route audit `resolvedPath` → `selectedMethod`; persist audit schedule + declared apps; retire Choose-path (05) + Starting-schedule; re-sequence so the audit is the spine; seed FamilyActivityPicker from Q5. Skip-safe so the money flow is never pathless. Audit decisions recorded: 05.5 reveal KEPT (post-resolution); Set-your-Tithe KEPT for money paths; Q5 = intent + system picker enforces.
