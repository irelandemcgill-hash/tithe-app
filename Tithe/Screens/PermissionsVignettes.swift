import SwiftUI

// MARK: - PermissionsDeviceVignette (comp "Tithe Permissions", per-step device)
//
// The little device each permission step shows — a 204x330 phone frame whose
// screen depicts what the permission buys:
//
//   - Screen Time: an app skeleton dimmed behind the shield overlay, with the
//     blue mark + wordmark centered (the shield the member will actually see).
//   - Notifications: a lock screen carrying the comp's notification mock
//     ("Evening Wind Down Routine Starting Soon" / "This is the hour it
//     profits you.").
//   - Health: the heart tile over a skye bloom, with the comp's caption
//     ("930 steps recorded. / The feed opens at 1,500.").
//
// Construction notes, each at its site: the shield scrim rgba(20,14,12,0.93)
// is R8-SPIRIT recolored to #1E1515 at the same alpha (imagery-lane
// precedent); the lock-screen mock renders in brand faces, not SF (see the
// flow ramp note in TitheTypography); the mark/wordmark are the OFFICIAL
// 1080-square SVG assets cropped to the glyph box, never redrawn (splash-lane
// construction). The vignette is decorative — one summary accessibility
// label, children hidden.

struct PermissionsDeviceVignette: View {
    let step: PermissionsSequence.Step
    let theme: PermissionsTheme

    /// Comp cream used INSIDE the vignette (skeleton bones, notch/border
    /// strokes, card face). A fixed comp value, not a theme role: the device
    /// depicts the same screen in both modes.
    private var vignetteCream: Color { TitheColors.flowCream }

    var body: some View {
        ZStack {
            theme.deviceBg

            switch step {
            case .screenTime:
                screenTimeFace
            case .notifications:
                notificationsFace
            case .health:
                healthFace
            }

            // Pill notch (comp: 58x16 radius 10, border cream-30, top 13).
            VStack {
                RoundedRectangle(cornerRadius: PermissionsMetrics.notchRadius, style: .continuous)
                    .strokeBorder(vignetteCream.opacity(0.30), lineWidth: 1)
                    .frame(
                        width: PermissionsMetrics.notchSize.width,
                        height: PermissionsMetrics.notchSize.height
                    )
                    .padding(.top, PermissionsMetrics.notchTop)
                Spacer()
            }
        }
        .frame(
            width: PermissionsMetrics.deviceSize.width,
            height: PermissionsMetrics.deviceSize.height
        )
        .clipShape(RoundedRectangle(cornerRadius: PermissionsMetrics.deviceRadius, style: .continuous))
        .overlay(
            // Comp: 1px border cream-30 + espresso inset hairline cream-12.
            RoundedRectangle(cornerRadius: PermissionsMetrics.deviceRadius, style: .continuous)
                .strokeBorder(vignetteCream.opacity(0.30), lineWidth: 1)
        )
        // Comp espresso deviceShadow: 0 26px 54px rgba(0,0,0,0.5).
        .shadow(color: Color.black.opacity(0.5), radius: 27, x: 0, y: 26)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    private var accessibilitySummary: String {
        switch step {
        case .screenTime:
            return "A phone with its apps shielded behind the Tithe mark"
        case .notifications:
            return "A lock screen showing a Tithe session reminder"
        case .health:
            return "A heart tile with steps counting toward the unlock"
        }
    }

    // MARK: Screen Time — skeleton behind the shield overlay

    private var screenTimeFace: some View {
        ZStack {
            // App skeleton (comp: cream bones at 0.20, left/right 16, top 48).
            VStack(alignment: .leading, spacing: 11) {
                HStack(spacing: 9) {
                    Circle()
                        .fill(vignetteCream)
                        .frame(width: 26, height: 26)
                    VStack(alignment: .leading, spacing: 5) {
                        skeletonBar(width: 74, height: 8)
                        skeletonBar(width: 48, height: 7)
                    }
                }
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(vignetteCream)
                    .frame(height: 132)
                VStack(alignment: .leading, spacing: 6) {
                    skeletonBar(width: nil, height: 8)
                    skeletonBar(width: 103, height: 8) // comp: 60% of 172
                }
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(vignetteCream)
                    .frame(height: 92)
            }
            .opacity(0.20)
            .padding(.horizontal, 16)
            .padding(.top, 48)
            .frame(maxHeight: .infinity, alignment: .top)

            // Shield overlay. Comp: rgba(20,14,12,0.93) — a near-espresso
            // value R8's letter does not enumerate; R8-SPIRIT recolor to the
            // #1E1515 anchor at the comp's exact alpha (imagery-lane
            // precedent, judgment flagged).
            TitheColors.espressoDeep.opacity(0.93)

            // Blue mark + wordmark (comp: mark 62pt wide, wordmark 132pt,
            // gap 22, both #A8C8E6 — the shipped shield's own lockup).
            VStack(spacing: 22) {
                PermVignetteBrandAsset(
                    name: "Monogram",
                    contentSize: CGSize(width: 504, height: 310),
                    targetWidth: 62
                )
                .foregroundColor(TitheColors.skye)

                PermVignetteBrandAsset(
                    name: "Wordmark",
                    contentSize: CGSize(width: 597, height: 75),
                    targetWidth: 132
                )
                .foregroundColor(TitheColors.skye)
            }
        }
    }

    private func skeletonBar(width: CGFloat?, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(vignetteCream)
            .frame(height: height)
            .frame(maxWidth: width ?? .infinity, alignment: .leading)
    }

    // MARK: Notifications — lock screen with the session-reminder mock

    private var notificationsFace: some View {
        ZStack(alignment: .top) {
            // Top bloom (comp: radial 120%x80% at 50% 0%, skye 0.20 → clear,
            // height 220).
            RadialGradient(
                colors: [TitheColors.skye.opacity(0.20), TitheColors.skye.opacity(0)],
                center: .top,
                startRadius: 0,
                endRadius: 176
            )
            .frame(height: 220)
            .frame(maxHeight: .infinity, alignment: .top)

            VStack(spacing: 0) {
                Text("Wednesday, 14 August")
                    .font(TitheTypography.flowMockDate)
                    .foregroundColor(vignetteCream.opacity(0.72))
                    .padding(.top, 50)

                Text("2:41")
                    .font(TitheTypography.flowMockTime)
                    .tracking(52 * -0.02)
                    .foregroundColor(vignetteCream)

                notificationCard
                    .padding(.top, 26)
                    .padding(.horizontal, 13)

                Spacer()
            }
        }
    }

    private var notificationCard: some View {
        HStack(alignment: .top, spacing: 10) {
            // App icon tile: espresso with the blue mini-mark.
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(TitheColors.espressoDeep)
                .frame(width: 28, height: 28)
                .overlay {
                    PermVignetteBrandAsset(
                        name: "Monogram",
                        contentSize: CGSize(width: 504, height: 310),
                        targetWidth: 17
                    )
                    .foregroundColor(TitheColors.skye)
                }

            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(CopyBank.Permissions.Vignette.notificationTitle)
                        .font(TitheTypography.flowMockTitle)
                        .foregroundColor(TitheColors.espressoDeep)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text("now")
                        .font(TitheTypography.flowMockMeta)
                        .foregroundColor(TitheColors.espressoDeep.opacity(0.45))
                }

                Text(CopyBank.Permissions.Vignette.notificationBody)
                    .font(TitheTypography.flowMockBody)
                    .lineSpacing(2)
                    .foregroundColor(TitheColors.espressoDeep.opacity(0.72))
            }
        }
        .padding(11)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(vignetteCream.opacity(0.90))
        )
    }

    // MARK: Health — heart tile over the bloom

    private var healthFace: some View {
        ZStack {
            // Center bloom (comp: radial 62%x46% at 50% 56% over a 290-high
            // band from y 40; skye 0.42 → 0.12 → clear).
            RadialGradient(
                stops: [
                    .init(color: TitheColors.skye.opacity(0.42), location: 0),
                    .init(color: TitheColors.skye.opacity(0.12), location: 0.52),
                    .init(color: TitheColors.skye.opacity(0), location: 1),
                ],
                center: .center,
                startRadius: 0,
                endRadius: 126
            )
            .scaleEffect(x: 1, y: 0.66)
            .offset(y: -3)

            VStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(vignetteCream)
                    .frame(width: 70, height: 70)
                    .overlay {
                        Image(systemName: "heart.fill")
                            .font(TitheTypography.iconHero)
                            .foregroundColor(TitheColors.rouge)
                    }
                    .shadow(color: Color.black.opacity(0.34), radius: 17, x: 0, y: 14)
                    .padding(.top, 134)

                Spacer()

                Text(CopyBank.Permissions.Vignette.healthCaption)
                    .font(TitheTypography.flowFootnote)
                    .lineSpacing(3)
                    .multilineTextAlignment(.center)
                    .foregroundColor(vignetteCream.opacity(0.72))
                    .padding(.bottom, 34)
            }
        }
    }
}

