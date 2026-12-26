import HoursCore

/// The mark of the target hours up to today on the line of a month or a year.
public struct UpToToday: Hashable, Sendable {
    /// The words below the mark, such as “Target today 72”, also while they are not told, so that
    /// they can fade where they stand.
    public let words: String
    /// Whether they are told, which they are while the hours of the period are open.
    public let isTold: Bool
    /// Where the mark stands, as a part of the length of the line.
    public let place: Double
    /// What VoiceOver says about the mark, behind the hours.
    let statement: String

    /// The words, or nil while they are not told.
    public var text: String? { isTold ? words : nil }

    /// Creates the mark of a period, or nil when today lies outside of the period or there are no
    /// target hours to work.
    init?(in period: Period, _ state: OpenState, _ facts: Facts, _ formats: Formats) {
        guard let target = facts.summary(of: period).content?.target, target > .zero,
            let hours = facts.evaluation.content?.target(of: period, upTo: facts.moment.today)
        else { return nil }
        let shown = formats.hours.hours(hours)
        words = Wording.Periods.targetToday(shown)
        isTold = state.open == .hours(period.unit)
        place = HoursLine.place(of: hours, target: target)
        statement = Wording.Periods.spokenTargetToday(formats.spoken(hours: shown))
    }
}
