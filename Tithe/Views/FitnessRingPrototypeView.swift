import SwiftUI

// MARK: - FitnessRingView
//
// PROTOTYPE ONLY — not final design (Bright Studios brief, task #88). The
// brief flags the fitness unlock screen as "the most complex screen in the
// app" and explicitly asks for a working prototype before visual design
// commits. This is a bare, unstyled ring so the interaction (live-updating
// fill, auto-unlock, no CTA) can be evaluated before Daniel designs the real
// screen — colors, typography, and layout here are placeholders, not a spec.
//
// Compound-goal rendering (two concentric rings, shown here) is one
// reasonable option, not a locked decision — the brief only describes a
// single ring and doesn't address this app's compound-goal feature at all.
struct FitnessRingView: View {
    let progress: FitnessRingProgress

    var body: some View {
        VStack(spacing: 24) {
            Text("PROTOTYPE — not final design")
                .font(.caption)
                .foregroundColor(.secondary)

            ZStack {
                ring(fraction: progress.primaryFraction, lineWidth: 14, diameter: 220, color: .blue)
                if let secondary = progress.secondaryFraction {
                    ring(fraction: secondary, lineWidth: 8, diameter: 160, color: .green)
                }
                VStack(spacing: 4) {
                    Text(progress.isFullyMet ? "Unlocked" : "Keep moving")
                        .font(.title2)
                    if progress.isFullyMet {
                        Text("Apps unlock automatically — no button needed")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Text(statusLine)
                .font(.footnote)
                .foregroundColor(.secondary)
        }
        .padding()
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            progress.isFullyMet
                ? "Goal met, apps unlocked"
                : "Fitness goal in progress, \(Int(progress.primaryFraction * 100)) percent"
        )
    }

    private var statusLine: String {
        var line = "Primary \(Int(progress.primaryFraction * 100))%"
        if let secondary = progress.secondaryFraction {
            line += " · Secondary \(Int(secondary * 100))%"
        }
        return line
    }

    private func ring(fraction: Double, lineWidth: CGFloat, diameter: CGFloat, color: Color) -> some View {
        ZStack {
            Circle().stroke(color.opacity(0.15), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.6), value: fraction)
        }
        .frame(width: diameter, height: diameter)
    }
}

// MARK: - FitnessRingPrototypeView
//
// Thin live-data wrapper — reads the real, already-polling
// FitnessConsequenceService and renders FitnessRingView from it. This is
// what would sit in the actual unlock flow; verified by compilation + the
// FitnessRingProgressTests service-construction tests rather than a static
// #Preview, since FitnessConsequenceService is @MainActor and needs a real
// running session to show anything meaningful.
struct FitnessRingPrototypeView: View {
    @ObservedObject var fitnessService: FitnessConsequenceService

    var body: some View {
        VStack(spacing: 16) {
            FitnessRingView(progress: FitnessRingProgress(service: fitnessService))
            #if DEBUG
            Button("Simulate a poll tick") {
                Task { await fitnessService.simulatePollTick() }
            }
            .buttonStyle(.bordered)
            #endif
        }
    }
}

// MARK: - Preview

#Preview("Single goal — 50%") {
    FitnessRingView(progress: FitnessRingProgress(currentPrimary: 4500, targetPrimary: 9000))
}

#Preview("Compound goal — primary met, secondary lagging") {
    FitnessRingView(progress: FitnessRingProgress(
        currentPrimary: 9000, targetPrimary: 9000,
        currentSecondary: 12, targetSecondary: 30
    ))
}

#Preview("Fully met — both goals") {
    FitnessRingView(progress: FitnessRingProgress(
        currentPrimary: 9000, targetPrimary: 9000,
        currentSecondary: 30, targetSecondary: 30
    ))
}
