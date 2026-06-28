protocol RoundScoreProviding {
    var name: String { get }
    var score: Int { get }
    var roundNumber: Int { get }
}

protocol PlayerVolatilityProviding {
    var name: String { get }
    var volatility: Int { get }
}

extension BestRoundScore: RoundScoreProviding {}
extension WorstRoundScore: RoundScoreProviding {}

extension PlayerScoreVolatility: PlayerVolatilityProviding {}
extension PlayerScoreStability: PlayerVolatilityProviding {}
