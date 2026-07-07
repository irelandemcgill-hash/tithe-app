import SwiftUI
import SwiftData
import FamilyControls

// MARK: - AuditDetailView

/// Displays a single completed audit in full detail.
/// Shows per-platform sections with questions, recorded responses,
/// and toggleable commitment completion status.
struct AuditDetailView: View {

    let audit: SchemaV4.AlgorithmAudit
    @ObservedObject var auditService: AuditService

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 6) {
                    Text(audit.completedAt, style: .date)
                        .font(TitheTypography.headlineSmall)
                        .foregroundStyle(TitheColors.primaryText)

                    Text("\(platformNames.count) platform\(platformNames.count == 1 ? "" : "s") audited")
                        .font(TitheTypography.bodySmall)
                        .foregroundStyle(TitheColors.secondaryText)
                }
                .padding(.top, 8)

                // Per-platform sections
                ForEach(platformNames, id: \.self) { platformName in
                    platformSection(platformName)
                }

                // Audit-wide signals (universal questions, asked per platform)
                if !universalResponses.isEmpty {
                    universalSection
                }

                Spacer(minLength: 40)
            }
            .padding(.horizontal, 24)
        }
        .background(TitheColors.background.ignoresSafeArea())
        .navigationTitle("Audit Detail")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Platform Grouping

    /// Unique platform names derived from the commitments, preserving the audit order.
    private var platformNames: [String] {
        var seen = Set<String>()
        var names: [String] = []
        for commitment in audit.commitments {
            if seen.insert(commitment.platform).inserted {
                names.append(commitment.platform)
            }
        }
        // If no commitments, fall back to response-based platform detection
        if names.isEmpty {
            for response in audit.responses {
                // Group responses by question text patterns — each platform has 4 questions
                // Use the commitment platform field if available
            }
        }
        return names
    }

    private func responsesForPlatform(_ platformName: String) -> [SchemaV4.AuditResponse] {
        // Responses don't carry a platform field directly.
        // Match by looking up which LEGACY questions belong to this platform
        // via AuditQuestionBank. The universal questions share one questionText
        // across every platform, so they are excluded here and rendered once
        // in the audit-wide section instead of duplicated per platform.
        guard let platform = AuditPlatform(rawValue: platformName) else { return [] }
        let platformQuestionTexts = Set(AuditQuestionBank.legacyQuestions(for: platform).map { $0.questionText })
        return audit.responses.filter { platformQuestionTexts.contains($0.questionText) }
    }

    /// Universal (audit-wide) responses, deduplicated on (question, answer) —
    /// the same question is answered once per platform. `id` is the composite
    /// so two different answers to the same question both render.
    private var universalResponses: [(id: String, questionText: String, responseText: String)] {
        var seen = Set<String>()
        var pairs: [(id: String, questionText: String, responseText: String)] = []
        for response in audit.responses where AuditQuestionBank.key(forQuestionText: response.questionText) != nil {
            let dedupeKey = response.questionText + "|" + response.responseText
            if seen.insert(dedupeKey).inserted {
                pairs.append((dedupeKey, response.questionText, response.responseText))
            }
        }
        return pairs
    }

    private func commitmentsForPlatform(_ platformName: String) -> [SchemaV4.AuditCommitment] {
        audit.commitments.filter { $0.platform == platformName }
    }

    // MARK: - Platform Section

    @ViewBuilder
    private func platformSection(_ platformName: String) -> some View {
        let displayName = AuditPlatform(rawValue: platformName)?.displayName ?? platformName
        let responses = responsesForPlatform(platformName)
        let commitments = commitmentsForPlatform(platformName)

        VStack(alignment: .leading, spacing: 12) {
            // Platform header
            Text(displayName)
                .font(TitheTypography.subtitleMedium)
                .foregroundStyle(TitheColors.secondaryText)
                .accessibilityAddTraits(.isHeader)

            // Questions and responses
            if !responses.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(responses, id: \.id) { response in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(response.questionText)
                                .font(TitheTypography.bodySmall)
                                .foregroundStyle(TitheColors.primaryText)
                                .fixedSize(horizontal: false, vertical: true)

                            Text(response.responseText)
                                .font(TitheTypography.captionLarge)
                                .foregroundStyle(TitheColors.secondaryText)
                                .italic()
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(TitheColors.surface)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(TitheColors.parchment.opacity(TitheOpacity.medium), lineWidth: 1)
                )
            }

            // Commitments (if any)
            if !commitments.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(commitments, id: \.id) { commitment in
                        CommitmentToggleRow(commitment: commitment, auditService: auditService)

                        if commitment.id != commitments.last?.id {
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
        }
    }

    // MARK: - Universal Section

    private var universalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Across platforms")
                .font(TitheTypography.subtitleMedium)
                .foregroundStyle(TitheColors.secondaryText)
                .accessibilityAddTraits(.isHeader)

            VStack(alignment: .leading, spacing: 12) {
                ForEach(universalResponses, id: \.id) { pair in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(pair.questionText)
                            .font(TitheTypography.bodySmall)
                            .foregroundStyle(TitheColors.primaryText)
                            .fixedSize(horizontal: false, vertical: true)

                        Text(pair.responseText)
                            .font(TitheTypography.captionLarge)
                            .foregroundStyle(TitheColors.secondaryText)
                            .italic()
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(TitheColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(TitheColors.parchment.opacity(TitheOpacity.medium), lineWidth: 1)
            )
        }
    }
}

