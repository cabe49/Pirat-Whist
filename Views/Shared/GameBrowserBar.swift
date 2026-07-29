import SwiftUI
import SwiftData


struct GameBrowseBar: View {
    var games: [Game]
    @Binding var selectedGame: Game?
    var onChange: (() -> Void)?

    var body: some View {
        HStack(spacing: 12) {
            Button {
                selectOlderGame()
            } label: {
                Image(systemName: "chevron.left")
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.borderless)
            .disabled(!canSelectOlder)
            .accessibilityLabel(String(localized: "Forrige spil"))

            Menu {
                ForEach(games, id: \.id) { game in
                    Button(game.listTitle) {
                        selectedGame = game
                        onChange?()
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(selectedGame?.listTitle ?? "Vælg spil")
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption2)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            Button {
                selectNewerGame()
            } label: {
                Image(systemName: "chevron.right")
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.borderless)
            .disabled(!canSelectNewer)
            .accessibilityLabel(String(localized: "Næste spil"))
        }
        .padding(.vertical, 4)
    }

    private var selectedIndex: Int? {
        guard let selectedGame else { return nil }
        return games.firstIndex { $0.id == selectedGame.id }
    }

    private var canSelectOlder: Bool {
        guard let selectedIndex else { return false }
        return selectedIndex + 1 < games.count
    }

    private var canSelectNewer: Bool {
        guard let selectedIndex else { return false }
        return selectedIndex > 0
    }

    private func selectOlderGame() {
        guard let selectedIndex, selectedIndex + 1 < games.count else { return }
        selectedGame = games[selectedIndex + 1]
        onChange?()
    }

    private func selectNewerGame() {
        guard let selectedIndex, selectedIndex > 0 else { return }
        selectedGame = games[selectedIndex - 1]
        onChange?()
    }
}
