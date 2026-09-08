import SwiftUI

// MARK: - AppSelectionScreen
//
// Redesign Phase 2 batch 3 (`_claude_code/screens/02-onboarding.md`, `appSelection` row).
// Uses the shared shell (NOT an "own screen" — spine index 15, the LAST step, gets the
// 16-step progress bar per `00-SHELL.md`'s own acceptance note excluding only
// `manifesto`/`signIn`/`permissions`).
//
// GROUND TRUTH: `Tithe Prototype.dc.html`'s `case 'appSelection'` (line ~1152): `gutter: '24px',
// gap: '20px', headline: 'What gets shielded.', sub: 'These apps close while you reclaim.',
// choices: choiceList(APPS, 'apps', false), footnote: s.apps.length + ' selected', cta:
// 'Continue'`. `APPS` / the `s.apps` default-selection list read directly from that file
// (see `Copy.options`/`Copy.defaultSelection` below).
//
// BOUNDARY (per this batch's dispatch: the FamilyActivityPicker interaction is shipped
// behavior; the visual screen renders the frame's chrome; the picker itself is not
// replaceable): the app's REAL app-selection surface is
// `Tithe/Screens/Screen8_AppSelection.swift`, which presents the iOS system
// `FamilyActivityPicker` via `.familyActivityPicker(isPresented:selection:)`
// (`Screen8_AppSelection.swift:35`), the real enforcement surface a custom grid cannot
// block (that file's own header comment, `Screen8_AppSelection.swift:7-8`). THIS screen does
// NOT open that picker and does NOT touch `FamilyActivitySelection`/`FamilyControls` at all.
//
// 2026-09-08 FD-19: two states; the fixed list is gone; the real picker is presented by
// `RedesignAppSelectionFlow`. `appSelection`'s prototype node became two states in the
// designer's prototype (Task 1 of this plan): a pre-pick "choose" state (headline, extended
// sub, footnote, one "Choose apps" pill) and a post-pick "set" state (headline, sub, two
// record cells — "Apps" / "Categories" — footnote "N selected", "Continue" pill, quiet "Edit
// selection"). This screen renders both from an explicit `AppSelectionScreenState` input; it
// is pure — no `@State`, no fixed eight-app list, no checkable list. The real
// `FamilyActivityPicker` interaction (Task 3 of this plan) drives the state from outside.
enum AppSelectionScreenState: Equatable {
    case choose
    case set(apps: Int, categories: Int)
}

struct AppSelectionScreen: View {
    var state: AppSelectionScreenState = .choose
    var primaryAction: () -> Void = {}
    var secondaryAction: () -> Void = {}
    var backAction: () -> Void = {}

    static func footnote(for state: AppSelectionScreenState) -> String {
        switch state {
        case .choose: return Copy.chooseFootnote
        case .set(let apps, _): return "\(apps) selected"
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, contentTop: .standard, gutter: .dense, justify: .top) {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    head
                    if case .set(let apps, let categories) = state {
                        VStack(spacing: Metrics.rowGap) {
                            summaryRow(label: Copy.appsLabel, note: Copy.appsNote, value: "\(apps)")
                            summaryRow(label: Copy.categoriesLabel, note: Copy.categoriesNote, value: "\(categories)")
                        }
                    }
                    Spacer(minLength: 0)
                    Text(Self.footnote(for: state))
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                        .titheLineBox(.subtitleSmall)
                        .padding(.bottom, Metrics.footnoteToCTA)
                }
            }
            TitheOnboardingSpineChrome(index: 15, backAction: backAction)
            bottomCTA
        }
    }

    private var bottomCTA: some View {
        VStack(spacing: Metrics.ctaGap) {
            TithePillButton(state == .choose ? Copy.chooseCTA : Copy.continueCTA, action: primaryAction)
            if state != .choose {
                GateQuietTextButton(title: Copy.editCTA, action: secondaryAction)
            }
        }
        .padding(.horizontal, TitheGroundScreen<EmptyView>.Metrics.gutterValue(for: .dense))
        .padding(.bottom, TitheSpacing.contentBottom)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
    }

    private var head: some View {
        VStack(alignment: .leading, spacing: Metrics.headGap) {
            Text(Copy.headline)
                .font(TitheTypography.headlineBold)
                .tracking(TitheTypography.RedesignTracking.headlineBold)
                .foregroundStyle(TitheColors.creamInk)
                .titheLineBox(.headlineBold)
            Text(state == .choose ? Copy.chooseSub : Copy.sub)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                .titheLineBox(.subLarge)
                .frame(maxWidth: TitheSubMeasure.standard.points, alignment: .leading)
        }
    }

    /// `Tithe Prototype.dc.html` rows grammar (:355-370), same tokens `LinkCheckingScreen`'s
    /// own `InertRow` uses: 16pt vertical / 18pt horizontal padding, `TitheRadius.card` (16)
    /// radius, `TitheOpacity.cellFill` (0.06) fill, `bodyMedium` (Roman 17) label,
    /// `subtitleSmall` faint note. The trailing value is `TitheMicroLabel`'s `.value` variant —
    /// Futura 12pt tracked 0.16em, the primitive's OWN doc comment names it "record-cell
    /// trailing values only" — exactly this row's job, not the `.label` variant (11pt/0.22em).
    private func summaryRow(label: String, note: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(TitheTypography.bodyMedium)
                    .foregroundStyle(TitheColors.creamInk)
                    .titheLineBox(.bodyMedium)
                Text(note)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                    .titheLineBox(.subtitleSmall)
            }
            Spacer(minLength: 0)
            TitheMicroLabel(value, variant: .value, tone: .flat, ink: TitheColors.skye)
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 18)
        .background(RoundedRectangle(cornerRadius: TitheRadius.card).fill(TitheColors.creamInk.opacity(TitheOpacity.cellFill)))
    }

    private enum Copy {
        static let headline = "What gets shielded."
        static let sub = "These apps close while you reclaim."
        static let chooseSub = sub + " " + "You choose them from your own phone, in the next step."
        static let chooseFootnote = "Apple shows the list. Tithe only ever sees a count."
        static let chooseCTA = "Choose apps"
        static let continueCTA = "Continue"
        static let editCTA = "Edit selection"
        static let appsLabel = "Apps"
        static let appsNote = "Chosen one by one in the picker."
        static let categoriesLabel = "Categories"
        static let categoriesNote = "Every app in the category, including ones you install later."
    }

    enum Metrics {
        static let gap: CGFloat = 20
        static let headGap: CGFloat = 11
        static let rowGap: CGFloat = 9
        static let ctaGap: CGFloat = 8
        static let footnoteToCTA: CGFloat = 130 // pill 58 + gap 8 + quiet 44 + pad 20; measured against the reference in Step 5
    }
}

#Preview("appSelection choose") {
    AppSelectionScreen(state: .choose)
}

#Preview("appSelection set") {
    AppSelectionScreen(state: .set(apps: 4, categories: 1))
}
