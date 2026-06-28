import SwiftUI

struct PointStatisticsView: View {
    let games: [Game]

    var body: some View {
        Section("Point") {
            StatisticValueCard(title: "Højeste runde-score") {
                roundScoreList(
                    GameStatisticsEngine.bestRoundScores(in: games).prefix(3)
                )
            }

            StatisticValueCard(title: "Laveste runde-score") {
                roundScoreList(
                    GameStatisticsEngine.worstRoundScores(in: games).prefix(3)
                )
            }

            StatisticValueCard(title: "Gns. runde-score") {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(
                        Array(GameStatisticsEngine.averageRoundScores(in: games).prefix(3).enumerated()),
                        id: \.element.id
                    ) { index, player in
                        HStack {
                            Text(medal(for: index + 1))
                                .font(.title3)
                                .frame(width: 28)

                            Text(player.name)

                            Spacer()

                            Text(player.averageScore.formatted(.number.precision(.fractionLength(1))))
                                .fontWeight(.semibold)
                        }
                    }
                }
            }

            StatisticValueCard(title: "Mest stabil") {
                volatilityList(
                    GameStatisticsEngine.scoreStability(in: games).prefix(3)
                )
            }

            StatisticValueCard(title: "Størst udsving") {
                volatilityList(
                    GameStatisticsEngine.scoreVolatility(in: games).prefix(3)
                )
            }
        }
    }

    private func roundScoreList<Score: Identifiable>(
        _ scores: PrefixSequence<[Score]>
    ) -> some View where Score: RoundScoreProviding {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(scores.enumerated()), id: \.element.id) { index, score in
                HStack {
                    Text(medal(for: index + 1))
                        .font(.title3)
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
                }
            }
        }
    }

    private func volatilityList<Score: Identifiable>(
        _ scores: PrefixSequence<[Score]>
    ) -> some View where Score: PlayerVolatilityProviding {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(scores.enumerated()), id: \.element.id) { index, score in
                HStack {
                    Text(medal(for: index + 1))
                        .font(.title3)
                        .frame(width: 28)

                    Text(score.name)

                    Spacer()

                    Text("\(score.volatility)")
                        .fontWeight(.semibold)
                }
            }
        }
    }
}
