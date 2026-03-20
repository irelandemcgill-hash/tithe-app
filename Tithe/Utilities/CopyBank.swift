import Foundation

/// Centralized copy for the Tithe app.
/// Voice: Higher Self — composed, unhurried, direct. Never punish, always elevate.
enum CopyBank {

    // MARK: - Block Screen Greetings (shown during active session)

    static let blockScreenGreetings = [
        "You chose this time for yourself. Honor that.",
        "This is the version of you that follows through.",
        "What you protect today compounds tomorrow.",
        "Your attention is the most valuable thing you own.",
        "Right now, you're becoming who you want to be.",
        "Discipline is just love in action.",
        "You don't have to be perfect. You just have to stay.",
        "The real reward isn't after the timer. It's this moment.",
        "Every minute here is a vote for your best self.",
        "You're not missing out. You're investing in yourself.",
    ]

    // MARK: - Redirect Confirmation (warning step — before they commit)

    static let redirectConfirmation = [
        "You set this intention for a reason.",
        "Is this moment bigger than your goal?",
        "Your higher self is right here with you.",
        "The urge passes. The growth stays.",
    ]

    // MARK: - Redirect Prompts (shown after confirming redirect)

    static let redirectPrompts = [
        "This redirect turns distraction into something real.",
        "Every redirect is still a choice toward something better.",
        "You're not failing. You're choosing a different path forward.",
        "Even redirecting is a conscious choice. That matters.",
        "What you do next still defines you.",
    ]

    // MARK: - Method-Specific Redirect Warning Messages

    static func redirectWarningMessage(method: TitheMethod, amount: String, charityName: String?) -> String {
        switch method {
        case .future:
            return "\(amount) moves to your savings. Your future self will thank you."
        case .cause:
            if let name = charityName {
                return "\(amount) goes to \(name). Your attention just became someone's lifeline."
            }
            return "\(amount) goes to charity. Even this moment serves something greater."
        case .wellbeing:
            return "Your apps unlock when your body does the work. The body finishes what the mind started."
        }
    }

    // MARK: - Method-Specific Redirect Button Labels

    static func redirectButtonLabel(method: TitheMethod, amount: String) -> String {
        switch method {
        case .future:
            return "Redirect \u{2014} save \(amount)"
        case .cause:
            return "Redirect \u{2014} donate \(amount)"
        case .wellbeing:
            return "Redirect \u{2014} earn your unlock"
        }
    }

    // MARK: - Charity Redirect Prompts (post-confirmation, rotating)

    static let charityRedirectPrompts = [
        "Your distraction just became someone's opportunity.",
        "Not every redirect is a loss. This one is a gift.",
        "You chose to give. That's its own kind of discipline.",
    ]

    // MARK: - Fitness Encouragement (progress-based)

    static func fitnessMessage(progress: Double) -> String {
        let clamped = min(max(progress, 0), 1)
        for (range, messages) in fitnessEncouragement {
            if range.contains(clamped) {
                return messages.randomElement() ?? messages[0]
            }
        }
        return "Keep going."
    }

    static let fitnessEncouragement: [ClosedRange<Double>: [String]] = [
        0.0...0.25: [
            "You're moving. That's what matters.",
            "Every step forward is a step toward unlocking.",
            "Your body knows the way. Trust it.",
        ],
        0.25...0.50: [
            "Momentum is building. Keep going.",
            "You're earning this with every move.",
            "Halfway starts right here.",
        ],
        0.50...0.75: [
            "You're closer than you think.",
            "Every step is a vote for who you're becoming.",
            "Your body is earning what your mind chose.",
        ],
        0.75...1.0: [
            "Almost there. You've already done the hard part.",
            "The finish line is in sight. You've got this.",
            "One last push. Your future self is proud.",
        ],
    ]

    // MARK: - Session Complete

    static let sessionComplete = [
        "You did it. That discipline is yours to keep.",
        "Another session complete. You're building something real.",
        "You showed up and followed through. That's the win.",
        "Session complete. Your future self just got stronger.",
        "Focus compounds. You're proof of that right now.",
    ]

    // MARK: - Streak Milestones

    static let streakMilestones: [Int: String] = [
        3: "3 days in. Momentum is real.",
        7: "A full week of choosing yourself. Keep going.",
        14: "Two weeks strong. This is becoming who you are.",
        30: "30 days. You've built something real.",
        60: "60 days. This kind of consistency changes everything.",
        100: "100 days. You've proven what's possible.",
    ]

    // MARK: - Dashboard Greetings

    static let dashboardGreetings = [
        "Ready when you are.",
        "What will you protect today?",
        "Your time. Your intention. Your call.",
        "Let's make this time count.",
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
}
