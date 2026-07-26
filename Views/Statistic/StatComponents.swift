import SwiftUI

struct StatMiniCard: View {
    let title: String
    let value: String
    var subtitle: String? = nil
    let systemImage: String
    var tint: Color = .green

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tint)

            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            if let subtitle {
                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .statCardStyle()
    }
}

struct StatHeroCard: View {
    let title: String
    let name: String
    let value: String
    let systemImage: String
    var tint: Color = .green

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.largeTitle)
                .foregroundStyle(tint)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text(name)
                    .font(.title2.weight(.bold))

                Text(value)
                    .font(.headline)
                    .foregroundStyle(tint)
            }

            Spacer()
        }
        .statCardStyle()
    }
}

struct RankingCard: View {
    let title: String
    let rows: [RankingRow]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)

            ForEach(rows) { row in
                HStack {
                    Text("#\(row.rank)")
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .frame(width: 36, alignment: .leading)

                    Text(row.name)
                        .font(.subheadline.weight(.semibold))

                    Spacer()

                    Text(row.value)
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
        }
        .statCardStyle()
    }
}

struct RankingRow: Identifiable {
    let id = UUID()
    let rank: Int
    let name: String
    let value: String
}

struct RecordRow: View {
    let title: String
    let name: String
    let value: String
    let systemImage: String
    var tint: Color = .green

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(tint)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))

                Text(name)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(value)
                .font(.headline.monospacedDigit())
        }
        .padding(.vertical, 4)
    }
}

private struct StatCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.background)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Color(.systemGray5), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.04), radius: 10, y: 2)
    }
}

extension View {
    func statCardStyle() -> some View {
        modifier(StatCardModifier())
    }
}

