import Foundation

struct CalendarEventProxy: Codable, Equatable {
    let eventIdentifier: String
    let calendarTitle: String
    let startDate: Date
    let endDate: Date
}
