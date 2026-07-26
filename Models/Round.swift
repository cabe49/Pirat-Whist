import Foundation
import SwiftData

@Model
final class Round {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var updatedAt: Date
    var roundNumber: Int

    var declarer: Int
    var partner: Int
    var bidRawValue: Int
    var declarerAlone: Bool
    var trumpDoubled: Bool
    var flipCount: Int
    var tricks: Int

    var point1: Int
    var point2: Int
    var point3: Int
    var point4: Int
    var point5: Int

    var game: Game?

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        roundNumber: Int,
        declarer: Int,
        partner: Int,
        bid: Bid,
        declarerAlone: Bool,
        trumpDoubled: Bool,
        flipCount: Int,
        tricks: Int,
        points: [Int],
        game: Game
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = createdAt
        self.roundNumber = roundNumber
        self.declarer = declarer
        self.partner = partner
        self.bidRawValue = bid.rawValue
        self.declarerAlone = declarerAlone
        self.trumpDoubled = trumpDoubled
        self.flipCount = flipCount
        self.tricks = tricks
        self.point1 = points[safe: 0] ?? 0
        self.point2 = points[safe: 1] ?? 0
        self.point3 = points[safe: 2] ?? 0
        self.point4 = points[safe: 3] ?? 0
        self.point5 = points[safe: 4] ?? 0
        self.game = game
    }
}

extension Round {
    var bid: Bid {
        get { Bid(rawValue: bidRawValue) ?? .seven }
        set { bidRawValue = newValue.rawValue }
    }

    var points: [Int] {
        [point1, point2, point3, point4, point5]
    }

    func setPoints(_ points: [Int]) {
        point1 = points[safe: 0] ?? 0
        point2 = points[safe: 1] ?? 0
        point3 = points[safe: 2] ?? 0
        point4 = points[safe: 3] ?? 0
        point5 = points[safe: 4] ?? 0
        updatedAt = .now
    }
}
