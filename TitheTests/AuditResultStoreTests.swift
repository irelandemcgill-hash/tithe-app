import XCTest
@testable import Tithe

final class AuditResultStoreTests: XCTestCase {

    func testAResultRoundTripsEveryPieceOfMemberInput() throws {
        // Ratings arrays match AuditContent.statements.count (4), and the
        // fourth slot is left at -1 — the documented "unset" sentinel
        // AuditFlowView writes for a statement the member never rated. A
        // fixture that used a different length or never hit -1 would
        // round-trip without proving the actual shape the flow persists.
        let result = AuditResult(
            selectedPlatforms: ["Instagram", "TikTok"],
            ratings: ["Instagram": [2, 0, 1, -1], "TikTok": [1, 1, 2, 3]],
            commitments: ["Turn off their notifications"],
            completedAt: Date(timeIntervalSince1970: 1_760_000_000)
        )
        let data = try JSONEncoder().encode(result)
        let back = try JSONDecoder().decode(AuditResult.self, from: data)
        XCTAssertEqual(back, result,
                       "every piece of what the member told us survives the trip — that is the whole promise")
    }

    func testAResultKnowsWhetherItHasAnythingToRestore() {
        XCTAssertFalse(AuditResult.empty.isRestorable,
                       "an empty result must not masquerade as a saved audit")
        XCTAssertTrue(AuditResult(selectedPlatforms: ["X"], ratings: [:], commitments: [],
                                  completedAt: Date()).isRestorable)
    }

    // MARK: - AuditResultStore (Task 2)

    func testAnEmptyStoreReturnsNilNotAnEmptyAudit() {
        let store = AuditResultStore(defaults: Self.freshDefaults())
        XCTAssertNil(store.load(),
                     "no saved audit is nil — never an empty result the UI would render as saved")
    }

    /// `AuditResultStore.load()`'s doc comment claims nil covers TWO cases:
    /// nothing was ever saved, AND the blob cannot be decoded. Only the first
    /// half had a test — this one pins the second. Without it, a truncated or
    /// half-written blob could decode to `.empty` (or worse, a garbage
    /// partial value) and Task 3's restore would treat that as "isRestorable"
    /// content, showing the member a saved-but-blank audit under a screen
    /// that told them it was saved — the promise failing in a new costume.
    func testACorruptBlobLoadsAsNilNotAnEmptyAudit() {
        let defaults = Self.freshDefaults()
        defaults.set(Data("not json".utf8), forKey: AppGroup.Keys.auditResult)
        XCTAssertNil(AuditResultStore(defaults: defaults).load(),
                     "a corrupt audit is no audit — never .empty, which restore would render as a saved blank")
    }

    func testSavedResultLoadsBackIdentically() {
        let defaults = Self.freshDefaults()
        let store = AuditResultStore(defaults: defaults)
        let result = AuditResult(selectedPlatforms: ["Reddit"], ratings: ["Reddit": [0, 2, -1, -1]],
                                 commitments: ["Evenings"], completedAt: Date(timeIntervalSince1970: 1))
        store.save(result)
        XCTAssertEqual(store.load(), result)
    }

    func testClearRemovesTheAudit() {
        let defaults = Self.freshDefaults()
        let store = AuditResultStore(defaults: defaults)
        store.save(AuditResult(selectedPlatforms: ["X"], ratings: [:], commitments: [], completedAt: Date()))
        store.clear()
        XCTAssertNil(store.load(), "clear() is the deletion path — a survivor here is member data left standing")
    }

    // MARK: - Persistence key freeze (Task 2, Step 6a)

