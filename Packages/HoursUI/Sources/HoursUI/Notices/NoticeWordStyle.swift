import HoursScreen
import SwiftUI

/// A notice that asks something: framed words, for which a finger can touch the whole row.
struct NoticeWordStyle: ButtonStyle {
    /// The height of the box for a finger.
    let height: Double
    /// What its hairline leaves free above and below the words.
    let air: Double
    @Environment(\.palette)
    private var palette

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: HomeDesign.Size.note, weight: .semibold))
            .foregroundStyle(palette.color(of: .ink))
            .lineLimit(1)
            .padding(.vertical, air)
            .modifier(HairFrame(isPressed: configuration.isPressed))
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .contentShape(.rect)
    }
}
