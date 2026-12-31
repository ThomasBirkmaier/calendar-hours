import HoursCore

/// The strip as VoiceOver offers it: one element whose value goes to another week, month or year.
///
/// It is no part of `HomePage`, which tells of a moment: while the strip runs, that changes with
/// each frame and this does not.
public struct StripValue: Hashable, Sendable {
    /// What the value is, such as “Week”.
    public let name: String
    /// The period on show, such as “This week, 12 to 18 October”.
    ///
    /// VoiceOver speaks it right after a step, when the strip has only set out. So it is the
    /// period that the strip goes to and not yet the one under the cursor.
    public let value: String
    /// The same with its hours and its attendance rate, or with the hours of the calendar on the
    /// strip, such as “October: actual 152.8 hours, target 151.2 hours, 59 percent on site”.
    ///
    /// It is the value where a pointer reads these figures on the strip.
    public let valueWithFigures: String

    /// What the step forward is called in a menu or on a button without words, such as “Next Week”.
    public let nextName: String
    /// What the step back is called there, such as “Previous Week”.
    public let previousName: String

    /// Goes one week, one month or one year forward.
    public var next: Step { .move(1) }
    /// Goes one week, one month or one year back.
    public var previous: Step { .move(-1) }

    /// Creates the value for the place where the person is or goes to.
    public init(_ place: Place, _ facts: Facts, _ formats: Formats) {
        let unit = Wording.Voice.strip(place.unit)
        name = unit
        nextName = Wording.Voice.next(unit)
        previousName = Wording.Voice.previous(unit)
        let period = facts.name(of: place.period(place.unit), formats)
        value = period.spoken
        valueWithFigures = Self.figures(of: period, place.calendarOnStrip, facts, formats)
    }

    /// Returns what the hours of the work or of a calendar say of a period.
    private static func figures(
        of name: PeriodName,
        _ calendar: CalendarID?,
        _ facts: Facts,
        _ formats: Formats,
    ) -> String {
        let summary = facts.summary(of: name.period)
        if let shown = calendar.flatMap({ facts.calendar($0).content }) {
            return OtherCalendarFigure(
                shown,
                among: facts.namesakes,
                in: name,
                beside: .nothing,
                summary,
                formats,
            )
            .spoken
        }
        let rate = summary.content?.attendance
            .map { rate in
                Wording.Rate.spoken(formats.dates.number(rate.percent))
            }
        return HoursFigure(of: name, .nothing, facts, formats, saying: rate).spoken
    }
}
