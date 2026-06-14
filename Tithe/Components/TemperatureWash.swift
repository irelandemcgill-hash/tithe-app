import SwiftUI

// MARK: - The Temperature Wash (Dev Handoff Part 1, §4 — the signature animation)
//
// A single slow continuous temperature that tracks the money's journey across the
// session lifecycle, driven by APP STATE (not the navigation system):
//
//   blue (your world / Home) → blueDeep (focus / held session)
//     → cream (warm — value lands / Exit Confirm) → mist (settled record / Ledger)
//
// Implemented as an animatable full-bleed surface color the app animates between
// these four tokens (easeInOut 0.6 per change). Under Reduce Motion the four-tone
// LOGIC is kept (it carries meaning) but each change is instantaneous.

/// The four temperature phases of the money journey.
enum TempPhase: Equatable {
    case world    // pre-session / Home
    case focus    // held session
    case land     // value lands / Exit Confirm
    case settled  // the settled record / Ledger

    var color: Color {
        switch self {
        case .world:   return AppColor.blue
        case .focus:   return AppColor.blueDeep
        case .land:    return AppColor.cream
        case .settled: return AppColor.mist
        }
    }
}

extension View {
    /// Full-bleed temperature-wash background that animates between phases.
    /// Pass `reduceMotion` (from `@Environment(\.accessibilityReduceMotion)`)
    /// to make changes instantaneous while keeping the four-tone meaning.
    func temperatureWash(_ phase: TempPhase, reduceMotion: Bool = false) -> some View {
        background(
            phase.color
                .ignoresSafeArea()
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.6), value: phase)
        )
    }
}

// MARK: - Commitment cover (mockup: the espresso commitment register)

/// The dusk-espresso ground for the commitment covers (05.5 Path Made Concrete,
/// 06 The Deal) — a 168° espresso gradient with a soft cream radial glow top-right.
/// Spec: mockup AltPath055 / TheDeal.
struct CommitmentCover: View {
    var body: some View {
        ZStack {
            LinearGradient(
                stops: [
                    .init(color: Color(hex: "#34251F"), location: 0),
                    .init(color: Color(hex: "#271B1B"), location: 0.56),
                    .init(color: Color(hex: "#1D1413"), location: 1),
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

// MARK: - Breathing wash (§2.1 / §4)

/// The breathing gradient layered over the session cover image — two `blueDeep`
/// multiply layers gently scaling and shifting opacity on slow autoreversing
/// loops (9s and 11s). Exists ONLY in the active session; disabled entirely under
/// Reduce Motion (the static multiply wash remains for legibility/meaning).
///
/// Usage (Phase 2 SessionHoldView): ZStack { image; BreathingWash(); scrims; content }.
struct BreathingWash: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var breatheA = false
    @State private var breatheB = false

    var body: some View {
        ZStack {
            // Directional multiply wash — the primary "held focus" tone.
            LinearGradient(
                colors: [AppColor.blueDeep.opacity(0.92), AppColor.blueDeep.opacity(0.55)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .blendMode(.multiply)
            .scaleEffect(breatheA ? 1.06 : 1.0)
            .opacity(breatheA ? 0.92 : 1.0)

            // Radial light pool — origin ≈ 60% / 40%, a slower counter-rhythm.
            RadialGradient(
                colors: [AppColor.blueDeep.opacity(0.60), .clear],
                center: UnitPoint(x: 0.6, y: 0.4),
                startRadius: 12, endRadius: 520
            )
            .blendMode(.multiply)
            .scaleEffect(breatheB ? 1.05 : 1.0)
            .opacity(breatheB ? 0.94 : 1.0)
        }
        .ignoresSafeArea()
        .onAppear {
            guard !reduceMotion else { return } // static wash under Reduce Motion
            withAnimation(.easeInOut(duration: 9).repeatForever(autoreverses: true)) {
                breatheA = true
            }
            withAnimation(.easeInOut(duration: 11).repeatForever(autoreverses: true)) {
                breatheB = true
            }
        }
    }
}
