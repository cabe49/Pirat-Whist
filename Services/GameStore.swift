import Foundation
import SwiftData

enum GameStore {
    @discardableResult
    static func createGame(
        playerNames: [String],
        in modelContext: ModelContext
    ) -> Game {

        let game = Game(playerNames: playerNames)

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
            for index in 0..<5 {
                partial[index] += points[safe: index] ?? 0
            }
        }
        game.setTotals(totals)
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
            assertionFailure("SwiftData save failed: \(error.localizedDescription)")
        }
    }
}
