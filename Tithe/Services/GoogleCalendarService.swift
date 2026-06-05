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
// Phase 1 is connect-only. Two-way sync, the in-flight lock, stakes, and
// disconnect/data-deletion arrive in later phases.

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

    // MARK: - Connect

    /// Launch the Google consent flow, then hand the code to the backend.
    func connect() {
        guard !isConnecting else { return }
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
            guard let self else { return }
            if let error {
                let nsError = error as NSError
                if nsError.code == ASWebAuthenticationSessionError.canceledLogin.rawValue {
                    Task { @MainActor in self.isConnecting = false }   // user cancelled — not an error
                } else {
                    Task { @MainActor in self.finish(error: "Google sign-in didn't complete.") }
                }
                return
            }
            guard let callbackURL,
                  let code = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false)?
                      .queryItems?.first(where: { $0.name == "code" })?.value else {
                Task { @MainActor in self.finish(error: "Google sign-in didn't return a code.") }
                return
            }
            Task { @MainActor in await self.exchange(code: code, verifier: verifier) }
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
            finish(error: "We couldn't finish connecting. Try again.")
        }
    }

    private func mapError(_ code: String) -> String {
        switch code {
        case "noRefreshToken":      return "Google didn't grant offline access. Try connecting again."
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
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let window = scenes.first(where: { $0.activationState == .foregroundActive })?.keyWindow
            ?? scenes.first?.keyWindow
        return window ?? ASPresentationAnchor()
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
