@testable import HoursScreen

extension Mark {
    /// The block that it is, or nil for another form.
    private var asBlock: Block? { if case .block(let block) = form { block } else { nil } }
    /// The line that it is, or nil for another form.
    private var asLine: Line? { if case .line(let line) = form { line } else { nil } }
    /// The dot that it is, or nil for another form.
    private var asDot: Dot? { if case .dot(let dot) = form { dot } else { nil } }
    /// The fade that it is, or nil for another form.
    private var asFade: Fade? { if case .fade(let fade) = form { fade } else { nil } }

    /// The space of a block, or nil for another form.
    var block: Box? { asBlock?.box }
    /// The corners of a block, or nil for another form.
    var corners: Corners? { asBlock?.corners }
    /// The width of an outline, or nil for a mark that has none.
    var outline: Double? { asBlock?.outline ?? asDot?.outline }
    /// The label, or nil for another form.
    var label: Label? { if case .label(let label) = form { label } else { nil } }
    /// The ends of a line, or nothing for another form.
    var line: [Spot] { asLine.map { [$0.start, $0.end] } ?? [] }
    /// The width of a line, or nil for another form.
    var weight: Double? { asLine?.width }
    /// The middle of a dot, or nil for another form.
    var dot: Spot? { asDot?.middle }
    /// The radius of a dot, or nil for another form.
    var radius: Double? { asDot?.radius }
    /// Whether it is a block that is only outlined.
    var isOutlined: Bool { asBlock?.outline != nil }
    /// The space of a frame, or nil for another form.
    var frame: Box? { if case .frame(let frame) = form { frame.box } else { nil } }
    /// The space of a fade, or nil for another form.
    var fade: Box? { asFade?.box }
    /// Where a fade is full and where it is empty, or nothing for another form.
    var ends: [Double] { asFade.map { [$0.full, $0.empty] } ?? [] }
    /// The points of an outline, or nothing for another form.
    var points: [Spot] { if case .outline(let outline) = form { outline.points } else { [] } }
}
