import SwiftUI
import UserNotifications

// MARK: - PermissionsSequenceView (flow board "Tithe Permissions", espresso instance)
//
// The onboarding permissions sequence: Screen Time, then Notifications, then
// Health (only when the redirect is Fitness), then the connected checklist.
// Comp: "Tithe Permissions.dc.html" on the founder's flow board (2026-08-12
// intake); the board's 04 cell imports it with no overrides, so the comp's own
// props defaults are the shipped values (the same authority D6 leaned on).
//
// WHAT THIS REPLACES — the surface only; every underlying permission flow is
// unchanged:
//
//   - Screen7_FamilyControlsPriming (+ its 07b denied recovery) → step 1.
//     Same FocusAuthorizationService.requestAuthorization(), same failure
//     buckets, same CopyBank.ScreenTimeFailure copy source for the denied
//     line. The re-authorization gate (ReAuthorizationModalView) and the
//     session-setup alert are untouched.
//   - Screen12_NotificationsPriming → step 2. Same
//     NotificationService.shared.requestAuthorization().
//   - Screen10_HealthKitPriming → step 3. Same probe-based
//     HealthKitService.requestAuthorization(); a denial is what the PROBE
//     reports, never a guess (audit P0-4 unchanged).
//
// Both orphaned screens are skipped via routing (OnboardingState) with
// defensive advances in the container — the `.intent` / `.kycCollection`
// house pattern; file removal deferred to ios-clean.
//
// B10 (founder-open) + C1 (2026-08-13 review): the old surface carried THREE
// exits on this ask — Back and "Not now" on the priming, "Continue without
// blocking" on 07b — and the comp's step 1 shipped with none, which was an
// unrecoverable lockout for members whose grant can NEVER succeed
// (`.restricted` supervised/MDM devices, `.accountOrNetwork`); the
// simulator's auto-grant hid it from the gate. The C1 minimum: the happy
// path stays chrome-free exactly as the comp draws it, and ONE escape
// returns conditionally — a quiet Not now in the secondary slot, revealed
// only once a denial is recorded (`escapeLabel(for:recordedFailure:)`),
// which is the moment 07b used to appear. This does not pre-empt B10: no
// skip exists on step 1 before a failure, and the founder still owns whether
// a standing "continue without blocking" affordance returns.
//
// R8 recolors, each documented at its palette site below: paper ink family
// #2B1F14 → #1E1515 (ruled); espresso ground #2B1F14 → #1E1515 (ruled);
// deviceBg #181110 and the shield scrim rgba(20,14,12,·) → R8-SPIRIT
// judgments (imagery-lane precedent), alphas preserved.
//
// The espresso instance ships (flow board); the paper table is built anyway
// as `PermissionsTheme.paper`, per the comp's own THEME table.
//
// KICKERS — D18 RULED (founder, 2026-08-13): DROPPED. The comp's markup
// renders no kicker element and the ruling confirms it: no eyebrow on any of
// the four states; the headline stands alone. The kicker STRINGS stay in
// CopyBank marked `// D18: not rendered` (they are part of the D6-enumerated
// register record); re-rendering is one Text per state if D18 ever reverses.

// MARK: - PermissionsSequence (the pure model)

/// The sequence's decisions as pure functions, extracted so the rulings are
/// testable away from the view: which steps a member is asked (Health only
/// when the redirect includes Fitness), in what order (Screen Time first —
/// the one requirement), which chrome shows where (Back and Later hidden on
/// step 1), what a denial says (ONE copy source per step), and what the done
/// checklist reports (grant facts, never mock values).
enum PermissionsSequence {

    enum Step: Equatable {
        case screenTime
        case notifications
        case health
    }

