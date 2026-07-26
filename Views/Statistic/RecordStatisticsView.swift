import SwiftUI

struct RecordStatisticsView: View {
    @ObservedObject private var settings = AppSettings.shared
    let games: [Game]

    var body: some View {
        Section() {

            HStack(spacing: 12) {
                if let record = GameStatisticsEngine.highestFinalScore(in: games) {
                    StatMiniCard(
                        title: String(localized: "Højeste score total"),
                        value: "\(record.value)",
                        subtitle: record.name,
                        systemImage: "arrow.up.circle.fill",
                        tint: .green
                    )
                }
                
                if let record = GameStatisticsEngine.lowestFinalScore(in: games) {
                    StatMiniCard(
                        title: String(localized: "Laveste score total"),
                        value: "\(record.value)",
                        subtitle: record.name,
                        systemImage: "arrow.down.circle.fill",
                        tint: .red
                    )
                }
            }

            HStack(spacing: 12) {
                if let record = GameStatisticsEngine.biggestWinningMargin(in: games) {
                    StatMiniCard(
                        title: String(localized: "Største sejrsmargin"),
                        value: "\(record.value)",
                        subtitle: record.name,
                        systemImage: "arrow.up.circle.fill",
                        tint: .green
                    )
                }
                
                if let record = GameStatisticsEngine.closestWin(in: games) {
                    StatMiniCard(
                        title: String(localized: "Tætteste sejr"),
                        value: "\(record.value)",
                        subtitle: record.name,
                        systemImage: "arrow.down.circle.fill",
                        tint: .red
                    )
                }
            }

        } header: {
            StatsSectionHeader(title: String(localized: "Rekorder"), systemImage: "trophy.fill")
        }
    }
    
    private func recordRow(
        _ record: PlayerRecord,
        systemImage: String,
        tint: Color
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.title2)
                .foregroundStyle(tint)
                .frame(width: 34)

            VStack(alignment: .leading, spacing: 3) {
                Text(record.name)
                    .font(.headline)

                Text(record.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(record.value)")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .monospacedDigit()
        }
        .padding(.vertical, 4)
    }
}

private struct RecordStatisticsPreviewWrapper: View {
    var body: some View {
        List {
            RecordStatisticsView(
                games: PreviewData.games
            )
        }
        .modelContainer(PreviewData.container)
    }
}

#Preview {
    RecordStatisticsPreviewWrapper()
}
