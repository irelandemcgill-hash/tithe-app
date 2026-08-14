# Tithe App Audit Report

> **Correction appended 2026-08-13 — the findings below are NOT edited, and must not be.**
> This is a dated audit; its findings are the record of what was true on 2026-07-02.
> Two of them have since been overtaken by events, so a reader arriving today is warned
> here rather than shown a rewritten finding:
>
> - The `ScheduleEditorView.redirectAmount` finding (below) cites a "server cap
>   `MAX_TRANSFER_AMOUNT=100`". **That constant no longer exists** — the whole Dwolla
>   integration was deleted in `7c93a00` on 2026-08-06 by founder ruling. There is no
>   server-enforced amount ceiling today. The client range is now **$10–$200**
>   (`TitheAmountPolicy`, founder ruling F2a, 2026-08-13), and the editor's second
>   independent clamp cited here was retired in the same lane.
> - Every Dwolla-specific control in "Verified controls" and "Decisions Required"
>   (per-call cap, velocity limit, `initiateDwollaTransfer`) refers to code that has
>   since been removed. The Plaid, Firestore-rules, Keychain, SSN and ATS findings are
>   unaffected.
>
> Current authority for the amount range: `Tithe/Services/OnboardingStore.swift`
> (`TitheAmountPolicy`). Open follow-on: task #54, the community-stats trigger reads a
> client-written amount with no upper bound.

**Date:** 2026-07-02
**Auditor:** Claude Code
**Stack:** SwiftUI (iOS 17.0 target, Swift 5 mode) · SwiftData (SchemaV1→V3 + lightweight migration plan) + App-Group `UserDefaults` stores + Keychain + Firestore (server-authoritative) · `ObservableObject`/`@StateObject` state (no `@Observable`) · SPM: firebase-ios-sdk 11.0.0, plaid-link-ios 5.6.1 · Targets: app + 3 Family Controls extensions + TitheTests · Backend in-repo: Firebase Functions (JS) + firestore.rules

**Baseline:** branch `ui-ux-audit-polish` @ `09c1594` — 340 tests green.
**End state:** 340 tests green (0 failures, 4 skipped, unchanged skip set). Every fix batch was verified against the full suite before the next began. Net change: 47 files, +517 / −1,439 lines.

---

## Executive Summary

Tithe's codebase is in better shape than most pre-launch apps: zero TODO debt, disciplined copy centralization, hardened Firestore rules, correct webhook signature verification, and a coherent four-layer persistence architecture. The audit's headline finding was severe, however: **the charity money path was broken in every Release build (including current TestFlight)** — a refactor had dropped the Safari presentation of the Every.org donation URL, so every live charity consequence silently timed out into an "owed" ledger entry; DEBUG's mock mode masked it in all simulator testing. That flow is now restored, simulator-verified end-to-end, and a related **$0-consequence bug** (fitness-path users have no stored amount; UI promised "$5", execution recorded $0) is fixed at all three read sites. Beyond the money path, the audit removed ~1,400 lines of confirmed-dead code, added compiler-enforced `@MainActor` isolation to the three unisolated state machines, fixed a data-loss path that silently discarded completed Algorithm Audits, and closed a standing privacy-rule violation (`.privacySensitive` was absent app-wide, including the KYC screen). Remaining risks are concentrated in founder-gated territory: no Dwolla webhook (failed ACH transfers surface only via polling), no per-user transfer velocity limits, and a stale-closure write pattern in settlement that is safe today only by an un-enforced invariant.

---

## Phase 1: Technical Findings

### Junk Code Removed (~1,400 lines)

**Whole files deleted** (founder-confirmed 2026-07-02; all tracked in git — recoverable):
| File | Lines | Evidence |
|---|---|---|
| `Tithe/Screens/AuditQuiz.swift` | 308 | Archived swipe-card audit; replacement flow's own comment cites git tag `swipe-audit-archive` (tag exists) |
| `Tithe/Screens/AuditSwipeCard.swift` | 159 | Companion to the above; zero instantiations |
| `Tithe/HomeView.swift` | 44 | Self-described placeholder, superseded by DashboardView; zero references |
| `Tithe/Components/TitheInfoSheet.swift` | ~100 | Referenced only by its own #Preview; superseded by SuedeInfoSheet |

