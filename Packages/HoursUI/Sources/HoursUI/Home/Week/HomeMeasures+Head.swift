import HoursScreen

/// The room of the texts at the head of the week.
///
/// The frame of the open week goes around all of them, and beside the hours it needs room for the
/// difference as well.
extension HomeMeasures {
    /// How far before the frame the difference ends, and the name with its dates at the latest.
    private static let beforeFrame = 20.0
    private static let nameBeforeFrame = 10.0
    /// What stays free between the target and the difference.
    private static let air = 8.0

    /// Where the difference ends, without days on site at the right margin.
    var endOfDifference: Double { min(columns.line - Self.beforeFrame, columns.right) }

    /// The right edge of the room for the name, the dates and the chevron behind them.
    var endOfName: Double {
        columns.right
            .mixed(
                with: min(columns.line - Self.nameBeforeFrame, columns.right),
                opening.part(of: 0...1),
            )
    }

    /// Returns the right edge of the room for the hours and the target.
    ///
    /// - Parameters:
    ///   - end: Where it lies with nothing open.
    ///   - difference: What stands there while the week is open, or nil.
    /// - Returns: The edge, which goes with the week.
    func endOfHours(_ end: Double, before difference: String?) -> Double {
        guard let difference, opening > 0 else { return end }
        let size = HomeDesign.Size.name * text
        let width = SystemFont.width(of: difference, size: size, weight: .regular)
        let open = endOfDifference - width - Self.air
        return end.mixed(with: min(open, end), opening.part(of: 0...1))
    }
}
