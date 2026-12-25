import HoursScreen

#if os(iOS)
    import UIKit
#else
    import AppKit
#endif

extension SystemFont {
    /// Returns the width of a text on one line in the font of the system.
    ///
    /// Its digits are equally wide, as they are in the views.
    static func width(
        of text: String,
        size: Double,
        weight: HoursScreen.TextStyle.Weight,
    ) -> Double {
        let font = monospacedDigitSystemFont(ofSize: size, weight: strength(of: weight))
        return NSAttributedString(string: text, attributes: [.font: font]).size().width
    }

    /// Returns the height of a line of a size in the font of the system.
    static func height(ofLine size: Double) -> Double {
        NSAttributedString(string: " ", attributes: [.font: systemFont(ofSize: size)]).size().height
    }

    /// Returns how the system names a strength of the picture.
    private static func strength(of weight: HoursScreen.TextStyle.Weight) -> Weight {
        switch weight {
        case .regular: .regular
        case .medium: .medium
        case .semibold: .semibold
        case .bold: .bold
        }
    }
}
