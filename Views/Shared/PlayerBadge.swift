import SwiftUI

struct PlayerBadge: View {
    let name: String
    let players: [Player]
    var font: Font = .body
    var dotSize: CGFloat = 8
    var fallbackColor: Color = .secondary

    private var player: Player? {
        PlayerManager.player(named: name, in: players)
    }

    private var displayName: String {
        player?.displayName ?? name
    }

    private var color: Color {
        player?.playerColor.color ?? fallbackColor
    }

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: dotSize, height: dotSize)

            Text(displayName)
                .font(font)
                .lineLimit(1)
        }
    }
}
