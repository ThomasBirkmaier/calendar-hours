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
    @Environment(\.palette)
    private var palette
    @Environment(\.textScale)
    private var scale

    private var size: Double { HomeDesign.Size.note * scale }

    var body: some View {
        let foot = sheet.event.half + SheetDesign.foot * scale
        Board {
            Text(line.runs.reduce(into: AttributedString()) { $0 += written($1) })
                .modifier(LineHeight(size: size, line: sheet.line / size))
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

    /// Returns a part of the title: that of an event is strong, and everything else is not.
    private func written(_ run: TextRun) -> AttributedString {
        var text = AttributedString(run.text)
        text.font = .system(size: size, weight: Font.Weight(run.weight)).monospacedDigit()
        text.foregroundColor = palette.color(of: run.weight == .regular ? .soft : .ink)
        text.kern = run.kern
        return text
    }
}
