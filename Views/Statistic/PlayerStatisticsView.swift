import SwiftUI

struct PlayerStatisticsView: View {
    let games: [Game]

    var body: some View {
        Section("Spillere") {
            StatisticValueCard(title: "Flest sejre") {
                leaderboard(
                    GameStatisticsEngine.playerWins(in: games).prefix(3),
                    value: { "\($0.wins)" }
                )
            }

            StatisticValueCard(title: "Gennemsnitlig placering") {
                leaderboard(
                    GameStatisticsEngine.averagePlacements(in: games).prefix(3),
                    value: {
                        $0.averagePlacement.formatted(.number.precision(.fractionLength(1)))
                    }
                )
            }

            StatisticValueCard(title: "Flest gange melder") {
                leaderboard(
                    GameStatisticsEngine.declarerCounts(in: games).prefix(3),
                    value: { "\($0.count)" }
                )
            }

            StatisticValueCard(title: "Flest gange makker") {
                leaderboard(
                    GameStatisticsEngine.partnerCounts(in: games).prefix(3),
                    value: { "\($0.count)" }
                )
            }
        }
    }

    private func leaderboard<Player: Identifiable>(
        _ players: PrefixSequence<[Player]>,
        value: @escaping (Player) -> String
    ) -> some View where Player: PlayerNameProviding {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(players.enumerated()), id: \.element.id) { index, player in
                HStack {
                    Text(medal(for: index + 1))
                        .font(.title3)
                        .frame(width: 28)

                    Text(player.name)

                    Spacer()

                    Text(value(player))
                        .fontWeight(.semibold)
                }
            }
        }
    }
}
