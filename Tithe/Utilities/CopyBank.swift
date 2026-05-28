import Foundation

/// Centralized copy for the Tithe app.
/// Voice: observational, factual, quietly authoritative. The app notices. The app does not coach.
/// Every string should pass the test: "Would a considered person find this patronizing?"
enum CopyBank {

    // MARK: - Block Screen Greetings (shown during active session)

    static let blockScreenGreetings = [
        "Your attention is the most valuable thing you own.",
        "What you protect today compounds tomorrow.",
        "This hour is accounted for.",
        "Silence has a return on investment.",
        "The only screen worth watching is the one you chose.",
        "Nothing here requires your attention. That is the point.",
        "Time set aside is time that belongs to you.",
        "Your attention is not available right now.",
        "Focus is not a feeling. It is a decision you already made.",
        "The work you are not doing on your phone is the work that matters.",
    ]

    // MARK: - Redirect Confirmation (warning step — before they commit)

    static let redirectConfirmation = [
        "You set this intention for a reason.",
        "Your tithe was chosen before this moment.",
        "This is the terms you agreed to.",
        "The cost was set when you began.",
    ]

    // MARK: - Redirect Prompts (shown after confirming redirect)

    static let redirectPrompts = [
        "Redirect confirmed. The amount has been logged.",
        "Your tithe goes where you directed it.",
        "This is the system working as designed.",
        "Logged. Your attention was redirected.",
        "The redirect is on record.",
    ]

    // MARK: - Method-Specific Redirect Warning Messages

    static func redirectWarningMessage(method: TitheMethod, amount: String, charityName: String?) -> String {
        switch method {
        case .future:
            return "\(amount) moves to your savings."
        case .cause:
            if let name = charityName {
                return "\(amount) goes to \(name)."
            }
            return "\(amount) goes to charity."
        case .wellbeing:
            return "Your apps unlock when the fitness threshold is met."
        }
    }

    // MARK: - Method-Specific Redirect Button Labels

    static func redirectButtonLabel(method: TitheMethod, amount: String) -> String {
        switch method {
        case .future:
            return "Redirect \u{00B7} save \(amount)"
        case .cause:
            return "Redirect \u{00B7} donate \(amount)"
        case .wellbeing:
            return "Redirect \u{00B7} begin fitness"
        }
    }

    // MARK: - Charity Redirect Prompts (post-confirmation, rotating)

    static let charityRedirectPrompts = [
        "Your redirect has been directed to the cause you chose.",
        "Logged. The donation is in process.",
        "Your attention was converted. The amount is on its way.",
    ]

    // MARK: - Fitness Progress (progress-based)

    static func fitnessMessage(progress: Double) -> String {
        let clamped = min(max(progress, 0), 1)
        for (range, messages) in fitnessProgress {
            if range.contains(clamped) {
                return messages.randomElement() ?? messages[0]
            }
        }
        return "In progress."
    }

    static let fitnessProgress: [ClosedRange<Double>: [String]] = [
        0.0...0.25: [
            "In progress.",
            "Threshold: 25% met.",
            "Moving.",
        ],
        0.25...0.50: [
            "Threshold: halfway.",
            "Progress is being tracked.",
            "Continuing.",
        ],
        0.50...0.75: [
            "Past halfway.",
            "Threshold: 75% met.",
            "The remainder is measurable.",
        ],
        0.75...1.0: [
            "Nearly there.",
            "Final stretch.",
            "Threshold is close.",
        ],
    ]

    // MARK: - Session Complete

    static let sessionComplete = [
        "Noted.",
        "On the record.",
        "That time is yours.",
        "Logged.",
        "Done.",
    ]

    // MARK: - Consistency Milestones

    static let consistencyMilestones: [Int: String] = [
        3: "Three consecutive days.",
        7: "Seven consecutive days.",
        14: "Fourteen consecutive days.",
        30: "Thirty consecutive days.",
        60: "Sixty consecutive days.",
        100: "One hundred consecutive days.",
    ]

    // MARK: - Dashboard Greetings

    static let dashboardGreetings = [
        "Ready when you are.",
        "What will you protect today?",
        "Your time. Your direction.",
        "Whenever you are ready.",
    ]

    // MARK: - Helpers

    static func randomGreeting() -> String {
        blockScreenGreetings.randomElement() ?? blockScreenGreetings[0]
    }

    static func randomComplete() -> String {
        sessionComplete.randomElement() ?? sessionComplete[0]
    }

    static func randomRedirectPrompt() -> String {
        redirectPrompts.randomElement() ?? redirectPrompts[0]
    }

    static func randomRedirectConfirmation() -> String {
        redirectConfirmation.randomElement() ?? redirectConfirmation[0]
    }

    static func randomDashboard() -> String {
        dashboardGreetings.randomElement() ?? dashboardGreetings[0]
    }

    static func randomCharityRedirectPrompt() -> String {
        charityRedirectPrompts.randomElement() ?? charityRedirectPrompts[0]
    }

    // MARK: - Community Tab

