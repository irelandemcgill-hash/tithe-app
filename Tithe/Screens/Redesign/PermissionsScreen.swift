import SwiftUI

// MARK: - PermissionsStep / PermissionsChecklistRow / PermissionsScreenState

/// Plan 1b (2026-09-09). The four steps this screen walks. Top-level (not nested on
/// `PermissionsScreen`) so `PermissionsScreenState` can hold one without a forward reference —
/// `PermissionsScreen.Step` is kept below as a source-compat alias. Task 3 moved
/// `RedesignPermissionsBridge.swift` onto `PermissionsStep` directly; the alias is kept only
/// for the older pin, `OnboardingFinalScreensPinTests.swift:160-169`, which still spells it
/// `PermissionsScreen.Step`. Retire the alias with that test in a later plan (final review M-5,
/// date-corrected 2026-09-09).
enum PermissionsStep: Int, CaseIterable, Equatable {
    case screenTime, notifications, health, done
}

/// One row of the Done-step checklist. `state`/`granted` are independent inputs (not derived
/// from each other) so a denied-but-still-listed row is representable, same reasoning as
/// `PermissionsScreenState.deniedLine` being independent of `step`.
struct PermissionsChecklistRow: Equatable {
    let name: String
    let state: String
    let granted: Bool
}

/// Plan 1b. Everything `PermissionsScreen` reads to render one frame — the screen itself is a
/// pure function of this value plus its four action closures. Task 3 owns producing this from
/// real permission outcomes; this task only makes the screen consume it.
struct PermissionsScreenState: Equatable {
    var step: PermissionsStep = .screenTime
    var includesHealth: Bool = true
    var isRequesting: Bool = false
    var deniedLine: String? = nil
    /// Fix plan A, Task 1 (gap-audit row A1, ruling A-1). The RECORDED FAILURE — the same fact
    /// the shipped route keeps in `PermissionsSequenceView.screenTimeFailure` (`:402`) and reads
    /// through `PermissionsSequence.escapeLabel(for:recordedFailure:)` (`:132-140`). Independent
    /// of `deniedLine` for the same reason `deniedLine` is independent of `step`: a seeded line
    /// is a DRAWN state, a recorded failure is something the member's own request produced, and
    /// only the second one earns an escape. (That is also why the DEBUG seed
    /// `-titheSeedPermissionsDenied` does not set this: `RedesignPermissionsFlow.seededBridge`'s
    /// own invariant is that the seeded denied shot equals the fixture shot byte for byte.)
    var screenTimeDenied: Bool = false
    var checklist: [PermissionsChecklistRow] = []

    /// What the secondary control says on this step, or `nil` where there is none — the ONE
    /// source both this screen's `stepCopy` and the flow model's tests read.
    ///
    /// Mirrors the shipped predicate exactly (`PermissionsSequence.escapeLabel(for:
    /// recordedFailure:)`, `PermissionsSequenceView.swift:132-140`): steps 2 and 3 always carry
    /// their Not now; Done carries none; step 1 carries one ONLY once a denial has been
    /// recorded. Before that Screen Time is the one requirement and shows no skip anywhere (comp
    /// + B10) — after it, a member whose grant can never succeed (`.restricted` supervised/MDM,
    /// `.accountOrNetwork`) must still have a way forward, which is the moment the shipped 07b
    /// recovery used to appear. The string is the shipped one
    /// (`CopyBank.Permissions.ScreenTime.deniedNotNow`): no new member-facing string.
    var secondaryLabel: String? {
        switch step {
        case .screenTime: return screenTimeDenied ? CopyBank.Permissions.ScreenTime.deniedNotNow : nil
        case .notifications: return PermissionsScreen.Copy.step2Secondary
        case .health: return PermissionsScreen.Copy.step3Secondary
        case .done: return nil
        }
    }
}

// MARK: - PermissionsScreen
//
// Redesign Phase 2 batch 3 (`_claude_code/screens/02-onboarding.md`, `permissions` row —
// "Permissions sequence", "own screen": bespoke, exempt from the 16-step spine progress bar
// per `00-SHELL.md`'s own acceptance note, same status as `manifesto`/`signIn`).
//
// GROUND TRUTH: `Tithe Prototype.dc.html:42` -> `<dc-import name="Tithe Permissions"
// mode="espresso">` — NO per-step copy props are passed at that call site, so every headline/
// sub/footnote below renders `Tithe Permissions.dc.html`'s own `STEPS` array FALLBACK values
// (that file's `copy()` helper: `p['step' + n + field] ?? fallback` — with no matching `p`
// key, the fallback always wins). Read directly from the raw `.dc.html`, not from
// `screens/02-onboarding.md`'s summary table alone (which happens to match the STEPS fallback
// here, byte for byte — confirmed by direct comparison, not assumed).
//
// *** COUNSEL-HISTORY FINDING — REPORTED PROMINENTLY, NOT SILENTLY RESOLVED ***
// `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §D records TWO prior rulings this exact node's
// ground truth reproduces without incorporating. ONE (D8) is now APPLIED in Swift under an
// explicit founder instruction; the other (D6/D15) is still open and still reproduced here:
//   - D6/D15: the founder RULED the Notifications step ships the "reminders" philosophy
//     register (props-default copy, later trimmed by D15), SUPERSEDING the STEPS-fallback
//     "no reminders, no streaks" register for this surface. `Tithe Permissions.dc.html`'s own
//     import call site carries NO `step2Headline`/`step2Sub`/`step2Footnote` props, so the
//     STEPS fallback — the register D6 ruled AGAINST — is what this node's ground truth
//     actually renders today. Either the D6/D15 ruling did not make it into this handoff drop,
//     or the drop is stale on this node; either way this is a genuine reconciliation gap, not
//     resolved in this Swift file (07-DECISIONS §1: divergences are reported, never
//     self-resolved here).
//   - D8: *** APPLIED 2026-09-16, no longer a divergence this file reproduces. *** The founder
//     RULED the Health footnote's "Tithe reads step count and active minutes. Nothing else." a
//     legal-adjacent OVERCLAIM (the app also reads calories and workouts, `fitnessPrimaryType`
//     benchmarks) and must ship code-true: "Tithe reads steps, active minutes, calories, and
//     workouts — only what verifies your goal. Nothing else." That fix never reached this drop,
//     so the string stayed false while the lane waited on the prototype. The founder settled
//     the authority question on 2026-09-16, verbatim: "correct the copy on the health screens
//     directly." So it lands here, in Swift
//     (`.planning/plans/2026-09-16-health-disclosure-correction.md`).
//     ONE DEPARTURE, recorded as **P-37**, status `proposed`: D8's text carries an em dash and
//     `CLAUDE.md:104` bans em dashes in UI copy. Every word of the ruling is kept; the em dash
//     becomes a full stop — "Tithe reads steps, active minutes, calories, and workouts. Only
//     what verifies your goal. Nothing else." The founder ruled the words, not this
//     punctuation; if they want the dash back, the law changes, not the string.
//     `Copy.step3Footnote` is therefore a DELIBERATE divergence from ground truth, held to the
//     code by `OnboardingFinalScreensPinTests.testHealthFootnoteNamesEveryTypeTheServiceRequests`,
//     which derives the metric list from `HealthKitService.readTypes` itself rather than
//     trusting a hand-typed list — because "nothing else" going stale is exactly how this
//     defect survived. A fifth type in the service turns that test red.
// Per the redesign rule ("copy is locked" — 07-DECISIONS §1, ground truth wins, corrections
// happen in the prototype source, never silently in Swift) `Copy.step2*` below still renders
// the CURRENT ground-truth strings byte-verbatim, reproducing the D6/D15 issue. That one is
// still open and is deliberately NOT touched here — do not let a future edit "fix" the
// notifications register locally without re-reconciling the prototype source and re-ruling
// D6/D15 first. (The D8 exception above is founder-granted for the health screens only, and
// the prototype node remains stale on this sentence: see
// `.planning/redesign/copy-divergence-from-prototype.md` §2a.)
//
// BOUNDARY: router-only, same as every screen in this exercise. `screens/02-onboarding.md`
// asks this step sequence to "wire each to the real API"
// (`AuthorizationCenter.requestAuthorization(for: .individual)`,
// `UNUserNotificationCenter.requestAuthorization`, `HKHealthStore.requestAuthorization`) —
// NOT done here. The shipped equivalents already exist and are real:
// `focusAuthService.requestAuthorization()` / `NotificationService.shared.requestAuthorization()`
// / `healthKitService.requestAuthorization()` (`Tithe/Screens/PermissionsSequenceView.swift:
// 797,804,813`). This visual-verification batch does not touch that flow.
//
// Plan 1b (2026-09-09): the screen becomes a PURE VIEW over `PermissionsScreenState` — it no
// longer owns `@State step` or advances itself. `primaryAction`/`secondaryAction`/`backAction`
// are the only outputs; the caller (Task 3's model) decides what "advance" means, including
// requesting the real permission and handling denial. `Step.next(after:includesHealth:)` /
// `.previous(before:includesHealth:)` are pure and exposed so the caller can compute the next
// state without duplicating the skip-Health-off-Fitness rule here and there.
struct PermissionsScreen: View {
    var state: PermissionsScreenState = .init()
    var primaryAction: () -> Void = {}
    var secondaryAction: () -> Void = {}     // Not now (steps 2, 3) and Later
    var backAction: () -> Void = {}
    /// Step 3, Task 8 (S1h): the session's Apple Health ask, drawn to the board's S1h when the
    /// step is `.health`. Only the two setup gates pass true (`SessionSetupView` on the board
    /// layout, `RedesignSetupFlow`); onboarding and every fixture route keep the default and draw
    /// exactly what they drew.
    var sessionVariant: Bool = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Source-compat alias — see the type-level doc comment above. `RedesignPermissionsBridge.swift`
    /// already moved onto `PermissionsStep` directly (Task 3); this stays only for the older pin,
    /// `OnboardingFinalScreensPinTests.swift:160-169`, and retires with that test in a later plan
    /// (final review M-5, date-corrected 2026-09-09).
    typealias Step = PermissionsStep

