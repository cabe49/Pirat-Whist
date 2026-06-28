import SwiftUI

struct PlayerPickerRow: View {
    let title: String
    @Binding var selection: String
    let players: [Player]

    var body: some View {
        Picker(title, selection: $selection) {
            Text("Vælg spiller").tag("")

            ForEach(players) { player in
                Label {
                    Text(player.displayName)
                } icon: {
                    Circle()
                        .fill(player.playerColor.color)
                        .frame(width: 10, height: 10)
                }
                .tag(player.displayName)
            }
        }
    }
}
