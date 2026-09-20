# Release build walk, redesign flag on: manifest

**Walked 2026-09-19, 12:26 to 13:10 EDT.** The binary was built at
`b82c6142d8f8a68a0c542204868fdf8c6ef7f66a` (`redesign-2026-09`). While the walk ran, another
session committed `dc142f3` on this branch (12:52). `git diff --stat b82c614..dc142f3` touches
four files under `.planning/proposals/` and no source file, so the walked binary is
source-identical to `dc142f3` and every `file:line` below holds at both.

**Binary:** `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3/Build/Products/Release-iphonesimulator/Tithe.app`,
executable mtime `Sep 19 12:26:06 2026`, built with the brief's Step 2 command, exit 0. Confirmed a
Release product: `strings` finds 0 occurrences of `titheScreen`, `TITHE_SESSION_PHASE`,
`TITHE_START_SCREEN`, `DebugScreenRouter`, and finds `ForkScreen` and
`RedesignOnboardingContainerView`.

**Simulator:** erased before install, so every capture is a true first launch unless marked.

**Every capture in this folder is labelled:**
`simulator iPhone 17 (21BBED78) · Release · REDESIGN_ENABLED on · text size 100% · real data (no seeds compiled)`
except files ending `-135pct`, which are the same label at `text size 135% (accessibility-medium, the app's cap)`.

**Scheme:** `Tithe.xcodeproj/xcshareddata/xcschemes/Tithe (Release).xcscheme` created. Diff
against `Tithe.xcscheme` is line 53 only (`LaunchAction buildConfiguration` Debug to Release).
`xcodebuild -list` shows it; `-showBuildSettings` reports `CONFIGURATION = Release` (control: the
base scheme reports `Debug`). StoreKit reference kept. **Launching through it from Xcode was not
done** (no GUI driving); the walk used `xcrun simctl launch`, so no StoreKit configuration was
applied. The walk stops before the paywall, so this changed nothing seen.

**How it was driven:** macOS accessibility against the Simulator window (`AXPress` by label). No
DEBUG hook, no app change. The press helper refuses any label matching apple / sign in / subscribe
/ purchase / plaid / link / bank / transfer / donate / pay.

## How far the walk got

**25 screens, cold start to sign-in. Stopped at sign-in by rule.** Nothing past sign-in was seen,
by anyone, in this build.

**Correction to the route this task was given (verified in code).** The expected route put
Screen Time and app selection before sign-in. The shipping order is
`algorithmAudit → signIn → familyControls → appSelection` (`Tithe/OnboardingState.swift:722-733`,
D14). `.intent` is never visited (`:717-721`, tagline goes to howItWorks). So on a Release
simulator **Screen Time, the permissions flow and app selection are behind Apple's sheet and were
not reached.** They are on the hardware list below.

**Is there a way past sign-in without Apple? No (verified in code, not used).** The manifesto's
Skip goes to beat 5 (observed). The sign-in screen's two threshold buttons set local view state
only (`Tithe/Screens/Redesign/SignInScreen.swift:209, 231`). The container injects one action,
`toSignInWithApple` (`RedesignOnboardingContainerView.swift:107-109`). `AuthService` has one entry,
`startSignInWithApple()` (`Tithe/Services/AuthService.swift:86`); no email, password or anonymous
path exists.

## Per-step table

Status key: REDESIGN · SHIPPED FALLBACK · BLOCKED · STOPPED-BY-RULE. "Decides it" is the container
arm in `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` unless stated.