    static func next(after step: PermissionsStep, includesHealth: Bool) -> PermissionsStep? {
        switch step {
        case .screenTime: return .notifications
        case .notifications: return includesHealth ? .health : .done
        case .health: return .done
        case .done: return nil
        }
    }
    static func previous(before step: PermissionsStep, includesHealth: Bool) -> PermissionsStep? {
        switch step {
        case .screenTime: return nil
        case .notifications: return .screenTime
        case .health: return .notifications
        case .done: return includesHealth ? .health : .notifications
        }
    }

    private var step: PermissionsStep { state.step }
    private var showsLater: Bool { step != .screenTime && step != .done }
    private var showsBack: Bool { step != .screenTime }

    /// Ruling Q6 (plan 1b continuation, 2026-09-09). `Tithe Permissions.dc.html:47`'s
    /// headline is `text-wrap: balance` — the CSS wraps this specific string
    /// ("The shield arrives when you reach for the feed.") to three roughly-equal
    /// lines ("The shield arrives" / "when you reach" / "for the feed."), which
    /// `reference/permissionsNotifications.png` shows directly. SwiftUI `Text` only
    /// greedy-wraps and has no `balance` equivalent on iOS 17, so the shared
    /// `Metrics.headlineMaxWidth` (320, correct for every other step's headline) lets
    /// this one string's line 2 run on to "when you reach for" instead of breaking
    /// before "for" — a per-step width, not a formula, matching the same
    /// "measured against the reference" discipline `Metrics.subMaxWidth`'s own doc
    /// comment uses. Only the notifications step needs it; the other three steps'
    /// headlines already land on the reference's own line breaks at 320.
    private var headlineMaxWidth: CGFloat {
        step == .notifications ? Metrics.notificationsHeadlineMaxWidth : Metrics.headlineMaxWidth
    }

    /// See `bottomBlock`'s own call-site doc comment.
    ///
    /// D8, 2026-09-16. `healthBottomBlockDrop` (20pt) exists because this step's headline+sub
    /// renders 20pt shorter than the others', leaving its button 20pt above the shared 718pt
    /// anchor. The corrected footnote now wraps to TWO lines where the sentence it replaced took
    /// one, so the block is one `subtitleSmall` line box (14 × 1.40 = 19.6pt) taller and supplies
    /// almost exactly the same drop by itself; leaving the padding in as well double-counts it
    /// and pushes the button 19.6pt past the anchor. Subtracted rather than re-calibrated, and
    /// DERIVED from the type role that grew rather than measured off a capture, so a change to
    /// `subtitleSmall`'s line height carries here on its own. Floored at 0: a taller footnote
    /// than this one needs the mock to shrink (the prototype's flex model, `deviceMockHeight`),
    /// not a negative pad.
    private var bottomBlockTopAdjustment: CGFloat {
        if step == .health {
            return max(0, Metrics.healthBottomBlockDrop - TitheTypography.LineBox.subtitleSmall.height)
        }
        if step == .notifications { return Metrics.notificationsBottomBlockDrop }
        return 0
    }

    /// GROUND DIVERGENCE, found this task's own capture loop (plan 1b continuation). The
    /// prototype's device-mock element (`Tithe Permissions.dc.html:55`) is
    /// `flex:0 1 330px;min-height:0` inside the content column's `display:flex;flex-direction:
    /// column;gap:30px` — flex-SHRINKABLE, not a fixed 330px box. The bottom block
    /// (`:118`, `margin-top:auto`) never shrinks; it eats whatever space is left. On the
    /// denied step the alert (98pt of ink) is far taller than the plain footnote (~31pt), so
    /// the column's total required height exceeds its 692pt budget and the ONLY shrinkable
    /// child — the device mock — compresses to make room, staying top-anchored (its `top`
    /// position is unaffected; only its height gives way). Measured directly on the two
    /// reference PNGs that share this exact head+mock (`permissions.png` vs
    /// `permissionsDenied.png`): both show the device border's top edge at the identical
    /// ref-row 610 (305pt), but the border's BOTTOM edge is at ref-row 1268 (634pt, height
    /// 329pt ~ 330) on `permissions` and ref-row 1154 (577pt, height 272pt) on
    /// `permissionsDenied` — a real 58pt shrink, not a measurement artifact (confirmed by the
    /// wordmark-cover's own centred content inside also measuring exactly half that, 56-57px
    /// = 28pt, higher in the denied capture, consistent with a vertically-centred element
    /// re-centring inside a box whose top is fixed and whose height dropped by 58pt). A prior
    /// round rendered this box at a constant `Metrics.deviceHeight` regardless of state, which
    /// left the wordmark-cover rendering as a visibly DOUBLED band in the pixelmatch diff
    /// (`build/diff/permissionsDenied.png`, before this fix: two solid "TITHE" bands ~56px
    /// apart) — the single largest identifiable cause of that node's residual. Fixed at the
    /// cause: the box shrinks for the denied case, exactly as the prototype's own flexbox does.
    private var deviceMockHeight: CGFloat {
        state.deniedLine != nil ? Metrics.deniedDeviceMockHeight : Metrics.deviceHeight
    }

