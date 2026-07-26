import SwiftUI
import SwiftData

struct SelectedGameStatisticsView: View {
    @ObservedObject private var settings = AppSettings.shared
    @Query(sort: \Player.name) private var players: [Player]
    let games: [Game]
    let activeGame: Game

    @Binding var selectedGame: Game?
    @Binding var selectedRound: Round?
    @Binding var selectedTab: MainTab

    
    var body: some View {
        Section("Valgt spil") {
            GameBrowseBar(
                games: games,
                selectedGame: $selectedGame
            ) {}

            GameSummaryStatisticsView(
                game: activeGame)

            SelectedGameQuickStatsCard(
                roundCount: activeGame.sortedRounds.count,
                highestScore: GameStatisticsEngine.highestScore(in: activeGame),
                lowestScore: GameStatisticsEngine.lowestScore(in: activeGame)
            )

        }
    }
}

#Preview("Selected Game Statistics") {
    @Previewable @State var selectedGame: Game? = PreviewData.game1
    @Previewable @State var selectedRound: Round? = nil
    @Previewable @State var selectedTab: MainTab = .statistics

    NavigationStack {
        List {
            SelectedGameStatisticsView(
                games: PreviewData.games,
                activeGame: PreviewData.game1,
                selectedGame: $selectedGame,
                selectedRound: $selectedRound,
                selectedTab: $selectedTab
            )
        }
    }
    .modelContainer(PreviewData.container)
}
