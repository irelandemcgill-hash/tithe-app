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
    var pendingAmount: Double = TitheAmountPolicy.floor

    // MARK: - Init

    init(mode: Mode? = nil) {
        if let mode {
            self.mode = mode
        } else {
            #if DEBUG
            // Sim-verification hook for the live donation hand-off (the
            // SafariView cover in TitheApp): TITHE_DONATION_MODE=live forces
            // the real URL flow in a DEBUG build. Default stays .mock.
            // Removed by the ios-clean pass.
            if ProcessInfo.processInfo.environment["TITHE_DONATION_MODE"] == "live" {
                self.mode = .live
            } else {
                self.mode = .mock
            }
            #else
            self.mode = .live
            #endif
        }

        // Load last donation from shared container
        self.lastDonation = store.loadLastDonation()
        self.selectedCharity = store.loadSelectedCharity()

        #if DEBUG
        // Verification hook: force the live donation hand-off cover (TitheApp)
        // without driving a real session — pair with TITHE_DONATION_MODE=live.
        // Same deferred-set pattern as SessionService's phase hook (a cover
        // won't present a binding that is already true at first render).
        // Removed by the ios-clean pass.
        if ProcessInfo.processInfo.environment["TITHE_DONATION_PHASE"] == "donating" {
            selectedCharity = Charity.curated.first
            pendingAmount = TitheAmountPolicy.floor
            // 2.5s, not the 0.6-0.8s the session hook uses: a gate-condition
            // flag flickering during startup recreates the Gate-4 TabView, and
            // a cover binding that is already true at the new identity's first
            // render never presents. Production sets .donating on user action,
            // long past startup — this timing quirk is capture-tooling-only.
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
                self?.donationState = .donating
            }
        }
        #endif
    }

    // MARK: - Public API

    /// Build the Every.org donation URL for a given charity and amount.
    /// Returns nil when the slug produces an invalid URL — callers treat that
    /// as a failed-to-open flow (never force-unwrap on the money path).
    func donateURL(charity: Charity, amount: Double) -> URL? {
        guard var components = URLComponents(string: "https://www.every.org/\(charity.everyOrgSlug)") else {
            TitheLog.general.error("DonationService.donateURL: invalid charity slug — could not build URL")
            return nil
        }
        components.queryItems = [
            URLQueryItem(name: "amount", value: String(Int(amount))),
            URLQueryItem(name: "frequency", value: "ONCE"),
            URLQueryItem(name: "success_url", value: "tithe://donation-complete"),
            URLQueryItem(name: "exit_url", value: "tithe://donation-exit"),
            URLQueryItem(name: "no_exit", value: "false"),
        ]
        guard let url = components.url else {
            TitheLog.general.error("DonationService.donateURL: URL construction failed for slug")
            return nil
        }
        return url
    }

    /// Member-directed charity selection (build 23 — the charity picker and the
    /// Settings method switcher both call this). Persists immediately AND updates
    /// the published property, because `ConsequenceService.triggerCharity` reads
    /// THIS instance's `selectedCharity` at dispatch — before this method existed,
    /// nothing in Release ever set it, which is the nil-charity P0.
    func selectCharity(_ charity: Charity) {
        selectedCharity = charity
        store.saveSelectedCharity(charity)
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
            // .donating drives the SafariView cover in TitheApp — both the
            // fresh-consequence path (ConsequenceService.triggerCharity) and
            // the ledger-settle path (SettlementService.settleCharity) land
            // here. The flow resolves via the tithe://donation-complete /
            // donation-exit deep links, Safari's Close button (the cover's
            // onFinished), or ConsequenceService's 5-minute timeout.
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

    // MARK: - Save

    func saveLastDonation(_ result: DonationResult) {
        guard let data = try? JSONEncoder().encode(result) else {
            TitheLog.general.error("DonationStore.saveLastDonation: encode failed — completed donation record NOT persisted")
            return
        }
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.lastDonation)
    }

    func saveSelectedCharity(_ charity: Charity) {
        guard let data = try? JSONEncoder().encode(charity) else {
            TitheLog.general.error("DonationStore.saveSelectedCharity: encode failed — charity selection NOT persisted")
            return
        }
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.selectedCharity)
    }

    // MARK: - Load

    func loadLastDonation() -> DonationResult? {
        // Migrate from legacy bare key "lastDonation" if needed.
        if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.lastDonation) {
            return try? JSONDecoder().decode(DonationResult.self, from: data)
        }

        let legacyKey = "lastDonation"
        if let legacyData = AppGroup.defaults.data(forKey: legacyKey),
           let result = try? JSONDecoder().decode(DonationResult.self, from: legacyData) {
            AppGroup.defaults.set(legacyData, forKey: AppGroup.Keys.lastDonation)
            AppGroup.defaults.removeObject(forKey: legacyKey)
            return result
        }

        return nil
    }

    func loadSelectedCharity() -> Charity? {
        // Migrate from legacy bare key "selectedCharity" if needed.
        if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.selectedCharity) {
            return try? JSONDecoder().decode(Charity.self, from: data)
        }

        let legacyKey = "selectedCharity"
        if let legacyData = AppGroup.defaults.data(forKey: legacyKey),
           let charity = try? JSONDecoder().decode(Charity.self, from: legacyData) {
            AppGroup.defaults.set(legacyData, forKey: AppGroup.Keys.selectedCharity)
            AppGroup.defaults.removeObject(forKey: legacyKey)
            return charity
        }

        return nil
    }

    // MARK: - Clear

    func clear() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.lastDonation)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedCharity)
    }
}
