import HoursScreen
import SwiftUI

/// The days of which a rate is made, with the sign that closes them.
struct SplitText: View {
    /// From the end of the days to the middle of the chevron, and how far this stands above the
    /// foot.
    private static let chevron = 12.0
    private static let rise = 5.5

    /// The days.
    let text: String
    /// Whether these days are open, or still go.
    let hasSign: Bool
    @Environment(\.textScale)
    private var scale

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(verbatim: text).lettering(HomeDesign.Size.small, .regular, .soft)
            if hasSign {
                Chevron(isOpen: true, rise: Self.rise * scale)
                    .padding(.leading, Self.chevron - Chevron.Size.half)
                    .transition(.opacity)
            }
        }
        .animation(.calm(Springs.sign), value: hasSign)
    }
}
