# Build-29 hardware QA findings (2026-09-17 · 2.0 (29) · device: Ireland's iPhone)


> **CORRECTION 2026-09-20 (launch-readiness audit; verified in code by the controller).** Every statement in this file that treats "377 calories" as REAL Health data read from the founder's phone is wrong. Build 29 on that phone was a DEBUG build, and in DEBUG `HealthKitService` never touches HealthKit: `requestAuthorization()` is `#if DEBUG`-stubbed to verified-true (`Tithe/Services/HealthKitService.swift:223-235`) and the figures come from `loadMockData()` (`:645-650`), where active calories are `347 + 30 per tick`; **377 is the mock's second tick.** It proves nothing about Health authorisation on the device. Worse, until `2026-09-20` the app's entitlements file never carried `com.apple.developer.healthkit` (`Tithe/Tithe.entitlements`; `git log -S` finds no commit that ever added it), so on a signed non-DEBUG build Apple refuses `requestAuthorization` outright and the Fitness path could verify nothing. The entitlement was added on 2026-09-20 with a tripwire test; the App ID must carry the HealthKit capability (the founder's signed archive on 2026-09-23 will show it), and only a RELEASE-configuration build on hardware can show real Health data. The original text stands below as history.

Runsheet: `QA-RUNSHEET-BUILD29.md` · artifact https://claude.ai/artifact/UYUwJbv7FM2dtktLoBCyUH

## Pre-pass (not a leg)

- **Device signing took the morning** (no Apple ID in Xcode, missing WWDR G3 intermediate, keychain reset, a damaged signing key). Fixed; recorded in agent memory.
- **First launch opened on the old trial-ended paywall.** Not a bug: Xcode installed over July's app, so July's signed-in, past-onboarding, lapsed-sandbox state carried over and Gate 3 (`TitheApp.swift:512`) paywalled correctly. Resolved by deleting the app and reinstalling. Side observation: the lapsed-member paywall is still the legacy `PaywallView`; it has no redesign draw.

## F-1 · FOUNDER TO-DO — the attention audit's questions and answers need rewriting (FD-89)

Founder, on device, 2026-09-17: "this question and answers need to be better. either we can change them here or please note this as a to-do for me separately" — then "same for this" on the next two screens. Four screens, one flow (onboarding, so outside the three-question copy test; this is a quality call, not a law violation).

