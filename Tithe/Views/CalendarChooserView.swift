import EventKitUI
import SwiftUI

struct CalendarChooserView: UIViewControllerRepresentable {

    @Environment(\.dismiss) private var dismiss

    private let eventStore = EKEventStore()

    func makeUIViewController(context: Context) -> UINavigationController {
        let chooser = EKCalendarChooser(
            selectionStyle: .multiple,
            displayStyle: .allCalendars,
            entityType: .event,
            eventStore: eventStore
        )
        chooser.showsDoneButton = true
        chooser.showsCancelButton = false
        chooser.delegate = context.coordinator

        let savedIDs = Set(AppGroup.defaults.stringArray(forKey: AppGroup.Keys.calendarSelectedIDs) ?? [])
        chooser.selectedCalendars = Set(
            eventStore.calendars(for: .event).filter { savedIDs.contains($0.calendarIdentifier) }
        )

        return UINavigationController(rootViewController: chooser)
    }

    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(dismiss: dismiss) }

    class Coordinator: NSObject, EKCalendarChooserDelegate {
        let dismiss: DismissAction

        init(dismiss: DismissAction) {
            self.dismiss = dismiss
        }

        func calendarChooserDidFinish(_ calendarChooser: EKCalendarChooser) {
            let ids = calendarChooser.selectedCalendars.map(\.calendarIdentifier)
            AppGroup.defaults.set(ids, forKey: AppGroup.Keys.calendarSelectedIDs)
            dismiss()
        }

        func calendarChooserSelectionDidChange(_ calendarChooser: EKCalendarChooser) {
            let ids = calendarChooser.selectedCalendars.map(\.calendarIdentifier)
            AppGroup.defaults.set(ids, forKey: AppGroup.Keys.calendarSelectedIDs)
        }
    }
}
