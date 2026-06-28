import SwiftData
import SwiftUI

enum MainTab: Hashable {
    case games
    case rounds
    case register
    case statistics
    case players
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Game.createdAt, order: .reverse) private var games: [Game]
    @Query(sort: \Player.name) private var players: [Player]
    
    @State private var showingAlert = false
    @State private var selectedGame: Game?
    @State private var selectedRound: Round?
    @State private var selectedTab: MainTab

    init(
        selectedGame: Game? = nil,
        selectedRound: Round? = nil,
        selectedTab: MainTab = .games
    ) {
        _selectedGame = State(initialValue: selectedGame)
        _selectedRound = State(initialValue: selectedRound)
        _selectedTab = State(initialValue: selectedTab)
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            GameListView(
                selectedGame: $selectedGame,
                selectedRound: $selectedRound,
                selectedTab: $selectedTab
            )
            .tabItem {
                Label("Spil", systemImage: "tablecells")
            }
            .tag(MainTab.games)

            RoundListView(
                selectedGame: $selectedGame,
                selectedRound: $selectedRound,
                selectedTab: $selectedTab
            )
            .tabItem {
                Label("Omgange", systemImage: "list.number")
            }
            .tag(MainTab.rounds)

            RoundFormView(
                selectedGame: $selectedGame,
                selectedRound: $selectedRound
            )
            .tabItem {
                Label("Registrering", systemImage: "plus.circle")
            }
            .tag(MainTab.register)

            StatisticsView( selectedGame: $selectedGame)
                .tag(MainTab.statistics)
            .tabItem {
                Label("Statistik", systemImage: "chart.line.uptrend.xyaxis")
            }
            .tag(MainTab.statistics)

            PlayersView()
                .tag(MainTab.players)
                .tabItem {
                    Label("Spillere", systemImage: "person.3")
                }
                .tag(MainTab.players)
        }
        .onAppear(perform: ensureInitialGame)
        .onChange(of: games.map(\.id)) {
            keepSelectionValid()
        }
    }

    private func ensureInitialGame() {
        if games.isEmpty {
            let playerNames = PlayerManager.defaultPlayerNames(
                games: games,
                players: players
            )

            selectedGame = GameStore.createGame(
                playerNames: playerNames,
                in: modelContext
            )
        } else if selectedGame == nil {
            selectedGame = games.first
        }
    }
    
    private func keepSelectionValid() {
        guard !games.isEmpty else {
            selectedGame = nil
            selectedRound = nil
            return
        }

        if let selectedGame, games.contains(where: { $0.id == selectedGame.id }) {
            return
        }

        selectedGame = games.first
        selectedRound = nil
    }
}
