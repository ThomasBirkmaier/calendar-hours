import HoursCore

/// The hours of one other calendar in a period, such as “Training 6.3”.
public struct OtherCalendarFigure: Hashable, Sendable {
    /// The name of the calendar as the device has it, which may need more room than there is.
    public let name: String
    /// The time that its events cover, or nothing when the period holds no timed event of it.
    public let hours: Slot<String>
    /// The sentence that VoiceOver speaks.
    public let spoken: String
    /// What a tap does.
    public let step: Step
}

extension OtherCalendarFigure {
    /// Creates the hours of a calendar in a period with a name.
    init(
        _ calendar: DeviceCalendar,
        in period: Period,
        _ periodName: PeriodName,
        _ report: Slot<ReportText>,
        _ formats: Formats,
    ) {
        name = calendar.description.title
        hours = report.flatMap { Slot($0.otherCalendars[calendar.id], withheldBy: nil) }
        let statement = hours.spoken(
            formats.spoken,
            nothing: Wording.OtherCalendars.spokenNoHours,
        )
        spoken = Wording.sentence(
            Wording.OtherCalendars.spoken(name, in: periodName.spoken),
            [statement].compactMap(\.self),
        )
        step = .tap(.other(calendar.id, period.unit))
    }
}
