import SwiftUI

struct OverviewStatisticsView: View {
    let games: [Game]

    var body: some View {
        Section("Overblik") {
            StatisticValueCard(title: "Antal spil") {
                Text("\(games.count)")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
            }

            StatisticsCard {
                Text("Pointudvikling over alle spil")
                    .font(.headline)

                ScoreDevelopmentChart(
                    points: GameStatisticsEngine.scoreDevelopment(for: games)
                )
            }
        }
    }
}