| # | Node | Status | Decides it | Capture | What I saw | Defects |
|---|---|---|---|---|---|---|
| 1 | manifesto beat 1 | REDESIGN | `:55-56` | `01-manifesto-beat1.png` | Photograph ground, wordmark, "For those who know what their attention is worth.", outline Continue, 5-dot progress. Nothing clipped. Identical at 4s and 12s: nothing auto-advances. | D7, D9 |
| 2 | manifesto beat 2 | REDESIGN | same | `02-manifesto-beat2.png` | "The apps on your phone were not built for you. / They were built on you." Back chevron appears. | D8 |
| 3 | manifesto beat 3 | REDESIGN | same | `03-manifesto-beat3.png` | Three lines, legible. | none seen |
| 4 | manifesto beat 4 | REDESIGN | same | `04-manifesto-beat4.png` | "Tithe changes that." Photograph: cocktail and US banknotes. | D9 |
| 5 | manifesto beat 5 | REDESIGN | same | `05-manifesto-beat5.png` | "Your future. / Your fitness. / A cause you believe in." Filled blue "Set the terms". Path order correct. | none seen |
| 6 | thesis | REDESIGN | `:57-58` | `06-thesis.png` | "Your attention has a price." Monogram, progress bar. **Same photograph as beat 1.** | D9, D10 |
| 7 | problem | REDESIGN | `:59-60` | `07-problem.png` | Five-line headline (the longest). **Same photograph as beat 2.** Grey body line over grey pavement. | D8, D10 |
| 8 | tagline | REDESIGN | `:61-62` | `08-tagline.png` | "With Tithe, you get to set the price." **Same photograph as beat 3.** | D10 |
| - | intent | not visited | `OnboardingState.swift:717-721` | none | Route skips it. The arm is the shipped `Screen5_Intent()` (`:63-64`), unreachable. | none |
| 9 | howItWorks | REDESIGN | `:65-66` | `09-howItWorks.png` | Three numbered lines. **Same photograph as beat 4.** | D10 |
| 10 | fork | REDESIGN | `:67-71`; list from `ForkScreen.swift:110-112` | `10-fork.png` | "What do you value?" **Three cards: Future, Fitness, Philanthropy, in that order.** Continue disabled until a pick; its label is near-invisible when disabled. | **D1** |
| 11 | fork, Future picked | REDESIGN | same | `11-fork-future-selected.png` | Selected card turns cream. Its description reflows to one line, the card shortens, and the headline block drops about 60px. | D6 |
| 12 | pathConcrete, Future | REDESIGN | `:72-74` | `12-pathConcrete-future.png` | "Nothing is lost. / Twenty-five dollars leaves the feed and lands in your savings." Same photograph as beat 5. | D1, D10 |
| 13 | pathConcrete, Fitness | REDESIGN | same | `13-pathConcrete-fitness.png` | "Step away early and the time is repaid in movement." No dollars shown (correct). | none seen |
| 14 | pathConcrete, Philanthropy | REDESIGN | same | `14-pathConcrete-philanthropy.png` | "Twenty-five dollars goes to the cause you name." | none seen |
| 15 | theDeal (Future) | REDESIGN | `:75-77` | `15-theDeal.png` | "Your Tithe." $25 hero, "Only if you end early", "And never touches your money". Ground is `theDealGround-default`, which its own `SOURCE.md` says is not the final selection. | D9 |
| 16 | audit intro | REDESIGN | `:78-79` | `16-algorithmAudit.png` | Flat ground, top 60% empty. **By design**, checked: `AuditIntroScreen.swift:9-14` specifies no photograph. | D11 |
| 17 | audit platforms | REDESIGN | same | `17-auditPlatforms.png`, `18-auditPlatforms-selected.png` | Instagram, TikTok, X, YouTube, Reddit. "Later" top right. Continue is active with nothing picked. | none seen |
| 18 | audit ratings | REDESIGN | same | `19-auditRatings.png` | One row per platform picked, three pills. | none seen |
| 19 | audit commitments | REDESIGN | same | `20-auditCommitments.png` | Four options. | none seen |
| 20 | audit noted | REDESIGN | same | `21-auditNoted.png` | "Noted. / You want your mornings back. Nothing is set yet. You set your own Tithe." The line reflects the real answer given. | none seen |
| 21 | signIn threshold | REDESIGN | `:92-117` | `22-signIn.png` | Photograph, wordmark, outline "Create an account", text "Sign in". No back control. | none seen |
| 22 | signIn, create panel | **STOPPED-BY-RULE** | `SignInScreen.swift:209` opens it | `23-signIn-create-panel.png` | Panel: "Create with Apple", "Or use your email", Email field, Password field, filled blue "Create account", Back. **The wordmark is sliced by the panel's top edge.** Nothing in the panel was touched. | **D2**, D5 |
| - | signIn, form panel | not captured | `SignInScreen.swift:231` | none | The press on the control labelled "Sign in" was refused by the harness permission layer, and I did not work around it. From code it is the same panel with sign-in labels, and its primary CTA has the same empty action. | D2 |
| 23 | manifesto beat 1 at 135% | REDESIGN | as row 1 | `25-manifesto-beat1-135pct.png` | After a relaunch. Nothing clipped. | D4 |
| 24 | manifesto beat 5 at 135% | REDESIGN | as row 5 | `26-manifesto-beat5-135pct.png` | Reached by Skip. Third line wraps to two. Nothing clipped. | none seen |
| 25 | problem at 135% | REDESIGN | as row 7 | `27-problem-135pct.png` | Headline fits in five lines. Body breaks "You / have been / paying it." because of a hard line break in the string. | D8 |
| 26 | howItWorks at 135% | REDESIGN | as row 9 | `28-howItWorks-135pct.png` | Tightest screen that still fits: "feed." ends just above the CTA. Nothing clipped. | none seen |
| 27 | **fork at 135%** | REDESIGN | as row 10 | `29-fork-135pct.png` | **Headline overflows upward: it overprints the status-bar clock, runs behind the Dynamic Island, and is crossed by the back arrow, the monogram and the progress bar.** Cards and CTA are fine. | **D3** |
| - | everything from familyControls on | **BLOCKED** | `OnboardingState.swift:728-733` | none | Behind Apple's sheet in Release. See the hardware list. | not seen |

