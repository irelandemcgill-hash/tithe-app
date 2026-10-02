import Foundation
import SwiftData

// MARK: - RedirectRecommendation

/// A single session-start suggestion to redirect this session's consequence
/// to a different configured method. `rationale` is the one sentence shown
/// on the setup card.
struct RedirectRecommendation: Equatable {
    let method: TitheMethod
    let rationale: String
}

// MARK: - RedirectRecommendationEngine

/// Derives a redirect recommendation from the user's most recent audit
/// answers, their values fingerprint, and current context (staged calendar
/// event, time of day). Also owns the values fingerprint write path.
///
/// Shape: a thin @MainActor shell around pure static functions (`decide`,
/// `contextRationale`, `deriveFingerprint`) so the mapping rules are
/// unit-testable without SwiftData or the App Group.
///
/// Hard rules:
/// - Only recommends a method the user has configured: charity requires a
///   selected charity, savings requires a linked account, fitness requires
///   a non-zero benchmark. An unconfigured mapped method yields nil — never
///   a substitute.
/// - Never recommends the method already selected. Switching to what you
///   have is noise.
/// - Never fabricates signal. No audit answers and no fingerprint means nil.
@MainActor
final class RedirectRecommendationEngine {

    // MARK: - Copy

    /// User-facing copy, documented here because CopyBank is owned by another
    /// workstream. Brand voice: second person, short declarative sentences,
    /// no em dashes, no exclamation marks, never shaming.
    enum Copy {
        /// Verbatim rationale: comes for inspiration, leaves emptier.
        static let inspirationEmptier = "Your attention is worth more than what this gives you."

        /// Verbatim rationale: comes for dopamine, says the platform moves
        /// them away from what they care about.
        static let dopamineAway = "Put that impulse to work."

        /// Kicker above the session-setup card.
        static let cardKicker = "Suggested redirect"

        /// CTA label, e.g. "Use charity this session".
        static func ctaLabel(for method: TitheMethod) -> String {
            "Use \(noun(for: method)) this session"
        }

        /// Quiet in-card confirmation after the CTA is tapped.
        static func appliedConfirmation(for method: TitheMethod) -> String {
            "Your redirect is \(noun(for: method)) now."
        }

        /// Plain noun for each method in recommendation copy.
        static func noun(for method: TitheMethod) -> String {
            switch method {
            case .future: return "savings"
            case .cause: return "charity"
            case .wellbeing: return "fitness"
            }
        }
    }

    // MARK: - Signals

    /// Everything the pure decision core needs, resolved by the shell.
    struct Signals: Equatable {
        /// Dominant answer to "What do you come here for?" across platforms.
        var primaryUseIntent: String?
        /// Dominant answer to "How does scrolling usually end for you?".
        var emotionalPattern: String?
        /// Dominant answer to the toward/away question.
        var valuesDelta: String?
        /// Fingerprint-derived preference (ValuesFingerprintKey.preferredRedirect).
        var preferredRedirect: TitheMethod?
        /// The method currently selected in the App Group.
        var currentMethod: TitheMethod?
        /// Methods the user has actually configured (money-path safety).
        var configuredMethods: Set<TitheMethod>
        /// Title of the staged calendar event, when one is pending and current.
        var calendarEventTitle: String?
        /// Local hour of day (0-23) for the fallback context line.
        var hourOfDay: Int
        /// The launch kill-switch (`config/launch.savingsEnabled`), founder ruling
        /// 2026-09-19. Defaulted `true` so every existing construction reads as today's
        /// behaviour and only the shell, which knows the live flag, can withdraw savings.
        var savingsEnabled: Bool = true
        /// Register section T addendum 55: Philanthropy at launch. The shell passes the constant;
        /// the default IS the constant, never a literal.
        var philanthropyAvailable: Bool = LaunchAvailability.philanthropy
    }

    // MARK: - Dependencies

    private let modelContext: ModelContext
    private let appGroupDefaults: UserDefaults
    private let consequenceStore: ConsequenceStore
    private let linkedAccountStore: LinkedAccountStore

    init(
        modelContext: ModelContext,
        appGroupDefaults: UserDefaults = AppGroup.defaults,
        consequenceStore: ConsequenceStore = ConsequenceStore(),
        linkedAccountStore: LinkedAccountStore = LinkedAccountStore()
    ) {
        self.modelContext = modelContext
        self.appGroupDefaults = appGroupDefaults
        self.consequenceStore = consequenceStore
        self.linkedAccountStore = linkedAccountStore
    }

    // MARK: - Recommendation

