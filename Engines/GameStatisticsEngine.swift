import Foundation

struct PlayerScorePoint: Identifiable {
    let id = UUID()
    let index: Int
    let playerName: String
    let score: Int
}

struct PlayerStatistics {
    let name: String
    let totalPoints: Int
    let gamesPlayed: Int
    let roundsPlayed: Int
    let averageScore: Double
    let bestRound: Int
    let worstRound: Int
    let solWon: Int
    let solLost: Int
    let grandWon: Int
    let grandLost: Int
}

struct GameWinner {
    let name: String
    let score: Int
}

struct GamePlacement: Identifiable {
    let id = UUID()
    let place: Int
    let name: String
    let score: Int
}

struct PlayerWins: Identifiable {
    let id = UUID()
    let name: String
    let wins: Int
}

struct PlayerAveragePlacement: Identifiable {
    let id = UUID()
    let name: String
    let averagePlacement: Double
}

struct PlayerExactPredictions: Identifiable {
    let id = UUID()
    let name: String
    let exactPredictions: Int
}

struct PlayerDeclarerCount: Identifiable {
    let id = UUID()
    let name: String
    let count: Int
}

struct PlayerPartnerCount: Identifiable {
    let id = UUID()
    let name: String
    let count: Int
}

struct BestRoundScore: Identifiable {
    let id = UUID()
    let name: String
    let score: Int
    let roundNumber: Int
}

struct WorstRoundScore: Identifiable {
    let id = UUID()
    let name: String
    let score: Int
    let roundNumber: Int
}

struct PlayerAverageRoundScore: Identifiable {
    let id = UUID()
    let name: String
    let averageScore: Double
}

struct PlayerScoreVolatility: Identifiable {
    let id = UUID()
    let name: String
    let volatility: Int
}

struct PlayerScoreStability: Identifiable {
    let id = UUID()
    let name: String
    let volatility: Int
}

struct PartnerPairStatistic: Identifiable {
    let id = UUID()
    let player1: String
    let player2: String
    let rounds: Int
    let totalPoints: Int
    let averagePoints: Double
}

struct PartnerPairCount: Identifiable {
    let id = UUID()
    let player1: String
    let player2: String
    let rounds: Int
}

struct PlayerRecord: Identifiable {
    let id = UUID()
    let name: String
    let value: Int
    let subtitle: String
}

struct GameRecord: Identifiable {
    let id = UUID()
    let title: String
    let value: Int
    let subtitle: String
}

struct ScoreRecord {
    let name: String
    let score: Int
}

struct RoundRecord {
    let roundNumber: Int
    let title: String
    let value: Int
}

enum GameStatisticsEngine {
    
    static func scoreDevelopment(for game: Game) -> [PlayerScorePoint] {
        
        var totals = [0, 0, 0, 0, 0]
        var result: [PlayerScorePoint] = []
        
        // Start ved 0 point
        for player in 1...5 {
            result.append(
                PlayerScorePoint(
                    index: 0,
                    playerName: game.name(for: player),
                    score: 0
                )
            )
        }
        
        let rounds = game.rounds.sorted {
            $0.roundNumber < $1.roundNumber
        }
        
        for round in rounds {
            
            totals[0] += round.point1
            totals[1] += round.point2
            totals[2] += round.point3
            totals[3] += round.point4
            totals[4] += round.point5
            
            for player in 1...5 {
                result.append(
                    PlayerScorePoint(
                        index: round.roundNumber,
                        playerName: game.name(for: player),
                        score: totals[player - 1]
                    )
                )
            }
        }
        
        return result
    }
    
