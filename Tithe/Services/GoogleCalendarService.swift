import Foundation
import SwiftUI
import UIKit
import AuthenticationServices
import CryptoKit
import FirebaseFunctions

// MARK: - GoogleCalendarService
//
// Phase 1 of the Google Calendar integration (spec: .planning/specs/
// google-calendar-integration.md + google-calendar-PHASE1-PLAN.md).
//
// Runs the OAuth grant on-device via ASWebAuthenticationSession using PKCE (the
// iOS client is a PUBLIC client — there is no client secret). The resulting
// authorization code + PKCE verifier are sent to the `connectGoogleCalendar`
// Cloud Function, which exchanges them server-side, stores the refresh token
// (never on device), and creates the user's dedicated "Tithe" calendar.
//
// Phase 1 is connect + disconnect (revoke at Google, delete the server-side
// record). Two-way sync, the in-flight lock, and stakes arrive in later phases.

@MainActor
final class GoogleCalendarService: NSObject, ObservableObject {

    @Published var isConnected = false
    @Published var isConnecting = false
    @Published var connectError: String?

    // Public iOS OAuth client ID — ships in the app by design; not a secret.
    private let clientID = "912601660098-t5cf9vn2dh3f8n67h4c4qg6gau2ek0er.apps.googleusercontent.com"
    private let redirectScheme = "com.googleusercontent.apps.912601660098-t5cf9vn2dh3f8n67h4c4qg6gau2ek0er"
    private var redirectURI: String { "\(redirectScheme):/oauth2redirect" }
    // calendar.app.created: create + manage ONLY calendars Tithe creates.
    private let scope = "https://www.googleapis.com/auth/calendar.app.created"

    private var authSession: ASWebAuthenticationSession?

    // MARK: - Status

    /// Hydrate connection state from the backend (call on appear) so the connect
    /// button reflects reality after an app restart. Non-fatal on failure: leaves
    /// the current state untouched if the check can't complete.
    func refreshStatus() async {
        do {
            let callable = Functions.functions().httpsCallable("getGoogleCalendarStatus")
            let result = try await callable.call()
            if let data = result.data as? [String: Any],
               let connected = data["connected"] as? Bool {
                isConnected = connected
            }
        } catch {
            TitheLog.calendar.error("getGoogleCalendarStatus failed: \(error.localizedDescription)")
        }
    }

    // MARK: - Disconnect

    /// True while a disconnect round-trip is in flight; drives the row state.
    @Published var isDisconnecting = false

    /// Disconnect the integration: the backend revokes the stored refresh
    /// token at Google and deletes Tithe's copy. The "Tithe" calendar itself
    /// stays in the member's Google account (their data, their delete).
    /// Requires the deployed `disconnectGoogleCalendar` callable.
    func disconnect() async {
        guard isConnected, !isDisconnecting else { return }
        isDisconnecting = true
        connectError = nil
        defer { isDisconnecting = false }
        do {
            let callable = Functions.functions().httpsCallable("disconnectGoogleCalendar")
            let result = try await callable.call()
            if let data = result.data as? [String: Any],
               data["success"] as? Bool == true {
                isConnected = false
            } else {
                connectError = "Could not disconnect. Try again."
            }
        } catch {
            TitheLog.calendar.error("disconnectGoogleCalendar failed: \(error.localizedDescription)")
            connectError = "Could not disconnect. Try again."
        }
    }

    // MARK: - Connect

    /// Launch the Google consent flow, then hand the code to the backend.
    func connect() {
        guard !isConnecting else { return }
        // Tear down any prior session before starting a new one so a stale
        // session can't fire its callback into this attempt.
        authSession?.cancel()
        authSession = nil
        isConnecting = true
        connectError = nil

        let verifier = Self.makeCodeVerifier()
        let challenge = Self.codeChallenge(for: verifier)

        var components = URLComponents(string: "https://accounts.google.com/o/oauth2/v2/auth")
        components?.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: scope),
            URLQueryItem(name: "code_challenge", value: challenge),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "access_type", value: "offline"),
            URLQueryItem(name: "prompt", value: "consent"),
        ]
        guard let authURL = components?.url else {
            finish(error: "Could not start Google sign-in.")
            return
        }

        let session = ASWebAuthenticationSession(
            url: authURL,
            callbackURLScheme: redirectScheme
        ) { [weak self] callbackURL, error in
            // The callback fires on an arbitrary queue; hop to the main actor for
            // all state changes, and release the session in every path.
            Task { @MainActor in
                guard let self else { return }
                self.authSession = nil
                if let error {
                    let nsError = error as NSError
                    // Only swallow a genuine user cancel. Guard on the domain so
                    // an unrelated error sharing code 1 isn't misread as a cancel.
                    if nsError.domain == ASWebAuthenticationSessionErrorDomain,
                       nsError.code == ASWebAuthenticationSessionError.canceledLogin.rawValue {
                        self.isConnecting = false   // user cancelled — not an error
                    } else {
                        TitheLog.calendar.error("ASWebAuthenticationSession failed: \(nsError.domain)#\(nsError.code)")
                        self.finish(error: "Google sign-in didn't complete.")
                    }
                    return
                }
                guard let callbackURL,
                      let code = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false)?
                          .queryItems?.first(where: { $0.name == "code" })?.value else {
                    self.finish(error: "Google sign-in didn't return a code.")
                    return
                }
                await self.exchange(code: code, verifier: verifier)
            }
        }
        session.presentationContextProvider = self
        authSession = session
        session.start()
    }

    private func exchange(code: String, verifier: String) async {
        do {
            let callable = Functions.functions().httpsCallable("connectGoogleCalendar")
            let result = try await callable.call([
                "authCode": code,
                "codeVerifier": verifier,
            ])
            let data = result.data as? [String: Any]
            if let success = data?["success"] as? Bool, success {
                isConnected = true
                isConnecting = false
            } else {
                finish(error: mapError(data?["error"] as? String ?? "unknown"))
            }
        } catch {
            TitheLog.calendar.error("connectGoogleCalendar call failed: \(error.localizedDescription)")
            finish(error: "We couldn't finish connecting. Try again.")
        }
    }

    private func mapError(_ code: String) -> String {
        switch code {
        case "noRefreshToken":       return "Google didn't grant offline access. Try connecting again."
        case "calendarCreateFailed": return "We couldn't create your Tithe calendar. Try again."
        case "notConfigured":        return "Google Calendar isn't configured yet."
        default:                     return "We couldn't connect Google Calendar. Try again."
        }
    }

    private func finish(error: String) {
        connectError = error
        isConnecting = false
    }

    // MARK: - PKCE

    private static func makeCodeVerifier() -> String {
        var bytes = [UInt8](repeating: 0, count: 32)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        return Data(bytes).base64URLEncodedString()
    }

    private static func codeChallenge(for verifier: String) -> String {
        let hash = SHA256.hash(data: Data(verifier.utf8))
        return Data(hash).base64URLEncodedString()
    }
}

// MARK: - Presentation anchor

extension GoogleCalendarService: ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        // Return the best real window across all scenes. The detached-anchor
        // fallback only ever triggers if no window exists (app not on screen),
        // which can't happen for a user-initiated connect from a visible view.
        let windows = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
        return windows.first(where: { $0.isKeyWindow })
            ?? windows.first
            ?? ASPresentationAnchor()
    }
}

private extension Data {
    func base64URLEncodedString() -> String {
        base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}
