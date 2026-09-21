# Launch readiness score — 2026-09-21, against Friday 2026-09-25

Scored as of `96c175c6` (`redesign-2026-09`, worktree `~/Tithe-lane`). The controller committed `212cc7f3` during the run: docs only, no code, scores unaffected. Same nine dimensions, same scale, same arithmetic (unweighted mean) as the two earlier runs, so the series is comparable.

**Nothing was built, run, deployed, edited or fetched for this report.** No simulator, no test run, no network call, no `.env` read. Labels: **V** verified-in-code or observed by me today on disk; **D** asserted-by-others (a document or the controller); **N** not-yet-checked.

## Two corrections before the numbers

1. **The brief says the last score was 65. There are two earlier runs, and the later one is 72.** 65 is `.planning/audits/2026-09-20-launch-readiness-score.md` (as of `68caea2`). 72 is `.planning/audits/2026-09-21-launch-readiness-score.md` (as of code `024bf62`, committed `4f6da572`). FD-128 quotes the 65, which is probably where the brief took it from. Both trends are shown below.
2. **"Much has landed since" is true against the 65 and false against the 72.** `git diff --name-status 024bf62..HEAD -- Tithe backend TitheTests TitheUITests scripts Tithe.xcodeproj` returns three files: `backend/functions/PRODUCTION-CUTOVER.md`, `scripts/ship-check-history.md`, `scripts/ship-check.sh` (the floor constant, 2738 to 2744). **No line of app or backend code has changed since the 72.** Every point of movement in this run is evidence or operations, not source. V.

Sibling memory: `tithe-token-migration` memory does not exist (scanned directly, recorded pattern). `tithe-qa` memory still carries a July 506-test baseline: stale, not used.

## Scores

| # | Dimension | 09-20 run | 09-21 run | Today | Status | vs 65-run | vs 72-run |
|---|---|---|---|---|---|---|---|
| 1 | Crash and trap safety | 72 | 80 | 80 | WARN | +8 | 0 |
| 2 | Money-path truth | 60 | 70 | 70 | WARN | +10 | 0 |
| 3 | App Review risk | 45 | 62 | 66 | FAIL | +21 | +4 |
| 4 | Accessibility | 58 | 68 | 68 | FAIL | +10 | 0 |
| 5 | Design system and brand voice | 95 | 95 | 95 | PASS | 0 | 0 |
| 6 | Test and gate health | 84 | 88 | 89 | WARN | +5 | +1 |
| 7 | Performance and battery | 78 | 78 | 78 | WARN | 0 | 0 |
| 8 | Observability | 55 | 60 | 63 | FAIL | +8 | +3 |
| 9 | Launch operations | 40 | 46 | 55 | FAIL | +15 | +9 |

**Overall: (80 + 70 + 66 + 68 + 95 + 89 + 78 + 63 + 55) / 9 = 664 / 9 = 73.8, reported as 74. WARN band. +9 against the 65, +2 against the 72.**

Four dimensions still FAIL on their own. The mean sits in WARN because design, tests and crash safety carry it.

## Verdict

**NO-GO for "App Store ready by Friday 2026-09-25" as things stand today. NOT READY.**

The deadline moved in by three days (from 09-28, D: `STATUS.md:3`) on the same day the code stood still. The 72-run's critical path had zero slack against 09-28 with the hardware walk on 09-24. Against 09-25 that path is one to two days short unless three things happen: the two `.env` lines and both deploys land on **Tue 09-22**, the Release hardware walk moves up to **Wed 09-23**, and photography is either in hand or explicitly waived by then. If those three hold, Friday is reachable as "ready to submit", with a single fix wave on Thursday and nothing left over for a second. If any one slips, Friday does not hold.

Nothing blocking Friday is engineering's to close without a founder word. That was the finding on 09-20 and it is sharper now.

## Evidence by dimension

### 1. Crash and trap safety: 80 (no move)
Census unchanged: `fatalError` 3, `try!` 2 (V, recounted). HealthKit entitlement in source (`Tithe/Tithe.entitlements:15`, V) and present in today's archive (V, below). Held down by the same items, all unlanded: FD-140(a), a Fitness session can resume **unshielded** after a kill on the settle screen (D, payments review; patch `.planning/proposals/2026-09-20-fitness-settle-survives-a-kill.patch` on disk, V); U-1 and U-13 on `origin/staged/ux-audit-group-2` and `-3` (V, refs present); the `.screenTimeGate` arm has no UI. Nothing past sign-in has been seen in Release on hardware (D, `STATUS.md`).

