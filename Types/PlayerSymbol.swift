enum PlayerSymbol: String, CaseIterable {
    case spade
    case heart
    case diamond
    case club
    case joker

    var displayValue: String {
        switch self {
        case .spade: "♠"
        case .heart: "♥"
        case .diamond: "♦"
        case .club: "♣"
        case .joker: "J"
        }
    }

    var name: String {
        switch self {
        case .spade: String(localized: "Spar")
        case .heart: String(localized: "Hjerter")
        case .diamond: String(localized: "Ruder")
        case .club: String(localized: "Klør")
        case .joker: String(localized: "Joker")
        }
    }
}