| # | screen | now | what is weak (controller's read, for the rewrite) |
|---|---|---|---|
| 1 | `auditPlatforms` | "Which of these takes the most?" / "All that apply." · Instagram, TikTok, X, YouTube, Reddit | **No "Other apps" option** (founder's first note). Engineering fact: the service model `AuditPlatform` (`AuditQuestionBank.swift:8-35`) already supports Snapchat, Facebook, Shopping and **"Other apps" with its own question set** (`:131`); the redesign screen's own enum `RedesignAuditPlatform` (`AuditContentBlocks.swift:377`) pins five, from `screens/02-onboarding.md`. Adding the option is small once the list is decided; it moves a spec-pinned order, a pin (`AuditScreensPinTests.swift:78`) and the `auditPlatforms` fixture. |
| 2 | `auditRatings` | "What did it give back?" · per app: Worth it / Not sure / Not worth it | "It" is ambiguous (the app, or the time spent in it). The same three-pill verdict repeats identically for every app picked, so five apps is fifteen identical buttons. "Not sure" is an easy exit that yields no signal. *Not yet traced:* what each rating drives downstream (`RedesignAuditFlowModel.rate(_:)`, `:74`); the rewrite should know that first. |
| 3 | `auditCommitments` | "What do you want back?" / "All that apply." · My mornings, Evenings at home, Focus at work, Time with people | Mixes times of day (mornings, evenings) with pursuits (focus, people), so the choices are not parallel. No way to name something else. |
| 4 | the "Noted." reflection | "Noted." / "You want your mornings back. Nothing is set yet. You set your own Tithe." | *Not yet checked:* what it says when several answers are picked on screen 3 (the device run picked one). Three short sentences doing three jobs. |

**Next step when you're ready:** decide the intent of each screen (what the answer is FOR), then the words. The lane implements from there in one short plan; the "Other apps" option alone can land sooner on your word, since its label already exists in shipped code.

## F-2 · FOUNDER TO-DO — redesign the app-selection screen (FD-90)

Founder, on device, 2026-09-17: "make a note for me to redesign this screen." Screen: `appSelection`, before the picker opens ("What gets shielded." / "These apps close while you reclaim. You choose them from your own phone, in the next step." / footnote "Apple shows the list. Tithe only ever sees a count." / "Choose apps").

Observations to carry into the redesign (controller's read, not a brief):
- **Most of the screen is empty.** The copy sits at the top and the footnote and pill at the bottom, with roughly 60% of the height blank between them. It is the moment a member decides what Tithe takes from them, and nothing on screen shows it.
- **It is a two-state screen** (plan 1a): after the picker returns, the `.set` state draws the chosen count. The redesign should be done for both states together.
- **Two lines repeat on the Apple picker sheet**, "What gets shielded." and the footnote, so the member reads both twice in one sitting (`cross-surface-duplicates.md`).
- The copy pass flagged the sub-line's second sentence as narrating the pill beneath it. Onboarding is exempt from that test by your ruling, so this is input, not a finding.

## F-3 · FOUNDER TO-DO — edit the copy on the amount screen (FD-91)

Founder, on device, 2026-09-17: "same for this screen - specifically to edit the copy." Screen: `amountFuture` — "Set your Tithe." / "What is this time worth to you? Choose the amount that moves if you end early." / "$10" / "each time you reclaim" / range "$10" to "$200" / "Continue".

Notes for the edit (controller's read):
- **The caption can read as a charge.** Under the figure, "$10 each time you reclaim" sits one line below a sub saying the amount moves only "if you end early". A member skimming the big number and its caption can read it as $10 per session. On a money screen that is the line to fix first.
- **The sub does two jobs:** it asks a question, then gives an instruction.
- **Prior rulings on this screen:** the headline "Set your Tithe." was confirmed under FD-4, and the $200 cap is the shipped limit (the prototype's $10–$500 rails were ruled against under FD-34). Changing either reopens a ruling rather than editing copy.

## F-4 · FOUNDER TO-DO — a slider for the dollar amount (FD-92)

Founder, on device, 2026-09-17: "I also want the previous screen that I shared to have a slider feature for the dollar amount." Screen: `amountFuture` (the same screen as F-3).

Facts for the design (verified in code):
- **The bar under "$10" already looks like a slider and is not one.** It is a fill indicator only, drawn as `(value − 10) / 190`; the amount changes only through the − and + buttons (`BranchContentBlocks.swift`, the amount dial). A member will reasonably try to drag it.
- **The buttons step in $5.** From $10 to the $200 cap is 38 taps.
- **The same dial is shared by three screens:** the Future amount, the Philanthropy amount, and the Fitness target. A slider on one and buttons on the others would be inconsistent, so decide whether all three change.
- Carry over what the buttons do today: the $5 step, the $10 and $200 limits, a haptic on each change (fix plan A), and VoiceOver's adjustable control so the amount can still be set without dragging.

## F-5 · KNOWN, DELIBERATE — the three link screens are the pre-redesign flow (and FD-27 never landed)

Founder, on device, 2026-09-17, on "Where does your Tithe go?", "Link your checking account." and its repeat: "this screen is not in the correct brand identity / design system" · "same for this one" · "and this one".

**Cause (verified in code).** All three are `Screen9B_LinkAccounts`, the shipped pre-redesign link flow. The redesign's four link screens exist (`LinkChooseScreen`, `LinkCheckingScreen`, `LinkConsentScreen`, `LinkCompleteScreen`) but render only on a seeded DEBUG launch: `RedesignOnboardingContainerView.swift:127-146` shows `RedesignLinkFlow` when an `OnboardingSeed.link` argument is present and `Screen9B_LinkAccounts()` otherwise. That is **ruling B2** (plan 2, 2026-09-10): "until conversion the flagged build shows the shipped link screens." The conversion is the **link bridge v2 live conformer**, a staged proposal in launch gate 2 that the founder converts, because it moves `Screen9B_LinkAccounts`'s private Plaid/Dwolla success handler (money path, hard gate). So the design-system miss is real and expected, and it clears the day the proposal is converted. Not a bug in the build; **a founder conversion that has been waiting since 2026-09-12**.

**A ruling that never landed (register-vs-code conflict; code wins).** FD-27 (2026-09-11) records "the Investments destination is hidden behind `LinkAccountsPolicy.brokerageEnabled = false` on both the shipped and the redesign link screens." **No `LinkAccountsPolicy` type exists anywhere in `Tithe/`**, and the device shows "Investments · Grow your future." as a selectable option on the shipped screen. Either the flag was planned and never written, or the register recorded intent as fact. Corrected on FD-27's row, dated. Consequence: a member can choose Investments today, and the shipped handler's own comment (`Screen9B_LinkAccounts.swift:578-598`) says a brokerage account can fail Dwolla funding-source creation.

**What the founder can do:** (1) convert the link bridge v2 proposal (gate 2) and the three screens become the redesign's; (2) decide whether Investments is hidden now on the shipped screen, which is a one-line policy the register already claims exists.

## F-6 · FOUNDER DECISION — why the starting-schedule intake still exists, and the merge (FD-93)

Founder, on device, 2026-09-17, on "A FEW QUESTIONS." (old chrome): "why does this screen still exist? Its redundant against the audit in the prior onboarding screens. the best of both should be combined into one intake quiz."

**Why it exists (verified).** Two separate intakes ask overlapping questions and write to different places:
- **The attention audit** (redesign screens, three questions: which apps take the most, what each gave back, what you want back) writes an `AuditResult` (`AuditResultStore.swift`) and generated `commitments`; it surfaces as Clarity's audit card (`RedesignClarityTab.swift`).
- **The starting-schedule intake** (this screen, shipped chrome, three questions: when attention slips, how much focused time, plus one more below the fold) builds a `StartingSchedule` draft (`Models/StartingSchedule.swift`) that becomes `FocusSchedule` rows through `ScheduleService` when the member accepts the reveal.

The prototype draws **no intake node at all**. Plan 3 (2026-09-12) had to produce a schedule from somewhere, so ruling C2 kept the shipped three-question intake in its shipped chrome and handed its draft to the redesign's reveal. That is **FD-28**, open since then. So the screen exists because the redesign never designed a replacement, and the redundancy the founder sees is real: "What do you want back?" (audit: mornings, evenings, work, people) and "When does your attention slip most?" (intake: mornings, workday, evenings, late night) are the same question asked twice with different lists, and neither answer informs the other.

**The founder's direction:** one intake quiz, the best of both, whose answers feed BOTH outputs (the audit result and commitments, and the starting-schedule draft). Filed as **FD-93**. It folds in FD-28 and FD-89 (the audit rewrite), since all three are the same design job.

## F-7 · FOUNDER TO-DO — a bridge screen before the schedule reveal, for granular set-up (FD-94); and the reveal's two controls (FD-95)

Founder, on device, 2026-09-17, on "Your schedule." (the reveal): "make a note that there should be a bridge screen before this one where the user can be more granular in their schedule set up" — then: "the button CTA and sub CTA need to be changed, they dont make sense."

- **FD-94, the bridge screen.** Today the flow is: three coarse questions → a drafted schedule → accept ("Looks right") or discard ("Start from nothing"). There is no step where the member shapes the draft (days, exact times, how many blocks) before being asked to accept it. The founder wants one. Design input: it belongs INSIDE the merged intake FD-93 rather than as a separate screen bolted between the intake and the reveal, since the intake is being redesigned anyway; and the reveal's rows should become editable in place if the bridge is not a whole screen.
- **FD-95, the reveal's controls.** "Looks right" (primary) and "Start from nothing" (quiet link). The founder says they do not make sense. Controller's read: the pair presents a false binary, accept everything or nothing, with no "change this" between them — which is FD-94's gap seen from the button. Both strings are shipped copy from plan 3 (ruling C2, OB-1 hybrid) and are `final` in the register; the rewrite is founder copy and lands with FD-93/FD-94.

## F-8 · DEFECT — the schedule reveal labels an afternoon block "Mornings"

Seen in the founder's own screenshot of "Your schedule." (2026-09-17): two rows, both titled **Mornings**, one at 8:00–9:00 AM and one at **1:00–2:00 PM**. Not reported by the founder; caught from the picture.

**Cause (verified in code).** `RedesignScheduleRowMapping.swift:28` labels every row with `CopyBank.StartingSchedule.timingLabel(answers.timing)`, the member's chosen timing, regardless of the block's own hour. When the intake's amount answer yields two blocks, the builder places the second one in the afternoon and the mapping still stamps it "Mornings". A state line that is false (test 2), on the screen that asks the member to accept the draft as "Looks right".

**Fix shape:** the row label derives from the block's `startHour` (the session loop already has that mapping: `RedesignSessionLoopMapping.swift:117`, `5..<12 → morning`), not from the intake answer. One line plus a pin on a two-block draft. **Owed to whichever plan lands FD-93/FD-94**, since the intake and the reveal are being redesigned together; if that is far off, it is a one-line fix plan on its own.

## F-9 · FOUNDER TO-DO — edit the Home copy (FD-96)

Founder, on device, 2026-09-17: "make a note that I need to edit the homescreen copy." Screen: the standard Home, `.empty`/idle variant — "Your time is still yours." / "Start reclaiming" / the upcoming cell.

**What passed on the way (Leg H, partial):** the Home shell renders on hardware with the photograph; the upcoming cell built by fix plan A draws with the real day and the member's own stake — "Thursday 1:00PM to 2:00PM / $20 to Future if it ends early" — the first time it has been seen outside a simulator.

## F-10 · QUESTION ANSWERED — "why Apple's calendar and not Google Calendar?" (routes to P-13)

Founder, on device, 2026-09-17, on the Calendar permission sheet from the session terms screen. **Verified:** the app reads calendars only through Apple's EventKit (`CalendarService.swift:156`, `requestFullAccessToEvents`); there is no Google Calendar API, sign-in or dependency anywhere in the project. EventKit reads the phone's Calendar database, which carries every account the member has added to iOS, Google included (the service already flags CalDAV sources, which is what Google is, `CalendarService.swift:38`). So Google events DO arrive through this one prompt, provided the Google account is added under iOS Settings → Calendar → Accounts; the picker (`CalendarChooserView`) then offers its calendars. A Google account used only inside the Google Calendar app, never added to iOS, is invisible, and would stay invisible without a direct Google integration (OAuth, a new dependency, a second permission), which the lane does not recommend for V1 when iOS already bridges it.

**The real defect is the label.** "Google Calendar" appears as the Schedule tab's source label (`ScheduleScreen.swift:394`) and as a connected row on Profile (`ProfileScreen.swift:395`). Both are prototype literals; the app has no such connection. That is **P-13**, already proposed (2026-09-14, "the Schedule board's 'Calendar' source label"), and this is the founder-visible consequence: the app names an integration it does not have. Recommendation: P-13's rename to the truth ("Calendar"), and the Profile row shows the calendars actually chosen in the picker rather than a brand.

## F-11 · FOUNDER DIRECTION — the path choice comes before the terms (FD-97)

Founder, on device, 2026-09-17: "the flow order is off. when the user clicks 'start reclaiming', they are then met with the second screen to choose their redirect path, but that should have been first."

**Verified.** `RedesignSetupFlow.swift` walks the shipped `SetupFlowModel`'s linear step chain: `.setup` (the shipped terms builder, `SessionSetupView`, kept under FD-34) → `.paths` (`CommitPathsScreen`, "Where it redirects") → `.review`. So the member sets the amount and time first and only then is asked where it goes. Reordering is a change to the shipped step chain, not to a screen: small, but plan-worthy. One consequence to decide with it: the terms screen's own "FUTURE ˅" control already picks the path, so with paths first that control is either pre-filled by the choice or removed, otherwise the member picks the path twice.

## F-12 · DEFECT — the path chooser names destinations the member does not have

Seen in the founder's screenshot pair (2026-09-17): the terms screen shows the member's real linked account, **"Ally Bank Savings ••••7731"**; the next screen's Future panel reads **"Vanguard brokerage"**, Fitness "10,000 steps", Philanthropy "Direct Relief".

**Cause (verified in code).** `CommitPathsScreen.Copy.destination(for:)` (`CommitFlowSessionScreens.swift:115-120`) returns three prototype literals from `Tithe Commit Flow.dc.html:392-396`, and takes only the path, never the member's account, goal or charity. The live mount (`RedesignSetupFlow.swift:42`) has no way to pass them. So on a live surface, at the moment the member chooses where their money goes, the app names a brokerage they never linked. That is a false statement about money on a live screen: the same class as the Health footnote (D-5) and the 21:22 stamp (D-1), and it sits on a screen that *precedes* a money commitment.

**Fix shape:** the three sub-lines come from the member's state (the linked destination's display name, the fitness goal in native units, the chosen charity), the way the terms screen and the fulfil screen already do; a pin that the screen names no literal destination; fixture nodes keep the prototype values through the same `content:` shape plan 8 used. **Lands with FD-97** since it is the same screen, or as its own short plan if FD-97 waits on the founder's design.

> **FIXED 2026-09-18** (`be1718d`, setup-flow truth-fixes plan Task 2). The panels now name the member's own destinations — composed only from shipped values and the terms screen's own fallbacks — never the prototype's "Vanguard brokerage" / "Direct Relief" literals. Fixed on the simulator; not re-walked on hardware (the founder deleted build 29 on 2026-09-18, F-26).

**For FD-92:** the terms screen already has the slider (the CL-9 slider, `SessionSetupView`). The onboarding amount screen the founder wants a slider on is a different component (the amount dial); the slider component exists to reuse.

## LEG A · PASS — the shield holds on hardware

Founder's screenshot, 2026-09-17 10:49: Apple's shield drawn over a shielded app during a live session — "In session" / "Shielded until it is back on." / "Stay focused". **This is the single most important result of the pass**: Family Controls enforcement is not observable on a simulator, and this is the first evidence since 2026-07-12 that the product's core promise holds on a phone, on the rebuilt core loop. The subtitle is fix plan A Task 4's corrected line, stating a real session rather than a stale key. Remaining Leg A steps (controls do not unlock; shields lift on a normal end; force-quit keeps them up) still to be reported.

## F-13 · FOUNDER QUESTION — "can we edit this screen design?" (FD-98)

Answer, verified against `ShieldConfigExtension/ShieldConfigurationProvider.swift:145-153` and Apple's `ShieldConfiguration` API: **partly, and Apple draws the line.** The OS shield exposes exactly seven knobs — background blur style, background colour, an icon image, a title (text + colour), a subtitle (text + colour), the primary button's label and background colour, and one optional secondary button label. No layout, no custom views, no photography, and **the system font only**: Neue Haas cannot be used here, so this screen can never fully carry the design system. What CAN change: every colour (the ground is already the app's warm dark, the button the app's blue), the icon, all three strings (register-gated: the title is P-25, the button label P-17), and whether a secondary action exists. The shield's design brief is therefore: the best screen Apple's seven knobs allow, and the redesign's own in-app shield (`ShieldScreen`) carries the full identity when the member opens Tithe.

## F-14 · DEFECT — the shield shows Apple's hourglass because the extension's logo imageset is empty

Seen in the Leg A screenshot: the shield's icon is iOS's default blue hourglass. **Cause (verified):** the provider asks for `UIImage(named: "TitheLogo")` (`ShieldConfigurationProvider.swift:148`), and the extension has its own catalog with a `TitheLogo.imageset`, but that imageset's `Contents.json` lists three image slots with **no filenames** — no PNG was ever added — and the built `ShieldConfigExtension.appex` contains no `Assets.car` at all. `UIImage(named:)` returns nil and iOS substitutes its hourglass. The app target's own `TitheLogo.imageset` is the populated one; extensions do not see the app's catalog.

**Fix shape:** copy the logo's PNGs into the extension's imageset (a resources change, no code), confirm `Assets.car` appears in the built `.appex`, and add a pin that the extension's imageset lists at least one filename so it cannot silently empty again. It is the one shield knob that is purely ours and it has been showing Apple's icon on every member's phone. **Owed to whichever plan next touches the shield (the shield plan, FD-59/FD-69), or a one-line fix plan now.**

## F-15 · FOUNDER TO-DO — the unlock gate's body copy becomes dynamic (FD-99)

Founder, on device, 2026-09-17, on the unlock gate ("2m reclaimed so far" / "This is what keeping it up looks like." / the month and year tiles / "Keep reclaiming" / "End now"): "this screen is strong, but we need to make a note to update the body copy and ensure its dynamic in the sense of what the persons goals and priorities are and time of day."

**Verified.** The tiles are computed (the month and year projections take the live figure). The body line is not: `CommitUnlockScreen.Copy.consistencyLine(year:)` (`CommitFlowSessionScreens.swift:570-571`) interpolates only the year figure into a fixed sentence — "…a language begun, an instrument learnt, a body retrained. One evening a week does that." — so it says "one evening a week" to a member reading it at 10:51 in the morning, and names pursuits the member never chose. Mounted live by `RedesignExitChain.swift:26`.

**Direction.** The sentence draws on (a) what the member said they want back (the audit's commitments; today "My mornings" etc., and whatever the merged intake FD-93 asks), (b) their path and goal, and (c) the time of day the gate is reached. That makes it a small copy system, not a string: a handful of register-final fragments chosen by state, the way `HomeStateResolver` picks Home's variant. **Depends on FD-93** for the inputs. Also settles **P-34**: the founder calls the screen strong, so the headline stays as is.

## F-16 · DEFECT — the path dropdown on the terms screen cannot be tapped (FD-101)

Founder, on device, 2026-09-17: "important flag -- the dropdown next to fitness where the user can change their redirect path is too close to the exit icon which makes it impossible to click the dropdown."

> **CORRECTED 2026-09-17, same morning, against the controller.** The cause below is wrong. `SessionSetupView.swift:329-345` draws the "FUTURE ˅" pill as a **static `Text` with a decorative chevron and no tap handler at all** — its own comment says the chevron "stays a static display… never a dead tap target implying a switch", written when the path-switcher screen did not exist. It exists now (`CommitPathsScreen`). So the founder could not tap it because there was nothing to tap: a drawn affordance with nothing behind it, the same class as Clarity's inert chips cut yesterday. Not a hit-target collision. The legacy "YOUR METHOD." sheet the founder reached is presented from the **legacy Settings tab** (`SettingsView.swift:554`, `showMethodSwitcher` → sheet at `:979`), which is the live Profile tab — which is also how the founder switched to Fitness after onboarding. **FD-101 and FD-102 are one defect**: the pill on the terms screen becomes the entry to the redesign path chooser, and the legacy sheet's Settings route retires with plan 9. Fixed in `plans/2026-09-17-setup-flow-truth-fixes.md` Task 3.
>
> **FIXED 2026-09-18** (`14d59b1` Task 3 + `67883b5` fix round 1). The pill now opens `CommitPathsScreen`; the hero figure's hit-testing is flag-gated so Release is untouched; the chosen path re-seeds the stake only on a real path change. Fixed on the simulator; not re-walked on hardware (the founder deleted build 29 on 2026-09-18, F-26).
>
> **WHAT THIS FIX ALSO DID, recorded 2026-09-18** (whole-plan review, I-3; verified-in-code). The pill is a THIRD door onto the Fitness path, and like the other two it never requests Health. Its pick writes `onboardingState.selectedMethod = .wellbeing` directly (`SessionSetupView.swift`, the chooser's `pickAction`), while `includesHealth` is evaluated only in onboarding — `RedesignOnboardingContainerView.swift:72`, `includesHealth: state.selectedMethod == .wellbeing`. So F-23 / FD-108's structural defect now has one more entrance, and this plan deliberately did not treat it: the behavioural fix (ask for Health at the moment Fitness becomes the path, wherever that is) is the founder's call under FD-104 and is not a lane change. **Bounded, not harmless:** a member who reaches the earn-back lock without verified Health access is not held behind an unmeetable goal — `SessionService.chooseFitnessEarnBack` (`SessionService.swift:1309-1380`) refuses the lock on positive evidence that it cannot read, and a tap that beats its re-probe clears out as a plain early exit rather than assuming a grant. What is NOT bounded is the session itself: it starts, the progress tick reads nothing, and the member is told a goal the app cannot see. Fix routes to FD-108 / FD-104.
>
~~**Cause (verified in code):** in the shipped terms builder `SessionSetupView.swift` the close button is a 44×44 `xmark` in an `HStack` (`:305-319`) and the path menu ("FUTURE ˅", `chevron.down` at `:334`) sits in the next `HStack` directly beneath it with no vertical spacing (`VStack(spacing: 0)`, `:305`). The close button's 44pt hit area overlaps the menu's row, so a tap on the menu lands on close. A hit-target collision on the one control that changes where the member's money goes.

**Fix shape:** give the header row room (the design law's rhythm, not a magic number) or move the close control to the trailing edge, and pin the two frames do not intersect. Small; on the shipped screen kept under FD-34. **If FD-97 lands (paths chosen before the terms), this menu may leave the screen entirely**, so fix the collision now and let FD-97 decide the control's fate.

## F-17 · KNOWN, DELIBERATE — "YOUR METHOD." is the legacy method sheet (FD-102)

Founder, on device, 2026-09-17, on "YOUR METHOD." (blue ground, red CHOSEN chip, SAVE): "this screen needs to be updated with the new design system."

**Verified:** this is the shipped method picker, `Tithe/Screens/Screen6_Redirect.swift` (copy from `CopyBank.swift:1648`), reached from the terms screen's path menu. *(Corrected 2026-09-17 minutes after filing: the first version of this line named `Screen3_SignIn.swift`, a grep error, not the method screen.)* Its redesign equivalent already exists and is live one step later in the same flow: `CommitPathsScreen` ("Where it redirects", the three photographic panels). So the member can meet the same choice twice, once in each design language. **Direction:** the terms screen's path menu presents `CommitPathsScreen` (or, under FD-97, the path is chosen before the terms and the menu goes). Either way the legacy sheet retires from this route. Depends on FD-97's ordering decision; the panels' prototype-literal destinations (F-12) must be fixed before the redesign screen carries this job.

## F-18 · FAILURE POINT — "I cannot start a Fitness session; the button is grey and does not trigger the Health connect" (FD-103)

Founder, on device, 2026-09-17, on the terms screen with the Fitness path, "Select apps ›" showing no selection, "Start reclaiming" greyed.

**Cause (verified):** `SessionSetupView.canStart` (`:116-122`) on a real device is `durationMinutes > 0 && hasApps`. **No apps were selected** ("Select apps ›" with no count), so the button is disabled. It has nothing to do with Fitness or Health: **the terms screen never requests Health authorization at all** (no `HealthKitService` call in `SessionSetupView.swift` or `RedesignSetupFlow.swift`). Health is requested at these sites only:
    Tithe/AppGroup.swift:252:        /// HealthKitService.requestAuthorization; read by SessionService before it
    Tithe/Screens/Screen10_HealthKitPriming.swift:64:                        await healthKitService.requestAuthorization()
    Tithe/Screens/PermissionsSequenceView.swift:23://     HealthKitService.requestAuthorization(); a denial is what the PROB
    Tithe/Screens/PermissionsSequenceView.swift:813:                await healthKitService.requestAuthorization()
    Tithe/Screens/Redesign/Integration/RedesignPermissionsBridge.swift:60:                await health.requestAuthorization(
    Tithe/Screens/Redesign/PermissionsScreen.swift:123:// `UNUserNotificationCenter.requestAuthorization`, `HKHealthStore.re
    Tithe/Screens/Redesign/PermissionsScreen.swift:126:// / `healthKitService.requestAuthorization()` (`Tithe/Screens/Permis

Two defects in that, both real:
1. **The disabled button gives no reason.** Nothing says "choose your apps first". Silence at the point of friction, which the founder's own acknowledgement law (Do NOT #7 as amended) names a defect. Worse, `canStart` skips the apps gate on the simulator (`#if targetEnvironment(simulator)` returns `durationMinutes > 0`), which is exactly why no simulator pass ever met this state. A device-only branch with no device pass is an untested branch.
2. **A Fitness session can be set up without Health ever being asked on this screen.** If the member tapped "Not now" on the onboarding Health step (the founder likely did, mid-pass), the terms screen offers no way to grant it, and the session's earn-back has nothing to measure. Whether `beginSession` blocks, prompts, or proceeds unverifiable is the next thing to trace (see the grep above); the honest state is that the request lives in onboarding only.

**Workaround on the device now:** tap "Select apps" and choose at least one; the button enables. For Health: Settings → Health → Data Access & Devices → Tithe, turn the four types on, or re-run onboarding.

## F-19 · FOUNDER DIRECTION — rethink the session terms screen end to end (FD-104, supersedes FD-34)

Founder, on device, 2026-09-17, after F-18: "the user experience is confusing on this screen. It doesn't really walk the user through, and it's not clear that you need to select apps. It's nearly grayed out and hard to read, so we really need to rethink this from a user experience and design perspective."

**What this screen is.** The shipped terms builder `SessionSetupView`, kept in its shipped chrome under **FD-34** (plan 5, ruling L3) because the prototype's `sessionSetup` node draws no app picker and holds no state. It is the screen every session starts from, the highest-traffic screen after Home, and today's pass found six separate problems on it: the greyed button with no reason and the simulator-skipped gate (F-18), the untappable path dropdown (F-16/FD-101), the legacy method sheet behind that dropdown (F-17/FD-102), the path chosen after the terms instead of before (F-11/FD-97), the disabled-state contrast the founder calls hard to read, and the prototype destinations one step later (F-12).

**Direction.** A walked sequence, not a form: the member is led through the choices in an order where each step is one decision and the next is unlocked visibly, so "select apps" cannot be missed and a disabled control never sits there unexplained. FD-97 already fixes the first step (the path); apps are the gate and come next; then time, then the amount on the slider the screen already has; then start. **This supersedes FD-34**: the shipped builder stops being the plan of record. It folds in FD-97, FD-101, FD-102, the terms half of FD-92, and F-18's two defects.

**Process.** This is a founder draw first (the prototype has no such sequence to reproduce), then a full plan with a Gap Audit. It touches `SetupFlowModel`'s step chain and the session start, not the session engine or the money path.

## F-20 · DEFECT — the review screen shows "0 goal" for a Fitness session the member just configured (FD-107)

Founder, on device, 2026-09-17, on the review step ("10M. RECLAIM THEM." / TIME / SHIELDED 1 app / **TITHE: 0 goal** / REDIRECTS TO Fitness): "this screen has an error and shows that their is no goal associated with this session even though i previously selected one."

**Cause (verified in code).** The review builds its TITHE cell from the App Group, not from what the member just chose: `RedesignSetupFlow.reviewCells` (`:80-90`) reads `SessionService.fitnessProgressSnapshot(AppGroup.defaults)` for the target and `AppGroup.Keys.fitnessGoalType` for the unit. Those keys are written by `ConsequenceRecord.persist` (`ConsequenceRecord.swift:122`, a money-path file) **when a session starts** — which is one step *after* the review. Before the first session they are absent, so the target is 0 and the goal type is nil, and `LedgerNarrative.movementPhrase(goalType: nil, amount: 0)` prints the nil-unit fallback: **"0 goal"**. The goal the member set on the terms screen lives in `SessionSetupView`'s own state (`currentFitnessTarget(for: fitnessUnit)`) and is written out only on "Start reclaiming". So on the redesign route, every first Fitness session's review says the member has no goal; on later sessions it shows the *previous* session's goal, which is a subtler lie.

**Fix shape.** The setup flow carries the terms builder's chosen goal (type and target) to the review as data, and the review never reads the App Group before a session exists. `ConsequenceRecord` is not touched: it is the writer at start, which is correct; the review was reading the wrong source. Pin: a review built with a chosen goal and empty App Group defaults names that goal in native units. Also fold in: the nil-unit fallback "goal" should never reach a screen (a pin that `movementPhrase` is never called with a nil type from a live surface).

> **FIXED 2026-09-18** (`71725c2` + `fdf3dea`, setup-flow truth-fixes plan Task 1 and its fix round). The review states the goal the member just chose; its fallback is the member's own stored `OnboardingStore` goal, never the App Group's last session record. Fixed on the simulator; not re-walked on hardware (the founder deleted build 29 on 2026-09-18, F-26).
>
> **THE FOLD-IN IS NOW MET TOO, 2026-09-18** (`d300842`, the plan's final fix wave, item 6; ruling S-10). The fix above left one live route still rendering the nil-unit fallback — a member with NO stored benchmark who reached the review through the `.paths` chooser — and a pin asserted that "0 goal" was the correct render for them. It was not, and the reason is worse than a copy problem: one tap later `SessionService.swift:1788` arms the session from `CompoundFitnessGoal.fromOnboarding()`, which defaults an absent benchmark key to the policy FLOOR (8,000 steps, `OnboardingStore.swift:51`) and applies `FitnessGoalMigration` on the way. So the review said "no goal" about a session that was about to be an 8,000-step obligation. `RedesignSetupFlow.storedGoal()` now composes from that same factory — primary unit, primary target — the way the two shipped siblings of this screen already do (`CommitReviewView.swift:160`, `CommitPathsView.swift:229`); the pin is an AGREEMENT pin (`storedGoal()` == what `fromOnboarding()` will arm) rather than a quotation of the implementation, and its mutant is `fw-stored-nil`. `ConsequenceRecord.swift` and `SessionService.swift` are read, never edited. **No nil unit reaches a live surface on this route any more, and no string was minted to replace it** — the cell states the floor in native units, verified live (`fixwave-logs/shots-live/review-no-stored-goal-floor.png`: a fresh member, Future at the terms step, Fitness picked on the chooser, TITHE `8,000 steps`). The residual the fold-in named is closed; FD-118 (a) closes with it.

## F-21 · FOUNDER TO-DO — the review headline, and the money line on a Fitness session (FD-105)

Same screen. Founder: "also make a note that i want to change the header copy." The headline is `reviewHeadlineFormat = "%@. Reclaim them."` (`RedesignSessionLoopMapping.swift:25`), the prototype's "Two hours. Reclaim them." with the duration substituted; at ten minutes it renders **"10M. RECLAIM THEM."**, which reads as a typo rather than a sentence. Controller's addition: the footnote **"Nothing moves unless you end early."** is money language on a Fitness session, where nothing moves at all and the consequence is the earn-back lock. A false statement of state on the commit screen, alongside the headline the founder wants changed.

## F-22 · FOUNDER DIRECTION — the unlock gate leads with the fitness goal on a Fitness session (FD-106)

Founder, on device, 2026-09-17, on the unlock gate during a Fitness session ("0m RECLAIMED SO FAR", the month and year minute projections): "this screen should show the fitness goal status, NOT minutes. aka calories, steps, active minutes, etc. left to go with the minutes being secondary."

**Direction.** On a Fitness session the hero figure is the goal remaining in native units ("3,200 steps to go"), the minutes become the secondary line, and the projections speak in the goal's terms or step aside. **And the body line is fitness-related on a Fitness session** (founder, 2026-09-17: "the body copy should also be fitness related"): FD-99's dynamic body draws on the path as well as the goals, priorities and time of day, so on Fitness it speaks in steps, calories or minutes of movement, never in reclaimed evenings. This is Do NOT #12 ("native units only for a Fitness obligation") applied to the gate. It also depends on **F-20's fix**: the gate cannot show the goal until the flow carries it. Lands with **FD-99** (the gate's dynamic body copy) since both re-shape this screen by path.

## F-23 · DEFECT — Health is only ever requested on the onboarding path; switch to Fitness later and it is never asked (FD-108)

Founder, on device, 2026-09-17: "i was never presented with the health kit connection screen so I dont think its actually taking in any healthkit data right now."

**Cause (verified in code).** The Health permission step is shown only when the member's ONBOARDING path is Fitness: `RedesignPermissionsFlow` builds its bridge with `includesHealth: state.selectedMethod == .wellbeing` (`RedesignPermissionsFlow.swift:12-22`), and the shipped sequence has the same rule (`PermissionsSequenceView.swift:75`). The founder chose Fitness later, at session setup, through the terms screen's path menu. Nothing on that route asks for Health (F-18: no `HealthKitService` call in `SessionSetupView` or `RedesignSetupFlow`), and `beginSession` checks Screen Time only. So the request never fired, the founder is right that no Health data is flowing, and the session that started at 11:20 is a Fitness session the app cannot verify: `SessionService.swift:1757` guards the progress tick on `health.hasVerifiedReadAccess` and returns without reading, so the earn-back has nothing to resolve against. This is FD-103's second defect confirmed as the founder's actual state, not a latent one — and it is the reason the unlock gate read "0m" and the review read "0 goal" on this run.

**Fix shape.** Health is requested at the moment Fitness becomes the path, wherever that happens (onboarding's fork today; the first step of the walked sequence under FD-104/FD-97), not only in the permissions sequence; and a Fitness session never starts unverifiable: at start, an unverified Health access either prompts or blocks with a reason line, never silence. Touches the setup flow and the session start's pre-checks, not the engine's fitness logic. **Folds into FD-104.**

**On the device now:** the reliable route is onboarding again with Fitness chosen at the fork (delete and reinstall, or a debug reset), so the Health step appears; Settings → Health → Data Access may not list Tithe at all until the app has asked once.

> **A THIRD DOOR, 2026-09-18** (setup-flow truth-fixes plan Task 3, `14d59b1`; recorded in the plan's final fix wave, `d300842`). F-16's fix gives the terms screen's path pill a chooser, and its pick writes `onboardingState.selectedMethod = .wellbeing` directly (`SessionSetupView.swift`, the chooser's `pickAction`) — a third route onto the Fitness path that never asks for Health, since `includesHealth` is evaluated only in onboarding (`RedesignOnboardingContainerView.swift:72`). The defect this finding names is therefore wider after that fix, not narrower. **Bounded** by `SessionService.chooseFitnessEarnBack` (`SessionService.swift:1309-1380`), which refuses to lock a member behind an unmeetable goal on positive evidence of no read access and treats a tap that beats its re-probe as a plain early exit; the session still starts unverifiable, which is what this finding is about. **The behavioural fix is the founder's** (ask at the moment Fitness becomes the path, or block the start with a reason) and stays with FD-108 / FD-104 — the lane recorded the new entrance and did not treat it.

## F-24 · FOUNDER TO-DO — redesign the fitness exit decision screen (FD-109); and a correction to F-23

Founder, on device, 2026-09-17, on "Your session ended early." / "You've already hit 377 of 200 calories today. Nothing owed." / "Unlock my apps" / "Continue session" / "Second early exit this week.": "make a note that i need to redesign this screen."

**What it is.** `FitnessExitDecisionView`, the shipped fitness exit cover — one of the nine **money-path files** the hard gate forbids the lane from changing autonomously, and already the subject of **FD-36** (plan 5, ruling L8: "fitness exit variants with no redesign draw"; the prototype offers two choices, this shipped screen more). So the redesign is a founder draw and a staged proposal, not a lane task. Three things for that draw:
- **"Nothing owed."** — "owed" is on the banned list (`CLAUDE.md` Brand Voice). It ships in a hard-gate file, which is why no plan has removed it; the redesign is the moment.
- **The goal is a whole-day total.** "377 of 200 calories today" means the member had already passed the goal before the session began, so the early exit carried no consequence at all. Whether a Fitness Tithe should be measured from the session's start rather than midnight is a product question the redesign has to answer; as built, a member who exercises in the morning can end every afternoon session free.
- "Second early exit this week." is a count, stated not judged; keep that behaviour whatever the draw does.

**CORRECTION to F-23, against me.** The figure **377 calories is real Health data**: HealthKit returns nothing, not a number, when unauthorised. So on the founder's device Health IS authorised and IS flowing. The explanation consistent with "I was never presented with the Health screen": HealthKit authorisation is per bundle and **persists across delete-and-reinstall**, so the grant from the July build carried over and iOS never re-prompts a decided authorisation. *Inferred from the figure, not observed in Settings*: the founder can confirm at Settings → Health → Data Access & Devices → Tithe. What stands from F-23 is the **structural** defect (a new member who switches to Fitness after onboarding is never asked); what does not stand is my claim that this device had no Health data and that the 0m / 0 goal readings came from that. The 0 goal is F-20's seam alone.

## LEG A · COMPLETE — PASS (founder, 2026-09-17: "leg A is complete")

All six steps: the shield draws over a shielded app during a live session; its subtitle states the real state; its controls do not unlock the app; shields lift on a normal end; a force-quit keeps them up and the reopened app knows the session is running. **The core promise holds on hardware.** Known and not a bug: the title still reads "In session" in a schedule window (P-25). Fixed today, on the next build: the icon (F-14).

## F-25 · BUG — Home locks into "starting soon" with no way to start a session (FD-111); and FD-110, the post-session screen

Founder, on device, 2026-09-17 12:43: on Home showing "You start reclaiming in 17 minutes. / 9 apps will be shielded until 2:00 PM. / View terms / 20m reclaimed this month": "it stuck in that state and all other home screen functions are not working." Earlier: "this screen needs to be re designed - it is the one that shows after a session is complete."

**What the screen is (verified).** Home's `.startingSoon` variant, `HomeSoonScreen`, chosen by `HomeStateResolver` whenever `startingSoonMinutes` is non-nil (`HomeStateResolver.swift:62`, precedence 4), which `HomeView` derives from the next scheduled session via `minutesToImminent` (`HomeView.swift:459`, `minutesToImminent` at `:779-783`: soon when the next start is within **`imminentThresholdMinutes` = 60 minutes**). The founder's accepted starting schedule has a 1:00–2:00 PM block, so at 12:43 Home switched to the countdown.

**The bug (verified).** The soon variant's only control is "View terms" (`CTAKind` is `.none` or `.viewTermsLink`, `HomeCommitFlowScreens.swift:132`; there is no start pill in this variant), and on the live route "View terms" opens the Schedule tab (`HomeView.swift:367`). **There is no way to start a session from Home for the whole imminent window.** A member who has just finished a session and wants another must wait for the scheduled one. That is what "stuck" and "all other home screen functions are not working" describe: the state is correct by the prototype's `homeSoon` node, and the node has no start control. A design gap that reads as a lock-up.

**Fix shape (product decision, FD-111).** Either the soon variant keeps "Start reclaiming" (start now, and the scheduled block simply becomes the running session's end), or the window shrinks to a few minutes, or both. The copy on the variant already passed the three-question test; the missing thing is a control, not a line.

**Workaround on the device:** "View terms" opens Schedule, where the 1 PM block can be edited or removed, which drops Home out of the countdown; or wait for 1:00.

**FD-110, the post-session screen.** A completed session under the flag DOES present a terminal: `SessionCompleteScreen` with "Continue" (`RedesignTerminalFlow.swift:22-26`, the cue plays on appear), and "Continue" returns to idle — which today landed on the soon countdown above. The founder wants that post-session moment redesigned; note that what they photographed is the screen AFTER Continue, so the draw covers both the completion terminal and where it lands.

**Founder, on F-25, 2026-09-17:** "If this is the case, then we absolutely need to rework this logic because it's very unintuitive and confusing, and the overall design and flow need to be heavily improved." FD-111 escalated from a decision to a rework and folded into the session-loop design job with FD-104 and FD-110.


## F-26 · A shield with no way out in Tithe (2026-09-18, founder's iPhone, build 29) — LAUNCH-BLOCKING

**What happened.** Founder, verbatim: "whatever youre doing just blocked my messages app on my actual iphone. please resolve this". Messages was shielded on the phone. The founder resolved it by deleting Tithe ("i deleted it to resolve"). The shield's text, the time, and whether Home showed a session were not captured.

**What it was not (verified).** Nothing in the lane reached the phone: the only build process running at the time targeted the simulator (`xcodebuild test … -destination platform=iOS Simulator,id=21BBED78-8619-4DEC-863D-BC0822AC0764`); the phone was paired but no process installed to, launched on, or messaged it. A simulator's `ManagedSettingsStore` cannot reach a device.

**What it most likely was (not-yet-checked, the app is gone).** Build 29 doing what it was set up to do during the device pass: (a) a weekly `FocusSchedule` firing — the extension shields the schedule's apps with no session (`DeviceActivityMonitorExtension.intervalDidStart`, FD-113), so Home shows nothing to end and the shield lifts only at the block's end; or (b) the calendar auto-start (`CalendarService.triggerIfAllowed`, `:459-491`), which starts a real session with the default app list when a calendar event begins.

**Defect found while answering (verified in code).** `ScheduleService.unregister` (`ScheduleService.swift:107-122`) calls `center.stopMonitoring`, removes the schedule's App Group keys and cancels the reminder, and never clears shields. `stopMonitoring` does not deliver `intervalDidEnd`, so deleting or disabling a schedule DURING its block leaves the shield up with nothing left to lift it except the app being deleted or Screen Time access being revoked. No launch-time sweep clears an orphaned shield either (every `clearShields()` call in `SessionService.swift` sits on a session path).

**Why it is launch-blocking.** A member blocked from Messages, with no control in Tithe that explains or ends it, deletes the app. The founder did.

**The member's only guaranteed exits today:** delete Tithe, or Settings → Screen Time → Apps with Screen Time Access → Tithe → off.

**CORRECTED 2026-09-18 (the shield-way-out plan and the scheduled-blocks-are-sessions plan close
out together).** Fixed in logic and verified on a seeded simulator, NOT yet seen on hardware.
Shield plan Tasks 1–4 (`f77ae74`, `fe7d6f8`, `5d5f18d`, `7cddf02`+`bdcf75e`) make a foreign shield
lift on schedule removal (`ScheduleService.unregister`, `mayLift`) and add a launch/foreground
sweep for an orphaned one (`ForeignShieldService.sweep`). The scheduled-blocks-are-sessions plan
(FD-119) then closed the actual gap the founder hit: a block in progress is now adopted as a real
session — `ScheduleService.ingest` → `SessionService.startSession(... source: .scheduled)` — on
launch, foreground and background refresh, before the orphan sweep runs
(`Tithe/TitheApp.swift:1067-1092`, `:1223-1240`, `:371-397`), so Home shows the active session
screen with "End early" on the member's standing terms instead of a bare, unexplained shield.
Verified on the lane simulator with a seeded block (`.superpowers/sdd/2026-09-18-scheduled-blocks-are-sessions/task-4-logs/shots/`,
commits `ed389d6`, `d7d6e78`, `25a8f1f`, `10dd7dc`, `ff63cb2`). **Not yet true on hardware:** build
29 was deleted from the founder's phone the day this was found (F-26 itself); Leg A2 in
`QA-RUNSHEET-BUILD29.md` walks it on a fresh install, harmless app only, once one is cut.

## F-27 · The background refresh path never reconciled, so it could start a session over a live one (2026-09-18, found while closing F-26) — verified-in-code by two agents, not reproduced

**What happened.** While building the scheduled-blocks-are-sessions plan, both the implementer and
the reviewer of its Task 3 independently found the same pre-existing hole: `TitheApp`'s
`BGAppRefreshTask` handler ran the calendar rescan (`calSvc.rescanIfEnabled()`) without ever
calling `sessionSvc.reconcile()` first. A process iOS launches in the BACKGROUND starts with
`SessionService.phase == .idle` and nothing reconciled, while a `FocusSession` may be persisted as
running (a crash, a kill, an earn-back lock left overnight). `canStartSession`
(`Tithe/Services/SessionService.swift:249-268`) gates a new start on the phase and the outstanding
obligation only — it does not read what is persisted — so a background-launched process could read
"idle, go ahead" over a live session and let the PRE-EXISTING calendar auto-start
(`CalendarService.triggerIfAllowed`) begin a second session on top of the first.

**Status: not reproduced.** No true background launch was produced on the simulator during this
plan (Task 3's own report says so). This is verified-in-code by two agents — the implementer's
recon and the reviewer's Important 2 finding on the same commit — not verified by running it.

**Closed for the background path (2026-09-18, ruling B-7/B-13, commits `25a8f1f` + `10dd7dc`).**
The handler's call order is now `calSvc.scheduleNextRescan()` (`Tithe/TitheApp.swift:371`) →
`sessionSvc.reconcile()` (`:382`) → the scheduled-block adoption fetch and `scheduleSvc.ingest`
(`:391`) → `await calSvc.rescanIfEnabled()` (`:397`). Calling the engine's own public `reconcile()`
method is not an edit to `SessionService.swift`; it is the order `.onAppear` and the scene-active
handler already used. `scheduleNextRescan()` stays first because it only submits a
`BGAppRefreshTaskRequest` and reads no session state, so the 15-minute wake cadence survives even
if the pass is cut short by the task's expiration handler.

**Side effect recorded, no money moves.** `reconcile()`'s housekeeping (Fitness debt lapse/settle,
`autoComplete`) now also runs in the background path, for the first time, wherever it previously
ran only on `.onAppear` or the scene-active foreground. Every one of those effects would otherwise
have happened at the next foreground; nothing here initiates or changes a money transfer.

**Cost to the device pass:** the install, its linked sandbox account and its Health grant context are gone; Legs C (last two steps), D (restore), E, F and G need a reinstall and re-setup.
