# Tithe redesign: evaluation against the number-one bar (2026-09-21)

> **Controller's note, 2026-09-21.** Written by the `tithe-product-designer` agent, which has no
> write tool; saved here by the controller from its report, content unchanged. Everything is
> *asserted-by-others* except what the controller re-opened in code the same day: **gap 1**
> (`RedesignShieldFlow.swift:33` "Stay focused" is `TitheHaptics.tap()` only; `HomeView.swift:1896`
> `.interactiveDismissDisabled(true)`; the only writers of `sessionCoverHidden = true` are the Debug
> seed `:883` and the binding setter `:1830`, which a disabled dismiss never reaches), **gap 2**
> (`HomeScreen.swift:534,544,741,1061,1077,1088` print "to Future", "Complete transfer", "reached
> Future" with no path check at the string site; `ObligationSurface.swift:21` includes `.cause`),
> **gap 4** (`SessionLoopControls.swift:399` DragGesture only, `:417` carries the HOLD hint; the
> commit slider at `:276` has the arrow glyph, the knob does not). Lane commit read: `212cc7f3`.

Nothing was built or run. Labels: **V** = the agent read the code or capture this session. **E** = a
09-20 evaluator's evidence, not re-read. **H** = only hardware can settle it. The release-flag walk
stops at sign-in (`.planning/redesign/release-flag-walk/MANIFEST.md`), so everything after sign-in
was judged from code and the 09-20 fixture captures.

Already staged and not re-found here: U-1, U-4, U-8, U-9 (FD-137); U-10, U-12, U-13 and FD-130(b)
(FD-138). Landed: wave 1 (U-2, U-3, U-5, U-6, U-7 trait, D11 to D15, D18). In the founder's queue:
hunt items 1 to 26, FD-139, FD-140.

## 1. Verdict

Not at the bar yet, for three reasons.

- **What is strong.** The cold open, the fork and the running-session Home are among the best
  visual and verbal work in the category (`release-flag-walk/01-manifesto-beat1.png`,
  `10-fork.png`, `pictures/homeActive.png`). The money path says only what the app can know, more
  carefully than any competitor does.
- **The daily loop is slow and closed.** The first shield comes about thirty screens after launch.
  During every session the whole app is one screen whose main button does nothing. A number-one
  Productivity app is judged on the daily loop, and the loop is where Tithe is weakest.
- **The app is finished in the middle and unfinished at the edges.** Home and Clarity are done.
  Schedule is read-only, Community describes members who are not there, and the fifth tab is the
  old app. Two money surfaces still say the wrong path.

Five of the ten gaps below are small, touch no money-path file and need no new string. Landing them
by Friday makes the first week honest and usable. Onboarding length and the Schedule and Settings
tabs are what actually separate Tithe from number one, and neither is a Friday job.

## 2. The ten highest-leverage gaps not already staged

**1. A running session locks the member out of the whole app. (V)**
- **Today:** the active cover has "Stay focused" and "Unlock options" and nothing else
  (`CommitFlowSessionScreens.swift:431-441`).
  - "Stay focused" is wired to a haptic only (`RedesignShieldFlow.swift:33`).
  - The cover cannot be swiped away (`HomeView.swift:1893-1896`). In Release nothing sets
    `sessionCoverHidden`; the only writer is the Debug seed (`HomeView.swift:882-883`).
  - The running-session Home, with its "View terms" and "End early" that U-3 fixed, is therefore
    unreachable. So is marking a habit or reading Community mid-session.
  - FD-35 has been open since 09-12 and nothing is staged.
- **Cost:**
  - It breaks the Build 24 ruling that a running session never locks the member out
    (`HomeView.swift:1821-1825`).
  - It makes the shield read as a wall rather than a choice, against design-law §7.
  - The best information design in the app never appears.
- **Smallest fix:** give "Stay focused" the job of dismissing the cover to Home. One line, no
  string, no new drawing. The alternative is the shipped chevron-down
  (`ActiveSessionView.swift:259`), which needs Daniel's draw.
- **Size S. Gated file: no. New string: no. Before Friday: yes, with a founder ruling on FD-35.**

**2. Home says a Philanthropy gift goes "to Future". (V)**
- **Today:**
  - The outstanding card prints `Copy.toFuture` and "Complete transfer" with no path check
    (`HomeScreen.swift:534,544`).
  - The settled card prints "reached Future" (`:741`).
  - Gifts reach this card, because the obligation surface includes `.cause`
    (`ObligationSurface.swift:21`).
  - Hunt #20 fixed the fulfil screen only (`RedesignFulfillFlow.swift:52-68`).
- **Cost:**
  - A false statement about where money goes, on Home, breaks design-law §3.
  - FD-131(d) steers the App Review walk to Philanthropy, so a reviewer who ends early will see it.
- **Smallest fix:** branch the card on `record.method`, using the resolver pattern hunt #20 already
  uses.
- **Size S. Gated file: it reads `ObligationSurface` but edits only `HomeScreen.swift` and the
  mapping. New string: `CopyBank.Obligation.giveCTA` exists, and the destination line needs a
  register row. Before Friday: yes.**

**3. First value comes about thirty screens after launch. (V routing, E count)**
- **Today:** the order is set in `OnboardingState.swift:736-803`.
  - Five manifesto beats, thesis, problem, tagline, how it works, path, path detail, the deal, then
    a five-screen audit, all before sign-in.
  - Then permissions, apps, amount, link or cause, paywall, starting schedule, celebration, and
    Home empty (`HomeScreen.swift:772-783`).
  - Then three more setup steps re-asking amount, apps and path (`RedesignSetupFlow.swift:54-79`).
  - Nothing is shielded before roughly screen 33. The first sixty seconds are brand statements, and
    the first choice is on screen 10 (`10-fork.png`).
- **Cost:** this is the largest conversion loss in the product, and it sits in front of a paywall
  with no skip. The research on commitment devices is that take-up, not efficacy, is where they
  lose people (`.planning/research/CONSUMER-BEHAVIOR.md`; not re-read this session).
- **Smallest fix:** take the audit out of first run by routing `.theDeal` to `.signIn`, the path
  `skipAlgorithmAudit()` already takes. The audit stays reachable from Settings
  (`SettingsView.swift:1053-1100`). That removes five screens with no string. The paywall and path
  order are untouched.
- **Size S for the route, L for anything more. Gated file: no (`OnboardingState` is not on the
  list). New string: no. Before Friday: the route, yes, with a founder ruling; a real restructure,
  no.**

**4. The fork's control does not say how it works. (V)**
- **Today:** `TitheKnobConfirm` has a `DragGesture` and nothing else. A tap does nothing and gives
  no feedback (`SessionLoopControls.swift:364,398-410`). There is no arrow on the knob, unlike the
  commit slider. The VoiceOver hint is the hold hint on a control that is dragged (`:417`).
- **Cost:** this is the most important screen in the app. A member who taps three times concludes
  they are trapped. The audit held this for a ruling; nothing is staged.
- **Smallest fix:** put the `arrow.right` glyph the commit slider already carries on the knob, and
  correct the hint. No string. A label that names the gesture is a copy-register decision.
- **Size S. Gated file: no. New string: no for the glyph. Before Friday: yes.**

**5. The Schedule tab is read-only. (V)**
- **Today:**
  - The tab wires only the calendar-permission action and an empty retry
    (`RedesignScheduleTab.swift:73-83`).
  - There is no add control: the empty board has no button, and the file says so itself
    (`:16-18`). `selectedDay` is always nil (`:39-43`).
  - Editing lives under Settings, "FOCUS SCHEDULES", "My Schedules" (`SettingsView.swift:160-163`).
  - Onboarding writes up to 14 blocks (`RedesignOnboardingContainerView.swift:213-226`). A member
    then finds they cannot change those blocks from the tab named after them.
  - FD-45 and FD-47 are open and unruled.
- **Cost:** the first automatic shield is a moment that decides whether the member trusts the app.
  They go to Schedule to adjust it and find the tab inert.
- **Smallest fix:** push the shipped `ScheduleListView` from the empty board and the rules row.
- **Size S to M. Gated file: no. New string: the shipped add control exists
  (`ScheduleMonthView.swift:389-404`), register status not checked. Before Friday: yes, if ruled.**

**6. The fulfil screen tells the member to link an account and offers no way to do it. (V)**
- **Today:**
  - "Link the account you put it into." (`ObligationScreens.swift:502`) sits over a block holding
    only the claim pill and the attest link (`:451-472`).
  - The shipped Home offered `CopyBank.Obligation.linkCTA` (`HomeView.swift:1165-1168`).
  - Onboarding lets the member defer linking at every step. A Future member who deferred is told to
    link, has no control that links, and is blocked from the next session.
- **Smallest fix:** make the not-linked state's primary open the existing link flow, as hunt #18
  did for the cause picker.
- **Size M. Gated file: it calls `BankConnectionService` through the existing bridge and edits no
  gated file. New string: `linkCTA` exists. Before Friday: tight; needs a device walk.**

**7. The end of a session is silent when the phone is down. (V code, H behaviour)**
- **Today:**
  - The completion notice is created one second after an in-process call
    (`NotificationService.swift:212-226`).
  - Its only callers are the live timer and reconcile (`SessionService.swift:1620,1744`).
  - Nothing is scheduled for the end time at start, and no extension posts anything (grep of the
    three extension folders returned nothing).
  - A member who put the phone down, which is the intended behaviour, gets the notice the next time
    they open Tithe.
- **Cost:** the moment the accumulation should be felt is missed, and the apps quietly return
  without the member knowing.
- **Smallest fix:** schedule the existing string for the end date at start, and cancel it on early
  exit.
- **Size M. Gated file: yes (`SessionService`), so this is a staged proposal. New string: no.
  Before Friday: as a proposal only.**

**8. Every start asks for the path twice. (V)**
- **Today:** the terms screen already opens the path chooser from its header pill
  (`SessionSetupView.swift:554-611`). The flow then forces the same chooser as step two
  (`RedesignSetupFlow.swift:59-71`). The path is a standing decision, and the member is asked it
  every day. B-17 noted there is no way to repeat the last session.
- **Smallest fix:** show the forced chooser only when no path is set. The commit-time Health check
  already re-reads the path (`RedesignSetupFlow.swift:128-135`).
- **Size S to M. Gated file: no. New string: no. Before Friday: possible. It changes the commitment
  ceremony, so it is the founder's call; the agent's taste call: cut the forced step.**

**9. The fifth tab is the old app. (V)**
- **Today:**
  - `TitheApp.swift:717-719` mounts the pre-redesign `SettingsView`.
  - It has thirteen sections, the old colour and type tokens, and wording design-law §1 retired
    ("FOCUS SCHEDULES" at `:160`, "SESSION" at `:1106`).
  - "SHIELD GROUND" is read only by the old session view (`ActiveSessionView.swift:65`), which
    Release draws only during the Fitness earn-back lock.
  - "APPEARANCE" offers Light while four tabs are fixed dark (`RedesignHomeFlow.swift:225`). What
    Light does to those tabs is not yet checked.
  - "Manage habits" opens a second habits screen (`:1021`), different from the one Clarity opens.
- **Canon flag, not relitigated:** the tab is labelled "Settings" (`CopyBank.swift:1288`) where the
  locked navigation says Profile.
- **Smallest fix:** under the flag, hide the two controls with no effect and point "Manage habits"
  at the redesign flow. The full Profile rebuild is Daniel's surface, after launch.
- **Size S. Gated file: no. New string: no. Before Friday: yes.**

**10. Community describes members who are not there. (V)**
- **Today:**
  - The headline is "Members, this week." (`CommunityScreen.swift:270`), over editorial Tithe
    wrote, with no author (`RedesignCommunityMapping.swift:55-64`).
  - "Show where yours went. Share" is a label, not a button (`CommunityScreen.swift:244-261`).
  - The feed falls back to bundled pieces, so a failed load shows as live and the quiet state never
    appears (`RedesignCommunityTab.swift:69-72`). That last point is hunt #10, still open.
- **Cost:** breaks design-law §3 and §10 from the first day.
- **Smallest fix:** hide the share row until it is a button. The headline is a copy-register
  question (FD-51); the agent stops there.
- **Size S. Gated file: no. New string: no for hiding the row. Before Friday: yes.**

**Two canon collisions to surface, not rank.**
- **The fork line is gone.** "You set this consequence, we're just keeping your word" is the brand
  brief's counter to members treating the Tithe as a price they can pay to leave. It appears
  nowhere in `Tithe/`: a grep for "keeping your word" returns nothing, and
  `SessionExitScreens.swift:97-100,184-186` carry the fork's actual strings.
- **The six shield quotes have no home in Release.** Their only consumer is the old Community feed,
  which the redesign does not mount (`CopyBank.swift:1300-1316`).
- Both are questions for the CMO and the founder. No wording is proposed.

## 3. Already excellent. Do not touch.

- **The exit chain names no amount until the decision is made.** This is held in the source as an
  invariant (`CommitFlowSessionScreens.swift:485-487`, `SessionExitScreens.swift:11-21`). It is the
  most principled thing in the product.
- **Claimed is never shown as verified.** The fulfil footnote says "It cannot move the money for
  you." (`ObligationScreens.swift:495`).
- **Absence over fabrication.**
  - An empty label draws no figure (`HomeScreen.swift:516-518`).
  - The stake tile shows only for Future members (`HomeView.swift:1405-1412`).
  - Empty, unreadable and permission states are three different screens.
- **The running-session Home's tile row** (`pictures/homeActive.png`), once gap 1 makes it
  reachable.
- **The manifesto photography and type, and the fork's three equal cells in the ruled order.**
- **Completion is stated, not performed** (`SessionExitScreens.swift:242-244`). No nudge
  notifications (`NotificationService.swift:202-207`). "Days practised" is not a streak.
- **Both drag controls have a VoiceOver path** (`SessionLoopControls.swift:414-420`). Every async
  flow guards against a second tap. Bank linking can be deferred at every step. Permission asks
  explain themselves first. Destructive actions in Settings confirm with specific wording.