    static func scoreDevelopment(for games: [Game]) -> [PlayerScorePoint] {
        
        var totals = [0, 0, 0, 0, 0]
        var result: [PlayerScorePoint] = []
        
        // Start ved 0 point
        guard let firstGame = games.first else {
            return result
        }
        
        for player in 1...5 {
            result.append(
                PlayerScorePoint(
                    index: 0,
                    playerName: firstGame.name(for: player),
                    score: 0
                )
            )
        }
        
        let sortedGames = games.sorted {
            $0.createdAt < $1.createdAt
        }
        
        for (index, game) in sortedGames.enumerated() {
            
            totals[0] += game.result1
            totals[1] += game.result2
            totals[2] += game.result3
            totals[3] += game.result4
            totals[4] += game.result5
            
            for player in 1...5 {
                result.append(
                    PlayerScorePoint(
                        index: index + 1,
                        playerName: game.name(for: player),
                        score: totals[player - 1]
                    )
                )
            }
        }
        
        return result
    }
    
    static func calculatedTotals(for game: Game) -> [Int] {
        game.sortedRounds.reduce([0, 0, 0, 0, 0]) { currentTotals, round in
            zip(currentTotals, round.points).map(+)
        }
    }
    
    static func highestScore(in game: Game) -> Int {
        calculatedTotals(for: game).max() ?? 0
    }
    
    static func lowestScore(in game: Game) -> Int {
        calculatedTotals(for: game).min() ?? 0
    }
    
    static func averageScore(in game: Game) -> Double {
        let totals = calculatedTotals(for: game)
        
        guard !totals.isEmpty else { return 0 }
        
        return Double(totals.reduce(0, +)) / Double(totals.count)
    }
    
    static func averageAbsoluteScore(in game: Game) -> Double {
        let totals = calculatedTotals(for: game)
        
        guard !totals.isEmpty else { return 0 }
        
        let absoluteTotal = totals.map { abs($0) }.reduce(0, +)
        return Double(absoluteTotal) / Double(totals.count)
    }
    
    static func winner(in game: Game) -> GameWinner? {
        let totals = calculatedTotals(for: game)
        
        guard
            let highestScore = totals.max(),
            let winnerIndex = totals.firstIndex(of: highestScore),
            game.playerNames.indices.contains(winnerIndex)
        else {
            return nil
        }
        
        return GameWinner(
            name: game.playerNames[winnerIndex],
            score: highestScore
        )
    }
    static func rankings(in game: Game) -> [GamePlacement] {
        zip(game.playerNames, calculatedTotals(for: game))
            .sorted { $0.1 > $1.1 }
            .enumerated()
            .map { index, element in
                GamePlacement(
                    place: index + 1,
                    name: element.0,
                    score: element.1
                )
            }
    }
    static func winningMargin(in game: Game) -> Int {
        let rankings = rankings(in: game)
        
        guard rankings.count >= 2 else {
            return 0
        }
        
        return rankings[0].score - rankings[1].score
    }
    
    static func playerWins(in games: [Game]) -> [PlayerWins] {
        var wins: [String: Int] = [:]
        
        for game in games {
            guard let winner = rankings(in: game).first else {
                continue
            }
            
            wins[winner.name, default: 0] += 1
        }
        
        return wins
            .map { PlayerWins(name: $0.key, wins: $0.value) }
            .sorted { lhs, rhs in
                if lhs.wins == rhs.wins {
                    return lhs.name < rhs.name
                }
                return lhs.wins > rhs.wins
            }
    }
    
    static func averagePlacements(in games: [Game]) -> [PlayerAveragePlacement] {
        var placements: [String: [Int]] = [:]
        
        for game in games {
            let rankings = rankings(in: game)
            
            for player in rankings {
                placements[player.name, default: []].append(player.place)
            }
        }
        
        return placements
            .map { name, places in
                let average = Double(places.reduce(0, +)) / Double(places.count)
                
                return PlayerAveragePlacement(
                    name: name,
                    averagePlacement: average
                )
            }
            .sorted { lhs, rhs in
                if lhs.averagePlacement == rhs.averagePlacement {
                    return lhs.name < rhs.name
                }
                
                return lhs.averagePlacement < rhs.averagePlacement
            }
    }
    
