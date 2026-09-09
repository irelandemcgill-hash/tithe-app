# Part 2 plan 1 founder questions

Cold-start and onboarding wiring (Tasks 1-5, `redesign-2026-09`, commits `977f2e0..856994b`,
plus the final-review fix wave). Nine items, corrected taxonomy (m2, final-review wave: the
prior six-item count folded three different kinds of thing into one sentence):

- **Design decisions the code cannot make for itself, each with A/B/C options:** 1
  (appSelection), 5 (fork back path), 6 (gateScreenTime "Not now"), 7 (Health-by-path), 8
  (revoked gate copy), 9 (empty-pick record).
- **Already resolved, recorded for completeness:** 2 (Permissions "Later").
- **Cosmetic divergence, not a wiring gap:** 3 (sign-in email panel).
- **Findings from the controller's live walk that need a screen change, not wiring:** 4
  (LW-1, LW-2, LW-3, three sub-findings under one item).

## 1. appSelection: the redesign screen cannot drive the real picker

DECIDED 2026-09-08 (FD-19, FD-20, FD-21 in mainline FOUNDER-OPEN-DECISIONS.md): option B as a two-state screen, new strings approved, includeEntireCategory true. Mock: https://claude.ai/code/artifact/08f71215-fffd-4a0b-b745-b2df58fb47ee. Plan: .planning/plans/2026-09-08-redesign-appselection-two-state.md. Report: .planning/redesign/part2-plan1a-report.md.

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

