import SwiftUI
import SwiftData

struct OverviewStatisticsView: View {
    @ObservedObject private var settings = AppSettings.shared
    @Query(sort: \Player.name) private var players: [Player]
    let games: [Game]

    var body: some View {
        Section() {
            StatisticsCard {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Antal spil")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text("\(games.count)")
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                                .monospacedDigit()
                        }

                        Spacer()
                    }

                    Divider()

                    Text("Pointudvikling over alle spil")
                        .font(.headline)

                    ScoreDevelopmentChart(
                        points: GameStatisticsEngine.scoreDevelopment(for: games),
                        players: players
                    )
                }
            }
        } header: {
            StatsSectionHeader(title: String(localized: "Overblik alle spil"),
                               subtitle: String(localized: "Nøgletal for alle spil"),
                               systemImage: "chart.bar.fill")
        }
    }
}

#Preview("Game overview") {
    OverviewStatisticsView(
        games: PreviewData.games)
}
