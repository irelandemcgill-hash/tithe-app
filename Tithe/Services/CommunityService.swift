import Foundation
import FirebaseFirestore
import FirebaseFunctions
import SwiftData

// MARK: - CommunityService

/// Manages Firestore real-time listener lifecycle for the Community tab.
///
/// Listener lifecycle (COMM-05):
///   - startListening(uid:) opens snapshot listeners on `stats/global` and
///     `users/{uid}/connections`, plus per-friend `users/{friendUid}` listeners
///     for `isInSession` updates. Guards against double-subscription.
///   - stopListening() removes all listeners and sets registrations to nil.
///     Called from CommunityView.onDisappear and scenePhase .background.
///
/// All Firestore errors are non-fatal (logged, not thrown) — matching AuthService pattern.
///
/// Target membership: Tithe main app only.
@MainActor
final class CommunityService: ObservableObject {

    // MARK: - Published State

    @Published var stats: CommunityStats = .empty
    @Published var friends: [FriendStatus] = []
    @Published var hasActiveFriends: Bool = false

    /// Number of friends currently in an active focus session. Derived from
    /// `friends`; pure read, no Firestore traffic. Used by CommunityView's
    /// AmbientPresenceModifier to scale the warmth of the background tint
    /// from 0% (no active friends) to 100% (every friend in session).
    var activeFriendCount: Int {
        friends.filter(\.isInSession).count
    }
    @Published var inviteURL: URL? = nil
    @Published var connectionToast: String? = nil
    @Published var isLoading: Bool = true
    @Published var loadError: String? = nil
    /// User-facing error message from the most recent invite flow (generate or
    /// resolve). Observed by CommunityView to surface a destructive toast.
    /// Cleared by the consumer after display, or before the next call.
    @Published var inviteError: String? = nil

    // MARK: - Invite Cap State (matches backend F1/F2 schema)

    /// Remaining invites the user can generate before hitting the backend cap.
    /// Default 3 mirrors the server-side default for legacy users without the
    /// field. Decremented optimistically on a successful `generateInviteLink`
    /// and re-fetched authoritatively each `startListening`.
    @Published var inviteCount: Int = 3

    /// Maximum invites the user can hold. Always 3 today but stored on the
    /// user document so the cap can change server-side without a client deploy.
    @Published var inviteLimit: Int = 3

    /// True once `startListening` has read the user document for invite fields.
    /// CommunityView uses this to avoid flickering "3 of 3 remaining" before
    /// the true count loads (e.g. for a user who already exhausted their cap).
    @Published var inviteCountLoaded: Bool = false

    // MARK: - Constants

    /// Maximum number of per-friend snapshot listeners to prevent unbounded Firestore reads.
    /// Friends beyond this limit appear in the list but do not receive live status updates.
    private static let maxFriendListeners = 20

    // MARK: - Private State

    private var statsListener: ListenerRegistration?
    private var friendsListener: ListenerRegistration?
    private var friendStatusListeners: [String: ListenerRegistration] = [:]
    private let db = Firestore.firestore()

    /// SwiftData model context, injected via configure(modelContext:).
    /// Required by writePresence to read the local UserProfile's opt-in state.
    private var modelContext: ModelContext?

    // MARK: - Init / Deinit

    init() {}

    // MARK: - Configuration

