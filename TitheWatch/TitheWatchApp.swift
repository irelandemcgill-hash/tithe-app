import SwiftUI
import WatchConnectivity
import Accessibility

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
    /// P-185 (addendum 65): the phone's reason Begin is dimmed; nil from an older phone.
    @Published var beginBlockedReason: String?

    private override init() {
        super.init()
        #if DEBUG
        // Copy plan T3 capture aid: `-titheSeedBeginBlocked pathComingSoon` draws the dimmed Begin
        // with the phone's coming-soon reason, without a phone. Absent in release.
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "-titheSeedBeginBlocked"), i + 1 < args.count {
            canStartRemotely = false
            beginBlockedReason = args[i + 1]
            return
        }
        #endif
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
            self.beginBlockedReason = context["beginBlockedReason"] as? String
            self.startedAt = (context["startedAt"] as? TimeInterval).map(Date.init(timeIntervalSince1970:))
            self.scheduledEnd = (context["scheduledEnd"] as? TimeInterval).map(Date.init(timeIntervalSince1970:))

            // Kept: the session we were mirroring ended, and the clock ran
            // its full course. No animation fireworks, no haptic — one word,
            // then the ready view returns.
            if wasInSession, !self.isInSession,
               let end = priorEnd, end.timeIntervalSinceNow <= 1 {
                self.justKept = true
                // VoiceOver hears the beat the sighted wrist sees — the view
                // swap alone announces nothing (2026-07-08 a11y batch,
                // item 11). Same wording as keptView's label. TitheAccessibility
                // (TitheDesignSystem.swift) can't compile here — UIKit import —
                // so the wrist calls the API directly.
                AccessibilityNotification.Announcement("Session kept").post()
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

    /// Countdown numeral tracks Dynamic Type instead of sitting fixed at 40pt
    /// (2026-07-08 a11y batch, item 12). System font is sanctioned here — the
    /// brand faces don't ship to the wrist (see file header).
    @ScaledMetric(relativeTo: .largeTitle) private var countdownSize: CGFloat = 40

    private let durations = [15, 25, 45]

    /// The apps reason under a dimmed Begin (CMO-blessed 2026-07-07 wording). `dimmedLine` picks
    /// it or P-185; the chosen line is both the caption and Begin's VoiceOver hint (item 14).
    private let appsNotSetUpLine = "Your apps aren't set up yet. That happens on the phone."
    /// P-185, FINAL by addendum 65: Begin is dimmed because the stored path is coming soon. It
    /// names Philanthropy, the only path that can be coming soon (`LaunchAvailability.isComingSoon`);
    /// a second one would need its own words.
    private let comingSoonLine = "Philanthropy opens soon. Choose another path on the phone."
    /// The line under a dimmed Begin, and its VoiceOver hint: the phone's reason picks it.
    private var dimmedLine: String {
        bridge.beginBlockedReason == "pathComingSoon" ? comingSoonLine : appsNotSetUpLine
    }

    /// HIG minimum tap target. The shared token layer (TitheLayout) can't
    /// compile on watchOS — UIKit import — so the value is mirrored here the
    /// same way WatchPalette mirrors the colors.
    private let minTapTarget: CGFloat = 44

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
                .font(.system(size: countdownSize, weight: .medium, design: .default))
                .monospacedDigit()
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .foregroundColor(WatchPalette.cream)
                // Ticks every second — the trait stops VoiceOver re-reading
                // the whole combined element on each tick (item 10).
                .accessibilityAddTraits(.updatesFrequently)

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
                    // Label-closure form so the HIG minimum sits inside each
                    // pill's hit region — the visual capsule (~26pt) stays
                    // exactly as shipped (item 13).
                    Button {
                        selectedMinutes = minutes
                    } label: {
                        Text("\(minutes)")
                            .font(.footnote.monospacedDigit())
                            .foregroundColor(selectedMinutes == minutes ? WatchPalette.espressoDeep : WatchPalette.cream)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(selectedMinutes == minutes ? WatchPalette.skye : WatchPalette.cream.opacity(0.12))
                            .clipShape(Capsule())
                            .frame(minHeight: minTapTarget)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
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
                    // Visual pill unchanged; hit region meets the HIG
                    // minimum (item 13).
                    .frame(minHeight: minTapTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!bridge.canStartRemotely)
            .opacity(bridge.canStartRemotely ? 1 : 0.4)
            // A VoiceOver member landing on the dimmed Begin hears WHY it is
            // disabled without hunting for the caption below (item 14).
            .accessibilityHint(bridge.canStartRemotely ? "" : dimmedLine)

            if !bridge.canStartRemotely {
                // Member's state as subject, witness register: Tithe reports, never instructs.
                // The apps line was CMO-blessed 2026-07-07; P-185 is FINAL by her word (addendum 65).
                Text(dimmedLine)
                    .font(.footnote)
                    .foregroundColor(WatchPalette.cream.opacity(0.6))
                    .multilineTextAlignment(.center)
                    // Copy plan T4 (2026-10-09): the line wraps. Without this it was cut to one
                    // line ("Your apps aren't set up yet...."), so members never read the reason.
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 4)
    }
}