    /// All copy for the Community tab.
    /// Voice: observational, relational. Never algorithmic, never gamified.
    enum Community {

        /// Empty state headline shown when user has no friends connected.
        static let emptyStateHeadline = "This is a members\u{2019} table."

        /// Empty state subheadline — invite prompt.
        static let emptyStateSubheadline = "Invite someone worth sitting with."

        /// Label for the generate invite link button.
        static let inviteButtonTitle = "Generate Invite Link"

        /// Prefix for the connection toast: "Connected with {name}".
        static let connectionToastPrefix = "Connected with"

        /// Placeholder text for the username search field.
        static let searchPlaceholder = "Search by name"

        /// Header label for the global stats section.
        static let statsHeaderTitle = "The Collective"

        /// Header label for the friends list section.
        static let friendsHeaderTitle = "Your Circle"

        /// Label for total hours focused stat.
        static let hoursLabel = "Hours Reclaimed"

        /// Label for total redirected stat.
        static let redirectedLabel = "Redirected"

        /// Label for active members stat.
        static let activeLabel = "Returning Daily"

        /// Label for live members stat.
        static let liveLabel = "Members Active"

        /// Subtitle shown below "The Collective" header.
        static let statsSubtitle = "Community Focus Activity"

        /// Error message when community data fails to load.
        static let loadErrorMessage = "Could not load community data."

        /// Retry button label.
        static let retryLabel = "Try again"
    }

    // MARK: - Subscription Notifications

    /// All subscription notification copy, centralized per project convention.
    /// Voice: observational, factual. Identity-framed, never price-based.
    enum SubscriptionCopy {

        // MARK: Day 11-14 Trial Upsell — identity-framed, never motivational

        /// Day 11 of the trial.
        static let upsellDay11 = "Eleven days. The pattern is on the record."

        /// Day 12 of the trial.
        static let upsellDay12 = "Twelve days. This is no longer a trial."

        /// Day 13 of the trial.
        static let upsellDay13 = "Three days left. Your data is here when you decide."

        /// Day 14 of the trial — last day.
        static let upsellDay14 = "Last day. You already know."

        // MARK: Post-Trial — factual, 1 per week for 30 days

        /// Week 1 after trial ends.
        static let postTrialWeek1 = "Your sessions are still on record."

        /// Week 2 after trial ends.
        static let postTrialWeek2 = "The hours you directed are still logged."

        /// Week 3 after trial ends.
        static let postTrialWeek3 = "Your history is here."

        /// Week 4 / 30-day final message.
        static let postTrialFinal = "Your data is still here."
    }

    // MARK: - Algorithm Audit

    /// All copy for the Algorithm Audit feature.
    /// Voice: observational, factual. The audit surfaces mechanisms, it does not judge usage.
    enum AlgorithmAudit {

        /// Section title used in Settings and notification content.
        static let sectionTitle = "Algorithm Audit"

        /// Onboarding intro headline.
        static let onboardingIntro = "The platforms you use are designed to keep you scrolling. This is how."

        /// Skip button label shown on all audit sub-steps during onboarding.
        static let onboardingSkip = "Skip for now"

        /// Platform selection headline.
        static let selectPlatformsTitle = "Which platforms compete for your attention?"

        /// Platform selection subtitle.
        static let selectPlatformsSubtitle = "Select the ones you use most."

        /// Prefix shown before each question's context explanation.
        static let questionContextPrefix = "How it works: "

        /// Commitment review headline.
        static let commitmentTitle = "Your commitments"

        /// Commitment review subtitle.
        static let commitmentSubtitle = "Concrete changes you can make. Select the ones that fit."

        /// Interstitial shown after audit completion.
        static let auditComplete = "Noted."

        /// 30-day check-in notification body.
        static let checkInPrompt = "It has been 30 days. Worth checking in."

        /// Audit history screen title.
        static let historyTitle = "Audit History"

        /// Retake action label in Settings and check-in view.
        static let retakeAction = "Take the audit again"

        /// Empty state for audit history.
        static let noAuditsYet = "No audits yet."

        // MARK: Response Options

        /// Response option: never.
        static let responseNever = "Never"

        /// Response option: rarely.
        static let responseRarely = "Rarely"

        /// Response option: sometimes.
        static let responseSometimes = "Sometimes"

        /// Response option: often.
        static let responseOften = "Often"

        // MARK: Check-In Triggers

        /// Check-in header for redirect rate increase.
        static let checkInRedirectHeader = "Your redirect rate is up."

        /// Check-in subtitle for redirect rate increase.
        static let checkInRedirectSubtitle = "You have been breaking focus more often this week. Something may have shifted."

        /// Check-in header for new platform added.
        static let checkInNewPlatformHeader = "New platform on the list."

        /// Check-in subtitle for new platform added.
        static let checkInNewPlatformSubtitle = "You added a new app to your block list. Worth understanding how it works."

        /// Check-in subtitle for 30-day periodic.
        static let checkInPeriodicSubtitle = "Your last audit was a while ago. Platforms change. Your awareness should keep pace."
    }
}
