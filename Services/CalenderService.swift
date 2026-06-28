import EventKit

@MainActor
final class CalendarService {
    private let eventStore = EKEventStore()

    func makeNextGameEvent(
        from game: Game,
        title: String = "Pirat Whist"
    ) async throws -> (store: EKEventStore, event: EKEvent) {
        try await requestAccess()

        let startDate = suggestedNextGameDate(from: game)
        let endDate = Calendar.current.date(
            byAdding: .hour,
            value: 4,
            to: startDate
        ) ?? startDate

        let event = EKEvent(eventStore: eventStore)
        event.calendar = eventStore.defaultCalendarForNewEvents
        event.title = title
        event.startDate = startDate
        event.endDate = endDate
        event.notes = GameReportTextBuilder.text(for: game)

        return (eventStore, event)
    }

    private func requestAccess() async throws {
        let status = EKEventStore.authorizationStatus(for: .event)

        switch status {
        case .fullAccess, .writeOnly, .authorized:
            return

        case .notDetermined:
            if #available(iOS 17.0, *) {
                let granted = try await eventStore.requestFullAccessToEvents()

                guard granted else {
                    throw CalendarServiceError.accessDenied
                }
            } else {
                let granted = try await eventStore.requestAccess(to: .event)

                guard granted else {
                    throw CalendarServiceError.accessDenied
                }
            }

        case .denied, .restricted:
            throw CalendarServiceError.accessDenied

        @unknown default:
            throw CalendarServiceError.accessDenied
        }
    }
    
    private func suggestedNextGameDate(from game: Game) -> Date {
        let fallback = Calendar.current.date(
            byAdding: .day,
            value: 14,
            to: Date()
        ) ?? Date()

        return Calendar.current.date(
            bySettingHour: 19,
            minute: 0,
            second: 0,
            of: fallback
        ) ?? fallback
    }
}

enum CalendarServiceError: Error {
    case accessDenied
}