    /// Called from TitheApp.init() after the ModelContainer is ready — same
    /// pattern as AuthService/AuditService. Provides the main context used to
    /// read the local SchemaV4.UserProfile (communityOptIn, membershipTier).
    func configure(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    deinit {
        // Defensive: ensure Firestore listeners are removed if service is deallocated
        // without stopListening() being called (e.g., future architecture changes).
        statsListener?.remove()
        friendsListener?.remove()
        for (_, listener) in friendStatusListeners { listener.remove() }
    }

    // MARK: - Listener Lifecycle (COMM-05)

    /// Opens Firestore listeners for community stats and the current user's friend list.
    ///
    /// Idempotent: calling this more than once before `stopListening()` is a no-op.
    /// The `statsListener == nil` guard prevents duplicate listener registrations
    /// that would cause doubled state updates and inflated Firestore read charges.
    func startListening(uid: String) {
        guard !uid.isEmpty else {
            // No authenticated user — don't open listeners on invalid paths
            return
        }
        guard statsListener == nil else {
            // Already listening — guard against double-subscription (Research pitfall 2)
            return
        }

        isLoading = true
        loadError = nil

        // 0. One-shot fetch of the user's invite cap state. The user doc is
        // mutated by Cloud Functions (decrement on generate, increment on
        // first-session replenishment), not by the client — a getDocument
        // call on startup is sufficient and avoids a third snapshot listener.
        // The optimistic decrement in generateInviteLink fills the gap
        // between fetches so the UI stays accurate during a single session.
        db.document("users/\(uid)").getDocument { [weak self] snapshot, error in
            guard let self else { return }
            if let error = error {
                TitheLog.community.error("[CommunityService] invite cap fetch error: \(error)")
                // Leave the defaults in place; mark loaded so the UI stops
                // showing the placeholder. A failed read does not block the
                // user from trying to generate — the backend stays authoritative.
                Task { @MainActor in self.inviteCountLoaded = true }
                return
            }
            let data = snapshot?.data() ?? [:]
            let count = data["inviteCount"] as? Int ?? 3
            let limit = data["inviteLimit"] as? Int ?? 3
            Task { @MainActor in
                self.inviteCount = count
                self.inviteLimit = limit
                self.inviteCountLoaded = true
            }
        }

        // 1. Global community stats listener
        statsListener = db.document("stats/global").addSnapshotListener { [weak self] snapshot, error in
            guard let self else { return }
            if let error = error {
                TitheLog.community.error("[CommunityService] stats/global listener error: \(error)")
                self.loadError = CopyBank.Community.loadErrorMessage
                self.isLoading = false
                return
            }
            if let data = snapshot?.data() {
                self.stats = CommunityStats(from: data)
            }
            self.isLoading = false
            self.loadError = nil
        }

        // 2. Friends (connections) collection listener — capped at maxFriendListeners
        //    to prevent unbounded Firestore reads when a user has many connections.
        friendsListener = db.collection("users/\(uid)/connections")
            .order(by: "connectedAt", descending: true)
            .limit(to: Self.maxFriendListeners)
            .addSnapshotListener { [weak self] snapshot, error in
            guard let self = self else { return }
            if let error = error {
                TitheLog.community.error("[CommunityService] connections listener error: \(error)")
                return
            }
            guard let documents = snapshot?.documents else { return }

            // Build FriendStatus list from connection documents.
            // isInSession will be updated by individual per-friend listeners below.
            var updatedFriends: [FriendStatus] = documents.compactMap { doc in
                let data = doc.data()
                guard let displayName = data["displayName"] as? String else { return nil }
                let connectedAtTimestamp = data["connectedAt"] as? Timestamp
                let connectedAt = connectedAtTimestamp?.dateValue() ?? Date()
                return FriendStatus(
                    id: doc.documentID,
                    displayName: displayName,
                    isInSession: false,
                    connectedAt: connectedAt
                )
            }

            // Preserve current isInSession values from existing per-friend listeners
            for i in updatedFriends.indices {
                if let existing = self.friends.first(where: { $0.id == updatedFriends[i].id }) {
                    updatedFriends[i].isInSession = existing.isInSession
                }
            }

            self.friends = Self.sortFriends(updatedFriends)
            self.hasActiveFriends = self.friends.contains { $0.isInSession }

            // 3. Per-friend isInSession listeners
            // Remove listeners for friends no longer in the connections list
            let currentFriendIds = Set(updatedFriends.map(\.id))
            let removedIds = Set(self.friendStatusListeners.keys).subtracting(currentFriendIds)
            for id in removedIds {
                self.friendStatusListeners[id]?.remove()
                self.friendStatusListeners.removeValue(forKey: id)
            }

            // Add listeners for new friends (capped at maxFriendListeners)
            for friend in updatedFriends where self.friendStatusListeners[friend.id] == nil
                && self.friendStatusListeners.count < Self.maxFriendListeners {
                let friendId = friend.id
                let listener = self.db.document("users/\(friendId)").addSnapshotListener { [weak self] snapshot, error in
                    guard let self = self else { return }
                    if let error = error {
                        TitheLog.community.error("[CommunityService] friend status listener error for \(friendId): \(error)")
                        return
                    }
                    let isInSession = snapshot?.data()?["isInSession"] as? Bool ?? false
                    if let idx = self.friends.firstIndex(where: { $0.id == friendId }) {
                        self.friends[idx].isInSession = isInSession
                        self.friends = Self.sortFriends(self.friends)
                        self.hasActiveFriends = self.friends.contains { $0.isInSession }
                    }
                }
                self.friendStatusListeners[friendId] = listener
            }
        }
    }

    /// Removes all Firestore listeners and sets all registrations to nil.
    ///
    /// Call from CommunityView.onDisappear and scenePhase .background.
    func stopListening() {
        statsListener?.remove()
        statsListener = nil

        friendsListener?.remove()
        friendsListener = nil

        for (_, listener) in friendStatusListeners {
            listener.remove()
        }
        friendStatusListeners.removeAll()
    }

    // MARK: - Sorting (static for testability)

    /// Sorts friends: active (isInSession == true) first, then alphabetical by displayName
    /// within each group.
    static func sortFriends(_ friends: [FriendStatus]) -> [FriendStatus] {
        friends.sorted {
            if $0.isInSession != $1.isInSession {
                return $0.isInSession  // active first
            }
            return $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending
        }
    }

    // MARK: - Invite Flow

    /// Calls the `generateInviteToken` Cloud Function and sets `inviteURL` on success.
    /// On failure (e.g. backend invite cap exhausted), sets `inviteError` so the
    /// CommunityView toast surfaces a specific recoverable message rather than
    /// silently swallowing the error.
    /// Decrements `inviteCount` optimistically on success — the backend is
    /// authoritative and any drift will reconcile on the next `startListening`.
    func generateInviteLink() {
        Task { @MainActor in self.inviteError = nil }
        let callable = Functions.functions().httpsCallable("generateInviteToken")
        callable.call([:]) { [weak self] result, error in
            if let error = error {
                TitheLog.community.error("[CommunityService] generateInviteToken error: \(error)")
                let message = Self.inviteErrorMessage(from: error)
                Task { @MainActor in
                    self?.inviteError = message
                }
                return
            }
            if let urlString = (result?.data as? [String: Any])?["url"] as? String,
               let url = URL(string: urlString) {
                Task { @MainActor in
                    self?.inviteURL = url
                    // Optimistic decrement — server has already debited; we just
                    // mirror it so the UI counter shifts without waiting for the
                    // next startListening read.
                    self?.inviteCount = max(0, (self?.inviteCount ?? 1) - 1)
                }
            }
        }
    }

    /// Calls the `resolveInviteToken` Cloud Function.
    /// On success, sets `connectionToast` to "Connected with {friendName}".
    /// On failure, sets `inviteError` with a specific recovery message
    /// (invalid token, expired, already used, self-invite, cap reached).
    func resolveInviteToken(_ token: String) {
        Task { @MainActor in self.inviteError = nil }
        let callable = Functions.functions().httpsCallable("resolveInviteToken")
        callable.call(["token": token]) { [weak self] result, error in
            if let error = error {
                TitheLog.community.error("[CommunityService] resolveInviteToken error: \(error)")
                let message = Self.inviteErrorMessage(from: error)
                Task { @MainActor in
                    self?.inviteError = message
                }
                return
            }
            if let friendName = (result?.data as? [String: Any])?["friendName"] as? String {
                Task { @MainActor in
                    self?.connectionToast = "\(CopyBank.Community.connectionToastPrefix) \(friendName)"
                }
            }
        }
    }

    /// Maps a Cloud Function error to user-facing copy. Falls back to a
    /// generic message for unrecognized strings rather than exposing the raw
    /// Firebase Functions error to the user. Voice stays observational: each
    /// message states what happened, no apology or coaching.
    /// Maps a Cloud Function error to user-facing copy. Strings rewritten by
    /// CMO to honor the brand register: "invitation" throughout (not "invite"),
    /// lowercase declarative form, no contractions, no "Try again" imperative.
    /// The button-vs-toast distinction is intentional — the button label
    /// describes static state ("no invitations to extend"), the toast
    /// responds to an attempted action ("no invitations left to extend.").
    /// The added word "left" and the closing period mark the toast as a
    /// response rather than a descriptor.
    private static func inviteErrorMessage(from error: Error) -> String {
        let message = error.localizedDescription
        if message.contains("invite-limit-reached") { return "no invitations left to extend." }
        if message.contains("invalid-token") { return "that link is not recognized." }
        if message.contains("token-already-used") { return "that invitation has already been accepted." }
        if message.contains("token-expired") { return "that invitation has expired." }
        if message.contains("cannot-connect-to-self") { return "that link is yours." }
        return "something went wrong on our end."
    }

    // MARK: - Session Event Writes

    /// Writes a session event to `users/{uid}/sessionEvents/{UUID}`.
    ///
    /// This triggers the Cloud Function that updates the `isInSession` field on the user document.
    /// Called by SessionService on session start (type: "start") and session end (type: "end").
    ///
    /// `sessionStartedAt` is included as `sessionStartTimestamp` when provided —
    /// the backend's "end" handler uses it to compute focused hours (without it,
    /// the hours contribution is silently zero). Pass it on every "end" event;
    /// "start" events omit it.
    func writeSessionEvent(uid: String, type: String, sessionStartedAt: Date? = nil) {
        let ref = db.collection("users/\(uid)/sessionEvents").document(UUID().uuidString)
        var payload: [String: Any] = [
            "type": type,
            "timestamp": FieldValue.serverTimestamp()
        ]
        if let sessionStartedAt {
            payload["sessionStartTimestamp"] = Timestamp(date: sessionStartedAt)
        }
        ref.setData(payload) { error in
            if let error = error {
                TitheLog.community.error("[CommunityService] writeSessionEvent error: \(error)")
            }
        }
    }

    // MARK: - Presence Writes (V2 foundation)

    /// Writes the user's live focus presence to `users/{uid}/presence/current`.
    ///
    /// PRIVACY HARD RULE: the local SchemaV4.UserProfile is read first, and
    /// unless `communityOptIn == true` this method returns WITHOUT touching
    /// Firestore. Opt-in defaults to false, so V1 writes no presence for
    /// anyone — the full pipeline exists for V2 to switch on.
    ///
    /// Field sources: `redirectMethod` from the App Group's selected method,
    /// `tier` from the profile's membershipTier. Merge write so future fields
    /// on the presence doc survive. Errors are non-fatal (logged, not thrown),
    /// matching the rest of this file.
    func writePresence(uid: String, isActive: Bool, sessionStartedAt: Date?, sessionSource: String) {
        guard !uid.isEmpty else { return }
        guard let context = modelContext else {
            TitheLog.community.debug("[CommunityService] presence skipped — modelContext not configured")
            return
        }

        let profile: SchemaV4.UserProfile?
        do {
            let descriptor = FetchDescriptor<SchemaV4.UserProfile>(
                predicate: #Predicate { $0.firebaseUID == uid }
            )
            profile = try context.fetch(descriptor).first
        } catch {
            TitheLog.community.error("[CommunityService] presence profile fetch failed: \(error)")
            return
        }

        guard let profile, profile.communityOptIn else {
            // Default posture — no opt-in, no write, nothing leaves the device.
            TitheLog.community.debug("[CommunityService] presence skipped — communityOptIn is false")
            return
        }

        var data: [String: Any] = [
            "isActiveSession": isActive,
            "sessionSource": sessionSource,
            "redirectMethod": AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod) ?? "",
            "tier": profile.membershipTier,
            "updatedAt": FieldValue.serverTimestamp()
        ]
        if let sessionStartedAt {
            data["sessionStartedAt"] = Timestamp(date: sessionStartedAt)
        } else {
            // Merge write — clear the stale start so an ended session never
            // reads as in-progress.
            data["sessionStartedAt"] = FieldValue.delete()
        }

        db.document("users/\(uid)/presence/current").setData(data, merge: true) { error in
            if let error = error {
                TitheLog.community.error("[CommunityService] writePresence error: \(error)")
            }
        }
    }

    // MARK: - Username Search

    /// Searches users by displayName prefix. Returns up to 10 results excluding the current user.
    func searchUsers(query: String, currentUID: String) async -> [FriendStatus] {
        let upperBound = query + "\u{f8ff}" // Unicode max char for Firestore range query
        do {
            let snapshot = try await db.collection("users")
                .whereField("displayName", isGreaterThanOrEqualTo: query)
                .whereField("displayName", isLessThanOrEqualTo: upperBound)
                .limit(to: 10)
                .getDocuments()

            return snapshot.documents.compactMap { doc -> FriendStatus? in
                guard doc.documentID != currentUID,
                      let displayName = doc.data()["displayName"] as? String else { return nil }
                let isInSession = doc.data()["isInSession"] as? Bool ?? false
                return FriendStatus(
                    id: doc.documentID,
                    displayName: displayName,
                    isInSession: isInSession,
                    connectedAt: Date()
                )
            }
        } catch {
            TitheLog.community.error("[CommunityService] searchUsers error: \(error)")
            return []
        }
    }
}