    /// The steps this member is asked, in ruling order. Screen Time is always
    /// first (it is the one requirement); Health appears ONLY when the
    /// member's redirect is Fitness (`selectedMethod == .wellbeing`), per the
    /// flow board ("Health only if you redirect to Fitness") and the comp's
    /// own step-3 sub ("Only needed if you send your time to Fitness").
    static func steps(includesFitness: Bool) -> [Step] {
        var sequence: [Step] = [.screenTime, .notifications]
        if includesFitness {
            sequence.append(.health)
        }
        return sequence
    }

    /// Back is hidden on the first step (comp: `backOpacity: i == 0 ? 0 : 0.55`).
    static func showsBack(atIndex index: Int) -> Bool {
        index > 0
    }

    /// Later is hidden on the first step — Screen Time is mandatory; there is
    /// no skipping the one requirement (comp: `laterOpacity: i == 0 ? 0 : 1`).
    static func showsLater(atIndex index: Int) -> Bool {
        index > 0
    }

    /// What was denied — the Screen Time case CARRIES its failure bucket, so
    /// the other call sites never pass a dummy bucket (2026-08-13 review, M3).
    enum Denial: Equatable {
        case screenTime(FocusAuthorizationFailure)
        case notifications
        case health
    }

    /// The denied line each denial shows, from ONE copy source per step:
    ///
    ///   - Screen Time reuses `CopyBank.ScreenTimeFailure.line(for:)` — the
    ///     same bucketed constants the 07b recovery, the re-auth gate, and
    ///     the session-setup alert read, so the four surfaces cannot drift.
    ///     The comp's own single denied line is superseded (it duplicates
    ///     this meaning and says "hold", retired per B2).
    ///   - Notifications and Health read `CopyBank.Permissions` (see the
    ///     bank's section note for the D6 redraft rationale).
    static func deniedLine(for denial: Denial) -> String {
        switch denial {
        case .screenTime(let failure):
            return CopyBank.ScreenTimeFailure.line(for: failure)
        case .notifications:
            return CopyBank.Permissions.Notifications.denied
        case .health:
            return CopyBank.Permissions.Health.denied
        }
    }

    /// The secondary escape a step offers, if any (C1, 2026-08-13 review).
    /// Steps 2 and 3 always carry their Not now. Step 1 carries one ONLY
    /// once a denial has been recorded: before that, Screen Time is the one
    /// requirement and shows no skip anywhere (comp + B10); after a recorded
    /// failure, a member whose grant can never succeed (`.restricted`,
    /// `.accountOrNetwork`) must still have a way forward — the moment 07b's
    /// recovery affordances used to appear.
    static func escapeLabel(
        for step: Step,
        recordedFailure: FocusAuthorizationFailure?
    ) -> String? {
        if let notNow = copy(for: step).notNow { return notNow }
        if step == .screenTime, recordedFailure != nil {
            return CopyBank.Permissions.ScreenTime.deniedNotNow
        }
        return nil
    }

    // MARK: Entry state (back-navigation into the sequence)

    struct EntryState: Equatable {
        let stepIndex: Int
        let isDone: Bool
    }

    /// Where the sequence opens (I3, 2026-08-13 review). A forward entry
    /// starts at step 1. A BACK entry (the member pressed Back on
    /// `.appSelection`) opens the DONE state — the reviewable checklist of
    /// live grant facts — never step 1: re-walking the asks would re-prompt
    /// permissions the member already answered. (D14, 2026-08-13: the
    /// skip-the-audit back-map that used to sit at this slot — `.theDeal` —
    /// moved to `.signIn` with the re-sequencing; Back from this slot now
    /// lands on the manifesto, and only defensively — the sequence manages
    /// Back internally, consistent with the comp's forward-only step 1.)
    static func entryState(backEntry: Bool, stepCount: Int) -> EntryState {
        backEntry
            ? EntryState(stepIndex: max(stepCount - 1, 0), isDone: true)
            : EntryState(stepIndex: 0, isDone: false)
    }

    // MARK: Connected checklist (done state)

