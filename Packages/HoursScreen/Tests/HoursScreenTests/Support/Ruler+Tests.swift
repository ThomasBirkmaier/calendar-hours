@testable import HoursScreen

extension Ruler {
    /// Tells widths as if every letter had the same one.
    static var even: Self { Self(text: 1, width: Self.width(of:_:)) }

    /// Returns the width of a text whose letters are all 0.6 of its size wide.
    static func width(of text: String, _ style: TextStyle) -> Double {
        Double(text.count) * style.size * 0.6
    }
}
