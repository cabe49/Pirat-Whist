import SwiftUI

struct TotalsStrip: View {
    var game: Game
    var players: [Player] = []

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 2) {
                ForEach(0..<5, id: \.self) { index in
                    let name = game.playerNames[safe: index] ?? "Spiller \(index + 1)"
                    let value = game.totals[safe: index] ?? 0

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 4) {
                            PlayerBadge(
                                name: name,
                                players: players,
                                font: .caption2,
                                dotSize: 8
                            )
                        }

                        Text(value, format: .number)
                            .font(.system(.callout, design: .monospaced).weight(.bold))
                            .foregroundStyle(ScoreColor.color(for: value, zero: .primary))
                    }
                    .frame(width: 68, alignment: .leading)
                }
            }
            .padding(.vertical, 4)
        }
    }

    private func playerColor(for name: String) -> Color {
        PlayerManager.player(named: name, in: players)?.playerColor.color ?? .secondary
    }
}
