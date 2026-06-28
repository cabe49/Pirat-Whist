protocol PlayerNameProviding {
    var name: String { get }
}

extension PlayerWins: PlayerNameProviding {}
extension PlayerAveragePlacement: PlayerNameProviding {}
extension PlayerDeclarerCount: PlayerNameProviding {}
extension PlayerPartnerCount: PlayerNameProviding {}
