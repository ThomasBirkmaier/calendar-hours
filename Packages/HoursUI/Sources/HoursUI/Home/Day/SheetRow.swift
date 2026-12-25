import HoursScreen
import SwiftUI

/// A text on the sheet of a day, with its times on the right when it is an event.
struct SheetRow: View {
    /// The text and the room that it takes.
    let line: SheetLine
    /// Where all of them stand.
    let sheet: DaySheet
    /// The height of this one, in points.
    let height: Double
    @Environment(\.textScale)
    private var scale

    var body: some View {
        let foot = sheet.event.half + SheetDesign.foot * scale
        Board {
            SheetTitle(runs: line.runs, line: sheet.line)
                .stands(TextPlace(foot: foot, left: 0, right: line.title, lean: .part(0)))
            if let times = line.text.times {
                Text(verbatim: times)
                    .lettering(HomeDesign.Size.note, .regular, .soft)
                    .fixedSize()
                    .stands(
                        TextPlace(foot: foot, left: 0, right: sheet.events.width, lean: .part(1))
                    )
            }
        }
        .frame(height: height)
    }
}
