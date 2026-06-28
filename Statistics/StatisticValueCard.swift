//
//  StatisticValueCard.swift
//  PiratWhist
//

import SwiftUI

struct StatisticValueCard<Content: View>: View {
    let title: String

    @ViewBuilder private let content: () -> Content

    init(
        title: String,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.content = content
    }

    var body: some View {
        StatisticsCard {
            Text(title)
                .font(.headline)

            content()
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        StatisticValueCard(title: "Antal spil") {
            Text("12")
                .font(.system(size: 40, weight: .bold, design: .rounded))
        }

        StatisticValueCard(title: "Vinder") {
            Label("Can", systemImage: "trophy.fill")
                .font(.title2.bold())
        }
    }
    .padding()
}