### 2. Money-path truth: 70 (no move)
- Server undeployed. `backend/functions/DEPLOYED.md` tail is still three unticked boxes and still says the rules suite is "NOT RUN" (V); it has been run since (D, FD-133), so that file is now stale in the safe direction.
- The environment is server-side: `backend/functions/index.js:97-100` is sandbox unless `PLAID_ENV === "production"` (V). The only `.env` that exists is a sandbox file, and it lives in `~/Tithe`, not the lane (D, FD-141 and `STATUS.md:3`; not read by me). **A deploy today would succeed and ship sandbox Plaid.** This is the most dangerous single fact in the project.
- Still shipping: "Your Tithe invests into your own financial future." (`Tithe/Components/Redesign/OnboardingContentBlocks.swift:40`, V) while launch is savings-only; "Transfer pending" before any transfer exists (`ObPendingScreen.swift:147`, `ConsequenceScreens.swift:300`, V).
- New: `TITHE.md:97-100` said a carried Fitness goal keeps apps shielded. **Corrected visibly by the controller in `212cc7f3`, which landed while this report was being written** (docs only; `git diff 96c175c6..212cc7f3 -- Tithe backend TitheTests scripts` is empty, V). The correction cites `SessionService.swift:1265, 1339, 1362, 1368`; I have not traced those lines myself (D). It already cost one clause of the App Store description. What is still owed: the same sentence checked in the review-notes draft.

### 3. App Review risk: 62 to 66
**Up:** FD-126 closed, `app.takeyourtithe.com` serves its own certificate, the association file and `/oauth` (D, controller; I made no network call). Review notes re-verified against code at `1c95c5c2` and no code has moved since, so they are current (V for the "no code moved" half). A Release archive exists at `~/Library/Developer/Xcode/Archives/2026-09-21/Tithe-2.0-29-96c175c6-signing-probe.xcarchive`; I read its signature: `com.apple.developer.healthkit = true`, `com.apple.developer.family-controls = true`, team `L3H8JK34PA`, dSYMs for all six targets (V). That closes "HealthKit capability on the App ID: N" from the last run, since a profile without the capability would not have signed it.
**Caveat on that archive:** the `.app` inside it is signed `Apple Development` with `get-task-allow = true` (V). That is normal before export. The Apple Distribution export the controller reports is D; I could not find the exported `.ipa` on disk. Family Controls **distribution** approval is proven only by that export, and Apple's acceptance of the certificate only by an upload (D, controller says the same).
**Down, new:** FD-142(a). `Tithe/PrivacyInfo.xcprivacy:65-67` declares Crash Data `Linked = false`; `Tithe/Services/AuthService.swift:62` sets the Crashlytics user ID to the uid, and collection is off only under DEBUG (`Tithe/TitheApp.swift:86`). V. The binary makes a false statement to Apple today. Fix is staged (`origin/staged/fd142a-crash-data-linked`, `db11b7ff`, V ref present), unlanded.
**Down, new:** the listing has no description (P-63 proposed, unruled), and **no Support URL anywhere** (`2026-09-21-listing-decision-sheet-DRAFT.md:312-314`, D). App Store Connect will not accept a submission without one. What's New is also empty; whether it is required depends on whether a version has ever been released, N.
**Unchanged:** products purchasable in App Store Connect, N. This remains the most likely rejection (2.1 by way of a paywall that honestly says the store cannot be reached). "Four questions" still asks three (`AuditIntroScreen.swift:69`, V). 35 stand-in grounds (D).

### 4. Accessibility: 68 (no move)
No source change. Text ceiling founder-ruled at 100%, U-9 disabled-pill contrast staged, no VoiceOver pass on hardware. New, small: five text-measurement pins failed on this Mac until the simulator's content size was set from `medium` to `large` (D). That shows the pins are sensitive to text size, which is good, and that the app's own behaviour off the default size is still unexamined.

### 5. Design system and brand voice: 95 (no move)
Recounted with the recorded pattern (Screens, Views, Components; fixed-string; comment lines out): `Color(hex:` 9, `.custom(` 49, `.system(size:` 72, `.shadow(` 9; token occurrences `Tithe(Colors|Typography)\.` 2046. **Identical to both earlier runs.** V. Counting by lines gives 1986; use `grep -o` to reproduce 2046.

