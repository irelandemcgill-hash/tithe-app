# Phase 3 "Branches" wiring recon

Scope: read-only recon for a plan that wires the 9 Phase 3 prototype nodes (Future 5, Fitness 2,
Philanthropy 2) into the shipped `OnboardingScreen` state machine behind `REDESIGN_ENABLED`, the
way Part 2 plans 1, 1a and 1b did for cold start, onboarding, and permissions.

Repo paths used below: `W` = `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign` (branch
`redesign-2026-09`), `M` = `/Users/irelandmcgill/Tithe` (mainline, branch `ui-ux-audit-polish`),
`DROP` = `/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`.

---

## 0. The one structural fact everything else follows from

`OnboardingScreen` (`W/Tithe/OnboardingState.swift:76-121`) has no cases named `amountFuture`,
`linkChoose`, `linkChecking`, `linkConsent`, `linkComplete`, `fitGoal`, `fitTarget`,
`amountCause`, or `charityPicker`. The 9 prototype nodes are not 9 routing states. They are
internal sub-steps of exactly four `OnboardingScreen` cases:

- `.amount` renders ONE shipped screen, `Screen9_Amount` (`W/Tithe/Screens/Screen9_Amount.swift:10`),
  used for BOTH the Future and Philanthropy paths (comment at `Screen9_Amount.swift:44-46`: "This
  screen is on both the savings and charity paths"). It has no internal step machine — it is a
  single screen, corresponding to both `amountFuture` and `amountCause` at once with one shared
  headline ("What's it worth?", not the prototype's "Set your Tithe.").
- `.linkAccounts` renders `Screen9B_LinkAccounts` (`W/Tithe/Screens/Screen9B_LinkAccounts.swift:11`),
  which owns a private `enum LinkStep { chooseDestination, linkChecking, linkDestination,
  complete }` (`Screen9B_LinkAccounts.swift:18-23`) — four internal steps for the prototype's four
  Future-branch nodes (`linkChoose`, `linkChecking`, `linkConsent`, `linkComplete`), but the step
  names and screen shapes do not line up 1:1 (detail in the node sections below).
- `.fitnessConfig` renders `Screen11_FitnessConfig`. On the redesign lane
  (`W/Tithe/Screens/Screen11_FitnessConfig.swift:19-31`) this is still the OLD compound
  steps+active-minutes model (one screen, no `fitGoal`/`fitTarget` split). On mainline
  (`M/Tithe/Screens/Screen11_FitnessConfig.swift:32-100`) it has already been rebuilt as a
  self-managed two-step `enum Step { fitGoal, fitTarget }` inside the SAME `OnboardingScreen` case
  — see §6.
- `.charityPicker` renders `Screen9C_CharityPicker`, which physically lives inside
  `W/Tithe/Screens/Screen6_Redirect.swift:154-224` (temporary file home per that file's own header
  comment, `Screen6_Redirect.swift:132-149`), a single screen with no sub-steps.

The precedent this program has already set for exactly this shape is
`Screen11_FitnessConfig` on MAINLINE (self-managed `Step` enum inside one `OnboardingScreen` case,
chosen specifically "so `ResequenceRoutingTests`' literal spine arrays stay untouched," per
`M/Tithe/Screens/Screen11_FitnessConfig.swift:6-13`) and `PermissionsSequenceView`/
`RedesignAuditFlow`, both of which plan 1/1b already wired as self-contained sub-flows with their
own local `@State` step, reading their own DEBUG seeds directly rather than through
`OnboardingSeed.apply(to:arguments:)` (`W/Tithe/Debug/OnboardingSeed.swift:28-34` states this
pattern explicitly for the audit flow). Plan 2 will need the same shape for `.amount`
(split in two, `amountFuture`/`amountCause`, or left single — see §1/§9), `.linkAccounts`
(4 internal steps), and `.fitnessConfig` (2 internal steps, once the mainline model is merged).

---

## 1. `amountFuture` (Future) and `amountCause` (Philanthropy)

### Spec (`DROP/_claude_code/screens/03-branches.md:18-31` for `amountFuture`, `:122-126` for `amountCause`)
Reference PNGs confirmed present: `DROP/_claude_code/reference/amountFuture.png`,
`.../amountCause.png`.
Prototype: `Flow - Future Branch.dc.html` (amountFuture), `Flow - Philanthropy Branch.dc.html`
(amountCause) per `06-SCREEN-INDEX.md:56-81`; component behind both is the shared `amount` block
in `Tithe Prototype.dc.html`.

- Headline: **"Set your Tithe."** ("appears only here and on `amountCause`," `03-branches.md:30-31`)
- Sub: **"What is this time worth to you? Choose the amount that moves if you end early."**
- Value: **$25** default, range **$10 -> $200**, step **$5**, track fill `(value-10)/190`.
- Caption: **"each time you reclaim"**. Min/max labels **"$10"** / **"$200"**.
- CTA: **"Continue"**.
- `amountCause` is spec'd as byte-identical to `amountFuture` in every visible respect; the
  difference is downstream (destination is a cause, consequence line reads "given by you," not
  built by this phase).

### Redesign view
`W/Tithe/Screens/Redesign/AmountFutureScreen.swift:18-79` — `AmountFutureScreen` and
`AmountCauseScreen`, both pure-prop views over a shared private `AmountPickerScreen` core
(`:80-183`). `init(initialValue: Double, primaryAction: (Double) -> Void = {_ in}, backAction:
() -> Void = {})`. Copy is hardcoded in a private `Copy` enum per struct (byte duplicate, not
shared, per the file's own comment at `:59-65`), not read from `CopyBank`. Fed by
`ScreenFixtures.redesignAmountInitialValue` (`W/Tithe/Debug/ScreenFixtures.swift:37-47`, itself
`RedesignAmountPolicy.clamped($25, min:10, max:200)`). `DebugScreenRouter` node names
`.amountFuture`/`.amountCause` at `W/Tithe/Debug/DebugScreenRouter.swift:36-37` (enum list) and
`:102` (case declaration), routed at `:491-492` and `:507-508`.

### Shipped screen it replaces
`OnboardingScreen.amount` (`W/Tithe/OnboardingState.swift:94`) -> `Screen9_Amount`
(`W/Tithe/Screens/Screen9_Amount.swift`), ONE screen for both paths. Headline "What's it worth?"
(`:44`), amount stored in `@State private var amount`, seeded from `state.titheAmount` on
`.onAppear` (`:139-142`), written back on CTA: `state.titheAmount = amount; state.advance()`
(`Screen9_Amount.swift:133-134`). `OnboardingState.titheAmount` persists via
`OnboardingStore.saveTitheAmount`/`loadTitheAmount` (`W/Tithe/Services/OnboardingStore.swift:165-181`),
clamped both ways through `TitheAmountPolicy.clamp` (floor $10 / cap $200,
`OnboardingStore.swift:26-40`). This IS the money-path hard gate: `TitheAmountPolicy` is the
single source `ConsequenceService.trigger(titheAmount:...)` reads at
`W/Tithe/Services/ConsequenceService.swift:125,141,153,156` for both `.triggerSavings` and
`.triggerCharity`.

### Container today
`RedesignOnboardingContainerView.swift:83` — `case .amount: Screen9_Amount()`. Shipped fallback,
not wired. No `RedesignPathMapping` entry needed (amount does not branch on path inside the
screen).

### Seeds
`OnboardingSeed.apply` (`W/Tithe/Debug/OnboardingSeed.swift:20-26`) can seed
`-titheSeedOnboarding amount` to land the real state machine on `.amount`, and
`-titheSeedMethod future|cause` to set the branch (used by `.amount`'s downstream routing, not
by the screen itself). It CANNOT distinguish "amountFuture visual" from "amountCause visual"
because there is only one screen and no `amountCause`-specific seed hook — that distinction is
purely a `DebugScreenRouter`/fixture-route concept today, not a real-route one. Missing, if Plan 2
follows the plan-1b pattern: nothing extra needed here IF the redesign screen stays one shared
`AmountPickerScreen` reached from `.amount` regardless of path (matches the shipped shape); a
`-titheSeedAmountPath` hook would only be needed if Plan 2 decides the two headlines/copy should
differ downstream and wants to seed which copy variant renders.

### Open items
Plan 1's report already named this exactly: **"The amount screens' clamp unification"**
(`W/.planning/redesign/part2-plan1-report.md:270-274`) — `AmountFutureScreen`/`AmountCauseScreen`
agree NUMERICALLY with `TitheAmountPolicy` (`floor=10, cap=200`,
`OnboardingStore.swift:26-27`) but `RedesignAmountPolicy.clamped`
(`W/Tithe/Components/Redesign/BranchContentBlocks.swift:163-167`) is a second, independently
maintained clamp function, not a call-through to `TitheAmountPolicy.clamp`. Plan 2 needs to wire
one clamp, not two.

### compare.mjs %
From `registration-round-report.md` (pre-wiring, screen-build phase): `amountFuture` 3.93% vs a
2.5% text gate — **FAIL** (`W/.planning/redesign/registration-round-report.md:181`); `amountCause`
3.96% — **FAIL** (`:180`). Both were previously measured at 4.18%/4.21% before a registration
fix pass. `attribution-register.md:43-44` attributes `amountCause`'s residual to the whole
`amount` block sitting ~13.5pt low with no single wrong constant identified ("no constant is
wrong... the program's own rule forbids an unsourced nudge"), i.e. an open, unresolved visual
residual, not obviously fixable. These numbers predate any real-route wiring (they are
fixture-router captures), so plan 1/1a/1b's "seeded route == fixture route, byte-identical"
verification has not yet been run for either node.

---

## 2. `linkChoose` (Future)

### Spec (`03-branches.md:33-45`)
Reference PNG confirmed: `DROP/_claude_code/reference/linkChoose.png`.
Prototype: `Flow - Future Branch.dc.html`.
- Headline **"Where does your Tithe go?"**. `choices` as weighted blocks, gap 22.
- Two options: Savings ("An account you already hold.") / Investments ("A brokerage account in
  your name."). Icons: bank/columns, trend line.
- CTA **"Continue"**, secondary **"I'll do this later"** -> skips to `paywall` with `linked = false`.

### Redesign view
`W/Tithe/Screens/Redesign/LinkChooseScreen.swift:17-95`. `init(initialSelection:
RedesignLinkDestination? = .savings, primaryAction: (RedesignLinkDestination?) -> Void, secondaryAction: () ->
Void, backAction: () -> Void)`. Pure view over `TitheWeightedChoiceBlock`
(`W/Tithe/Components/Redesign/BranchContentBlocks.swift:190-278`) and
`RedesignLinkDestination` enum (`.savings`/`.investments`,
`BranchContentBlocks.swift:286-299`). Fed by `ScreenFixtures.linkChooseDestination = .savings`
(`ScreenFixtures.swift:79-85`). `DebugScreenRouter` node `.linkChoose`
(`DebugScreenRouter.swift:36,102,273-274,494-495`).

### Shipped screen it replaces
`Screen9B_LinkAccounts`'s `.chooseDestination` step (`Screen9B_LinkAccounts.swift:19,26`),
rendered by `destinationChoiceContent` (referenced at `:71-72`). Writes `DestinationType`
(`.savings`/`.investments`, `W/Tithe/OnboardingState.swift:8-32`) through
`OnboardingStore.saveDestinationType`/`loadDestinationType`
(`OnboardingStore.swift:255-266`). Not itself on the hard money-path gate (cosmetic — the
comment at `OnboardingState.swift:5-7` says explicitly "Purely cosmetic... Does NOT change the
transfer flow: Plaid Link + Dwolla me-to-me is identical regardless"), but it does set
`bankService.linkingPurpose` context consumed later in the same screen's Plaid flow.

### Container today
No `RedesignOnboardingContainerView` case exists for this sub-step; the container only switches
on `OnboardingScreen`, and `.linkAccounts` renders the shipped `Screen9B_LinkAccounts()` whole
(`RedesignOnboardingContainerView.swift:85`), same fallback pattern as `.amount`.

### Seeds
None. `OnboardingSeed` has no `-titheSeedLinkStep` equivalent to `-titheSeedPermissions`
(`OnboardingSeed.swift:82-101`). Landing the real app on `Screen9B_LinkAccounts` via
`-titheSeedOnboarding linkAccounts` always lands on `.chooseDestination` (the screen's own
`@State private var linkStep: LinkStep = .chooseDestination` default,
`Screen9B_LinkAccounts.swift:22`), so `linkChoose` alone is reachable through the real route
today; `linkChecking`/`linkConsent`/`linkComplete` are not (see below).

### Open items
Plan 1 flagged this file directly: **"The link-account screens... exist as redesign screens but
are not wired; the shipped `Screen9B_LinkAccounts.swift` remains the fallback for
`.linkAccounts`... same pattern as `appSelection`"**
(`W/.planning/redesign/part2-plan1-report.md:276-279`).

### compare.mjs %
`linkChoose` 2.93% -> after registration fixes 2.84%, still **FAIL** against the 2.5% text gate
(`registration-round-report.md:242`; `attribution-register.md:53`). Attribution: glyph
substitution (reference draws Lucide `trending-up`, build draws a plain SF Symbol diagonal
arrow) plus a ~25pt block offset — "reported, not fixed."

---

## 3. `linkChecking` (Future)

### Spec (`03-branches.md:47-57`)
Reference PNG confirmed: `DROP/_claude_code/reference/linkChecking.png`.
- Headline **"Which account does it leave from?"**, sub **"You will sign in with your bank. Tithe
  never sees your credentials."**
- `rows` block, no trailing value: Chase, Bank of America, Wells Fargo, Capital One, **"Search
  all institutions"**.
- CTA **"Continue"**, secondary **"I'll do this later"** -> `paywall`, `linked = false`.
- Explicit rule: **"In the app this is Plaid Link (`PlaidLinkView`); the row list stands in for
  the institution picker."**

### Redesign view
`W/Tithe/Screens/Redesign/LinkCheckingScreen.swift:18-89`. No initializer params beyond the three
action closures — the institution list is a hardcoded `Copy.institutions` array
(`:78`), i.e. genuinely inert (tapping a row does nothing; only `primaryAction`/`secondaryAction`
via the bottom CTAs do). `DebugScreenRouter` node `.linkChecking`
(`DebugScreenRouter.swift:36,102,275-276,496-497`).

### Shipped screen it replaces
`Screen9B_LinkAccounts`'s `.linkChecking` step. This is the real Plaid Link presentation for the
SOURCE (checking) account: sets `bankService.linkingPurpose = .source`, calls `Task { await
bankService.fetchLinkToken() }` (`Screen9B_LinkAccounts.swift:203-204`), and on
`bankService.linkState` becoming ready presents `PlaidLinkView` via `.sheet(isPresented:
$showingPlaidLink)` (`:95-114`). `PlaidLinkView` (`W/Tithe/Views/PlaidLinkView.swift:10-16`, a
`UIViewControllerRepresentable`) takes `linkToken: String, bankService: BankConnectionService,
onSuccess: (String,String,String,String,String,String) -> Void` (publicToken, institution,
accountName, mask, type, accountId) `, onExit: () -> Void`. `onSuccess` in
`Screen9B_LinkAccounts` routes to `handleLinkSuccess(...)` which, per the `linkingPurpose`
switch (`:523-586`), calls `bankService.exchangePublicToken`, `bankService.createDwollaFundingSource`,
`bankService.verifyAccountOwnership(purpose:)`. This is squarely the money-path hard gate
(Dwolla funding source creation). A redesign wrapper for this step should reuse
`BankConnectionService` and `PlaidLinkView` exactly as `Screen9B_LinkAccounts` does — present the
real `PlaidLinkView` sheet on top of (or instead of) the redesign visual — and must not
reimplement any Plaid/Dwolla call.

### Container today / Seeds
Same as `linkChoose`: no container case, no seed hook for landing directly on `.linkChecking`.

### compare.mjs %
`linkChecking` 1.72%, then 1.71% — **PASS** against the 2.5% gate
(`registration-round-report.md:241`; corroborated `attribution-register.md:42`'s aside).

---

## 4. `linkConsent` (Future, own screen)

### Spec (`03-branches.md:59-85`)
Reference PNG confirmed: `DROP/_claude_code/reference/linkConsent.png`.
- **Not the shared shell** — bespoke chrome, ground `#1A1211`.
- Title Bold 32 **"Link Your Financial Account"**, sub **"This is where your tithe lands when you
  break focus early."**
- Three consent rows (eye / clock-rewind / check icon), titles and bodies given verbatim at
  `03-branches.md:69-73`:
  - "Tithe looks. It never touches." / "Tithe gets read-only access to the financial account you
    link."
  - "A 30 day look back" / "We look back 30 days to verify your transfer. We cannot move your
    money, and we do not keep your transaction history."
  - "The match is all we keep" / "Once the transfer is matched, we keep that match and discard the
    rest."
- Optional account row when an account is present (unreadable status turns the tail red).
- Bottom: primary pill **"Link financial account"**, secondary quiet **"I'll do this later"**.
- Copy law (`:83-84`): **"this screen is where attested vs verified is established. It must never
  claim Tithe moves money."**

### Redesign view
`W/Tithe/Screens/Redesign/LinkConsentScreen.swift:52-373`. `init(account: Account? = nil,
primaryAction:, secondaryAction:, backAction:)`. Bespoke chrome per the type doc comment
(`:1-51`), matching `SignInScreen`/`PermissionsScreen`/`ManifestoScreen`'s exemption from the
shared 16-step spine. Ground truth is a DIFFERENT source file, `Tithe Link Account.dc.html`
(imported by the prototype switch), read directly rather than trusting `03-branches.md`'s summary
alone. `DebugScreenRouter` node `.linkConsent` (`DebugScreenRouter.swift:36,102,277-278,498-499`).

**FD-12, reported prominently in the file itself** (`LinkConsentScreen.swift:27-51`): diffed
byte-for-byte against `CopyBank.WitnessConsent` (`W/Tithe/Utilities/CopyBank.swift:1810-1825`),
headline/access/window/retention all MATCH verbatim, but the CTA diverges —
`CopyBank.WitnessConsent.cta == "Link savings or brokerage account"`
(`CopyBank.swift:1823`) while the frame's own CTA (`Tithe Link Account.dc.html:140`) and this
screen's rendered string are **"Link financial account"**. The screen renders the frame's text
verbatim (router-only visual, not a change to the shipped consent flow) and reports the
divergence rather than resolving it. This is exactly FD-12 in
`W/.planning/FOUNDER-OPEN-DECISIONS.md:22` (still in the Open table, not moved to Resolved).

### Shipped screen it replaces
`Screen9B_LinkAccounts`'s `.linkDestination` step (NOT a literally-named "linkConsent" step —
the shipped screen's own naming calls this "link the destination account," but its content body
(`Screen9B_LinkAccounts.swift:252-259,289-296`) renders `CopyBank.WitnessConsent.headline/access/
window/retention` and a `linkAccountButton(label: CopyBank.WitnessConsent.cta)` — i.e. this IS
where the shipped app shows the consent copy, immediately before presenting Plaid Link for the
destination account (`bankService.linkingPurpose = .destination`, `fetchLinkToken()`,
`:291-296`). `CopyBank.WitnessConsent` (`CopyBank.swift:1798-1825`) is explicitly counsel-locked
("Founder-authored 2026-08-16, transcribed EXACTLY... A paraphrase is a rulings violation, not a
style choice; `WitnessConsentCopyTests` pins every line verbatim," `CopyBank.swift:1798-1806`) —
this is the hardest-gated copy surface in the whole set of 9 nodes. `WitnessConsentPrompt.swift`
(named in the redesign screen's own header note, `LinkConsentScreen.swift:9`) is the other
shipped consent surface this screen's boundary note says is untouched.

### Container today / Seeds
No container case; no seed hook for landing on this step specifically (only
`-titheSeedOnboarding linkAccounts` lands on `.chooseDestination`).

### compare.mjs %
`linkConsent` 4.27% both before and after the registration round —
**FAIL**, worst of the four link nodes (`registration-round-report.md`,
`glyph-a11y-round-report.md:132`; `attribution-register.md:42`). Attribution: SF Symbol glyph
substitution (`eye`, `clock.arrow.circlepath`-style icon) where the source draws hand-authored
SVG paths, plus a ~6pt row offset — "reported, not fixed," explicitly flagged as unresolved
because fixing the icon shapes blind would also move `linkChecking` (1.72%) and `linkComplete`
(1.74%), currently both inside gate.

---

## 5. `linkComplete` (Future)

### Spec (`03-branches.md:86-94`)
Reference PNG confirmed: `DROP/_claude_code/reference/linkComplete.png`.
- Headline **"Chase Checking, ending 4289."**, sub **"Tithe looks. It never touches."**
- ONE row: label **"I will move the money myself when a Tithe is due."**, trailing value
  **"Agreed"**.
- Footnote: **"Tithe watches for the transfer and records it when it arrives. It cannot move money
  on your behalf."**
- CTA **"Continue"** -> sets `linked = true`, goes to `paywall`.

### Redesign view
`W/Tithe/Screens/Redesign/LinkCompleteScreen.swift:23-98`. `init(primaryAction:, backAction:)`.
Renders the single row and footnote verbatim, statically ("Agreed" is a static label, not a
toggle a member sets on this screen — see the shipped-screen divergence below). Header note
explicitly resolves **FD-2**: "ONE row, ONE account — not a list of accounts, matching FD-2"
(`LinkCompleteScreen.swift:8-14`). `DebugScreenRouter` node `.linkComplete`
(`DebugScreenRouter.swift:36,102,279-280,500-501`).

### Shipped screen it replaces
`Screen9B_LinkAccounts`'s `.complete` step. Diverges from the spec node in mechanism, not just
copy: the shipped step shows the same three `CopyBank.WitnessConsent` lines PLUS a live
commitment TOGGLE (`@State private var hasCommitted = false`, `Screen9B_LinkAccounts.swift:32,
372`) the member must switch ON before "Continue" enables (`SolidPill(title: "Continue",
isEnabled: hasCommitted)`, `:478`); on tap it calls `Task { await
bankService.recordConsent(type: "commitment", text: commitmentText) }` then `state.advance()`
(`:483-484`). The spec node instead shows a static "Agreed" value with no interactive toggle. This
is a real behavioral gap for the plan to resolve, separate from FD-2 (which is about account
COUNT, already resolved) — whether the redesign screen should gain the interactive commitment
toggle and the `bankService.recordConsent` call, or whether the shipped step's toggle should
collapse to the spec's static-agreed shape.

### Container today / Seeds
No container case; no seed hook for landing on `.complete` directly (real-route capture of
`linkComplete` is not currently possible without walking the full Plaid Link mock flow first).

### Open items — FD-2
`FOUNDER-OPEN-DECISIONS.md:12` lists FD-2 in the **Open** table ("linkComplete: functional
two-account screen vs node's one-account mock") but the same file's **Resolved** table
(`:36`) already carries the resolution: "linkComplete = ONE account + the self-transfer agreement
row (03-branches §linkComplete). Two-account screen retired at rebuild." The redesign screen's own
code comment (`LinkCompleteScreen.swift:8`) treats FD-2 as resolved and builds the one-account
shape. This is a small register hygiene gap (a stale duplicate row never removed from Open), not
an actual open design question — flag it for the register maintainer, but do not block Plan 2 on
it.

### compare.mjs %
`linkComplete` 1.74%, then 1.57% — **PASS** (`registration-round-report.md:243`;
`attribution-register.md:42`'s aside).

---

## 6. `fitGoal` (Fitness)

### Spec (`03-branches.md:100-106`)
Reference PNG confirmed: `DROP/_claude_code/reference/fitGoal.png`.
Section-level rule (`:100`): **"Fitness never shows a dollar value. Units are steps, calories,
minutes or workouts."**
- Hairline `choices`, single-select, gap 22.
- Headline **"How do you want it measured?"**
- Options: **Steps, Calories, Minutes, Workouts** (stored lowercase). CTA **"Continue"**.

### Redesign view
`W/Tithe/Screens/Redesign/FitGoalScreen.swift:16-79`. `init(initialSelection:
RedesignFitnessUnit? = .steps, primaryAction:, backAction:)`. `RedesignFitnessUnit` enum
(`.steps/.calories/.minutes/.workouts`, `BranchContentBlocks.swift:302-322`) with `rawValue`
being the lowercase stored form and `.label` the display form, matching the spec's "stored
lowercase" line exactly. Fed by `ScreenFixtures.redesignFitnessUnit = .steps`
(`ScreenFixtures.swift:87-90`). `DebugScreenRouter` node `.fitGoal`
(`DebugScreenRouter.swift:37,102,281-282,502-503`).

### Shipped screen it replaces
On the redesign lane: no equivalent exists — `Screen11_FitnessConfig` there is still the single
compound-goal screen (steps + optional active minutes, `W/Tithe/Screens/Screen11_FitnessConfig.swift:19-30`),
with no unit CHOICE at all (steps is hardcoded as the primary metric). On MAINLINE, this is
`Screen11_FitnessConfig`'s `.fitGoal` internal step (`M/Tithe/Screens/Screen11_FitnessConfig.swift:41-45,
94-152` — the `fitGoalView` property), writing `selectedUnit: FitnessGoalType` and transitioning
to `.fitTarget` on continue. `FitnessGoalType` (mainline) is defined at
`M/Tithe/Models/ConsequenceRecord.swift:20` with cases `.steps/.activeCalories/.exerciseMinutes/
.specificWorkout` — NOTE the raw case names differ from the redesign's `RedesignFitnessUnit`
(`.calories`/`.minutes`/`.workouts` vs shipped `.activeCalories`/`.exerciseMinutes`/
`.specificWorkout`); a real mapping enum (like `RedesignPathMapping`) will be needed here too.
`CopyBank.FitnessConfig.goalHeadline`/`.goalSub` (mainline only,
`M/Tithe/Utilities/CopyBank.swift:2294-2299`) supply "How do you want it measured?" / "Pick the
one your body already tracks." — confirmed this enum does NOT exist yet on the redesign lane
(grep returned nothing against `W/Tithe/Utilities/CopyBank.swift`).

### Container today
No container case for a `fitGoal`/`fitTarget` split; `.fitnessConfig` renders the shipped
`Screen11_FitnessConfig()` whole (`RedesignOnboardingContainerView.swift:87`).

### Seeds
None on either lane for landing on a specific internal fitness step (mainline's own
`Screen11_FitnessConfig.Step` has no DEBUG seed either, as far as this recon found; it always
lands on `.fitGoal` forward, `.fitTarget` on back-navigation per `hydrateFromStore()`,
`M/Tithe/Screens/Screen11_FitnessConfig.swift:78-91`).

### compare.mjs %
`fitGoal` 2.33%, then 2.02% — **PASS** (`registration-round-report.md:207`).

---

## 7. `fitTarget` (Fitness)

### Spec (`03-branches.md:108-116`)
Reference PNG confirmed: `DROP/_claude_code/reference/fitTarget.png`.
- `amount` block, centered framing. Headline **"How much?"**, sub **"This is what is carried if
  you step away early."**
- Value = target, digit-grouped (**1,500** default), Bold 88. Caption is the chosen unit.
- Range **500 -> 5,000**, step **250**, track fill `= value / 5000`. Min **"500"**, max
  **"5,000"**. CTA **"Continue"** -> `paywall`.

### Redesign view
`W/Tithe/Screens/Redesign/FitTargetScreen.swift:19-104`. `init(initialValue: Double, unit:
RedesignFitnessUnit = .steps, primaryAction:, backAction:)`. Hardcodes `Metrics.min = 500,
max = 5000, step = 250` (`:99-102`), matching the prototype's illustrative numbers exactly. Uses
`RedesignAmountPolicy.grouped(Int(value))` for digit grouping
(`BranchContentBlocks.swift:183-188`) and passes `fillMin: 0` to `TitheAmountBlock` to reproduce
the prototype's asymmetric `target/5000` fill formula rather than `(target-500)/4500`
(documented in the type's own comment, `:16-18`). Fed by
`ScreenFixtures.fitnessStepTarget = 1_500` (`ScreenFixtures.swift:56-57`). `DebugScreenRouter`
node `.fitTarget` (`DebugScreenRouter.swift:37,102,283-284,504-506`).

### Shipped screen it replaces
Redesign lane: no equivalent — the old `Screen11_FitnessConfig` uses
`FitnessGoalPolicy.stepsFloor/.stepsCap` (`W/Tithe/Services/OnboardingStore.swift:51-52`,
values **8,000 / 30,000**, not 500/5,000) for its own steps dial, and
`.minutesFloor/.minutesCap` = **30 / 180** for active minutes — see §9, this is the single
biggest content risk in the whole set. Mainline: `Screen11_FitnessConfig`'s `.fitTarget` step
(`M/Tithe/Screens/Screen11_FitnessConfig.swift:216-283` — `fitTargetView`), ranged by
`FitnessGoalPolicy.range(for:)`/`.step(for:)`/`.defaultTarget(for:)`
(`M/Tithe/Services/OnboardingStore.swift:79-108`), a per-unit table:
  - steps: `stepsFloor...stepsCap` = **8,000...30,000**
  - activeCalories: `caloriesFloor...caloriesCap` = **100...1,500**
  - exerciseMinutes: `minutesFloor...minutesCap` (mainline values not re-read in this pass, see
    below)
  - specificWorkout: `workoutsFloor...workoutsCap` = **1...5**

Mainline's own code comment is explicit and load-bearing (`OnboardingStore.swift`, same block as
`range(for:)`): **"The design bundle's fitTarget node shows an ILLUSTRATIVE '500-5,000' example
for steps — that is the prototype mockup's placeholder dial, not a policy instruction. This table
stays on the founder-ruled band above (steps 8,000-30,000, 2026-07-20) rather than the mockup
number."** On continue, mainline writes through
`OnboardingStore().saveSingleUnitFitnessGoal(type: selectedUnit, target: Int(target))`
(`M/Tithe/Screens/Screen11_FitnessConfig.swift:268`), which fans out to
`savePrimaryGoalType` + the per-type benchmark save + `saveActiveMinutesEnabled(false)`
(`M/Tithe/Services/OnboardingStore.swift:325-333`). `CopyBank.FitnessConfig.targetHeadline`/
`.changeableNote` supply "How much?" / "Changeable in Settings." (mainline only,
`CopyBank.swift:2296-2297`).

### Container / Seeds
Same gaps as `fitGoal`.

### compare.mjs %
`fitTarget` 3.78%, then 3.56% — **FAIL** against the 2.5% gate
(`registration-round-report.md:208`; `attribution-register.md:47`). Attribution: the same
+13.5pt `amount`-block offset class as `amountCause`, "reported, not fixed."

---

## 8. `charityPicker` (Philanthropy)

### Spec (`03-branches.md:128-137`)
Reference PNG confirmed: `DROP/_claude_code/reference/charityPicker.png`.
- Hairline `choices`, single-select, gap 20. Headline **"Which cause?"**
- Options: American Red Cross, Doctors Without Borders, World Central Kitchen, charity: water,
  Feeding America.
- CTA **"Continue"** -> `paywall`.
- Explicit rule (`:136-137`): **"No cause is preselected, and a Philanthropy path with no cause
  chosen must not reach the paywall — the CTA stays inert until one is picked. A `$0` destination
  never renders."** This is FD-13's subject.

### Redesign view
`W/Tithe/Screens/Redesign/CharityPickerScreen.swift:29-92`. `init(initialSelection: RedesignCause?
= nil, primaryAction:, backAction:)`. `TithePillButton(Copy.cta, enabled: selection != nil)`
(`:73`) enforces the inert-CTA rule directly. `RedesignCause` enum
(`.americanRedCross/.doctorsWithoutBorders/.worldCentralKitchen/.charityWater/.feedingAmerica`,
`BranchContentBlocks.swift:326-345`) — five cases matching the SPEC's five names exactly. Header
comment (`CharityPickerScreen.swift:16-28`) reports **FD-13** in code: the reference PNG shows a
full-saturation enabled-looking CTA despite no selection, contradicting the written rule; the
build follows the written rule, not the ambiguous pixel. `DebugScreenRouter` node
`.charityPicker` (`DebugScreenRouter.swift:38,102,287-288,510-511`).

### Shipped screen it replaces
`OnboardingScreen.charityPicker` (`OnboardingState.swift:103-108`, note its rawValue is
tail-appended/frozen but its FLOW position is defined by `nextScreen`/`previousScreen`, not
rawValue order) -> `Screen9C_CharityPicker` (`W/Tithe/Screens/Screen6_Redirect.swift:154-224`).
Writes BOTH `state.selectedCharity = charity` (`Screen6_Redirect.swift:213`) AND
`donationService.selectCharity(charity)` (`:214`) before `state.advance()` (`:215`) — the
screen's own header comment (`:141-149`) explains why both writes are required: writing only the
state object leaves `ConsequenceService.triggerCharity` (which reads
`donationService.selectedCharity`, `ConsequenceService.swift:156,278,294`) staring at a stale nil.
This IS on the money-path hard gate (donation dispatch).

**Content mismatch — the single biggest content risk found in this recon.** The shipped charity
CATALOGUE, `Charity.curated` (`W/Tithe/Models/Charity.swift:13-19`), is:
Doctors Without Borders, Khan Academy, The Nature Conservancy, Feeding America, St. Jude
Children's — only 2 of 5 names (Doctors Without Borders, Feeding America) overlap with the
design spec's five (American Red Cross, Doctors Without Borders, World Central Kitchen,
charity: water, Feeding America). `RedesignCause` (the redesign screen's option enum) matches
the SPEC's five, not `Charity.curated`'s five. `DonationService.donateURL` builds
`https://www.every.org/\(charity.everyOrgSlug)` (`W/Tithe/Services/DonationService.swift:81`) —
there is no `everyOrgSlug` on file for American Red Cross, World Central Kitchen, or charity:
water. Plan 1's report already flagged the shape of this gap generically ("The charity slug
mapping... `CharityPickerScreen`'s `initialSelection: RedesignCause?` needs a mapping onto
`DonationService`'s catalogue... the shipped `charityPicker` node... is the reference
implementation," `part2-plan1-report.md:263-267`), but did not call out that 3 of the 5 spec
causes have NO shipped catalogue entry at all — this is not just a mapping exercise, it requires
either adding 3 new `Charity` entries with real every.org slugs (a founder/legal-adjacent
decision, since it changes where real donated money goes) or changing the spec's cause list to
match the shipped catalogue.

### Container today
No container case for a sub-step split (charityPicker has none); `.charityPicker` renders the
shipped `Screen9C_CharityPicker()` whole (`RedesignOnboardingContainerView.swift:92`).

### Seeds
`-titheSeedOnboarding charityPicker` lands the real state machine on this screen directly (no
sub-step issue here, unlike the link/fitness nodes) — this node IS reachable through the real
route today with the existing seed mechanism, same tier as the 18 already-wired nodes.

### Open items — FD-13
Confirmed open in the register (`FOUNDER-OPEN-DECISIONS.md:23`). Notably, `fix-round-re-review.md:356`
records `charityPicker` at **0 differing pixels (0.0000%)** after a later fix round — i.e. the
PIXEL residual this decision was blocking has since been resolved (likely by regenerating the
reference against the written rule), even though the founder DECISION itself (which of the two
readings is correct) is still open in the register. Flag this nuance for the plan: functionally
green, decision-register still open.

### compare.mjs %
Worst node in the initial build: **8.09% / 8.95%** (two different reports cite slightly different
numbers — `attribution-register.md:34` says 8.09% with 61.9% of the diff attributed to the CTA
fill-tone dispute; `FOUNDER-OPEN-DECISIONS.md:23` says "8.95% diff dominated by this"). By
`fix-round-re-review.md:356` this had dropped to 0 differing pixels.

---

## 9. Fitness single-unit model: the mainline dependency (ac4388f, 14a9256)

This is the single biggest structural risk for Plan 2, distinct from any one node's content gap.

`M/Tithe/Screens/Screen11_FitnessConfig.swift:1-30` documents its own rebuild explicitly: commit
`ac4388f` ("feat(onboarding): fitness rail single-unit model (OB-2) + engine migration") retired
the shipped compound steps+active-minutes model FOR ONBOARDING and rebuilt this exact screen as
the self-managed two-step `fitGoal`/`fitTarget` sequence the design spec calls for — i.e. mainline
has ALREADY done most of the shape-level work Plan 2 would otherwise have to invent from scratch
for the Fitness branch. None of it is on `redesign-2026-09`:

- `git -C M log --oneline redesign-2026-09..ui-ux-audit-polish` — 16 commits ahead on mainline,
  headed by `ac4388f` (fitness single-unit model) and `14a9256` ("feat(fitness-debt): convert the
  Day-10 proposal with the 2/7/14 lifecycle... founder rulings FD-22, R10, R11").
- `git -C M log --oneline ui-ux-audit-polish..redesign-2026-09` — 171 commits ahead on the
  redesign lane (all of Part 2 plans 1/1a/1b plus the whole Phase 0-2 build), none of which touch
  fitness policy.
- A commit already on mainline flags the merge mechanics: `91b8775 docs(proposal): fitness
  single-unit applies by cherry-pick, not git apply` — i.e. the maintainers have already ruled
  this must land as a targeted cherry-pick, not a raw merge, presumably because of how much has
  diverged around it (`OnboardingStore.swift`, `Screen11_FitnessConfig.swift`,
  `ConsequenceService.swift`/`FitnessConsequenceService`, `ConsequenceRecord.swift`'s
  `FitnessGoalType`).
- On the redesign lane today: `CopyBank.FitnessConfig` does not exist (grep against
  `W/Tithe/Utilities/CopyBank.swift` returns nothing); `FitnessGoalPolicy.range(for:)`/
  `.defaultTarget(for:)`/`OnboardingStore.saveSingleUnitFitnessGoal` do not exist (grep against
  `W/Tithe/Services/OnboardingStore.swift` returns nothing); `ConsequenceService.trigger` still
  takes the OLD `fitnessGoal: CompoundFitnessGoal?` shape reading `.primary`/`.secondary`
  (`W/Tithe/Services/ConsequenceService.swift:8,16,122-170`), not a single-unit shape.
- Consequence: the redesign lane's `FitTargetScreen.swift` hardcodes the prototype's
  ILLUSTRATIVE 500-5,000-step-250 range, which mainline's own code comment calls out BY NAME as
  wrong for production ("not a policy instruction... stays on the founder-ruled band... 8,000-
  30,000"). Wiring `fitGoal`/`fitTarget` against the redesign lane as it stands today, without
  first pulling in `ac4388f`, would ship a fitness target dial that is off by roughly 16-60x from
  the founder-ruled band, on the money/consequence path.

Plan 2 should schedule the `ac4388f` (and probably `14a9256`, since `part2-plan1-report.md:255-260`
already notes the founder wanted both proposals reviewed together, "since approving one without
the other leaves the Fitness rail half-migrated") cherry-pick as a PREREQUISITE phase, not a
parallel or follow-up task, specifically before wiring `fitGoal`/`fitTarget`.

---

## 10. Branch-level shape

### `OnboardingScreen` sequence per path (`OnboardingState.swift:706-765`, `nextScreen(after:)`)

All three paths share `.appSelection` as the fork point (`selectedMethod` was set earlier, at
`.redirect`) and converge on `.paywall`:

- **Future** (`selectedMethod == .future`): `.appSelection` -> `.amount` -> `.linkAccounts` ->
  `.paywall`. (`.kycCollection` is a dead case in the enum — KYC was deleted post-pivot per the
  comment at `OnboardingState.swift:742-744` — its `nextScreen` still points to `.linkAccounts`
  but nothing routes into `.kycCollection` any more; the redesign container still renders it as a
  no-op auto-advance, `RedesignOnboardingContainerView.swift:84`.)
- **Fitness** (`selectedMethod == .wellbeing`): `.appSelection` -> `.fitnessConfig` -> `.paywall`.
  (`.healthKitPriming` is similarly orphaned — the Health permission ask moved into
  `PermissionsSequenceView` at the `.familyControls` slot, per `OnboardingState.swift:731-734`.)
- **Philanthropy** (`selectedMethod == .cause`): `.appSelection` -> `.amount` ->
  `.charityPicker` -> `.paywall`. (`.notifications` is orphaned the same way, comment at
  `OnboardingState.swift:751-754`.)

So structurally there are only 3 distinct `OnboardingScreen` cases in play across the whole
Branches phase (`.amount`, `.linkAccounts`, `.fitnessConfig`, `.charityPicker` — 4, sharing
`.amount` across two paths), carrying all 9 prototype nodes as internal sub-steps or,
in `.amount`'s and `.charityPicker`'s case, single screens with no sub-steps at all.

### `selectedMethod` / `TitheMethod`
`enum TitheMethod: String, CaseIterable, Identifiable, Codable` (`OnboardingState.swift:52-71`):
`.future = "Your Future"`, `.wellbeing = "Your Wellbeing"`, `.cause = "A Worthy Cause"`. Case
order is a founder ruling (R3, `:37-49`): "Future -> Fitness -> Philanthropy, on every surface,"
checked by `LedgerViewTests`. `RedesignPathMapping`
(`W/Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift:6-21`) bridges this to the
redesign screens' own `RedesignOnboardingPath` (`.future/.fitness/.philanthropy`, defined in
`OnboardingContentBlocks.swift:25` per that file's own comment) — the only such bridge that
exists; nothing analogous exists yet for `RedesignFitnessUnit` <-> `FitnessGoalType` or
`RedesignCause` <-> `Charity`.

### Amount storage and validation
`state.titheAmount` (an `OnboardingState` property) persists via
`OnboardingStore.saveTitheAmount`/`loadTitheAmount`
(`W/Tithe/Services/OnboardingStore.swift:164-181`), clamped on BOTH save and load through
`TitheAmountPolicy.clamp` (`:39-40`, `floor = 10, cap = 200`, `:26-27`). This is the ONE clamp
function `ConsequenceService.trigger` and `ScheduleEditorView` are both required to route
through; `scripts/ship-check.sh:138-144` enforces this with a literal grep guard ("Amount-clamp
literal guard... a literal written back INLINE in the view body would bypass those helpers and go
uncaught... `if grep -nE '^[^/]*min\(max\(' Tithe/Screens/Schedules/ScheduleEditorView.swift;
then fail...`"). Any new redesign wiring that writes `titheAmount` directly (rather than through
`Screen9_Amount`'s existing call) needs to go through `OnboardingStore.saveTitheAmount`, not a
raw `min`/`max` literal, or ship-check's guard (currently scoped only to
`ScheduleEditorView.swift`) would not even catch a second violation elsewhere — worth widening
the grep's scope if Plan 2 adds a second amount-writing call site.

### Lane divergence (git log, run from `M` since the worktree shares the same repo)
- `git -C M log --oneline redesign-2026-09..ui-ux-audit-polish`: **16 commits**, mainline ahead —
  headed by `ac4388f` (fitness single-unit model) and `14a9256` (fitness debt lifecycle), plus 14
  supporting commits (FD-19/20/21 register entries, a Gap-Audit-preface standing rule, ship-check
  floor history split, the "cherry-pick not git-apply" proposal note, plan 1b status/closeout
  docs already duplicated onto mainline's doc trail).
- `git -C M log --oneline ui-ux-audit-polish..redesign-2026-09`: **171 commits**, redesign lane
  ahead — the entire Phase 0-2 redesign build plus Part 2 plans 1/1a/1b.
- Net: the two lanes have diverged heavily and in complementary directions (redesign lane owns
  all UI-2.0 visual work; mainline owns the fitness-model and debt-lifecycle money-path work).
  The `ac4388f`/`14a9256` cherry-pick is a small, targeted pull relative to the size of either
  lane's own independent work, which is presumably why it was already ruled to happen by
  cherry-pick rather than a full merge.

---

## 11. Biggest risk (one line, expanded)

The single biggest risk is wiring `fitTarget` against the redesign lane's current fitness stack
without first cherry-picking mainline's `ac4388f`: the redesign lane's `FitTargetScreen.swift`
hardcodes the prototype's illustrative 500-5,000-step range while mainline's own
`FitnessGoalPolicy` code comment states in plain language that this is not a policy number and
the founder-ruled steps band is 8,000-30,000 — shipping the current redesign screen's numbers on
the real fitness money/consequence path would be wrong by roughly 16x at the low end and 6x at
the high end. The second-biggest, close behind: `RedesignCause`'s 5 charities (matching the
design spec) and `Charity.curated`'s 5 charities (the shipped, money-moving catalogue) share only
2 names — American Red Cross, World Central Kitchen, and charity: water have no `everyOrgSlug` on
file, so wiring `charityPicker` as designed would need either new donation-catalogue entries (a
real-money decision) or a spec change, not just a mapping layer.
