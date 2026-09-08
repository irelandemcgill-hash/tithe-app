import Foundation

/// Part 2 plan 1, Task 3 (fix round 1, review ruling R11). The audit sub-flow's state and its
/// single `AuditResult` save, extracted out of `RedesignAuditFlow` (now a thin view) into a
/// plain, testable model — so "exactly one `AuditResult` is saved on noted -> primary, with the
/// right fields" is proven by a behavioural XCTest (`RedesignAuditFlowModelTests`) instead of
/// the source-scan pin (`RedesignAuditFlowPinTests`) the review flagged and this round deletes.
///
/// Step order mirrors the shipped `AuditFlowView.Step` (intro -> platforms -> ratings ->
/// commitments -> noted). Each intent mirrors one screen's primary action exactly; the view
/// wires screens to these intents and touches nothing else on `step`/`platforms`/`ratings`/
/// `commitments` directly (`@Published private(set)`).
@MainActor
final class RedesignAuditFlowModel: ObservableObject {
    enum Step {
        case intro, platforms, ratings, commitments, noted
    }

    @Published private(set) var step: Step
    @Published private(set) var platforms: Set<String>
    @Published private(set) var ratings: [String: AuditRatingValue] = [:]
    @Published private(set) var commitments: Set<String> = []

    private let store: AuditResultStore
    private let now: () -> Date

    /// Ruling R24 (final-review wave): mirrors `AuditFlowView.restoreIfNeeded()`
    /// (`Tithe/Screens/AuditFlowView.swift:303-309`) and its own `shouldRestore(step:saved:)`
    /// gate (`:58-61`) — hydrate from a previously saved, restorable record only when this
    /// model is starting on `.intro` (the same node the shipped flow restores on). A DEBUG seed
    /// landing on a later step (`initialStep != .intro`) never hydrates, so the verification
    /// seeds stay deterministic.
    init(store: AuditResultStore = AuditResultStore(), now: @escaping () -> Date = Date.init,
         initialStep: Step = .intro, initialPlatforms: Set<String> = []) {
        self.store = store
        self.now = now
        self.step = initialStep
        if initialStep == .intro, let saved = store.load(), saved.isRestorable {
            self.platforms = saved.selectedPlatforms
            self.ratings = Dictionary(uniqueKeysWithValues: saved.platformVerdicts.compactMap { key, rawValue in
                AuditRatingValue(rawValue: rawValue).map { (key, $0) }
            })
            self.commitments = saved.commitments
        } else {
            self.platforms = initialPlatforms
        }
    }

    /// `RedesignAuditMapping.orderedPlatforms(_:)` — canonical `RedesignAuditPlatform.allCases`
    /// order, never `.sorted()` or `Set` (tap) order (Ruling R9).
    var orderedPlatforms: [String] {
        RedesignAuditMapping.orderedPlatforms(platforms)
    }

    /// `AuditCommitmentOption.options(forLabels:)` — canonical `allCases` order (Ruling R5).
    var notedCommitments: [AuditCommitmentOption] {
        AuditCommitmentOption.options(forLabels: commitments)
    }

    // MARK: - Intents (mirror the five screens' primary actions and back controls exactly)

    /// `auditIntro`'s primary action.
    func begin() {
        step = .platforms
    }

    /// `auditPlatforms`'s primary action.
    func pickPlatforms(_ picked: Set<String>) {
        platforms = picked
        step = .ratings
    }

    /// `auditRatings`'s primary action.
    func rate(_ picked: [String: AuditRatingValue]) {
        ratings = picked
        step = .commitments
    }

    /// `auditCommitments`'s primary action.
    func pickCommitments(_ picked: Set<String>) {
        commitments = picked
        step = .noted
    }

    /// `auditNoted`'s primary action. Saves ONE `AuditResult` through
    /// `RedesignAuditMapping.result(...)` and the real `AuditResultStore`, and returns — it does
    /// NOT advance `step` or call any completion closure. The view calls `onComplete` itself
    /// after this returns, matching the shipped flow's shape.
    ///
    /// Ruling R20 (final-review wave): when nothing was picked on `auditPlatforms`
    /// (`platforms` is empty), the rated platforms — the fallback three the member actually
    /// answered for, `AuditRatingsScreen`'s own fallback — become the saved selection. In every
    /// case, a verdict whose key is not in the FINAL selection is dropped before saving,
    /// mirroring `AuditFlowView.normalizedRatings(_:selectedPlatforms:)`
    /// (`Tithe/Screens/AuditFlowView.swift:63-72`).
    func finish() {
        let finalPlatforms = platforms.isEmpty ? Set(ratings.keys) : platforms
        let normalizedRatings = ratings.filter { finalPlatforms.contains($0.key) }
        store.save(RedesignAuditMapping.result(platforms: finalPlatforms, ratings: normalizedRatings, commitments: commitments, now: now()))
    }

    /// The four in-flow back controls. `.intro` is deliberately NOT a case here — the view
    /// routes `auditIntro`'s back control to its own `onBack` (Ruling R8: it leaves the
    /// sub-flow entirely, back to `theDeal`), never to this method.
    func back() {
        switch step {
        case .intro: break
        case .platforms: step = .intro
        case .ratings: step = .platforms
        case .commitments: step = .ratings
        case .noted: step = .commitments
        }
    }
}
