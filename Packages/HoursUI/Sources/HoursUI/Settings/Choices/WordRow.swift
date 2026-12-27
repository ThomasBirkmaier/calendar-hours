import HoursScreen
import SwiftUI

/// A semibold word below the choices that does something for all of them.
struct WordRow: View {
    /// What it says.
    let text: TapText
    /// The size of the word, in points.
    let size: Double
    /// The least height of the row, in points.
    let height: Double
    /// Does what the word says.
    let act: () -> Void
    @Environment(\.settingsSizes)
    private var sizes
    @Environment(\.textScale)
    private var scale

    var body: some View {
        Button(action: act) {
            Text(verbatim: text.text)
                .lettering(size, .semibold, .ink)
                .frame(
                    maxWidth: .infinity,
                    minHeight: sizes.box(height, scale),
                    alignment: .leading,
                )
                .padding(.horizontal, SettingsDesign.Question.over)
        }
        .buttonStyle(PressStyle())
        .answersKeys(text.tap, isSeen: true, act)
        .padding(.horizontal, -SettingsDesign.Question.over)
        .accessibilityLabel(Text(verbatim: text.spoken))
    }
}
