import SwiftUI

// MARK: - AuditCheckInView

/// Dismissible sheet surfaced by the periodic 30-day cadence (dashboard
/// card driven — never a push) or a behaviour trigger. Presents contextual
/// copy explaining why a re-audit is suggested, the user's prior commitments
/// as completion toggles BEFORE any new questions, and actions to retake or
/// dismiss. The retake (new questions) only begins from the explicit action.
struct AuditCheckInView: View {

    @EnvironmentObject var auditService: AuditService
    @Environment(\.dismiss) private var dismiss

    let triggerReason: AuditService.CheckInTrigger

    @State private var showRetakeAudit = false
    @State private var priorCommitments: [SchemaV4.AuditCommitment] = []

    var body: some View {
        ZStack {
            TitheColors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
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

                        // Prior commitments — reviewed before new questions.
                        if !priorCommitments.isEmpty {
                            commitmentsSection
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 16)
                }

                // Actions (pinned below the scroll). Both were bare ~20pt text
                // buttons — HIG minimum applied inside each hit region
                // (a11y batch item 8); visuals unchanged.
                VStack(spacing: 16) {
                    Button {
                        showRetakeAudit = true
                    } label: {
                        Text(CopyBank.AlgorithmAudit.retakeAction)
                            .font(TitheTypography.bodyMedium)
                            .foregroundStyle(TitheColors.interactive)
                            .frame(minHeight: TitheLayout.minTapTarget)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Retake algorithm audit")

                    Button {
                        auditService.recordBehaviourPromptDismissal()
                        dismiss()
                    } label: {
                        Text("Not now")
                            .font(TitheTypography.bodySmall)
                            .foregroundStyle(TitheColors.secondaryText)
                            .frame(minHeight: TitheLayout.minTapTarget)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Dismiss check-in")
                    .accessibilityHint("Will not prompt again today")
                }
                .padding(.top, 16)
                .padding(.bottom, 32)
                .padding(.horizontal, 24)
            }
        }
        .onAppear {
            priorCommitments = auditService.fetchAllCommitments()
        }
        .fullScreenCover(isPresented: $showRetakeAudit) {
            AuditRetakeView()
                .titheTypeCeiling()
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: - Commitments Section

    /// All prior commitments, newest first, as completion toggles. Reuses
    /// CommitmentToggleRow, so block-list commitments open the
    /// FamilyActivityPicker on completion.
    private var commitmentsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your commitments")
                .font(TitheTypography.captionLarge)
                .foregroundStyle(TitheColors.secondaryText)
                .textCase(.uppercase)
                .tracking(1.5)
                .accessibilityAddTraits(.isHeader)

            VStack(alignment: .leading, spacing: 0) {
                ForEach(priorCommitments, id: \.id) { commitment in
                    CommitmentToggleRow(commitment: commitment, auditService: auditService)

                    if commitment.id != priorCommitments.last?.id {
                        Divider()
                            .background(TitheColors.divider)
                            .padding(.horizontal, 16)
                    }
                }
            }
            .background(TitheColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(TitheColors.parchment.opacity(TitheOpacity.medium), lineWidth: 1)
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
    let audit: SchemaV4.AlgorithmAudit

    private var platformCount: Int {
        // Re-identify platforms from the persisted legacy question texts —
        // correct for both 4-question (pre-V1.1) and 7-question audits.
        let platforms = Set(audit.responses.compactMap {
            AuditQuestionBank.platform(forQuestionText: $0.questionText)
        })
        return max(1, platforms.count)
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
