import HoursCore

/// The hours of one other calendar in a period, such as “Training 6.3”, or those of the work, which
/// stands first in their list.
public struct OtherCalendarFigure: Hashable, Sendable, Identifiable {
    /// What tells it from the others, and by which the view finds its colour.
    public let id: TitleSource
    /// The name of the calendar as the device has it, which may need more room than there is, or
    /// the word for the work.
    public let name: String
    /// The time that its events cover, or nothing when the period holds no timed event of it.
    public let hours: Slot<String>
    /// These hours as a number, by whose value the digits roll, or nil while they are absent.
    public let hoursNumber: Double?
    /// The sentence that VoiceOver speaks.
    public let spoken: String
    /// What a tap does.
    public let step: Step
    /// Whether its titles are open.
    public let isOpen: Bool
    /// Whether its titles are open or were so before the list, which marks it.
    public let isMarked: Bool
    /// What VoiceOver speaks for it among others of the same period, such as “Training 6.3 hours”.
    let spokenInLine: String

    /// Creates the hours of a calendar in a period with a name, beside what is open.
    ///
    /// VoiceOver speaks its account as well when its name is one of the namesakes. Nothing seen
    /// tells them apart but a dot in the opened list.
    init(
        _ calendar: DeviceCalendar,
        among namesakes: Set<String>,
        in periodName: PeriodName,
        beside open: OpenCalendars,
        _ summary: Slot<HoursSummary>,
        _ formats: Formats,
    ) {
        let title = calendar.description.name
        self.init(
            .calendar(calendar.id),
            [title, namesakes.contains(title) ? calendar.description.account : nil]
                .compactMap(\.self),
            in: periodName,
            beside: open,
            summary.flatMap { Slot($0.otherCalendars[calendar.id], withheldBy: nil) },
            formats,
        )
    }

    /// Creates the hours of the work in a period with a name, beside what is open.
    init(
        ofWorkIn periodName: PeriodName,
        beside open: OpenCalendars,
        _ summary: Slot<HoursSummary>,
        _ formats: Formats,
    ) {
        self.init(
            .work,
            [Wording.Calendars.kind(of: .work)],
            in: periodName,
            beside: open,
            summary.flatMap { Slot($0.actual, withheldBy: nil) },
            formats,
        )
    }

    /// Creates the hours of what has a name, which VoiceOver speaks with more words when others
    /// have the same one.
    private init(
        _ source: TitleSource,
        _ names: [String],
        in periodName: PeriodName,
        beside open: OpenCalendars,
        _ time: Slot<Duration>,
        _ formats: Formats,
    ) {
        id = source
        name = names[0]
        hours = time.map(formats.hours.hours)
        hoursNumber = time.content.map { $0 / .hours(1) }
        let statement = hours.spoken(
            formats.spoken,
            nothing: Wording.OtherCalendars.spokenNoHours,
        )
        spoken = Wording.sentence(Wording.joined(names + [periodName.spoken]), [statement])
        spokenInLine = [Wording.joined(names), statement].compactMap(\.self)
            .joined(separator: " ")
        let target = source.titles(in: periodName.period.unit)
        step = .tap(target)
        isOpen = open.open == target
        isMarked = isOpen || open.marked == source
    }
}