    static func declarerCounts(in games: [Game]) -> [PlayerDeclarerCount] {
        var counts: [String: Int] = [:]
        
        for game in games {
            for round in game.sortedRounds {
                guard game.playerNames.indices.contains(round.declarer) else {
                    continue
                }
                
                let name = game.playerNames[round.declarer]
                counts[name, default: 0] += 1
            }
        }
        
        return counts
            .map {
                PlayerDeclarerCount(
                    name: $0.key,
                    count: $0.value
                )
            }
            .sorted {
                if $0.count == $1.count {
                    return $0.name < $1.name
                }
                
                return $0.count > $1.count
            }
        
    }
    
    static func partnerCounts(in games: [Game]) -> [PlayerPartnerCount] {
        var counts: [String: Int] = [:]
        
        for game in games {
            for round in game.sortedRounds {
                guard game.playerNames.indices.contains(round.partner) else {
                    continue
                }
                
                let name = game.playerNames[round.partner]
                counts[name, default: 0] += 1
            }
        }
        
        return counts
            .map {
                PlayerPartnerCount(
                    name: $0.key,
                    count: $0.value
                )
            }
            .sorted {
                if $0.count == $1.count {
                    return $0.name < $1.name
                }
                
                return $0.count > $1.count
            }
    }
    
    static func bestRoundScores(in games: [Game]) -> [BestRoundScore] {
        var scores: [BestRoundScore] = []
        
        for game in games {
            for round in game.sortedRounds {
                for (index, score) in round.points.enumerated() {
                    guard game.playerNames.indices.contains(index) else {
                        continue
                    }
                    
                    scores.append(
                        BestRoundScore(
                            name: game.playerNames[index],
                            score: score,
                            roundNumber: round.roundNumber
                        )
                    )
                }
            }
        }
        
        return scores.sorted {
            if $0.score == $1.score {
                return $0.name < $1.name
            }
            
            return $0.score > $1.score
        }
    }
    
    static func worstRoundScores(in games: [Game]) -> [WorstRoundScore] {
        var scores: [WorstRoundScore] = []
        
        for game in games {
            for round in game.sortedRounds {
                for (index, score) in round.points.enumerated() {
                    guard game.playerNames.indices.contains(index) else {
                        continue
                    }
                    
                    scores.append(
                        WorstRoundScore(
                            name: game.playerNames[index],
                            score: score,
                            roundNumber: round.roundNumber
                        )
                    )
                }
            }
        }
        
        return scores.sorted {
            if $0.score == $1.score {
                return $0.name < $1.name
            }
            
            return $0.score < $1.score
        }
    }
    
    static func averageRoundScores(in games: [Game]) -> [PlayerAverageRoundScore] {
        var scores: [String: [Int]] = [:]
        
        for game in games {
            for round in game.sortedRounds {
                for (index, score) in round.points.enumerated() {
                    guard game.playerNames.indices.contains(index) else {
                        continue
                    }
                    
                    let name = game.playerNames[index]
                    scores[name, default: []].append(score)
                }
            }
        }
        
        return scores
            .map { name, playerScores in
                let average = Double(playerScores.reduce(0, +)) / Double(playerScores.count)
                
                return PlayerAverageRoundScore(
                    name: name,
                    averageScore: average
                )
            }
            .sorted {
                if $0.averageScore == $1.averageScore {
                    return $0.name < $1.name
                }
                
                return $0.averageScore > $1.averageScore
            }
    }
    
    static func scoreVolatility(in games: [Game]) -> [PlayerScoreVolatility] {
        var scores: [String: [Int]] = [:]
        
        for game in games {
            for round in game.sortedRounds {
                for (index, score) in round.points.enumerated() {
                    guard game.playerNames.indices.contains(index) else {
                        continue
                    }
                    
                    let name = game.playerNames[index]
                    scores[name, default: []].append(score)
                }
            }
        }
        
        return scores
            .compactMap { name, playerScores in
                guard
                    let minScore = playerScores.min(),
                    let maxScore = playerScores.max()
                else {
                    return nil
                }
                
                return PlayerScoreVolatility(
                    name: name,
                    volatility: maxScore - minScore
                )
            }
            .sorted {
                if $0.volatility == $1.volatility {
                    return $0.name < $1.name
                }
                
                return $0.volatility > $1.volatility
            }
    }

