import SwiftUI
import EventKit
import MessageUI

struct NextGameEventView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    let game: Game
    let players: [Player]
    
    @State private var resultSheet: ResultSheetState?
    @State private var calendarService = CalendarService()
    @State private var selectedHost: Player? = nil
    @State private var startDate: Date = AppSettings.shared.gameStartTime
    @State private var location = ""
    @State private var draftEvent: CalendarDraftEvent?
    @State private var calendarFlow = NextGameCalendarFlow()
    
    @Binding var selectedGame: Game?
    @Binding var selectedRound: Round?
    @Binding var selectedTab: MainTab
    
    var onNextGameCreated: (Game) -> Void = { _ in }
    
    var body: some View {
        Form {
            Section("Næste kamp") {
                
                Picker("Vært", selection: $selectedHost) {
                    Text("Ingen valgt").tag(Optional<Player>.none)
                    
                    ForEach(gamePlayers) { player in
                        Text(player.displayName)
                            .tag(Optional(player))
                    }
                }
                .onChange(of: selectedHost) { _, newValue in
                    location = newValue?.postalAddress ?? ""
                }
                
                DatePicker(
                    "Tidspunkt",
                    selection: $startDate,
                    displayedComponents: [.date, .hourAndMinute]
                )
                
                TextField("Lokation", text: $location, axis: .vertical)
                    .lineLimit(2...3)
            }
            
            Section {
                Button {
                    Task {
                        await createEvent()
                    }
                }label: {
                    Label("Gem kalenderaftale og opret næste spil", systemImage: "calendar.badge.plus")
                        .frame(maxWidth: .infinity)
                        .labelStyle(.titleAndIcon)
                        .foregroundStyle(.primary)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                .disabled(selectedHost == nil)
            }
        }
        .onAppear {
            applyDefaultHostIfNeeded()
        }
        .navigationTitle("Næste spil")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Luk") {
                    dismiss()
                }
            }
        }
        
        .sheet(
            item: $draftEvent,
            onDismiss: finishCalendarFlowIfNeeded
        ) { draft in
            EventEditView(
                eventStore: draft.eventStore,
                event: draft.event
            ) { action in
                if action == .saved {
                    calendarFlow.newGame = createNextGame()
                }

                draftEvent = nil
            }
        }
        .sheet(item: $resultSheet) { state in
            ResultSheet(state: state) {
                resultSheet = nil
            }
        }
    }
    
    @MainActor
    private func createEvent() async {
        do {
            let result = try await calendarService.makeNextGameEvent(
                from: game,
                players: players,
                startDate: startDate,
                location: location
            )
            
            draftEvent = CalendarDraftEvent(
                eventStore: result.store,
                event: result.event
            )
            
        } catch {
            resultSheet = .error(
                title: "Kalenderfejl",
                message: error.localizedDescription
            )
        }
    }
    
    private var gamePlayers: [Player] {
        game.players.compactMap { $0 }
    }
    
    private func applyDefaultHostIfNeeded() {
        guard selectedHost == nil else { return }
        
        selectedHost = gamePlayers.first
        location = selectedHost?.postalAddress ?? ""
    }

    @MainActor
    private func createNextGame() -> Game {
        let newGame = GameManager.createGame(
            players: game.activePlayers,
            in: modelContext
        )
        
        newGame.startTime = startDate
        newGame.createdAt = startDate
        newGame.host = selectedHost
        
        GameManager.save(modelContext)
        
        return newGame
    }
    
    @MainActor
    private func finishCalendarFlowIfNeeded() {
        guard let newGame = calendarFlow.newGame else {
            return
        }

        calendarFlow.newGame = nil

        onNextGameCreated(newGame)
        dismiss()
    }
    
    @MainActor
    private final class NextGameCalendarFlow {
        var newGame: Game?
    }
}


#Preview("NextGameEevntView") {
    @Previewable @State var selectedGame: Game? = PreviewData.game1
    @Previewable @State var selectedRound: Round? = nil
    @Previewable @State var selectedTab: MainTab = .statistics

    NavigationStack {
            NextGameEventView(
                game: PreviewData.game1,
                players: [PreviewData.player],
                selectedGame: $selectedGame,
                selectedRound: $selectedRound,
                selectedTab: $selectedTab
            )
    }
    .modelContainer(PreviewData.container)
}

