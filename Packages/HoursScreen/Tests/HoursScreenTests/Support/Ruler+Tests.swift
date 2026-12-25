@testable import HoursScreen

extension Ruler {
    /// Tells widths as if every letter had the same one.
    static var even: Self { Self(text: 1, width: Self.width(of:_:)) }

    /// Returns the width of a text in a wide font.
    ///
    /// A digit is up to 8.4 points wide at the size of 13, and a letter 9 on average.
    static func wideWidth(of text: String, _ style: TextStyle) -> Double {
        text.reduce(0) { $0 + ($1.isNumber ? 8.4 : $1.isLetter ? 9 : 4) } * style.size / 13
    }

    /// Returns the width of a text whose letters are all 0.6 of its size wide.
    static func width(of text: String, _ style: TextStyle) -> Double {
        Double(text.count) * style.size * 0.6
    }
}
