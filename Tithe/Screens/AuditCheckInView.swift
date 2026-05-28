import SwiftUI

// MARK: - AuditCheckInView

/// Modal sheet surfaced by a 30-day notification or behaviour trigger.
/// Presents contextual copy explaining why a re-audit is suggested,
/// a summary of the last audit, and actions to retake or dismiss.
struct AuditCheckInView: View {

    @EnvironmentObject var auditService: AuditService
    @Environment(\.dismiss) private var dismiss

    let triggerReason: AuditService.CheckInTrigger

    @State private var showRetakeAudit = false

    var body: some View {
        ZStack {
            TitheColors.background.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer().frame(height: 40)

                // Header
                Text(headerText)
                    .font(TitheTypography.headlineSmall)
                    .foregroundStyle(TitheColors.primaryText)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                Text(subtitleText)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheColors.secondaryText)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                // Last audit summary
                if let lastAudit = auditService.fetchAuditHistory().first {
                    AuditSummaryCard(audit: lastAudit)
                        .padding(.top, 8)
                }

                Spacer()

                // Actions
                Button {
                    showRetakeAudit = true
                } label: {
                    Text(CopyBank.AlgorithmAudit.retakeAction)
                        .font(TitheTypography.bodyMedium)
                        .foregroundStyle(TitheColors.interactive)
                }
                .accessibilityLabel("Retake algorithm audit")

                Button {
                    auditService.recordBehaviourPromptDismissal()
                    dismiss()
                } label: {
                    Text("Not now")
                        .font(TitheTypography.bodySmall)
                        .foregroundStyle(TitheColors.secondaryText)
                }
                .accessibilityLabel("Dismiss check-in")
                .accessibilityHint("Will not prompt again today")

                Spacer().frame(height: 32)
            }
            .padding(.horizontal, 24)
        }
        .fullScreenCover(isPresented: $showRetakeAudit) {
            AuditRetakeView()
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: - Contextual Copy

    private var headerText: String {
        switch triggerReason {
        case .thirtyDays:
            return CopyBank.AlgorithmAudit.checkInRedirectHeader
        case .redirectIncrease:
            return CopyBank.AlgorithmAudit.checkInRedirectHeader
        case .newPlatform:
            return CopyBank.AlgorithmAudit.checkInNewPlatformHeader
        }
    }

    private var subtitleText: String {
        switch triggerReason {
        case .thirtyDays:
            return CopyBank.AlgorithmAudit.checkInPeriodicSubtitle
        case .redirectIncrease:
            return CopyBank.AlgorithmAudit.checkInRedirectSubtitle
        case .newPlatform:
            return CopyBank.AlgorithmAudit.checkInNewPlatformSubtitle
        }
    }
}

// MARK: - AuditSummaryCard

private struct AuditSummaryCard: View {
    let audit: SchemaV1.AlgorithmAudit

    private var platformCount: Int {
        max(1, audit.responses.count / 4)
    }

    private var completedCount: Int {
        audit.commitments.filter { $0.isCompleted }.count
    }

    private var totalCount: Int {
        audit.commitments.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(audit.completedAt, style: .date)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheColors.primaryText)

            HStack(spacing: 16) {
                Text("\(platformCount) platform\(platformCount == 1 ? "" : "s")")
                    .font(TitheTypography.captionLarge)
                    .foregroundStyle(TitheColors.secondaryText)

                if totalCount > 0 {
                    Text("\(completedCount) of \(totalCount) commitments kept")
                        .font(TitheTypography.captionLarge)
                        .foregroundStyle(TitheColors.secondaryText)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TitheColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(TitheColors.parchment.opacity(TitheOpacity.medium), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }
}
