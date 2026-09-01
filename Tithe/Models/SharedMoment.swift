import Foundation

// MARK: - SharedMoment (Community peer feed, J.2 override / spec §6)

/// A member's opt-in, per-moment share of a completed session. Structured
/// only — NO free text (K.8: this is what "eliminates free-text moderation
/// in v1" means; it does NOT eliminate trust/safety work — report/hide/
/// unshare/cascade below still apply to structured data, because a first
/// name + a path label is still user-generated social data).
///
/// Public fields are EXACTLY these four: `firstName`, `durationMinutes`,
/// `pathLabel`, `sharedAt`. Nothing else is ever written to the shared
/// collection — no amount, no charity name, no habit content, no custom
/// text of any kind (spec §6, binding enumeration). `authorUID` and
/// `sourceSessionID` are owner-scoped plumbing (author check, unshare/
/// cascade linkage) — NEVER rendered. `reportCount` and `isHidden` are
/// moderation-internal, server-managed fields — NEVER rendered, and never
/// client-writable past their create-time zero/false values (see
/// backend/firestore.rules `sharedMoments`).
///
/// This is the client-side mirror of the exact server-side enumeration in
/// `backend/firestore.rules`'s `keys().hasOnly([...])` guard — the two are
/// asserted to agree in SharedMomentTests.
struct SharedMoment: Codable, Identifiable, Equatable {
    let id: String                  // Firestore doc id
    let authorUID: String           // owner, for the security-rule author check — NEVER rendered
    let firstName: String           // public
    let durationMinutes: Int        // public — session length, not the stake
    let pathLabel: String           // public — "Future" / "Fitness" / "Philanthropy", never the amount/goal/cause name
    let sharedAt: Date              // public — share timestamp
    let sourceSessionID: String     // owner-scoped linkage for unshare/cascade — NEVER rendered
    var reportCount: Int            // moderation-internal — NEVER rendered
    var isHidden: Bool              // moderation-internal — NEVER rendered

    /// Explicit init — house rule for persisted/decoded models: a stored
    /// property that ever gains an inline default would silently drop out
    /// of the synthesized memberwise init (see FocusSession.sessionIntent).
    init(
        id: String,
        authorUID: String,
        firstName: String,
        durationMinutes: Int,
        pathLabel: String,
        sharedAt: Date,
        sourceSessionID: String,
        reportCount: Int,
        isHidden: Bool
    ) {
        self.id = id
        self.authorUID = authorUID
        self.firstName = firstName
        self.durationMinutes = durationMinutes
        self.pathLabel = pathLabel
        self.sharedAt = sharedAt
        self.sourceSessionID = sourceSessionID
        self.reportCount = reportCount
        self.isHidden = isHidden
    }

    enum CodingKeys: String, CodingKey {
        case id, authorUID, firstName, durationMinutes, pathLabel, sharedAt
        case sourceSessionID, reportCount, isHidden
    }
}

// MARK: - Public-metadata enumeration guard

extension SharedMoment {

    /// The exact set of fields the client ever WRITES to a `sharedMoments`
    /// document at create time (mirrors `backend/firestore.rules`'s
    /// `request.resource.data.keys().hasOnly([...])` list exactly — `id` is
    /// the Firestore doc id, never a field inside the document body).
    /// SharedMomentTests pins this list; a fifth field added here without a
    /// matching rules change is a live security regression, not a passing
    /// test.
    static let writableFieldEnumeration: Set<String> = [
        "authorUID", "firstName", "durationMinutes", "pathLabel",
        "sharedAt", "sourceSessionID", "reportCount", "isHidden",
    ]

    /// The path labels a moment may carry — mirrors the rules'
    /// `pathLabel in [...]` allowlist. Never the underlying redirect
    /// method's amount, goal, or cause name.
    static let allowedPathLabels: Set<String> = ["Future", "Fitness", "Philanthropy"]
}
