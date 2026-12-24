@testable import HoursScreen

extension Mark {
    /// The space of a block, or nil for another form.
    var block: Box? {
        if case .block(let box, _, _) = form { box } else { nil }
    }
    /// The corners of a block, or nil for another form.
    var corners: Corners? {
        if case .block(_, let corners, _) = form { corners } else { nil }
    }
    /// The width of an outline, or nil for a mark that has none.
    var outline: Double? {
        switch form {
        case .block(_, _, let outline), .dot(_, _, let outline): outline
        default: nil
        }
    }
    /// The label, or nil for another form.
    var label: Label? {
        if case .label(let label) = form { label } else { nil }
    }
    /// The ends of a line, or nothing for another form.
    var line: [Spot] {
        guard case .line(let first, _, _) = form, case .line(_, let last, _) = form else {
            return []
        }
        return [first, last]
    }
    /// The width of a line, or nil for another form.
    var weight: Double? {
        if case .line(_, _, let width) = form { width } else { nil }
    }
    /// The middle of a dot, or nil for another form.
    var dot: Spot? {
        if case .dot(let point, _, _) = form { point } else { nil }
    }
    /// The radius of a dot, or nil for another form.
    var radius: Double? {
        if case .dot(_, let radius, _) = form { radius } else { nil }
    }
    /// The space of a frame, or nil for another form.
    var frame: Box? {
        if case .frame(let box, _, _) = form { box } else { nil }
    }
    /// The space of a fade, or nil for another form.
    var fade: Box? {
        if case .fade(let box, _, _) = form { box } else { nil }
    }
    /// Where a fade is full and where it is empty, or nothing for another form.
    var ends: [Double] {
        guard case .fade(_, let full, _) = form, case .fade(_, _, let empty) = form else {
            return []
        }
        return [full, empty]
    }
    /// The points of an outline, or nothing for another form.
    var points: [Spot] {
        if case .outline(let outline) = form { outline.points } else { [] }
    }
}
