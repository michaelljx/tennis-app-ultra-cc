import SwiftUI

struct ActivityStreakView: View {
    let weekStreak: Int
    let activeDayIndices: [Int]

    private let columns = Array(repeating: GridItem(.fixed(10), spacing: 2), count: 52)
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
            LazyHGrid(rows: Array(repeating: GridItem(.fixed(10), spacing: 2), count: 7), spacing: 2) {
                ForEach(0..<(totalWeeks * daysPerWeek), id: \.self) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(activeDayIndices.contains(index) ? Color.aceAccent : Color.aceSurface)
                        .frame(width: 10, height: 10)
                }
            }
            .frame(height: 80)
        }
        .padding(16)
        .aceCard()
    }
}
