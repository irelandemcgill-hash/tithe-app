# Launch readiness score — run 2026-09-20 for 2026-09-21

As of lane code `024bf62`, gate commit `fa6aa4a`, HEAD `8d6b8f1` (`redesign-2026-09`, clean tree). Previous run: `.planning/audits/2026-09-20-launch-readiness-score.md` (65, as of `68caea2`; 135 commits ago: `Tithe/` +1984/-179 in 46 files, `backend/` +733/-15, `TitheTests/` +3782/-28). Same nine dimensions, same scale, same arithmetic (unweighted mean).

**Nothing was built, run, deployed or edited for this report.** The gate result is **borrowed** (`scripts/ship-check-history.md`, last entry: PASS at `fa6aa4a`, iOS 2744/0/4 skipped, backend 153/153, Release build). The only commands run against the outside world were `dig` and `curl`, as instructed. Labels: **V** verified-in-code or observed by me today, **D** asserted by a document, **N** not checked.

**Sibling memory.** `tithe-token-migration` memory does not exist (scanned directly). `tithe-qa` memory carries a 506-test baseline from July and a 2506 floor it labels as someone else's: stale, not used.

## Scores

| # | Dimension | Last | New | Status | Move |
|---|---|---|---|---|---|
| 1 | Crash and trap safety | 72 | 80 | WARN | +8 |
| 2 | Money-path truth | 60 | 70 | WARN | +10 |
| 3 | App Review risk | 45 | 62 | FAIL | +17 |
| 4 | Accessibility | 58 | 68 | FAIL | +10 |
| 5 | Design system and brand voice | 95 | 95 | PASS | 0 |
| 6 | Test and gate health | 84 | 88 | WARN | +4 |
| 7 | Performance and battery | 78 | 78 | WARN | 0 |
| 8 | Observability | 55 | 60 | FAIL | +5 |
| 9 | Launch operations | 40 | 46 | FAIL | +6 |

**Overall: (80 + 70 + 62 + 68 + 95 + 88 + 78 + 60 + 46) / 9 = 647 / 9 = 71.9, reported as 72. WARN band (70 to 89). Last run: 587 / 9 = 65.2, reported as 65.**

Read the band with care. The mean crossed 70 on fixes that exist **in source only**. Four dimensions are still FAIL on their own, nothing is deployed, and no screen past sign-in has been seen on hardware in Release. **Verdict for a 2026-09-28 submission: NOT READY today; still reachable, still zero slack.** Every remaining blocker is a founder action, a founder decision or external.

### The five blockers carried from last run

| # | Blocker (last run) | Today | Label |
|---|---|---|---|
| 1 | No HealthKit entitlement | **Closed in source.** `Tithe/Tithe.entitlements:15`; commit `e3d2b8f`; tripwire `RedesignFlagPinTests.swift:165-171`. The capability on the App ID and a signed build carrying it: N | V / N |
| 2 | Paywall: no Terms or Privacy link, unconditional trial | **Closed in source.** Links row always drawn (`PaywallScreen.swift:162-167, 345-357`), wired to sheets (`RedesignPaywallFlow.swift:60-62`); trial wording gated (`PaywallScreen.swift:234-237, 249-257`) on the live value (`RedesignPaywallFlow.swift:60`) | V |
| 3 | Review notes false for this binary | **Drafted, not sent** (`2026-09-20-app-review-notes-DRAFT.md`, as of `70f315c`; 34 commits to `Tithe/` and `backend/` since). Old notes still the only ones on record with Apple-facing status | D |
| 4 | Nothing deployed; DNS absent | **DNS half-moved, deploy unmoved.** See dimension 9 | V |
| 5 | No App Store-signed archive | **Unchanged** | D |

## Evidence by dimension

### 1. Crash and trap safety: 72 → 80
**Moved it (all V in source, none seen on Release hardware, so partial credit):**
- HealthKit entitlement present, with a tripwire that dies if it is removed (above).
- Fitness start asks for Health before it starts; the commit step re-checks (`SessionSetupView.swift:955-971`; `RedesignSetupFlow.swift:128-137` switches on `.begin / .connectHealth / .screenTimeGate`). "Start reclaiming" no longer sits silently disabled (FD-103(a)).
- Path-choice back arrow wired (`RedesignOnboardingContainerView.swift:68-71`, U-2). Sign-in Back no longer disabled while working (D, STATUS stamp 1). Onboarding resumes at the path screen after a relaunch (`30e48d7`, commit verified; behaviour D).
- Crash-site census unchanged: `fatalError` 3, `try!` 2, `MainActor.assumeIsolated` 2 live sites (`TitheApp.swift:238, 260`; the other two grep hits are comments). V.

