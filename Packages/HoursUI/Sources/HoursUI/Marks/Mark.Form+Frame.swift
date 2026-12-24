import CoreGraphics
import HoursScreen

extension Mark.Form {
    /// The area that nothing of it goes beyond.
    ///
    /// For a text it is its room.
    var frame: CGRect {
        switch self {
        case .block(let box, _, _): CGRect(box)
        case .line: LinePainter(self)?.frame ?? .null
        case .dot: DotPainter(self)?.frame ?? .null
        case .label(let label): CGRect(label.room)
        }
    }

    /// Whether it is a text.
    var isText: Bool {
        if case .label = self { true } else { false }
    }
}
