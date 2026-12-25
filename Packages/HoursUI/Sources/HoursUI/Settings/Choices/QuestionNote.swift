import HoursScreen
import SwiftUI

/// A sentence above the choices, or in place of them.
struct QuestionNote: View {
    private typealias Design = SettingsDesign.Question

    /// The sentence.
    let text: String
    /// Whether it is a row like that of a choice, and not an explanation of the choices.
    let isRow: Bool
    @Environment(\.textScale)
    private var scale

    var body: some View {
        Text(verbatim: text)
            .modifier(
                WrappedLettering(
                    size: HomeDesign.Size.small,
                    tone: .soft,
                    line: Design.line * scale,
                )
            )
            .padding(.top, isRow ? 0 : Design.above * scale)
            .padding(.bottom, isRow ? 0 : Design.below * scale)
            .frame(
                maxWidth: .infinity,
                minHeight: isRow ? Design.box(Design.choice, scale) : nil,
                alignment: .leading,
            )
    }
}
