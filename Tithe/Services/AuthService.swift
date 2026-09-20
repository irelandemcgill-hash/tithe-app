import Foundation
import AuthenticationServices
import CryptoKit
import FirebaseAuth
import FirebaseCrashlytics
import FirebaseFirestore
import FirebaseFunctions
import SwiftData

// MARK: - AuthService

/// Manages Firebase Auth sign-in flows, auth state persistence, and UserProfile creation.
///
/// Sign in with Apple uses a 3-step nonce flow required by Firebase:
///   1. Generate random nonce → store raw nonce in `currentNonce`
///   2. Apple receives the SHA256 hash of the nonce in the request
///   3. Firebase receives the raw nonce (and verifies it matches the hash Apple used)
///
/// Apple credentials are single-use: displayName and email are ONLY populated on the first sign-in.
/// Both are captured and stored to Firestore and SwiftData before the session ends.
///
/// Auth state persists automatically via Firebase's Keychain-backed session storage.
/// The `addStateDidChangeListener` fires immediately on app launch with the persisted user.
///
/// Target membership: Tithe ONLY. Do not add to extension targets.
@MainActor
class AuthService: NSObject, ObservableObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {

    // MARK: - Published State

    @Published var currentUser: FirebaseAuth.User?
    @Published var isLoading = false
    @Published var errorMessage: String?

    /// True once the auth-state listener has fired at least once — i.e. the
    /// Keychain-backed session restore has ANSWERED, whether with a user or
    /// with nil. `currentUser` alone cannot distinguish "not restored yet"
    /// from "genuinely signed out", and the splash handoff (SplashHandoff)
    /// needs that distinction or every signed-in cold launch would flash the
    /// sign-in gate. Never resets: the first answer is the boot answer.
    @Published private(set) var hasRestoredInitialAuth = false

    // MARK: - Private State

    private var currentNonce: String?
    private var authStateHandle: AuthStateDidChangeListenerHandle?
    private var modelContext: ModelContext?

    /// FD-130(a), fix round 2, 2026-09-20. Bound in `TitheApp.init()` to `onboardingState.reset()`
    /// — the ONLY correct local purge (`OnboardingState.swift:606-630`): its `@Published`
    /// properties (`isOnboardingComplete`, `linkedAccount`, `selectedMethod`, etc., `:210-296`)
    /// each carry a `didSet` write-back, and `reset()` clears them BEFORE sweeping the App Group,
    /// in that order, deliberately. A DIRECT `AppGroupPurge.everything()` call from here (fix
    /// round 1's design) wiped disk while the live `OnboardingState` object — which keeps running
    /// after sign-out (`SettingsView.swift:381`) — still held the departing member's values in
    /// memory: the next member was routed past onboarding (`isOnboardingComplete` still `true`)
    /// and shown the previous member's bank line, and any subsequent property assignment
    /// re-persisted the stale in-memory value right back into the just-purged suite.
    var onMemberChanged: (() -> Void)?

    // MARK: - Init / Deinit

