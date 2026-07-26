import SwiftUI
import SwiftData

struct StatisticsView: View {
    @ObservedObject private var settings = AppSettings.shared
    @Query(sort: \Game.createdAt, order: .reverse) private var games: [Game]
    @Binding var selectedGame: Game?
    @Binding var selectedRound: Round?
    @Binding var selectedTab: MainTab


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
                        selectedGame: $selectedGame,
                        selectedRound: $selectedRound,
                        selectedTab: $selectedTab
                    )
                    OverviewStatisticsView(games: games)

                    PlayerStatisticsView(games: games)
                    PartnershipStatisticsView(games: games)
                    PointStatisticsView(games: games)
                    RecordStatisticsView(games: games)
                } else {
                    EmptyContentMessage(
                        title: String(localized: "Ingen statistik"),
                        systemImage: "chart.line.uptrend.xyaxis"
                    )
                }
            }
            .navigationTitle("Statistik")
            .toolbar {
                LogoToolbarItem()
            }
            .onAppear {
                if selectedGame == nil {
                    selectedGame = games.first
                }
            }
        }
    }
}

#Preview("Statistics") {
    @Previewable @State var selectedGame: Game? = PreviewData.game1
    @Previewable @State var selectedRound: Round? = nil
    @Previewable @State var selectedTab: MainTab = .statistics

    StatisticsView(
        selectedGame: $selectedGame,
        selectedRound: $selectedRound,
        selectedTab: $selectedTab
    )
    .modelContainer(PreviewData.container)
}