// MARK: - CommitmentToggleRow

/// One prior commitment as a completion toggle. Shared by AuditDetailView and
/// the check-in sheet (AuditCheckInView).
///
/// Block-list commitments ("Add [platform] to your Tithe block list") do not
/// complete on a bare tap: tapping presents the system FamilyActivityPicker
/// pre-loaded with the user's default block list; the selection persists to
/// `AppGroup.Keys.blockedAppsData` on dismiss and only then does the
/// commitment mark complete.
struct CommitmentToggleRow: View {
    let commitment: SchemaV4.AuditCommitment
    @ObservedObject var auditService: AuditService

    @State private var isCompleted: Bool
    @State private var saveError = false
    @State private var showBlockPicker = false
    @State private var blockSelection = FamilyActivitySelection()

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(commitment: SchemaV4.AuditCommitment, auditService: AuditService) {
        self.commitment = commitment
        self.auditService = auditService
        _isCompleted = State(initialValue: commitment.isCompleted)
    }

    var body: some View {
        Button(action: toggleCompletion) {
            HStack(spacing: 12) {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(isCompleted ? TitheColors.interactive : TitheColors.parchment)

                VStack(alignment: .leading, spacing: 2) {
                    Text(commitment.actionDescription)
                        .font(TitheTypography.bodySmall)
                        .foregroundStyle(isCompleted ? TitheColors.secondaryText : TitheColors.primaryText)
                        .strikethrough(isCompleted)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if isCompleted, let completedAt = commitment.completedAt {
                        Text(completedAt, style: .date)
                            .font(TitheTypography.captionLarge)
                            .foregroundStyle(TitheColors.secondaryText)
                    }

                    if saveError {
                        Text("Could not save. Try again.")
                            .font(TitheTypography.captionLarge)
                            .foregroundStyle(TitheColors.destructive)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(minHeight: 44)
        }
        .accessibilityLabel(commitment.actionDescription)
        .accessibilityValue(isCompleted ? "Completed" : "Not completed")
        .accessibilityHint(
            isBlockListRow && !isCompleted
                ? "Double tap to choose apps for your block list"
                : "Double tap to toggle completion"
        )
        .familyActivityPicker(isPresented: $showBlockPicker, selection: $blockSelection)
        .onChange(of: showBlockPicker) { _, isPresented in
            guard !isPresented else { return }
            saveBlockSelectionAndComplete()
        }
    }

    private var isBlockListRow: Bool {
        CommitmentGeneratorService.isBlockListCommitment(commitment)
    }

    private func toggleCompletion() {
        // Completing a block-list commitment means actually editing the block
        // list: open the picker; completion is marked after the save on dismiss.
        if !isCompleted, isBlockListRow {
            if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
               let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
                blockSelection = saved
            }
            showBlockPicker = true
            return
        }
        performToggle()
    }

    /// Persists the picker result to the default block list (same encode
    /// SessionSetupView uses), then marks the commitment complete.
    private func saveBlockSelectionAndComplete() {
        if let encoded = try? JSONEncoder().encode(blockSelection) {
            AppGroup.defaults.set(encoded, forKey: AppGroup.Keys.blockedAppsData)
        }
        performToggle()
    }

    private func performToggle() {
        let newState = !isCompleted
        saveError = false

        // Optimistic update
        withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
            isCompleted = newState
        }

        // Persist to model
        commitment.isCompleted = newState
        commitment.completedAt = newState ? Date() : nil

        // Save to SwiftData
        do {
            try commitment.modelContext?.save()
            if newState {
                TitheHaptics.tap()
            }
        } catch {
            // Revert on failure
            commitment.isCompleted = !newState
            commitment.completedAt = newState ? nil : Date()
            withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
                isCompleted = !newState
                saveError = true
            }
        }
    }
}
