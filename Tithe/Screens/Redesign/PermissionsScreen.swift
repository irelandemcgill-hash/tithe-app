import SwiftUI

// MARK: - PermissionsStep / PermissionsChecklistRow / PermissionsScreenState

/// Plan 1b (2026-09-09). The four steps this screen walks. Top-level (not nested on
/// `PermissionsScreen`) so `PermissionsScreenState` can hold one without a forward reference —
/// `PermissionsScreen.Step` is kept below as a source-compat alias for the two call sites that
/// still spell it that way (`RedesignPermissionsBridge.swift`, `OnboardingFinalScreensPinTests.swift`);
/// Task 3 retires the alias when it rewires the bridge.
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
    var checklist: [PermissionsChecklistRow] = []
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
// CURRENT ground truth reproduces without incorporating:
//   - D6/D15: the founder RULED the Notifications step ships the "reminders" philosophy
//     register (props-default copy, later trimmed by D15), SUPERSEDING the STEPS-fallback
//     "no reminders, no streaks" register for this surface. `Tithe Permissions.dc.html`'s own
//     import call site carries NO `step2Headline`/`step2Sub`/`step2Footnote` props, so the
//     STEPS fallback — the register D6 ruled AGAINST — is what this node's ground truth
//     actually renders today. Either the D6/D15 ruling did not make it into this handoff drop,
//     or the drop is stale on this node; either way this is a genuine reconciliation gap, not
//     resolved in this Swift file (07-DECISIONS §1: divergences are reported, never
//     self-resolved here).
//   - D8: the founder RULED the Health footnote's "Tithe reads step count and active minutes.
//     Nothing else." is a legal-adjacent OVERCLAIM (the app also reads calories and workouts,
//     `fitnessPrimaryType` benchmarks) and must ship code-true: "Tithe reads steps, active
//     minutes, calories, and workouts — only what verifies your goal. Nothing else." This
//     node's ground truth STILL renders the original overclaimed sentence verbatim — the D8
//     fix did not make it into this drop either.
// Per the redesign rule ("copy is locked" — 07-DECISIONS §1, ground truth wins, corrections
// happen in the prototype source, never silently in Swift) `Copy.step2*`/`Copy.step3Footnote`
// below render the CURRENT ground-truth strings byte-verbatim, reproducing both known issues.
// This is flagged here at the top of the file, in the phase report, and is the batch's single
// most important finding — do not let a future edit "fix" this string locally without
// re-reconciling the prototype source and re-ruling D6/D8 first.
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

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Source-compat alias — see the type-level doc comment above. Task 3 removes this once
    /// `RedesignPermissionsBridge.swift` and `OnboardingFinalScreensPinTests.swift` are moved
    /// onto `PermissionsStep` directly.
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

    var body: some View {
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
                    // Landmark measurement (plan 1b, this task's own capture loop) — "the
                    // alert-to-pill gap on permissionsDenied". `reference/permissions.png`'s
                    // footnote starts at 670pt; `reference/permissionsDenied.png`'s denied
                    // alert — same head, same deviceMock, replacing that footnote — starts at
                    // 608pt, 62pt EARLIER, even though the alert itself is taller (98pt vs the
                    // footnote's ~31pt of ink) — both land the primary button at the same
                    // 720-777.5pt anchor regardless. The prototype pulls the alert closer to
                    // the device mock specifically to hold that shared anchor; a plain top-down
                    // flow (correct for every other step, per the STRUCTURE note above) put the
                    // button ~56pt low here. Negative top padding, denied-only, measured
                    // against the reference rather than derived.
                    .padding(.top, state.deniedLine != nil ? -Metrics.deniedAlertRise : 0)
            }
            .padding(.top, Metrics.contentTop)
            .padding(.bottom, Metrics.contentBottom)
            .padding(.horizontal, Metrics.gutter)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea() // same TitheGroundScreen safe-area fix (Phase 2 batch 2) applied by hand — bespoke screen, no shared VStack to inherit it from.

            chrome
        }
        .preferredColorScheme(.dark)
        // M-1 (whole-branch review, 2026-09-07): was unguarded AND 440ms,
        // outside CLAUDE.md's own 140-420ms ceiling. Both corrected: wrapped
        // in `TitheAnimation.motion(_:reduceMotion:)` and brought to the
        // ceiling itself.
        .animation(TitheAnimation.motion(.easeOut(duration: Metrics.stepDuration),
                                         reduceMotion: reduceMotion),
                   value: step)
        .animation(TitheAnimation.motion(.easeOut(duration: Metrics.stepDuration),
                                         reduceMotion: reduceMotion),
                   value: state.deniedLine)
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

    // MARK: - Head

    private var head: some View {
        VStack(spacing: Metrics.headGap) {
            Text(stepCopy.headline)
                .font(TitheTypography.headlineBold)
                .tracking(TitheTypography.RedesignTracking.headlineBold)
                .multilineTextAlignment(.center)
                .frame(maxWidth: Metrics.headlineMaxWidth)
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

    private var deviceMock: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 36)
                .strokeBorder(TitheColors.creamInk.opacity(TitheOpacity.hairlineStrong), lineWidth: 1)
                .background(RoundedRectangle(cornerRadius: 36).fill(Metrics.deviceBg))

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
        .frame(width: Metrics.deviceWidth, height: Metrics.deviceHeight)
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

    private var notificationsMockContent: some View {
        VStack(spacing: 10) {
            Text("Wednesday, 14 August")
                .font(.system(size: 13))
                .foregroundStyle(TitheColors.flowCream.opacity(0.72))
            Text("2:41")
                .font(.system(size: 52, weight: .semibold))
                .foregroundStyle(TitheColors.flowCream)
            HStack(alignment: .top, spacing: 10) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(TitheColors.espressoDeep)
                    .frame(width: 28, height: 28)
                    .overlay(
                        Monogram(color: TitheColors.skye, height: 10.5) // 17×10.5 per the frame's own notification-icon glyph size
                    )
                VStack(alignment: .leading, spacing: 2) {
                    Text("Evening Wind Down Routine Starting Soon")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(TitheColors.espressoDeep)
                    Text("This is the hour it profits you.")
                        .font(.system(size: 12))
                        .foregroundStyle(TitheColors.espressoDeep.opacity(0.72))
                }
            }
            .padding(11)
            .background(TitheColors.flowCream.opacity(0.9))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 13)
        }
        .padding(.top, 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var healthMockContent: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle().fill(TitheColors.flowCream).frame(width: 70, height: 70)
                Image(systemName: "heart.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(TitheColors.rouge)
            }
            Spacer().frame(height: 24)
            Text("930 steps recorded.\nThe feed opens at 1,500.")
                .font(TitheTypography.subtitleSmall)
                .multilineTextAlignment(.center)
                .foregroundStyle(TitheColors.flowCream.opacity(0.72))
                .titheLineBox(.subtitleSmall)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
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

    /// GROUND DIVERGENCE (found and corrected this task, capture-verified). A prior round's
    /// doc comment here claimed "the last step's CTA inverts to #EDE7D3 fill / #1E1515 ink on
    /// the espresso theme" and inverted `.done`'s fill/ink on a `step == .done` ternary — but
    /// `.done` was never actually captured or diffed before this task's own router nodes made
    /// it reachable. Direct pixel sampling of `reference/permissionsDone.png`'s own "Set The
    /// Terms" button (`(168, 200, 230)` at its fill, `#A8C8E6` = `TitheColors.skye` exactly)
    /// shows NO inversion: every one of the four permission states — including Done — uses the
    /// same `skye` fill / `inkLightMode` ink pair. The claimed inversion contributed a solid,
    /// full-button-area diff band (11.09% -> 7.12% once the button's own POSITION was fixed
    /// separately, still failing on fill color alone before this correction). Per 07-DECISIONS
    /// §1, ground truth (the reference pixel) wins; the ternary is removed, not just its wrong
    /// branch value.
    private var primaryButton: some View {
        Button(action: primaryAction) {
            Text(stepCopy.cta)
                .font(TitheTypography.ctaLabel)
                .tracking(TitheTypography.RedesignTracking.ctaLabel)
                .foregroundStyle(TitheColors.inkLightMode)
                .titheLineBox(.ctaLabel)
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(TitheColors.skye)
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
        case .screenTime: return .init(
            headline: Copy.step1Headline, sub: Copy.step1Sub, cta: Copy.step1CTA,
            secondary: nil, footnote: Copy.step1Footnote
        )
        case .notifications: return .init(
            headline: Copy.step2Headline, sub: Copy.step2Sub, cta: Copy.step2CTA,
            secondary: Copy.step2Secondary, footnote: Copy.step2Footnote
        )
        case .health: return .init(
            headline: Copy.step3Headline, sub: Copy.step3Sub, cta: Copy.step3CTA,
            secondary: Copy.step3Secondary, footnote: Copy.step3Footnote
        )
        case .done: return .init(
            headline: Copy.doneHeadline, sub: Copy.doneSub, cta: Copy.doneCTA,
            secondary: nil, footnote: Copy.doneFootnote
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

        // Step 3 — Health. GROUND TRUTH reproduces the D8 overclaim verbatim (see the
        // type-level COUNSEL-HISTORY note) — "Nothing else" is false against the shipped app's
        // own entitlements (calories, workouts also read).
        static let step3Headline = "Earn the unlock through movement."
        static let step3Sub = "Only needed if you send your time to Fitness."
        static let step3CTA = "Connect Apple Health"
        static let step3Secondary = "Not now"
        static let step3Footnote = "Tithe reads step count and active minutes. Nothing else."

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

    enum Metrics {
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
        /// `.done`'s `connectedList` slot — see the body's own doc comment on this constant's
        /// call site. `deviceHeight` (330) plus the 82.7pt the second calibration capture
        /// measured short of `reference/permissionsDone.png`'s button position (637 vs the
        /// reference's 720).
        static let connectedListSlotHeight: CGFloat = 412.7
        /// The denied alert's own compensating rise — see `body`'s doc comment on the
        /// `bottomBlock` call site. Measured: `reference/permissions.png`'s footnote top
        /// (670pt) minus `reference/permissionsDenied.png`'s alert top (608pt) = 62pt; the
        /// first denied capture (plain top-down flow, no compensation) put the alert 56.3pt
        /// low against that 608pt target, which is the value applied.
        static let deniedAlertRise: CGFloat = 56.3
        static let deviceBg = Color(red: 24 / 255, green: 17 / 255, blue: 16 / 255) // deviceBg (espresso theme) #181110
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
