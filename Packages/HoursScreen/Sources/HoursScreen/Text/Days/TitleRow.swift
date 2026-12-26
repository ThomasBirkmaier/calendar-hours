public import HoursCore

/// A title of a calendar or of the work with its hours in a period.
///
/// A year can have hundreds of them, and the page is made anew in each frame while the strip runs.
/// So the texts are made only when a view asks for them, for the rows that are seen.
public struct TitleRow: Hashable, Sendable, Identifiable {
    /// Whether the events of the title stand below it.
    public let isOpen: Bool
    /// Whether it is the only title of the period, which is always open.
    private let isOnly: Bool
    private let title: TitleHours
    private let period: Period
    private let moment: Moment
    private let formats: Formats

    /// The title as the calendar has it.
    public var id: EventTitle { title.title }
    /// The title in one line, or what stands for events without one.
    public var name: String { id.name }
    /// The time that its events cover, such as “11.5”.
    public var hours: String { formats.hours.hoursOfDay(title.hours) }
    /// The day of a single event, such as “Sat 17”, or in a year “Sat 17 Oct”, or nil while the
    /// title is open, because its day stands below it then.
    public var day: String? { isOpen ? nil : dayWhileClosed }
    /// The day of a single event also while the title is open, so that its room stays free and the
    /// name gets no other line, or nil for the only title, which never closes.
    public var dayWhileClosed: String? {
        isOnly ? nil : single.map { Wording.Dates.date($0.weekday, $0.date) }
    }
    /// The days on which its events start, for the rows below the title while it is open.
    public var days: [CalendarDay] {
        CalendarDay.all(of: title.events, in: period, moment, formats)
    }
    /// How many events it has, also while they are not on show.
    public var count: Int { title.events.count }
    /// What a tap does, or nil for the only title.
    public var step: Step? { isOnly ? nil : .title(id) }
    /// What VoiceOver speaks, such as “Fishing, 11.5 hours” or, with a single event, “Fishing,
    /// Saturday, 17 October, 3.75 hours”.
    public var spoken: String {
        let date = single.map { formats.dates.spokenWithWeekday($0.id) }
        return Wording.joined([name, date, formats.spoken(hours: hours)])
    }

    private var single: CalendarDay? { count == 1 ? days.first : nil }

    /// Returns the titles of a period.
    ///
    /// - Parameters:
    ///   - titles: The titles with their hours, in their order.
    ///   - open: The title whose events are open, or nil. The only title is open in any case.
    ///   - period: The period.
    ///   - moment: What is true right now, such as the day of today.
    ///   - formats: How the device writes numbers, dates and times.
    /// - Returns: The titles in the same order.
    static func all(
        _ titles: [TitleHours],
        showing open: EventTitle?,
        in period: Period,
        _ moment: Moment,
        _ formats: Formats,
    ) -> [Self] {
        let isSole = titles.count == 1
        // A new reading can spell it differently.
        let opened = open.flatMap(titles.first(with:))?.title
        return titles.map { title in
            Self(
                isOpen: isSole || title.title == opened,
                isOnly: isSole,
                title: title,
                period: period,
                moment: moment,
                formats: formats,
            )
        }
    }
}
