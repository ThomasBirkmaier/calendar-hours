import HoursCore

/// How many further days on site a month needs to reach the goal.
public struct RemainingDays: Hashable, Sendable {
    /// The number in words, such as “1 more day”.
    public let text: String
    /// The same without the last word, for `Room.text(of:_:width:)`.
    let shortText: String
    /// The sentence that VoiceOver speaks.
    public let spoken: String
    /// What a tap does.
    public let step: Step
    /// Whether the weekdays of the month are open.
    public let isOpen: Bool
    /// What VoiceOver says about the days, behind the attendance rate.
    let statement: String

    /// Creates the days of a month with a name, or nil when the month needs none or nothing says
    /// how many.
    init?(
        until goal: OnSiteGoal,
        in name: PeriodName,
        _ state: OpenState,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let month = name.period.days.lowerBound.month
        guard let count = facts.remainingDays(until: goal, in: month).content, count > 0 else {
            return nil
        }
        text = formats.count(count, Wording.Periods.moreDays)
        shortText = formats.count(count, Wording.Periods.more)
        statement = Wording.Periods.spokenMoreDays(text)
        spoken = Wording.sentence(name.spoken, [statement])
        step = .tap(.remaining)
        isOpen = state.open == .remaining
    }
}
