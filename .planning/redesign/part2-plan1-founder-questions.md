# Part 2 plan 1 founder questions

Cold-start and onboarding wiring (Tasks 1-5, `redesign-2026-09`, commits `977f2e0..856994b`
plus this task). Six items: two design decisions the code cannot make for itself, one
already-resolved item recorded for completeness, and three findings from the controller's
live walk that need a screen behavior fix, not wiring, to resolve.

## 1. appSelection: the redesign screen cannot drive the real picker

`AppSelectionScreen` (`Tithe/Screens/Redesign/AppSelectionScreen.swift:120-122`) draws a
fixed label list, `RedesignShieldedApp`: Instagram, TikTok, X, YouTube, Reddit, News,
Safari, Mail, the first four selected by default. iOS app selection is not addressable this
way. The only sanctioned selection surface is Apple's `FamilyActivityPicker`, and what it
returns is opaque `ApplicationToken`/`ActivityCategoryToken` values (`BlockedApps`), not app
names. A screen cannot draw "Instagram is selected" from a token; it can only show a count
and let the system present its own picker UI.

Options:
- **A. Keep the shipped picker screen** (`Screen8_AppSelection`, presenting
  `FamilyActivityPicker` directly). This is what the flagged build does today: every task in
  this plan left `.appSelection` unwired, falling back to the shipped view (recorded as a
  "design answer needed" row in the recon's pre-flight scan).
- **B. The redesign screen becomes a preface.** `AppSelectionScreen` renders as designed
  (the label list, with copy re-scoped to "apps like these" rather than a literal selectable
  list), and its CTA presents the system `FamilyActivityPicker` in a sheet. The redesign
  screen never claims to know which apps are selected; it hands off to the picker for the
  actual choice.
- **C. Designer redraws the node** around the system picker's actual constraints: a token
  count, category chips instead of named apps, or a different interaction model entirely.

**Recommendation: B.** It keeps the redesign screen's visual language on-node and defers the
actual selection to the one API surface capable of it, with the least redesign work. The
controller's live permissions walk (item 4 below) landed directly on the shipped
`Screen8_AppSelection` from the redesign's permissions Done state. The visual jump from the
redesign screen's dark ground to the shipped light blue picker screen is stark, and it is the
concrete before/after this option is meant to close. A mock of B's preface-then-handoff
sequence is worth commissioning before this is built.

## 2. Permissions "Later" semantics: resolved, recorded for completeness

Task 4's Ruling R12 resolved this. `PermissionsScreen`'s Later button
(`PermissionsScreen.swift:143`) calls the screen's own internal `advance()`, not the
`laterAction` closure the container could have wired; `laterAction` is declared
(`PermissionsScreen.swift:54`) but never invoked by the screen body. "Later" skips one step
internally, exactly as the spec row describes. No founder decision is needed here. Flagging
only that `laterAction`/`backAction` on `PermissionsScreen` and `toCreateAccount` on
`SignInScreen` (`SignInScreen.swift:52`, never called, Ruling R14) are dead parameters: a
future reader who wires them expecting them to fire is wiring dead code. Worth a
screen-owner cleanup pass, not a wiring fix.

## 3. Sign-in email panel: cosmetic divergence, Convergence item

`SignInScreen`'s outline pill sets a local `view = .create` state that shows an email entry
panel; it never calls `toCreateAccount`, and no email sheet is presented by the wired flow
(`toSignInWithApple` only, per Ruling R14). The panel's visual is therefore a shipped-screen
concern (`Screen3_SignIn`'s Apple-only real path against the redesign screen's email
affordance) rather than a wiring gap. Recorded here as a Part 2 Convergence item, or a
designer frame, rather than something this plan's wiring can resolve.

## 4. New: findings from the controller's live walk (build 856994b)

The controller drove the simulator directly (synthetic tap injection does not work on this
machine for `TithePillButton`, confirmed across Tasks 3 and 4). Two findings need a screen
change before this build is shown to anyone outside the team; a third is a known gap.

**LW-1, Notifications step headline truncates on device.** The permissions node's
Notifications step headline reads "The shield arrives when you reach for t..." and is cut
off mid-word. This is a `lineLimit`/measure defect in the Phase 2 screen itself, not a
wiring issue. The fixture capture for `permissions` only captures step 1 (Screen Time), so
this never showed up in any byte-identity or `compare.mjs` check in this plan. See
`permissions-screentime-sheet-live.png` for the live evidence: the system FamilyControls
sheet appeared correctly over the Notifications step, exactly where the truncated headline
sits.

**LW-2, the permissions Done checklist is static and not read from the real outcomes.** The
live walk denied Screen Time (Don't Allow on the system sheet), then tapped "Not now"
through the remaining two steps (Notifications, Apple Health); Notifications and Health were
never actually granted. The Done screen nonetheless showed Screen Time ON, Notifications
SHIELD ONLY, and Apple Health ON, regardless of the real outcome. The shipped sequence
re-reads the three services and reflects their real state; `PermissionsScreen` takes no
state input at all, so this cannot be fixed by wiring. It needs props threaded from
`focusAuthService`/`NotificationService`/`healthKitService` into the screen before the flag
build is shown to anyone. See `permissions-done-advances-to-appSelection-live.png`.

**LW-3 (known, not new), Screen Time denial inside the permissions node is unhandled
(Ruling R13).** The shipped `PermissionsSequenceView` blocks and routes to the gate screen
on a Screen Time denial; the redesign node advances past it regardless (the bridge fires the
request without awaiting the outcome, per `PermissionsScreen.swift:376`'s own
`primaryAction(step); advance()` synchronous advance). The live walk's Don't Allow tap
confirmed this: the flow proceeded straight to Notifications rather than routing to
`gateScreenTime`. This task's cover 1 (`GateScreenTimeScreen`) is the app-level catch for
exactly this case, but only once the member reaches the Gate 4 shell. A member who denies
Screen Time during onboarding and never returns to the shell (abandons onboarding, for
example) never sees the gate at all in this build. Accepted for this plan (R13); recorded
again here because the live walk made it concretely visible rather than theoretical.

## 5. The fork node has no back path

`ForkScreen` (`ForkScreen.swift:57-59`) has no `backAction` parameter, so the redesign
container's `.redirect` case renders it without one (Ruling R1, Task 2). A member who
reaches `fork` in the flagged build cannot navigate back to `howItWorks` from there. This is
a real behavior gap inherited from the screen's own interface, not something this plan's
wiring can add without editing a visual-gated screen file, which was out of scope. Flag for
whichever future task owns `ForkScreen` if a back affordance is wanted.

## 6. gateScreenTime "Not now" is a no-op until Home models the gate as a state

Ruling R15 (this task): the gate's primary CTA opens Settings, matching both the spec row
(`01-cold-start.md:44`) and the screen's own copy (`GateScreenTimeScreen.Copy.primaryCTA =
"Open Settings"`). The secondary CTA, "Not now", is wired to an empty closure. This cover's
binding (`TitheApp.swift`'s `fullScreenCover`) cannot be dismissed (`set: { _ in }`), and the
shipped `ReAuthorizationModalView` it replaces has no dismiss control either, so there is
nowhere for "Not now" to send the member from an app-level cover. The spec's own model for
this node is a Home STATE (`HomeState.shieldFailure`) rather than a blocking cover; that is
the later Home plan's node to build, and "Not now" should presumably route back into Home
once that state exists rather than remain a no-op. Recorded as a divergence, not resolved
here.
