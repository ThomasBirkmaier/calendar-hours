import HoursScreen
import SwiftUI

/// Why a day or a week is off, behind the dot that stands for it: the most words that fit.
struct ReasonText: View {
    /// How large the dot is, and how far its middle stands above the foot of the text, as parts of
    /// the size of the text.
    private static let dot = 0.45
    private static let middle = 0.34
    /// Between the dot and the text.
    private static let gap = 8.0

    /// The reasons in ever fewer words.
    let reasons: [String]
    /// The size of the text, in points.
    let size: Double
    @Environment(\.palette)
    private var palette

    var body: some View {
        let rise = size * Self.middle
        HStack(alignment: .firstTextBaseline, spacing: Self.gap) {
            Circle()
                .fill(palette.color(of: .soft))
                .frame(width: size * Self.dot, height: size * Self.dot)
                .alignmentGuide(.firstTextBaseline) { dot in
                    dot[VerticalAlignment.center] + rise
                }
            ViewThatFits(in: .horizontal) {
                ForEach(reasons, id: \.self) { words in
                    Text(verbatim: words)
                        .lettering(size, .regular, .soft)
                        .minimumScaleFactor(WidgetDesign.Small.least)
                }
            }
        }
    }
}
