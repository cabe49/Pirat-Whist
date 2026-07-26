import SwiftUI

struct PointStatisticsView: View {
    @ObservedObject private var settings = AppSettings.shared
    let games: [Game]

    var body: some View {
        Section("Point") {
            StatisticValueCard(title: String(localized: "Højeste runde score")) {
                roundScoreList(
                    GameStatisticsEngine.bestRoundScores(in: games).prefix(settings.statisticsTopCount)
                )
            }

            StatisticValueCard(title: String(localized: "Laveste runde score")) {
                roundScoreList(
                    GameStatisticsEngine.worstRoundScores(in: games).prefix(settings.statisticsTopCount)
                )
            }

            StatisticValueCard(title: String(localized: "Gns. runde score")) {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(
                        Array(GameStatisticsEngine.averageRoundScores(in: games).prefix(settings.statisticsTopCount).enumerated()),
                        id: \.element.id
                    ) { index, player in
                        HStack(spacing: 12) {
                            Image(systemName: leaderboardIcon(for: index + 1))
                                .font(.title3)
                                .foregroundStyle(leaderboardColor(for: index))
                                .frame(width: 28)

                            Text(player.name)

                            Spacer()

                            Text(player.averageScore.formatted(.number.precision(.fractionLength(1))))
                                .fontWeight(.semibold)
                                .monospacedDigit()
                        }
                    }
                }
            }
            
            StatisticValueCard(title: String(localized: "Mest stabil")) {
                volatilityList(
                    GameStatisticsEngine.scoreStability(in: games).prefix(settings.statisticsTopCount)
                )
            }

            StatisticValueCard(title: String(localized: "Størst udsving")) {
                volatilityList(
                    GameStatisticsEngine.scoreVolatility(in: games).prefix(settings.statisticsTopCount)
                )
            }
        }
    }

    private func roundScoreList<Score: Identifiable>(
        _ scores: PrefixSequence<[Score]>
    ) -> some View where Score: RoundScoreProviding {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(scores.enumerated()), id: \.element.id) { index, score in
                HStack(spacing: 12) {
                    Image(systemName: leaderboardIcon(for: index + 1))
                        .font(.title3)
                        .foregroundStyle(leaderboardColor(for: index))
                        .frame(width: 28)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(score.name)

                        Text("Runde \(score.roundNumber)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text("\(score.score)")
                        .fontWeight(.semibold)
                        .monospacedDigit()
                }
            }
        }
    }

    private func volatilityList<Score: Identifiable>(
        _ scores: PrefixSequence<[Score]>
    ) -> some View where Score: PlayerVolatilityProviding {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(scores.enumerated()), id: \.element.id) { index, score in
                HStack(spacing: 12) {
                    Image(systemName: leaderboardIcon(for: index + 1))
                        .font(.title3)
                        .foregroundStyle(leaderboardColor(for: index))
                        .frame(width: 28)

                    Text(score.name)

                    Spacer()

                    Text("\(score.volatility)")
                        .fontWeight(.semibold)
                        .monospacedDigit()
                }
            }
        }
    }
}

private struct PointStatisticsPreviewWrapper: View {
    var body: some View {
        List {
            PointStatisticsView(
                games: PreviewData.games
            )
        }
        .modelContainer(PreviewData.container)
    }
}

#Preview {
    PointStatisticsPreviewWrapper()
}