    /// `AuditResult.selectedPlatforms` and `.commitments` are keyed by these
    /// exact display strings — `AuditContent.platforms[].name` and
    /// `AuditContent.commitments[].title` — because `AuditFlowView` writes
    /// the member's choices into the store as the same strings it renders.
    /// `ratings` is additionally keyed by statement POSITION, so a reorder of
    /// `AuditContent.statements` silently re-labels every saved rating with
    /// no length change and no error — the same orphaning shape one field
    /// over. A copy rename here (softening a commitment, adding "(Twitter)"
    /// to a platform, reordering two statements) is invisible everywhere
    /// else: `selectedPlatforms.contains` and `commitments.contains` just
    /// return false for the old value, the filtered checklist silently drops
    /// the member's saved choice, and `AuditFlowView`'s closing screen still
    /// says the audit is saved. No error, no migration, no log line — a
    /// renamed or reordered copy string quietly orphans a member's saved
    /// answers. This test exists so that change fails this test instead of
    /// orphaning a member's data.
    func testPersistenceKeysAreFrozenToTheDisplayStringsMemberDataIsKeyedBy() {
        XCTAssertEqual(
            AuditContent.platforms.map(\.name),
            ["Instagram", "TikTok", "YouTube", "X", "Reddit"],
            "AuditResult.selectedPlatforms is keyed by these exact platform names — a rename orphans saved audits"
        )
        XCTAssertEqual(
            AuditContent.commitments.map(\.title),
            [
                "Turn off their notifications",
                "Move them off the home screen",
                "Grayscale during a session",
                "Log out after each session",
            ],
            "AuditResult.commitments is keyed by these exact commitment titles — a rename orphans saved audits"
        )
        XCTAssertEqual(
            AuditContent.statements,
            [
                "Plays the next video before you choose to keep watching.",
                "Puts accounts you don't follow in front of you.",
                "Notifies you to come back after you've left.",
                "Keeps the feed loading so there's no end to reach.",
            ],
            "AuditResult.ratings is keyed by statement POSITION — a reorder or append re-labels saved ratings silently"
        )
    }

    // MARK: - Restore gating (Task 3)

    /// `AuditFlowView.shouldRestore` is the pinned rule for whether an
    /// appearing audit should hydrate `@State` from the store. It must say
    /// yes only at `.intro` (a mid-flow rebuild must never yank a member
    /// backward into old answers) and only when the saved result is
    /// `isRestorable` (an absent or empty save is not a saved audit).
    func testRestoreHappensOnlyAtTheStartAndOnlyWithRealContent() {
        let real = AuditResult(selectedPlatforms: ["X"], ratings: [:], commitments: [], completedAt: Date())
        XCTAssertTrue(AuditFlowView.shouldRestore(step: .intro, saved: real))
        XCTAssertFalse(AuditFlowView.shouldRestore(step: .ratings, saved: real),
                       "hydrating mid-flow would yank a member backward into old answers")
        XCTAssertFalse(AuditFlowView.shouldRestore(step: .intro, saved: nil))
        XCTAssertFalse(AuditFlowView.shouldRestore(step: .intro, saved: .empty),
                       "an empty saved result is not a saved audit")
    }

    // MARK: - Save-time ratings normalization (Task 3, plan amendments)

    /// `AuditFlowView.normalizedRatings` is what the save site actually
    /// writes. Deselecting a platform in A2 after rating it in A3 mutates
    /// only `selectedPlatforms` (`toggle(&selectedPlatforms, _)`), leaving a
    /// stale entry in `ratings` that `orderedSelected` merely hides from the
    /// UI. An unnormalized save would persist input the member visibly
    /// withdrew — this pins that it does not.
    func testNormalizedRatingsDropsEntriesForDeselectedPlatforms() {
        let ratings = ["Instagram": [2, 0, 1, -1], "TikTok": [1, 1, 2, 3]]
        let normalized = AuditFlowView.normalizedRatings(ratings, selectedPlatforms: ["Instagram"])
        XCTAssertEqual(normalized, ["Instagram": [2, 0, 1, -1]],
                       "TikTok was unchecked after being rated — its ratings must not survive the save")
    }

    // MARK: - Deletion inventory (Task 4, task #42)

