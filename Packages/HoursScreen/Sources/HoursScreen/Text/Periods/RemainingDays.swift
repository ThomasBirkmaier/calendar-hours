import HoursCore

/// How many further days on site a month needs to reach the goal.
public struct RemainingDays: Hashable, Sendable {
    /// The number in words, such as “1 more day”.
    public let text: String
    /// The sentence that VoiceOver speaks.
    public let spoken: String
    /// What a tap does.
    public let step: Step
    /// What VoiceOver says about the days, behind the attendance rate.
    let statement: String

    /// Creates the days of a month with a name, or nil when the month needs none or nothing says
    /// how many.
    init?(in month: Month, _ name: PeriodName, _ facts: Facts, _ formats: Formats) {
        guard let count = facts.outlook(of: month).content?.remainingDays, count > 0 else {
            return nil
        }
        let number = formats.dates.number(count)
        text = count == 1 ? Wording.Periods.oneMoreDay(number) : Wording.Periods.moreDays(number)
        statement = Wording.Periods.spokenMoreDays(text)
        spoken = Wording.sentence(name.spoken, [statement])
        step = .tap(.remaining)
    }
}

extension ShareFigure {
    /// Creates the attendance rate whose sentence also tells of the days, if there are any.
    init(_ share: Self, with remaining: RemainingDays?) {
        percent = share.percent
        part = share.part
        spoken = [share.spoken, remaining?.statement].compactMap(\.self).joined(separator: ", ")
        step = share.step
    }
}
