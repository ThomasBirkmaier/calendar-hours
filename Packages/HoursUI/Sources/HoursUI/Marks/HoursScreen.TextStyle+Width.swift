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
    ///
    /// The fonts of the system for views and for measuring are the same.
    func width(of text: String) -> Double {
        let font = SystemFont.monospacedDigitSystemFont(ofSize: size, weight: strength)
        return NSAttributedString(string: text, attributes: [.font: font]).size().width
    }
}