pbxproj references removed via `xcodeproj` gem with per-path verification; zero residual entries.

**In-file removals:** zombie views `TitheSelectionCard`, `SuedeRadioCard`+`SuedeRadioCardLabel`+`SuedeField` (built for a superseded design plan, never adopted), `DestinationCard`, `EmptyState`, `Wordmark` (struct; asset stays), `TempPhase`+`temperatureWash()`+`BreathingWash`; **14 dead methods** across NotificationService (×6 + orphaned copy/identifier constants), BankConnectionService (relink trio + `liveFetchRelinkToken`), ScheduleService (`extendActiveSessionIfNeeded` — doc comment described an architecturally impossible call path), SessionService (`setActivitySelection`, `beginSetupWithPreset`), LinkedAccountStore (`loadSource`, `clearAll`), AuditService (`cancelPendingCheckIn`), FitnessExitDecisionView (`clearDebt`), AppMotion (`staggerDelay`), TitheAnimation (`suedeEnter`); unused `WebKit` imports ×2; duplicate `timeRange` implementations consolidated into a shared cached-formatter `Date.formattedTimeRange(to:)`.

**Corrections during removal (compiler-verified):** `TitheOnboardingScreen` was misflagged by the scan — it is live via the three values-quiz screens (restored with a liveness note). `staggerStep` was initially swept alongside `staggerDelay` — restored (2 live users). Every other cut compiled and tested clean.