    /// The LIVE path a member's Delete Account actually runs:
    /// `SettingsView.swift:436` calls `authService.deleteAccount()` then
    /// `onboardingState.reset()`. `OnboardingStore.clear()` has ZERO
    /// production callers (its only call sites are
    /// `TitheTests/OnboardingStoreTests.swift`), so a test that pinned only
    /// `clear()` would prove nothing about what deleting an account actually
    /// does — that is the exact mistake this task was rewritten to avoid.
    ///
    /// Uses the real App Group suite rather than an isolated one: neither
    /// `OnboardingState` nor `OnboardingStore` has an injectable-defaults
    /// seam the way `AuditResultStore` does (every `OnboardingStore` method
    /// reaches `AppGroup.defaults` directly), and every other test in this
    /// codebase that exercises `OnboardingState` (see `OnboardingStoreTests`,
    /// `CharityPickerRoutingTests`) already does the same. Adding that seam
    /// would mean threading an injected suite through ~15 `OnboardingStore`
    /// methods and every `OnboardingState` property — out of scope for a
    /// task whose job is purging one key. `AuditResultStore`'s own suite
    /// injection is unaffected and still lets this test target the saved
    /// audit precisely.
    func testDeletingTheAccountPurgesTheSavedAudit() {
        let auditStore = AuditResultStore()
        auditStore.save(AuditResult(selectedPlatforms: ["X"], ratings: [:], commitments: [],
                                    completedAt: Date()))

        // reset() is what SettingsView:436 calls after deleteAccount(); clear()
        // has no production callers, so pinning clear() alone pins nothing.
        OnboardingState().reset()

        XCTAssertNil(auditStore.load(),
                     "task #42: Delete Account must leave no audit standing")
    }

    // MARK: - Task 7: wants (additive model)

    /// The round trip half of the additive promise: a FRESH record (one
    /// that already carries a "wants" key) must round-trip that field
    /// exactly like every other field.
    func testWantsRoundTripsThroughEncodeDecode() throws {
        let result = AuditResult(
            selectedPlatforms: ["Instagram"],
            ratings: ["Instagram": [0, 1, 2, -1]],
            commitments: [],
            wants: ["My mornings", "Time with people"],
            completedAt: Date(timeIntervalSince1970: 1_760_000_100)
        )
        let data = try JSONEncoder().encode(result)
        let back = try JSONDecoder().decode(AuditResult.self, from: data)
        XCTAssertEqual(back, result, "wants round-trips exactly like every other field")
    }

    /// THE NAMED MUTANT this task pins against: "legacy decode drops
    /// commitments -> dies." Hand-builds the JSON a record saved BEFORE
    /// this task shipped would actually contain — no "wants" key at all —
    /// and decodes it directly (not via `AuditResult(...)` then re-encode,
    /// which would trivially carry `wants` along and prove nothing about
    /// the ACTUAL legacy shape on disk). A decoder that used the
    /// synthesized `init(from:)` would throw `keyNotFound` here; a
    /// decoder that dropped or corrupted `commitments` while adding
    /// `wants` support would pass encode/decode but fail this exact
    /// assertion. Neither may happen: the record must decode successfully,
    /// `wants` must be `[]`, and `commitments`/`ratings`/`selectedPlatforms`
    /// must be intact.
    func testLegacyRecordWithoutWantsDecodesWithCommitmentsIntact() throws {
        let legacyJSON = """
        {
            "selectedPlatforms": ["Instagram", "Reddit"],
            "ratings": {"Instagram": [2, 0, 1, 3]},
            "commitments": ["Turn off their notifications", "Log out after each session"],
            "completedAt": 1700000000
        }
        """
        let data = Data(legacyJSON.utf8)
        let decoded = try JSONDecoder().decode(AuditResult.self, from: data)

        XCTAssertEqual(decoded.wants, [], "a record saved before this field existed has no wants — must decode to empty, never throw")
        XCTAssertEqual(decoded.commitments, ["Turn off their notifications", "Log out after each session"],
                       "the legacy commitments must survive completely intact — this is the named mutant")
        XCTAssertEqual(decoded.selectedPlatforms, ["Instagram", "Reddit"])
        XCTAssertEqual(decoded.ratings, ["Instagram": [2, 0, 1, 3]])
    }

    func testEmptyResultDefaultsWantsToEmpty() {
        XCTAssertEqual(AuditResult.empty.wants, [])
    }