    struct ConnectedRow: Equatable {
        let name: String
        let state: String
        /// The grant fact behind `state` — the view keys the check glyph off
        /// this so an Off row can never wear a check (I1, 2026-08-13 review).
        let granted: Bool

        init(name: String, granted: Bool) {
            self.name = name
            self.granted = granted
            self.state = granted
                ? CopyBank.Permissions.Done.stateOn
                : CopyBank.Permissions.Done.stateOff
        }
    }

    /// The done checklist reports the GRANT FACTS, all three read LIVE at
    /// render (I1, 2026-08-13 review): Screen Time from the authorization
    /// service (a grant can be revoked in Settings between step 1 and done,
    /// and since C1 a denied member can reach done at all), Notifications
    /// from the notification center's settings (never the remembered tap),
    /// Health from the cached probe verdict (the house verdict — Apple hides
    /// read status, the probe is the only honest read). The Health row exists
    /// only when the member was asked at all — the same Fitness gate as the
    /// step itself. The comp's mock values ("Shield only", Health always
    /// present, everything On) do not ship.
    static func connectedRows(
        includesFitness: Bool,
        screenTimeGranted: Bool,
        notificationsGranted: Bool,
        healthVerified: Bool
    ) -> [ConnectedRow] {
        typealias Done = CopyBank.Permissions.Done
        var rows: [ConnectedRow] = [
            ConnectedRow(name: Done.rowScreenTime, granted: screenTimeGranted),
            ConnectedRow(name: Done.rowNotifications, granted: notificationsGranted),
        ]
        if includesFitness {
            rows.append(ConnectedRow(name: Done.rowHealth, granted: healthVerified))
        }
        return rows
    }

    // MARK: Step copy

    /// What a step RENDERS. Carries no kicker: D18 ruled kickers out of all
    /// four states (the bank keeps the strings as the register record).
    struct StepCopy {
        let headline: String
        let sub: String
        let cta: String
        let footnote: String?
        let notNow: String?
    }

    /// Every step's register, from the bank (comp props defaults + D-rulings;
    /// see CopyBank.Permissions' section note for the authority chain).
    static func copy(for step: Step) -> StepCopy {
        typealias Bank = CopyBank.Permissions
        switch step {
        case .screenTime:
            return StepCopy(
                headline: Bank.ScreenTime.headline,
                sub: Bank.ScreenTime.sub,
                cta: Bank.ScreenTime.cta,
                footnote: Bank.ScreenTime.footnote,
                notNow: nil
            )
        case .notifications:
            return StepCopy(
                headline: Bank.Notifications.headline,
                sub: Bank.Notifications.sub,
                cta: Bank.Notifications.cta,
                footnote: nil,
                notNow: Bank.Notifications.notNow
            )
        case .health:
            return StepCopy(
                headline: Bank.Health.headline,
                sub: Bank.Health.sub,
                cta: Bank.Health.cta,
                footnote: Bank.Health.footnote,
                notNow: Bank.Health.notNow
            )
        }
    }
}

// MARK: - PermissionsTheme (the comp's paper/espresso table, R8-recolored)

/// The comp's THEME table as adaptive roles. The ESPRESSO instance ships (the
/// flow board's 04 cell); paper is built anyway per the comp's own table so a
/// mode ruling is a one-line switch.
struct PermissionsTheme {
    let ground: Color
    let ink: Color
    let inkSoft: Color
    let inkMuted: Color
    let inkFaint: Color
    let inkFaintest: Color
    let deviceBg: Color
    let alertBg: Color
    let alertInk: Color
    let grainOpacity: Double
    let grainBlend: BlendMode

    /// CTA roles are the comp's PROPS DEFAULTS (`ctaBg: #A8C8E6`,
    /// `ctaInk: #1E1515`), which its own renderer applies over the DCLogic
    /// fallbacks (rouge mid-sequence, cream-on-espresso last step) on every
    /// step including done — the board imports the comp with no overrides.
    /// The fallback pair is recorded here unused, as the reversal point.
    let ctaBg: Color
    let ctaInk: Color
    let lastCtaBg: Color   // comp DCLogic fallback — unused, reversal point
    let lastCtaInk: Color  // comp DCLogic fallback — unused, reversal point