### 6. Test and gate health: 88 to 89
183 test files, 2748 `func test`; floors `MIN_IOS_TESTS=2744`, `MIN_BACKEND_TESTS=153` (`scripts/ship-check.sh:84-85`). Backend: 153 `test(`/`it(` call sites counted, matching the floor exactly. V. Suite 2744/0/4 skipped, backend 153, rules 54 measured today on a second machine (D, controller). Rules: I count 36 call sites plus one loop in `users.rules.test.js`; 54 is consistent with that, not confirmed. The rules run closes a gap named in the last run.
**Why 89 and not 90:** every pass result in this dimension is borrowed, on all three runs, and my own rule is that a borrowed number does not move a PASS boundary. Also unchanged: no Release HealthKit read has executed anywhere, no production Plaid witness, the false red shows the gate depends on an unpinned simulator setting, and `ENGINEERING-METHOD.md:63` tells people to reset to the wrong value (`content_size medium`; V, line read).

### 7. Performance and battery: 78 (no move)
Nothing landed. U-10 (slow looks like broken) still staged.

### 8. Observability: 60 to 63
dSYMs for the app, three extensions, widgets and watch are in today's archive (V). That is half of "symbolication never proven on an archive"; the upload to Crashlytics is still N. Analytics off (`GoogleService-Info.plist`, `IS_ANALYTICS_ENABLED false`, V). Activation and first settle unreadable on day one.

### 9. Launch operations: 46 to 55
**Up:** FD-126 closed (D). Signing works on this Mac (V archive, D export). Rules tests run (D). Deploy runbook rewritten for today's backend (`backend/functions/PRODUCTION-CUTOVER.md`, +127 lines, V). All staged and proposal branches reached this Mac as `origin/` refs: 30 of them, and every hash named in FD-137 to FD-142 resolves to a commit here (V). Note only two are local branches; convert from `origin/...` or the patches.
**Down or unmoved:** nothing deployed, `DEPLOYED.md` unstamped (V). FD-141 open and the lane has no `.env` at all (D). `.planning/PRE-SHIP-CHECKLIST.md`: **31 unchecked, 0 checked** (V; was 28), so the checklist is not being kept and cannot be used as a gate on Friday. `config/launch.savingsEnabled`, ASC products, photography, listing, review notes unsent, Release hardware walk: all open. The project changed machines twice in a week.

## What most raises the score before Friday, ranked

Gains are my estimates in overall points (nine-dimension mean). They are not additive past about 86, because the text ceiling and analytics stay where they are.

### (a) Founder-only steps

