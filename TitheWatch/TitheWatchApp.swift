import SwiftUI
import WatchConnectivity

// MARK: - TitheWatch (vision §5 — "presence on the wrist")
//
// The session, mirrored to the wrist: start or hold a commitment and feel
// the stake without the phone in your hand. The PHONE remains the single
// session authority — this app renders state and requests starts; it never
// adjudicates, never touches money, never notifies.
//
// Deliberate refusals (restraint on a 40mm canvas): no notifications, no
// haptic nudges mid-session, no rings-style celebration, no pause (a
// commitment doesn't pause), no standalone sessions.
//
// applicationContext contract (written by the phone's WatchSessionBridge):
//   isInSession: Bool · startedAt/scheduledEnd: TimeInterval ·
//   consequenceLine: String · canStartRemotely: Bool
//
// Tokens: watchOS cannot compile TitheDesignSystem (it imports UIKit), so
// the three colors used here are hex mirrors of the shipped values —
// consolidate when a platform-neutral token layer exists (follow-on).

@main
struct TitheWatchApp: App {
    var body: some Scene {
        WindowGroup {
            WatchSessionView()
                .environmentObject(WatchBridge.shared)
        }
    }
}

// MARK: - Palette mirrors (TitheDesignSystem.swift is the source of truth)

enum WatchPalette {
    static let espressoDeep = Color(red: 0x1E / 255.0, green: 0x15 / 255.0, blue: 0x15 / 255.0) // #1E1515
    static let cream        = Color(red: 0xFF / 255.0, green: 0xF6 / 255.0, blue: 0xD0 / 255.0) // #FFF6D0
    static let skye         = Color(red: 0xA8 / 255.0, green: 0xC8 / 255.0, blue: 0xE6 / 255.0) // #A8C8E6
}

// MARK: - WatchBridge (watch side)

final class WatchBridge: NSObject, ObservableObject, WCSessionDelegate {

    static let shared = WatchBridge()

    @Published var isInSession = false
    @Published var startedAt: Date?
    @Published var scheduledEnd: Date?
    @Published var consequenceLine = ""
    @Published var canStartRemotely = false

    private override init() {
        super.init()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    /// Asks the phone to begin a session with the saved app selection.
    /// Best-effort message with a queued fallback; the phone's context push
    /// confirms the result (the watch never assumes).
    func requestStart(minutes: Int) {
        let payload = ["startSession": minutes]
        if WCSession.default.isReachable {
            WCSession.default.sendMessage(payload, replyHandler: nil) { _ in
                WCSession.default.transferUserInfo(payload)
            }
        } else {
            WCSession.default.transferUserInfo(payload)
        }
    }

    /// Briefly true after a session ends at (or past) its scheduled end —
    /// drives the one quiet terminal beat the wrist allows itself: "Kept."
    /// A session that ends EARLY (broke) never sets it; the phone owns that
    /// moment entirely.
    @Published var justKept = false

    private func apply(context: [String: Any]) {
        DispatchQueue.main.async {
            let wasInSession = self.isInSession
            let priorEnd = self.scheduledEnd

            self.isInSession = context["isInSession"] as? Bool ?? false
            self.consequenceLine = context["consequenceLine"] as? String ?? ""
            self.canStartRemotely = context["canStartRemotely"] as? Bool ?? false
            self.startedAt = (context["startedAt"] as? TimeInterval).map(Date.init(timeIntervalSince1970:))
            self.scheduledEnd = (context["scheduledEnd"] as? TimeInterval).map(Date.init(timeIntervalSince1970:))

            // Kept: the session we were mirroring ended, and the clock ran
            // its full course. No animation fireworks, no haptic — one word,
            // then the ready view returns.
            if wasInSession, !self.isInSession,
               let end = priorEnd, end.timeIntervalSinceNow <= 1 {
                self.justKept = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 6) {
                    self.justKept = false
                }
            }
        }
    }

    // MARK: WCSessionDelegate

    func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        // Adopt whatever context arrived while the watch app was closed.
        apply(context: session.receivedApplicationContext)
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        apply(context: applicationContext)
    }
}

// MARK: - WatchSessionView

struct WatchSessionView: View {

    @EnvironmentObject private var bridge: WatchBridge
    @State private var selectedMinutes = 25

    private let durations = [15, 25, 45]

    var body: some View {
        Group {
            if bridge.isInSession, let start = bridge.startedAt, let end = bridge.scheduledEnd, end > Date() {
                heldView(start: start, end: end)
            } else if bridge.justKept {
                keptView
            } else {
                readyView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(WatchPalette.espressoDeep.ignoresSafeArea())
    }

    /// The held commitment: the countdown and the stake. Clear register.
    private func heldView(start: Date, end: Date) -> some View {
        VStack(spacing: 6) {
            Text("In session")
                .font(.footnote)
                .foregroundColor(WatchPalette.cream.opacity(0.7))

            Text(timerInterval: start...end, countsDown: true)
                .font(.system(size: 40, weight: .medium, design: .default))
                .monospacedDigit()
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .foregroundColor(WatchPalette.cream)

            if !bridge.consequenceLine.isEmpty {
                Text(bridge.consequenceLine)
                    .font(.footnote)
                    .foregroundColor(WatchPalette.cream.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.8)
            }
        }
        .padding(.horizontal, 6)
        .accessibilityElement(children: .combine)
    }

    /// The terminal beat: a kept commitment gets one word, six seconds, no
    /// celebration — then the watch returns to ready. (The deliberate-refusals
    /// list in the file header still holds; this is acknowledgment, not reward.)
    private var keptView: some View {
        Text("Kept.")
            .font(.title2.weight(.medium))
            .foregroundColor(WatchPalette.cream)
            .accessibilityLabel("Session kept")
    }

    /// Ready: choose a duration, begin. The button stays disabled until the
    /// phone reports a saved app selection (the watch can request, never
    /// configure).
    private var readyView: some View {
        VStack(spacing: 10) {
            Text("TITHE")
                .font(.caption2)
                .kerning(3)
                .foregroundColor(WatchPalette.cream.opacity(0.7))

            HStack(spacing: 6) {
                ForEach(durations, id: \.self) { minutes in
                    Button("\(minutes)") {
                        selectedMinutes = minutes
                    }
                    .buttonStyle(.plain)
                    .font(.footnote.monospacedDigit())
                    .foregroundColor(selectedMinutes == minutes ? WatchPalette.espressoDeep : WatchPalette.cream)
                    .padding(.vertical, 6)
                    .padding(.horizontal, 10)
                    .background(selectedMinutes == minutes ? WatchPalette.skye : WatchPalette.cream.opacity(0.12))
                    .clipShape(Capsule())
                    .accessibilityLabel("\(minutes) minutes")
                    .accessibilityAddTraits(selectedMinutes == minutes ? .isSelected : [])
                }
            }

            Button {
                bridge.requestStart(minutes: selectedMinutes)
            } label: {
                Text("Begin")
                    .font(.body.weight(.medium))
                    .foregroundColor(WatchPalette.espressoDeep)
                    .frame(maxWidth: .infinity, minHeight: 36)
                    .background(WatchPalette.cream)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .disabled(!bridge.canStartRemotely)
            .opacity(bridge.canStartRemotely ? 1 : 0.4)

            if !bridge.canStartRemotely {
                // CMO-blessed 2026-07-07: member's state as subject, witness
                // register — Tithe reports, never instructs.
                Text("Your apps aren't set up yet. That happens on the phone.")
                    .font(.footnote)
                    .foregroundColor(WatchPalette.cream.opacity(0.6))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 4)
    }
}
