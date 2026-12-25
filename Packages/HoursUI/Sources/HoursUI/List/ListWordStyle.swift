import HoursScreen
import SwiftUI

/// A framed word in the list, which opens a question.
struct ListWordStyle: ButtonStyle {
    /// The style of the text around it.
    let style: Font.TextStyle

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .listText(style, .semibold, .ink)
            .frame(minHeight: ListDesign.box)
            .modifier(HairFrame(isPressed: configuration.isPressed))
            .contentShape(.rect)
    }
}
