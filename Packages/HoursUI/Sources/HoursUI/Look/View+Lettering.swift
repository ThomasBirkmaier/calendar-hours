import HoursScreen
import SwiftUI

extension View {
    /// Writes the texts of the view in one line each, in a size that grows with the text of the
    /// device.
    ///
    /// In the list for large text they have the style of the system for this size and wrap.
    func lettering(_ size: Double, _ weight: Font.Weight, _ tone: Tone) -> some View {
        modifier(Lettering(size: size, weight: weight, tone: tone))
    }

    /// Writes the texts of the view in the same way and leaves their colour as it is.
    func lettering(_ size: Double, _ weight: Font.Weight) -> some View {
        modifier(Lettering(size: size, weight: weight, tone: nil))
    }
}
