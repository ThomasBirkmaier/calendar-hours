import HoursScreen
import SwiftUI

extension Font {
    /// Creates the font of a text of the picture.
    init(_ style: HoursScreen.TextStyle) {
        self = .system(size: style.size, weight: Weight(style.weight)).monospacedDigit()
    }
}
