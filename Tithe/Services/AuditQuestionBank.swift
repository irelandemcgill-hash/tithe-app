import Foundation

// MARK: - Audit Platform

/// Platforms supported by the Algorithm Audit.
/// Each platform has 4 legacy questions targeting specific algorithmic
/// manipulation patterns, plus 3 universal personalization questions.
enum AuditPlatform: String, CaseIterable, Identifiable, Codable {
    case instagram
    case tiktok
    case youtube
    case twitter
    case snapchat
    case facebook
    case reddit
    // Beyond-social pulls (founder discrepancy #1, 2026-07-21): shopping
    // addictions and everything the named platforms miss. Content pending
    // CMO pass. rawValue persistence is additive — stored audits decode
    // unchanged, and AuditService's compactMap tolerates both directions.
    case shopping
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .instagram: return "Instagram"
        case .tiktok: return "TikTok"
        case .youtube: return "YouTube"
        case .twitter: return "X"
        case .snapchat: return "Snapchat"
        case .facebook: return "Facebook"
        case .reddit: return "Reddit"
        case .shopping: return "Shopping"
        case .other: return "Other apps"
        }
    }

    var iconName: String {
        switch self {
        case .instagram: return "camera"
        case .tiktok: return "music.note"
        case .youtube: return "play.rectangle"
        case .twitter: return "bubble.left"
        case .snapchat: return "message"
        case .facebook: return "person.2"
        case .reddit: return "text.bubble"
        case .shopping: return "bag"
        case .other: return "square.grid.2x2"
        }
    }
}

// MARK: - Audit Question

/// A single question in the Algorithm Audit.
/// Each question targets a specific algorithmic mechanism on a platform.
struct AuditQuestion: Identifiable {
    let id: UUID
    let platform: AuditPlatform

    /// Stable identity for the universal personalization questions, read back
    /// later by matching persisted `AuditResponse.questionText` against the
    /// bank (see `AuditQuestionBank.key(forQuestionText:)`). Nil for the
    /// legacy per-platform questions. This struct is never persisted, so the
    /// field is safe to add against the frozen SchemaV4.
    let key: String?

    let questionText: String
    let context: String
    let responseOptions: [String]

    init(
        platform: AuditPlatform,
        questionText: String,
        context: String,
        responseOptions: [String] = AuditQuestionBank.defaultResponses,
        key: String? = nil
    ) {
        self.id = UUID()
        self.platform = platform
        self.key = key
        self.questionText = questionText
        self.context = context
        self.responseOptions = responseOptions
    }
}

// MARK: - Question Bank

/// Per-platform questions about algorithmic manipulation.
/// Questions are observational: "Do you notice..." not "Are you addicted to..."
/// Each question targets a specific algorithmic mechanism, not generic usage patterns.
enum AuditQuestionBank {

    static let defaultResponses = [
        CopyBank.AlgorithmAudit.responseNever,
        CopyBank.AlgorithmAudit.responseRarely,
        CopyBank.AlgorithmAudit.responseSometimes,
        CopyBank.AlgorithmAudit.responseOften,
    ]

    /// Questions each platform receives: 4 legacy mechanism questions plus
    /// the universal personalization questions. AuditService derives its
    /// progress and navigation math from this — never hardcode the count.
    static var questionsPerPlatform: Int {
        legacyQuestionsPerPlatform + UniversalQuestion.all.count
    }

    /// The frozen legacy count. The commitment map in
    /// CommitmentGeneratorService is indexed against these four.
    static let legacyQuestionsPerPlatform = 4

    /// Returns the full question list for the given platform:
    /// 4 legacy mechanism questions followed by the 3 universal questions.
    static func questions(for platform: AuditPlatform) -> [AuditQuestion] {
        legacyQuestions(for: platform) + universalQuestions(for: platform)
    }

    /// The 4 platform-specific mechanism questions only.
    static func legacyQuestions(for platform: AuditPlatform) -> [AuditQuestion] {
        switch platform {
        case .instagram: return instagramQuestions
        case .tiktok: return tiktokQuestions
        case .youtube: return youtubeQuestions
        case .twitter: return twitterQuestions
        case .snapchat: return snapchatQuestions
        case .facebook: return facebookQuestions
        case .reddit: return redditQuestions
        case .shopping: return shoppingQuestions
        case .other: return otherQuestions
        }
    }

    // MARK: - Stable-Key Lookup

    /// Canonical question text for a universal question key. AuditResponse
    /// persists only questionText, so this is the single source of truth
    /// stored responses are matched against.
    static func questionText(for key: String) -> String? {
        UniversalQuestion.all.first { $0.key == key }?.questionText
    }

