import Foundation

// MARK: - Audit Platform

/// Platforms supported by the Algorithm Audit.
/// Each platform has 4 questions targeting specific algorithmic manipulation patterns.
enum AuditPlatform: String, CaseIterable, Identifiable, Codable {
    case instagram
    case tiktok
    case youtube
    case twitter
    case snapchat
    case facebook
    case reddit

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
        }
    }
}

// MARK: - Audit Question

/// A single question in the Algorithm Audit.
/// Each question targets a specific algorithmic mechanism on a platform.
struct AuditQuestion: Identifiable {
    let id: UUID
    let platform: AuditPlatform
    let questionText: String
    let context: String
    let responseOptions: [String]

    init(
        platform: AuditPlatform,
        questionText: String,
        context: String,
        responseOptions: [String] = AuditQuestionBank.defaultResponses
    ) {
        self.id = UUID()
        self.platform = platform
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

    /// Returns exactly 4 questions for the given platform.
    static func questions(for platform: AuditPlatform) -> [AuditQuestion] {
        switch platform {
        case .instagram: return instagramQuestions
        case .tiktok: return tiktokQuestions
        case .youtube: return youtubeQuestions
        case .twitter: return twitterQuestions
        case .snapchat: return snapchatQuestions
        case .facebook: return facebookQuestions
        case .reddit: return redditQuestions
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
}
