@testable import HoursScreen

extension Mark {
    /// The space of a block, or nil for another form.
    var block: Box? {
        if case .block(let box, _, _) = form { box } else { nil }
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
    /// The middle of a dot, or nil for another form.
    var dot: Spot? {
        if case .dot(let point, _) = form { point } else { nil }
    }
    /// The radius of a dot, or nil for another form.
    var radius: Double? {
        if case .dot(_, let radius) = form { radius } else { nil }
    }
    /// Whether it is a block that is only outlined.
    var isOutlined: Bool {
        if case .block(_, _, false) = form { true } else { false }
    }
}