    /// Espresso, R8-recolored:
    ///  - ground: comp #2B1F14 → #1E1515 (R8 RULED — D11).
    ///  - ink family: comp cream #F5F1EA at the comp's exact alphas.
    ///  - deviceBg: comp #181110 is a near-espresso value R8's letter does not
    ///    enumerate. R8-SPIRIT judgment (imagery-lane precedent): mapped into
    ///    the enumerated espresso family as #151210 (`espressoDeepest`), the
    ///    darker neighbor, preserving the comp's darker-than-ground panel
    ///    relationship that the #1E1515 anchor would erase.
    ///  - alert: rouge wash at the comp's 0.18, rose ink #F0B4B4.
    static let espresso = PermissionsTheme(
        ground: TitheColors.espressoDeep,
        ink: TitheColors.flowCream,
        inkSoft: TitheColors.flowCream.opacity(0.66),
        inkMuted: TitheColors.flowCream.opacity(0.58),
        inkFaint: TitheColors.flowCream.opacity(0.54),
        inkFaintest: TitheColors.flowCream.opacity(0.54),
        deviceBg: TitheColors.espressoDeepest,
        alertBg: TitheColors.rouge.opacity(0.18),
        alertInk: TitheColors.flowAlertInkEspresso,
        grainOpacity: 0.16,
        grainBlend: .overlay,
        ctaBg: TitheColors.skye,
        ctaInk: TitheColors.espressoDeep,
        lastCtaBg: TitheColors.flowCreamDark,
        lastCtaInk: TitheColors.espressoDeep
    )

    /// Paper, R8-recolored: the comp's whole #2B1F14 ink family lands on
    /// #1E1515 (R8 RULED — D11), alphas preserved from the comp's table.
    static let paper = PermissionsTheme(
        ground: TitheColors.flowPaper,
        ink: TitheColors.espressoDeep,
        inkSoft: TitheColors.espressoDeep.opacity(0.70),
        inkMuted: TitheColors.espressoDeep.opacity(0.66),
        inkFaint: TitheColors.espressoDeep.opacity(0.64),
        inkFaintest: TitheColors.espressoDeep.opacity(0.62),
        deviceBg: TitheColors.espressoDeep,
        alertBg: TitheColors.rouge.opacity(0.10),
        alertInk: TitheColors.flowAlertInkPaper,
        grainOpacity: 0.28,
        grainBlend: .multiply,
        ctaBg: TitheColors.skye,
        ctaInk: TitheColors.espressoDeep,
        lastCtaBg: TitheColors.espressoDeep,
        lastCtaInk: TitheColors.flowCreamDark
    )
}

// MARK: - Metrics (comp geometry, transcribed)

enum PermissionsMetrics {
    /// Content column side padding (comp: `padding: 0 34px`).
    static let contentInset: CGFloat = 34
    /// Chrome row side padding (comp: buttons at left/right 16).
    static let chromeInset: CGFloat = 16
    /// Gap between the content column's blocks (comp: `gap: 30px`).
    static let blockGap: CGFloat = 30
    /// Gap inside the step header (comp: `gap: 12px`).
    static let headerGap: CGFloat = 12

    /// Headline: comp 700 34/1.06/-0.03em → tracking -1.02pt.
    static let headlineTracking: CGFloat = 34 * -0.03
    /// Sub line spacing: comp 17/1.45 (≈24.65pt lines; Futura's natural line
    /// box at 17pt is ≈20pt, so ≈4.5pt extra).
    static let subLineSpacing: CGFloat = 4.5

