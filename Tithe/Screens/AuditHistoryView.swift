import SwiftUI

// MARK: - AuditHistoryView

/// Displays completed audits in reverse chronological order.
/// Each row shows the completion date, platform count, and commitment completion ratio.
/// Tapping a row navigates to the audit detail view.
struct AuditHistoryView: View {

    @ObservedObject var auditService: AuditService

    private var audits: [SchemaV4.AlgorithmAudit] {
        auditService.fetchAuditHistory()
    }

    var body: some View {
        ZStack {
            TitheColors.background.ignoresSafeArea()

            if audits.isEmpty {
                VStack(spacing: 16) {
                    Text(CopyBank.AlgorithmAudit.noAuditsYet)
                        .font(TitheTypography.bodyMedium)
                        .foregroundStyle(TitheColors.secondaryText)
                }
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 16) {
                        ForEach(audits, id: \.id) { audit in
                            NavigationLink {
                                AuditDetailView(audit: audit, auditService: auditService)
                            } label: {
                                AuditHistoryRow(audit: audit)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
                }
            }
        }
        .navigationTitle(CopyBank.AlgorithmAudit.historyTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - AuditHistoryRow

private struct AuditHistoryRow: View {
    let audit: SchemaV4.AlgorithmAudit

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var platformCount: Int {
        // Re-identify platforms from the persisted legacy question texts —
        // correct for both 4-question (pre-V1.1) and 7-question audits.
        let platforms = Set(audit.responses.compactMap {
            AuditQuestionBank.platform(forQuestionText: $0.questionText)
        })
        return max(1, platforms.count)
    }

    private var completedCommitmentCount: Int {
        audit.commitments.filter { $0.isCompleted }.count
    }

    private var totalCommitmentCount: Int {
        audit.commitments.count
    }

    private var usesVerticalLayout: Bool {
        dynamicTypeSize >= .accessibility3
    }

    var body: some View {
        HStack {
            if usesVerticalLayout {
                verticalContent
            } else {
                horizontalContent
            }

            Spacer(minLength: 8)

            Image(systemName: "chevron.right")
                .font(TitheTypography.iconBadge)
                .foregroundStyle(TitheColors.secondaryText)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(TitheColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(TitheColors.parchment.opacity(TitheOpacity.medium), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityDescription)
    }

    private var horizontalContent: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(audit.completedAt, style: .date)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheColors.primaryText)

            HStack(spacing: 12) {
                Text("\(platformCount) platform\(platformCount == 1 ? "" : "s")")
                    .font(TitheTypography.captionLarge)
                    .foregroundStyle(TitheColors.secondaryText)

                if totalCommitmentCount > 0 {
                    Text("\(completedCommitmentCount) of \(totalCommitmentCount) commitments kept")
                        .font(TitheTypography.captionLarge)
                        .foregroundStyle(TitheColors.secondaryText)
                }
            }
        }
    }

    private var verticalContent: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(audit.completedAt, style: .date)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheColors.primaryText)

            Text("\(platformCount) platform\(platformCount == 1 ? "" : "s")")
                .font(TitheTypography.captionLarge)
                .foregroundStyle(TitheColors.secondaryText)

            if totalCommitmentCount > 0 {
                Text("\(completedCommitmentCount) of \(totalCommitmentCount) commitments kept")
                    .font(TitheTypography.captionLarge)
                    .foregroundStyle(TitheColors.secondaryText)
            }
        }
    }

    /// Cached — allocating a DateFormatter per row render is the classic
    /// list-scroll tax (same fix as StartingSchedule's shared formatter).
    private static let rowDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        return formatter
    }()

    private var accessibilityDescription: String {
        let dateString = Self.rowDateFormatter.string(from: audit.completedAt)

        var description = "\(dateString). \(platformCount) platform\(platformCount == 1 ? "" : "s")."
        if totalCommitmentCount > 0 {
            description += " \(completedCommitmentCount) of \(totalCommitmentCount) commitments kept."
        }
        return description
    }
}

// MARK: - ClarityHomeView (designer boards: Clarity tab home)
//
// The Clarity tab's landing surface: audit entry, goals, patterns. Composes
// existing surfaces only — AuditRetakeView (fullScreenCover, reads services
// from the environment) and DashboardHabitCard (self-contained goals card).
// Temporary file home: rides here pending the post-demo file-organization
// pass so tonight's build adds no new project-file entries.

struct ClarityHomeView: View {
    @State private var showAudit = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: TitheSpacing.xxl) {

                // Attention audit entry (board: "Where are you spending your attention?")
                VStack(alignment: .leading, spacing: TitheSpacing.sm) {
                    Text("Where are you spending your attention?")
                        .font(TitheTypography.headlineSmall)
                        .foregroundColor(TitheColors.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Six questions. Your answers shape what happens next.")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                    SolidPill(title: "Begin the Audit") { showAudit = true }
                        .padding(.top, TitheSpacing.sm)
                }
                .padding(TitheSpacing.xl)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(TitheColors.surface)
                .cornerRadius(TitheRadius.md)

                // Goals (board: "What are you building towards?")
                DashboardHabitCard()

                // Patterns (board: "When your attention moves.")
                VStack(alignment: .leading, spacing: TitheSpacing.sm) {
                    Text("When your attention moves.")
                        .font(TitheTypography.headlineSmall)
                        .foregroundColor(TitheColors.primaryText)
                    Text("Patterns surface after a week of sessions. Come back then.")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(TitheSpacing.xl)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(TitheColors.surface)
                .cornerRadius(TitheRadius.md)
            }
            .padding(.horizontal, TitheSpacing.xxl)
            .padding(.top, TitheSpacing.md)
            .padding(.bottom, TitheSpacing.bottom)
        }
        .background(TitheColors.background.ignoresSafeArea())
        .navigationTitle(CopyBank.Redesign.Navigation.clarityTab)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showAudit) {
            AuditRetakeView()
                .titheTypeCeiling()
        }
    }
}
