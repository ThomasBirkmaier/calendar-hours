import HoursScreen
import SwiftUI

/// The letter of a weekday in the middle of its block.
struct DayLetter: View {
    private static let size = 13.0
    /// How far the foot stands below the middle of the block.
    private static let foot = 4.7
    /// What a letter can lose of its size on a short day.
    private static let least = 0.5

    /// The least width of a block in which every letter can be read.
    static let room = 7.0

    /// The day.
    let block: WeekLine.Block
    /// Where its block lies.
    let box: CGRect

    var body: some View {
        Text(verbatim: block.letter)
            .font(.system(size: Self.size, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(Self.least)
            .stands(
                TextPlace(
                    foot: box.midY + Self.foot,
                    left: box.minX,
                    right: box.maxX,
                    lean: .part(1.0.half),
                )
            )
    }
}
