# Launch readiness score — run 2026-09-19 for 2026-09-20

As of `68caea2` (`redesign-2026-09`, clean tree). Bar: the founder's goal, verbatim: "get Tithe launch ready against the benchmark of being #1 in is app store category". No build, simulator or test was run. Gate result is **borrowed** from `.superpowers/sdd/2026-09-19-redesign-flag-release/ks-restore-gates-report.md:49` (iOS 2597 executed / 0 failed, backend 130/0, ship check PASS, Release build clean). Labels: **V** verified-in-code, **D** asserted-by-document, **N** not-checked. Sibling memory: `tithe-token-migration` does not exist; `tithe-qa` carries no current baseline. Neither was used.

## Two new findings no gate can see (both V)

| # | Finding | Evidence |
|---|---|---|
| N-1 | **The app has no HealthKit entitlement. Fitness cannot work in any non-Debug build.** `Tithe/Tithe.entitlements:3-16` lists family-controls, app group, associated domains, Sign in with Apple, and nothing else; `git log -S developer.healthkit` finds no commit that ever added it. The signed device build of 2026-09-17 carries the same set (`Tithe.app.xcent`, Debug-iphoneos, no healthkit key). The Release arm calls `requestAuthorization` (`HealthKitService.swift:245`), which Apple refuses without the entitlement; the catch arm sets `isAuthorized = false` (`:258-262`). | V; on-hardware result N |
| N-2 | **The "377 calories is real Health data" correction is wrong.** Every Health read is `#if DEBUG`, not simulator-only (`HealthKitService.swift:224, 301, 335, 370`); the mock is `347 + 30 per tick` (`:645-650`), so 377 is the second mock tick. `QA-FINDINGS-BUILD29.md:233` and FD-108 both record it as proof that Health is authorised and flowing on the founder's phone. Build 29 was a Debug build. No Release Health read has ever run anywhere. | V |

## Scores

| # | Dimension | Score | Status | What a category leader does at launch |
|---|---|---|---|---|
| 1 | Crash and trap safety | 72 | WARN | Ships with no state a member cannot leave. |
| 2 | Money-path truth | 60 | FAIL | Every sentence about money matches what the server does that day. |
| 3 | App Review risk | 45 | FAIL | Meets 3.1.2 on the purchase screen and gives Review a path that works in the submitted binary. |
| 4 | Accessibility | 58 | FAIL | Honours the system text size and labels every control (HIG). |
| 5 | Design system and brand voice | 95 | PASS | One token layer, one voice. |
| 6 | Test and gate health | 84 | WARN | Tests exercise the configuration that ships. |
| 7 | Performance and battery | 78 | WARN | No unbounded growth, compressed photography. |
| 8 | Observability | 55 | FAIL | Reads activation and first-purchase on day one, privacy-safe. |
| 9 | Launch operations | 40 | FAIL | Backend, DNS and store package are live before the binary is cut. |

**Overall: 65 (FAIL band).** Trend: no numeric baseline, since the 2026-09-18 run was a critical-path audit (verdict NOT READY). Against its three poles: (1) live linking, **closed in source** (`8957178`, `63e8232`, `dd37e17`; D), not deployed; (2) hardware walk, **unchanged**; (3) App Store package and signed archive, **unchanged**. Two blockers added (N-1, and 3.1.2 below).

## Evidence and fixes

### 1. Crash and trap safety (72)
| Item | Status |
|---|---|
| `fatalError` x3, all unrecoverable configuration: `AppGroup.swift:20,30`, `ModelContainerLoader.swift:179` (after five recovery rungs) | V |
| `try!` x2 on float-free Codable: `IntentionStore.swift:68`, `ScheduledOccurrenceStore.swift:65` | V |
| `MainActor.assumeIsolated` x2 (`TitheApp.swift:233,255`); callers are main-actor, including the background task (`:363`) | V |
| 20 force unwraps, all static literals or HealthKit identifiers; `QuizViewModel.swift:59` guarded by its `where` | V |
| Open traps: FD-103 silent disabled Start (`SessionSetupView.swift:130-137,715`); FD-108; FD-120(i) earn-back resumes `.active`; FD-121(b),(c); N-1 leaves a Fitness obligation unverifiable | V / D |

Fixes: N-1 entitlement (ENG + FOUNDER capability); FD-108 Health request at setup (ENG, in work order); FD-103 reason line (FOUNDER string).

