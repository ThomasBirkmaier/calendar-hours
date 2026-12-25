import HoursScreen
import SwiftUI

extension View {
    /// Writes the texts of the view in one line each, in a size that grows with the text of the
    /// device.
    func lettering(_ size: Double, _ weight: Font.Weight, _ tone: Tone) -> some View {
        modifier(Lettering(size: size, weight: weight, tone: tone))
    }
}
