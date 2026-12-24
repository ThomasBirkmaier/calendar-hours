import HoursCore

/// The mark of the target hours up to today on the line of a month or a year.
public struct UpToToday: Hashable, Sendable {
    /// The words below the mark, such as “Target today 72”.
    ///
    /// They stand there only while the hours of the period are open, the mark always does.
    public let text: String
    /// Where the mark stands, as a part of the length of the line.
    public let place: Double
    /// What VoiceOver says about the mark, behind the hours.
    let statement: String

    /// Creates the mark of a period, or nil when today lies outside of the period or its target
    /// hours are absent.
    init?(in period: Period, _ facts: Facts, _ formats: Formats) {
        guard let target = facts.summary(of: period).content?.target,
            let hours = facts.evaluation.content?.target(of: period, upTo: facts.moment.today)
        else { return nil }
        let shown = formats.hours.hours(hours)
        text = Wording.Periods.targetToday(shown)
        place = HoursLine.place(of: hours, target: target)
        statement = Wording.Periods.spokenTargetToday(formats.spoken(hours: shown))
    }
}

extension HoursFigure {
    /// Creates the hours whose sentence also tells of the mark, if there is one.
    init(_ hours: Self, with mark: UpToToday?) {
        actual = hours.actual
        target = hours.target
        spoken = [hours.spoken, mark?.statement].compactMap(\.self).joined(separator: ", ")
        step = hours.step
    }
}
