import HoursScreen
import SwiftUI

/// A widget without a figure: why there is none in the place of the name, and empty rails that
/// close the picture.
struct OnlyNote: View {
    /// The words.
    let note: WidgetPage.Note
    /// The foot of their first line, and the middles of the rails, as they are drawn.
    let foot: Double
    let rails: [Double]
    /// Where things stand.
    let measures: WidgetMeasures
    @Environment(\.palette)
    private var palette

    var body: some View {
        Text(verbatim: note.text)
            .modifier(
                WrappedLettering(
                    size: WidgetDesign.Size.name,
                    tone: .soft,
                    line: WidgetDesign.Size.line,
                )
            )
            .stands(measures.text(at: foot))
        ForEach(rails, id: \.self) { rail in
            LaneView(
                lane: .empty,
                look: .hours,
                bar: palette.color(of: .ink),
                rail: palette.color(of: .rail),
                grid: measures.grid,
            )
            .fills(
                measures.line(
                    at: measures.height(of: rail),
                    height: LaneLook.hours.height,
                    from: measures.left,
                    to: measures.right,
                )
            )
        }
    }
}
