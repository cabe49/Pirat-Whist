import SwiftData
import SwiftUI

struct GameListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Game.createdAt, order: .reverse) private var games: [Game]
    @Query(sort: \Player.name) private var players: [Player]

    @Environment(\.dismiss) private var dismiss
    
    @Binding var selectedGame: Game?
    @Binding var selectedRound: Round?
    @Binding var selectedTab: MainTab
    
    @State private var showBackupRestore = false


    var body: some View {
        NavigationStack {
            List {
                if games.isEmpty {
                    EmptyContentMessage(title: "Ingen spil", systemImage: "tablecells")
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
                    .simultaneousGesture(TapGesture().onEnded {
                        selectedGame = game
                        selectedRound = nil
                    })
                    .swipeActions {
                        Button(role: .destructive) {
                            deleteGame(game)
                        } label: {
                            Label("Slet", systemImage: "trash")
                        }
                    }
                }
                .onDelete(perform: deleteGames)
            }
            .navigationTitle("Spil")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    ToolbarIconButton(
                        systemImage: "plus",
                        accessibilityLabel: "Nyt spil"
                    ) {
                        let playerNames = PlayerManager.defaultPlayerNames(
                            games: games,
                            players: players
                        )

                        selectedGame = GameStore.createGame(
                            playerNames: playerNames,
                            in: modelContext
                        )

                        selectedRound = nil
                    }
                }

                ToolbarItem(placement: .topBarLeading) {
                    ToolbarIconButton(
                          systemImage: "archivebox",
                          accessibilityLabel: "Database"
                      ) {
                          showBackupRestore = true
                      }
                }
            }
            .sheet(isPresented: $showBackupRestore) {
                DatabaseView()
            }
        }
    }

    private func deleteGames(at offsets: IndexSet) {
        for index in offsets {
            deleteGame(games[index])
        }
    }

    private func deleteGame(_ game: Game) {
        let wasSelected = selectedGame?.id == game.id
        GameStore.delete(game, in: modelContext)

        if wasSelected {
            selectedGame = games.first { $0.id != game.id }
            selectedRound = nil
        }
    }
}

private struct GameRow: View {
    var game: Game
    var isSelected: Bool

    @Query(sort: \Player.name) private var players: [Player]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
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
                    Text("\(game.rounds.count) omgange")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 12)
            }

            ScoreColumns(names: game.playerNames, values: game.totals, players: players)
        }
        .padding(.vertical, 4)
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
    
    var body: some View {
        Form {
            Section("Resultat") {
                TotalsStrip(game: game, players: players)
            }

            Section("Spillere") {
                PlayerSelectionView(
                    player1Name: $game.player1Name,
                    player2Name: $game.player2Name,
                    player3Name: $game.player3Name,
                    player4Name: $game.player4Name,
                    player5Name: $game.player5Name,
                    players: players
                )
            }
            
            Section("Handlinger") {
                ToolbarIconButton(
                      systemImage: "list.number",
                      accessibilityLabel: "Vis omgange"
                  ) {
                      selectedGame = game
                      selectedRound = nil
                      selectedTab = .rounds
                  }
                
                HStack {
                    Button {
                        selectedGame = game
                        selectedRound = nil
                        selectedTab = .register
                    } label: {
                        Label("Registrer", systemImage: "plus.circle")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                    .padding(.vertical, 4)
                    .font(.headline)
                    
                    Spacer()
                    
                    Button(role: .destructive) {
                        GameStore.delete(game, in: modelContext)
                        selectedGame = nil
                        selectedRound = nil
                        dismiss()
                    } label: {
                        Label("Slet spil", systemImage: "trash")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    .padding(.vertical, 4)
                    .font(.headline)
                }
            }
        }
        .navigationTitle("Spil")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            selectedGame = game
        }
        .onDisappear {
            GameStore.save(modelContext)
        }
    }
}

#Preview("Spil") {
    ContentView(selectedTab: .games)
        .modelContainer(PreviewData.container)
}
