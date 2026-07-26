import SwiftUI

enum ScoreColor {
    static func color(for value: Int, zero: Color = .secondary) -> Color {
        if value > 0 { return .green }
        if value < 0 { return .red }
        return zero
    }
}

func trophyColor(for index: Int) -> Color {
    switch index {
    case 0: return .yellow
    case 1: return .gray
    default: return .brown
    }
}

import SwiftUI

enum PlayerColor: Int, CaseIterable, Identifiable {
    case red
    case orange
    case yellow
    case green
    case mint
    case teal
    case blue
    case indigo
    case purple
    case pink
    case brown
    case gray

    var id: Int { rawValue }

    var color: Color {
        switch self {
        case .red:     .red
        case .orange:  .orange
        case .yellow:  .yellow
        case .green:   .green
        case .mint:    .mint
        case .teal:    .teal
        case .blue:    .blue
        case .indigo:  .indigo
        case .purple:  .purple
        case .pink:    .pink
        case .brown:   .brown
        case .gray:    .gray
        }
    }

    var name: String {
        switch self {
        case .red:     "Rød"
        case .orange:  "Orange"
        case .yellow:  "Gul"
        case .green:   "Grøn"
        case .mint:    "Mint"
        case .teal:    "Teal"
        case .blue:    "Blå"
        case .indigo:  "Indigo"
        case .purple:  "Lilla"
        case .pink:    "Pink"
        case .brown:   "Brun"
        case .gray:    "Grå"
        }
    }
}