There is no capture numbered 24: that was the refused press.

**No SHIPPED FALLBACK screen was seen** in the reachable route. **No DEBUG affordance was seen**
on any capture. **No fixture-looking data was seen** ("Vanguard brokerage", "AUGUST", placeholder
names): the only data on these screens is the member's own audit answer, and it was real. The
"$25" and "Twenty-five dollars" are fixed illustrative copy shown before the member has chosen an
amount. Ground and ink looked right on every capture (espresso ground, cream ink, skye CTA); this
is my eye, not a pixel diff.

## Defects seen

Ranked. Each was seen on the running build; where I also read the cause, it is cited.

- **D1. The fork offers the Future path while the server's savings switch is off.** On this
  install the app cached `launchConfig.savingsEnabled => false` (read from the app container's
  preferences plist after launch), and `10-fork.png` still offers Future first.
  `ForkScreen.swift:110-112` iterates all cases and never reads `LaunchConfigService`. This is
  D-R1's evidence, observed and not inferred. Repro: erase, install Release, launch, walk to the
  fork. **Blocks launch per the plan's own R5; founder decision.**
- **D2. The sign-in panel's email form is not connected to anything.** `23-signIn-create-panel.png`
  shows Email, Password and a filled blue "Create account", which is the most prominent control on
  the screen. Its action is an empty closure (`SignInScreen.swift:372`, `Button(action: {})`), the
  container injects only the Apple action (`RedesignOnboardingContainerView.swift:107-109`), and
  `AuthService` has no email path (`:86` is its only entry). Verified in code; **I did not tap it**,
  so "nothing happens on tap" is read from code, not observed. A member who types an email and
  password and taps the main button gets no response. App Review will meet this screen first.
- **D3. At the app's own text-size ceiling the fork headline collides with the status bar.**
  `29-fork-135pct.png`. The cap is `TitheApp.swift:1320` (`...DynamicTypeSize.accessibility1`).
  Repro: `xcrun simctl ui <udid> content_size accessibility-medium`, walk to the fork.
- **D4. Onboarding position is not kept across a relaunch before sign-in.** Quit on the sign-in
  screen, relaunch, and the app is at manifesto beat 1. The path pick survives (Future was still
  selected at the fork); the position does not. A member who leaves to check their Apple ID starts
  again, 20 screens back. Observed; cause not read.
- **D5. The wordmark is sliced by the sign-in panel.** `23-signIn-create-panel.png`: the top third
  of "TITHE" shows above the panel edge.
- **D6. Selecting a fork card moves the headline.** `10-fork.png` against
  `11-fork-future-selected.png`: about 60px.
