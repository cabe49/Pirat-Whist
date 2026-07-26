import SwiftUI

enum FontProvider {
    static func scoreFont(for value: Int) -> Font {
        switch value {
        case 0:
            return .title2.bold()
        case 1:
            return .title3.bold()
        case 2:
            return .headline.bold()
        default:
            return .subheadline.bold()
        }
    }
}
