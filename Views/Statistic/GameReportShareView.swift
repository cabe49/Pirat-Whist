import SwiftUI

import SwiftUI

struct GameReportShareView: View {
    @ObservedObject private var settings = AppSettings.shared
    let game: Game
    
    private var rankings: [GamePlacement] {
        GameStatisticsEngine.rankings(in: game)
    }
    
    private var winner: GamePlacement? {
        rankings.first
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 34) {
            reportHeader
            if let winner {
                winnerHero(winner)
            }
            keyStatsCard
            Spacer()
            reportFooter
        }
        .padding(56)
        .frame(width: 1080, height: 1350)
        .background(
            LinearGradient(
                colors: [
                    Color(.systemBackground),
                    Color(.systemGray6)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}

private extension GameReportShareView {
    var reportHeader: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Kamprapport")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(.secondary)

                Text(game.startTime.formatted(date: .abbreviated, time: .shortened))
                    .font(.system(size: 26, weight: .medium))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            HStack(spacing: 14) {
                Image(systemName: "flag.checkered")
                    .font(.system(size: 42, weight: .bold))
                    .foregroundStyle(.green)

                Text("PiratWhist")
                    .font(.system(size: 44, weight: .black))
            }
        }
    }
}

private extension GameReportShareView {
    func winnerHero(_ winner: GamePlacement) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Vinder")
                .font(.system(size: 30, weight: .bold))

            HStack {
                VStack(alignment: .leading, spacing: 10) {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.yellow)

                    Text(winner.name)
                        .font(.system(size: 56, weight: .black))

                    Text("\(winner.score) point")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
        }
        .reportCard()
    }
}

private extension GameReportShareView {
    var podiumCard: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("Podie")
                .font(.system(size: 40, weight: .bold))

            ForEach(Array(rankings.prefix(settings.statisticsTopCount).enumerated()), id: \.offset) { index, placement in
                HStack(spacing: 18) {
                    Image(systemName: podiumIcon(for: index + 1))
                        .font(FontProvider.scoreFont(for: index))
                        .foregroundStyle(podiumColor(for: index))
                        .frame(width: 32)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(placement.name)
                            .font(.system(size: 30, weight: .bold))

                        Text(index == 0 ? "Vinder" : "\(index + 1). plads")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text("\(placement.score)")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundStyle(.black)
                }
            }
        }
        .reportCard()
    }
}

private extension GameReportShareView {
    var keyStatsCard: some View {
        VStack(alignment: .leading, spacing: 26) {
            Text("Kampens nøgletal")
                .font(.system(size: 30, weight: .bold))

            HStack(spacing: 18) {
                ReportMiniCard(
                    title: "Sejrsmargin",
                    value: "\(GameStatisticsEngine.largestWinningMargin(in: game))",
                    subtitle: "point",
                    systemImage: "flag.checkered",
                    tint: .green
                )

                if let best = GameStatisticsEngine.bestRoundRecord(in: game) {
                    ReportMiniCard(
                        title: "Bedste runde",
                        value: "+\(best.value)",
                        subtitle: best.title,
                        systemImage: "star.fill",
                        tint: .green
                    )
                }

                if let worst = GameStatisticsEngine.worstRoundRecord(in: game) {
                    ReportMiniCard(
                        title: "Værste runde",
                        value: "\(worst.value)",
                        subtitle: worst.title,
                        systemImage: "exclamationmark.triangle.fill",
                        tint: .red
                    )
                }
            }

            HStack {
                Text("Antal runder")
                    .font(.system(size: 26, weight: .semibold))

                Spacer()

                Text("\(game.rounds.count)")
                    .font(.system(size: 34, weight: .black, design: .rounded))
            }
        }
        .reportCard()
    }
}

private extension GameReportShareView {
    var reportFooter: some View {
        HStack {
            Text(game.startTime.formatted(date: .long, time: .omitted))
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(.secondary)

            Spacer()

            Text("PiratWhist")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.secondary)
        }
    }
}

private struct ReportMiniCard: View {
    let title: String
    let value: String
    let subtitle: String
    let systemImage: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(tint)

            Text(title)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.secondary)

            Text(value)
                .font(.system(size: 38, weight: .black, design: .rounded))

            Text(subtitle)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(.background)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(Color(.systemGray5), lineWidth: 1)
        )
    }
}

private extension View {
    func reportCard() -> some View {
        self
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .fill(.background)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .stroke(Color(.systemGray5), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.06), radius: 18, y: 6)
    }
}

#Preview("Kamprapport") {
    GameReportShareView(game: PreviewData.game1)
        .modelContainer(PreviewData.container)
        .scaleEffect(0.35)
        .frame(width: 1080 * 0.35, height: 1350 * 0.35)
        .background(Color(.systemGray6))
}
