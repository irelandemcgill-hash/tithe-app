import SwiftUI

// MARK: - DashboardAuditCard

/// Algorithm Audit status surfaced on the dashboard scroll.
///
/// Replaces the prior "audit lives in Settings, you have to know it's there"
/// affordance. The card renders one of three states based on persisted
/// audit history:
///
/// 1. **No audit yet** — observational prompt to take the audit. Tapping
///    presents `AuditRetakeView` via fullScreenCover.
/// 2. **Audit due** (≥ 30 days since last completion) — rouge-tinted
///    "Audit due" label with elapsed time. Tapping re-takes.
/// 3. **Current** (< 30 days since last completion) — quiet record of when
///    the audit was last completed plus a commitment-kept ratio derived
///    from the latest audit's commitments. Tapping navigates to
///    `AuditHistoryView` so the user can inspect prior audits in full.
///
/// Tone matches the rest of the dashboard: factual, observational,
/// no exclamations, no badges or flame icons. The card is dense with
/// restraint — it states what the audit is and where it stands.
struct DashboardAuditCard: View {

    @Environment(\.colorScheme) private var colorScheme

    let auditHistory: [SchemaV1.AlgorithmAudit]
    let daysSinceLastAudit: Int?
    let onTapTakeAudit: () -> Void
    let onTapViewHistory: () -> Void

    // MARK: - Body

    var body: some View {
        Button(action: { handleTap() }) {
            cardContent
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabelText)
        .accessibilityHint(accessibilityHintText)
    }

    // MARK: - Card Content

    @ViewBuilder
    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            headerRow
            primaryLine
            if let subtitle = subtitleText {
                Text(subtitle)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
    }

    // MARK: - Header Row

    private var headerRow: some View {
        HStack {
            Text("ALGORITHM AUDIT")
                .font(TitheTypography.captionLarge)
                .foregroundColor(headerForeground)
                .textCase(.uppercase)
                .tracking(1.5)

            Spacer()

            // Chevron is the only universal trailing affordance — the card
            // is tappable in all states. A "due" pill or count badge would
            // read as engagement decoration.
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(TitheColors.secondaryText.opacity(TitheOpacity.heavy))
                .accessibilityHidden(true)
        }
    }

    private var headerForeground: Color {
        switch state {
        case .due:
            return TitheColors.destructive
        case .noAudit, .current:
            return colorScheme == .dark
                ? TitheColors.skye.opacity(0.7)
                : TitheColors.rouge
        }
    }

    // MARK: - Primary Line

    @ViewBuilder
    private var primaryLine: some View {
        switch state {
        case .noAudit:
            Text("Audit the algorithms that shape your attention.")
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.primaryText)
                .fixedSize(horizontal: false, vertical: true)
        case .due:
            Text("Audit due.")
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.primaryText)
        case .current:
            Text(currentPrimaryText)
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.primaryText)
        }
    }

    private var currentPrimaryText: String {
        guard let days = daysSinceLastAudit else { return "Audited recently." }
        if days == 0 { return "Audited today." }
        if days == 1 { return "Audited yesterday." }
        return "Audited \(days) days ago."
    }

    // MARK: - Subtitle

    private var subtitleText: String? {
        switch state {
        case .noAudit:
            return "Surface the mechanics. Set commitments. Notice what changes."
        case .due:
            guard let days = daysSinceLastAudit else { return nil }
            return "Last completed \(days) days ago."
        case .current:
            guard let audit = auditHistory.first else { return nil }
            let commitments = audit.commitments
            guard !commitments.isEmpty else { return nil }
            let kept = commitments.filter(\.isCompleted).count
            let total = commitments.count
            let word = total == 1 ? "commitment" : "commitments"
            return "\(kept) of \(total) \(word) kept."
        }
    }

    // MARK: - Card Background

    private var cardBackground: some View {
        let shape = RoundedRectangle(cornerRadius: TitheRadius.lg)
        return Group {
            if colorScheme == .dark {
                shape
                    .fill(TitheColors.surface)
                    .overlay(
                        shape.strokeBorder(
                            state == .due
                                ? TitheColors.destructive.opacity(0.4)
                                : TitheColors.skye.opacity(0.08),
                            lineWidth: 1
                        )
                    )
            } else {
                shape
                    .fill(Color.white.opacity(TitheOpacity.heavy))
                    .overlay(
                        shape.strokeBorder(
                            state == .due
                                ? TitheColors.destructive.opacity(0.5)
                                : Color.black.opacity(0.04),
                            lineWidth: 1
                        )
                    )
            }
        }
    }

    // MARK: - State

    private enum State: Equatable {
        case noAudit
        case due
        case current
    }

    /// 30 days is the same threshold AuditService uses to schedule its
    /// behaviour-triggered check-in. Keeping them aligned avoids the
    /// confusing case where the card says "current" while the
    /// `shouldPromptBehaviourAudit()` returns true.
    private var state: State {
        if auditHistory.isEmpty { return .noAudit }
        if let days = daysSinceLastAudit, days >= 30 { return .due }
        return .current
    }

    // MARK: - Tap

    private func handleTap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        switch state {
        case .noAudit, .due:
            onTapTakeAudit()
        case .current:
            onTapViewHistory()
        }
    }

    // MARK: - Accessibility

    private var accessibilityLabelText: String {
        switch state {
        case .noAudit:
            return "Algorithm Audit. Not yet completed."
        case .due:
            let days = daysSinceLastAudit ?? 0
            return "Algorithm Audit due. Last completed \(days) days ago."
        case .current:
            let days = daysSinceLastAudit ?? 0
            let audit = auditHistory.first
            let kept = audit?.commitments.filter(\.isCompleted).count ?? 0
            let total = audit?.commitments.count ?? 0
            if total > 0 {
                return "Algorithm Audit. Last completed \(days) days ago. \(kept) of \(total) commitments kept."
            }
            return "Algorithm Audit. Last completed \(days) days ago."
        }
    }

    private var accessibilityHintText: String {
        switch state {
        case .noAudit, .due:
            return "Double tap to begin the audit"
        case .current:
            return "Double tap to view your audit history"
        }
    }
}

// MARK: - Preview

#Preview("No audit") {
    DashboardAuditCard(
        auditHistory: [],
        daysSinceLastAudit: nil,
        onTapTakeAudit: {},
        onTapViewHistory: {}
    )
    .padding(20)
    .background(TitheColors.background)
    .preferredColorScheme(.dark)
}