    var body: some View {
        if sessionVariant && step == .health {
            sessionHealthBody
        } else {
            onboardingBody
        }
    }

    // MARK: - S1h, the session's Health ask (step 3, Task 8)

    /// `design_handoff_tithe_launch/screenshots/session/S1h Health.png`, the S1h frame of
    /// `boards/Session Loop Workbench.dc.html`: a flat ground, no device mock; the X at
    /// `right:24px;top:52px`; a column with `padding:150px 28px 28px; gap:20px`: the headline P-119
    /// (Bold 44, -0.03em), the sub P-120 (Roman 19 at 75%), the denied line when there is one (the
    /// existing words, `state.deniedLine`), flexible space, the glass "Connect Apple Health" and
    /// the quiet-tone "Not now". The board's note: "Earn the unlock through movement" dropped
    /// ("unlock" is banned), so the headline says what the permission is for.
    private var sessionHealthBody: some View {
        ZStack(alignment: .topTrailing) {
            TitheDark.ground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: SessionHealthMetrics.gap) {
                Text(Copy.sessionHealthHeadline)
                    .font(TitheTypography.displayHeadline)
                    .tracking(TitheTypography.RedesignTracking.homeSoonHeadline)
                    .foregroundStyle(TitheDark.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(Copy.sessionHealthSub)
                    .font(TitheTypography.subLarge)
                    .foregroundStyle(TitheDark.ink75)
                    .fixedSize(horizontal: false, vertical: true)
                if let deniedLine = state.deniedLine {
                    Text(deniedLine)
                        .font(TitheTypography.subtitleMedium)
                        .foregroundStyle(TitheDark.ink75)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: SessionHealthMetrics.gap)
                VStack(spacing: SessionHealthMetrics.buttonGap) {
                    TithePillButton(Copy.step3CTA, style: .glass, isWorking: state.isRequesting, action: primaryAction)
                    if let secondary = state.secondaryLabel {
                        TithePillButton(secondary, style: .quietTone, enabled: !state.isRequesting,
                                        action: secondaryAction)
                    }
                }
            }
            .padding(.top, SessionHealthMetrics.contentTop)
            .padding(.horizontal, SessionHealthMetrics.gutter)
            .padding(.bottom, SessionHealthMetrics.contentBottom)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .animation(TitheAnimation.motion(.easeOut(duration: Metrics.stepDuration), reduceMotion: reduceMotion),
                       value: state.deniedLine)

            Button(action: backAction) {
                Image(systemName: "xmark")
                    .font(.system(size: SessionHealthMetrics.closeGlyphSize, weight: .regular))
                    .foregroundStyle(TitheDark.ink80)
                    .frame(width: SessionHealthMetrics.closeFrame, height: SessionHealthMetrics.closeFrame)
                    // Net-zero idiom: 40 + 2*2 = 44 of tap and VoiceOver area.
                    .padding(2)
                    .contentShape(Rectangle())
                    .contentShape(.accessibility, Rectangle())
                    .padding(-2)
            }
            .padding(.trailing, SessionHealthMetrics.closeTrailing)
            .padding(.top, SessionHealthMetrics.closeTop)
            .accessibilityLabel(SessionHealthMetrics.closeLabel)
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }

    /// S1h's geometry (the board's S1h frame).
    enum SessionHealthMetrics {
        static let contentTop: CGFloat = 150
        static let gutter: CGFloat = 28
        static let contentBottom: CGFloat = 28
        static let gap: CGFloat = 20
        /// The two pills sit 20pt apart on the board (the column's gap).
        static let buttonGap: CGFloat = 20
        static let closeTrailing: CGFloat = 24
        static let closeTop: CGFloat = 52
        static let closeFrame: CGFloat = 40
        static let closeGlyphSize: CGFloat = 20
        /// The close control's existing label (`SessionSetupScreen`, `SetupTermsScreen`).
        static let closeLabel = "Close"
    }

    private var onboardingBody: some View {
        ZStack {
            Metrics.groundColor.ignoresSafeArea()
            GrainLayer(opacity: Metrics.grainOpacity, tileSize: Metrics.grainTileSize, blendMode: .overlay)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            // STRUCTURE (measured, iteration 1 -> 2, this task's own loop): "gap 30" in the row
            // spec ("Content region: top 142, gutter 34, gap 30, bottom 40") is the ordinary
            // VStack gap between EVERY direct child (head, device mock/connected list,
            // footnote, primary, secondary) — 00-SHELL's own layout rule for a non-statement
            // screen is "justify = flex-start", i.e. plain top-down flow, NOT a flexible
            // spacer pinning the CTA to the bottom (that flex-end treatment is reserved for
            // statement screens per the same rule). Iteration 1 wrongly used a
            // `Spacer(minLength: 0)` before `bottomBlock`, which pushed the footnote/CTA well
            // below their true position once `content`'s own height fell short of the leftover
            // space (12.20%, mostly a growing vertical drift the whole lower half of the diff
            // — footnote and both buttons doubled with an increasing vertical gap). Fixed by
            // making this one plain top-anchored VStack with a uniform `gap` between all five
            // children, matching the row spec literally.
            VStack(spacing: Metrics.gap) {
                head
                    .id(step)
                    .transition(.opacity.combined(with: .offset(y: Metrics.entryRise)))
                if step != .done {
                    deviceMock
                        .id(step)
                        .transition(.opacity.combined(with: .offset(y: Metrics.entryRise)))
                        // See `deviceMockHeight`'s own doc comment — its height now depends
                        // on `state.deniedLine`, so a live denial (Task 3's real path) needs
                        // this to animate the same way `bottomBlock`'s own content swap does.
                        .animation(TitheAnimation.motion(.easeOut(duration: Metrics.stepDuration),
                                                         reduceMotion: reduceMotion),
                                   value: state.deniedLine)
                } else {
                    // Landmark measurement (plan 1b, this task's own capture loop):
                    // `reference/permissionsDone.png` puts the primary button at
                    // 720-777.5pt, the SAME anchor every device-mock step's own capture
                    // lands the button at via plain top-down flow. `connectedList`'s
                    // three 58pt rows (174pt) are far shorter than `deviceMock` (330pt),
                    // so without reserving an equivalent slot the same top-down flow
                    // left the button riding far too high — three captures measured the
                    // miss directly rather than trusting the line-box arithmetic alone
                    // (a spacer-less capture put the button ~240pt above the reference;
                    // a plain `Spacer(minLength: 0)` overcorrected to 834pt, filling
                    // every leftover point instead of stopping at 777.5; reserving
                    // `deviceHeight` (330) landed at 637-695, still 82.7pt short).
                    // `connectedListSlotHeight` is `deviceHeight` plus that measured
                    // 82.7pt gap — a calibrated constant, not a formula, the same
                    // "measured against the reference, not derived" discipline
                    // `Metrics.subMaxWidth`'s own iteration-3 note above uses.
                    connectedList
                        .frame(minHeight: Metrics.connectedListSlotHeight, alignment: .top)
                }
                bottomBlock
                    // Landmark measurement (plan 1b, this task's own capture loop). `reference/
                    // permissions.png`, `reference/permissionsNotifications.png` and
                    // `reference/permissionsHealth.png` all land the primary button at the
                    // identical 718-775.5pt window (measured directly, tight colour match on
                    // the button's own fill), regardless of each step's own headline/sub line
                    // count. `Tithe Permissions.dc.html:118`'s bottom block carries
                    // `margin-top:auto` on its OWN flex item — CSS's own flex-end pinning
                    // inside the 692pt content column — which is what holds that anchor fixed
                    // across steps with genuinely different head heights; the plain top-down
                    // flow this body uses (correct rationale in the STRUCTURE note above, for
                    // the general case) merely happens to already land close to that anchor
                    // for `screenTime`/`notifications`/`done`. `health`'s own headline+sub
                    // pairing renders 20pt shorter than the others, so plain top-down flow
                    // leaves its button 20pt short of the shared anchor — measured directly
                    // (button top 698pt vs the reference's 718pt), not derived. Closed with a
                    // calibrated top padding, health-only (`notifications` gets the same
                    // treatment, smaller magnitude — see `Metrics.notificationsBottomBlockDrop`).
                    //
                    // `permissionsDenied` needs NO such adjustment: see `deviceMockHeight`'s own
                    // doc comment — the device mock itself shrinks (matching the prototype's own
                    // flex-shrink behaviour) to make room for the taller alert, and that shrink
                    // alone lands the button on the shared anchor. A prior round instead applied
                    // a denied-only negative offset here (`Metrics.deniedAlertRise`) to fake the
                    // same result without the shrink; removed once the shrink made it redundant
                    // (and, at its old non-zero value, actively wrong: double-compensating).
                    .padding(.top, bottomBlockTopAdjustment)
                    .animation(TitheAnimation.motion(.easeOut(duration: Metrics.stepDuration),
                                                     reduceMotion: reduceMotion),
                               value: state.deniedLine)
            }
            .padding(.top, Metrics.contentTop)
            .padding(.bottom, Metrics.contentBottom)
            .padding(.horizontal, Metrics.gutter)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea() // same TitheGroundScreen safe-area fix (Phase 2 batch 2) applied by hand — bespoke screen, no shared VStack to inherit it from.

            chrome
        }
        // `homeIndicator` renders as an `.overlay` rather than a plain ZStack sibling
        // (found this task's own capture loop): with it as a sibling, and
        // `notificationsBottomBlockDrop` at its first-measured 5.5, it silently failed to
        // composite AT ALL on `permissionsNotifications` specifically (confirmed with a
        // solid opaque debug fill — zero pixels of it anywhere in the capture, reproduced
        // across a cold simulator reboot, so not a stale-GPU-cache flake; bisection on
        // `notificationsBottomBlockDrop` alone found the defect at 5.5 and its absence at
        // every value 0-5.0, without a confirmed root cause). `notificationsBottomBlockDrop`
        // is held at 5.0 for that reason (see its own doc comment) and `.overlay` is kept
        // as the more robust of the two idioms — SwiftUI guarantees its content composites
        // above everything, where a ZStack sibling is something the layout engine reasons
        // about jointly with every other sibling — even though the padding value turned out
        // to be the actual lever.
        .overlay(alignment: .bottom) { homeIndicator }
        .preferredColorScheme(.dark)
        // M-1 (whole-branch review, 2026-09-07). This was unguarded AND 440ms,
        // outside CLAUDE.md's own 140-420ms ceiling. Both corrected: wrapped
        // in `TitheAnimation.motion(_:reduceMotion:)` and brought to the
        // ceiling itself.
        .animation(TitheAnimation.motion(.easeOut(duration: Metrics.stepDuration),
                                         reduceMotion: reduceMotion),
                   value: step)
    }

    // MARK: - Chrome (back / Later — no spine progress bar on this screen)

    private var chrome: some View {
        ZStack {
            if showsBack {
                Button(action: backAction) {
                    // H-2 residual (polish round, 2026-09-07). This screen's own
                    // markup draws the Lucide `arrow-left`, not a chevron:
                    // `Tithe Permissions.dc.html:38` is
                    // `<svg width="20" height="20" viewBox="0 0 24 24" ...
                    //   stroke-width="1.7" ...><path d="M19 12H5M11 18l-6-6 6-6"/></svg>`
                    // inside the `left:16px;top:64px;width:48px;height:48px`
                    // button at `:37` — the same shape `TitheBackGlyph` already
                    // ports for the two shared chromes. Read at the source, not
                    // ported blind: the other six surviving `chevron.left` back
                    // controls in the redesign tree ARE chevrons in their own
                    // markup and are left alone (see `BackGlyphPinTests`'
                    // `chevronAllowList`, which cites each one).
                    TitheBackGlyph(size: Metrics.backGlyphSize, ink: TitheColors.statementInk)
                        .frame(width: Metrics.tapTarget, height: Metrics.tapTarget)
                }
                .padding(.leading, Metrics.chromeInset)
                .padding(.top, Metrics.chromeTop)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .accessibilityLabel("Back")
            }
            if showsLater {
                Button(action: secondaryAction) {
                    HStack(spacing: 7) {
                        Text(Copy.later)
                        // Glyph-metrics round, 2026-09-07. This drew SF
                        // `Image(systemName: "arrow.right")` at
                        // `.system(size: 15)`. `Tithe Permissions.dc.html:42`
                        // draws the Lucide `arrow-right` at seventeen:
                        //
                        //   <svg width="17" height="17" viewBox="0 0 24 24"
                        //        fill="none" stroke="currentColor"
                        //        stroke-width="1.7" stroke-linecap="round"
                        //        stroke-linejoin="round">
                        //     <path d="M5 12h14M13 6l6 6-6 6"/></svg>
                        //
                        // `stroke="currentColor"` inside the `:39` button whose
                        // own `color` is `{{ inkMuted }}`, so the glyph takes
                        // the label's ink — passed explicitly here rather than
                        // inherited, so the value is one expression the pin can
                        // read at both sites.
                        TitheForwardGlyph(
                            size: Metrics.laterGlyphSize,
                            strokeWidthInViewBox: Metrics.laterGlyphStrokeWidth,
                            ink: TitheColors.statementInk.opacity(TitheOpacity.faint)
                        )
                    }
                    .font(TitheTypography.bodyMedium)
                    .foregroundStyle(TitheColors.statementInk.opacity(TitheOpacity.faint))
                    .titheLineBox(.bodyMedium)
                    .frame(height: Metrics.tapTarget)
                    .padding(.horizontal, 12)
                }
                .padding(.trailing, Metrics.chromeInset)
                .padding(.top, Metrics.chromeTop)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .accessibilityLabel(Copy.later)
            }
        }
        .ignoresSafeArea()
    }

    /// `Tithe Permissions.dc.html:136` — `position:absolute;left:131px;bottom:9px;
    /// width:140px;height:5px;border-radius:3px;background:{{ homeInk }}`, a DECORATIVE
    /// bar the prototype itself draws on every step (outside every `sc-if`, so it is not
    /// step-conditional) — not the simulator's own real home indicator, which the OS
    /// draws separately. Missing from every one of this screen's five captures before
    /// this task (plan 1b continuation): a fixed, uniform ~0.17%-of-frame contributor to
    /// every node's diff, `permissions`/`permissionsDone` were already passing without
    /// it and `permissionsHealth`/`permissionsNotifications` were not, so it is added
    /// here rather than left unreported.
    private var homeIndicator: some View {
        Capsule()
            .fill(TitheColors.creamInk.opacity(0.35)) // THEME.espresso.homeInk, rgba(245,241,234,0.35)
            .frame(width: 140, height: 5)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, 9)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .ignoresSafeArea()
    }

