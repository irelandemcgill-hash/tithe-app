import SwiftUI

// MARK: - StoreUnavailableView
//
// The terminal state for `StoreLoadOutcome.ephemeral`: no SwiftData store could
// be opened OR created, so the app is running against an in-memory container
// and nothing written this launch survives it.
//
// WHY THIS BLOCKS INSTEAD OF WARNING
//
// Tithe is a money app. A session run against a store that cannot record it can
// still fire a real consequence, and the local record of that consequence would
// be unreliable. Letting the member through with a banner would trade their
// money for our convenience. `TitheApp` presents this before every other gate:
// before onboarding, before auth, before the paywall, before the TabView.
//
// WHY THERE IS NO BUTTON
//
// There is no honest action to offer. iOS apps cannot terminate themselves
// (and should not try), and rebuilding the container in place would mean
// re-configuring every service that was handed the old context at launch —
// a restructure, not a repair. So the screen offers guidance rather than a
// control that only looks like one. The one thing that can fix this is a
// relaunch, and the member is the only one who can perform it.
//
// Styling is `AppDesignSystem` throughout — the superseding production system.
// No motion: nothing here animates, so there is no Reduce Motion accommodation
// to make. The screen scrolls so it survives the largest Dynamic Type notch the
// app allows (the global ceiling is `.accessibility1`).

struct StoreUnavailableView: View {

    var body: some View {
        ZStack {
            // The calm utility ground, per the token's own note. Ink on
            // lightGray clears WCAG AA comfortably at every size used here.
            AppColor.lightGray.ignoresSafeArea()

            // Centred while the copy is short, scrolling once Dynamic Type
            // grows it past the screen. A terminal message with no controls
            // reads as unfinished when it is dumped against the top inset.
            GeometryReader { proxy in
                ScrollView {
                    content
                        .padding(.horizontal, Space.xl)
                        .padding(.vertical, Space.xxl)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(minHeight: proxy.size.height, alignment: .center)
                }
            }
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {

            AppText.eyebrow(CopyBank.StoreRecovery.ephemeralEyebrow)
                .accessibilityHidden(true)

            Spacer().frame(height: Space.md)

            // `AppText.displayTitle` uppercases for the brand's display
            // treatment; VoiceOver is handed the sentence-case original so it
            // reads as a sentence rather than a run of glyphs.
            AppText.displayTitle(CopyBank.StoreRecovery.ephemeralTitle)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(CopyBank.StoreRecovery.ephemeralTitle)
                .accessibilityAddTraits(.isHeader)

            Spacer().frame(height: Space.lg)

            Text(CopyBank.StoreRecovery.ephemeralBody)
                .font(AppFont.bodyLarge)
                .foregroundColor(AppColor.ink62)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: Space.lg)

            // Hairline, not a shadow — the only elevation device the design
            // system permits on light surfaces.
            Rectangle()
                .fill(AppColor.hair)
                .frame(height: 1)
                .accessibilityHidden(true)

            Spacer().frame(height: Space.lg)

            Text(CopyBank.StoreRecovery.ephemeralAction)
                .font(AppFont.labelStrong)
                .foregroundColor(AppColor.ink)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: Space.xs)

            Text(CopyBank.StoreRecovery.ephemeralFallback)
                .font(AppFont.bodySmall)
                .foregroundColor(AppColor.ink62)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Preview

#Preview {
    StoreUnavailableView()
}

#Preview("Accessibility size") {
    StoreUnavailableView()
        .environment(\.dynamicTypeSize, .accessibility1)
}
