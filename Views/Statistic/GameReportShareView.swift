import SwiftUI

struct GameReportShareView: View {
    let game: Game

    private var rankings: [GamePlacement] {
        GameStatisticsEngine.rankings(in: game)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            header
            Divider()
            winnerSection
            podiumSection
            Divider()
            keyStatsSection
            Spacer()
            footer
        }
        .padding(32)
        .frame(width: 1080, height: 1350)
        .background(.background)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("🏴‍☠️ Pirat Whist")
                .font(.system(size: 54, weight: .bold, design: .rounded))

            Text("Kamprapport")
                .font(.system(size: 34, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)
        }
    }

    private var winnerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Vinder")
                .font(.system(size: 28, weight: .semibold))

            if let winner = rankings.first {
                Text("👑 \(winner.name)")
                    .font(.system(size: 64, weight: .bold, design: .rounded))

                Text("\(winner.score) point")
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var podiumSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Podie")
                .font(.system(size: 28, weight: .semibold))

            ForEach(Array(rankings.prefix(3).enumerated()), id: \.element.id) { index, player in
                HStack {
                    Text(medal(for: index + 1))
                        .font(.system(size: 38))
                        .frame(width: 64, alignment: .leading)

                    Text(player.name)
                        .font(.system(size: 34, weight: .semibold))

                    Spacer()

                    Text("\(player.score)")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                }
            }
        }
    }

    private var keyStatsSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Kampens nøgletal")
                .font(.system(size: 28, weight: .semibold))

            statRow(
                title: "Sejrsmargin",
                value: "\(GameStatisticsEngine.winningMargin(in: game)) point"
            )

            if let bestRound = GameStatisticsEngine.bestRoundScores(in: [game]).first {
                statRow(
                    title: "Bedste runde",
                    value: "\(bestRound.name), \(bestRound.score) point"
                )
            }

            if let worstRound = GameStatisticsEngine.worstRoundScores(in: [game]).first {
                statRow(
                    title: "Værste runde",
                    value: "\(worstRound.name), \(worstRound.score) point"
                )
            }

            statRow(
                title: "Antal runder",
                value: "\(game.sortedRounds.count)"
            )
        }
    }

    private func statRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 30, weight: .medium))

            Spacer()

            Text(value)
                .font(.system(size: 30, weight: .bold, design: .rounded))
        }
    }

    private var footer: some View {
        Text(game.createdAt.formatted(date: .long, time: .omitted))
            .font(.system(size: 24, weight: .medium))
            .foregroundStyle(.secondary)
    }
}
