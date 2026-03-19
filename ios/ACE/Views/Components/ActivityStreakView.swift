import SwiftUI

struct ActivityStreakView: View {
    let weekStreak: Int
    let activeDayIndices: [Int]

    private let totalWeeks = 52
    private let daysPerWeek = 7

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Activity")
                    .font(.aceDisplay(20))
                    .foregroundColor(.acePrimary)
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.aceAccent)
                    Text("\(weekStreak) week streak")
                        .font(.aceMono(13, weight: .semibold))
                        .foregroundColor(.aceAccent)
                }
            }

            // 52-week grid (7 rows × 52 columns)
            // Use GeometryReader to calculate cell size that fits within available width
            GeometryReader { geometry in
                let spacing: CGFloat = 2
                let totalSpacing = spacing * CGFloat(totalWeeks - 1)
                let cellSize = max((geometry.size.width - totalSpacing) / CGFloat(totalWeeks), 4)

                LazyHGrid(
                    rows: Array(repeating: GridItem(.fixed(cellSize), spacing: spacing), count: daysPerWeek),
                    spacing: spacing
                ) {
                    ForEach(0..<(totalWeeks * daysPerWeek), id: \.self) { index in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(activeDayIndices.contains(index) ? Color.aceAccent : Color.aceSurface)
                            .frame(width: cellSize, height: cellSize)
                    }
                }
            }
            .frame(height: 80)
        }
        .padding(16)
        .aceCard()
    }
}
