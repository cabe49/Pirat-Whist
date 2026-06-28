import SwiftUI

struct ScoreColumns: View {
    var names: [String]
    var values: [Int]
    var players: [Player] = []
    var showsNames = true

    var body: some View {
        Grid(horizontalSpacing: 8, verticalSpacing: 3) {
            if showsNames {
                GridRow {
                    ForEach(0..<5, id: \.self) { index in
                        let name = names[safe: index] ?? "S\(index + 1)"

                        HStack(spacing: 4) {
                            PlayerBadge(
                                name: name,
                                players: players,
                                font: .caption2,
                                dotSize: 7
                            )
                            .foregroundStyle(.secondary)
                            .frame(minWidth: 50)                        }
                        .frame(minWidth: 50)
                    }
                }
            }

            GridRow {
                ForEach(0..<5, id: \.self) { index in
                    let value = values[safe: index] ?? 0

                    Text(value, format: .number)
                        .font(.system(.callout, design: .monospaced).weight(.semibold))
                        .foregroundStyle(ScoreColor.color(for: value))
                        .lineLimit(1)
                        .frame(minWidth: 50)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func playerColor(for name: String) -> Color {
        PlayerManager.player(named: name, in: players)?.playerColor.color ?? .secondary
    }
}
