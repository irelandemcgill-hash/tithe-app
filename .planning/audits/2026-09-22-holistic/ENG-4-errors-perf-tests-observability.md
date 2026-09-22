# ENG-4 — Error handling, performance, accessibility (component level), testing, observability; plus G / H / I for the whole review

> **Controller's check, 2026-09-22.** Agent report, saved unchanged. Re-opened in code: F-1 CONFIRMED (`LinkAccountsLiveBridge.swift:232-240` calls `bankService.recordLinkedAccount(account)` in live mode BEFORE the exchange that `LinkAccountsHandoff.linkSource` awaits; `recordLinkedAccount` (`BankConnectionService.swift:147-152`) saves to the Keychain store unconditionally; nothing in the failure path found that clears it). F-2 CONFIRMED (`ConsequenceStore.append` returns silently on an unreadable blob, `:46-58`; `ConsequenceService.swift:145-149, 202-206` draw `.confirmed(.owed)` regardless). F-6 CONFIRMED (`HomeView.activeAppCount`, `:1417-1421`, decodes `BlockedApps.persistedSelection` on each body pass). The suite arithmetic (share of pins) is the agent's estimate, not measured. All in gated files except F-6: proposals.


**Reviewer slice:** REVIEW 12, 13, 14, 17, 18 of `PROMPT-ENG.md`, plus sections G (technical debt),
H (test plan) and I (remediation sequence) for the review as a whole.
**Tree read:** `/Users/irelandmcgill/Tithe-lane`, branch `redesign-2026-09`, HEAD `3eb8323e`
(`git log -1`), `REDESIGN_ENABLED` on in Release (`TITHE.md:47-51`). Read-only: no build, no test
run, no simulator, no git mutation, no `.env`.
**Verification labels, per `.planning/ENGINEERING-METHOD.md` §5:** every claim below is
*verified-in-code* (a `file:line` I opened) unless marked *asserted-by-others* (a prior audit's
reading, cited) or *Needs Verification* (a device, a profile, or a run would settle it).
**Already recorded, cited not re-found:** `.planning/audits/2026-09-20-silent-failure-hunt.md`
("hunt #N"; items 1-UI, 6, 7, 9, 11, 13, 16, 17, 18, 20, 21, 22, 23 are landed per
`.planning/plans/2026-09-20-pre-release-fixes.md` and `STATUS.md` 2026-09-20 "LATEST"; items 2, 3,
4, 5(b), 8, 12, 14, 19, 24, 25, 26 and the policy half of 1 are **still open in code as of this
HEAD**, re-verified below), `.planning/audits/2026-09-21-launch-bar/performance-audit.md`
("perf #N"), `.planning/audits/2026-09-21-launch-bar/accessibility-audit.md` ("a11y C-N/H-N/M-N";
C-1, C-2, H-1, H-2, M-1 landed in the VoiceOver wave `1aad99da..1daec5a8`).

---

## A. Executive assessment (this slice)

