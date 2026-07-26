import SwiftData
import SwiftUI

struct GameListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Game.createdAt, order: .reverse) private var games: [Game]
    @Query(sort: \Player.name) private var players: [Player]
    
    @Binding var selectedGame: Game?
    @Binding var selectedRound: Round?
    @Binding var selectedTab: MainTab
    
    @State private var resultSheet: ResultSheetState?
    @State private var showingGameReport = false
    @State private var gamePendingDeletion: Game?
    @State private var showDeleteConfirmation = false
    
    @State private var finishedGame: Game?
    @State private var showFinishedGameActions = false
    @State private var finishedGameExportItem: FinishedGameExportItem?
    @State private var finishedGameExportError: String?
    
    private struct FinishedGameExportItem: Identifiable {
        let id = UUID()
        let url: URL
    }
    
    var body: some View {
        NavigationStack {
            List {
                if games.isEmpty {
                    EmptyContentMessage(title: String(localized: "Ingen spil"), systemImage: "tablecells")
                }
                
                ForEach(games, id: \.id) { game in
                    NavigationLink {
                        GameDetailView(
                            game: game,
                            selectedGame: $selectedGame,
                            selectedRound: $selectedRound,
                            selectedTab: $selectedTab
                        )
                    } label: {
                        GameRow(game: game, isSelected: selectedGame?.id == game.id)
                    }
                    .simultaneousGesture(
                        TapGesture().onEnded {
                            selectedGame = game
                            selectedRound = nil
                        }
                    )
                    .swipeActions {
                        Button(role: .destructive) {
                            requestDelete(game)
                        } label: {
                            Label("Slet", systemImage: "trash")
                        }
                    }               }
                .onDelete { offsets in
                    guard let index = offsets.first else { return }
                    requestDelete(games[index])
                }
            }
            .navigationTitle("Spil")
            .toolbar {
                LogoToolbarItem()
                ToolbarItem(placement: .topBarTrailing) {
                    ToolbarIconButton(
                        systemImage: "flag.checkered",
                        accessibilityLabel: "Afslut spil"
                    ) {
                        finishGame()
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    ToolbarIconButton(
                        systemImage: "plus.app",
                        accessibilityLabel: "Nyt spil"
                    ) {
                        selectedGame = GameManager.createGame(
                            players: PlayerManager.defaultPlayers(games: games, players: players),
                            in: modelContext
                        )
                        selectedRound = nil
                    }
                }
            }
            .alert(
                "Slet spil?",
                isPresented: $showDeleteConfirmation,
            ) {
                Button("Slet spil", role: .destructive) {
                    guard let gamePendingDeletion else { return }
                    
                    deleteGame(gamePendingDeletion)
                    self.gamePendingDeletion = nil
                }
                Button("Annuller", role: .cancel) {
                    gamePendingDeletion = nil
                }
            } message: {
                if let gamePendingDeletion {
                    Text(
                        "Spillet fra \(gamePendingDeletion.createdAt.formatted(date: .abbreviated, time: .omitted)) og alle dets runder bliver slettet permanent."
                    )
                } else {
                    Text("Spillet og alle dets runder bliver slettet permanent.")
                }
            }
            
            .sheet(isPresented: $showingGameReport) {
                if let selectedGame {
                    NavigationStack {
                        GameReportView(
                            game: selectedGame,
                            selectedGame: $selectedGame,
                            selectedRound: $selectedRound,
                            selectedTab: $selectedTab
                        ) {
                            finishedGame = nil
                            showFinishedGameActions = false
                            showingGameReport = false
                        }
                    }
                }
            }
            .sheet(item: $resultSheet) { state in
                ResultSheet(state: state) {
                    resultSheet = nil
                }
            }
            .confirmationDialog(
                "Tak for kampen! 🏴‍☠️\nVil du dele aftenens resultat med de øvrige spillere?",
                isPresented: $showFinishedGameActions,
                titleVisibility: .visible
            ) {
                Button {
                    shareFinishedGame()
                } label: {
                    Label(
                        "Del spilaften",
                        systemImage: "square.and.arrow.up"
                    )
                }

                Button("Færdig", role: .cancel) {
                    finishedGame = nil
                }
            } message: {
                Text("Vil du dele aftenens spil med deltagerne?")
            }
            
            .sheet(item: $finishedGameExportItem) { item in
                BackupShareSheet(activityItems: [item.url]) {
                    finishedGameExportItem = nil
                    finishedGame = nil
                }
            }
        }
    }
    
    private func deleteGames(at offsets: IndexSet) {
        for index in offsets {
            deleteGame(games[index])
        }
    }
    
    private func requestDelete(_ game: Game) {
        if AppSettings.shared.confirmDeletion {
            gamePendingDeletion = game
            showDeleteConfirmation = true
        } else {
            deleteGame(game)
        }
    }
    
    private func deleteGame(_ game: Game) {
        let wasSelected = selectedGame?.id == game.id
        GameManager.delete(game, in: modelContext)
        
        if wasSelected {
            selectedGame = games.first { $0.id != game.id }
            selectedRound = nil
        }
    }
    
    private func finishGame() {
        guard let game = selectedGame else { return }
        
        game.endTime = Date()
        GameManager.save(modelContext)
        
        finishedGame = game
        showingGameReport = true
    }
    
    private func shareFinishedGame() {
        guard let game = finishedGame else { return }

        do {
            let url = try exportJSONGame(
                game,
                modelContext: modelContext
            )

            finishedGameExportItem = FinishedGameExportItem(
                url: url
            )
        } catch {
            resultSheet = .error(
                title: "Eksport mislykkedes",
                message: error.localizedDescription
            )
        }
    }
}

