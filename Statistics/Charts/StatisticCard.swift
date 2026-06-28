//
//  StatisticsCard.swift
//  PiratWhist
//

import SwiftUI

struct StatisticsCard<Content: View>: View {
    @ViewBuilder private let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(.separator.opacity(0.3), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    VStack(spacing: 20) {
        StatisticsCard {
            Text("Pointudvikling")
                .font(.headline)

            Rectangle()
                .fill(.blue.opacity(0.2))
                .frame(height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }

        StatisticsCard {
            Text("Gennemsnitlig score")
                .font(.headline)

            Text("128")
                .font(.system(size: 42, weight: .bold))
        }
    }
    .padding()
}
