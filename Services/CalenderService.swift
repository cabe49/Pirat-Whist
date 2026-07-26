import SwiftUI
import EventKit

@MainActor
final class CalendarService {
    private let eventStore = EKEventStore()
    
    func makeNextGameEvent(
        from game: Game,
        players: [Player],
        startDate: Date,
        location: String,
        title: String = "PiratWhist"
    ) async throws -> (store: EKEventStore, event: EKEvent) {
        try await requestAccess()
        
        let event = EKEvent(eventStore: eventStore)
        event.startDate = startDate
        event.endDate = Calendar.current.date(
            byAdding: .hour,
            value: 4,
            to: startDate
        ) ?? startDate
        event.location = location.trimmingCharacters(in: .whitespacesAndNewlines)
        event.calendar = eventStore.defaultCalendarForNewEvents
        event.title = title
        event.addAlarm(EKAlarm(relativeOffset: -24 * 60 * 60))
        event.addAlarm(EKAlarm(relativeOffset: -2 * 60 * 60))
     
        let attendeeLines = players.compactMap { player -> String? in
            guard let email = player.emailAddress else { return nil }
            return "\(player.displayName) <\(email)>"
        }

        event.notes = """
        \(GameReportTextBuilder.text(for: game, players: players))

        Deltagere:
        \(attendeeLines.joined(separator: "\n"))
        """
        return (eventStore, event)
    }
   
    private func createParticipant(email: String) -> EKParticipant? {
        let clazz: AnyClass? = NSClassFromString("EKAttendee")
        if let type = clazz as? NSObject.Type {
            let attendee = type.init()
            attendee.setValue(email, forKey: "emailAddress")
            return attendee as? EKParticipant
        }
        return nil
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
    
    static func defaultNextGameDate() -> Date {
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