    /// Reverse lookup: re-identifies a persisted response's universal key
    /// from its stored questionText. Nil for legacy questions and free text.
    static func key(forQuestionText text: String) -> String? {
        UniversalQuestion.all.first { $0.questionText == text }?.key
    }

    /// Re-identifies which platform a persisted LEGACY response belongs to
    /// from its stored questionText. Nil for the universal questions (they
    /// are asked once per platform and carry no platform identity) and for
    /// unrecognized text.
    static func platform(forQuestionText text: String) -> AuditPlatform? {
        legacyQuestionPlatformByText[text]
    }

    private static let legacyQuestionPlatformByText: [String: AuditPlatform] = {
        var map: [String: AuditPlatform] = [:]
        for platform in AuditPlatform.allCases {
            for question in legacyQuestions(for: platform) {
                map[question.questionText] = platform
            }
        }
        return map
    }()

    // MARK: - Universal Questions (V1.1 personalization)

    /// The three audit-wide questions appended to every platform's list.
    /// Their answers feed RedirectRecommendationEngine and the values
    /// fingerprint. Keys are stable identifiers; the questionText is the
    /// canonical persisted form.
    enum UniversalQuestion {

        enum Key {
            static let primaryUseIntent = "primary_use_intent"
            static let emotionalPattern = "emotional_pattern"
            static let valuesDelta = "values_delta"
        }

        /// Response options for the universal questions. Persisted verbatim
        /// as AuditResponse.responseText — treat as frozen once shipped.
        enum Response {
            static let dopamine = "Dopamine"
            static let distraction = "Distraction"
            static let inspiration = "Inspiration"
            static let connection = "Connection"

            static let satisfied = "Satisfied"
            static let neutral = "Neutral"
            static let emptier = "Emptier than when I started"

            static let toward = "Toward"
            static let neither = "Neither"
            static let away = "Away"
        }

        struct Template {
            let key: String
            let questionText: String
            let context: String
            let responseOptions: [String]
        }

        static let all: [Template] = [
            Template(
                key: Key.primaryUseIntent,
                questionText: "What do you come here for?",
                context: "The reason you open an app and the reason it keeps you there are rarely the same. Naming the first makes the second visible.",
                responseOptions: [
                    Response.dopamine,
                    Response.distraction,
                    Response.inspiration,
                    Response.connection,
                ]
            ),
            Template(
                key: Key.emotionalPattern,
                questionText: "How does scrolling usually end for you?",
                context: "Feeds are tuned to extend the session, not to end it well. How you feel at the end is a more honest measure than how long you stayed.",
                responseOptions: [
                    Response.satisfied,
                    Response.neutral,
                    Response.emptier,
                ]
            ),
            Template(
                key: Key.valuesDelta,
                questionText: "Is this platform moving you toward or away from what you care about?",
                context: "Engagement metrics measure attention, not direction. You are the only one keeping score of where this time actually goes.",
                responseOptions: [
                    Response.toward,
                    Response.neither,
                    Response.away,
                ]
            ),
        ]
    }

    /// Builds the universal questions for a platform. The questionText is
    /// identical across platforms by design — responses are audit-wide
    /// signals, aggregated per key rather than per platform.
    static func universalQuestions(for platform: AuditPlatform) -> [AuditQuestion] {
        UniversalQuestion.all.map { template in
            AuditQuestion(
                platform: platform,
                questionText: template.questionText,
                context: template.context,
                responseOptions: template.responseOptions,
                key: template.key
            )
        }
    }

    // MARK: - Instagram

    private static let instagramQuestions = [
        AuditQuestion(
            platform: .instagram,
            questionText: "Do you open Instagram from a notification about activity that turns out to be insignificant?",
            context: "Instagram sends engagement bait notifications to pull you back into the app. The notification is the hook, not the content."
        ),
        AuditQuestion(
            platform: .instagram,
            questionText: "When you open the Explore page, do you find yourself scrolling longer than you planned?",
            context: "The Explore page uses collaborative filtering to surface content just novel enough to keep you scrolling. It has no natural stopping point."
        ),
        AuditQuestion(
            platform: .instagram,
            questionText: "Do you watch Reels that autoplay even when you did not intend to watch video content?",
            context: "Reels autoplay removes the decision to watch. The algorithm selects content calibrated to your engagement history, not your stated preferences."
        ),
        AuditQuestion(
            platform: .instagram,
            questionText: "After browsing Instagram, do you notice a shift in how you feel about your own life or accomplishments?",
            context: "Curated feeds create a comparison baseline that does not exist in reality. The algorithm surfaces content that generates engagement, which often means aspiration or envy."
        ),
    ]

