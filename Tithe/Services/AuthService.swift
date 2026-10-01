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

    // MARK: - Init / Deinit

    override init() {
        super.init()
        // Auth state persists in Keychain automatically.
        // Listener fires immediately on launch if a user session exists.
        authStateHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            self?.currentUser = user
            // The restore has answered — the splash may hand off (see the
            // property's doc). Set AFTER currentUser so a reader woken by this
            // flag never sees a stale nil user.
            self?.hasRestoredInitialAuth = true
            // Tag Crashlytics with user ID for attributable crash reports
            Crashlytics.crashlytics().setUserID(user?.uid ?? "")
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

    // MARK: - Email and password (plan 2026-09-28-email-sign-in, approved, register §T addendum 34)

    /// True once Firebase has queued a password-reset mail for the address the member
    /// typed; the sheet swaps its control for the sent line. Reset by the next attempt.
    @Published private(set) var resetSent: Bool = false

    /// The sheet calls this when it opens and when the address changes: a refusal or a
    /// reset-sent line from an earlier visit, or about another address, must not greet the
    /// member (seen on the 2026-09-28 walk: the sent line survived a close and reopen).
    func beginEmailAttempt() {
        errorMessage = nil
        resetSent = false
    }

    /// Signs an existing member in with email and password. Outcomes reach the member
    /// through `errorMessage` (register voice, never plumbing) and `currentUser` (the
    /// listener). Never logs the address.
    func signInWithEmail(_ email: String, password: String) async {
        errorMessage = nil
        resetSent = false
        TitheLog.auth.notice("email path: sign-in requested")
        isLoading = true
        defer { isLoading = false }
        do {
            _ = try await Auth.auth().signIn(
                withEmail: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password)
            TitheLog.auth.notice("email path: signed in")
        } catch {
            TitheLog.auth.error("email path: sign-in failed, \((error as NSError).domain, privacy: .public) \((error as NSError).code, privacy: .public)")
            errorMessage = EmailAuthRegister.memberMessage(forFirebaseError: error)
        }
    }

    /// Creates the account, then the Firestore profile the Apple path creates on a first
    /// sign-in (`createUserProfile`, same call, same fields). Apple gives a name; email
    /// does not, so the profile carries the placeholder the Apple path already uses.
    func createAccountWithEmail(_ email: String, password: String) async {
        errorMessage = nil
        resetSent = false
        TitheLog.auth.notice("email path: create requested")
        isLoading = true
        defer { isLoading = false }
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            let result = try await Auth.auth().createUser(withEmail: trimmed, password: password)
            TitheLog.auth.notice("email path: created and signed in")
            await createUserProfile(uid: result.user.uid, displayName: "Tithe Member", email: trimmed)
        } catch {
            TitheLog.auth.error("email path: create failed, \((error as NSError).domain, privacy: .public) \((error as NSError).code, privacy: .public)")
            errorMessage = EmailAuthRegister.memberMessage(forFirebaseError: error)
        }
    }

    /// Asks Firebase to mail a reset link. Returns true when queued; the address is never
    /// logged. Firebase answers `userNotFound` for an unknown address; the sheet shows the
    /// sent line either way so the control does not reveal which addresses exist (board
    /// G2e, reset sent: "Shown for an unknown address too, by design").
    func sendPasswordReset(to email: String) async -> Bool {
        errorMessage = nil
        TitheLog.auth.notice("email path: reset requested")
        do {
            try await Auth.auth().sendPasswordReset(
                withEmail: email.trimmingCharacters(in: .whitespacesAndNewlines))
            resetSent = true
            return true
        } catch let error as NSError where error.domain == AuthErrorDomain
                    && AuthErrorCode(rawValue: error.code) == .userNotFound {
            resetSent = true   // deliberate: no enumeration through the reset control
            return true
        } catch {
            TitheLog.auth.error("email path: reset failed, \((error as NSError).domain, privacy: .public) \((error as NSError).code, privacy: .public)")
            errorMessage = EmailAuthRegister.memberMessage(forFirebaseError: error)
            return false
        }
    }

    /// Signs out the current user. Auth state listener sets `currentUser` to nil.
    func signOut() throws {
        try Auth.auth().signOut()
    }

    // MARK: - Apple token revocation at deletion
    // Guideline 5.1.1(v); Apple: "Apps that support Sign in with Apple should use the Sign in
    // with Apple REST API to revoke user tokens." Firebase performs the REST exchange and
    // revocation with the Apple provider's OAuth code flow configuration (Team ID, Key ID,
    // private key) held in the Firebase console, never in this repo.
    // Plan .planning/plans/2026-09-30-apple-token-revocation.md.

    /// True when the signed-in account has an Apple grant to revoke. Email-only is false.
    var signedInWithApple: Bool {
        AppleRevocationRegister.carriesApple(
            providerIDs: Auth.auth().currentUser?.providerData.map(\.providerID) ?? [])
    }

    /// Asks Apple to re-authorize, confirms the credential is this account's Apple ID, then
    /// asks Firebase to revoke the Apple tokens. Throws `AppleRevocationFailure`; the Settings
    /// screen decides what the member sees through `AppleRevocationRegister.response(to:)`.
    /// Logs step, domain and code only; never the code, token, nonce or uid.
    func revokeAppleTokenForDeletion() async throws {
        TitheLog.auth.notice("apple revoke: re-authorization requested")
        // FirebaseAuth 11.0.0 `Auth.swift:1437`: revokeToken never calls back without a
        // current user; an await on it would hang. Refuse here instead.
        guard let user = Auth.auth().currentUser else {
            TitheLog.auth.error("apple revoke: no signed-in user")
            throw AppleRevocationFailure(step: .revoke,
                                         underlying: NSError(domain: AuthErrorDomain, code: AuthErrorCode.nullUser.rawValue))
        }
        let nonce = randomNonceString()
        let reauthorizer = AppleReauthorizer()
        let credential: ASAuthorizationAppleIDCredential
        do {
            credential = try await reauthorizer.authorize(nonceHash: sha256(nonce))
        } catch {
            TitheLog.auth.notice("apple revoke: re-authorization ended, \((error as NSError).domain, privacy: .public) \((error as NSError).code, privacy: .public)")
            throw AppleRevocationFailure(step: .reauthorization, underlying: error)
        }
        guard let identityData = credential.identityToken,
              let idToken = String(data: identityData, encoding: .utf8),
              let authorizationCode = AppleRevocationRegister.authorizationCodeString(credential.authorizationCode) else {
            TitheLog.auth.error("apple revoke: the Apple credential was incomplete")
            throw AppleRevocationFailure(step: .incompleteCredential, underlying: ASAuthorizationError(.invalidResponse))
        }
        let reauthResult: AuthDataResult
        do {
            reauthResult = try await user.reauthenticate(with: OAuthProvider.appleCredential(
                withIDToken: idToken, rawNonce: nonce, fullName: nil))
        } catch {
            TitheLog.auth.error("apple revoke: same-account check failed, \((error as NSError).domain, privacy: .public) \((error as NSError).code, privacy: .public)")
            throw AppleRevocationFailure(step: .sameAccountCheck, underlying: error)
        }
        // Same account, compared here (security review HIGH 1, 2026-09-30): on a different Apple
        // ID, FirebaseAuth 11.0.0 calls back with the result AND userMismatch (`User.swift:369-376`)
        // and its async wrapper returns the result (`:436-438`), so nothing above throws.
        guard AppleRevocationRegister.reauthMatchesCurrentUser(resultUID: reauthResult.user.uid, currentUID: user.uid) else {
            TitheLog.auth.error("apple revoke: same-account check failed, the Apple ID belongs to another account")
            throw AppleRevocationFailure(step: .sameAccountCheck,
                                         underlying: NSError(domain: AuthErrorDomain, code: AuthErrorCode.userMismatch.rawValue))
        }
        // Re-checked at the call (deviation from the plan, 2026-09-30): Apple's sheet was up
        // for as long as the member left it, and the same SDK hang applies if the session
        // ended meanwhile.
        guard Auth.auth().currentUser != nil else {
            TitheLog.auth.error("apple revoke: no signed-in user at the revoke")
            throw AppleRevocationFailure(step: .revoke,
                                         underlying: NSError(domain: AuthErrorDomain, code: AuthErrorCode.nullUser.rawValue))
        }
        do {
            try await Auth.auth().revokeToken(withAuthorizationCode: authorizationCode)
            TitheLog.auth.notice("apple revoke: tokens revoked")
        } catch {
            TitheLog.auth.error("apple revoke: revoke failed, \((error as NSError).domain, privacy: .public) \((error as NSError).code, privacy: .public)")
            throw AppleRevocationFailure(step: .revoke, underlying: error)
        }
    }

    // MARK: - Account Deletion

    /// Permanently deletes the user's account and all associated data.
    ///
    /// Apple members first (plan 2026-09-30-apple-token-revocation): Apple re-authorizes, the credential is checked against this account, Firebase revokes the Apple tokens. See revokeAppleTokenForDeletion().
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
    /// A second `deleteAccount` while one is running. Security review LOW 7 (fix round
    /// 2026-09-30): thrown before Apple is asked, so no second sheet opens.
    struct DeletionInFlight: Error {}

    /// True from the first line of `deleteAccount` until it returns or throws. Main-actor
    /// isolated with the rest of this class, so the check and the set cannot interleave.
    private var isDeletionInFlight = false

    /// Required by Apple App Store Review Guidelines (5.1.1) and Plaid production requirements.
    func deleteAccount(revokingApple: Bool = true) async throws {
        guard !isDeletionInFlight else { throw DeletionInFlight() }
        isDeletionInFlight = true
        defer { isDeletionInFlight = false }
        isLoading = true
        defer { isLoading = false }

        // Guideline 5.1.1(v). BEFORE the callable: revokeToken needs this user's ID token, and
        // the callable deletes the user (`backend/functions/index.js:1469-1474`). Skipped for an
        // email-only account, and when the member chose "Delete anyway" (P-169) after Apple
        // could not confirm; that alert has already named the manual path (P-168).
        if revokingApple && signedInWithApple {
            try await revokeAppleTokenForDeletion()
        } else if signedInWithApple {
            TitheLog.auth.notice("apple revoke: skipped at the member's word")
        }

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
