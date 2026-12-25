import HoursScreen
import SwiftUI

/// A note in the first of its forms that fits, a little smaller if need be.
struct FittingText: View {
    /// What a form can lose of its size before a shorter one takes its place.
    private static let less = 0.85

    /// The forms, the longest one first.
    let forms: [String]

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(forms, id: \.self) { form in
                text(form, WidgetDesign.Size.note)
                text(form, WidgetDesign.Size.note * Self.less)
            }
            // Nothing fits, so the shortest one gets as small as it has to.
            text(forms.last ?? "", WidgetDesign.Size.note)
                .minimumScaleFactor(WidgetDesign.Small.least)
        }
    }

    private func text(_ words: String, _ size: Double) -> some View {
        Text(verbatim: words).lettering(size, .regular, .soft)
    }
}
