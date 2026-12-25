import HoursScreen
import SwiftUI

/// How much longer or shorter than its target an opened week is.
struct WeekDifference: View {
    /// The part of the way into the week on which it comes, and how far before the line beside it
    /// it ends.
    static let comes = 0.6...1.0
    private static let gap = 20.0

    /// The difference, or nil when there is nothing to compare.
    let text: String?
    /// Where everything stands.
    let measures: HomeMeasures

    var body: some View {
        if let text {
            Text(verbatim: text)
                .lettering(HomeDesign.Size.name, .regular, .soft)
                .fixedSize()
                .opacity(measures.opening.part(of: Self.comes) * measures.strengthOfNotes)
                .stands(
                    TextPlace(
                        foot: measures.heights.figure,
                        left: measures.columns.left,
                        right: measures.columns.line - Self.gap,
                        lean: .part(1),
                    )
                )
        }
    }
}
