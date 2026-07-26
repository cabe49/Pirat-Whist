import SwiftUI

struct PlayerStatisticsView: View {
    @ObservedObject private var settings = AppSettings.shared
    let games: [Game]
    
    var body: some View {
        Section("Spillere") {
            StatisticValueCard(title: String(localized: "Flest sejre")) {
                leaderboard(
                    GameStatisticsEngine.playerWins(in: games).prefix(settings.statisticsTopCount),
                    value: { "\($0.wins)" }
                )
            }
            
            StatisticValueCard(title: String(localized: "Gennemsnitlig placering")) {
                leaderboard(
                    GameStatisticsEngine.averagePlacements(in: games).prefix(settings.statisticsTopCount),
                    value: {
                        $0.averagePlacement.formatted(.number.precision(.fractionLength(1)))
                    }
                )
            }
            
            StatisticValueCard(title: String(localized: "Flest gange melder")) {
                leaderboard(
                    GameStatisticsEngine.declarerCounts(in: games).prefix(settings.statisticsTopCount),
                    value: { "\($0.count)" }
                )
            }
            
            StatisticValueCard(title: String(localized: "Flest gange makker")) {
                leaderboard(
                    GameStatisticsEngine.partnerCounts(in: games).prefix(settings.statisticsTopCount),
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
                HStack(spacing: 12) {
                    Image(systemName: leaderboardIcon(for: index + 1))
                        .font(.title3)
                        .foregroundStyle(leaderboardColor(for: index))
                        .frame(width: 28)
                    
                    Text(player.name)
                    
                    Spacer()
                    
                    Text(value(player))
                        .fontWeight(.semibold)
                        .monospacedDigit()
                }
            }
        }
    }
}

private struct PlayerpStatisticsPreviewWrapper: View {
    var body: some View {
        List {
            PlayerStatisticsView(
                games: PreviewData.games
            )
        }
        .modelContainer(PreviewData.container)
    }
}

#Preview {
    PlayerStatisticsView(games: PreviewData.games)
}
