import HoursScreen
import SwiftUI

/// A sentence above or below the choices, or in place of them.
struct QuestionNote: View {
    /// The sentence.
    let text: String
    @Environment(\.textScale)
    private var scale

    var body: some View {
        Text(verbatim: text)
            .lettering(HomeDesign.Size.small, .regular, .soft)
            .lineLimit(nil)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, SettingsDesign.Question.air * scale)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
