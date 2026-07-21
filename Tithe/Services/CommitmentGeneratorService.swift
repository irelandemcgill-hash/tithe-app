import Foundation
import SwiftData

// MARK: - CommitmentGeneratorService

/// Generates actionable commitments from audit responses.
///
/// Each commitment is a concrete, achievable change — not a vague aspiration.
/// "Turn off autoplay on YouTube" not "Use YouTube less."
///
/// Generation rules:
/// - 2-3 commitments per platform (restraint over volume)
/// - Questions answered "Never" are excluded (the user does not experience that mechanism)
/// - Commitments are specific to the algorithmic mechanism each question targets
enum CommitmentGeneratorService {

    // MARK: - Public API

    /// Generates commitments for a platform based on the user's responses.
    ///
    /// - Parameters:
    ///   - platform: The platform being audited.
    ///   - responses: The user's responses to the platform's questions
    ///     (4 legacy mechanism questions plus the universal questions).
    /// - Returns: Up to 3 `SchemaV4.AuditCommitment` instances targeting mechanisms the user experiences.
    static func generateCommitments(
        for platform: AuditPlatform,
        responses: [SchemaV4.AuditResponse]
    ) -> [SchemaV4.AuditCommitment] {
        let commitmentTexts = commitmentMap[platform] ?? []

        // Pair each response with its corresponding commitment(s).
        // A response of "Never" means the user does not experience that mechanism — skip it.
        var selectedTexts: [String] = []

        // Universal signal: the user says this platform moves them away from
        // what they care about. The honest response to that is a boundary,
        // not a settings tweak — the block list commitment leads the list.
        if saidMovingAway(in: responses) {
            selectedTexts.append(blockListActionDescription(for: platform))
        }

        // The index mapping below pairs LEGACY responses with the commitment
        // map (indices 0-3). Universal responses carry a stable key and are
        // excluded so they can never shift or misfire the legacy mapping.
        let legacyResponses = responses.filter {
            AuditQuestionBank.key(forQuestionText: $0.questionText) == nil
        }

        for (index, response) in legacyResponses.enumerated() {
            guard response.responseText != CopyBank.AlgorithmAudit.responseNever else { continue }
            guard index < commitmentTexts.count else { continue }

            let textsForQuestion = commitmentTexts[index]

            // Higher engagement level = include more commitments for that mechanism
            if isHighEngagement(response.responseText) {
                selectedTexts.append(contentsOf: textsForQuestion)
            } else {
                // Rarely/Sometimes: include only the primary commitment
                if let first = textsForQuestion.first {
                    selectedTexts.append(first)
                }
            }
        }

        // Cap at 3 commitments per platform (restraint over volume)
        let capped = Array(selectedTexts.prefix(3))

        // If all responses were "Never" but user selected this platform, provide a baseline
        if capped.isEmpty {
            return fallbackCommitments(for: platform)
        }

        return capped.map { text in
            SchemaV4.AuditCommitment(
                platform: platform.rawValue,
                actionDescription: text
            )
        }
    }

    // MARK: - Block List Commitment

    /// Canonical action text for the block list commitment. Completing it is
    /// wired to the system FamilyActivityPicker (see CommitmentToggleRow) —
    /// the picker result persists to the user's default block list.
    static func blockListActionDescription(for platform: AuditPlatform) -> String {
        "Add \(platform.displayName) to your Tithe block list"
    }

    /// Re-identifies a persisted commitment as the block list commitment so
    /// the completion UI can present the FamilyActivityPicker instead of a
    /// bare toggle. Matches on the canonical action text.
    static func isBlockListCommitment(_ commitment: SchemaV4.AuditCommitment) -> Bool {
        guard let platform = AuditPlatform(rawValue: commitment.platform) else { return false }
        return commitment.actionDescription == blockListActionDescription(for: platform)
    }

    // MARK: - Private Helpers

    /// True when the values_delta universal question was answered "Away"
    /// for this platform's response set.
    private static func saidMovingAway(in responses: [SchemaV4.AuditResponse]) -> Bool {
        typealias Universal = AuditQuestionBank.UniversalQuestion
        return responses.contains { response in
            AuditQuestionBank.key(forQuestionText: response.questionText) == Universal.Key.valuesDelta
                && response.responseText == Universal.Response.away
        }
    }

    /// Returns true for "Often" responses — indicates stronger algorithmic pull.
    private static func isHighEngagement(_ responseText: String) -> Bool {
        responseText == CopyBank.AlgorithmAudit.responseOften
    }

    /// Baseline commitments when all responses are "Never" for a platform.
    /// Provides one general-purpose commitment per platform.
    private static func fallbackCommitments(for platform: AuditPlatform) -> [SchemaV4.AuditCommitment] {
        let fallback: String
        switch platform {
        case .instagram: fallback = "Review notification settings in Instagram"
        case .tiktok: fallback = "Set a screen time reminder in TikTok settings"
        case .youtube: fallback = "Check autoplay settings in YouTube"
        case .twitter: fallback = "Switch to the Following tab instead of For You"
        case .snapchat: fallback = "Review notification frequency in Snapchat settings"
        case .facebook: fallback = "Review notification settings in Facebook"
        case .reddit: fallback = "Set a daily time reminder in Reddit settings"
        case .shopping: fallback = "Move shopping apps off your first home screen"
        case .other: fallback = "Review notification settings for your most-used apps"
        }
        return [SchemaV4.AuditCommitment(platform: platform.rawValue, actionDescription: fallback)]
    }

