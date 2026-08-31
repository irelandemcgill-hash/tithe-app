import Foundation

/// What the member told the algorithm audit. Persisted so the flow's closing
/// sentence — "Your audit is saved" — is true (founder ruling G2). Navigation
/// position is deliberately absent: where they were is not a result.
///
/// MEMBER DATA — deletion inventory, task #42 (Delete Account blast radius).
/// Nothing purges this key today — that wiring is a later task in the
/// audit-persistence plan. See `AppGroup.Keys.auditResult` for the full
/// status.
struct AuditResult: Codable, Equatable {
    var selectedPlatforms: Set<String>
    /// platform name -> per-statement rating; -1 means unset, the same
    /// sentinel `AuditFlowView` uses in memory.
    var ratings: [String: [Int]]
    /// Frozen legacy field (pre-Task 7 "What will you change?" checklist).
    /// The commitmentsStep no longer collects new answers into this field —
    /// it asks the WANTS question instead — but the field itself is NEVER
    /// removed: doing so would break `Decodable` for every audit saved
    /// before this task shipped. Kept exactly as it was.
    var commitments: Set<String>
    /// ADDITIVE (Task 7, spec §4 item 2): what the member wants back,
    /// collected by the WANTS question that now occupies `commitmentsStep`.
    /// An ARRAY, not a `Set` — `AuditFlowView.notedEchoLine(for:)` reads
    /// this in `AuditContent.wants`'s own canonical order (never insertion/
    /// tap order), so the persisted shape must already carry that order.
    /// A record saved before this field existed has no "wants" key at all;
    /// `init(from:)` below decodes that as `[]`, never as a decode failure
    /// and never touching `commitments`. See
    /// `testLegacyRecordWithoutWantsDecodesWithCommitmentsIntact`.
    var wants: [String]
    /// ADDITIVE (Task 13, register K.5): the node's single-pick verdict per
    /// platform (`Tithe Prototype.dc.html` case 'auditRatings') — platform
    /// name (the same key `ratings`/`selectedPlatforms` already use) to
    /// `AuditVerdict.rawValue` ("worthIt"/"notSure"/"notWorthIt",
    /// `AuditFlowView`'s own encoding, distinct from the node's own
    /// 'worth'/'unsure'/'no' codes — see `CopyBank.Audit`'s doc comment).
    /// The 4-statement `ratings` field above is NOT replaced or migrated —
    /// it stays exactly as it was, retained for a future Clarity
    /// diagnostic; this field is a second, independent answer the ratings
    /// step now collects. A record saved before this field existed has no
    /// "platformVerdicts" key at all; `init(from:)` below decodes that as
    /// `[:]`, the same additive-decode discipline `wants` established in
    /// Task 7. See `testLegacyRecordWithoutPlatformVerdictsDecodesWith
    /// EverythingElseIntact`.
    var platformVerdicts: [String: String]
    var completedAt: Date

    init(selectedPlatforms: Set<String>, ratings: [String: [Int]], commitments: Set<String>,
         wants: [String] = [], platformVerdicts: [String: String] = [:], completedAt: Date) {
        self.selectedPlatforms = selectedPlatforms
        self.ratings = ratings
        self.commitments = commitments
        self.wants = wants
        self.platformVerdicts = platformVerdicts
        self.completedAt = completedAt
    }

    private enum CodingKeys: String, CodingKey {
        case selectedPlatforms, ratings, commitments, wants, platformVerdicts, completedAt
    }

    /// Custom decode (rather than the synthesized one) so an absent "wants"
    /// key — every record saved before this task — decodes to `[]` instead
    /// of throwing `keyNotFound`. Swift's synthesized `Decodable` does NOT
    /// fall back to a property's default value for a missing key; only a
    /// hand-written `init(from:)` using `decodeIfPresent` does. `encode(to:)`
    /// stays synthesized — providing a custom `init(from:)` alone does not
    /// suppress `Encodable` synthesis.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        selectedPlatforms = try container.decode(Set<String>.self, forKey: .selectedPlatforms)
        ratings = try container.decode([String: [Int]].self, forKey: .ratings)
        commitments = try container.decode(Set<String>.self, forKey: .commitments)
        wants = try container.decodeIfPresent([String].self, forKey: .wants) ?? []
        platformVerdicts = try container.decodeIfPresent([String: String].self, forKey: .platformVerdicts) ?? [:]
        completedAt = try container.decode(Date.self, forKey: .completedAt)
    }

    static let empty = AuditResult(selectedPlatforms: [], ratings: [:],
                                   commitments: [], wants: [], platformVerdicts: [:], completedAt: .distantPast)

    /// True when there is something worth putting back on screen. An empty
    /// result is not a saved audit — restoring one would show a member their
    /// "saved" audit as a blank checklist.
    var isRestorable: Bool { !selectedPlatforms.isEmpty }
}