| Rank | Step | Latest | Est. gain | Why |
|---|---|---|---|---|
| 1 | **The two `.env` lines by hand (Production secret, `PLAID_ENV=production`), then rules deploy, functions deploy, stamp `DEPLOYED.md`, then `config/launch.savingsEnabled = true`.** Deploy from wherever the corrected file lives; the lane has none. Order per `PRODUCTION-CUTOVER.md`. | Tue 09-22 | **+3.0** | Moves money truth (same-day witness, cooldown, cap, invite keys all become real), launch ops, and strips three `[DEPENDS]` tags from the review notes. Until it happens the walk tests a server that will not ship. |
| 2 | **App Store Connect: create both subscriptions, a sandbox tester, attach to the version.** | Tue 09-22 | **+1.5** | Removes the most likely rejection and unblocks walk step S13. |
| 3 | **Release hardware walk, moved up to Wed 09-23**, on the Distribution-signed build: Leg I S1 to S14, a VoiceOver pass, the real-account deletion walk, one Fitness session with a real Health read. | Wed 09-23 | **+2.5** | The only source of evidence for dimensions 1, 4 and 6 in the configuration that ships. Every earlier device pass was Debug and showed mocks. |
| 4 | **One upload to App Store Connect** (no release, no external testers). | Wed 09-23 | **+1.0** | The only proof Apple accepts the rebuilt certificate, the Family Controls distribution entitlement and all six privacy manifests. An ITMS bounce found on Friday costs the date. If the 2026-08-31 TestFlight embargo still stands (from my memory of the 09-18 audit; N in today's docs), this needs the founder to lift it for an upload-only build. |
| 5 | **Photography in, or the explicit call to ship the 35 stand-ins**; then paste the review notes with tags stripped. | Thu 09-24 | **+1.0** | Screenshots wait on it. |

### (b) Engineering inside the freeze, touching no gated file

Short, and I will not pad it. None of these moves a FAIL dimension to WARN; together about **+0.7**.

| Rank | Action | Files | Hours |
|---|---|---|---|
| 1 | **Sweep the carry-forward claim out of everything Apple or a member will read.** `TITHE.md` was corrected in `212cc7f3`. Still to check against that correction: the review-notes draft, `LISTING.md`, the submission answer sheet, and `CopyBank` for any line saying apps stay shielded while a Fitness goal is carried. A hit in `CopyBank` is a string and moves to (c). | docs; read-only on code | 1 |
| 2 | **Pin the gate's text-size precondition**: a preflight in `scripts/ship-check.sh` that asserts or sets `content_size large`, and the dated correction at `ENGINEERING-METHOD.md:63`. Prevents a false red on the fix-wave gate run on Thursday, when there is no time for one. | `scripts/ship-check.sh`, `.planning/ENGINEERING-METHOD.md` | 1 |
| 3 | **Reconcile `PRE-SHIP-CHECKLIST.md` against evidence** (31 open, 0 ticked, several demonstrably done: DNS, rules run, signing) and correct the stale "NOT RUN" line in `DEPLOYED.md`'s pre-deploy note. Gives the founder a checklist she can actually gate Friday on. | two docs | 1.5 |
| 4 | **Pre-stage conversions as ready-to-apply patches against `96c175c6`** for every item in (c), with `git apply --check` results, so each ruling converts in minutes. Read-only until the word arrives. | none | 1 |
| 5 | `backend/package-lock.json` is out of sync so `npm ci` refuses (D, FD-141). Tooling package only, not functions. Regenerate so the deploy machine installs reproducibly. Low value, low risk. | `backend/package-lock.json` | 0.5 |

F-8 (`RedesignScheduleRowMapping.swift:27`, label still from the intake answer, V) is carried a third time; no ruling found. It changes what a member reads, so I have moved it to (c).

### (c) Items needing a founder ruling

| Rank | Ruling | Gated file? | Est. gain | Note |
|---|---|---|---|---|
| 1 | **"FD-140a": settle survives a kill.** | Yes, `SessionService` | +0.6 | The only known path to a real session running unshielded. Reviewed SAFE TO CONVERT (D). Must land before the walk build is cut. |
| 2 | **"FD-142a option 1": Crash Data linked.** | No (manifest + pin) | +0.4 | One plist value. The binary is untruthful to Apple until it lands. Full suite owed at conversion. |
| 3 | **FD-137 (U-1, U-4, U-8, U-9) and FD-138 (U-10, U-12 with P-60, U-13, FD-130(b)).** | No | +1.0 | U-1 is an unreachable "Try again"; U-9 is the 1.53:1 label; U-10 is the only perceived-performance fix on the table. Reviewed and approved (D). Rule FD-130(b) together with FD-128(a), as the row says. |
| 4 | **Three strings: "invests", "Transfer pending", "Four questions".** | No (copy) | +0.6 | Each is a sentence that is false on launch day. |
| 5 | **Listing: P-63 version A or B, a Support URL, category and subtitle.** | No | +0.7 | Submission is mechanically impossible without a description and a Support URL. If the Support URL is a new page, it routes to the `tithe-website` agent. |
| 6 | FD-139(b), FD-140(b), F-8, the `.screenTimeGate` arm. | Mixed | small | Can ship unruled. |
| 7 | FD-128(a),(b) and FD-127(3): the Philanthropy hand-off and the unauthenticated `tithe://donation-complete`. | Yes, `ConsequenceService`, `DonationService`, `ObligationPolicy` | 0 before Friday | Too large and too gated to convert and walk by Friday. Recommend an explicit "ship with, fix in the first update" so it is a decision rather than a drift. |
| 8 | The 100% text ceiling. | No | up to +1.1 | The largest single cap on accessibility, and the one leader-bar criterion the app fails by choice. I do **not** recommend lifting it this week: it moves pixels on every screen days before the only hardware walk. |

**If everything in (a) rows 1 to 3, (b), and (c) rows 1 to 5 lands by Wednesday night, my estimate is 84 to 86, WARN band, no dimension in FAIL except possibly Observability.** That is a defensible submission. It is not 90, and no route to 90 exists before Friday.

## Method notes for the next run
Patterns and the two-baseline trap are saved to agent memory. Staged work earned nothing again. Borrowed gate numbers did not move a boundary.
