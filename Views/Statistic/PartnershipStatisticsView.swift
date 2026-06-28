import SwiftUI

struct PartnershipStatisticsView: View {
    let games: [Game]

    var body: some View {
        Section("Makkerpar") {
            StatisticValueCard(title: "Bedste makkerpar") {
                partnerPairList(
                    GameStatisticsEngine.bestPartnerPairs(in: games).prefix(3),
                    value: {
                        $0.averagePoints.formatted(.number.precision(.fractionLength(1)))
                    }
                )
            }

            StatisticValueCard(title: "Mest spillede makkerpar") {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(
                        Array(GameStatisticsEngine.mostPlayedPartnerPairs(in: games).prefix(3).enumerated()),
                        id: \.element.id
                    ) { index, pair in
                        HStack {
                            Text(medal(for: index + 1))
                                .font(.title3)
                                .frame(width: 28)

                            Text("\(pair.player1) + \(pair.player2)")

                            Spacer()

                            Text("\(pair.rounds)")
                                .fontWeight(.semibold)
                        }
                    }
                }
            }

            StatisticValueCard(title: "Værste makkerpar") {
                partnerPairList(
                    GameStatisticsEngine.worstPartnerPairs(in: games).prefix(3),
                    value: {
                        $0.averagePoints.formatted(.number.precision(.fractionLength(1)))
                    }
                )
            }
        }
    }

    private func partnerPairList(
        _ pairs: PrefixSequence<[PartnerPairStatistic]>,
        value: @escaping (PartnerPairStatistic) -> String
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(pairs.enumerated()), id: \.element.id) { index, pair in
                HStack {
                    Text(medal(for: index + 1))
                        .font(.title3)
                        .frame(width: 28)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(pair.player1) + \(pair.player2)")

                        Text("\(pair.rounds) runder")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text(value(pair))
                        .fontWeight(.semibold)
                }
            }
        }
    }
}