- **D7. Beat 1 exposes a "Previous" button that is not drawn.** It is in the accessibility tree at
  42x42 on beat 1, where no chevron is visible. Seen through the Simulator's accessibility bridge;
  **not confirmed with VoiceOver**. *Corrected 2026-09-20, FD-124 minor CLOSED: pinned against the
  live `UIAccessibility` surface (`RedesignCorpusAccessibilityTests`, hosted `UIHostingController`
  + real `_AXSSetAutomationEnabled`, not the Simulator bridge), which is stronger than the
  observation this note originally recorded. `ManifestoScreen.swift` now carries
  `.accessibilityHidden(beatIndex == 0)` on the control; pixel-identical (`cmp` byte-for-byte
  against the pre-fix render at beat 1, both 402×874pt `ImageRenderer` snapshots).*
- **D8. Two legibility concerns, by eye.** Beat 2's white headline over a cream sweater
  (`02-manifesto-beat2.png`); the problem screen's grey body over grey pavement (`07-problem.png`).
  No contrast ratio was measured.
- **D9. Stand-in photography is what ships today** (the plan's R16, now seen). Every ground image
  is a `*-default` asset. Two things for the founder's eye before screenshots: beat 1 and the
  thesis show third-party signage ("The Beverly..."), and beat 4, howItWorks and theDeal show a
  cocktail and US banknotes.
- **D10. Five photographs cover ten screens.** Thesis, problem, tagline, howItWorks and
  pathConcrete each repeat a manifesto photograph the member saw seconds earlier.
- **D11. "Four questions" was three.** `16-algorithmAudit.png` promises four; with one platform
  picked the audit asked three. The count follows the number of platforms. Observed once, with one
  platform. Copy is a founder decision.
- **Accessibility tree, observation only.** Decorative images are exposed as elements named by
  asset (`manifestoRedesignBeat1-default`, fifteen `SuedeGrain` tiles, and all five beat
  photographs at once on every beat). Not confirmed with VoiceOver; hand to `a11y-architect`.

## The launch log

`cold-launch.log` is the 60-second `log stream` the task asked for. **It is empty, and that is a
finding about the app, not a clean bill.** `cold-launch-process.log` is a retrospective
`log show` of the `Tithe` process for the same launch (1,963 lines, screened for credentials:
none).

- **The app wrote zero lines under its own subsystem** (`com.takeyourtithe.tithe`,
  `Tithe/Utilities/TitheLogger.swift:9`) across 40 minutes, two launches and 25 screens. The
  pre-sign-in funnel is silent in Console in Release.
- **`LaunchConfigService` fetch: succeeded, value false.** It does not log success. The evidence
  is state: `launchConfig.savingsEnabled => false` is in the app's preferences plist, and
  `cache()` is reached only on the success path (`LaunchConfigService.swift:77-79`); the failure
  arm would have logged (`:83`) and did not. **Limit:** the mapping returns false for a malformed
  payload too (`:49-53`), so "the server said false" and "the server sent something unreadable"
  look the same from the device.
- **455 `Error` lines, nearly all one CoreData episode.** On a true first launch the App Group's
  `Library/Application Support` does not exist; CoreData fails to stat it, logs its whole path
  diagnosis, then recovers. `default.store` exists afterwards and the app reached onboarding, not
  `StoreUnavailableView`. Noise, not a store failure, but it is the first thing anyone opening
  Console on a fresh install will see.
- **mock / sandbox: no app line says either.** The only "sandbox" hits are CoreData's file-access
  diagnostics.
- **Background-refresh registration:** no error and no crash; the system's BackgroundTasks
  framework logged "Handling app launch". The app's registration block (`TitheApp.swift:344`) has
  no log call, so this is absence of failure, not a recorded success.
- **Schedule ingest at launch:** its failure arm logs (`TitheApp.swift:1083-1084`) and logged
  nothing. **Not checked:** whether that site runs at all before sign-in.
- Network at launch: Crashlytics settings and Firebase logging only. No Plaid host.

## What a Release simulator structurally cannot answer

Each re-read against the code at `b82c614`.

- **Family Controls does not enforce on a simulator.** The `simulatorGrantKey` honour is
  `#if targetEnvironment(simulator)` (`FocusAuthorizationService.swift:175-182, 195-196, 249-253,
  305-307`) and survives into Release, so a grant can be held but no shield can be proven. **This
  walk did not reach the step at all**, so what the Screen Time screen does in
  Release-on-simulator is not observed.
- **HealthKit returns nothing usable.** Release does real I/O (the plan cites
  `HealthKitService.swift:335-336, 370-372, 414-415, 439-440`; not re-read in this task). The
  Fitness path reads empty. Hardware, Leg B.
- **Bank link (corrected 2026-09-19; the brief's bullet was stale).** `BankConnectionService` is
  `.live` in Release (`:89-93`). `createDwollaFundingSource` still hard-returns false (`:432-435`)
  **but nothing calls it**: a grep finds only comments and its own body. Since `8957178` the link
  step succeeds when Plaid returns the account and the public-token exchange succeeds, then a
  read-only verification (`LinkAccountsLiveBridge.swift:13`). So the link step is expected to
  succeed, not to end in an error line. It was not driven.
- **Correction to the plan's R13 (2026-09-19).** The Release arms are no longer the bare shipped
  `Screen9B_LinkAccounts()` / `Screen13_Paywall()`. They are `liveLinkAccountsFlow` and
  `livePaywall`: the redesign flows over live bridges (container, the `.linkAccounts` and
  `.paywall` arms' `#else` branches).
- **`PlaidConfiguration.isSandbox` is false in Release** (`PlaidConfiguration.swift:11-17`). A
  Release build points at Plaid production. Not driven.
- **`LaunchConfigService` calls the real `getLaunchConfig`** (`:71-84`) and fails closed
  (`:56-61`). Observed above: it answered, and the redesign fork ignored it (R5, D1).
- **StoreKit.** `simctl launch` applies no StoreKit configuration; the new scheme exists for a run
  from Xcode. Not exercised.
- **No pixel gate.** `scripts/capture-sweep.sh:8` builds its node list from `DebugScreenRouter`
  and installs the Debug product; neither exists here (R19). These captures are **evidence, not a
  diff**. The reference-PNG gate continues to run on Debug, unchanged.
- **Sign in with Apple itself**, and therefore every screen after it.

## For the founder's hardware walk

Use the **Tithe (Release)** scheme on a phone. Everything from step 1 on has never been seen
running in this build. Steps marked MONEY are yours alone.

1. **Sign in.** Tap Create an account, then Create with Apple. Success: Apple's sheet, then the
   app moves on by itself to the permissions screen. Also try: type an email and password and tap
   the blue Create account. Expected today: nothing happens (D2).
2. **Quit on the sign-in screen and reopen.** Today: back at the first manifesto screen (D4).
3. **Permissions / Screen Time.** Success: the system Screen Time prompt appears, and after Allow
   the row reads as done. Deny once as well and confirm the screen says so and offers a way
   forward. On the Fitness path only, a Health row follows.
4. **App selection.** Success: the system picker shows your real apps; pick two; the screen names
   the count.
5. **Amount** (Future, Philanthropy) or **Fitness goal and target** (Fitness). Success: the hero
   figure is your number; Fitness shows steps, calories, minutes or workouts and never dollars.
6. **Link accounts (Future). MONEY, production Plaid.** Success after `8957178`: Plaid Link opens,
   you pick a savings account, the screen reaches its complete state. Note exactly what it says if
   it does not.
7. **Charity picker (Philanthropy).** Success: real causes, one selectable, none with a placeholder
   name.
8. **Paywall. MONEY.** Success: real products and prices load. If the products never load, write
   down what the screen shows; there is no skip in Release.
9. **Starting schedule.** Check each row's timing label against the hours in it (R17: an afternoon
   block can be labelled "Mornings").
10. **Celebration, then Home.** Success: Home shows only modules with something in them. No zeros,
    no placeholders.
11. **Set up a session:** terms, the new path chooser, review. Note whether the chooser offers
    Future (the second door in R5).
12. **Active session.** Success: a shielded app shows the Tithe shield; the countdown ticks each
    second and survives locking the phone; the Live Activity appears.
13. **End early.** Hold to confirm (about one second), walk the exit chain to the obligation
    screen. **Do not settle it unless you mean to. MONEY.**
14. **Let one session run out.** Success: completion is stated plainly, nothing celebrates.
15. **Schedule, Clarity, Community tabs,** then **Worthy Habits.**
16. **Profile.** Expected to be the pre-redesign Settings inside the new shell (R9).
17. **Repeat Home, the terms screen and the habits column at 135%** (Settings, Accessibility,
    Larger Text, first accessibility step). The brief asked for these and a simulator cannot reach
    them. After what the fork does at that size (D3), look hard at every headline near the top.