**Holds it down:**
- **FD-140(a), staged not landed:** a Fitness session can resume UNSHIELDED after a kill on the settle screen (D, payments review). Earns nothing until converted.
- U-1 staged: "Try again" sits under the tab bar on both unreadable states and cannot be scrolled to (D; live route H). U-13 staged: the hold guards the reversible step, the irreversible one is a single tap.
- The `.screenTimeGate` arm at commit has no UI (`RedesignSetupFlow.swift:138-141` comment: "parked; a founder decision"). V.
- FD-120(i), FD-121(b),(c) from last run: not re-checked, N.
- Leg I S1 to S14 are all device-only and all unrun.

### 2. Money-path truth: 60 → 70
**Moved it (V):** trial promised only to eligible members; a price is never stated for a product that did not load (`PaywallScreen.swift:198-203`, footnote is nil without a live product); store-unreachable has its own honest state (`:283-294, 376`); Fitness reversal gives the week's break back (`024bf62`, commit verified; logic D). In source, undeployed: 60-second cooldown on the billed Plaid refresh (`backend/functions/refreshCooldown.js:37-54`), totals trigger refuses amounts outside 10 to 200 (`consequenceAmountBounds.js:23`, `index.js:898`).

**Holds it down:**
- **The deployed server still answers as it did on 2026-08-23.** `backend/functions/DEPLOYED.md` tail is a checklist of unticked boxes, no new stamp (V). Same-day witness, drop-Identity, cooldown and cap are all source-only.
- "Your Tithe invests into your own financial future." still ships (`Components/Redesign/OnboardingContentBlocks.swift:40`), launch is savings-only. V. Founder string.
- "Transfer pending" before any transfer exists (`ObPendingScreen.swift:147`, `ConsequenceScreens.swift:300`). V. Founder string.
- U-11 (mechanism explained wrongly before rightly), U-12 (7-day deadline never shown until it has passed): open, founder.
- The environment the server talks to is `process.env.PLAID_ENV` (`backend/functions/index.js:96-100`), sandbox unless it equals `production`. The deployed value is N (FD-131).

### 3. App Review risk: 45 → 62 (largest move)
| Guideline | State today | Label |
|---|---|---|
| 3.1.1 restore | Present (`PaywallScreen.swift:329`) | V |
| 3.1.2 | Links, price, period, renewal, eligibility-gated trial: **met in source** | V |
| 5.1.1(v) deletion | Path exists; a failed deletion now says so (`SettingsView.swift:443-445`, P-57 final). Real-account walk still never run | V / N |
| 5.1.2 / manifests | One `PrivacyInfo.xcprivacy` per target, six found (app, three extensions, widgets, watch) | V |
| HealthKit | Entitlement in source; usage strings truthful (last run). App ID capability N | V / N |
| Legal URLs | `https://takeyourtithe.com/privacy` and `/terms` both returned 200 today | V |
| 2.1 completeness | 35 stand-in grounds (D); "Four questions" still asks three (`AuditIntroScreen.swift:69`, V); **products not purchasable in App Store Connect makes the paywall a hard stop for Review** (D) | mixed |
| 2.1 / associated domains | `applinks:app.takeyourtithe.com` is claimed by the binary; the host serves the wrong certificate today (dimension 9) | V |
| Family Controls distribution | Unproven until an App Store-signed archive exists | N |
| Review notes | Accurate draft exists; step 9 depends on ASC products; not sent | D |

### 4. Accessibility: 58 → 68
**Moved it (V):** grain hidden from VoiceOver (`TitheGroundScreen.swift:227`); the 44pt lint is back with a named mutant and a shrink-only allow-list (`RedesignDesignLinterTests.swift:314-327, 539`); "End early" and "View terms" padded inside their labels (`HomeScreen.swift:615, 636`); selected path now carries the selected trait (`SessionLoopContentBlocks.swift:439`); the two paywall links no longer touch (`PaywallScreen.swift:347-354`).