1. **The error-handling posture is unusually honest for an app this age, and the residual gaps are
   the ones already staged as founder proposals.** The chokepoints refuse loudly (`SessionService.
   startSession` returns `false` with a logged reason at `:308`, `:330`, `:359`; `EarlyExitLookup`
   throws rather than guesses, `TitheApp.swift:1417-1425`; the data-container ladder degrades in
   five rungs, `ModelContainerLoader.swift:114-183`). What remains is a short list of "success
   drawn before success" sites, all in digest-pinned files: a consequence record write that can
   drop silently while the receipt draws (hunt #25, `ConsequenceStore.swift:53-58`), a Health
   query error that reads as zero (hunt #8, `HealthKitService.swift:527-531`), and one new one
   below — a bank link that is **persisted as linked before the server exchange succeeds**
   (F-1), which on relaunch skips the link step for good.

2. **`try?` is used 104 times in shipping targets and one pattern accounts for 23 of them: a
   `FamilyActivitySelection` blob that fails to decode reads as "no apps".** In the extension
   that reads means "run the block unshielded" (hunt #14, still open); in the app it means
   "adopt nothing", "count nil", or "start refused". The refusals are correct; the invisibility is
   the problem — none of those 23 sites logs, and no test corrupts the blob on purpose (F-3).

3. **Performance during an active commitment is dominated by one design choice already
   recorded (perf #2): a 1 Hz `@Published` tick invalidates a ~2,000-line Home body.** New here:
   that body path also decodes the token blob from the App Group and reads the onboarding
   flag **every second** (`HomeView.swift:1417-1421` → `BlockedApps.swift:101-110`, reached from
   `:269` and `:1184`), so the tick is not just a diff — it is disk + JSON per second (F-6). The
   Live Activity is native and costs nothing (perf, "areas checked").

4. **Component accessibility after the VoiceOver wave is good on the hard parts (the swipe deck is
   adjustable, hold controls have actions, decorative ticks are hidden) and silent on the easy
   one: not one heading trait exists in the Release UI.** `grep -rn isHeader Tithe/Screens/Redesign
   Tithe/Components/Redesign` returns zero (18 sites exist, all in pre-redesign screens). A
   VoiceOver member cannot use the headings rotor on any shipped screen (F-8).

5. **The test suite is large (2,753 executed) and structurally lopsided.** 1,201 tests live in the
   73 files that read source text (`RedesignSourceScan.sourceFile` or a local
   `String(contentsOf:)`), and 989 of those are in files that are *purely* pins. A pin proves a
   token is present in a file; it does not prove a behaviour, and it fails on refactors that
   preserve behaviour. The four `XCTSkip`s are the **only** StoreKit purchase tests
   (`SubscriptionServiceTests.swift:140-192`) — zero purchase, renewal, restore or entitlement
   paths execute. Health verification runs against mock data in every test (`HealthKitService.
   swift:369-372`, `#if DEBUG` returns `loadMockData()`); the real `HKStatisticsQuery` path has
   never run under test. No test opens a real on-disk pre-upgrade SwiftData store (F-11).

6. **The ship gate does not run the Firestore rules suite.** `scripts/ship-check.sh` runs iOS
   (`:85`, floor 2753), `backend/functions` (`:86`, floor 153) and a Release build; the 54 rules
   tests in `backend/firestore-rules-tests/` (which cover the one client-writable collection the
   money path depends on) are run by hand only (F-12).

7. **Observability answers "did it crash" and "how many fired", and nothing else.** Remote signals
   are: Crashlytics crashes with `setUserID` (`AuthService.swift:62`), one non-fatal class
   (`ModelContainerLoader.swift:332-339`), flat telemetry counters on the user doc
   (`ConsequenceTelemetry`), session `start`/`end` events with no session id
   (`CommunityService.swift:350-364`), and unstructured `console.*` lines in Cloud Functions with
   no correlation id (`backend/functions/index.js`, 50 sites, zero structured). The three
   extensions log **nothing** (no `Logger` in `DeviceActivityMonitorExtension/`, `ShieldConfig
   Extension/`, `ShieldActionExtension/`). None of the brief's four questions can be answered from
   the backend today (REVIEW 18 below).

8. **Two `try!`s and four `fatalError`s exist; all six are defensible.** `IntentionStore.swift:68`
   and `ScheduledOccurrenceStore.swift:65` encode struct graphs with no floating-point field (the
   comment at `:61-67` says exactly when the invariant breaks); `AppGroup.swift:20,30` trap on a
   missing entitlement (a build error, not a runtime state); `ModelContainerLoader.swift:179` traps
   only after an in-memory store also fails. Not findings.

---

## C. Critical findings

Severity per the brief's D. Nothing below is P0 in this slice; the P0 candidates (money and
Screen Time) belong to the other reviewers and are listed under "Handed to another slice".

### F-1 · P1 · Bank link persisted as linked before the server exchange succeeds; relaunch skips the link step

- **SEVERITY:** P1
- **AREA:** Error handling / success-before-success (money-adjacent, gated files)
- **FILE(S):** `Tithe/Screens/Redesign/Integration/LinkAccountsLiveBridge.swift:237`,
  `Tithe/Services/BankConnectionService.swift:147-152, 210-212, 309-317`,
  `Tithe/Screens/Redesign/Integration/LinkAccountsHandoff.swift:47-53`,
  `Tithe/OnboardingState.swift:319`,
  `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift:298`,
  `Tithe/Screens/Redesign/Integration/RedesignLinkFlowModel.swift:190-194`
- **CODE-SYMBOL:** `LinkAccountsLiveBridge.exchange(purpose: .source …)`,
  `BankConnectionService.recordLinkedAccount`, `LinkAccountsHandoff.linkSource`,
  `RedesignLinkFlowModel.initialStep`
- **ISSUE (verified-in-code):** In live mode the source branch calls
  `bankService.recordLinkedAccount(account)` (`LinkAccountsLiveBridge.swift:237`), which writes the
  account to `LinkedAccountStore` (`store.save(account)`, `BankConnectionService.swift:148`) and
  sets `linkState = .success` — **before** `LinkAccountsHandoff.linkSource` runs the
  `exchangePublicToken` callable (`:49`). When the exchange throws, the catch sets
  `linkState = .error` and returns `false` (`BankConnectionService.swift:309-317`); nothing clears
  the store (`reset()` only resets `linkState`, `:210-212`). The UI correctly shows `.failed` this
  session. On the next launch `OnboardingState.init` loads `linkedAccountStore.load()` into
  `linkedAccount` (`OnboardingState.swift:319`); the container computes
  `initialStep(sourceLinked: state.linkedAccount != nil …)` (`RedesignOnboardingContainerView.
  swift:298`) and `initialStep` returns `.consent` for a linked source (`RedesignLinkFlowModel.
  swift:192`). The member never sees the link step again; the server has no Plaid item.
  The code's own comment at `BankConnectionService.swift:310-311` names the state: "the account is
  already saved locally".
- **USER IMPACT:** A member whose exchange failed once (network blip, function cold-start timeout,
  a 500) is told to retry, quits, reopens, and is carried past linking into consent. Every later
  witness check runs against no item. `SettlementService.settle` gates on
  `hasLinkedAccount()` = `LinkedAccountStore().load() != nil` (`SettlementService.swift:104, 166`),
  so it does **not** answer `.needsRelink`; the server answers whatever `witnessCheck` answers for
  a missing item (Needs Verification: which error class, and whether the client maps it to
  `.needsRelink` or `.failed` "Couldn't check just now").
- **ENGINEERING IMPACT:** Client/server disagreement about a fact only the server can establish,
  persisted in the Keychain, self-healing only via Settings re-link.
- **WHY IT HAPPENS:** The witness-model rewrite (Task 6 v2, comment at `:229-235`) replaced
  `handleSuccess` with `recordLinkedAccount` to avoid a double exchange, and kept the pre-exchange
  local write that `handleSuccess` also did.
- **RECOMMENDED FIX (PROPOSAL — `BankConnectionService`, `LinkedAccountStore` are gated):**
  move `recordLinkedAccount` after a successful `exchangePublicToken` (or clear the store in the
  exchange catch). Smallest diff: in `LinkAccountsHandoff.linkSource`, on `ok == false` call
  `bankService.disconnect()` (`:215-219` already clears store + state).
- **REGRESSION RISK:** Low. `disconnect()` is the shipped Settings path.
- **TESTS REQUIRED:** `LinkAccountsLiveBridgeTests`: live-mode source link whose exchange seam
  returns `false` → `LinkedAccountStore().load() == nil` and outcome `.failed`. Mutant: remove the
  clear → test must fail. Second pin: `initialStep(sourceLinked:false…) == .choose` already
  exists in `RedesignLinkFlowModelTests`; add the end-to-end "failed exchange then relaunch lands on
  `.choose`" through `OnboardingState` with a fake store.

### F-2 · P1 · A dropped consequence write still draws the receipt (hunt #25, re-verified, still open)

- **SEVERITY:** P1
- **AREA:** Error handling / success-before-success (gated)
- **FILE(S):** `Tithe/Services/ConsequenceStore.swift:46-60, 102-116`;
  callers `Tithe/Services/ConsequenceService.swift:145-149, 199-206, 384-389`
- **CODE-SYMBOL:** `ConsequenceStore.append`, `ConsequenceStore.update`, `ConsequenceService.
  triggerSavings`, `recordDonationOwed`
- **ISSUE (verified-in-code):** `append` returns `Void`; on an unreadable ledger (`:47-50`) or an
  encode failure (`:53-58`) it logs and returns. Every caller then sets `lastOutcome = .owed` and
  `consequencePhase = .confirmed(.owed)` unconditionally (`ConsequenceService.swift:147-148,
  204-205, 388-389`). The receipt screen draws; the ledger has no row; the obligation gate
  (`ObligationPolicy.gatesNextSession`) sees nothing, so the next session starts.
- **USER IMPACT:** The one case where Tithe tells a member money is owed and then forgets it.
  On an unreadable ledger this is **every** early exit until the blob is repaired, and the hunt's
  "unreadable ledger" surfacing covers Home only, not the exit chain.
- **ENGINEERING IMPACT:** Ledger and UI diverge with only a log line as evidence.
- **WHY IT HAPPENS:** The store predates the phase machine; the phase was bolted on above it.
- **RECOMMENDED FIX (PROPOSAL):** `append`/`update` return `Bool`; on `false` the service sets a
  distinct phase (`.confirmed` must not be reachable) and the exit chain draws the existing
  unreadable-ledger line. Already Proposal 10 in `2026-09-20-pre-release-fixes.md`.
- **REGRESSION RISK:** Low if the new phase is additive.
- **TESTS REQUIRED:** `ConsequenceServiceTests`: an injected store whose write fails →
  `consequencePhase != .confirmed(_)`. Mutant: make `append` always succeed → assertion on the
  failure branch must go red.

### F-3 · P2 · Twenty-three silent `FamilyActivitySelection` decodes; one instance runs a block unshielded (hunt #14 still open)

- **SEVERITY:** P2 for the app sites (they fail closed); the extension site is the Screen Time
  reviewer's P1 (hunt #14, open — re-verified at `DeviceActivityMonitorExtension.swift:77-79`)
- **AREA:** Error handling / swallowed errors, pattern
- **FILE(S):** all `try? JSONDecoder().decode(FamilyActivitySelection.self …)` sites:
  `Tithe/Services/BlockedApps.swift:103`, `Tithe/Services/ScheduleService.swift:277`,
  `Tithe/Services/CalendarService.swift:477`, `Tithe/Screens/Home/HomeView.swift:815`,
  `Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift:158, 296`,
  `Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift:107`,
  `Tithe/Screens/Schedules/ScheduleEditorView.swift:190`,
  `Tithe/Screens/Schedules/ScheduleOverviewRow.swift:238`, `Tithe/Screens/SessionSetupView.swift:206,
  474`, `Tithe/Screens/SetupFlowView.swift:202, 235`, `Tithe/Screens/Screen8_AppSelection.swift:62`,
  `Tithe/Screens/AuditDetailView.swift:285`, `Tithe/Views/FitnessExitDecisionView.swift:651`
  (a `FitnessDebt`), `DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.swift:78`,
  plus the matching `try? JSONEncoder().encode` writes at `RedesignSetupFlow.swift:104`,
  `Screen8_AppSelection.swift:54`, `SetupFlowView.swift:131`, `SessionSetupView.swift:424`,
  `AuditDetailView.swift:297`, `ScheduleEditorView.swift:162`, `RedesignAppSelectionFlow.swift:99`
- **ISSUE (verified-in-code):** Every site collapses "no data", "bad data" and "empty selection"
  into one branch. The only path that distinguishes them is `ShieldEnforcementService.
  reapplyShields` (`:102-115`, logs both). The engine's own `startSession` uses a real `do/catch`
  for the encode (`SessionService.swift:356-361`) — the pattern exists; it was not propagated.
- **USER IMPACT:** App side: a corrupt blob reads as "choose your apps" (post hunt #23 fix an empty
  selection is persisted, so the old-blob case is now the only one) and a schedule renders with no
  app count. Extension side: hunt #14.
- **ENGINEERING IMPACT:** Zero diagnosability of a token-blob corruption class that has already
  happened once in this codebase's history (perf/hunt notes on `reapplyShields`).
- **WHY IT HAPPENS:** `try?` is the ergonomic default for `Codable` in SwiftUI code.
- **RECOMMENDED FIX:** one shared `BlockedApps.decodeSelection(_ data: Data) -> Result<…>` that
  logs on `.failure` (category `session`), used by every app site; the extension writes an App
  Group breadcrumb instead (see F-13). Not gated except the extension file.
- **REGRESSION RISK:** Low; behaviour on success is unchanged.
- **TESTS REQUIRED:** a corrupt-blob fixture (`Data("{".utf8)`) run through `BlockedApps.
  persistedSelection`, `ScheduleService.ingest`, `CalendarService.triggerIfAllowed` asserting
  refusal AND a logged/breadcrumbed reason. Today no test writes a corrupt blob
  (`grep -rn '"{"' TitheTests` finds none against these keys).

### F-4 · P2 · `DeviceActivityCenter.startMonitoring` failure is log-only at both session and schedule registration (hunt #12 open; session half new)

- **SEVERITY:** P2 (P1 if the Screen Time reviewer confirms the kill-mid-session case)
- **AREA:** Error handling / silent failure
- **FILE(S):** `Tithe/Services/ShieldEnforcementService.swift:74-84`,
  `Tithe/Services/SessionService.swift:390` (call), `Tithe/Services/ScheduleService.swift:108-116`
- **CODE-SYMBOL:** `ShieldEnforcementService.startMonitoring`, `ScheduleService.register`
- **ISSUE (verified-in-code):** `startMonitoring` catches and logs; `startSession` proceeds to
  `phase = .active` (`SessionService.swift:392`) with shields applied by the app
  (`applyShields`, `:365`) but no OS interval. The doc comment at `:70-72` calls this "a fallback".
  What the fallback loses: the extension's `intervalDidEnd` is the only thing that lifts shields if
  the process is killed before the timer fires (`DeviceActivityMonitorExtension.swift:90+`). A
  member who force-quits mid-session after a failed `startMonitoring` keeps shields until the next
  launch runs `reconcile()`. The schedule half is hunt #12.
- **USER IMPACT:** Shielded past the promised end with no way out except opening Tithe (which is
  not itself shielded, so recoverable — hence P2, not P1). Needs Verification on device: how often
  `startMonitoring` throws in practice (the ~20-activity ceiling is the known cause).
- **ENGINEERING IMPACT:** No signal that the fallback was taken.
- **WHY IT HAPPENS:** Deliberate choice to prefer a session over a refusal.
- **RECOMMENDED FIX (PROPOSAL — `ShieldEnforcementService`, `SessionService` gated):** return
  `Bool` from `startMonitoring`; on `false` write an App Group flag
  (`tithe.session.monitoringDegraded`) that the shield cover reads to add one line, and the
  breadcrumb of F-13. Do **not** refuse the session (the founder's call).
- **REGRESSION RISK:** Low.
- **TESTS REQUIRED:** an injected `DeviceActivityCenter` seam that throws → flag set, phase still
  `.active`. Today `ShieldEnforcementService` has no protocol seam for the center
  (`ScheduleService` does, `:82`).

### F-5 · P2 · Health query errors read as zero (hunt #8, re-verified open) and the whole Health path is mocked under test

- **SEVERITY:** P2 (consumer impact is the HealthKit reviewer's)
- **AREA:** Error handling + testing
- **FILE(S):** `Tithe/Services/HealthKitService.swift:369-372, 514-531, 538-553`
- **CODE-SYMBOL:** `HealthKitService.refreshAll`, `fetchTotal(for:from:to:)`, `workoutCount`
- **ISSUE (verified-in-code):** `fetchTotal`'s `HKStatisticsQuery` completion discards its
  `error` (`_` at `:524`) and resumes with `0` (`:525-526`); `workoutCount` the same (`:544-548`).
  Under `#if DEBUG` both `refreshAll` and `fetchTotal` short-circuit to mock data / a launch
  argument (`:370-372`, `:515-516`), and the Tithe scheme's TestAction builds Debug
  (`SessionService.swift:420-424` comment, verified against the scheme by that comment's own
  citation). So `SessionServiceTests.testSettleDeliveredFitnessDebtIfNeeded_*` (`:635-910`) and
  `FitnessConsequenceTests` exercise a stub, never the query.
- **USER IMPACT:** hunt #8.
- **ENGINEERING IMPACT:** The Release query code has no automated execution at all.
- **RECOMMENDED FIX (PROPOSAL, `HealthKitService` is a money-adjacent consumer):**
  `fetchTotal` returns `Double?` (Proposal 7 in the pre-release plan). For testing: lift the mock
  behind an injected `HealthReading` protocol rather than `#if DEBUG`, so one test target can run
  the real query shape against an `HKHealthStore` on a simulator with seeded samples (the
  simulator supports `HKHealthStore.save`).
- **TESTS REQUIRED:** a seeded-sample integration test for `fetchTotal` (steps, window edges at
  `startOfDay`), and an error-injection test proving `nil`, not `0`.

### F-6 · P2 · The per-second tick does disk and JSON work inside Home's body (extends perf #2)

- **SEVERITY:** P2
- **AREA:** Performance / active commitment
- **FILE(S):** `Tithe/Screens/Home/HomeView.swift:236-269, 1175-1188, 1417-1421`,
  `Tithe/Services/BlockedApps.swift:101-112`, `Tithe/Services/SessionService.swift:1558-1580`
- **CODE-SYMBOL:** `HomeView.redesignLiveSurface`, `HomeView.activeAppCount`,
  `BlockedApps.persistedSelection`, `SessionService.tick`
- **ISSUE (verified-in-code):** `redesignLiveSurface` reads `sessionService.remainingSeconds`
  (`:268`, `:1178-1183`), so it re-evaluates on every 1 Hz tick during a session. In that same
  evaluation `activeAppCount` (`:269`, `:1184`) calls `BlockedApps.persistedSelection`, which reads
  `AppGroup.defaults.data(forKey:)` (an XPC-backed suite), JSON-decodes the token blob (`:103`),
  and reads `OnboardingStore().loadIsOnboardingComplete()` (`:109`). The count cannot change during
  a session (the blob is written only at start, `SessionService.swift:357`).
- **USER IMPACT:** Battery during every commitment; no visible jank expected (Needs Verification:
  Instruments, perf's measurement #1).
- **ENGINEERING IMPACT:** Compounds perf #2; a fix to #2 (a narrow observer) does not remove this
  unless the decode is hoisted.
- **RECOMMENDED FIX:** cache the count in `@State` set on `.onChange(of: sessionService.phase)`
  (idle → active), or expose `selectedAppCount` from `SessionService` (it already stores
  `"\(count) apps"` at `:349`). Not gated for the `HomeView` side.
- **REGRESSION RISK:** Low.
- **TESTS REQUIRED:** a pin that `activeAppCount` is not referenced inside `redesignLiveSurface`
  (a text pin is appropriate here — it is a structural rule) plus the existing
  `HomeViewTests` for the count value.

### F-7 · P2 · Fire-and-forget consent record with no retry

- **SEVERITY:** P2
- **AREA:** Error handling / async errors never reaching anyone
- **FILE(S):** `Tithe/Services/BankConnectionService.swift:384-393`,
  `Tithe/Screens/Redesign/Integration/LinkAccountsHandoff.swift:73-78`
- **CODE-SYMBOL:** `BankConnectionService.recordConsent`, `LinkAccountsHandoff.recordCommitment`
- **ISSUE (verified-in-code):** The commitment text and timestamp are written to
  `UserDefaults.standard` (`:75-76`) and the server copy is `Task { await recordConsent … }`
  (`:77`); on throw the service logs and drops it (`:390-392`). No pending flag, no retry on
  foreground. The comment at `:380-383` calls the local copy a fallback, but `deleteAccount`
  purges local state and the server has the only durable record.
- **USER IMPACT:** None visible. Risk is evidentiary (what the member agreed to, when) — the legal
  reviewer's call on whether it matters under the witness model.
- **RECOMMENDED FIX:** persist a `tithe.consent.pending` payload on failure; flush on the next
  `.active` next to `runWitnessMaintenance`. Gated file; proposal.
- **TESTS REQUIRED:** injected callable failure → pending key set; success → cleared.

### F-8 · P2 · No heading semantics anywhere in the Release UI

- **SEVERITY:** P2
- **AREA:** Accessibility / component
- **FILE(S):** every screen under `Tithe/Screens/Redesign/` and `Tithe/Components/Redesign/`;
  the 18 existing `.accessibilityAddTraits(.isHeader)` are all pre-redesign
  (`AuditDetailView.swift:113,173`, `PermissionsSequenceView.swift:574,610`,
  `ScheduleMonthView.swift:300,450,514`, `CommunityView.swift:53,94`, …)
- **CODE-SYMBOL:** the statement/headline text primitives in `Tithe/Components/Redesign/`
  (`TithePrimitivesPinTests` pins them; the headline component is the one place to add it)
- **ISSUE (verified-in-code):** `grep -rn "isHeader\|accessibilityHeading" Tithe/Screens/Redesign
  Tithe/Components/Redesign` → 0. The headings rotor is empty on every shipped screen; "quiet
  convictions" headers (CLAUDE.md brand rule) are read as plain text in reading order.
- **USER IMPACT:** VoiceOver navigation by heading — the fastest way to skim a long screen such as
  Clarity or Habits — does not work.
- **RECOMMENDED FIX:** add `.accessibilityAddTraits(.isHeader)` in the shared headline primitive
  (one file) and per-section titles in `ClarityScreen`, `HabitsScreens`, `ObligationScreens`.
- **REGRESSION RISK:** None visual.
- **TESTS REQUIRED:** a text pin per primitive plus a device pass (Leg I of the walk).

### F-9 · P3 · Unlabeled brand images on Home; the monogram reads as a letter

- **FILE(S):** `Tithe/Screens/Redesign/HomeScreen.swift:428-447` (`Image("TitheIcon")` with no
  label or `accessibilityHidden`; the monogram `Circle`+`Text` with no combined label)
- **ISSUE:** VoiceOver announces the asset name and then a lone initial. The tab bar's own mark
  was fixed for exactly this (`RedesignCorpusAccessibilityTests.testBothSharedShellChromes…`).
- **FIX:** `.accessibilityHidden(true)` on the icon; `.accessibilityElement(children: .combine)`
  + label "Profile" (or the member's name) on the monogram.

### F-10 · P3 · `try?` on the SwiftData mirror check can insert a duplicate history row

- **FILE(S):** `Tithe/TitheApp.swift:1311-1315`
- **ISSUE (verified-in-code):** `alreadyMirrored = (try? fetch(...))?.isEmpty == false` — a fetch
  error reads as "not mirrored" and the session is inserted again. Low likelihood; the save's own
  catch at `:1321-1325` logs. Prefer `do/catch` that skips the insert on a read failure (the
  `EarlyExitLookup` pattern at `:1458` already does this in the same file).

### F-11 · P2 · Test map gaps: StoreKit never executes, migrations never open a real store, Health and Plaid are mocked, no UI tests

- **FILE(S):** `TitheTests/SubscriptionServiceTests.swift:140-192` (4 `XCTSkip`),
  `TitheTests/MigrationTests.swift` (UserDefaults key migrations only), `TitheTests/SchemaV5Tests.
  swift` (in-memory V5 only), `Tithe/Models/TitheMigrationPlan.swift:4-22` vs
  `Tithe/Services/ModelContainerLoader.swift:115` (container opens `SchemaV4` while the plan lists
  V5 — handed to persistence), `Tithe/Services/LaunchConfigService.swift:66-70` (`#if DEBUG
  return`), `Tithe/Screens/Redesign/Integration/PaywallLiveBridge.swift:28-34` (DEBUG bypass),
  `Tithe/Services/BankConnectionService.swift` (`mode == .mock`)
- **ISSUE:** See REVIEW 17 below for the map. The point for C: the four riskiest integrations
  (entitlement, migration, Health query, Plaid exchange) have zero automated execution; their
  tests test seams.
- **FIX:** the minimum regression suite in REVIEW 17.

### F-12 · P2 · The gate does not run the rules tests

- **FILE(S):** `scripts/ship-check.sh:85-86, 97-140` (three stages + a grep; no `test:rules`),
  `backend/firestore-rules-tests/users.rules.test.js`, `sharedMoments.rules.test.js`
- **ISSUE (verified-in-code):** The rules suite (54 tests per STATUS 2026-09-21) is the only
  automated proof of the `users/{uid}` create rule that Task 8 of the pre-release plan added
  (G26) and of the invite keys. It needs Java + the emulator, which is why it was left out; the
  gate therefore passes with the rules file broken.
- **FIX:** a fourth stage with its own floor (`MIN_RULES_TESTS=54`) that **fails, not skips**, when
  the emulator is absent — the gate's own comment (`:36-45`) explains why a skipped stage is
  worse than a red one.

### F-13 · P2 · Extensions emit nothing; the app cannot say why a schedule did not shield

- **FILE(S):** `DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.swift:34-88` (six
  early `return`s: no suite `:37`, session active `:49`, calendar defers `:63-69`, no data / decode
  `:77-79`), `ShieldConfigExtension/ShieldConfigurationProvider.swift`,
  `ShieldActionExtension/ShieldActionExtension.swift`
- **ISSUE (verified-in-code):** `grep -n "Logger\|os_log\|print(" DeviceActivityMonitorExtension/
  *.swift ShieldConfigExtension/*.swift ShieldActionExtension/*.swift` → nothing. An interval that
  starts and returns at `:79` leaves no trace anywhere; `blockingConfirmed` is the only breadcrumb
  and it is written only on success (`:87`).
- **FIX:** an App Group ring of the last N extension events (`tithe.ext.events`: activity,
  callback, branch taken, timestamp), written by the extension and drained by the app on launch
  into `TitheLog.schedule` and, on a refusal branch, a Crashlytics non-fatal. Extension Swift is
  hard-gated (Proposal 8's note); the drain side is not.

---

## Important flows — what can fail / how do we know / what does the app do / what does the member see / can they recover

| Flow | What can fail | How do we know (signal) | What the app does | What the member sees | Can they recover |
|---|---|---|---|---|---|
| Session start (`SessionService.startSession` `:280-430`) | onboarding incomplete; lifecycle lock; obligation outstanding; empty selection; encode failure; `startMonitoring` throw | `TitheLog.session.error` only; `lastStartRefusal` published for two of five refusals (`:257`, `:263`) | returns `false` without mutation for the first five; **proceeds** on the sixth (F-4) | Home's refusal notice for `.obligationOutstanding`/`.lifecycleInProgress` (hunt #21 fix); nothing for the other three (they are pre-onboarding or empty-selection, both unreachable in Release by construction — verified-in-code `RedesignAppSelectionFlow.swift:38-40` post hunt #23) | yes, retry |
| Early exit → consequence (`ConsequenceService.trigger` `:125-181`) | dedup guard already set; nil method; store write dropped (F-2); charity Safari never returns | log only; `consequencePhase` published | records `.owed` and draws `.confirmed` even when nothing persisted | receipt | **no** — the obligation is forgotten (F-2, hunt #25) |
| Charity round trip (`triggerCharity` `:259-350`, timeout `:351-369`, recovery `:421-470`) | timeout tears Safari down (hunt #2); kill + reopen inside 5 min erases the record (hunt #3); settled gift acknowledged by nothing (hunt #4); `donation-complete` unauthenticated (hunt #24) | log; App Group `awaitingDonation*` keys | per hunt | per hunt (Home card says "Complete transfer" after a real gift until #4 lands) | partially; #3 is unrecoverable |
| Witness settlement (`SettlementService.settle` `:165-260`) | no linked account (`.needsRelink`); callable throws (`.failed`); undecodable match (`.unknown` → `.pendingWitness`, hunt #5b); F-1's phantom link | `WitnessCheckService.decode` now logs `.unknown` (Task 7); nothing remote | per result enum | "Couldn't check just now." / "watching for your transfer" | `.failed` yes; `.unknown` **no** until the window lapses (hunt #5b); F-1 only via Settings re-link |
| Paywall (`PaywallLiveBridge` `:28-60`, `RedesignPaywallFlow.swift:70-72`) | products empty/unavailable; purchase throws; `.pending` | `productsUnavailable` published; `Transaction.updates` listener (`SubscriptionService.swift:148, 431`) | unreachable state + retry (hunt #9 fix); `.onChange(of: isSubscribed)` advances a pending purchase | notice + "Try again"; raw `localizedDescription` on a thrown purchase (hunt #19, open) | yes |
| Bank link (`LinkAccountsLiveBridge.requestLink` `:83-123`, `exchange` `:227-271`) | link token fetch fails; Plaid exits; exchange throws (F-1); ownership check indeterminate | `linkState` published; `failureLine` | `.failed` with a mapped line | the mapped line this session; **linked on relaunch** (F-1) | this session yes; after relaunch only via Settings |
| Fitness earn-back (`FitnessConsequenceService.performPollTick` `:169-198`) | Health read errors → 0 (F-5); app backgrounded → no poll (Timer on main); `reapplyShields` false (`SessionService.swift:1496-1498`, logged, window runs unshielded) | log | polls every 30 s while foreground; expires at `scheduledEnd` | progress ring; nothing if reads error | window expiry; the unshielded case is invisible to them |
| Fitness debt settle (`settleDeliveredFitnessDebtIfNeeded` `:1820-1844`) | Health read error → 0 → never settles → lapses day 14 (hunt #8); Health denied line rendered nowhere (hunt #15, owned by the fitness plan) | log | per hunt | Day-7 card, then lapsed | no |
| Scheduled block (`ScheduleService.register` `:108-116`, `ingest` `:258-300`) | `startMonitoring` throws (hunt #12); selection undecodable (`:277`, silent); engine refuses (`:280-282`, breadcrumb only for the obligation case) | log; `lastAdoptionRefusalAt` for one case | renders as live; adopts nothing | a block that never shields, or a shield with no session | delete and re-create the block |
| Sign-in (`RedesignOnboardingContainerView` post hunt #6; `AuthService.memberMessage` `:142-159`) | Apple sheet error; token exchange; Firestore profile create denied (G26, rules fixed, **tests not in gate**, F-12) | `errorMessage`, `isLoading` published | shows the line; Back enabled during the work | the line | yes |
| Account deletion (`SettingsView.swift:455-471`, `AuthService.deleteAccount` `:267-297`) | callable throws; SwiftData cleanup fails (logged, continues) | alert with "Try again" (FD-132, landed) | keeps state on failure | alert | yes |
| Store open (`ModelContainerLoader.load` `:114-183`) | corrupt store; migration failure | Crashlytics non-fatal + custom keys (`:332-339`); `storeOutcome` | five-rung ladder | recovered / ephemeral notices (`TitheApp.swift:70-77`) | yes |
| Notifications (`NotificationService.refreshScheduledNotifications` `:158-171`) | authorization revoked; add rejected | live OS read each foreground (hunt #11/#22 fix) | re-reads, reschedules | nothing (by design) | Settings |

---

## REVIEW 12 — pattern sweeps (global, shipping targets only; tests and `Tithe/Debug/` excluded)

**`try?` — 104 sites.** By class:

| Class | Count | Verdict |
|---|---|---|
| `Codable` blob decode/encode of App Group / UserDefaults keys (selection, charity, intents, presets, goals, occurrences, audit, debt) | 61 | Fail-closed but silent; F-3 for the selection class. `PresetStore.swift:9`, `GoalStore.swift:48`, `SessionPreferencesStore.swift:24`, `AuditResultStore.swift:16`, `CalendarService.swift:427` drop **writes** silently — a preset the member just named can vanish with no line. P3 each; one shared `logEncodeFailure` fixes all |
| `Task.sleep` (delays, timeouts) | 15 | Correct idiom; `TitheApp.swift:1358-1366` even guards the `CancellationError` case explicitly. `ConsequenceService.swift:354`'s 5-minute sleep is hunt #2's site |
| Keychain encode/decode (`KeychainService.swift:46, 77, 98, 129`) | 4 | Logged at the call sites (`:47-49` et al.); acceptable |
| SwiftData fetch/save (`QuizViewModel.swift:52, 92`; `HabitsService.swift:135-147`; `SwiftDataMigrationService.swift:31`; `TitheApp.swift:1311`) | 6 | `QuizViewModel.swift:92` `try? context.save()` on the habits proposal — the caller `RedesignHabitsFlow.swift:314` relies on the **next** write raising `isUnreadable` (`:316-320`); if only the first save fails the proposal is lost without a word. P3, gated file. `HabitsService.isBound` is inert today (`isBindingSchemaLive` false, `:132`). F-10 |
| Witness maintenance (`SettlementService.swift:314, 318`) | 2 | Best-effort foreground pass; acceptable, but no log on throw — add one |
| File system (`ImageryService.swift:402, 440, 446, 457`) | 4 | Cache eviction; acceptable |
| `WatchSessionBridge.swift:53` `updateApplicationContext` | 1 | Acceptable (watch is best-effort) |
| Other (`CommunityFeedService.swift:186` bundled data read) | 1 | Acceptable |

**Force unwraps — 20 sites, all defensible:** static `URL(string:)!` for legal links
(`LegalConsentView.swift:8-11`, `PrivacyPolicyView.swift:10`, `TermsOfServiceView.swift:10`);
`HKQuantityType.quantityType(forIdentifier:)!` (`HealthKitService.swift:170-172, 338, 393, 417,
442`) — non-nil for these identifiers on iOS 17+; `Calendar.date(byAdding:)!`
(`SessionHistoryView.swift:442-443`, `SessionStore.swift:109`) — the Gregorian day-add cannot
fail; `habit.curatedID!` guarded by the `where` (`QuizViewModel.swift:58-59`);
`ImagerySlotContract.registry[self]!` pinned by `ImagerySlotTests.swift:495-501`
("has no contract — would trap at runtime").

**`fatalError` / `try!` — 6 sites, see A-8.** `precondition(length > 0)` at
`AuthService.swift:390` guards nonce generation; correct.

**`Task {` — 97 sites, `Task.detached` 3 (all `ImageryService` cache I/O, awaited, `:219, 244,
262`), `.task` 18, cancellation checks 4.** Stored handles: 4 (`SubscriptionService.updatesTask`,
`ConsequenceService.donationTimeoutTask`, `SessionService.fitnessProgressRefreshTask`,
`settleDeliveredTask`). The scene-active handler spawns three unstructured tasks per foreground
(`TitheApp.swift:1224, 1226, 1230`) with no de-duplication; `SettlementService.
runWitnessMaintenance` (`:305-325`) has no re-entrancy guard, so two rapid foregrounds run two
concurrent loops over the same records. Handed to concurrency; noted here because a
double-applied response is an error-handling question (Needs Verification: whether
`apply(_:to:now:)` is idempotent for `.match`).

**`.sink` — 2 sites, both stored in cancellables** (`SessionService.swift:1560-1564`,
`FitnessConsequenceService.swift:135-142`). Clean.

**Callable timeouts — none set.** 14 `httpsCallable` sites (list at `grep -rn httpsCallable
Tithe`); only `ImageryService.swift:321` sets a `timeoutInterval`. Firebase's default is 70 s; a
member on a degraded network can sit on "watching" (`LedgerView.swift:757`, `isWorking`) or the
deletion sheet for over a minute. P3: `callable.timeoutInterval = 20` on the member-facing four
(`witnessCheck`, `exchangePublicToken`, `deleteAccount`, `getLaunchConfig`).

**Generic messages.** `PaywallLiveBridge.swift:51` still shows StoreKit's `localizedDescription`
(hunt #19, open, needs a P-string). `SettlementService.swift:366-370` "Could not open donation
flow" → "Couldn't check just now." on the pre-flag route (Proposal 5's residual).

---

## REVIEW 13 — performance

Cite first: perf #1 (PNG ground imagery), #2 (1 Hz tick invalidates Home), #3 (`SessionStore`
decode in `init`), #4 (main-actor image decode), #5 (dead fonts), #6 (tab-bar raster in `init`)
are all still true at this HEAD (spot-checked `SessionService.swift:1558-1565`,
`TitheApp.swift:97-107`). New or extended:

1. **F-6** — the tick's body path does disk + JSON per second.
2. **Per-foreground fan-out (`TitheApp.swift:1211-1262`):** `reconcile`, `checkEarlyExitFlag`,
   `checkAuthorization` (a Family Controls XPC), `recoverFromStaleAwaitingDonation`,
   `checkPendingTransfers` (a no-op when `savingsService` is nil, `ConsequenceService.swift:222`),
   `runWitnessMaintenance` (a callable per live claim), `ImageryService.refresh` (debounced 30 min,
   `:1229`), a SwiftData fetch of every schedule, `reRegisterAll` (one `DeviceActivityCenter.
   startMonitoring` XPC **per enabled schedule** on every foreground, `ScheduleService.swift:94-101`
   → `:112`), `ingest`, `refreshScheduledNotifications` (a `UNUserNotificationCenter` read), a
   calendar rescan, the orphan sweep. Verified-in-code as the list; cost Needs Verification. The
   one with a clear fix: `reRegisterAll` re-registers unconditionally; DeviceActivity monitoring
   survives foregrounds, so a per-schedule "registered at" stamp keyed on the schedule's content
   hash would skip N XPC calls per foreground. P3.
3. **Timers:** `Timer.publish(every: 1)` (session, main run loop — suspended in background);
   `Timer.publish(every: 30)` (earn-back only); `TimelineView(.periodic(by: 60))` at
   `CommitUnlockView.swift:59`, `ActiveSessionView.swift:222`, `RedesignShieldFlow.swift:25`,
   `RedesignExitChain.swift:22`, `.everyMinute` at `HomeView.swift:1062`; `SplashView.swift:358`
   ticks at `SplashMetrics.tickInterval` for the splash's lifetime only. No polling loop that
   outlives its screen. Nothing continuous in the background: the BG refresh is the system's
   15-minute `BGAppRefreshTask` (`TitheApp.swift:358-399`) with a correct one-shot completion lock.
   **Battery verdict:** the app does not maintain state the system provides — the Live Activity
   is `Text(timerInterval:)`, the shield is the OS's, the interval end is the extension's. The
   only waste is F-6 + perf #2, both foreground-only.
4. **Startup:** `TitheApp.init` (`:79-357`) is synchronous: Firebase configure, tab-bar raster
   (perf #6), `ModelContainerLoader.load()` (a migration-capable open, `:104`), then ten service
   inits including `SessionStore` decode (perf #3) and `OnboardingState.init` which reads the
   Keychain twice (`OnboardingState.swift:319-322` → `LinkedAccountStore.load`). Keychain reads
   before first unlock return nothing — `ProtectedDataGuardTests` exists, so this was considered.
   Needs Verification: wall-clock to first frame on the founder's tenured device (perf's
   measurement #2).
5. **Leaks / retained closures:** every `.sink` and `asyncAfter` closure I opened is `[weak self]`
   (`SessionService.swift:219, 1562`, `FitnessConsequenceService.swift:137`, `DonationService.
   swift:68`, `TitheTabShell.swift:190`). `SubscriptionService.updatesTask` is `[weak self]`
   (`:148`) and cancelled in `deinit` (`:154`). No `NotificationCenter.addObserver` without removal
   found in the app target (`grep -rn "addObserver" Tithe` — Needs Verification that I did not
   miss a Combine `NotificationCenter.publisher` site; none surfaced).
6. **Redundant network:** `getLaunchConfig` once per launch (`LaunchConfigService.refresh`,
   "called once at app start"); `ImageryService` debounced; session events at transitions only.
   No finding.

---

## REVIEW 14 — accessibility, component level

Landed and verified at this HEAD: swipe deck adjustable (`SessionLoopContentBlocks.swift`,
`accessibilityAdjustableAction` ×1), decorative ticks hidden (`SessionLoopControls.swift`,
`accessibilityHidden` ×3), fact rows combined, Settings toggles named, screen-change announcements
in onboarding and the exit chain (a11y wave). Component sweep of `Tithe/Screens/Redesign` +
`Tithe/Components/Redesign`: `accessibilityLabel` 50, `accessibilityHidden` 23,
`accessibilityElement(children:` 11, `isButton` 7, `reduceMotion` reads 55, `DragGesture` 10 (six
are press-feedback on real `Button`s — `TithePillButton.swift:187`, `AuditContentBlocks.swift:65`,
`SessionExitScreens.swift:423` — and the four custom controls each carry an action or adjustable
alternative), `onTapGesture` 5 (three are correct: the manifesto dots are grouped and labelled
`:310-311`, the community cell carries `isButton` + `accessibilityAction` `:176-178`, the terms
sheet's dim scrim `TitheTermsSheet.swift:83` is a dismiss layer with no accessible name — P3: add
`.accessibilityHidden(true)`, the sheet's own Done is the accessible dismiss).

Findings: **F-8** (no headings), **F-9** (Home icon/monogram). Also:

- **Dynamic Type is capped at `.large`** (`TitheApp.swift:1321`, founder ruling FD-124(b)). This
  is a product decision, recorded; the engineering consequence is that the 211 fixed
  `.frame(height:)` and 18 `lineLimit(1)`/`minimumScaleFactor` sites in redesign code are safe
  *because* of the cap, and would need a layout pass if the cap is ever lifted. Not a finding;
  a dependency to record in G.
- **Contrast** is asserted-by-others (a11y audit line 15, U-9 staged FD-137); no test computes a
  ratio. `textTertiaryOnDark` is bone at 0.58 over espresso (`TitheDesignSystem.swift:558`) —
  Needs Verification with a measured ratio; likely passes 4.5:1 given the ground luminance, but
  "likely" is not a number.
- **Reduce Motion** is threaded through `TitheAnimation.motion(_:reduceMotion:)` at 55 sites;
  the splash crossfade is a cut under it (`TitheApp.swift` comment `:1330-1336`). No finding.
- **Hold dwell not honoured for VoiceOver** — already self-flagged (`TitheHoldButton.swift:172-191`),
  founder decision, not re-raised.
- `PermissionsScreen.swift:692` uses `.font(.system(size: 12, weight: .medium))` on a `Text` —
  a design-system rule violation (CLAUDE.md: `.system(size:)` only for SF Symbols). One line to
  the design-system reviewer.

---

## REVIEW 17 — testing

### The map (counts from `grep -c 'func test'`, 174 files, 2,683 `func test` declarations; the gate reports 2,753 executed because parameterised/inherited cases add to the count)

| Layer | What exists | What it proves | What it does not |
|---|---|---|---|
| **Source-scan pins** — 73 files, 1,201 tests; 58 files (989 tests) are pins only (`CoreLoopCopyTests` 65, `RedesignSessionLoopFlowPinTests` 63, `WorthyHabitsPinTests` 57, `ScheduleAdoptionTests` 53, `RedesignDesignLinterTests` 32, `ShieldWayOutTests` 31, `MoneyPathDigestPinTests`, …) | a token, a modifier, a string, a digest is present in a named file; a forbidden token is absent; a structural rule (44 pt targets, `try?` not used on a named read) | **behaviour**. A pin passes when the modifier is present but on the wrong view, when the guard exists but is dead, when the string is present but never rendered. It fails on any refactor that moves code. The four comment-stripper implementations noted at `RedesignSourceScan.swift:3-15` are still not unified (13 files keep a local `sourceFile`) — a pin can pass or fail on which stripper it uses. Honest value: a **ratchet against silent removal**, which is exactly what the gate's floor comments say the suite is for (`ship-check.sh:36-45`). Not coverage |
| **Engine and policy** (`SessionServiceTests` 60, `CoreLoopPhaseTests` 28, `ConsequenceServiceTests` 22, `ConsequenceStoreTests` 27, `ObligationPolicyTests` 26, `SettlementServiceTests` 11, `SettlementWitnessTests` 19, `WitnessCheckServiceTests` 16, `FitnessConsequenceTests` 25, `FitnessDebtManagerTests` 13, `ScheduleServiceTests` 18, `CalendarServiceTests` 43) | state transitions through injected seams: reconcile from persisted keys, natural completion, two-gate exit, earn-back refusal on unverified reads, debt settle/lapse, adoption rules, DST-safe sweep calendar (`testTheSweepsOwnCalendarFollowsTheDeviceAcrossAZoneOrDSTChange`) | the OS half of every transition (`ManagedSettingsStore`, `DeviceActivityCenter`) — mocked or absent; concurrency under timing pressure (no test races two foregrounds); the real Health query (F-5) |
| **Persistence** (`SessionStoreTests` 14, `ModelContainerLoaderTests` 15, `MigrationTests` 13, `SchemaV3Tests` 21, `SchemaV5Tests` 3, `FitnessGoalMigrationTests`, `AppGroupPurgeTests`) | round-trips; the quarantine ladder's file moves; **UserDefaults** key migrations; in-memory V5 | a real on-disk V3 or V4 store opened by the V4 container with `TitheMigrationPlan` (the plan lists V5 while the container opens V4, `TitheMigrationPlan.swift:4` vs `ModelContainerLoader.swift:115` — persistence reviewer); partial-decode of the session blob (recorded gap, `TITHE.md:251-254`) |
| **StoreKit** (`SubscriptionServiceTests` 17) | `productsUnavailable` and `hasResolvedEntitlements` via the fetch seam | purchase, renewal, restore, trial expiry, revocation: **all four are `XCTSkip`** (`:140-192`, "Requires StoreKit Configuration in scheme"). `Tithe-SK.storekit` exists at the repo root and is not in the test scheme |
| **Money-path mappings** (`PaywallLiveBridgeTests`, `PaywallSeededBridgeTests` 12, `LinkAccountsLiveBridgeTests` 17, `LinkAccountsPolicyTests`, `BankConnectionServiceTests` 7) | pure mappings and the mock-mode branches | the live exchange ordering (F-1); any Plaid SDK behaviour |
| **UI / flows** (`RedesignHomeStateTests` 23, `RedesignHomeMappingTests` 31, `*FlowModelTests`, `HomeViewTests` 13, `OnboardingFunnelTests` 26, `PermissionsSequenceTests` 19) | resolver and flow-model state machines as pure functions | rendering, navigation, sheet coordination, VoiceOver (the wave's own note: "six of the seven new tests are text scans"). **No UI test target exists** (`grep -c XCUIApplication TitheTests/*` → 0) |
| **Date/time** | midnight and Sunday wraps in notifications (`NotificationServiceTests.swift:505, 521`), late-night classification, the DST-following sweep calendar; 29 test files inject `now:` | any test that sets `TimeZone` explicitly on a service (0 found by `grep -l "TimeZone(" TitheTests` inside a service test); 73 `Calendar.current` vs 2 `autoupdatingCurrent` in production — a device zone change mid-session is untested |
| **Backend** (`backend/functions/__tests__`, 153 in gate; 13 files, `witnessCheck` 37, `witnessRule` 29, `linkTokenRequest` 17, …) | function logic against `fakeFirestore`/`plaid` mocks; webhook verification; idempotency markers (`rollupStats`) | the deployed function's real Plaid responses; `e2e-money-path.js` and `test-pipeline.js` are scripts, not in the gate |
| **Rules** (`backend/firestore-rules-tests`, 54) | `users` and `sharedMoments` rules under the emulator | **not in the gate** (F-12) |
| **Extensions** | `ShieldWayOutTests`, `ShieldCopyTests`, `HabitsIsolationTests`, `CoreLoopCopyTests` read the extension sources as text; `ShieldIntervalArbitration` is a shared pure predicate | no extension code executes under test; the six early returns in `intervalDidStart` have no execution coverage |

### What the 2,753 number means

Roughly 45 % of the suite is text. The behavioural 55 % is strong on the session engine and the
obligation policy, thin on persistence evolution, absent on StoreKit and the OS half of Screen
Time, and runs the Health and Plaid layers in mock. The floor mechanism in the gate is sound; what
it protects is presence, not correctness.

### Minimum regression suite (adapted to the code as it is; each entry names the seam that exists today or the one-line seam to add)

**Tier 0 — must exist before submission (each is one test file or one addition):**

1. **StoreKit, executed.** Add `Tithe-SK.storekit` to the Tithe scheme's TestAction and convert
   the four skips (`SubscriptionServiceTests.swift:140-192` already carry the steps as comments)
   using `SKTestSession`: purchase monthly → `isSubscribed`; `expireSubscription` → `trialExpired`
   routing; `restore` with no entitlement → `.notEntitled`; a `Transaction.updates` renewal flips
   state. This is the only way REVIEW 9's "trace exactly how access is determined" becomes a test.
2. **Consequence write failure does not draw success** (F-2): `ConsequenceServiceTests` with a
   store whose `defaults` is a read-only fake; assert phase is not `.confirmed`. Blocked on
   Proposal 10 landing; write the test red now.
3. **Failed exchange leaves nothing linked** (F-1): `LinkAccountsLiveBridgeTests`, live mode, seam
   returns `false` → store empty; plus `OnboardingState` relaunch lands on `.choose`.
4. **Corrupt selection blob is refused with a reason** (F-3): one fixture, three call sites
   (`BlockedApps.persistedSelection`, `ScheduleService.ingest`, `CalendarService.triggerIfAllowed`).
5. **Real store migration:** copy a checked-in V3 `.store` fixture (create it once from a V3 build
   — the only honest way) into a temp dir, open with `ModelContainerLoader.load()`'s exact call
   (`for: Schema(SchemaV4), migrationPlan: TitheMigrationPlan`), assert `.normal` and row counts.
   This is also the test ENGINEERING-METHOD §Multi-session rule 3 requires before any schema change.
6. **Rules in the gate** (F-12): a fourth `ship-check.sh` stage with `MIN_RULES_TESTS=54` that
   fails when the emulator cannot start.

**Tier 1 — before scale:**

7. **Timezone/DST on the engine:** run `SessionServiceTests.testReconcile_*` and
   `ScheduleAdoptionTests` under an injected `Calendar` with `timeZone = America/New_York` across
   the 2026-11-01 fall-back hour; today only the sweep has this (`CalendarServiceTests:673`).
   Requires `SessionService` to take a `calendar:` (it takes `now:` seams already at `:655`).
8. **Two foregrounds race:** `SettlementServiceTests` — call `runWitnessMaintenance()` twice
   without awaiting the first; the seam counts calls per record; assert one apply per record or an
   idempotent second apply (concurrency reviewer's finding; this is its tripwire).
9. **Health error is not zero** (F-5): after Proposal 7, inject a query error → `nil` → debt
   untouched. Also a seeded-sample simulator test for `fetchTotal` window edges.
10. **Extension execution:** move the `intervalDidStart` decision into a pure
    `ShieldIntervalDecision.decide(defaults snapshot) -> Action` in the shared file
    `ShieldIntervalArbitration.swift` (the pattern already exists for the calendar defer at
    `DeviceActivityMonitorExtension.swift:63-69`) and table-test all six branches.
11. **One XCUITest per money path** (charity round trip via the DEBUG seed
    `TITHE_OBLIGATION_STATE=charity`, `OnboardingState.swift:390`; Future claim; Fitness debt) that
    asserts the terminal screen's accessibility label — the wave's device-only claims get a
    simulator floor.

**Tier 2 — hygiene:** unify the four comment strippers on `RedesignSourceScan.codeOnly`
(`RedesignSourceScan.swift:9-15` says this is the follow-up); a pin that every `Task.sleep` inside
`.task` guards `Task.isCancelled` (`TitheApp.swift:1362-1366`'s own reasoning).

---

## REVIEW 18 — observability

**Inventory (verified-in-code):**

- **Device logs:** `os.Logger`, 12 categories (`Tithe/Utilities/TitheLogger.swift:8-25`), 197 call
  sites in 55 files, heaviest `session` (49), `general` (46), `bank` (22). Interpolations are
  private by default; 18 `privacy: .public` sites, none carrying a uid, token, email or amount
  (grep in §12). `print(` in the app target: 0. **Sensitive logging: none found.** One near miss:
  `BankConnectionService.swift:369` logs identity-match scores (not PII, but a derived KYC signal;
  keep private, which it is).
- **Crash reporting:** Crashlytics, configured at `TitheApp.swift:82`, disabled in DEBUG (`:85-86`),
  `setUserID(uid)` on auth change (`AuthService.swift:62`; FD-142 records that this links crash
  data to the member in Release — the manifest question is the platform reviewer's). **Non-fatals:
  one class** — store-open failures (`ModelContainerLoader.record`, `:332-339`, with custom keys
  `error`, `attempting`, `quarantinedFiles`). No other `record(error:)` or `log(_:)` anywhere.
- **Analytics:** no Firebase Analytics (`grep -rn "Analytics\." Tithe` → 0). `ConsequenceTelemetry`
  writes `telemetry_<armed|fired|rearmed|settled|owed>_<method>` counters on the user doc;
  `OnboardingFunnelTelemetry` writes beat reach/dwell with a pre-auth buffer and a flush guard
  (`ConsequenceTelemetry.swift:231-300`); `CommunityFeedTelemetry` exists. Counters, not events;
  no timestamps per event; no session id.
- **Backend:** session `start`/`end` docs under `users/{uid}/sessionEvents` (`CommunityService.
  swift:350-364`) with a server timestamp and, for `end`, the start time — no session id, no
  outcome (early exit vs complete is inferable only from duration), no source. Cloud Functions:
  50 `console.*` sites, all string-concatenated, **zero structured (`logger.*({…})`) entries, no
  request id, no correlation id** (`grep -rn "requestId\|correlationId" backend/functions/*.js` →
  0). Plaid webhook lines carry `item_id` and `uid` (`index.js:1799-1948`), which is the one
  place the backend can be joined to a member.
- **Extensions:** nothing (F-13).
- **State-transition instrumentation:** `SessionService.phase` transitions are logged locally at
  the refusal sites only; no transition log line at `phase =` writes (the `didSet` at `:40-48`
  publishes, does not log).

**The brief's four questions, answered honestly:**

| Could we answer, without reproducing locally… | Today | What it would take (smallest) |
|---|---|---|
| **why a commitment failed to activate** | **No.** `startSession` returns `false` with an `os_log` line on the device (`:308, 330, 359`) and `lastStartRefusal` for two of five reasons; nothing leaves the phone. `sessionEvents` gets no row for a refusal | one Crashlytics non-fatal per refusal branch (`Crashlytics.crashlytics().record(error:)` with a typed `SessionStartRefusal` error and the `source`), plus the `startMonitoring` outcome as a custom key. `SessionService` is gated; the recording call is observation-only and sits after the decision, the same argument `ConsequenceTelemetry.recordFired` used (`ConsequenceService.swift:130-133`) |
| **why verification failed** | **Partly, from the server.** `witnessCheck`'s `console.error` at `index.js:436` and the refresh warning at `:317` are joinable by uid in Cloud Logging; the client's four `.unknown` decode arms now log locally (Task 7). Health verification (Fitness) leaves nothing: an `HKStatisticsQuery` error is discarded (`HealthKitService.swift:524`) | (a) structured `logger.info({uid, recordId, outcome, refreshed, candidates})` in `witnessCheck`; (b) the client sends the decode failure as a non-fatal with the raw status code; (c) F-5's `nil` path records a non-fatal with the `HKError` code (never the value) |
| **why the UI differed from Screen Time** | **No, and it is structurally hard.** Nothing reads back `ManagedSettingsStore` state (it is write-mostly by API); the extension does not log (F-13); the app's belief (`tithe.session.isActive`, `phase`) is never shipped anywhere; the only cross-check that exists is `ForeignShieldService.sweep`'s local decision | F-13's App Group ring (extension callbacks with timestamps) drained on launch and attached to the next non-fatal as custom keys, plus a launch-time "belief snapshot" (isActive, ownerActivity, phase, blockingConfirmed, monitoringDegraded) set as Crashlytics custom keys on every launch. That makes any later crash or non-fatal carry the shield story. Cheap, no new strings, no PII |
| **why a schedule failed** | **No.** `register`'s catch is a device log (`ScheduleService.swift:113-115`); the extension's early returns are silent; a refused adoption writes a breadcrumb only for the obligation case (`:284-286`) | the F-13 ring covers the extension; a non-fatal on `register` throw with the activity count (the ~20 ceiling is the known cause, so record `center.activities.count` — Needs Verification that `DeviceActivityCenter.activities` is readable without cost) |

**Correlation:** none exists. The minimum is a per-launch `launchID` (UUID in memory) set as a
Crashlytics custom key and sent as a field on `sessionEvents` and `witnessCheck` calls; the server
echoes it in its structured log. That is one key on three writes.

**No new collection recommended** beyond the above: every proposed signal is an outcome code or a
count, never a value, an amount, a token or a name.

---

## G. Technical debt — for the whole review, as this slice can see it

**Necessary before launch (2026-09-28 submission):**

1. The open gated proposals that are "success drawn before success": Proposal 10 (F-2), Proposal
   7 (F-5/hunt #8), Proposals 3-5 (hunts #2-#4, the charity round trip), Proposal 2 (hunt #1
   policy half), Proposal 9 (hunt #24 nonce). Each is a founder word plus a small diff already
   drafted in `2026-09-20-pre-release-fixes.md`.
2. **F-1** (phantom bank link) — new; needs a proposal file and a word.
3. **Tier 0 tests 1, 2, 3, 6** above — the StoreKit skips in particular: the Release build's only
   revenue path has never executed under test.
4. **F-13's drain side + the launch belief snapshot** — the 09-24 hardware walk is the first time
   this code runs on a phone past sign-in (`TITHE.md:308-313`); without it, a shield/UI
   disagreement on that walk is unexplainable after the fact.
5. Hunt #12 and #19's P-strings (the unregistered-block notice; the StoreKit member line).

**Necessary before scale (hundreds of thousands of members):**

6. Observability as a layer: structured backend logs with `uid` + `launchID`, non-fatals on every
   refusal branch, `sessionEvents` carrying `sessionID`, `source`, `outcome`. Without this, support
   is "reinstall".
7. **F-3** shared decode with logging; **F-4** monitoring-degraded flag; **F-7** consent retry.
8. **F-6 + perf #2**: narrow Home's observation (a `remainingSeconds`-only observable or
   `TimelineView`-driven countdown, the Live Activity pattern perf already recommends) — battery
   complaints scale linearly with members in session.
9. Tier 1 tests 7-10 (timezone on the engine; the foreground race; Health error path; extension
   decision table).
10. `reRegisterAll` per-foreground XPC fan-out (REVIEW 13 #2).
11. The test suite's shape: migrate the 13 local `sourceFile` copies to `RedesignSourceScan`, and
    stop adding pins where a behaviour test is possible — the floor should grow with behaviour.
12. The `#if DEBUG` mocks in `HealthKitService`, `LaunchConfigService`, `PaywallLiveBridge`
    replaced by injected seams so the test target can choose real vs mock per test.
13. Callable timeouts (REVIEW 12).
14. The Dynamic Type cap dependency: 211 fixed heights are safe only under `.large`; record that
    lifting the cap is a layout project, not a flag flip.

**Safe to defer:**

15. F-9, F-10, the terms-sheet scrim, the unlabeled-write `try?` sites (`PresetStore`,
    `GoalStore`, …), `PermissionsScreen.swift:692`'s font.
16. The four comment strippers (as long as the pins keep passing for the right reason).
17. `checkPendingTransfers` — dead with `savingsService` nil (`ConsequenceService.swift:222`);
    Dwolla retired 2026-08-06 (`BankConnectionService.swift:295`). Remove when the money reviewer
    confirms no caller injects a service.

---

## H. Test plan — for the whole review

Run order is by decision-criticality (ENGINEERING-METHOD §9), not convenience.

| # | Behaviour | Test type | Seam / fixture | Owner slice |
|---|---|---|---|---|
| H1 | Purchase → entitled; renewal; restore; expiry; revocation | `SKTestSession` integration | scheme StoreKit config | money (this slice writes the harness) |
| H2 | Consequence record write failure never draws `.confirmed` | unit | read-only defaults fake | this slice (gated code, proposal) |
| H3 | Failed public-token exchange leaves no local linked account; relaunch lands on `.choose` | unit + flow-model | `LinkAccountsLiveBridge` seam | this slice / money |
| H4 | Corrupt `FamilyActivitySelection` blob refused with a logged reason at every reader | unit, table over three readers | `Data("{".utf8)` | this slice |
| H5 | V3/V4 on-disk store opens under the shipping call with `TitheMigrationPlan` | integration with a checked-in fixture | temp dir copy | persistence |
| H6 | Firestore rules in the gate; `users/{uid}` create allowed, cross-uid denied | emulator, gated | `ship-check.sh` stage 4 | this slice / backend |
| H7 | Engine reconcile and schedule adoption across a DST fall-back hour in a non-UTC zone | unit with injected `Calendar` | `America/New_York`, 2026-11-01 | engine / this slice |
| H8 | Two overlapping `runWitnessMaintenance` passes apply once per record | unit, async | counting seam | concurrency |
| H9 | Health query error → `nil`, debt untouched; seeded steps at window edges | unit + simulator `HKHealthStore` | `-titheDebugDeliveredTotal` today; seeded samples after F-5 | HealthKit |
| H10 | Extension `intervalDidStart` decision table (6 branches) | unit over a pure decision | new `ShieldIntervalDecision` | Screen Time |
| H11 | `startMonitoring` throw → session still `.active`, degraded flag set, breadcrumb written | unit | new center seam | Screen Time / this slice |
| H12 | Charity round trip: return, timeout, kill-and-reopen inside 5 min, duplicate return | unit over `ConsequenceService` | existing seams | money |
| H13 | One XCUITest per consequence path asserting the terminal screen's accessibility label | UI | DEBUG seeds (`OnboardingState.swift:390`) | this slice |
| H14 | Heading traits present on every redesign screen's headline | text pin + device | — | this slice |
| H15 | No `try?` on a named canonical read (`EarlyExitLookup`, `ConsequenceStore.loadAll`) | text pin (exists for `EarlyExitLookup`; extend) | `RedesignSourceScan` | this slice |
| H16 | Launch belief snapshot keys set before first frame; F-13 ring drained | unit over the drain | App Group fake | this slice |

Hardware-only (Leg I of the 09-24 walk, cannot be automated): VoiceOver headings rotor (H14),
shield-vs-UI agreement after a force-quit with a failed `startMonitoring` (F-4), the tick's
battery cost (F-6), first-frame time on a tenured device (perf #2/#3).

---

## I. Remediation sequence — dependency-ordered, incremental

1. **Founder words on the open proposals** (2, 3, 4, 5, 7, 9, 10 of the pre-release plan) and a
   new proposal for **F-1**. Nothing else in the money path moves without them. *(0 code)*
2. **Observability floor, drain side only** (not gated): `launchID`; Crashlytics custom keys for
   the launch belief snapshot; the F-13 ring **reader**; non-fatal helper `TitheReport.nonFatal(_:
   keys:)` in `Tithe/Utilities/`. *(1 file + `TitheApp.swift` `.onAppear`; no strings)* — first
   because every later fix is verified on hardware by what this records.
3. **F-3** shared selection decode with logging, wired into the non-gated readers; the extension
   writer half waits on Proposal 8's word. *(`BlockedApps.swift` + 8 call sites)*
4. **Tier 0 tests 1, 4, 6** (StoreKit executed; corrupt blob; rules in gate). Test 1 depends on
   nothing but the scheme; 6 depends on the founder's Java/emulator being on the gate machine
   (STATUS 2026-09-21: it is, off PATH in agent shells).
5. **Converted proposals land with their tests** (H2, H3, H9, H12) — each in its own commit with
   the digest re-pinned, floor bumped in the same commit per `ship-check.sh:57-64`.
6. **F-6** hoist (non-gated, `HomeView.swift`), then perf #2's narrow observer if the 09-24
   measurement #1 shows it matters. Incremental: hoist first, measure, then restructure.
7. **F-8, F-9** heading and image labels (non-gated, no strings). Verify on the walk.
8. **F-4, F-7** as proposals after the walk (they change gated files and are not launch blockers).
9. **Tier 1 tests** and the `#if DEBUG` → seam migration (12 in G) as the first post-launch
   engineering sprint; the timezone harness (H7) before the November DST change.
10. **Backend structured logging** (`logger.*({uid, launchID, …})`) — a deploy, founder-run,
    stamped in `DEPLOYED.md`; after the walk so the deploy window is not shared with launch.

Each step is reversible on its own; none requires a rewrite; steps 2-4 and 6-7 touch no gated file.

---

## Handed to another slice (one line each)

- **Engine / Screen Time:** hunt #14 (`DeviceActivityMonitorExtension.swift:77-79`, still open);
  F-4's kill-mid-session case; `chooseFitnessEarnBack` running the window unshielded on a failed
  restore (`SessionService.swift:1496-1498`, logged only); `blockingConfirmed` has writers, no readers.
- **Concurrency / SwiftUI / persistence:** `runWitnessMaintenance` re-entrancy
  (`SettlementService.swift:305-325`; spawned per foreground `TitheApp.swift:1226`); the three
  un-deduplicated foreground `Task {}`s; `TitheMigrationPlan` lists V5 while the container opens V4
  (`TitheMigrationPlan.swift:4`, `ModelContainerLoader.swift:115`); `HomeView` observes ten objects
  (`:101-197`); `HabitsService.isBound` would fetch per render once `isBindingSchemaLive` flips
  (`HabitsService.swift:131-136`, called at `HomeView.swift:245`).
- **Money / StoreKit / backend / security:** F-1 (theirs to own; I found it in the error path);
  hunts #2, #3, #4, #5(b), #24, #25; `witnessRule.js:88-95` uses **UTC** calendar days with one day
  of grace (a member west of UTC exiting after 4-5 pm local is "tomorrow" in UTC — the grace day
  absorbs one boundary, not two); no callable timeouts; `recordConsent` fire-and-forget (F-7);
  `checkPendingTransfers` dead code; `PaywallLiveBridge.swift:51` raw StoreKit message (hunt #19).
- **Design system:** `PermissionsScreen.swift:692` `.font(.system(size: 12 …))` on a `Text`.
- **Platform / App Store:** Crashlytics `setUserID` vs the manifest's "not linked" claim (FD-142,
  already open).

---

## Needs Verification (unproven; not presented as fact above)

1. **F-1 on device:** that a real `exchangePublicToken` failure (as opposed to the seam) leaves
   the Keychain record, and what `witnessCheck` answers for a member with a local record and no
   Plaid item (`.needsRelink` vs `.failed`).
2. **F-4 frequency:** how often `DeviceActivityCenter.startMonitoring` throws on a real device with
   the onboarding's up-to-14 registered blocks (hunt #12's ceiling claim is asserted-by-others).
3. **F-6 cost:** Instruments energy/CPU for one active session with Home selected vs another tab
   (perf's measurement #1 covers it).
4. **Contrast:** a measured ratio for `textTertiaryOnDark` (bone @ 0.58 on espresso) and
   `textSecondaryOnDark` (0.66); no test or audit has computed one.
5. **Witness apply idempotency** under the foreground race (H8).
6. **`DeviceActivityCenter.activities` cost** if used for the F-13 count.
7. **`NotificationCenter` observers:** my grep found no un-removed `addObserver` in the app target;
   a Combine `.publisher(for:)` site could have been missed — a targeted grep by the concurrency
   reviewer would close it.
8. **The suite's true split:** 1,201 tests "in files that read source" over-counts pins where a
   file mixes both; 989 in pure-pin files under-counts. The honest number is between; a per-test
   classification is a two-hour job I did not do.
