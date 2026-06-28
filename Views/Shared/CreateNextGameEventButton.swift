import SwiftUI
import EventKit

struct CreateNextGameEventButton: View {
    let game: Game

    @State private var calendarService = CalendarService()
    @State private var draftEvent: CalendarDraftEvent?
    @State private var errorMessage: String?

    var body: some View {
        Button {
            Task {
                await createEvent()
            }
        } label: {
            Image(systemName: "calendar.badge.plus")
        }
        .sheet(item: $draftEvent) { draft in
            EventEditView(
                eventStore: draft.eventStore,
                event: draft.event
            )
        }
        .alert("Kalenderfejl", isPresented: hasError) {
            Button("OK") {
                errorMessage = nil
            }
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private var hasError: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )
    }

    @MainActor
    private func createEvent() async {
        do {
            let result = try await calendarService.makeNextGameEvent(
                from: game
            )

            draftEvent = CalendarDraftEvent(
                eventStore: result.store,
                event: result.event
            )
        } catch {
            errorMessage = "Kunne ikke åbne kalenderen."
            print("Calendar error:", error)
        }
    }
}

struct CalendarDraftEvent: Identifiable {
    let id = UUID()
    let eventStore: EKEventStore
    let event: EKEvent
}
