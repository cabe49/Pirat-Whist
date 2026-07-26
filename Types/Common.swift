import Foundation
import SwiftUI
import SwiftData

enum AlertType: Identifiable {
    case success(String)
    case error(String)

    var id: String {
        switch self {
        case .success(let message): return "success-\(message)"
        case .error(let message): return "error-\(message)"
        }
    }
}

struct ApplyToAllViews: ViewModifier {
    
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                        Button(action:{
                            dismiss()
                        }) {
                            ZStack {
                                Circle()
                                    .stroke(lineWidth: 2)
                                Image(systemName: "chevron.backward")
                            }
                            .frame(width:40, height:40)
                        }
                }
            }
    }
}
