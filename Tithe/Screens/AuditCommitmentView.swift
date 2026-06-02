import SwiftUI

// MARK: - AuditCommitmentView

/// Final sub-step of the audit: commitment review.
/// Shows generated commitments grouped by platform. The user can deselect
/// commitments they do not want to keep. On continue, completes the audit.
struct AuditCommitmentView: View {

    @ObservedObject var auditService: AuditService
    let onComplete: ([SchemaV1.AuditCommitment]) -> Void

    @State private var selectedCommitments: Set<UUID> = []
    @State private var isGenerating = true
    @State private var generatedCommitments: [SchemaV1.AuditCommitment] = []

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Title
                VStack(spacing: 12) {
                    Text(CopyBank.AlgorithmAudit.commitmentTitle)
                        .font(TitheTypography.headlineMedium)
                        .foregroundStyle(TitheColors.primaryText)
                        .multilineTextAlignment(.center)

                    Text(CopyBank.AlgorithmAudit.commitmentSubtitle)
                        .font(TitheTypography.bodyMedium)
                        .foregroundStyle(TitheColors.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 80)

                if isGenerating {
                    // Skeleton shimmer while generating
                    VStack(spacing: 12) {
                        ForEach(0..<3, id: \.self) { _ in
                            SkeletonRow()
                        }
                    }
                    .padding(.top, 16)
                } else if generatedCommitments.isEmpty {
                    // Empty state
                    Text("No commitments generated.")
                        .font(TitheTypography.bodyMedium)
                        .foregroundStyle(TitheColors.secondaryText)
                        .padding(.top, 24)
                } else {
                    // Commitments grouped by platform
                    let grouped = groupedCommitments()
                    ForEach(grouped.keys.sorted(by: { $0.rawValue < $1.rawValue }), id: \.self) { platform in
                        if let commitments = grouped[platform] {
                            VStack(alignment: .leading, spacing: 8) {
                                // Platform header
                                Text(platform.displayName)
                                    .font(TitheTypography.subtitleMedium)
                                    .foregroundStyle(TitheColors.secondaryText)
                                    .padding(.top, 8)
                                    .accessibilityAddTraits(.isHeader)

                                // Commitment rows
                                ForEach(commitments, id: \.id) { commitment in
                                    CommitmentRow(
                                        commitment: commitment,
                                        isSelected: selectedCommitments.contains(commitment.id),
                                        onToggle: { toggleCommitment(commitment) }
                                    )
                                }
                            }
                        }
                    }
                }

                Spacer(minLength: 40)

                // Continue action
                Button(action: handleContinue) {
                    Text("Continue")
                        .font(TitheTypography.bodyMedium)
                        .foregroundStyle(TitheColors.interactive)
                }
                .accessibilityLabel("Complete audit with selected commitments")

                Spacer(minLength: 60)
            }
            .padding(.horizontal, 24)
        }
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

// MARK: - CommitmentRow

private struct CommitmentRow: View {
    let commitment: SchemaV1.AuditCommitment
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 12) {
                // Checkmark circle
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(isSelected ? TitheColors.interactive : TitheColors.parchment)

                Text(commitment.actionDescription)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(isSelected ? TitheColors.primaryText : TitheColors.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(minHeight: 44)
        }
        .accessibilityLabel("\(commitment.platform): \(commitment.actionDescription)")
        .accessibilityAddTraits(.isButton)
        .accessibilityValue(isSelected ? "Included" : "Excluded")
    }
}

// MARK: - SkeletonRow

private struct SkeletonRow: View {
    @State private var isAnimating = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(TitheColors.surface)
                .frame(width: 20, height: 20)

            RoundedRectangle(cornerRadius: 4)
                .fill(TitheColors.surface)
                .frame(height: 14)
        }
        .frame(minHeight: 44)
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
