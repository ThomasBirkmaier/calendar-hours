import HoursScreen
import SwiftUI

extension Font {
    /// Creates the font of a text of the picture.
    init(_ style: HoursScreen.TextStyle) {
        let weight: Weight =
            switch style.weight {
            case .regular: .regular
            case .medium: .medium
            case .semibold: .semibold
            case .bold: .bold
            }
        self = .system(size: style.size, weight: weight).monospacedDigit()
    }
}