    override init() {
        super.init()
        // Auth state persists in Keychain automatically.
        // Listener fires immediately on launch if a user session exists.
        //
        // FD-130(a), fix round 1, 2026-09-20. This listener is THE single place a signed-in
        // user is established, for BOTH ways that happens: an interactive Sign in with Apple
        // (`signInToFirebase`'s `Auth.auth().signIn(with:)` doesn't set `currentUser` itself —
        // this listener does, as a side effect of that call succeeding) AND a passive restore
        // of an already-persisted session at cold launch (this listener fires with the
        // existing user immediately, before any interactive flow runs). Hooking here, rather
        // than only inside `signInToFirebase`, catches both in one place — matching how
        // `currentUser` itself is set — rather than duplicating the check at every place a
        // sign-in could originate.
        authStateHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            self?.currentUser = user
            // The restore has answered — the splash may hand off (see the
            // property's doc). Set AFTER currentUser so a reader woken by this
            // flag never sees a stale nil user.
            self?.hasRestoredInitialAuth = true
            // Tag Crashlytics with user ID for attributable crash reports
            Crashlytics.crashlytics().setUserID(user?.uid ?? "")
            if let uid = user?.uid { self?.applySignInUIDChange(uid: uid) }
        }
    }

    deinit {
        if let handle = authStateHandle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }

    // MARK: - Configuration

    /// Called from TitheApp.init() after the ModelContainer is ready.
    /// Provides the main context used to create/update UserProfile records.
    func configure(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Sign in with Apple

    /// Starts the Sign in with Apple authorization flow.
    ///
    /// Generates a cryptographically secure nonce, stores the raw value for Firebase,
    /// and sends the SHA256 hash to Apple per the nonce protocol.
    func startSignInWithApple() {
        // Parked sign-in item (whole-plan review, 2026-09-20 fix wave): clear the previous
        // attempt's error before starting a retry, so the new spinner never sits over a stale
        // failure line.
        errorMessage = nil
        // FD-124(g), 2026-09-20. The only sign-in route the app has — every outcome from here
        // is recorded, and none of them is a personal value. Placed after `errorMessage = nil`
        // (not literally first) — `SignInThresholdTests.test_startSignInWithAppleClearsThePriorErrorBeforeRetrying`
        // pins that line as the function's first statement.
        TitheLog.auth.notice("sign in with apple: authorization requested")
        let nonce = randomNonceString()
        currentNonce = nonce
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(nonce) // Apple receives the HASH; Firebase receives the raw nonce
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()
    }

    // ASAuthorizationControllerDelegate — success
    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        guard let appleCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let nonce = currentNonce,
              let tokenData = appleCredential.identityToken,
              let tokenString = String(data: tokenData, encoding: .utf8) else {
            TitheLog.auth.error("sign in with apple: the Apple credential was incomplete (no identity token, or no stored nonce)")
            errorMessage = CopyBank.SignIn.errorInvalidCredential
            return
        }

        // OAuthProvider.appleCredential passes fullName here.
        // fullName is ONLY populated on the first sign-in — capture it now.
        let firebaseCredential = OAuthProvider.appleCredential(
            withIDToken: tokenString,
            rawNonce: nonce,
            fullName: appleCredential.fullName
        )

        let capturedFullName = appleCredential.fullName
        let capturedEmail = appleCredential.email

        Task {
            await signInToFirebase(
                with: firebaseCredential,
                appleFullName: capturedFullName,
                appleEmail: capturedEmail
            )
        }
    }

    // ASAuthorizationControllerDelegate — failure
    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        // FD-124(g), 2026-09-20. `.notice`, not `.error`: `.canceled` (1001) is a member
        // changing their mind, not a fault.
        TitheLog.auth.notice("sign in with apple: authorization ended, ASAuthorizationError code \((error as? ASAuthorizationError)?.code.rawValue ?? -1, privacy: .public)")
        errorMessage = Self.memberMessage(for: error)
    }

    /// Members never see plumbing (raw NSError text violates the register —
    /// found on-device 2026-07-19: "AuthorizationError error 1000" rendered
    /// verbatim on the sign-in screen). Maps the common AuthenticationServices
    /// failures to CopyBank strings; user-cancelled stays silent.
    static func memberMessage(for error: Error) -> String? {
        guard let asError = error as? ASAuthorizationError else {
            return CopyBank.SignIn.errorGeneric
        }
        switch asError.code {
        case .canceled:
            // The member changed their mind — not an error, no message.
            return nil
        case .unknown:
            // Fires when the device has no Apple Account signed in.
            return CopyBank.SignIn.errorNoAppleAccount
        case .notInteractive, .failed, .invalidResponse, .notHandled:
            return CopyBank.SignIn.errorGeneric
        @unknown default:
            return CopyBank.SignIn.errorGeneric
        }
    }

    // ASAuthorizationControllerPresentationContextProviding
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first ?? UIWindow()
    }

    // MARK: - Firebase Sign-In (Apple)

    private func signInToFirebase(
        with credential: OAuthCredential,
        appleFullName: PersonNameComponents?,
        appleEmail: String?
    ) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let result = try await Auth.auth().signIn(with: credential)
            let isNewUser = result.additionalUserInfo?.isNewUser ?? false
            TitheLog.auth.notice("sign in with apple: signed in, isNewUser=\(isNewUser, privacy: .public)")

            if isNewUser {
                // Apple credential is single-use — displayName and email will be nil on subsequent sign-ins.
                // Format the name from PersonNameComponents while we still have it.
                let displayName: String
                if let components = appleFullName {
                    let formatted = PersonNameComponentsFormatter().string(from: components)
                    displayName = formatted.isEmpty ? (result.user.displayName ?? "Tithe Member") : formatted
                } else {
                    displayName = result.user.displayName ?? "Tithe Member"
                }
                let email = appleEmail ?? result.user.email ?? ""

                await createUserProfile(uid: result.user.uid, displayName: displayName, email: email)

                // Dwolla customer creation is deliberately NOT done here — members on
                // the charity or wellbeing paths share NO data with Dwolla. Do not
                // reintroduce eager creation (founder decision, 2026-07-06).
                //
                // CORRECTED 2026-08-02 (audit, Area 4): this comment used to defer
                // creation to "Screen9A KYC submit" — that screen was DELETED in the
                // self-transfer pivot, and createDwollaCustomer now has zero call
                // sites anywhere (BankConnectionService.swift:393; verified). There
                // is currently NO path that creates a Dwolla customer; the savings
                // rail is dark and its activation plan is verified self-transfer
                // (FUTURE-PATH-SELF-TRANSFER.md), which needs no Dwolla customer.
                // The dormant server-side Dwolla machinery stays for a someday
                // auto-ACH upgrade (decision packet #8).
            }
        } catch {
            // FD-124(g), 2026-09-20. Domain and code ONLY. Never `localizedDescription`:
            // Firebase auth errors can embed the account's email address, and this line is
            // `.public` by design.
            TitheLog.auth.error("sign in with apple: firebase sign-in failed, \((error as NSError).domain, privacy: .public) \((error as NSError).code, privacy: .public)")
            // Firebase-side failure (network, token exchange). Member-facing
            // register: no plumbing.
            errorMessage = CopyBank.SignIn.errorGeneric
        }
    }

    /// Signs out the current user. Auth state listener sets `currentUser` to nil.
    ///
    /// FD-130(a), staged 2026-09-20 (not yet founder-ruled). A prior version of this staged
    /// branch purged local App-Group data on sign-out; controller review (fix round 1) found
    /// that design wrong: the obligation ledger has no server mirror
    /// (`backend/functions/index.js:187`; `ConsequenceStore`, key
    /// `"tithe.consequence.records"`), so purging on sign-OUT would let the SAME member erase
    /// an outstanding obligation just by signing out and back in, and would strand an active
    /// session's shield with no way to end early until its scheduled end. Sign-out is back to
    /// exactly what it was before this branch. The actual defect (a DIFFERENT member signing in
    /// on this device inheriting the previous member's local state) is handled at sign-IN
    /// instead — see `handleSignInUIDChange(newUID:defaults:)`, hooked from the auth-state
    /// listener in `init()`.
    func signOut() throws {
        try Auth.auth().signOut()
    }

    // MARK: - Sign-In UID Transition (FD-130(a), fix round 1 2026-09-20; reworked fix round 2)

    /// The three things a newly-established signed-in uid can mean against the LAST uid this
    /// device saw, and what each one does to local-only state.
    enum SignInUIDOutcome: Equatable {
        /// A different member than last time — the previous member's local-only state must not
        /// leak into this member's first session.
        case purgeThenStore
        /// No prior uid was ever stored (a fresh install, or an upgrade from a build that
        /// predates this key) — nothing to compare against, so nothing is purged. Purging here
        /// would wipe a REAL member's own ledger for no reason tied to a member change.
        case storeOnly
        /// Same member as last time (the overwhelmingly common case: every ordinary relaunch).
        case doNothing
    }

    /// Pure — no I/O, no side effects, injectable-free. Testable in complete isolation from
    /// UserDefaults or Firebase.
    nonisolated static func signInUIDOutcome(previousUID: String?, newUID: String) -> SignInUIDOutcome {
        guard let previousUID else { return .storeOnly }
        return previousUID == newUID ? .doNothing : .purgeThenStore
    }

    /// Fix round 2, I2. The nil-safe decision the auth-state listener calls — extracted so the
    /// listener's uid handling is pinned (see `RedesignSourceScan` tests) rather than living only
    /// as an inline `if let` that a future edit could quietly drop. `uid == nil` (a sign-out, or
    /// any other listener fire with no user) reads NOTHING conditional and writes NOTHING: it
    /// returns `nil` before touching `defaults` at all, so the stored key is unchanged and no
    /// purge of any kind runs. Still `nonisolated` so `applySignInUIDChange` — itself needing to
    /// run synchronously inside the listener closure — can call it without `await`.
    nonisolated static func handleAuthStateChange(
        uid: String?,
        defaults: UserDefaults = AppGroup.defaults
    ) -> SignInUIDOutcome? {
        guard let uid else { return nil }
        return signInUIDOutcome(previousUID: defaults.string(forKey: AppGroup.Keys.lastSignedInUID), newUID: uid)
    }

    /// Instance-level orchestration for a newly-established uid — the listener's one call
    /// (`if let uid = user?.uid { self?.applySignInUIDChange(uid: uid) }`). Runs
    /// `handleAuthStateChange`'s decision, then does exactly the work each outcome calls for:
    ///
    /// - `.purgeThenStore`: `onMemberChanged?()` FIRST — the live-object-aware local purge
    ///   (`OnboardingState.reset()`, bound in `TitheApp.init()`), which clears its own
    ///   `@Published` properties (in memory AND on disk, each via its own `didSet`) and only
    ///   THEN sweeps the App Group, in that order, on purpose (`OnboardingState.swift:606-630`).
    ///   A raw `AppGroupPurge.everything()` call here — fix round 1's design — is NOT run: it
    ///   would wipe disk while the live `OnboardingState` object kept the departing member's
    ///   values in memory, and `reset()` already performs that exact sweep AND the bank-data
    ///   purge (`linkedAccount`/`linkedDestinationAccount` `didSet`s clear
    ///   `LinkedAccountStore` — the same two calls `purgeLocalBankData()` makes — so calling
    ///   `purgeLocalBankData()` here too would be the same work twice for no reason). Only the
    ///   SwiftData half is NOT covered by `reset()` (it never touches SwiftData), so
    ///   `purgeStaleLocalUserProfile` still runs here. The new uid is written LAST, after
    ///   `reset()`'s sweep — writing first would have the sweep erase the very key that was just
    ///   written, since `AppGroupPurge.everything()` sweeps every `tithe.`-prefixed key including
    ///   `AppGroup.Keys.lastSignedInUID`.
    /// - `.storeOnly`: writes the new uid, nothing else.
    /// - `.doNothing`: no-op.
    func applySignInUIDChange(uid: String, defaults: UserDefaults = AppGroup.defaults) {
        guard let outcome = Self.handleAuthStateChange(uid: uid, defaults: defaults) else { return }
        switch outcome {
        case .purgeThenStore:
            onMemberChanged?()
            purgeStaleLocalUserProfile(keeping: uid)
            defaults.set(uid, forKey: AppGroup.Keys.lastSignedInUID)
        case .storeOnly:
            defaults.set(uid, forKey: AppGroup.Keys.lastSignedInUID)
        case .doNothing:
            break
        }
    }

    /// The SwiftData half of a member change. `deleteAccount()` below deletes every local
    /// `UserProfile` row unconditionally (a device is assumed single-member); a member CHANGE
    /// needs the same discipline, or `createUserProfile(uid:...)` would insert the new member's
    /// row ALONGSIDE the departing member's stale one (its lookup only checks for a
    /// pending-auth sentinel or a row matching the NEW uid — a row for a different, old uid
    /// matches neither, so it survives untouched otherwise). Does not touch `SchemaV4.swift` —
    /// this only fetches and deletes existing rows through the same `ModelContext` API
    /// `deleteAccount()` already uses.
    ///
    /// NOT covered here, per fix round 2 review I1 (a founder question, not solved): `FocusSession`
    /// has no `userProfile` relationship (`SchemaV4.swift:275`), so this cascade does not reach
    /// it — a member change purges the identity and the obligation ledger, but session HISTORY
    /// (the Ledger's `FocusSession` rows) survives for the next member on this device.
    private func purgeStaleLocalUserProfile(keeping newUID: String) {
        guard let context = modelContext else { return }
        do {
            let staleProfiles = try context.fetch(FetchDescriptor<SchemaV4.UserProfile>())
                .filter { $0.firebaseUID != newUID }
            for profile in staleProfiles {
                context.delete(profile)
            }
            try context.save()
        } catch {
            TitheLog.auth.error("AuthService: stale UserProfile cleanup failed — \(error)")
        }
    }

    // MARK: - Account Deletion

    /// Permanently deletes the user's account and all associated data.
    ///
    /// Server-side (deleteAccount Cloud Function):
    ///   1. Revokes Plaid access tokens via itemRemove
    ///   2. Deactivates the Dwolla customer if one exists
    ///   3. Deletes all Firestore subcollections (plaidItems, transfers,
    ///      sessionEvents, connections, consequences, consents, integrations —
    ///      the last covering the Google Calendar OAuth refresh token)
    ///   4. Deletes the Firestore user document
    ///   5. Deletes the Firebase Auth account
    /// An ACH-records retention hold exists server-side behind a constant,
    /// pending counsel's Nacha answer (counsel pack Q2).
    ///
    /// Client-side (after server succeeds):
    ///   - Deletes local SwiftData UserProfile
    ///   - Clears Keychain (linked account credentials)
    ///   - Clears onboarding state so re-registration starts fresh
    ///   - Clears the editorial-imagery disk cache (R9 slot system). Cached
    ///     rotations are CONTENT, not member data — every member holding the
    ///     same rotation holds byte-identical files, produced from a public
    ///     manifest — so this is not a privacy obligation. It is here because
    ///     leaving a directory of the member's app on disk after they asked
    ///     for the account to be gone is the residue Guideline 5.1.1(v) is
    ///     about, and the cost is one directory removal.
    ///
    /// Required by Apple App Store Review Guidelines (5.1.1) and Plaid production requirements.
    func deleteAccount() async throws {
        isLoading = true
        defer { isLoading = false }

        // Call server to delete Plaid items, Firestore data, and Auth account
        let callable = Functions.functions().httpsCallable("deleteAccount")
        let _ = try await callable.call([:])

        // Clear local SwiftData UserProfile
        if let context = modelContext {
            do {
                let allProfiles = try context.fetch(FetchDescriptor<SchemaV4.UserProfile>())
                for profile in allProfiles {
                    context.delete(profile)
                }
                try context.save()
            } catch {
                TitheLog.auth.error("AuthService: SwiftData cleanup failed — \(error)")
            }
        }

        // Clear Keychain (linked bank account)
        Self.purgeLocalBankData()

        // Clear cached editorial imagery (R9). See the deletion inventory in
        // this method's doc comment for why content, not member data, is
        // purged here anyway.
        ImageryService.clearCacheDirectory()

        // Auth state listener will set currentUser = nil when Firebase detects the deletion
    }

    /// Removes every local copy of the linked bank account. Extracted from
    /// `deleteAccount()` as a seam so the deletion path's local cleanup can be
    /// pinned by tests without a Firebase call.
    nonisolated static func purgeLocalBankData() {
        let store = LinkedAccountStore()
        store.clear()                     // .source + legacy key + App Group copy
        store.clear(role: .destination)
    }

    // MARK: - UserProfile Creation

    /// Creates or updates UserProfile in SwiftData AND mirrors to Firestore (non-fatal).
    ///
    /// SwiftData logic:
    /// - If a UserProfile with firebaseUID == "pending-auth" exists (migration sentinel),
    ///   update it with the real UID, displayName, and email.
    /// - If a UserProfile with the real UID already exists, leave it untouched.
    /// - Otherwise, insert a new UserProfile.
    ///
    /// Firestore logic:
    /// - Write only if the document does not exist (first sign-in guard).
    /// - Failure is non-fatal: local SwiftData is the authoritative source.
    private func createUserProfile(uid: String, displayName: String, email: String) async {
        guard let context = modelContext else {
            TitheLog.auth.error("AuthService: modelContext not configured — UserProfile not created")
            return
        }

        // SwiftData: check for pending-auth sentinel or existing real-UID profile
        do {
            let pendingDescriptor = FetchDescriptor<SchemaV4.UserProfile>(
                predicate: #Predicate { $0.firebaseUID == "pending-auth" }
            )
            let existingDescriptor = FetchDescriptor<SchemaV4.UserProfile>(
                predicate: #Predicate { $0.firebaseUID == uid }
            )

            let pendingProfiles = try context.fetch(pendingDescriptor)
            let existingProfiles = try context.fetch(existingDescriptor)

            if let pending = pendingProfiles.first {
                // Upgrade migration sentinel profile to real auth
                pending.firebaseUID = uid
                pending.displayName = displayName
                pending.email = email
            } else if existingProfiles.isEmpty {
                // First sign-in — insert fresh UserProfile
                let profile = SchemaV4.UserProfile(
                    firebaseUID: uid,
                    displayName: displayName,
                    email: email
                )
                context.insert(profile)
            }
            // If existingProfiles is non-empty: profile already exists, no action needed

            try context.save()
        } catch {
            TitheLog.auth.error("AuthService: SwiftData UserProfile upsert failed — \(error)")
        }

        // Firestore: mirror profile on first sign-in only (doc-exists guard)
        //
        // PRIVACY NOTE (V2 community foundation): users/{uid} carries account
        // identity only — displayName, email, createdAt — the fields backend
        // flows (invites, session events, deletion) require. The V2 community
        // fields on the local SchemaV4.UserProfile (communityOptIn,
        // profileVisibility, valuesFingerprint, membershipTier) are NEVER
        // mirrored here unless communityOptIn == true; that mirroring lands
        // with V2. Do not add community fields to this write, and do not
        // change the existing fields — the backend depends on them.
        let ref = Firestore.firestore().collection("users").document(uid)
        do {
            let doc = try await ref.getDocument()
            guard doc.exists == false else { return }
            try await ref.setData([
                "displayName": displayName,
                "email": email,
                "createdAt": FieldValue.serverTimestamp()
            ])
        } catch {
            // Non-fatal — local SwiftData UserProfile is still valid
            TitheLog.auth.error("AuthService: Firestore profile write failed — \(error)")
        }
    }

    // MARK: - Nonce Helpers

    /// Generates a cryptographically secure random nonce string.
    /// Length defaults to 32 characters, using a URL-safe character set.
    private func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        let charset = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        var remaining = length
        while remaining > 0 {
            let randoms: [UInt8] = (0..<16).map { _ in
                var r: UInt8 = 0
                SecRandomCopyBytes(kSecRandomDefault, 1, &r)
                return r
            }
            randoms.forEach { r in
                guard remaining > 0 else { return }
                if r < charset.count {
                    result.append(charset[Int(r)])
                    remaining -= 1
                }
            }
        }
        return result
    }

    /// Returns the lowercase hex-encoded SHA256 hash of the input string.
    private func sha256(_ input: String) -> String {
        let data = Data(input.utf8)
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }
}
