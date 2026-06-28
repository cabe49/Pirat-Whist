import SwiftUI

struct GameReportView: View {
    let game: Game

    var body: some View {
        List {
            GameSummaryStatisticsView(game: game)

            Section("Detaljer") {
                StatisticsCard {
                    Text("Pointudvikling")
                        .font(.headline)

                    ScoreDevelopmentChart(
                        points: GameStatisticsEngine.scoreDevelopment(for: game)
                    )
                }
            }
        }
        .navigationTitle("Kamprapport")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                CreateNextGameEventButton(game: game)
            }
        }
    }
}
