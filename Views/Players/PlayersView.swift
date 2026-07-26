import SwiftUI
import SwiftData

struct PlayersView: View {
    @Environment(\.modelContext) private var modelContext

    @Binding var selectedGame: Game?
    @Binding var selectedRound: Round?
    
    @Query(sort: \Player.name) private var players: [Player]

    @State private var playerToEdit: Player?
    @State private var showingCreatePlayer = false
    @State private var showingSettings = false
    @State private var showingBackup = false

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
                ToolbarItem(placement: .topBarLeading) {
                    ToolbarIconButton(
                        systemImage: "gearshape",
                        accessibilityLabel: "Indstillinger"
                    ) {
                        showingSettings = true
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    ToolbarIconButton(
                        systemImage: "externaldrive",
                        accessibilityLabel: "Backup"
                    ) {
                        showingBackup = true
                    }
                }

                LogoToolbarItem()
                ToolbarItem(placement: .topBarTrailing) {
                    ToolbarIconButton(
                        systemImage: "person.fill.badge.plus",
                        accessibilityLabel: "Opret"
                    ) {
                        showingCreatePlayer = true
                    }
                }
                
            }
            .sheet(isPresented: $showingSettings) {
                NavigationStack {
                    SettingsView()
                }
            }
            .sheet(isPresented: $showingBackup) {
                NavigationStack {
                    BackupView(
                        selectedGame: $selectedGame,
                        selectedRound: $selectedRound
                    )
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

#Preview("Players") {
    @Previewable @State var selectedGame: Game?
    @Previewable @State var selectedRound: Round?

    NavigationStack {
        PlayersView(
            selectedGame: $selectedGame,
            selectedRound: $selectedRound
        )
    }
    .modelContainer(PreviewData.container)
}
