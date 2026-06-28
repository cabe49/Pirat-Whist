import SwiftUI

struct GameSummaryStatisticsView: View {
    let game: Game

    var body: some View {
        Section("Kampens statistik") {
            if let winner = GameStatisticsEngine.rankings(in: game).first {
                StatisticValueCard(title: "Vinder") {
                    HStack {
                        Label(winner.name, systemImage: "crown.fill")
                            .font(.title2.bold())

                        Spacer()

                        Text("\(winner.score)")
                            .font(.title2.bold())
                    }
                }
            }

            StatisticValueCard(title: "Podie") {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(
                        Array(GameStatisticsEngine.rankings(in: game).prefix(3).enumerated()),
                        id: \.element.id
                    ) { index, player in
                        HStack {
                            Text(medal(for: index + 1))
                                .font(.title3)
                                .frame(width: 28)

                            Text(player.name)

                            Spacer()

                            Text("\(player.score)")
                                .fontWeight(.semibold)
                        }
                    }
                }
            }

            StatisticValueCard(title: "Største sejrsmargin") {
                Text("\(GameStatisticsEngine.winningMargin(in: game))")
                    .font(.system(size: 40, weight: .bold, design: .rounded))

                Text("point mellem 1. og 2. plads")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if let bestRound = GameStatisticsEngine.bestRoundScores(in: [game]).first {
                StatisticValueCard(title: "Bedste runde") {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(bestRound.name)
                                .font(.title2.bold())

                            Text("Runde \(bestRound.roundNumber)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text("\(bestRound.score)")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                    }
                }
            }

            if let worstRound = GameStatisticsEngine.worstRoundScores(in: [game]).first {
                StatisticValueCard(title: "Værste runde") {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(worstRound.name)
                                .font(.title2.bold())

                            Text("Runde \(worstRound.roundNumber)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text("\(worstRound.score)")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                    }
                }
            }

            StatisticsCard {
                Text("Pointudvikling")
                    .font(.headline)

                ScoreDevelopmentChart(
                    points: GameStatisticsEngine.scoreDevelopment(for: game)
                )
            }
        }
    }
}
