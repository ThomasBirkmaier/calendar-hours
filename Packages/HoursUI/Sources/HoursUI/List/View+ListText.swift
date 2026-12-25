import HoursScreen
import SwiftUI

extension View {
    /// Writes the texts of the view in a style of the system.
    func listText(
        _ style: Font.TextStyle,
        _ weight: Font.Weight,
        _ tone: Tone,
    ) -> some View {
        modifier(ListText(style: style, weight: weight, tone: tone))
    }
}