    func testSavedResultWithWantsLoadsBackIdentically() {
        let defaults = Self.freshDefaults()
        let store = AuditResultStore(defaults: defaults)
        let result = AuditResult(selectedPlatforms: ["X"], ratings: [:], commitments: [],
                                 wants: ["Focus at work"], completedAt: Date(timeIntervalSince1970: 2))
        store.save(result)
        XCTAssertEqual(store.load(), result)
    }

    // MARK: - Task 7: auditNoted echo-builder (pure function)

    /// THE OTHER NAMED MUTANT: "echo ignores wants -> dies." An
    /// implementation that always returned the neutral line regardless of
    /// input would pass `testNotedEchoLineIsNeutralWhenWantsIsEmpty` alone
    /// but fail every test below it.
    func testNotedEchoLineForASingleWant() {
        XCTAssertEqual(
            AuditFlowView.notedEchoLine(for: ["My mornings"]),
            "You want your mornings back. Nothing is set yet. You set your own Tithe."
        )
    }

    /// "Time with people" maps to "time with people" WITHOUT a leading
    /// "your" — the node's own choice (`AuditContent.wantsEchoPhrase`'s doc
    /// comment) — pinned here so a "just add your to everything" cleanup
    /// pass regresses this exact word.
    func testNotedEchoLineForTwoWantsJoinsWithAnd() {
        XCTAssertEqual(
            AuditFlowView.notedEchoLine(for: ["My mornings", "Time with people"]),
            "You want your mornings and time with people back. Nothing is set yet. You set your own Tithe."
        )
    }

    func testNotedEchoLineForThreeWantsUsesCommasAndAFinalAnd() {
        XCTAssertEqual(
            AuditFlowView.notedEchoLine(for: ["My mornings", "Evenings at home", "Focus at work"]),
            "You want your mornings, your evenings at home and your focus at work back. Nothing is set yet. You set your own Tithe."
        )
    }

    func testNotedEchoLineForAllFourWants() {
        XCTAssertEqual(
            AuditFlowView.notedEchoLine(for: AuditContent.wants),
            "You want your mornings, your evenings at home, your focus at work and time with people back. Nothing is set yet. You set your own Tithe."
        )
    }

    /// The skip path (spec §3: "neutral line on skip") — an empty list
    /// renders the neutral tail ALONE, no "You want ... back." prefix.
    func testNotedEchoLineIsNeutralWhenWantsIsEmpty() {
        XCTAssertEqual(
            AuditFlowView.notedEchoLine(for: []),
            "Nothing is set yet. You set your own Tithe."
        )
    }

    /// `AuditFlowView.orderedWants` (read via the wiring below) reorders
    /// selection into `AuditContent.wants`'s canonical order regardless of
    /// tap order — proven here at the pure-function boundary the echo
    /// builder actually reads: handing it CANONICAL order versus a
    /// scrambled order produces different sentences, so the ordering
    /// discipline is load-bearing, not cosmetic.
    func testNotedEchoLineOrderIsWhateverItIsHandedNotResorted() {
        XCTAssertEqual(
            AuditFlowView.notedEchoLine(for: ["Focus at work", "My mornings"]),
            "You want your focus at work and your mornings back. Nothing is set yet. You set your own Tithe.",
            "the pure function trusts its input order — callers (orderedWants) own canonicalization"
        )
    }

    // MARK: - Task 13: platformVerdicts (additive model, register K.5)

    /// `AuditFlowView.normalizedVerdicts` is what the save site actually
    /// writes — same "drop entries for deselected platforms" rule
    /// `normalizedRatings` already holds (`testNormalizedRatingsDrops
    /// EntriesForDeselectedPlatforms` above), applied to the new field.
    func testNormalizedVerdictsDropsEntriesForDeselectedPlatforms() {
        let verdicts = ["Instagram": "worthIt", "TikTok": "notWorthIt"]
        let normalized = AuditFlowView.normalizedVerdicts(verdicts, selectedPlatforms: ["Instagram"])
        XCTAssertEqual(normalized, ["Instagram": "worthIt"],
                       "TikTok was unchecked after being rated — its verdict must not survive the save")
    }

