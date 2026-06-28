import SwiftData
import SwiftUI

struct RoundListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Game.createdAt, order: .reverse) private var games: [Game]
    @Query(sort: \Round.createdAt, order: .forward) private var allRounds: [Round]
    @Query(sort: \Player.name) private var players: [Player]

    @Environment(\.dismiss) private var dismiss
    
    @Binding var selectedGame: Game?
    @Binding var selectedRound: Round?
    @Binding var selectedTab: MainTab

    private var rounds: [Round] {
        guard let selectedGame else { return [] }
        return allRounds
            .filter { $0.game?.id == selectedGame.id }
            .sorted { lhs, rhs in
                if lhs.roundNumber == rhs.roundNumber {
                    return lhs.createdAt < rhs.createdAt
                }
                return lhs.roundNumber < rhs.roundNumber
            }
    }

    var body: some View {
        NavigationStack {
            List {
                if let selectedGame {
                    Section {
                        GameBrowseBar(games: games, selectedGame: $selectedGame) {
                            selectedRound = nil
                        }
                        TotalsStrip(game: selectedGame, players: players)
                    }

                    if rounds.isEmpty {
                        EmptyContentMessage(title: "Ingen omgange", systemImage: "list.number")
                    } else {
                        Section("Omgange") {
                            ForEach(rounds, id: \.id) { round in
                                Button {
                                    selectedRound = round
                                    selectedTab = .register
                                } label: {
                                    RoundRow(round: round, game: selectedGame)
                                }
                                .buttonStyle(.plain)
                                .swipeActions {
                                    Button(role: .destructive) {
                                        deleteRound(round, from: selectedGame)
                                    } label: {
                                        Label("Slet", systemImage: "trash")
                                    }
                                }
                            }
                            .onDelete { offsets in
                                for index in offsets {
                                    deleteRound(rounds[index], from: selectedGame)
                                }
                            }
                        }
                    }
                } else {
                    EmptyContentMessage(title: "Ingen spil", systemImage: "tablecells")
                }
            }
            .navigationTitle("Omgange")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    ToolbarIconButton(
                          systemImage: "plus",
                          accessibilityLabel: "Nyt omgang"
                      ) {
                          selectedRound = nil
                          selectedTab = .register
                      }
                    
                    
                    .disabled(selectedGame == nil)
                }
            }
            .onAppear(perform: ensureSelection)
        }
    }

    private func ensureSelection() {
        if selectedGame == nil {
            selectedGame = games.first
        }
    }

    private func deleteRound(_ round: Round, from game: Game) {
        if selectedRound?.id == round.id {
            selectedRound = nil
        }
        GameStore.delete(round, from: game, in: modelContext)
    }
}

private struct RoundRow: View {
    var round: Round
    var game: Game

    @Query(sort: \Player.name) private var players: [Player]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Omgang \(round.roundNumber)")
                        .font(.headline)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 10)
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            ScoreColumns(names: game.playerNames, values: round.points, players: players)
        }
        .padding(.vertical, 4)
    }

    private var subtitle: String {
        if round.bid.hasPartner {
            "\(round.bid.title) · \(game.name(for: round.declarer)) / \(game.name(for: round.partner)) · \(round.tricks) stik"
        } else {
            "\(round.bid.title) · \(game.name(for: round.declarer)) · \(round.tricks) stik"
        }
    }
}

#Preview("ContentView - Omgange") {
    ContentView(
        selectedGame: PreviewData.firstGame,
        selectedTab: .rounds
    )
    .modelContainer(PreviewData.container)
}
