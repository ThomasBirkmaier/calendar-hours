import Foundation

@testable import HoursScreen

extension Mark {
    /// The space of a block, or nil for another form.
    var block: CGRect? {
        if case .block(let box, _, _) = form { box } else { nil }
    }
    /// The label, or nil for another form.
    var label: Label? {
        if case .label(let label) = form { label } else { nil }
    }
    /// The ends of a line, or nothing for another form.
    var line: [CGPoint] {
        guard case .line(let first, _, _) = form, case .line(_, let last, _) = form else {
            return []
        }
        return [first, last]
    }
    /// The middle of a dot, or nil for another form.
    var dot: CGPoint? {
        if case .dot(let point, _) = form { point } else { nil }
    }
}
