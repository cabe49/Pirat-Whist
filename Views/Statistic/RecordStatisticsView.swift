import SwiftUI

struct RecordStatisticsView: View {
    let games: [Game]

    var body: some View {
        Section("Rekorder") {
            StatisticValueCard(title: "Højeste score nogensinde") {
                if let record = GameStatisticsEngine.highestFinalScore(in: games) {
                    recordRow(record)
                }
            }

            StatisticValueCard(title: "Laveste score nogensinde") {
                if let record = GameStatisticsEngine.lowestFinalScore(in: games) {
                    recordRow(record)
                }
            }

            StatisticValueCard(title: "Største sejrsmargin") {
                if let record = GameStatisticsEngine.biggestWinningMargin(in: games) {
                    recordRow(record)
                }
            }
            
            StatisticValueCard(title: "Tætteste sejr") {
                if let record = GameStatisticsEngine.closestWin(in: games) {
                    recordRow(record)
                }
            }
        }
    }

    private func recordRow(_ record: PlayerRecord) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(record.name)
                    .font(.title2.bold())

                Text(record.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(record.value)")
                .font(.system(size: 34, weight: .bold, design: .rounded))
        }
    }
}