    // MARK: - Head

    private var head: some View {
        VStack(spacing: Metrics.headGap) {
            Text(stepCopy.headline)
                .font(TitheTypography.headlineBold)
                .tracking(TitheTypography.RedesignTracking.headlineBold)
                .multilineTextAlignment(.center)
                .frame(maxWidth: headlineMaxWidth)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.headlineBold)
                .fixedSize(horizontal: false, vertical: true)
            Text(stepCopy.sub)
                .font(TitheTypography.bodyMedium)
                .multilineTextAlignment(.center)
                .frame(maxWidth: Metrics.subMaxWidth)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                .titheLineBox(.bodyMedium)
        }
        .frame(maxWidth: .infinity)
    }

    /// GROUND DIVERGENCE (found and corrected, plan 1b continuation, this task's own
    /// mock-content rebuild). `Tithe Permissions.dc.html:52`'s outer device div carries
    /// ONLY `border:1px solid rgba(245,241,234,0.30)` — no `background`. A prior round
    /// filled it with `Metrics.deviceBg` (`#181110`) unconditionally, which happened to
    /// be invisible on the `screenTime` step only because `screenTimeMockContent`'s own
    /// wordmark cover (`:71`, `background:rgba(20,14,12,0.93)`, inset:0) paints over the
    /// entire box anyway — masking the bug on the one node this screen had actually been
    /// captured against before this task. For `notifications`/`health`, nothing covers
    /// the box, so the reference shows the SCREEN's own ground colour through the
    /// border ring, not a darker fill — the wrong fill was a solid 204×330pt colour
    /// error, the largest single contributor to both nodes' pre-fix diff. Removed, not
    /// just its wrong value swapped, per 07-DECISIONS §1 (ground truth wins).
    ///
    /// GROUND DIVERGENCE, found this task's own capture loop (plan 1b continuation): see
    /// `deviceMockHeight`'s own doc comment — this frame's height now varies (330 normally,
    /// 272 for the denied case) rather than a constant, matching the prototype's own
    /// flex-shrink behaviour.
    private var deviceMock: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 36)
                .strokeBorder(TitheColors.creamInk.opacity(TitheOpacity.hairlineStrong), lineWidth: 1)

            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(TitheColors.creamInk.opacity(TitheOpacity.hairlineStrong), lineWidth: 1)
                .frame(width: 58, height: 16)
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.top, 13)

            switch step {
            case .screenTime: screenTimeMockContent
            case .notifications: notificationsMockContent
            case .health: healthMockContent
            case .done: EmptyView()
            }
        }
        .frame(width: Metrics.deviceWidth, height: deviceMockHeight)
        .clipShape(RoundedRectangle(cornerRadius: 36))
    }

    private var screenTimeMockContent: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 11) {
                HStack(spacing: 9) {
                    Circle().fill(TitheColors.flowCream).frame(width: 26, height: 26)
                    VStack(alignment: .leading, spacing: 5) {
                        Capsule().fill(TitheColors.flowCream).frame(width: 74, height: 8)
                        Capsule().fill(TitheColors.flowCream).frame(width: 48, height: 7)
                    }
                }
                RoundedRectangle(cornerRadius: 12).fill(TitheColors.flowCream).frame(height: 132)
                VStack(spacing: 6) {
                    Capsule().fill(TitheColors.flowCream).frame(height: 8)
                    Capsule().fill(TitheColors.flowCream).frame(width: 120, height: 8)
                }
                RoundedRectangle(cornerRadius: 12).fill(TitheColors.flowCream).frame(height: 92)
            }
            .opacity(0.20)
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.top, 48)

            // BUG FIX (same class as `SignInScreen.wordmark` — see that file's own doc
            // comment): both `Monogram` and `Wordmark` are padded canvases, not tight-cropped
            // glyphs. `Monogram` (the SwiftUI wrapper type, `AppControls.swift:458`) already
            // does this math correctly — using bare `Image("Monogram")` with a naive
            // `scaledToFit` (the mistake originally made here too) undersizes it the same way.
            VStack(spacing: 22) {
                Monogram(color: TitheColors.skye, height: 38)
                TitheWordmark(height: 16.58) // "132×16.58" per Tithe Permissions.dc.html's own inline SVG at this device-mock scale
                    .foregroundStyle(TitheColors.skye)
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(red: 20 / 255, green: 14 / 255, blue: 12 / 255).opacity(0.93))
        }
    }

    /// Rebuilt against the prototype's own markup (plan 1b continuation, ruling Q5),
    /// `Tithe Permissions.dc.html:77-93`, `isNotifications` block — read directly, not
    /// from the summary table, per this file's own COUNSEL-HISTORY discipline. Every
    /// position below is that block's own CSS `left`/`top`, unchanged:
    /// bloom `left:0;top:0;right:0;height:220px`, date `top:50px`, time `top:68px`,
    /// notification card `left:13px;top:150px;width:176px;padding:11px`. The prior
    /// round's VStack top-down flow (this comment's own predecessor) never carried the
    /// "now" timestamp label and never matched these offsets — this view was never
    /// captured before this task's own router node made it reachable (see the type-level
    /// doc comment's FD-11 citation).
    private var notificationsMockContent: some View {
        ZStack {
            // `radial-gradient(120% 80% at 50% 0%, ...0.20 0%, ...0 72%)`: the CSS ellipse's
            // radii are 120% of box width / 80% of box height (244.8 × 176), decaying to zero
            // alpha at 72% of that — ~127pt straight down from the box's top-center, measured
            // against `reference/permissionsNotifications.png`'s own bloom-to-background
            // handoff (visible diff ends ~127pt below the device top). SwiftUI's `RadialGradient`
            // is circular, not elliptical, so `endRadius` is calibrated to that 127pt decay
            // length rather than converted unit-for-unit from the CSS ellipse.
            RadialGradient(
                colors: [TitheColors.skye.opacity(0.20), TitheColors.skye.opacity(0)],
                center: .top, startRadius: 0, endRadius: 127
            )
            .frame(width: 204, height: 220)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .allowsHitTesting(false)

            Text("Wednesday, 14 August")
                .font(.system(size: 13))
                .foregroundStyle(TitheColors.flowCream.opacity(0.72))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .padding(.top, 50)

            // `Tithe Permissions.dc.html:80`'s own `line-height:0.92` — tighter than this
            // glyph's natural leading, so the reference centers "2:41" within a shorter box
            // than a plain top-anchored SwiftUI `Text` (natural ~1.2× leading) does at the
            // same nominal `top:68px`; the glyph's own ink (matched: 85×36.5pt both sides)
            // ends up ~9pt lower here than in the reference. Measured directly, not derived.
            Text("2:41")
                .font(.system(size: 52, weight: .semibold))
                .tracking(-52 * 0.045) // letter-spacing:-0.045em
                .foregroundStyle(TitheColors.flowCream)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .padding(.top, 59)

            HStack(alignment: .top, spacing: 10) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(TitheColors.espressoDeep)
                    .frame(width: 28, height: 28)
                    .overlay(
                        Monogram(color: TitheColors.skye, height: 10.5) // 17×10.5 per the frame's own notification-icon glyph size
                    )
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        // `Tithe Permissions.dc.html:87`'s own `line-height:1.4` — SF
                        // Pro's default leading at 13pt is closer to 1.2×, so an explicit
                        // `lineSpacing` closes the gap (measured: this card's own text
                        // block rendered ~13.5pt shorter than the reference's, over 5
                        // wrapped lines, before this fix).
                        Text("Evening Wind Down Routine Starting Soon")
                            .font(.system(size: 13, weight: .semibold))
                            .lineSpacing(2.6)
                            .foregroundStyle(TitheColors.espressoDeep)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("now")
                            .font(.system(size: 11))
                            .foregroundStyle(TitheColors.espressoDeep.opacity(0.45))
                    }
                    Text("This is the hour it profits you.")
                        .font(.system(size: 12))
                        .lineSpacing(2.4) // `:90`'s own `line-height:1.4` — see the title's own note above
                        .foregroundStyle(TitheColors.espressoDeep.opacity(0.72))
                }
            }
            .padding(11)
            .frame(width: 176)
            .background(TitheColors.flowCream.opacity(0.9))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.top, 150)
        }
        .frame(width: Metrics.deviceWidth, height: Metrics.deviceHeight)
    }

    /// Rebuilt against the prototype's own markup (plan 1b continuation, ruling Q5),
    /// `Tithe Permissions.dc.html:95-101`, `isHealth` block. The icon is a
    /// `border-radius:18px` rounded square (`RoundedRectangle`, NOT the prior round's
    /// `Circle`) with a `box-shadow`, at `left:66px;top:134px;width:70px;height:70px` —
    /// centered (204 wide minus 70 is 134, half is 67, one point off the source's own
    /// 66). The caption sits at `bottom:34px`, not vertically centered in the frame.
    /// Never captured before this task's own router node made it reachable.
    private var healthMockContent: some View {
        ZStack {
            RadialGradient(
                colors: [TitheColors.skye.opacity(0.42), TitheColors.skye.opacity(0.12), TitheColors.skye.opacity(0)],
                center: .center, startRadius: 0, endRadius: 140
            )
            .frame(width: Metrics.deviceWidth, height: 290)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.top, 40)
            .allowsHitTesting(false)

            RoundedRectangle(cornerRadius: 18)
                .fill(TitheColors.flowCream)
                .frame(width: 70, height: 70)
                .shadow(color: .black.opacity(0.34), radius: 17, x: 0, y: 14)
                .overlay(
                    // `Tithe Permissions.dc.html:98`'s own `<svg width="38" height="38"
                    // viewBox="0 0 24 24">` — the PATH's ink only fills a ~17×13 region of
                    // that 24-unit viewBox (Lucide-style heart glyphs carry generous internal
                    // padding), scaling to a ~25pt visual heart, not 38pt. SF Symbol
                    // `heart.fill` fills closer to 90% of its own point size, so `size: 38`
                    // (matching the SVG's `width`/`height` attributes literally) drew a
                    // visibly larger heart than the reference — measured directly (ref ink
                    // bbox ~24×25.5pt, this glyph at 38 measured ~33.5×36.5pt). 28 is
                    // calibrated to the reference's own measured ink size, not the SVG's
                    // viewport size.
                    Image(systemName: "heart.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(TitheColors.rouge)
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .padding(.top, 134)

            // `Tithe Permissions.dc.html:100`'s own `font-family:'Neue Haas Grotesk Display
            // Pro',...` — NOT the system font. A plain `.system(size: 14)` renders SF Pro,
            // whose line-height differs from the CSS's `line-height:1.4` just enough to
            // shift this two-line caption's own box height (measured: ref block 30pt tall,
            // this glyph's own SF Pro rendering ~25.5pt). `TitheTypography.subtitleSmall` is
            // this design system's 14pt/1.4 Neue Haas Roman token — the same one the
            // footnote and other body copy on this screen already use.
            Text("930 steps recorded.\nThe feed opens at 1,500.")
                .font(TitheTypography.subtitleSmall)
                .multilineTextAlignment(.center)
                .foregroundStyle(TitheColors.flowCream.opacity(0.72))
                .titheLineBox(.subtitleSmall)
                .frame(width: 202)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 34)
        }
        .frame(width: Metrics.deviceWidth, height: Metrics.deviceHeight)
    }

    private var connectedList: some View {
        VStack(spacing: 0) {
            ForEach(state.checklist, id: \.name) { row in
                HStack(spacing: 13) {
                    Image(systemName: row.granted ? "checkmark" : "circle")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(row.granted ? TitheColors.skye : TitheColors.creamInk.opacity(TitheOpacity.faint))
                    Text(row.name)
                        .font(TitheTypography.bodyMedium)
                        .foregroundStyle(TitheColors.creamInk)
                        .opacity(row.granted ? 1 : 0.55)
                        .titheLineBox(.bodyMedium)
                    Spacer()
                    Text(row.state)
                        .font(.system(size: 12, weight: .medium))
                        .tracking(12 * 0.16)
                        .textCase(.uppercase)
                        .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                }
                .frame(height: 58)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(TitheColors.creamInk.opacity(TitheOpacity.hairline)).frame(height: 1)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    // MARK: - Bottom block (footnote/denied alert, primary, secondary)

    private var bottomBlock: some View {
        VStack(spacing: 14) {
            if let deniedLine = state.deniedLine {
                deniedAlert(deniedLine)
            } else if !stepCopy.footnote.isEmpty {
                Text(stepCopy.footnote)
                    .font(TitheTypography.subtitleSmall)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                    .titheLineBox(.subtitleSmall)
                    // D8, 2026-09-16. `titheLineBox` sets a MIN height, not a max, so this
                    // `Text` was the column's only compressible child — and the column is
                    // exactly filled (see `bottomBlockTopAdjustment`'s calibration). The
                    // corrected Health footnote is one line longer than the sentence it
                    // replaced, and the first capture after the correction rendered it
                    // TRUNCATED: "Tithe reads steps, active minutes, calories, and workout…",
                    // i.e. a legal disclosure with its disclosure clipped off, which is worse
                    // than the overclaim it fixed. `fixedSize` makes the text keep its ideal
                    // height and wrap instead; the room it needs comes out of the device mock,
                    // which the prototype makes flex-shrinkable for exactly this reason (see
                    // `deviceMockHeight`). Applies to every step — no other footnote's rendering
                    // changes (verified by capture: `permissions`, `permissionsNotifications`,
                    // `permissionsDone` byte-identical before and after).
                    .fixedSize(horizontal: false, vertical: true)
            }
            primaryButton
            if let secondaryLabel = stepCopy.secondary {
                Button(action: secondaryAction) {
                    Text(secondaryLabel)
                        .font(TitheTypography.bodySmall)
                        .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                        .titheLineBox(.bodySmall)
                        .frame(height: 44)
                        .padding(.horizontal, 18)
                }
                .buttonStyle(.plain)
                .disabled(state.isRequesting)
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// The denied-Screen-Time alert (`Tithe Permissions.dc.html:195`) — replaces the footnote
    /// on step 1 when `state.deniedLine` is set. `alertInk`/`alertBgAlpha` are bespoke to this
    /// screen (see `Metrics`' own doc comments on them); the design system carries no token for
    /// either.
    private func deniedAlert(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 11) {
            Image(systemName: "exclamationmark.circle")
                .font(.system(size: 19, weight: .regular))
                .foregroundStyle(TitheColors.rouge)
                .frame(width: 19, height: 19)
                .padding(.top, 1)
            Text(text)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(Metrics.alertInk)
                .titheLineBox(.bodySmall)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 17)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(TitheColors.rouge.opacity(Metrics.alertBgAlpha)))
        .accessibilityElement(children: .combine)
    }

    /// GROUND DIVERGENCE, twice over (the second correction is this task's own). A prior
    /// round's doc comment here claimed "the last step's CTA inverts to #EDE7D3 fill /
    /// #1E1515 ink" and inverted `.done`'s fill/ink on a `step == .done` ternary — but
    /// `.done` was never captured before that task's own router nodes made it reachable.
    /// Direct pixel sampling of `reference/permissionsDone.png`'s "Set The Terms" button
    /// (`(168, 200, 230)` = `TitheColors.skye` exactly) showed NO inversion there, so the
    /// ternary was removed outright.
    ///
    /// But the underlying claim was about the WRONG step, not false — read directly against
    /// `Tithe Permissions.dc.html:216,270-271`: `const last = i === STEPS.length - 1;` and
    /// `ctaBg: p.ctaBg ?? (last ? t.lastCtaBg : '#A8C8E6')`. `STEPS` (`:141-172`) has exactly
    /// three entries — screentime, notifications, health — so `last` is TRUE on `.health`
    /// (index 2 of `STEPS`), never on `.done` (`done` is a separate branch, `:231-251`, whose
    /// own `ctaBg` literal is always `'#A8C8E6'`). `reference/permissionsHealth.png`'s own
    /// "Connect Apple Health" button samples `(237, 231, 211)` = `#EDE7D3` =
    /// `TitheColors.flowCreamDark` exactly, at `alertInk`'s sibling token `espressoDeep`
    /// (`#1E1515`) for the label ink — the single largest contributor to this node's pre-fix
    /// diff (a full button-area color mismatch, this task's own capture loop). Per
    /// 07-DECISIONS §1, ground truth wins: the inversion is real, just scoped to `.health`.
    private var primaryButton: some View {
        Button(action: primaryAction) {
            Text(stepCopy.cta)
                .font(TitheTypography.ctaLabel)
                .tracking(TitheTypography.RedesignTracking.ctaLabel)
                .foregroundStyle(step == .health ? TitheColors.espressoDeep : TitheColors.inkLightMode)
                .titheLineBox(.ctaLabel)
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(step == .health ? TitheColors.flowCreamDark : TitheColors.skye)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(state.isRequesting)
        .opacity(state.isRequesting ? TitheOpacity.soft : 1)
    }

    // MARK: - Per-step copy — see the type-level COUNSEL-HISTORY note above.
    private struct StepCopy {
        let headline: String
        let sub: String
        let cta: String
        let secondary: String?
        let footnote: String
    }

    private var stepCopy: StepCopy {
        switch step {
        // Fix plan A, Task 1 (A1). `secondary` is `state.secondaryLabel` on every step now —
        // one predicate, shared with the flow model, rather than four literals here that step 1
        // could never join. Steps 2, 3 and Done resolve to exactly what they resolved to before.
        case .screenTime: return .init(
            headline: Copy.step1Headline, sub: Copy.step1Sub, cta: Copy.step1CTA,
            secondary: state.secondaryLabel, footnote: Copy.step1Footnote
        )
        case .notifications: return .init(
            headline: Copy.step2Headline, sub: Copy.step2Sub, cta: Copy.step2CTA,
            secondary: state.secondaryLabel, footnote: Copy.step2Footnote
        )
        case .health: return .init(
            headline: Copy.step3Headline, sub: Copy.step3Sub, cta: Copy.step3CTA,
            secondary: state.secondaryLabel, footnote: Copy.step3Footnote
        )
        case .done: return .init(
            headline: Copy.doneHeadline, sub: Copy.doneSub, cta: Copy.doneCTA,
            secondary: state.secondaryLabel, footnote: Copy.doneFootnote
        )
        }
    }

    enum Copy {
        // Step 1 — Screen Time (non-skippable; declining lands on gateScreenTime per the row).
        static let step1Headline = "Tithe shields through Screen Time."
        static let step1Sub = "It closes only the apps you choose, for the time you set."
        static let step1CTA = "Connect Screen Time"
        static let step1Footnote = "Your information is confidential and protected by Apple. All of your information will stay on your iPhone."

        // Step 2 — Notifications. GROUND TRUTH reproduces the D6-superseded STEPS-fallback
        // register (see the type-level COUNSEL-HISTORY note).
        static let step2Headline = "The shield arrives when you reach for the feed."
        static let step2Sub = "That is all Tithe will ever send you."
        static let step2CTA = "Turn on notifications"
        static let step2Secondary = "Not now"
        static let step2Footnote = "No reminders. No encouragement. No streaks."

        // Step 3 — Health. The footnote DIVERGES from ground truth deliberately (D8, applied
        // 2026-09-16 — see the type-level COUNSEL-HISTORY note): the prototype's sentence is a
        // false disclosure, and this one names all four types `HealthKitService.readTypes`
        // requests. Tied to that set by `OnboardingFinalScreensPinTests
        // .testHealthFootnoteNamesEveryTypeTheServiceRequests`, which reads the service's own
        // declaration — a fifth type there turns this string red rather than silently false.
        static let step3Headline = "Earn the unlock through movement."
        static let step3Sub = "Only needed if you send your time to Fitness."
        static let step3CTA = "Connect Apple Health"
        static let step3Secondary = "Not now"
        static let step3Footnote = "Tithe reads steps, active minutes, calories, and workouts. Only what verifies your goal. Nothing else."
        /// P-119 (step 3, FINAL): S1h's headline.
        static let sessionHealthHeadline = "Fitness reads from Apple Health."
        /// P-120 (step 3, FINAL): S1h's sub.
        static let sessionHealthSub = "Only needed when your time goes to Fitness. Future and Philanthropy work without it."

        // Done
        static let doneHeadline = "That's all"
        static let doneSub = "Set the terms. Start reclaiming."
        static let doneCTA = "Set The Terms"
        static let doneFootnote = "You can change any of this later in your profile."

        static let later = "Later"

        // Checklist row states (plan 1b) — replace the deleted `ConnectedRow`/`connected`
        // literals; Task 3's model reads these directly rather than duplicating the strings.
        static let stateOn = "On"
        static let stateShieldOnly = "Shield only"
    }

    private enum Metrics {
        /// GROUND DIVERGENCE (reported, not resolved): `.planning/SPEC-DELTA-REGISTER-2026-08-11.md`
        /// §D11 rules "Permissions espresso ground `#2B1F14` -> `#1E1515`" (an R8-spirit token
        /// recolor). But `Tithe Permissions.dc.html`'s import call site
        /// (`Tithe Prototype.dc.html:42`, `mode="espresso"`, no `groundColor` override) renders
        /// `THEME.espresso.ground`'s own literal default, `#2B1F14` — and `reference/
        /// permissions.png` (looked at before writing this file) visibly shows that warm brown
        /// tone, not the cooler near-black `TitheColors.ground` (`#1E1515`) `appSelection`'s own
        /// reference shows. The D11 recolor was evidently never reconciled into this M-handoff
        /// drop's prototype source. Per 07-DECISIONS §1 (ground truth wins; divergences are
        /// reported, never silently resolved in Swift), this screen renders the LITERAL
        /// `#2B1F14` the reference actually shows — not the D11-ruled token — so the pixel-diff
        /// gate measures something meaningful. Flagged prominently in the phase report for
        /// prototype-source reconciliation; do not "fix" this to `TitheColors.ground` without
        /// re-confirming D11 against a re-generated reference first.
        /// M-2 (whole-branch review, 2026-09-07). This was
        /// `Color(hex: "2B1F14")` — the one `Color(hex:)` left in a screen
        /// file, against CLAUDE.md's absolute rule. The DIVERGENCE above still
        /// stands word for word: this screen renders the warm brown the
        /// reference shows, NOT the D11-ruled `TitheColors.ground`. It simply
        /// does not need a literal to do it — `TitheColors.inkLightMode` is
        /// `Color(hex: "2B1F14")` at `TitheDesignSystem.swift:523`, the same
        /// value, so the token expresses the divergence exactly and the
        /// rendering is unchanged (verified: 0 differing pixels on
        /// `permissions`).
        static let groundColor = TitheColors.inkLightMode
        /// The step cross-fade. 420ms is CLAUDE.md's own ceiling; this stood
        /// at 440 (M-1).
        static let stepDuration: Double = 0.42
        static let contentTop: CGFloat = 142 // "centered-decision" content top
        static let contentBottom: CGFloat = 40
        static let gutter: CGFloat = 34
        static let gap: CGFloat = 30
        static let headGap: CGFloat = 12
        static let headlineMaxWidth: CGFloat = 320
        /// See `headlineMaxWidth` (the computed property) doc comment — a per-step
        /// override so `permissionsNotifications`' headline breaks before "for"
        /// ("when you reach" / "for the feed.") instead of running on to "when you
        /// reach for". Calibrated against the reference capture, this task's own loop.
        static let notificationsHeadlineMaxWidth: CGFloat = 260
        /// Iteration 4 (plan 1b, 2026-09-09, this task's own G13 fixedSize loop). Was 202 —
        /// "matches the device's own 202pt inner width", a stale claim, then briefly 334 (the
        /// column's full content width) — also wrong, the other direction: at 334 every sub fit
        /// on one line, including `permissionsHealth`'s ("Only needed if you send your time to
        /// Fitness."), whose reference wraps to two. `Tithe Permissions.dc.html:48`'s own CSS
        /// is `max-width: 28ch` (a WIDTH bound in "0"-glyph units, not a 28-character literal
        /// cap — `permissionsNotifications`' 38-character sub fits one line at 243.5pt because
        /// most of its glyphs are narrower than "0"), which SwiftUI has no `ch`-unit equivalent
        /// for — this is a pixel value calibrated against four measured wrap points, not a unit
        /// conversion: `permissions` (step 1) line 1 wraps at 275.5pt (must still fit under this
        /// width), `permissionsNotifications`' whole 243.5pt sub must still fit on one line,
        /// `permissionsHealth` line 1 must NOT extend to include its next word (~292pt), and
        /// `permissionsDone`'s 220.5pt one-liner must fit. 280 sits inside all four bounds;
        /// captures at this value match every one of the four references' own wrap points.
        static let subMaxWidth: CGFloat = 280
        static let deviceWidth: CGFloat = 204
        static let deviceHeight: CGFloat = 330
        /// See `deviceMockHeight`'s own doc comment — the shrunk height the prototype's
        /// flex-shrinkable device mock renders at when the denied alert (98pt) needs more
        /// room than the plain footnote (~31pt) leaves inside the 692pt content column.
        /// Measured directly on `reference/permissionsDenied.png`: border top row 610, border
        /// bottom row 1154, height 544px = 272pt.
        static let deniedDeviceMockHeight: CGFloat = 272
        /// `.done`'s `connectedList` slot — see the body's own doc comment on this constant's
        /// call site. `deviceHeight` (330) plus the 82.7pt the second calibration capture
        /// measured short of `reference/permissionsDone.png`'s button position (637 vs the
        /// reference's 720).
        static let connectedListSlotHeight: CGFloat = 412.7
        /// See `bottomBlockTopAdjustment`'s doc comment. Measured directly: the primary
        /// button's own fill colour lands at ref-top 718pt on every step that shares this
        /// anchor, but plain top-down flow put `permissionsHealth`'s button at 698pt — 20pt
        /// short, since this step's own headline+sub renders 20pt shorter than the others'.
        static let healthBottomBlockDrop: CGFloat = 20
        /// Same shared-anchor reasoning as `healthBottomBlockDrop`, smaller magnitude:
        /// `permissionsNotifications`' own headline+sub renders ~5.5pt shorter than the
        /// steps that already land on the 718pt anchor unaided — measured directly
        /// (button top 712.5pt vs the reference's 718pt). Held at 5.0 rather than 5.5:
        /// this task's own capture loop found `homeIndicator` did not composite AT ALL
        /// on `permissionsNotifications` specifically at 5.5 (confirmed with a solid
        /// debug fill — zero pixels of it anywhere in the capture, reproduced across a
        /// cold simulator reboot) but composited correctly at every value from 0 up to
        /// and including 5.0, isolated by bisection to this exact padding value on this
        /// exact step. No underlying SwiftUI/Metal compositing theory was confirmed —
        /// reported here rather than silently avoided — but 5.0 sits well within this
        /// constant's own measurement tolerance (the source delta was ~5.5pt) and reads
        /// correctly at both ends, so it is the value kept.
        static let notificationsBottomBlockDrop: CGFloat = 5.0
        static let grainOpacity: Double = 0.16 // THEME.espresso.grainOpacity (bespoke — see GrainLayer.blendMode doc comment)
        static let grainTileSize: CGFloat = 160
        static let tapTarget: CGFloat = 48
        /// `Tithe Permissions.dc.html:38`'s own `width="20" height="20"`.
        static let backGlyphSize: CGFloat = 20
        /// `Tithe Permissions.dc.html:42` — `width="17" height="17"`,
        /// `stroke-width="1.7"`, on the "Later" affordance's forward glyph.
        static let laterGlyphSize: CGFloat = 17
        static let laterGlyphStrokeWidth: CGFloat = 1.7
        static let chromeInset: CGFloat = 16
        static let chromeTop: CGFloat = 64
        static let entryRise: CGFloat = 10
        /// Denied alert (plan 1b). `Tithe Permissions.dc.html:195` — the step-1 denied state's
        /// `alertInk` (THEME.espresso), `#F0B4B4`, the same value the shipped
        /// `PermissionsTheme.espresso.alertInk` carries. Bespoke to this screen; the design
        /// system has no token for it.
        static let alertInk = Color(red: 240 / 255, green: 180 / 255, blue: 180 / 255) // #F0B4B4
        /// `Tithe Permissions.dc.html:195` — `rgba(211,41,41,0.18)`, the denied alert's
        /// background tint over `TitheColors.rouge`. Bespoke to this screen.
        static let alertBgAlpha: Double = 0.18
    }
}

#Preview("permissions, screen time") {
    PermissionsScreen()
}

#Preview("permissions, denied") {
    PermissionsScreen(state: .init(deniedLine: "Nothing is shielded without it. Open Settings, then Screen Time, and turn on access for Tithe."))
}
