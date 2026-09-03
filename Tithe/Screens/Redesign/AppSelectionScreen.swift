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
// BOUNDARY (per this batch's dispatch — "the FamilyActivityPicker interaction is shipped
// behavior; the visual screen renders the frame's chrome; the picker itself is not
// replaceable"): the app's REAL app-selection surface is
// `Tithe/Screens/Screen8_AppSelection.swift`, which presents the iOS system
// `FamilyActivityPicker` via `.familyActivityPicker(isPresented:selection:)`
// (`Screen8_AppSelection.swift:35`) — "the real enforcement surface — a custom grid can't
// block" (that file's own header comment, `Screen8_AppSelection.swift:7-8`). THIS screen does
// NOT open that picker and does NOT touch `FamilyActivitySelection`/`FamilyControls` at all.
// The prototype's own row explicitly authorizes this: "In the app this list is
// `FamilyActivityPicker`; the prototype's fixed list stands in for it. Display the member's
// selection count, never scraped app names" — i.e. the fixed 8-option hairline list below is
// the SPECCED stand-in for the real picker's chrome, not an attempt to reproduce or replace
// its actual UI (which is an out-of-process Apple surface this app cannot draw). The live
// count footnote (`"N selected"`) is the one piece of real behavior this row asks the redesign
// to carry forward once wired — not done in this router-only visual batch.
struct AppSelectionScreen: View {
    var initialSelection: Set<String> = Set(RedesignShieldedApp.defaultSelection.map(\.label))
    var primaryAction: (Set<String>) -> Void = { _ in }
    var backAction: () -> Void = {}

    @State private var selection: Set<String>

    init(
        initialSelection: Set<String> = Set(RedesignShieldedApp.defaultSelection.map(\.label)),
        primaryAction: @escaping (Set<String>) -> Void = { _ in },
        backAction: @escaping () -> Void = {}
    ) {
        self.initialSelection = initialSelection
        self.primaryAction = primaryAction
        self.backAction = backAction
        _selection = State(initialValue: initialSelection)
    }

    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, contentTop: .standard, gutter: .dense, justify: .top) {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    head
                    TitheChoiceList(options: Copy.options, selection: $selection)
                    Text(footnoteLabel)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                        .titheLineBox(.subtitleSmall)
                }
            }
            TitheOnboardingSpineChrome(index: 15, backAction: backAction)
            bottomCTA
        }
    }

    // MARK: - Bottom CTA — independent layer, same "TitheGroundScreen's justify:.top path
    // appends its own trailing spacer" fix `AuditPlatformsScreen.swift`'s own header note
    // documents (the shared primitive bug it flags, applied here at the same call site shape).
    private var bottomCTA: some View {
        TithePillButton(Copy.cta) { primaryAction(selection) }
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
            Text(Copy.sub)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                .titheLineBox(.subLarge)
                // `Tithe Prototype.dc.html:869` gives the sub a measure: `subMeasure: stmt ?
                // '30ch' : (centeredFlow ? '28ch' : '33ch')`. `case 'appSelection'` carries
                // `choices` so `stmt` is false; not in `centeredFlow`.
                .frame(maxWidth: TitheSubMeasure.standard.points, alignment: .leading)
        }
    }

    /// "Footnote is the live count: '4 selected'." Singular/plural not specced (the row's own
    /// worked example is always plural, "4 selected"/"N selected") — rendered literally as
    /// "\(count) selected" for every count including 0/1, matching the spec's own formula
    /// rather than inventing an unspecced singular form.
    private var footnoteLabel: String { "\(selection.count) selected" }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'appSelection'`)
    private enum Copy {
        static let headline = "What gets shielded."
        static let sub = "These apps close while you reclaim."
        static let cta = "Continue"
        static let options = RedesignShieldedApp.allCases.map(\.label)
    }

    private enum Metrics {
        static let gap: CGFloat = 20 // row override
        static let headGap: CGFloat = 11 // 00-SHELL default non-statement head gap
    }
}

/// `appSelection`'s fixed 8-option stand-in list — "Instagram, TikTok, X, YouTube, Reddit,
/// News, Safari, Mail — the first four selected by default." Named `RedesignShieldedApp`
/// (not `RedesignAuditPlatform`, which is a DIFFERENT 5-option list for a different screen,
/// `auditPlatforms`) to avoid the exact collision `AuditContentBlocks.swift`'s own header note
/// already flags for its own naming choice.
enum RedesignShieldedApp: String, CaseIterable {
    case instagram, tikTok, x, youTube, reddit, news, safari, mail

    var label: String {
        switch self {
        case .instagram: return "Instagram"
        case .tikTok: return "TikTok"
        case .x: return "X"
        case .youTube: return "YouTube"
        case .reddit: return "Reddit"
        case .news: return "News"
        case .safari: return "Safari"
        case .mail: return "Mail"
        }
    }

    /// "The first four selected by default."
    static let defaultSelection: [RedesignShieldedApp] = [.instagram, .tikTok, .x, .youTube]
}

#Preview("appSelection") {
    AppSelectionScreen()
}