    // Device vignette (comp: 204x330, radius 36, 1px cream-30 border, pill
    // notch 58x16 radius 10 at top 13).
    static let deviceSize = CGSize(width: 204, height: 330)
    static let deviceRadius: CGFloat = 36
    static let notchSize = CGSize(width: 58, height: 16)
    static let notchRadius: CGFloat = 10
    static let notchTop: CGFloat = 13

    // Bottom stack (comp: gap 14; CTA 58 pill; secondary 44).
    static let bottomGap: CGFloat = 14
    static let ctaHeight: CGFloat = 58
    static let secondaryHeight: CGFloat = 44

    // Denied alert (comp: padding 14/17, radius 14, icon 19, gap 11).
    static let alertPaddingV: CGFloat = 14
    static let alertPaddingH: CGFloat = 17
    static let alertRadius: CGFloat = 14
    static let alertIconSize: CGFloat = 19
    static let alertGap: CGFloat = 11

    // Done checklist (comp: rows 58 high, gap 13, check 18, hairline 0.14).
    static let rowHeight: CGFloat = 58
    static let rowGap: CGFloat = 13
    static let checkSize: CGFloat = 18
    static let rowHairlineAlpha: Double = 0.14
    /// Row state label tracking: comp 0.08em × 12px.
    static let stateTracking: CGFloat = 12 * 0.08

    // Entrance (comp: perm-in — translateY(12px) + fade, 440ms text /
    // 520ms+90ms vignette, cubic-bezier(.2,.7,.3,1)).
    static let riseDistance: CGFloat = 12
    static let riseDuration: TimeInterval = 0.44

    /// Grain (comp: `background-size: 160px`; SuedeGrain tile native 220pt).
    static let grainTile: CGFloat = 160
    static let grainTileNative: CGFloat = 220
}

// MARK: - View

