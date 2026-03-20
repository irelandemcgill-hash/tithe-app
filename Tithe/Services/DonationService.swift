import Foundation
import SwiftUI

/// Manages the Every.org charity donation flow.
/// In DEBUG builds, uses a mock that simulates the flow without opening a browser.
/// In RELEASE builds, generates Every.org donate URLs and handles redirect callbacks.
@MainActor
class DonationService: ObservableObject {

    enum Mode {
        case live
        case mock
    }

    // MARK: - Published State

    @Published var donationState: DonationState = .idle
    @Published var selectedCharity: Charity?
    @Published var lastDonation: DonationResult?

    // MARK: - Internal

    let mode: Mode
    private let store = DonationStore()

    /// Pending donation amount (set before opening browser, used when callback arrives)
    var pendingAmount: Double = 5.0

    // MARK: - Init

    init(mode: Mode? = nil) {
        if let mode {
            self.mode = mode
        } else {
            #if DEBUG
            self.mode = .mock
            #else
            self.mode = .live
            #endif
        }

        // Load last donation from shared container
        self.lastDonation = store.loadLastDonation()
        self.selectedCharity = store.loadSelectedCharity()
    }

    // MARK: - Public API

    /// Build the Every.org donation URL for a given charity and amount.
    func donateURL(charity: Charity, amount: Double) -> URL {
        var components = URLComponents(string: "https://www.every.org/\(charity.everyOrgSlug)")!
        components.queryItems = [
            URLQueryItem(name: "amount", value: String(Int(amount))),
            URLQueryItem(name: "frequency", value: "ONCE"),
            URLQueryItem(name: "success_url", value: "tithe://donation-complete"),
            URLQueryItem(name: "exit_url", value: "tithe://donation-exit"),
            URLQueryItem(name: "no_exit", value: "false"),
        ]
        return components.url!
    }

    /// Start a donation flow. In mock mode, simulates success. In live mode, sets state to .donating.
    func startDonation(charity: Charity, amount: Double) async {
        selectedCharity = charity
        pendingAmount = amount
        store.saveSelectedCharity(charity)

        switch mode {
        case .mock:
            await mockDonate(charity: charity, amount: amount)
        case .live:
            donationState = .donating
            // In live mode, the caller opens SFSafariViewController with donateURL().
            // The flow continues when handleDonationComplete() is called from the deep link.
        }
    }

    /// Called from the deep link handler when Every.org redirects to tithe://donation-complete.
    func handleDonationComplete() {
        guard let charity = selectedCharity else {
            donationState = .failed
            return
        }

        let result = DonationResult(
            charityName: charity.name,
            charitySlug: charity.everyOrgSlug,
            amount: pendingAmount,
            timestamp: Date()
        )

        store.saveLastDonation(result)
        lastDonation = result
        donationState = .completed(result)
    }

    /// Called from the deep link handler when the user exits Every.org without donating.
    func handleDonationExit() {
        donationState = .idle
    }

    /// Reset to initial state.
    func reset() {
        donationState = .idle
    }

    // MARK: - Mock Implementation

    private func mockDonate(charity: Charity, amount: Double) async {
        donationState = .donating

        // Simulate network delay
        try? await Task.sleep(for: .seconds(1.5))

        let result = DonationResult(
            charityName: charity.name,
            charitySlug: charity.everyOrgSlug,
            amount: amount,
            timestamp: Date()
        )

        store.saveLastDonation(result)
        lastDonation = result
        donationState = .completed(result)
    }
}

// MARK: - Donation Store (App Group persistence)

struct DonationStore {

    private static let suiteName = "group.com.takeyourtithe.tithe"
    private static let lastDonationKey = "lastDonation"
    private static let selectedCharityKey = "selectedCharity"

    private var defaults: UserDefaults? {
        UserDefaults(suiteName: Self.suiteName)
    }

    func saveLastDonation(_ result: DonationResult) {
        guard let data = try? JSONEncoder().encode(result) else { return }
        defaults?.set(data, forKey: Self.lastDonationKey)
    }

    func loadLastDonation() -> DonationResult? {
        guard let data = defaults?.data(forKey: Self.lastDonationKey),
              let result = try? JSONDecoder().decode(DonationResult.self, from: data)
        else { return nil }
        return result
    }

    func saveSelectedCharity(_ charity: Charity) {
        guard let data = try? JSONEncoder().encode(charity) else { return }
        defaults?.set(data, forKey: Self.selectedCharityKey)
    }

    func loadSelectedCharity() -> Charity? {
        guard let data = defaults?.data(forKey: Self.selectedCharityKey),
              let charity = try? JSONDecoder().decode(Charity.self, from: data)
        else { return nil }
        return charity
    }

    func clear() {
        defaults?.removeObject(forKey: Self.lastDonationKey)
        defaults?.removeObject(forKey: Self.selectedCharityKey)
    }
}
