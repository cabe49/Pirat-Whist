import SwiftData
import SwiftUI

struct RoundListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Game.createdAt, order: .reverse) private var games: [Game]
    @Query(sort: \Round.createdAt, order: .reverse) private var allRounds: [Round]
    @Query(sort: \Player.name) private var players: [Player]

    @Environment(\.dismiss) private var dismiss
    
    @Binding var selectedGame: Game?
    @Binding var selectedRound: Round?
    @Binding var selectedTab: MainTab

    @State private var roundPendingDeletion: Round?
    @State private var showDeleteConfirmation = false
    
    private var rounds: [Round] {
        guard let selectedGame else { return [] }

        return allRounds
            .filter { $0.game?.id == selectedGame.id }
            .sorted { $0.roundNumber > $1.roundNumber }
    }
    
    var body: some View {
        NavigationStack {
            List {
                if let selectedGame {
                    Section {
                        GameBrowseBar(
                            games: games,
                            selectedGame: $selectedGame
                        ) {
                            selectedRound = nil
                        }

                        TotalsStrip(
                            game: selectedGame,
                            players: players
                        )
                    }

                    if rounds.isEmpty {
                        EmptyContentMessage(
                            title: "Ingen runder",
                            systemImage: "list.number"
                        )
                    } else {
                        ForEach(rounds, id: \.id) { round in
                            Button {
                                selectedRound = round
                                selectedTab = .register
                            } label: {
                                RoundRow(
                                    round: round,
                                    game: selectedGame
                                )
                            }
                            .buttonStyle(.plain)
                            .swipeActions {
                                Button(role: .destructive) {
                                    requestDelete(round)
                                } label: {
                                    Label("Slet", systemImage: "trash")
                                }
                            }                        }
                        .onDelete { offsets in
                            guard let index = offsets.first else { return }
                            requestDelete(rounds[index])
                        }                    }
                } else {
                    EmptyContentMessage(
                        title: "Ingen spil",
                        systemImage: "tablecells"
                    )
                }
            }
            .navigationTitle("Runder")
            .toolbar {
                LogoToolbarItem()
            }
            .onAppear(perform: ensureSelection)
            .alert(
                "Slet runde?",
                isPresented: $showDeleteConfirmation,
            ) {
                Button("Slet runde", role: .destructive) {
                    guard let roundPendingDeletion,
                          let selectedGame else {
                        return
                    }

                    deleteRound(
                        roundPendingDeletion,
                        from: selectedGame
                    )

                    self.roundPendingDeletion = nil
                }

                Button("Annuller", role: .cancel) {
                    roundPendingDeletion = nil
                }
            } message: {
                if let roundPendingDeletion {
                    Text(
                        "Runde \(roundPendingDeletion.roundNumber) bliver slettet permanent."
                    )
                }
            }
        }
    }
    
    private func ensureSelection() {
        if selectedGame == nil {
            selectedGame = games.first
        }
    }

    private func requestDelete(_ round: Round) {
        guard let selectedGame else { return }

        if AppSettings.shared.confirmDeletion {
            roundPendingDeletion = round
            showDeleteConfirmation = true
        } else {
            deleteRound(round, from: selectedGame)
        }
    }
    
    private func deleteRound(_ round: Round, from game: Game) {
        if selectedRound?.id == round.id {
            selectedRound = nil
        }
        GameManager.delete(round, from: game, in: modelContext)
    }
}

private struct RoundRow: View {
    var round: Round
    var game: Game
    
    @Query(sort: \Player.name) private var players: [Player]
    
    var body: some View {

        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 2) {
                    Text("Runde \(round.roundNumber)")
                        .font(.headline)

                    Text(subtitle)
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.thinMaterial, in: Capsule())
                            .foregroundStyle(.secondary)
                }
                ScoreColumns(names: game.playerNames, values: round.points, players: players)
            }
          Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .contentShape(Rectangle())
    }
    
    private var subtitle: String {
        
        if round.bid.hasPartner {
            return "\(game.name(for: round.declarer)) / \(game.name(for: round.partner)): \(round.bid.title), \(round.flipCount) vip \(round.trumpDoubled ? ", Klør" : "")\(round.declarerAlone ? ", Alene" : "") - \(round.tricks) stik"
        } else {
            return "\(game.name(for: round.declarer)): \(round.bid.title) - \(round.tricks) stik"
        }
    }
}

#Preview("ContentView - Runder") {
    ContentView(
        selectedGame: PreviewData.firstGame,
        selectedTab: .rounds
    )
    .modelContainer(PreviewData.container)
}
