import SwiftUI

enum ScoreColor {
    static func color(for value: Int, zero: Color = .secondary) -> Color {
        if value > 0 { return .green }
        if value < 0 { return .red }
        return zero
    }
}
