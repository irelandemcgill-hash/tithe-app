import Foundation
import SwiftData
import FirebaseFunctions

// MARK: - AuditService

/// Manages the Algorithm Audit lifecycle: platform selection, question flow,
/// commitment generation, SwiftData persistence, and Firestore mirroring.
///
/// Pattern: ObservableObject with @Published properties and protocol-based DI,
/// matching SessionService and AuthService conventions.
///
/// SwiftData access: modelContext is injected via configure(modelContext:)
/// from TitheApp.init(), identical to AuthService.
@MainActor
final class AuditService: ObservableObject {

    // MARK: - Published State

    /// Platforms the user selected for this audit.
    @Published private(set) var selectedPlatforms: [AuditPlatform] = []

    /// Index into selectedPlatforms for the current platform being audited.
    @Published private(set) var currentPlatformIndex: Int = 0

    /// Index of the current question within the current platform (0-3).
    @Published private(set) var currentQuestionIndex: Int = 0

    /// All recorded responses, keyed by platform.
    @Published private(set) var responses: [AuditPlatform: [SchemaV4.AuditResponse]] = [:]

    /// Generated commitments from the completed audit.
    @Published private(set) var commitments: [SchemaV4.AuditCommitment] = []

    /// Whether an audit is currently in progress.
    @Published private(set) var isAuditInProgress: Bool = false

    // MARK: - Private State

    /// SwiftData model context, injected via configure(modelContext:).
    private var modelContext: ModelContext?

    // MARK: - Type Aliases

    /// Convenience alias for internal-only SwiftData model types.
    private typealias AlgorithmAudit = SchemaV4.AlgorithmAudit
    private typealias PlatformAudit = SchemaV1.PlatformAudit
    private typealias UserProfile = SchemaV4.UserProfile

    // MARK: - Configuration

