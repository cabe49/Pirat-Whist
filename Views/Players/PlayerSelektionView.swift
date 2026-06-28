import SwiftUI

struct PlayerSelectionView: View {
    @Binding var player1Name: String
    @Binding var player2Name: String
    @Binding var player3Name: String
    @Binding var player4Name: String
    @Binding var player5Name: String

    let players: [Player]

    var body: some View {
        PlayerPickerRow(
            title: "Spiller 1",
            selection: $player1Name,
            players: availablePlayers(excluding: [player2Name, player3Name, player4Name, player5Name])
        )

        PlayerPickerRow(
            title: "Spiller 2",
            selection: $player2Name,
            players: availablePlayers(excluding: [player1Name, player3Name, player4Name, player5Name])
        )

        PlayerPickerRow(
            title: "Spiller 3",
            selection: $player3Name,
            players: availablePlayers(excluding: [player1Name, player2Name, player4Name, player5Name])
        )

        PlayerPickerRow(
            title: "Spiller 4",
            selection: $player4Name,
            players: availablePlayers(excluding: [player1Name, player2Name, player3Name, player5Name])
        )

        PlayerPickerRow(
            title: "Spiller 5",
            selection: $player5Name,
            players: availablePlayers(excluding: [player1Name, player2Name, player3Name, player4Name])
        )
    }

    private func availablePlayers(excluding names: [String]) -> [Player] {
        let excludedNames = Set(
            names
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
                .filter { !$0.isEmpty }
        )

        return PlayerManager
            .activePlayers(from: players)
            .filter {
                !excludedNames.contains($0.displayName.lowercased())
            }
    }
}
