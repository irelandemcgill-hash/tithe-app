import SwiftUI

// MARK: - LedgerView

/// Displays the user's consequence history, grouped by calendar day.
/// Satisfies CONS-06: user can view consequence history.
struct LedgerView: View {

    // MARK: - State

    @State private var records: [(String, [ConsequenceRecord])] = []

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.background
                .ignoresSafeArea()

            if records.isEmpty {
                emptyState
            } else {
                recordsList
            }
        }
        .navigationTitle("Tithe History")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            records = LedgerView.groupByDate(ConsequenceStore().loadAll())
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack {
            Spacer()
            Text("Your tithes will appear here.")
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, TitheSpacing.xl)
            Spacer()
        }
    }

    // MARK: - Records List

    private var recordsList: some View {
        ScrollView {
            VStack(spacing: TitheSpacing.lg) {
                ForEach(records, id: \.0) { (dateHeader, group) in
                    dateSection(header: dateHeader, group: group)
                }
            }
            .padding(.horizontal, TitheSpacing.lg)
            .padding(.top, TitheSpacing.md)
            .padding(.bottom, TitheSpacing.xl)
        }
    }

    // MARK: - Date Section

    private func dateSection(header: String, group: [ConsequenceRecord]) -> some View {
        VStack(alignment: .leading, spacing: TitheSpacing.sm) {
            Text(header.uppercased())
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .padding(.horizontal, TitheSpacing.xs)

            VStack(spacing: 0) {
                ForEach(Array(group.enumerated()), id: \.element.id) { index, record in
                    LedgerRowView(record: record)

                    if index < group.count - 1 {
                        Divider()
                            .background(TitheColors.divider)
                            .padding(.horizontal, TitheSpacing.lg)
                    }
                }
            }
            .background(TitheColors.surface)
            .cornerRadius(16)
        }
    }

    // MARK: - Grouping Logic (static for testability)

    /// Groups consequence records by calendar day, sorting groups newest-first
    /// and records within each group newest-first.
    ///
    /// - Parameter records: The flat array of consequence records to group.
    /// - Returns: An array of (formattedDateString, [ConsequenceRecord]) tuples,
    ///   sorted with the newest day first.
    static func groupByDate(_ records: [ConsequenceRecord]) -> [(String, [ConsequenceRecord])] {
        guard !records.isEmpty else { return [] }

        let calendar = Calendar.current

        // Group by start of day
        let grouped = Dictionary(grouping: records) { record in
            calendar.startOfDay(for: record.triggeredAt)
        }

        // Sort groups newest-first, sort records within group newest-first
        return grouped
            .sorted { $0.key > $1.key }
            .map { (dayDate, dayRecords) -> (String, [ConsequenceRecord]) in
                let sortedRecords = dayRecords.sorted { $0.triggeredAt > $1.triggeredAt }
                let label = dayDate.formatted(.dateTime.weekday(.wide).month(.wide).day())
                return (label, sortedRecords)
            }
    }
}

// MARK: - LedgerRowView

private struct LedgerRowView: View {

    let record: ConsequenceRecord

    var body: some View {
        HStack(alignment: .top, spacing: TitheSpacing.md) {
            // Method label (left)
            Text(record.method.ledgerLabel)
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.primaryText)

            Spacer()

            // Amount or goal (center/right)
            VStack(alignment: .trailing, spacing: 4) {
                Text(amountText)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.primaryText)

                // Outcome badge and time
                HStack(spacing: TitheSpacing.sm) {
                    Text(record.outcome.ledgerLabel)
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(record.outcome.ledgerColor)

                    // ACH transfer status badge — only shown for savings consequences with status
                    if record.method == .future, let transferStatus = record.transferStatus {
                        Text("ACH: \(transferStatus.capitalized)")
                            .font(TitheTypography.captionLarge)
                            .foregroundColor(transferStatus.achStatusColor)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(transferStatus.achStatusColor.opacity(TitheOpacity.light))
                            .cornerRadius(4)
                    }

                    Text(record.triggeredAt.formatted(date: .omitted, time: .shortened))
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.secondaryText)
                }
            }
        }
        .padding(.horizontal, TitheSpacing.lg)
        .padding(.vertical, TitheSpacing.md)
    }

    private var amountText: String {
        switch record.method {
        case .future, .cause:
            return String(format: "$%.2f", record.amountOrGoal)
        case .wellbeing:
            let goalDesc = goalDescription(for: record.goalType, amount: record.amountOrGoal)
            return goalDesc
        }
    }

    private func goalDescription(for goalType: FitnessGoalType?, amount: Double) -> String {
        switch goalType {
        case .steps:
            return "\(Int(amount).formatted()) steps"
        case .activeCalories:
            return "\(Int(amount).formatted()) cal"
        case .exerciseMinutes:
            return "\(Int(amount)) min"
        case .specificWorkout:
            return "\(Int(amount)) min workout"
        case nil:
            return "\(Int(amount)) goal"
        }
    }
}

// MARK: - ACH Status Color Extension

private extension String {
    /// Returns the appropriate color for an ACH transfer status string.
    var achStatusColor: Color {
        switch self.lowercased() {
        case "completed": return TitheColors.success
        case "failed":    return TitheColors.destructive
        default:          return TitheColors.secondaryText  // "pending" and unknown values
        }
    }
}

// MARK: - TitheMethod Extensions

extension TitheMethod {
    /// Human-readable label for display in the consequence ledger.
    var ledgerLabel: String {
        switch self {
        case .future:
            // Use the user's chosen destination type (Savings vs Investments)
            if let raw = AppGroup.defaults.string(forKey: AppGroup.Keys.destinationType),
               let dest = DestinationType(rawValue: raw) {
                return dest.label.capitalized
            }
            return "Savings"
        case .cause:     return "Charity"
        case .wellbeing: return "Fitness"
        }
    }
}

// MARK: - ConsequenceOutcome Extensions

extension ConsequenceOutcome {
    /// Human-readable label for display in the consequence ledger.
    var ledgerLabel: String {
        switch self {
        case .completed: return "Completed"
        case .owed:      return "Owed"
        case .pending:   return "In progress"
        case .expired:   return "Expired"
        }
    }

    /// Color for the outcome badge in the consequence ledger.
    var ledgerColor: Color {
        switch self {
        case .completed: return TitheColors.success
        case .owed:      return TitheColors.destructive
        case .pending:   return TitheColors.secondaryText
        case .expired:   return TitheColors.secondaryText
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        LedgerView()
            .preferredColorScheme(.dark)
    }
}