    // MARK: - Commitment Map

    /// Maps each platform question (by index) to its specific commitment texts.
    /// Index 0 = question 1, index 1 = question 2, etc.
    /// Each question maps to 1-2 possible commitments.
    private static let commitmentMap: [AuditPlatform: [[String]]] = [
        .instagram: [
            // Q1: Engagement bait notifications
            ["Disable push notifications for suggested posts", "Turn off activity notifications for non-essential events"],
            // Q2: Explore page rabbit holes
            ["Set a time limit for Instagram in Screen Time settings"],
            // Q3: Reels autoplay
            ["Turn off Reels autoplay in Instagram settings"],
            // Q4: Social comparison via curated feeds
            ["Unfollow 10 accounts that trigger comparison"],
        ],
        .tiktok: [
            // Q1: Variable-ratio reinforcement (session length variance)
            ["Set a screen time limit in TikTok settings", "Enable TikTok's built-in screen time reminders"],
            // Q2: Infinite scroll / unconscious swiping
            ["Use TikTok's session timer to set a stopping point"],
            // Q3: Sound-on autoplay
            ["Keep phone on silent when opening TikTok"],
            // Q4: For You personalization depth
            ["Switch to Following feed instead of For You", "Clear watch history periodically"],
        ],
        .youtube: [
            // Q1: Autoplay next video
            ["Disable autoplay in YouTube settings"],
            // Q2: Recommended sidebar
            ["Use the Subscriptions tab instead of Home", "Search directly instead of browsing recommendations"],
            // Q3: Upload notification urgency
            ["Turn off upload notifications for channels you watch casually"],
            // Q4: Watch history shaping recommendations
            ["Clear watch history monthly", "Pause watch history when browsing casually"],
        ],
        .twitter: [
            // Q1: Outrage amplification in algorithmic timeline
            ["Switch to the Following tab (chronological) instead of For You"],
            // Q2: Quote-tweet engagement farming
            ["Mute accounts that primarily quote-tweet for engagement"],
            // Q3: Notification batching for re-engagement
            ["Turn off notification batching in X settings", "Disable push notifications for trending topics"],
            // Q4: Trending topic FOMO
            ["Mute trending topics", "Remove the Explore tab from your navigation"],
        ],
        .snapchat: [
            // Q1: Artificial obligation through daily counters
            ["Skip one day of sending to notice what changes"],
            // Q2: Notification frequency
            ["Disable non-message notifications in Snapchat settings"],
            // Q3: Discover page clickbait
            ["Avoid the Discover page for one week"],
            // Q4: Ephemeral content urgency
            ["Wait until the end of the day to view stories"],
        ],
        .facebook: [
            // Q1: Notification bundling for re-engagement
            ["Turn off bundled notification summaries", "Disable push notifications for non-essential activity"],
            // Q2: News Feed emotional valence
            ["Set a time limit for Facebook in Screen Time settings"],
            // Q3: Group recommendation engine
            ["Leave groups you joined from recommendations but never visit"],
            // Q4: Memory/anniversary re-engagement
            ["Turn off On This Day notifications"],
        ],
        .reddit: [
            // Q1: Infinite scroll front page
            ["Set a daily time reminder in Reddit settings"],
            // Q2: Karma feedback loop
            ["Hide karma scores for one week using a client setting"],
            // Q3: Notification on comment replies
            ["Turn off reply notifications for low-stakes comments"],
            // Q4: Subreddit recommendation rabbit holes
            ["Unsubscribe from subreddits you joined from recommendations but rarely visit"],
        ],
        .shopping: [
            // Q1: Urgency notifications (sales, price drops, back in stock)
            ["Turn off price-drop and back-in-stock notifications", "Disable push notifications for shopping apps"],
            // Q2: Endless personalized product feeds
            ["Search directly for what you need instead of browsing the feed"],
            // Q3: Manufactured scarcity (timers, low-stock warnings)
            ["Wait 24 hours before buying anything found through a deal timer"],
            // Q4: Cart and wishlist reward loops
            ["Clear your cart and wishlist at the end of each week"],
        ],
        .other: [
            // Q1: Notification doorways into unplanned sessions
            ["Turn off non-essential notifications for your most-opened apps"],
            // Q2: Autoplay and next-up queues
            ["Disable autoplay wherever the setting exists"],
            // Q3: Below-deliberation launch habit
            ["Move your most-reached-for apps off the first home screen"],
            // Q4: Session drift past the original task
            ["Set an app timer for the app that pulls hardest"],
        ],
    ]
}
