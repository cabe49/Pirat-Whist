import Foundation
import SwiftData

@Model
final class Game {
    @Attribute(.unique) var id: UUID

    var createdAt: Date
    var updatedAt: Date
    var startTime: Date
    var endTime: Date?

    var player1: Player?
    var player2: Player?
    var player3: Player?
    var player4: Player?
    var player5: Player?

    var host: Player?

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
        startTime: Date = .now,
        endTime: Date? = nil
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = createdAt
        self.startTime = startTime
        self.endTime = endTime

        self.player1 = nil
        self.player2 = nil
        self.player3 = nil
        self.player4 = nil
        self.player5 = nil
        self.host = nil

        self.result1 = 0
        self.result2 = 0
        self.result3 = 0
        self.result4 = 0
        self.result5 = 0
        self.rounds = []
    }
}

extension Game {
    var players: [Player?] {
        [player1, player2, player3, player4, player5]
    }

    var playerNames: [String] {
        players.enumerated().map { index, player in
            player?.displayName ?? String(localized: "Spiller \(index + 1)")
        }
    }

    var activePlayers: [Player] {
        players.compactMap { $0 }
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
        String(localized: "Spil \(createdAt.formatted(date: .abbreviated, time: .shortened))")
    }

    var listTitleDate: String {
        String(localized: "Spil \(createdAt.formatted(date: .abbreviated, time: .omitted))")
    }

    func name(for playerNumber: Int) -> String {
        guard (1...5).contains(playerNumber) else {
            return String(localized: "Ingen")
        }

        return playerNames[safe: playerNumber - 1]
            ?? String(localized: "Spiller \(playerNumber)")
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