    /// Persistence-key freeze for the verdict CODES themselves (same
    /// discipline `testPersistenceKeysAreFrozenToTheDisplayStringsMember
    /// DataIsKeyedBy` holds for platform/commitment/statement strings): a
    /// silent rename of `AuditVerdict`'s raw values would re-label every
    /// saved verdict with no error and no migration.
    func testPlatformVerdictCodesArePinnedToTheirRawValues() {
        XCTAssertEqual(AuditVerdict.worthIt.rawValue, "worthIt")
        XCTAssertEqual(AuditVerdict.notSure.rawValue, "notSure")
        XCTAssertEqual(AuditVerdict.notWorthIt.rawValue, "notWorthIt")
    }

    /// The round trip half of the additive promise: a FRESH record (one
    /// that already carries a "platformVerdicts" key) must round-trip that
    /// field exactly like every other field.
    func testPlatformVerdictsRoundTripsThroughEncodeDecode() throws {
        let result = AuditResult(
            selectedPlatforms: ["Instagram", "TikTok"],
            ratings: [:],
            commitments: [],
            wants: ["My mornings"],
            platformVerdicts: ["Instagram": "worthIt", "TikTok": "notSure"],
            completedAt: Date(timeIntervalSince1970: 1_760_000_200)
        )
        let data = try JSONEncoder().encode(result)
        let back = try JSONDecoder().decode(AuditResult.self, from: data)
        XCTAssertEqual(back, result, "platformVerdicts round-trips exactly like every other field")
    }

    /// THE NAMED MUTANT this task pins against: hand-builds the JSON a
    /// record saved BEFORE this task shipped would actually contain — a
    /// post-Task-7 record that already has "wants" but no
    /// "platformVerdicts" key at all — and decodes it directly. A decoder
    /// that used the synthesized `init(from:)` would throw `keyNotFound`
    /// here; a decoder that dropped or corrupted any other field while
    /// adding platformVerdicts support would pass encode/decode but fail
    /// this exact assertion. Neither may happen: the record must decode
    /// successfully, `platformVerdicts` must be `[:]`, and every other
    /// field must be intact.
    func testLegacyRecordWithoutPlatformVerdictsDecodesWithEverythingElseIntact() throws {
        let legacyJSON = """
        {
            "selectedPlatforms": ["Instagram", "Reddit"],
            "ratings": {"Instagram": [2, 0, 1, 3]},
            "commitments": ["Turn off their notifications"],
            "wants": ["My mornings", "Focus at work"],
            "completedAt": 1700000000
        }
        """
        let data = Data(legacyJSON.utf8)
        let decoded = try JSONDecoder().decode(AuditResult.self, from: data)

        XCTAssertEqual(decoded.platformVerdicts, [:],
                       "a record saved before this field existed has no verdicts — must decode to empty, never throw")
        XCTAssertEqual(decoded.wants, ["My mornings", "Focus at work"],
                       "the legacy wants must survive completely intact — this is the named mutant")
        XCTAssertEqual(decoded.commitments, ["Turn off their notifications"])
        XCTAssertEqual(decoded.selectedPlatforms, ["Instagram", "Reddit"])
        XCTAssertEqual(decoded.ratings, ["Instagram": [2, 0, 1, 3]])
    }

    func testEmptyResultDefaultsPlatformVerdictsToEmpty() {
        XCTAssertEqual(AuditResult.empty.platformVerdicts, [:])
    }

    func testSavedResultWithPlatformVerdictsLoadsBackIdentically() {
        let defaults = Self.freshDefaults()
        let store = AuditResultStore(defaults: defaults)
        let result = AuditResult(selectedPlatforms: ["X"], ratings: [:], commitments: [],
                                 platformVerdicts: ["X": "notWorthIt"], completedAt: Date(timeIntervalSince1970: 3))
        store.save(result)
        XCTAssertEqual(store.load(), result)
    }

    // MARK: - Helpers

    private static func freshDefaults() -> UserDefaults {
        let suite = UserDefaults(suiteName: "audit.tests.\(UUID().uuidString)")!
        return suite
    }
}
