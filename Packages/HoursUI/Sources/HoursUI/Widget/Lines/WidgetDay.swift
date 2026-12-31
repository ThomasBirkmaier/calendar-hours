import HoursScreen
import SwiftUI

/// A day on the line of a week with its words, in a box of its own.
///
/// Each day is a view of its own, so that the system can move it to another place.
struct WidgetDay: View {
    /// The day.
    let block: WeekLine.Block
    /// How large its box is.
    let size: CGSize
    /// The measures and the tones.
    let look: WeekLook
    /// The pixels of the screen.
    let grid: PixelGrid
    @Environment(\.palette)
    private var palette

    private var box: CGRect { CGRect(origin: .zero, size: size) }
    /// Whether what lies behind the widget shows through the words, because the system gives the
    /// colour of the day and has no other one for them.
    private var isCut: Bool { block.isFilled && look.words != nil && palette.isOfOneColor }

    var body: some View {
        // The system does not move what lies inside of a group, so only a day that needs it is one.
        if isCut {
            Board {
                form
                words.foregroundStyle(.black).blendMode(.destinationOut)
            }
            .compositingGroup()
        } else {
            Board {
                form
                words.foregroundStyle(palette.color(of: block.isFilled ? .siteText : .ink))
            }
        }
    }

    private var form: some View {
        DayBlock(
            box: box,
            corner: look.corner,
            isOutline: !block.isFilled,
            color: palette.color(of: block.isFilled ? look.site : look.home),
            grid: grid,
        )
        .fills(box)
    }

    @ViewBuilder
    private var words: some View {
        if let kind = look.words { DayWords(block: block, box: box, words: kind, look: look) }
    }
}
