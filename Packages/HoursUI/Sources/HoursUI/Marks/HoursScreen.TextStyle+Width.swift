import HoursScreen
import SwiftUI

extension HoursScreen.TextStyle {
    private var strength: SystemFont.Weight {
        switch weight {
        case .regular: .regular
        case .medium: .medium
        case .semibold: .semibold
        case .bold: .bold
        }
    }

    /// Returns the width of a text that is written like this on one line.
    func width(of text: String) -> Double {
        SystemFont.width(of: text, size: size, weight: strength)
    }
}