    /// The recommendation for a session starting now, or nil when there is
    /// no honest signal, the mapped method is unconfigured, or the mapped
    /// method is what the user already has.
    func recommendation(now: Date = Date()) -> RedirectRecommendation? {
        Self.decide(currentSignals(now: now))
    }

    /// Pure decision core. Mapping rules from the V1.1 brief:
    /// 1. Inspiration + "Emptier than when I started"  -> charity (.cause)
    /// 2. Dopamine + "Away"                            -> savings (.future)
    /// 3. Otherwise fingerprint preference with a context line, else nil.
    /// A mapped rule that fails the configuration or same-method guard is
    /// terminal — it returns nil rather than falling through to a substitute.
    static func decide(_ signals: Signals) -> RedirectRecommendation? {
        if let mapped = mappedCandidate(signals) {
            return validated(mapped, signals)
        }

        guard let preferred = signals.preferredRedirect else { return nil }
        let fallback = RedirectRecommendation(
            method: preferred,
            rationale: contextRationale(
                for: preferred,
                calendarEventTitle: signals.calendarEventTitle,
                hourOfDay: signals.hourOfDay
            )
        )
        return validated(fallback, signals)
    }

    private static func mappedCandidate(_ signals: Signals) -> RedirectRecommendation? {
        typealias Response = AuditQuestionBank.UniversalQuestion.Response

        if signals.primaryUseIntent == Response.inspiration,
           signals.emotionalPattern == Response.emptier {
            return RedirectRecommendation(method: .cause, rationale: Copy.inspirationEmptier)
        }
        if signals.primaryUseIntent == Response.dopamine,
           signals.valuesDelta == Response.away {
            return RedirectRecommendation(method: .future, rationale: Copy.dopamineAway)
        }
        return nil
    }

    /// Configuration guard + same-method suppression + the launch kill-switch.
    ///
    /// The switch is checked HERE rather than in `mappedCandidate` because Future has two
    /// doors — the mapped dopamine/away rule and the fingerprint fallback — and both land
    /// here. This card's CTA writes `OnboardingState.selectedMethod`
    /// (`SessionSetupPeripherals.swift:244`), which is the App Group key `SessionService`
    /// reads to route a consequence, so an ungated card is a way onto the savings rail while
    /// it is dark. The same mirror as the two choosers: `!= .future || savingsEnabled`.
    /// And Philanthropy while it is coming soon (register section T addendum 55): the card's CTA
    /// writes the same stored method, so a proposed `.cause` would put a member on a path no
    /// chooser lets them pick.
    private static func validated(
        _ candidate: RedirectRecommendation,
        _ signals: Signals
    ) -> RedirectRecommendation? {
        guard candidate.method != .future || signals.savingsEnabled,
              candidate.method != .cause || signals.philanthropyAvailable,
              signals.configuredMethods.contains(candidate.method),
              candidate.method != signals.currentMethod else { return nil }
        return candidate
    }

    // MARK: - Context Line (pure, tested directly)

    /// One-sentence rationale for the fingerprint fallback. Calendar context
    /// wins over time of day.
    static func contextRationale(
        for method: TitheMethod,
        calendarEventTitle: String?,
        hourOfDay: Int
    ) -> String {
        let noun = Copy.noun(for: method)
        if let title = calendarEventTitle, !title.isEmpty {
            return "During \(title), you usually redirect to \(noun)."
        }
        return "Your \(daypart(for: hourOfDay)) sessions usually redirect to \(noun)."
    }

    /// Coarse daypart for the fallback line.
    static func daypart(for hour: Int) -> String {
        switch hour {
        case 5..<12: return "morning"
        case 12..<17: return "afternoon"
        case 17..<22: return "evening"
        default: return "late night"
        }
    }

    // MARK: - Signal Resolution (shell)

    /// Resolves live signals from SwiftData, the App Group, and the stores.
    func currentSignals(now: Date = Date()) -> Signals {
        let responses = latestAuditResponses()
        let answersByKey = Self.dominantAnswersByKey(
            responses.map { (questionText: $0.questionText, responseText: $0.responseText) }
        )

        let fingerprint = fetchProfile()?.valuesFingerprint ?? [:]
        let preferredRaw = fingerprint[SchemaV4.UserProfile.ValuesFingerprintKey.preferredRedirect]

        typealias Key = AuditQuestionBank.UniversalQuestion.Key
        return Signals(
            primaryUseIntent: answersByKey[Key.primaryUseIntent],
            emotionalPattern: answersByKey[Key.emotionalPattern],
            valuesDelta: answersByKey[Key.valuesDelta],
            preferredRedirect: preferredRaw.flatMap(TitheMethod.init(rawValue:)),
            currentMethod: currentMethod,
            configuredMethods: configuredMethods(),
            calendarEventTitle: stagedCalendarEventTitle(now: now),
            hourOfDay: Calendar.current.component(.hour, from: now),
            savingsEnabled: LaunchConfigService.shared.savingsEnabled,
            philanthropyAvailable: LaunchAvailability.philanthropy
        )
    }

