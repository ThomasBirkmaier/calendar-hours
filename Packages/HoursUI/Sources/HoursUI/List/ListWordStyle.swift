import HoursScreen
import SwiftUI

/// A framed word in the list, which opens a question.
struct ListWordStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .listText(.subheadline, .semibold, .ink)
            .frame(minHeight: ListDesign.box)
            .modifier(HairFrame(isPressed: configuration.isPressed))
            .contentShape(.rect)
    }
}
