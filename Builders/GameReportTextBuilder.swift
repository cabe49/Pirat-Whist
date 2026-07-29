import Foundation

enum GameReportTextBuilder {
    static func text(for game: Game, players: [Player] = []) -> String {
        let rankings = GameStatisticsEngine.rankings(in: game)
        
        var lines: [String] = []
        
        lines.append(String(localized: "Pirat Whist – Kamprapport"))
        lines.append("")
        lines.append(String(localized: "Spillet den \(game.createdAt.formatted(date: .long, time: .omitted))"))
        lines.append("")

        if let duration = durationText(for: game) {
            lines.append(String(localized: "Varighed: \(duration)"))
        }
        
        if let winner = rankings.first {
            lines.append("")
            lines.append(String(localized: "Vinder \(winner.name) – \(winner.score) point"))
            lines.append("")
        }
        
        lines.append("")
        lines.append(String(localized: "Resultat"))

        for (index, player) in rankings.enumerated() {
            lines.append("\(index + 1). \(player.name): \(player.score)")
        }
        
        lines.append("")
        lines.append(String(localized: "Sejrsmargin: \(GameStatisticsEngine.winningMargin(in: game)) point"))
        
        if let bestRound = GameStatisticsEngine.bestRoundScores(in: [game]).first {
            lines.append(
                String(localized: "Bedste runde: \(bestRound.name), \(bestRound.score) point i runde \(bestRound.roundNumber)")
            )
        }
        
        if let worstRound = GameStatisticsEngine.worstRoundScores(in: [game]).first {
            lines.append(
                String(localized: "Værste runde: \(worstRound.name), \(worstRound.score) point i runde \(worstRound.roundNumber)")
            )
        }
        
        lines.append(String(localized: "Næste spil:"))
        lines.append(String(localized: "Dato og tidspunkt i denne kalenderinvitation."))
        
        return lines.joined(separator: "\n")
    }
    
    private static func participantLines(
        for game: Game,
        players: [Player]
    ) -> [String] {
        game.playerNames.compactMap { name in
            guard let player = PlayerManager.player(named: name, in: players) else {
                return nil
            }
            let symbol = player.playerSymbol.displayValue
            if let email = player.emailAddress {
                return "\(player.displayName) <\(email)>"
            } else {
                return "\(symbol) \(player.displayName)"
            }
        }
    }
    
    private static func durationText(for game: Game) -> String? {
        guard let endTime = game.endTime else { return nil }

        let components = Calendar.current.dateComponents(
            [.hour, .minute],
            from: game.startTime,
            to: endTime
        )

        let hours = components.hour ?? 0
        let minutes = components.minute ?? 0

        if hours > 0 {
            return "\(hours) timer \(minutes) minutter"
        }

        return "\(minutes) minutter"
    }
}
