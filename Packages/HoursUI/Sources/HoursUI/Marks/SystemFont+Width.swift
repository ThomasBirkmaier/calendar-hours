import SwiftUI

extension SystemFont {
    /// Returns the width of a text on one line in the font of the system.
    ///
    /// Its digits are equally wide, as they are in the views.
    static func width(of text: String, size: Double, weight: Weight) -> Double {
        let font = monospacedDigitSystemFont(ofSize: size, weight: weight)
        return NSAttributedString(string: text, attributes: [.font: font]).size().width
    }
}
