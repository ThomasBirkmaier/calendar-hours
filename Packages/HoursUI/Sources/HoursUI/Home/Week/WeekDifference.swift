import HoursScreen
import SwiftUI

/// How much longer or shorter than its target an opened week is.
///
/// Where the days of the week always stand, `WeekRemark` says it.
struct WeekDifference: View {
    /// The part of the way into the week on which it comes.
    static let comes = 0.6...1.0

    /// The difference, or nil when there is nothing to compare.
    let text: String?
    /// Where everything stands.
    let measures: HomeMeasures
    @Environment(\.light)
    private var light

    var body: some View {
        if let text {
            Text(verbatim: text)
                .lettering(HomeDesign.Size.name, .regular, .soft)
                .fixedSize()
                .opacity(measures.opening.part(of: Self.comes) * measures.strengthOfNotes)
                .opacity(light[.target])
                .stands(
                    TextPlace(
                        foot: measures.heights.figure,
                        left: measures.columns.left,
                        right: measures.endOfDifference,
                        lean: .part(1),
                    )
                )
        }
    }
}
