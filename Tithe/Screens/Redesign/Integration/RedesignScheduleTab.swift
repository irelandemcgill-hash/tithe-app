import SwiftUI
import SwiftData
import EventKit
import UIKit

// MARK: - RedesignScheduleTab
//
// Other tabs plan (2026-09-13), Task 2 (G1-G7, G22; rulings T1-T3, T9, R-c, R-f). The seam
// between the redesign `RedesignScheduleScreen` and the shipped Schedule stack: the same
// `@Query [SchemaV4.FocusSchedule]` the shipped `ScheduleMonthView` reads, the shipped board's own
// permission rule, and `storeOutcome` handed in from `TitheApp` (the same value the shipped root
// already receives at that call site).
//
// BOUNDARY. This container decides nothing about money and performs no EventKit write of its own:
// it reads an authorization status, and at most asks `CalendarService` for access — the shipped
// banner's own two arms. `ScheduleEditorView` stays reachable ONLY through the shipped board
// (G5's carried gap; FD-45 is not yet ruled), so a member under the flag with no schedules sees
// the node's empty board and no add affordance. Pinned in `RedesignTabsFlowPinTests`.
struct RedesignScheduleTab: View {

    /// `storeOutcome == .ephemeral` — the same fact `TitheApp` already hands the shipped root.
    /// G3: that gate keeps this tab from ever rendering in that outcome, so this is always false
    /// when reached — wired anyway so the tab stays truthful if the gate is ever relaxed, exactly
    /// as the shipped call site's own comment says of itself.
    let isStoreUnreadable: Bool

    @Query private var schedules: [SchemaV4.FocusSchedule]
    @EnvironmentObject private var calendarService: CalendarService
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    /// Final review (Important 1). The permission fact is STATE, refreshed on appear and on every
    /// return to foreground — the shipped board's own shape (`ScheduleMonthView.swift:58-60`,
    /// `:106-108`). It was a computed property read during body evaluation, and neither
    /// `EKEventStore.authorizationStatus` nor `AppGroup.defaults` publishes: the member's path
    /// back from a revoked grant runs through Settings.app, so nothing would have invalidated the
    /// body and the takeover would have stayed up with access already restored.
    @State private var permissionMissing = false
    /// The day the agenda describes. The node draws the day strip as static columns (no tap
    /// target exists on `RedesignScheduleScreen` today — day selection is FD-47's carried class),
    /// so this stays nil and the mapping falls back to today. Held here rather than in the
    /// mapping so a ruled tap seam has somewhere to land without moving state between layers.
    @State private var selectedDay: Int?
    #if DEBUG
    @State private var hasSeeded = false
    #endif

