# S1 — cold start and onboarding to the first session: loved-products scorecard (pass 1, 2026-09-15)

Scored from the code on `redesign-2026-09` at `8c50865`. The redesign under `REDESIGN_ENABLED`
is the surface scored; the shipped route is cited where a member before C7 sees something
different. Every claim below is **verified** (cited `file:line`) unless marked *inferred*.

## Surface as read

The flow is one state machine (`OnboardingState.currentScreen`) rendered by
`RedesignOnboardingContainerView.swift:37-245`. Its real order — read off
`nextScreen(after:)`, not off any comment — is: **manifesto** (5 photo beats, one screen,
`ManifestoScreen.swift:347-395`) → thesis → problem → tagline → howItWorks → fork →
pathConcrete → theDeal → **algorithmAudit** (5 steps, skippable,
`RedesignAuditFlowModel.swift:16`) → **signIn** (`OnboardingState.swift:722-727`) →
**permissions** (Screen Time, Notifications, Health-if-Fitness, Done) → **appSelection** →
path-specific money setup (amount → linkAccounts for Future; amount → charityPicker for
Philanthropy; fitGoal → fitTarget for Fitness) → **paywall** → **startingSchedule** →
**celebration** → the tab shell. `.notifications` and `.healthKitPriming` are orphaned
(`OnboardingState.swift:762-765`). The first session happens only after all of it.

