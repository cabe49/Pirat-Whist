import SwiftUI

struct SelectedGameQuickStatsCard: View {
    @ObservedObject private var settings = AppSettings.shared
    let roundCount: Int
    let highestScore: Int
    let lowestScore: Int

    var body: some View {
        StatisticsCard {
            HStack(spacing: 0) {
                statColumn(
                    title: String(localized: "Runder"),
                    value: "\(roundCount)",
                    systemImage: "number.circle.fill",
                    valueStyle: .primary
                )

                Divider().padding(.vertical, 8)

                statColumn(
                    title: String(localized: "Højeste"),
                    value: "\(highestScore)",
                    systemImage: "arrow.up.circle.fill",
                    valueStyle: .green
                )

                Divider().padding(.vertical, 8)

                statColumn(
                    title: String(localized: "Laveste"),
                    value: "\(lowestScore)",
                    systemImage: "arrow.down.circle.fill",
                    valueStyle: .red
                )
            }
        }
    }

    @ViewBuilder
    private func statColumn(
        title: String,
        value: String,
        systemImage: String,
        valueStyle: Color
    ) -> some View {
        VStack(spacing: 7) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(valueStyle)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(valueStyle)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
    }
}

