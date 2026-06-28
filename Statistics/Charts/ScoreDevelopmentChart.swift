import Charts
import SwiftUI

struct ScoreDevelopmentChart: View {
    let points: [PlayerScorePoint]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            Chart(points) { point in
                LineMark(
                    x: .value("Omgang", point.index),
                    y: .value("Point", point.score)
                )
                .foregroundStyle(by: .value("Spiller", point.playerName))
            }
            .chartXAxisLabel("Omgang")
            .chartYAxisLabel("Point")
            .frame(height: 240)
        }
        .padding(.vertical, 8)
    }
}
