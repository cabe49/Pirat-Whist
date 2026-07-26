import Foundation
import EventKit

struct CalendarDraftEvent: Identifiable {
    let id = UUID()
    let eventStore: EKEventStore
    let event: EKEvent
}