**Holds it down:** the text ceiling is founder-ruled at 100% (unchanged, and the single largest cap on this number); disabled pill label 1.53:1 (U-9, staged); paper-ground quiet ink 3.63 and 4.49, outline borders 1.3 to 2.5 (D16, D17, D; pixels move, founder); the lint does not check `contentShape`'s `kind:` (D); no VoiceOver pass has ever run on hardware.

### 5. Design system and brand voice: 95 → 95
Recounted, Screens / Views / Components: `Color(hex:` 9, `.custom(` 49, `.system(size:` 72, `.shadow(` 9. **Identical to last run.** V. Voice: the one member-facing em dash stands (`CopyBank.swift:1157`); "Nothing owed" stands (`CopyBank.swift:1755`, `FitnessExitDecisionView.swift:245, 529`); 0 exclamation marks in the copy bank. V.
Correction to my own method: last run's "token references 2362" cannot be reproduced because the pattern was not recorded. `Tithe(Colors|Typography)\.` gives 2046 today; adding `Opacity` gives 2239; adding spacing, radius, animation and haptics gives 2877. The violation counts are the comparable series; the pattern is now saved in memory.

### 6. Test and gate health: 84 → 88
183 test files, 2748 `func test` (V, counted; was 173 / 2527). Floors `MIN_IOS_TESTS=2744`, `MIN_BACKEND_TESTS=153` (`scripts/ship-check.sh:84-85`, V). The gap that let the entitlement defect survive is closed by a tripwire. PASS at `fa6aa4a` is D.
**Holds it down:** rules emulator tests written and **unrun** (`backend/firestore-rules-tests/users.rules.test.js`; `firebase` is not on this shell's PATH, V); no Release HealthKit read has ever executed; no production Plaid witness; live ASC products N.

### 7. Performance and battery: 78 → 78
Asset catalogue still 54 MB (V). No change landed in this dimension. U-10 (no loading state outside sign-in, so slow looks like broken) is perceived performance and is staged under FD-138, earning nothing yet.

### 8. Observability: 55 → 60
The pre-sign-in funnel now leaves a log trace, codes only (`3a5759d`, commit verified); witness diagnostics (D). These are device logs: useful in a support case, invisible in aggregate. Analytics is still off (`GoogleService-Info.plist:19-20`, V). Activation, paywall view-to-trial and first settle remain unreadable on day one beyond App Store Connect's own reports. Crashlytics symbolication still unproven on an archive (N).

### 9. Launch operations: 40 → 46
**What I saw today, exactly:**
- `dig +short app.takeyourtithe.com` → `tithe-app-192e5.web.app.` then `199.36.158.100`. The CNAME is live.
- `curl -sI https://app.takeyourtithe.com/.well-known/apple-app-site-association` → **no output, exit 60.** Verbose: TLS 1.3 handshake completes, server certificate `subject: CN=firebaseapp.com`, "subjectAltName does not match host name app.takeyourtithe.com". Firebase is serving its default certificate for this host; no certificate for the custom domain has been issued yet.
- `https://tithe-app-192e5.web.app/.well-known/apple-app-site-association` → HTTP/2 200, `application/json`, last-modified 2026-07-24. The file is right; only the host's certificate is missing.
- Not checked (N): whether the custom domain has been added in the Firebase Hosting console. A CNAME alone does not cause Firebase to mint a certificate; the console entry does. If it has not been added, the certificate will stay pending indefinitely. **This is the first thing to look at on 09-21.**

Until that certificate exists, universal links, the Plaid OAuth return and invite links all fail on a device, and Apple's CDN cannot fetch the association file.

Still open, all founder or external, none credited: functions deploy and rules deploy; `PLAID_ENV` check; `config/launch.savingsEnabled`; App Store Connect products; photography (35 stand-ins); signed archive; Release hardware walk; rules emulator run; review notes sent. `.planning/PRE-SHIP-CHECKLIST.md` has 28 unchecked items (was 30, V count).

## 2. Most likely App Review rejection today, re-judged

Last run: 2.1 through stale notes, then 3.1.2. **3.1.2 is closed in source and drops off the list.**

1. **Guideline 2.1, App Completeness, by way of the purchase screen.** If the two subscriptions are not attached to the version and purchasable in the review sandbox, the reviewer reaches the paywall at step 9 of the drafted notes, sees "The App Store can't be reached, so the plans can't load." and cannot proceed. The app now handles that state honestly, which is exactly why Review would see a dead end rather than a crash. Owner: founder action in App Store Connect.
2. **Guideline 2.1 again, stand-in photography** (third-party signage and banknotes in the grounds, D) read as placeholder content or a 5.2 rights question.
3. **Guideline 2.3.1 / 2.1 if the OLD notes are the ones pasted.** The accurate draft exists only as a draft.
4. Lower: a Future-path reviewer hitting a Plaid OAuth bank while `app.takeyourtithe.com` has no valid certificate. The drafted notes steer Review to Philanthropy, which avoids it.

## 3. The category benchmark, measured honestly

A literal "#1 in category" is a chart outcome driven by ratings volume and velocity after launch; it cannot be measured before one. The benchmark document itself places the niche's leaders at #91 to #199 of Productivity with 50,000 to 88,000 ratings (`2026-09-19-category-benchmark-and-listing-proposals.md:11-31`). What can be measured today is the bar a leader clears on launch day.

| # | The bar | Clears today | Evidence | Gap owner |
|---|---|---|---|---|
| 1 | Purchase screen meets 3.1.2: price, period, renewal, Terms and Privacy reachable, trial stated only when real | **Yes, in source**; unproven on a sandbox tester (Leg I S13) | `PaywallScreen.swift:162-167, 234-257, 345-357` V | Founder action (walk) |
| 2 | Restore purchases on the purchase screen | **Yes** | `PaywallScreen.swift:329` V | none |
| 3 | In-app account deletion that tells the truth when it fails | **Partly**: code yes; never walked on a real account | `SettingsView.swift:443-445` V; walk N | Founder action |
| 4 | Permission priming before each system sheet, every decline recoverable | **Partly**: four evaluators agreed it holds (D); Health is now asked at Fitness start (V); Watch, calendar and scheduled starts still do not ask (D, by ruling) | `SessionSetupView.swift:955-971` | Founder decision |
| 5 | Error recovery: no state a member cannot leave, slow never looks broken | **Partly** | U-1, U-10, U-13 and FD-140(a) staged, not landed | Founder decision (FD-137, FD-138, FD-140) |
| 6 | Accessibility basics: labels, 44pt targets, contrast, Dynamic Type | **Partly**: labels and targets yes (V); contrast items open; **Dynamic Type no**, capped at 100% by ruling. Every leader in the table honours system text size | dimension 4 | Founder decision |
| 7 | Crash-free critical path in the shipping configuration | **No evidence either way**: nothing past sign-in seen in Release on hardware | STATUS stamp 1 (D) | Founder action (09-24 walk) |
| 8 | Every money sentence true on launch day | **Partly**: paywall yes; "invests", "Transfer pending", U-11, U-12 open; server undeployed | dimension 2 | Founder decision + founder action |
| 9 | Review notes accurate for the submitted binary, with a path that works | **Partly**: accurate draft, unsent, one step depends on ASC products | the DRAFT, D | Founder action |
| 10 | Store listing ready: category, subtitle, keywords, six real screenshots | **No**: July listing is stale (benchmark §2); proposals unruled; screenshot 1 waits on photography | benchmark `:37-45, 120-125` D | Founder decision + external (photography) |
| 11 | Backend, links and domains live before the binary is cut | **No** | `dig` / `curl` above, `DEPLOYED.md` V | Founder action + external (certificate) |
| 12 | Day-one observability: crashes symbolicated, activation and first purchase readable | **Partly**: Crashlytics on, unproven on an archive; no funnel beyond App Store Connect | `GoogleService-Info.plist:19-20` V | Founder decision (privacy label), after launch |

**Tally: 2 yes, 7 partly, 3 no.** No "no" and only one "partly" (row 5, after a ruling) is engineering's to close. The distance to the bar is now almost entirely founder action.

## 4. Shortest critical path, 2026-09-20 to 2026-09-28

| Date | Engineering | Founder |
|---|---|---|
| Sun 09-20 | Done for the day; lane gated at `fa6aa4a` | Rule FD-137, FD-138, FD-140(a), and one of FD-139(b) / FD-140(b) |
| Mon 09-21 | Convert what was ruled; one gate run | Firebase console: confirm `app.takeyourtithe.com` is added as a custom domain and watch the certificate. Create both subscriptions in App Store Connect with a sandbox tester. Confirm deployed `PLAID_ENV` |
| Tue 09-22 | Re-verify review notes against HEAD, strip `[DEPENDS]` tags that closed | `npm run test:rules` green, then functions deploy, rules deploy, stamp `DEPLOYED.md`. HealthKit capability on the App ID. Rule the listing (category, subtitle) |
| Wed 09-23 | Archive support | `savingsEnabled`. Photography in, or the explicit call to ship stand-ins. **Release-config, App Store-signed archive** |
| Thu 09-24 | Standby | Hardware walk, Release only, Leg I S1 to S14 plus a VoiceOver pass |
| Fri 09-25, Sat 09-26 | One fix wave from the walk; gate | Deletion walk on a real account; one production witness |
| Sun 09-27 | Screenshots from the final build | ASC: privacy label, products attached to the version, notes pasted, screenshots, listing |
| Mon 09-28 | | Submit |

**The single date for each founder action:**

| Founder action | Latest date | Why that date |
|---|---|---|
| Rulings FD-137, FD-138, FD-140(a), FD-139(b)/FD-140(b) | **09-21** | They must convert and gate before the 09-23 archive, or the walk tests a build that will change |
| Custom domain in Firebase console, certificate issued | **09-22** | Issuance can take up to a day; the walk needs universal links and the Plaid return |
| `PLAID_ENV` confirmed, rules tests, both deploys, stamp | **09-22** | The walk must witness against the server that will ship |
| Subscriptions created, sandbox tester ready | **09-22** | Without them the walk stops at the paywall (S13) |
| HealthKit capability on the App ID | **09-22** | The 09-23 archive will not sign without it |
| `savingsEnabled` | **09-23** | Leg I needs Future to appear on its own |
| Signed Release archive | **09-23** | It is the walk build, and the only proof of Family Controls distribution |
| Photography, or the decision to ship stand-ins | **09-23** for the walk build; **09-26** absolute, for screenshots |
| Hardware walk | **09-24** | Leaves two days for one fix wave |
| Listing rulings | **09-26** | Screenshots and metadata are assembled 09-27 |
| Review notes sent, products attached to the version | **09-27** | |

If any 09-22 row slips, the 09-24 walk slips with it, and 09-28 has no slack to absorb that.

## 5. Engineering actions inside the freeze that need no founder word

**Almost none remain, and that is the finding.** Audit step 1 (U-2, U-3, U-5, U-6, U-7, D15, D18 and the rest) landed as fix wave 1. Everything else rated 3 moves pixels, changes a string or touches a gated file, so it waits on the founder. Three small items are honest work; I will not pad the list to ten.

| # | Action | Evidence | Hours |
|---|---|---|---|
| 1 | Re-verify the review-notes draft against HEAD. It is as of `70f315c`; 34 commits have touched `Tithe/` and `backend/` since, including the paywall states it describes | `git log 70f315c..HEAD -- Tithe backend` V | 1 |
| 2 | F-8, carried from last run: the starting-schedule row label still comes from the intake answer, not the block's hour (`RedesignScheduleRowMapping.swift:28`, unchanged, V). Whether it was parked by ruling since is N: no mention in STATUS or the open-decisions file. Check the register before touching it | V / N | 1 |
| 3 | Convert staged branches by patch, not by merge. A `git merge-tree --write-tree` (it touches no ref, index or working file; it does leave unreferenced tree objects in `.git`, which `git gc` prunes) of `staged/ux-audit-group-2` (`8cef9bf`) and `staged/ux-audit-group-3` (`e5415f3`) against HEAD shows add/add conflicts on the proposal PNGs only (10 and 8 files), **zero conflicts in source**; `proposal/fitness-exit-followups` is clean | V | 0 |

Beyond these, engineering's best use of 09-21 to 09-23 is to convert rulings the hour they arrive and stand by for the walk.
