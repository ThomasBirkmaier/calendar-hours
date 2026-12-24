import HoursCore

/// A weekly target with the month from which it applies.
public struct TargetRow: Hashable, Sendable, Identifiable {
    /// The place among all targets, which stays when another month is set.
    public let id: Int
    /// The month, such as “Jul 2026”.
    public let month: String
    /// The hours.
    public let hours: SteppedFigure
    /// Lets the target apply one month earlier.
    public let earlier: TapText
    /// Lets the target apply one month later.
    public let later: TapText
    /// Removes the target, so the one before it applies longer.
    public let removal: TapText
    /// Brings the target back after its removal, when this row is no longer on the page.
    public let undo: TapText

    /// Creates the row of a target.
    ///
    /// - Parameters:
    ///   - position: The place of the target among all of them.
    ///   - months: The months from whose first day the targets apply. None can pass another one.
    ///   - target: The target.
    ///   - formats: How the device writes numbers and dates.
    init(at position: Int, in months: [Month], _ target: Duration, _ formats: Formats) {
        typealias Words = Wording.Targets
        let start = months[position]
        id = position
        month = formats.dates.shortMonthAndYear(start)
        let steps = SteppedFigure.Setting.steps(in: target)
        hours = SteppedFigure(.target(from: start), steps: steps, formats)
        let end = SettingsChange.target(TargetChange(target: nil, month: start))
        let move = { (count: Int) -> Tap? in
            let other = start.advanced(by: count)
            guard !months.contains(other) else { return nil }
            return .change(.all([end, .target(TargetChange(target: target, month: other))]))
        }
        earlier = TapText(Words.earlier, move(-1))
        later = TapText(Words.later, move(1))
        removal = TapText(Words.remove(formats.dates.monthAndYear(start)), .change(end))
        undo = TapText(Words.undo, .change(.target(TargetChange(target: target, month: start))))
    }
}
