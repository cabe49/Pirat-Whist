import Charts
import SwiftUI

struct ScoreDevelopmentChart: View {
    let points: [PlayerScorePoint]
    var players: [Player] = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Chart(points) { point in
                LineMark(
                    x: .value("Runde", point.index),
                    y: .value("Point", point.score),
                    series: .value("Spiller", point.playerName)
                )
                .foregroundStyle(playerColor(for: point.playerName))
            }
            .chartXAxisLabel("Runde")
            .chartYAxisLabel("Point")
            .frame(height: 240)

            chartLegend
        }
        .padding(.vertical, 8)
    }
    private func playerColor(for name: String) -> Color {
        PlayerManager.player(named: name, in: players)?
            .playerColor
            .color ?? .secondary
    }
    private var chartLegend: some View {
        let names = uniquePlayerNames

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(names, id: \.self) { name in
                    PlayerBadge(
                        name: name,
                        players: players,
                        font: .caption,
                        dotSize: 8
                    )
                    .fixedSize(horizontal: true, vertical: false)
                }
            }
            .padding(.horizontal, 2)
        }
    }
    
    private var uniquePlayerNames: [String] {
        var seen = Set<String>()
        
        return points
            .map(\.playerName)
            .filter { name in
                guard !seen.contains(name) else { return false }
                seen.insert(name)
                return true
            }
    }
}