    /// Responses belonging to the user's most recent completed audit.
    private func latestAuditResponses() -> [SchemaV4.AuditResponse] {
        var descriptor = FetchDescriptor<SchemaV4.AlgorithmAudit>(
            sortBy: [SortDescriptor(\.completedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        do {
            return try modelContext.fetch(descriptor).first?.responses ?? []
        } catch {
            TitheLog.audit.error("RedirectRecommendationEngine: latest audit fetch failed — \(error)")
            return []
        }
    }

    private func fetchProfile() -> SchemaV4.UserProfile? {
        do {
            return try modelContext.fetch(FetchDescriptor<SchemaV4.UserProfile>()).first
        } catch {
            TitheLog.audit.error("RedirectRecommendationEngine: profile fetch failed — \(error)")
            return nil
        }
    }

    private var currentMethod: TitheMethod? {
        appGroupDefaults.string(forKey: AppGroup.Keys.selectedMethod)
            .flatMap(TitheMethod.init(rawValue:))
    }

    /// Money-path safety: a method counts as configured only when the thing
    /// it debits or measures actually exists.
    private func configuredMethods() -> Set<TitheMethod> {
        var configured: Set<TitheMethod> = []
        if selectedCharity != nil {
            configured.insert(.cause)
        }
        if linkedAccountStore.load() != nil {
            configured.insert(.future)
        }
        let steps = appGroupDefaults.integer(forKey: AppGroup.Keys.stepsBenchmark)
        let calories = appGroupDefaults.integer(forKey: AppGroup.Keys.caloriesBenchmark)
        if steps > 0 || calories > 0 {
            configured.insert(.wellbeing)
        }
        return configured
    }

    private var selectedCharity: Charity? {
        guard let data = appGroupDefaults.data(forKey: AppGroup.Keys.selectedCharity) else { return nil }
        return try? JSONDecoder().decode(Charity.self, from: data)
    }

    /// Title of the staged calendar event, ignored once the event has ended
    /// (a stale staged proxy is not current context).
    private func stagedCalendarEventTitle(now: Date) -> String? {
        guard let data = appGroupDefaults.data(forKey: AppGroup.Keys.calendarPendingEvent),
              let proxy = try? JSONDecoder().decode(CalendarEventProxy.self, from: data),
              proxy.endDate > now else { return nil }
        return proxy.calendarTitle
    }

    // MARK: - Values Fingerprint Write Path

    /// Derives the values fingerprint from the latest audit plus redirect
    /// history and writes it onto the local UserProfile. Called from
    /// AuditService.completeAudit after a successful save, so every completed
    /// audit refreshes the fingerprint.
    ///
    /// LOCAL ONLY. Nothing here touches Firestore: community mirroring of
    /// fingerprint fields is gated on `communityOptIn == true` and lands with
    /// V2. AuditService's existing mirrorToFirestore continues to send only
    /// its anonymized aggregate.
    func refreshValuesFingerprint() {
        guard let profile = fetchProfile() else {
            TitheLog.audit.info("RedirectRecommendationEngine: no profile — fingerprint not refreshed")
            return
        }

        let responses = latestAuditResponses()
        let configured = configuredMethods()
        let redirectMethods = consequenceStore.loadAll()
            .map(\.method)
            .filter { configured.contains($0) }

        let derived = Self.deriveFingerprint(
            responses: responses.map { (questionText: $0.questionText, responseText: $0.responseText) },
            redirectMethods: redirectMethods,
            selectedMethod: currentMethod,
            charitySlug: selectedCharity?.everyOrgSlug
        )
        guard !derived.isEmpty else { return }

        // Merge over the existing fingerprint: keys without fresh signal
        // keep their prior value rather than being erased.
        var fingerprint = profile.valuesFingerprint
        for (key, value) in derived {
            fingerprint[key] = value
        }
        profile.valuesFingerprint = fingerprint

        do {
            try modelContext.save()
            TitheLog.audit.info("RedirectRecommendationEngine: values fingerprint refreshed (\(derived.count) keys)")
        } catch {
            TitheLog.audit.error("RedirectRecommendationEngine: fingerprint save failed — \(error)")
        }
    }

    /// Pure derivation. Only keys with real signal are returned — absence of
    /// data produces absence of keys, never a fabricated default.
    ///
    /// - preferredRedirect: most-used configured method from redirect history,
    ///   else the currently selected method.
    /// - primaryMotivation: dominant primary_use_intent answer across platforms.
    /// - topTrigger: platform with the most "Often" legacy answers.
    /// - attentionStyle: from the emotional_pattern distribution —
    ///   "depleting" / "neutral" / "restorative".
    /// - topCause: the selected charity slug, when present.
    static func deriveFingerprint(
        responses: [(questionText: String, responseText: String)],
        redirectMethods: [TitheMethod],
        selectedMethod: TitheMethod?,
        charitySlug: String?
    ) -> [String: String] {
        typealias FingerprintKey = SchemaV4.UserProfile.ValuesFingerprintKey
        typealias Key = AuditQuestionBank.UniversalQuestion.Key
        var fingerprint: [String: String] = [:]

        if let mostUsed = mode(of: redirectMethods.map(\.rawValue)) {
            fingerprint[FingerprintKey.preferredRedirect] = mostUsed
        } else if let selected = selectedMethod {
            fingerprint[FingerprintKey.preferredRedirect] = selected.rawValue
        }

        let answersByKey = groupedAnswersByKey(responses)
        if let motivation = mode(of: answersByKey[Key.primaryUseIntent] ?? []) {
            fingerprint[FingerprintKey.primaryMotivation] = motivation
        }

        if let trigger = topTriggerPlatform(responses: responses) {
            fingerprint[FingerprintKey.topTrigger] = trigger
        }

        if let style = attentionStyle(from: answersByKey[Key.emotionalPattern] ?? []) {
            fingerprint[FingerprintKey.attentionStyle] = style
        }

        if let slug = charitySlug {
            fingerprint[FingerprintKey.topCause] = slug
        }

        return fingerprint
    }

    /// Attention style from the emotional_pattern answers. Honest and simple:
    /// the dominant answer names the style.
    static func attentionStyle(from answers: [String]) -> String? {
        typealias Response = AuditQuestionBank.UniversalQuestion.Response
        guard let dominant = mode(of: answers) else { return nil }
        switch dominant {
        case Response.emptier: return "depleting"
        case Response.satisfied: return "restorative"
        default: return "neutral"
        }
    }

    /// Platform rawValue with the most "Often" answers to its legacy
    /// questions, resolved via the bank's questionText -> platform map.
    private static func topTriggerPlatform(
        responses: [(questionText: String, responseText: String)]
    ) -> String? {
        var oftenCounts: [String: Int] = [:]
        for response in responses where response.responseText == CopyBank.AlgorithmAudit.responseOften {
            guard let platform = AuditQuestionBank.platform(forQuestionText: response.questionText) else { continue }
            oftenCounts[platform.rawValue, default: 0] += 1
        }
        return maxByCountThenValue(oftenCounts)
    }

    /// Groups universal answers by their stable key, dominant answer first.
    static func dominantAnswersByKey(
        _ responses: [(questionText: String, responseText: String)]
    ) -> [String: String] {
        groupedAnswersByKey(responses).compactMapValues { mode(of: $0) }
    }

    private static func groupedAnswersByKey(
        _ responses: [(questionText: String, responseText: String)]
    ) -> [String: [String]] {
        var grouped: [String: [String]] = [:]
        for response in responses {
            guard let key = AuditQuestionBank.key(forQuestionText: response.questionText) else { continue }
            grouped[key, default: []].append(response.responseText)
        }
        return grouped
    }

    /// Most frequent value. Ties break lexicographically for determinism.
    private static func mode(of values: [String]) -> String? {
        var counts: [String: Int] = [:]
        for value in values {
            counts[value, default: 0] += 1
        }
        return maxByCountThenValue(counts)
    }

    private static func maxByCountThenValue(_ counts: [String: Int]) -> String? {
        counts.max { lhs, rhs in
            (lhs.value, rhs.key) < (rhs.value, lhs.key)
        }?.key
    }

    // MARK: - Card Dismissal (session setup)

    /// The setup card's dismissal is a same-day snooze, stored per device.
    enum CardDismissal {
        static let key = "tithe.recommendation.cardDismissedAt"

        static func isDismissedToday(
            defaults: UserDefaults = .standard,
            now: Date = Date()
        ) -> Bool {
            guard let dismissedAt = defaults.object(forKey: key) as? Date else { return false }
            return Calendar.current.isDate(dismissedAt, inSameDayAs: now)
        }

        static func recordDismissal(
            defaults: UserDefaults = .standard,
            now: Date = Date()
        ) {
            defaults.set(now, forKey: key)
        }
    }
}
