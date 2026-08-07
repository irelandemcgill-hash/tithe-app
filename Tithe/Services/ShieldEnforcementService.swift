import Foundation
import FamilyControls
import DeviceActivity
import ManagedSettings

// MARK: - Protocol

/// Protocol for shield enforcement operations, enabling injection of a mock in tests.
protocol ShieldEnforcementProtocol {
    /// Applies application and category shields for the given activity selection.
    func applyShields(selection: FamilyActivitySelection)

    /// Clears all managed settings and stops DeviceActivity monitoring.
    func clearShields()

    /// Starts DeviceActivityCenter monitoring for the given duration.
    func startMonitoring(durationMinutes: Int)

    /// Stops DeviceActivityCenter monitoring for the focus session.
    func stopMonitoring()

    /// Reads persisted FamilyActivitySelection from the App Group and re-applies shields.
    /// Returns false when the persisted selection is missing or fails to decode —
    /// shields are NOT restored in that case and the caller must react.
    @discardableResult
    func reapplyShields() -> Bool
}

// MARK: - ShieldEnforcementService

/// Encapsulates ManagedSettingsStore and DeviceActivityCenter operations
/// that enforce app shields during a Tithe focus session.
final class ShieldEnforcementService: ShieldEnforcementProtocol {

    // MARK: - Constants

    private static let activityName = DeviceActivityName("tithe.focus.session")

    // MARK: - Shield Application

    /// Applies application and category shields via ManagedSettingsStore.
    ///
    /// Call this immediately on session start (belt-and-suspenders alongside
    /// the DeviceActivityCenter extension callback).
    func applyShields(selection: FamilyActivitySelection) {
        let managedStore = ManagedSettingsStore(named: .titheSession)
        managedStore.shield.applications = selection.applicationTokens
        managedStore.shield.applicationCategories = .specific(selection.categoryTokens)
    }

    /// Clears all ManagedSettingsStore shields and stops DeviceActivity monitoring.
    ///
    /// Use on session completion or early exit (all paths).
    func clearShields() {
        ManagedSettingsStore(named: .titheSession).clearAllSettings()
        stopMonitoring()
        // Release shield ownership. The extension writes this key on
        // intervalDidStart and clears it on intervalDidEnd — but stopMonitoring()
        // does NOT deliver intervalDidEnd, so every app-driven session end used to
        // leave a stale owner behind. If the next session's intervalDidStart then
        // never fired (short sessions register no schedule at all), the key still
        // named the OLD activity, and that activity's window ending would clear the
        // shields of a live, paid session while the app believed the member was
        // protected. (audit P1)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.shieldOwnerActivity)
    }

    // MARK: - DeviceActivity Monitoring

    /// Starts DeviceActivityCenter monitoring for the given duration.
    ///
    /// Failures are logged but do not block the session — shields applied via
    /// `applyShields` remain active as a fallback.
    func startMonitoring(durationMinutes: Int) {
        let schedule = makeSchedule(durationMinutes: durationMinutes)
        do {
            try DeviceActivityCenter().startMonitoring(
                Self.activityName,
                during: schedule
            )
        } catch {
            TitheLog.session.error("DeviceActivityCenter.startMonitoring failed: \(error)")
        }
    }

    /// Stops DeviceActivityCenter monitoring for the focus session.
    func stopMonitoring() {
        DeviceActivityCenter().stopMonitoring([Self.activityName])
    }

    // MARK: - Reapply

    /// Reads persisted FamilyActivitySelection from the App Group and re-applies shields.
    ///
    /// Used after the user taps "Stay Focused" in Gate 2 to restore shields that were
    /// temporarily lifted when evaluating the early-exit request.
    ///
    /// Returns false when the persisted selection is missing or fails to decode.
    /// A silent return here previously left the user believing blocking resumed
    /// while every app stayed unshielded.
    @discardableResult
    func reapplyShields() -> Bool {
        guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData) else {
            TitheLog.session.error("reapplyShields failed: no blockedAppsData in App Group — shields NOT restored")
            return false
        }
        do {
            let selection = try JSONDecoder().decode(FamilyActivitySelection.self, from: data)
            applyShields(selection: selection)
            return true
        } catch {
            TitheLog.session.error("reapplyShields failed: blockedAppsData decode error — shields NOT restored: \(error)")
            return false
        }
    }

    // MARK: - Schedule Helper

    /// Creates a one-shot DeviceActivitySchedule using full date components (Pattern 3).
    ///
    /// Both start and end use the same component set to prevent `intervalDidStart`
    /// from silently not firing.
    func makeSchedule(durationMinutes: Int) -> DeviceActivitySchedule {
        let now = Date()
        let end = now.addingTimeInterval(Double(durationMinutes * 60))
        let calendar = Calendar.current
        let fullComponents: Set<Calendar.Component> = [.era, .year, .month, .day, .hour, .minute, .second]

        return DeviceActivitySchedule(
            intervalStart: calendar.dateComponents(fullComponents, from: now),
            intervalEnd: calendar.dateComponents(fullComponents, from: end),
            repeats: false
        )
    }
}
