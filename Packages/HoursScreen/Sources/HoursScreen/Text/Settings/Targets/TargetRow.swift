import HoursCore

/// A weekly target with the month from which it applies.
public struct TargetRow: Hashable, Sendable, Identifiable {
    /// The place among all targets, which stays when another month is set.
    public let id: Int
    /// The month from which it applies, such as “Jul 2026”, or “At first” for the earliest target.
    public let start: String
    /// The hours.
    public let hours: SteppedFigure
    /// The buttons for its month, or nil for the earliest target.
    ///
    /// All others are changes of that one. It has no month to choose and cannot go, so no day loses
    /// its target by mistake.
    public let buttons: Buttons?

    /// Creates the row of a target.
    ///
    /// - Parameters:
    ///   - position: The place of the target among all of them.
    ///   - months: The months from whose first day the targets apply. None can pass another one.
    ///   - target: The target.
    ///   - formats: How the device writes numbers and dates.
    init(at position: Int, in months: [Month], _ target: Duration, _ formats: Formats) {
        let (month, isFirst) = (months[position], position == months.startIndex)
        id = position
        start = isFirst ? Wording.Targets.first : formats.dates.shortMonthAndYear(month)
        hours = SteppedFigure(
            isFirst ? .firstTarget(from: month) : .target(from: month),
            steps: SteppedFigure.Setting.steps(in: target),
            formats,
        )
        buttons = isFirst ? nil : Buttons(at: position, in: months, target, formats)
    }
}
