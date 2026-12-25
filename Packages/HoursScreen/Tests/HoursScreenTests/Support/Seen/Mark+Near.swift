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

    /// Returns whether it is the same as another one but for a short way.
    ///
    /// A mark of which an eighth less is seen, or a line that is a quarter of a point thinner, is
    /// as far away as one that has moved by a point.
    func isNear(_ other: Self, within reach: Double) -> Bool {
        guard tone == other.tone, blend?.tone == other.blend?.tone else { return false }
        guard label?.texts == other.label?.texts else { return false }
        guard line.count == other.line.count else { return false }
        let part = (blend?.part ?? 0) - (other.blend?.part ?? 0)
        guard max(abs(opacity - other.opacity), abs(part)) * 8 <= reach else { return false }
        let (width, next) = (outline ?? weight ?? 0, other.outline ?? other.weight ?? 0)
        guard abs(width - next) * 4 <= reach else { return false }
        return bounds.isNear(other.bounds, within: reach)
            && abs((shape?.left ?? 0) - (other.shape?.left ?? 0)) <= reach
            && abs((shape?.right ?? 0) - (other.shape?.right ?? 0)) <= reach
    }
}

extension Box {
    /// Returns whether all its edges lie close to those of another one.
    func isNear(_ other: Self, within reach: Double) -> Bool {
        max(abs(left - other.left), abs(right - other.right)) <= reach
            && max(abs(top - other.top), abs(bottom - other.bottom)) <= reach
    }
}
