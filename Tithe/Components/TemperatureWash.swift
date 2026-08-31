import SwiftUI

// NOTE (2026-07 audit): this file previously carried the "temperature wash"
// concept (TempPhase + temperatureWash() + BreathingWash) from the Dev
// Handoff — none of it was ever adopted by a screen and it was removed as
// dead code (recover from git if the concept returns). Only CommitmentCover,
// which IS live, remains; consider renaming the file at the next pbxproj touch.

// MARK: - Commitment cover (mockup: the espresso commitment register)

/// The dusk-espresso ground for the commitment covers (05.5 Path Made Concrete,
/// 06 Your Tithe) — a 168° espresso gradient with a soft cream radial glow top-right.
/// Spec: mockup AltPath055 / node 'theDeal'.
struct CommitmentCover: View {
    var body: some View {
        ZStack {
            LinearGradient(
                stops: [
                    .init(color: AppColor.espressoCoverTop, location: 0),
                    .init(color: AppColor.deepEspresso, location: 0.56),
                    .init(color: AppColor.espressoCoverBottom, location: 1),
                ],
                startPoint: .top, endPoint: .bottom
            )
            RadialGradient(
                colors: [AppColor.cream.opacity(0.07), .clear],
                center: UnitPoint(x: 0.75, y: 0.10),
                startRadius: 0, endRadius: 300
            )
        }
        .ignoresSafeArea()
    }
}

