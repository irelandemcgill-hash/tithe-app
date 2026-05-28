import Foundation
import AudioToolbox
import UIKit

// MARK: - AudioService

/// Lightweight singleton that plays brief system sounds at intentional moments
/// of the focus-session lifecycle. Built on `AudioServicesPlaySystemSound`
/// rather than AVFoundation because:
///
/// - System sound IDs in the 1000–1999 range automatically respect the
///   hardware mute switch on iPhone, with no AVAudioSession management
/// - Single-shot tones are the only requirement today — no looping, no
///   mixing, no ducking other audio
/// - If custom `.caf` assets ship later, the call sites stay unchanged and
///   the implementation here swaps to `AVAudioPlayer` behind the same API
///
/// All playback is gated on the `tithe.audio.enabled` UserDefault, which
/// defaults to `true` (registered in `TitheApp.init`) and is surfaced as
/// a settings toggle.
///
/// Voice match: each sound is brief, restrained, and not celebratory. The
/// goal is a tactile marker of state change — like a hardcover book
/// clicking shut — not a notification chime.
final class AudioService {

    // MARK: - Singleton

    static let shared = AudioService()
    private init() {}

    // MARK: - Internals

    /// Reads the gate at every call site rather than caching. The Settings
    /// toggle writes synchronously to `UserDefaults.standard`, so a fresh
    /// read is correct without any publisher infrastructure.
    private var audioEnabled: Bool {
        UserDefaults.standard.bool(forKey: AudioPreferenceKeys.enabled)
    }

    // MARK: - Public API

    /// Plays a brief, polite tone at the moment a focus session begins.
    /// System sound 1057 ("Tink"). Paired with the light haptic that
    /// already fires from DashboardView when the user taps Begin.
    func playSessionStart() {
        guard audioEnabled else { return }
        AudioServicesPlaySystemSound(1057)
    }

    /// Plays a resonant tone at the moment a focus session completes
    /// naturally (timer reached zero, or fitness consequence goal met).
    /// System sound 1025 ("New Mail"-style chime — soft, brief).
    /// Not fired on early exit or fitness-expired terminal states.
    func playSessionComplete() {
        guard audioEnabled else { return }
        AudioServicesPlaySystemSound(1025)
    }

    /// Plays a quiet, definitive click when a consequence confirmation
    /// surface appears. System sound 1033 ("Tock"). Acknowledges that
    /// a real transfer or donation just landed; does not celebrate it.
    func playConsequenceAcknowledged() {
        guard audioEnabled else { return }
        AudioServicesPlaySystemSound(1033)
    }
}

// MARK: - AudioPreferenceKeys

/// UserDefaults keys for the audio toggle. Lives in standard UserDefaults
/// (not App Group) because extensions do not play sounds — only the main
/// app foreground does.
enum AudioPreferenceKeys {
    /// Bool — whether session-lifecycle sounds play. Default `true`,
    /// registered via `UserDefaults.standard.register(defaults:)` in
    /// `TitheApp.init`. Surfaced in Settings as "Session Sounds".
    static let enabled = "tithe.audio.enabled"
}