### 2. Money-path truth (60)
| Statement | Truth | Status |
|---|---|---|
| Same-day transfer is witnessed | Source yes (`b82c614`, `ef24b7c`, `47f6f83`); deployed server still answers no match. `DEPLOYED.md` has no stamp after 2026-08-23 | D |
| "Fourteen days free… Start the trial" (`PaywallScreen.swift:120,141-142`) | Unconditional. `SubscriptionService.swift:208-220` computes `isEligibleForTrial`; only the old `PaywallView.swift:183` reads it. A returning member is promised a trial StoreKit will not give | V |
| "Your Tithe invests into your own financial future." (`OnboardingContentBlocks.swift:40`) | Launch is savings-only (FD-27, FD-124(h)) | V |
| "Transfer pending" (`ConsequenceScreens.swift:281`, `ObPendingScreen.swift:147`) | No transfer exists until the member makes one | V; founder copy |
| FD-40 claim failure | Notice draws on six surfaces (fix plan A); the fulfil failure draw is still open | D |

Fixes: functions deploy (FOUNDER); trial-eligibility gate (FOUNDER string, then ENG proposal, StoreKit hard gate); "invests" ruling (FOUNDER).

### 3. App Review (45)
| Guideline | State | Status |
|---|---|---|
| 3.1.1 restore | Present (`PaywallScreen.swift:131`) | V |
| 3.1.2 | Price, period, renewal on screen (`:118-120`). **No Terms or Privacy link on the paywall or anywhere before purchase**: only `SettingsView.swift:1280,1286` and the lapsed-gate `PaywallView.swift:95,100`; `LegalConsentView` has zero callers | V |
| 5.1.1(v) deletion | `SettingsView.swift:417-436` → `AuthService.swift:249-254`; real-account walk never run | V / N |
| 4.8 | Apple only | V |
| 2.1 | 35 stand-in grounds, two with third-party signage, three with banknotes (FD-124(f)); Fitness dead (N-1); "Four questions" asks three (`AuditIntroScreen.swift:69`) | V / D |
| 5.1.2 | Manifest declares name, email, user ID, crash, product interaction, other financial, fitness; tracking false (`Tithe/PrivacyInfo.xcprivacy`). Consistent after Identity was dropped; whether fitness data leaves the device is N | V / N |
| Family Controls | Four entitlement files carry it; distribution approval per bundle unproven until an App Store-signed archive | V / N |
| HealthKit strings | Truthful against `readTypes` (`Info.plist:34-37`, `HealthKitService.swift:169-174`); entitlement absent | V |
| Reviewer path | `REVIEWER_UID` is an email account (`index.js:10-26`); the app has no email sign-in, so it is unreachable. Notes (`03-APP-REVIEW-NOTES.md:76-124`) send Review to Fitness "no bank link required", to Plaid sandbox `user_good` (Release is production, `PlaidConfiguration.swift:11-17`), to Dwolla, "Start Focus" and "Take My Tithe": none exist | V |

Fixes: paywall legal links (FOUNDER word, shipped precedent `PaywallView.swift:95-100`); rewrite review notes for this binary (ENG draft, FOUNDER send); photography (FOUNDER).

### 4. Accessibility (58)
| Item | Status |
|---|---|
| Text ceiling `.large` (`TitheApp.swift:1321`): Larger Text does nothing; fallbacks unreachable (FD-125(b)). Founder-ruled | V |
| Contrast, computed: cream `F5F1EA` on `1A1211` at 1.0 / 0.70 / 0.62 / 0.55 = 16.4 / 8.4 / 6.8 / 5.6; on tile `241A18` 15.1 / 8.0 / 6.5 / 5.4. Light `ink45` on skye = 4.40, under 4.5. Photograph grounds cannot be computed | V |
| `GrainLayer` tiles `Image("SuedeGrain")` with no hidden trait (`TitheGroundScreen.swift:216`); 11 of 26 Home stops are texture (FD-86) | V / D |
| Hold button has an assistive action (`TitheHoldButton.swift:192-198`) | V |
| No tap-target lint remains (FD-125(a), `RedesignDesignLinterTests.swift:308-313`) | D |
| Reduce Motion read in 54 files; no spring or `repeatForever` in redesign folders | V |

Fixes: hide GrainLayer (ENG, 0.5h); restore the 44pt lint (ENG); VoiceOver pass on the 09-24 walk (FOUNDER).

### 5. Design system and brand voice (95)
Screens/Views/Components: `Color(hex:` 9 (redesign 0), `.custom(` 49 (redesign 36, inside primitives), `.system(size:` 72, `.shadow(` 9 (redesign 2), frozen-layer references 0, token references 2362, giving 94%. Voice: 1723 strings, 1 member-facing em dash (`CopyBank.swift:1157`), 0 exclamation marks, 4 banned words ("Nothing owed" at `CopyBank.swift:1755` and `FitnessExitDecisionView`; "Purchase Failed" twice), giving 99.7%. No prior number to trend. All V. Every fix is copy (FOUNDER) or the paused token plan.

