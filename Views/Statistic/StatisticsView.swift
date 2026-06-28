import SwiftUI
import SwiftData

struct StatisticsView: View {
    @Query(sort: \Game.createdAt, order: .reverse) private var games: [Game]
    @Binding var selectedGame: Game?

    private var activeGame: Game? {
        selectedGame ?? games.first
    }

    var body: some View {
        NavigationStack {
            List {
                if let activeGame {
                    SelectedGameStatisticsView(
                        games: games,
                        activeGame: activeGame,
                        selectedGame: $selectedGame
                    )
                    OverviewStatisticsView(games: games)

                    PlayerStatisticsView(games: games)
                    PartnershipStatisticsView(games: games)
                    PointStatisticsView(games: games)
                    RecordStatisticsView(games: games)
                } else {
                    EmptyContentMessage(
                        title: "Ingen statistik",
                        systemImage: "chart.line.uptrend.xyaxis"
                    )
                }
            }
            .navigationTitle("Statistik")
            .onAppear {
                if selectedGame == nil {
                    selectedGame = games.first
                }
            }
        }
    }
}