    static func scoreStability(in games: [Game]) -> [PlayerScoreStability] {
        scoreVolatility(in: games)
            .map {
                PlayerScoreStability(
                    name: $0.name,
                    volatility: $0.volatility
                )
            }
            .sorted {
                if $0.volatility == $1.volatility {
                    return $0.name < $1.name
                }
                
                return $0.volatility < $1.volatility
            }
    }
    static func bestPartnerPairs(in games: [Game]) -> [PartnerPairStatistic] {
            struct PairKey: Hashable {
                let first: String
                let second: String
            }

            var pointsByPair: [PairKey: [Int]] = [:]

            for game in games {
                for round in game.sortedRounds {
                    guard
                        game.playerNames.indices.contains(round.declarer),
                        game.playerNames.indices.contains(round.partner),
                        round.points.indices.contains(round.declarer),
                        round.points.indices.contains(round.partner)
                    else {
                        continue
                    }

                    let declarerName = game.playerNames[round.declarer]
                    let partnerName = game.playerNames[round.partner]

                    let orderedNames = [declarerName, partnerName].sorted()
                    let key = PairKey(
                        first: orderedNames[0],
                        second: orderedNames[1]
                    )

                    let pairPoints =
                        round.points[round.declarer] +
                        round.points[round.partner]

                    pointsByPair[key, default: []].append(pairPoints)
                }
            }

            return pointsByPair
                .map { key, scores in
                    let totalPoints = scores.reduce(0, +)
                    let averagePoints = Double(totalPoints) / Double(scores.count)

                    return PartnerPairStatistic(
                        player1: key.first,
                        player2: key.second,
                        rounds: scores.count,
                        totalPoints: totalPoints,
                        averagePoints: averagePoints
                    )
                }
                .sorted {
                    if $0.averagePoints == $1.averagePoints {
                        return $0.rounds > $1.rounds
                    }

                    return $0.averagePoints > $1.averagePoints
                }
    }
    
    static func mostPlayedPartnerPairs(in games: [Game]) -> [PartnerPairCount] {
        struct PairKey: Hashable {
            let first: String
            let second: String
        }
        
        var counts: [PairKey: Int] = [:]
        
        for game in games {
            for round in game.sortedRounds {
                guard
                    game.playerNames.indices.contains(round.declarer),
                    game.playerNames.indices.contains(round.partner)
                else {
                    continue
                }
                
                let names = [
                    game.playerNames[round.declarer],
                    game.playerNames[round.partner]
                ].sorted()
                
                let key = PairKey(first: names[0], second: names[1])
                counts[key, default: 0] += 1
            }
        }
        
        return counts
            .map {
                PartnerPairCount(
                    player1: $0.key.first,
                    player2: $0.key.second,
                    rounds: $0.value
                )
            }
            .sorted {
                if $0.rounds == $1.rounds {
                    return "\($0.player1)\($0.player2)" < "\($1.player1)\($1.player2)"
                }
                
                return $0.rounds > $1.rounds
            }
    }
    
    static func worstPartnerPairs(in games: [Game]) -> [PartnerPairStatistic] {
        bestPartnerPairs(in: games)
            .sorted {
                if $0.averagePoints == $1.averagePoints {
                    return $0.rounds > $1.rounds
                }
                
                return $0.averagePoints < $1.averagePoints
            }
        
    }
    
    static func highestFinalScore(in games: [Game]) -> PlayerRecord? {
        games
            .flatMap { game in
                zip(game.playerNames, calculatedTotals(for: game)).map { name, score in
                    PlayerRecord(
                        name: name,
                        value: score,
                        subtitle: "Slutscore"
                    )
                }
            }
            .max { $0.value < $1.value }
    }

