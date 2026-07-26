import SwiftUI

struct PartnershipStatisticsView: View {
    @ObservedObject private var settings = AppSettings.shared
    let games: [Game]

    var body: some View {
        Section("Makkerpar") {
            StatisticValueCard(title: String(localized: "Bedste makkerpar")) {
                partnerPairList(
                    GameStatisticsEngine.bestPartnerPairs(in: games).prefix(settings.statisticsTopCount),
                    value: {
                        $0.averagePoints.formatted(.number.precision(.fractionLength(1)))
                    }
                )
            }

            StatisticValueCard(title: String(localized: "Mest spillede makkerpar")) {
                partnerPairCountList(
                    GameStatisticsEngine.mostPlayedPartnerPairs(in: games).prefix(settings.statisticsTopCount)
                )
            }
            
            StatisticValueCard(title: String(localized: "Værste makkerpar")) {
                partnerPairList(
                    GameStatisticsEngine.worstPartnerPairs(in: games).prefix(settings.statisticsTopCount),
                    value: {
                        $0.averagePoints.formatted(.number.precision(.fractionLength(1)))
                    }
                )
            }
        }
    }

    private func partnerPairList(
        _ pairs: PrefixSequence<[PartnerPairStatistic]>,
        subtitle: @escaping (PartnerPairStatistic) -> String? = { pair in
            "\(pair.rounds) runder"
        },
        value: @escaping (PartnerPairStatistic) -> String
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(pairs.enumerated()), id: \.element.id) { index, pair in
                HStack(spacing: 12) {
                    Image(systemName: leaderboardIcon(for: index + 1))
                        .font(.title3)
                        .foregroundStyle(leaderboardColor(for: index))
                        .frame(width: 28)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(pair.player1) + \(pair.player2)")

                        if let subtitle = subtitle(pair) {
                            Text(subtitle)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Spacer()

                    Text(value(pair))
                        .fontWeight(.semibold)
                        .monospacedDigit()
                }
            }
        }
    }
    
    private func partnerPairCountList(
        _ pairs: PrefixSequence<[PartnerPairCount]>
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(pairs.enumerated()), id: \.element.id) { index, pair in
                HStack(spacing: 12) {
                    Image(systemName: leaderboardIcon(for: index + 1))
                        .font(.title3)
                        .foregroundStyle(leaderboardColor(for: index))
                        .frame(width: 28)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(pair.player1) + \(pair.player2)")

                        Text("\(pair.rounds) runder")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text("\(pair.rounds)")
                        .fontWeight(.semibold)
                        .monospacedDigit()
                }
            }
        }
    }
}

private struct PartnershipStatisticsPreviewWrapper: View {
    var body: some View {
        List {
            PartnershipStatisticsView(
                games: PreviewData.games
            )
        }
        .modelContainer(PreviewData.container)
    }
}

#Preview("Partnership statistics") {
    PartnershipStatisticsPreviewWrapper()
}
