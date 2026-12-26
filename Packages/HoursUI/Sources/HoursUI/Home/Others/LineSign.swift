import SwiftUI

/// Puts the sign that closes something in the line of the other calendars behind its words, and
/// stands both in the line.
struct LineSign: ViewModifier {
    /// Whether what it closes is open, so that the sign has its room.
    let isOpen: Bool
    /// How much is seen of the sign, from 0 to 1.
    let strength: Double
    @Environment(\.textScale)
    private var text

    func body(content: Content) -> some View {
        content
            .overlay(
                alignment: Alignment(horizontal: .trailing, vertical: .firstTextBaseline)
            ) {
                Chevron(isOpen: true, rise: OtherCalendarText.rise * text)
                    .alignmentGuide(.trailing) { sign in
                        sign[HorizontalAlignment.center] - OtherCalendarText.chevron
                    }
                    .opacity(strength)
            }
            .padding(.trailing, isOpen ? OtherCalendarText.sign : 0)
            .modifier(OnMiddle())
    }
}