struct PermissionsSequenceView: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @EnvironmentObject var healthKitService: HealthKitService
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    @State private var stepIndex = 0
    @State private var isDone = false
    @State private var isRequesting = false

    /// Why the last Screen Time request failed — drives the step-1 denied
    /// alert through the same buckets 07b used.
    @State private var screenTimeFailure: FocusAuthorizationFailure?
    @State private var notificationsDenied = false
    @State private var healthDenied = false
    /// The notifications grant fact as the notification CENTER reports it,
    /// read at done-render (I1) — never the remembered tap. `nil` until the
    /// async settings read resolves (milliseconds); the checklist renders
    /// once it has.
    @State private var notificationsAuthorized: Bool?
    /// Applied once on first appear so a re-render cannot re-run it.
    @State private var hasAppliedEntryState = false

    /// The board ships the espresso instance; `.paper` is the built reversal.
    private let theme = PermissionsTheme.espresso

    private var includesFitness: Bool { state.selectedMethod == .wellbeing }
    private var steps: [PermissionsSequence.Step] {
        PermissionsSequence.steps(includesFitness: includesFitness)
    }
    private var currentStep: PermissionsSequence.Step {
        steps[min(stepIndex, steps.count - 1)]
    }
    private var stepCopy: PermissionsSequence.StepCopy {
        PermissionsSequence.copy(for: currentStep)
    }

    private var currentDeniedText: String? {
        guard !isDone else { return nil }
        switch currentStep {
        case .screenTime:
            return screenTimeFailure.map {
                PermissionsSequence.deniedLine(for: .screenTime($0))
            }
        case .notifications:
            return notificationsDenied
                ? PermissionsSequence.deniedLine(for: .notifications)
                : nil
        case .health:
            return healthDenied
                ? PermissionsSequence.deniedLine(for: .health)
                : nil
        }
    }

    var body: some View {
        ZStack {
            theme.ground
                .ignoresSafeArea()

            if !reduceTransparency {
                grain
            }

            VStack(spacing: 0) {
                chrome

                Group {
                    if isDone {
                        doneContent
                    } else {
                        stepContent
                    }
                }
                .padding(.horizontal, PermissionsMetrics.contentInset - PermissionsMetrics.chromeInset)
            }
            .padding(.horizontal, PermissionsMetrics.chromeInset)
        }
        .onAppear {
            guard !hasAppliedEntryState else { return }
            hasAppliedEntryState = true
            // Back-entry (Back pressed on .appSelection) opens the DONE
            // checklist, never step 1 — see PermissionsSequence.entryState.
            let entry = PermissionsSequence.entryState(
                backEntry: state.lastNavigationWasBack,
                stepCount: steps.count
            )
            stepIndex = entry.stepIndex
            isDone = entry.isDone
        }
    }

    // MARK: Chrome (Back / Later)

    private var chrome: some View {
        HStack {
            if PermissionsSequence.showsBack(atIndex: stepIndex) || isDone {
                Button {
                    goBack()
                } label: {
                    Image(systemName: "arrow.left")
                        .font(TitheTypography.iconInline)
                        .foregroundColor(theme.ink)
                        .opacity(0.55)
                        .frame(width: 48, height: 48)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.4))
                .accessibilityLabel("Back")
            }

            Spacer()

            if PermissionsSequence.showsLater(atIndex: stepIndex) && !isDone {
                Button {
                    skipStep()
                } label: {
                    HStack(spacing: 7) {
                        Text(CopyBank.Permissions.later)
                            .font(TitheTypography.flowBody)
                        Image(systemName: "arrow.right")
                            .font(TitheTypography.iconChevron)
                    }
                    .foregroundColor(theme.inkMuted)
                    .frame(height: 48)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.5))
                .accessibilityLabel(CopyBank.Permissions.later)
                .accessibilityHint("Skips this permission for now")
            }
        }
        .frame(height: 48)
        .padding(.top, 6)
    }

    // MARK: Step content

    private var stepContent: some View {
        VStack(spacing: PermissionsMetrics.blockGap) {
            stepHeader
                .transition(rise)
                .id("header-\(stepKey)")

            flexibleVignette
                .transition(rise)
                .id("vignette-\(stepKey)")

            bottomStack
        }
        .padding(.top, PermissionsMetrics.headerGap)
        .padding(.bottom, 8)
        .animation(stepAnimation, value: stepKey)
        .animation(stepAnimation, value: currentDeniedText)
    }

    private var stepKey: String {
        "\(stepIndex)-\(isDone)"
    }

    private var rise: AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .offset(y: PermissionsMetrics.riseDistance).combined(with: .opacity),
                removal: .opacity
            )
    }

    private var stepAnimation: Animation? {
        reduceMotion
            ? nil
            : .timingCurve(0.2, 0.7, 0.3, 1.0, duration: PermissionsMetrics.riseDuration)
    }

    private var stepHeader: some View {
        VStack(alignment: .leading, spacing: PermissionsMetrics.headerGap) {
            // No kicker (D18 RULED) — the headline stands alone, as the
            // comp's markup draws it.
            Text(stepCopy.headline)
                .font(TitheTypography.flowHeadline)
                .tracking(PermissionsMetrics.headlineTracking)
                .foregroundColor(theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            Text(stepCopy.sub)
                .font(TitheTypography.flowBody)
                .lineSpacing(PermissionsMetrics.subLineSpacing)
                .foregroundColor(theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The device vignette, shrink-to-fit like the comp's `flex: 0 1 330px;
    /// min-height: 0` — full size where the screen allows, scaled down where
    /// it does not (the geometry is greedy up to the comp height, and the
    /// vignette scales into whatever it was given).
    private var flexibleVignette: some View {
        GeometryReader { proxy in
            let scale = min(1, proxy.size.height / PermissionsMetrics.deviceSize.height)
            PermissionsDeviceVignette(step: currentStep, theme: theme)
                .scaleEffect(scale)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxHeight: PermissionsMetrics.deviceSize.height)
    }

    // MARK: Done content

    private var doneContent: some View {
        VStack(spacing: PermissionsMetrics.blockGap) {
            VStack(alignment: .leading, spacing: PermissionsMetrics.headerGap) {
                // No kicker (D18 RULED) — see the file header.
                Text(CopyBank.Permissions.Done.headline)
                    .font(TitheTypography.flowHeadline)
                    .tracking(PermissionsMetrics.headlineTracking)
                    .foregroundColor(theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)

                Text(CopyBank.Permissions.Done.sub)
                    .font(TitheTypography.flowBody)
                    .lineSpacing(PermissionsMetrics.subLineSpacing)
                    .foregroundColor(theme.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .transition(rise)

            // The checklist renders once the notification center's settings
            // read resolves (I1) — the rows are live grant facts, never the
            // remembered taps.
            if let notificationsOn = notificationsAuthorized {
                connectedChecklist(notificationsGranted: notificationsOn)
                    .transition(rise)
            }

            Spacer(minLength: 0)

            bottomStack
        }
        .padding(.top, PermissionsMetrics.headerGap)
        .padding(.bottom, 8)
        .animation(stepAnimation, value: isDone)
        .animation(stepAnimation, value: notificationsAuthorized)
        .task(id: isDone) {
            guard isDone else { return }
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            let granted: [UNAuthorizationStatus] = [.authorized, .provisional, .ephemeral]
            notificationsAuthorized = granted.contains(settings.authorizationStatus)
        }
    }

    private func connectedChecklist(notificationsGranted: Bool) -> some View {
        let rows = PermissionsSequence.connectedRows(
            includesFitness: includesFitness,
            screenTimeGranted: focusAuthService.isAuthorized,
            notificationsGranted: notificationsGranted,
            healthVerified: healthKitService.isAuthorized
        )
        return VStack(spacing: 0) {
            ForEach(rows, id: \.name) { row in
                HStack(spacing: PermissionsMetrics.rowGap) {
                    // The glyph follows the grant fact (I1): an Off row wears
                    // an empty circle, never the skye check.
                    Image(systemName: row.granted ? "checkmark" : "circle")
                        .font(TitheTypography.iconInline)
                        .foregroundColor(row.granted ? TitheColors.skye : theme.inkFaint)

                    Text(row.name)
                        .font(TitheTypography.flowBody)
                        .foregroundColor(theme.ink)
                        .opacity(row.granted ? 1 : 0.55)

                    Spacer()

                    Text(row.state)
                        .font(TitheTypography.flowStateLabel)
                        .textCase(.uppercase)
                        .tracking(PermissionsMetrics.stateTracking)
                        .foregroundColor(theme.inkFaint)
                }
                .padding(.horizontal, 4)
                .frame(height: PermissionsMetrics.rowHeight)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(theme.ink.opacity(PermissionsMetrics.rowHairlineAlpha))
                        .frame(height: 1)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    // MARK: Bottom stack (alert / footnote + CTA + secondary)

    private var bottomStack: some View {
        VStack(spacing: PermissionsMetrics.bottomGap) {
            if let denied = currentDeniedText {
                deniedAlert(denied)
            } else if let footnote = isDone ? CopyBank.Permissions.Done.footnote : stepCopy.footnote {
                Text(footnote)
                    .font(TitheTypography.flowFootnote)
                    .lineSpacing(3)
                    .foregroundColor(theme.inkFaintest)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button {
                primaryTapped()
            } label: {
                Text(isDone ? CopyBank.Permissions.Done.cta : stepCopy.cta)
                    .font(TitheTypography.flowBody)
                    .foregroundColor(theme.ctaInk)
                    .frame(maxWidth: .infinity)
                    .frame(height: PermissionsMetrics.ctaHeight)
                    .background(Capsule().fill(theme.ctaBg))
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.9))
            .disabled(isRequesting)

            // Steps 2-3 always; step 1 ONLY once a denial is recorded (C1) —
            // the escape for the member whose grant can never succeed.
            if !isDone, let escape = PermissionsSequence.escapeLabel(
                for: currentStep,
                recordedFailure: currentStep == .screenTime ? screenTimeFailure : nil
            ) {
                Button {
                    skipStep()
                } label: {
                    Text(escape)
                        .font(TitheTypography.flowSecondary)
                        .foregroundColor(theme.inkMuted)
                        .frame(height: PermissionsMetrics.secondaryHeight)
                        .padding(.horizontal, 18)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.5))
                .accessibilityHint("Continues without this permission")
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func deniedAlert(_ text: String) -> some View {
        HStack(alignment: .top, spacing: PermissionsMetrics.alertGap) {
            Image(systemName: "exclamationmark.circle")
                .font(TitheTypography.iconInline)
                .foregroundColor(TitheColors.rouge)
                .frame(width: PermissionsMetrics.alertIconSize, height: PermissionsMetrics.alertIconSize)
                .padding(.top, 1)

            Text(text)
                .font(TitheTypography.flowDenied)
                .lineSpacing(4)
                .foregroundColor(theme.alertInk)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, PermissionsMetrics.alertPaddingV)
        .padding(.horizontal, PermissionsMetrics.alertPaddingH)
        .background(
            RoundedRectangle(cornerRadius: PermissionsMetrics.alertRadius, style: .continuous)
                .fill(theme.alertBg)
        )
        .accessibilityElement(children: .combine)
    }

    // MARK: Grain

    /// One grain pass at the comp's 160px tile and mode alphas — the splash
    /// lane's SuedeGrain construction (same tile, different comp geometry).
    private var grain: some View {
        GeometryReader { geo in
            let scale = PermissionsMetrics.grainTile / PermissionsMetrics.grainTileNative
            Image("SuedeGrain")
                .resizable(resizingMode: .tile)
                .frame(width: geo.size.width / scale, height: geo.size.height / scale)
                .scaleEffect(scale, anchor: .topLeading)
                .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                .clipped()
        }
        .opacity(theme.grainOpacity)
        .blendMode(theme.grainBlend)
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: Actions

    private func primaryTapped() {
        if isDone {
            // "Set the terms" — hand back to the onboarding sequence
            // (familyControls advances to appSelection).
            state.advance()
            return
        }
        guard !isRequesting else { return }
        isRequesting = true

        Task { @MainActor in
            switch currentStep {
            case .screenTime:
                await focusAuthService.requestAuthorization()
                if focusAuthService.isAuthorized {
                    advanceStep()
                } else {
                    screenTimeFailure = focusAuthService.lastFailure ?? .cancelled
                }
            case .notifications:
                await NotificationService.shared.requestAuthorization()
                // Advance/deny on the request's outcome; the done checklist
                // re-reads the notification center itself (I1).
                if NotificationService.shared.isAuthorized {
                    advanceStep()
                } else {
                    notificationsDenied = true
                }
            case .health:
                await healthKitService.requestAuthorization()
                // isAuthorized is the PROBE's verdict, not the sheet's
                // silence (HealthKitService audit P0-4).
                if healthKitService.isAuthorized {
                    advanceStep()
                } else {
                    healthDenied = true
                }
            }
            isRequesting = false
        }
    }

    private func advanceStep() {
        clearDenials()
        if stepIndex < steps.count - 1 {
            stepIndex += 1
        } else {
            isDone = true
        }
    }

    /// Later / Not now — skips the current step without requesting. Never
    /// offered on step 1 (Screen Time is mandatory; see `showsLater`).
    private func skipStep() {
        advanceStep()
    }

    private func goBack() {
        clearDenials()
        if isDone {
            isDone = false
        } else if stepIndex > 0 {
            stepIndex -= 1
        }
    }

    private func clearDenials() {
        screenTimeFailure = nil
        notificationsDenied = false
        healthDenied = false
    }
}

#Preview {
    PermissionsSequenceView()
        .environmentObject(OnboardingState())
        .environmentObject(FocusAuthorizationService())
        .environmentObject(HealthKitService())
}
