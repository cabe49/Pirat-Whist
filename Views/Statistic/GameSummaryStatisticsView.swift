import SwiftUI
import SwiftData

struct GameSummaryStatisticsView: View {
    @ObservedObject private var settings = AppSettings.shared
    @Query(sort: \Player.name) private var players: [Player]
    let game: Game

    var body: some View {
        Section() {

            StatisticValueCard(title: String(localized: "Podie")) {
                let rankings = Array(GameStatisticsEngine.rankings(in: game).prefix(settings.statisticsTopCount).enumerated())

                VStack(spacing: 10) {
                    ForEach(rankings, id: \.element.id) { index, player in
                        HStack(spacing: 12) {
                            Image(systemName: podiumIcon(for: index + 1))
                                .font(FontProvider.scoreFont(for: index))
                                .foregroundStyle(podiumColor(for: index))
                                .frame(width: 32)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(player.name)
                                    .font(FontProvider.scoreFont(for: index))
                                    .foregroundStyle(.foreground)
                                if index == 0 {
                                    Text("Vinder")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                }
                            }

                            Spacer()

                            Text("\(player.score)")
                                .font(FontProvider.scoreFont(for: index))
                                .foregroundStyle(.black)
                                .monospacedDigit()
                        }
                        .padding(.vertical, index == 0 ? 8 : 4)
                        .padding(.horizontal, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(index == 0 ? Color.yellow.opacity(0.12) : Color.clear)
                        )
                    }
                }
            }
            
            StatisticValueCard(title: String(localized: "Største sejrsmargin")) {
                Text("\(GameStatisticsEngine.winningMargin(in: game))")
                    .font(.system(size: 40, weight: .bold, design: .rounded))

                Text("point mellem 1. og 2. plads")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 6) {
                if let record = GameStatisticsEngine.bestRoundRecord(in: game) {
                    StatMiniCard(
                        title: String(localized: "Bedste runde"),
                        value: "+\(record.value)",
                        subtitle: record.title,
                        systemImage: "star.circle.fill",
                        tint: .green
                    )
                }
                
                if let record = GameStatisticsEngine.worstRoundRecord(in: game) {
                    StatMiniCard(
                        title: String(localized: "Værste runde"),
                        value: "\(record.value)",
                        subtitle: record.title,
                        systemImage: "exclamationmark.circle.fill",
                        tint: .red
                    )
                }
            }
            
            StatisticsCard {
                Text("Pointudvikling")
                    .font(.headline)

                ScoreDevelopmentChart(
                    points: GameStatisticsEngine.scoreDevelopment(for: game),
                    players: players
                )
            }
        } header: {
        
            StatsSectionHeader(title: String(localized: "Kampens statistik"),
                               subtitle: String(localized: "Nøgletal for det valgte spil"),
                               systemImage: "chart.bar.fill"
           )
            
        }
    }
}

#Preview("Game summary statistics") {
    GameSummaryStatisticsView(
        game: PreviewData.game1)
}