    // MARK: - TikTok

    private static let tiktokQuestions = [
        AuditQuestion(
            platform: .tiktok,
            questionText: "Do you find that some TikTok sessions are much longer than others, with no clear reason why?",
            context: "TikTok uses variable-ratio reinforcement. Unpredictable reward timing is the same mechanism that makes slot machines effective."
        ),
        AuditQuestion(
            platform: .tiktok,
            questionText: "When you reach the end of a video, do you swipe to the next one without a conscious decision?",
            context: "Infinite scroll with no stopping cue means the platform never signals that you are done. The next video is always already loading."
        ),
        AuditQuestion(
            platform: .tiktok,
            questionText: "Do you watch TikTok with sound on, even in situations where you would normally keep your phone silent?",
            context: "Sound-on autoplay creates an immersive loop. Audio engagement increases watch time and makes it harder to disengage mid-video."
        ),
        AuditQuestion(
            platform: .tiktok,
            questionText: "Does your For You page feel like it knows you better than you expected?",
            context: "TikTok's recommendation engine learns from watch time, replays, and scroll speed. It builds a behavioral model within minutes of first use."
        ),
    ]

    // MARK: - YouTube

    private static let youtubeQuestions = [
        AuditQuestion(
            platform: .youtube,
            questionText: "Do you watch the next video that autoplays after your intended video ends?",
            context: "Autoplay removes the decision to continue watching. The algorithm selects the next video to maximize session length, not relevance."
        ),
        AuditQuestion(
            platform: .youtube,
            questionText: "Do you click recommended videos in the sidebar instead of searching for what you came to watch?",
            context: "The recommended sidebar is designed to redirect your attention from your original intent to algorithmically optimized content."
        ),
        AuditQuestion(
            platform: .youtube,
            questionText: "Do you open YouTube from a notification that someone you follow uploaded a new video?",
            context: "Upload notifications create urgency where none exists. The video will still be there tomorrow. The notification exists to capture your attention now."
        ),
        AuditQuestion(
            platform: .youtube,
            questionText: "Do you notice your Home feed showing content that matches your mood or recent search history?",
            context: "YouTube's recommendation engine uses your watch history, search queries, and engagement patterns to shape what appears on your Home feed."
        ),
    ]

    // MARK: - Twitter / X

    private static let twitterQuestions = [
        AuditQuestion(
            platform: .twitter,
            questionText: "Do you notice the algorithmic timeline showing you posts that provoke a strong reaction?",
            context: "Outrage generates engagement. The algorithmic timeline surfaces content that triggers emotional responses because those posts get more interaction."
        ),
        AuditQuestion(
            platform: .twitter,
            questionText: "Do you find yourself reading quote-tweet threads that feel designed to generate argument?",
            context: "Quote-tweeting is an engagement farming mechanism. It creates visible conflict that draws spectators, increasing time on platform for everyone involved."
        ),
        AuditQuestion(
            platform: .twitter,
            questionText: "Do you check Twitter after receiving a batch of notifications, only to find most are low-value?",
            context: "Notification batching re-engages you by suggesting accumulated activity. The batch creates a sense of missing out that a single notification would not."
        ),
        AuditQuestion(
            platform: .twitter,
            questionText: "Do you scroll through trending topics even when none are relevant to your interests?",
            context: "Trending topics create FOMO by implying a shared experience you are not part of. The topics are ranked by velocity of engagement, not relevance to you."
        ),
    ]

    // MARK: - Snapchat

    private static let snapchatQuestions = [
        AuditQuestion(
            platform: .snapchat,
            questionText: "Do you send snaps primarily to maintain a streak rather than because you have something to share?",
            context: "Streak maintenance creates artificial obligation. The streak counter converts a communication tool into a daily task with a visible penalty for skipping."
        ),
        AuditQuestion(
            platform: .snapchat,
            questionText: "Do you open Snapchat multiple times a day because of notification frequency?",
            context: "Snapchat's notification cadence is calibrated to create habitual checking. Each notification is a re-engagement trigger, not necessarily meaningful communication."
        ),
        AuditQuestion(
            platform: .snapchat,
            questionText: "Do you browse the Discover page even though you opened Snapchat to message someone?",
            context: "The Discover page uses clickbait thumbnails and sensationalized headlines to redirect your intent from messaging to content consumption."
        ),
        AuditQuestion(
            platform: .snapchat,
            questionText: "Do you feel pressure to view stories before they expire?",
            context: "Ephemeral content creates artificial urgency. The 24-hour window exploits loss aversion to ensure you check back daily."
        ),
    ]

    // MARK: - Facebook