    /// Called from TitheApp.init() after the ModelContainer is ready.
    /// Provides the main context used for audit persistence.
    func configure(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Computed Properties

    /// The platform currently being audited, or nil if the audit is not in progress.
    var currentPlatform: AuditPlatform? {
        guard isAuditInProgress,
              currentPlatformIndex < selectedPlatforms.count else { return nil }
        return selectedPlatforms[currentPlatformIndex]
    }

    /// The current question being presented, or nil if the audit is not in progress.
    var currentQuestion: AuditQuestion? {
        guard let platform = currentPlatform else { return nil }
        let questions = AuditQuestionBank.questions(for: platform)
        guard currentQuestionIndex < questions.count else { return nil }
        return questions[currentQuestionIndex]
    }

    /// Overall audit progress from 0.0 to 1.0.
    /// Calculated as (total questions answered) / (total questions across all selected platforms).
    var progress: Double {
        guard !selectedPlatforms.isEmpty else { return 0 }
        let answeredQuestions = responses.values.reduce(0) { $0 + $1.count }
        return Double(answeredQuestions) / Double(totalQuestions)
    }

    /// Total number of questions across all selected platforms.
    var totalQuestions: Int {
        selectedPlatforms.count * AuditQuestionBank.questionsPerPlatform
    }

    /// Number of questions answered so far.
    var answeredQuestions: Int {
        responses.values.reduce(0) { $0 + $1.count }
    }

    // MARK: - Audit Lifecycle

    /// Begins a new audit with the given platforms.
    ///
    /// - Parameter platforms: The platforms the user selected (1-7).
    func startAudit(platforms: [AuditPlatform]) {
        selectedPlatforms = platforms
        currentPlatformIndex = 0
        currentQuestionIndex = 0
        responses = [:]
        commitments = []
        isAuditInProgress = true
    }

    /// Records a response to the current question.
    ///
    /// - Parameters:
    ///   - questionText: The question text being answered.
    ///   - responseText: The user's selected response (one of the question's
    ///     responseOptions — the frequency scale for legacy questions, custom
    ///     options for the universal questions).
    func recordResponse(questionText: String, responseText: String) {
        guard let platform = currentPlatform else { return }

        let response = SchemaV4.AuditResponse(
            questionText: questionText,
            responseText: responseText
        )

        var platformResponses = responses[platform] ?? []

        // If re-answering (back navigation), replace the existing response at this index
        if currentQuestionIndex < platformResponses.count {
            platformResponses[currentQuestionIndex] = response
        } else {
            platformResponses.append(response)
        }

        responses[platform] = platformResponses
    }

    /// Advances to the next question.
    ///
    /// - Returns: `true` if there are more questions, `false` if all questions are done.
    func advanceToNextQuestion() -> Bool {
        guard isAuditInProgress else { return false }

        let questionsPerPlatform = AuditQuestionBank.questionsPerPlatform

        if currentQuestionIndex < questionsPerPlatform - 1 {
            // More questions for the current platform
            currentQuestionIndex += 1
            return true
        } else if currentPlatformIndex < selectedPlatforms.count - 1 {
            // Move to the next platform
            currentPlatformIndex += 1
            currentQuestionIndex = 0
            return true
        } else {
            // All questions answered
            return false
        }
    }

    /// Retreats to the previous question.
    ///
    /// - Returns: `true` if there is a previous question, `false` if at the very beginning.
    func retreatToPreviousQuestion() -> Bool {
        guard isAuditInProgress else { return false }

        if currentQuestionIndex > 0 {
            currentQuestionIndex -= 1
            return true
        } else if currentPlatformIndex > 0 {
            currentPlatformIndex -= 1
            currentQuestionIndex = AuditQuestionBank.questionsPerPlatform - 1 // last question of the previous platform
            return true
        } else {
            return false
        }
    }

    /// Generates commitments for all audited platforms based on recorded responses.
    ///
    /// - Returns: All generated commitments.
    func generateCommitments() -> [SchemaV4.AuditCommitment] {
        var allCommitments: [SchemaV4.AuditCommitment] = []

        for platform in selectedPlatforms {
            guard let platformResponses = responses[platform] else { continue }
            let platformCommitments = CommitmentGeneratorService.generateCommitments(
                for: platform,
                responses: platformResponses
            )
            allCommitments.append(contentsOf: platformCommitments)
        }

        commitments = allCommitments
        return allCommitments
    }

    /// Completes the audit: persists to SwiftData, links to UserProfile,
    /// creates PlatformAudit records, and mirrors aggregate data to Firestore.
    ///
    /// - Parameter selectedCommitments: The commitments the user chose to keep
    ///   (may be a subset of the generated commitments).
    /// Set when `completeAudit` built its object graph but `context.save()`
    /// failed. The next `completeAudit` call re-attempts the save on this
    /// existing graph instead of rebuilding (a rebuild would double-insert).
    private var pendingPersistAudit: AlgorithmAudit?

    /// Every model inserted for a pending (failed) persist, so `cancelAudit()`
    /// can remove them from the context — otherwise an unrelated later `save()`
    /// on the shared mainContext would silently commit the abandoned graph.
    private var pendingPersistInserts: [any PersistentModel] = []

    @discardableResult
    func completeAudit(selectedCommitments: [SchemaV4.AuditCommitment]? = nil) -> Bool {
        guard let context = modelContext else {
            TitheLog.audit.error("AuditService: modelContext not configured — audit not persisted")
            isAuditInProgress = false
            return false
        }

        let finalCommitments = selectedCommitments ?? commitments

        do {
            // Retry path: a previous save failed and the object graph is already
            // built, sitting unsaved in the context. Re-attempt the save rather
            // than rebuilding.
            let audit: AlgorithmAudit
            if let pending = pendingPersistAudit {
                audit = pending
            } else {
                // 1. Create AlgorithmAudit record
                let fresh = AlgorithmAudit(completedAt: Date())

                // 2. Attach all responses
                let allResponses = selectedPlatforms.flatMap { platform -> [SchemaV4.AuditResponse] in
                    responses[platform] ?? []
                }
                for response in allResponses {
                    response.audit = fresh
                    fresh.responses.append(response)
                }

                // 3. Attach selected commitments
                for commitment in finalCommitments {
                    commitment.audit = fresh
                    fresh.commitments.append(commitment)
                }

                // 4. Link to UserProfile
                let profileDescriptor = FetchDescriptor<UserProfile>()
                if let profile = try context.fetch(profileDescriptor).first {
                    fresh.userProfile = profile
                    profile.audits.append(fresh)
                }

                // 5. Insert the audit
                context.insert(fresh)
                pendingPersistInserts.append(fresh)

                // 6. Create PlatformAudit records for per-platform history queries
                for platform in selectedPlatforms {
                    let platformAudit = PlatformAudit(platform: platform.rawValue)
                    context.insert(platformAudit)
                    pendingPersistInserts.append(platformAudit)
                }

                audit = fresh
            }

            try context.save()
            pendingPersistAudit = nil
            pendingPersistInserts = []
            TitheLog.audit.info("AuditService: audit completed — \(self.selectedPlatforms.count) platforms, \(finalCommitments.count) commitments")

            // 7. Refresh the values fingerprint from the just-persisted audit.
            // Local only — fingerprint mirroring to Firestore is gated on
            // communityOptIn and lands with V2. The aggregate mirror below is
            // unchanged and carries no fingerprint fields.
            RedirectRecommendationEngine(modelContext: context).refreshValuesFingerprint()

            // 8. Mirror aggregate data to Firestore (non-blocking, non-fatal)
            mirrorToFirestore(audit: audit, platforms: selectedPlatforms, commitmentCount: finalCommitments.count)

            // 9. Snapshot current blocked apps for behaviour trigger comparison
            snapshotBlockedApps()

            // 10. Reset the 30-day check-in cadence (dashboard card, no push)
            scheduleAuditCheckIn()

        } catch {
            // A failed save previously discarded the user's entire audit
            // (responses + commitments, up to 7 platforms × 4 questions) with
            // only a log line — the UI proceeded as if it succeeded. Keep all
            // in-memory state AND the built graph so the caller can surface a
            // retry; state resets only on success or an explicit cancelAudit().
            TitheLog.audit.error("AuditService: SwiftData persist failed — \(error)")
            if pendingPersistAudit == nil {
                pendingPersistAudit = pendingPersistInserts
                    .compactMap { $0 as? AlgorithmAudit }
                    .first
            }
            return false
        }

        // Reset in-progress state (success path only — see catch above)
        isAuditInProgress = false
        selectedPlatforms = []
        currentPlatformIndex = 0
        currentQuestionIndex = 0
        responses = [:]
        commitments = []

        // Clear any persisted interruption state
        clearPersistedAuditState()
        return true
    }

    /// Cancels the current audit without persisting anything.
    func cancelAudit() {
        // Discard any failed-persist graph so the inserted models don't linger
        // in the shared mainContext and get committed by an unrelated later save.
        if !pendingPersistInserts.isEmpty, let context = modelContext {
            for model in pendingPersistInserts { context.delete(model) }
        }
        pendingPersistAudit = nil
        pendingPersistInserts = []
        isAuditInProgress = false
        selectedPlatforms = []
        currentPlatformIndex = 0
        currentQuestionIndex = 0
        responses = [:]
        commitments = []
        clearPersistedAuditState()
    }

    // MARK: - History

    /// Fetches all completed audits in reverse chronological order.
    func fetchAuditHistory() -> [SchemaV4.AlgorithmAudit] {
        guard let context = modelContext else {
            TitheLog.audit.error("AuditService: modelContext not configured — cannot fetch history")
            return []
        }

        do {
            var descriptor = FetchDescriptor<AlgorithmAudit>(
                sortBy: [SortDescriptor(\.completedAt, order: .reverse)]
            )
            descriptor.fetchLimit = 50
            return try context.fetch(descriptor)
        } catch {
            TitheLog.audit.error("AuditService: fetch history failed — \(error)")
            return []
        }
    }

    /// Fetches every prior commitment across all audits, newest first.
    /// Drives the check-in sheet's completion toggles: commitments are
    /// reviewed before any new questions are asked.
    func fetchAllCommitments() -> [SchemaV4.AuditCommitment] {
        guard let context = modelContext else {
            TitheLog.audit.error("AuditService: modelContext not configured — cannot fetch commitments")
            return []
        }

        do {
            let descriptor = FetchDescriptor<SchemaV4.AuditCommitment>(
                sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
            )
            return try context.fetch(descriptor)
        } catch {
            TitheLog.audit.error("AuditService: fetch commitments failed — \(error)")
            return []
        }
    }

    /// Returns the most recent audit completion date, or nil if no audits exist.
    func lastAuditDate() -> Date? {
        fetchAuditHistory().first?.completedAt
    }

    /// Returns the number of days since the last audit, or nil if no audits exist.
    func daysSinceLastAudit() -> Int? {
        guard let lastDate = lastAuditDate() else { return nil }
        return Calendar.current.dateComponents([.day], from: lastDate, to: Date()).day
    }

    // MARK: - Interruption Recovery

    /// Persists current audit progress to UserDefaults for interruption recovery.
    /// Called when the app enters background during an active audit.
    func persistAuditState() {
        guard isAuditInProgress else { return }

        let defaults = UserDefaults.standard
        let platformRawValues = selectedPlatforms.map { $0.rawValue }
        defaults.set(platformRawValues, forKey: Keys.selectedPlatforms)
        defaults.set(currentPlatformIndex, forKey: Keys.currentPlatformIndex)
        defaults.set(currentQuestionIndex, forKey: Keys.currentQuestionIndex)
        defaults.set(true, forKey: Keys.auditInProgress)

        // Encode responses
        var encodedResponses: [String: [[String: String]]] = [:]
        for (platform, platformResponses) in responses {
            encodedResponses[platform.rawValue] = platformResponses.map {
                ["questionText": $0.questionText, "responseText": $0.responseText]
            }
        }
        if let data = try? JSONEncoder().encode(encodedResponses) {
            defaults.set(data, forKey: Keys.responses)
        }
    }

    /// Restores audit state from UserDefaults after interruption.
    ///
    /// - Returns: `true` if state was restored, `false` if no saved state exists.
    @discardableResult
    func restoreAuditState() -> Bool {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: Keys.auditInProgress) else { return false }

        guard let platformRawValues = defaults.stringArray(forKey: Keys.selectedPlatforms) else {
            clearPersistedAuditState()
            return false
        }

        let platforms = platformRawValues.compactMap { AuditPlatform(rawValue: $0) }
        guard !platforms.isEmpty else {
            clearPersistedAuditState()
            return false
        }

        selectedPlatforms = platforms
        currentPlatformIndex = defaults.integer(forKey: Keys.currentPlatformIndex)
        currentQuestionIndex = defaults.integer(forKey: Keys.currentQuestionIndex)
        isAuditInProgress = true

        // Restore responses
        if let data = defaults.data(forKey: Keys.responses),
           let encodedResponses = try? JSONDecoder().decode([String: [[String: String]]].self, from: data) {
            var restoredResponses: [AuditPlatform: [SchemaV4.AuditResponse]] = [:]
            for (platformRaw, responseDicts) in encodedResponses {
                guard let platform = AuditPlatform(rawValue: platformRaw) else { continue }
                restoredResponses[platform] = responseDicts.compactMap { dict in
                    guard let questionText = dict["questionText"],
                          let responseText = dict["responseText"] else { return nil }
                    return SchemaV4.AuditResponse(questionText: questionText, responseText: responseText)
                }
            }
            responses = restoredResponses
        }

        return true
    }

