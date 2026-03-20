import Foundation

// MARK: - Charity Model

struct Charity: Identifiable, Codable, Equatable {
    let name: String
    let category: String
    let everyOrgSlug: String

    var id: String { everyOrgSlug }

    /// Curated charities shown during onboarding.
    static let curated: [Charity] = [
        Charity(name: "Doctors Without Borders", category: "Healthcare", everyOrgSlug: "doctors-without-borders"),
        Charity(name: "Khan Academy", category: "Education", everyOrgSlug: "khan-academy"),
        Charity(name: "The Nature Conservancy", category: "Environment", everyOrgSlug: "the-nature-conservancy"),
        Charity(name: "Feeding America", category: "Hunger Relief", everyOrgSlug: "feeding-america"),
        Charity(name: "St. Jude Children's", category: "Medical Research", everyOrgSlug: "st-jude-childrens-research-hospital"),
    ]
}

// MARK: - Donation State

enum DonationState: Equatable {
    case idle
    case donating
    case completed(DonationResult)
    case failed

    static func == (lhs: DonationState, rhs: DonationState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.donating, .donating), (.failed, .failed):
            return true
        case (.completed(let a), .completed(let b)):
            return a == b
        default:
            return false
        }
    }
}

// MARK: - Donation Result

struct DonationResult: Codable, Equatable {
    let charityName: String
    let charitySlug: String
    let amount: Double
    let timestamp: Date
}
