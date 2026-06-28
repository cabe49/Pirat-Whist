import SwiftUI
import SwiftData

struct EmptyContentMessage: View {
    var title: String
    var systemImage: String

    var body: some View {
        ContentUnavailableView(title, systemImage: systemImage)
    }
}
