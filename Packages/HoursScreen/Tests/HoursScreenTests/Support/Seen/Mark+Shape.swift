@testable import HoursScreen

extension Mark {
    /// Its shape when it is a block or an outline, however many pieces its corners have.
    var shape: Shape? {
        if case .outline(let outline) = form { return Shape(outline, in: bounds) }
        return block.map { Shape($0, radius: corners?.upper ?? 0) }
    }

    /// The least box around it.
    var bounds: Box {
        if let box = space ?? label?.room { return box }
        let half = radius ?? (weight ?? 0) / 2
        return Box.around(line + [dot].compactMap(\.self)).grown(by: half, atEnds: half)
    }
}