**Update 2026-09-09: LW-1, LW-2, and LW-3 are closed.** Part 2 plan 1b rebuilt
`PermissionsScreen` around real grant facts and a denied state: the headline renders whole
(LW-1), the Done checklist is derived from the live outcomes (LW-2), and a Screen Time denial
now stays on the step with the settled denied line and a re-request pill (LW-3, ruling PR-1),
closing `must-fix-before-c7.md` items 1, 2, 3, and 5. Full report, the five-node visual table,
the live-walk evidence, and the remaining carried items (G14's copy contradiction, G16's
revoked-gate variant, G17's on-device pick) are in
`.planning/redesign/part2-plan1b-report.md`.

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
`gateScreenTime`.

Correction (Ruling R21, final-review wave): the original wording here understated the cost.
Cover 1 (`GateScreenTimeScreen`) only catches an unauthorized member once they reach the Gate
4 shell, the boot gate the app-level cover sits on. Under the flag, a member who denies
Screen Time during the permissions node is NOT stopped there or shortly after: they can
continue forward through `appSelection`, `amount`, `linkAccounts`, and `paywall` (all still
the shipped, unwired-fallback screens in this plan) before cover 1 ever has a chance to
present, because none of those intervening screens check authorization and the cover only
guards the Gate 4 shell itself. A member who denies and abandons onboarding before reaching
that shell never sees a gate at all in this build. See
`.planning/redesign/must-fix-before-c7.md` item 3. Accepted for this plan (R13); recorded
again here because the live walk made it concretely visible rather than theoretical.

## 5. The fork node has no back path

`ForkScreen` (`ForkScreen.swift:57-59`) has no `backAction` parameter, so the redesign
container's `.redirect` case renders it without one (Ruling R1, Task 2). A member who
reaches `fork` in the flagged build cannot navigate back to `howItWorks` from there.

Options:
- **A. Leave as is.** The flagged build's current behavior: no back affordance from the fork.
  This is a real behavior gap inherited from the screen's own interface, not something this
  plan's wiring can add without editing a visual-gated screen file, which was out of scope.
- **B. Add a `backAction` to `ForkScreen`** so the container can wire it to `state.goBack()`,
  the same pattern every other statement screen in this plan uses. A screen change, not
  wiring, out of this plan's scope but small.
- **C. Designer rules the fork is deliberately a one-way choice point** (no back affordance by
  design, matching how some decision screens work elsewhere), and this item closes with no
  code change.

Flag for whichever future task owns `ForkScreen` if a back affordance is wanted.

## 6. gateScreenTime "Not now" is a no-op until Home models the gate as a state

Ruling R15 (Task 5): the gate's primary CTA opens Settings, matching both the spec row
(`01-cold-start.md:44`) and the screen's own copy (`GateScreenTimeScreen.Copy.primaryCTA =
"Open Settings"`). The secondary CTA, "Not now", is wired to an empty closure. This cover's
binding (`TitheApp.swift`'s `fullScreenCover`) cannot be dismissed (`set: { _ in }`), and the
shipped `ReAuthorizationModalView` it replaces has no dismiss control either, so there is
nowhere for "Not now" to send the member from an app-level cover.

Options:
- **A. Leave "Not now" as a no-op** until Home models the gate as a state: the flagged
  build's current behavior. The spec's own model for this node is a Home STATE
  (`HomeState.shieldFailure`) rather than a blocking cover; that is the later Home plan's node
  to build.
- **B. Wire "Not now" to dismiss cover 1 now**, ahead of the Home-state work. Would need a
  new escape hatch on the currently non-dismissable binding (`set: { _ in }`), and a member
  could then see Home while unauthorized, which is exactly what the cover exists to prevent.
  Not recommended without the Home-state redesign backing it.
- **C. Remove "Not now" from the copy entirely** until it does something: a screen change on
  `GateScreenTimeScreen.Copy`, not wiring.

**Recommendation: A**, matching the spec's own eventual model. Recorded as a divergence, not
resolved here.

## 7. Health-by-path: the screen still walks the step even though the OS ask no longer fires

Ruling R18 (final-review wave): `RedesignPermissionsBridge.live`'s `requestHealth` is now a
no-op off the Fitness path (`includesHealth: state.selectedMethod == .wellbeing`), mirroring
the shipped `PermissionsSequence.steps(includesFitness:)` (`PermissionsSequenceView.swift:78-84`,
Health omitted entirely off Fitness). `PermissionsScreen` itself has no path input, so on
Future or Cause a member still sees and taps through a Health step that produces no OS prompt,
an extra, pointless tap, not an extra permission grant.

Options:
- **A. Adopt this wave's OS-level fix as sufficient for now.** The member sees one dead step;
  nothing is granted or requested that shouldn't be. Recorded in
  `.planning/redesign/must-fix-before-c7.md` item 2 as a screen-owner cleanup, not urgent.
- **B. Fast-follow with the screen fix**: thread `includesFitness`/`selectedMethod` into
  `PermissionsScreen` so the step is skipped visually too, before this build is shown outside
  the team.

**Recommendation: A now, B before wider showing.** The wasted tap is a UX defect, not a
privacy or correctness one, so it does not block this plan, but it belongs on the must-fix
list ahead of C7.

## 8. Membership-revoked gate: no redesign variant yet

Ruling R22 (final-review wave): cover 1's flagged branch now shows the SHIPPED
`ReAuthorizationModalView` (with its `revokedNotice` and re-request button) when
`focusAuthService.isMembershipRevoked` is true, and `GateScreenTimeScreen` only for the plain
unauthorized case, because the redesign has no revoked-member surface of its own to swap in.

Options:
- **A. Ship the shipped modal for revoked members under the flag** (this wave's fix) until a
  redesign variant exists. A revoked member sees a visual style jump (shipped light-blue-era
  chrome) inside an otherwise redesigned flow, but sees the correct information
  (`revokedNotice`, the re-request path) rather than a gate that has nothing to say about
  their specific situation.
- **B. Commission a redesign revoked-member variant of `GateScreenTimeScreen`** before this
  build is shown outside the team, so the visual language stays consistent end to end.

**Recommendation: A now (already shipped this wave), B before wider showing.** See
`.planning/redesign/must-fix-before-c7.md` item 4.

## 9. Empty platform pick: which selection does the audit save?

Ruling R20 (final-review wave): when a member reaches `auditRatings` without picking any
platform on `auditPlatforms` (an empty pick), `AuditRatingsScreen` falls back to rating three
platforms anyway. `RedesignAuditFlowModel.finish()` now adopts those rated platforms as
`selectedPlatforms` when the pick was empty, and drops any verdict whose key is not in the
final selection (in every case, not only the empty-pick one).

Options:
- **A. Adopt the rated platforms as the selection** (this wave's fix). The member's answers
  survive and get saved, at the cost of a member whose empty pick becomes a real (if
  implicit) selection they never explicitly made.
- **B. Screen change: disable Continue on an empty pick** on `AuditPlatformsScreen`, matching
  the shipped audit's own guard, so an empty pick can never reach `finish()` at all. The
  member is stopped earlier instead of having their non-choice adopted later.

**Recommendation: no recommendation.** This is a genuine product-behavior choice (silently
adopting an implicit answer vs. blocking forward progress), not a defect either option fixes.
This wave shipped A because it is pure wiring (no screen edit); B needs a screen change and a
founder call on whether blocking is the right member experience there.