The copy is unusually strong and unusually honest: a thesis ("Your attention has a price.",
`ThesisScreen.swift:41`), a stated cadence and a refusal ("That is all Tithe will ever send
you." / "No reminders. No encouragement. No streaks.", `PermissionsScreen.swift:778,781`),
six separate money refusals (`TheDealScreen.swift:75`, `LinkConsentScreen.swift:342-347`,
`LinkCheckingScreen.swift:85`, `LinkCompleteScreen.swift:80,91`), and an audit that echoes the
member's own answers back in their own words ("You want … back. Nothing is set yet. You set
your own Tithe.", `AuditContentBlocks.swift:432-438`). The end is calm: "Your time is your own
again." / "You start reclaiming tomorrow at N." / "Enter Tithe" (`CelebrationScreen.swift:76-78`).

**Correction to `gap-analysis.md`, visible per the method.** §2 Q4 (`gap-analysis.md:64`) says
"Sign in after app selection, trial paywall after notifications". Both are false against the
code: sign-in is the node immediately after the audit and **precedes** permissions and app
selection (`OnboardingState.swift:722-732`), and `.notifications` is orphaned, so the paywall is
reached from the path-specific setup (`OnboardingState.swift:761-777`). The source of the error
is a stale comment on the gate itself — `TitheApp.swift:490` still reads "sign-in deferred to
after app selection; trial paywall after notifications", superseded by founder ruling D14 and
never corrected. PC-4's design depends on this order, so it should be re-read before that
proposal is planned. §2 Q9 ("the refusal exists only on the permissions step") is also
understated: S1 carries six.

## Scorecard

| Q | Score | Evidence (file:line) | One-line reason |
|---|---|---|---|
| Q1 The cue | At | `CopyBank.swift:1053` ("When does your attention slip most?"), options `:1057-1064`; `ForkScreen.swift:127` | A real *when* is asked and becomes a schedule — but only at node 20 of 21, after every ask, and as a day-part, not a cue anchored to an existing act. |
| Q2 Nothing contingent | At | No streaks/badges anywhere in S1; `SignInScreen.swift:447` "All are invited. Not all will stay."; `FocusAuthorizationService.swift:269-277` | Nothing motivational is withheld; but one line frames a losable status, and a real revocable state exists undisclosed (F8). |
| Q3 The lapse is not a wound | Behind | `PermissionsScreen.swift:751` vs `PermissionsSequenceView.swift:132-140`; `RedesignPermissionsFlowModel.swift:68` | Denying Notifications or Health reads as absence ("Shield only"); denying Screen Time is a dead end with no exit (F1). |
| Q4 Value before the ask | Behind | `OnboardingState.swift:722-777`; `PaywallScreen.swift:106-116` (no skip control) | Identity at node ~10, permissions 11, apps 12, money 13-14, card 15 — the first session is after all of them. **Covered by PC-4 (FD-60).** |
| Q5 Friction tells the truth | At | `AuditContentBlocks.swift:432-438`; `OnboardingContentBlocks.swift:65`; `StartingScheduleScreen.swift:92` | The audit is the best thing on this surface and earns its friction; the progress spine and one sub-line do not (F3, F5). |
| Q6 Timing handed to the member | Behind | Promise `PermissionsScreen.swift:777-781`; code `NotificationService.swift:95-96`, `SettingsView.swift:67-68` | The promise is the category's best; the code registers `remindersEnabled` **and** `streaksEnabled` true by default. **Covered by PC-2 (FD-58)** — note the promise is uttered on *this* surface. |
| Q7 Quiet, immediate acknowledgement | Behind | 0 `TitheHaptics` calls across all 23 redesign onboarding screens; shipped `Screen6_Redirect.swift:87,196,330,351,481,514`, `Screen9_Amount.swift:92` | "Noted." and the echo are exemplary; every *selection* in the redesign is silent, a regression against the shipped route (F2). |
| Q8 An artefact | Behind | `RedesignOnboardingContainerView.swift:204-209` (audit answers collapse to an `AuditSignal`); no "with Tithe since" anywhere in S1 | The member writes four pages about their own attention and keeps none of it. Adjacent to PC-11, which covers Clarity/Profile, not S1. |
| Q9 A published refusal | At | `TheDealScreen.swift:75`; `PermissionsScreen.swift:773,781,790`; `LinkConsentScreen.swift:342-347`; `LinkCheckingScreen.swift:85`; `LinkCompleteScreen.swift:80,91` | Six flat refusals, better than the gap analysis credits — but each is attached to the ask it justifies; there is no standing no-list, and one is contradicted by the code (Q6). **PC-8** covers the Settings list, not S1. |
| Q10 The end is the memory | At | `CelebrationScreen.swift:76-78`; `RedesignOnboardingContainerView.swift:223-228` (`TitheHaptics.success()`) | The last screen is right — calm, stated, no celebration. The two nodes before it render in the FROZEN pre-redesign system (F6). |

## Findings

- **F1 · high · `RedesignPermissionsFlowModel.swift:68` + `PermissionsScreen.swift:749-752` ·
  Q3, Q5, Q10 · new.** The redesign drops the shipped step-1 escape hatch. The shipped
  `PermissionsSequence.escapeLabel` (`PermissionsSequenceView.swift:132-140`) grants a "Not now"
  *once a Screen Time denial has been recorded* — explicitly so "a member whose grant can never
  succeed (`.restricted`, `.accountOrNetwork`) must still have a way forward". The redesign's
  `skip()` hard-guards `screen.step != .screenTime` unconditionally, and `stepCopy` returns
  `secondary: nil` for `.screenTime` in every state. **The member experiences:** they decline the
  Screen Time prompt (or the device is managed and cannot grant it), a line appears telling them
  to open Settings, and there is no Open Settings button, no Not now, no Back out of the
  sequence, and iOS will not re-prompt. Onboarding is over; the app is a wall. The app-level
  `GateScreenTimeScreen` cover with its "Open Settings" is chained onto `TitheTabShell` inside
  Gate 4 (`TitheApp.swift:668-709`), so it never fires during onboarding. **If fixed:** the one
  unrecoverable state in S1 becomes recoverable, and the surface's worst Q3 violation goes away.
  **Cost: trivial** — the string already exists and is final (`CopyBank.swift:930`,
  `deniedNotNow = "Not now"`); the fix is to port the shipped predicate. No copy decision.
- **F2 · high · all 23 redesign onboarding screens (0 `TitheHaptics` call sites) · Q7 · new.**
  The shipped route acknowledges every selection: `TitheHaptics.selection()` on the path fork at
  eight sites (`Screen6_Redirect.swift:87,196,330,351,481,514,549,698`), `TitheHaptics.tap()` on
  the amount dial (`Screen9_Amount.swift:92`) and the fitness dials
  (`Screen11_FitnessConfig.swift:153,246`). The redesign fires none. The only two haptics in the
  whole redesign flow are fired by the container, not the screens (`commit()` on schedule accept,
  `success()` on celebration, `RedesignOnboardingContainerView.swift:201,226`). **The member
  experiences:** choosing their path, choosing their apps, setting the dollar figure that will
  leave their account, and picking their cause — all in silence. This is Fogg's mechanism
  (`gap-analysis.md:67`) removed, and §5's own flag ("a real cost if any mark lands silently")
  applies here, not only to habits. **If fixed:** the surface's most frequent act gets its
  acknowledgement back. **Cost: trivial** (one call per selection primitive:
  `TithePathCell`, `TitheChoiceList`, the amount dial, the plan card). PC-9 covers the habits
  toggle only — this is the same class, a different surface, and is **new**.
- **F3 · medium · `OnboardingContentBlocks.swift:65` + the index map · Q5 · new.** The progress
  spine's fill is `(index+1)/16`, and the indices run 0 (manifesto) to 15 (appSelection). Every
  node after app selection passes `index: nil`, which hides the track entirely:
  `AmountFutureScreen`, `LinkChooseScreen`, `LinkCheckingScreen`, `LinkConsentScreen`,
  `LinkCompleteScreen`, `CharityPickerScreen`, `FitGoalScreen`, `FitTargetScreen`,
  `PaywallScreen`, `StartingScheduleScreen`, `CelebrationScreen`. **The member experiences:** the
  bar fills to 100% at app selection, then disappears, and four to seven more steps follow —
  including linking a bank account and entering a card. A progress indicator that reads *done*
  immediately before the two largest asks is the mechanic the category's billing complaints are
  made of (`tier1` cross-app §1, cited via `gap-analysis.md:64`). **If fixed:** the friction stops
  lying at exactly the moment trust is being asked for. **Cost: low** (extend the denominator and
  index the tail nodes) — but the *design* call of whether the money nodes should show progress
  at all is a founder draw.
- **F4 · medium · `LinkCompleteScreen.swift:79,83,90` · Q5 · new.** Two things on the
  link-complete node are not true of the member. The headline is the hardcoded literal
  `"Chase Checking, ending 4289."` — the screen takes no account parameter, and
  `RedesignLinkFlow.swift:58-62` passes none. And the agreement row ("I will move the money
  myself when a Tithe is due." / "Agreed") is a `TitheFactCell` — a non-interactive display cell
  (`:37`), so the member is *told* they agreed to move their own money without any act of
  agreeing. **The member experiences (when Task 6's live bridge lands):** somebody else's bank
  account named as theirs, and a commitment recorded on their behalf. Today this node renders
  only on a DEBUG `-titheSeedLink` launch (`RedesignOnboardingContainerView.swift:125-146`);
  Release still runs `Screen9B_LinkAccounts()`. **If fixed:** the surface stops asserting facts
  about the member it has not got. **Cost: low** for the account parameter (the flow already
  holds `state.sourceAccount`, and the file's own header note at `RedesignLinkFlow.swift:10-16`
  records it as a carried Designer/Founder item); **medium** for the consent row, which is a
  money-path and legal question, not a UI one. Must not ship live in its current form.
- **F5 · medium · `StartingScheduleScreen.swift:92` vs `:35-47` · Q5 · new.** The sub reads
  "A draft, based on what you told us. **Change anything now** or later." The rows beneath it are
  `TitheFactCell`s — display only. The only controls are "Looks right" and "Start from nothing"
  (`:93-94`). **The member experiences:** an invitation to edit with nothing to edit; the real
  choice is accept-all or discard-all, at the one moment the product is handing them their own
  schedule. **If fixed:** the screen's own promise becomes true, and the IKEA-effect labour the
  evidence asks for (`gap-analysis.md:86`) actually lands. **Cost: medium** (row-level editing) or
  **trivial** (a founder P-item removing "now" from the final string — a copy decision, not mine
  to make). New.
- **F6 · medium · `StartingScheduleFlowView.swift:89-90,252,279,123-128` · Q10 · new.** Under
  `REDESIGN_ENABLED`, the starting-schedule *intake* is the shipped view mounted with
  `onSuede: true` (`RedesignStartingScheduleFlow.swift:38`), which renders in the **frozen**
  pre-redesign system — `AppText.displayTitle`, `AppText.eyebrow`, `AppColor.ink`, `SolidPill`,
  `Space.xl` — on a light suede ground, and reads the legacy all-lowercase register
  ("a place to start.", `CopyBank.swift:1083-1085`) whose intake strings are marked
  "PLACEHOLDER copy (CMO owns final wording)" at `:1047`. **The member experiences:** dark
  redesign paywall → a light screen from a different product → dark redesign reveal → dark
  celebration, in the last four beats of onboarding, where the peak-end rule says the memory is
  formed. **If fixed:** the arrival is one surface. **Cost: medium** (a redesign intake node) —
  and the placeholder copy needs the CMO regardless. New.
- **F7 · medium · `PermissionsScreen.swift:778,781` vs `NotificationService.swift:95-96` ·
  Q6, Q9 · covered by PC-2 (FD-58).** Recorded here only to locate the promise: the sentence the
  code breaks is spoken on *this* surface, at the moment the member grants the permission that
  makes breaking it possible. Two defaults are registered true, not one — `remindersEnabled` and
  `streaksEnabled` (`SettingsView.swift:67-68` mirrors both). The "streaks" category is defined
  and defaulted on while the screen beside it says "No streaks."; nothing currently reads it
  (verified: two call sites only), so the fix is a deletion, not a behaviour change. No new
  proposal — PC-2 should be widened to name `streaksEnabled`.
- **F8 · low-medium · `FocusAuthorizationService.swift:147-155,269-277` · Q2, Q9 · new.** A
  losable state exists and is nowhere disclosed in S1: three cumulative detections of Screen Time
  authorization being revoked during active sessions set `membershipRevoked`, which raises an
  undismissable app-level cover (`TitheApp.swift:709-712`). It is recoverable — a successful
  `requestAuthorization()` clears it (`:295,303`) — and it is **not** a subscription
  consequence; it is Screen Time authorization state. But onboarding's one line about staying,
  "All are invited. Not all will stay." (`SignInScreen.swift:447`), is the only thing a member
  ever hears about losing anything, and it is about neither this nor a real rule. Separately,
  `TitheApp.swift:719-726` records that a revoked member has **no redesign surface at all** and
  falls back to the shipped modal. **If fixed:** the one contingency in the product is stated
  plainly instead of hinted at. **Cost: low** (a row in PC-8's no-list, or a founder line) — a
  copy decision.

Two low-severity items, recorded without proposals because both are founder copy: the manifesto's
"Skip" (`ManifestoScreen.swift:205-206`) jumps to the last beat rather than out of the manifesto,
so the label overstates what it does; and "Set the terms" appears twice, at
`ManifestoScreen.swift:341` (where it advances to seven more statement screens, not to any terms)
and again with different capitalisation as "Set The Terms" at `PermissionsScreen.swift:795`
(where it is accurate).

## Proposed changes (new findings only)

- **S1-A · Restore the step-1 escape (F1).** Port `PermissionsSequence.escapeLabel`'s recorded-
  failure predicate into `RedesignPermissionsFlowModel.skip()` and `PermissionsScreen.stepCopy`,
  using the existing final string `CopyBank.Permissions.ScreenTime.deniedNotNow`. **Decision:
  eng** (a small plan; no copy, no money path). Highest effect-per-cost on this surface.
- **S1-B · Acknowledge every selection (F2).** `TitheHaptics.selection()` in the redesign
  selection primitives (`TithePathCell`, `TitheChoiceList`, `TitheRateRows`, the plan card), and
  `TitheHaptics.tap()` on the amount and fitness dials — matching the shipped route's own sites
  one-for-one. **Decision: eng** (a plan task; it restores shipped behaviour rather than
  inventing it).
- **S1-C · The spine tells the truth to the end (F3).** Either index the post-appSelection nodes
  into the spine and widen the denominator, or state why the money nodes are deliberately
  un-progressed. **Decision: FD** (a design draw on whether the paywall shows progress), then a
  plan.
- **S1-D · Link-complete states the member's own account, and the agreement is an act (F4).**
  Add the account parameter to `LinkCompleteScreen` and populate it from `state.sourceAccount`;
  convert the "Agreed" row into a control the member operates. **Decision: FD for the row**
  (money-path and consent, founder-gated); **eng for the account parameter**. Gate: this node must
  not reach the live route with the literal headline in place.
- **S1-E · The schedule reveal is editable, or the sentence is (F5).** Row-level editing on the
  reveal, or a founder **P-item** trimming "now" from `StartingScheduleScreen.Copy.sub`.
  **Decision: FD** (which of the two), then plan or P.
- **S1-F · The last four beats are one surface (F6).** A redesign node for the starting-schedule
  intake, retiring the `onSuede: true` mount of the frozen view; the three intake questions also
  need their final wording. **Decision: plan** (eng) **+ CMO copy** for `CopyBank.swift:1048-1080`.
- **S1-G · Widen PC-2 to name `streaksEnabled` (F7).** Not a new proposal — an amendment, so the
  approved change deletes the contradicting category rather than leaving it defaulted on.
  **Decision: none** (fold into PC-2's plan-9 task).
- **S1-H · State the revocation (F8).** One row in PC-8's no-list, or one line where the member
  commits. **Decision: founder copy (P)**, folded into PC-8 rather than proposed separately.

Nothing here re-proposes PC-4 (the first session before the sheet) or PC-2; Q4 and Q6 are scored
Behind on their evidence and handed to those.

## Not verified

- **Not run.** Read-only per the brief: no build, no simulator walk, no screenshot. F1's dead end
  and F3's vanishing spine are read from the code, not watched. F1 in particular deserves a
  simulator walk on a denied grant before it is planned — it is the finding whose consequence is
  worst if the read is wrong.
- **iOS re-prompt behaviour** after a declined Family Controls authorization is *inferred*
  (standard platform behaviour), not proved from this repo. The shipped code's own comment
  (`PermissionsSequenceView.swift:128-131`) asserts a grant "can never succeed" for `.restricted`
  and `.accountOrNetwork`, which is the load-bearing half and is verified; whether `.cancelled`
  can be re-prompted is not settled here. F1 holds either way for the restricted case.
- **The live route for two money nodes.** `linkAccounts` and `paywall` render the redesign only
  on DEBUG seeds today (`RedesignOnboardingContainerView.swift:125-146,164-178`); Release runs
  `Screen9B_LinkAccounts()` and `Screen13_Paywall()`. F4 was scored against the redesign screens
  as written, because they are what ships at C7. The shipped screens' own equivalents of F4 were
  not audited — out of surface.
- **Whether the audit's platform answers can carry into app selection.** They do not
  (`RedesignAppSelectionFlow.swift:17-22` loads only the persisted `FamilyActivitySelection`).
  Whether they *could* is an OS question — Family Controls tokens are opaque and, to the best of
  my knowledge, cannot be constructed from a platform name — so this is recorded as an
  observation, not a finding. An echo line on the app-selection screen would be the cheap
  substitute, and that is founder copy.
- **Visual verification.** No diff numbers are cited anywhere above; F6's register break is read
  from the type and colour APIs each view calls, not from a capture.
