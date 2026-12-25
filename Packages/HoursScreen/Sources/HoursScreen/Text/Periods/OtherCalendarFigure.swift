public import HoursCore

/// The hours of one other calendar in a period, such as “Training 6.3”.
public struct OtherCalendarFigure: Hashable, Sendable, Identifiable {
    /// The identifier on this device, by which the view finds the colour of the calendar.
    public let id: CalendarID
    /// The name of the calendar as the device has it, which may need more room than there is.
    public let name: String
    /// The time that its events cover, or nothing when the period holds no timed event of it.
    public let hours: Slot<String>
    /// These hours as a number, by whose value the digits roll, or nil while they are absent.
    public let hoursNumber: Double?
    /// The sentence that VoiceOver speaks.
    public let spoken: String
    /// What a tap does.
    public let step: Step
    /// Whether the events of the calendar are open.
    public let isOpen: Bool

    /// Creates the hours of a calendar in a period with a name, beside what is open.
    init(
        _ calendar: DeviceCalendar,
        in periodName: PeriodName,
        beside open: Place.Open?,
        _ summary: Slot<HoursSummary>,
        _ formats: Formats,
    ) {
        id = calendar.id
        name = calendar.description.name
        let time = summary.flatMap { Slot($0.otherCalendars[calendar.id], withheldBy: nil) }
        hours = time.map(formats.hours.hours)
        hoursNumber = time.content.map { $0 / .hours(1) }
        let statement = hours.spoken(
            formats.spoken,
            nothing: Wording.OtherCalendars.spokenNoHours,
        )
        spoken = Wording.sentence(
            Wording.joined([name, periodName.spoken]),
            [statement],
        )
        let target = Place.Open.other(calendar.id, periodName.period.unit)
        step = .tap(target)
        isOpen = open == target
    }
}
