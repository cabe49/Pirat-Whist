import SwiftUI

struct SelectedGameStatisticsView: View {
    let games: [Game]
    let activeGame: Game

    @Binding var selectedGame: Game?

    var body: some View {
        Section("Valgt spil") {
            GameBrowseBar(
                games: games,
                selectedGame: $selectedGame
            ) {}
            
            NavigationLink {
                GameReportView(game: activeGame)
            } label: {
                Label("Kamprapport", systemImage: "doc.text")
            }
            GameSummaryStatisticsView(game: activeGame)
            StatisticValueCard(title: "Antal runder") {
                Text("\(activeGame.sortedRounds.count)")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
            }
        }
        
        Section("Detaljer om valgt spil") {
            StatisticValueCard(title: "Podie") {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(
                        Array(GameStatisticsEngine.rankings(in: activeGame).prefix(3).enumerated()),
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

            StatisticValueCard(title: "Højeste score") {
                Text("\(GameStatisticsEngine.highestScore(in: activeGame))")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
            }

            StatisticValueCard(title: "Laveste score") {
                Text("\(GameStatisticsEngine.lowestScore(in: activeGame))")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
            }

            StatisticValueCard(title: "Største sejrsmargin") {
                Text("\(GameStatisticsEngine.winningMargin(in: activeGame))")
                    .font(.system(size: 40, weight: .bold, design: .rounded))

                Text("point mellem 1. og 2. plads")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            StatisticsCard {
                Text("Pointudvikling")
                    .font(.headline)

                ScoreDevelopmentChart(
                    points: GameStatisticsEngine.scoreDevelopment(for: activeGame)
                )
            }
        }
    }
}
