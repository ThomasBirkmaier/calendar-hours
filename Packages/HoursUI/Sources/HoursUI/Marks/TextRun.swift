import HoursScreen

/// A part of a text that is written in one way.
struct TextRun: Hashable {
    /// The part.
    let text: String
    /// How bold it is.
    let weight: HoursScreen.TextStyle.Weight
    /// How much more space than by its font stands behind each of its signs, in points.
    let kern: Double
}
