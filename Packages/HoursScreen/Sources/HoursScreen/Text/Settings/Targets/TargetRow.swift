import HoursCore

/// A weekly target with the month from which it applies.
public struct TargetRow: Hashable, Sendable {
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
    ///   - target: The target.
    ///   - month: The month from whose first day it applies.
    ///   - months: The months of all targets. None can pass another one.
    ///   - formats: How the device writes numbers and dates.
    init(_ target: Duration, from month: Month, among months: [Month], _ formats: Formats) {
        typealias Words = Wording.Targets
        self.month = formats.dates.shortMonthAndYear(month)
        let steps = SteppedFigure.Setting.steps(in: target)
        hours = SteppedFigure(.target(from: month), steps: steps, formats)
        let end = SettingsChange.target(TargetChange(target: nil, month: month))
        let move = { (count: Int) -> Tap? in
            let other = month.advanced(by: count)
            guard !months.contains(other) else { return nil }
            return .change(.all([end, .target(TargetChange(target: target, month: other))]))
        }
        earlier = TapText(Words.earlier, move(-1))
        later = TapText(Words.later, move(1))
        removal = TapText(Words.remove(formats.dates.monthAndYear(month)), .change(end))
        undo = TapText(Words.undo, .change(.target(TargetChange(target: target, month: month))))
    }
}
