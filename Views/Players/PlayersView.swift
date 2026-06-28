import SwiftUI
import SwiftData

struct PlayersView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Player.name) private var players: [Player]

    @State private var playerToEdit: Player?
    @State private var showingCreatePlayer = false

    var body: some View {
        NavigationStack {
            List {
                Section("Aktive spillere") {
                    ForEach(PlayerManager.activePlayers(from: players)) { player in
                        PlayerRow(player: player)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                playerToEdit = player
                            }
                    }
                }

                let inactivePlayers = PlayerManager.inactivePlayers(from: players)

                if !inactivePlayers.isEmpty {
                    Section("Inaktive spillere") {
                        ForEach(inactivePlayers) { player in
                            PlayerRow(player: player)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    playerToEdit = player
                                }
                        }
                    }
                }
            }
            .navigationTitle("Spillere")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    ToolbarIconButton(
                        systemImage: "plus",
                        accessibilityLabel: "Opret"
                    ) {
                        showingCreatePlayer = true
                    }
                }
            }
            .sheet(isPresented: $showingCreatePlayer) {
                NavigationStack {
                    PlayerEditView(player: nil)
                }
            }
            .sheet(item: $playerToEdit) { player in
                NavigationStack {
                    PlayerEditView(player: player)
                }
            }
        }
    }
}
