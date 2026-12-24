/// Where a text stands: the line below it, and what it does with the room between two edges.
struct TextPlace: Equatable {
    /// How a text that is narrower than its room uses the rest.
    enum Lean: Equatable {
        /// It leaves this part of the rest free on its left: none at 0, all of it at 1.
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
        let rest = max(width - text, 0)
        return switch lean {
        case .part(let part): left + rest * part
        case .around(let middle): left + min(max(middle - text.half - left, 0), rest)
        }
    }
}
