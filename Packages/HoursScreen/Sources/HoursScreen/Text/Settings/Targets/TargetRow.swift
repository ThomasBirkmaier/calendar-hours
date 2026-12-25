import HoursCore

/// A weekly target with the month from which it applies.
public struct TargetRow: Hashable, Sendable, Identifiable {
    /// The place among all targets, which stays when another month is set.
    public let id: Int
    /// The month from which it applies, such as “Jul 2026”, or “At first” for the earliest target.
    public let start: String
    /// The hours.
    public let hours: SteppedFigure
    /// Lets it apply from another month, or nil for the earliest target, which has none.
    public let move: Move?
    /// Removes the target, or nil when it cannot go.
    ///
    /// All others are changes of the earliest one. So it stays as long as there are any, and no day
    /// loses its target by mistake. Alone it can go, and then there is no target again.
    public let removal: TapText?

    /// Creates the row of a target.
    ///
    /// - Parameters:
    ///   - position: The place of the target among all of them.
    ///   - targets: All targets with the months from whose first day they apply, the earliest one
    ///     first.
    ///   - formats: How the device writes numbers and dates.
    init(at position: Int, among targets: [(key: Month, value: Duration)], _ formats: Formats) {
        let (month, target) = targets[position]
        let isFirst = position == targets.startIndex
        id = position
        start = isFirst ? Wording.Targets.first : formats.dates.shortMonthAndYear(month)
        hours = SteppedFigure(
            isFirst ? .firstTarget(from: month) : .target(from: month),
            steps: SteppedFigure.Setting.steps(in: target),
            formats,
        )
        move = isFirst ? nil : Move(at: position, among: targets)
        let words =
            isFirst
            ? Wording.Targets.removeOnly
            : Wording.Targets.remove(formats.dates.monthAndYear(month))
        removal =
            isFirst && targets.count > 1
            ? nil : TapText(words, .change(.target(TargetChange(target: nil, month: month))))
    }
}
