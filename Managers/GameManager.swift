import Foundation
import SwiftData

enum GameManager {
    @discardableResult
    static func createGame(
        players: [Player],
        in modelContext: ModelContext
    ) -> Game {
        let game = Game()

        game.player1 = players[safe: 0]
        game.player2 = players[safe: 1]
        game.player3 = players[safe: 2]
        game.player4 = players[safe: 3]
        game.player5 = players[safe: 4]

        modelContext.insert(game)
        save(modelContext)

        return game
    }
    
    static func nextRoundNumber(for game: Game) -> Int {
        (game.rounds.map(\.roundNumber).max() ?? 0) + 1
    }

    static func recalculateTotals(for game: Game) {
        let totals = game.rounds.reduce(into: Array(repeating: 0, count: 5)) { partial, round in
            let points = round.points

            for index in 0..<min(5, points.count) {
                partial[index] += points[index]
            }
        }

        game.setTotals(totals)
    }
    
    static func createRound(
        in game: Game,
        declarer: Int,
        partner: Int,
        bid: Bid,
        declarerAlone: Bool,
        trumpDoubled: Bool,
        flipCount: Int,
        tricks: Int,
        points: [Int],
        modelContext: ModelContext
    ) -> Round {
        let isFirstRound = game.rounds.isEmpty
        let round = Round(
            roundNumber: nextRoundNumber(for: game),
            declarer: declarer,
            partner: partner,
            bid: bid,
            declarerAlone: declarerAlone && bid.hasPartner,
            trumpDoubled: trumpDoubled,
            flipCount: flipCount,
            tricks: tricks,
            points: points,
            game: game
        )

        if isFirstRound {
            game.startTime = round.createdAt
        }

        modelContext.insert(round)

        return round
    }

    
    static func delete(_ round: Round, from game: Game, in modelContext: ModelContext) {
        game.rounds.removeAll { $0.id == round.id }
        modelContext.delete(round)
        recalculateTotals(for: game)
        save(modelContext)
    }

    static func delete(_ game: Game, in modelContext: ModelContext) {
        modelContext.delete(game)
        save(modelContext)
    }

    static func save(_ modelContext: ModelContext) {
        do {
            try modelContext.save()
        } catch {
            assertionFailure(String(localized: "SwiftData save fejlede: \(error.localizedDescription)"))
        }
    }
}