**Deliberately NOT removed:** Quiz directory (live via Settings → "Retake values quiz" — a prior audit's orphan suspicion was wrong); staged redesign code (RedesignRootTabView, Clarity engines, fitness ring prototype — test-covered, awaiting designer screens); `CopyBank.Redesign` deferred blocks (documented convention); DEBUG capture hooks (removed by the ios-clean pass before release); `SafariView` (turned out to be the orphaned half of the broken charity flow — now its presenter exists again); `Screen5_Intent` (team already deferred to ios-clean); commented-out code: **zero found repo-wide**.

### Bugs Fixed

1. **🔴 Charity flow broken in Release builds (P0).** `DonationService.startDonation` set `.donating` and waited; its comment claimed "the caller opens SFSafariViewController with donateURL()" — `donateURL` had zero callers and `SafariView` zero instantiations (dropped in the "early exit overhaul" commit; DEBUG `.mock` masked it). Both the fresh-consequence path and the ledger-settle path stalled at `.awaitingDonation` → 5-minute timeout → auto-`.owed`. **Fix:** a `fullScreenCover` in TitheApp bound to `mode == .live && donationState == .donating` presenting `SafariView` — the single presentation point for both paths; Safari's Close button routes through `ConsequenceService.handleDonationExit()` (exit_url semantics); `donateURL` hardened to `URL?`; a `DonationOpenFailedView` fallback covers URL-construction failure; `settleCharity`'s false `opened = true` contract documented against the real mechanism. **Simulator-verified:** every.org loads in-app with the charity, amount, and redirect URLs intact (`s7-shots/40-donation-cover-P0.png`). The cover is hosted on a `.background(Color.clear)` node — a seventh cover chained onto the TabView's existing six silently never presents (empirically verified: binding evaluated `true`, no presentation).
2. **🔴 $0 consequence on the fitness→charity conversion.** Wellbeing onboarding never routes through the amount screen, so `tithe.onboarding.titheAmount` is never written; `SessionService` read it via raw `defaults.double(forKey:)` (0.0 when missing) while `FitnessExitDecisionView` displayed the in-memory $5 default — UI promised "$5 goes to charity.", execution recorded $0. **Fix:** both `SessionService` trigger sites + the Dashboard consequence-preview line now read `OnboardingStore().loadTitheAmount() ?? 5.0`, matching every display surface.
3. **🔴 Orphaned auto-dismiss timer could eject a new session.** `ConsequenceConfirmationView` spawned an unstructured `Task` in `.onAppear`; after a manual "Continue," the surviving timer fired `dismiss()` again up to 8s later — `returnToIdle()` is unconditional and would yank a just-started session back to idle and clear the consequence dedup guard. **Fix:** timer moved to the `.task` modifier (auto-cancels on teardown) with an explicit `Task.isCancelled` guard (a cancelled `try? Task.sleep` falls through), plus an idempotency guard in `dismiss()` on the `.confirmed` phase.
4. **Completed Algorithm Audits were silently discarded on save failure.** `completeAudit` logged a failed `context.save()` then unconditionally wiped all in-memory audit state (up to 7 platforms × 4 questions + commitments); the UI proceeded as if it succeeded. **Fix:** state resets only on success; the built object graph is retained for a dedup-safe retry (`pendingPersistAudit` — retry re-saves rather than rebuilding, preventing double-insert); `cancelAudit` deletes the pending inserts so an unrelated later `save()` can't commit an abandoned graph; both call sites (`AuditRetakeView`, `AuditOnboardingView`) now surface a "Couldn't save your audit" alert with Try again / Discard.
5. **Missing `@MainActor` on three `@Published` state machines** — `SessionService` (drives every fullScreenCover), `FocusAuthorizationService` (gates the blocking re-auth modal), `AuditService`: 13 of 16 published services were isolated; these three relied on caller discipline with no compiler enforcement. Annotated (plus `FocusAuthorizationServiceProtocol`); three test classes annotated to match. Zero behavior change, compiler-enforced hardening.
6. **Force-unwrap elimination:** `DonationService.donateURL` (2× on the money path → guarded `URL?`), `HabitRecommendationEngine` (11 forced dictionary subscripts → default-subscripts). Remaining `!` in app code is provably-safe static-identifier usage (HealthKit type IDs); test-target counts documented (`try!` ×9, `!` ×82 — acceptable in tests).
7. **Sign-out kept notifications alive.** Nothing cancelled scheduled locals on sign-out — a signed-out user kept receiving weekly summaries/audit check-ins. `NotificationService.cancelAll()` (previously dead code — rescued) is now wired into the Settings sign-out action.
8. **Silent-failure logging added** (no API changes): `ConsequenceStore.append/update` encode failures (callers proceed to "confirmed" UI — divergence is now diagnosable), `KeychainService` save encode failures, TitheApp's dual-write `try? save` and schedule-fetch `try?` (now do/catch + log with degradation notes).
9. **Migration duplicate-on-retry edge.** A failed migration save left inserts lingering in the shared `mainContext`; a later unrelated save could commit them while the sentinel stayed unset → next-launch retry duplicated history. `context.rollback()` added to both catch paths.
10. **`SessionHistoryView` masked fetch failures as "No sessions yet."** SwiftData fetch errors now set a distinct error state with retry, styled to the screen's idiom.

**Investigated and cleared (documented so they aren't re-flagged):** the TitheApp fresh-`SessionStore()` dual-write suspicion (write-before-publish ordering makes it sequential, not racy); `DonationState` custom equality (covers all cases); the 3-instance `ConsequenceStore` pattern (stateless stores re-read UserDefaults per call; benign today — see Break Risks for the real fragility).

### Security Issues (by severity)

**🔴 CRITICAL: none found.**

**🟡 MEDIUM — fixed in-line:**
- `.privacySensitive` was absent app-wide, violating the standing SSN rule — added to `Screen9A_KYCCollection` (address/DOB/SSN-last-4) and `Screen9B_LinkAccounts` (institution/account/mask) so App Switcher snapshots redact them.
- `ScheduleEditorView.redirectAmount` was the only unbounded money input — clamped to the product's 1…100 (server cap `MAX_TRANSFER_AMOUNT=100` independently verified at `backend/functions/index.js:609`).

**🟡 MEDIUM — founder-gated (see Decisions Required):** no Dwolla webhook endpoint (failed/returned ACH discovered only by polling); no per-user velocity limit on `initiateDwollaTransfer`; `firebase-admin` major bump for 14 transitive npm advisories; owner-writable `consequences`/`sessionEvents` docs feed an unvalidated public stats shard (social-proof integrity, not money).

**🟢 LOW — documented:** free-text length caps on three local-only fields; invite-token per-uid throttle (entropy already adequate, ~71 bits); `SessionIntentInput.sanitize()` has no live call site yet — must be wired when the "why" input ships; `backend/functions/.env` local-disk hygiene (verified gitignored and absent from all git history).

**Verified controls (checked, present, correct):** Plaid webhook JWS (ES256-only, replay guard, raw-body hash, fails closed); server-side $100 cap + per-session idempotency keys; firestore.rules money-field blocklist complete; `transfers`/`plaidItems`/`consents`/`integrations` client-write-denied; auth guard on all 15 callables; Plaid/Google tokens never sent to client; uid always from `request.auth`; SSN is last-4 only, pass-through, never persisted or logged (client and server verified); Keychain `WhenUnlockedThisDeviceOnly` with masked display data only; no hardcoded secrets; ATS defaults intact on all four targets; no `http://`; deep links non-privileged and state-gated; early exit requires a deliberate slide gesture with the amount displayed.

### Missing Pieces Resolved

- TODO/FIXME/HACK inventory: **zero actionable markers repo-wide** — nothing to resolve.
- Missing view-states: SessionHistoryView error state added (above). Two agent-flagged items were **downgraded with rationale**: HabitsView "loading skeleton" (SwiftData `@Query` on a local store is synchronous at first render — no observable gap; a skeleton would be speculative chrome) and DashboardView audit-card error chrome (the card hiding on a failed fetch is defensible graceful degradation for a secondary card on the primary surface).
- Feature flags: all `#if DEBUG` correctly gated; both `#available(iOS 17.2)` checks are live fallbacks; no dead branches.
- Missing-call bugs found via "dead code" analysis: `cancelAll` (fixed, above) and the **webhook re-link surface** — `BankConnectionService.needsRelink` is set by the Plaid-webhook poll but **no UI consumes it**; a webhook-flagged broken bank connection is invisible until a settle attempt independently fails pre-flight. Documented in-code; belongs in the redesigned Profile "Your Redirect" section.
- SDKs: firebase-ios-sdk 11.0.0 current; plaid-link-ios 5.6.1 one major behind (upgrade = dependency change → Decisions Required).
- 107 hardcoded UI-chrome strings outside CopyBank + no localization infrastructure — inventoried; recommend migrating per-screen during the redesign wiring (mass-migrating screens that are about to be rebuilt is churn).

### Data Architecture Changes

The four-layer persistence reality is **coherent** — each layer earns its place: App-Group UserDefaults stores (canonical runtime state; required for extension cross-process reads; uniform injectable-defaults repository pattern), SwiftData (history/audit/habits; sentinel-guarded migrations now hardened with rollback), Keychain (masked bank display data only), Firestore (server-authoritative money rail). Changes made: migration rollback hardening; dual-write failure logging; the `$0`/SSoT read-path fixes. **Goal-data single-source-of-truth verified clean:** `OnboardingState.didSet → OnboardingStore` is the only write path for method/amount/benchmarks; the audit closed the one divergent read path.

**Assessed and recommended against (now):** the task's Model→Repository/Service→ViewModel→View restructure. The current Model→Store(Repository)→Service(domain observable)→View architecture is SwiftUI-native and testable (340 tests); no found defect would be fixed by inserting a ViewModel layer, and doing so mid-redesign would collide with the designer's in-flight rebuild. Recommended: adopt per-screen ViewModels opportunistically during redesign wiring. No prop-drilling >3 levels exists; the real smell is 16 environment objects on the Gate-4 TabView (documented).

**No SwiftData schema changes were made** (constraint: migrations require approval). Dormant-risk items for the next schema revision are listed under Decisions Required.

### Break Risks (unresolved — requires human decision)

1. **Settlement stale-closure write (money-path).** `SettlementService.settleCharity`→`settleSavings` writes via `consequenceStore.update(id:) { _ in updated }` — a wholesale replacement computed before an `await`. Safe today only because poll-eligible (`transferStatus == "pending"`) and settle-eligible (`isOutstanding`) are disjoint record states and all writers are MainActor-serialized — an invariant no compiler enforces. Verified NOT currently exploitable (the reviewing agent's "confirmed data loss" was downgraded on deep-read). One-glance fix: convert to a fresh-transform closure with identical business values + share one injected `ConsequenceStore` instance.
2. **Gate-4 TabView identity recreation tears down presented covers** and never re-presents already-true bindings (the mechanism behind the audit's own capture-tooling saga; the session-phase hook's 0.6s deferral comment documents the same trap). Affects all seven covers equally; production flows set presentation state on user action, well past startup flicker — but a mid-flow gate flip (e.g., subscription state change during an open donation) would drop the cover. Post-launch: switch gates to overlay/opacity switching, or re-present on identity change.
3. **No Dwolla webhook** — transfer failures/returns/reversals surface only via foreground polling; a failed ACH can sit "pending" indefinitely if the user doesn't reopen the app. Fix plan documented (mirror the proven `verifyPlaidWebhook` HMAC pattern); needs Dwolla webhook-secret config + deploy.
4. **`UserProfile` stale-copy fields** (`titheAmount`, `titheMethod`, benchmarks, session aggregates) — migration-seeded, never updated, verified unread by live logic. Drop at the next schema rev (migration) or wire updates.
5. **Frozen typo'd key** `"tithe.session.titheMMethod"` — already guarded by a warning comment; rename only via keyed migration.

---

## Phase 2: UX Findings

Method: 23 state-driven simulator captures (fresh erase → cold launch → all onboarding screens → core-loop covers → donation hand-off), archived in the session scratchpad (`s7-shots/`); evaluated against the five HIG criteria; builds on the prior 25-screen audit whose Track A/B fixes already addressed contrast, touch targets, VoiceOver, and Reduce Motion.

### New User Flow Issues Fixed

1. **Dashboard consequence preview read "$0 to savings if you break early"** for any user without a stored amount — on the exact line that frames the commitment before "Begin." Now reads through the store with the $5 default (same fix family as the Phase-1 money bug).
2. **Icon-only tab bar** (`house` / `person.2`, no labels) — discoverability and VoiceOver gap, and the one rubric criterion the current root failed. Labels added from the locked CopyBank navigation strings (Dashboard / Community).
3. *(Phase-1 fixes with direct UX surface: the restored charity hand-off; audit save-failure retry alert; session-history error state.)*

### New User Flow Issues Documented (requires design decision)

- **Path-choice screen (05):** the disabled CONTINUE pill floats over the third card (Philanthropy), reading as "this option is disabled." Clearance and fade tokens are correct; it's the disabled-pill-over-busy-content composition. The screen is being rebuilt in the Bright Studios redesign — flagged for the designer with the capture (`05-redirect.png`) rather than churning `SolidPill`'s global disabled style now.
- "savings"-wording-under-charity observed in captures is a capture-hook artifact (property observers don't fire in init) — verified NOT a product bug; live flows write the method key correctly.
- Strong-pass screens worth preserving through the redesign: the cold-open thesis ("NO ACCOUNT NEEDED YET." pre-empting signup anxiety), the Family Controls priming (WHAT IT DOES / WHAT IT CAN'T table + "Not now" escape), the stake screen's "Enough to sting. Not enough to break you." framing, and the exit-confirm money gate ($ amount + destination + settle timing + "You set this consequence. We're just keeping your word.").

### Growth + Feature Opportunities

**Near-shippable (partial form exists):**
- **Clarity tab** — Goals, Patterns, and Accumulation/Projection engines are built and fully tested; they await only the designer's screens and wiring (the staged 5-tab root exists).
- **Community V2** — the entire social backend (aggregate stats, friends, invites, anti-spoof rules) is code-complete behind the V1 coming-soon card; cutover is swapping one view back in.
- **Session-intent ("why") input** — engine + sanitization + dashboard subline built and tested; needs one text field (wire `sanitize()` at entry).
- **Fitness unlock ring** — live HealthKit progress-ring prototype built; needs visual finalization.
- **Webhook re-link banner** — flag plumbing exists end-to-end; needs one Profile/Settings surface.

**Missing patterns common to habit/focus apps (all greenfield — zero WidgetKit/ActivityKit/TipKit/AppIntents in the codebase):**
- **Live Activity + Dynamic Island for the active session** — the highest-leverage addition for a focus app: the countdown and stake visible without unlocking into the phone (which is the product's whole point). Pairs naturally with the existing App-Group state the extensions already share.
- **Home-screen widget** — accumulated total / "hours reclaimed" (the dashboard's retention mechanic) as ambient presence.
- **App Shortcuts / Siri** ("Start a 25-minute session") via App Intents.
- **TipKit** for progressive feature discovery (Audit, Schedules, Ledger) instead of onboarding load.
- Streaks were **considered and deliberately rejected** by founder decision (consistent with the Algorithm Audit's own critique of streak mechanics) — noted so it isn't re-proposed.

**Platform modernization (post-launch):** `@Observable` migration (finer-grained invalidation than `ObservableObject` — relevant given 16 env objects on the root); SwiftData `#Index`/`#Unique` when the target moves to iOS 18; consider making SwiftData the single session-history source once extensions no longer need UserDefaults reads.

**Retention/drop-off observations:** the two riskiest funnel cliffs are KYC (Screen 9A) and bank linking (9B) — both now snapshot-redacted but still the longest asks; the brief's 10-screen onboarding rebuild should keep the "NO ACCOUNT NEEDED YET." principle as late-as-possible commitment sequencing. The 5-minute donation timeout auto-records `.owed` — with the hand-off now actually presenting, monitor whether 5 minutes is enough for real-world Apple Pay donations.

---

## Change Log

Every file modified by this audit (vs `09c1594`). Pre-existing working-tree changes excluded and noted at bottom.

| File | Change |
|---|---|
| `Tithe/TitheApp.swift` | Donation hand-off cover (background-hosted); tab labels; do/catch + logging on dual-write save and schedule fetch |
| `Tithe/Views/SafariView.swift` | Delegate/Coordinator with `onFinished` (Close = exit semantics); `DonationOpenFailedView` fallback |
| `Tithe/Services/DonationService.swift` | `donateURL → URL?` (force-unwraps removed); live-mode contract comments; DEBUG capture hook (`TITHE_DONATION_MODE/_PHASE`) |
| `Tithe/Services/SettlementService.swift` | settleCharity presentation-contract comment corrected |
| `Tithe/Services/SessionService.swift` | `@MainActor`; 2× amount reads → store + default; dead methods removed |
| `Tithe/Services/FocusAuthorizationService.swift` | `@MainActor` (class + protocol) |
| `Tithe/Services/AuditService.swift` | `@MainActor`; completeAudit persist-retry machinery (no data loss on save failure); cancelAudit pending-insert cleanup; dead method removed |
| `Tithe/Screens/AuditRetakeView.swift` / `AuditOnboardingView.swift` | Save-failure alert (Try again / Discard) wired to the Bool result |
| `Tithe/Views/ConsequenceConfirmationView.swift` | `.task`-scoped auto-dismiss + cancellation guard + idempotent dismiss |
| `Tithe/Services/HabitRecommendationEngine.swift` | 11 forced subscripts → default-subscripts |
| `Tithe/Services/ConsequenceStore.swift` | Encode-failure logging (append/update) |
| `Tithe/Services/KeychainService.swift` | Encode-failure logging (both save paths) |
| `Tithe/Services/SwiftDataMigrationService.swift` | `context.rollback()` in both failure paths (duplicate-on-retry fix) |
| `Tithe/Screens/SettingsView.swift` | Sign-out cancels all scheduled notifications |
| `Tithe/Services/NotificationService.swift` | 6 unwired methods + orphaned constants removed; `cancelAll` rescued + documented |
| `Tithe/Services/BankConnectionService.swift` | Dead relink trio + `liveFetchRelinkToken` removed; `needsRelink` missing-consumer warning added |
| `Tithe/Services/ScheduleService.swift` | Dead `extendActiveSessionIfNeeded` removed |
| `Tithe/Services/LinkedAccountStore.swift` | Dead `loadSource`/`clearAll` removed |
| `Tithe/Views/FitnessExitDecisionView.swift` | Dead `clearDebt` removed |
| `Tithe/Design/AppDesignSystem.swift` | Dead `staggerDelay` removed (`staggerStep` kept — 2 live users) |
| `Tithe/Design/TitheDesignSystem.swift` | Dead `suedeEnter` removed |
| `Tithe/Components/TemperatureWash.swift` | Dead TempPhase/temperatureWash/BreathingWash removed; CommitmentCover kept; rename note |
| `Tithe/Components/TitheScreenWrapper.swift` | Preview removed; `TitheOnboardingScreen` **kept** (live via Quiz — scan misflag corrected) |
| `Tithe/Components/TitheSelectionPill.swift` | Dead `TitheSelectionCard` removed |
| `Tithe/Components/TitheSuedeControls.swift` | Dead SuedeRadioCard/Label/SuedeField + previews removed; SuedeInfoSheet kept |
| `Tithe/Components/AppControls.swift` | Dead DestinationCard/EmptyState/Wordmark removed |
| `Tithe/Views/TermsOfServiceView.swift` / `PrivacyPolicyView.swift` | Unused WebKit imports removed |
| `Tithe/Models/StartingSchedule.swift` | Shared `Date.formattedTimeRange(to:)` (cached formatter) |
| `Tithe/Screens/Schedules/StartingScheduleFlowView.swift` / `ScheduleListView.swift` | Delegate to the shared formatter |
| `Tithe/Screens/Schedules/ScheduleEditorView.swift` | Amount clamped 1…100 |
| `Tithe/Screens/Screen9A_KYCCollection.swift` / `Screen9B_LinkAccounts.swift` | `.privacySensitive()` |
| `Tithe/Screens/SessionHistoryView.swift` | Fetch-failure error state + retry (distinct from empty) |
| `Tithe/Screens/DashboardView.swift` | Consequence-preview amount via store + default |
| `TitheTests/{FocusEnforcement,SessionService,ShieldBranding}Tests.swift` | `@MainActor` annotations (isolation ripple) |
| **Deleted:** `HomeView.swift`, `AuditQuiz.swift`, `AuditSwipeCard.swift`, `TitheInfoSheet.swift` | + pbxproj refs removed |
| `.gitignore` | `Tithe 2026-06-11 10-05-43/` (15MB Organizer export kept on disk per founder) |
| `Tithe.xcodeproj/project.pbxproj` | 4 file-reference removals |

*Pre-existing, not from this audit:* `TitheTests/SettlementServiceTests.swift` (+11, `authorizationText` mock — coherent with shipped API, passes) and the `.gitignore` `.gstack/` line.

---

## Decisions Required

1. **Deploy a Dwolla webhook endpoint** (failed/returned/reversed ACH currently discoverable only by foreground polling). Plan: mirror `verifyPlaidWebhook`'s HMAC verification; subscribe `transfer_completed/failed/cancelled`. Needs webhook secret + deploy. *(Security 🟡 #3)*
2. **Per-user velocity limit on `initiateDwollaTransfer`** (today: per-call $100 cap + per-session idempotency only; balance check is non-blocking on error). *(Security 🟡 #4)*
3. **Settlement store hardening** (fresh-transform closure + single shared `ConsequenceStore` instance). Logic-preserving two-line change on the money path — awaiting your sign-off per the standing money-rail rule. *(Break Risk #1)*
4. **`firebase-admin` 13→14 major bump** to clear 14 transitive npm advisories (breaking-change upgrade → needs its own regression pass).
5. **Plaid LinkKit 5.6.1 → 6.x** (one major behind; dependency change requires approval).
6. **Public stats shard integrity** — owner-writable `consequences` docs can inflate the community total; validate server-side or move record-creation server-side. Product-priority call.
7. **Next SwiftData schema rev (V4)**: drop the stale `UserProfile` copy fields; optionally rename the frozen typo'd key via keyed migration. Requires a migration → your approval.
8. **Gate-architecture follow-up** (cover teardown on TabView recreation) — post-launch refactor candidate. *(Break Risk #2)*
9. **Webhook re-link UI surface** — where should the "bank connection needs re-linking" prompt live? Natural home: the redesigned Profile "Your Redirect" section (designer input).
10. **String centralization + localization** — approve per-screen CopyBank migration during redesign wiring; decide whether i18n is on the roadmap (currently zero infrastructure).
11. **New microcopy written by this audit** (audit save-failure alert, donation-failure fallback, session-history error state) — hardcoded to match app convention; route through CMO/CopyBank when convenient.

---

*Verification trail: four fix batches, each gated on the full 340-test suite; the P0 charity fix additionally verified visually on simulator (fresh-erased device, live-mode URL flow). All simulator captures archived in the session scratchpad (`s7-shots/`, 23 images + regression shots). DEBUG capture hooks added during verification (`TITHE_DONATION_MODE`, `TITHE_DONATION_PHASE`) follow the existing `TITHE_*` env-hook convention and are removed by the ios-clean pass.*
