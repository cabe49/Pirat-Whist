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
    @EnvironmentObject private var backupImportManager: BackupImportManager
    @Query(sort: \Game.createdAt, order: .reverse) private var games: [Game]
    @Query(sort: \Player.name) private var players: [Player]

    @State private var resultSheet: ResultSheetState?
    @State private var isImportingBackup = false
    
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
                Label("Runder", systemImage: "list.number")
            }
            .tag(MainTab.rounds)

            RoundFormView(
                selectedGame: $selectedGame,
                selectedRound: $selectedRound,
                selectedTab: $selectedTab
            )
            .tabItem {
                Label("Registrering", systemImage: "plus.circle")
            }
            .tag(MainTab.register)

            StatisticsView(
                selectedGame: $selectedGame,
                selectedRound: $selectedRound,
                selectedTab: $selectedTab)
                .tag(MainTab.statistics)
            .tabItem {
                Label("Statistik", systemImage: "chart.line.uptrend.xyaxis")
            }
            .tag(MainTab.statistics)

            PlayersView(
                selectedGame: $selectedGame,
                selectedRound: $selectedRound
            )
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
        .onAppear {
            processIncomingBackupIfNeeded()
        }
        .onChange(of: backupImportManager.incomingURL) {
            processIncomingBackupIfNeeded()
        }
        .sheet(item: $backupImportManager.pendingBackupInfo) { info in
            BackupImportView(
                info: info,
                onImport: { mode in
                    backupImportManager.pendingBackupInfo = nil

                    importReceivedBackup(
                        from: info.url,
                        mode: mode
                    )
                },
                onCancel: {
                    backupImportManager.pendingBackupInfo = nil
                    backupImportManager.removePendingImport(at: info.url)
                }
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .interactiveDismissDisabled()
        }
        .resultSheet($resultSheet)
    }

    private func ensureInitialGame() {
        if games.isEmpty {
            selectedGame = GameManager.createGame(
                players: PlayerManager.defaultPlayers(games: games, players: players),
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
    
    @MainActor
    private func processIncomingBackupIfNeeded() {
        guard let url = backupImportManager.incomingURL else {
            return
        }

        backupImportManager.incomingURL = nil

        do {
            try backupImportManager.prepareImport(from: url)
        } catch {
            resultSheet = .error(
                title: "Backupfilen kunne ikke læses",
                error: error
            )
        }
    }
    
    @MainActor
    private func importReceivedBackup(
        from url: URL,
        mode: RestoreMode
    ) {
        guard !isImportingBackup else { return }

        isImportingBackup = true

        let selectedGameID = selectedGame?.id

        if mode == .replaceAll {
            selectedGame = nil
            selectedRound = nil
        }

        do {
            try importJSONBackup(
                from: url,
                modelContext: modelContext,
                mode: mode
            )

            try modelContext.save()

            if mode == .replaceAll {
                selectedGame = try restoredGame(
                    matching: selectedGameID
                )
                selectedRound = nil
            }

            removePendingBackup(at: url)
            isImportingBackup = false

            switch mode {
            case .replaceAll:
                resultSheet = .success(
                    title: String(localized: "Backup importeret"),
                    message: String(localized: "Dine tidligere data er blevet erstattet med backupfilens indhold.")
                )

            case .mergeMissing:
                resultSheet = .success(
                    title: String(localized: "Backup importeret"),
                    message: String(localized: "Backupfilen er blevet flettet med dine eksisterende data.")
                )
            }

        } catch {
            isImportingBackup = false

            resultSheet = .error(
                title: String(localized: "Backup kunne ikke importeres"),
                error: error
            )
        }
    }
    
    @MainActor
    private func restoredGame(
        matching gameID: UUID?
    ) throws -> Game? {
        if let gameID {
            let descriptor = FetchDescriptor<Game>(
                predicate: #Predicate<Game> { game in
                    game.id == gameID
                }
            )

            if let game = try modelContext.fetch(descriptor).first {
                return game
            }
        }

        var descriptor = FetchDescriptor<Game>(
            sortBy: [
                SortDescriptor(
                    \Game.createdAt,
                    order: .reverse
                )
            ]
        )

        descriptor.fetchLimit = 1

        return try modelContext.fetch(descriptor).first
    }
    
    private func removePendingBackup(at url: URL) {
        guard FileManager.default.fileExists(atPath: url.path) else {
            return
        }

        try? FileManager.default.removeItem(at: url)
    }
}