private struct GameRow: View {
    var game: Game
    var isSelected: Bool

    @Query(sort: \Player.name) private var players: [Player]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.tint)
                        }
                        Text(game.listTitle)
                            .font(.headline)
                            .lineLimit(1)
                    }
                    HStack(alignment: .firstTextBaseline, spacing: 5) {
                        Text("\(game.rounds.count) runder")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        if let hostName = game.host?.displayName {
                            Text("Vært: \(hostName)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            ScoreColumns(names: game.playerNames, values: game.totals, players: players)
        }
    }
}

private struct GameDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \Player.name) private var players: [Player]

    @Bindable var game: Game
    @Binding var selectedGame: Game?
    @Binding var selectedRound: Round?
    @Binding var selectedTab: MainTab

    @State private var resultSheet: ResultSheetState?
    @State private var isEditingPlayers = false
    @State private var showDeleteConfirmation = false
    @State private var exportItem: GameExportItem?

    private struct GameExportItem: Identifiable {
        let id = UUID()
        let url: URL
    }
    
    var body: some View {
        Form {
            Section("Spil detaljer") {
                TotalsStrip(game: game, players: players)
            }

            if isEditingPlayers {
                PlayerPickerRow("Spiller 1", selection: $game.player1, players: players)
                PlayerPickerRow("Spiller 2", selection: $game.player2, players: players)
                PlayerPickerRow("Spiller 3", selection: $game.player3, players: players)
                PlayerPickerRow("Spiller 4", selection: $game.player4, players: players)
                PlayerPickerRow("Spiller 5", selection: $game.player5, players: players)

                Picker("Vært", selection: $game.host) {
                    Text("Ingen").tag(Optional<Player>.none)

                    ForEach(game.players.compactMap { $0 }) { player in
                        Text(player.displayName)
                            .tag(Optional(player))
                    }
                }
            } else {
                playerRow("Spiller 1", game.player1?.displayName ?? game.name(for: 1))
                playerRow("Spiller 2", game.player2?.displayName ?? game.name(for: 2))
                playerRow("Spiller 3", game.player3?.displayName ?? game.name(for: 3))
                playerRow("Spiller 4", game.player4?.displayName ?? game.name(for: 4))
                playerRow("Spiller 5", game.player5?.displayName ?? game.name(for: 5))
                playerRow("Vært", game.host?.displayName ?? "Ingen")
            }

            Section("Handlinger") {
                Button {
                    selectedGame = game
                    selectedRound = nil
                    selectedTab = .rounds
                } label: {
                    Label("Vis runder", systemImage: "list.number")
                }

                Button {
                    isEditingPlayers.toggle()

                    if !isEditingPlayers {
                        GameManager.save(modelContext)
                    }
                } label: {
                    Label(
                        isEditingPlayers ? "Gem spillere" : "Redigér spillere",
                        systemImage: "person.3.sequence"
                    )
                }
                .buttonStyle(.bordered)
                .foregroundStyle(isEditingPlayers ? .red : .green)

                Button(role: .destructive) {
                    requestDeleteGame()
                } label: {
                    Label("Slet spil", systemImage: "trash")
                }
            }
        }
        .navigationTitle("Spil")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    shareGame()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
                .accessibilityLabel("Del spilaften")
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            selectedGame = game
        }
        .onDisappear {
            GameManager.save(modelContext)
        }
        .alert(
            "Slet spil?",
            isPresented: $showDeleteConfirmation,
        ) {
            Button("Slet spil", role: .destructive) {
                deleteCurrentGame()
            }
            Button("Annuller", role: .cancel) { }
        } message: {
            Text("Spillet og alle dets runder bliver slettet permanent.")
        }
        .sheet(item: $exportItem) { item in
            BackupShareSheet(activityItems: [item.url]) {
                exportItem = nil
            }
        }
        .sheet(item: $resultSheet) { state in
            ResultSheet(state: state) {
                resultSheet = nil
            }
        }
    }
    
    private func playerRow(_ title: String, _ value: String) -> some View {
        LabeledContent(title, value: value)
    }

    private struct PlayerPickerRow: View {
        let title: String
        @Binding var selection: Player?
        let players: [Player]

        init(
            _ title: String,
            selection: Binding<Player?>,
            players: [Player]
        ) {
            self.title = title
            self._selection = selection
            self.players = players
        }

        var body: some View {
            Picker(title, selection: $selection) {
                Text("Ingen").tag(Optional<Player>.none)

                ForEach(players) { player in
                    Text(player.displayName)
                        .tag(Optional(player))
                }
            }
        }
    }
    
    private func requestDeleteGame() {
        if AppSettings.shared.confirmDeletion {
            showDeleteConfirmation = true
        } else {
            deleteCurrentGame()
        }
    }
    
    private func deleteCurrentGame() {
        GameManager.delete(game, in: modelContext)
        selectedGame = nil
        selectedRound = nil
        dismiss()
    }
    
    private func shareGame() {
        do {
            let url = try exportJSONGame(
                game,
                modelContext: modelContext
            )

            exportItem = GameExportItem(url: url)
        } catch {
            resultSheet = .error(
                title: "Eksport mislykkedes",
                message: """
                        Backupfilen kunne ikke eksporteres.
                        
                        \(error.localizedDescription)
                        """
            )        }
    }
}

#Preview("Spil") {
    ContentView(selectedTab: .games)
        .modelContainer(PreviewData.container)
}