    var body: some View {
        Group {
            if isSeedMode { seededScreen() } else { inShellScreen() }
        }
        .onAppear { seedIfNeeded() }
        .onAppear(perform: refreshPermission)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { refreshPermission() }
        }
    }

    /// Plan 4's H6 shape (`HomeView.swift`'s own seed branch): the tab seed mode draws the node's
    /// OWN bar and hides the shell's, so an in-shell capture can be compared byte for byte
    /// against the fixture route's standalone frame. Fix round 1 (Important 4): a named helper,
    /// so a pin can hold each arm's two values by name rather than seeing both in one file.
    private func seededScreen() -> some View {
        screen(showsTabBar: true, respectsBottomInset: false)
            .toolbar(.hidden, for: .tabBar)
    }

    /// G1: in-shell the shipped bar is the bar, and the surface respects its inset.
    private func inShellScreen() -> some View {
        screen(showsTabBar: false, respectsBottomInset: true)
    }

    private func screen(showsTabBar: Bool, respectsBottomInset: Bool) -> some View {
        RedesignScheduleScreen(
            state: state,
            content: content,
            permissionAction: permissionAction,
            // G3: `schedUnread` never reaches the live tab, so its "Try again" has nothing to
            // re-open in process — a no-op here for the same reason the screen's own default is.
            retryAction: {},
            showsTabBar: showsTabBar,
            respectsBottomInset: respectsBottomInset
        )
    }

    // MARK: - The facts

    /// `CalendarService` writes this flag only after access was actually granted
    /// (`ScheduleMonthView.isCalendarPermissionMissing`'s own doc), so it is the member's
    /// intent, not a capability.
    private var calendarSyncEnabled: Bool {
        AppGroup.defaults.bool(forKey: AppGroup.Keys.calendarSyncEnabled)
    }

    /// The shipped board's own `refreshCalendarPermission()` (`ScheduleMonthView.swift:178-183`),
    /// with ruling R-c's seed OR'd in under DEBUG. Writes the `@State` the body reads.
    private func refreshPermission() {
        applyPermission(missing: ScheduleMonthView.isCalendarPermissionMissing(
            syncEnabled: calendarSyncEnabled,
            authorizationStatus: EKEventStore.authorizationStatus(for: .event)
        ))
    }

    /// The one writer of `permissionMissing`, so the DEBUG seed is OR'd in exactly once.
    private func applyPermission(missing: Bool) {
        #if DEBUG
        // Ruling R-c: `CalendarService` exposes no DEBUG seam over `EKEventStore`'s own
        // authorization status, and a simulator cannot revoke a grant it never made, so
        // `-titheSeedTab schedPerm` forces the RESOLVER'S INPUT rather than faking EventKit.
        permissionMissing = missing || TabSeed.forcesPermissionMissing(arguments: ProcessInfo.processInfo.arguments)
        #else
        permissionMissing = missing
        #endif
    }

    private var state: RedesignScheduleScreen.State {
        RedesignScheduleResolver.resolve(
            isStoreUnreadable: isStoreUnreadable,
            isCalendarPermissionMissing: permissionMissing,
            hasEnabledSchedules: schedules.contains(where: \.isEnabled)
        )
    }

    private var content: RedesignScheduleContent {
        RedesignScheduleMapping.content(
            schedules: schedules.map(Self.input(from:)),
            now: Date(),
            selectedDay: selectedDay,
            calendarSyncEnabled: calendarSyncEnabled
        )
    }

    // MARK: - The one action

    private func permissionAction() {
        // G4: the shipped banner's own fork — request while the member has never been asked,
        // open Settings otherwise, since a denied or restricted status cannot be re-requested
        // in process and a second in-app prompt would never appear.
        if EKEventStore.authorizationStatus(for: .event) == .notDetermined {
            // Final review (Important 1): the RESULT is the answer. `CalendarService` publishes
            // nothing, so a discarded return value left the takeover standing over a grant the
            // member had just given — nothing else would have invalidated the body.
            Task { @MainActor in
                let granted = await calendarService.requestCalendarAccess()
                applyPermission(missing: calendarSyncEnabled && !granted)
            }
        } else if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    // MARK: - Seeds (DEBUG)

    private var isSeedMode: Bool {
        #if DEBUG
        guard let node = TabSeed.node(arguments: ProcessInfo.processInfo.arguments) else { return false }
        return TabSeed.tabIndex(for: node) == TabSeed.scheduleTabIndex
        #else
        return false
        #endif
    }

    private func seedIfNeeded() {
        #if DEBUG
        guard !hasSeeded, let node = TabSeed.node(arguments: ProcessInfo.processInfo.arguments),
              TabSeed.tabIndex(for: node) == TabSeed.scheduleTabIndex else { return }
        hasSeeded = true
        TabSeed.apply(to: modelContext, node: node)
        #endif
    }

    // MARK: - The model → plain values

    /// The mapping takes primitives, never a SwiftData model, so this is the one place a
    /// `SchemaV4.FocusSchedule` is read. Hour/minute components only — the stored dates carry a
    /// calendar day that means nothing for a weekly rule (`StartingScheduleBuilder`'s own shape).
    private static func input(from schedule: SchemaV4.FocusSchedule) -> RedesignScheduleMapping.ScheduleInput {
        let calendar = Calendar.current
        return RedesignScheduleMapping.ScheduleInput(
            dayOfWeek: schedule.dayOfWeek,
            startHour: calendar.component(.hour, from: schedule.startTime),
            startMinute: calendar.component(.minute, from: schedule.startTime),
            endHour: calendar.component(.hour, from: schedule.endTime),
            endMinute: calendar.component(.minute, from: schedule.endTime),
            isEnabled: schedule.isEnabled
        )
    }
}
