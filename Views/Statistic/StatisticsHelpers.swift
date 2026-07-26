import SwiftUI

func podiumIcon(for place: Int) -> String {
    switch place {
    case 1: "trophy.fill"
    case 2: "trophy.fill"
    case 3: "trophy.fill"
    default: "\(place).circle.fill"
    }
}

func leaderboardIcon(for place: Int) -> String {
    switch place {
    case 1: "trophy.fill"
    case 2: "trophy.fill"
    case 3: "trophy.fill"
    default: "\(place).circle.fill"
    }
}

func leaderboardColor(for index: Int) -> Color {
    switch index {
    case 0: return .yellow
    case 1: return Color(.systemGray2)
    case 2: return .brown
    default: return .secondary
    }
}

func podiumColor(for index: Int) -> Color {
    switch index {
    case 0: return .yellow
    case 1: return Color(.systemGray2)
    case 2: return .brown
    default: return .secondary
    }
}

