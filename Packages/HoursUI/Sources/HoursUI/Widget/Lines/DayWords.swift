import HoursScreen
import SwiftUI

/// The letter of a weekday in its block, alone in the middle or with the hours below it.
struct DayWords: View {
    private static let size = 13.0
    /// How far the foot of a letter stands below the middle of the block, alone and above hours,
    /// and how far that of the hours does.
    private static let alone = 4.7
    private static let above = -3.2
    private static let below = 13.6
    /// What a text can lose of its size on a short day.
    private static let least = 0.5

    /// The least widths of a block in which every letter, and in which all hours can be read.
    private static let roomOfLetter = 7.0
    private static let roomOfHours = 20.0

    /// The day.
    let block: WeekLine.Block
    /// Where its block lies.
    let box: CGRect
    /// What is written in it.
    let words: WeekLook.Words

    var body: some View {
        if box.width >= Self.roomOfLetter {
            text(block.letter, .semibold, at: words == .hours ? Self.above : Self.alone)
        }
        if words == .hours, box.width >= Self.roomOfHours {
            text(block.hours, .regular, at: Self.below)
        }
    }

    private func text(_ text: String, _ weight: Font.Weight, at foot: Double) -> some View {
        Text(verbatim: text)
            .font(.system(size: Self.size, weight: weight))
            .lineLimit(1)
            .minimumScaleFactor(Self.least)
            .stands(
                TextPlace(
                    foot: box.midY + foot,
                    left: box.minX,
                    right: box.maxX,
                    lean: .part(1.0.half),
                )
            )
    }
}
