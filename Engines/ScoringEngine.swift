import Foundation

struct RoundInput: Equatable {
    var declarer: Int?
    var partner: Int?
    var bid: Bid
    var declarerAlone: Bool
    var trumpDoubled: Bool
    var flipCount: Int
    var tricks: Int
}

extension RoundInput {
    static let `default` = RoundInput(
        declarer: 1,
        partner: 2,
        bid: .nine,
        declarerAlone: false,
        trumpDoubled: false,
        flipCount: 0,
        tricks: 9
    )
}
struct ScoreResult: Equatable {
    var points: [Int]
    var basePoints: Int
    var multiplier: Int
    var succeeded: Bool
}

enum ScoreCalculator {
    static func calculate(_ input: RoundInput) -> ScoreResult {
        let normalized = normalized(input)
        guard let declarer = normalized.declarer else {
            return ScoreResult(
                points: Array(repeating: 0, count: 5),
                basePoints: 0,
                multiplier: 1,
                succeeded: false
            )
        }
        
        let multiplier = multiplier(flipCount: normalized.flipCount, trumpDoubled: normalized.trumpDoubled)

        if let specialBase = normalized.bid.specialBase,
            let maximumAllowedTricks = normalized.bid.maximumAllowedTricks {
            let succeeded = normalized.tricks <= maximumAllowedTricks
            let base = (succeeded ? specialBase : -specialBase) * multiplier
            return ScoreResult(
                points: specialPoints(declarer: declarer, signedBase: base),
                basePoints: base,
                multiplier: multiplier,
                succeeded: succeeded
            )
        }

        guard let requiredTricks = normalized.bid.requiredTricks else {
            return ScoreResult(points: Array(repeating: 0, count: 5), basePoints: 0, multiplier: multiplier, succeeded: false)
        }

        let succeeded = normalized.tricks >= requiredTricks
        let base = normalBase(requiredTricks: requiredTricks, tricks: normalized.tricks) * multiplier

        return ScoreResult(
            points: normalPoints(input: normalized, signedBase: base),
            basePoints: base,
            multiplier: multiplier,
            succeeded: succeeded
        )
    }

    private static func normalized(_ input: RoundInput) -> RoundInput {
        var copy = input

        if let declarer = copy.declarer {
            copy.declarer = min(max(declarer, 1), 5)
        }

        if let partner = copy.partner {
            copy.partner = min(max(partner, 1), 5)
        }

        if copy.bid.hasPartner,
           let declarer = copy.declarer,
           let partner = copy.partner,
           partner == declarer {
            copy.partner = declarer == 5 ? 1 : declarer + 1
        }

        if !copy.bid.hasPartner {
            copy.declarerAlone = false
        }

        copy.flipCount = min(max(copy.flipCount, 0), 3)
        copy.tricks = min(max(copy.tricks, 0), 13)

        return copy
    }
    
    private static func multiplier(flipCount: Int, trumpDoubled: Bool) -> Int {
        let flipMultiplier = 1 << min(max(flipCount, 0), 3)
        return flipMultiplier * (trumpDoubled ? 2 : 1)
    }

    private static func normalBase(requiredTricks: Int, tricks: Int) -> Int {
        let bidWeight = requiredTricks - 6
        if tricks >= requiredTricks {
            if tricks < 13 {
                return (tricks - 6) * bidWeight
            }
            return (tricks - 6) * bidWeight * 2
        }
        return 2 * (tricks - requiredTricks) * bidWeight
    }

    private static func normalPoints(input: RoundInput, signedBase: Int) -> [Int] {
        guard let declarer = input.declarer else {
            return Array(repeating: 0, count: 5)
        }

        var points = Array(repeating: 0, count: 5)

        let declarerIndex = declarer - 1
        let partnerIndex = input.partner.map { $0 - 1 }

        let activePartnerIndex = input.declarerAlone ? nil : partnerIndex
        let excludedIndexes = Set([input.declarerAlone ? partnerIndex : nil].compactMap { $0 })

        let teamIndexes = Set([declarerIndex] + (activePartnerIndex.map { [$0] } ?? []))

        let opponents = (0..<5).filter {
            !teamIndexes.contains($0) &&
            !excludedIndexes.contains($0)
        }

        let partnerUnits = activePartnerIndex == nil ? 0 : 1
        let declarerUnits = opponents.count - partnerUnits

        points[declarerIndex] += signedBase * declarerUnits

        if let activePartnerIndex {
            points[activePartnerIndex] += signedBase * partnerUnits
        }

        for opponent in opponents {
            points[opponent] -= signedBase
        }
        return points
    }
    
    private static func specialPoints(declarer: Int, signedBase: Int) -> [Int] {
        var points = Array(repeating: 0, count: 5)
        let declarerIndex = declarer - 1
        for index in 0..<5 where index != declarerIndex {
            points[declarerIndex] += signedBase
            points[index] -= signedBase
        }
        return points
    }
}