    static func lowestFinalScore(in games: [Game]) -> PlayerRecord? {
        games
            .flatMap { game in
                zip(game.playerNames, calculatedTotals(for: game)).map { name, score in
                    PlayerRecord(
                        name: name,
                        value: score,
                        subtitle: "Slutscore"
                    )
                }
            }
            .min { $0.value < $1.value }
    }

    static func biggestWinningMargin(in games: [Game]) -> PlayerRecord? {
        games
            .map { game in
                PlayerRecord(
                    name: GameStatisticsEngine.rankings(in: game).first?.name ?? "Ukendt",
                    value: GameStatisticsEngine.winningMargin(in: game),
                    subtitle: "point mellem 1. og 2. plads"
                )
            }
            .max { $0.value < $1.value }
    }
    
    static func closestWin(in games: [Game]) -> PlayerRecord? {
        games
            .map { game in
                PlayerRecord(
                    name: GameStatisticsEngine.rankings(in: game).first?.name ?? "Ukendt",
                    value: GameStatisticsEngine.winningMargin(in: game),
                    subtitle: "mindste margin mellem 1. og 2. plads"
                )
            }
            .filter { $0.value > 0 }
            .min { $0.value < $1.value }
    }
    static func mostRounds(in games: [Game]) -> GameRecord? {
        guard
            let game = games.max(by: {
                $0.sortedRounds.count < $1.sortedRounds.count
            })
        else {
            return nil
        }

        let winner = rankings(in: game).first?.name ?? "Ukendt"

        return GameRecord(
            title: winner,
            value: game.sortedRounds.count,
            subtitle: "Vinder: \(winner)"
        )
    }
    
    static func fewestRounds(in games: [Game]) -> GameRecord? {
        guard
            let game = games.min(by: {
                $0.sortedRounds.count < $1.sortedRounds.count
            })
        else {
            return nil
        }

        let winner = rankings(in: game).first?.name ?? "Ukendt"

        return GameRecord(
            title: winner,
            value: game.sortedRounds.count,
            subtitle: "Vinder: \(winner)"
        )
    }
}

extension GameStatisticsEngine {
    
    static func scoreRecords(in game: Game) -> [ScoreRecord] {
        [
            ScoreRecord(name: game.name(for: 1), score: game.result1),
            ScoreRecord(name: game.name(for: 2), score: game.result2),
            ScoreRecord(name: game.name(for: 3), score: game.result3),
            ScoreRecord(name: game.name(for: 4), score: game.result4),
            ScoreRecord(name: game.name(for: 5), score: game.result5)
        ]
    }

    static func highestScoreRecord(in game: Game) -> ScoreRecord? {
        scoreRecords(in: game)
            .max(by: { $0.score < $1.score })
    }

    static func lowestScoreRecord(in game: Game) -> ScoreRecord? {
        scoreRecords(in: game)
            .min(by: { $0.score < $1.score })
    }

    static func largestWinningMargin(in game: Game) -> Int {
        let scores = scoreRecords(in: game)
            .map(\.score)
            .sorted(by: >)

        guard scores.count >= 2 else { return 0 }

        return scores[0] - scores[1]
    }

    static func largestWinningMarginRecord(in game: Game) -> ScoreRecord? {
        guard let winner = highestScoreRecord(in: game) else {
            return nil
        }

        return ScoreRecord(
            name: winner.name,
            score: largestWinningMargin(in: game)
        )
    }
}

extension GameStatisticsEngine {

    static func bestRoundRecord(in game: Game) -> RoundRecord? {
        game.rounds
            .map { round in
                RoundRecord(
                    roundNumber: round.roundNumber,
                    title: String(localized: "Runde \(round.roundNumber)"),
                    value: round.points.max() ?? 0
                )
            }
            .max(by: { $0.value < $1.value })
    }

    static func worstRoundRecord(in game: Game) -> RoundRecord? {
        game.rounds
            .map { round in
                RoundRecord(
                    roundNumber: round.roundNumber,
                    title: String(localized: "Runde \(round.roundNumber)"),
                    value: round.points.min() ?? 0
                )
            }
            .min(by: { $0.value < $1.value })
    }
}
