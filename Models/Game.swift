
import Foundation
import SwiftData

@Model
final class Game {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var updatedAt: Date

    var player1Name: String
    var player2Name: String
    var player3Name: String
    var player4Name: String
    var player5Name: String

    var result1: Int
    var result2: Int
    var result3: Int
    var result4: Int
    var result5: Int

    @Relationship(deleteRule: .cascade, inverse: \Round.game)
    var rounds: [Round]

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        playerNames: [String] = Game.defaultPlayerNames
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = createdAt
        self.player1Name = playerNames[safe: 0] ?? "Spiller 1"
        self.player2Name = playerNames[safe: 1] ?? "Spiller 2"
        self.player3Name = playerNames[safe: 2] ?? "Spiller 3"
        self.player4Name = playerNames[safe: 3] ?? "Spiller 4"
        self.player5Name = playerNames[safe: 4] ?? "Spiller 5"
        self.result1 = 0
        self.result2 = 0
        self.result3 = 0
        self.result4 = 0
        self.result5 = 0
        self.rounds = []
    }
}

extension Game {
    static let defaultPlayerNames = ["Spiller 1", "Spiller 2", "Spiller 3", "Spiller 4", "Spiller 5"]

    var playerNames: [String] {
        [player1Name, player2Name, player3Name, player4Name, player5Name]
    }

    var totals: [Int] {
        [result1, result2, result3, result4, result5]
    }

    var sortedRounds: [Round] {
        rounds.sorted { lhs, rhs in
            if lhs.roundNumber == rhs.roundNumber {
                return lhs.createdAt < rhs.createdAt
            }
            return lhs.roundNumber < rhs.roundNumber
        }
    }

    var listTitle: String {
        "Spil \(createdAt.formatted(date: .abbreviated, time: .shortened))"
    }

    func name(for playerNumber: Int) -> String {
        playerNames[safe: playerNumber - 1] ?? "Spiller \(playerNumber)"
    }

    func setTotals(_ totals: [Int]) {
        result1 = totals[safe: 0] ?? 0
        result2 = totals[safe: 1] ?? 0
        result3 = totals[safe: 2] ?? 0
        result4 = totals[safe: 3] ?? 0
        result5 = totals[safe: 4] ?? 0
        updatedAt = .now
    }
}