### 6. Test and gate health (84)
Borrowed 2597/0 and 130/0 (D). 173 test files, 2527 `func test` (V). Digest pin covers 11 money files (`MoneyPathDigestPinTests.swift:22-36`). Orphan tripwire landed; two orphans allow-listed (FD-125(i)). Gaps: no test ties entitlements to linked frameworks (why N-1 survived); no HealthKit Release arm has ever executed; no production Plaid witness run; live App Store Connect products N.

### 7. Performance (78)
One per-second timer (`SessionService.swift:1495`); listeners removed (`CommunityService.swift:95-97,235-242`); `SessionStore.sessions` append-only (`SessionStore.swift:18`, FD-120(l)); asset catalogue 54 MB, 18 PNGs over 2 MB at 1024x1536; GrainLayer draws rows x columns images per screen. All V.

### 8. Observability (55)
Crashlytics collects in Release (`TitheApp.swift:84-87`); dSYM phase present (`project.pbxproj:2371-2391`); Release is `dwarf-with-dsym` (`:3281`); never proven on an archive (N). Analytics is off (`GoogleService-Info.plist:19-20`); the only funnel data is `ConsequenceTelemetry` counters (session start, fired, outcome). Activation, paywall and first settle are unreadable on day one. Adding events changes the privacy label: FOUNDER. Silent pre-sign-in log stands (FD-125(d)).

### 9. Launch operations (40)
Open, all founder or external: functions deploy; FD-126 DNS, hosting, Apple CDN; `savingsEnabled = true`; PNC and Navy Federal; photography by 09-23; signed archive; branch push; HealthKit capability; 30 unchecked PRE-SHIP items (V count; grouping unchanged from the 09-18 audit §3, plus one new item: HealthKit capability).

| Date | Eng | Founder |
|---|---|---|
| 09-20 | N-1 entitlement and tripwire; review-notes draft; GrainLayer | DNS and hosting; functions deploy; HealthKit capability |
| 09-21 | FD-108; paywall links proposal; trial-gate proposal | Rule links, trial string, "invests", FD-103 line |
| 09-22 | FD-103; F-8; "Four questions"; tap lint | `savingsEnabled`; Plaid re-requests |
| 09-23 | Signed archive support | Photography; **Release-config** archive |
| 09-24 | Standby | Hardware walk, Release config only |
| 09-25 to 09-26 | Fix wave | Deletion walk; production witness |
| 09-27 | | ASC: label, products, notes, screenshots |
| 09-28 | | Submit |

## Verdicts
| Question | Verdict |
|---|---|
| Ready for the 2026-09-24 hardware walk? | **Only if** DNS, the functions deploy and the HealthKit entitlement land by 09-22, and the walk is a Release-configuration build. A Debug build shows mock Health and a mock bank and proves nothing. |
| Ready to submit 2026-09-28? | **NOT READY today.** Reachable with zero slack; rows 1 to 4 below are all required. |
| Most likely rejection today | **Guideline 2.1**: the review notes steer Review to a Fitness path that cannot obtain Health access and to sandbox credentials the binary does not accept. Second: 3.1.2, no Terms or Privacy link at purchase. |

## Top ten engineering actions inside the freeze
| # | Action | `file:line` | Hours | Founder word first |
|---|---|---|---|---|
| 1 | Add the HealthKit entitlement and a tripwire tying entitlements to linked frameworks; correct the "377" record | `Tithe/Tithe.entitlements:3`; `project.pbxproj:1265`; `QA-FINDINGS-BUILD29.md:233` | 2 | Yes (capability) |
| 2 | Terms and Privacy links on the redesign paywall, shipped labels | `PaywallScreen.swift:124-131` | 2 | Yes |
| 3 | Rewrite review notes for this binary | `03-APP-REVIEW-NOTES.md:76-124`; `AppStoreMetadata.md:286-311` | 2 | Yes (send) |
| 4 | Gate trial wording on `isEligibleForTrial` (staged proposal) | `PaywallScreen.swift:118-120,141-142` | 3 | Yes (string) |
| 5 | Request Health when Fitness is picked at setup | `SessionSetupView.swift:140`; `HealthKitService.swift:223` | 3 | No (addendum 13) |
| 6 | Reason for the disabled Start | `SessionSetupView.swift:130-137,715` | 3 | Yes (string) |
| 7 | Hide GrainLayer from VoiceOver | `TitheGroundScreen.swift:216-225` | 0.5 | One word (FD-86) |
| 8 | Row label from the block's hour (F-8) | `RedesignScheduleRowMapping.swift:28` | 1 | No |
| 9 | "Four questions" count truth | `AuditIntroScreen.swift:69` | 1 | Yes (string) |
| 10 | Restore the 44pt tap-target lint | `RedesignDesignLinterTests.swift:308-313` | 2 | No |