// MARK: - PermVignetteBrandAsset

/// Renders one of the official 1080-square brand SVGs so its CENTERED glyph
/// lands at an exact width, clipped to the glyph's own content box — the
/// splash lane's `CroppedBrandAsset` construction (named distinctly so the
/// two private types cannot collide at merge). Template-rendered; tint via
/// `.foregroundColor`. Never redraw the mark (house law).
private struct PermVignetteBrandAsset: View {
    let name: String
    /// The glyph's bounding box in SVG units (from the comp's viewBox crop).
    let contentSize: CGSize
    /// Rendered width of the glyph itself, in points.
    let targetWidth: CGFloat

    /// Both official assets ship on a 1080-square canvas, glyph centered.
    private static let assetCanvasSide: CGFloat = 1080

    var body: some View {
        let scale = targetWidth / contentSize.width
        let canvas = Self.assetCanvasSide * scale
        Image(name)
            .renderingMode(.template)
            .resizable()
            .frame(width: canvas, height: canvas)
            .frame(width: targetWidth, height: contentSize.height * scale)
            .clipped()
            .accessibilityHidden(true)
    }
}

#Preview("Screen Time") {
    ZStack {
        TitheColors.espressoDeep.ignoresSafeArea()
        PermissionsDeviceVignette(step: .screenTime, theme: .espresso)
    }
}

#Preview("Notifications") {
    ZStack {
        TitheColors.espressoDeep.ignoresSafeArea()
        PermissionsDeviceVignette(step: .notifications, theme: .espresso)
    }
}

#Preview("Health") {
    ZStack {
        TitheColors.espressoDeep.ignoresSafeArea()
        PermissionsDeviceVignette(step: .health, theme: .espresso)
    }
}
