/// Where a text stands: the line below it, and what it does with the room between two edges.
struct TextPlace: Equatable {
    /// How a text uses a room that has not its width.
    enum Lean: Equatable {
        /// It leaves this part of the rest free on its left: none at 0, all of it at 1.
        ///
        /// A text that is wider than its room goes over the edges in the same way, so a figure that
        /// ends at the right edge always does.
        case part(Double)
        /// Its middle stands as close to this place as the edges allow.
        case around(Double)
    }

    /// The foot of the text, which is its baseline.
    let foot: Double
    /// The left edge of the room.
    let left: Double
    /// The right edge of the room.
    let right: Double
    /// Where the text stands between both.
    let lean: Lean

    /// How wide the text can be.
    var width: Double { max(right - left, 0) }

    /// Returns the left edge of a text with a width.
    func left(of text: Double) -> Double {
        let rest = width - text
        return switch lean {
        case .part(let part): left + rest * part
        case .around(let middle): left + min(max(middle - text.half - left, 0), max(rest, 0))
        }
    }
}
