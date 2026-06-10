import SwiftUI

// MARK: - AuditCommitmentView

/// Final sub-step of the audit (design step 3, suede): commitment review.
/// Generated commitments grouped by platform as suede pills (all selected by
/// default); red Continue completes the audit.
/// Copy: CopyBank.AlgorithmAudit (approved) — title + subtitle.
struct AuditCommitmentView: View {

    @ObservedObject var auditService: AuditService
    let onComplete: ([SchemaV1.AuditCommitment]) -> Void

    @State private var selectedCommitments: Set<UUID> = []
    @State private var isGenerating = true
    @State private var generatedCommitments: [SchemaV1.AuditCommitment] = []

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer().frame(height: 96)

            Text(CopyBank.AlgorithmAudit.commitmentTitle)
                .font(Font.custom("Figtree-ExtraBold", size: 27, relativeTo: .title))
                .tracking(-0.7)
                .foregroundStyle(TitheColors.espressoDeep)
                .accessibilityAddTraits(.isHeader)

            Text(CopyBank.AlgorithmAudit.commitmentSubtitle)
                .font(TitheTypography.suedeSub)
                .foregroundStyle(TitheColors.ink70)
                .lineSpacing(6)
                .padding(.top, 8)
                .fixedSize(horizontal: false, vertical: true)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    if isGenerating {
                        // Skeleton shimmer while generating
                        VStack(spacing: 8) {
                            ForEach(0..<3, id: \.self) { _ in
                                SkeletonRow()
                            }
                        }
                        .padding(.top, 4)
                    } else if generatedCommitments.isEmpty {
                        // Empty state
                        Text("No commitments generated.")
                            .font(TitheTypography.suedeSub)
                            .foregroundStyle(TitheColors.ink70)
                            .padding(.top, 12)
                    } else {
                        // Commitments grouped by platform
                        let grouped = groupedCommitments()
                        ForEach(grouped.keys.sorted(by: { $0.rawValue < $1.rawValue }), id: \.self) { platform in
                            if let commitments = grouped[platform] {
                                VStack(alignment: .leading, spacing: 8) {
                                    // Platform kicker
                                    Text(platform.displayName)
                                        .font(TitheTypography.suedeKicker)
                                        .tracking(3.2)
                                        .textCase(.uppercase)
                                        .foregroundStyle(TitheColors.ink45)
                                        .padding(.top, 14)
                                        .accessibilityAddTraits(.isHeader)

                                    ForEach(commitments, id: \.id) { commitment in
                                        AuditPill(
                                            label: commitment.actionDescription,
                                            isSelected: selectedCommitments.contains(commitment.id),
                                            onTap: { toggleCommitment(commitment) }
                                        )
                                        .accessibilityLabel("\(commitment.platform): \(commitment.actionDescription)")
                                        .accessibilityValue(selectedCommitments.contains(commitment.id) ? "Included" : "Excluded")
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.vertical, 2)
            }
            .padding(.top, 14)

            Spacer(minLength: 12)

            TitheSuedeCTA(title: "Continue", kind: .red) {
                handleContinue()
            }
            .accessibilityLabel("Complete audit with selected commitments")
            // Leaves room for the parent's "Skip for now" link below.
            .padding(.bottom, 72)
        }
        .padding(.horizontal, 22)
        .onAppear {
            generateCommitments()
        }
    }

    // MARK: - Private

    private func generateCommitments() {
        // Brief delay to show shimmer for visual continuity
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            let commitments = auditService.generateCommitments()
            generatedCommitments = commitments
            // All selected by default
            selectedCommitments = Set(commitments.map { $0.id })
            withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
                isGenerating = false
            }
        }
    }

    private func groupedCommitments() -> [AuditPlatform: [SchemaV1.AuditCommitment]] {
        var grouped: [AuditPlatform: [SchemaV1.AuditCommitment]] = [:]
        for commitment in generatedCommitments {
            guard let platform = AuditPlatform(rawValue: commitment.platform) else { continue }
            grouped[platform, default: []].append(commitment)
        }
        return grouped
    }

    private func toggleCommitment(_ commitment: SchemaV1.AuditCommitment) {
        TitheHaptics.selection()
        if selectedCommitments.contains(commitment.id) {
            selectedCommitments.remove(commitment.id)
        } else {
            selectedCommitments.insert(commitment.id)
        }
    }

    private func handleContinue() {
        let selected = generatedCommitments.filter { selectedCommitments.contains($0.id) }
        onComplete(selected)
    }
}

// MARK: - SkeletonRow

private struct SkeletonRow: View {
    @State private var isAnimating = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        RoundedRectangle(cornerRadius: 25)
            .fill(TitheColors.suedeFace.opacity(0.55))
            .frame(height: 50)
            // Reduce Motion: hold the skeleton at a fixed mid-opacity rather than
            // a forever-repeating pulse. The shimmer is decorative; users with
            // vestibular sensitivity or attention triggers should not have a
            // perpetually animating element on screen while content loads.
            .opacity(reduceMotion ? 0.6 : (isAnimating ? 0.4 : 0.8))
            .animation(
                reduceMotion ? .none : .easeInOut(duration: 1.0).repeatForever(autoreverses: true),
                value: isAnimating
            )
            .onAppear {
                guard !reduceMotion else { return }
                isAnimating = true
            }
    }
}