    /// Clears persisted audit state from UserDefaults.
    func clearPersistedAuditState() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: Keys.selectedPlatforms)
        defaults.removeObject(forKey: Keys.currentPlatformIndex)
        defaults.removeObject(forKey: Keys.currentQuestionIndex)
        defaults.removeObject(forKey: Keys.responses)
        defaults.removeObject(forKey: Keys.auditInProgress)
    }

    // MARK: - Periodic Check-In Cadence

    /// Resets the 30-day periodic check-in cadence after an audit completes.
    ///
    /// The periodic check-in is a dashboard-card cadence, never a push:
    /// DashboardAuditCard renders "Audit due" once `daysSinceLastAudit() >= 30`,
    /// and the foreground behaviour check offers the dismissible sheet. This
    /// method only cancels the push notification older builds scheduled for
    /// the 30-day path so existing installs stop receiving it. Behaviour-
    /// triggered notifications, if any, are a separate path and unaffected.
    func scheduleAuditCheckIn() {
        NotificationService.shared.cancelAuditCheckIn()
    }

    // MARK: - Behaviour Triggers

    /// Checks if a behaviour-triggered audit prompt should surface.
    /// Called on app foreground. Returns false during active sessions.
    ///
    /// Conditions (all must be true):
    /// - At least 7 days since the last audit (no rapid re-prompting)
    /// - Not dismissed today
    /// - At least one trigger condition is met
    func shouldPromptBehaviourAudit() -> Bool {
        guard let days = daysSinceLastAudit(), days >= 7 else { return false }

        // Do not re-prompt if dismissed today
        if let dismissedAt = UserDefaults.standard.object(forKey: Keys.behaviourPromptDismissedAt) as? Date,
           Calendar.current.isDateInToday(dismissedAt) {
            return false
        }

        if hasRedirectRateIncreased() { return true }
        if hasNewBlockedPlatformSinceLastAudit() { return true }

        return false
    }

    /// Records that the behaviour prompt was dismissed.
    func recordBehaviourPromptDismissal() {
        UserDefaults.standard.set(Date(), forKey: Keys.behaviourPromptDismissedAt)
    }

    /// Determines which trigger caused the behaviour prompt.
    func determineTriggerReason() -> CheckInTrigger {
        if hasRedirectRateIncreased() { return .redirectIncrease }
        if hasNewBlockedPlatformSinceLastAudit() { return .newPlatform }
        return .thirtyDays
    }

    // MARK: - Check-In Trigger Type

    /// Reasons a check-in can surface.
    enum CheckInTrigger {
        case thirtyDays
        case redirectIncrease
        case newPlatform
    }

    // MARK: - Private Behaviour Checks

    /// Checks if the user's redirect rate has increased over the last 7 days
    /// compared to the 7 days before that. Trigger threshold: > 50% increase.
    private func hasRedirectRateIncreased() -> Bool {
        // Use AppGroup UserDefaults redirect counters if available.
        // This is a simplified check — full implementation would query SwiftData session history.
        let defaults = AppGroup.defaults
        let recentCount = defaults.integer(forKey: "tithe.audit.redirectCount.recent7d")
        let priorCount = defaults.integer(forKey: "tithe.audit.redirectCount.prior7d")

        guard priorCount > 0 else { return false }
        let increase = Double(recentCount - priorCount) / Double(priorCount)
        return increase > 0.5
    }

    /// Checks if a new app has been added to the Family Controls block list
    /// since the last audit was completed.
    private func hasNewBlockedPlatformSinceLastAudit() -> Bool {
        let defaults = UserDefaults.standard
        guard let snapshotData = defaults.data(forKey: Keys.lastAuditBlockedApps),
              let snapshot = try? JSONDecoder().decode(Set<String>.self, from: snapshotData) else {
            return false
        }

        // Compare to current blocked apps from AppGroup
        guard let currentData = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData) else {
            return false
        }

        // The blockedAppsData is FamilyActivitySelection encoded data.
        // A simple size comparison indicates change — full decode would require FamilyControls import.
        return currentData.count != snapshotData.count && currentData.count > snapshotData.count
    }

    /// Snapshots the current blocked apps for future comparison.
    private func snapshotBlockedApps() {
        if let currentData = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData) {
            UserDefaults.standard.set(currentData, forKey: Keys.lastAuditBlockedApps)
        }
    }

    // MARK: - Firestore Mirror

    /// Mirrors aggregate audit data to Firestore via Cloud Function.
    /// Non-blocking, non-fatal. No PII — only platform counts and commitment types.
    private func mirrorToFirestore(audit: AlgorithmAudit, platforms: [AuditPlatform], commitmentCount: Int) {
        let callable = Functions.functions().httpsCallable("recordAuditCompletion")
        let data: [String: Any] = [
            "platformCount": platforms.count,
            "platforms": platforms.map { $0.rawValue },
            "commitmentCount": commitmentCount,
            "completedAt": ISO8601DateFormatter().string(from: audit.completedAt),
        ]
        callable.call(data) { _, error in
            if let error = error {
                TitheLog.audit.error("AuditService: Firestore mirror failed — \(error)")
            }
        }
    }

    // MARK: - UserDefaults Keys

    private enum Keys {
        static let selectedPlatforms = "tithe.audit.selectedPlatforms"
        static let currentPlatformIndex = "tithe.audit.currentPlatformIndex"
        static let currentQuestionIndex = "tithe.audit.currentQuestionIndex"
        static let responses = "tithe.audit.responses"
        static let auditInProgress = "tithe.audit.inProgress"
        static let lastAuditBlockedApps = "tithe.audit.lastBlockedAppsSnapshot"
        static let behaviourPromptDismissedAt = "tithe.audit.behaviourPromptDismissedAt"
    }
}