    private static let facebookQuestions = [
        AuditQuestion(
            platform: .facebook,
            questionText: "Do you open Facebook after receiving bundled notifications about activity from multiple people?",
            context: "Notification bundling creates the impression of accumulated social activity. The bundle is a re-engagement mechanism, not a summary of important events."
        ),
        AuditQuestion(
            platform: .facebook,
            questionText: "Do you notice your News Feed showing content that matches your emotional state?",
            context: "The News Feed algorithm optimizes for engagement, which correlates with emotional valence. Content that triggers strong feelings gets prioritized."
        ),
        AuditQuestion(
            platform: .facebook,
            questionText: "Do you join groups recommended by Facebook even when you were not looking for new communities?",
            context: "The group recommendation engine identifies engagement opportunities based on your behavior patterns, not your stated community interests."
        ),
        AuditQuestion(
            platform: .facebook,
            questionText: "Do you engage with memory or anniversary posts that Facebook surfaces?",
            context: "Memory features exploit nostalgia for re-engagement. The algorithm surfaces past content at intervals designed to trigger emotional response and sharing."
        ),
    ]

    // MARK: - Reddit

    private static let redditQuestions = [
        AuditQuestion(
            platform: .reddit,
            questionText: "Do you scroll the front page longer than you intended when you opened Reddit?",
            context: "Reddit's infinite scroll front page has no natural endpoint. The ranking algorithm surfaces content calibrated to your past engagement patterns."
        ),
        AuditQuestion(
            platform: .reddit,
            questionText: "Do you check your post or comment karma after contributing content?",
            context: "The karma system is a variable-ratio reinforcement mechanism. Unpredictable upvotes create a feedback loop that encourages continued posting."
        ),
        AuditQuestion(
            platform: .reddit,
            questionText: "Do you return to Reddit after receiving a notification that someone replied to your comment?",
            context: "Reply notifications exploit the social reciprocity instinct. The notification signals that someone engaged with your thought, creating an obligation to respond."
        ),
        AuditQuestion(
            platform: .reddit,
            questionText: "Do you browse subreddits that Reddit recommends, even when they are outside your usual interests?",
            context: "Subreddit recommendations create rabbit holes. The algorithm identifies adjacent communities based on behavioral overlap with other users, not your explicit interests."
        ),
    ]

    // MARK: - Shopping (founder discrepancy #1, 2026-07-21 — pending CMO pass)

    private static let shoppingQuestions = [
        AuditQuestion(
            platform: .shopping,
            questionText: "Do you open shopping apps from notifications about sales, price drops, or items back in stock?",
            context: "Shopping apps send urgency notifications tuned to your browsing history. The deadline is manufactured; the pull to check is the product."
        ),
        AuditQuestion(
            platform: .shopping,
            questionText: "When you open a shopping app for one item, do you end up browsing things you never planned to look at?",
            context: "Product feeds are built like social feeds — algorithmically ranked, endless, and personalized to your taps. There is no end of the aisle to reach."
        ),
        AuditQuestion(
            platform: .shopping,
            questionText: "Do countdown timers, low-stock warnings, or limited-time deals speed up your buying decisions?",
            context: "Scarcity cues are generated at display time to compress deliberation. The clock is a design element, not an inventory fact."
        ),
        AuditQuestion(
            platform: .shopping,
            questionText: "Do you add items to a cart or wishlist for the feeling of it, even when you know you may not buy them?",
            context: "Carts and wishlists are reward loops of their own. Saving an item delivers a small completion hit that keeps the session going."
        ),
    ]

    // MARK: - Other apps (founder discrepancy #1, 2026-07-21 — pending CMO pass)

    private static let otherQuestions = [
        AuditQuestion(
            platform: .other,
            questionText: "Do you pick up your phone for one notification and find yourself in a different app twenty minutes later?",
            context: "Notifications are engineered doorways. Once the phone is in hand, every app on the first screen competes to capture the interruption."
        ),
        AuditQuestion(
            platform: .other,
            questionText: "Do the apps you use most queue up the next thing before you have finished the current one?",
            context: "Autoplay and next-up queues remove the natural exit point. Continuing requires no decision; stopping does."
        ),
        AuditQuestion(
            platform: .other,
            questionText: "Do you sometimes find an app open in your hand without remembering deciding to open it?",
            context: "High-frequency apps train a motor habit that runs below deliberation. The launch happens on cue — boredom, waiting, discomfort — not on intent."
        ),
        AuditQuestion(
            platform: .other,
            questionText: "Do your sessions run longer than the reason you opened the app required?",
            context: "Feeds are optimized for time in the app, not task completion. The distance between done and closed is where the attention economy operates."
        ),
    ]
}
