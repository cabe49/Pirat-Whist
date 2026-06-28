import Foundation

enum GameReportTextBuilder {
    static func text(for game: Game) -> String {
        let rankings = GameStatisticsEngine.rankings(in: game)

        var lines: [String] = []

        lines.append("🏴‍☠️ Pirat Whist – Kamprapport")
        lines.append("")
        lines.append("Dato: \(game.createdAt.formatted(date: .long, time: .omitted))")
        lines.append("")

        if let winner = rankings.first {
            lines.append("🏆 Vinder")
            lines.append("\(winner.name) – \(winner.score) point")
            lines.append("")
        }

        lines.append("Podie")

        for (index, player) in rankings.prefix(3).enumerated() {
            lines.append("\(medal(for: index + 1)) \(player.name) – \(player.score)")
        }

        lines.append("")
        lines.append("Sejrsmargin: \(GameStatisticsEngine.winningMargin(in: game)) point")

        if let bestRound = GameStatisticsEngine.bestRoundScores(in: [game]).first {
            lines.append(
                "Bedste runde: \(bestRound.name), \(bestRound.score) point i runde \(bestRound.roundNumber)"
            )
        }

        if let worstRound = GameStatisticsEngine.worstRoundScores(in: [game]).first {
            lines.append(
                "Værste runde: \(worstRound.name), \(worstRound.score) point i runde \(worstRound.roundNumber)"
            )
        }

        lines.append("")
        lines.append("Næste spil:")
        lines.append("Dato og tidspunkt aftales i denne kalenderinvitation.")

        return lines.joined(separator: "\n")
    }
}
