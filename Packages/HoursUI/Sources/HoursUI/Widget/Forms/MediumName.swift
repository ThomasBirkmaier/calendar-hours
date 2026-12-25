import HoursScreen
import SwiftUI

/// The name of a row in the medium widget, with the age of the figures behind it.
///
/// The name has the size of the names below it. Without room for both, the age stands there alone:
/// the time is what matters then, and the days below it show that the row is the week.
struct MediumName: View {
    private typealias Design = WidgetDesign.Medium

    /// The name of the period.
    let name: String
    /// How old the figures are, or nil.
    let age: String?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            if let age {
                both(age, WidgetDesign.Size.note)
                both(age, WidgetDesign.Size.note * Design.less)
                note(age, WidgetDesign.Size.note).minimumScaleFactor(WidgetDesign.Small.least)
            } else {
                title.minimumScaleFactor(WidgetDesign.Small.least)
            }
        }
    }

    private var title: some View {
        Text(verbatim: name).lettering(WidgetDesign.Size.name, .semibold, .ink)
    }

    /// Returns the name with the age in a size behind it.
    private func both(_ age: String, _ size: Double) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Design.age) {
            title
            note(age, size)
        }
    }

    private func note(_ age: String, _ size: Double) -> some View {
        Text(verbatim: age).lettering(size, .regular, .soft)
    }
}
